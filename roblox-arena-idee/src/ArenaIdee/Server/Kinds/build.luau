-- BUILD: una struttura sul campo con la sua vita: muro, torretta, gabbia, torre, rampa, fortino,
-- tenda che cura, cassa che manda onde. Con x.aura = true applica i suoi fx attorno.
return function(G)
	local K = {}
	local builds = {} -- Player -> lista

	local function track(player, u)
		local list = builds[player] or {}
		builds[player] = list
		for i = #list, 1, -1 do
			if not list[i].alive then
				table.remove(list, i)
			end
		end
		while #list >= G.Config.MaxBuilds do
			local old = table.remove(list, 1)
			if old.alive then
				G.kill(old, nil)
			end
		end
		list[#list + 1] = u
	end

	function K.use(u, item, aim, ps)
		local p = item.p
		local mode = p.mode or "wall"
		local pos = G.pos(u)
		local spot
		if mode == "tower" or mode == "fort" or mode == "healer" then
			spot = G.ground(pos + u.root.CFrame.LookVector * 3)
		else
			spot = G.aimPoint(u, aim, 40)
		end
		local face = G.flatDir(pos, spot)
		if (spot - pos).Magnitude < 2 then
			face = u.root.CFrame.LookVector
		end
		local model = G.Models.make(item)
		local h = model:GetAttribute("Height") or 6
		model.Parent = G.Folders.Objects
		local cf = CFrame.lookAt(spot, spot + Vector3.new(face.X, 0, face.Z))
		G.Models.place(model, cf)
		if mode ~= "healer" and mode ~= "speaker" and mode ~= "turret" then
			G.Models.solid(model, true)
		end
		local b = G.addUnit({
			model = model,
			root = model.PrimaryPart,
			team = u.team,
			owner = u.player or u.owner,
			isBuild = true,
			hp = p.hp or 300,
			maxHp = p.hp or 300,
			radius = math.clamp(h * 0.4, 1.5, 12),
			height = h,
			taunt = mode == "wall" or mode == "fort",
		})
		G.healthBar(b)
		track(u.player or u.owner, b)
		b.onDeath = function(self, killer)
			G.removeUnit(self)
			if model.Parent then
				G.Models.shatter(model, spot + Vector3.new(0, h * 0.4, 0), 30)
			end
			if p.drop then
				G.fx("coins", { pos = spot })
				G.charge(u.player or u.owner, 0)
			end
		end
		G.fx("build", { pos = spot, r = b.radius + 2, c = item.colors[1] })

		local fx = item.fx
		local r = 14 * math.sqrt(item.size)
		local proj = p.proj or "bullet"
		local endTime = G.now() + (p.life or 25)
		local cd = 0

		if mode == "cage" then
			local list = G.targets(u.team, spot, 6 + b.radius)
			for i = 1, #list do
				G.status(list[i].u, "glue", 4, 1, u)
				G.damage(u, list[i].u, item.d, { fx = fx, pos = G.pos(list[i].u) })
			end
		elseif mode == "tower" and u.root.Parent then
			-- sali in cima
			local top = spot + Vector3.new(0, h + 3, 0)
			u.root.CFrame = CFrame.lookAt(top, top + face)
		end

		G.step(function(dt)
			if not b.alive then
				return false
			end
			local now = G.now()
			if now >= endTime then
				G.kill(b, nil)
				return false
			end
			if now < cd then
				return
			end
			if mode == "turret" or mode == "tower" then
				local from = spot + Vector3.new(0, h * 0.85, 0)
				local t = G.nearestEnemy(u.team, from, 70)
				if t then
					cd = now + 0.8
					local visual, orient = G.projVisual(proj, item.colors[1], math.clamp(h / 6, 0.8, 2))
					G.launch({
						owner = b,
						pos = from,
						vel = (G.pos(t) - from).Unit * 130,
						radius = 0.8,
						life = 1.5,
						visual = visual,
						orient = orient,
						dmg = item.d,
						fx = fx,
					})
					G.fx("muzzle", { pos = from, c = item.colors[1] })
				end
			elseif mode == "healer" then
				cd = now + 1
				local list = G.allies(u.team, spot, r)
				for i = 1, #list do
					if not list[i].u.isBuild then
						G.heal(list[i].u, math.max(6, item.d), b)
					end
				end
				G.fx("pulse", { pos = spot, r = r, c = Color3.fromRGB(90, 255, 120) })
			elseif mode == "speaker" then
				cd = now + 1.2
				G.fx("pulse", { pos = spot, r = r, c = G.fxColor(fx, item.colors[1]) })
				local list = G.targets(u.team, spot, r)
				for i = 1, #list do
					G.damage(b, list[i].u, item.d * 0.5, { fx = fx, knock = 25, pos = G.pos(list[i].u), noChain = true })
				end
			elseif mode == "fort" then
				cd = now + 0.5
				local list = G.allies(u.team, spot, b.radius + 6)
				for i = 1, #list do
					if not list[i].u.isBuild then
						G.buff(list[i].u, "armor", 0.4, 0.7)
					end
				end
			else
				cd = now + 1
			end
			if p.aura then
				local list = G.targets(u.team, spot, r * 0.8)
				for i = 1, #list do
					G.damage(b, list[i].u, math.max(2, item.d * 0.25), { fx = fx, pos = G.pos(list[i].u), noChain = true, noExplode = true })
				end
			end
		end, "struttura")
	end

	return K
end
