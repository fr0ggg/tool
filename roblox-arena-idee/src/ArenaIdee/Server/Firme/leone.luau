-- LEONE (stella A): una roccia spunta dal terreno, il leone ci salta sopra e ruggisce con la criniera
-- al vento: il ruggito e' un'onda visibile che fa arretrare tutti (cinematica). Poi combatte a turno:
-- onda-ruggito che stordisce, e balzo sul nemico piu' forte che lo inchioda a terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MANE = Color3.fromRGB(230, 170, 70)
	local ROCK = Color3.fromRGB(130, 120, 110)

	local function live(rec, me)
		return S.alive(rec) and me.alive and me.model and me.model.Parent
	end

	-- onda del ruggito: anello che si allarga da "pos" fino a "r"
	local function wave(pos, r, c)
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2, 2), color = c, neon = true, transp = 0.3, life = 1 })
		local ring2 = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = Color3.new(1, 1, 1), neon = true, transp = 0.5, life = 1 })
		S.anim(0.6, function(a)
			local d = 2 + r * 2 * S.ease.out(a)
			if ring.Parent then
				ring.Size = Vector3.new(0.4, d, d)
				ring.CFrame = CFrame.new(pos + UP * (1 + a)) * CFrame.Angles(0, 0, math.pi / 2)
				ring.Transparency = 0.3 + 0.7 * a
			end
			if ring2.Parent then
				ring2.Size = Vector3.new(0.3, d * 0.75, d * 0.75)
				ring2.CFrame = CFrame.new(pos + UP * (2 + a)) * CFrame.Angles(0, 0, math.pi / 2)
				ring2.Transparency = 0.5 + 0.5 * a
			end
		end, function()
			S.remove(ring)
			S.remove(ring2)
		end)
	end

	local function rockEntrance(rec, me, withCine)
		local u = S.owner(rec)
		local item = rec.item
		local p = me.pos
		local h = math.clamp(me.height or 4, 2, 20)
		local rh = math.clamp(h * 0.9, 2.5, 12)
		local toward = u and G.flatDir(p, G.pos(u)) or Vector3.new(0, 0, 1)
		local speed = me.speed
		me.speed = 0
		me.hover = -(h + 4)
		me.cool = G.now() + 3
		if me.special then
			me.special.next = G.now() + 3.4
		end
		local rock = S.prop("boulder", "", { ROCK, Color3.fromRGB(110, 100, 95) }, rh)
		rec.rock = rock
		S.place(rock, CFrame.new(p - UP * rh))
		S.fx("uproot", { pos = p, r = rh })
		S.shake(p, 1)
		S.anim(0.6, function(a)
			if rock.Parent then
				S.place(rock, CFrame.new(p - UP * rh * (1 - S.ease.out(a))) * CFrame.Angles(0, a * 0.5, 0))
			end
		end)
		if withCine and u then
			local side = Vector3.new(-toward.Z, 0, toward.X)
			S.cine(u, {
				title = "IL RUGGITO!",
				c = MANE,
				shots = {
					{ from = p + toward * (h * 3) + UP * 1, at = p + UP * (rh + h * 0.5), t = 1.0, fov = 55 },
					{ from = p + toward * (h * 1.6) + side * h * 1.2 + UP * (rh + h * 0.4), at = p + UP * (rh + h * 0.7), t = 1.2, fov = 45 },
				},
			})
		end
		S.seq({
			-- il leone balza sulla roccia
			{ 0.6, function()
				if not live(rec, me) then
					return
				end
				local from = p + toward * (rh + 2)
				S.fx("poof", { pos = from, r = 3, c = MANE })
				S.anim(0.45, function(a)
					if me.alive then
						me.pos = from:Lerp(p, a)
						me.hover = rh * a + h * 1.2 * 4 * a * (1 - a)
					end
				end, function()
					if me.alive then
						me.pos = p
						me.hover = rh
					end
				end)
			end },
			-- ruggito con la criniera al vento: onda che spinge via (niente danni)
			{ 1.3, function()
				if not live(rec, me) then
					return
				end
				S.pose(me.model, "Head", CFrame.Angles(math.rad(-30), 0, 0), 0.2)
				S.pose(me.model, "Jaw", CFrame.Angles(math.rad(40), 0, 0), 0.15)
				S.say(me.model, "ROOOAARRR!", MANE, 1.4)
				S.fx("aura", { model = me.model, c = MANE, r = h, time = 1.2 })
				S.fx("cloud", { pos = p + UP * (rh + h), r = h * 1.5, time = 1, c = Color3.fromRGB(255, 230, 170) })
				wave(p + UP * rh, 18, G.fxColor(item.fx, MANE))
				S.shake(p, 1.5)
				if u then
					for _, e in ipairs(G.targets(u.team, p, 18)) do
						G.knock(e.u, G.flatDir(p, G.pos(e.u)) * 45 + UP * 15)
					end
				end
			end },
			{ 2.3, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "Head", CFrame.new(), 0.25)
					S.pose(me.model, "Jaw", CFrame.new(), 0.25)
				end
				if not me.alive then
					return
				end
				-- giu' dalla roccia, che sprofonda
				local land = S.ground(p - toward * (rh + 2))
				S.anim(0.4, function(a)
					if me.alive then
						me.pos = p:Lerp(land, a)
						me.hover = rh * (1 - a) + h * 4 * a * (1 - a) * 0.5
					end
				end, function()
					if me.alive then
						me.hover = 0
						me.pos = land
					end
					me.speed = speed
				end)
				S.anim(0.8, function(a)
					if rock.Parent then
						S.place(rock, CFrame.new(p - UP * rh * a))
					end
				end, function()
					S.remove(rock)
				end)
			end },
		})
	end

	local function roarWave(me, rec)
		local item = rec.item
		local k = S.mul(item)
		local model = me.model
		local R = 12
		S.warn(me.pos, R, 0.6, MANE)
		S.pose(model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.3)
		S.say(model, "GRRR...", MANE, 0.6)
		S.seq({
			{ 0.6, function()
				if not live(rec, me) then
					return
				end
				S.pose(model, "Jaw", CFrame.Angles(math.rad(40), 0, 0), 0.1)
				S.say(model, "ROAAAR!", MANE, 0.9)
				wave(me.pos, R, G.fxColor(item.fx, MANE))
				S.hit(me, me.pos, R, 4 * k, { knock = 55, stun = 0.5, fx = item.fx, bag = rec })
			end },
			{ 1.3, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.2)
					S.pose(model, "Head", CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	-- balzo sul nemico con piu' vita: avviso dove atterra, poi lo inchioda
	local function pounce(me, rec)
		local item = rec.item
		local k = S.mul(item)
		local model = me.model
		local h = math.clamp(me.height or 4, 2, 20)
		local best, bestHp = nil, -1
		for _, e in ipairs(G.targets(me.team, me.pos, 30)) do
			local hp = G.getHp(e.u) or 0
			if hp > bestHp then
				best, bestHp = e.u, hp
			end
		end
		if not best then
			return false
		end
		local spot = S.ground(G.pos(best))
		local speed = me.speed
		me.speed = 0
		me.hover = -0.4
		S.warn(spot, 3.5, 0.7, Color3.fromRGB(255, 90, 60))
		S.say(model, "IL PIU' FORTE...", MANE, 0.8)
		S.pose(model, "Head", CFrame.Angles(math.rad(15), 0, 0), 0.3)
		S.seq({
			{ 0.7, function()
				if not live(rec, me) then
					me.speed = speed
					return
				end
				local from = me.pos
				-- se la preda si e' spostata di poco (resta vicino all'avviso), il balzo la segue
				if best.alive and (S.ground(G.pos(best)) - spot).Magnitude < 6 then
					spot = S.ground(G.pos(best))
				end
				local land = spot - G.flatDir(from, spot) * 1.5
				S.fx("dash", { model = model, c = MANE })
				S.anim(0.45, function(a)
					if me.alive then
						me.pos = from:Lerp(land, a)
						me.hover = h * 1.4 * 4 * a * (1 - a)
					end
				end, function()
					if not me.alive then
						return
					end
					me.hover = 0
					me.pos = land
					S.fx("thud", { pos = spot, r = 4 })
					S.pose(model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.1)
					local n, list = S.hit(me, spot, 3.5, 10 * k, { knock = 8, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "grab", 1.2, 1, me)
					end
					S.say(model, n > 0 and "PRESO!" or "GRR!", MANE, 0.8)
				end)
			end },
			{ 1.8, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.2)
					S.pose(model, "Head", CFrame.new(), 0.2)
				end
				me.speed = speed
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for i, me in ipairs(rec.units) do
				if me.alive and me.model then
					rockEntrance(rec, me, i == 1)
				end
			end
		end,
		onUnit = function(u, rec)
			local n = 0
			u.special = {
				every = 4.5,
				range = 22,
				pause = 1.8,
				next = G.now() + 3.4,
				fn = function(me, t)
					if not live(rec, me) then
						return false
					end
					n = n + 1
					if n % 2 == 1 then
						return pounce(me, rec) or roarWave(me, rec)
					end
					return roarWave(me, rec)
				end,
			}
		end,
		onEnd = function(rec)
			if rec.rock and rec.rock.Parent then
				S.remove(rec.rock)
			end
		end,
	}
end
