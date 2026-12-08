--[[
	Fx: piccoli mattoni per costruire gli effetti (parti, sequenze, emettitori).
]]

local Fx = {}

function Fx.new(className, props, parent)
	local inst = Instance.new(className)
	if props then
		for k, v in pairs(props) do
			inst[k] = v
		end
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

-- NumberSequence da una lista di punti { {tempo, valore}, ... }
function Fx.ns(points)
	if type(points) == "number" then
		return NumberSequence.new(points)
	end
	local keys = {}
	for i = 1, #points do
		keys[i] = NumberSequenceKeypoint.new(points[i][1], points[i][2])
	end
	return NumberSequence.new(keys)
end

function Fx.cs(c0, c1, c2)
	if c2 then
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, c0),
			ColorSequenceKeypoint.new(0.5, c1),
			ColorSequenceKeypoint.new(1, c2),
		})
	end
	if c1 then
		return ColorSequence.new(c0, c1)
	end
	return ColorSequence.new(c0)
end

-- Parte "fantasma": ancorata, senza collisioni, non si tocca, non fa ombra.
-- shape: "Block" | "Ball" | "Cylinder" | "Wedge"
function Fx.part(parent, shape, size, cf, color, material, transparency)
	local p
	if shape == "Wedge" then
		p = Instance.new("WedgePart")
	else
		p = Instance.new("Part")
		p.Shape = Enum.PartType[shape]
	end
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.Size = size
	p.CFrame = cf
	p.Color = color or Color3.new(1, 1, 1)
	p.Material = material or Enum.Material.Neon
	p.Transparency = transparency or 0
	p.Parent = parent
	return p
end

-- Parte invisibile che regge attachment / emettitori / luci.
function Fx.host(parent, cf)
	local p = Fx.part(parent, "Block", Vector3.new(0.2, 0.2, 0.2), cf, nil, Enum.Material.SmoothPlastic, 1)
	p.Name = "FxHost"
	return p
end

function Fx.lerp(a, b, x)
	return a + (b - a) * x
end

function Fx.clamp01(x)
	if x < 0 then
		return 0
	end
	if x > 1 then
		return 1
	end
	return x
end

return Fx
