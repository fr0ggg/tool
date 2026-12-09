-- VERME (stella G, colpo): il verme spunta da un buco proprio sotto i piedi del nemico e si dimena
-- facendo "CUCU'!": e' un'esca. Dal cielo arriva un uccellaccio che gli gira sopra (cerchio d'avviso) e
-- poi picchia giu' a becco aperto... ma il verme si ritira nel buco all'ultimo ("IIH!") e il becco si
-- pianta sul nemico: "BECCATO!", e vola in aria. Il verme risbuca, fa "MANCATO, UCCELLACCIO!" e sputa una zolla.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(235, 140, 150)
	local DIRT = Color3.fromRGB(90, 60, 40)
	local BIRD = Color3.fromRGB(70, 60, 80)
	local BEAK = Color3.fromRGB(255, 190, 40)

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
			local c = item.colors[1] or PINK
			local wc = G.fxColor(item.fx, BEAK)
			local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
			S.say(u.model, "ESCA PRONTA!", c, 0.6)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local at = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 40))
				local fwd = G.flatDir(G.pos(u), at)
				if fwd.Magnitude < 0.5 then
					fwd = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-fwd.Z, 0, fwd.X)
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.6, 2.6), color = DIRT, mat = "Ground", life = 3.4, cf = CFrame.new(at + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
				local seg = {}
				for i = 1, 5 do
					local s = 1.1 - i * 0.06
					seg[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = (i == 5) and (item.colors[2] or c) or c, life = 3.4 })
				end
				-- l'uccellaccio: corpo, becco, occhio e due ali che sbattono
				local body = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.2, 3.4), color = BIRD, life = 3 })
				local beak = S.part({ size = Vector3.new(0.6, 0.6, 1.8), color = wc, life = 3 })
				local eye = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.new(1, 1, 1), neon = true, life = 3 })
				local wl = S.part({ size = Vector3.new(4, 0.25, 1.6), color = BIRD, life = 3 })
				local wr = S.part({ size = Vector3.new(4, 0.25, 1.6), color = BIRD, life = 3 })
				local out, hi = 0, at + UP * 24
				local bp, bdir = hi, fwd
				S.anim(0.3, function(a) out = a end)
				S.say(at + UP * 4, "CUCU'!", c, 0.8)
				S.warn(at, R, 1.05, wc)
				S.loop(function(dt, t)
					if not hole.Parent then
						return false
					end
					for i = 1, 5 do
						if seg[i].Parent then
							seg[i].CFrame = CFrame.new(at + UP * ((i - 0.5) * 0.85 * out - 0.6) + side * math.sin(t * 8 + i) * 0.35 * out)
						end
					end
					if body.Parent then
						if t < 0.6 then
							local ang = t * 7
							bp = hi + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 7
							bdir = Vector3.new(-math.sin(ang), 0, math.cos(ang))
						elseif t < 1.05 then
							local a = (t - 0.6) / 0.45
							bp = bp:Lerp(at + UP * 1.6, a * a)
							bdir = (at - bp).Magnitude > 0.5 and (at - bp).Unit or fwd
						elseif t < 1.6 then
							bp = at + UP * (1.6 + (t - 1.05) * 9)
							bdir = Vector3.new(math.cos(t * 20), -0.3, math.sin(t * 20))
						else
							bp = bp + (fwd + UP * 0.6) * 30 * dt
							bdir = fwd
						end
						local cf = CFrame.lookAt(bp, bp + bdir)
						local flap = math.sin(t * 16) * 0.7
						body.CFrame = cf
						beak.CFrame = cf * CFrame.new(0, -0.1, -2.3)
						eye.CFrame = cf * CFrame.new(0, 0.6, -1.4)
						wl.CFrame = cf * CFrame.new(-1.2, 0.3, 0) * CFrame.Angles(0, 0, flap) * CFrame.new(-1.8, 0, 0)
						wr.CFrame = cf * CFrame.new(1.2, 0.3, 0) * CFrame.Angles(0, 0, -flap) * CFrame.new(1.8, 0, 0)
					end
					return t < 3.2
				end, 3.4)
				S.seq({
					{ 0.85, function()
						S.anim(0.15, function(a) out = 1 - a end)
						S.say(at + UP * 3, "IIH!", c, 0.5)
					end },
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("crater", { pos = at, r = R })
						S.shake(at, 1)
						S.show("label", at + UP * 5, { tx = "BECCATO!", c = wc })
						S.hit(u, at, R, 12 * k, { knock = 8, up = 22, stun = 0.6, fx = item.fx, bag = rec })
						S.say(body, "@#!?", Color3.new(1, 1, 1), 0.6)
					end },
					{ 1.7, function()
						S.anim(0.25, function(a) out = a end)
						S.say(at + UP * 4, "MANCATO, UCCELLACCIO!", c, 0.8)
						S.warn(at, R * 0.8, 0.6, DIRT)
					end },
					{ 2.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("geyser", { c = DIRT, pos = at, r = R * 0.8 })
						S.show("props", at + UP, { mode = "cube", c = DIRT, n = 8 })
						S.hit(u, at, R * 0.8, 4 * k, { knock = 15, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.anim(0.3, function(a) out = 1 - a end)
						S.fade(body, 0.3)
						S.fade(hole, 0.4)
					end },
				})
			end, "verme")
		end,
	}
end
