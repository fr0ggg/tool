-- SABBIE MOBILI (stella C): sotto il nemico piu' vicino il terreno diventa una pozza di sabbia che gira
-- a spirale (prima il cerchio ocra). La sabbia tira tutti verso il centro facendo "GLUB GLUB"; chi resta
-- dentro troppo affonda fino al collo: un collare di sabbia lo blocca ("AFFONDO!") e la sabbia lo
-- stritola piano. Alla fine la pozza fa un grande "BLURP!" e sputa fuori tutti, poi si richiude.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(215, 180, 110)
	local DARK = Color3.fromRGB(165, 125, 70)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SAND)
		local sz = math.clamp(item.size or 1, 0.8, 1.6)
		local R = 7 * sz
		local e = S.enemy(u, 40)
		local center = e and S.ground(G.pos(e)) or S.ground(spot + dir * 6)
		S.warn(center, R, 0.8, DARK)
		S.say(center + UP * 3, "GLUB...", c, 0.8)

		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = SAND, mat = "Sand", life = 8 })
		local rings = {}
		for i = 1, 2 do
			rings[i] = S.part({ size = Vector3.new(R * 1.4 / i, 0.12, 0.5), color = DARK, mat = "Sand", life = 8 })
		end
		local open = 0
		S.anim(0.8, function(a)
			open = S.ease.out(a)
		end)
		local inside = {}
		local trapped = {}
		local collars = {}
		local nextTick = 1.8
		local nextGlub = 1
		S.loop(function(dt, t)
			if not (S.alive(rec) and u.alive and pool.Parent) then
				if not S.alive(rec) then
					S.remove(pool)
					for i = 1, 2 do
						S.remove(rings[i])
					end
					for _, col in pairs(collars) do
						S.remove(col)
					end
				end
				return false
			end
			local r = R * open
			pool.Size = Vector3.new(0.2, r * 2, r * 2)
			pool.CFrame = CFrame.new(center + UP * 0.08) * CFrame.Angles(0, t * 2, math.pi / 2)
			for i = 1, 2 do
				rings[i].CFrame = CFrame.new(center + UP * 0.2) * CFrame.Angles(0, (i == 1 and 1 or -1.6) * t * 2.5, 0)
			end
			if t < 0.8 then
				return true
			end
			if t >= nextGlub then
				nextGlub = t + 0.7
				local ang = t * 3
				local p = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R * 0.5
				S.fx("pop", { pos = p, r = 1, c = SAND })
				S.say(p + UP * 1.5, "GLUB", DARK, 0.4)
			end
			local list = G.targets(u.team, center, R)
			local now = {}
			for i = 1, #list do
				local o = list[i].u
				now[o] = true
				inside[o] = (inside[o] or 0) + dt
				if (G.pos(o) - center).Magnitude > 1 then
					G.pull(o, G.flatDir(G.pos(o), center) * (5 * dt))
				end
				S.status(o, "slow", 0.4, 1, u)
				if inside[o] > 1 and not trapped[o] then
					trapped[o] = G.now() + 1.8
					S.status(o, "glue", 1.6, 1, u)
					S.show("label", o, { tx = "AFFONDO!", c = c })
					local col = S.part({ shape = "Ball", size = Vector3.new(4, 2.4, 4), color = SAND, mat = "Sand", life = 1.8 })
					collars[o] = col
				end
			end
			for o, col in pairs(collars) do
				if col.Parent and o.alive then
					col.CFrame = CFrame.new(S.ground(G.pos(o)) + UP * 1.6)
				end
				if trapped[o] and G.now() > trapped[o] then
					S.remove(col)
					collars[o] = nil
					trapped[o] = nil
					inside[o] = -1.5 -- un attimo di respiro prima di affondare di nuovo
				end
			end
			for o in pairs(inside) do
				if not now[o] then
					inside[o] = nil
				end
			end
			-- la sabbia stritola chi e' dentro (la pozza si vede da un pezzo)
			if t >= nextTick then
				nextTick = t + 1
				for i = 1, #list do
					S.hitOne(u, list[i].u, (trapped[list[i].u] and 4 or 2) * k, { knock = 0, fx = item.fx, bag = rec })
				end
			end
			return true
		end, 7)

		-- finale: la pozza sputa tutti fuori
		S.seq({
			{ 5.4, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.warn(center, R, 0.6, c)
				S.say(center + UP * 3, "BLURP...", c, 0.6)
			end },
			{ 6, function()
				if S.alive(rec) and u.alive then
					S.fx("geyser", { pos = center, r = R * 0.6, c = SAND })
					S.show("props", center + UP, { c = SAND, n = 10, mode = "cube" })
					S.show("label", center + UP * 4, { tx = "BLURP!", c = c })
					S.hit(u, center, R, 6 * k, { knock = 55, up = 40, fx = item.fx, bag = rec })
				end
				for _, col in pairs(collars) do
					S.remove(col)
				end
				local r0 = pool.Parent and pool.Size.Y or 1
				S.anim(0.5, function(a)
					if pool.Parent then
						local r = math.max(0.2, r0 * (1 - a))
						pool.Size = Vector3.new(0.2, r, r)
					end
				end, function()
					S.remove(pool)
					for i = 1, 2 do
						S.remove(rings[i])
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6.8
			rec.expires = G.now() + 6.8
			spot = spot or S.front(u, 6)
			S.seq({
				{ 0.1, function()
					if S.alive(rec) and u.alive then
						run(rec, spot, dir or S.dir(u))
					end
				end },
			})
		end,
	}
end
