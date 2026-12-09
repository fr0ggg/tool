-- LATTE ARCOBALENO (stella O, trap): le pozze di latte dove si scivola restano. In piu' sotto il nemico si
-- allarga un gran piatto di latte e dall'alto cadono quattro gocce di colore, "PLIP! PLIP! PLIP! PLIP!".
-- Un bastoncino cotonato gigante scende piano: "UN TOCCO DI SAPONE..." (il cerchio e' l'avviso). "TOC!":
-- i colori esplodono in un vortice che gira come una trottola e il nemico gira con loro, tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MILK = Color3.fromRGB(250, 250, 245)
	local DROPS = {
		Color3.fromRGB(255, 60, 170),
		Color3.fromRGB(60, 170, 255),
		Color3.fromRGB(255, 220, 50),
		Color3.fromRGB(80, 220, 110),
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cM = item.colors[1] or MILK
			local c = G.fxColor(item.fx, item.colors[2] or DROPS[1])
			local L = 3.9
			local R = 6.5
			local P
			local plate, swab, tipA, tipB
			local blobs = {}
			local st = { spin = 0, r = 2.4, swY = 16 }
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or spot)
					plate = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1, 1), color = cM, life = L, cf = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2) })
					S.anim(0.3, function(a)
						plate.Size = Vector3.new(0.25, R * 2 * S.ease.out(a), R * 2 * S.ease.out(a))
					end)
					swab = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.5, 0.5), color = Color3.fromRGB(240, 240, 255), life = L })
					tipA = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.8, 1.3), color = Color3.new(1, 1, 1), mat = "Fabric", life = L })
					tipB = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.8, 1.3), color = Color3.new(1, 1, 1), mat = "Fabric", life = L })
					S.loop(function(dt, t)
						if not plate.Parent then
							return false
						end
						st.spin = st.spin + dt * (0.6 + st.r * 0.6)
						for i = 1, #blobs do
							local b = blobs[i]
							local a = st.spin + i * math.pi / 2
							b.CFrame = CFrame.new(P + Vector3.new(math.cos(a) * st.r, 0.3, math.sin(a) * st.r)) * CFrame.Angles(0, -a, math.pi / 2)
						end
						local wob = math.sin(t * 5) * 0.15
						local cf = CFrame.new(P + UP * st.swY) * CFrame.Angles(wob, 0, wob)
						swab.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
						tipA.CFrame = cf * CFrame.new(0, -3.6, 0)
						tipB.CFrame = cf * CFrame.new(0, 3.6, 0)
						return S.alive(rec)
					end, L)
				end },
				{ 0.4, function()
					if not P then
						return
					end
					for i = 1, 4 do
						G.after((i - 1) * 0.15, function()
							local drop = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = DROPS[i], neon = true, life = 0.5 })
							local a = i * math.pi / 2
							local q = P + Vector3.new(math.cos(a) * 2.4, 0.3, math.sin(a) * 2.4)
							S.fly(drop, q + UP * 9, q, 0.3, 0, function()
								blobs[#blobs + 1] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.2, 3.4), color = DROPS[i], neon = true, life = L - 0.6 })
								S.show("label", q + UP * 3, { tx = "PLIP!", c = DROPS[i], size = 0.6 })
							end)
						end, "latte goccia")
					end
				end },
				{ 1.1, function()
					if not P then
						return
					end
					S.anim(0.6, function(a)
						st.swY = 16 - 9 * S.ease.out(a)
					end)
					S.say(P + UP * 12, "UN TOCCO DI SAPONE...", Color3.new(1, 1, 1), 0.8)
					S.warn(P, R, 0.9, c)
				end },
				{ 1.95, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.1, function(a)
						st.swY = 7 - 3.4 * a
					end)
					S.show("label", P + UP * 6, { tx = "TOC!", c = c, size = 1.2 })
					S.show("rainbow", P, { r = R })
					S.anim(0.7, function(a)
						st.r = 2.4 + (R - 1.2 - 2.4) * S.ease.out(a)
					end)
					local _, list = S.hit(u, P, R, 8 * k, { knock = 14, up = 6, slow = 2, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 2)
					end
					S.show("label", P + UP * 9, { tx = "VORTICE DI COLORI!", c = DROPS[2], size = 1 })
				end },
				{ 2.4, function()
					if not P then
						return
					end
					S.anim(0.6, function(a)
						st.swY = 3.6 + 14 * a
					end)
					S.say(P + UP * 10, "CHE CAPOLAVORO!", DROPS[3], 0.7)
				end },
				{ 3.3, function()
					if not plate then
						return
					end
					S.fade(plate, 0.4)
					S.fade(swab, 0.3)
					S.fade(tipA, 0.3)
					S.fade(tipB, 0.3)
					for i = 1, #blobs do
						S.fade(blobs[i], 0.4)
					end
				end },
			})
		end,
	}
end
