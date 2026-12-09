-- ATTRITO (stella L, aura): le scintille che scottano chi ti tocca restano. In piu' sopra il nemico scende un
-- palloncino gigante che gli strofina la testa avanti e indietro: "SQUIIIK! SQUIIIK!". A ogni strofinata
-- crepitano scintille e i capelli gli si rizzano in testa, sempre piu' dritti (il cerchio e' l'avviso).
-- Quando e' carico fino in cima: "ZAP!", scarica tutto in un colpo, poi vola via sgonfiandosi: "PFFFT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local YELLOW = Color3.fromRGB(255, 230, 90)
	local HAIR = { Color3.fromRGB(255, 120, 200), Color3.fromRGB(120, 200, 255), Color3.fromRGB(255, 230, 90),
		Color3.fromRGB(140, 240, 140), Color3.fromRGB(255, 160, 80) }

	local function balloon(ps, item)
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
		local cB = item.colors[1] or ORANGE
		local c = G.fxColor(item.fx, item.colors[2] or YELLOW)
		local P = S.ground(G.pos(e))
		local R = 5
		local ball = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = cB, mat = "SmoothPlastic", life = 3.2 })
		local knot = S.part({ shape = "Wedge", size = Vector3.new(0.6, 0.6, 0.6), color = cB, life = 3.2 })
		local str = S.part({ size = Vector3.new(0.1, 3, 0.1), color = Color3.fromRGB(240, 240, 240), life = 3.2 })
		local hair = {}
		for i = 1, 5 do
			hair[i] = S.part({ size = Vector3.new(0.18, 0.2, 0.18), color = HAIR[i], neon = true, life = 3.2 })
		end
		local st = { x = 0, y = 14, s = 1, rise = 0, on = true, gone = false }
		S.loop(function(dt, t)
			if not (st.on and ball.Parent) then
				return false
			end
			local p = P + UP * (5.6 + st.y) + Vector3.new(st.x, 0, 0)
			ball.Size = Vector3.new(4, 4.6, 4) * st.s
			ball.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, st.x * 0.12)
			knot.CFrame = CFrame.new(p - UP * 2.4 * st.s) * CFrame.Angles(math.pi, 0, 0)
			str.CFrame = CFrame.new(p - UP * (2.4 * st.s + 1.5)) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.3)
			-- i capelli si rizzano a ventaglio
			for i = 1, 5 do
				local h = 0.2 + 2.2 * st.rise
				local a = (i - 3) * 0.32 * st.rise
				local base = P + UP * 4.2
				hair[i].Size = Vector3.new(0.18, h, 0.18)
				hair[i].CFrame = CFrame.new(base) * CFrame.Angles(0, i * 1.1, 0) * CFrame.Angles(a, 0, 0) * CFrame.new(0, h / 2, 0)
			end
			return t < 3.2
		end, 3.2)
		S.anim(0.35, function(a)
			st.y = 14 * (1 - S.ease.out(a))
		end)
		S.say(ball, "STROFINA STROFINA!", cB, 0.8)
		G.after(0.35, function()
			if not u.alive then
				return
			end
			S.warn(P, R, 1.25, c)
			S.show("meter", P + UP * 11, { tx = "CARICA", c = c, dur = 1.2 })
			-- avanti e indietro: ogni strofinata scintille e capelli piu' dritti
			S.anim(1.2, function(a)
				st.x = math.sin(a * math.pi * 6) * 1.8
				st.rise = a
			end)
			for i = 1, 3 do
				G.after(i * 0.38, function()
					if u.alive then
						S.show("sparkle", P + UP * 4.5, { c = c, n = 5 + i * 2 })
						S.say(P + UP * 9, "SQUIIIK!", c, 0.35)
					end
				end, "attrito strofina")
			end
		end, "attrito")
		S.seq({
			{ 1.0, function()
				if u.alive then
					S.hit(u, P, R, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				end
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "ZAP!", c = c, size = 1.4 })
				S.show("flash", P, { c = c, r = 12 })
				for i = 1, 4 do
					local a = i * math.pi / 2
					S.fx("bolt", { c = c, from = P + UP * 5.6, to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R })
				end
				local _, list = S.hit(u, P, R, 10 * k, { knock = 14, up = 6, stun = 0.8, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.show("glyphs", list[i].u, { tx = "!*", c = c, n = 6, mode = "burst" })
				end
			end },
			{ 1.9, function()
				S.say(ball, "PFFFT!", cB, 0.6)
				local x0 = st.x
				S.anim(1, function(a)
					st.s = 1 - 0.7 * a
					st.y = a * 16
					st.x = x0 + math.sin(a * 20) * 3
					st.rise = 1 - a
				end)
				S.fade(ball, 1.1)
				S.fade(knot, 1.1)
				S.fade(str, 1.1)
				for i = 1, 5 do
					S.fade(hair[i], 0.8)
				end
			end },
			{ 3.1, function()
				st.on = false
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			balloon(ps, item)
		end,
	}
end
