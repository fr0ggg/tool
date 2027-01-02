-- VULCANO DI BICARBONATO (stella M, strike): sotto il nemico spunta il vulcanetto di cartapesta della fiera
-- della scienza. Arrivano in volo un cucchiaione di bicarbonato e una bottiglia d'aceto che versano dentro
-- "UN CUCCHIAIO..." "UN GOCCIO..." "UN ALTRO GOCCIO...": il vulcano trema, frizza, e "POP!" la cima salta
-- via come un tappo e la schiuma lo spara in aria. Poi la schiuma trabocca a onde che impastano i piedi. "PRIMO PREMIO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(150, 95, 55)
	local RED = Color3.fromRGB(220, 60, 40)
	local FOAM = Color3.fromRGB(250, 250, 255)
	local VIN = Color3.fromRGB(230, 220, 170)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local z = math.clamp(item.size or 1, 0.8, 1.3)
			local cB = item.colors[1] or BROWN
			local cR = item.colors[2] or RED
			local c = G.fxColor(item.fx, FOAM)
			local L = 3.8
			local R = 6 * z
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local side = G.flatDir(G.pos(u), P)
				if side.Magnitude < 0.1 then
					side = dir
				end
				side = Vector3.new(-side.Z, 0, side.X)
				local st = { rise = 0, wob = 0, capY = 0, capOn = true }
				local tiers = {}
				for i = 1, 3 do
					tiers[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 7 - i * 1.8, 7 - i * 1.8), color = cB, mat = "Sand", life = L })
				end
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 2.2, 2.2), color = cR, life = L })
				S.loop(function(dt, t)
					if not cap.Parent then
						return false
					end
					local j = Vector3.new(math.sin(t * 40), 0, math.cos(t * 33)) * st.wob
					for i = 1, 3 do
						tiers[i].CFrame = CFrame.new(P + j + UP * ((i - 0.5) * 1.4 - 4.2 * (1 - st.rise))) * ROT
					end
					if st.capOn then
						cap.CFrame = CFrame.new(P + j + UP * (4.6 - 4.2 * (1 - st.rise) + st.capY)) * ROT
					end
					return true
				end, L)
				S.warn(P, R, 1.6, c)
				S.anim(0.4, function(a)
					st.rise = S.ease.back(a)
				end, function()
					S.say(P + UP * 7, "FIERA DELLA SCIENZA!", cR, 0.7)
				end)
				local spoon = S.part({ shape = "Ball", size = Vector3.new(1.8, 0.8, 1.8), color = FOAM, mat = "Metal", life = 2 })
				local handle = S.part({ size = Vector3.new(0.4, 0.3, 3), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = 2 })
				local bottle = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.4, 1.4), color = VIN, mat = "Glass", transp = 0.35, life = 2.2 })
				local neck = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.6, 0.6), color = VIN, mat = "Glass", transp = 0.35, life = 2.2 })
				local top = P + UP * 6
				S.anim(1.3, function(a)
					local sp = top - side * 2.2 + UP * (1 + (1 - math.min(a * 3, 1)) * 8)
					local tilt = math.clamp((a - 0.3) * 3, 0, 1) * 1.4
					local cf = S.face(sp, side) * CFrame.Angles(-tilt, 0, 0)
					spoon.CFrame = cf
					handle.CFrame = cf * CFrame.new(0, 0, 2)
					local bp = top + side * 2.4 + UP * (1.5 + (1 - math.min(math.max(a - 0.3, 0) * 3, 1)) * 9)
					local bt = math.clamp((a - 0.6) * 3, 0, 1) * 2
					local bcf = S.face(bp, -side) * CFrame.Angles(-bt, 0, 0)
					bottle.CFrame = bcf * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
					neck.CFrame = bcf * CFrame.new(0, 2.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end, function()
					S.fade(spoon, 0.3)
					S.fade(handle, 0.3)
					S.fade(bottle, 0.3)
					S.fade(neck, 0.3)
				end)
				S.seq({
					{ 0.5, function()
						S.say(top + UP * 3, "UN CUCCHIAIO...", FOAM, 0.5)
						S.show("smoke", top, { c = FOAM, n = 4 })
					end },
					{ 0.85, function()
						S.say(top + UP * 3, "UN GOCCIO...", VIN, 0.4)
						st.wob = 0.15
					end },
					{ 1.15, function()
						S.say(top + UP * 3, "UN ALTRO GOCCIO...", VIN, 0.4)
						S.show("label", top + UP * 2, { tx = "FRIZZZ!", c = c, size = 0.9 })
						st.wob = 0.4
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wob = 0
						st.capOn = false
						S.fly(cap, cap.Position, cap.Position + UP * 22 + side * 4, 0.7, 0, nil, 3)
						S.fade(cap, 0.8)
						S.show("label", top + UP * 4, { tx = "POP!", c = cR, size = 1.5 })
						S.fx("geyser", { c = c, pos = P, r = R })
						S.hit(u, P, R, 9 * k, { knock = 10, up = 14, fx = item.fx, bag = rec })
						S.warn(P, R + 4, 0.6, c)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for w = 1, 3 do
							G.after((w - 1) * 0.3, function()
								if not u.alive then
									return
								end
								local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2, 2), color = c, transp = 0.15, life = 0.9 })
								local seen = {}
								S.anim(0.6, function(a)
									local rr = 2 + (R + 4 - 2) * a
									ring.Size = Vector3.new(0.8 + (1 - a), rr * 2, rr * 2)
									ring.CFrame = CFrame.new(P + UP * 0.4) * ROT
									local list = S.targets(u.team, P, rr)
									for n = 1, #list do
										local t = list[n].u
										if not seen[t] then
											seen[t] = true
											S.hitOne(u, t, 2 * k, { knock = 4, slow = 1.6, fx = item.fx, bag = rec })
										end
									end
								end, function()
									S.fade(ring, 0.25)
								end)
							end, "vulcano onda")
						end
					end },
					{ 3.3, function()
						S.say(P + UP * 6, "PRIMO PREMIO!", cR, 0.6)
						S.show("confetti", P + UP * 5, { c = cR, n = 20 })
					end },
					{ 3.5, function()
						for i = 1, 3 do
							S.fade(tiers[i], 0.3)
						end
					end },
				})
			end, "vulcano bicarbonato")
		end,
	}
end
