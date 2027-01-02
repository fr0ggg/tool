-- BIG BANG (stella E, colpo dal cielo): nel punto mirato compare un puntino bianco che vibra,
-- con un grande cerchio attorno: per un secondo attira piano chi e' vicino... si stringe ancora di piu'
-- e poi "BANG!": esplode in un piccolo universo. Stelline e tre pianeti colorati (uno con l'anello)
-- partono a spirale dal centro allargandosi sempre di piu' e travolgono chi incontrano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local PLANETS = { Color3.fromRGB(90, 160, 255), Color3.fromRGB(255, 120, 60), Color3.fromRGB(120, 230, 140) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 210, 90))
			local R = math.clamp(((item.p and item.p.radius) or 16) * 0.65 * math.sqrt(item.size or 1), 8, 16)
			local P
			local dot = S.part({ size = Vector3.new(0.4, 0.4, 0.4), shape = "Ball", color = WHITE, neon = true, life = 2 })
			local halo = S.part({ size = Vector3.new(2, 2, 2), shape = "Ball", color = c, neon = true, transp = 0.75, life = 2 })
			dot.Transparency = 1
			halo.Transparency = 1
			S.seq({
				-- il puntino: bersaglio scelto e bloccato
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 20)
					dot.Transparency = 0
					halo.Transparency = 0.75
					S.warn(P, R, 1.5, WHITE)
					S.say(P + UP * 4, "...", WHITE, 1)
					S.anim(1.3, function(a, dt)
						if not dot.Parent then
							return
						end
						local j = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 0.25
						local s = 0.4 + a * 0.6
						dot.Size = Vector3.new(s, s, s)
						dot.CFrame = CFrame.new(P + UP * 3 + j)
						local hs = 2 + a * 3 - (a > 0.8 and (a - 0.8) * 20 or 0)
						halo.Size = Vector3.new(hs, hs, hs)
						halo.CFrame = dot.CFrame
						-- attira piano chi e' vicino
						if a < 0.8 and u.alive then
							local list = S.targets(u.team, P, R + 2)
							for i = 1, #list do
								local o = list[i].u
								local d = Vector3.new(P.X - G.pos(o).X, 0, P.Z - G.pos(o).Z)
								if d.Magnitude > 1 then
									G.pull(o, d.Unit * 5 * (dt or 0.03))
								end
							end
						end
					end)
				end },
				-- BANG
				{ 1.7, function()
					S.remove(dot)
					S.remove(halo)
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.flash(P + UP * 3, WHITE, R)
					S.show("label", P + UP * 6, { tx = "BANG!", c = c, size = 1.4 })
					S.show("firework", P, { c = c, c2 = WHITE, n = 6 })
					S.show("flash", P, { c = WHITE, r = R * 2 })
					S.shake(P, 2)
					S.hit(u, P, R * 0.7, 12 * k, { knock = 50, up = 20, fx = item.fx, bag = rec })
					-- il piccolo universo: pianeti e stelline a spirale
					local bodies = {}
					for i = 1, 3 do
						local s = 1.6 + i * 0.3
						bodies[#bodies + 1] = { p = S.part({ size = Vector3.new(s, s, s), shape = "Ball", color = PLANETS[i], life = 2.3 }), a = i * 2.1, h = 2.5, seen = {}, dmg = 4 }
					end
					local band = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3.8, 3.8), color = Color3.fromRGB(230, 200, 150), transp = 0.2, life = 2.3 })
					for i = 1, 8 do
						bodies[#bodies + 1] = { p = S.part({ size = Vector3.new(0.6, 0.6, 0.6), color = WHITE, neon = true, life = 2.3 }), a = i * 0.785, h = 1.5 + (i % 3), seen = {} }
					end
					local prev = {}
					S.anim(2, function(a)
						local rr = 1 + (R + 2) * S.ease.out(a)
						for i = 1, #bodies do
							local b = bodies[i]
							if b.p.Parent then
								local ang = b.a + a * (b.dmg and 5 or 8)
								local pos = P + Vector3.new(math.cos(ang) * rr, b.h, math.sin(ang) * rr)
								b.p.CFrame = CFrame.new(pos) * CFrame.Angles(a * 6, a * 9, 0)
								if b.dmg and u.alive and prev[i] then
									S.sweep(u, prev[i], pos, 1.5, b.dmg * k, { knock = 40, fx = item.fx, bag = rec }, b.seen)
								end
								prev[i] = pos
								if i == 2 and band.Parent then
									band.CFrame = CFrame.new(pos) * CFrame.Angles(0.4, 0, math.pi / 2 + 0.3)
								end
							end
						end
					end, function()
						for i = 1, #bodies do
							S.fade(bodies[i].p, 0.4)
						end
						S.fade(band, 0.4)
					end)
				end },
			})
		end,
	}
end
