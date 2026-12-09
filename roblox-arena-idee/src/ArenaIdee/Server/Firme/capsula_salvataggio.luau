-- CAPSULA DI SALVATAGGIO (stella L, shield): ti chiudi nella capsula blindata come sempre. In piu' scatta
-- l'ESPULSIONE: una capsulina bianca e arancione schizza fuori da te ("ABBANDONARE LA NAVE!"), si gonfia
-- tutto attorno di cuscini d'aria ("PFFF!") e arriva al nemico a rimbalzi: BOING, BOING, BOING, ogni
-- rimbalzo col suo cerchio d'avviso. All'ultimo i cuscini scoppiano tutti insieme ("PFFFT!") e lo sbalzano
-- via, poi lo sportellino si apre: "TUTTO BENE?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local ORANGE = Color3.fromRGB(255, 120, 30)
	local GLASS = Color3.fromRGB(120, 200, 255)

	local function eject(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cA)
		local O = G.pos(u) + UP * 2
		local T = S.ground(G.pos(e))
		-- la capsula: corpo, fascia arancione, oblo' e quattro cuscini d'aria
		local pod = {}
		pod[1] = { S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = item.colors[1] or WHITE, mat = "Metal", life = 2.6 }), Vector3.new(0, 0, 0) }
		pod[2] = { S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2.75, 2.75), color = cA, life = 2.6 }), Vector3.new(0, 0, 0), true }
		pod[3] = { S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = GLASS, mat = "Glass", life = 2.6 }), Vector3.new(0, 0.6, -1.05) }
		local bags = {}
		for i = 1, 4 do
			local a = i * math.pi / 2
			local b = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = WHITE, mat = "Fabric", transp = 0.1, life = 2.6 })
			bags[i] = b
			pod[#pod + 1] = { b, Vector3.new(math.cos(a) * 1.5, -0.3, math.sin(a) * 1.5) }
		end
		local st = { p = O, spin = 0 }
		S.loop(function(dt)
			if not pod[1][1].Parent then
				return false
			end
			st.spin = st.spin + dt * 5
			local base = CFrame.new(st.p) * CFrame.Angles(0, st.spin, 0)
			for i = 1, #pod do
				local pc = pod[i]
				if pc[1].Parent then
					pc[1].CFrame = base * CFrame.new(pc[2]) * (pc[3] and CFrame.Angles(0, 0, math.pi / 2) or CFrame.new())
				end
			end
			return true
		end, 2.6)
		S.say(u.model, "ABBANDONARE LA NAVE!", cA, 0.8)
		S.anim(0.3, function(a)
			for i = 1, #bags do
				if bags[i].Parent then
					local s = 0.4 + 1.8 * a
					bags[i].Size = Vector3.new(s, s, s)
				end
			end
		end, function()
			S.show("label", st.p + UP * 3, { tx = "PFFF!", c = WHITE, size = 0.8 })
		end)
		local P1 = S.ground(O:Lerp(T, 0.4))
		local P2 = S.ground(O:Lerp(T, 0.72))
		local stops = { { O, P1, 9 }, { P1, P2, 6 }, { P2, T, 5 } }
		for i = 1, 3 do
			local s = stops[i]
			S.seq({ { 0.1 + (i - 1) * 0.6, function()
				if not (u.alive and pod[1][1].Parent) then
					return
				end
				S.warn(s[2], (i == 3) and 5 or 3.5, 0.6, c)
				local from = (i == 1) and st.p or (s[1] + UP * 1.8)
				S.anim(0.6, function(a)
					st.p = from:Lerp(s[2] + UP * 1.8, a) + UP * (s[3] * 4 * a * (1 - a))
				end, function()
					if not u.alive then
						return
					end
					S.fx("thud", { pos = s[2], r = 3 })
					if i < 3 then
						S.show("label", s[2] + UP * 4, { tx = "BOING!", c = cA, size = 0.9 })
						S.hit(u, s[2], 3.5, 3 * k, { knock = 12, fx = item.fx, bag = bag })
						return
					end
					-- ultimo rimbalzo: i cuscini scoppiano
					for j = 1, #bags do
						S.remove(bags[j])
					end
					S.show("label", T + UP * 6, { tx = "PFFFT!", c = WHITE, size = 1.3 })
					S.show("props", T + UP * 2, { mode = "ball", c = WHITE, n = 10, size = 0.6 })
					S.fx("pop", { c = WHITE, pos = T + UP * 2, r = 5 })
					S.shake(T, 0.5)
					S.hit(u, T, 5, 9 * k, { knock = 38, up = 14, fx = item.fx, bag = bag })
					local door = pod[3][1]
					if door.Parent then
						door.Color = Color3.fromRGB(40, 40, 50)
					end
					S.say(pod[1][1], "TUTTO BENE?", GLASS, 0.7)
				end)
			end } })
		end
		G.after(2.2, function()
			for i = 1, #pod do
				if pod[i][1].Parent then
					S.fade(pod[i][1], 0.35)
				end
			end
		end, "capsula fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			eject(ps, item)
		end,
	}
end
