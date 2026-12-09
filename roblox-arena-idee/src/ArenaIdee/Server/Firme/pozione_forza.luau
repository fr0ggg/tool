-- POZIONE DI FORZA (stella H, potere): bevi e colpisci molto piu' forte, come sempre. In piu' accanto al
-- nemico spunta il "palo del forzuto" delle fiere, a strisce con la campana in cima. Un martellone
-- arancione cala sulla pedana ("HOP!", cerchio d'avviso), il dischetto schizza su lungo il palo... "DING!
-- FORZA MASSIMA!": la campana si stacca, vola in alto e ricade sulla testa del nemico con un gran "DONG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 40)
	local WHITE = Color3.fromRGB(245, 240, 230)
	local GOLD = Color3.fromRGB(250, 200, 60)

	local function strong(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(255, 140, 40))
		local all = {}
		local function mk(spec)
			spec.life = 3.6
			local p = S.part(spec)
			all[#all + 1] = p
			return p
		end
		S.say(u.model, "GLU! ...FORZA!", c, 0.7)
		local st = {}
		S.seq({
			-- il palo del forzuto spunta accanto al nemico
			{ 0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.5 then
					d = S.dir(u, ps.aim)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local T = S.ground(P + side * 3)
				st.T, st.d = T, d
				S.fx("build", { c = c, pos = T, r = 3 })
				local pole = mk({ size = Vector3.new(0.8, 12, 0.8), color = WHITE })
				local bands = {}
				for i = 1, 4 do
					bands[i] = mk({ size = Vector3.new(0.9, 0.7, 0.9), color = RED })
				end
				local pad = mk({ size = Vector3.new(2.6, 0.5, 2.6), color = RED, cf = S.face(T + UP * 0.25, d) })
				st.puck = mk({ shape = "Cylinder", size = Vector3.new(0.4, 1.4, 1.4), color = c, neon = true })
				st.bell = mk({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = GOLD, mat = "Metal" })
				S.anim(0.3, function(a)
					local h = 12 * S.ease.back(a)
					pole.CFrame = CFrame.new(T + UP * (h / 2 + 0.5))
					for i = 1, 4 do
						bands[i].CFrame = CFrame.new(T + UP * (0.5 + h * i / 5))
					end
					st.puck.CFrame = CFrame.new(T + UP * 1.2) * CFrame.Angles(0, 0, math.pi / 2)
					st.bell.CFrame = CFrame.new(T + UP * (h + 1.2))
				end)
				-- il martellone sopra la pedana
				st.handle = mk({ shape = "Cylinder", size = Vector3.new(4, 0.5, 0.5), color = Color3.fromRGB(130, 85, 45), mat = "Wood" })
				st.head = mk({ shape = "Cylinder", size = Vector3.new(2.6, 1.8, 1.8), color = c })
				st.swing = 1.2
				S.loop(function()
					if not (u.alive and st.head.Parent) then
						return false
					end
					local hinge = T + side * 4.5 + UP * 1
					local cf = S.face(hinge, -side) * CFrame.Angles(st.swing, 0, 0)
					st.handle.CFrame = cf * CFrame.new(0, 0, -2) * CFrame.Angles(0, math.pi / 2, 0)
					st.head.CFrame = cf * CFrame.new(0, 0, -4.2)
					return true
				end, 1.6)
				S.warn(T, 4, 0.65, c)
				S.anim(0.6, function(a)
					st.swing = 1.2 + 0.5 * a
				end)
			end },
			-- HOP! la pedana
			{ 0.85, function()
				if not (u.alive and st.T) then
					return
				end
				S.anim(0.12, function(a)
					st.swing = 1.7 - 1.7 * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", st.T + UP * 4, { tx = "HOP!", c = c, size = 0.9 })
					S.fx("thud", { pos = st.T, r = 3 })
					S.hit(u, st.T, 4, 4 * k, { knock = 15, fx = item.fx, bag = bag })
					S.show("meter", st.T + UP * 13, { tx = "FORZA", c = c, dur = 0.6 })
					S.anim(0.6, function(a)
						if st.puck.Parent then
							st.puck.CFrame = CFrame.new(st.T + UP * (1.2 + 10.5 * S.ease.out(a))) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end)
				end)
			end },
			-- DING! la campana vola e ricade sul nemico
			{ 1.6, function()
				if not (u.alive and st.bell and st.bell.Parent) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or (st.T - Vector3.new(-st.d.Z, 0, st.d.X) * 3))
				S.say(st.bell, "DING! FORZA MASSIMA!", GOLD, 0.9)
				S.flash(st.bell.Position, GOLD, 6)
				S.warn(P, 4, 0.85, GOLD)
				local top = st.bell.Position
				S.fly(st.bell, top, P + UP * 18, 0.45, 4, function()
					G.after(0.2, function()
						if not st.bell.Parent then
							return
						end
						S.fly(st.bell, P + UP * 18, P + UP * 1, 0.2, 0, function()
							if not u.alive then
								return
							end
							S.show("label", P + UP * 6, { tx = "DONG!", c = GOLD, size = 1.3 })
							S.show("ring", P, { c = GOLD, r = 6 })
							S.shake(P, 0.7)
							S.hit(u, P, 4, 8 * k, { knock = 20, stun = 0.8, fx = item.fx, bag = bag })
						end)
					end)
				end)
			end },
			{ 2.9, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.5)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			strong(ps, item)
		end,
	}
end
