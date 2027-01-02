-- TALPA MECCANICA (stella N, move): ti infili sotto terra e spunti dall'altra parte come sempre. Ma la
-- trivella con la faccia da talpa e gli occhialoni resta sotto: vicino al nemico spunta il suo PERISCOPIO,
-- si guarda in giro ("DOVE SIAMO?"), lo vede ("BIP!") e si riabbassa (il cerchio e' l'avviso). Poi la
-- talpa sbuca proprio sotto di lui con la punta che gira, "SORPRESA!", e lo sbalza in aria. Si gratta la
-- testa: "SCUSI, HO SBAGLIATO STRADA!" e si rituffa sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(240, 190, 40)
	local RUST = Color3.fromRGB(170, 90, 50)
	local GLASS = Color3.fromRGB(140, 220, 255)
	local DIRT = Color3.fromRGB(120, 85, 55)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local cR = item.colors[2] or RUST
			local c = G.fxColor(item.fx, cY)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.4
				local Q = P - d * 3.5
				-- il periscopio
				local tube = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.4, 0.4), color = cR, mat = "Metal", life = L })
				local head = S.part({ size = Vector3.new(0.6, 0.6, 1), color = cR, mat = "Metal", life = L })
				local lens = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = GLASS, neon = true, life = L })
				local pz = { up = 0, yaw = 0 }
				S.loop(function()
					if not tube.Parent then
						return false
					end
					local b = Q + UP * (pz.up * 3 - 1.5)
					tube.CFrame = CFrame.new(b) * CFrame.Angles(0, 0, math.pi / 2)
					head.CFrame = CFrame.new(b + UP * 1.6) * CFrame.Angles(0, pz.yaw, 0)
					lens.CFrame = head.CFrame * CFrame.new(0, 0, -0.5)
					return true
				end, L)
				S.fx("uproot", { pos = Q, r = 1.2 })
				S.anim(0.25, function(a)
					pz.up = a
				end)
				S.say(head, "DOVE SIAMO?", cY, 0.6)
				S.anim(0.6, function(a)
					pz.yaw = math.sin(a * math.pi * 2) * 1.6
				end, function()
					local look = G.flatDir(Q, P)
					pz.yaw = math.atan2(-look.X, -look.Z)
					S.say(head, "BIP!", Color3.fromRGB(255, 70, 60), 0.4)
					S.warn(P, 3.5, 1.1, c)
					G.after(0.3, function()
						S.anim(0.2, function(a)
							pz.up = 1 - a
						end)
					end, "talpa giu")
				end)
				-- la talpa sbuca sotto il nemico
				G.after(1.65, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local body = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 2.4, 2.4), color = cY, mat = "Metal", life = 1.7 })
					local nose = S.part({ shape = "Ball", size = Vector3.new(1.6, 2.4, 1.6), color = cR, mat = "Metal", life = 1.7 })
					local eyes = {}
					for i = 1, 2 do
						eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = GLASS, mat = "Glass", life = 1.7 })
					end
					local m = { y = -3, spin = 0, tilt = 0 }
					S.loop(function(dt)
						if not body.Parent then
							return false
						end
						m.spin = m.spin + dt * 20
						local cf = S.face(P + UP * m.y, -d) * CFrame.Angles(0, 0, m.tilt)
						body.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
						nose.CFrame = cf * CFrame.new(0, 2.4, 0) * CFrame.Angles(0, m.spin, 0)
						for i = 1, 2 do
							eyes[i].CFrame = cf * CFrame.new((i == 1) and 0.55 or -0.55, 1, -1.1)
						end
						return true
					end, 1.7)
					S.fx("crater", { pos = P, r = 3 })
					S.show("props", P + UP, { mode = "cube", c = DIRT, n = 10, size = 0.5 })
					S.show("label", P + UP * 6, { tx = "SORPRESA!", c = cY, size = 1.3 })
					S.hit(u, P, 3.5, 8 * k, { knock = 14, up = 16, fx = item.fx, bag = rec })
					S.anim(0.25, function(a)
						m.y = -3 + 4 * S.ease.back(a)
					end, function()
						S.say(body, "SCUSI, HO SBAGLIATO STRADA!", cY, 1)
						S.anim(0.6, function(a)
							m.tilt = math.sin(a * math.pi * 3) * 0.25
						end, function()
							S.anim(0.4, function(a)
								m.y = 1 - 5 * a
							end)
						end)
					end)
				end, "talpa sbuca")
			end, "talpa mira")
		end,
	}
end
