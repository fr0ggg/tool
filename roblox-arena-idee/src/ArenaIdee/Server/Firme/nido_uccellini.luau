-- NIDO DI UCCELLINI (stella N, bomb): gli ovetti azzurri che rotolano e scoppiano restano. In piu' sopra
-- il nemico si posa un rametto col nido e tre pulcini spettinati: e' la PRIMA LEZIONE DI VOLO! Uno alla
-- volta sbattono le alucce, "PIO!", cascano giu' come sassolini e gli rimbalzano in testa (un cerchietto
-- per ognuno). Poi... ce la fanno! "VOLIAMO!": giro della morte tutti insieme e PICCHIATA finale.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 125, 80)
	local SKY = Color3.fromRGB(150, 205, 240)
	local BEAK = Color3.fromRGB(255, 165, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cC = item.colors[2] or SKY
			local c = G.fxColor(item.fx, cC)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				local branch = S.part({ shape = "Cylinder", size = Vector3.new(12, 0.6, 0.6), color = cW:Lerp(Color3.new(0, 0, 0), 0.3), mat = "Wood", life = L })
				local nest = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 3.8, 3.8), color = cW, mat = "Fabric", life = L })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.8, 2.8), color = cW:Lerp(Color3.new(0, 0, 0), 0.5), life = L })
				local ch = {}
				for i = 1, 3 do
					ch[i] = {
						body = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cC, mat = "Fabric", life = L }),
						beak = S.part({ shape = "Wedge", size = Vector3.new(0.4, 0.35, 0.5), color = BEAK, life = L }),
						wl = S.part({ size = Vector3.new(0.7, 0.15, 0.5), color = cC:Lerp(Color3.new(1, 1, 1), 0.3), life = L }),
						wr = S.part({ size = Vector3.new(0.7, 0.15, 0.5), color = cC:Lerp(Color3.new(1, 1, 1), 0.3), life = L }),
						flap = 0,
						home = (i - 2) * 1.0,
					}
				end
				local st = { y = 18 }
				local function nestPos()
					return P + UP * st.y
				end
				for i = 1, 3 do
					ch[i].pos = nestPos() + side * ch[i].home + UP * 0.9
				end
				S.loop(function(dt, t)
					if not nest.Parent then
						return false
					end
					local N = nestPos()
					branch.CFrame = CFrame.lookAt(N - UP * 0.9, N - UP * 0.9 + d) * CFrame.Angles(0, math.pi / 2, 0)
					nest.CFrame = CFrame.new(N) * CFrame.Angles(0, 0, math.pi / 2)
					hole.CFrame = CFrame.new(N + UP * 0.65) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 3 do
						local b = ch[i]
						if b.sit then
							b.pos = N + side * b.home + UP * (0.9 + math.abs(math.sin(t * 6 + i)) * 0.2)
						end
						local cf = CFrame.lookAt(b.pos, b.pos - d)
						b.body.CFrame = cf
						b.beak.CFrame = cf * CFrame.new(0, 0, -0.8) * CFrame.Angles(0, math.pi, 0)
						local w = 0.3 + math.sin(t * 35) * 0.9 * b.flap
						b.wl.CFrame = cf * CFrame.new(-0.6, 0.1, 0) * CFrame.Angles(0, 0, w) * CFrame.new(-0.35, 0, 0)
						b.wr.CFrame = cf * CFrame.new(0.6, 0.1, 0) * CFrame.Angles(0, 0, -w) * CFrame.new(0.35, 0, 0)
					end
					return S.alive(rec)
				end, L)
				for i = 1, 3 do
					ch[i].sit = true
				end
				S.anim(0.4, function(a)
					st.y = 18 - 7 * S.ease.out(a)
				end, function()
					S.say(nest, "PIO PIO?", cC, 0.6)
				end)
				local function tryFly(i, t0)
					G.after(t0, function()
						local b = ch[i]
						if not (S.alive(rec) and u.alive and b.body.Parent) then
							return
						end
						local T = S.ground(e and e.alive and G.pos(e) or P)
						S.warn(T, 3.2, 0.6, c)
						S.say(b.body, "PIO!", cC, 0.5)
						b.sit = false
						b.flap = 1
						local from = b.pos
						S.anim(0.6, function(a)
							b.pos = from:Lerp(T + UP * 4.5, a * a)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", T + UP * 7, { tx = "TOC!", c = c, size = 0.9 })
							S.hit(u, T, 3.2, 4 * k, { knock = 4, up = 10, fx = item.fx, bag = rec })
							local back = b.pos
							S.anim(0.45, function(a)
								b.pos = back:Lerp(nestPos() + side * b.home + UP * 0.9, a) + UP * (3 * 4 * a * (1 - a))
							end, function()
								b.sit = true
								b.flap = 0
							end)
						end)
					end, "nido tentativo")
				end
				tryFly(1, 0.45)
				tryFly(2, 0.95)
				G.after(1.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local T = S.ground(e and e.alive and G.pos(e) or P)
					st.T = T
					S.say(nest, "VOLIAMO!", cC, 0.9)
					S.warn(T, 4.6, 1.1, c)
					local N = nestPos()
					for i = 1, 3 do
						local b = ch[i]
						b.sit = false
						b.flap = 1
						local ph = i * 2 * math.pi / 3
						S.anim(0.85, function(a)
							local ang = ph + a * math.pi * 2
							b.pos = N + UP * (3 + math.sin(ang) * 3) + d * (math.cos(ang) * 3) + side * b.home * 1.5
						end, function()
							local from = b.pos
							S.anim(0.2, function(a)
								b.pos = from:Lerp(T + UP * 3 + side * b.home, a)
							end)
						end)
					end
				end, "nido volo")
				S.seq({
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local T = st.T or P
						S.show("label", T + UP * 7, { tx = "PICCHIATA!", c = c, size = 1.3 })
						S.show("props", T + UP * 3, { c = cC, n = 8, mode = "wedge" })
						S.hit(u, T, 4.6, 8 * k, { knock = 14, fx = item.fx, bag = rec })
						for i = 1, 3 do
							local b = ch[i]
							local from = b.pos
							local to = from + UP * 12 + side * (i - 2) * 6 + d * 4
							S.anim(0.7, function(a)
								b.pos = from:Lerp(to, a)
							end)
						end
					end },
					{ 3.0, function()
						S.fade(branch, 0.5)
						S.fade(nest, 0.5)
						S.fade(hole, 0.5)
						for i = 1, 3 do
							S.fade(ch[i].body, 0.4)
							S.fade(ch[i].beak, 0.4)
							S.fade(ch[i].wl, 0.4)
							S.fade(ch[i].wr, 0.4)
						end
					end },
				})
			end, "nido_uccellini")
		end,
	}
end
