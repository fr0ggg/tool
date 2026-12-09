-- GIAVELLOTTO (stella F, lancio): per terra si disegna la pedana con le linee bianche delle misure fino
-- al nemico e un cerchio dove cadra'. Il giavellotto parte altissimo, ricade di punta e lo pianta a
-- terra ("PICCHETTATO!", resta bloccato). Poi l'asta piantata vibra come un righello sul bordo del banco,
-- "DOIOIOIOING!", e l'onda della vibrazione si allarga per terra. Il pubblico chiede "BIS! BIS!": l'asta
-- si sfila da sola, sale dritta in cielo e ricade di nuovo sul nemico: "SECONDO LANCIO, CENTRO!".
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
			local land, target
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive and spear.Parent) then
						return
					end
					local e = S.enemy(u, 55)
					target = e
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
					S.anim(0.28, function(a)
						if spear.Parent then
							S.place(spear, base * CFrame.Angles(math.sin(a * 60) * 0.12 * (1 - a), 0, 0))
						end
					end)
				end },
				{ 1.3, function()
					if not (land and S.alive(rec)) then
						return
					end
					-- l'asta vibra come un righello sul bordo del banco
					S.show("label", land + UP * 6, { tx = "DOIOIOIOING!", c = c, size = 1.1 })
					S.warn(land, 5, 0.8, cHit)
				end },
				{ 1.4, function()
					if spear.Parent then
						local base = S.cf(spear)
						S.anim(0.8, function(a)
							if spear.Parent then
								S.place(spear, base * CFrame.Angles(math.sin(a * 70) * 0.3, 0, math.sin(a * 55) * 0.15))
							end
						end)
					end
				end },
				{ 2.1, function()
					if not (land and S.alive(rec) and u.alive) then
						return
					end
					S.show("ring", land + UP * 0.3, { c = c, r = 5, n = 3 })
					S.fx("pulse", { c = c, pos = land, r = 5 })
					S.hit(u, land, 5, 4 * k, { knock = 10, fx = item.fx, bag = rec })
				end },
				{ 2.25, function()
					if not (land and S.alive(rec) and u.alive and spear.Parent) then
						return
					end
					-- si sfila da terra e sale dritto per il bis
					S.say(u.model, "BIS! BIS!", GOLD, 0.7)
					if target and target.alive then
						land = S.ground(G.pos(target))
					end
					S.warn(land, 3.5, 0.85, GOLD)
					local p0 = S.cf(spear).Position
					local top = land + UP * 16
					S.anim(0.4, function(a)
						if spear.Parent then
							local p = p0:Lerp(top, S.ease.out(a))
							S.place(spear, CFrame.new(p) * CFrame.Angles(0, a * 8, 0))
						end
					end, function()
						S.anim(0.4, function(a)
							if spear.Parent then
								local p = top:Lerp(land + UP * 1.2, a * a)
								S.place(spear, CFrame.new(p) * CFrame.Angles(math.pi, 0, 0))
							end
						end)
					end)
				end },
				{ 3.1, function()
					if not (land and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", land + UP * 5, { tx = "SECONDO LANCIO, CENTRO!", c = GOLD, size = 1.2 })
					S.show("confetti", land + UP * 3, { c = GOLD, c2 = c, n = 20 })
					S.fx("crater", { pos = land, r = 2.5 })
					S.hit(u, land, 3.5, 7 * k, { knock = 26, up = 10, fx = item.fx, bag = rec })
				end },
				{ 3.6, function()
					if spear.Parent then
						S.fade(spear, 0.4)
					end
				end },
			})
		end,
	}
end
