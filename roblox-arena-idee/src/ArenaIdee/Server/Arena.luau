--[[
	ARENA: l'isola del combattimento e la lobby sospesa, fatte con parti semplici.

	Regola d'oro (niente z-fighting): nessuna faccia di due parti visibili sta sullo stesso piano
	sovrapposta a un'altra. Tutto quello che si appoggia sopra un'altra parte e' "affondato"
	di qualche decimo, e le cime hanno altezze diverse. Il simulatore lo controlla (pvp.js --map).

	L'arena sta a Config.ArenaY (40) sopra la Baseplate, che viene nascosta: niente pavimenti
	complanari con la mappa di partenza di Studio.

	G.Map dopo build():
	  center (Vector3, sul pavimento), floorY, radius
	  spawns { CFrame }    piattaforme di partenza nell'arena
	  lobbySpawn CFrame    punto della lobby
	  podium { CFrame x3 } 1o, 2o, 3o posto (in lobby)
]]

local Lighting = game:GetService("Lighting")

local Arena = {}
local G

local function rng(seed)
	local s = seed
	return function(a, b)
		s = (s * 1103515245 + 12345) % 2147483648
		local r = s / 2147483648
		if a then
			return a + r * (b - a)
		end
		return r
	end
end

local function part(props, parent)
	local p = Instance.new(props.Class or "Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = true
	for k, v in pairs(props) do
		if k ~= "Class" then
			p[k] = v
		end
	end
	p.Parent = parent
	return p
end

-- cilindro verticale: centro della faccia di sopra in "top", diametro, altezza
local function disc(parent, name, top, diameter, height, color, mat)
	return part({
		Name = name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(height, diameter, diameter),
		CFrame = CFrame.new(top - Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = mat or Enum.Material.SmoothPlastic,
	}, parent)
end

-- roccia low poly: 3 blocchi ruotati a caso (facce mai parallele tra loro)
local function rock(parent, pos, size, color, r)
	local m = Instance.new("Model")
	m.Name = "Roccia"
	for i = 1, 3 do
		local s = size * (1 - (i - 1) * 0.22)
		part({
			Name = "Pietra",
			Size = Vector3.new(s * r(0.9, 1.3), s * r(0.6, 0.9), s * r(0.8, 1.2)),
			CFrame = CFrame.new(pos + Vector3.new(r(-0.25, 0.25) * size, s * 0.2 + (i - 1) * size * 0.18, r(-0.25, 0.25) * size))
				* CFrame.Angles(r(-0.5, 0.5), r(0, 6.28), r(-0.5, 0.5)),
			Color = color:Lerp(Color3.new(1, 1, 1), (i - 1) * 0.06),
			Material = Enum.Material.SmoothPlastic,
		}, m)
	end
	m.Parent = parent
	return m
end

-- albero low poly: tronco + chioma di sfere/blocchi ruotati
local function tree(parent, pos, h, leaf, r)
	local m = Instance.new("Model")
	m.Name = "Albero"
	part({
		Name = "Tronco",
		Size = Vector3.new(h * 0.16, h * 0.55, h * 0.16),
		CFrame = CFrame.new(pos + Vector3.new(0, h * 0.27 - 0.3, 0)) * CFrame.Angles(0, r(0, 6.28), 0),
		Color = Color3.fromRGB(120, 82, 54),
		Material = Enum.Material.SmoothPlastic,
	}, m)
	for i = 1, 3 do
		local s = h * (0.62 - i * 0.1)
		part({
			Name = "Chioma",
			Size = Vector3.new(s, s * 0.8, s),
			CFrame = CFrame.new(pos + Vector3.new(r(-0.6, 0.6), h * (0.5 + i * 0.16), r(-0.6, 0.6)))
				* CFrame.Angles(r(-0.4, 0.4), r(0, 6.28), r(-0.4, 0.4)),
			Color = leaf:Lerp(Color3.fromRGB(255, 255, 210), (i - 1) * 0.08),
			Material = Enum.Material.SmoothPlastic,
		}, m)
	end
	m.Parent = parent
	return m
end

-- isola sospesa: piano di sopra + due coni di roccia sotto (cilindri sempre piu' stretti)
local function island(parent, name, top, diameter, grass, rockColor)
	local m = Instance.new("Model")
	m.Name = name
	disc(m, "Prato", top, diameter, 8, grass, Enum.Material.Grass)
	disc(m, "Roccia1", top - Vector3.new(0, 7, 0), diameter * 0.92, 16, rockColor, Enum.Material.Rock)
	disc(m, "Roccia2", top - Vector3.new(0, 21, 0), diameter * 0.62, 20, rockColor:Lerp(Color3.new(0, 0, 0), 0.15), Enum.Material.Rock)
	disc(m, "Roccia3", top - Vector3.new(0, 38, 0), diameter * 0.3, 18, rockColor:Lerp(Color3.new(0, 0, 0), 0.3), Enum.Material.Rock)
	m.Parent = parent
	return m
end

local function hideStarterMap()
	local cfg = G.Config
	for _, d in ipairs(workspace:GetChildren()) do
		if cfg.HideBaseplate and d:IsA("BasePart") and (d.Name == "Baseplate" or d.Name == "Base") then
			d.Transparency = 1
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			for _, t in ipairs(d:GetChildren()) do
				if t:IsA("Texture") or t:IsA("Decal") then
					t.Transparency = 1
				end
			end
		end
		if d:IsA("SpawnLocation") then
			d.Enabled = false
			d.Transparency = 1
			d.CanCollide = false
			d.CanQuery = false
			for _, t in ipairs(d:GetChildren()) do
				if t:IsA("Decal") then
					t.Transparency = 1
				end
			end
		end
	end
end

local function setLighting()
	if not G.Config.Lighting then
		return
	end
	Lighting.ClockTime = 14.5
	Lighting.Brightness = 2.4
	Lighting.Ambient = Color3.fromRGB(90, 90, 110)
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 170)
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.6
	local function ensure(class, name)
		local x = Lighting:FindFirstChild(name)
		if not x then
			x = Instance.new(class)
			x.Name = name
			x.Parent = Lighting
		end
		return x
	end
	local atm = ensure("Atmosphere", "ArenaIdeeAtmosfera")
	atm.Density = 0.28
	atm.Offset = 0.1
	atm.Color = Color3.fromRGB(190, 215, 255)
	atm.Decay = Color3.fromRGB(110, 130, 190)
	atm.Glare = 0.3
	atm.Haze = 1.2
	local cc = ensure("ColorCorrectionEffect", "ArenaIdeeColori")
	cc.Saturation = 0.18
	cc.Contrast = 0.08
	cc.Brightness = 0.02
	local bloom = ensure("BloomEffect", "ArenaIdeeBagliore")
	bloom.Intensity = 0.7
	bloom.Size = 28
	bloom.Threshold = 1.4
	local rays = ensure("SunRaysEffect", "ArenaIdeeRaggi")
	rays.Intensity = 0.06
	rays.Spread = 0.6
end

local PAD_COLORS = {
	Color3.fromRGB(255, 92, 92), Color3.fromRGB(92, 170, 255), Color3.fromRGB(255, 210, 80), Color3.fromRGB(120, 230, 120),
	Color3.fromRGB(200, 120, 255), Color3.fromRGB(255, 150, 70), Color3.fromRGB(80, 230, 220), Color3.fromRGB(255, 120, 200),
}
Arena.PlayerColors = PAD_COLORS

function Arena.build(g)
	G = g
	local cfg = G.Config
	local Y = cfg.ArenaY
	local R = cfg.ArenaRadius
	local center = Vector3.new(0, Y, 0)
	local map = {
		center = center,
		floorY = Y,
		radius = R,
		spawns = {},
		podium = {},
	}
	G.Map = map
	G.floorY = Y
	hideStarterMap()
	setLighting()

	-- lobby e arena esistono gia' (per esempio dopo un riavvio dello script)
	local old = workspace:FindFirstChild("ArenaIdeeMappa")
	if old then
		old:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "ArenaIdeeMappa"
	folder.Parent = workspace
	map.folder = folder
	local r = rng(20261208)

	if not cfg.BuildArena then
		-- mappa tua: punti di partenza = parti che si chiamano ArenaSpawn
		for _, d in ipairs(workspace:GetDescendants()) do
			if d:IsA("BasePart") and d.Name == "ArenaSpawn" then
				map.spawns[#map.spawns + 1] = d.CFrame + Vector3.new(0, 3, 0)
			end
		end
		map.lobbySpawn = CFrame.new(cfg.LobbyPos + Vector3.new(0, 3, 0))
		map.podium = { map.lobbySpawn, map.lobbySpawn, map.lobbySpawn }
		return
	end

	-----------------------------------------------------------------
	-- ARENA: isola principale a piu' livelli
	-----------------------------------------------------------------
	local arena = Instance.new("Model")
	arena.Name = "Arena"
	arena.Parent = folder
	local GRASS = Color3.fromRGB(116, 196, 92)
	local ROCK = Color3.fromRGB(138, 112, 92)
	island(arena, "Isola", center, R * 2, GRASS, ROCK)

	-- palco centrale con il cristallo delle idee
	disc(arena, "Palco", center + Vector3.new(0, 2, 0), 34, 5, Color3.fromRGB(226, 214, 190), Enum.Material.SmoothPlastic)
	disc(arena, "PalcoBordo", center + Vector3.new(0, 1.2, 0), 38, 4, Color3.fromRGB(180, 160, 135), Enum.Material.SmoothPlastic)
	local crystal = part({
		Name = "Cristallo",
		Size = Vector3.new(4, 14, 4),
		CFrame = CFrame.new(center + Vector3.new(0, 9.5, 0)) * CFrame.Angles(0, math.rad(45), math.rad(8)),
		Color = Color3.fromRGB(140, 220, 255),
		Material = Enum.Material.Neon,
		Transparency = 0.15,
	}, arena)
	local light = Instance.new("PointLight")
	light.Color = crystal.Color
	light.Range = 30
	light.Brightness = 2
	light.Parent = crystal
	for i = 1, 4 do
		local a = i * math.pi / 2 + math.rad(20)
		part({
			Name = "Scheggia",
			Size = Vector3.new(1.6, 5 + i, 1.6),
			CFrame = CFrame.new(center + Vector3.new(math.cos(a) * 5, 4 + i * 0.4, math.sin(a) * 5)) * CFrame.Angles(math.cos(a) * 0.4, a, math.sin(a) * 0.4),
			Color = Color3.fromRGB(190, 160, 255),
			Material = Enum.Material.Neon,
			Transparency = 0.2,
		}, arena)
	end

	-- quattro alture con rampe
	local hillColors = { Color3.fromRGB(150, 205, 110), Color3.fromRGB(135, 190, 100), Color3.fromRGB(160, 210, 120), Color3.fromRGB(128, 186, 98) }
	for i = 1, 4 do
		local a = math.rad(45 + (i - 1) * 90)
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local top = center + dir * 52 + Vector3.new(0, 6 + (i % 2) * 2, 0)
		local h = top.Y - Y + 3
		disc(arena, "Altura", top, 30, h, hillColors[i], Enum.Material.Grass)
		disc(arena, "AlturaRoccia", top - Vector3.new(0, 1.5, 0), 32, h - 2, ROCK, Enum.Material.Rock)
		-- rampa verso il centro
		local rise = top.Y - Y
		local len = rise * 2.6
		local inward = -dir
		local foot = top + inward * (15 + len / 2 - 1)
		part({
			Class = "WedgePart",
			Name = "Rampa",
			Size = Vector3.new(9, rise + 0.3, len),
			CFrame = CFrame.lookAt(Vector3.new(foot.X, Y + (rise + 0.3) / 2 - 0.3, foot.Z), Vector3.new(foot.X, Y + (rise + 0.3) / 2 - 0.3, foot.Z) + inward),
			Color = Color3.fromRGB(196, 170, 128),
			Material = Enum.Material.SmoothPlastic,
		}, arena)
		-- un albero sull'altura
		tree(arena, top + dir * 6 - Vector3.new(0, 0.3, 0), 14, Color3.fromRGB(70, 160, 80), r)
	end

	-- ripari: rocce e alberi sparsi (mai sui punti di partenza)
	local SPAWN_R = R * 0.8
	for i = 1, 14 do
		local a = r(0, 6.28)
		local d = r(24, R - 12)
		local pos = center + Vector3.new(math.cos(a) * d, -0.4, math.sin(a) * d)
		local nearSpawn = math.abs(d - SPAWN_R) < 10
		local nearHill = false
		for k = 1, 4 do
			local ha = math.rad(45 + (k - 1) * 90)
			if (Vector3.new(math.cos(ha), 0, math.sin(ha)) * 52 - Vector3.new(pos.X, 0, pos.Z)).Magnitude < 24 then
				nearHill = true
			end
		end
		if not nearSpawn and not nearHill then
			if i % 3 == 0 then
				tree(arena, pos, r(10, 16), Color3.fromRGB(80, 170, 90):Lerp(Color3.fromRGB(200, 220, 90), r(0, 0.4)), r)
			else
				rock(arena, pos, r(3, 6), ROCK:Lerp(Color3.fromRGB(170, 170, 180), r(0, 0.6)), r)
			end
		end
	end

	-- piattaforme di partenza
	for i = 1, 8 do
		local a = math.rad((i - 1) * 45 + 22.5)
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local pos = center + dir * SPAWN_R
		local pad = disc(arena, "Partenza", pos + Vector3.new(0, 0.35, 0), 9, 1, PAD_COLORS[i], Enum.Material.Neon)
		pad.Transparency = 0.25
		pad.CanCollide = false
		map.spawns[i] = CFrame.lookAt(pos + Vector3.new(0, 3.5, 0), center + Vector3.new(0, 3.5, 0))
	end

	-- isolette lontane (solo panorama)
	for i = 1, 7 do
		local a = r(0, 6.28)
		local d = r(170, 260)
		island(folder, "Isoletta", center + Vector3.new(math.cos(a) * d, r(-30, 50), math.sin(a) * d), r(18, 40), GRASS:Lerp(Color3.fromRGB(240, 230, 120), r(0, 0.3)), ROCK)
	end

	-----------------------------------------------------------------
	-- LOBBY sospesa (con podio)
	-----------------------------------------------------------------
	local lobby = Instance.new("Model")
	lobby.Name = "Lobby"
	lobby.Parent = folder
	local L = cfg.LobbyPos
	island(lobby, "IsolaLobby", L, 76, Color3.fromRGB(128, 206, 110), ROCK)
	disc(lobby, "Piazza", L + Vector3.new(0, 0.6, 0), 40, 2, Color3.fromRGB(236, 226, 205), Enum.Material.SmoothPlastic)
	local spawn = part({
		Class = "SpawnLocation",
		Name = "PartenzaLobby",
		Size = Vector3.new(10, 1, 10),
		CFrame = CFrame.new(L + Vector3.new(0, 0.95, 12)),
		Color = Color3.fromRGB(255, 220, 120),
		Material = Enum.Material.Neon,
		Transparency = 0.35,
		CanCollide = false,
	}, lobby)
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Enabled = true
	map.lobbySpawn = CFrame.new(L + Vector3.new(0, 4, 12))
	-- podio: 2o a sinistra, 1o al centro, 3o a destra (cime ad altezze diverse)
	local podium = { { 0, 4.5, Color3.fromRGB(255, 205, 60) }, { -7, 3.2, Color3.fromRGB(200, 205, 215) }, { 7, 2.2, Color3.fromRGB(215, 140, 80) } }
	for i = 1, 3 do
		local px, ph, pc = podium[i][1], podium[i][2], podium[i][3]
		local base = L + Vector3.new(px, 0.6, -8)
		part({
			Name = "Podio" .. i,
			Size = Vector3.new(6, ph, 6),
			CFrame = CFrame.new(base + Vector3.new(0, ph / 2 - 0.3, 0)),
			Color = pc,
			Material = Enum.Material.SmoothPlastic,
		}, lobby)
		map.podium[i] = CFrame.lookAt(base + Vector3.new(0, ph + 2.7, 0), base + Vector3.new(0, ph + 2.7, 10))
	end
	-- staccionata con buchi tra un pezzo e l'altro (le cime non si toccano)
	for i = 1, 16 do
		local a = (i - 1) / 16 * math.pi * 2
		local p = L + Vector3.new(math.cos(a) * 35, 1.4, math.sin(a) * 35)
		part({
			Name = "Staccionata",
			Size = Vector3.new(10.5, 3, 1),
			CFrame = CFrame.lookAt(p, p + Vector3.new(math.cos(a), 0, math.sin(a))),
			Color = Color3.fromRGB(170, 120, 80),
			Material = Enum.Material.SmoothPlastic,
		}, lobby)
	end
	for i = 1, 5 do
		local a = r(0, 6.28)
		tree(lobby, L + Vector3.new(math.cos(a) * 28, -0.3, math.sin(a) * 28), r(9, 13), Color3.fromRGB(90, 180, 100), r)
	end

	-- tutte le parti della mappa: niente "tocco" inutile
	for _, d in ipairs(folder:GetDescendants()) do
		if d:IsA("BasePart") and not d:IsA("SpawnLocation") then
			d.CanTouch = false
		end
	end
end

-- punto di partenza piu' lontano dai nemici vivi
function Arena.farthestSpawn(fromList)
	local map = G.Map
	local best, bestD = nil, -1
	for i = 1, #map.spawns do
		local cf = map.spawns[i]
		local dmin = math.huge
		for j = 1, #fromList do
			local d = (fromList[j] - cf.Position).Magnitude
			if d < dmin then
				dmin = d
			end
		end
		dmin = dmin + math.random() * 4
		if dmin > bestD then
			best, bestD = cf, dmin
		end
	end
	return best or CFrame.new(map.center + Vector3.new(0, 4, 0))
end

return Arena
