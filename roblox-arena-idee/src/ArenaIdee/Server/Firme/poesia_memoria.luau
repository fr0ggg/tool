-- POESIA A MEMORIA (stella P, strike): l'onda di versi recitati tutta d'un fiato resta. In piu' reciti a
-- tempo e da terra si alza una fila di lettere-mattoncino che corre verso il nemico come un'onda, una per
-- verso ("TA-TA-TA-TAM!", la striscia si accende prima). Al terzo verso... vuoto di memoria: "EHM... COME
-- CONTINUAVA?" e sopra la tua testa girano i puntini. Poi "MI RICORDO!": un enorme punto esclamativo cade
-- dal cielo sul nemico (il cerchio avvisa) e si pianta per terra: "RIMA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NB = 5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or Color3.fromRGB(245, 236, 205)
			local cV = item.colors[2] or Color3.fromRGB(150, 80, 220)
			local c = G.fxColor(item.fx, cV)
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
				local A = S.ground(G.pos(u)) + d * 2.5
				local Bp = P + d * 5
				local len = (Bp - A).Magnitude
				local bricks = {}
				for i = 1, NB do
					bricks[i] = S.part({ size = Vector3.new(1.4, 1.8, 0.5), color = (i % 2 == 0) and cV or cP, life = 3.2, cf = CFrame.new(A - UP * 4) })
				end
				-- un verso: striscia d'avviso, poi l'onda di mattoncini
				local function verse(when, word, dmg)
					G.after(when - 0.55, function()
						if not S.alive(rec) then
							return
						end
						local m = (A + Bp) / 2 + UP * 0.12
						S.part({ size = Vector3.new(8, 0.1, len), color = c, neon = true, transp = 0.6, life = 0.6, cf = CFrame.lookAt(m, m + d) })
					end, "poesia avviso")
					G.after(when, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(A + UP * 4, word, cV, 0.5)
						local seen = {}
						local last = A
						S.anim(0.45, function(a)
							local p = A:Lerp(Bp, a)
							for i = 1, NB do
								local b = bricks[i]
								if b.Parent then
									local y = 0.9 + math.abs(math.sin(a * 9 + i * 0.8)) * 1.6
									b.CFrame = S.face(p + side * ((i - 3) * 1.6) + UP * y, d) * CFrame.Angles(math.sin(a * 12 + i) * 0.4, 0, 0)
								end
							end
							S.sweep(u, last, p, 4, dmg * k, { knock = 8, fx = item.fx, bag = rec }, seen)
							last = p
						end, function()
							for i = 1, NB do
								if bricks[i].Parent then
									bricks[i].CFrame = CFrame.new(A - UP * 4)
								end
							end
						end)
					end, "poesia verso")
				end
				verse(0.6, "TA-TA-TA-TAM!", 3)
				verse(1.15, "TA-TA-TA-TAM!", 3)
				local Q = P
				S.seq({
					{ 1.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(u.model, "EHM... COME CONTINUAVA?", cV, 0.7)
						S.show("glyphs", u, { tx = "...", c = cV, n = 6, mode = "orbit" })
						Q = S.ground(e and e.alive and G.pos(e) or P)
						S.warn(Q, 3.5, 0.85, c)
					end },
					{ 2.15, function()
						if S.alive(rec) then
							S.show("label", G.pos(u) + UP * 6, { tx = "MI RICORDO!", c = cV, size = 1.1 })
						end
					end },
					{ 2.25, function()
						if not S.alive(rec) then
							return
						end
						local bar = S.part({ size = Vector3.new(1.2, 4, 1.2), color = c, neon = true, life = 1.3 })
						local dot = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = c, neon = true, life = 1.3 })
						S.anim(0.25, function(a)
							local y = 16 * (1 - a * a)
							if bar.Parent then
								bar.CFrame = CFrame.new(Q + UP * (4.2 + y))
								dot.CFrame = CFrame.new(Q + UP * (1 + y))
							end
						end, function()
							G.after(0.5, function()
								S.fade(bar, 0.4)
								S.fade(dot, 0.4)
							end, "poesia via")
						end)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 7, { tx = "RIMA!", c = cP, size = 1.3 })
						S.boom(u, Q + UP, 3.5, 9 * k, { knock = 20, up = 10, stun = 0.5, c = c, fx = item.fx, bag = rec })
					end },
				})
			end, "poesia_memoria")
		end,
	}
end
