-- VASO DI TERRACOTTA (stella Q, throw): il vaso che si frantuma in testa resta. In piu' tre vasi di coccio
-- cadono di fianco attorno al nemico e ROTOLANO verso di lui da tre lati, "ROTOLA, ROTOLA..." (le strisce
-- sono l'avviso), facendo "CLONK!" quando si scontrano proprio sui suoi piedi. Poi saltano in aria come
-- birilli e ricadono uno sopra l'altro sulla sua testa, "TOC! TOC! TOC!", fino a fare una pila perfetta: "TA-DAN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAY = Color3.fromRGB(200, 100, 60)
	local DARKCLAY = Color3.fromRGB(150, 70, 40)
	local SOIL = Color3.fromRGB(85, 60, 40)
	local DIST = 10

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cC = item.colors[1] or CLAY
			local cD = item.colors[2] or DARKCLAY
			local c = G.fxColor(item.fx, cC)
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
				local a0 = math.atan2(d.Z, d.X) + math.pi
				local L = 3.4
				local pots = {}
				for i = 1, 3 do
					local ang = a0 + (i - 1) * math.pi * 2 / 3 + 0.35
					local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
					local p = {
						out = out,
						body = S.part({ shape = "Cylinder", size = Vector3.new(2, 2, 2), color = cC, mat = "Slate", life = L }),
						rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.5, 2.5), color = cD, mat = "Slate", life = L }),
						pos = P + out * DIST + UP * 8,
						roll = 0,
						up = false,
						flip = 0,
					}
					local lane = S.part({ size = Vector3.new(2.2, 0.1, DIST), color = c, neon = true, transp = 0.55, life = 1.3 })
					lane.CFrame = CFrame.lookAt(P + out * (DIST / 2) + UP * 0.08, P + UP * 0.08)
					pots[i] = p
				end
				S.loop(function()
					if not pots[1].body.Parent then
						return false
					end
					for i = 1, 3 do
						local p = pots[i]
						local cf
						if p.up then
							cf = CFrame.new(p.pos) * CFrame.Angles(0, 0, math.pi / 2 + p.flip)
						else
							cf = CFrame.lookAt(p.pos, p.pos - p.out) * CFrame.Angles(p.roll, 0, 0)
						end
						p.body.CFrame = cf
						p.rim.CFrame = cf * CFrame.new(1, 0, 0)
					end
					return S.alive(rec)
				end, L)
				-- cadono di fianco ai loro posti
				for i = 1, 3 do
					local p = pots[i]
					local top = p.pos
					S.anim(0.35, function(a)
						p.pos = top:Lerp(P + p.out * DIST + UP * 1.1, S.ease.bounce(a))
					end)
				end
				S.say(P + UP * 7, "ROTOLA, ROTOLA...", cC, 0.7)
				S.warn(P, 3.2, 1.2, c)
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, 3 do
							local p = pots[i]
							local seen = {}
							local last = p.pos
							S.anim(0.6, function(a)
								local q = P + p.out * (DIST * (1 - a) + 1.3) + UP * 1.1
								p.roll = -a * DIST
								S.sweep(u, last, q, 1.6, 3 * k, { knock = 4, fx = item.fx, bag = rec }, seen)
								last = q
								p.pos = q
							end)
						end
					end },
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "CLONK!", c = cD, size = 1.2 })
						S.show("props", P + UP, { mode = "wedge", c = cC, n = 6, size = 0.4 })
						S.hit(u, P, 3.2, 5 * k, { stun = 0.5, knock = 3, fx = item.fx, bag = rec })
						S.warn(P, 3, 0.95, c)
						for i = 1, 3 do
							local p = pots[i]
							local from = p.pos
							p.up = true
							S.anim(0.5, function(a)
								p.pos = from:Lerp(P + UP * (12 + i * 3), S.ease.out(a))
								p.flip = a * math.pi * (i + 1)
							end)
						end
					end },
					{ 1.8, function()
						for i = 1, 3 do
							G.after((i - 1) * 0.22, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								local p = pots[i]
								local from = p.pos
								local h = 4.2 + (i - 1) * 2.1
								S.anim(0.18, function(a)
									p.pos = from:Lerp(P + UP * h, a * a)
									p.flip = (i % 2 == 0) and math.pi or 0
								end, function()
									S.show("label", P + UP * (h + 2.5), { tx = "TOC!", c = cD, size = 0.8 })
									S.hit(u, P, 3, 3 * k, { knock = 1, fx = item.fx, bag = rec })
								end)
							end, "vaso_terracotta toc")
						end
					end },
					{ 2.65, function()
						S.say(P + UP * 13, "TA-DAN!", cC, 0.6)
						S.show("props", P + UP * 3, { mode = "cube", c = SOIL, n = 6, size = 0.35 })
					end },
					{ 3, function()
						for i = 1, 3 do
							S.fade(pots[i].body, 0.3)
							S.fade(pots[i].rim, 0.3)
						end
					end },
				})
			end, "vaso_terracotta")
		end,
	}
end
