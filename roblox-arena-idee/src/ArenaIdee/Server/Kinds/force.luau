-- FORCE: attira o respinge: calamita, aspirapolvere, vento, respinta, vortice, gravita'.
-- x.cone = true: agisce solo davanti a te (ventilatore, phon).
return function(G)
	local K = {}

	function K.use(u, item, aim, ps)
		local p = item.p
		local mode = p.mode or "magnet"
		local r = p.radius or 18
		local power = p.power or 60
		local time = p.time or 3
		local color = G.fxColor(item.fx, item.colors[1])
		local atAim = mode == "vortex" or mode == "gravity"
		local center = atAim and G.aimPoint(u, aim, 60) or nil
		G.fx("force", { model = u.model, pos = center, mode = mode, r = r, time = time, c = color })
		local t, tick = 0, 0
		G.step(function(dt)
			t = t + dt
			if t >= time or not u.alive then
				return false
			end
			local c = center or G.pos(u)
			local look = G.aimDir(u, (ps and ps.aim) or aim, c)
			look = Vector3.new(look.X, 0, look.Z)
			look = look.Magnitude > 0.01 and look.Unit or Vector3.new(0, 0, -1)
			tick = tick + dt
			local doDamage = tick >= 0.5
			if doDamage then
				tick = 0
			end
			local list = G.targets(u.team, c, mode == "wind" and r * 1.6 or r, { noBuild = true })
			for i = 1, #list do
				local o = list[i].u
				local op = G.pos(o)
				local away = G.flatDir(c, op)
				local inFront = away:Dot(look) > 0.4
				if not (p.cone or mode == "wind") or inFront then
					local move
					if mode == "magnet" or mode == "vacuum" then
						move = -away * power * 0.35 * (mode == "vacuum" and 1.3 or 1)
					elseif mode == "wind" then
						move = look * power * 0.5
					elseif mode == "repel" then
						move = away * power * 0.5
					elseif mode == "vortex" then
						local side = Vector3.new(-away.Z, 0, away.X)
						move = (side * 0.8 - away * 0.6) * power * 0.4 + Vector3.new(0, 4, 0)
					else -- gravity
						move = -away * power * 0.25
						if doDamage then
							G.status(o, "stun", 0.6, 1, u)
						end
					end
					G.pull(o, move * dt)
					if doDamage then
						G.damage(u, o, item.d * 0.5, { fx = item.fx, pos = op, noChain = true, noExplode = true })
					end
				end
			end
		end, "forza")
	end

	return K
end
