--[[
	NPC: alleati evocati e nemici delle ondate. Si muovono "a mano" (Root ancorata):
	niente fisica, cosi' non si incastrano e funzionano con qualsiasi modello.

	G.spawnNpc(spec) -> unita'
	  item      oggetto (per il modello e i colori)     model   oppure un modello gia' fatto
	  pos       dove compare                              team    squadra
	  owner     Player che l'ha evocato (alleati)        hp, speed, dmg
	  atk       bite/shoot/explode/fly/tank/heal/charge/swarm/leap/grab/decoy
	  life      secondi di vita (nil = per sempre)        fx      effetti dei suoi colpi
	  proj      cosa spara (shoot, fly)                   scale   grandezza del modello
	  boss      true = boss (barra grande)               drop    lascia monete quando muore
	Il modello riceve l'attributo "Moving" (velocita') per l'animazione delle zampe nei client.
]]

local Npc = {}
local G

local THINK = 0.25 -- secondi tra un "pensiero" e l'altro
local GRAV = 110
local npcs = {}

local healthBar, onHp

function Npc.init(g)
	G = g
	G.spawnNpc = Npc.spawn
	G.dismissNpc = function(u)
		Npc.dismiss(u)
	end
	G.npcsOf = function(p)
		return Npc.ownedBy(p)
	end
	G.npcs = npcs
	G.healthBar = function(u)
		u.onHp = onHp
		healthBar(u)
	end
	G.step(Npc.update, "npc")
end

function healthBar(u)
	local root = u.root
	local bb = Instance.new("BillboardGui")
	bb.Name = "Bar"
	bb.Size = UDim2.new(u.boss and 8 or 3.5, 0, u.boss and 0.6 or 0.35, 0)
	bb.StudsOffset = Vector3.new(0, u.height + 1.2, 0)
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.MaxDistance = u.boss and 400 or 120
	local back = Instance.new("Frame")
	back.Size = UDim2.new(1, 0, 1, 0)
	back.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
	back.BorderSizePixel = 0
	back.Parent = bb
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = u.team == "enemies" and Color3.fromRGB(230, 60, 60) or Color3.fromRGB(80, 220, 110)
	fill.Parent = back
	bb.Parent = root
	u.barFill = fill
end

function onHp(u)
	if u.barFill then
		u.barFill.Size = UDim2.new(math.clamp(u.hp / math.max(1, u.maxHp), 0, 1), 0, 1, 0)
	end
end

