-- ARMADIO STRACOLMO (stella Q, strike): la valanga di vestiti che travolge chi hai davanti resta. In piu'
-- dietro il nemico sale da terra un ARMADIO cosi' pieno che le ante sono tenute chiuse da una cintura: trema,
-- si gonfia, "NON APRIRE...!" (il cerchio e' l'avviso). La cintura salta, "TLAC!", le ante si spalancano e
-- una frana di maglioni, calzini e cappelli colorati si rovescia sul nemico: "VALANGAAA!". Lui resta
-- sepolto sotto la montagna di vestiti e in cima spunta un calzino solo: "TROVATO IL GEMELLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 115, 70)
	local DOOR = Color3.fromRGB(190, 140, 90)
	local BELT = Color3.fromRGB(90, 60, 40)
	local BUCKLE = Color3.fromRGB(235, 200, 80)
	local SOCK = Color3.fromRGB(255, 255, 255)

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
				local cols = { item.colors[1] or Color3.fromRGB(220, 60, 60), item.colors[2] or Color3.fromRGB(60, 110, 220), item.colors[3] or Color3.fromRGB(240, 210, 60) }
				local c = G.fxColor(item.fx, cols[1])
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local W = P + d * 5.5
				local L = 3.9
				local body = S.part({ size = Vector3.new(5, 8, 2.6), color = WOOD, mat = "Wood", life = L })
				local dl = S.part({ size = Vector3.new(2.5, 7.6, 0.25), color = DOOR, mat = "Wood", life = L })
				local dr = S.part({ size = Vector3.new(2.5, 7.6, 0.25), color = DOOR, mat = "Wood", life = L })
				local belt = S.part({ size = Vector3.new(5.4, 0.6, 3), color = BELT, mat = "Fabric", life = L })
				local buckle = S.part({ size = Vector3.new(0.9, 0.9, 0.2), color = BUCKLE, mat = "Metal", life = L })
				local st = { y = -8, wob = 0, open = 0, belt = true }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local sq = math.sin(t * 32) * 0.12 * st.wob
					local F = CFrame.lookAt(W + UP * (4 + st.y), W + UP * (4 + st.y) - d) * CFrame.Angles(0, 0, sq * 0.3)
					body.Size = Vector3.new(5 + st.wob * 0.5 + sq, 8, 2.6)
					body.CFrame = F
					dl.CFrame = F * CFrame.new(-2.5, 0, -1.4) * CFrame.Angles(0, st.open, 0) * CFrame.new(1.25, 0, 0)
					dr.CFrame = F * CFrame.new(2.5, 0, -1.4) * CFrame.Angles(0, -st.open, 0) * CFrame.new(-1.25, 0, 0)
					if st.belt then
						belt.CFrame = F * CFrame.new(0, 0.3, -0.1)
						buckle.CFrame = F * CFrame.new(0, 0.3, -1.65)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.y = -8 + 8 * S.ease.back(a)
				end)
				S.say(W + UP * 9, "NON APRIRE...!", BUCKLE, 0.8)
				S.anim(0.9, function(a)
					st.wob = a
				end)
				S.warn(P, 4.5, 1.25, c)
				local cloth = {}
				S.seq({
					{ 0.95, function()
						st.belt = false
						S.show("label", W + UP * 6, { tx = "TLAC!", c = BUCKLE, size = 0.9 })
						S.fly(belt, belt.Position, W + UP * 12 + d * 3, 0.5, 2, nil, 2)
						S.fly(buckle, buckle.Position, W + UP * 11 - d, 0.5, 2, nil, 3)
						S.fade(belt, 0.5)
						S.fade(buckle, 0.5)
						st.wob = 0
						S.anim(0.15, function(a)
							st.open = 1.9 * S.ease.back(a)
						end)
						for i = 1, 8 do
							local col = cols[(i % 3) + 1]
							local sz = (i % 3 == 0) and Vector3.new(1.4, 0.5, 1.4) or ((i % 3 == 1) and Vector3.new(2.2, 0.4, 1.8) or Vector3.new(0.7, 0.5, 1.6))
							local p = S.part({ size = sz, color = col, mat = "Fabric", life = 2.8 })
							cloth[i] = p
							local ang = i * 0.8
							local to = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (1 + (i % 4))) + UP * 0.4
							G.after(i * 0.04, function()
								if p.Parent then
									S.fly(p, W + UP * (2 + (i % 3) * 2) - d * 1.5, to, 0.35, 3, nil, 1)
								end
							end, "armadio_stracolmo")
						end
					end },
					{ 1.5, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", P + UP * 7, { tx = "VALANGAAA!", c = cols[2], size = 1.4 })
						S.shake(P, 0.4)
						S.hit(u, P, 4.5, 11 * k, { knock = 6, stun = 1.0, fx = item.fx, bag = rec })
						local heap = {}
						for i = 1, 3 do
							heap[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cols[i], mat = "Fabric", life = 2.2,
								pos = P + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 1.2 })
							local hp = heap[i]
							S.anim(0.25, function(a)
								if hp.Parent then
									hp.Size = Vector3.new(1, 1, 1) * (0.5 + 4 * S.ease.back(a))
								end
							end)
							S.fade(hp, 2)
						end
					end },
					{ 2.05, function()
						local top = P + UP * 4.2
						local leg = S.part({ size = Vector3.new(0.8, 1.8, 0.8), color = SOCK, mat = "Fabric", life = 1.3, pos = top })
						local foot = S.part({ size = Vector3.new(0.8, 0.7, 1.3), color = SOCK, mat = "Fabric", life = 1.3, pos = top + UP * 1.1 + d * 0.3 })
						S.fly(leg, top - UP * 2, top, 0.25, 0)
						S.fly(foot, top - UP * 1, top + UP * 1.1 + d * 0.3, 0.25, 0)
						S.say(top + UP * 2, "TROVATO IL GEMELLO!", cols[3], 0.8)
					end },
					{ 3.3, function()
						S.fade(body, 0.4)
						S.fade(dl, 0.4)
						S.fade(dr, 0.4)
						for i = 1, #cloth do
							S.fade(cloth[i], 0.3)
						end
					end },
				})
			end, "armadio_stracolmo")
		end,
	}
end
