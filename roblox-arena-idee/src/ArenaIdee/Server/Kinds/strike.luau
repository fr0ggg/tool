-- STRIKE: colpo dove miri, dall'alto o dal terreno: fulmine, cerchio, spuntoni, geyser, linea,
-- cono, caduta dell'oggetto, onda che avanza, pioggia su una zona, risucchio, crollo in avanti.
return function(G)
	local K = {}

	local function area(u, item, pos, r, mult, knockUp, extra)
		local list = G.targets(u.team, pos, r)
		for i = 1, #list do
			local t = list[i].u
			local dir = G.flatDir(pos, G.pos(t))
			G.damage(u, t, item.d * (mult or 1), { fx = item.fx, dir = dir, knock = extra or 25, pos = G.pos(t) })
			if knockUp then
				G.knock(t, Vector3.new(dir.X * 10, knockUp, dir.Z * 10))
			end
		end
		return #list
	end

	local SHAPES = {}

	function SHAPES.bolt(u, item, pos, r)
		G.fx("bolt", { from = pos + Vector3.new(0, 80, 0), to = pos, big = true, c = G.fxColor(item.fx, Color3.fromRGB(255, 245, 140)) })
		area(u, item, pos, r * 0.6, 1.1)
	end

	function SHAPES.circle(u, item, pos, r)
		G.fx("blast", { pos = pos, r = r, c = G.fxColor(item.fx, item.colors[1]) })
		area(u, item, pos, r, 1, nil, 35)
	end

	function SHAPES.spikes(u, item, pos, r)
		G.fx("spikes", { pos = pos, r = r, c = item.colors[1] })
		area(u, item, pos, r, 1, 55)
	end

	function SHAPES.geyser(u, item, pos, r)
		G.fx("geyser", { pos = pos, r = r * 0.6, c = G.fxColor(item.fx, item.colors[1]) })
		area(u, item, pos, r * 0.6, 0.8, 95)
	end

	function SHAPES.line(u, item, pos, r)
		local from = G.ground(G.pos(u))
		local dir = G.flatDir(from, pos)
		local len = math.max(20, (pos - from).Magnitude + r)
		local to = from + dir * len
		G.fx("line", { from = from, to = to, w = r * 0.5, c = G.fxColor(item.fx, item.colors[1]) })
		for i = 1, #G.units do
			local o = G.units[i]
			if o.alive and o.team ~= u.team then
				if G.segDist(G.pos(o), from, to) <= o.radius + r * 0.4 + 1 then
					G.damage(u, o, item.d, { fx = item.fx, dir = dir, knock = 35, pos = G.pos(o) })
				end
			end
		end
	end

	function SHAPES.cone(u, item, pos, r)
		local from = G.pos(u)
		local dir = G.flatDir(from, pos)
		local range = r * 2.5
		G.fx("cone", { from = from, dir = dir, range = range, c = G.fxColor(item.fx, item.colors[1]) })
		local list = G.targets(u.team, from, range)
		for i = 1, #list do
			local t = list[i].u
			local d = G.flatDir(from, G.pos(t))
			if d:Dot(dir) > 0.5 then
				G.damage(u, t, item.d, { fx = item.fx, dir = d, knock = 40, pos = G.pos(t) })
			end
		end
	end

	function SHAPES.fall(u, item, pos, r)
		local model = G.Models.make(item, { scale = 1.6 })
		local h = model:GetAttribute("Height") or 6
		local start = pos + Vector3.new(math.random(-6, 6), 90, math.random(-6, 6))
		G.launch({
			owner = u,
			pos = start,
			vel = (pos - start).Unit * 120,
			gravity = 30,
			radius = math.max(2, h * 0.3),
			life = 3,
			visual = model,
			spin = 0.3,
			orient = CFrame.new(0, -h * 0.5, 0),
			keepVisual = true,
			onHit = function()
				return false
			end,
			onEnd = function(pr, at)
				local where = G.ground(at)
				area(u, item, where, r, 1, nil, 55)
				G.fx("quake", { pos = where, r = r * 1.2 })
				if model.Parent then
					G.Models.shatter(model, where + Vector3.new(0, h * 0.3, 0), 35)
				end
			end,
		})
	end

	function SHAPES.wave(u, item, pos, r)
		local from = G.ground(G.pos(u))
		local dir = G.flatDir(from, pos)
		local width = r * 1.5
		local wall = Instance.new("Part")
		wall.Name = "Wave"
		wall.Anchored = true
		wall.CanCollide = false
		wall.CanQuery = false
		wall.Material = Enum.Material.Glass
		wall.Transparency = 0.35
		wall.Color = G.fxColor(item.fx, item.colors[1])
		wall.Size = Vector3.new(width, r * 0.7, 3)
		wall.Parent = G.Folders.Effects
		local t, hit = 0, {}
		G.step(function(dt)
			t = t + dt
			local p = from + dir * (t * 45)
			wall.CFrame = CFrame.lookAt(p + Vector3.new(0, r * 0.35, 0), p + Vector3.new(0, r * 0.35, 0) + dir)
			local list = G.targets(u.team, p, width * 0.5)
			for i = 1, #list do
				local o = list[i].u
				if not hit[o] then
					hit[o] = true
					G.damage(u, o, item.d, { fx = item.fx, dir = dir, knock = 70, pos = G.pos(o) })
				end
			end
			if t > 1.4 then
				wall:Destroy()
				return false
			end
		end, "onda")
	end

	function SHAPES.rain(u, item, pos, r)
		local color = G.fxColor(item.fx, item.colors[1])
		G.zone({
			owner = u,
			pos = pos,
			r = r,
			time = 3,
			every = 0.25,
			onTick = function(z)
				local a = math.random() * math.pi * 2
				local d = math.random() * r
				local at = pos + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
				G.fx("drop", { pos = at, c = color })
				local list = G.targets(u.team, at, 3)
				for i = 1, #list do
					G.damage(u, list[i].u, item.d * 0.3, { fx = item.fx, pos = at, noChain = true, noExplode = true })
				end
			end,
		})
		G.fx("cloud", { pos = pos + Vector3.new(0, 25, 0), r = r, time = 3, c = color })
	end

	function SHAPES.pull(u, item, pos, r)
		G.fx("vortex", { pos = pos, r = r, time = 1.2, c = G.fxColor(item.fx, item.colors[1]) })
		local t = 0
		G.step(function(dt)
			t = t + dt
			local list = G.targets(u.team, pos, r * 1.4, { noBuild = true })
			for i = 1, #list do
				G.pull(list[i].u, (pos - G.pos(list[i].u)).Unit * 22 * dt)
			end
			if t >= 1.2 then
				area(u, item, pos, r * 0.7, 1.2, 40)
				return false
			end
		end, "risucchio")
	end

	function SHAPES.topple(u, item, pos, r)
		local base = G.ground(G.pos(u) + u.root.CFrame.LookVector * 4)
		local dir = G.flatDir(base, pos)
		local model = G.Models.make(item, { scale = 1.5 })
		local h = model:GetAttribute("Height") or 10
		model.Parent = G.Folders.Objects
		local axis = CFrame.lookAt(base, base + dir)
		local t = 0
		G.step(function(dt)
			t = t + dt
			local a = math.clamp((t - 0.3) / 0.6, 0, 1)
			a = a * a
			G.Models.place(model, axis * CFrame.Angles(-math.rad(90) * a, 0, 0))
			if t >= 0.9 then
				local to = base + dir * h
				for i = 1, #G.units do
					local o = G.units[i]
					if o.alive and o.team ~= u.team and G.segDist(G.pos(o), base, to) <= o.radius + r * 0.4 + 1 then
						G.damage(u, o, item.d, { fx = item.fx, dir = dir, knock = 50, pos = G.pos(o) })
					end
				end
				G.fx("quake", { pos = base + dir * h * 0.6, r = r })
				G.after(0.6, function()
					if model.Parent then
						G.Models.shatter(model, base + dir * h * 0.5, 25)
					end
				end)
				return false
			end
		end, "crollo")
	end

	function K.use(u, item, aim, ps)
		local p = item.p
		local shape = p.shape or "bolt"
		local r = p.radius or 10
		local delay = p.delay or 0.5
		local count = math.min(8, math.max(1, (p.count or 1) * item.count))
		local center = G.aimPoint(u, aim, 120)
		for i = 1, count do
			local pos = center
			if count > 1 then
				local a = (i / count) * math.pi * 2
				pos = G.ground(center + Vector3.new(math.cos(a), 0, math.sin(a)) * (r * 0.9))
			end
			local d = delay + (i - 1) * 0.15
			if shape ~= "line" and shape ~= "cone" and shape ~= "wave" and shape ~= "topple" then
				G.fx("warn", { pos = pos, r = r, time = d, c = G.fxColor(item.fx, item.colors[1]) })
			end
			G.after(d, function()
				if p.follow then
					local t = G.nearestEnemy(u.team, pos, r * 3)
					if t then
						pos = G.ground(G.pos(t))
					end
				end
				local fn = SHAPES[shape] or SHAPES.circle
				fn(u, item, pos, r)
			end, "strike " .. shape)
		end
	end

	return K
end
