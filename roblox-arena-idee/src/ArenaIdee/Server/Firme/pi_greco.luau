-- PI GRECO (stella M, throw): un pi greco d'oro con due gambette e gli occhietti salta fuori recitando
-- le sue cifre, "3... 1... 4... 1... 5...", e corre in tondo attorno al nemico lasciando una scia: e' la
-- CIRCONFERENZA (il cerchio e' l'avviso). Chiuso il giro, "AREA = PI x R x R!": tutto il cerchio si riempie
-- d'oro e scatta su. Poi il pi greco si arrotola come una ruota e scappa via travolgendo: "...NON FINISCO MAI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 190, 50)
	local INK = Color3.fromRGB(30, 30, 40)
	local DIGITS = { "3", "1", "4", "1", "5", "9", "2", "6", "5" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local z = math.clamp(item.size or 1, 0.8, 1.4)
			local cG = item.colors[1] or GOLD
			local c = G.fxColor(item.fx, cG)
			local L = 3.6
			local R = 6 * z
			local bar = S.part({ size = Vector3.new(4.4, 0.8, 0.8), color = cG, mat = "Metal", life = L })
			local legL = S.part({ size = Vector3.new(0.8, 3.6, 0.8), color = cG, mat = "Metal", life = L })
			local legR = S.part({ size = Vector3.new(0.8, 3.6, 0.8), color = cG, mat = "Metal", life = L })
			local eyes = {}
			for i = 1, 2 do
				eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = INK, life = L })
			end
			local st = { pos = S.ground(spot), face = dir, step = 0, roll = 0, rolling = false }
			S.loop(function(dt, t)
				if not bar.Parent then
					return false
				end
				local base = S.face(st.pos + UP * 2.2, st.face)
				if st.rolling then
					base = base * CFrame.Angles(-st.roll, 0, 0)
				end
				local sw = math.sin(st.step) * 0.5
				bar.CFrame = base * CFrame.new(0, 1.9, 0)
				legL.CFrame = base * CFrame.new(-1.1, 1.5, 0) * CFrame.Angles(sw, 0, 0.12) * CFrame.new(0, -1.8, 0)
				legR.CFrame = base * CFrame.new(1.1, 1.5, 0) * CFrame.Angles(-sw, 0, 0) * CFrame.new(0, -1.8, 0)
				for i = 1, 2 do
					eyes[i].CFrame = base * CFrame.new(i == 1 and -0.6 or 0.6, 2.2, -0.4)
				end
				return true
			end, L)
			S.say(bar, "3,14...!", cG, 0.7)
			local P = st.pos
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				S.warn(P, R, 1.5, c)
				local from = st.pos
				local start = P + Vector3.new(R, 0, 0)
				local nd = 0
				S.anim(1.25, function(a)
					local ang
					if a < 0.15 then
						st.pos = from:Lerp(start, a / 0.15)
						ang = 0
					else
						ang = (a - 0.15) / 0.85 * math.pi * 2
						st.pos = P + Vector3.new(math.cos(ang) * R, 0, math.sin(ang) * R)
					end
					st.face = Vector3.new(-math.sin(ang), 0, math.cos(ang))
					st.step = a * 40
					local want = math.floor(a * #DIGITS)
					if want > nd and nd < #DIGITS then
						nd = nd + 1
						S.show("label", st.pos + UP * 5, { tx = DIGITS[nd], c = cG, size = 0.7 })
						S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.6, 1.6), color = c, neon = true, transp = 0.3, life = 1.6, cf = CFrame.new(st.pos + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
					end
				end)
			end, "pi greco")
			S.seq({
				{ 1.55, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "AREA = PI x R x R!", c = cG, size = 1.1 })
					local disk = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = c, neon = true, transp = 0.25, life = 1 })
					S.anim(0.2, function(a)
						disk.Size = Vector3.new(0.4 + a * 1.2, R * 2 * a + 0.5, R * 2 * a + 0.5)
						disk.CFrame = CFrame.new(P + UP * (0.2 + a)) * CFrame.Angles(0, 0, math.pi / 2)
					end, function()
						if not u.alive then
							return
						end
						S.hit(u, P, R, 10 * k, { knock = 8, up = 10, fx = item.fx, bag = rec })
						S.show("ring", P + UP, { c = c, r = R, n = 2 })
						S.fade(disk, 0.5)
					end)
				end },
				{ 2.0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					local tgt = e and S.ground(G.pos(e)) or P
					local d = G.flatDir(st.pos, tgt)
					if d.Magnitude < 0.1 then
						d = dir
					end
					st.face = d
					st.rolling = true
					local A = st.pos
					local B = A + d * 26
					S.part({ size = Vector3.new(3, 0.06, 26), color = c, neon = true, transp = 0.55, life = 0.65, cf = S.face(A + d * 13 + UP * 0.08, d) })
					S.say(bar, "...NON FINISCO MAI!", cG, 1)
					G.after(0.6, function()
						if not u.alive then
							return
						end
						local seen = {}
						local prev = A + UP
						S.anim(0.6, function(a)
							st.pos = A:Lerp(B, a)
							st.roll = a * math.pi * 6
							local now = st.pos + UP
							S.sweep(u, prev, now, 3, 6 * k, { knock = 18, up = 4, fx = item.fx, bag = rec }, seen)
							prev = now
						end, function()
							S.show("sparkle", st.pos + UP * 2, { c = cG, n = 10 })
							S.fade(bar, 0.3)
							S.fade(legL, 0.3)
							S.fade(legR, 0.3)
							S.fade(eyes[1], 0.3)
							S.fade(eyes[2], 0.3)
						end)
					end, "pi greco ruota")
				end },
			})
		end,
	}
end
