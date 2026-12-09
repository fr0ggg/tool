-- LEOPARDO (stella E, creatura): il leopardo caccia come sempre. Ogni tanto dal nulla spunta un ramo
-- e lui ci salta sopra appostato; le macchie sul dorso si accendono una dopo l'altra (piu' sono
-- accese, piu' e' vicino il balzo) e sotto il nemico piu' lontano si apre il cerchio. Poi balza
-- giu' come una freccia ("GRRAO!") e lo insegue per tre zampate, ognuna col suo piccolo avviso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(105, 70, 40)
	local LEAF = Color3.fromRGB(70, 150, 60)
	local SPOT = Color3.fromRGB(255, 170, 40)

	local function ambush(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SPOT)
		-- il nemico piu' lontano entro 40 (se c'e'), se no quello che sta cacciando
		local prey, far = t, 0
		local list = S.targets(me.team, me.pos, 40)
		for i = 1, #list do
			local d = (G.pos(list[i].u) - me.pos).Magnitude
			if d > far then
				prey, far = list[i].u, d
			end
		end
		S.hold(me, 3.6)
		local h = 5
		local base = me.pos
		local branch = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.8, 0.8), color = BARK, mat = "Wood", life = 3.2 })
		local leaves = S.part({ shape = "Ball", size = Vector3.new(3, 2, 3), color = LEAF, mat = "Grass", life = 3.2 })
		branch.CFrame = CFrame.new(base + UP * (h - 0.4)) * CFrame.Angles(0, math.atan2(me.facing.X, me.facing.Z), 0)
		leaves.CFrame = branch.CFrame * CFrame.new(3, 0.6, 0)
		S.fx("build", { pos = base + UP * h, r = 3, c = LEAF })
		S.anim(0.3, function(a)
			me.hover = h * S.ease.out(a)
		end)
		-- macchie sul dorso che si accendono
		local spots = {}
		for i = 1, 5 do
			spots[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.fromRGB(40, 30, 20), life = 1.4 })
		end
		local lock
		S.anim(1.2, function(a)
			if not (model.Parent and me.alive) then
				return
			end
			local cf = S.cf(model)
			for i = 1, 5 do
				spots[i].CFrame = cf * CFrame.new((i % 2 == 0) and 0.4 or -0.4, (S.height(model) * 0.55), -1.2 + i * 0.5)
				if a > i / 6 then
					spots[i].Color = c
					spots[i].Material = Enum.Material.Neon
				end
			end
			if a > 0.45 and not lock then
				lock = prey.alive and S.ground(G.pos(prey)) or S.ground(me.pos + me.facing * 14)
				S.warn(lock, 4, 0.65, c)
				S.say(model, "...", c, 0.6)
			end
		end, function()
			for i = 1, 5 do
				S.remove(spots[i])
			end
			if not (me.alive and model.Parent and S.alive(rec) and lock) then
				return
			end
			-- il balzo
			local from = me.pos
			me.facing = G.flatDir(from, lock)
			S.say(model, "GRRAO!", c, 0.7)
			S.anim(0.35, function(a)
				if me.alive then
					me.pos = S.ground(from:Lerp(lock, a))
					me.hover = h * (1 - a) + math.sin(a * math.pi) * 4
				end
			end, function()
				me.hover = 0
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("thud", { pos = lock, r = 4 })
				S.hit(me, lock, 4, 8 * k, { knock = 30, fx = item.fx, bag = rec })
				-- tre zampate inseguendo la preda
				for j = 1, 3 do
					S.seq({ { j * 0.55 - 0.5, function()
						if not (me.alive and prey.alive and S.alive(rec)) then
							return
						end
						local p = S.ground(G.pos(prey))
						if (p - me.pos).Magnitude > 16 then
							return
						end
						me.facing = G.flatDir(me.pos, p)
						me.pos = S.ground(me.pos:Lerp(p, 0.6))
						S.warn(p, 3, 0.5, c)
						S.seq({ { 0.5, function()
							if me.alive and model.Parent then
								local leg = (j % 2 == 1) and "LegFL" or "LegFR"
								S.pose(model, leg, CFrame.Angles(math.rad(-70), 0, 0), 0.06)
								S.fx("swing", { model = model, c = c, arc = 90, reach = 4, n = 1 })
								S.hit(me, p, 3, 3 * k, { knock = 15, fx = item.fx, bag = rec })
								S.seq({ { 0.2, function()
									if model.Parent then
										S.pose(model, leg, CFrame.new(), 0.15)
									end
								end } })
							end
						end } })
					end } })
				end
			end)
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 40,
				pause = 3.6,
				fn = function(me, t)
					return ambush(me, t, rec)
				end,
			}
		end,
	}
end
