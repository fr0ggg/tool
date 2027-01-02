-- FORNO (stella G, colpo): davanti a te atterra un forno. La manopola gira da sola, dietro il vetro si
-- accende la luce arancione e dentro una pagnotta si gonfia a vista d'occhio ("STA CRESCENDO..."), mentre
-- a terra si accende la corsia fino al nemico. "DIN!": lo sportello si spalanca e la pagnotta, enorme e
-- bollente, rotola fuori lungo la corsia travolgendo chi trova; sul cerchio finale scoppia in una nuvola di
-- farina e briciole roventi: "SFORNATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local GLOW = Color3.fromRGB(255, 140, 40)
	local CRUST = Color3.fromRGB(205, 140, 70)
	local FLOUR = Color3.fromRGB(250, 245, 230)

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
			local fc = G.fxColor(item.fx, GLOW)
			local sc = math.clamp(item.size or 1, 0.8, 1.5)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local d = e and G.flatDir(G.pos(u), G.pos(e)) or S.dir(u, rec.ps.aim)
				local base = S.ground(G.pos(u) + d * 4)
				local cf = S.face(base + UP * 1.8 * sc, d)
				-- il forno: corpo, vetro acceso, manopola, sportello
				local body = S.part({ size = Vector3.new(4, 3.6, 3.4) * sc, cf = cf, color = cols[1] or STEEL, mat = "Metal", life = 3.6 })
				local glass = S.part({ size = Vector3.new(2.6, 1.6, 0.1) * sc, color = fc, neon = true, transp = 0.4, life = 3.6 })
				local door = S.part({ size = Vector3.new(3.4, 2.6, 0.25) * sc, color = cols[2] or Color3.fromRGB(40, 40, 45), mat = "Metal", life = 3.6 })
				local knob = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.7, 0.7) * sc, color = Color3.fromRGB(230, 60, 40), life = 3.6 })
				local loaf = S.part({ shape = "Ball", size = Vector3.new(1, 0.7, 1) * sc, color = cols[3] or CRUST, mat = "Sand", life = 3.6 })
				S.fx("thud", { pos = base, r = 3 })
				local open, grow, rolling = 0, 0, false
				local hinge = cf * CFrame.new(0, -1.1 * sc, -1.7 * sc)
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local dcf = hinge * CFrame.Angles(math.rad(-100) * open, 0, 0) * CFrame.new(0, 1.3 * sc, -0.13 * sc)
					door.CFrame = dcf
					glass.CFrame = dcf * CFrame.new(0, 0.2 * sc, -0.15 * sc)
					glass.Transparency = 0.5 - math.sin(t * 9) * 0.2
					knob.CFrame = cf * CFrame.new(1.4 * sc, 1.4 * sc, -1.75 * sc) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(math.min(t, 1) * 5, 0, 0)
					if not rolling then
						local s = 1 + grow * 1.4
						loaf.Size = Vector3.new(1.1 * s, 0.8 * s, 1.1 * s) * sc
						loaf.CFrame = cf * CFrame.new(0, (-0.9 + 0.3 * s) * sc, 0)
					end
					return t < 3.6
				end, 3.8)
				S.anim(1, function(a)
					grow = a
				end)
				S.say(body, "STA CRESCENDO...", fc, 0.9)
				S.show("meter", body, { tx = "COTTURA", c = fc, dur = 0.9 })
				-- la corsia si blocca subito sul nemico (avviso fermo per piu' di un secondo)
				local mouth = S.ground(base + d * 2.2 * sc)
				local P = e and e.alive and S.ground(G.pos(e)) or S.ground(mouth + d * 14)
				local fd = G.flatDir(mouth, P)
				if (P - mouth).Magnitude < 3 then
					P = S.ground(mouth + d * 6)
					fd = d
				end
				for j = 1, 3 do
					S.warn(S.ground(mouth:Lerp(P, j / 3.5)), 2.6, 1.1, fc)
				end
				S.warn(P, 4.5, 1.6, fc)
				S.seq({
					{ 1.05, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", body.Position + UP * 3, { tx = "DIN!", c = Color3.new(1, 1, 1), size = 1 })
						S.anim(0.25, function(a)
							open = S.ease.back(a)
						end)
					end },
					{ 1.2, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						-- la pagnotta rotola fuori e cresce ancora
						rolling = true
						local p0 = loaf.Position
						local prev = p0
						local seen = {}
						S.anim(0.55, function(a)
							if not loaf.Parent then
								return
							end
							local s = (2.4 + a * 1.4) * sc
							loaf.Size = Vector3.new(s, s * 0.8, s)
							local p = p0:Lerp(P + UP * s * 0.4, a)
							loaf.CFrame = CFrame.new(p) * CFrame.fromAxisAngle(Vector3.new(-fd.Z, 0, fd.X), -a * 9)
							if u.alive then
								S.sweep(u, prev, p, s * 0.5, 5 * k, { knock = 15, burn = 1.5, fx = item.fx, bag = rec }, seen)
							end
							prev = p
						end, function()
							if not (u.alive and S.alive(rec)) then
								return
							end
							S.remove(loaf)
							S.fx("poof", { c = FLOUR, pos = P, r = 5 })
							S.show("props", P + UP, { c = CRUST, mode = "ball", n = 8 })
							S.show("label", P + UP * 5, { tx = "SFORNATO!", c = fc, size = 1.2 })
							S.hit(u, P, 4.5, 8 * k, { knock = 28, up = 14, burn = 2, fx = item.fx, bag = rec })
						end)
					end },
					{ 3, function()
						S.fade(body, 0.4)
						S.fade(door, 0.4)
						S.fade(glass, 0.4)
						S.fade(knob, 0.4)
					end },
				})
			end, "forno")
		end,
	}
end
