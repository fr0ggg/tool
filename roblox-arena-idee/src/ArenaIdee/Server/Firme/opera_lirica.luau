-- OPERA LIRICA (stella P, beam): l'acuto che stordisce resta. Al primo colpo e poi ogni quarto sul nemico
-- scende la CORONA, il segno della musica che vuol dire "tieni la nota quanto vuoi": un grande arco d'oro
-- col suo puntino (il cerchio e' l'avviso). Quando si posa lo tiene fermo li' sotto, "TIENI LA NOTA!",
-- mentre tu canti "AAAAAAH..." e la barra del FIATO si svuota. Finito il fiato, "...FIUUU!", l'arco gli
-- si chiude addosso e il puntino gli rimbalza in testa: "DA CAPO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local WINE = Color3.fromRGB(130, 20, 45)
	local N = 7

	local function sing(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.operaT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WINE
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.9, 0.7, 2.1), color = cG, neon = true, life = L })
		end
		local dot = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cW, life = L })
		-- st.y = altezza dell'arco, st.r = quanto e' aperto, st.dot = altezza del puntino
		local st = { y = 16, r = 4, dot = 0, glow = 0 }
		local face = CFrame.lookAt(Vector3.new(), d)
		S.loop(function(dt, t)
			if not dot.Parent then
				return false
			end
			local base = CFrame.new(P + UP * st.y) * face
			local r = st.r * (1 + st.glow * math.sin(t * 20) * 0.04)
			for i = 1, N do
				local ang = math.pi * (i - 1) / (N - 1)
				local x = math.cos(ang) * r
				local y = math.sin(ang) * r
				segs[i].CFrame = base * CFrame.new(x, y, 0) * CFrame.Angles(0, 0, ang + math.pi / 2) * CFrame.Angles(0, math.pi / 2, 0)
			end
			dot.CFrame = base * CFrame.new(0, 1 + st.dot, 0)
			return true
		end, L)
		S.warn(P, 4, 0.6, c)
		S.anim(0.6, function(a)
			st.y = 16 * (1 - a * a)
		end)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TIENI LA NOTA!", c = cG, size = 1 })
				S.fx("thud", { pos = P, r = 4 })
				S.hit(u, P, 4, 3 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = bag })
				S.say(u.model, "AAAAAAAH...", cW, 1.2)
				S.show("meter", u, { tx = "FIATO", c = cG, dur = 1.3 })
				st.glow = 1
				S.anim(1.2, function(a)
					st.dot = math.sin(a * math.pi * 3) * 0.8 + 1.5
				end)
			end },
			{ 1.3, function()
				if u.alive then
					S.warn(P, 4.5, 0.8, c)
					S.show("glyphs", P + UP * 5, { tx = "♪", c = cG, n = 6, mode = "orbit" })
				end
			end },
			{ 1.9, function()
				S.say(u.model, "...FIUUU!", Color3.new(1, 1, 1), 0.6)
				st.glow = 0
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.r = 4 * (1 - 0.75 * a)
					st.dot = 1.5 - 2 * a
				end)
				S.show("label", P + UP * 8, { tx = "DA CAPO!", c = cW, size = 1.4 })
				S.show("ring", P + UP, { c = cG, c2 = cW, r = 8 })
				S.show("sparkle", P + UP * 3, { c = cG, n = 10 })
				local _, list = S.hit(u, P, 4.5, 9 * k, { knock = 10, up = 12, stun = 0.6, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.show("glyphs", list[i].u, { tx = "*", c = cG, n = 5, mode = "orbit" })
				end
			end },
			{ 2.5, function()
				for i = 1, N do
					S.fade(segs[i], 0.4)
				end
				S.fade(dot, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.operaT or 0) then
				return
			end
			G.after(0.1, function()
				sing(ps, item, w)
			end, "opera_lirica")
		end,
	}
end
