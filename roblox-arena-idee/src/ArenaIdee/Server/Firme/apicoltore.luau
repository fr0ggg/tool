-- APICOLTORE (stella R, summon): accanto a te spunta l'ARNIA bianca dell'apicoltore. Il tetto si alza e
-- escono sei api simpatiche (niente pungiglioni!): "BZZ! E' L'ORA DELLA MERENDA!". Insieme portano in volo
-- un gigantesco cucchiaio da miele fin sopra il nemico (il cerchio dorato e' l'avviso) e lo fanno girare:
-- un lungo FILO DI MIELE gli cola addosso e lo appiccica. Poi il cucchiaio sale e gli fa "TOC!" sulla
-- testa. Le api tornano nell'arnia salutando: "BUONA GIORNATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HONEY = Color3.fromRGB(255, 185, 40)
	local BOX = Color3.fromRGB(245, 240, 225)
	local WOOD = Color3.fromRGB(190, 140, 80)
	local BLACK = Color3.fromRGB(30, 30, 30)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.8
			rec.expires = G.now() + 4.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cY = item.colors[1] or HONEY
			local c = G.fxColor(item.fx, HONEY)
			local O = S.ground(G.pos(u))
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local A = S.ground(O + dir * 4 + side * 4)
			local L = 4.6
			local hive = S.part({ size = Vector3.new(3, 3.2, 3), color = item.colors[2] or BOX, mat = "Wood", life = L })
			hive.CFrame = S.face(A + UP * 1.6, dir)
			local roof = S.part({ size = Vector3.new(3.4, 0.5, 3.4), color = WOOD, mat = "Wood", life = L })
			local door = S.part({ size = Vector3.new(1.4, 0.3, 0.2), color = BLACK, life = L })
			door.CFrame = hive.CFrame * CFrame.new(0, -1.2, -1.5)
			local bees = {}
			for i = 1, N do
				bees[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.7, 1), color = (i % 2 == 0) and cY or HONEY, life = L })
			end
			local stick = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.35, 0.35), color = WOOD, mat = "Wood", life = L })
			local knob = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = HONEY, mat = "Wood", life = L })
			local st = { roof = 0, out = 0, at = A + UP * 4, spin = 0, low = 0, home = false }
			S.loop(function(dt, t)
				if not hive.Parent then
					return false
				end
				roof.CFrame = hive.CFrame * CFrame.new(0, 1.85 + st.roof * 1.5, 0) * CFrame.Angles(st.roof * 0.4, 0, 0)
				local tip = st.at + UP * (1 - st.low)
				stick.CFrame = CFrame.new(tip + UP * 2) * CFrame.Angles(0, st.spin, math.pi / 2)
				knob.CFrame = CFrame.new(tip) * CFrame.Angles(0, st.spin, 0)
				for i = 1, N do
					local a = i * math.pi * 2 / N + t * 5
					local ring = Vector3.new(math.cos(a), 0, math.sin(a)) * 2.2
					local p = (A + UP * 2):Lerp(tip + UP * 3.5 + ring + UP * math.sin(t * 9 + i) * 0.3, st.out)
					bees[i].CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a)))
				end
				return true
			end, L)
			S.anim(0.3, function(a)
				st.roof = a
			end)
			S.say(hive, "BZZ! E' L'ORA DELLA MERENDA!", cY, 0.9)
			S.anim(0.4, function(a)
				st.out = a
			end)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local from = st.at
				S.anim(0.5, function(a)
					st.at = from:Lerp(P + UP * 6, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 3
				end)
				S.warn(P, 3.5, 0.9, c)
				local thread
				S.seq({
					{ 0.5, function()
						S.say(P + UP * 9, "UN FILO DI MIELE...", HONEY, 0.6)
						S.anim(1.2, function(a)
							st.spin = a * 12
						end)
						thread = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.5, 0.5), color = HONEY, neon = true, transp = 0.2, life = 1.6 })
						S.anim(0.4, function(a)
							if thread.Parent then
								local h = 5 * a
								thread.Size = Vector3.new(h, 0.5, 0.5)
								thread.CFrame = CFrame.new(P + UP * (6 - h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end)
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 5, 5), color = HONEY, transp = 0.2, life = 2 })
						pool.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
						S.show("label", P + UP * 5, { tx = "SPLOTCH!", c = HONEY, size = 1.1 })
						S.hit(u, P, 3.5, 7 * k, { knock = 2, slow = 2.5, fx = item.fx, bag = rec })
						S.fade(pool, 2)
					end },
					{ 1.7, function()
						if thread then
							S.fade(thread, 0.2)
						end
						S.anim(0.4, function(a)
							st.low = -3 * S.ease.out(a)
						end)
						S.warn(P, 3, 0.7, c)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.low = -3 + 7.5 * a
						end, function()
							if S.alive(rec) and u.alive then
								S.show("label", P + UP * 5, { tx = "TOC!", c = WOOD, size = 1.2 })
								S.hit(u, P, 3, 6 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = rec })
							end
						end)
					end },
					{ 2.9, function()
						local from2 = st.at
						S.anim(0.6, function(a)
							st.at = from2:Lerp(A + UP * 4, a)
							st.low = 4.5 * (1 - a)
							st.out = 1 - a
						end)
					end },
					{ 3.6, function()
						S.say(hive, "BUONA GIORNATA!", cY, 0.6)
						S.anim(0.3, function(a)
							st.roof = 1 - a
						end)
						for _, p in ipairs({ hive, roof, door, stick, knob }) do
							S.fade(p, 0.6)
						end
						for i = 1, N do
							S.fade(bees[i], 0.4)
						end
					end },
				})
			end, "apicoltore")
		end,
	}
end
