--[[
	PROIETTILI: tutto quello che vola (proiettili, oggetti lanciati, case scagliate...).
	Si muovono "a mano" ogni fotogramma (niente fisica): cosi' vanno sempre dove devono.

	G.launch(spec) -> proiettile
	  owner     unita' che lancia               pos, vel   posizione e velocita' iniziali
	  gravity   accelerazione verso il basso (0 = dritto)
	  radius    grandezza per i colpi            life       secondi prima di sparire
	  visual    Model o Part da muovere (opzionale)
	  orient    CFrame extra per il visual       spin       giri al secondo (rotazione)
	  dmg, fx, knock                              danno, effetti, spinta
	  pierce    true = trapassa i nemici          bounce     rimbalzi a terra
	  stick     si pianta dove cade              roll       rotola a terra
	  back      torna indietro (boomerang)        homing     insegue il nemico piu' vicino
	  pull      tira il colpito verso chi ha lanciato
	  onHit(proj, unit, pos)  -> ritorna true per continuare il volo
	  onLand(proj, pos)       quando tocca terra (se non rimbalza)
	  onEnd(proj, pos)        alla fine, comunque sia andata
	  keepVisual  il visual non viene distrutto alla fine
]]

local Debris = game:GetService("Debris")

local Projectiles = {}
local G
local list = {}

local GRAVITY = 110

function Projectiles.init(g)
	G = g
	G.launch = Projectiles.launch
	G.Projectiles = Projectiles
	G.projVisual = Projectiles.visual
	G.step(Projectiles.update, "proiettili")
end

local params = nil
local function rayParams()
	if not params then
		params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
	end
	params.FilterDescendantsInstances = G.ignoreList()
	return params
end

local function countOwned(owner)
	local n, oldest = 0, nil
	for i = 1, #list do
		if list[i].owner == owner and not list[i].dead then
			n = n + 1
			if not oldest then
				oldest = list[i]
			end
		end
	end
	return n, oldest
end

