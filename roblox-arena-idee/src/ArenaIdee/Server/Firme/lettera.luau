-- LETTERA (stella S, throw): la letterina che fa smettere di attaccare resta. In piu' una LETTERA gigante
-- plana aperta per terra sotto il nemico, con la domanda "VUOI ESSERE MIO AMICO?" e due caselle: SI e NO.
-- Una matitona arriva e ci pensa su, "MMH...", gira sopra il NO... e poi va sul SI, proprio sotto di lui (il
-- cerchio e' l'avviso): disegna un SEGNO DI SPUNTA gigante in due tratti, "ZIC!" e "ZAC!", e il secondo
-- tratto lo sbalza in aria. Attorno spuntano i cuoricini: "AMICI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(255, 240, 245)
	local LINE = Color3.fromRGB(240, 150, 180)
	local INK = Color3.fromRGB(40, 60, 140)
	local WOOD = Color3.fromRGB(255, 200, 60)
	local ERASER = Color3.fromRGB(255, 130, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.7
			rec.expires = G.now() + 3.7
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cP = item.colors[1] or Color3.fromRGB(255, 170, 200)
				local cR = item.colors[2] or Color3.fromRGB(230, 50, 80)
				local c = G.fxColor(item.fx, cP)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.3
				local NO = P + side * 4.5
				local center = P + side * 2.25
				-- il foglio: carta, righe, le due caselle
				local sheet = S.part({ size = Vector3.new(11, 0.15, 8), color = PAPER, life = L })
				local lines = {}
				for i = 1, 3 do
					lines[i] = S.part({ size = Vector3.new(10, 0.05, 0.12), color = LINE, life = L })
				end
				local boxes = {}
				for i = 1, 2 do
					boxes[i] = S.part({ size = Vector3.new(3, 0.08, 3), color = cP, transp = 0.2, life = L })
				end
				local look = CFrame.fromMatrix(Vector3.new(), side, UP)
				local st = { y = 14, spin = 2 }
				S.loop(function()
					if not sheet.Parent then
						return false
					end
					local base = CFrame.new(center + UP * (0.1 + st.y)) * look * CFrame.Angles(0, st.spin, 0)
					sheet.CFrame = base
					for i = 1, 3 do
						lines[i].CFrame = base * CFrame.new(0, 0.1, -3.5 + i * 0.6)
					end
					boxes[1].CFrame = base * CFrame.new(-2.25, 0.12, 1)
					boxes[2].CFrame = base * CFrame.new(2.25, 0.12, 1)
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.y = 14 * (1 - a) + math.sin(a * math.pi * 3) * (1 - a) * 1.5
					st.spin = 2 * (1 - a)
				end, function()
					S.say(center + UP * 6, "VUOI ESSERE MIO AMICO?", cR, 1.2)
					S.say(P + UP * 1.5, "SI", INK, 1.5)
					S.say(NO + UP * 1.5, "NO", INK, 1.5)
				end)
				-- la matitona: corpo, punta, gomma
				local body = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.7, 0.7), color = WOOD, life = L })
				local tip = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = INK, life = L })
				local rub = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 0.75, 0.75), color = ERASER, life = L })
				local pen = { p = NO + UP * 14, wig = 0 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local q = pen.p + side * math.sin(t * 14) * pen.wig
					local axis = (UP * 0.9 + side * 0.4).Unit
					local mid = q + axis * 2.6
					body.CFrame = CFrame.lookAt(mid, mid + axis) * CFrame.Angles(0, math.pi / 2, 0)
					rub.CFrame = CFrame.lookAt(q + axis * 5.3, q + axis * 6) * CFrame.Angles(0, math.pi / 2, 0)
					tip.CFrame = CFrame.new(q)
					return S.alive(rec)
				end, L)
				-- tratti della spunta (in coordinate lato/avanti attorno al nemico)
				local function pt(x, z)
					return P + side * x - d * z + UP * 0.3
				end
				local A, B, C = pt(-1.6, 0.4), pt(-0.4, -1.1), pt(2, 2)
				local function stroke(a, b, dur, done)
					local s = S.part({ size = Vector3.new(0.6, 0.15, 0.1), color = INK, neon = true, life = L })
					S.anim(dur, function(x)
						local q = a:Lerp(b, x)
						pen.p = q
						local v = q - a
						s.Size = Vector3.new(0.6, 0.15, math.max(0.1, v.Magnitude))
						s.CFrame = CFrame.lookAt((a + q) / 2, q + d * 0.001)
					end, done)
					return s
				end
				local marks = {}
				S.anim(0.4, function(a)
					pen.p = (NO + UP * 14):Lerp(NO + UP * 2.5, S.ease.out(a))
				end)
				S.seq({
					{ 0.45, function()
						pen.wig = 0.6
						S.say(NO + UP * 6, "MMH...", WOOD, 0.5)
					end },
					{ 0.9, function()
						pen.wig = 0
						local from = pen.p
						S.anim(0.3, function(a)
							pen.p = from:Lerp(A + UP * 0.2, S.ease.inOut(a))
						end)
						S.warn(P, 3, 0.65, c)
					end },
					{ 1.55, function()
						marks[1] = stroke(A, B, 0.15, function()
							if not u.alive then
								return
							end
							S.show("label", P + UP * 5, { tx = "ZIC!", c = INK, size = 0.9 })
							S.hit(u, P, 3, 3 * k, { knock = 4, fx = item.fx, bag = rec })
						end)
						S.warn(P, 3.6, 0.7, c)
					end },
					{ 2.25, function()
						marks[2] = stroke(B, C, 0.18, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 7, { tx = "ZAC!", c = INK, size = 1.3 })
							S.say(P + UP * 9, "AMICI!", cR, 0.9)
							S.show("confetti", P + UP * 4, { c = cP, c2 = cR, n = 12 })
							local _, list = S.hit(u, P, 3.6, 8 * k, { knock = 6, up = 20, fx = item.fx, bag = rec })
							for i = 1, #(list or {}) do
								S.status(list[i].u, "charm", 1.3)
							end
						end)
					end },
					{ 2.85, function()
						for _, p in ipairs({ sheet, lines[1], lines[2], lines[3], boxes[1], boxes[2], body, tip, rub, marks[1], marks[2] }) do
							if p and p.Parent then
								S.fade(p, 0.3)
							end
						end
					end },
				})
			end, "lettera")
		end,
	}
end
