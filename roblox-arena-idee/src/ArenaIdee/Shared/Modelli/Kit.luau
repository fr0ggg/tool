--[[
	KIT dei modelli: costruisce un Model di Part a partire da una ricetta.

	  local model = Kit.build("house", "villa", { Color3..., Color3..., Color3... }, 1.5)

	Una ricetta e' una funzione  function(k, p)  dentro uno dei moduli di questa cartella (Armi, Oggetti1, Grandi...).
	  p.v   variante scelta (stringa, "" se nessuna)
	  p.s   scala (la ricetta disegna sempre a grandezza naturale: la scala la applica il kit)
	k ha questi metodi (misure in studs a grandezza naturale, posizioni relative al Root):
	  k:box(size, pos, rot, color, mat, transp)    blocco          size = {x,y,z}  pos = {x,y,z}
	  k:ball(diam, pos, color, mat, transp)        sfera
	  k:cyl(len, diam, pos, rot, color, mat, transp) cilindro: l'asse e' Y (in piedi) se rot = nil
	  k:wedge(size, pos, rot, color, mat, transp)  cuneo: sale da -Z (basso) a +Z (alto)
	  k:cwedge(size, pos, rot, color, mat, transp) cuneo d'angolo
	  k:at(pos, rot)                               un "sotto-kit" spostato/ruotato: utile per zampe, ali, rami
	  k:joint(name, pos, rot)                      come at, ma i pezzi si possono muovere (Motor6D): nomi
	                                               utili LegFL LegFR LegBL LegBR LegL LegR ArmL ArmR WingL WingR
	                                               Tail Head Jaw (il motore anima quelli che trova)
	  k:mark(name, pos, rot)                       punto speciale: Tip (punta), Muzzle (bocca di fuoco),
	                                               Seat (sella), Head (testa), Hand (mano libera)
	  k:light(pos, color, range, brightness)       luce
	  k:fire(pos, size, color)  k:smoke(pos, size, color)  k:sparkles(pos, color)
	  rot = {gradi X, gradi Y, gradi Z} (come CFrame.Angles) oppure nil
	  color = 1, 2, 3 (i colori dell'oggetto), un nome di Shared/Colori ("nero", "vetro", "pelle"...),
	          oppure un Color3
	  mat   = nome di un materiale Roblox ("Wood", "Metal", "Neon", "Glass", "Brick", "Fabric"...), nil = SmoothPlastic
	  transp = trasparenza (0..1), nil = 0
	Ogni metodo ritorna la Part creata (si puo' rinominare o ritoccare).
]]

local Colori = require(script.Parent.Parent.Colori)

local Kit = {}

local recipes = nil
local function loadRecipes()
	if recipes then
		return recipes
	end
	recipes = {}
	-- tutti i moduli di questa cartella tranne Kit ed Elenco, in ordine alfabetico
	local modules = script.Parent:GetChildren()
	table.sort(modules, function(a, b)
		return a.Name < b.Name
	end)
	for i = 1, #modules do
		local m = modules[i]
		if m:IsA("ModuleScript") and m ~= script and m.Name ~= "Elenco" then
			local ok, list = pcall(require, m)
			if ok and type(list) == "table" then
				for name, fn in pairs(list) do
					if type(fn) == "function" then
						recipes[name] = fn
					end
				end
			else
				warn("[ArenaIdee] modelli '" .. m.Name .. "' non si caricano: " .. tostring(list))
			end
		end
	end
	return recipes
end

function Kit.has(name)
	return loadRecipes()[name] ~= nil
end

function Kit.names()
	local out = {}
	for name, _ in pairs(loadRecipes()) do
		out[#out + 1] = name
	end
	table.sort(out)
	return out
end

-- "rosso" / "#ff0000" / Color3 -> Color3
function Kit.color(c, fallback)
	if typeof(c) == "Color3" then
		return c
	end
	if type(c) == "string" then
		local hex = string.match(c, "^#(%x%x%x%x%x%x)$")
		if hex then
			return Color3.fromRGB(tonumber(string.sub(hex, 1, 2), 16), tonumber(string.sub(hex, 3, 4), 16), tonumber(string.sub(hex, 5, 6), 16))
		end
		local rgb = Colori[c]
		if rgb then
			return Color3.fromRGB(rgb[1], rgb[2], rgb[3])
		end
	end
	return fallback or Color3.fromRGB(160, 160, 160)
end

-- "rosso,oro" -> { Color3, Color3, Color3 } (sempre tre colori)
function Kit.palette(c)
	local list = {}
	if type(c) == "string" then
		for name in string.gmatch(c, "[^,]+") do
			list[#list + 1] = Kit.color(string.match(name, "^%s*(.-)%s*$"))
		end
	elseif type(c) == "table" then
		for i = 1, #c do
			list[i] = Kit.color(c[i])
		end
	end
	if not list[1] then
		list[1] = Color3.fromRGB(170, 170, 175)
	end
	if not list[2] then
		list[2] = list[1]:Lerp(Color3.new(0, 0, 0), 0.35)
	end
	if not list[3] then
		list[3] = list[1]:Lerp(Color3.new(1, 1, 1), 0.45)
	end
	return list
end

local function toCF(pos, rot, scale)
	local cf = CFrame.new((pos and pos[1] or 0) * scale, (pos and pos[2] or 0) * scale, (pos and pos[3] or 0) * scale)
	if rot then
		cf = cf * CFrame.Angles(math.rad(rot[1] or 0), math.rad(rot[2] or 0), math.rad(rot[3] or 0))
	end
	return cf
end

local MATERIALS = {}
local function material(name)
	if name == nil then
		return Enum.Material.SmoothPlastic
	end
	local m = MATERIALS[name]
	if m == nil then
		local ok, item = pcall(function()
			return Enum.Material[name]
		end)
		if ok and item then
			m = item
		else
			m = Enum.Material.SmoothPlastic
		end
		MATERIALS[name] = m
	end
	return m
end

-- crea un kit che disegna nel sistema di riferimento "frame" (CFrame relativo a base, in studs gia' scalati)
local function newKit(state, base, frame)
	local k = {}

	local function attach(part, rel)
		part.Anchored = false
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Massless = true
		part.CastShadow = state.shadows
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.CFrame = base.CFrame * rel
		local w = Instance.new("Weld")
		w.Part0 = base
		w.Part1 = part
		w.C0 = rel
		w.Parent = part
		part.Parent = state.model
		state.count = state.count + 1
		return part
	end

	local function colorOf(c)
		if type(c) == "number" then
			return state.colors[c] or state.colors[1]
		end
		if c == nil then
			return state.colors[1]
		end
		return Kit.color(c, state.colors[1])
	end

	local function style(part, color, mat, transp)
		part.Color = colorOf(color)
		part.Material = material(mat)
		if state.forceMat and mat ~= "Neon" and mat ~= "Glass" then
			part.Material = state.forceMat
		end
		part.Transparency = math.max(transp or 0, state.transp or 0)
		if mat == "Glass" and part.Transparency == 0 then
			part.Transparency = 0.35
		end
	end

	local function vec(size, minimum)
		local s = state.scale
		return Vector3.new(math.max(size[1] * s, minimum), math.max(size[2] * s, minimum), math.max(size[3] * s, minimum))
	end

	function k:box(size, pos, rot, color, mat, transp)
		local p = Instance.new("Part")
		p.Size = vec(size, 0.05)
		style(p, color, mat, transp)
		return attach(p, frame * toCF(pos, rot, state.scale))
	end

	function k:ball(diam, pos, color, mat, transp)
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Ball
		p.Size = vec({ diam, diam, diam }, 0.05)
		style(p, color, mat, transp)
		return attach(p, frame * toCF(pos, nil, state.scale))
	end

	function k:cyl(len, diam, pos, rot, color, mat, transp)
		local p = Instance.new("Part")
		p.Shape = Enum.PartType.Cylinder
		p.Size = vec({ len, diam, diam }, 0.05)
		style(p, color, mat, transp)
		-- il cilindro di Roblox ha l'asse su X: lo mettiamo in piedi (asse Y)
		return attach(p, frame * toCF(pos, rot, state.scale) * CFrame.Angles(0, 0, math.rad(90)))
	end

	function k:wedge(size, pos, rot, color, mat, transp)
		local p = Instance.new("WedgePart")
		p.Size = vec(size, 0.05)
		style(p, color, mat, transp)
		return attach(p, frame * toCF(pos, rot, state.scale))
	end

	function k:cwedge(size, pos, rot, color, mat, transp)
		local p = Instance.new("CornerWedgePart")
		p.Size = vec(size, 0.05)
		style(p, color, mat, transp)
		return attach(p, frame * toCF(pos, rot, state.scale))
	end

	function k:at(pos, rot)
		return newKit(state, base, frame * toCF(pos, rot, state.scale))
	end

	function k:joint(name, pos, rot)
		local rel = frame * toCF(pos, rot, state.scale)
		local j = Instance.new("Part")
		j.Name = "Joint_" .. name
		j.Size = Vector3.new(0.1, 0.1, 0.1)
		j.Transparency = 1
		j.Anchored = false
		j.CanCollide = false
		j.CanTouch = false
		j.CanQuery = false
		j.Massless = true
		j.CFrame = base.CFrame * rel
		local m = Instance.new("Motor6D")
		m.Name = name
		m.Part0 = base
		m.Part1 = j
		m.C0 = rel
		m.Parent = j
		j.Parent = state.model
		return newKit(state, j, CFrame.new())
	end

	function k:mark(name, pos, rot)
		local a = Instance.new("Attachment")
		a.Name = name
		a.CFrame = (base == state.root and CFrame.new() or state.root.CFrame:ToObjectSpace(base.CFrame)) * frame * toCF(pos, rot, state.scale)
		a.Parent = state.root
		return a
	end

	-- un pezzo invisibile dove appendere luci ed effetti
	local function holder(pos)
		local p = Instance.new("Part")
		p.Name = "Fx"
		p.Size = Vector3.new(0.2, 0.2, 0.2)
		p.Transparency = 1
		return attach(p, frame * toCF(pos, nil, state.scale))
	end

	function k:light(pos, color, range, brightness)
		local h = holder(pos)
		local l = Instance.new("PointLight")
		l.Color = colorOf(color)
		l.Range = math.min(60, (range or 10) * state.scale)
		l.Brightness = brightness or 1.5
		l.Parent = h
		return l
	end

	function k:fire(pos, size, color)
		local h = holder(pos)
		local f = Instance.new("Fire")
		f.Size = math.max(2, (size or 3) * state.scale)
		f.Heat = 8
		if color then
			f.Color = colorOf(color)
			f.SecondaryColor = colorOf(color):Lerp(Color3.new(1, 1, 1), 0.5)
		end
		f.Parent = h
		return f
	end

	function k:smoke(pos, size, color)
		local h = holder(pos)
		local s = Instance.new("Smoke")
		s.Size = math.max(0.5, (size or 2) * state.scale)
		s.RiseVelocity = 3
		s.Opacity = 0.25
		if color then
			s.Color = colorOf(color)
		end
		s.Parent = h
		return s
	end

	function k:sparkles(pos, color)
		local h = holder(pos)
		local s = Instance.new("Sparkles")
		s.SparkleColor = colorOf(color)
		s.Parent = h
		return s
	end

	return k
end

--[[
	Costruisce il modello.
	  name     ricetta (vedi Elenco)
	  variant  variante ("" o nil = la prima)
	  colors   stringa "rosso,oro" o tabella di Color3
	  scale    grandezza (1 = naturale)
	  opts     { mat = Enum.Material (forza un materiale), transp = 0..1, shadows = bool }
	Ritorna il Model (PrimaryPart = Root, nell'origine) oppure nil se la ricetta non c'e'.
]]
function Kit.build(name, variant, colors, scale, opts)
	local list = loadRecipes()
	local fn = list[name]
	if not fn then
		return nil
	end
	opts = opts or {}
	local model = Instance.new("Model")
	model.Name = name
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(0.2, 0.2, 0.2)
	root.Transparency = 1
	root.Anchored = true
	root.CanCollide = false
	root.CanTouch = false
	root.CanQuery = false
	root.CFrame = CFrame.new()
	root.Parent = model
	model.PrimaryPart = root
	local state = {
		model = model,
		root = root,
		colors = Kit.palette(colors),
		scale = scale or 1,
		forceMat = opts.mat,
		transp = opts.transp,
		shadows = opts.shadows ~= false,
		count = 0,
	}
	local k = newKit(state, root, CFrame.new())
	local ok, err = pcall(fn, k, { v = variant or "", s = scale or 1 })
	if not ok then
		warn("[ArenaIdee] la ricetta '" .. name .. "' ha dato errore: " .. tostring(err))
	end
	if state.count == 0 then
		-- ricetta vuota o rotta: almeno un blocco, per non avere oggetti invisibili
		k:box({ 1.5, 1.5, 1.5 }, { 0, 0.75, 0 }, nil, 1, nil)
	end
	return model
end

return Kit
