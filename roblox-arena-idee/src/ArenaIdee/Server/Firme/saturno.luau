-- SATURNO (stella D): il pianeta scende lento davanti a te e si posa sospeso. Il suo anello si stacca
-- ("ANELLO VIA!"): diventa un disco che ronza, vola sul nemico (cerchio d'avviso) e lo taglia; poi
-- allarga l'orbita e fa un giro intero intorno al pianeta (anelli d'avviso sul percorso) falciando chi
-- c'e' sulla strada. Infine torna al suo posto con un "CLONK", e il pianeta risale nel cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			dir = dir or S.dir(u)
			local sz = math.clamp(item.size or 1, 0.7, 2)
			local beige = item.colors[1] or Color3.fromRGB(225, 200, 150)
			local ochre = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(215, 160, 70))
			local H = 6 * sz
			local center = S.ground(G.pos(u) + dir * 9) + UP * (H * 0.7 + 2)
			local planet = S.prop("planet", "saturn", { beige, ochre }, H)
			S.remove(planet, 6.2)
			local D = H * 1.9
			local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.4, D, D), color = ochre, neon = true, transp = 0.25, life = 6.2 })
			local ringPos = center
			local tilt = 0.35
			local spin = 0
			local planetY = 45
			S.loop(function(dt)
				if not (planet.Parent and ring.Parent) then
					return false
				end
				spin = spin + dt * 1.5
				S.place(planet, CFrame.new(center + UP * planetY) * CFrame.Angles(0, spin * 0.4, 0.3))
				ring.CFrame = CFrame.new(ringPos + UP * planetY) * CFrame.Angles(tilt, spin * 6, 0) * FLAT
				return true
			end, 6.2)
			S.warn(S.ground(center), H, 0.9, beige)
			S.anim(0.9, function(a)
				planetY = 45 * (1 - S.ease.out(a))
			end, function()
				S.shake(center, 1)
				S.show("ring", center, { c = ochre, n = 2, r = H * 1.5 })
			end)

			local seen = {}
			S.seq({
				{ 1.1, function()
					if not (S.alive(rec) and u.alive and ring.Parent) then
						return
					end
					local e = S.enemy(u, 40)
					local land = e and S.ground(G.pos(e)) or S.ground(center + dir * 14)
					S.say(planet, "ANELLO VIA!", ochre, 0.9)
					S.warn(land, 4.5, 0.7, ochre)
					S.anim(0.25, function(a)
						tilt = 0.35 * (1 - a)
					end)
					-- vola sul bersaglio e taglia
					G.after(0.7, function()
						local from = ringPos
						local to = land + UP * 1.5
						S.anim(0.3, function(a)
							ringPos = from:Lerp(to, S.ease.inOut(a))
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.hit(u, land, 4.5, 10 * k, { knock = 25, fx = item.fx, bag = rec })
							S.show("label", land + UP * 3, { tx = "ZING!", c = ochre })
							S.show("sparkle", land, { c = ochre, n = 8 })
							-- l'orbita larga intorno al pianeta: avviso sul percorso
							local R = math.max(6, (Vector3.new(land.X - center.X, 0, land.Z - center.Z)).Magnitude)
							S.show("ring", S.ground(center), { c = ochre, n = 2, r = R })
							for i = 0, 5 do
								local ang = i / 6 * math.pi * 2
								S.warn(S.ground(center + Vector3.new(math.cos(ang) * R, 0, math.sin(ang) * R)), 3, 0.6, ochre)
							end
							local a0 = math.atan2(land.Z - center.Z, land.X - center.X)
							local last = ringPos
							G.after(0.6, function()
								S.anim(1.2, function(a)
									if not (S.alive(rec) and u.alive) then
										return
									end
									local ang = a0 + a * math.pi * 2
									local p = S.ground(center + Vector3.new(math.cos(ang) * R, 0, math.sin(ang) * R)) + UP * 1.5
									ringPos = p
									S.sweep(u, last, p, 2.5, 7 * k, { knock = 35, fx = item.fx, bag = rec }, seen)
									last = p
								end, function()
									-- torna al pianeta
									local back = ringPos
									S.anim(0.4, function(a)
										ringPos = back:Lerp(center, S.ease.out(a))
										tilt = 0.35 * a
									end, function()
										S.show("label", center + UP * (H * 0.6), { tx = "CLONK", c = beige })
									end)
								end)
							end, "firma")
						end)
					end, "firma")
				end },
				{ 5.1, function()
					if planet.Parent then
						S.anim(0.9, function(a)
							planetY = 45 * a * a
						end)
						S.fade(ring, 0.8, function() end)
					end
				end },
			})
		end,
	}
end
