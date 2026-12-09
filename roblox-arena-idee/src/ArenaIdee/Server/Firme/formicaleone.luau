-- FORMICALEONE (stella N, trap): l'imbuto di sabbia in cui si scivola resta. In piu' proprio accanto al
-- nemico si apre un secondo IMBUTO a cerchi che girano e dal fondo spunta il musetto della larva con due
-- pinzette: "CHI PASSA DI QUI?". Si mette a fare a palle di sabbia, "PSST! PSST! PSST!" (ogni palla ha il
-- suo cerchio), poi "GIRO GIRO!": la sabbia gira e lo trascina verso il bordo. Alla fine la larva salta
-- fuori dal fondo come un pupazzo a molla, "BU!", e la fontana di sabbia lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 195, 125)
	local DARK = Color3.fromRGB(150, 115, 60)
	local BUG = Color3.fromRGB(120, 85, 50)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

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
			local k = S.mul(item)
			local cS = item.colors[1] or SAND
			local cD = item.colors[2] or DARK
			local c = G.fxColor(item.fx, cS)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 16))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local F = S.ground(P - d * 4.5)
				local L = 3.6
				local rings = {}
				for i = 1, 3 do
					rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = (i % 2 == 1) and cS or cD, mat = "Sand", life = L })
				end
				local head = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.4, 1.8), color = BUG, life = L })
				local pinL = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.5, 1.4), color = cD, life = L })
				local pinR = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.5, 1.4), color = cD, life = L })
				local spring = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.8, 0.8), color = Color3.fromRGB(200, 200, 210), mat = "Metal", life = L })
				-- r = grandezza dell'imbuto, y = quanto e' fuori la larva, nip = pinzette che si aprono
				local st = { r = 0, y = -1.5, nip = 0, spin = 4 }
				S.loop(function(dt, t)
					if not head.Parent then
						return false
					end
					for i = 1, 3 do
						local rr = math.max(0.1, st.r * (1 - (i - 1) * 0.3))
						rings[i].Size = Vector3.new(0.2, rr * 2, rr * 2)
						rings[i].CFrame = CFrame.new(F + UP * (0.05 + i * 0.03)) * CFrame.Angles(0, t * st.spin * (i % 2 == 0 and -1 or 1), 0) * FLAT
					end
					local hc = S.face(F + UP * st.y, -d)
					head.CFrame = hc
					local o = 0.3 + 0.4 * math.abs(math.sin(t * 8)) * st.nip
					pinL.CFrame = hc * CFrame.new(-0.5, 0, -1) * CFrame.Angles(0, o, 0)
					pinR.CFrame = hc * CFrame.new(0.5, 0, -1) * CFrame.Angles(0, -o, 0)
					local sl = math.max(0.1, st.y + 0.5)
					spring.Size = Vector3.new(sl, 0.8, 0.8)
					spring.CFrame = CFrame.new(F + UP * (st.y - sl / 2)) * FLAT
					return S.alive(rec)
				end, L)
				S.fx("pit", { pos = F, r = 3 })
				S.anim(0.4, function(a)
					st.r = 3.5 * S.ease.back(a)
					st.y = -1.5 + 1.8 * a
				end)
				S.say(F + UP * 3, "CHI PASSA DI QUI?", cD, 0.8)
				st.nip = 1
				-- tre palle di sabbia, ognuna col suo cerchio
				for i = 1, 3 do
					S.seq({ { 0.1 + (i - 1) * 0.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 2.6, 0.6, c)
						local ball = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cS, mat = "Sand", life = 0.8 })
						G.after(0.1, function()
							S.fly(ball, F + UP, P + UP * 1.5, 0.5, 5, function()
								if S.alive(rec) and u.alive then
									S.show("label", P + UP * (4 + i), { tx = "PSST!", c = cS, size = 0.8 })
									S.show("props", P + UP * 2, { mode = "ball", c = cS, c2 = cD, n = 5, size = 0.3 })
									S.hit(u, P, 2.6, 2.5 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = rec })
								end
								S.remove(ball)
							end)
						end, "formicaleone palla")
					end } })
				end
				S.seq({
					{ 1.25, function()
						S.say(F + UP * 3, "GIRO GIRO!", cS, 0.7)
						S.fx("vortex", { c = cS, pos = F, r = 6, time = 1.2 })
						S.warn(P, 4, 0.6, c)
						st.spin = 12
						S.anim(0.3, function(a)
							st.r = 3.5 + 2 * a
						end)
					end },
					{ 1.85, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P + d * 1.5, 2.8, 3 * k, { knock = 16, slow = 1, fx = item.fx, bag = rec })
						end
						S.warn(F, 5.5, 0.7, cD)
						S.anim(0.6, function(a)
							st.y = 0.3 - 1.5 * a
						end)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.2, function(a)
							st.y = -1.2 + 6.5 * S.ease.back(a)
						end)
						S.show("label", F + UP * 9, { tx = "BU!", c = cD, size = 1.6 })
						S.fx("geyser", { c = cS, pos = F, r = 4 })
						S.hit(u, F, 5.5, 9 * k, { knock = 8, up = 30, fx = item.fx, bag = rec })
					end },
					{ 3.15, function()
						S.anim(0.35, function(a)
							st.y = 5.3 - 7 * a
							st.r = 5.5 * (1 - a)
						end)
					end },
				})
			end, "formicaleone imbuto")
		end,
	}
end
