-- DISTRUGGERE (stella G, strike): attorno al nemico si costruisce in un attimo una torretta di mattoni,
-- un piano alla volta, col cartello "DA DEMOLIRE" e il conto alla rovescia sopra (l'avviso). Allo zero
-- dal cielo piomba il peso da una tonnellata: "CRASH!", la torre esplode in mattoni che schizzano via
-- e poco dopo l'onda d'urto si allarga a terra (secondo cerchio) e sbalza lontano chi e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(180, 80, 55)
	local SIGN = Color3.fromRGB(255, 210, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(120, 120, 130))
			local R = 4.5
			local bricks = {}
			local P
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
					S.warn(P, R, 1.3, SIGN)
					S.show("count", P + UP * 7, { n = 3, tx = "GIU'!", c = SIGN })
					S.say(P + UP * 9, "DA DEMOLIRE", SIGN, 1.2)
					-- tre piani di mattoni che salgono
					for floor = 1, 3 do
						G.after((floor - 1) * 0.25, function()
							if not S.alive(rec) then
								return
							end
							for i = 1, 4 do
								local ang = (i + floor * 0.5) * math.pi / 2
								local off = Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3
								local goal = CFrame.lookAt(P + off + UP * (floor * 1.3 - 0.6), P + UP * (floor * 1.3 - 0.6))
								local b = S.part({ size = Vector3.new(3.4, 1.2, 1), color = BRICK, mat = "Brick", life = 3.6, cf = goal - UP * 1.5 })
								bricks[#bricks + 1] = b
								S.anim(0.2, function(a)
									if b.Parent then
										b.CFrame = goal - UP * 1.5 * (1 - S.ease.back(a))
									end
								end)
							end
							S.fx("build", { pos = P + UP * floor * 1.3, c = BRICK, r = 3 })
						end, "distruggere")
					end
				end },
				-- il peso dal cielo
				{ 1.15, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local w = S.model(item, { height = 5 })
					S.place(w, CFrame.new(P + UP * 45))
					S.fly(w, P + UP * 45, P + UP * 2.5, 0.35, 0, function()
						S.show("label", P + UP * 8, { tx = "CRASH!", c = c, size = 1.4 })
						S.fx("quake", { big = true, pos = P, r = 8 })
						S.fx("crater", { pos = P, r = 5 })
						S.hit(u, P, R, 12 * k, { knock = 20, up = 35, fx = item.fx, bag = rec })
						-- i mattoni schizzano via
						for i = 1, #bricks do
							local b = bricks[i]
							if b.Parent then
								local off = Vector3.new(b.Position.X - P.X, 0, b.Position.Z - P.Z)
								local out = off.Magnitude > 0.1 and off.Unit or Vector3.new(1, 0, 0)
								S.fly(b, b.Position, S.ground(P + out * (8 + (i % 3) * 2)) + UP * 0.5, 0.6, 5 + (i % 4), nil, (i % 2 == 0) and 1 or -1)
								S.fade(b, 1.4)
							end
						end
						S.warn(P, 10, 0.6, c)
						S.say(u.model, "SPACCA TUTTO!", c, 0.8)
					end)
					G.after(2.6, function()
						S.fade(w, 0.5)
					end, "distruggere")
				end },
				-- onda d'urto
				{ 2.1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("ring", P, { c = c, r = 10 })
					S.fx("nova", { big = true, c = c, pos = P, r = 10 })
					S.hit(u, P, 10, 5 * k, { knock = 55, up = 20, fx = item.fx, bag = rec })
				end },
			})
		end,
	}
end
