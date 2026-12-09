-- IMMAGINAZIONE (stella R, summon): la fantasia prende vita e tre creature buffe combattono per te, come
-- sempre. In piu' davanti a te compare un semplice SCATOLONE DI CARTONE... ma con un po' di fantasia
-- "E' UN RAZZO!": gli spuntano le alette disegnate a pennarello, "3, 2, 1... VIA!" e decolla ad arco
-- fino al nemico (il cerchio e' l'avviso), "BRUUUM!". Atterrato, "NO, E' UN CASTELLO!": dagli angoli
-- salgono quattro torrette di cartone con le bandierine e dalla torre piu' alta parte una palla di
-- carta appallottolata che gli piomba in testa: "PUM!". Poi la scatola torna una scatola e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(200, 160, 110)
	local PEN = { Color3.fromRGB(255, 90, 90), Color3.fromRGB(90, 160, 255), Color3.fromRGB(110, 210, 100), Color3.fromRGB(255, 200, 50) }

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cA = item.colors[3] or Color3.fromRGB(190, 150, 255)
			local c = G.fxColor(item.fx, cA)
			local L = 4.2
			local box = S.part({ size = Vector3.new(3, 3, 3), color = CARD, mat = "Cardboard", life = L })
			local fins, towers, flags = {}, {}, {}
			for i = 1, 4 do
				fins[i] = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.6, 1.4), color = PEN[i], transp = 1, life = L })
				towers[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.2, 1.2), color = CARD, mat = "Cardboard", life = L })
				flags[i] = S.part({ size = Vector3.new(0.1, 0.6, 1), color = PEN[i], transp = 1, life = L })
			end
			local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = Color3.fromRGB(245, 245, 240), mat = "Concrete", transp = 1, life = L })
			local d = S.dir(u, rec.ps and rec.ps.aim)
			local st = { pos = S.ground(G.pos(u) + d * 5) + UP * 1.5, tilt = 0, tow = 0 }
			local CORN = { Vector3.new(1.3, 0, 1.3), Vector3.new(-1.3, 0, 1.3), Vector3.new(1.3, 0, -1.3), Vector3.new(-1.3, 0, -1.3) }
			S.loop(function(dt, t)
				if not box.Parent then
					return false
				end
				local cf = CFrame.new(st.pos) * CFrame.Angles(st.tilt, 0, 0)
				box.CFrame = cf
				for i = 1, 4 do
					local a = i * math.pi / 2
					fins[i].CFrame = cf * CFrame.new(math.cos(a) * 1.6, -1.1, math.sin(a) * 1.6) * CFrame.Angles(0, -a, 0)
					local h = 0.1 + 3 * st.tow * (i == 1 and 1.4 or 1)
					local tp = st.pos + CORN[i] + UP * (h / 2 + 1.5)
					towers[i].Size = Vector3.new(h, 1.2, 1.2)
					towers[i].CFrame = CFrame.new(tp) * CFrame.Angles(0, 0, math.pi / 2)
					flags[i].CFrame = CFrame.new(tp + UP * (h / 2 + 0.4) + Vector3.new(0, 0, 0.5)) * CFrame.Angles(0, math.sin(t * 8 + i) * 0.4, 0)
				end
				return true
			end, L)
			S.say(box, "E' UN RAZZO!", PEN[1], 0.8)
			S.seq({
				{ 0.15, function()
					for i = 1, 4 do
						fins[i].Transparency = 0
					end
					S.show("label", st.pos + UP * 4, { tx = "3, 2, 1... VIA!", c = cA, size = 1 })
				end },
				{ 0.3, function()
					local e = S.enemy(u, 55)
					st.P = S.ground(e and G.pos(e) or (st.pos + d * 16))
					S.warn(st.P, 3.4, 0.95, c)
				end },
				{ 0.5, function()
					local from = st.pos
					S.show("smoke", from - UP, { c = Color3.fromRGB(220, 220, 220), n = 4 })
					S.anim(0.75, function(a)
						st.pos = from:Lerp(st.P + UP * 1.5, a) + UP * math.sin(a * math.pi) * 10
						st.tilt = math.sin(a * math.pi) * 0.5
					end)
				end },
				{ 1.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.tilt = 0
					print("DBG BRUM", st.P, G.pos(u))
					S.show("label", st.P + UP * 6, { tx = "BRUUUM!", c = PEN[1], size = 1.2 })
					S.shake(st.P, 0.3)
					S.hit(u, st.P, 3.4, 6 * k, { knock = 20, up = 6, fx = item.fx, bag = rec })
				end },
				{ 1.45, function()
					S.say(box, "NO, E' UN CASTELLO!", PEN[2], 0.9)
					for i = 1, 4 do
						fins[i].Transparency = 1
						flags[i].Transparency = 0
					end
					S.anim(0.4, function(a)
						st.tow = S.ease.back(a)
					end)
				end },
				{ 1.75, function()
					local e = S.enemy(u, 30)
					st.Q = S.ground(e and G.pos(e) or (st.P + d * 5))
					S.warn(st.Q, 3, 0.8, c)
					ball.Transparency = 0
					S.fly(ball, st.pos + CORN[1] + UP * 6.2, st.Q + UP * 1, 0.8, 6, nil, 2)
				end },
				{ 2.55, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local ee = S.enemy(u, 60)
					print("DBG PUM", st.Q, ee and G.pos(ee), G.pos(u))
					S.show("label", st.Q + UP * 5, { tx = "PUM!", c = PEN[4], size = 1.3 })
					S.show("confetti", st.Q + UP * 2, { c = PEN[3], c2 = PEN[4], n = 8 })
					S.hit(u, st.Q, 3, 7 * k, { knock = 16, up = 10, fx = item.fx, bag = rec })
				end },
				{ 2.9, function()
					S.anim(0.3, function(a)
						st.tow = 1 - a
					end)
					S.fade(box, 0.5)
					S.fade(ball, 0.4)
					for i = 1, 4 do
						S.fade(flags[i], 0.4)
					end
				end },
			})
		end,
	}
end
