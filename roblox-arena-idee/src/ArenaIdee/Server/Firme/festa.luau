-- FESTA (stella S, build): la cassa che fa ballare chi le sta vicino resta. In piu' attorno al nemico
-- spuntano quattro INVITATI tondi col cappellino e fanno il gioco del PASSA IL PACCO: il regalo salta da
-- uno all'altro girandogli attorno, sempre piu' veloce, mentre loro ballano. "STOP!": la musica si ferma e
-- il pacco resta sospeso proprio sopra di lui e trema (il cerchio e' l'avviso)... "TOCCA A TE!": si apre di
-- botto in una fontana di stelle filanti e coriandoli che lo sbalza in aria tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GUESTS = {
		Color3.fromRGB(255, 120, 160),
		Color3.fromRGB(110, 200, 255),
		Color3.fromRGB(140, 225, 110),
		Color3.fromRGB(255, 200, 70),
	}
	local BLACK = Color3.fromRGB(25, 25, 30)
	local RG = 4.6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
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
				local cA = item.colors[2] or Color3.fromRGB(255, 60, 200)
				local cB = item.colors[1] or BLACK
				local c = G.fxColor(item.fx, cA)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.5
				local guests = {}
				for i = 1, 4 do
					local ang = (i - 1) * math.pi / 2 + math.pi / 4
					local g = { home = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * RG, ang = ang }
					g.body = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = GUESTS[i], life = L })
					g.hat = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 0.7, 0.7), color = cA, life = L })
					g.pom = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = GUESTS[(i % 4) + 1], neon = true, life = L })
					g.eyeL = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = BLACK, life = L })
					g.eyeR = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = BLACK, life = L })
					guests[i] = g
				end
				local box = S.part({ size = Vector3.new(1.6, 1.6, 1.6), color = cA, life = L })
				local rib1 = S.part({ size = Vector3.new(1.7, 1.7, 0.35), color = GUESTS[4], life = L })
				local rib2 = S.part({ size = Vector3.new(0.35, 1.7, 1.7), color = GUESTS[4], life = L })
				local bow = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.5, 0.8), color = GUESTS[4], life = L })
				-- y: i ballerini escono da terra, dance: quanto ballano, gift: dove sta il pacco, shake: tremarella
				local st = { y = -3, dance = 1, lean = 0, gift = P + UP * 3, th = 0, shake = 0 }
				S.loop(function(dt, t)
					if not guests[1].body.Parent then
						return false
					end
					for i = 1, 4 do
						local g = guests[i]
						local hop = math.abs(math.sin(t * 9 + i)) * 0.7 * st.dance
						local inw = G.flatDir(g.home, P)
						local cf = CFrame.lookAt(g.home + UP * (1 + st.y + hop), g.home + UP * (1 + st.y + hop) + inw) * CFrame.Angles(-st.lean, 0, 0)
						g.body.CFrame = cf
						g.hat.CFrame = cf * CFrame.new(0, 1.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
						g.pom.CFrame = cf * CFrame.new(0, 1.95, 0)
						g.eyeL.CFrame = cf * CFrame.new(-0.4, 0.3, -0.9)
						g.eyeR.CFrame = cf * CFrame.new(0.4, 0.3, -0.9)
					end
					if box.Parent then
						local q = st.gift + Vector3.new(math.sin(t * 50), 0, math.cos(t * 43)) * st.shake
						local cf = CFrame.new(q) * CFrame.Angles(0, st.th * 2, 0)
						box.CFrame = cf
						rib1.CFrame = cf
						rib2.CFrame = cf
						bow.CFrame = cf * CFrame.new(0, 0.95, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = -3 * (1 - S.ease.back(a))
				end)
				S.say(P + UP * 7, "PASSA IL PACCO!", cA, 0.8)
				-- il pacco gira di mano in mano, sempre piu' veloce (saltella tra un invitato e l'altro)
				local w = 5
				S.seq({ { 0.3, function()
					S.loop(function(dt, t)
						if not (box.Parent and S.alive(rec)) then
							return false
						end
						w = math.min(14, w + dt * 7)
						st.th = st.th + w * dt
						local r = RG - 1.2
						st.gift = P + Vector3.new(math.cos(st.th + math.pi / 4), 0, math.sin(st.th + math.pi / 4)) * r + UP * (2.6 + math.abs(math.sin(st.th * 2)) * 1.6)
						return t < 1.25
					end, 1.3)
				end } })
				S.seq({
					{ 0.8, function()
						S.say(P + UP * 7, "PASSA! PASSA!", GUESTS[2], 0.6)
					end },
					{ 1.6, function()
						S.show("label", P + UP * 8, { tx = "STOP!", c = cA, size = 1.3 })
						st.dance = 0
						local from = st.gift
						S.anim(0.2, function(a)
							st.gift = from:Lerp(P + UP * 6, a)
							st.lean = 0.35 * a
						end)
						st.shake = 0.15
						S.warn(P, 4, 0.75, c)
					end },
					{ 1.95, function()
						S.say(P + UP * 9, "TOCCA A TE!", GUESTS[1], 0.6)
						st.shake = 0.35
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shake = 0
						S.show("label", P + UP * 7, { tx = "BOTTO!", c = GUESTS[4], size = 1.3 })
						S.show("confetti", P + UP * 6, { c = cA, c2 = GUESTS[2], n = 16 })
						S.shake(P, 0.4)
						local _, list = S.hit(u, P, 4, 10 * k, { knock = 10, up = 16, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1.5)
						end
						for i = 1, 6 do
							local ang = i * math.pi / 3
							local s = S.part({ size = Vector3.new(0.25, 0.25, 3.2), color = GUESTS[(i % 4) + 1], neon = true, life = 0.8 })
							S.fly(s, P + UP * 6, P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 8 + UP * 2, 0.6, 3, nil, 2)
						end
						for _, p in ipairs({ box, rib1, rib2, bow }) do
							S.remove(p)
						end
						st.dance = 1
						st.lean = 0
					end },
					{ 2.6, function()
						S.say(P + UP * 6, "EVVIVA!", GUESTS[3], 0.6)
					end },
					{ 3.0, function()
						for i = 1, 4 do
							local g = guests[i]
							for _, p in ipairs({ g.body, g.hat, g.pom, g.eyeL, g.eyeR }) do
								S.fade(p, 0.3)
							end
						end
					end },
				})
			end, "festa")
		end,
	}
end
