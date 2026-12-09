-- BERRETTO DA NOTTE (stella Q, throw): lanci il berretto e chi lo prende in testa si addormenta, come
-- sempre. In piu' a TE spunta in testa un berretto da notte gigante a righe, e il suo pompon si accende come
-- la lampada-proiettore della cameretta: un raggio morbido arriva al nemico (il cerchio e' l'avviso), lo fa
-- ciondolare lento e gli proietta sopra una nuvoletta con lo steccato. Le pecorelle saltano e si contano,
-- "UNA... DUE...". Al "TRE..." arriva un pecorone che non ce la fa: sbatte sullo steccato e gli rotola
-- addosso, "BEEE!", poi si scusa: "HO SBAGLIATO SALTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(40, 50, 120)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local WOOL = Color3.fromRGB(250, 250, 245)
	local FACE = Color3.fromRGB(60, 55, 60)
	local FENCE = Color3.fromRGB(170, 120, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				if not e then
					return
				end
				local k = S.mul(item)
				local cN = item.colors[1] or NIGHT
				local cW = item.colors[2] or WHITE
				local c = G.fxColor(item.fx, cN)
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.9
				-- il berretto: base, punta molle a tre pezzi, pompon
				local cap = {}
				local sizes = { 3.2, 2.4, 1.6, 0.9 }
				for i = 1, 4 do
					cap[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.3, sizes[i], sizes[i]), color = (i % 2 == 1) and cN or cW, mat = "Fabric", life = L })
				end
				local pom = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = Color3.fromRGB(255, 240, 160), neon = true, life = L })
				local st = { y = 0, droop = 0.1 }
				S.loop(function(dt, t)
					if not pom.Parent then
						return false
					end
					if not u.alive then
						return false
					end
					local head = G.pos(u) + UP * (2.6 + st.y)
					local cf = CFrame.new(head)
					for i = 1, 4 do
						local bend = (i - 1) * (0.25 + st.droop) + math.sin(t * 2 + i) * 0.05
						cf = cf * CFrame.fromAxisAngle(side, bend * 0.6) * CFrame.new(0, (i == 1) and 0 or 1.1, 0)
						cap[i].CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
					end
					pom.CFrame = cf * CFrame.new(0, 0.9, 0)
					return S.alive(rec)
				end, L)
				S.warn(P, 3, 0.6, c)
				S.say(pom, "LUCINA DELLA NANNA!", cW, 0.6)
				S.fx("line", { from = G.pos(u) + UP * 6, to = P + UP * 2, c = Color3.fromRGB(255, 240, 160), w = 0.3 })
				local cloud = {}
				local C = P + UP * 10
				local sheep = {}
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive and e.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "CHE SONNO...", c = cW, size = 1 })
						S.fx("line", { from = G.pos(u) + UP * 6, to = C, c = Color3.fromRGB(255, 240, 160), w = 0.4 })
						S.hitOne(u, e, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						S.status(e, "slow", 1.9)
						st.droop = 0.3
						for i = 1, 4 do
							local off = side * ((i - 2.5) * 2.4) + UP * ((i % 2 == 0) and 0.8 or 0)
							cloud[i] = S.part({ shape = "Ball", size = Vector3.new(4.4, 4.4, 4.4), color = WHITE, transp = 0.35, cf = CFrame.new(C + off), life = L - 0.6 })
						end
						cloud[5] = S.part({ size = Vector3.new(0.3, 1.2, 0.3), color = FENCE, cf = CFrame.new(C - d * 2.4 - UP * 0.4), life = L - 0.6 })
						cloud[6] = S.part({ size = Vector3.new(0.2, 0.25, 2.2), color = FENCE, cf = CFrame.lookAt(C - d * 2.4, C - d * 2.4 + side), life = L - 0.6 })
						S.show("glyphs", C, { tx = "*", c = Color3.fromRGB(255, 240, 160), n = 6, dur = 1.2 })
					end },
					{ 0.8, function()
						for i = 1, 2 do
							sheep[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = WOOL, mat = "Fabric", cf = CFrame.new(C - d * 30), life = 1.6 })
						end
						for i = 1, 2 do
							G.after((i - 1) * 0.45, function()
								local A = C - side * 4 - d * 2.4 - UP * 0.4
								local B = C + side * 4 - d * 2.4 - UP * 0.4
								S.say(C + UP * 3.5, (i == 1) and "UNA..." or "DUE...", cN, 0.4)
								S.anim(0.45, function(a)
									if sheep[i].Parent then
										sheep[i].CFrame = CFrame.new(A:Lerp(B, a) + UP * math.sin(a * math.pi) * 2)
									end
								end, function()
									S.fade(sheep[i], 0.15)
								end)
							end, "berretto_da_notte")
						end
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(C + UP * 3.5, "TRE...", cN, 0.6)
						S.warn(P, 3.8, 1, c)
						local big = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = WOOL, mat = "Fabric", life = 1.6 })
						local face = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = FACE, life = 1.6 })
						local A = C - side * 5
						local W = C - side * 1
						S.anim(0.45, function(a)
							local p = A:Lerp(W, a) + UP * math.sin(a * math.pi) * 0.8
							big.CFrame = CFrame.new(p)
							face.CFrame = CFrame.new(p + side * 1.9 + UP * 0.6)
						end, function()
							S.show("label", W + UP * 3, { tx = "TUNK!", c = FENCE, size = 0.8 })
							local from = W
							S.anim(0.5, function(a)
								local p = from:Lerp(P + UP * 2, a * a)
								big.CFrame = CFrame.new(p) * CFrame.fromAxisAngle(d, a * 4)
								face.CFrame = big.CFrame * CFrame.new(1.9, 0.6, 0)
							end, function()
								S.fade(big, 0.4)
								S.fade(face, 0.4)
							end)
						end)
					end },
					{ 2.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "BEEE!", c = WOOL, size = 1.3 })
						S.show("smoke", P + UP * 2, { c = WOOL, n = 6 })
						S.hit(u, P, 3.8, 9 * k, { knock = 14, up = 8, fx = item.fx, bag = rec })
						S.say(P + UP * 4, "HO SBAGLIATO SALTO!", WOOL, 0.9)
						for i = 1, 6 do
							if cloud[i] then
								S.fade(cloud[i], 0.4)
							end
						end
						st.droop = 0.1
					end },
					{ 3.3, function()
						for i = 1, 4 do
							S.fade(cap[i], 0.4)
						end
						S.fade(pom, 0.4)
					end },
				})
			end, "berretto_da_notte")
		end,
	}
end
