-- BERSAGLIO (stella L, shield): il bersaglio davanti a te ferma i colpi come sempre. In piu' sotto i
-- piedi del nemico si stende un BERSAGLIO GIGANTE che gira piano, a cerchi neri, verdi e rossi (e' lui
-- l'avviso). Dal cielo piovono tre freccette enormi, una dopo l'altra, e ogni volta il punto si accende
-- prima: "TUNK! 60!", "TUNK! 40!" e l'ultima dritta nel centro: "CENTRO! 50!", che lo lascia stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RINGS = {
		{ 5, Color3.fromRGB(25, 25, 25) },
		{ 4, Color3.fromRGB(235, 225, 190) },
		{ 3, Color3.fromRGB(30, 140, 60) },
		{ 1.6, Color3.fromRGB(210, 30, 35) },
		{ 0.6, Color3.fromRGB(30, 140, 60) },
	}
	local FLIGHT = Color3.fromRGB(250, 200, 40)
	local SHAFT = Color3.fromRGB(190, 195, 205)
	local SHOTS = { { 2.2, "TUNK! 60!" }, { 1.1, "TUNK! 40!" }, { 0, "CENTRO! 50!" } }

	local function board(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[2] or RINGS[4][2]
		local c = G.fxColor(item.fx, FLIGHT)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local discs = {}
		for i = 1, #RINGS do
			local r = RINGS[i][1]
			discs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12 + i * 0.03, r * 2, r * 2), color = (i == 4) and c1 or RINGS[i][2], life = L })
		end
		local wire = S.part({ size = Vector3.new(0.15, 0.2, 10), color = SHAFT, mat = "Metal", life = L })
		local st = { spin = 0, g = 0 }
		S.loop(function(dt, t)
			if not discs[1].Parent then
				return false
			end
			st.spin = st.spin + dt * 0.8
			for i = 1, #discs do
				discs[i].CFrame = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(0, 0, math.pi / 2)
				discs[i].Size = Vector3.new(0.12 + i * 0.03, RINGS[i][1] * 2 * st.g, RINGS[i][1] * 2 * st.g)
			end
			wire.CFrame = CFrame.new(P + UP * 0.25) * CFrame.Angles(0, st.spin + 0.4, 0)
			wire.Size = Vector3.new(0.15, 0.2, math.max(0.2, 10 * st.g))
			return t < L - 0.1
		end, L)
		S.anim(0.3, function(a)
			st.g = S.ease.back(a)
		end)
		S.say(u.model, "TRE FRECCETTE!", c, 0.7)
		-- tre freccette: ogni punto si accende 0,6 s prima
		for n = 1, 3 do
			local t0 = 0.3 + (n - 1) * 0.55
			G.after(t0, function()
				if not u.alive then
					return
				end
				local a = n * 2.1
				local Q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * SHOTS[n][1]
				S.warn(Q, 2.2, 0.6, c)
				local shaft = S.part({ shape = "Cylinder", size = Vector3.new(3.2, 0.35, 0.35), color = SHAFT, mat = "Metal", life = 2.4 })
				local tip = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1, 0.5), color = SHAFT, mat = "Metal", life = 2.4 })
				local fl = S.part({ size = Vector3.new(1.4, 1.4, 0.12), color = (n == 3) and c1 or c, life = 2.4 })
				local fl2 = S.part({ size = Vector3.new(0.12, 1.4, 1.4), color = (n == 3) and c1 or c, life = 2.4 })
				local function put(y)
					local base = CFrame.new(Q + UP * y) * CFrame.Angles(0, a, 0)
					shaft.CFrame = base * CFrame.new(0, 2.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
					tip.CFrame = base * CFrame.new(0, 0.2, 0) * CFrame.Angles(math.pi, 0, 0)
					fl.CFrame = base * CFrame.new(0, 3.4, 0)
					fl2.CFrame = base * CFrame.new(0, 3.4, 0)
				end
				put(30)
				S.anim(0.6, function(x)
					put(30 - 30 * x * x)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 6, { tx = SHOTS[n][2], c = (n == 3) and c1 or c, size = 0.9 + n * 0.12 })
					S.fx("thud", { pos = Q, r = 2.5 })
					if n == 3 then
						S.flash(Q, c1, 6)
						S.show("ring", Q + UP * 0.4, { c = c1, r = 5, dur = 0.5 })
						S.hit(u, Q, 2.4, 8 * k, { knock = 6, up = 8, stun = 0.8, fx = item.fx, bag = bag })
					else
						S.hit(u, Q, 2.4, 4 * k, { knock = 8, fx = item.fx, bag = bag })
					end
					G.after(0.9, function()
						S.fade(shaft, 0.3)
						S.fade(tip, 0.3)
						S.fade(fl, 0.3)
						S.fade(fl2, 0.3)
					end, "freccetta via")
				end)
			end, "bersaglio freccetta")
		end
		G.after(2.2, function()
			S.show("label", P + UP * 8, { tx = "150!", c = c, size = 1.3 })
			S.show("confetti", P + UP * 2, { c = c, c2 = c1, n = 14 })
			for i = 1, #discs do
				S.fade(discs[i], 0.6)
			end
			S.fade(wire, 0.6)
		end, "bersaglio fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			board(ps, item)
		end,
	}
end
