--[[
	Animazioni fatte dal codice (nessun file di animazione da caricare):
	  - personaggi: il braccio destro tiene l'oggetto (attributo "Hold" = blade / gun) e si muove
	    quando lo usi (evento Fx "use"): fendente, lancio, rinculo, braccio alzato per magie e evocazioni
	  - creature e veicoli del kit: le articolazioni LegFL LegFR LegBL LegBR LegL LegR ArmL ArmR
	    WingL WingR Tail Head Jaw si muovono da sole; la velocita' arriva dall'attributo "Moving"
	Si lavora su Motor6D.Transform durante RunService.Stepped, dopo le animazioni di Roblox.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Anim = {}

local rad = math.rad
local sin = math.sin
local CF = CFrame.Angles

local chars = {} -- model -> { shoulder, elbow, lshoulder, swing = {t0, style, kind} }
local creatures = {} -- model -> { motors = { name -> Motor6D }, phase }
local folders = {}

---------------------------------------------------------------------
-- personaggi
---------------------------------------------------------------------
local function charInfo(model)
	local info = chars[model]
	if info and info.shoulder and info.shoulder.Parent then
		return info
	end
	local ua = model:FindFirstChild("RightUpperArm")
	local la = model:FindFirstChild("RightLowerArm")
	local lua = model:FindFirstChild("LeftUpperArm")
	local shoulder = ua and ua:FindFirstChild("RightShoulder")
	if not shoulder then
		return nil
	end
	info = {
		shoulder = shoulder,
		elbow = la and la:FindFirstChild("RightElbow"),
		lshoulder = lua and lua:FindFirstChild("LeftShoulder"),
		swing = info and info.swing or nil,
	}
	chars[model] = info
	return info
end

-- curva 0..1 -> 0..1 che sale veloce e torna morbida
local function ease(x)
	return 1 - (1 - x) * (1 - x)
end

-- quanto dura ogni movimento
local SWING_TIME = { slash = 0.32, spin = 0.45, throw = 0.42, recoil = 0.18, cast = 0.55 }

local KIND_MOTION = {
	melee = "slash", throw = "throw", bomb = "throw", uproot = "cast", shoot = "recoil", beam = "recoil",
	force = "recoil", summon = "cast", build = "cast", strike = "cast", aura = "cast", buff = "cast",
	transform = "cast", trap = "throw", shield = "slash", move = "cast", mount = "cast",
}

local function shoulderPose(model, info, now)
	local hold = model:GetAttribute("Hold") or ""
	local base = nil
	if hold == "gun" then
		base = CF(rad(85), 0, 0)
	elseif hold == "blade" then
		base = CF(rad(28), 0, rad(6))
	end
	local sw = info.swing
	if sw then
		local dur = SWING_TIME[sw.motion] or 0.35
		local x = (now - sw.t0) / dur
		if x >= 1 then
			info.swing = nil
		else
			local m = sw.motion
			if m == "slash" then
				-- su e indietro, poi giu' di traverso
				local a = x < 0.3 and (x / 0.3) or 1
				local b = x < 0.3 and 0 or ease((x - 0.3) / 0.7)
				local up = rad(150) * a - rad(170) * b
				local side = rad(-25) * a + rad(55) * b
				return CF(rad(20) + up, 0, side), CF(rad(-20) * a, 0, 0)
			elseif m == "spin" then
				return CF(rad(90), 0, rad(-80) + rad(160) * x), nil
			elseif m == "throw" then
				local a = x < 0.4 and ease(x / 0.4) or 1
				local b = x < 0.4 and 0 or ease((x - 0.4) / 0.6)
				return CF(rad(30) + rad(140) * a - rad(120) * b, 0, rad(-10) * a), CF(rad(-60) * a + rad(60) * b, 0, 0)
			elseif m == "recoil" then
				local k = sin(x * math.pi)
				return CF(rad(85) + rad(18) * k, 0, 0), nil
			elseif m == "cast" then
				local k = sin(math.min(1, x * 1.3) * math.pi)
				return CF(rad(40) + rad(130) * k, 0, rad(-10) * k), nil
			end
		end
	end
	return base, nil
end

function Anim.use(model, kind, style)
	if not model then
		return
	end
	local info = charInfo(model)
	if not info then
		return
	end
	local motion = KIND_MOTION[kind] or "cast"
	info.swing = { t0 = os.clock(), motion = motion, kind = kind }
end

local function updateChars(now)
	for model, info in pairs(chars) do
		if not model.Parent then
			chars[model] = nil
		else
			local sh, el = shoulderPose(model, info, now)
			if sh and info.shoulder.Parent then
				info.shoulder.Transform = sh
			end
			if el and info.elbow and info.elbow.Parent then
				info.elbow.Transform = el
			end
		end
	end
end

-- tiene d'occhio i personaggi di tutti (cosi' si vedono anche gli altri giocatori)
local function watchCharacter(char)
	if char then
		charInfo(char)
	end
end

local function watchPlayer(p)
	if p.Character then
		watchCharacter(p.Character)
	end
	p.CharacterAdded:Connect(watchCharacter)
end

---------------------------------------------------------------------
-- creature
---------------------------------------------------------------------
local JOINTS = { "LegFL", "LegFR", "LegBL", "LegBR", "LegL", "LegR", "ArmL", "ArmR", "WingL", "WingR", "Tail", "Head", "Jaw" }
local IS_JOINT = {}
for i = 1, #JOINTS do
	IS_JOINT[JOINTS[i]] = true
end

local function addCreature(model)
	if not model:IsA("Model") or creatures[model] then
		return
	end
	local motors = {}
	local n = 0
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Motor6D") and IS_JOINT[d.Name] then
			motors[d.Name] = motors[d.Name] or {}
			table.insert(motors[d.Name], d)
			n = n + 1
		end
	end
	if n > 0 then
		creatures[model] = { motors = motors, phase = math.random() * 6.28, walk = 0, quad = motors.LegFL ~= nil }
	end
end

local function setAll(list, cf)
	if not list then
		return
	end
	for i = 1, #list do
		if list[i].Parent then
			list[i].Transform = cf
		end
	end
end

local function updateCreatures(now, dt)
	local cam = workspace.CurrentCamera
	local camPos = cam and cam.CFrame.Position or Vector3.new()
	for model, c in pairs(creatures) do
		if not model.Parent then
			creatures[model] = nil
		else
			local pivot = model:GetPivot().Position
			if (pivot - camPos).Magnitude < 300 then
				local moving = model:GetAttribute("Moving") or 0
				local target = math.clamp(moving / 16, 0, 1)
				c.walk = c.walk + (target - c.walk) * math.min(1, dt * 8)
				local w = c.walk
				local speed = 6 + math.min(moving, 40) * 0.25
				c.phase = c.phase + dt * speed * (0.3 + w)
				local p = c.phase
				local m = c.motors
				local leg = rad(32) * w * sin(p)
				if c.quad then
					setAll(m.LegFL, CF(leg, 0, 0))
					setAll(m.LegBR, CF(leg, 0, 0))
					setAll(m.LegFR, CF(-leg, 0, 0))
					setAll(m.LegBL, CF(-leg, 0, 0))
				else
					setAll(m.LegL, CF(leg, 0, 0))
					setAll(m.LegR, CF(-leg, 0, 0))
				end
				-- braccia: opposte alle gambe, e un dondolio da fermo
				local arm = rad(28) * w * sin(p) + rad(3) * sin(now * 1.7)
				setAll(m.ArmL, CF(-arm, 0, 0))
				setAll(m.ArmR, CF(arm, 0, 0))
				-- ali: sbattono sempre, piu' forte in movimento
				local flap = rad(18 + 22 * w) * sin(now * (7 + 5 * w) + c.phase * 0.1)
				setAll(m.WingL, CF(0, 0, flap))
				setAll(m.WingR, CF(0, 0, -flap))
				-- coda e testa
				setAll(m.Tail, CF(0, rad(14) * sin(now * 3 + c.phase * 0.2), 0))
				setAll(m.Head, CF(rad(4) * sin(p * 2) * w + rad(2) * sin(now * 1.3), 0, 0))
				setAll(m.Jaw, CF(rad(10) * math.max(0, sin(now * 2.3)), 0, 0))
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
		addCreature(m)
	end
	folder.ChildAdded:Connect(function(m)
		-- i pezzi arrivano un attimo dopo il modello: si guarda alla fine del frame
		task.defer(function()
			addCreature(m)
		end)
	end)
end

---------------------------------------------------------------------
function Anim.init()
	for _, p in ipairs(Players:GetPlayers()) do
		watchPlayer(p)
	end
	Players.PlayerAdded:Connect(watchPlayer)
	local root = workspace:FindFirstChild("ArenaIdee")
	if root then
		watchFolder(root:FindFirstChild("Npcs"))
		watchFolder(root:FindFirstChild("Objects"))
		root.ChildAdded:Connect(function(f)
			if f.Name == "Npcs" or f.Name == "Objects" then
				watchFolder(f)
			end
		end)
	else
		workspace.ChildAdded:Connect(function(f)
			if f.Name == "ArenaIdee" then
				task.defer(function()
					watchFolder(f:FindFirstChild("Npcs"))
					watchFolder(f:FindFirstChild("Objects"))
				end)
			end
		end)
	end
	RunService.Stepped:Connect(function(_, dt)
		local now = os.clock()
		updateChars(now)
		updateCreatures(now, dt)
	end)
end

-- per i modelli tenuti in mano o cavalcati che non sono nelle cartelle
Anim.addCreature = addCreature

return Anim
