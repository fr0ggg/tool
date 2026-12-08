--[[
	MODVISUAL: i modificatori si VEDONO su qualsiasi modello (anche quelli della Toolbox in
	ServerStorage/ArenaIdeeModelli, che non prendono colore e materiale dalla ricetta).
	  ModVisual.apply(model, item)
	Cosa fa, per ogni modificatore (item.mods = id dei modificatori):
	  - tinta: riempimento del contorno "Owner" (un solo Highlight per modello: il limite e' 31)
	  - fuoco / fumo / scintille (istanze Fire, Smoke, Sparkles: nessun asset da caricare)
	  - particelle (ParticleEmitter con la texture di base) su una parte invisibile grande come il modello
	  - luce (PointLight)
	  - materiale sui modelli esterni (oro -> Foil, ghiaccio -> Ice, metallo -> Metal...)
	Al massimo 2 modificatori con effetti per modello (prestazioni). Attributo "Mods" sul modello
	(es. "fuoco,gigante") per gli effetti del client.
]]

local ModVisual = {}
local G

local function C(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- tint = colore del riempimento, fill = trasparenza del riempimento (1 = niente)
-- fire / smoke / sparkles / light = colori; emit = particelle; mat = materiale per i modelli esterni
local LOOK = {
	fuoco = { tint = C(255, 110, 30), fill = 0.75, fire = { C(255, 140, 30), C(255, 40, 0) }, light = C(255, 140, 50) },
	lava = { tint = C(255, 70, 20), fill = 0.6, fire = { C(255, 90, 20), C(120, 20, 0) }, smoke = C(60, 40, 35), light = C(255, 90, 30) },
	ghiaccio = { tint = C(170, 225, 255), fill = 0.55, mat = "Ice", emit = { kind = "snow", c = C(220, 245, 255) } },
	neve = { tint = C(245, 250, 255), fill = 0.65, mat = "Snow", emit = { kind = "snow", c = C(255, 255, 255) } },
	elettrico = { tint = C(255, 240, 80), fill = 0.8, emit = { kind = "zap", c = C(255, 250, 140) }, light = C(255, 240, 120) },
	acqua = { tint = C(60, 150, 255), fill = 0.65, mat = "Glass", emit = { kind = "drip", c = C(90, 170, 255) } },
	vento = { tint = C(220, 245, 255), fill = 0.8, emit = { kind = "swirl", c = C(240, 250, 255) } },
	terra = { tint = C(130, 105, 80), fill = 0.7, mat = "Slate", emit = { kind = "pebble", c = C(120, 95, 70) } },
	veleno = { tint = C(110, 255, 80), fill = 0.65, smoke = C(90, 200, 60), light = C(120, 255, 90) },
	zombie = { tint = C(120, 170, 90), fill = 0.6, smoke = C(100, 140, 80) },
	luce = { tint = C(255, 250, 215), fill = 0.7, sparkles = C(255, 240, 170), light = C(255, 250, 220) },
	ombra = { tint = C(70, 20, 110), fill = 0.55, smoke = C(30, 10, 45), light = C(140, 60, 220) },
	magico = { tint = C(200, 100, 255), fill = 0.75, sparkles = C(210, 130, 255) },
	cosmico = { tint = C(80, 60, 200), fill = 0.6, sparkles = C(150, 170, 255), emit = { kind = "stars", c = C(200, 210, 255) } },
	sangue = { tint = C(170, 10, 30), fill = 0.65, emit = { kind = "drip", c = C(180, 10, 20) } },
	oro = { tint = C(255, 205, 60), fill = 0.45, mat = "Foil", sparkles = C(255, 220, 90), light = C(255, 210, 90) },
	diamante = { tint = C(170, 240, 255), fill = 0.65, mat = "Glass", sparkles = C(200, 250, 255) },
	metallo = { tint = C(170, 175, 185), fill = 0.8, mat = "Metal" },
	legno = { tint = C(150, 105, 60), fill = 0.75, mat = "Wood" },
	plastica = { tint = C(255, 120, 200), fill = 0.8, mat = "SmoothPlastic" },
	gomma = { tint = C(255, 110, 170), fill = 0.7 },
	slime = { tint = C(110, 230, 90), fill = 0.5, mat = "Glass", emit = { kind = "drip", c = C(120, 240, 100) } },
	gelatina = { tint = C(255, 120, 180), fill = 0.5, mat = "Glass" },
	caramella = { tint = C(255, 140, 190), fill = 0.6, sparkles = C(255, 180, 220) },
	cioccolato = { tint = C(110, 60, 30), fill = 0.5 },
	carta = { tint = C(245, 240, 225), fill = 0.55, mat = "Fabric" },
	esplosivo = { tint = C(255, 60, 40), fill = 0.8, emit = { kind = "fuse", c = C(255, 200, 80) } },
	fantasma = { tint = C(200, 255, 255), fill = 0.8 },
	arcobaleno = { tint = C(255, 120, 220), fill = 0.85, emit = { kind = "rainbow" } },
	amore = { tint = C(255, 110, 170), fill = 0.75, emit = { kind = "float", c = C(255, 120, 180) } },
	super = { sparkles = C(255, 230, 120), light = C(255, 230, 150) },
	robotico = { tint = C(90, 230, 255), fill = 0.85, mat = "DiamondPlate", light = C(90, 230, 255) },
	curativo = { tint = C(140, 255, 160), fill = 0.75, emit = { kind = "float", c = C(140, 255, 150) } },
	puzzolente = { tint = C(160, 170, 60), fill = 0.75, smoke = C(150, 160, 60) },
	stordente = { tint = C(255, 240, 120), fill = 0.8, sparkles = C(255, 245, 140) },
	gravita = { tint = C(110, 70, 200), fill = 0.7, emit = { kind = "stars", c = C(170, 140, 255) } },
	sonoro = { tint = C(120, 220, 255), fill = 0.85 },
	ninja = { tint = C(30, 30, 40), fill = 0.7, smoke = C(40, 40, 50) },
}
ModVisual.LOOK = LOOK

local function seq(c)
	return ColorSequence.new(c)
end

local function numseq(a, b)
	return NumberSequence.new(a, b)
end

-- particelle: tutte con la texture di base di ParticleEmitter (niente id da caricare)
local EMIT = {
	snow = function(pe, c, s)
		pe.Color = seq(c)
		pe.Size = numseq(0.25 * s, 0.05)
		pe.Speed = NumberRange.new(0.5, 1.5)
		pe.Acceleration = Vector3.new(0, -3, 0)
		pe.Lifetime = NumberRange.new(1.2, 2)
		pe.Rate = 8
	end,
	zap = function(pe, c, s)
		pe.Color = seq(c)
		pe.LightEmission = 1
		pe.Size = numseq(0.35 * s, 0)
		pe.Speed = NumberRange.new(6, 12)
		pe.Lifetime = NumberRange.new(0.08, 0.18)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Rate = 18
	end,
	drip = function(pe, c, s)
		pe.Color = seq(c)
		pe.Size = numseq(0.22 * s, 0.1)
		pe.Speed = NumberRange.new(0, 0.5)
		pe.Acceleration = Vector3.new(0, -30, 0)
		pe.Lifetime = NumberRange.new(0.4, 0.7)
		pe.Rate = 6
	end,
	swirl = function(pe, c, s)
		pe.Color = seq(c)
		pe.Transparency = numseq(0.5, 1)
		pe.Size = numseq(0.6 * s, 0.1)
		pe.Speed = NumberRange.new(4, 8)
		pe.RotSpeed = NumberRange.new(-200, 200)
		pe.SpreadAngle = Vector2.new(180, 20)
		pe.Lifetime = NumberRange.new(0.4, 0.8)
		pe.Rate = 10
	end,
	pebble = function(pe, c, s)
		pe.Color = seq(c)
		pe.Size = numseq(0.3 * s, 0.25 * s)
		pe.Speed = NumberRange.new(1, 3)
		pe.Acceleration = Vector3.new(0, -40, 0)
		pe.Lifetime = NumberRange.new(0.5, 0.8)
		pe.Rate = 4
	end,
	stars = function(pe, c, s)
		pe.Color = seq(c)
		pe.LightEmission = 1
		pe.Size = numseq(0.3 * s, 0)
		pe.Speed = NumberRange.new(0.3, 1)
		pe.Lifetime = NumberRange.new(1, 1.6)
		pe.Rate = 8
	end,
	fuse = function(pe, c, s)
		pe.Color = seq(c)
		pe.LightEmission = 1
		pe.Size = numseq(0.3 * s, 0)
		pe.Speed = NumberRange.new(3, 6)
		pe.Acceleration = Vector3.new(0, -10, 0)
		pe.SpreadAngle = Vector2.new(40, 40)
		pe.EmissionDirection = Enum.NormalId.Top
		pe.Lifetime = NumberRange.new(0.2, 0.4)
		pe.Rate = 20
	end,
	rainbow = function(pe, c, s)
		pe.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, C(255, 70, 70)),
			ColorSequenceKeypoint.new(0.33, C(255, 230, 60)),
			ColorSequenceKeypoint.new(0.66, C(70, 220, 120)),
			ColorSequenceKeypoint.new(1, C(90, 120, 255)),
		})
		pe.LightEmission = 0.6
		pe.Size = numseq(0.35 * s, 0.05)
		pe.Speed = NumberRange.new(1, 2)
		pe.Lifetime = NumberRange.new(0.8, 1.4)
		pe.Rate = 10
	end,
	float = function(pe, c, s)
		pe.Color = seq(c)
		pe.LightEmission = 0.5
		pe.Size = numseq(0.35 * s, 0)
		pe.Speed = NumberRange.new(1, 2)
		pe.Acceleration = Vector3.new(0, 2, 0)
		pe.EmissionDirection = Enum.NormalId.Top
		pe.Lifetime = NumberRange.new(1, 1.5)
		pe.Rate = 5
	end,
}

