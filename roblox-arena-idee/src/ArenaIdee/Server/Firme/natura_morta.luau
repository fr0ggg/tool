-- NATURA MORTA (stella P, strike): la pioggia di frutta dipinta resta. In piu' accanto a te sale da terra un
-- quadro con la cornice d'oro: un tavolino, una mela, una pera e una brocca blu. "OPS!": la brocca dipinta si
-- rovescia e un RUSCELLO DI VERNICE blu esce dalla tela e corre per terra fino al nemico, con la mela e la
-- pera che ci galleggiano sopra come barchette (TOC! TOC!). Sotto di lui si allarga una pozza dipinta che
-- gorgoglia... e "ZAMPILLO!": una fontana di vernice lo spara in aria insieme alla frutta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(225, 180, 60)
	local CANVAS = Color3.fromRGB(240, 228, 200)
	local WOOD = Color3.fromRGB(140, 90, 50)
	local PEAR = Color3.fromRGB(170, 210, 70)
	local BLUE = Color3.fromRGB(60, 120, 220)
	local BLUE2 = Color3.fromRGB(110, 170, 245)
	local NS = 8
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(220, 40, 40)
			local cG = item.colors[2] or PEAR
			local c = G.fxColor(item.fx, BLUE)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.7
				local foot = S.ground(G.pos(u) + d * 4 + side * 3.5)
				local F = foot + UP * 3.6
				local B = CFrame.lookAt(F, Vector3.new(P.X, F.Y, P.Z))
				local A = S.ground(foot + G.flatDir(foot, P) * 1.2)
				local mk = function(spec)
					spec.life = L
					return S.part(spec)
				end
				local frame = {
					{ mk({ size = Vector3.new(7.4, 0.5, 0.5), color = GOLD, mat = "Metal" }), CFrame.new(0, 3.1, 0) },
					{ mk({ size = Vector3.new(7.4, 0.5, 0.5), color = GOLD, mat = "Metal" }), CFrame.new(0, -3.1, 0) },
					{ mk({ size = Vector3.new(0.5, 6.7, 0.5), color = GOLD, mat = "Metal" }), CFrame.new(-3.45, 0, 0) },
					{ mk({ size = Vector3.new(0.5, 6.7, 0.5), color = GOLD, mat = "Metal" }), CFrame.new(3.45, 0, 0) },
					{ mk({ size = Vector3.new(6.6, 6, 0.15), color = CANVAS, mat = "Fabric" }), CFrame.new(0, 0, 0.2) },
					{ mk({ size = Vector3.new(5, 0.3, 1.2), color = WOOD, mat = "Wood" }), CFrame.new(0, -1.6, -0.6) },
				}
				local jug = mk({ shape = "Cylinder", size = Vector3.new(1.6, 1.2, 1.2), color = item.colors[3] or BLUE })
				local apple = mk({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cR })
				local pear = mk({ shape = "Ball", size = Vector3.new(1, 1.3, 1), color = cG })
				-- il ruscello: pezzi piatti che si accendono uno alla volta dal quadro al nemico
				local stream = {}
				local len = math.max(2, (P - A).Magnitude)
				for i = 1, NS do
					local p = A:Lerp(P, (i - 0.5) / NS) + UP * 0.06
					stream[i] = mk({ size = Vector3.new(1.5 + (i % 2) * 0.4, 0.08, len / NS + 0.3), color = (i % 2 == 0) and BLUE2 or c, transp = 1, cf = CFrame.lookAt(p, P + UP * 0.06) })
				end
				local pool = mk({ shape = "Cylinder", size = Vector3.new(0.1, 0.5, 0.5), color = c, transp = 1, cf = CFrame.new(P + UP * 0.08) * VERT })
				local jet = mk({ shape = "Cylinder", size = Vector3.new(0.5, 2.4, 2.4), color = BLUE2, transp = 1 })
				local st = { rise = -7, tilt = 0 }
				local free = {}
				S.loop(function()
					if not jug.Parent then
						return false
					end
					local base = B + UP * st.rise
					for i = 1, #frame do
						frame[i][1].CFrame = base * frame[i][2]
					end
					jug.CFrame = base * CFrame.new(-1.9, -1.45, -0.7) * CFrame.Angles(-st.tilt, 0, 0) * CFrame.new(0, 0.8, 0) * VERT
					if not free.apple then
						apple.CFrame = base * CFrame.new(-0.3, -0.9, -0.7)
					end
					if not free.pear then
						pear.CFrame = base * CFrame.new(1.6, -0.85, -0.7)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.rise = -7 + 7 * S.ease.back(a)
				end)
				-- la frutta salta sul ruscello e galleggia fino a lui
				local function sail(part, key, delay, off, word, col)
					G.after(delay, function()
						if not (S.alive(rec) and part.Parent) then
							return
						end
						free[key] = true
						local from = part.Position
						S.fly(part, from, A + UP * 0.5 + side * off, 0.25, 2, function()
							S.anim(0.85, function(a)
								local p = A:Lerp(P, a) + side * off * (1 - a) + UP * (0.5 + 0.2 * math.sin(a * 18))
								part.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 4, math.sin(a * 12) * 0.3)
							end, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", P + UP * 4.5, { tx = word, c = col, size = 0.9 })
								S.hit(u, P, 3, 4 * k, { knock = 5, fx = item.fx, bag = rec })
							end)
						end)
					end, "natura_morta frutto")
				end
				S.seq({
					{ 0.45, function()
						S.say(jug, "OPS!", BLUE2, 0.6)
						S.anim(0.3, function(a)
							st.tilt = 1.6 * S.ease.out(a)
						end)
						S.warn(P, 3.2, 1.3, c)
						S.anim(0.7, function(a)
							local n = math.floor(a * NS + 0.5)
							for i = 1, math.min(n, NS) do
								stream[i].Transparency = 0.2
							end
						end)
					end },
					{ 0.6, function()
						sail(apple, "apple", 0, 0.6, "TOC!", cR)
						sail(pear, "pear", 0.2, -0.6, "TOC!", cG)
					end },
					{ 1.2, function()
						pool.Transparency = 0.15
						S.anim(0.4, function(a)
							local r = 0.5 + 6.5 * S.ease.out(a)
							pool.Size = Vector3.new(0.1, r, r)
						end)
					end },
					{ 1.75, function()
						S.say(P + UP * 4, "GLU... GLU...", BLUE2, 0.6)
						S.show("bubble", P + UP, { c = BLUE2, n = 6, r = 2 })
						S.warn(P, 3.2, 0.6, c)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						jet.Transparency = 0.2
						S.anim(0.45, function(a)
							local h = 9 * math.sin(a * math.pi)
							jet.Size = Vector3.new(math.max(0.2, h), 2.4, 2.4)
							jet.CFrame = CFrame.new(P + UP * (h / 2)) * VERT
						end)
						local pa, pe = apple.Position, pear.Position
						S.fly(apple, pa, pa + UP * 7 + side * 2, 0.5, 2)
						S.fly(pear, pe, pe + UP * 7 - side * 2, 0.5, 2)
						S.show("label", P + UP * 8, { tx = "ZAMPILLO!", c = BLUE2, size = 1.3 })
						S.show("props", P + UP * 3, { c = BLUE, c2 = BLUE2, n = 10, mode = "ball" })
						S.hit(u, P, 3.2, 9 * k, { knock = 4, up = 26, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						for i = 1, #frame do
							S.fade(frame[i][1], 0.35)
						end
						for i = 1, NS do
							S.fade(stream[i], 0.35)
						end
						S.fade(pool, 0.35)
						S.fade(jet, 0.3)
						S.fade(jug, 0.35)
						S.fade(apple, 0.35)
						S.fade(pear, 0.35)
					end },
				})
			end, "natura_morta")
		end,
	}
end
