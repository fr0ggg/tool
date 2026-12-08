--[[
	SwordBuilder: costruisce la spada pezzo per pezzo (niente mesh da caricare).
	La lama corre lungo -Z dell'impugnatura, il filo guarda verso -Y.

	Ritorna un oggetto con:
	  model, handle, grip (Motor6D), tip / base (Attachment), trail, light
	  setAlpha(a)            0 = invisibile, 1 = visibile
	  setGlow(k)             intensita' della luce
	  setEnergy(length, w)   lama d'energia gigante (0 = spenta)
	  destroy()
]]

local Fx = require(script.Parent.Fx)

local SwordBuilder = {}

local BLADE_START = 1.0
local BLADE_LENGTH = 5.0
local TIP_LENGTH = 1.1

function SwordBuilder.build(ctx, rig)
	local palette = ctx.palette
	local hand = rig.rightHand()
	if not hand then
		return nil
	end

	local model = Fx.new("Model", { Name = "EclipseBladeSword" }, nil)
	local parts = {}

	local function piece(name, shape, size, offset, color, material, transparency)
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
		return p, offset
	end

	local handle = piece("Handle", "Block", Vector3.new(0.24, 0.3, 1.5), CFrame.new(), palette.Dark, Enum.Material.Fabric, 0)
	model.PrimaryPart = handle

	local function attach(p, offset)
		Fx.new("Weld", { Part0 = handle, Part1 = p, C0 = offset }, p)
	end

	local midZ = -(BLADE_START + BLADE_LENGTH / 2)

	local pommel, o1 = piece("Pommel", "Ball", Vector3.new(0.44, 0.44, 0.44), CFrame.new(0, 0, 0.92), palette.Gold, Enum.Material.Metal, 0)
	attach(pommel, o1)
	local guard, o2 = piece("Guard", "Block", Vector3.new(0.32, 1.6, 0.28), CFrame.new(0, 0, -0.86), palette.Gold, Enum.Material.Metal, 0)
	attach(guard, o2)
	local gem, o3 = piece("Gem", "Ball", Vector3.new(0.4, 0.4, 0.4), CFrame.new(0, 0, -0.86), palette.Hot, Enum.Material.Neon, 0)
	attach(gem, o3)
	local blade, o4 = piece("Blade", "Block", Vector3.new(0.14, 0.78, BLADE_LENGTH), CFrame.new(0, 0, midZ), palette.Steel, Enum.Material.Metal, 0)
	blade.Reflectance = 0.25
	attach(blade, o4)
	local tipPart, o5 = piece(
		"Tip",
		"Wedge",
		Vector3.new(0.14, 0.78, TIP_LENGTH),
		CFrame.new(0, 0, -(BLADE_START + BLADE_LENGTH + TIP_LENGTH / 2)),
		palette.Steel,
		Enum.Material.Metal,
		0
	)
	tipPart.Reflectance = 0.25
	attach(tipPart, o5)
	local edge, o6 = piece(
		"Edge",
		"Block",
		Vector3.new(0.17, 0.14, BLADE_LENGTH + TIP_LENGTH),
		CFrame.new(0, -0.39, -(BLADE_START + (BLADE_LENGTH + TIP_LENGTH) / 2)),
		palette.Edge,
		Enum.Material.Neon,
		0
	)
	attach(edge, o6)
	local rune, o7 = piece("Rune", "Block", Vector3.new(0.17, 0.07, BLADE_LENGTH * 0.76), CFrame.new(0, 0.12, midZ + 0.4), palette.Core, Enum.Material.Neon, 0)
	attach(rune, o7)

	-- lama d'energia (spenta finche' non serve)
	local energy = Instance.new("Part")
	energy.Name = "Energy"
	energy.Size = Vector3.new(0.5, 0.5, 0.5)
	energy.Color = palette.Edge
	energy.Material = Enum.Material.Neon
	energy.Transparency = 1
	energy.CanCollide = false
	energy.CanQuery = false
	energy.CanTouch = false
	energy.CastShadow = false
	energy.Massless = true
	energy.Parent = model
	local energyWeld = Fx.new("Weld", { Part0 = handle, Part1 = energy, C0 = CFrame.new(0, 0, -BLADE_START) }, energy)

	local energyCore = Instance.new("Part")
	energyCore.Name = "EnergyCore"
	energyCore.Size = Vector3.new(0.3, 0.3, 0.3)
	energyCore.Color = palette.Core
	energyCore.Material = Enum.Material.Neon
	energyCore.Transparency = 1
	energyCore.CanCollide = false
	energyCore.CanQuery = false
	energyCore.CanTouch = false
	energyCore.CastShadow = false
	energyCore.Massless = true
	energyCore.Parent = model
	local energyCoreWeld = Fx.new("Weld", { Part0 = handle, Part1 = energyCore, C0 = CFrame.new(0, 0, -BLADE_START) }, energyCore)

	-- attachment per scia ed effetti
	local base = Fx.new("Attachment", { Name = "BladeBase", Position = Vector3.new(0, 0, -BLADE_START) }, handle)
	local tip = Fx.new("Attachment", { Name = "BladeTip", Position = Vector3.new(0, 0, -(BLADE_START + BLADE_LENGTH + TIP_LENGTH)) }, handle)
	local mid = Fx.new("Attachment", { Name = "BladeMid", Position = Vector3.new(0, 0, midZ) }, handle)

	local trail = Fx.new("Trail", {
		Attachment0 = base,
		Attachment1 = tip,
		Enabled = false,
		Lifetime = 0.2,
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

	-- impugnatura: Motor6D animabile ("G" nelle pose)
	local gripOffset = CFrame.new(0, -0.05, 0)
	if not rig.isR15 then
		gripOffset = CFrame.new(0, -1, 0)
	end
	local grip = Fx.new("Motor6D", { Name = "EclipseGrip", Part0 = hand, Part1 = handle, C0 = gripOffset }, hand)
	rig.register("EclipseGrip", grip)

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
		rig.register("EclipseGrip", nil)
		if grip.Parent then
			grip:Destroy()
		end
		model:Destroy()
	end

	return sword
end

return SwordBuilder
