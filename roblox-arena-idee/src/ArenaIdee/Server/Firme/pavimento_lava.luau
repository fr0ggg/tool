-- PAVIMENTO DI LAVA (stella D, trappola): gridi "IL PAVIMENTO E' LAVA!" e parte il conto alla rovescia
-- 3-2-1 mentre il terreno davanti a te diventa rosso scuro (l'avviso). Al "LAVA!" si accende arancione
-- e qua e la' spuntano dal pavimento una sedia, un tavolo e un divano: sono le isole sicure. Chi resta
-- con i piedi per terra salta in aria col sedere fumante ("SCOTTA!"), una volta al secondo.
-- Alla fine i mobili affondano nella lava ("BLUB") e il pavimento si raffredda in roccia scura.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LAVA = Color3.fromRGB(255, 110, 20)
	local DARK = Color3.fromRGB(110, 25, 10)
	local ROCK = Color3.fromRGB(45, 40, 40)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)
	local FURN = { { "chair", "" }, { "table", "" }, { "sofa", "" } }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local lava = G.fxColor(item.fx, item.colors[1] or LAVA)
			local R = 13 * math.clamp(item.size or 1, 0.8, 1.6)
			dir = dir or S.dir(u)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local center = S.ground(G.pos(u) + dir * (R + 1))
			local floor = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), color = DARK, transp = 0.5, cf = CFrame.new(center + UP * 0.08) * FLAT, life = 8 })
			S.say(u.model, "IL PAVIMENTO E' LAVA!", lava, 1.4)
			S.show("count", center + UP * 2, { n = 3, tx = "LAVA!", c = lava })
			S.warn(center, R, 1.5, lava)
			-- isole sicure: tre mobili sparsi
			local isles = {}
			local spots = { center - side * R * 0.55, center + dir * R * 0.5, center + side * R * 0.55 - dir * R * 0.3 }
			local hot = false
			S.seq({
				{ 1.5, function()
					if not (S.alive(rec) and floor.Parent) then
						return
					end
					hot = true
					floor.Color = lava
					floor.Material = Enum.Material.Neon
					floor.Transparency = 0.2
					S.flash(center, lava, R)
					for i = 1, 3 do
						local p = S.ground(spots[i])
						local m = S.prop(FURN[i][1], FURN[i][2], { item.colors[2] or Color3.fromRGB(150, 110, 70), Color3.fromRGB(230, 220, 200) }, 3)
						S.remove(m, 7)
						isles[i] = { m = m, pos = p }
						S.place(m, S.face(p - UP * 3, -dir))
						S.anim(0.4, function(a)
							if m.Parent then
								S.place(m, S.face(p - UP * 3 * (1 - S.ease.back(a)), -dir))
							end
						end)
					end
				end },
			})
			local nextTick, ticks = 2.5, 0
			S.loop(function(dt, t)
				if not (S.alive(rec) and floor.Parent and u.alive) then
					return false
				end
				if hot then
					floor.Transparency = 0.15 + math.sin(t * 6) * 0.08
				end
				if hot and t >= nextTick and ticks < 4 then
					ticks = ticks + 1
					nextTick = nextTick + 1
					S.show("smoke", center, { c = lava, c2 = DARK, n = 6, r = R * 0.7 })
					local list = S.targets(u.team, center, R)
					for j = 1, #list do
						local o = list[j].u
						local safe = false
						for i = 1, #isles do
							local d = G.pos(o) - isles[i].pos
							if Vector3.new(d.X, 0, d.Z).Magnitude < 3 then
								safe = true
							end
						end
						if not safe then
							S.hitOne(u, o, 4 * k, { knock = 10, up = 45, fx = item.fx, bag = rec })
							S.show("smoke", G.pos(o), { c = Color3.fromRGB(90, 90, 90), n = 4, r = 1 })
							S.say(o.model, (ticks % 2 == 1) and "SCOTTA!" or "AHIA AHIA!", lava, 0.8)
						end
					end
				end
				if t >= 6.2 then
					-- i mobili affondano, la lava diventa roccia
					hot = false
					for i = 1, #isles do
						local m, p = isles[i].m, isles[i].pos
						S.anim(0.6, function(a)
							if m.Parent then
								S.place(m, S.face(p - UP * 3.5 * a, -dir) * CFrame.Angles(a * 0.4, 0, 0))
							end
						end, function()
							S.remove(m)
						end)
						S.show("label", p + UP * 3, { tx = "BLUB", c = lava })
					end
					floor.Material = Enum.Material.Slate
					floor.Color = ROCK
					S.fade(floor, 1.2)
					return false
				end
				return true
			end, 8)
		end,
	}
end
