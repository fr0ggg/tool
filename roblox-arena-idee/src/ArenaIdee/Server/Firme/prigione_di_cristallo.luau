-- PRIGIONE DI CRISTALLO (stella M, trap): i cristalli viola che bloccano chi passa restano. In piu' sopra il
-- nemico compare un enorme BICCHIERE di cristallo capovolto: "OH, UN INSETTO!". Il cerchio avvisa e il
-- bicchiere cala di colpo, "TUMP!": preso, come una cimice sotto il vetro. Poi sotto il bicchiere scivola una
-- grande cartolina, "SCIIIC...", il bicchiere si alza col prigioniero, lo porta un po' piu' in la' e lo
-- scrolla fuori con gentilezza: "FUORI DI CASA!". Il bicchiere fa "DIN!" e si sbriciola in brillantini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(205, 185, 255)
	local CARD = Color3.fromRGB(250, 245, 230)
	local STAMP = Color3.fromRGB(220, 70, 90)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or GLASS)
			local D = 5 * math.clamp(item.size or 1, 0.8, 1.4)
			local H = 5.5
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local wall = S.part({ shape = "Cylinder", size = Vector3.new(H, D, D), color = c, mat = "Glass", transp = 0.65, life = 3.4 })
				local top = S.part({ shape = "Cylinder", size = Vector3.new(0.6, D + 0.3, D + 0.3), color = c, mat = "Glass", transp = 0.3, life = 3.4 })
				local shine = S.part({ size = Vector3.new(0.2, H - 1, 0.5), color = Color3.new(1, 1, 1), neon = true, transp = 0.3, life = 3.4 })
				local st = { pos = P + UP * 12, tilt = 0.5 }
				S.loop(function()
					if not wall.Parent then
						return false
					end
					local cf = CFrame.new(st.pos) * CFrame.fromAxisAngle(side, st.tilt)
					wall.CFrame = cf * CFrame.new(0, H / 2, 0) * ROT
					top.CFrame = cf * CFrame.new(0, H + 0.3, 0) * ROT
					shine.CFrame = cf * CFrame.new(0, H / 2, 0) * CFrame.new(-side * (D / 2 - 0.1) + d * 0.6)
					return true
				end, 3.4)
				S.say(P + UP * 9, "OH, UN INSETTO!", c, 0.8)
				S.warn(P, D / 2 + 0.5, 0.7, c)
				local card
				S.seq({
					{ 0.45, function()
						local p0 = st.pos
						S.anim(0.25, function(a)
							st.pos = p0:Lerp(P, a * a)
							st.tilt = 0.5 * (1 - a)
						end)
					end },
					{ 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "TUMP! PRESO!", c = c, size = 1.1 })
						S.fx("thud", { pos = P, r = D / 2 })
						S.hit(u, P, D / 2, 6 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = rec })
					end },
					-- la cartolina scivola sotto
					{ 1.05, function()
						card = S.part({ size = Vector3.new(D + 1, 0.15, D * 0.75), color = CARD, life = 2.3 })
						local stamp = S.part({ size = Vector3.new(0.9, 0.18, 1.1), color = STAMP, life = 2.3 })
						S.show("label", P + side * 4 + UP * 3, { tx = "SCIIIC...", c = CARD, size = 0.7 })
						S.loop(function(dt, t)
							if not card.Parent then
								return false
							end
							local a = math.min(1, t / 0.35)
							local base = st.pos + side * (D * 1.2 * (1 - a)) + UP * 0.1
							card.CFrame = S.face(base, d)
							stamp.CFrame = S.face(base + side * (D / 2 - 0.2) + d * (D * 0.25) + UP * 0.03, d)
							return true
						end, 2.3)
						S.say(top, "FUORI DI CASA!", c, 1)
					end },
					-- su e piu' in la', poi lo scrolla fuori
					{ 1.45, function()
						local p0 = st.pos
						S.anim(0.5, function(a)
							st.pos = p0 + d * (3 * a) + UP * (2.5 * math.sin(a * math.pi * 0.5))
						end)
						S.warn(P, D / 2 + 1.5, 0.75, c)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.tilt = -0.9 * math.sin(a * math.pi)
						end)
						S.show("label", P + d * 4 + UP * 6, { tx = "CIAO CIMICE!", c = c, size = 1 })
						S.hit(u, P - d * 0.5, D / 2 + 1.5, 8 * k, { knock = 35, up = 18, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						S.show("label", st.pos + UP * (H + 2), { tx = "DIN!", c = Color3.new(1, 1, 1), size = 0.9 })
						S.show("sparkle", st.pos + UP * 3, { c = c, n = 14, r = D / 2 })
						S.fade(wall, 0.4)
						S.fade(top, 0.4)
						S.fade(shine, 0.3)
						if card and card.Parent then
							S.fade(card, 0.4)
						end
					end },
				})
			end, "prigione di cristallo")
		end,
	}
end
