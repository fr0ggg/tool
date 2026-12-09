-- PIATTAFORMA MOBILE (stella M, costruzione): la tua piattaforma di mattoni resta. In piu' attraverso il
-- nemico si accende un BINARIO di lucine (l'avviso) e ci arriva sopra una seconda piattaforma, quella
-- che va avanti e indietro da sola come nei livelli dei giochi: "TRRRR!" passa sul nemico, sbatte in fondo
-- "TONK!", torna indietro piu' veloce e lo riprende. Alla fine si ferma: "CAPOLINEA!" e si sbriciola in cubetti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(150, 95, 50)
	local YELLOW = Color3.fromRGB(255, 210, 40)
	local GREY = Color3.fromRGB(90, 90, 100)
	local HALF = 9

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
			local cB = item.colors[1] or BROWN
			local cY = item.colors[2] or YELLOW
			local c = G.fxColor(item.fx, cY)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A, Bp = P - side * HALF, P + side * HALF
				local L = 3.3
				S.part({ size = Vector3.new(0.4, 0.1, HALF * 2 + 4), color = c, neon = true, transp = 0.4, cf = CFrame.lookAt(P + UP * 0.06, P + UP * 0.06 + side), life = L })
				for i = -2, 2 do
					local dot = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cY, neon = true, transp = 1, cf = CFrame.new(P + side * (i * HALF / 2) + UP * 0.3), life = L })
					G.after(0.1 * (i + 3), function()
						dot.Transparency = 0
					end, "piattaforma_mobile lucina")
				end
				S.warn(P, 3, 0.95, c)
				local slab = S.part({ size = Vector3.new(4, 1.2, 5), color = cB, mat = "Brick", life = L })
				local band = S.part({ size = Vector3.new(4.1, 0.3, 5.1), color = cY, neon = true, life = L })
				local gears = {}
				for i = 1, 2 do
					gears[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4, 1.4), color = GREY, mat = "Metal", life = L })
				end
				local st = { pos = A - side * 3, spin = 0 }
				S.loop(function(dt)
					if not slab.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.pos + UP * 1.8, st.pos + UP * 1.8 + d)
					slab.CFrame = cf
					band.CFrame = cf * CFrame.new(0, 0.45, 0)
					st.spin = st.spin + (dt or 0.03) * 12
					for i = 1, 2 do
						gears[i].CFrame = cf * CFrame.new(0, -1, (i == 1) and 1.5 or -1.5) * CFrame.Angles(st.spin, 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.say(slab, "IN ARRIVO...", cY, 0.6)
				-- una corsa sul binario: colpisce chi c'e' sopra, una volta per passaggio
				local function run(from, to, t, dmg, tx, done)
					local seen = {}
					local prev = from
					S.say(slab, "TRRRR!", cY, 0.4)
					S.anim(t, function(a)
						st.pos = from:Lerp(to, a)
						if u.alive then
							S.sweep(u, prev + UP * 1.8, st.pos + UP * 1.8, 2.6, dmg * k, { knock = 22, up = 6, fx = item.fx, bag = rec }, seen)
						end
						prev = st.pos
					end, function()
						S.show("label", to + UP * 5, { tx = tx, c = c, size = 1 })
						S.shake(to, 0.3)
						if done then
							done()
						end
					end)
				end
				S.anim(0.3, function(a)
					st.pos = (A - side * 3):Lerp(A, a)
				end)
				G.after(0.95, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					run(A, Bp, 0.65, 8, "TONK!", function()
						S.warn(P, 3, 0.5, c)
						G.after(0.5, function()
							if S.alive(rec) and u.alive then
								run(Bp, A, 0.45, 10, "CAPOLINEA!", function()
									S.show("props", A + UP * 2, { c = cB, n = 8, mode = "cube" })
									S.fade(slab, 0.3)
									S.fade(band, 0.3)
									S.fade(gears[1], 0.3)
									S.fade(gears[2], 0.3)
								end)
							end
						end, "piattaforma_mobile ritorno")
					end)
				end, "piattaforma_mobile corsa")
			end, "piattaforma_mobile")
		end,
	}
end
