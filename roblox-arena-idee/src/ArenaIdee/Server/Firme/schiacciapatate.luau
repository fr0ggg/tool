-- SCHIACCIAPATATE (stella I, strike): sopra il nemico compare uno schiacciapatate gigante con la griglia
-- piena di buchi (cerchio d'avviso). "SPLOF!": cala e schiaccia, e da sotto schizzano via tre patate che
-- rimbalzano dove sono segnate. Poi preme ancora piu' forte, "E SCHIACCIA!": dai buchi della griglia escono
-- a spruzzo vermicelli di pure' che lanciano in aria, e resta una pozza di pure' che rallenta chi ci passa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MASH = Color3.fromRGB(250, 225, 150)
	local POTATO = Color3.fromRGB(190, 145, 80)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local cS = item.colors[1] or Color3.fromRGB(190, 195, 205)
			local cR = item.colors[2] or Color3.fromRGB(210, 50, 50)
			local c = G.fxColor(item.fx, MASH)
			local R = 5 * sz
			local st = { y = 14 }
			local plate = S.part({ shape = "Cylinder", size = Vector3.new(0.5, R * 1.7, R * 1.7), color = cS, mat = "DiamondPlate", life = 3.4 })
			local rod = S.part({ size = Vector3.new(0.6, 6, 0.6), color = cS, mat = "Metal", life = 3.4 })
			local grip = S.part({ shape = "Cylinder", size = Vector3.new(4 * sz, 1, 1), color = cR, life = 3.4 })
			local P
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or (typeof(spot) == "Vector3" and spot or S.front(u, 14)))
				S.loop(function(dt, t)
					if not (plate.Parent and S.alive(rec)) then
						return false
					end
					local base = P + UP * (st.y + 0.3)
					plate.CFrame = CFrame.new(base) * CFrame.Angles(0, 0, math.pi / 2)
					rod.CFrame = CFrame.new(base + UP * 3.2)
					grip.CFrame = CFrame.new(base + UP * 6.5)
					return true
				end, 3.2)
				S.warn(P, R, 0.9, c)
				S.say(plate, "SCHIACCIA!", cR, 0.7)
				local function press(depth, t)
					local y0 = st.y
					S.anim(t, function(a)
						st.y = y0 + (depth - y0) * a * a
					end)
				end
				local function lift(h, t)
					local y0 = st.y
					S.anim(t, function(a)
						st.y = y0 + (h - y0) * S.ease.out(a)
					end)
				end
				S.seq({
					{ 0.7, function()
						press(0, 0.18)
					end },
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLOF!", c = c, size = 1.2 })
						S.fx("thud", { pos = P, r = R })
						S.hit(u, P, R, 6 * k, { knock = 10, fx = item.fx, bag = rec })
						lift(4, 0.4)
						-- tre patate schizzano fuori
						for i = 1, 3 do
							local a = i * math.pi * 2 / 3 + 0.4
							local Q = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (R + 3))
							S.warn(Q, 2, 0.6, POTATO)
							local pot = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.2, 1.2) * sz, color = POTATO, mat = "Sand", life = 1.4 })
							S.fly(pot, P + UP, Q + UP * 0.6, 0.6, 5, function()
								if S.alive(rec) and u.alive then
									S.hit(u, Q, 2, 3 * k, { knock = 12, fx = item.fx, bag = rec })
									S.show("label", Q + UP * 3, { tx = "PATATA!", c = POTATO, size = 0.7 })
								end
								S.fade(pot, 0.4)
							end, 2)
						end
						S.warn(P, R, 0.9, cR)
					end },
					{ 1.6, function()
						press(-0.2, 0.15)
						S.say(grip, "E SCHIACCIA!", cR, 0.6)
					end },
					-- il pure' esce dai buchi
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("shake", P, { r = 20, size = 0.6 })
						for i = 1, 5 do
							local a = i * math.pi * 2 / 5
							local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R * 0.45 + UP * 0.6
							local worm = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.7, 0.7), color = MASH, mat = "Sand", life = 1 })
							S.anim(0.3, function(b)
								if worm.Parent then
									local h = 0.5 + 4 * S.ease.out(b)
									worm.Size = Vector3.new(h, 0.7, 0.7)
									worm.CFrame = CFrame.new(q + UP * h / 2) * CFrame.Angles(0, 0, math.pi / 2)
								end
							end, function()
								S.fade(worm, 0.4)
							end)
						end
						S.show("props", P + UP * 2, { mode = "ball", c = MASH, n = 12, size = 0.4 })
						S.hit(u, P, R, 7 * k, { knock = 14, up = 32, fx = item.fx, bag = rec })
						local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, R * 2.2, R * 2.2), cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = MASH, mat = "Sand", life = 1.6 })
						S.fade(pool, 1.5)
						lift(16, 0.5)
					end },
					-- la pozza di pure' rallenta chi ci resta
					{ 2.5, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, R * 1.1, 2 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
						end
						S.fade(plate, 0.3)
						S.fade(rod, 0.3)
						S.fade(grip, 0.3)
					end },
				})
			end, "schiacciapatate")
		end,
	}
end
