-- BAGAGLIO IN ECCESSO (stella P, strike): la valigia da trenta chili che piomba dal cielo resta. In piu' sotto
-- il nemico spunta la bilancia del check-in, col display: "0 KG". Dal cielo gli cadono addosso valigie una
-- sopra l'altra e il display sale, "23 KG"... "46 KG"... "99 KG! ECCESSO!", lampeggiando rosso. La bilancia
-- non regge: la molla sotto salta, "BOING!", e il nemico viene spedito in aria insieme al carico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SCALE = Color3.fromRGB(150, 155, 165)
	local LCD = Color3.fromRGB(120, 255, 150)
	local RED = Color3.fromRGB(255, 70, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or Color3.fromRGB(140, 90, 50)
				local cG = item.colors[2] or Color3.fromRGB(230, 190, 60)
				local c = G.fxColor(item.fx, cG)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				local plate = S.part({ size = Vector3.new(6, 0.6, 6), color = SCALE, mat = "Metal", life = L })
				local spring = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 2.4, 2.4), color = Color3.fromRGB(90, 90, 100), mat = "Metal", life = L })
				local post = S.part({ size = Vector3.new(0.4, 4, 0.4), color = SCALE, mat = "Metal", life = L })
				local lcd = S.part({ size = Vector3.new(2.4, 1.2, 0.3), color = LCD, neon = true, life = L })
				local st = { up = 0, spring = 0 }
				S.loop(function(dt, t)
					if not plate.Parent then
						return false
					end
					local y = -0.8 + 1.1 * st.up + 2.5 * st.spring
					plate.CFrame = CFrame.new(P + UP * y)
					spring.Size = Vector3.new(math.max(0.1, 2.5 * st.spring + 0.1), 2.4, 2.4)
					spring.CFrame = CFrame.new(P + UP * (y - 0.3 - 1.25 * st.spring)) * CFrame.Angles(0, 0, math.pi / 2)
					post.CFrame = CFrame.new(P + side * 4 + UP * (2 * st.up - 0.5))
					lcd.CFrame = S.face(P + side * 4 + UP * (4.3 * st.up - 0.5), -d)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.up = S.ease.back(a)
				end)
				S.say(lcd, "0 KG", LCD, 0.6)
				S.warn(P, 3.6, 1.1, c)
				local loads = {
					{ 0.7, Vector3.new(2.6, 1.6, 1.2), cB, "23 KG", 4 },
					{ 1.3, Vector3.new(2.8, 1.8, 1.4), cG, "46 KG", 4 },
				}
				for i = 1, #loads do
					local ld = loads[i]
					S.seq({
						{ ld[1], function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local b = S.part({ size = ld[2], color = ld[3], life = L - ld[1] })
							local to = P + UP * (1.2 + (i - 1) * 1.8)
							S.fly(b, to + UP * 16, to, 0.4, 0, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.say(lcd, ld[4], LCD, 0.5)
								S.show("label", P + UP * 5, { tx = "TONF!", c = ld[3], size = 0.9 })
								S.hit(u, P, 3.6, ld[5] * k, { knock = 0, stun = 0.35, fx = item.fx, bag = rec })
								S.anim(2.6 - ld[1] - 0.4, function(a)
									b.CFrame = CFrame.new(to + UP * 2.5 * st.spring) * CFrame.Angles(0, i * 0.5, 0)
								end)
								S.remove(b, 2.5 - ld[1])
							end)
						end },
					})
				end
				S.seq({
					{ 1.05, function()
						S.warn(P, 3.6, 0.7, c)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						lcd.Color = RED
						S.say(lcd, "99 KG! ECCESSO!", RED, 0.8)
						S.show("label", P + side * 4 + UP * 6, { tx = "ECCESSO!", c = RED, size = 1.1 })
						S.warn(P, 4.2, 0.6, RED)
						S.anim(0.5, function(a)
							plate.CFrame = plate.CFrame * CFrame.new(math.sin(a * 60) * 0.08, 0, 0)
						end)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.18, function(a)
							st.spring = S.ease.out(a)
						end)
						S.show("label", P + UP * 7, { tx = "BOING!", c = c, size = 1.4 })
						S.fx("jump", { c = c, pos = P })
						S.hit(u, P, 4.2, 8 * k, { knock = 10, up = 28, fx = item.fx, bag = rec })
						S.show("props", P + UP * 3, { c = cB, n = 6, mode = "cube" })
					end },
					{ 3.3, function()
						for _, p in ipairs({ plate, spring, post, lcd }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "bagaglio_in_eccesso")
		end,
	}
end
