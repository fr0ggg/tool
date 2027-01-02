-- LIUTO (stella R, shoot): la ballata cortese che fa innamorare i nemici resta. Al primo colpo (poi ogni 6
-- secondi) la ROSA intagliata nella buca del liuto si stacca, vola come un piattino di pizzo e si posa per
-- terra sotto il nemico, girando piano (il cerchio e' l'avviso). Tu canti la ballata, strofa per strofa,
-- "O TU CHE CORRI SENZA RIPOSO...", "...FERMATI UN POCO, FAI IL GRAZIOSO!", e i cuoricini gli girano attorno
-- finche' resta incantato. All'ultimo verso il pizzo FIORISCE in una rosa vera che si apre e lo lancia via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(215, 170, 110)
	local DARK = Color3.fromRGB(90, 55, 30)
	local ROSE = Color3.fromRGB(235, 60, 100)
	local PINK = Color3.fromRGB(255, 150, 190)
	local NP = 6

	local function ballad(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, ROSE)
		local P = S.ground(G.pos(e))
		local L = 3.3
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5, 5), color = cW, mat = "Wood", life = L })
		local lace = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 3.4, 3.4), color = cD, mat = "Wood", life = L })
		local petals, hearts = {}, {}
		for i = 1, NP do
			petals[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 0.5, 1.8), color = ROSE, transp = 1, life = L })
		end
		for i = 1, 4 do
			hearts[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = PINK, neon = true, transp = 1, life = L })
		end
		-- pos: dove sta la rosetta; spin: giro del pizzo; hr: raggio dei cuori; open: petali che si aprono
		local st = { pos = G.pos(u) + UP * 3, spin = 0, hr = 6, open = 0, bloom = false }
		S.loop(function(dt, t)
			if not disc.Parent then
				return false
			end
			st.spin = st.spin + dt * (1.5 + 6 * st.open)
			local C = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
			disc.CFrame = C * CFrame.Angles(0, 0, math.pi / 2)
			lace.CFrame = C * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, NP do
				local a = i * math.pi * 2 / NP
				-- ogni petalo e' incernierato sul bordo e si alza verso l'esterno
				local tilt = (math.pi / 2) * (1 - st.open) * 0.9 + 0.2
				petals[i].CFrame = C * CFrame.Angles(0, a, 0) * CFrame.new(2.2, 0, 0) * CFrame.Angles(0, 0, tilt) * CFrame.new(1.2, 0, 0)
			end
			for i = 1, 4 do
				local a = t * 3 + i * math.pi / 2
				hearts[i].CFrame = CFrame.new(P + UP * (2.5 + math.sin(t * 5 + i) * 0.4) + Vector3.new(math.cos(a), 0, math.sin(a)) * st.hr)
			end
			return u.alive
		end, L)
		local from = st.pos
		S.say(u.model, "UNA SERENATA... STONATA!", PINK, 0.7)
		S.anim(0.45, function(a)
			st.pos = from:Lerp(P + UP * 0.2, a) + UP * math.sin(a * math.pi) * 4
		end)
		S.seq({
			{ 0.45, function()
				S.warn(P, 4, 0.6, c)
				S.show("bubble", G.pos(u) + UP * 3, { tx = "O TU CHE CORRI SENZA RIPOSO...", c = PINK, dur = 1 })
				for i = 1, 4 do
					hearts[i].Transparency = 0.1
				end
				S.anim(0.6, function(a)
					st.hr = 6 - 3 * a
				end)
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				S.show("bubble", G.pos(u) + UP * 3, { tx = "...FERMATI UN POCO, FAI IL GRAZIOSO!", c = PINK, dur = 1 })
				S.show("glyphs", P + UP * 4, { tx = "<3", c = PINK, n = 4, mode = "rise" })
				local n, list = S.hit(u, P, 4, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "charm", 1.6)
				end
				S.warn(P, 4, 0.9, c)
				S.anim(0.8, function(a)
					st.hr = 3 - 1.8 * a
				end)
			end },
			{ 1.6, function()
				S.say(P + UP * 7, "...E ORA SBOCCIA!", ROSE, 0.6)
				for i = 1, NP do
					petals[i].Transparency = 0
				end
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.open = S.ease.back(a)
				end)
				for i = 1, 4 do
					S.remove(hearts[i])
				end
				S.show("label", P + UP * 7, { tx = "FIORISCE!", c = ROSE, size = 1.4 })
				S.show("confetti", P + UP * 3, { c = ROSE, c2 = PINK, n = 14 })
				S.fx("pop", { c = c, pos = P + UP, r = 4.5 })
				S.hit(u, P, 4.5, 6 * k, { knock = 10, up = 20, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				S.fade(disc, 0.4)
				S.fade(lace, 0.4)
				for i = 1, NP do
					S.fade(petals[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.rosaT or 0) then
				return
			end
			w.rosaT = G.now() + 6
			G.after(0.1, function()
				ballad(ps, item, w)
			end, "liuto")
		end,
	}
end
