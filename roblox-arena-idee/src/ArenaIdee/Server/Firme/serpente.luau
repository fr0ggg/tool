-- SERPENTE (stella B): striscia a zig-zag verso il nemico (cerchio verde sotto di lui) e gli si
-- avvolge attorno con due spire a strisce che si stringono: resta bloccato ("STRIZZ!"). Poi lo
-- lascia, si tira indietro e sibila "SSSSS!" a fauci aperte (avviso davanti a lui) e scatta con un
-- morso velenoso che spruzza gocce verdi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VENOM = Color3.fromRGB(120, 255, 60)

	local function strike(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, VENOM)
		local c1 = item.colors[1] or Color3.fromRGB(60, 160, 60)
		local c2 = item.colors[2] or Color3.fromRGB(230, 210, 60)
		S.hold(me, 3.4)

		-- 1) zig-zag verso il bersaglio (avviso sotto di lui)
		local from = me.pos
		local tp = G.pos(t)
		local dir = G.flatDir(from, tp)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local dist = math.max(0, Vector3.new(tp.X - from.X, 0, tp.Z - from.Z).Magnitude - 2.5)
		S.warn(S.ground(tp), 2.8, 0.75, c)
		S.say(model, "SSS...", c, 0.6)
		S.anim(0.7, function(a)
			if me.alive then
				local zig = math.sin(a * math.pi * 3) * 2.5 * (1 - a)
				me.pos = S.ground(from + dir * dist * a + side * zig)
				me.facing = (dir + side * math.cos(a * math.pi * 3) * 0.8).Unit
			end
		end)

		-- 2) spire che si stringono
		local coils = {}
		S.seq({
			{ 0.75, function()
				if not (me.alive and t.alive) then
					return
				end
				local q = G.pos(t)
				if Vector3.new(q.X - me.pos.X, 0, q.Z - me.pos.Z).Magnitude > 5 then
					S.say(model, "SSS?", c, 0.6)
					return
				end
				S.status(t, "stun", 1.3, 1, me)
				S.show("label", q + UP * 4, { tx = "STRIZZ!", c = c1 })
				for ring = 1, 2 do
					for i = 1, 6 do
						coils[#coils + 1] = { p = S.part({ size = Vector3.new(0.6, 0.6, 1.8), color = (i % 2 == 0) and c1 or c2, life = 2 }), ring = ring, i = i }
					end
				end
				S.anim(1.1, function(a)
					if not t.alive then
						return
					end
					local base = G.pos(t)
					local r = 2.6 - 1.2 * math.min(1, a * 2.5)
					for j = 1, #coils do
						local cl = coils[j]
						if cl.p.Parent then
							local ang = cl.i / 6 * math.pi * 2 + a * 5 * (cl.ring == 1 and 1 or -1)
							local y = (cl.ring == 1) and -1.2 or 0.4
							local p = base + Vector3.new(math.cos(ang) * r, y, math.sin(ang) * r)
							local tang = Vector3.new(-math.sin(ang), 0, math.cos(ang))
							cl.p.CFrame = CFrame.lookAt(p, p + tang)
						end
					end
				end, function()
					for j = 1, #coils do
						if coils[j].p.Parent then
							S.fade(coils[j].p, 0.3)
						end
					end
				end)
				for n = 0, 1 do
					S.seq({
						{ 0.3 + n * 0.45, function()
							if me.alive and t.alive and S.alive(rec) then
								S.hitOne(me, t, 3 * k, { knock = 0, bag = rec })
								S.say(G.pos(t) + UP * 3, "CRIC!", c2, 0.5)
							end
						end },
					})
				end
			end },
			-- 3) sibilo e avviso del morso
			{ 2.0, function()
				if not (me.alive and model.Parent) then
					return
				end
				local goal = t.alive and G.pos(t) or (me.pos + dir * 4)
				dir = G.flatDir(me.pos, goal)
				me.facing = dir
				me.pos = S.ground(me.pos - dir * 1.5)
				S.pose(model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.2)
				S.pose(model, "Jaw", CFrame.Angles(math.rad(40), 0, 0), 0.2)
				S.say(model, "SSSSSSS!", c, 0.9)
				S.warn(S.ground(me.pos + dir * 4.5), 3.5, 0.6, c)
			end },
			-- 4) morso velenoso
			{ 2.6, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				local from2 = me.pos
				S.anim(0.15, function(a)
					if me.alive then
						me.pos = S.ground(from2 + dir * 5 * a)
					end
				end)
				S.fx("bite", { model = model, pos = from2 + dir * 5 })
				S.cone(me, from2, dir, 8, 70, 6 * k, { knock = 25, fx = { poison = true }, bag = rec })
				for i = 1, 4 do
					local drop = S.part({ size = Vector3.new(0.5, 0.5, 0.5), shape = "Ball", color = c, neon = true, life = 1 })
					local to = S.ground(from2 + dir * (5 + i) + Vector3.new(-dir.Z, 0, dir.X) * ((i - 2.5) * 1.2))
					S.fly(drop, from2 + UP * 1.2, to, 0.35, 1.5, function()
						S.fx("pop", { pos = to, r = 1, c = c })
						S.remove(drop)
					end)
				end
			end },
			{ 3.1, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.2)
					S.pose(model, "Head", CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 22,
				pause = 3.2,
				fn = function(me, t)
					return strike(me, t, rec)
				end,
			}
		end,
	}
end
