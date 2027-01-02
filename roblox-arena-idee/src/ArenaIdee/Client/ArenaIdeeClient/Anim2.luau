--[[
	ANIM2 (client): le parti dei modelli si muovono davvero.
	  1) Modelli veri (Toolbox, attributo "External"): cerca le parti per nome (ali, ruote, eliche, gambe,
	     braccia, coda, testa, bocca, pinne, orecchie, antenne, sportelli), mette al posto della saldatura
	     un'articolazione nel punto giusto (attacco dell'ala, cima della gamba, centro della ruota) e le anima:
	     ali che sbattono, ruote che girano con la velocita', eliche, gambe che camminano, coda che scodinzola.
	  2) Mosse (attributi "Act" e "ActT" messi dal server, Server/Behaviors): una posa per ogni tipo di mossa
	     (attack, cast, roar, slam, guard, spin) su queste parti e sulle articolazioni dei modelli del kit
	     (LegFL ... Jaw): bocca che si apre, ali spalancate, braccia alzate, colpo a terra.
	Solo sul client e solo vicino alla camera: il server non cambia (il modello resta un pezzo unico per lui).
]]

local RunService = game:GetService("RunService")

local Anim2 = {}

local rad, sin, abs = math.rad, math.sin, math.abs
local CF = CFrame.Angles

local rigs = {} -- model -> rig
local folders = {}

