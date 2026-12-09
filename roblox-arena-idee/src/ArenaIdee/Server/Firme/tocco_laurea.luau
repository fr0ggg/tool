-- TOCCO (stella P, throw): il cappello da laureato lanciato che ricade di spigolo resta. In piu' sopra il
-- nemico si ferma un TOCCO GIGANTE che gira piano, con la sua nappa d'oro appesa al cordino. Come alla
-- cerimonia, la nappa si sposta "DA DESTRA..." (tirata tutta da una parte, il cerchio e' l'avviso)
-- "...A SINISTRA!": parte come un pendolo e gli passa addosso. Poi il tocco scende e gira come una giostra
-- sempre piu' in fretta: la nappa vola in orizzontale e spazza tutto il giro, "GIRO DI FESTA!". Alla fine
-- il tocco schizza in cielo come al lancio dei laureati, tra i fuochi d'artificio: "AUGURI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local CORD = 6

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BLACK
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, cG)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.5
				local board = S.part({ size = Vector3.new(4.6, 0.35, 4.6), color = cB, life = L })
				local cap = S.part({ shape = "Ball", size = Vector3.new(3, 1.6, 3), color = cB, life = L })
				local button = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cG, life = L })
				local cord = S.part({ size = Vector3.new(0.18, 0.18, CORD), color = cG, life = L })
				local pom = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cG, neon = true, life = L })
				local st = { pos = G.pos(u) + UP * 4, spin = 0, rate = 1.5, phi = 0, len = CORD, whirl = false }
				S.loop(function(dt, t)
					if not board.Parent then
						return false
					end
					st.spin = st.spin + dt * st.rate
					local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
					board.CFrame = cf
					cap.CFrame = cf * CFrame.new(0, -0.7, 0)
					button.CFrame = cf * CFrame.new(0, 0.3, 0)
					local A = st.pos + UP * 0.4
					local sw = side
					if st.whirl then
						sw = CFrame.Angles(0, st.spin, 0):VectorToWorldSpace(side)
					end
					local tip = A + (sw * math.sin(st.phi) - UP * math.cos(st.phi)) * st.len
					cord.Size = Vector3.new(0.18, 0.18, st.len)
					cord.CFrame = CFrame.lookAt((A + tip) / 2, tip)
					pom.CFrame = CFrame.new(tip)
					return true
				end, L)
				-- vola sopra il nemico
				local from = st.pos
				S.anim(0.35, function(a)
					st.pos = from:Lerp(P + UP * 9, S.ease.out(a))
				end)
				S.seq({
					{ 0.4, function()
						S.say(P + UP * 11, "DA DESTRA...", cG, 0.6)
						S.warn(P, 3, 0.75, c)
						S.anim(0.4, function(a)
							st.phi = math.rad(75) * S.ease.out(a)
						end)
					end },
					{ 0.95, function()
						S.anim(0.3, function(a)
							st.phi = math.rad(75) * (1 - 2 * a)
						end)
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "...A SINISTRA!", c = cG, size = 1 })
						S.hit(u, P, 3, 5 * k, { knock = 22, fx = item.fx, bag = rec })
						S.warn(P, 3.6, 0.65, c)
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- giostra: scende, accelera e la nappa si alza in orizzontale
						st.whirl = true
						S.say(P + UP * 9, "GIRO DI FESTA!", cG, 0.8)
						S.warn(P, 6, 0.85, c)
						local y0 = st.pos
						local p0 = st.phi
						S.anim(0.7, function(a)
							st.pos = y0:Lerp(P + UP * 3.6, S.ease.out(a))
							st.rate = 1.5 + 11 * a
							st.phi = p0 + (math.rad(84) - p0) * a
							st.len = CORD - 0.6 * a
						end)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "WHOOSH!", c = cG, size = 1.3 })
						S.show("ring", P + UP * 3, { c = cG, r = 6, n = 2 })
						S.hit(u, P, 6, 8 * k, { knock = 20, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 2.45, function()
						local y0 = st.pos
						S.anim(0.35, function(a)
							st.pos = y0 + UP * 20 * a * a
							st.phi = math.rad(84) * (1 - a)
						end)
						S.show("firework", P + UP * 6, { c = cG, c2 = Color3.fromRGB(255, 255, 255), n = 4 })
						S.show("label", P + UP * 9, { tx = "AUGURI!", c = cG, size = 1.2 })
					end },
					{ 2.8, function()
						S.fade(board, 0.4)
						S.fade(cap, 0.4)
						S.fade(button, 0.4)
						S.fade(cord, 0.4)
						S.fade(pom, 0.4)
					end },
				})
			end, "tocco_laurea")
		end,
	}
end
