-- ANGUILLA (stella F, raggio): la scarica normale resta. Al primo colpo e poi ogni due l'anguilla ti
-- scivola di mano e si tuffa nel pavimento come in uno stagno: sotto terra serpeggia verso il nemico una
-- scia di scintille gialle ("BZZ... BZZ..."). Dove si ferma si accende il cerchio d'avviso, poi l'anguilla
-- schizza fuori a bocca aperta, si avvita in aria come una molla e frusta di fulmini chi c'e' intorno
-- ("ZAAAP!"). Ricadendo lascia una pozza elettrica che pizzica chi ci mette piede.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VOLT = Color3.fromRGB(255, 235, 60)
	local POOL = Color3.fromRGB(60, 200, 255)

	local function dive(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, VOLT)
		local R = 6 * math.clamp(item.size or 1, 0.8, 1.5)
		local e = S.enemy(u, 40)
		local goal = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 35))
		local start = S.ground(G.pos(u) + S.dir(u, ps.aim) * 2)
		local d = G.flatDir(start, goal)
		local side = Vector3.new(-d.Z, 0, d.X)
		-- l'anguilla salta di mano e si tuffa
		local eel = S.model(item, { height = 3 })
		S.remove(eel, 3)
		S.fly(eel, G.pos(u) + UP * 2, start - UP * 1.5, 0.3, 3, function()
			S.place(eel, CFrame.new(start - UP * 20))
			S.fx("poof", { pos = start, r = 1.5, c = POOL })
		end)
		S.say(u.model, "VAI, ANGUILLA!", c, 0.7)
		-- la scia di scintille che serpeggia sotto terra (1 s)
		local sparks = 0
		S.anim(1, function(a)
			if a * 9 >= sparks + 1 then
				sparks = sparks + 1
				local p = S.ground(start:Lerp(goal, a) + side * math.sin(a * math.pi * 3) * 2.5)
				S.part({ size = Vector3.new(0.5, 0.1, 1.4), cf = S.face(p + UP * 0.08, d), color = c, neon = true, life = 0.8 })
				if sparks % 3 == 0 then
					S.say(p + UP * 2, "BZZ...", c, 0.4)
				end
			end
		end)
		S.seq({
			{ 0.45, function()
				S.warn(goal, R, 0.75, c)
			end },
			{ 0.8, function()
				S.show("sparkle", goal, { c = c, n = 8, r = R * 0.5 })
			end },
			-- salta fuori, si avvita e frusta di fulmini
			{ 1.2, function()
				if not u.alive then
					S.remove(eel)
					return
				end
				S.anim(0.6, function(a)
					if eel.Parent then
						local h = 6 * math.sin(a * math.pi)
						S.place(eel, CFrame.new(goal + UP * (h + 1)) * CFrame.Angles(math.pi / 2 * (1 - a), a * math.pi * 4, 0))
					end
				end, function()
					S.fx("poof", { pos = goal, r = 2, c = POOL })
					S.remove(eel)
				end)
				S.show("label", goal + UP * 7, { tx = "ZAAAP!", c = c, size = 1.4 })
				S.show("ring", goal + UP * 0.5, { c = c, r = R, dur = 0.5 })
				local list = S.targets(u.team, goal, R)
				for i = 1, #list do
					S.fx("bolt", { c = c, from = goal + UP * 5, to = G.pos(list[i].u) })
					S.show("tint", list[i].u, { c = c, dur = 1.2 })
				end
				S.hit(u, goal, R, 9 * k, { knock = 20, up = 18, slow = 1.5, fx = item.fx, bag = w })
			end },
			-- la pozza elettrica (si vede prima di pizzicare)
			{ 1.8, function()
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.12, R * 1.2, R * 1.2), cf = CFrame.new(goal + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2), color = POOL, neon = true, transp = 0.5, life = 3 })
				local seen, tick = {}, 0
				S.loop(function(dt, t)
					if not (disc.Parent and u.alive) or t > 2.6 then
						S.remove(disc)
						return false
					end
					disc.Transparency = 0.4 + 0.2 * math.sin(t * 25)
					tick = tick + dt
					if t < 0.5 or tick < 0.3 then
						return true
					end
					tick = 0
					local list = S.targets(u.team, goal, R * 0.6)
					for i = 1, #list do
						local o = list[i].u
						if (seen[o] or 0) < G.now() then
							seen[o] = G.now() + 1
							S.hitOne(u, o, 2 * k, { knock = 0, up = 12, stun = 0.3, fx = item.fx, bag = w })
							S.show("label", o, { tx = "PIZZICA!", c = c, size = 0.8 })
						end
					end
					return true
				end, 3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not (w and ps.unit and ps.unit.alive) or w.n % 2 ~= 1 then
				return
			end
			dive(ps, item, w)
		end,
	}
end
