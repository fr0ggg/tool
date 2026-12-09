-- FORMULA MATEMATICA (stella P, strike): l'espressione lunghissima che si scrive per terra resta. In piu'
-- l'espressione prende vita: diventa un BRUCO DI CIFRE, otto cubetti colorati che strisciano a onda fino al
-- nemico e gli si arrotolano attorno ("QUANTO FA?", cifre che gli girano in testa). Poi "SEMPLIFICA!": i
-- cubetti scoppiano uno dopo l'altro tutto attorno, POP POP POP, finche' resta solo la testa, che salta e
-- gli piomba addosso: "RISULTATO: 1!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 8
	local R = 3.5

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
			local cW = item.colors[1] or Color3.fromRGB(245, 245, 245)
			local cB = item.colors[2] or Color3.fromRGB(50, 90, 230)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 40))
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
				local A = S.ground(G.pos(u)) + d * 3
				local E = P - d * R
				local L0 = math.max(1, (E - A).Magnitude)
				local sp = 2 * math.pi * R / N
				-- punto del percorso: dritto fino al cerchio, poi attorno al nemico
				local function at(s, t)
					if s <= L0 then
						return A + d * s + side * math.sin(s * 0.8 - t * 9) * 0.8
					end
					local th = (s - L0) / R
					return P + (-d * math.cos(th) + side * math.sin(th)) * R
				end
				local segs = {}
				for i = 1, N do
					local big = (i == 1) and 2 or 1.3
					local col = (i == 1) and c or ((i % 2 == 0) and cB or cW)
					segs[i] = { p = S.part({ size = Vector3.new(big, big, big), color = col, neon = (i == 1), life = 3.4, cf = CFrame.new(A - UP * 3) }), on = true }
				end
				local st = { D = 0, go = true }
				local goal = L0 + (N - 1) * sp
				S.anim(1.2, function(a)
					st.D = goal * a
				end)
				S.loop(function(dt, t)
					if not (st.go and S.alive(rec)) then
						return false
					end
					for i = 1, N do
						local sg = segs[i]
						if sg.on and sg.p.Parent then
							local s = st.D - (i - 1) * sp
							local y = 0.7 + math.abs(math.sin(t * 8 + i)) * 0.4
							if s < 0 then
								sg.p.CFrame = CFrame.new(A - UP * 3)
							else
								local p = at(s, t)
								sg.p.CFrame = CFrame.new(p + UP * y) * CFrame.Angles(0, t * 2 + i, 0)
							end
						end
					end
					return true
				end, 3.2)
				S.say(segs[1].p, "QUANTO FA?", cB, 0.8)
				S.warn(P, R + 1, 1.3, c)
				S.seq({
					{ 1.2, function()
						if S.alive(rec) then
							S.show("glyphs", P + UP * 5, { tx = "2+3x(4-1):7", c = cB, n = 10, mode = "orbit" })
						end
					end },
					{ 1.4, function()
						if S.alive(rec) then
							S.show("label", P + UP * 7, { tx = "SEMPLIFICA!", c = c, size = 1.1 })
						end
					end },
				})
				-- POP POP POP: dalla coda verso la testa
				for j = N, 2, -1 do
					G.after(1.5 + (N - j) * 0.13, function()
						local sg = segs[j]
						if not (S.alive(rec) and u.alive and sg.p.Parent) then
							return
						end
						sg.on = false
						S.fx("pop", { c = sg.p.Color, pos = sg.p.Position, r = 1.5 })
						S.remove(sg.p)
						S.hit(u, P, R + 1, 1.5 * k, { knock = 2, fx = item.fx, bag = rec })
					end, "formula pop")
				end
				-- la testa salta e piomba sul risultato
				G.after(2.4, function()
					local h = segs[1]
					if not (S.alive(rec) and h.p.Parent) then
						return
					end
					h.on = false
					S.warn(P, 3.5, 0.55, c)
					S.fly(h.p, h.p.Position, P + UP * 1, 0.5, 9, nil, 2)
				end, "formula salto")
				G.after(2.95, function()
					st.go = false
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "RISULTATO: 1!", c = c, size = 1.3 })
					S.boom(u, P + UP, 3.5, 8 * k, { knock = 20, up = 8, c = c, fx = item.fx, bag = rec })
					S.show("props", P + UP, { mode = "cube", c = cB, n = 6, size = 0.6 })
					if segs[1].p.Parent then
						S.fade(segs[1].p, 0.3)
					end
				end, "formula fine")
			end, "formula_matematica")
		end,
	}
end
