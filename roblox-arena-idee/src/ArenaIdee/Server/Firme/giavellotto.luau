-- GIAVELLOTTO (stella F, lancio): per terra si disegna la pedana con le linee bianche delle misure fino
-- al nemico e un cerchio dove cadra'. Il giavellotto parte altissimo, ricade di punta e lo pianta a
-- terra ("PICCHETTATO!", resta bloccato). Mentre l'asta vibra spuntano tre giudici con i cartelli dei
-- voti "9.5... 9.8... 10!" e al dieci l'asta esplode in un'onda di festa: "RECORD!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local GOLD = Color3.fromRGB(255, 210, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = item.colors[1] or Color3.fromRGB(220, 190, 130)
			local cHit = G.fxColor(item.fx, Color3.fromRGB(255, 80, 60))
			local L = 4.5 * math.clamp(item.size or 1, 0.7, 1.8)
			dir = dir or S.dir(u)
			local spear = S.model(item, { height = L })
			S.remove(spear, 4)
			local from = G.pos(u) + UP * 3 + dir
			S.place(spear, CFrame.lookAt(from, from + dir) * CFrame.Angles(-math.pi / 2, 0, 0))
			local land
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive and spear.Parent) then
						return
					end
					local e = S.enemy(u, 55)
					land = S.ground(e and G.pos(e) or (from + dir * 18))
					local d = G.flatDir(G.pos(u), land)
					local side = Vector3.new(-d.Z, 0, d.X)
					local dist = (land - S.ground(G.pos(u))).Magnitude
					-- le linee delle misure sulla pedana
					for i = 1, 4 do
						local p = S.ground(G.pos(u)) + d * (dist * i / 5) + UP * 0.08
						S.part({ size = Vector3.new(0.3, 0.1, 5), cf = CFrame.lookAt(p, p + side), color = WHITE, neon = true, life = 2.4 })
					end
					S.warn(land, 3.2, 0.9, cHit)
					S.say(u.model, "HOP... HOP... VAI!", c, 0.9)
					local top = from:Lerp(land, 0.5) + UP * 16
					S.anim(0.9, function(a)
						if not spear.Parent then
							return
						end
						local p = (from:Lerp(top, a)):Lerp(top:Lerp(land + UP * 1.2, a), a)
						local tan = (top - from):Lerp(land - top, a)
						S.place(spear, CFrame.lookAt(p, p + tan) * CFrame.Angles(-math.pi / 2, 0, 0))
					end)
				end },
				{ 1.1, function()
					if not (land and S.alive(rec) and u.alive) then
						return
					end
					S.fx("crater", { pos = land, r = 2 })
					S.show("label", land + UP * 4, { tx = "PICCHETTATO!", c = c })
					local _, list = S.hit(u, land, 3.2, 8 * k, { knock = 4, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.4, 1, u)
					end
					-- l'asta piantata che vibra
					local base = S.cf(spear)
					S.anim(1.4, function(a)
						if spear.Parent then
							S.place(spear, base * CFrame.Angles(math.sin(a * 60) * 0.12 * (1 - a), 0, 0))
						end
					end)
				end },
				{ 1.3, function()
					if not (land and S.alive(rec)) then
						return
					end
					-- i tre giudici col cartello
					local votes = { "9.5", "9.8", "10!" }
					local d = G.flatDir(land, G.pos(u))
					local side = Vector3.new(-d.Z, 0, d.X)
					for i = 1, 3 do
						G.after((i - 1) * 0.35, function()
							if not S.alive(rec) then
								return
							end
							local p = land + d * 5 + side * (i - 2) * 3
							local stick = S.part({ size = Vector3.new(0.25, 3, 0.25), pos = p + UP * 1.5, color = Color3.fromRGB(150, 110, 70), life = 2 })
							local card = S.part({ size = Vector3.new(2, 1.4, 0.2), cf = CFrame.lookAt(p + UP * 3.4, p + UP * 3.4 + d), color = WHITE, life = 2 })
							S.say(card, votes[i], (i == 3) and GOLD or Color3.fromRGB(40, 40, 40), 1.6)
							S.fly(stick, p - UP * 1.5, p + UP * 1.5, 0.15, 0)
						end, "giavellotto voto")
					end
					S.warn(land, 6, 0.9, GOLD)
				end },
				{ 2.2, function()
					if not (land and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", land + UP * 5, { tx = "RECORD!", c = GOLD, size = 1.3 })
					S.show("confetti", land + UP * 3, { c = GOLD, c2 = c, n = 30 })
					S.show("ring", land + UP, { c = GOLD, r = 6 })
					S.hit(u, land, 6, 5 * k, { knock = 30, up = 10, fx = item.fx, bag = rec })
					if spear.Parent then
						S.fx("pop", { pos = S.cf(spear).Position, r = 3, c = c })
						S.remove(spear)
					end
				end },
			})
		end,
	}
end
