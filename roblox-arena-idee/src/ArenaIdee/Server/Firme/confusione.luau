-- CONFUSIONE (stella K, strike): il gran pasticcio che fa perdere la strada resta. In piu' accanto al
-- nemico spunta un PALO DELLE INDICAZIONI con quattro frecce colorate che girano ognuna per conto suo
-- ("DI QUA? DI LA'?"), mentre a terra si accende il cerchio. Una dopo l'altra le frecce si fermano tutte
-- puntate su di lui: "DI QUA!"... poi si staccano e gli volano addosso, e lui non sa piu' dov'e'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(190, 140, 255)
	local ORANGE = Color3.fromRGB(255, 150, 50)
	local POLE = Color3.fromRGB(150, 150, 160)
	local COLS = { Color3.fromRGB(255, 90, 90), Color3.fromRGB(90, 200, 255), Color3.fromRGB(120, 220, 110), Color3.fromRGB(255, 210, 60) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or LILAC)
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
				local Q = P + Vector3.new(-d.Z, 0, d.X) * 4.5
				local toP = G.flatDir(Q, P)
				local aim = math.atan2(-toP.X, -toP.Z)
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.4, 0.4), color = POLE, mat = "Metal", life = 3, cf = CFrame.new(Q - UP * 3.5) * CFrame.Angles(0, 0, math.pi / 2) })
				local arrows = {}
				for i = 1, 4 do
					arrows[i] = {
						board = S.part({ size = Vector3.new(0.15, 0.6, 2.6), color = COLS[i], life = 3 }),
						tip = S.part({ size = Vector3.new(0.8, 0.6, 0.8), color = COLS[i], life = 3 }),
						yaw = math.random() * 6,
						spd = (i % 2 == 0 and -1 or 1) * (5 + i * 2),
						h = 3.6 + 0.85 * i,
						fly = false,
					}
				end
				local st = { rise = 0 }
				S.loop(function(dt)
					if not pole.Parent then
						return false
					end
					pole.CFrame = CFrame.new(Q + UP * (3.5 * st.rise * 2 - 3.5)) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 4 do
						local a = arrows[i]
						if not a.fly and a.board.Parent then
							a.yaw = a.yaw + a.spd * (dt or 0.03)
							local cf = CFrame.new(Q + UP * (a.h - 7 * (1 - st.rise))) * CFrame.Angles(0, a.yaw, 0)
							a.board.CFrame = cf * CFrame.new(0, 0, -1.3)
							a.tip.CFrame = cf * CFrame.new(0, 0, -2.7) * CFrame.Angles(0, math.pi / 4, 0)
						end
					end
					return true
				end, 3)
				S.anim(0.35, function(a)
					st.rise = S.ease.back(a)
				end)
				S.warn(P, 4, 1.5, c)
				S.say(Q + UP * 8.5, "DI QUA? DI LA'?", ORANGE, 0.8)
				-- le frecce si fermano una alla volta puntate sul nemico
				for i = 1, 4 do
					G.after(0.55 + 0.17 * i, function()
						local a = arrows[i]
						a.spd = 0
						local y0 = a.yaw
						local target = aim + math.floor((y0 - aim) / (2 * math.pi) + 0.5) * 2 * math.pi
						S.anim(0.12, function(f)
							a.yaw = y0 + (target - y0) * f
						end)
						if i == 4 then
							S.show("label", Q + UP * 8, { tx = "DI QUA!", c = c, size = 1.1 })
						end
					end, "confusione")
				end
				-- volano addosso al nemico
				for i = 1, 4 do
					G.after(1.5 + 0.12 * i, function()
						local a = arrows[i]
						a.fly = true
						if not a.board.Parent then
							return
						end
						S.remove(a.tip)
						S.fly(a.board, a.board.Position, P + UP * 2.5, 0.18, 0.5, function()
							S.remove(a.board)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("pop", { c = COLS[i], pos = P + UP * 2, r = 2 })
							local last = i == 4
							local _, list = S.hit(u, P, 4, (last and 6 or 3) * k, { knock = last and 20 or 4, up = last and 8 or nil, fx = item.fx, bag = rec })
							if last then
								S.show("label", P + UP * 7, { tx = "DOVE SONO?", c = ORANGE, size = 1.3 })
								S.show("glyphs", P + UP * 3, { tx = "?", c = c, n = 10 })
								for j = 1, #list do
									S.status(list[j].u, "confuse", 2.2, 1, u)
								end
							end
						end)
					end, "confusione")
				end
				G.after(2.3, function()
					S.fade(pole, 0.4)
				end, "confusione")
			end, "confusione")
		end,
	}
end
