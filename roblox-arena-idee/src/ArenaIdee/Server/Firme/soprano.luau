-- SOPRANO (stella R, force): l'acuto che scaraventa via tutti resta. Al primo colpo (poi ogni 6 secondi)
-- la cantante attacca la scala, "A-A-A-A-A-AH!", e la sua voce diventa un NASTRO rosso e oro che si avvolge
-- a chiocciola attorno al nemico: a ogni nota spunta un gradino nuovo, "DO! RE! MI!...", e lui deve
-- saltellare su per la scala (il cerchio e' l'avviso). In cima l'acuto "IIIIIH!"... finche' lei resta senza
-- fiato, "...FIATO!": i gradini si sciolgono in uno scivolo a spirale e lui scende girando tutto confuso,
-- "WHEEEE!". Lei sorride tra le rose: "GRAZIE, GRAZIE!" e "BRAVA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(190, 30, 55)
	local GOLD = Color3.fromRGB(245, 200, 80)
	local NOTES = { "DO!", "RE!", "MI!", "FA!", "SOL!", "LA!" }
	local N = 6

	local function aria(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local L = 3.3
		local steps = {}
		for i = 1, N do
			steps[i] = S.part({ size = Vector3.new(3, 0.35, 1.6), color = (i % 2 == 1) and cR or cG, neon = true, transp = 1, life = L })
		end
		-- shown[i]: gradino comparso (0..1); slide: la scala diventa scivolo; spin: giro della chiocciola
		local st = { shown = {}, slide = 0, spin = 0 }
		for i = 1, N do
			st.shown[i] = 0
		end
		S.loop(function(dt, t)
			if not steps[1].Parent then
				return false
			end
			st.spin = st.spin + dt * (0.6 + 9 * st.slide)
			for i = 1, N do
				local a = st.spin + i * math.pi / 3
				local h = (0.4 + i * 0.9) * (1 - 0.8 * st.slide) * st.shown[i]
				local r = 2.6 + 1.2 * st.slide
				local pos = P + Vector3.new(math.cos(a), 0, math.sin(a)) * r + UP * h
				local tang = Vector3.new(-math.sin(a), 0, math.cos(a))
				steps[i].CFrame = CFrame.lookAt(pos, pos + tang) * CFrame.Angles(-0.45 * st.slide, 0, 0)
				steps[i].Transparency = 1 - 0.8 * st.shown[i]
			end
			return u.alive
		end, L)
		S.say(u.model, "A-A-A-A-A-AH!", cG, 0.9)
		S.show("ring", G.pos(u) + UP * 3, { c = cG, r = 3 })
		S.warn(P, 4, 1.6, c)
		for i = 1, N do
			G.after(0.4 + (i - 1) * 0.22, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.shown[i] = a
				end)
				S.show("label", P + UP * (2 + i), { tx = NOTES[i], c = (i % 2 == 1) and cR or cG, size = 0.5 + i * 0.08 })
				if i % 2 == 0 then
					S.hit(u, P, 4, 1.5 * k, { knock = 0, up = 8 + i * 1.5, fx = item.fx, bag = bag })
				end
			end, "soprano gradino")
		end
		S.seq({
			{ 1.55, function()
				if not u.alive then
					return
				end
				-- il nastro segue il nemico se si e' spostato, poi l'avviso blocca il punto
				if e.alive and (G.pos(e) - P).Magnitude < 25 then
					P = S.ground(G.pos(e))
				end
				S.say(u.model, "IIIIIH!", cR, 0.6)
				S.show("meter", G.pos(u) + UP * 6, { tx = "FIATO", c = cR, dur = 0.6 })
				S.show("sparkle", P + UP * 6, { c = cG, n = 8 })
				S.warn(P, 5, 0.75, c)
			end },
			{ 2.05, function()
				S.say(u.model, "...FIATO!", cR, 0.6)
				S.anim(0.3, function(a)
					st.slide = S.ease.inOut(a)
				end)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "WHEEEE!", c = cG, size = 1.4 })
				S.fx("vortex", { c = c, pos = P, r = 5, time = 0.5 })
				local n, list = S.hit(u, P, 5, 7 * k, { knock = 16, up = 6, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "confuse", 1.2)
				end
			end },
			{ 2.65, function()
				for i = 1, N do
					S.fade(steps[i], 0.4)
				end
				if u.alive then
					S.say(u.model, "GRAZIE, GRAZIE!", cR, 0.7)
					S.show("confetti", G.pos(u) + UP * 4, { c = cR, c2 = Color3.fromRGB(255, 255, 255), n = 12 })
					S.show("label", G.pos(u) + UP * 7, { tx = "BRAVA!", c = cG, size = 1 })
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.acutoT or 0) then
				return
			end
			w.acutoT = G.now() + 6
			G.after(0.1, function()
				aria(ps, item, w)
			end, "soprano")
		end,
	}
end
