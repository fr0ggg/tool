--[[
	SwordBuilder: costruisce la spada pezzo per pezzo (niente mesh da caricare).
	La lama corre lungo -Z dell'impugnatura, il filo guarda verso -Y.

	Ogni mossa sceglie lo stile con  Sword = { style = "katana", ...ritocchi... }
	Stili pronti: longsword, katana, greatsword, rapier, saber, crystal.
	I colori vengono dalla tavolozza della mossa (Steel, Edge, Gold, Hot, Dark, Core).

	Ritorna un oggetto con:
	  model, handle, grip (Motor6D), tip / base / mid (Attachment), trail, light, length
	  setAlpha(a)            0 = invisibile, 1 = visibile
	  setGlow(k)             intensita' della luce
	  setEnergy(length, w)   lama d'energia gigante (0 = spenta)
	  destroy()
]]

local Fx = require(script.Parent.Fx)

local SwordBuilder = {}

local BLADE_START = 1.0

local BASE = {
	bladeLength = 5.0, -- senza la punta
	bladeWidth = 0.78,
	bladeThick = 0.14,
	tipLength = 1.1,
	handleLength = 1.5,
	guard = "bar", -- "bar" | "disc" | "none"
	guardSize = 1.6,
	curve = 0, -- gradi di curvatura totale (la punta piega verso il dorso)
	edge = "single", -- "single" | "double" | "none": dove corre il filo luminoso
	rune = true, -- riga luminosa al centro della lama
	gem = true,
	bladeMaterial = "Metal",
	bladeColor = "Steel",
	bladeTransparency = 0,
	trailLife = 0.2,
}

local STYLES = {
	longsword = {},
	katana = {
		bladeLength = 5.4, bladeWidth = 0.42, bladeThick = 0.1, tipLength = 0.8, handleLength = 1.7,
		guard = "disc", guardSize = 0.85, curve = 13, rune = false, gem = false,
	},
	greatsword = {
		bladeLength = 6.4, bladeWidth = 1.3, bladeThick = 0.2, tipLength = 1.5, handleLength = 2.1,
		guardSize = 2.6, edge = "double",
	},
	rapier = {
		bladeLength = 5.6, bladeWidth = 0.2, bladeThick = 0.14, tipLength = 0.9, handleLength = 1.3,
		guard = "disc", guardSize = 1.0, edge = "none", rune = false, bladeMaterial = "Neon", bladeColor = "Core",
	},
	saber = {
		bladeLength = 3.9, bladeWidth = 0.62, bladeThick = 0.12, tipLength = 0.9, handleLength = 1.25,
		guardSize = 1.0, curve = 10, gem = false,
	},
	crystal = {
		bladeLength = 5.2, bladeWidth = 0.7, bladeThick = 0.2, tipLength = 1.4, handleLength = 1.5,
		guardSize = 1.5, edge = "double", bladeMaterial = "Glass", bladeColor = "Edge", bladeTransparency = 0.25,
	},
}

local function resolve(style)
	local out = {}
	for k, v in pairs(BASE) do
		out[k] = v
	end
	if type(style) == "table" then
		local preset = STYLES[style.style or "longsword"]
		if preset then
			for k, v in pairs(preset) do
				out[k] = v
			end
		end
		for k, v in pairs(style) do
			out[k] = v
		end
	end
	return out
end

