-- CARTELLINO ROSSO (stella D): fischio lungo "FRRRIII!", il cartellino rosso vola sopra il nemico piu'
-- vicino e resta li' a girare acceso, con il cerchio rosso sotto. Da destra e da sinistra arrivano due
-- grandi mani bianche. Se e' ancora nel cerchio: "ESPULSO!", lui protesta "MA COSA?!" stordito, le mani
-- lo prendono sotto le braccia e dopo un attimo lo scaraventano lontano da te, fuori dalla mischia.
-- Se scappa, le mani si chiudono sul vuoto: "CLAP!" e il cartellino cade a terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 20, 30)
	local GLOVE = Color3.fromRGB(245, 245, 245)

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
			local k = S.mul(item)
			local c = item.colors[1] or RED
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			S.say(u.model, "FRRRIII!", GLOVE, 0.7)
			G.after(0.25, function()
				local e = S.enemy(u, 35)
				if not (S.alive(rec) and u.alive and e) then
					return
				end
				local tp = S.ground(G.pos(e))
				local side = Vector3.new(-G.flatDir(G.pos(u), tp).Z, 0, G.flatDir(G.pos(u), tp).X)
				-- 1) il cartellino sopra di lui e le due mani
				local card = S.part({ size = Vector3.new(0.12, 2.6, 1.8) * sz, color = c, neon = true, life = 3.4 })
				local from = G.pos(u) + UP * 3
				local hands = {
					S.part({ size = Vector3.new(1.8, 2.4, 0.7) * sz, color = GLOVE, life = 3.4 }),
					S.part({ size = Vector3.new(1.8, 2.4, 0.7) * sz, color = GLOVE, life = 3.4 }),
				}
				local grab = nil
				local away = G.flatDir(G.pos(u), tp)
				local function put(center, gap, lift)
					for i = 1, 2 do
						local sgn = (i == 1) and 1 or -1
						local p = center + UP * (2 + lift) + side * sgn * gap
						hands[i].CFrame = CFrame.lookAt(p, center + UP * (2 + lift))
					end
				end
				S.warn(tp, 3.5, 0.8, c)
				S.anim(0.8, function(a)
					if card.Parent then
						card.CFrame = CFrame.new(from:Lerp(tp + UP * 7, S.ease.out(a))) * CFrame.Angles(0, a * 12, 0)
						put(tp, 9 - a * 6, 0)
					end
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local list = S.targets(u.team, tp, 3.5)
					grab = list[1] and list[1].u
					if not grab then
						S.say(tp + UP * 3, "CLAP!", GLOVE, 0.6)
						put(tp, 0.9, 0)
						S.fly(card, card.Position, tp + UP * 0.2, 0.5, 0, nil, 2)
						return
					end
					-- 2) ESPULSO!
					S.show("label", tp + UP * 9, { tx = "ESPULSO!", c = c, size = 1.4 })
					S.say(grab.model or (G.pos(grab) + UP * 3), "MA COSA?!", GLOVE, 1)
					S.hitOne(u, grab, 6 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = rec })
					S.anim(1, function(a)
						if grab.alive and hands[1].Parent then
							local g = G.pos(grab) - UP * 2
							put(g, 1.3, math.sin(a * 20) * 0.2)
							card.CFrame = CFrame.new(g + UP * 8) * CFrame.Angles(0, a * 10, 0)
						end
					end, function()
						if not (grab.alive and u.alive and S.alive(rec)) then
							return
						end
						-- 3) fuori dalla mischia
						S.hitOne(u, grab, 8 * k, { knock = 90, fx = item.fx, bag = rec })
						S.show("glyphs", grab, { tx = "!", c = c, n = 4, mode = "rise", dur = 1 })
						local g0 = G.pos(grab) - UP * 2
						S.anim(0.5, function(a)
							if hands[1].Parent then
								put(g0 + away * a * 12 + UP * a * 4, 1.3, 0)
							end
						end, function()
							S.fade(hands[1], 0.3)
							S.fade(hands[2], 0.3)
							S.fade(card, 0.3)
						end)
					end)
				end)
			end, "cartellino")
		end,
	}
end