function Projectiles.launch(spec)
	local p = spec
	p.pos = spec.pos
	p.vel = spec.vel or Vector3.new(0, 0, -50)
	p.gravity = spec.gravity or 0
	p.radius = spec.radius or 1
	p.life = spec.life or 4
	p.t = 0
	p.hit = {}
	p.bounce = spec.bounce or 0
	p.angle = 0
	p.start = spec.pos
	p.dmg = spec.dmg or 0
	p.fx = spec.fx or {}
	if p.fx.pierce then
		p.pierce = true
	end
	if p.visual then
		p.visual.Parent = G.Folders.Projectiles
	end
	if p.owner then
		local n, oldest = countOwned(p.owner)
		if n >= G.Config.MaxProjectiles and oldest then
			Projectiles.finish(oldest, oldest.pos)
		end
	end
	list[#list + 1] = p
	Projectiles.place(p)
	return p
end

function Projectiles.place(p)
	local v = p.visual
	if not v or not v.Parent then
		return
	end
	local dir = p.vel
	local cf
	if p.stuckCF then
		cf = p.stuckCF
	elseif dir.Magnitude > 0.5 then
		cf = CFrame.lookAt(p.pos, p.pos + dir)
	else
		cf = CFrame.new(p.pos)
	end
	if p.spin and p.spin ~= 0 then
		cf = cf * CFrame.Angles(p.angle, 0, 0)
	end
	if p.orient then
		cf = cf * p.orient
	end
	if v:IsA("Model") then
		G.Models.place(v, cf)
	else
		v.CFrame = cf
	end
end

function Projectiles.finish(p, pos)
	if p.dead then
		return
	end
	p.dead = true
	if p.onEnd then
		local ok, err = pcall(p.onEnd, p, pos or p.pos)
		if not ok then
			G.report("proiettile onEnd", err)
		end
	end
	if p.visual and not p.keepVisual then
		p.visual:Destroy()
	end
end

-- proiettili vivi entro r da pos; con team: solo quelli lanciati da nemici di team (per le firme)
function Projectiles.near(pos, r, team)
	local out = {}
	for i = 1, #list do
		local p = list[i]
		if not p.dead and p.pos and (p.pos - pos).Magnitude <= r then
			local ot = p.owner and p.owner.team
			if team == nil or ot ~= team then
				out[#out + 1] = p
			end
		end
	end
	return out
end

-- toglie un proiettile in volo senza effetti finali (assorbito, aspirato, parato)
function Projectiles.absorb(p)
	if p and not p.dead then
		p.onEnd = nil
		Projectiles.finish(p, p.pos)
	end
end

local function hitUnit(p, u, pos)
	if p.hit[u] then
		return false
	end
	p.hit[u] = true
	if p.onHit then
		local ok, res = pcall(p.onHit, p, u, pos)
		if not ok then
			G.report("proiettile onHit", res)
			return true
		end
		return not res
	end
	local dir = p.vel.Magnitude > 0.1 and p.vel.Unit or Vector3.new(0, 0, -1)
	G.damage(p.owner, u, p.dmg, { fx = p.fx, dir = dir, knock = p.knock or 0, pos = pos })
	if p.pull and p.owner and p.owner.alive then
		local toOwner = G.pos(p.owner) - G.pos(u)
		G.knock(u, toOwner * 1.8 + Vector3.new(0, 25, 0))
	end
	if p.fx.explode then
		G.explode(p.owner, pos, p.blast or 8, p.dmg * 0.6, { fx = p.fx, noExplode = true })
	end
	return not p.pierce
end

function Projectiles.update(dt)
	local keep = {}
	for i = 1, #list do
		local p = list[i]
		if not p.dead then
			p.t = p.t + dt
			if p.t >= p.life then
				Projectiles.finish(p, p.pos)
			elseif p.stuckCF then
				-- piantato: aspetta la fine della vita
			else
				Projectiles.move(p, dt)
			end
		end
		if not p.dead then
			keep[#keep + 1] = p
		end
	end
	list = keep
end

function Projectiles.move(p, dt)
	-- inseguimento
	if p.homing and p.owner then
		local target = G.nearestEnemy(p.owner.team, p.pos, 45)
		if target then
			local want = (G.pos(target) - p.pos)
			if want.Magnitude > 0.5 then
				local speed = p.vel.Magnitude
				local turn = math.clamp(dt * 4 * (type(p.homing) == "number" and p.homing or 1), 0, 1)
				p.vel = (p.vel.Unit:Lerp(want.Unit, turn)).Unit * speed
			end
		end
	end
	-- boomerang: dopo meta' vita (o 40 studs) torna da chi l'ha lanciato
	if p.back and p.owner and p.owner.alive then
		local away = (p.pos - p.start).Magnitude
		if p.returning or away > (p.backDist or 40) or p.t > p.life * 0.45 then
			p.returning = true
			local home = G.pos(p.owner) + Vector3.new(0, 1.5, 0)
			local want = home - p.pos
			if want.Magnitude < 3 then
				Projectiles.finish(p, p.pos)
				return
			end
			local speed = math.max(40, p.vel.Magnitude)
			p.vel = p.vel:Lerp(want.Unit * speed, math.clamp(dt * 5, 0, 1))
			p.hit = p.hitBack and p.hit or {}
			p.hitBack = true
		end
	end

	p.vel = p.vel - Vector3.new(0, p.gravity * dt, 0)
	local old = p.pos
	local new = old + p.vel * dt
	if p.spin then
		p.angle = p.angle + p.spin * math.pi * 2 * dt
	end

	-- colpi alle unita'
	local team = p.owner and p.owner.team or "none"
	for i = 1, #G.units do
		local u = G.units[i]
		if u.alive and u.team ~= team and not p.hit[u] and not u.untargetable then
			local d = G.hitDist(u, old, new)
			if d <= p.radius + u.radius then
				if hitUnit(p, u, G.pos(u)) then
					p.pos = new
					Projectiles.finish(p, G.pos(u))
					return
				end
			end
		end
	end

	-- terreno e muri
	local seg = new - old
	if seg.Magnitude > 0.001 then
		local hit = workspace:Raycast(old, seg + seg.Unit * p.radius * 0.5, rayParams())
		if hit then
			local pos = hit.Position
			if p.bounce > 0 then
				p.bounce = p.bounce - 1
				local n = hit.Normal
				p.vel = (p.vel - n * 2 * p.vel:Dot(n)) * 0.65
				p.pos = pos + n * (p.radius + 0.1)
				p.hit = {}
				G.fx("thud", { pos = pos, r = p.radius })
				Projectiles.place(p)
				return
			end
			if p.roll and hit.Normal.Y > 0.6 then
				p.pos = pos + Vector3.new(0, p.radius, 0)
				p.vel = Vector3.new(p.vel.X, 0, p.vel.Z) * 0.985
				p.gravity = 0
				p.spin = p.vel.Magnitude / math.max(1, p.radius * 6.28)
				if p.vel.Magnitude < 6 then
					Projectiles.finish(p, p.pos)
				end
				Projectiles.place(p)
				return
			end
			if p.stick then
				p.pos = pos
				p.stuckCF = p.visual and (p.visual:IsA("Model") and p.visual:GetPivot() or p.visual.CFrame) or CFrame.new(pos)
				p.life = math.min(p.life, p.t + 3)
				if p.onLand then
					pcall(p.onLand, p, pos)
				end
				return
			end
			p.pos = pos
			if p.onLand then
				local ok, err = pcall(p.onLand, p, pos)
				if not ok then
					G.report("proiettile onLand", err)
				end
			elseif p.fx.explode then
				G.explode(p.owner, pos, p.blast or 8, p.dmg * 0.6, { fx = p.fx, noExplode = true })
			end
			if p.dead or p.stuckCF then
				return
			end
			if p.roll then
				p.vel = Vector3.new(p.vel.X, 0, p.vel.Z)
				return
			end
			Projectiles.finish(p, pos)
			return
		end
	end
	p.pos = new
	Projectiles.place(p)
end

---------------------------------------------------------------------
-- l'aspetto dei proiettili "da sparo" (un pezzo solo: costano poco)
---------------------------------------------------------------------
local LOOKS = {
	bullet = { shape = "ball", size = { 0.35, 0.35, 0.35 }, color = Color3.fromRGB(255, 225, 120), mat = "Neon" },
	arrow = { shape = "block", size = { 0.15, 0.15, 2.4 }, color = Color3.fromRGB(120, 85, 50), mat = "Wood" },
	ball = { shape = "ball", size = { 1, 1, 1 }, mat = "SmoothPlastic" },
	laser = { shape = "block", size = { 0.2, 0.2, 3.5 }, color = Color3.fromRGB(255, 60, 60), mat = "Neon" },
	flame = { shape = "ball", size = { 1.4, 1.4, 1.4 }, color = Color3.fromRGB(255, 130, 30), mat = "Neon", transp = 0.35 },
	water = { shape = "ball", size = { 1, 1, 1 }, color = Color3.fromRGB(70, 160, 255), mat = "Glass", transp = 0.3 },
	ice = { shape = "block", size = { 0.5, 0.5, 1.6 }, color = Color3.fromRGB(170, 230, 255), mat = "Ice", transp = 0.15 },
	rocket = { shape = "cyl", size = { 2, 0.6, 0.6 }, color = Color3.fromRGB(200, 60, 50), mat = "Metal", fire = true },
	seed = { shape = "ball", size = { 0.4, 0.4, 0.4 }, color = Color3.fromRGB(120, 80, 40) },
	note = { shape = "block", size = { 0.5, 0.8, 0.2 }, color = Color3.fromRGB(30, 30, 40), mat = "Neon" },
	bubble = { shape = "ball", size = { 1.6, 1.6, 1.6 }, color = Color3.fromRGB(200, 240, 255), mat = "Glass", transp = 0.55 },
	card = { shape = "block", size = { 0.7, 0.05, 1 }, color = Color3.fromRGB(250, 250, 250) },
	star = { shape = "ball", size = { 0.8, 0.8, 0.8 }, color = Color3.fromRGB(255, 230, 80), mat = "Neon" },
	bolt = { shape = "block", size = { 0.25, 0.25, 3 }, color = Color3.fromRGB(255, 245, 120), mat = "Neon" },
	goo = { shape = "ball", size = { 1, 1, 1 }, color = Color3.fromRGB(110, 230, 70), mat = "Neon", transp = 0.2 },
	coin = { shape = "cyl", size = { 0.12, 0.7, 0.7 }, color = Color3.fromRGB(255, 200, 40), mat = "Metal" },
	dart = { shape = "block", size = { 0.1, 0.1, 1 }, color = Color3.fromRGB(230, 60, 60) },
	nail = { shape = "block", size = { 0.1, 0.1, 0.8 }, color = Color3.fromRGB(170, 170, 180), mat = "Metal" },
}
Projectiles.Looks = LOOKS

-- proj = nome dell'elenco qui sopra; color = colore dell'oggetto (per ball, seed, card...); size = moltiplicatore
function Projectiles.visual(proj, color, size)
	local look = LOOKS[proj] or LOOKS.ball
	size = size or 1
	local part = Instance.new("Part")
	part.Name = "Proj"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	if look.shape == "ball" then
		part.Shape = Enum.PartType.Ball
	elseif look.shape == "cyl" then
		part.Shape = Enum.PartType.Cylinder
	end
	part.Size = Vector3.new(look.size[1] * size, look.size[2] * size, look.size[3] * size)
	part.Color = look.color or color or Color3.fromRGB(230, 230, 230)
	if look.mat then
		part.Material = Enum.Material[look.mat]
	end
	part.Transparency = look.transp or 0
	if look.fire then
		local f = Instance.new("Fire")
		f.Size = 2 * size
		f.Heat = 4
		f.Parent = part
	end
	local orient = nil
	if look.shape == "cyl" and proj == "rocket" then
		orient = CFrame.Angles(0, math.rad(90), 0) -- l'asse del cilindro (X) lungo la direzione
	end
	return part, orient
end

return Projectiles
