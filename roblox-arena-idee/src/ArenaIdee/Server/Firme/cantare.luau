-- CANTARE (stella T, shoot): canti cosi' forte che le note diventano proiettili, come sempre. Al primo colpo e
-- poi ogni quarto attacchi il TORMENTONE: "TIRULLI-TIRULLA'!". Quattro note giganti volano sul nemico e gli
-- girano attorno alla testa senza smettere (il cerchio e' l'avviso): "NON MI ESCE DALLA TESTA!". Lui resta
-- confuso mentre il ritornello ricomincia, sempre piu' forte e veloce, le note si stringono e si gonfiano...
-- finche' "BASTAAA!": scoppiano tutte insieme in un'onda di musica che lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 90, 170)
	local CYAN = Color3.fromRGB(70, 220, 255)
	local YEL = Color3.fromRGB(255, 225, 70)

	local function jingle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cols = { item.colors[1] or PINK, CYAN, YEL, item.colors[2] or PINK }
		local c = G.fxColor(item.fx, PINK)
		local P = S.ground(G.pos(e))
		local L = 2.9
		local notes = {}
		for i = 1, 4 do
			local head = S.part({ shape = "Ball", size = Vector3.new(1, 0.8, 1), color = cols[i], neon = true, life = L })
			local stem = S.part({ size = Vector3.new(0.18, 1.6, 0.18), color = cols[i], neon = true, life = L })
			notes[i] = { head = head, stem = stem }
		end
		local st = { a = 0, spin = 2.5, R = 3.4, s = 1, home = 1 }
		S.loop(function(dt)
			if not (u.alive and notes[1].head.Parent) then
				return false
			end
			st.a = st.a + dt * st.spin
			local mouth = G.pos(u) + UP * 1.5
			for i = 1, 4 do
				local ang = st.a + (i - 1) * math.pi / 2
				local orbit = P + UP * (4.2 + math.sin(st.a * 2 + i) * 0.5) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * st.R
				local p = orbit:Lerp(mouth, st.home)
				local n = notes[i]
				n.head.Size = Vector3.new(1, 0.8, 1) * st.s
				n.head.CFrame = CFrame.new(p)
				n.stem.Size = Vector3.new(0.18, 1.6, 0.18) * st.s
				n.stem.CFrame = CFrame.new(p + Vector3.new(0.42, 0.75, 0) * st.s)
			end
			return true
		end, L)
		S.show("bubble", u, { tx = "TIRULLI-TIRULLA'!", c = cols[1] })
		S.warn(P, 4, 1.1, c)
		-- le note volano dalla bocca alla testa del nemico
		S.anim(0.5, function(a)
			st.home = 1 - S.ease.out(a)
		end)
		S.seq({
			{ 0.55, function()
				S.say(P + UP * 7, "NON MI ESCE DALLA TESTA!", cols[2], 0.9)
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TIRULLI!", c = cols[3], size = 0.9 })
				local n, list = S.hit(u, P, 4, 2 * k, { knock = 0, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5)
				end
				S.warn(P, 4.5, 1, c)
				-- il ritornello ricomincia: piu' veloce, piu' vicino, piu' forte
				S.anim(0.95, function(a)
					st.spin = 2.5 + a * 9
					st.R = 3.4 - a * 1.6
					st.s = 1 + a * 0.9
				end)
			end },
			{ 1.6, function()
				S.show("label", P + UP * 7, { tx = "TIRULLA'!", c = cols[1], size = 1 })
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "BASTAAA!", c = c, size = 1.4 })
				S.show("ring", P + UP * 3, { c = cols[2], r = 6 })
				S.show("glyphs", P + UP * 4, { tx = "LA", c = cols[3], n = 6 })
				S.fx("pulse", { c = c, pos = P + UP * 2, r = 6 })
				for i = 1, 4 do
					S.fx("pop", { c = cols[i], pos = notes[i].head.Position, r = 1.5 })
					S.remove(notes[i].head)
					S.remove(notes[i].stem)
				end
				S.hit(u, P, 4.5, 7 * k, { knock = 22, up = 6, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			jingle(ps, item, w)
		end,
	}
end
