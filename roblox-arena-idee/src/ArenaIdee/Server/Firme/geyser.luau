-- GEYSER (stella E): sotto il nemico il terreno si crepa e GORGOGLIA: bollicine che salgono e sbuffi
-- di vapore per un secondo ("BLUB... BLUB..."), con il cerchio d'avviso. Poi il geyser esplode verso
-- l'alto: una colonna d'acqua bollente che lancia in aria chi c'e' sopra ("FSSSHHH!"). Quando ricade,
-- restano tre pozze fumanti: chi ci mette piede salta su scottato ("SCOTTA!") come sui carboni ardenti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 190, 240)
	local STEAM = Color3.fromRGB(245, 250, 255)
	local ROCK = Color3.fromRGB(120, 105, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 7
			rec.expires = G.now() + 7
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or WATER)
			local R = 5.5 * math.clamp(item.size or 1, 0.8, 1.6)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local at = e and S.ground(G.pos(e)) or S.aim(u, rec.ps.aim, 50)
				at = S.ground(at)
				-- 1) crepe e gorgoglio (avviso 1 s)
				S.warn(at, R, 1, c)
				local cracks = {}
				for i = 1, 4 do
					local ang = i * math.pi / 2 + 0.4
					local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
					cracks[i] = S.part({ size = Vector3.new(0.4, 0.1, R * 0.9), cf = CFrame.lookAt(at + d * R * 0.45 + UP * 0.06, at + d * R + UP * 0.06), color = ROCK, mat = "Slate", life = 1.4 })
				end
				S.say(at + UP * 2, "BLUB... BLUB...", c, 1)
				S.show("smoke", at, { c = STEAM, n = 6, r = R * 0.6 })
				S.show("glyphs", at, { tx = "o", c = c, n = 8, mode = "rise", r = R * 0.6, dur = 1 })
				S.shake(at, 0.5)
				G.after(1, function()
					for i = 1, 4 do
						S.fade(cracks[i], 0.4)
					end
					if not (S.alive(rec) and u.alive) then
						return
					end
					-- 2) la colonna d'acqua
					local col = S.part({ shape = "Cylinder", size = Vector3.new(1, R * 1.4, R * 1.4), color = c, transp = 0.3, mat = "Glass", life = 1.6 })
					local cap = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 1.2, R * 2), color = STEAM, transp = 0.4, life = 1.6 })
					S.anim(1.2, function(a)
						local h = 22 * (a < 0.3 and S.ease.out(a / 0.3) or (1 - (a - 0.3) / 0.7))
						h = math.max(1, h)
						col.Size = Vector3.new(h, R * 1.4 * (1 - a * 0.4), R * 1.4 * (1 - a * 0.4))
						col.CFrame = CFrame.new(at + UP * h / 2) * CFrame.Angles(0, 0, math.pi / 2)
						cap.CFrame = CFrame.new(at + UP * h)
					end, function()
						S.remove(col)
						S.remove(cap)
					end)
					S.show("label", at + UP * 8, { tx = "FSSSHHH!", c = STEAM, size = 1.4 })
					S.fx("geyser", { c = c, pos = at, r = R })
					S.hit(u, at, R, 13 * k, { knock = 5, up = 75, fx = item.fx, bag = rec })
					-- 3) tre pozze calde che fanno saltellare
					local pools = {}
					for i = 1, 3 do
						local ang = i * math.pi * 2 / 3
						local p = S.ground(at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R * 0.9)
						local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3.6, 3.6), cf = CFrame.new(p + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = c, neon = true, transp = 0.35, life = 5 })
						pools[i] = { p = p, disc = disc, seen = {} }
					end
					local tick = 0
					S.loop(function(dt, t)
						if not (S.alive(rec) and u.alive) or t > 4 then
							for i = 1, 3 do
								if pools[i].disc.Parent then
									S.fade(pools[i].disc, 0.4)
								end
							end
							return false
						end
						tick = tick + dt
						if tick < 0.25 or t < 0.6 then
							return true
						end
						tick = 0
						for i = 1, 3 do
							local pl = pools[i]
							pl.disc.Transparency = 0.3 + 0.15 * math.sin(t * 8 + i)
							local list = S.targets(u.team, pl.p, 1.8)
							for j = 1, #list do
								local o = list[j].u
								if (pl.seen[o] or 0) < G.now() then
									pl.seen[o] = G.now() + 1
									S.hitOne(u, o, 2 * k, { knock = 0, up = 35, fx = item.fx, bag = rec })
									S.say(G.pos(o) + UP * 3, "SCOTTA!", STEAM, 0.6)
									S.show("smoke", pl.p, { c = STEAM, n = 3, r = 1.5 })
								end
							end
						end
						return true
					end, 5)
				end, "geyser esplode")
			end, "geyser")
		end,
	}
end
