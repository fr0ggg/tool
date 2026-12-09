-- OSPEDALE (stella E, cosa dal cielo): l'ospedale da campo cade e cura come sempre. Appena atterra
-- l'insegna a cuore sul tetto pulsa "BIP... BIP...". Ogni 2 s dalla porta esce di corsa una barella sulle
-- sue quattro zampette, "PERMESSO!": la corsia verde a terra mostra la strada (passa anche dal nemico
-- vicino, e lo investe) fino all'amico piu' ferito. Li' il defibrillatore grida "LIBERA!": l'amico
-- guarisce e la scossa colpisce i nemici attorno a lui.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 230, 120)
	local RED = Color3.fromRGB(230, 40, 50)

	local function lane(a, b, c)
		local d = b - a
		if d.Magnitude < 1 then
			return
		end
		S.part({ size = Vector3.new(2.2, 0.1, d.Magnitude), cf = CFrame.lookAt((a + b) / 2 + UP * 0.1, b + UP * 0.1), color = c, neon = true, transp = 0.5, life = 0.75 })
	end

	local function trip(rec, home, n)
		local u = S.owner(rec)
		if not (u and u.alive and home.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		local bp = S.ground(home.pos)
		-- l'amico piu' ferito (anche chi l'ha costruito)
		local ally, worst = u, 2
		local list = G.allies(u.team, bp, 60)
		for i = 1, #list do
			local a = list[i].u
			if a ~= home and not a.isBuild then
				local hp, mx = G.getHp(a)
				if hp / math.max(1, mx) < worst then
					ally, worst = a, hp / math.max(1, mx)
				end
			end
		end
		local goal = S.ground(G.pos(ally))
		local door = S.ground(bp + G.flatDir(bp, goal) * ((home.radius or 6) + 1.5))
		local path = { door }
		local t = G.nearestEnemy(u.team, door, 20)
		if t then
			path[2] = S.ground(G.pos(t))
		end
		path[#path + 1] = goal
		for i = 1, #path - 1 do
			lane(path[i], path[i + 1], c)
		end
		local bed = S.part({ size = Vector3.new(1.6, 0.4, 3.2), cf = CFrame.new(door + UP * 0.2), color = Color3.new(1, 1, 1), life = 6 })
		local cross = S.part({ size = Vector3.new(0.6, 0.2, 1.6), color = RED, neon = true, life = 6 })
		local w = S.legs(bed, { n = 4, len = 1.2, color = Color3.fromRGB(170, 170, 180), width = 0.6, stride = 22 })
		S.say(bed, n == 1 and "PERMESSO!" or "FATE LARGO!", c, 0.8)
		local seen, prev = {}, S.cf(bed).Position
		S.loop(function()
			if not bed.Parent then
				return false
			end
			local p = S.cf(bed).Position
			cross.CFrame = S.cf(bed) * CFrame.new(0, 0.3, 0)
			if S.alive(rec) and u.alive then
				S.sweep(u, prev, p, 2, 5 * k, { knock = 50, up = 12, fx = item.fx, bag = rec }, seen)
			end
			prev = p
			return true
		end, 6)
		local step = 1
		local function go()
			step = step + 1
			if not path[step] then
				-- arrivata: LIBERA!
				S.say(bed, "LIBERA!", Color3.fromRGB(255, 240, 120), 0.8)
				S.warn(goal, 5, 0.5, c)
				G.after(0.5, function()
					w:stop()
					S.fade(bed, 0.3)
					S.fade(cross, 0.3)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("bolt", goal, { c = Color3.fromRGB(255, 240, 120) })
					if ally.alive then
						G.heal(ally, 8 * k, u)
					end
					S.hit(u, goal, 5, 4 * k, { knock = 30, stun = 0.4, fx = item.fx, bag = rec })
				end, "ospedale")
				return
			end
			w:go(path[step], 30, go)
		end
		G.after(0.6, go, "ospedale")
	end

	return {
		onLand = function(rec, unit)
			if not (unit and unit.model) then
				return
			end
			local h = S.height(unit.model)
			local heart = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = RED, neon = true })
			S.loop(function(dt, tt)
				if not (unit.alive and S.alive(rec)) then
					S.remove(heart)
					return false
				end
				local beat = (tt % 1) < 0.15 and 1.35 or 1
				heart.Size = Vector3.new(2.4, 2.4, 2.4) * beat
				heart.CFrame = CFrame.new(unit.pos + UP * (h + 2))
				return true
			end, 25)
			S.say(heart, "BIP... BIP...", RED, 1.2)
			for n = 1, 3 do
				G.after(0.2 + (n - 1) * 2, function()
					trip(rec, unit, n)
				end, "ospedale")
			end
		end,
	}
end
