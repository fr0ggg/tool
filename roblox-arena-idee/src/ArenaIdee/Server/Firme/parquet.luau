-- PARQUET (stella Q, move): la scivolata in calzini che travolge resta. In piu' da te fino al nemico si
-- posa da solo un parquet a spina di pesce, listone dopo listone: "CLIC! CLIC! CLIC!" ("PAVIMENTO NUOVO!").
-- Ma un listone e' montato male e lo sanno tutti: parte uno SCRICCHIOLIO che corre lungo la strada, e ogni
-- listone salta su al suo passaggio (la striscia e il cerchio avvisano). In fondo, sotto il nemico, c'e'
-- quello storto: "SCRIIIC..." "TAC!", si alza di scatto come una molla e lo lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(215, 170, 115)
	local DARK = Color3.fromRGB(160, 110, 65)
	local N = 10

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cA = item.colors[1] or LIGHT
			local cB = item.colors[2] or DARK
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 225, 140))
			G.after(0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				local dist = math.max(6, (Vector3.new(P.X, 0, P.Z) - Vector3.new(O.X, 0, O.Z)).Magnitude)
				local L = 3.4
				local boards = {}
				for i = 1, N do
					local q = O + d * (dist * i / N) + UP * 0.12
					local yaw = ((i % 2 == 0) and 0.78 or -0.78)
					boards[i] = { q = q, yaw = yaw, lift = 0, p = S.part({ size = Vector3.new(1.4, 0.25, 3.6), color = (i % 2 == 0) and cA or cB, mat = "Wood", transp = 1, life = L }) }
				end
				local big = boards[N]
				big.p.Size = Vector3.new(2.6, 0.35, 5)
				local st = { tilt = 0 }
				S.loop(function(dt, t)
					if not boards[1].p.Parent then
						return false
					end
					for i = 1, N do
						local b = boards[i]
						local cf = S.face(b.q + UP * (b.lift * 1.2), d) * CFrame.Angles(0, b.yaw, 0)
						if i == N then
							cf = cf * CFrame.new(0, 0, -2.5) * CFrame.Angles(st.tilt, 0, 0) * CFrame.new(0, 0, 2.5)
						end
						b.p.CFrame = cf * CFrame.Angles(b.lift * 0.5, 0, 0)
					end
					return u.alive
				end, L)
				-- 1) il parquet si posa listone dopo listone
				for i = 1, N do
					G.after(i * 0.04, function()
						local b = boards[i]
						if b.p.Parent then
							b.p.Transparency = 0
							if i % 3 == 0 then
								S.show("label", b.q + UP * 2, { tx = "CLIC!", c = cA, size = 0.5 })
							end
						end
					end, "parquet posa")
				end
				S.say(u.model, "PAVIMENTO NUOVO!", cA, 0.6)
				local mid = (O + P) / 2 + UP * 0.06
				S.part({ size = Vector3.new(3, 0.1, dist), cf = CFrame.lookAt(mid, P + UP * 0.06), color = c, neon = true, transp = 0.65, life = 1.3 })
				S.warn(P, 3.6, 1.6, c)
				-- 2) lo scricchiolio corre lungo la strada e i listoni saltano su
				local seen = {}
				G.after(0.55, function()
					S.show("label", O:Lerp(P, 0.4) + UP * 4, { tx = "SCRIC... SCRIC...", c = cB, size = 0.8 })
				end, "parquet scric")
				for i = 1, N - 1 do
					G.after(0.6 + i * 0.07, function()
						local b = boards[i]
						if not (b.p.Parent and u.alive) then
							return
						end
						S.anim(0.22, function(a)
							b.lift = math.sin(a * math.pi)
						end)
						S.hit(u, b.q, 2, 2 * k, { knock = 6, up = 6, slow = 1, fx = item.fx, bag = bag, skip = seen })
						local list = S.targets(u.team, b.q, 2)
						for j = 1, #list do
							seen[list[j].u] = true
						end
					end, "parquet onda")
				end
				-- 3) il listone storto sotto il nemico
				G.after(1.2, function()
					S.show("label", P + UP * 6, { tx = "SCRIIIC...", c = cB, size = 0.9 })
					S.anim(0.3, function(a)
						st.tilt = math.sin(a * 30) * 0.06
					end)
				end, "parquet storto")
				G.after(1.55, function()
					if not u.alive then
						return
					end
					S.anim(0.12, function(a)
						st.tilt = 1.1 * a
					end, function()
						S.anim(0.4, function(a)
							st.tilt = 1.1 * (1 - S.ease.bounce(a))
						end)
					end)
					S.show("label", P + UP * 7, { tx = "TAC!", c = cA, size = 1.4 })
					S.show("props", P + UP, { mode = "wedge", c = cB, n = 6, size = 0.4 })
					S.hit(u, P, 3.6, 8 * k, { knock = 12, up = 38, stun = 0.4, fx = item.fx, bag = bag })
				end, "parquet tac")
				G.after(2.7, function()
					for i = 1, N do
						S.fade(boards[i].p, 0.4)
					end
				end, "parquet via")
			end, "parquet")
		end,
	}
end
