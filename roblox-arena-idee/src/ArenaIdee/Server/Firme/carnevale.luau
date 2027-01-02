-- CARNEVALE (stella F, colpo): sbuca un carro allegorico in miniatura con un testone di cartapesta
-- sorridente e i capelli a spirale. Davanti a lui si accende la corsia della sfilata, poi parte: rotola
-- verso il nemico lanciando stelle filanti a destra e a sinistra e chi si fa travolgere gira come una
-- trottola. In fondo si ferma, il testone spalanca la bocca ("EVVIVA!", il ventaglio d'avviso a terra)
-- e spara una cannonata di coriandoli che lascia tutti storditi e lenti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAINBOW = {
		Color3.fromRGB(255, 70, 90), Color3.fromRGB(255, 200, 40), Color3.fromRGB(80, 200, 120),
		Color3.fromRGB(70, 150, 255), Color3.fromRGB(190, 90, 255),
	}
	local FACE = Color3.fromRGB(255, 220, 180)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local c = G.fxColor(item.fx, cols[3] or RAINBOW[5])
			local sc = math.clamp(item.size or 1, 0.8, 1.4)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local d = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, rec.ps.aim)
				local side = Vector3.new(-d.Z, 0, d.X)
				local from = S.ground(G.pos(u) + d * 3)
				local L = math.clamp(e and ((G.pos(e) - from).Magnitude - 1) or 14, 6, 22)
				local to = S.ground(from + d * L)
				-- il carro: pianale, ruote, testone, occhi, bocca e capelli
				local base = S.part({ size = Vector3.new(4, 1, 5) * sc, color = cols[2] or RAINBOW[2], life = 3 })
				local wheels = {}
				for i = 1, 4 do
					wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.4, 1.4) * sc, color = RAINBOW[i], life = 3 })
				end
				local head = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4) * sc, color = FACE, life = 3 })
				local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7) * sc, color = Color3.new(0.1, 0.1, 0.1), life = 3 })
				local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7) * sc, color = Color3.new(0.1, 0.1, 0.1), life = 3 })
				local jaw = S.part({ size = Vector3.new(2, 0.5, 1.2) * sc, color = RAINBOW[1], life = 3 })
				local hair = S.part({ shape = "Ball", size = Vector3.new(3.8, 1.4, 3.8) * sc, color = cols[1] or RAINBOW[4], mat = "Fabric", life = 3 })
				local pos, open, bob = from, 0, 0
				local function draw()
					if not base.Parent then
						return
					end
					local cf = S.face(pos + UP * 1.2 * sc, d)
					base.CFrame = cf
					for i = 1, 4 do
						local x = (i <= 2) and -2.1 or 2.1
						local z = (i % 2 == 0) and -1.7 or 1.7
						wheels[i].CFrame = cf * CFrame.new(x * sc, -0.5 * sc, z * sc) * CFrame.Angles(-bob * 3, 0, 0)
					end
					local hc = cf * CFrame.new(0, (2.6 + math.sin(bob * 2) * 0.25) * sc, 0) * CFrame.Angles(0, math.sin(bob) * 0.3, 0)
					head.CFrame = hc
					eyeL.CFrame = hc * CFrame.new(-0.7 * sc, 0.5 * sc, -1.5 * sc)
					eyeR.CFrame = hc * CFrame.new(0.7 * sc, 0.5 * sc, -1.5 * sc)
					jaw.CFrame = hc * CFrame.new(0, -0.8 * sc, -1.3 * sc) * CFrame.new(0, -open * 0.8 * sc, 0) * CFrame.Angles(open * 0.5, 0, 0)
					hair.CFrame = hc * CFrame.new(0, 1.6 * sc, 0) * CFrame.Angles(0, bob * 2, 0)
				end
				draw()
				S.say(head, "SFILATA!", c, 0.6)
				-- la corsia (avviso 0,7 s)
				for i = 1, 4 do
					S.warn(S.ground(from:Lerp(to, i / 4)), 3 * sc, 0.7, RAINBOW[i])
				end
				S.show("confetti", from + UP * 4, { c = RAINBOW[1], c2 = RAINBOW[3], n = 14 })
				local seen = {}
				S.seq({
					{ 0.7, function()
						local prev = pos
						local thrown = 0
						S.anim(0.8, function(a)
							pos = from:Lerp(to, a)
							bob = bob + 0.25
							draw()
							for _, o in ipairs(S.sweep(u, prev, pos, 2.8 * sc, 5 * k, { knock = 35, fx = item.fx, bag = rec }, seen)) do
								S.status(o, "confuse", 1.2, 1, u)
								S.show("label", o, { tx = "GIRA GIRA!", c = c, size = 0.8 })
							end
							prev = pos
							-- stelle filanti a destra e a sinistra
							if a * 6 >= thrown + 1 then
								thrown = thrown + 1
								local sgn = (thrown % 2 == 0) and 1 or -1
								local st = S.part({ size = Vector3.new(0.15, 0.15, 2.5), color = RAINBOW[(thrown % 5) + 1], neon = true, life = 1 })
								S.fly(st, pos + UP * 4, S.ground(pos + side * sgn * 6) + UP * 0.2, 0.5, 3, function()
									S.fade(st, 0.4)
								end, 2)
							end
						end)
					end },
					-- si ferma, apre la bocca: ventaglio d'avviso
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(head, "EVVIVA!", c, 0.6)
						for i = -1, 1 do
							local dd = (d + side * i * 0.4).Unit
							S.warn(S.ground(to + dd * 5), 2.8, 0.6, c)
						end
						S.anim(0.5, function(a)
							open = S.ease.back(a)
							draw()
						end)
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("confetti", to + d * 3 + UP * 3, { c = RAINBOW[2], c2 = RAINBOW[4], n = 30, r = 6 })
						S.show("label", to + d * 4 + UP * 5, { tx = "BOOM DI CORIANDOLI!", c = c })
						S.fx("cone", { c = RAINBOW[4], dir = d, from = to + UP * 3, range = 10 })
						S.cone(u, to, d, 10, 70, 6 * k, { knock = 40, slow = 2, fx = item.fx, bag = rec })
						local list = S.targets(u.team, to + d * 4, 5)
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.5, 1, u)
						end
					end },
					{ 2.5, function()
						S.fade(base, 0.4)
						S.fade(head, 0.4)
						S.fade(hair, 0.4)
						S.fade(jaw, 0.4)
						S.remove(eyeL, 0.4)
						S.remove(eyeR, 0.4)
						for i = 1, 4 do
							S.fade(wheels[i], 0.4)
						end
					end },
				})
			end, "carnevale")
		end,
	}
end
