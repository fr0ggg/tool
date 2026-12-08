--[[
	ULTIMATES: le 21 abilita' speciali (vedi Archivio/Ultimate.luau, U.Types).
	G.Ultimates.run(unita', ultimate, mira, statoGiocatore)
	ultimate = { type, label, item (oggetto usato, se c'e'), entry, fx, colors, power }
]]

local Ultimates = {}
local G

function Ultimates.init(g)
	G = g
	G.Ultimates = Ultimates
end

local function power(ult)
	return ult.power or 1
end

-- l'oggetto da usare: quello dello schema, quello indicato dall'ultimate, o uno fatto dal modello
local function itemOf(ult, fallbackModel, kind)
	if ult.item then
		return ult.item
	end
	local e = ult.entry
	if e and e.item and G.Archivio.ById[e.item] then
		ult.item = G.Stats.make(G.Archivio.ById[e.item], {}, 0)
		return ult.item
	end
	local m = (e and e.m) or fallbackModel or "boulder:asteroid"
	local fake = {
		id = (e and e.id) or "ulti",
		name = ult.label,
		k = kind or "throw",
		m = m,
		c = e and e.c or "pietra,lava",
		fx = e and e.fx or "",
		d = 40,
		cd = 1,
	}
	fake.p = G.Tipi.params(fake)
	return G.Stats.make(fake, {}, 0)
end

local function areaHit(u, pos, r, dmg, fx, knock, up)
	local list = G.targets(u.team, pos, r)
	for i = 1, #list do
		local t = list[i].u
		local dir = G.flatDir(pos, G.pos(t))
		G.damage(u, t, dmg, { fx = fx, dir = dir, knock = knock or 40, pos = G.pos(t), noChain = #list > 6 })
		if up then
			G.knock(t, Vector3.new(dir.X * 15, up, dir.Z * 15))
		end
	end
end

-- fa cadere un modello dal cielo su "pos"
local function dropModel(u, item, pos, scale, r, dmg, fx, onLand)
	local model = G.Models.make(item, { scale = scale })
	local h = model:GetAttribute("Height") or 5
	local start = pos + Vector3.new(math.random(-8, 8), 100 + math.random() * 30, math.random(-8, 8))
	G.launch({
		owner = u,
		pos = start,
		vel = (pos - start).Unit * 150,
		gravity = 20,
		radius = math.max(1.5, h * 0.3),
		life = 3,
		visual = model,
		spin = 0.4,
		orient = CFrame.new(0, -h * 0.5, 0),
		keepVisual = true,
		onHit = function()
			return false
		end,
		onEnd = function(pr, at)
			local where = G.ground(at)
			areaHit(u, where, r, dmg, fx, 45)
			G.fx("quake", { pos = where, r = r })
			if onLand then
				onLand(where)
			end
			if model.Parent then
				if h < 25 then
					G.Models.shatter(model, where + Vector3.new(0, h * 0.3, 0), 40)
				else
					G.after(1.5, function()
						G.Models.shatter(model, where + Vector3.new(0, h * 0.3, 0), 30)
					end)
				end
			end
		end,
	})
end

local function randomAround(center, r)
	local a = math.random() * math.pi * 2
	local d = math.sqrt(math.random()) * r
	return G.ground(center + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d))
end

-- per tutta la durata, ogni "every" secondi
local function repeatFor(time, every, fn, name)
	local t, acc = 0, every
	G.step(function(dt)
		t = t + dt
		acc = acc + dt
		while acc >= every do
			acc = acc - every
			fn(t)
		end
		if t >= time then
			return false
		end
	end, name or "ultimate")
end

local T = {}

function T.rain(u, ult, aim)
	local item = itemOf(ult)
	local center = G.aimPoint(u, aim, 90)
	local dmg = math.max(25, (item.d or 30) * 0.9) * power(ult)
	G.fx("ultsky", { pos = center, r = 45, time = 4, c = ult.colors[1] })
	repeatFor(4, 0.14, function()
		dropModel(u, item, randomAround(center, 42), 1.2, 7, dmg, item.fx)
	end, "pioggia")
end

function T.meteor(u, ult, aim)
	local item = itemOf(ult, "boulder:asteroid")
	local center = G.aimPoint(u, aim, 90)
	G.fx("ultsky", { pos = center, r = 50, time = 4.5, c = Color3.fromRGB(255, 90, 30) })
	repeatFor(4.5, 0.2, function()
		dropModel(u, item, randomAround(center, 48), 1.4 + math.random(), 10, 55 * power(ult), ult.fx)
	end, "meteore")
end

function T.army(u, ult, aim, ps)
	local item = itemOf(ult, "biped:knight", "summon")
	local p = item.p or {}
	local center = G.ground(G.pos(u))
	local n = item.kind == "summon" and p.atk == "swarm" and 14 or 9
	for i = 1, n do
		local a = (i / n) * math.pi * 2
		local pos = center + Vector3.new(math.cos(a), 0, math.sin(a)) * 9
		G.spawnNpc({
			item = item,
			pos = pos,
			team = u.team,
			owner = u.player,
			hp = math.max(150, (p.hp or 120) * 1.5),
			speed = math.max(16, p.speed or 18),
			dmg = math.max(14, (item.d or 12) * 1.3) * power(ult),
			atk = (item.kind == "summon" and p.atk) or (item.kind == "shoot" and "shoot" or "bite"),
			proj = p.proj,
			life = 22,
			fx = item.fx,
			facing = u.root.CFrame.LookVector,
		})
	end
	G.fx("nova", { pos = center, r = 14, c = ult.colors[1] })
end

function T.clones(u, ult, aim, ps)
	local fake = { id = "clone", name = "Clone", k = "summon", m = "biped:human", c = "azzurro,bianco", d = 18 }
	fake.p = G.Tipi.params(fake)
	local item = G.Stats.make(fake, {}, 0)
	item.colors = ult.colors
	for i = 1, 4 do
		local a = (i / 4) * math.pi * 2
		G.spawnNpc({
			item = item,
			pos = G.pos(u) + Vector3.new(math.cos(a) * 6, 0, math.sin(a) * 6),
			team = u.team,
			owner = u.player,
			hp = 260,
			speed = 22,
			dmg = 22 * power(ult),
			atk = i % 2 == 0 and "shoot" or "charge",
			proj = "star",
			life = 20,
			fx = ult.fx,
		})
	end
	G.fx("nova", { pos = G.pos(u), r = 10, c = ult.colors[1] })
end

function T.titan(u, ult, aim, ps)
	local item = itemOf(ult, "golem:rock", "summon")
	local p = item.p or {}
	local pos = G.ground(G.pos(u) + u.root.CFrame.LookVector * 14)
	local h = item.height * item.size
	local scale = math.clamp(28 / math.max(1, h), 2.5, 9)
	G.fx("quake", { pos = pos, r = 30 })
	G.spawnNpc({
		item = item,
		pos = pos,
		team = u.team,
		owner = u.player,
		hp = 3000,
		speed = 14,
		dmg = 70 * power(ult),
		atk = (p.atk == "shoot" or p.atk == "fly") and p.atk or "tank",
		proj = p.proj or "rocket",
		life = 25,
		fx = item.fx,
		scale = scale,
		boss = true,
		facing = u.root.CFrame.LookVector,
	})
end

function T.fall(u, ult, aim)
	local item = itemOf(ult)
	local center = G.aimPoint(u, aim, 100)
	local h = item.height * item.size
	local scale = math.clamp(35 / math.max(1, h), 3, 14)
	G.fx("warn", { pos = center, r = 32, time = 1.2, c = Color3.fromRGB(255, 60, 60) })
	G.after(0.4, function()
		dropModel(u, item, center, scale, 32, 220 * power(ult), item.fx, function(where)
			G.fx("crater", { pos = where, r = 30 })
		end)
	end)
end

function T.giantweapon(u, ult, aim)
	local item = itemOf(ult, "greatsword")
	local root = u.root
	local look = G.flatDir(root.Position, (aim and aim.pos) or (root.Position + root.CFrame.LookVector))
	local base = G.ground(root.Position) + look * 4
	local len = 75
	local model = G.Models.make(item, { height = len })
	model.Parent = G.Folders.Effects
	local t = 0
	local axis = CFrame.lookAt(base, base + look)
	G.step(function(dt)
		t = t + dt
		-- sale in piedi, poi cala in avanti
		local a
		if t < 0.6 then
			a = 0
		else
			a = math.clamp((t - 0.6) / 0.35, 0, 1)
			a = a * a
		end
		G.Models.place(model, axis * CFrame.Angles(-math.rad(90) * a, 0, 0) * CFrame.new(0, -len * 0.05 * (1 - math.min(1, t / 0.6)), 0))
		if t >= 0.95 then
			local to = base + look * len
			for i = 1, #G.units do
				local o = G.units[i]
				if o.alive and o.team ~= u.team and G.segDist(G.pos(o), base, to) <= o.radius + 7 then
					G.damage(u, o, 180 * power(ult), { fx = item.fx, dir = look, knock = 80, pos = G.pos(o) })
				end
			end
			G.fx("line", { from = base, to = to, w = 8, c = item.colors[1], big = true })
			G.fx("quake", { pos = base + look * len * 0.5, r = 25 })
			G.after(1, function()
				if model.Parent then
					model:Destroy()
				end
			end)
			return false
		end
	end, "arma gigante")
end

function T.ring(u, ult, aim)
	local item = itemOf(ult)
	local center = G.ground(G.pos(u))
	local n = 10
	local r0 = 34
	local models = {}
	for i = 1, n do
		local m = G.Models.make(item, { height = math.clamp(item.height * item.size * 2.5, 6, 18) })
		m.Parent = G.Folders.Effects
		models[i] = m
	end
	local t, hit = 0, {}
	G.step(function(dt)
		t = t + dt
		local spin = t * 1.5
		local r = r0
		if t > 1 then
			r = r0 * math.max(0, 1 - (t - 1) / 1.1)
		end
		for i = 1, n do
			local a = spin + (i / n) * math.pi * 2
			local p = center + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
			G.Models.place(models[i], CFrame.lookAt(p, center + Vector3.new(0, p.Y - center.Y, 0)))
			if t > 1 then
				local list = G.targets(u.team, p, 6)
				for k = 1, #list do
					local o = list[k].u
					if not hit[o] then
						hit[o] = true
						G.damage(u, o, 120 * power(ult), { fx = item.fx, knock = 50, pos = G.pos(o) })
					end
				end
			end
		end
		if t >= 2.1 then
			G.fx("nova", { pos = center, r = 18, c = ult.colors[1] })
			areaHit(u, center, 14, 80 * power(ult), item.fx, 70)
			for i = 1, n do
				G.Models.shatter(models[i], center, 40)
			end
			return false
		end
	end, "anello")
end

function T.tornado(u, ult, aim)
	local item = itemOf(ult, "terrain:tornado")
	local pos = G.aimPoint(u, aim, 60)
	local funnel = G.Models.make(itemOf({ label = "tornado", colors = ult.colors, entry = { m = "terrain:tornado", c = "grigio_chiaro,bianco" } }), { height = 40 })
	funnel.Parent = G.Folders.Effects
	local orbit = {}
	if ult.item then
		for i = 1, 6 do
			local m = G.Models.make(ult.item, { height = math.clamp(ult.item.height * ult.item.size, 3, 8) })
			m.Parent = G.Folders.Effects
			orbit[i] = m
		end
	end
	local t, acc = 0, 0
	local target = pos
	G.step(function(dt)
		t = t + dt
		acc = acc + dt
		local e = G.nearestEnemy(u.team, pos, 60)
		if e then
			target = G.pos(e)
		end
		local d = target - pos
		if Vector3.new(d.X, 0, d.Z).Magnitude > 1 then
			pos = G.ground(pos + Vector3.new(d.X, 0, d.Z).Unit * 14 * dt)
		end
		G.Models.place(funnel, CFrame.new(pos) * CFrame.Angles(0, t * 6, 0))
		for i = 1, #orbit do
			local a = t * 4 + i
			local hh = 4 + (i * 5 + t * 8) % 30
			local rr = 4 + hh * 0.35
			G.Models.place(orbit[i], CFrame.new(pos + Vector3.new(math.cos(a) * rr, hh, math.sin(a) * rr)) * CFrame.Angles(t * 3, a, 0))
		end
		local list = G.targets(u.team, pos, 22, { noBuild = true })
		for i = 1, #list do
			local o = list[i].u
			local away = G.flatDir(pos, G.pos(o))
			local side = Vector3.new(-away.Z, 0, away.X)
			G.pull(o, (side * 0.8 - away * 0.7) * 30 * dt + Vector3.new(0, 6 * dt, 0))
		end
		if acc >= 0.4 then
			acc = 0
			areaHit(u, pos, 14, 18 * power(ult), ult.fx, 5)
		end
		if t >= 7 then
			funnel:Destroy()
			for i = 1, #orbit do
				G.Models.shatter(orbit[i], pos, 50)
			end
			return false
		end
	end, "tornado")
end

function T.wave(u, ult, aim)
	local root = u.root
	local dir = G.flatDir(root.Position, (aim and aim.pos) or (root.Position + root.CFrame.LookVector))
	local start = G.ground(root.Position - dir * 30)
	local wall = Instance.new("Part")
	wall.Name = "GiantWave"
	wall.Anchored = true
	wall.CanCollide = false
	wall.CanQuery = false
	wall.Material = Enum.Material.Glass
	wall.Transparency = 0.3
	wall.Color = ult.colors[1]
	wall.Size = Vector3.new(130, 22, 10)
	wall.Parent = G.Folders.Effects
	local foam = wall:Clone()
	foam.Material = Enum.Material.Neon
	foam.Color = ult.colors[2]
	foam.Size = Vector3.new(130, 3, 11)
	foam.Transparency = 0.2
	foam.Parent = G.Folders.Effects
	local t, hit = 0, {}
	G.step(function(dt)
		t = t + dt
		local p = start + dir * (t * 55)
		local h = 22 * math.min(1, t / 0.5)
		wall.Size = Vector3.new(130, h, 10)
		wall.CFrame = CFrame.lookAt(p + Vector3.new(0, h / 2, 0), p + Vector3.new(0, h / 2, 0) + dir)
		foam.CFrame = wall.CFrame * CFrame.new(0, h / 2, 0)
		for i = 1, #G.units do
			local o = G.units[i]
			if o.alive and o.team ~= u.team and not hit[o] then
				local rel = G.pos(o) - p
				if math.abs(rel:Dot(dir)) < 7 and math.abs(rel:Dot(Vector3.new(-dir.Z, 0, dir.X))) < 65 then
					hit[o] = true
					G.damage(u, o, 120 * power(ult), { fx = ult.fx, dir = dir, knock = 110, pos = G.pos(o) })
				end
			end
		end
		if t >= 3.2 then
			wall:Destroy()
			foam:Destroy()
			return false
		end
	end, "onda gigante")
end

function T.quake(u, ult, aim)
	local center = G.ground(G.pos(u))
	for i = 0, 2 do
		G.after(i * 0.8, function()
			local r = 30 + i * 15
			G.fx("quake", { pos = center, r = r, big = true })
			areaHit(u, center, r, 60 * power(ult), ult.fx, 20, 70)
		end, "terremoto")
	end
end

function T.blackhole(u, ult, aim)
	local pos = G.aimPoint(u, aim, 70) + Vector3.new(0, 8, 0)
	local core = G.zonePart(5, Color3.new(0, 0, 0), "ball", 0)
	core.Material = Enum.Material.Neon
	core.Color = Color3.new(0, 0, 0)
	local ring = G.zonePart(9, ult.colors[2] or Color3.fromRGB(150, 60, 255), "disc", 0.3)
	ring.Material = Enum.Material.Neon
	core.Parent = G.Folders.Effects
	ring.Parent = G.Folders.Effects
	core.CFrame = CFrame.new(pos)
	local t, acc = 0, 0
	G.step(function(dt)
		t = t + dt
		acc = acc + dt
		ring.CFrame = CFrame.new(pos) * CFrame.Angles(0.4, t * 2, math.rad(90))
		local list = G.targets(u.team, pos, 65, { noBuild = true })
		for i = 1, #list do
			local o = list[i].u
			local to = pos - G.pos(o)
			G.pull(o, to.Unit * math.clamp(70 - to.Magnitude, 15, 60) * dt)
		end
		if acc >= 0.5 then
			acc = 0
			areaHit(u, pos, 12, 25 * power(ult), { dark = true }, 0)
		end
		if t >= 6 then
			core:Destroy()
			ring:Destroy()
			G.explode(u, pos, 25, 150 * power(ult), { fx = ult.fx, knock = 100 })
			return false
		end
	end, "buco nero")
end

function T.nuke(u, ult, aim)
	local pos = G.aimPoint(u, aim, 90)
	G.fx("warn", { pos = pos, r = 55, time = 3, c = Color3.fromRGB(255, 40, 40) })
	G.notifyAll("ATTENZIONE: esplosione tra 3 secondi!", "ult")
	G.after(3, function()
		G.fx("nuke", { pos = pos, r = 60 })
		G.explode(u, pos, 58, 320 * power(ult), { fx = ult.fx, knock = 140 })
	end, "atomica")
end

function T.volcano(u, ult, aim)
	local item = itemOf(ult, "boulder:volcano")
	local pos = G.aimPoint(u, aim, 70)
	local model = G.Models.make(item, { height = 30 })
	model.Parent = G.Folders.Effects
	local t = 0
	G.step(function(dt)
		t = t + dt
		local a = math.clamp(t / 1, 0, 1)
		G.Models.place(model, CFrame.new(pos - Vector3.new(0, 30 * (1 - a), 0)))
		if t >= 7 then
			G.Models.shatter(model, pos + Vector3.new(0, 10, 0), 40)
			return false
		end
	end, "vulcano")
	G.fx("quake", { pos = pos, r = 30 })
	areaHit(u, pos, 16, 60 * power(ult), ult.fx, 40, 60)
	local lava = { id = "lava_ball", name = "Lava", k = "throw", m = "rock", c = "lava,pietra_scura", fx = "fire", d = 30 }
	lava.p = G.Tipi.params(lava)
	local lavaItem = G.Stats.make(lava, {}, 0)
	lavaItem.mat = "Neon"
	repeatFor(6, 0.25, function(tt)
		if tt < 1 then
			return
		end
		local to = randomAround(pos, 50)
		local from = pos + Vector3.new(0, 30, 0)
		local m = G.Models.make(lavaItem, { height = 3 })
		G.launch({
			owner = u,
			pos = from,
			vel = G.arcVel(from, to, 1.4, 70),
			gravity = 70,
			radius = 1.5,
			life = 3,
			visual = m,
			spin = 1,
			dmg = 0,
			onHit = function()
				return false
			end,
			onEnd = function(pr, at)
				areaHit(u, at, 7, 35 * power(ult), { fire = true }, 25)
				G.fx("boom", { pos = at, r = 7, c = Color3.fromRGB(255, 100, 20) })
			end,
		})
	end, "lava")
end

function T.storm(u, ult, aim)
	local center = G.aimPoint(u, aim, 60)
	G.fx("ultsky", { pos = center, r = 70, time = 5, c = Color3.fromRGB(60, 60, 90) })
	repeatFor(5, 0.22, function()
		local list = G.targets(u.team, center, 80)
		local pos
		if #list > 0 and math.random() < 0.75 then
			pos = G.ground(G.pos(list[math.random(1, #list)].u))
		else
			pos = randomAround(center, 60)
		end
		G.fx("bolt", { from = pos + Vector3.new(0, 90, 0), to = pos, big = true, c = Color3.fromRGB(255, 245, 140) })
		areaHit(u, pos, 6, 45 * power(ult), { shock = true }, 20)
	end, "tempesta")
end

function T.freeze(u, ult, aim)
	local center = G.pos(u)
	G.fx("nova", { pos = center, r = 90, c = Color3.fromRGB(170, 230, 255), big = true })
	local list = G.targets(u.team, center, 95)
	for i = 1, #list do
		local o = list[i].u
		G.status(o, "freeze", 5, 1, u)
		G.damage(u, o, 50 * power(ult), { fx = {}, pos = G.pos(o) })
	end
end

function T.laser(u, ult, aim)
	local pos = G.aimPoint(u, aim, 80)
	local beam = Instance.new("Part")
	beam.Name = "SkyLaser"
	beam.Anchored = true
	beam.CanCollide = false
	beam.CanQuery = false
	beam.Material = Enum.Material.Neon
	beam.Color = ult.colors[1]
	beam.Shape = Enum.PartType.Cylinder
	beam.Size = Vector3.new(300, 8, 8)
	beam.Parent = G.Folders.Effects
	local t, acc = 0, 0
	G.step(function(dt)
		t = t + dt
		acc = acc + dt
		local e = G.nearestEnemy(u.team, pos, 120)
		if e then
			local d = G.pos(e) - pos
			local flat = Vector3.new(d.X, 0, d.Z)
			if flat.Magnitude > 0.5 then
				pos = G.ground(pos + flat.Unit * math.min(flat.Magnitude, 30 * dt))
			end
		end
		beam.CFrame = CFrame.new(pos + Vector3.new(0, 150, 0)) * CFrame.Angles(0, 0, math.rad(90))
		beam.Size = Vector3.new(300, 7 + math.sin(t * 40), 7 + math.sin(t * 40))
		if acc >= 0.2 then
			acc = 0
			areaHit(u, pos, 8, 24 * power(ult), ult.fx, 5)
			G.fx("beamhit", { pos = pos, c = ult.colors[1] })
		end
		if t >= 6 then
			beam:Destroy()
			return false
		end
	end, "laser orbitale")
end

function T.zone(u, ult, aim)
	local center = G.ground(G.pos(u))
	local part = G.zonePart(32, ult.colors[1], "ball", 0.6)
	part.Transparency = 0.7
	G.zone({
		owner = u,
		pos = center,
		r = 32,
		time = 10,
		every = 0.5,
		visual = part,
		heal = 12,
		dmg = 14 * power(ult),
		fx = ult.fx,
	})
end

function T.timestop(u, ult, aim)
	local until_ = G.now() + 5
	for i = 1, #G.units do
		local o = G.units[i]
		if o.alive and o.team ~= u.team and not o.isBuild then
			o.frozenTime = until_
			G.fx("status", { model = o.model, name = "timestop", time = 5 })
		end
	end
	G.fx("timestop", { time = 5, model = u.model })
	for p, ps in pairs(G.players) do
		if ps.unit and ps.unit.alive and ps.unit.team ~= u.team then
			G.Remotes.Motion:FireClient(p, "freeze", 5)
		end
	end
end

function T.nova(u, ult, aim)
	local center = G.pos(u)
	G.fx("nova", { pos = center, r = 48, c = ult.colors[1], big = true })
	areaHit(u, center, 48, 170 * power(ult), ult.fx, 100)
end

function T.ascend(u, ult, aim)
	local time = 15
	G.buff(u, "power", 2.5, time)
	G.buff(u, "armor", 0.6, time)
	G.buff(u, "speed", 1.4, time)
	G.buff(u, "fly", 1, time)
	G.buff(u, "regen", 10, time)
	local char = u.model
	pcall(function()
		char:ScaleTo(2.2)
	end)
	char:SetAttribute("Form", "ascend")
	char:SetAttribute("FormColor", ult.colors[1])
	G.fx("nova", { pos = G.pos(u), r = 20, c = ult.colors[1] })
	G.after(time, function()
		if char.Parent then
			pcall(function()
				char:ScaleTo(1)
			end)
			char:SetAttribute("Form", "")
		end
	end, "ascensione")
end

function Ultimates.run(u, ult, aim, ps)
	local fn = T[ult.type] or T.nova
	G.fx("ult", { model = u.model, type = ult.type, c = ult.colors and ult.colors[1] })
	fn(u, ult, aim, ps)
end

Ultimates.Types = T
return Ultimates