-- parte invisibile grande come il modello, saldata alla radice: porta fuoco, fumo e particelle
local function auraPart(model)
	local existing = model:FindFirstChild("ModAura")
	if existing then
		return existing
	end
	local root = model.PrimaryPart
	if not root then
		return nil
	end
	local cf, size = model:GetBoundingBox()
	local p = Instance.new("Part")
	p.Name = "ModAura"
	p.Transparency = 1
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.CastShadow = false
	p.Size = Vector3.new(math.max(0.5, size.X * 0.8), math.max(0.5, size.Y * 0.8), math.max(0.5, size.Z * 0.8))
	p.CFrame = cf
	p.Anchored = false
	local w = Instance.new("WeldConstraint")
	w.Part0 = root
	w.Part1 = p
	w.Parent = p
	p.Parent = model
	return p
end

local function setMaterial(model, matName)
	local ok, mat = pcall(function()
		return Enum.Material[matName]
	end)
	if not ok or not mat then
		return
	end
	local n = 0
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < 1 and d.Name ~= "ModAura" then
			-- le MeshPart con texture la ignorerebbero: le lasciamo come sono
			local textured = d:IsA("MeshPart") and d.TextureID ~= ""
			if not textured then
				d.Material = mat
			end
			n = n + 1
			if n > 200 then
				break
			end
		end
	end
