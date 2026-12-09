-- MACCHININA DEI CLOWN (stella M, summon): i cinque pagliacci scatenati escono come sempre. In piu' la
-- macchinina vuota riparte da sola a saltelli verso il nemico suonando la trombetta ("PEPE! PEPE!"),
-- inchioda davanti a lui e comincia a gonfiarsi e a tremare: "TROPPI PAGLIACCI!" (cerchio d'avviso).
-- Poi "SBADABAM!": si smonta tutta in un colpo, il tettuccio vola in cielo, le quattro ruote scappano
-- rotolando da tutte le parti e chi era li' davanti salta in aria tra coriandoli e fumo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIRE = Color3.fromRGB(30, 30, 30)
	local HORN = Color3.fromRGB(240, 60, 60)

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(250, 140, 30)
			local cB = item.colors[2] or Color3.fromRGB(80, 190, 70)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 60))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local A = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				A = A + d * 3
				local stop = P - d * 3
				local T = 3.4
				local body = S.part({ size = Vector3.new(2.6, 1.3, 4), color = cA, life = T })
				local cab = S.part({ size = Vector3.new(2.2, 1.4, 2), color = cB, life = T })
				local horn = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = HORN, life = T })
				local wheels, woff = {}, {}
				for i = 1, 4 do
					wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4, 1.4), color = TIRE, life = T })
					woff[i] = Vector3.new((i <= 2) and -1.4 or 1.4, -0.55, (i % 2 == 1) and -1.3 or 1.3)
				end
				local st = { pos = A, hop = 0, puff = 1, jig = 0, roll = 0, apart = false }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					if st.apart then
						return false
					end
					local j = Vector3.new(math.sin(t * 45), 0, math.cos(t * 39)) * 0.12 * st.jig
					local b = CFrame.lookAt(st.pos + UP * (1.25 + st.hop) + j, st.pos + UP * (1.25 + st.hop) + j + d)
					body.Size = Vector3.new(2.6 * st.puff, 1.3 * st.puff, 4)
					body.CFrame = b
					cab.Size = Vector3.new(2.2 * st.puff, 1.4 * st.puff, 2)
					cab.CFrame = b * CFrame.new(0, 1.3 * st.puff, 0.4)
					horn.CFrame = b * CFrame.new(1.1 * st.puff, 1 * st.puff, -1.6)
					for i = 1, 4 do
						wheels[i].CFrame = b * CFrame.new(woff[i].X * st.puff, woff[i].Y, woff[i].Z) * CFrame.Angles(st.roll, 0, 0)
					end
					return t < T
				end, T)
				S.fx("spawn", { c = cA, pos = A, r = 3 })
				S.say(horn, "PEPE! PEPE!", HORN, 0.7)
				S.anim(1.0, function(a)
					st.pos = A:Lerp(stop, a)
					st.hop = math.abs(math.sin(a * math.pi * 4)) * 0.8
					st.roll = st.roll + 0.5
				end, function()
					st.hop = 0
					S.say(cab, "TROPPI PAGLIACCI!", cB, 0.8)
					S.anim(0.6, function(a)
						st.puff = 1 + 0.35 * a
						st.jig = a * 2
					end)
				end)
				S.seq({
					{ 0.75, function()
						S.warn(P, 5.5, 0.9, c)
					end },
					{ 1.65, function()
						st.apart = true
						if not (S.alive(rec) and u.alive) then
							return
						end
						local C = st.pos + UP * 1.2
						S.show("label", P + UP * 6, { tx = "SBADABAM!", c = c, size = 1.4 })
						S.show("confetti", C + UP * 2, { c = cA, c2 = cB, n = 25 })
						S.fx("poof", { c = Color3.fromRGB(230, 230, 230), pos = C, r = 4 })
						S.shake(P, 0.8)
						S.hit(u, P, 5.5, 9 * k, { knock = 16, up = 14, fx = item.fx, bag = rec })
						S.fly(cab, cab.Position, cab.Position + UP * 9 - d * 2, 0.8, 3, function()
							S.fade(cab, 0.3)
						end, 2)
						S.fly(horn, horn.Position, P + UP * 0.4 + d * 2, 0.5, 4, function()
							S.say(horn, "PEP?", HORN, 0.5)
							S.fade(horn, 0.5)
						end)
						S.fade(body, 0.6)
						local side = Vector3.new(-d.Z, 0, d.X)
						for i = 1, 4 do
							local out = side * ((i <= 2) and -1 or 1) + d * ((i % 2 == 1) and -0.6 or 0.6)
							S.fly(wheels[i], wheels[i].Position, S.ground(C + out * 9) + UP * 0.7, 0.7, 1.5, function()
								S.fade(wheels[i], 0.3)
							end, 3)
						end
					end },
				})
			end, "macchinina clown")
		end,
	}
end
