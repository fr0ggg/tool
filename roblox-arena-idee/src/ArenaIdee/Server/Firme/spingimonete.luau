-- SPINGIMONETE (stella I, strike): la pioggia di monete normale resta. In piu' sopra il nemico compare il
-- ripiano della macchinetta delle monetine, pieno fino al bordo, col pistone che va avanti e indietro:
-- "QUASI... QUASI...". Alla prima spinta cade una moneta sola ("TIN!", cerchietto piccolo); alla seconda
-- frana tutto il mucchio: "JACKPOT!", un torrente di monete d'oro in testa e coriandoli dorati.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 50)
	local GLASS = Color3.fromRGB(190, 230, 255)
	local RED = Color3.fromRGB(220, 50, 60)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local gold = item.colors[1] or GOLD
			local c = G.fxColor(item.fx, item.colors[2] or GOLD)
			local st = { amp = 0.6 }
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 15))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					st.P, st.d = P, d
					local top = P + UP * 10 - d * 3
					local back = top - d * 3.5
					local face = S.face(top, d)
					-- il ripiano: pianale, vetri ai lati, pistone sul fondo, monete sul bordo
					st.parts = {
						S.part({ size = Vector3.new(8, 0.4, 7), cf = face * CFrame.new(0, 0, 0), color = RED, mat = "Metal", life = 3.3 }),
						S.part({ size = Vector3.new(0.2, 3, 7), cf = face * CFrame.new(4, 1.5, 0), color = GLASS, transp = 0.6, mat = "Glass", life = 3.3 }),
						S.part({ size = Vector3.new(0.2, 3, 7), cf = face * CFrame.new(-4, 1.5, 0), color = GLASS, transp = 0.6, mat = "Glass", life = 3.3 }),
					}
					st.pusher = S.part({ size = Vector3.new(7.6, 1.2, 1.4), color = Color3.fromRGB(230, 230, 235), mat = "Metal", life = 3.3 })
					st.coins = {}
					for i = 1, 7 do
						local off = Vector3.new(-3.3 + (i - 1) * 1.1, 0.35, 2.6 + (i % 2) * 0.5)
						st.coins[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.5, 1.5), color = gold, mat = "Metal", life = 3.3,
							cf = face * CFrame.new(off.X, off.Y, -off.Z) * FLAT })
					end
					S.loop(function(dt, t)
						if not st.pusher.Parent then
							return false
						end
						local z = 1.5 + st.amp * (1 + math.sin(t * 7))
						st.pusher.CFrame = S.face(back + d * z + UP * 0.8, d)
						return true
					end, 3.3)
					S.warn(P, 2.5, 0.75, c)
					S.say(st.pusher, "QUASI... QUASI...", gold, 0.9)
				end },
				-- prima spinta: cade una moneta sola
				{ 0.95, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					local coin = st.coins[4]
					if coin and coin.Parent then
						st.coins[4] = nil
						S.fly(coin, coin.Position, st.P + UP * 0.3, 0.25, 0, function()
							S.show("label", st.P + UP * 5, { tx = "TIN!", c = gold, size = 0.8 })
							S.hit(u, st.P, 2.5, 3 * k, { knock = 4, stun = 0.3, fx = item.fx, bag = rec })
							S.fade(coin, 0.6)
						end, 3)
					end
				end },
				{ 1.3, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					st.amp = 1.6
					S.warn(st.P, 6, 0.9, c)
					S.show("label", st.P + UP * 13, { tx = "CI SIAMO!", c = Color3.new(1, 1, 1), size = 0.9 })
					S.show("shake", st.P + UP * 10, { r = 12, size = 0.4 })
				end },
				-- seconda spinta: frana tutto
				{ 2.2, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					local P = st.P
					local fall = {}
					for i = 1, 7 do
						if st.coins[i] and st.coins[i].Parent then
							fall[#fall + 1] = st.coins[i]
						end
					end
					for i = 1, 8 do
						fall[#fall + 1] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.5, 1.5), color = gold, mat = "Metal", life = 1.6,
							cf = CFrame.new(P + UP * 10 + st.d * 0.5) * FLAT })
					end
					for i = 1, #fall do
						local a = i * 2.4
						local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * (1 + (i % 4) * 1.2)) + UP * 0.2
						S.fly(fall[i], fall[i].Position, to, 0.3 + (i % 3) * 0.06, 0, nil, 2)
						S.remove(fall[i], 1.4)
					end
					S.show("label", P + UP * 8, { tx = "JACKPOT!", c = gold, size = 1.5 })
					S.show("confetti", P + UP * 4, { c = gold, c2 = Color3.new(1, 1, 1), n = 18 })
					S.fx("coins", { pos = P })
					S.shake(P, 0.7)
					S.hit(u, P, 6, 8 * k, { knock = 14, up = 10, fx = item.fx, bag = rec })
					st.amp = 0
				end },
				{ 2.7, function()
					for i = 1, #(st.parts or {}) do
						S.fade(st.parts[i], 0.5)
					end
					if st.pusher then
						S.fade(st.pusher, 0.5)
					end
				end },
			})
		end,
	}
end
