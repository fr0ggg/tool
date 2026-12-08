-- ANANAS (stella B): l'ananas rimbalza due volte verso il nemico ("BOING!"), poi il ciuffo di
-- foglie comincia a girare come un'elica e lo solleva in volo sopra di lui, col conto alla
-- rovescia. Esplode in aria e fa piovere pezzi di frutta, ognuno col suo cerchio d'avviso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(60, 170, 60)
	local GOLD = Color3.fromRGB(240, 190, 50)
	local FRUITS = {
		Color3.fromRGB(255, 220, 60),
		Color3.fromRGB(230, 40, 60),
		Color3.fromRGB(140, 200, 60),
		Color3.fromRGB(255, 150, 40),
	}

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local H = 2.2 * sz
		local R = math.clamp(8 * math.sqrt(sz), 6, 13)
		local c = G.fxColor(item.fx, GOLD)
		local ana = S.model(item, { height = H })
		rec.model = ana
		rec.bits = {}
		local blades = {}
		for i = 1, 3 do
			blades[i] = S.part({ size = Vector3.new(0.35, 0.12, 2.4) * sz, color = item.colors[2] or LEAF, life = 8 })
			rec.bits[#rec.bits + 1] = blades[i]
		end
		local st = { spin = 0, speed = 2, pos = G.pos(u) + dir * 2 + UP * 2, tilt = 0 }
		S.loop(function(dt)
			if not (S.alive(rec) and ana.Parent) then
				for _, p in ipairs(blades) do
					S.remove(p)
				end
				return false
			end
			st.spin = st.spin + st.speed * dt
			local cf = CFrame.new(st.pos) * CFrame.Angles(st.tilt, 0, 0)
			S.place(ana, cf)
			local topCf = cf * CFrame.new(0, H + 0.2, 0)
			for i = 1, 3 do
				blades[i].CFrame = topCf * CFrame.Angles(0, st.spin + i * (math.pi * 2 / 3), 0) * CFrame.new(0, 0, -1.1 * sz)
			end
			return true
		end, 8)
		S.say(ana, "HO LA CORONA!", GOLD, 0.9)

		-- 1) due rimbalzi verso il nemico
		local e, goal
		local function hop(from, to, time, done)
			S.anim(time, function(a)
				st.pos = from:Lerp(to, a) + UP * (4 * 4 * a * (1 - a))
				st.tilt = a * math.pi * 2
			end, function()
				st.tilt = 0
				S.fx("thud", { pos = to, r = 2 })
				S.show("label", to + UP * 3, { tx = "BOING!", c = GOLD })
				if done then
					done()
				end
			end)
		end
		S.seq({
			{ 0.4, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				e = S.enemy(u, 40)
				goal = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 16)
				local start = st.pos
				local d = G.flatDir(start, goal)
				local dist = (Vector3.new(goal.X, 0, goal.Z) - Vector3.new(start.X, 0, start.Z)).Magnitude
				local b1 = S.ground(start + d * (dist * 0.4))
				local b2 = S.ground(start + d * math.max(2, dist - 4))
				hop(start, b1, 0.45, function()
					hop(b1, b2, 0.4)
				end)
			end },
			-- 2) l'elica di foglie lo solleva sopra il nemico, conto alla rovescia
			{ 1.35, function()
				if not (S.alive(rec) and ana.Parent) then
					return
				end
				S.say(ana, "BZZZZ!", LEAF, 0.8)
				S.show("count", ana, { n = 3, tx = "MACEDONIA!", c = GOLD })
				local from = st.pos
				local final
				S.anim(0.6, function(a)
					st.speed = 2 + 28 * a
				end)
				S.anim(1.8, function(a)
					if e and e.alive and a < 0.33 then
						goal = S.ground(G.pos(e))
					end
					local over = goal + UP * 8 + Vector3.new(math.sin(a * 12), 0, math.cos(a * 12)) * 0.6
					st.pos = from:Lerp(over, S.ease.inOut(math.min(1, a * 1.6)))
					if a >= 0.33 and not final then
						-- avviso fisso: 1,2 s prima dello scoppio
						final = goal
						S.warn(final, R, 1.2, c)
					end
				end, function()
					-- 3) scoppio in aria e pioggia di frutta
					if not (S.alive(rec) and ana.Parent) then
						return
					end
					final = final or goal
					local air = st.pos
					ana:Destroy()
					S.boom(u, final + UP * 2, R, 14 * k, { fx = item.fx, knock = 45, c = GOLD, bag = rec })
					S.shake(final, 2)
					S.show("label", final + UP * 7, { tx = "MACEDONIA!", c = GOLD })
					S.show("confetti", final + UP * 3, { c = FRUITS[1], c2 = FRUITS[2] })
					local near = G.targets(u.team, final, R * 2)
					for i = 1, 8 do
						local ang = i / 8 * math.pi * 2 + math.random() * 0.4
						local land = S.ground(final + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (R * (0.5 + (i % 3) * 0.35)))
						if i <= 2 and near[i] then
							land = S.ground(G.pos(near[i].u))
						end
						S.warn(land, 2.5, 0.6, FRUITS[(i % 4) + 1])
						local chunk = S.part({ size = Vector3.new(1, 1, 1) * sz, color = FRUITS[(i % 4) + 1], life = 1.5 })
						S.fly(chunk, air, land + UP * 0.5, 0.6, 5, function()
							S.remove(chunk)
							if S.alive(rec) then
								S.fx("poof", { pos = land, r = 2, c = FRUITS[(i % 4) + 1] })
								S.hit(u, land + UP, 2.5, 4 * k, { fx = item.fx, knock = 15, bag = rec })
							end
						end, 2)
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5
			rec.expires = G.now() + 5
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.remove(rec.model)
			end
		end,
	}
end