end

function ModVisual.apply(model, item)
	if not model or not item or type(item.mods) ~= "table" or #item.mods == 0 then
		return
	end
	model:SetAttribute("Mods", table.concat(item.mods, ","))
	local h = model:GetAttribute("Height") or 5
	local s = math.clamp(h / 5, 0.5, 4)
	local external = model:GetAttribute("External") == true
	local hl = model:FindFirstChild("Owner")
	local tinted, effects, lit, mat = false, 0, false, false
	for i = 1, #item.mods do
		local look = LOOK[item.mods[i]]
		if look then
			if look.tint and not tinted and hl and hl:IsA("Highlight") then
				tinted = true
				hl.FillColor = look.tint
				hl.FillTransparency = look.fill or 0.7
			end
			if look.mat and external and not mat then
				mat = true
				setMaterial(model, look.mat)
			end
			if look.light and not lit and model.PrimaryPart and not model.PrimaryPart:FindFirstChildOfClass("PointLight") then
				lit = true
				local l = Instance.new("PointLight")
				l.Color = look.light
				l.Range = math.clamp(h * 2, 8, 40)
				l.Brightness = 1.4
				l.Parent = model.PrimaryPart
			end
			if effects < 2 and (look.fire or look.smoke or look.sparkles or look.emit) then
				effects = effects + 1
				local aura = auraPart(model)
				if aura then
					if look.fire then
						local f = Instance.new("Fire")
						f.Color = look.fire[1]
						f.SecondaryColor = look.fire[2]
						f.Size = math.clamp(h * 0.45, 2, 25)
						f.Heat = math.clamp(h * 0.8, 5, 25)
						f.Parent = aura
					end
					if look.smoke then
						local sm = Instance.new("Smoke")
						sm.Color = look.smoke
						sm.Opacity = 0.18
						sm.RiseVelocity = 2
						sm.Size = math.clamp(h * 0.4, 1, 20)
						sm.Parent = aura
					end
					if look.sparkles then
						local sp = Instance.new("Sparkles")
						sp.SparkleColor = look.sparkles
						sp.Parent = aura
					end
					if look.emit and EMIT[look.emit.kind] then
						local pe = Instance.new("ParticleEmitter")
						pe.Shape = Enum.ParticleEmitterShape.Box
						pe.LockedToPart = false
						EMIT[look.emit.kind](pe, look.emit.c or Color3.new(1, 1, 1), s)
						pe.Parent = aura
					end
				end
			end
		end
	end
end

function ModVisual.init(g)
	G = g
end

return ModVisual
