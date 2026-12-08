--[[
	ARENA: pavimento, bordi e qualche albero/roccia da usare come riparo.
	Si crea solo con Config.BuildArena = true (spegnilo se hai gia' una mappa tua: il gioco
	funziona su qualsiasi terreno).
]]

local Arena = {}

function Arena.build(G)
	local cfg = G.Config
	if not cfg.BuildArena then
		return
	end
	if workspace:FindFirstChild("ArenaIdeeMappa") then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "ArenaIdeeMappa"
	folder.Parent = workspace
	local size = cfg.ArenaSize
	local c = cfg.ArenaCenter

	local floor = Instance.new("Part")
	floor.Name = "Pavimento"
	floor.Anchored = true
	floor.Size = Vector3.new(size, 4, size)
	floor.CFrame = CFrame.new(c - Vector3.new(0, 2, 0))
	floor.Material = Enum.Material.Grass
	floor.Color = Color3.fromRGB(96, 156, 74)
	floor.TopSurface = Enum.SurfaceType.Smooth
	floor.Parent = folder

	-- anello centrale
	local ring = Instance.new("Part")
	ring.Name = "Centro"
	ring.Anchored = true
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.2, 40, 40)
	ring.CFrame = CFrame.new(c + Vector3.new(0, 0.05, 0)) * CFrame.Angles(0, 0, math.rad(90))
	ring.Material = Enum.Material.Slate
	ring.Color = Color3.fromRGB(150, 140, 120)
	ring.CanCollide = false
	ring.Parent = folder

	-- bordi
	for i = 0, 3 do
		local wall = Instance.new("Part")
		wall.Name = "Bordo"
		wall.Anchored = true
		wall.Size = Vector3.new(size + 8, 8, 4)
		local a = i * math.pi / 2
		local dir = Vector3.new(math.sin(a), 0, math.cos(a))
		wall.CFrame = CFrame.lookAt(c + dir * (size / 2 + 2) + Vector3.new(0, 4, 0), c + Vector3.new(0, 4, 0))
		wall.Material = Enum.Material.Cobblestone
		wall.Color = Color3.fromRGB(120, 115, 110)
		wall.Parent = folder
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Partenza"
	spawn.Anchored = true
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.CFrame = CFrame.new(c + Vector3.new(0, 0.5, 0))
	spawn.Material = Enum.Material.Neon
	spawn.Color = Color3.fromRGB(255, 220, 120)
	spawn.Transparency = 0.4
	spawn.CanCollide = false
	spawn.Duration = 3
	spawn.Parent = folder

	-- alberi e rocce (modelli del kit), lontani dal centro
	local props = { { "tree", "oak" }, { "tree", "pine" }, { "boulder", "boulder" }, { "tree", "birch" }, { "bush", "" } }
	local colors = { tree = "legno,foglia", boulder = "pietra,pietra_scura", bush = "foglia,foglia_scura" }
	local seed = 7
	local function rnd()
		seed = (seed * 1103515245 + 12345) % 2147483648
		return seed / 2147483648
	end
	for i = 1, 18 do
		local pr = props[(i % #props) + 1]
		local a = rnd() * math.pi * 2
		local d = 40 + rnd() * (size * 0.38 - 40)
		local pos = c + Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
		local ok, model = pcall(G.Kit.build, pr[1], pr[2], colors[pr[1]], 1 + rnd() * 0.6)
		if ok and model then
			model.Name = "Decoro"
			model:PivotTo(CFrame.new(pos) * CFrame.Angles(0, rnd() * 6.28, 0))
			for _, d2 in ipairs(model:GetDescendants()) do
				if d2:IsA("BasePart") and d2.Transparency < 0.9 then
					d2.CanCollide = true
					d2.CanQuery = true
				end
			end
			model.Parent = folder
		end
	end
end

return Arena
