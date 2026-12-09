-- AGGIORNA PAGINA (stella O, buff): la vita che risale piano piano resta. In piu' sopra il nemico compare una
-- PAGINA gigante sospesa, con le righe di testo grigie. Una mano invisibile la tira giu', "TIRA PER
-- AGGIORNARE...", e sotto spunta la rotellina di pallini che gira sempre piu' veloce (il cerchio e' l'avviso):
-- la pagina scende fino a schiacciargli la testa, "SQUISH"... poi viene mollata di colpo, "SBOING!", schizza
-- in alto come un elastico e se lo porta in aria. "AGGIORNATO!" e piovono coriandoli di contenuti nuovi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(110, 190, 255)
	local PAGE = Color3.fromRGB(250, 250, 252)
	local LINE = Color3.fromRGB(170, 175, 185)

	local function refresh(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or SKY
		local c = G.fxColor(item.fx, cA)
		local L = 3.5
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local st = { y = 15, spin = 0, speed = 2, dots = 1 }
		local page = S.part({ size = Vector3.new(9, 0.5, 7), color = item.colors[2] or PAGE, life = L })
		local lines = {}
		for i = 1, 3 do
			lines[i] = S.part({ size = Vector3.new((i == 3) and 4 or 7, 0.55, 0.5), color = LINE, life = L })
		end
		local dots = {}
		for i = 1, 6 do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, transp = 1, life = L })
		end
		S.loop(function(dt, t)
			if not page.Parent then
				return false
			end
			st.spin = st.spin + dt * st.speed
			local base = S.face(P + UP * st.y, d)
			page.CFrame = base
			for i = 1, 3 do
				lines[i].CFrame = base * CFrame.new((i == 3) and -1.5 or 0, 0.05, -2.2 + (i - 1) * 1.8)
			end
			local wheel = S.face(P + UP * (st.y - 2.2), -d)
			for i = 1, 6 do
				local a = st.spin + i * math.pi / 3.6
				dots[i].CFrame = wheel * CFrame.new(math.cos(a) * 1.2, math.sin(a) * 1.2, 0)
				if st.dots > 0 then
					dots[i].Transparency = 1 - (i / 6) * st.dots
				end
			end
			return true
		end, L)
		S.show("label", P + UP * 18, { tx = "TIRA PER AGGIORNARE...", c = cA, size = 0.9 })
		S.warn(P, 4.5, 1.2, c)
		-- la pagina scende piano e la rotellina accelera
		S.anim(1.1, function(a)
			st.y = 15 - 9 * S.ease.inOut(a)
			st.speed = 2 + 14 * a
		end)
		S.seq({
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.y = 6 - 1.8 * a
				end)
				S.say(P + UP * 7, "SQUISH", PAGE, 0.5)
				S.hit(u, P, 4.5, 4 * k, { knock = 0, slow = 1, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.6, c)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				st.dots = 0
				for i = 1, 6 do
					S.fade(dots[i], 0.2)
				end
				S.anim(0.6, function(a)
					st.y = 4.2 + 12 * S.ease.elastic(a)
				end)
				S.show("label", P + UP * 9, { tx = "SBOING!", c = c, size = 1.3 })
				S.hit(u, P, 4.5, 9 * k, { knock = 6, up = 28, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				S.show("label", P + UP * 14, { tx = "AGGIORNATO!", c = cA, size = 1.2 })
				S.show("confetti", P + UP * 15, { c = cA, c2 = PAGE, n = 20 })
			end },
			{ 3.0, function()
				S.fade(page, 0.4)
				for i = 1, 3 do
					S.fade(lines[i], 0.4)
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
			G.after(0.15, function()
				refresh(ps, item)
			end, "aggiorna_pagina")
		end,
	}
end
