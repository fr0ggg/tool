-- GIUDICE (stella F, colpo): "ORDINE!". Sopra il nemico appare una grande bilancia d'oro con due piatti.
-- Su un piatto si posa una piuma, sull'altro cade un mattone con scritto "COLPEVOLE": la bilancia oscilla
-- (cerchio dorato a terra) e il piatto pesante piomba giu' sul nemico, "SENTENZA!". Poi cala il
-- martelletto, "TOC!", e chi e' rimasto sotto resta stordito per un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 70)
	local WOOD = Color3.fromRGB(110, 65, 35)
	local BRICK = Color3.fromRGB(170, 70, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or GOLD)
			local wood = item.colors[1] or WOOD
			S.say(u.model, "ORDINE!", c, 0.7)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
				local d0 = G.flatDir(G.pos(u), at)
				local side = Vector3.new(-d0.Z, 0, d0.X)
				local center = at + side * 4 + UP * 11
				local L = 1
				local bar = S.part({ size = Vector3.new(0.4, 0.4, 8), color = c, mat = "Metal", life = 3.5 })
				local post = S.part({ size = Vector3.new(0.5, 11, 0.5), color = c, mat = "Metal", life = 3.5 })
				local strA = S.part({ size = Vector3.new(0.1, 3, 0.1), color = c, life = 3.5 })
				local strB = S.part({ size = Vector3.new(0.1, 3, 0.1), color = c, life = 3.5 })
				local panA = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4.5, 4.5), color = c, mat = "Metal", life = 3.5 })
				local panB = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4.5, 4.5), color = c, mat = "Metal", life = 3.5 })
				local brick = S.part({ size = Vector3.new(2.2, 1.2, 1.2), color = BRICK, mat = "Brick", life = 3.5 })
				local feather = S.part({ size = Vector3.new(0.3, 0.1, 1.6), color = Color3.new(1, 1, 1), life = 3.5 })
				local st = { th = 0, drop = 0, brick = false, feather = false }
				local flat = CFrame.Angles(0, 0, math.pi / 2)
				-- la bilancia: il giogo si inclina, i piatti restano appesi in verticale
				S.loop(function()
					if not bar.Parent then
						return false
					end
					local a = side * 4 * math.cos(st.th) * L
					local up = UP * 4 * math.sin(st.th) * L
					local endA = center - a - up
					local endB = center + a + up
					bar.CFrame = CFrame.lookAt(center, endB)
					post.CFrame = CFrame.new(center - UP * 5.5)
					local hangA = endA - UP * 3
					local pA = hangA:Lerp(at + UP * 0.3, st.drop)
					strA.CFrame = CFrame.new(endA - UP * 1.5)
					strA.Transparency = (st.drop > 0) and 1 or 0
					strB.CFrame = CFrame.new(endB - UP * 1.5)
					panA.CFrame = CFrame.new(pA) * flat
					panB.CFrame = CFrame.new(endB - UP * 3) * flat
					if st.brick then
						brick.CFrame = CFrame.lookAt(pA + UP * 0.75, pA + UP * 0.75 + d0)
					end
					if st.feather then
						feather.CFrame = CFrame.new(endB - UP * 2.8) * CFrame.Angles(0, 0.6, 0.15)
					end
					return true
				end, 3.6)
				brick.CFrame = CFrame.new(center - side * 4 + UP * 8)
				feather.CFrame = CFrame.new(center + side * 4 + UP * 6)
				S.warn(at, 4.5, 1.5, c)
				S.seq({
					{ 0.15, function()
						S.fly(feather, feather.Position, center + side * 4 - UP * 2.8, 0.45, 0.5, function()
							st.feather = true
						end)
					end },
					{ 0.4, function()
						S.fly(brick, brick.Position, center - side * 4 - UP * 2.2, 0.3, 0, function()
							st.brick = true
							S.say(brick, "COLPEVOLE", BRICK, 1.4)
						end)
					end },
					{ 0.7, function()
						S.anim(0.6, function(a)
							st.th = math.sin(a * math.pi * 2.5) * 0.3 * (1 - a) + 0.1 * a
						end)
					end },
					{ 1.3, function()
						S.anim(0.2, function(a)
							st.th = 0.1 + 0.3 * a
							st.drop = a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.hit(u, at, 4.5, 12 * k, { knock = 10, fx = item.fx, bag = rec })
							S.fx("thud", { pos = at, r = 4.5 })
							S.shake(at, 1)
							S.show("label", at + UP * 5, { tx = "SENTENZA!", c = c, size = 1.2 })
							S.warn(at, 3, 0.6, wood)
						end)
					end },
					-- il martelletto
					{ 1.5, function()
						local head = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.4, 1.4), color = wood, life = 1.6 })
						local handle = S.part({ size = Vector3.new(0.35, 3, 0.35), color = wood, life = 1.6 })
						local pivot = at + d0 * 3.5 + UP * 1
						S.anim(0.6, function(a)
							local ang = (a < 0.75) and (0.9 * (a / 0.75)) or (0.9 - 2.45 * ((a - 0.75) / 0.25))
							local cf = CFrame.lookAt(pivot, pivot - d0) * CFrame.Angles(ang, 0, 0)
							handle.CFrame = cf * CFrame.new(0, 1.5, 0)
							head.CFrame = cf * CFrame.new(0, 3.2, 0) * CFrame.Angles(0, math.pi / 2, 0)
						end, function()
							S.fade(head, 0.4)
							S.fade(handle, 0.4)
							if S.alive(rec) and u.alive then
								S.show("label", at + UP * 3, { tx = "TOC!", c = wood })
								S.hit(u, at, 3, 4 * k, { knock = 15, stun = 1, fx = item.fx, bag = rec })
							end
						end)
					end },
					{ 2.4, function()
						S.fade(bar, 0.4)
						S.fade(post, 0.4)
						S.fade(strA, 0.3)
						S.fade(strB, 0.4)
						S.fade(panA, 0.4)
						S.fade(panB, 0.4)
						S.fade(brick, 0.4)
						S.fade(feather, 0.4)
					end },
				})
			end, "giudice")
		end,
	}
end
