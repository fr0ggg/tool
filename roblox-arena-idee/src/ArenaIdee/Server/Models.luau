--[[
	MODELS: l'aspetto degli oggetti.

	1) Se in ServerStorage c'e' la cartella "ArenaIdeeModelli" con dentro un Model che si chiama
	   come l'id della voce (es. "casa", "drago"), si usa quello (preso dalla Toolbox o fatto a mano).
	   Il modello viene centrato, appoggiato e scalato all'altezza giusta da solo.
	2) Altrimenti lo costruisce il Kit con la ricetta della voce (Shared/Modelli).

	Tutti i modelli escono con:
	  - PrimaryPart ancorata ("Root") nell'origine del modello, tutto il resto saldato e senza collisioni
	  - attributi ItemId, Kind, Height (altezza in studs)
]]

local ServerStorage = game:GetService("ServerStorage")

local Models = {}
local G

function Models.init(g)
	G = g
end

local function customFolder()
	return ServerStorage:FindFirstChild("ArenaIdeeModelli")
end

-- prepara un modello preso da fuori: Root nell'origine (centro della base), tutto saldato
local function adopt(src, height)
	local model = src:Clone()
	local parts = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			parts[#parts + 1] = d
		elseif d:IsA("LuaSourceContainer") or d:IsA("Sound") or d:IsA("Humanoid") then
			d:Destroy() -- niente script (nemmeno ModuleScript), suoni o Humanoid da modelli presi da fuori
		end
	end
	if #parts == 0 then
		return nil
	end
	local cf, size = model:GetBoundingBox()
	local base = cf.Position - Vector3.new(0, size.Y / 2, 0)
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(0.2, 0.2, 0.2)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CFrame = CFrame.new(base)
	root.Parent = model
	for i = 1, #parts do
		local p = parts[i]
		p.Anchored = false
		p.CanCollide = false
		p.CanQuery = false
		p.Massless = true
		local w = Instance.new("WeldConstraint")
		w.Part0 = root
		w.Part1 = p
		w.Parent = p
	end
	model.PrimaryPart = root
	model:SetAttribute("External", true)
	-- attributo "Yaw" (gradi) sul modello originale: lo gira se il davanti non guarda verso -Z
	local yaw = src:GetAttribute("Yaw")
	if type(yaw) == "number" and yaw ~= 0 then
		model:PivotTo(CFrame.Angles(0, math.rad(yaw), 0))
		root.CFrame = CFrame.new(root.Position)
	end
	model:PivotTo(CFrame.new())
	local scale = height / math.max(0.2, size.Y)
	if math.abs(scale - 1) > 0.01 then
		pcall(function()
			model:ScaleTo(scale)
		end)
	end
	return model
end

-- un blocco di riserva se la ricetta manca
local function fallback(colors, height)
	local model = Instance.new("Model")
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(0.2, 0.2, 0.2)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.Parent = model
	local box = Instance.new("Part")
	box.Name = "Body"
	box.Size = Vector3.new(height * 0.6, height, height * 0.6)
	box.Color = colors[1]
	box.Anchored = false
	box.CanCollide = false
	box.Massless = true
	box.CFrame = CFrame.new(0, height / 2, 0)
	box.Parent = model
	local w = Instance.new("Weld")
	w.Part0 = root
	w.Part1 = box
	w.C0 = CFrame.new(0, height / 2, 0)
	w.Parent = box
	model.PrimaryPart = root
	return model
end

--[[
	Models.make(item, opts) -> model
	  opts.scale   moltiplica la grandezza dell'oggetto
	  opts.height  altezza voluta (studs): ignora item.size
	  opts.transp  trasparenza in piu'
]]
function Models.make(item, opts)
	opts = opts or {}
	local height = opts.height or (item.height * item.size * (opts.scale or 1))
	local scale = height / math.max(0.1, item.height)
	local model = nil

	local folder = customFolder()
	local src = folder and folder:FindFirstChild(item.id)
	if src and src:IsA("Model") then
		model = adopt(src, height)
	end
	if not model then
		local mat = nil
		if item.mat then
			local ok, m = pcall(function()
				return Enum.Material[item.mat]
			end)
			if ok then
				mat = m
			end
		end
		local transp = opts.transp or 0
		if item.ghost then
			transp = math.max(transp, 0.45)
		end
		model = G.Kit.build(item.model, item.variant, item.colors, scale, { mat = mat, transp = transp > 0 and transp or nil, shadows = height < 20 })
	end
	if not model then
		model = fallback(item.colors, height)
	end
	model.Name = item.id
	model:SetAttribute("ItemId", item.id)
	model:SetAttribute("Kind", item.kind)
	model:SetAttribute("Height", height)
	if item.glow and model.PrimaryPart then
		local l = Instance.new("PointLight")
		l.Color = item.colors[1]
		l.Range = math.clamp(height * 2, 8, 40)
		l.Brightness = 1.6
		l.Parent = model.PrimaryPart
	end
	return model
end

-- un punto segnato dalla ricetta (Tip, Muzzle, Seat, Head, Hand): CFrame nello spazio del modello
function Models.mark(model, name)
	local root = model.PrimaryPart
	if not root then
		return nil
	end
	local a = root:FindFirstChild(name)
	if a and a:IsA("Attachment") then
		return a.CFrame
	end
	return nil
end

-- sposta tutto il modello (Root ancorata: il resto segue con le saldature)
function Models.place(model, cf)
	if model.PrimaryPart then
		model.PrimaryPart.CFrame = cf
	else
		model:PivotTo(cf)
	end
end

-- rende solide (collisioni) le parti di un modello: per muri, rampe, strutture
function Models.solid(model, on)
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "Root" and d.Name ~= "Fx" and d.Transparency < 0.9 then
			d.CanCollide = on
			d.CanQuery = on
		end
	end
end

-- frantuma un modello: le parti volano via e spariscono
function Models.shatter(model, center, power)
	local Debris = game:GetService("Debris")
	power = power or 40
	local parts = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "Root" and d.Transparency < 0.95 then
			parts[#parts + 1] = d
		end
	end
	local limit = math.min(#parts, 40)
	for i = 1, #parts do
		local p = parts[i]
		if i <= limit then
			for _, j in ipairs(p:GetChildren()) do
				if j:IsA("JointInstance") or j:IsA("WeldConstraint") then
					j:Destroy()
				end
			end
			p.Parent = G.Folders.Effects
			p.Anchored = false
			p.CanCollide = true
			p.CanQuery = false
			p.Massless = false
			local dir = p.Position - center
			if dir.Magnitude < 0.1 then
				dir = Vector3.new(0, 1, 0)
			end
			p.AssemblyLinearVelocity = dir.Unit * power * (0.5 + math.random()) + Vector3.new(0, power * 0.8, 0)
			p.AssemblyAngularVelocity = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 12
			Debris:AddItem(p, 2.5 + math.random() * 1.5)
		end
	end
	model:Destroy()
end

return Models
