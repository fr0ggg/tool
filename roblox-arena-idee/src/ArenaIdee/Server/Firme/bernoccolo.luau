-- BERNOCCOLO (stella I, strike): i bernoccoli normali spuntano come sempre. In piu' sotto il nemico il
-- terreno si gonfia come un bernoccolo dei cartoni, rosa e lucido: "TOC!" e lui rimbalza in aria. Dove
-- sta per atterrare ne spunta un secondo piu' grosso ("TOC TOC!") e poi un terzo enorme, con le stelline
-- che girano. Per finire dal cielo cala un cerotto a croce che ci si appiccica sopra: "AHIA... PASSATO!",
-- e chi c'e' sotto resta stordito un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHINE = Color3.fromRGB(255, 250, 245)
	local PLASTER = Color3.fromRGB(235, 200, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local skin = item.colors[1] or Color3.fromRGB(240, 190, 160)
			local pink = item.colors[2] or Color3.fromRGB(255, 140, 170)
			local c = G.fxColor(item.fx, pink)
			local st = {}
			-- tre bernoccoli sempre piu' grossi, ognuno dove si trova il nemico in quel momento
			local bumps = {
				{ 0.2, 2.6, 3, 22, "TOC!" },
				{ 0.85, 3.4, 4, 26, "TOC TOC!" },
				{ 1.5, 4.4, 5, 16, "TOOOC!" },
			}
			for i = 1, #bumps do
				local b = bumps[i]
				local R = b[2]
				S.seq({
					{ b[1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local e = S.enemy(u, 60)
						st[i] = S.ground(e and G.pos(e) or (G.pos(u) + dir * (14 + i * 2)))
						S.warn(st[i], R, 0.6, c)
						S.show("ring", st[i], { c = pink, r = R })
					end },
					{ b[1] + 0.6, function()
						local P = st[i]
						if not (P and S.alive(rec) and u.alive) then
							return
						end
						local ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = (i % 2 == 1) and pink or skin, life = 2.6 })
						local shine = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6) * R / 2.6, color = SHINE, neon = true, life = 2.6 })
						S.anim(0.25, function(a)
							local r = math.max(0.3, R * 2 * S.ease.back(a))
							ball.Size = Vector3.new(r, r, r)
							ball.CFrame = CFrame.new(P)
							shine.CFrame = CFrame.new(P + Vector3.new(-0.3, 0.75, -0.3) * r / 2)
						end)
						S.show("label", P + UP * (R + 4), { tx = b[5], c = pink, size = 0.8 + i * 0.2 })
						S.hit(u, P, R, b[3] * k, { knock = 6, up = b[4], fx = item.fx, bag = rec })
						if i == 3 then
							st.ball, st.shine = ball, shine
							S.show("sparkle", P + UP * (R + 2), { c = SHINE, c2 = pink, n = 10 })
							S.warn(P, R, 0.6, PLASTER)
						else
							S.seq({ { 0.55, function()
								S.fade(ball, 0.3)
								S.fade(shine, 0.3)
							end } })
						end
					end },
				})
			end
			-- il cerotto a croce cala sul bernoccolo grande
			S.seq({
				{ 2.15, function()
					local P = st[3]
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					local top = P + UP * (4.4 + 0.2)
					local strips = {}
					for j = 1, 2 do
						strips[j] = S.part({ size = Vector3.new(6, 0.15, 1.6), color = PLASTER, mat = "Fabric", life = 1.6 })
					end
					S.anim(0.5, function(a)
						local p = top + UP * (10 * (1 - S.ease.out(a)))
						strips[1].CFrame = CFrame.new(p) * CFrame.Angles(0, math.rad(45) + a * 3, 0)
						strips[2].CFrame = CFrame.new(p + UP * 0.05) * CFrame.Angles(0, math.rad(-45) + a * 3, 0)
					end, function()
						if not u.alive then
							return
						end
						S.say(top + UP * 2, "AHIA... PASSATO!", PLASTER, 0.9)
						local _, list = S.hit(u, P, 4.4, 4 * k, { knock = 10, fx = item.fx, bag = rec })
						for n = 1, #(list or {}) do
							S.status(list[n].u, "stun", 0.9, 1, u)
						end
						S.seq({ { 0.6, function()
							S.fade(strips[1], 0.4)
							S.fade(strips[2], 0.4)
							if st.ball then
								S.fade(st.ball, 0.4)
								S.fade(st.shine, 0.4)
							end
						end } })
					end)
				end },
			})
		end,
	}
end
