-- BARRA SPAZIATRICE (stella O, move): premi forte e voli altissimo, come sempre. Ma lo "spazio" che metti
-- tra le parole qui e' lo SPAZIO VERO: ai lati del nemico spuntano due parolone di pietra, "CIAO" e
-- "MONDO", che si allontanano e in mezzo il pavimento diventa cielo stellato. Lui galleggia senza peso,
-- un PIANETINO con l'anello gli gira attorno e "BONK!" lo centra (il cerchio avvisa). Poi le due parole
-- si richiudono di scatto: "SPAZIO CHIUSO!", e lui resta schiacciato in mezzo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(15, 15, 45)
	local STONE = Color3.fromRGB(205, 205, 210)

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cP = item.colors[1] or Color3.fromRGB(255, 170, 70)
			local c = G.fxColor(item.fx, Color3.fromRGB(150, 110, 255))
			local L = 3.2
			local wl = S.part({ size = Vector3.new(5, 3.4, 2.2), color = STONE, mat = "Slate", transp = 1, life = L })
			local wr = S.part({ size = Vector3.new(5, 3.4, 2.2), color = STONE, mat = "Slate", transp = 1, life = L })
			local sky = S.part({ size = Vector3.new(0.1, 1, 5), color = NIGHT, neon = true, transp = 1, life = L })
			local planet = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cP, transp = 1, life = L })
			local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3, 3), color = Color3.fromRGB(240, 220, 160), transp = 1, life = L })
			local st = { P = nil, s = nil, gap = 0.6, rise = -3.4, orb = nil, done = false }
			S.loop(function(dt, t)
				if st.done or not (wl.Parent and u.alive) then
					return false
				end
				if not st.P then
					return true
				end
				local P, s = st.P, st.s
				local y = UP * (1.7 + st.rise)
				wl.CFrame = S.face(P - s * (st.gap + 1.1) + y, s)
				wr.CFrame = S.face(P + s * (st.gap + 1.1) + y, s)
				local gw = math.max(0.1, st.gap * 2)
				sky.Size = Vector3.new(gw, 0.1, 5)
				sky.CFrame = S.face(P + UP * 0.06, s) * CFrame.Angles(0, math.pi / 2, 0)
				if st.orb then
					planet.CFrame = CFrame.new(st.orb)
					ring.CFrame = CFrame.new(st.orb) * CFrame.Angles(0.4, 0, math.pi / 2 + 0.3)
				end
				return true
			end, L)
			local P
			G.after(0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 55)
				P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				st.s = Vector3.new(-d.Z, 0, d.X)
				st.P = P
				wl.Transparency = 0
				wr.Transparency = 0
				sky.Transparency = 0.1
				S.say(wl, "CIAO", Color3.fromRGB(40, 40, 50), 2.4)
				S.say(wr, "MONDO", Color3.fromRGB(40, 40, 50), 2.4)
				S.anim(0.2, function(a)
					st.rise = -3.4 * (1 - a)
				end, function()
					S.anim(0.3, function(a)
						st.gap = 0.6 + 3.4 * S.ease.out(a)
					end)
				end)
				S.warn(P, 3.5, 0.75, c)
			end, "spazio parole")
			G.after(0.95, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 6, { tx = "UNO SPAZIO... VERO!", c = c, size = 0.9 })
				S.show("glyphs", P + UP * 2, { tx = "*+.", c = Color3.fromRGB(255, 255, 220), n = 10, mode = "up" })
				local _, list = S.hit(u, P, 3.5, 3 * k, { knock = 1, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "lift", 1.2)
				end
				-- il pianetino entra in orbita
				planet.Transparency = 0
				ring.Transparency = 0.2
				S.warn(P, 3, 0.65, cP)
				S.anim(0.65, function(a)
					local ang = a * math.pi * 3
					local r = 6 - 5.5 * a
					st.orb = P + UP * (2.5 + a) + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
				end)
			end, "spazio vuoto")
			G.after(1.6, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 6.5, { tx = "BONK!", c = cP, size = 1.2 })
				S.show("sparkle", P + UP * 3, { c = cP, n = 10 })
				S.hit(u, P, 3, 4 * k, { knock = 4, fx = item.fx, bag = bag })
				S.fly(planet, planet.Position, P + UP * 25 + st.s * 6, 0.6, 0)
				S.fade(planet, 0.6)
				S.fade(ring, 0.4)
				st.orb = nil
				S.warn(P, 3.8, 0.6, c)
			end, "spazio bonk")
			G.after(2.2, function()
				if not (u.alive and P) then
					return
				end
				S.anim(0.1, function(a)
					st.gap = 4 - 3.6 * a
				end)
				S.show("label", P + UP * 7, { tx = "SPAZIO CHIUSO!", c = STONE, size = 1.2 })
				S.fx("thud", { pos = P, r = 4 })
				S.shake(P, 0.6)
				S.hit(u, P, 3.8, 6 * k, { knock = 6, up = 8, stun = 0.6, fx = item.fx, bag = bag })
			end, "spazio chiuso")
			G.after(2.7, function()
				st.done = true
				S.fade(wl, 0.4)
				S.fade(wr, 0.4)
				S.fade(sky, 0.3)
			end, "spazio fine")
		end,
	}
end