function Npc.spawn(spec)
	local model = spec.model
	local height
	if not model then
		model = G.Models.make(spec.item, { scale = spec.scale })
	end
	height = model:GetAttribute("Height") or 5
	local ground = G.ground(spec.pos)
	local u = {
		model = model,
		root = model.PrimaryPart,
		team = spec.team,
		owner = spec.owner,
		isNpc = true,
		hp = spec.hp or 100,
		maxHp = spec.hp or 100,
		speed = spec.speed or 16,
		dmg = spec.dmg or 10,
		atk = spec.atk or "bite",
		fx = spec.fx or {},
		proj = spec.proj or "ball",
		item = spec.item,
		height = height,
		radius = math.clamp(height * 0.35, 1.2, 14),
		boss = spec.boss,
		drop = spec.drop,
		cool = 0,
		thinkIn = math.random() * THINK,
		facing = spec.facing or Vector3.new(0, 0, -1),
		pos = ground,
		lifeEnd = spec.life and (G.now() + spec.life) or nil,
		onHp = onHp,
		color = spec.item and spec.item.colors and spec.item.colors[1] or Color3.fromRGB(200, 200, 200),
	}
	u.fly = u.atk == "fly"
	u.hover = u.fly and 8 or 0
	if u.atk == "tank" then
		u.speed = u.speed * 0.7
	end
	if u.atk == "cast" or spec.still then
		u.speed = 0
		u.castCd = spec.castCd
		u.castRange = spec.castRange
	end
	if spec.build then
		u.isBuild = true
	end
	if u.atk == "decoy" then
		u.taunt = true
		u.speed = 0
	end
	u.animStyle = Npc.styleFor(u, spec)
	u.born = G.now()
	u.seed = math.random() * 6
	model:SetAttribute("AnimStyle", u.animStyle)
	model:SetAttribute("Team", u.team)
	model:SetAttribute("Moving", 0)
	model.Parent = G.Folders.Npcs
	Npc.place(u)
	G.addUnit(u)
	healthBar(u)
	if spec.barColor and u.barFill then
		u.barFill.BackgroundColor3 = spec.barColor
	end
	u.onDeath = Npc.onDeath
	npcs[#npcs + 1] = u
	if not spec.quiet then
		G.fx("spawn", { pos = ground, r = u.radius + 1, c = u.color })
	end
	return u
end

---------------------------------------------------------------------
-- ANIMAZIONE PROCEDURALE: qualsiasi modello (anche statico, della Toolbox) si muove secondo
-- il suo stile, scelto dalla ricetta del modello:
--   walk (passo con oscillazione), hop (saltelli), fly (volo con ondeggio e virate),
--   slither (serpeggia), swim (nuota a mezz'aria), roll (veicoli: vibrazione e beccheggio),
--   float (fluttua e gira piano), machine (fermo, sobbalza quando spara)
-- In piu' per tutti: entrata "a molla" (sale da terra con rimbalzo), sussulto quando e' colpito.
---------------------------------------------------------------------
local STYLE_BY_RECIPE = {
	quad = "walk", biped = "walk", dino = "walk", golem = "walk", mech = "walk", monster = "walk",
	reptile = "walk", sea = "walk", snake = "slither", blob = "hop", bird = "fly", dragon = "fly",
	fish = "swim", bug = "walk", car = "roll", truck = "roll", train = "roll", tank = "roll",
	bike = "roll", boat = "roll", aircraft = "fly", planet = "float",
}
local STYLE_BY_VARIANT = {
	frog = "hop", toad = "hop", rabbit = "hop", kangaroo = "hop", slime = "hop", jelly = "hop",
	butterfly = "fly", bee = "fly", fly = "fly", mosquito = "fly", dragonfly = "fly", firefly = "fly",
	moth = "fly", ghost = "float", spirit = "float", wisp = "float", ufo = "float", blimp = "float",
	penguin = "walk", chicken = "walk", duck = "walk", ostrich = "walk", turtle = "walk",
}
Npc.STYLE_BY_RECIPE = STYLE_BY_RECIPE

function Npc.styleFor(u, spec)
	if spec and spec.animStyle then
		return spec.animStyle
	end
	local it = u.item
	local recipe = it and it.model
	local variant = it and it.variant
	local st = (variant and STYLE_BY_VARIANT[variant]) or (recipe and STYLE_BY_RECIPE[recipe])
	if u.speed <= 0 then
		if st == "float" or st == "fly" then
			return "float"
		end
		return "machine"
	end
	return st or "walk"
end

local function easeOutBack(k)
	local c = 1.9
	return 1 + (c + 1) * (k - 1) ^ 3 + c * (k - 1) ^ 2
end

function Npc.offset(u, now)
	local h = math.max(1, u.height or 4)
	local mv = u.lastSpeed or 0
	local moving = math.clamp(mv / 14, 0, 1)
	local dt = math.clamp(now - (u.animT or now), 0, 0.1)
	u.animT = now
	u.phase = (u.phase or math.random() * 6) + dt * (2 + mv * 0.9 / math.sqrt(h))
	local ph = u.phase
	local y, pitch, roll, yaw, x = 0, 0, 0, 0, 0
	local st = u.animStyle
	if st == "walk" then
		y = math.abs(math.sin(ph)) * 0.1 * h ^ 0.6 * moving + math.sin(now * 2.2) * 0.02 * h * (1 - moving)
		roll = math.sin(ph) * math.rad(6) * moving
		pitch = -math.rad(4) * moving
	elseif st == "hop" then
		local s = math.abs(math.sin(ph * 0.75))
		y = s * 0.45 * h * moving + math.sin(now * 3) * 0.03 * h * (1 - moving)
		pitch = -math.rad(12) * math.cos(ph * 0.75) * moving
	elseif st == "fly" or st == "swim" then
		local amp = st == "fly" and 0.5 or 0.25
		y = math.sin(now * 2.6 + (u.seed or 0)) * amp * math.sqrt(h)
		pitch = -math.rad(10) * moving + math.sin(now * 2.6) * math.rad(3)
		local f = u.facing
		local lf = u.lastFacing or f
		local turn = lf:Cross(f).Y
		u.bank = (u.bank or 0) + (math.clamp(turn * 25, -1, 1) * math.rad(25) - (u.bank or 0)) * math.clamp(dt * 6, 0, 1)
		roll = u.bank + (st == "swim" and math.sin(ph * 2) * math.rad(8) or 0)
		u.lastFacing = f
	elseif st == "slither" then
		yaw = math.sin(ph * 1.5) * math.rad(18) * (0.3 + moving)
	elseif st == "roll" then
		y = math.sin(now * 28) * 0.04 * math.sqrt(h) * moving
		pitch = (u.dash and math.rad(6) or 0) + math.sin(now * 13) * math.rad(1) * moving
		if u.item and u.item.model == "boat" then
			roll = math.sin(now * 1.6) * math.rad(6)
		end
	elseif st == "float" then
		y = math.sin(now * 1.5 + (u.seed or 0)) * 0.5 * math.sqrt(h)
		yaw = now * 0.6
	elseif st == "machine" then
		y = math.sin(now * 1.7) * 0.015 * h
	end
	-- sobbalzo quando spara (macchine, cannoni, distributori...)
	if u.joltUntil and now < u.joltUntil then
		local k = (u.joltUntil - now) / 0.3
		y = y - 0.08 * h * k
		x = math.sin(now * 70) * 0.06 * h * k
		pitch = pitch + math.rad(6) * k
	end
	-- sussulto quando e' colpito
	if u.hitAt and now - u.hitAt < 0.18 then
		local k = 1 - (now - u.hitAt) / 0.18
		pitch = pitch + math.rad(12) * k
	end
	-- entrata a molla
	if u.born and now - u.born < 0.45 then
		local k = (now - u.born) / 0.45
		y = y - (1 - easeOutBack(k)) * h * 0.55
		roll = roll + math.sin(k * 14) * math.rad(10) * (1 - k)
	end
	return CFrame.new(x, y, 0) * CFrame.Angles(pitch, yaw, roll)
end

function Npc.place(u)
	local look = Vector3.new(u.facing.X, 0, u.facing.Z)
	if look.Magnitude < 0.01 then
		look = Vector3.new(0, 0, -1)
	end
	local p = u.pos + Vector3.new(0, u.hover or 0, 0)
	local cf = CFrame.lookAt(p, p + look.Unit)
	if u.animStyle then
		cf = cf * Npc.offset(u, G.now())
	end
	G.Models.place(u.model, cf)
end

function Npc.onDeath(u, killer)
	G.removeUnit(u)
	local pos = u.pos
	G.fx("poof", { pos = pos + Vector3.new(0, u.height * 0.5, 0), r = u.radius + 1, c = u.color })
	if u.drop or (u.team == "enemies" and math.random() < 0.15) then
		G.fx("coins", { pos = pos })
		local p = G.ownerOf(killer)
		if p then
			G.charge(p, u.boss and 40 or 6)
		end
	end
	if u.model and u.model.Parent then
		if u.height < 18 then
			G.Models.shatter(u.model, pos + Vector3.new(0, u.height * 0.4, 0), 25)
		else
			u.model:Destroy()
		end
	end
	if u.onGone then
		pcall(u.onGone, u)
	end
end

-- toglie un npc senza "morte" (fine della vita)
function Npc.dismiss(u)
	if not u.alive then
		return
	end
	G.removeUnit(u)
	G.fx("poof", { pos = u.pos + Vector3.new(0, u.height * 0.5, 0), r = u.radius, c = u.color })
	if u.model then
		u.model:Destroy()
	end
	if u.onGone then
		pcall(u.onGone, u)
	end
end

---------------------------------------------------------------------
-- scelta del bersaglio
---------------------------------------------------------------------
local function pickTarget(u)
	local best, bestScore = nil, math.huge
	local myPos = u.pos
	local aggro = u.aggro or (u.team == "enemies" and 400 or 120)
	for i = 1, #G.units do
		local o = G.units[i]
		if o.alive and o.team ~= u.team and not o.untargetable and not o.invisible then
			local d = (G.pos(o) - myPos).Magnitude
			if d < aggro then
				local score = d
				if o.taunt then
					score = score * 0.35
				end
				if o.isBuild and not o.taunt then
					score = score * 1.6
				end
				if score < bestScore then
					best, bestScore = o, score
				end
			end
		end
	end
	return best
end

local function ownerUnit(u)
	local p = u.owner
	if p and G.players[p] then
		return G.players[p].unit
	end
	return nil
end

---------------------------------------------------------------------
-- attacchi
---------------------------------------------------------------------
local function shootAt(u, target, speed)
	local from = u.pos + Vector3.new(0, (u.hover or 0) + u.height * 0.6, 0)
	local to = G.pos(target)
	local dir = (to - from)
	if dir.Magnitude < 0.1 then
		return
	end
	local visual, orient = G.projVisual(u.proj, u.color, math.clamp(u.height / 5, 0.6, 2.5))
	G.launch({
		owner = u,
		pos = from,
		vel = dir.Unit * (speed or 90),
		radius = 0.8,
		life = 3,
		visual = visual,
		orient = orient,
		dmg = u.dmg,
		fx = u.fx,
	})
end

local ATTACK = {}

function ATTACK.bite(u, t, d)
	if d <= u.radius + t.radius + 2.5 then
		G.damage(u, t, u.dmg, { fx = u.fx, knock = 12, pos = G.pos(t) })
		G.fx("bite", { model = u.model, pos = G.pos(t) })
		return u.atk == "swarm" and 0.7 or 1.1
	end
end
ATTACK.swarm = ATTACK.bite

function ATTACK.shoot(u, t, d)
	if d < 60 then
		shootAt(u, t)
		return 1.4
	end
end

function ATTACK.fly(u, t, d)
	if d < 55 then
		shootAt(u, t, 80)
		return 1.6
	end
end

function ATTACK.explode(u, t, d)
	if d <= u.radius + t.radius + 2 then
		G.explode(u, u.pos + Vector3.new(0, 1, 0), 9 + u.radius, u.dmg * 2.5, { fx = u.fx, knock = 60 })
		G.kill(u, nil)
		return 99
	end
end

function ATTACK.tank(u, t, d)
	if d <= u.radius + t.radius + 4 then
		G.fx("quake", { pos = u.pos, r = 8 + u.radius })
		local list = G.targets(u.team, u.pos, 8 + u.radius)
		for i = 1, #list do
			G.damage(u, list[i].u, u.dmg, { fx = u.fx, knock = 40, pos = G.pos(list[i].u) })
		end
		return 1.8
	end
end

function ATTACK.charge(u, t, d)
	if d < 35 and d > 4 then
		u.dash = { dir = G.flatDir(u.pos, G.pos(t)), t = 0.55, hit = {} }
		G.fx("dash", { model = u.model })
		return 3.5
	elseif d <= u.radius + t.radius + 2 then
		return ATTACK.bite(u, t, d)
	end
end

function ATTACK.leap(u, t, d)
	if d < 30 and not u.airborne then
		local to = G.pos(t)
		local flat = Vector3.new(to.X - u.pos.X, 0, to.Z - u.pos.Z)
		local time = 0.7
		u.vel = flat / time + Vector3.new(0, GRAV * time * 0.5, 0)
		u.airborne = true
		u.leaping = true
		return 2.6
	end
end

function ATTACK.grab(u, t, d)
	if d <= u.radius + t.radius + 2.5 then
		G.status(t, "grab", 2, 1, u)
		G.damage(u, t, u.dmg, { fx = u.fx, pos = G.pos(t) })
		G.fx("grab", { model = u.model, target = t.model })
		return 2.5
	end
end

-- oggetto fermo che usa il suo comportamento (distributore, cannone, vulcano...) sul bersaglio
function ATTACK.cast(u, t, d)
	if d < (u.castRange or 45) then
		local k = G.Kinds[u.item.kind]
		if k then
			local ok, err = pcall(k.use, u, u.item, { pos = G.pos(t) + Vector3.new(0, 2, 0) }, nil)
			if not ok then
				G.report("oggetto " .. tostring(u.item.id), err)
			end
			G.fx("cast", { model = u.model, c = u.color, kind = u.item.kind })
			u.joltUntil = G.now() + 0.3
			if u.onCast then
				pcall(u.onCast, u, t)
			end
		end
		return u.castCd or 2
	end
end

function ATTACK.heal(u, t, d)
	return nil
end

function ATTACK.decoy(u, t, d)
	return nil
end

local function healAllies(u)
	local list = G.allies(u.team, u.pos, 18)
	local healed = false
	for i = 1, #list do
		local o = list[i].u
		local hp, max = G.getHp(o)
		if hp < max and o ~= u then
			G.heal(o, u.dmg * 1.5 + 8, u)
			healed = true
		end
	end
	if healed then
		G.fx("pulse", { pos = u.pos, r = 18, c = Color3.fromRGB(90, 255, 120) })
	end
end

---------------------------------------------------------------------
-- movimento e pensiero
---------------------------------------------------------------------
function Npc.think(u)
	local now = G.now()
	if u.lifeEnd and now >= u.lifeEnd then
		Npc.dismiss(u)
		return
	end
	if G.disabled(u) then
		u.goal = nil
		return
	end
	if G.has(u, "confuse") then
		u.goal = u.pos + Vector3.new(math.random(-12, 12), 0, math.random(-12, 12))
		return
	end
	if u.skyDrop then
		return
	end
	local t = pickTarget(u)
	u.target = t
	if u.atk == "heal" then
		if now >= u.cool then
			healAllies(u)
			u.cool = now + 2
		end
		local o = ownerUnit(u)
		u.goal = o and G.pos(o) + Vector3.new(4, 0, 4) or nil
		-- anche chi cura puo' avere una mossa della firma (angelo, fata...)
		local sp = u.special
		if sp and t and now >= (sp.next or 0) then
			local d = (G.pos(t) - u.pos).Magnitude - (t.radius or 1)
			if d <= (sp.range or 40) then
				sp.next = now + (sp.every or 3)
				local ok, res = pcall(sp.fn, u, t, d, G)
				if not ok then
					G.report("firma " .. tostring(u.item and u.item.id), res)
				end
			end
		end
		return
	end
	if not t then
		-- niente nemici: l'alleato segue chi l'ha evocato
		local o = ownerUnit(u)
		if o and (G.pos(o) - u.pos).Magnitude > 12 then
			u.goal = G.pos(o)
		else
			u.goal = nil
		end
		return
	end
	local tp = G.pos(t)
	local d = (tp - u.pos).Magnitude - t.radius
	-- distanza preferita
	if u.atk == "shoot" or u.atk == "fly" then
		if d > 26 then
			u.goal = tp
		elseif d < 14 then
			u.goal = u.pos + G.flatDir(tp, u.pos) * 8
		else
			u.goal = nil
		end
	elseif u.atk == "swarm" then
		u.goal = tp + Vector3.new(math.random(-3, 3), 0, math.random(-3, 3))
	else
		u.goal = tp
	end
	u.facing = G.flatDir(u.pos, tp)
	-- mossa della firma (Server/Signatures): ogni "every" secondi se il bersaglio e' entro "range"
	local sp = u.special
	if sp and now >= (sp.next or 0) and d <= (sp.range or 40) then
		sp.next = now + (sp.every or 3)
		local ok, res = pcall(sp.fn, u, t, d, G)
		if not ok then
			G.report("firma " .. tostring(u.item and u.item.id), res)
		elseif res then
			u.cool = math.max(u.cool, now + (sp.pause or 0.8))
			u.joltUntil = now + 0.3
		end
	end
	if now >= u.cool then
		local fn = ATTACK[u.atk] or ATTACK.bite
		local wait = fn(u, t, d)
		if wait then
			u.cool = now + wait
		end
	end
end

function Npc.move(u, dt)
	-- cade dal cielo (cose grandi)
	if u.skyDrop then
		local d = u.skyDrop
		d.v = d.v + 260 * dt
		d.h = d.h - d.v * dt
		if d.h <= 0 then
			u.skyDrop = nil
			u.hover = u.fly and 8 or 0
			if u.onLand then
				local ok, err = pcall(u.onLand, u)
				if not ok then
					G.report("atterraggio", err)
				end
			end
		else
			u.hover = d.h
		end
		return 0
	end
	-- in aria (spinta, salto)
	if u.airborne then
		u.vel = u.vel - Vector3.new(0, GRAV * dt, 0)
		local np = u.pos + u.vel * dt
		local g = G.ground(np)
		if np.Y <= g.Y and u.vel.Y <= 0 then
			np = Vector3.new(np.X, g.Y, np.Z)
			u.airborne = false
			if u.leaping then
				u.leaping = false
				G.fx("quake", { pos = np, r = 6 + u.radius })
				local list = G.targets(u.team, np, 6 + u.radius)
				for i = 1, #list do
					G.damage(u, list[i].u, u.dmg, { fx = u.fx, knock = 30, pos = G.pos(list[i].u) })
				end
			end
			u.vel = Vector3.new()
		end
		u.pos = np
		return 0
	end
	-- scatto (charge)
	if u.dash then
		local dash = u.dash
		dash.t = dash.t - dt
		local step = dash.dir * u.speed * 3.2 * dt
		u.pos = G.ground(u.pos + step)
		u.facing = dash.dir
		local list = G.targets(u.team, u.pos, u.radius + 2)
		for i = 1, #list do
			local o = list[i].u
			if not dash.hit[o] then
				dash.hit[o] = true
				G.damage(u, o, u.dmg * 1.6, { fx = u.fx, dir = dash.dir, knock = 70, pos = G.pos(o) })
			end
		end
		if dash.t <= 0 then
			u.dash = nil
		end
		return u.speed * 3
	end
	if not u.goal or G.stuck(u) then
		return 0
	end
	local to = u.goal - u.pos
	local flat = Vector3.new(to.X, 0, to.Z)
	local stop = u.target and (u.radius + u.target.radius + 1) or 3
	if flat.Magnitude <= stop then
		return 0
	end
	local speed = u.speed * (u.mods and u.mods.speed or 1)
	local step = flat.Unit * math.min(flat.Magnitude - stop * 0.5, speed * dt)
	local np = u.pos + step
	if not u.fly then
		np = G.ground(np)
	else
		np = Vector3.new(np.X, G.ground(np).Y, np.Z)
	end
	u.pos = np
	u.facing = flat.Unit
	return speed
end

function Npc.update(dt)
	local keep = {}
	for i = 1, #npcs do
		local u = npcs[i]
		if u.alive and u.model.Parent then
			u.thinkIn = u.thinkIn - dt
			if u.thinkIn <= 0 then
				u.thinkIn = THINK
				local ok, err = pcall(Npc.think, u)
				if not ok then
					G.report("npc think", err)
				end
			end
			if u.alive then
				local ok, speed = pcall(Npc.move, u, dt)
				if not ok then
					G.report("npc move", speed)
					speed = 0
				end
				if u.alive and u.model.Parent then
					u.lastSpeed = speed or 0
					Npc.place(u)
					local moving = math.floor((speed or 0) + 0.5)
					if u.model:GetAttribute("Moving") ~= moving then
						u.model:SetAttribute("Moving", moving)
					end
					-- caduto fuori dal mondo
					if u.pos.Y < -200 then
						G.kill(u, nil)
					end
				end
			end
		end
		if u.alive then
			keep[#keep + 1] = u
		end
	end
	npcs = keep
	G.npcs = npcs
end

-- tutti gli alleati di un giocatore
function Npc.ownedBy(player)
	local out = {}
	for i = 1, #npcs do
		if npcs[i].owner == player and npcs[i].alive then
			out[#out + 1] = npcs[i]
		end
	end
	return out
end

return Npc
