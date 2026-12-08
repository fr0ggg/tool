-- DEMONE (stella B): il demone si abbassa in volo e punta il dito: sotto il nemico si accende, fiamma
-- dopo fiamma, un cerchio di fuoco. Dal cerchio partono tre catene ardenti che afferrano chi c'e' dentro
-- e lo tengono fermo mentre brucia. Poi il demone batte le ali due volte, sale in alto e sotto chi e'
-- incatenato si alza una colonna di fiamme fino al cielo che sbalza tutti in aria. Il cerchio si spegne in fumo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 110, 30)
	local CHAIN = Color3.fromRGB(200, 40, 20)

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 7, 4, 16)
		local c = G.fxColor(item.fx, FIRE)
		me.busy = true
		me.dash = nil
		S.hold(me, 4.2)
		local h0 = me.hover or 0
		local parts = {}
		local function keep(p)
			parts[#parts + 1] = p
			return p
		end
		local function cleanup()
			for i = 1, #parts do
				S.remove(parts[i])
			end
		end
		local function done()
			cleanup()
			me.busy = nil
			S.release(me)
			if model.Parent then
				for _, j in ipairs({ "ArmR", "WingL", "WingR" }) do
					S.pose(model, j, CFrame.new(), 0.3)
				end
			end
		end
		local center = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, center)
		local R = 4.5
		-- 1) scende e punta: il cerchio si accende fiamma dopo fiamma (avviso)
		S.anim(0.4, function(a)
			if me.alive then
				me.hover = h0 + (2 - h0) * S.ease.out(a)
			end
		end)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(80), 0, 0), 0.3)
		S.say(model, "BRUCIA!", c, 0.8)
		S.warn(center, R + 0.5, 0.85, c)
		local flames = {}
		for i = 1, 8 do
			local ang = i * math.pi / 4
			local p = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
			G.after(i * 0.07, function()
				if S.alive(rec) and me.alive then
					local fl = keep(S.part({ shape = "Wedge", size = Vector3.new(0.9, 1.8, 0.9), cf = CFrame.lookAt(p + UP * 0.9, center + UP * 0.9), color = c, neon = true, transp = 0.1, life = 3.6 }))
					flames[#flames + 1] = fl
					S.fx("poof", { pos = p, r = 1, c = c })
				end
			end, "cerchio")
		end
		local ring = keep(S.part({ shape = "Cylinder", size = Vector3.new(0.15, R * 2, R * 2), cf = CFrame.new(center + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(60, 10, 5), transp = 0.3, life = 3.6 }))
		-- le fiamme del cerchio tremolano
		S.loop(function(dt, tm)
			if not (ring.Parent and S.alive(rec)) then
				return false
			end
			for i = 1, #flames do
				local fl = flames[i]
				if fl.Parent then
					fl.Size = Vector3.new(0.9, 1.6 + math.sin(tm * 14 + i) * 0.5, 0.9)
				end
			end
			return true
		end, 4)
		local held = {}
		S.seq({
			-- 2) catene ardenti dal cerchio
			{ 0.85, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				local _, list = S.hit(me, center, R + 0.5, 6 * k, { knock = 0, burn = 2, fx = item.fx, bag = rec })
				for i = 1, #list do
					held[#held + 1] = list[i].u
					S.status(list[i].u, "grab", 1.4, 1, me)
				end
				S.say(center + UP * 4, #held > 0 and "CATENE!" or "...", CHAIN, 0.8)
				local links = {}
				for i = 1, 3 do
					local ang = i * math.pi * 2 / 3 + 0.3
					local foot = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
					for j = 1, 4 do
						links[#links + 1] = { foot = foot, j = j, p = keep(S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.7, 0.7), color = CHAIN, neon = true, life = 2 })) }
					end
				end
				S.anim(1.3, function(a)
					local tgt = (held[1] and held[1].alive) and (G.pos(held[1]) + UP * 1) or (center + UP * 1)
					local reach = math.min(1, a * 5)
					for i = 1, #links do
						local L = links[i]
						if L.p.Parent then
							local f = L.j / 4 * reach
							local p = L.foot:Lerp(tgt, f) + UP * math.sin(f * math.pi) * 1.2
							L.p.CFrame = CFrame.lookAt(p, tgt) * CFrame.Angles(0, math.pi / 2, (L.j % 2) * math.pi / 2)
						end
					end
				end, function()
					for i = 1, #links do
						S.remove(links[i].p)
					end
				end)
			end },
			-- 3) batte le ali e sale: avviso della colonna
			{ 1.7, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				-- la colonna parte sotto chi e' incatenato (le catene lo seguono)
				if held[1] and held[1].alive then
					center = S.ground(G.pos(held[1]))
				end
				S.warn(center, R, 0.65, Color3.fromRGB(255, 220, 80))
				S.say(model, "FWOOOSH!", c, 0.8)
				for n = 0, 1 do
					G.after(n * 0.3, function()
						if model.Parent then
							S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(50)), 0.12)
							S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(-50)), 0.12)
							G.after(0.15, function()
								if model.Parent then
									S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(-30)), 0.12)
									S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(30)), 0.12)
								end
							end, "ali")
						end
					end, "ali")
				end
				S.anim(0.6, function(a)
					if me.alive then
						me.hover = 2 + (h0 + 6 - 2) * S.ease.out(a)
					end
				end)
			end },
			-- 4) colonna di fiamme fino al cielo
			{ 2.35, function()
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				local col = keep(S.part({ shape = "Cylinder", size = Vector3.new(1, R * 1.6, R * 1.6), color = c, neon = true, transp = 0.2, life = 1.6 }))
				local core = keep(S.part({ shape = "Cylinder", size = Vector3.new(1, R * 0.8, R * 0.8), color = Color3.fromRGB(255, 240, 160), neon = true, life = 1.6 }))
				S.anim(1.2, function(a)
					local H = 40 * math.min(1, a * 4)
					local w = (1 - math.max(0, a - 0.6) / 0.4)
					if col.Parent then
						col.Size = Vector3.new(H, R * 1.6 * w, R * 1.6 * w)
						col.CFrame = CFrame.new(center + UP * (H * 0.5)) * CFrame.Angles(0, a * 8, math.pi / 2)
						core.Size = Vector3.new(H, R * 0.8 * w, R * 0.8 * w)
						core.CFrame = CFrame.new(center + UP * (H * 0.5)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end)
				S.fx("geyser", { pos = center, r = R, c = c })
				S.show("shake", center, { r = 25, size = 0.7 })
				local skip = {}
				for i = 1, #held do
					local o = held[i]
					if o.alive and (S.ground(G.pos(o)) - center).Magnitude <= R + 2 then
						skip[o] = true
						S.hitOne(me, o, 11 * k, { knock = 10, up = 80, burn = 3, fx = item.fx, bag = rec })
					end
				end
				S.hit(me, center, R, 11 * k, { knock = 10, up = 80, burn = 3, skip = skip, fx = item.fx, bag = rec })
			end },
			-- 5) il cerchio si spegne in fumo
			{ 3.4, function()
				S.show("smoke", center, { c = Color3.fromRGB(60, 50, 50), n = 8, r = R, dur = 1.2 })
				done()
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 4,
				next = G.now() + 1,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
