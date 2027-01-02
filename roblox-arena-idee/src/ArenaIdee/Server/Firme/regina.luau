-- REGINA (stella D, potere): il fascino normale resta. In piu' la regina sventola il fazzoletto
-- ("CARROZZA!"): la corsia si illumina e una carrozza di cristallo con le ruote d'oro arriva da dietro
-- di lei e travolge chi trova. Poi si siede per il te' ("L'ORA DEL TE'."): appare la tazzina e, finche'
-- beve, chi osa avvicinarsi si vede comparire un cerchio sotto i piedi e... una zolletta gigante in testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(170, 230, 255)
	local GOLD = Color3.fromRGB(255, 210, 80)
	local SUGAR = Color3.fromRGB(250, 250, 245)

	local function near(o, p, r)
		local q = G.pos(o)
		return Vector3.new(q.X - p.X, 0, q.Z - p.Z).Magnitude <= r + (o.radius or 1)
	end

	-- la carrozza: cupola di vetro, corona sul tetto e quattro ruote (6 parti)
	local function coach(gold)
		local m = {}
		m.body = S.part({ size = Vector3.new(4.5, 4, 5.5), shape = "Ball", color = GLASS, mat = "Glass", transp = 0.35, life = 3 })
		m.top = S.part({ size = Vector3.new(1.2, 1.2, 1.2), shape = "Ball", color = gold, neon = true, life = 3 })
		m.w = {}
		for i = 1, 4 do
			m.w[i] = S.part({ size = Vector3.new(0.5, 2.2, 2.2), shape = "Cylinder", color = gold, mat = "Metal", life = 3 })
		end
		return m
	end
	local function placeCoach(m, p, dir, roll)
		local cf = S.face(p, dir)
		m.body.CFrame = cf * CFrame.new(0, 3, 0)
		m.top.CFrame = cf * CFrame.new(0, 5.3, 0)
		for i = 1, 4 do
			local x = (i % 2 == 0) and 2.4 or -2.4
			local z = (i <= 2) and -1.8 or 1.8
			m.w[i].CFrame = cf * CFrame.new(x, 1.1, z) * CFrame.Angles(roll, 0, 0)
		end
	end

	local function royal(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local gold = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, GLASS)
		local e = S.enemy(u, 40)
		local p0 = G.pos(u)
		local dir = e and G.flatDir(p0, G.pos(e)) or S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		-- il fazzoletto che sventola
		local hanky = S.part({ size = Vector3.new(1.2, 1.2, 0.08), color = Color3.new(1, 1, 1), life = 1.4 })
		S.anim(1.2, function(a)
			if hanky.Parent and u.alive and u.root then
				hanky.CFrame = CFrame.new(G.pos(u) + side * 1.4 + UP * 3.5) * CFrame.Angles(0, 0, math.sin(a * 25) * 0.6)
			end
		end)
		S.say(u.model, "CARROZZA!", gold, 1)
		local A = S.ground(p0 - dir * 6 + side * 3)
		local B = S.ground((e and G.pos(e) or (p0 + dir * 20)) + dir * 8)
		local lane = G.flatDir(A, B)
		for i = 1, 4 do
			S.warn(S.ground(A:Lerp(B, i / 4)), 3.5, 0.9, c)
		end
		S.seq({ { 0.9, function()
			if not u.alive then
				return
			end
			local m = coach(gold)
			local seen = {}
			local last = A
			S.show("sparkle", A + UP * 3, { c = GLASS, n = 10 })
			S.anim(0.8, function(a)
				if not m.body.Parent then
					return
				end
				local p = A:Lerp(B, a)
				placeCoach(m, p, lane, -a * 14)
				local got = S.sweep(u, last + UP * 2, p + UP * 2, 3, 9 * k, { knock = 55, up = 20, fx = item.fx, bag = bag }, seen)
				for i = 1, #got do
					S.show("label", got[i], { tx = "PERMESSO!", c = gold })
				end
				last = p
			end, function()
				S.fx("poof", { pos = B, r = 4, c = GLASS })
				S.show("sparkle", B + UP * 3, { c = gold, n = 10 })
				for _, p in pairs({ m.body, m.top, m.w[1], m.w[2], m.w[3], m.w[4] }) do
					S.remove(p)
				end
			end)
		end } })
		-- l'ora del te': chi si avvicina si prende una zolletta (al massimo 2)
		S.seq({ { 2, function()
			if not (u.alive and u.root) then
				return
			end
			S.say(u.model, "L'ORA DEL TE'.", gold, 1.4)
			local cup = S.prop("drink", "tea", { Color3.new(1, 1, 1), gold }, 1)
			S.remove(cup, 3.4)
			local cubes, done, tick = 0, {}, 0
			local R = 13 * math.clamp(item.size or 1, 0.8, 1.5)
			S.loop(function(dt, t)
				if not (u.alive and u.root and cup.Parent) or t > 3 then
					return false
				end
				S.place(cup, CFrame.new(G.pos(u) + side * 1.2 + UP * (1 + math.sin(t * 3) * 0.2)))
				tick = tick + dt
				if tick < 0.25 or cubes >= 2 then
					return true
				end
				tick = 0
				local list = S.targets(u.team, G.pos(u), R)
				for i = 1, #list do
					local o = list[i].u
					if not done[o] and cubes < 2 then
						done[o] = true
						cubes = cubes + 1
						local at = S.ground(G.pos(o))
						S.warn(at, 3, 0.6, SUGAR)
						S.say(u.model, "NON SI INTERROMPE!", gold, 0.8)
						local cube = S.part({ size = Vector3.new(2.6, 2.6, 2.6), color = SUGAR, mat = "Sand", cf = CFrame.new(at + UP * 18), life = 1.8 })
						S.anim(0.6, function(a)
							if cube.Parent then
								cube.CFrame = CFrame.new(at + UP * (1.3 + 16.7 * (1 - a * a))) * CFrame.Angles(a * 3, a * 2, 0)
							end
						end, function()
							S.fx("poof", { pos = at, r = 2.5, c = SUGAR })
							S.show("label", at + UP * 4, { tx = "ZOLLETTA!", c = gold })
							if o.alive and near(o, at, 3) then
								S.hitOne(u, o, 7 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = bag })
							end
							S.fade(cube, 0.8)
						end)
					end
				end
				return true
			end, 4)
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			royal(ps, item)
		end,
	}
end