-- which: 1 = mano destra (giunto "G"), 2 = mano sinistra (giunto "G2")
function SwordBuilder.build(ctx, rig, style, which)
	local palette = ctx.palette
	local S = resolve(style)
	local hand = rig.rightHand()
	local gripName = "EclipseGrip"
	local modelName = "EclipseBladeSword"
	if which == 2 then
		hand = rig.leftHand()
		gripName = "EclipseGrip2"
		modelName = "EclipseBladeSword2"
	end
	if not hand then
		return nil
	end

	local model = Fx.new("Model", { Name = modelName }, nil)
	local parts = {}

	local function piece(name, shape, size, color, material, transparency)
		local p
		if shape == "Wedge" then
			p = Instance.new("WedgePart")
		else
			p = Instance.new("Part")
			p.Shape = Enum.PartType[shape]
		end
		p.Name = name
		p.Size = size
		p.Color = color
		p.Material = material
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Massless = true
		p.Transparency = 1
		p.Parent = model
		parts[#parts + 1] = { part = p, base = transparency or 0 }
		return p
	end

	local METAL = Enum.Material.Metal
	local NEON = Enum.Material.Neon
	local bladeMaterial = Enum.Material[S.bladeMaterial] or METAL
	local bladeColor = palette[S.bladeColor] or palette.Steel

	local handle = piece("Handle", "Block", Vector3.new(0.24, 0.3, S.handleLength), palette.Dark, Enum.Material.Fabric, 0)
	model.PrimaryPart = handle

	local function attach(p, offset)
		Fx.new("Weld", { Part0 = handle, Part1 = p, C0 = offset }, p)
	end

	attach(piece("Pommel", "Ball", Vector3.new(0.44, 0.44, 0.44), palette.Gold, METAL, 0), CFrame.new(0, 0, S.handleLength / 2 + 0.17))
	if S.guard == "bar" then
		attach(piece("Guard", "Block", Vector3.new(0.32, S.guardSize, 0.28), palette.Gold, METAL, 0), CFrame.new(0, 0, -0.86))
	elseif S.guard == "disc" then
		attach(
			piece("Guard", "Cylinder", Vector3.new(0.14, S.guardSize, S.guardSize), palette.Gold, METAL, 0),
			CFrame.new(0, 0, -0.9) * CFrame.Angles(0, math.pi / 2, 0)
		)
	end
	if S.gem then
		attach(piece("Gem", "Ball", Vector3.new(0.4, 0.4, 0.4), palette.Hot, NEON, 0), CFrame.new(0, 0, -0.86))
	end

	-- lama: uno o piu' segmenti (se curva), ognuno con il suo filo luminoso
	local segments = 1
	if S.curve ~= 0 then
		segments = 6
	end
	local segLen = S.bladeLength / segments
	local overlap = 1
	if segments > 1 then
		overlap = 1.04 -- i segmenti si sovrappongono un filo, cosi' la curva non mostra fessure
	end
	local point = Vector3.new(0, 0, -BLADE_START)
	local midCF = CFrame.new(0, 0, -(BLADE_START + S.bladeLength / 2))
	local endCF = CFrame.new(point)
	local blade = nil
	for i = 1, segments do
		local theta = math.rad(S.curve) * (i - 0.5) / segments
		local dir = Vector3.new(0, math.sin(theta), -math.cos(theta))
		local cf = CFrame.new(point + dir * (segLen / 2)) * CFrame.Angles(theta, 0, 0)
		local seg = piece("Blade", "Block", Vector3.new(S.bladeThick, S.bladeWidth, segLen * overlap), bladeColor, bladeMaterial, S.bladeTransparency)
		if bladeMaterial == METAL then
			seg.Reflectance = 0.25
		end
		attach(seg, cf)
		if S.edge ~= "none" then
			attach(piece("Edge", "Block", Vector3.new(S.bladeThick + 0.03, 0.14, segLen * overlap), palette.Edge, NEON, 0), cf * CFrame.new(0, -S.bladeWidth / 2, 0))
			if S.edge == "double" then
				attach(piece("Edge", "Block", Vector3.new(S.bladeThick + 0.03, 0.14, segLen * overlap), palette.Edge, NEON, 0), cf * CFrame.new(0, S.bladeWidth / 2, 0))
			end
		end
		if S.rune and (i > 1 or segments == 1) then
			local runeLen = segLen
			if segments == 1 then
				runeLen = segLen * 0.76
			end
			attach(piece("Rune", "Block", Vector3.new(S.bladeThick + 0.03, 0.07, runeLen), palette.Core, NEON, 0), cf * CFrame.new(0, 0.12, 0))
		end
		if i == math.ceil(segments / 2) then
			blade = seg
			midCF = cf
		end
		point = point + dir * segLen
		endCF = CFrame.new(point) * CFrame.Angles(math.rad(S.curve) * i / segments, 0, 0)
	end

	-- punta
	local tipCF = endCF * CFrame.new(0, 0, -S.tipLength / 2)
	if S.edge == "double" then
		-- due cunei a specchio: punta al centro
		local half = S.bladeWidth / 2
		local upper = piece("Tip", "Wedge", Vector3.new(S.bladeThick, half, S.tipLength), bladeColor, bladeMaterial, S.bladeTransparency)
		attach(upper, tipCF * CFrame.new(0, half / 2, 0))
		local lower = piece("Tip", "Wedge", Vector3.new(S.bladeThick, half, S.tipLength), bladeColor, bladeMaterial, S.bladeTransparency)
		attach(lower, tipCF * CFrame.new(0, -half / 2, 0) * CFrame.Angles(0, 0, math.pi))
	else
		local tipPart = piece("Tip", "Wedge", Vector3.new(S.bladeThick, S.bladeWidth, S.tipLength), bladeColor, bladeMaterial, S.bladeTransparency)
		if bladeMaterial == METAL then
			tipPart.Reflectance = 0.25
		end
		attach(tipPart, tipCF)
		if S.edge == "single" then
			attach(piece("Edge", "Block", Vector3.new(S.bladeThick + 0.03, 0.14, S.tipLength), palette.Edge, NEON, 0), tipCF * CFrame.new(0, -S.bladeWidth / 2, 0))
		end
	end
	local tipPoint = endCF * CFrame.new(0, 0, -S.tipLength)

	-- lama d'energia (spenta finche' non serve)
	local function energyPart(name, color)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = Vector3.new(0.4, 0.4, 0.4)
		p.Color = color
		p.Material = NEON
		p.Transparency = 1
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
		p.Massless = true
		p.Parent = model
		local weld = Fx.new("Weld", { Part0 = handle, Part1 = p, C0 = CFrame.new(0, 0, -BLADE_START) }, p)
		return p, weld
	end
	local energy, energyWeld = energyPart("Energy", palette.Edge)
	local energyCore, energyCoreWeld = energyPart("EnergyCore", palette.Core)

	-- attachment per scia ed effetti
	local base = Fx.new("Attachment", { Name = "BladeBase", Position = Vector3.new(0, 0, -BLADE_START) }, handle)
	local tip = Fx.new("Attachment", { Name = "BladeTip", CFrame = tipPoint }, handle)
	local mid = Fx.new("Attachment", { Name = "BladeMid", CFrame = midCF }, handle)

	local trail = Fx.new("Trail", {
		Attachment0 = base,
		Attachment1 = tip,
		Enabled = false,
		Lifetime = S.trailLife,
		MinLength = 0.05,
		FaceCamera = false,
		LightEmission = 1,
		LightInfluence = 0,
		Brightness = 4,
		Color = Fx.cs(palette.Core, palette.Edge, palette.Hot),
		Transparency = Fx.ns({ { 0, 0.05 }, { 0.6, 0.45 }, { 1, 1 } }),
		WidthScale = Fx.ns({ { 0, 1 }, { 1, 0.25 } }),
	}, handle)
	if ctx.textures.Trail ~= "" then
		trail.Texture = ctx.textures.Trail
	end

	local light = Fx.new("PointLight", { Color = palette.Edge, Brightness = 0, Range = 12, Shadows = false }, blade)

	local aura = Fx.new("ParticleEmitter", {
		Texture = ctx.textures.Spark,
		Color = Fx.cs(palette.Core, palette.Edge),
		Size = Fx.ns({ { 0, 0.35 }, { 1, 0 } }),
		Transparency = Fx.ns({ { 0, 0.2 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.3, 0.7),
		Speed = NumberRange.new(0.5, 2.5),
		SpreadAngle = Vector2.new(180, 180),
		Rate = 0,
		LightEmission = 1,
		LightInfluence = 0,
		Brightness = 3,
		LockedToPart = false,
	}, blade)

	-- impugnatura: Motor6D animabile ("G" / "G2" nelle pose)
	local gripOffset = CFrame.new(0, -0.05, 0)
	if not rig.isR15 then
		gripOffset = CFrame.new(0, -1, 0)
	end
	local grip = Fx.new("Motor6D", { Name = gripName, Part0 = hand, Part1 = handle, C0 = gripOffset }, hand)
	rig.register(gripName, grip)

	-- dentro al personaggio, cosi' le silhouette degli impact frames coprono anche la spada
	model.Parent = rig.character

	local sword = {
		model = model,
		handle = handle,
		blade = blade,
		grip = grip,
		tip = tip,
		base = base,
		mid = mid,
		trail = trail,
		light = light,
		aura = aura,
		alpha = 0,
		energyLength = 0,
		length = BLADE_START + S.bladeLength + S.tipLength,
		style = S,
	}

	function sword.setAlpha(a)
		sword.alpha = a
		for i = 1, #parts do
			local entry = parts[i]
			entry.part.Transparency = 1 - (1 - entry.base) * a
		end
		if a > 0.5 then
			aura.Rate = 16
		else
			aura.Rate = 0
		end
	end

	function sword.setGlow(k)
		light.Brightness = k
		light.Range = 10 + k * 3
	end

	function sword.setEnergy(length, width)
		sword.energyLength = length
		if length <= 0.05 then
			energy.Transparency = 1
			energyCore.Transparency = 1
			return
		end
		local w = width or 2.4
		energy.Size = Vector3.new(0.7, w, length)
		energy.Transparency = 0.25
		energyWeld.C0 = CFrame.new(0, 0, -(BLADE_START + length / 2))
		energyCore.Size = Vector3.new(0.4, w * 0.4, length * 0.97)
		energyCore.Transparency = 0
		energyCoreWeld.C0 = CFrame.new(0, 0, -(BLADE_START + length * 0.97 / 2))
	end

	function sword.destroy()
		rig.register(gripName, nil)
		if grip.Parent then
			grip:Destroy()
		end
		model:Destroy()
	end

	return sword
end

return SwordBuilder
