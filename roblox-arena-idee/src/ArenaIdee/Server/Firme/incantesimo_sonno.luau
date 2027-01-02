-- INCANTESIMO DEL SONNO (stella H, colpo): una nuvoletta lilla di polvere magica scende sul nemico
-- (cerchio lilla: l'avviso) e "PUFF!": lui si addormenta in piedi e russa "RONF... ZZZ". Dal naso gli si
-- gonfia una gigantesca BOLLA DEL SONNO che cresce a ogni respiro, mentre a terra si allarga un secondo
-- cerchio... finche' "POP!": la bolla scoppia, lo sveglia di soprassalto e sbalza via chi gli sta vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(200, 160, 255)
	local NIGHT = Color3.fromRGB(60, 60, 140)
	local GLOW = Color3.fromRGB(255, 250, 210)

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
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or LILAC)
			local P, e, bubble
			local puffs = {}
			S.say(u.model, "NINNA... OH!", c, 0.7)
			S.seq({
				-- la nuvoletta di polvere scende
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					S.warn(P, 4.5, 0.7, c)
					for i = 1, 3 do
						puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 2, 2.6), color = (i == 2) and c or NIGHT, transp = 0.25, life = 1.6 })
					end
					S.anim(0.7, function(a)
						for i = 1, 3 do
							local p = puffs[i]
							if p.Parent then
								local ang = i * 2.1 + a * 4
								p.CFrame = CFrame.new(P + UP * (11 - 6 * a) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.6)
							end
						end
					end)
					S.show("sparkle", P + UP * 8, { c = GLOW, n = 10 })
				end },
				{ 0.9, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("label", P + UP * 6, { tx = "PUFF!", c = c, size = 1 })
					S.show("smoke", P + UP * 2, { c = c, n = 8 })
					for i = 1, 3 do
						S.fade(puffs[i], 0.3)
					end
					local n, list = S.hit(u, P, 4.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					for j = 1, n do
						S.status(list[j].u, "sleep", 1.4, 1, u)
					end
					if e and e.alive and e.model then
						S.say(e.model, "RONF... ZZZ", GLOW, 1.1)
						S.show("glyphs", e, { tx = "ZZZ", c = GLOW, n = 5, mode = "rise", dur = 1.2 })
					end
					-- la bolla del sonno si gonfia a ogni respiro
					bubble = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Glass", transp = 0.45, life = 2 })
					S.anim(1.3, function(a, dt)
						if not bubble.Parent then
							return
						end
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						local s = 1 + 5 * a + math.sin(a * 18) * 0.5
						bubble.Size = Vector3.new(s, s, s)
						bubble.CFrame = CFrame.new(P + UP * (2.5 + s * 0.45))
					end)
				end },
				{ 1.5, function()
					if S.alive(rec) and P then
						S.warn(P, 7, 0.7, c)
					end
				end },
				-- POP!
				{ 2.2, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					local at = (bubble and bubble.Parent) and bubble.Position or (P + UP * 4)
					S.remove(bubble)
					S.show("label", at + UP * 3, { tx = "POP!", c = GLOW, size = 1.4 })
					S.show("ring", P, { c = c, r = 7 })
					S.show("confetti", at, { c = c, c2 = GLOW, n = 16 })
					S.fx("pulse", { c = c, pos = P, r = 7 })
					S.hit(u, P, 7, 8 * k, { knock = 35, up = 12, fx = item.fx, bag = rec })
				end },
			})
		end,
	}
end
