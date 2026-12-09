-- FOLLETTO (stella D, creature): un folletto alla volta ride "HIHIHI!" e corre in tondo attorno alle
-- caviglie del nemico lasciando un laccio verde che si chiude a cerchio (avviso a terra 1 s). Poi
-- "TIRA!": il laccio si stringe, chi c'e' dentro fa tre saltelli legato ("HOP!") e cade lungo disteso
-- ("PATATRAC!"); chi gli sta vicino viene tirato addosso e finisce nel mucchio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LACE = Color3.fromRGB(120, 255, 90)

	local function knot(me, t, rec)
		local model = me.model
		local now = G.now()
		if (rec.knotUntil and now < rec.knotUntil) or me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		rec.knotUntil = now + 3.4
		me.busy = true
		S.hold(me, 2.4)
		local k = S.mul(rec.item)
		local c = G.fxColor(rec.item.fx, LACE)
		local lock = S.ground(G.pos(t))
		S.warn(lock, 3, 1, c)
		S.say(model, "HIHIHI!", c, 1)
		-- corre in tondo e il laccio appare un pezzo alla volta
		local laces = {}
		local ring = 2.6
		S.anim(1, function(a)
			if not me.alive then
				return
			end
			local ang = a * math.pi * 4
			me.pos = S.ground(lock + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.6)
			me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			local n = math.floor(a * 8)
			for i = #laces + 1, n do
				laces[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 0.25, 0.25), color = c, neon = true, life = 3 })
			end
			for i = 1, #laces do
				local q = i * math.pi / 4
				laces[i].CFrame = CFrame.new(lock + UP * 0.5 + Vector3.new(math.cos(q), 0, math.sin(q)) * ring) * CFrame.Angles(0, -q, 0)
			end
		end)
		S.seq({
			{ 1, function()
				me.busy = nil
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "TIRA!", c, 0.7)
				S.warn(lock, 10, 1, c) -- zona del mucchio
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-120), 0, 0), 0.15)
				S.pose(model, "ArmL", CFrame.Angles(math.rad(-120), 0, 0), 0.15)
				S.anim(0.2, function(a)
					ring = 2.6 - 1.8 * a
					for i = 1, #laces do
						local q = i * math.pi / 4
						laces[i].Size = Vector3.new(math.max(0.4, ring * 0.85), 0.25, 0.25)
						laces[i].CFrame = CFrame.new(lock + UP * 0.5 + Vector3.new(math.cos(q), 0, math.sin(q)) * ring) * CFrame.Angles(0, -q, 0)
					end
				end)
				local caught = S.targets(me.team, lock, 3)
				for h = 0, 2 do
					G.after(h * 0.35, function()
						for i = 1, #caught do
							local o = caught[i].u
							if o.alive and me.alive then
								G.knock(o, UP * 26)
								S.show("label", o, { tx = "HOP!", c = c })
								S.hitOne(me, o, 2 * k, { knock = 0, slow = 1, bag = rec })
							end
						end
					end)
				end
				G.after(1.1, function()
					for i = 1, #laces do
						S.fade(laces[i], 0.3)
					end
					if model.Parent then
						S.pose(model, "ArmR", CFrame.new(), 0.2)
						S.pose(model, "ArmL", CFrame.new(), 0.2)
					end
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.fx("thud", { pos = lock, r = 4 })
					S.show("label", lock + UP * 4, { tx = "PATATRAC!", c = c })
					S.hit(me, lock, 3.5, 9 * k, { knock = 5, stun = 1, fx = rec.item.fx, bag = rec })
					-- chi e' vicino viene tirato nel mucchio
					local near = G.targets(me.team, lock, 10)
					for i = 1, #near do
						if near[i].d > 3.5 then
							G.knock(near[i].u, G.flatDir(G.pos(near[i].u), lock) * 40 + UP * 10)
							S.hitOne(me, near[i].u, 5 * k, { knock = 0, bag = rec })
						end
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 18,
				pause = 2.2,
				next = G.now() + 0.6 + math.max(0, #rec.units - 1) * 0.6,
				fn = function(me, t)
					return knot(me, t, rec)
				end,
			}
		end,
	}
end
