-- TITOLI DI CODA (stella M, strike): l'onda dei titoli che si porta via tutti resta. In piu' sotto il
-- nemico si stende uno SCHERMO NERO per terra e sopra ci scorrono righe di titoli bianchi, una dopo
-- l'altra, come un nastro trasportatore ("REGIA... MUSICHE... CATERING..."): spingono via chi ci sta
-- sopra. Quando lo schermo sembra spento e tutti se ne vanno... "ASPETTA! SCENA DOPO I TITOLI!": l'ultima
-- riga schizza su da terra proprio sotto il nemico e lo lancia per aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NAMES = { "REGIA", "MUSICHE", "CATERING", "CONTROFIGURE" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cBk = item.colors[1] or Color3.fromRGB(15, 15, 18)
			local cW = item.colors[2] or Color3.fromRGB(245, 245, 245)
			local c = G.fxColor(item.fx, cW)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 4
				local M = 8
				local screen = S.part({ size = Vector3.new(9, 0.15, M * 2 + 2), color = cBk, life = L, cf = CFrame.lookAt(P + UP * 0.08, P + UP * 0.08 + d) })
				S.fx("build", { c = cW, pos = P, r = 5 })
				S.say(P + UP * 5, "FINE.", cW, 0.6)
				S.warn(P, 4.5, 0.8, c)
				-- righe che scorrono dal fondo verso il nemico e oltre (in direzione di chi guarda)
				for i = 1, #NAMES do
					G.after(0.8 + (i - 1) * 0.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local row = S.part({ size = Vector3.new(6 - (i % 2) * 2, 0.5, 0.8), color = cW, neon = true, life = 1.2 })
						local last = P + d * M
						local seen = {}
						S.say(row, NAMES[i] .. "...", cW, 0.5)
						S.anim(0.9, function(a)
							local p = (P + d * M):Lerp(P - d * M, a)
							if row.Parent then
								row.CFrame = CFrame.lookAt(p + UP * 0.4, p + UP * 0.4 + d)
							end
							if S.alive(rec) and u.alive then
								S.sweep(u, last + UP, p + UP, 2.5, 3 * k, { knock = 16, fx = item.fx, bag = rec }, seen)
							end
							last = p
						end, function()
							S.remove(row)
						end)
					end, "titoli riga")
				end
				-- scena dopo i titoli
				G.after(2.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local Q = S.ground(e and e.alive and G.pos(e) or P)
					S.show("label", Q + UP * 7, { tx = "ASPETTA!", c = cW, size = 1.1 })
					S.say(screen, "SCENA DOPO I TITOLI!", cW, 0.9)
					S.warn(Q, 3, 0.7, c)
					local bar = S.part({ size = Vector3.new(5, 0.6, 1.2), color = cW, neon = true, life = 1.6, cf = CFrame.lookAt(Q + UP * -1, Q + UP * -1 + d) })
					G.after(0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							if bar.Parent then
								bar.CFrame = CFrame.lookAt(Q + UP * (-1 + a * 5), Q + UP * (-1 + a * 5) + d)
							end
						end)
						S.show("label", Q + UP * 9, { tx = "FINE (DAVVERO)", c = cW, size = 1 })
						S.show("sparkle", Q + UP * 2, { c = cW, n = 10 })
						S.hit(u, Q, 3, 9 * k, { knock = 6, up = 30, stun = 0.6, fx = item.fx, bag = rec })
						S.fade(bar, 0.6)
						S.fade(screen, 0.6)
					end, "titoli dopo")
				end, "titoli ultima")
			end, "titoli di coda")
		end,
	}
end
