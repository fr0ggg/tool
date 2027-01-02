-- CAVALLO DELLA GIOSTRA (stella M, mount): il cavallino galoppa e spara note come sempre. In piu' un suo
-- gemello di legno, ancora infilato nel palo dorato col tettuccio a strisce, si stacca dalla giostra e va
-- verso il nemico a SALTI DI PALO, su e giu' come sulla giostra: "TA-TAN!", "TA-TAN!", e ogni volta che
-- atterra fa un anello di note (il cerchio a terra si accende prima). Al terzo salto, il piu' alto,
-- "TA-TA-TAAAN!": schiaccia, il tettuccio fa una giravolta e il cavallino nitrisce "IIIH!" e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local HOPS = { { 0.45, "TA-TAN!", 3, 4 }, { 0.45, "TA-TAN!", 3, 4 }, { 0.6, "TA-TA-TAAAN!", 4.5, 9 } }

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cW = item.colors[1] or Color3.fromRGB(245, 245, 245)
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 200))
			local L = 4.2
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local A = S.ground(G.pos(u))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				A = S.ground(A + d * 4)
				local ok, horse = pcall(S.prop, "quad", "horse", { cW, cG, cW }, 3)
				if not ok or not horse then
					horse = S.part({ size = Vector3.new(1.4, 2, 3), color = cW })
				end
				S.remove(horse, L)
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.35, 0.35), color = cG, mat = "Metal", life = L })
				local roof = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4, 4), color = c, life = L })
				local tip = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cG, neon = true, life = L })
				local st = { pos = A, y = 0, spin = 0 }
				S.loop(function(dt)
					if not (S.alive(rec) and pole.Parent) then
						return false
					end
					local base = st.pos + UP * st.y
					if horse.Parent then
						S.place(horse, S.face(base + UP * 1.6, d))
					end
					pole.CFrame = CFrame.new(base + UP * 3) * CFrame.Angles(0, 0, math.pi / 2)
					roof.CFrame = CFrame.new(base + UP * 6.6) * CFrame.Angles(0, st.spin, math.pi / 2)
					tip.CFrame = CFrame.new(base + UP * 7)
					return true
				end, L)
				S.fx("spawn", { c = cG, pos = A, r = 3 })
				S.say(roof, "DIN-DON, SI PARTE!", cG, 0.8)
				-- tre salti di palo fino al nemico (P fissato: l'avviso non si muove)
				local t0 = 0.5
				for i = 1, 3 do
					local h = HOPS[i]
					local from = A + (P - A) * ((i - 1) / 3)
					local to = A + (P - A) * (i / 3)
					local hitR = h[3]
					G.after(t0 - 0.55, function()
						if S.alive(rec) then
							S.warn(to, hitR, 0.55 + h[1], (i == 3) and Color3.fromRGB(255, 90, 90) or c)
						end
					end, "giostra avviso")
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local hh = (i == 3) and 9 or 5
						S.anim(h[1], function(a)
							st.pos = from + (to - from) * a
							st.y = 4 * hh * a * (1 - a)
						end, function()
							st.y = 0
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", to + UP * 6, { tx = h[2], c = cG, size = (i == 3) and 1.3 or 0.9 })
							S.show("glyphs", to + UP * 1.5, { c = c, c2 = cG, n = 6, tx = "♪♫", mode = "burst", r = hitR })
							S.fx("pulse", { c = c, pos = to, r = hitR })
							S.hit(u, to, hitR, h[4] * k, { knock = (i == 3) and 20 or 8, up = (i == 3) and 14 or 0, fx = item.fx, bag = rec })
							if i == 3 then
								S.shake(to, 1)
								S.anim(0.6, function(a)
									st.spin = a * math.pi * 4
								end)
								S.say(horse, "IIIH!", cW, 0.8)
							end
						end)
					end, "giostra salto")
					t0 = t0 + h[1] + 0.25
				end
				G.after(t0 + 0.6, function()
					S.fx("poof", { c = cG, pos = st.pos + UP * 3, r = 3 })
					S.show("confetti", st.pos + UP * 4, { c = cG, c2 = c, n = 12 })
					S.fade(pole, 0.4)
					S.fade(roof, 0.4)
					S.fade(tip, 0.4)
					if horse.Parent then
						S.fade(horse, 0.4)
					end
				end, "giostra via")
			end, "cavallo giostra")
		end,
	}
end
