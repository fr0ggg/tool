-- TRAMONTANA (stella I, aura): l'aura gelida che piega i nemici resta. In piu' sopra di te gira una
-- banderuola e si ferma puntata a NORD ("DA NORD!"): la tramontana soffia sempre da li', dovunque tu miri,
-- fredda, asciutta e senza sosta. Dalla parte sud del nemico sale un muro di ghiaccio (cerchio d'avviso),
-- il vento costante lo spinge contro il muro e lo inchioda congelato; poi il muro si spacca: "CRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SOUTH = Vector3.new(0, 0, 1) -- il vento viene da nord (-Z) e va verso sud
	local ICE = Color3.fromRGB(190, 225, 255)
	local IRON = Color3.fromRGB(60, 60, 70)

	local function north(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or ICE)
		-- la banderuola: gira, poi punta a nord
		local arrow = S.part({ size = Vector3.new(0.3, 0.3, 3), color = IRON, mat = "Metal", life = 3.2 })
		local tip = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1, 1), color = Color3.fromRGB(220, 60, 50), life = 3.2 })
		local st = { yaw = 0, spin = 14 }
		S.loop(function(dt, t)
			if not (u.alive and arrow.Parent) then
				return false
			end
			st.yaw = st.yaw + st.spin * dt
			local base = CFrame.new(G.pos(u) + UP * 6) * CFrame.Angles(0, st.yaw, 0)
			arrow.CFrame = base
			tip.CFrame = base * CFrame.new(0, 0, -1.8)
			return t < 3
		end, 3.2)
		S.anim(0.6, function(a)
			st.spin = 14 * (1 - a)
		end, function()
			st.yaw = 0
			S.say(G.pos(u) + UP * 8, "DA NORD!", c, 0.8)
		end)
		local st2 = {}
		S.seq({
			{ 0.3, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				local Wp = S.ground(P + SOUTH * 4)
				st2.P, st2.W = P, Wp
				st2.wall = S.part({ size = Vector3.new(9, 6, 1.2), color = c, mat = "Ice", transp = 0.25, life = 2.6, cf = CFrame.new(Wp - UP * 3) })
				S.anim(0.4, function(a)
					if st2.wall.Parent then
						st2.wall.CFrame = CFrame.new(Wp + UP * (-3 + 6 * S.ease.out(a)))
					end
				end)
				S.warn(S.ground(P + SOUTH * 2), 5, 0.9, c)
				S.show("bubble", P + UP * 6, { tx = "BRRR...", c = c })
				-- vento costante da nord: righe bianche e spinta verso il muro
				local nxt = 0
				S.loop(function(dt, t)
					if not u.alive then
						return false
					end
					if t > nxt then
						nxt = t + 0.12
						local x = (math.random() - 0.5) * 9
						local s = S.part({ size = Vector3.new(0.2, 0.2, 4), color = Color3.new(1, 1, 1), neon = true, transp = 0.4, life = 0.4 })
						local y = 1 + math.random() * 3
						S.anim(0.35, function(a)
							if s.Parent then
								s.CFrame = CFrame.new(P + Vector3.new(x, y, -12 + 16 * a))
							end
						end)
					end
					local list = S.targets(u.team, P, 8)
					for i = 1, #list do
						G.pull(list[i].u, SOUTH * 8 * dt)
					end
					return t < 1
				end, 1.1)
			end },
			-- inchiodato al muro
			{ 1.2, function()
				if not (u.alive and st2.P) then
					return
				end
				local C = S.ground(st2.P + SOUTH * 2)
				S.show("label", C + UP * 6, { tx = "INCHIODATO!", c = c, size = 1 })
				S.hit(u, C, 5, 5 * k, { knock = 0, freeze = 1, fx = item.fx, bag = bag })
				S.warn(st2.W, 6, 0.7, c)
			end },
			-- il muro si spacca
			{ 1.9, function()
				if not (u.alive and st2.W) then
					return
				end
				S.show("label", st2.W + UP * 7, { tx = "CRAC!", c = c, size = 1.3 })
				S.show("props", st2.W + UP * 3, { c = c, n = 10, mode = "wedge" })
				S.shake(st2.W, 0.8)
				S.hit(u, st2.W, 6, 8 * k, { knock = 30, up = 8, fx = item.fx, bag = bag })
				if st2.wall then
					S.fade(st2.wall, 0.3)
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
			north(ps, item)
		end,
	}
end
