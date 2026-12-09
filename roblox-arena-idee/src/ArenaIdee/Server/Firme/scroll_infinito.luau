-- SCROLL SENZA FINE (stella O, trap): il telefono a terra che fa addormentare resta. In piu' sotto il nemico
-- si accende uno SCHERMO gigante steso per terra e ne escono dei post colorati che gli salgono attorno a
-- spirale, sempre nuovi, senza fine: "SCORRI... SCORRI..." (si incanta e rallenta). Poi dall'alto scende un
-- DITONE: "TIRA PER AGGIORNARE!". Lo schiaccia giu' (il cerchio e' l'avviso), tira, i post diventano la
-- rotellina che gira... e lo lascia andare di colpo: "AGGIORNATO!", e il nemico schizza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local SKIN = Color3.fromRGB(240, 195, 160)
	local POSTS = {
		Color3.fromRGB(255, 110, 120), Color3.fromRGB(120, 200, 255), Color3.fromRGB(255, 215, 90),
		Color3.fromRGB(150, 230, 140), Color3.fromRGB(200, 140, 255), Color3.fromRGB(255, 160, 80),
	}
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[2] or Color3.fromRGB(120, 200, 255)
			local c = G.fxColor(item.fx, cS)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.5
				local flat = CFrame.lookAt(P, P + d)
				local body = S.part({ size = Vector3.new(8, 0.3, 13), cf = flat * CFrame.new(0, 0.15, 0), color = item.colors[1] or BLACK, life = L })
				local glass = S.part({ size = Vector3.new(7, 0.1, 11.4), cf = flat * CFrame.new(0, 0.35, 0), color = cS, neon = true, transp = 0.5, life = L })
				local cards = {}
				for i = 1, N do
					cards[i] = S.part({ size = Vector3.new(2.4, 1.7, 0.15), color = POSTS[i], life = L })
				end
				local tip = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = SKIN, life = L })
				local fing = S.part({ shape = "Cylinder", size = Vector3.new(5, 2.2, 2.2), color = SKIN, life = L })
				local nail = S.part({ size = Vector3.new(1.3, 1.4, 0.2), color = Color3.fromRGB(255, 225, 220), life = L })
				local all = { body, glass, tip, fing, nail }
				-- fy = altezza del dito, fo = quanto ha tirato, m = 0 giostra / 1 rotellina
				local st = { fy = 30, fo = 0, m = 0, speed = 1, ang = 0 }
				local S0 = P + UP * 9
				local face = CFrame.lookAt(S0, S0 - d)
				S.loop(function(dt, t)
					if not tip.Parent then
						return false
					end
					st.ang = st.ang + dt * st.speed
					for i = 1, N do
						local a = st.ang * 1.6 + i * math.pi * 2 / N
						local y = 1 + ((st.ang * 1.5 + i) % 6)
						local orb = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 4.8 + UP * y
						local b = -st.ang * 4 + i * math.pi * 2 / N
						local sp = (face * CFrame.new(math.cos(b) * 1.8, math.sin(b) * 1.8, 0)).Position
						local p = orb:Lerp(sp, st.m)
						if st.m < 0.5 then
							cards[i].CFrame = CFrame.lookAt(p, Vector3.new(P.X, p.Y, P.Z))
						else
							cards[i].CFrame = CFrame.lookAt(p, p - d) * CFrame.Angles(0, 0, b)
						end
					end
					local T = P - d * st.fo + UP * (st.fy + 1.1)
					tip.CFrame = CFrame.new(T)
					fing.CFrame = CFrame.new(T + UP * 2.5) * CFrame.Angles(0, 0, math.pi / 2)
					nail.CFrame = CFrame.lookAt(T + UP * 0.7 - d * 1.05, T + UP * 0.7 - d * 2)
					return S.alive(rec)
				end, L)
				S.warn(P, 4.8, 0.6, c)
				S.show("screen", P + UP * 6, { tx = "SCORRI_SCORRI_ANCORA_UNO_E_POI_BASTA", c = cS, dur = 1.3 })
				S.say(P + UP * 9, "SCORRI... SCORRI...", cS, 1)
				S.anim(1.2, function(a)
					st.speed = 1 + 2.5 * a
				end)
				G.after(0.6, function()
					if S.alive(rec) and u.alive then
						S.hit(u, P, 4.8, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						S.show("glyphs", P + UP * 5, { tx = "zZ", c = cS, mode = "rise", n = 4 })
					end
				end, "scroll incanta")
				S.seq({
					{ 1.2, function()
						S.show("label", P + UP * 13, { tx = "TIRA PER AGGIORNARE!", c = SKIN, size = 1 })
						S.warn(P, 3.6, 0.7, c)
						S.anim(0.7, function(a)
							st.fy = 30 - 27.6 * S.ease.inOut(a)
						end)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PRESS!", c = SKIN, size = 0.9 })
						S.hit(u, P, 3.6, 4 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = rec })
						S.warn(P, 4.6, 0.75, c)
						S.anim(0.3, function(a)
							st.m = a
						end)
						S.anim(0.55, function(a)
							st.fo = 3 * S.ease.out(a)
						end)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.fy = 2.4 + 26 * a
						end)
						S.show("label", P + UP * 8, { tx = "AGGIORNATO!", c = c, size = 1.4 })
						S.show("ring", P + UP * 0.5, { c = cS, r = 5, n = 2, dur = 0.4 })
						S.hit(u, P, 4.6, 7 * k, { knock = 8, up = 26, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						for i = 1, #all do
							S.fade(all[i], 0.4)
						end
						for i = 1, N do
							S.fade(cards[i], 0.4)
						end
					end },
				})
			end, "scroll_infinito")
		end,
	}
end
