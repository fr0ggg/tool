-- SHOOT: spara proiettili dalla bocca dell'arma.
return function(G)
	local K = {}

	local SPECIAL = {
		flame = { life = 0.5, spread = 14, pierce = true, fx = "fire" },
		rocket = { explode = 9, fx = "explode" },
		bubble = { speedMul = 0.35, life = 5, float = true },
		water = { knock = 25 },
		bolt = { fx = "shock" },
		goo = { fx = "sticky", arc = true },
		coin = { fx = "gold" },
		ice = { fx = "ice" },
		note = { fx = "sound" },
		card = { spin = 3 },
		star = { spin = 2 },
	}

	local function fire(u, item, aim, ps, shot)
		local p = item.p
		local proj = p.proj or "bullet"
		local sp = SPECIAL[proj] or {}
		local from = G.muzzle(u)
		local target = aim and aim.pos or (from + u.root.CFrame.LookVector * 60)
		local count = math.max(1, (p.count or 1) + item.count - 1)
		local speed = (p.speed or 140) * (sp.speedMul or 1)
		local fx = {}
		for k, v in pairs(item.fx) do
			fx[k] = v
		end
		if sp.fx then
			fx[sp.fx] = true
		end
		local useArc = p.arc or sp.arc
		local gravity = useArc and 70 or (sp.float and -4 or 0)
		local size = math.clamp(math.sqrt(item.size), 0.6, 3)
		for i = 1, count do
			local dir = G.spread((target - from).Unit, (p.spread or 4) + (sp.spread or 0) + (count > 1 and 6 or 0))
			local vel = dir * speed
			if useArc then
				local dist = (target - from).Magnitude
				local t = math.clamp(dist / speed, 0.35, 1.6)
				vel = G.arcVel(from, target + (dir - (target - from).Unit) * dist, t, gravity)
			end
			local visual, orient = G.projVisual(proj, item.colors[1], size)
			G.launch({
				owner = u,
				pos = from,
				vel = vel,
				gravity = gravity,
				radius = 0.6 * size,
				life = sp.life or (p.range and p.range / speed) or 2.5,
				visual = visual,
				orient = orient,
				spin = sp.spin,
				dmg = item.d,
				fx = fx,
				knock = (sp.knock or 0) + (fx.knock and 30 or 4),
				pierce = p.pierce or sp.pierce,
				homing = p.homing,
				pull = p.pull,
				back = p.back,
				blast = sp.explode and (sp.explode * math.sqrt(item.size)) or nil,
				onLand = sp.explode and function(pr, pos)
					G.explode(u, pos, pr.blast, item.d, { fx = fx, noExplode = true })
				end or nil,
			})
		end
		G.fx("muzzle", { pos = from, c = G.fxColor(fx, item.colors[1]) })
	end

	function K.use(u, item, aim, ps)
		local p = item.p
		-- munizioni: dopo "ammo" colpi una ricarica lunga
		if p.ammo and p.ammo > 0 then
			item.shots = (item.shots or 0) + 1
			if item.shots >= p.ammo then
				item.shots = 0
				item.ready = G.now() + math.max(2, item.cd * 6)
				G.notify(u.player, "Ricarica...", "info")
			end
		end
		local burst = math.max(1, math.floor(p.burst or 1))
		for b = 1, burst do
			G.after((b - 1) * 0.09, function()
				if u.alive then
					fire(u, item, (ps and ps.aim) or aim, ps, b)
				end
			end, "shoot")
		end
	end

	return K
end