-- parole nei nomi delle parti -> tipo (prima le piu' precise)
local WORDS = {
	{ "propeller", "prop" }, { "elica", "prop" }, { "rotor", "prop" }, { "fan", "prop" },
	{ "wheel", "wheel" }, { "ruota", "wheel" }, { "tire", "wheel" }, { "tyre", "wheel" }, { "gomma", "wheel" },
	{ "wing", "wing" }, { "ala", "wing" }, { "ali", "wing" }, { "feather", "wing" },
	{ "fin", "fin" }, { "pinna", "fin" }, { "flipper", "fin" },
	{ "tail", "tail" }, { "coda", "tail" },
	{ "jaw", "jaw" }, { "mouth", "jaw" }, { "bocca", "jaw" }, { "mandib", "jaw" },
	{ "head", "head" }, { "testa", "head" }, { "skull", "head" },
	{ "arm", "arm" }, { "braccio", "arm" }, { "hand", "arm" }, { "mano", "arm" }, { "claw", "arm" }, { "artiglio", "arm" },
	{ "leg", "leg" }, { "gamba", "leg" }, { "zampa", "leg" }, { "foot", "leg" }, { "piede", "leg" }, { "paw", "leg" },
	{ "ear", "ear" }, { "orecchi", "ear" },
	{ "antenna", "antenna" }, { "tentacle", "tail" }, { "tentacol", "tail" },
	{ "door", "lid" }, { "lid", "lid" }, { "coperchio", "lid" }, { "sportell", "lid" }, { "hatch", "lid" },
}
local MAX_PARTS = 18

local function kindOf(name)
	local n = string.lower(name)
	-- "ali" e "ala" solo come parola intera (non dentro "metallic", "scala"...)
	for _, w in ipairs(WORDS) do
		local word, kind = w[1], w[2]
		if #word <= 3 then
			if n == word or string.find(n, "^" .. word .. "[%W_%d]") or string.find(n, "[%W_]" .. word .. "$") or string.find(n, "[%W_]" .. word .. "[%W_%d]") then
				return kind
			end
		elseif string.find(n, word, 1, true) then
			return kind
		end
	end
	return nil
end

-- mezza estensione della parte lungo gli assi del root
local function extent(rootCF, part)
	local r = rootCF:ToObjectSpace(part.CFrame)
	local s = part.Size * 0.5
	local x = abs(r.RightVector.X) * s.X + abs(r.UpVector.X) * s.Y + abs(-r.LookVector.X) * s.Z
	local y = abs(r.RightVector.Y) * s.X + abs(r.UpVector.Y) * s.Y + abs(-r.LookVector.Y) * s.Z
	local z = abs(r.RightVector.Z) * s.X + abs(r.UpVector.Z) * s.Y + abs(-r.LookVector.Z) * s.Z
	return Vector3.new(x, y, z), r.Position
end

local function rigExternal(model)
	local root = model.PrimaryPart or model:FindFirstChild("Root")
	if not root then
		return nil
	end
	local rootCF = root.CFrame
	local center = select(1, model:GetBoundingBox())
	local c = rootCF:PointToObjectSpace(center.Position)
	local list = {}
	for _, p in ipairs(model:GetDescendants()) do
		if #list >= MAX_PARTS then
			break
		end
		if p:IsA("BasePart") and p ~= root and p.Transparency < 0.95 then
			local kind = kindOf(p.Name) or (p.Parent and p.Parent ~= model and p.Parent:IsA("Model") and kindOf(p.Parent.Name))
			if kind then
				local ext, pos = extent(rootCF, p)
				local side = (pos.X - c.X) >= 0 and 1 or -1
				local front = (pos.Z - c.Z) <= 0 and 1 or -1
				local j = pos
				if kind == "wing" or kind == "fin" or kind == "ear" then
					j = Vector3.new(pos.X - side * ext.X, pos.Y, pos.Z) -- attacco verso il centro
				elseif kind == "leg" or kind == "arm" or kind == "antenna" then
					j = Vector3.new(pos.X, pos.Y + ext.Y, pos.Z) -- in cima
				elseif kind == "tail" then
					j = Vector3.new(pos.X, pos.Y, pos.Z - (pos.Z - c.Z >= 0 and 1 or -1) * ext.Z) -- dal lato del corpo
				elseif kind == "head" or kind == "jaw" then
					j = Vector3.new(pos.X, pos.Y - ext.Y * 0.6, pos.Z + ext.Z * 0.5) -- base, dietro
				elseif kind == "lid" then
					j = Vector3.new(pos.X - side * ext.X, pos.Y, pos.Z) -- cardine
				end
				-- elica: gira sull'asse piu' sottile
				local axis = "y"
				if kind == "prop" then
					if ext.Z < ext.X and ext.Z < ext.Y then
						axis = "z"
					elseif ext.X < ext.Y and ext.X < ext.Z then
						axis = "x"
					end
				end
				local J = rootCF * CFrame.new(j)
				local ok = pcall(function()
					for _, w in ipairs(p:GetChildren()) do
						if w:IsA("WeldConstraint") or w:IsA("Weld") then
							w.Enabled = false
						end
					end
					local m = Instance.new("Motor6D")
					m.Name = "Anim2"
					m.Part0 = root
					m.Part1 = p
					m.C0 = CFrame.new(j)
					m.C1 = p.CFrame:ToObjectSpace(J)
					m.Parent = p
					list[#list + 1] = { m = m, kind = kind, side = side, front = front, axis = axis, phase = math.random() * 6.28, spin = 0 }
				end)
				if not ok then
					break
				end
			end
		end
	end
	if #list == 0 then
		return nil
	end
	return { parts = list, ext = true, phase = math.random() * 6.28, walk = 0 }
end

-- articolazioni del kit: si aggiunge solo la posa della mossa (il resto lo fa Anim.luau)
local KIT = { LegFL = "leg", LegFR = "leg", LegBL = "leg", LegBR = "leg", LegL = "leg", LegR = "leg", ArmL = "arm", ArmR = "arm", WingL = "wing", WingR = "wing", Tail = "tail", Head = "head", Jaw = "jaw" }

local function rigKit(model)
	local list = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Motor6D") and KIT[d.Name] then
			local side = (string.sub(d.Name, -1) == "R" or d.Name == "LegFR" or d.Name == "LegBR") and 1 or -1
			list[#list + 1] = { m = d, kind = KIT[d.Name], side = side, front = 1, kit = true }
		end
	end
	if #list == 0 then
		return nil
	end
	return { parts = list, ext = false, phase = 0, walk = 0 }
end

local function add(model)
	if not model:IsA("Model") or rigs[model] then
		return
	end
	local rig
	if model:GetAttribute("External") then
		rig = rigExternal(model)
	else
		rig = rigKit(model)
	end
	if rig then
		rigs[model] = rig
		model:GetAttributeChangedSignal("ActT"):Connect(function()
			rig.act = model:GetAttribute("Act")
			rig.actT = os.clock()
		end)
	end
end

-- posa della mossa per una parte: k = 0..1 nel tempo della mossa
local function pose(kind, part, act, k)
	local s = sin(k * math.pi)
	local sd = part.side
	if act == "attack" then
		if kind == "head" then
			return CF(-rad(25) * s, 0, 0)
		elseif kind == "jaw" then
			return CF(rad(35) * s, 0, 0)
		elseif kind == "arm" then
			return CF(-rad(80) * s, 0, 0)
		elseif kind == "wing" or kind == "fin" then
			return CF(0, 0, -sd * rad(30) * s)
		elseif kind == "tail" then
			return CF(rad(20) * s, 0, 0)
		end
	elseif act == "cast" then
		if kind == "arm" then
			return CF(-rad(150) * s, 0, sd * rad(20) * s)
		elseif kind == "wing" or kind == "fin" then
			return CF(0, 0, sd * rad(55) * s)
		elseif kind == "head" then
			return CF(rad(18) * s, 0, 0)
		elseif kind == "lid" then
			return CF(0, -sd * rad(80) * s, 0)
		elseif kind == "antenna" or kind == "ear" then
			return CF(0, 0, sd * rad(25) * s)
		end
	elseif act == "roar" then
		if kind == "head" then
			return CF(rad(30) * s, 0, 0)
		elseif kind == "jaw" then
			return CF(rad(45) * s, 0, 0)
		elseif kind == "wing" then
			return CF(0, 0, sd * rad(70) * s)
		elseif kind == "arm" then
			return CF(0, 0, sd * rad(70) * s)
		elseif kind == "tail" then
			return CF(0, rad(35) * sin(k * 25), 0)
		end
	elseif act == "slam" then
		local up = k < 0.5 and sin(k * math.pi) or math.max(0, 1 - (k - 0.5) * 4)
		if kind == "arm" then
			return CF(-rad(160) * up, 0, 0)
		elseif kind == "leg" then
			return CF(rad(25) * up * sd, 0, 0)
		elseif kind == "wing" then
			return CF(0, 0, sd * rad(80) * up)
		elseif kind == "head" then
			return CF(-rad(20) * (1 - up) * s, 0, 0)
		end
	elseif act == "guard" then
		if kind == "arm" then
			return CF(-rad(70) * s, 0, -sd * rad(45) * s)
		elseif kind == "wing" or kind == "fin" then
			return CF(0, -sd * rad(60) * s, -sd * rad(20) * s)
		elseif kind == "head" then
			return CF(-rad(15) * s, 0, 0)
		elseif kind == "lid" then
			return CF(0, sd * rad(10) * s, 0)
		end
	elseif act == "spin" then
		if kind == "arm" or kind == "wing" then
			return CF(0, 0, sd * rad(80) * s)
		end
	end
	return nil
end

-- movimento da fermo/in cammino delle parti dei modelli veri
local function idle(part, now, dt, w, rig)
	local kind, sd = part.kind, part.side
	local p = rig.phase
	if kind == "wing" then
		return CF(0, 0, sd * rad(18 + 22 * w) * sin(now * (7 + 5 * w) + part.phase * 0.1))
	elseif kind == "fin" then
		return CF(0, sd * rad(15) * sin(now * 4 + part.phase), 0)
	elseif kind == "wheel" then
		part.spin = part.spin - dt * (w * 18)
		return CF(part.spin, 0, 0)
	elseif kind == "prop" then
		part.spin = part.spin + dt * (14 + 20 * w)
		if part.axis == "z" then
			return CF(0, 0, part.spin)
		elseif part.axis == "x" then
			return CF(part.spin, 0, 0)
		end
		return CF(0, part.spin, 0)
	elseif kind == "leg" then
		return CF(rad(30) * w * sin(p) * sd * part.front, 0, 0)
	elseif kind == "arm" then
		return CF(-rad(25) * w * sin(p) * sd + rad(4) * sin(now * 1.6 + part.phase), 0, 0)
	elseif kind == "tail" then
		return CF(0, rad(16) * sin(now * 3 + part.phase), 0)
	elseif kind == "head" then
		return CF(rad(3) * sin(now * 1.4 + part.phase), rad(6) * sin(now * 0.7 + part.phase), 0)
	elseif kind == "jaw" then
		return CF(rad(6) * math.max(0, sin(now * 2.1 + part.phase)), 0, 0)
	elseif kind == "ear" then
		local tw = (now + part.phase) % 4 < 0.2 and sin(((now + part.phase) % 4) / 0.2 * math.pi) or 0
		return CF(0, 0, sd * rad(20) * tw)
	elseif kind == "antenna" then
		return CF(rad(8) * sin(now * 5 + part.phase), 0, rad(8) * sin(now * 4.3 + part.phase))
	end
	return CFrame.new()
end

local ACT_TIME = 0.65

local function update(dt)
	local now = os.clock()
	local cam = workspace.CurrentCamera
	local camPos = cam and cam.CFrame.Position or Vector3.new()
	for model, rig in pairs(rigs) do
		if not model.Parent then
			rigs[model] = nil
		elseif (model:GetPivot().Position - camPos).Magnitude < 250 then
			local moving = model:GetAttribute("Moving") or 0
			rig.walk = rig.walk + (math.clamp(moving / 16, 0, 1) - rig.walk) * math.min(1, dt * 8)
			rig.phase = rig.phase + dt * (6 + math.min(moving, 40) * 0.25) * (0.3 + rig.walk)
			local k = rig.actT and (now - rig.actT) / ACT_TIME or 2
			for _, part in ipairs(rig.parts) do
				local m = part.m
				if m.Parent then
					local cf
					if part.kit then
						-- valore di Anim.luau di questo frame (se non l'ha ancora riscritto, quello di prima)
						cf = m.Transform
						if part.lastW and cf == part.lastW then
							cf = part.base or CFrame.new()
						else
							part.base = cf
						end
					else
						cf = idle(part, now, dt, rig.walk, rig)
					end
					if k < 1 then
						local extra = pose(part.kind, part, rig.act, k)
						if extra then
							cf = cf * extra
						end
					end
					m.Transform = cf
					part.lastW = cf
				end
			end
		end
	end
end

local function watchFolder(folder)
	if not folder or folders[folder] then
		return
	end
	folders[folder] = true
	for _, m in ipairs(folder:GetChildren()) do
		task.defer(add, m)
	end
	folder.ChildAdded:Connect(function(m)
		task.delay(0.1, function()
			if m.Parent then
				add(m)
			end
		end)
	end)
end

function Anim2.init()
	local function hook(root)
		watchFolder(root:FindFirstChild("Npcs"))
		watchFolder(root:FindFirstChild("Objects"))
		root.ChildAdded:Connect(function(f)
			if f.Name == "Npcs" or f.Name == "Objects" then
				watchFolder(f)
			end
		end)
	end
	local root = workspace:FindFirstChild("ArenaIdee")
	if root then
		hook(root)
	else
		workspace.ChildAdded:Connect(function(f)
			if f.Name == "ArenaIdee" then
				hook(f)
			end
		end)
	end
	-- dopo Anim.luau (stesso evento, collegato dopo): sulle articolazioni del kit si aggiunge la posa
	RunService.Stepped:Connect(function(_, dt)
		local ok, err = pcall(update, dt)
		if not ok and Anim2.debug then
			warn("[Anim2] " .. tostring(err))
		end
	end)
end

return Anim2
