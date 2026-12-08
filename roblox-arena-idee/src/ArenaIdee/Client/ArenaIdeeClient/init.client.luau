--[[
	ARENA DELLE IDEE - script del giocatore (PvP). Lo consegna da solo lo Script del server.

	Comandi:
	  computer: Invio / T = scrivi un'idea, Invio = CREATE;  clic o F = pugno / usa l'arma in mano;
	            Q = scatto;  E = finisher (quando la barra e' piena e un nemico e' sotto il 35%)
	            in volo: Spazio sale, Ctrl scende
	  telefono: barra in basso, pulsanti PUNCH / DASH / FINISH (la mira va da sola sul nemico
	            davanti a te)
	Il testo scritto parte solo verso il server: agli altri arriva solo l'etichetta della voce.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- una sola copia per giocatore (lo script arriva sia da StarterPlayerScripts che dalla PlayerGui)
if _G.ArenaIdeeClient then
	return
end
_G.ArenaIdeeClient = true

local player = Players.LocalPlayer
local root = ReplicatedStorage:WaitForChild("ArenaIdee")
local shared = root:WaitForChild("Shared")
local remotes = root:WaitForChild("Remotes")
local Config = require(shared:WaitForChild("Config"))

local R = {}
for _, name in ipairs({ "Idea", "Use", "Ulti", "Aim", "State", "Notify", "Fx", "Motion", "Event", "Shop", "Ability" }) do
	R[name] = remotes:WaitForChild(name)
end

local function safeRequire(inst, what)
	if not inst then
		warn("[ArenaIdee] manca " .. what)
		return nil
	end
	local ok, m = pcall(require, inst)
	if not ok then
		warn("[ArenaIdee] " .. what .. " non caricato: " .. tostring(m))
		return nil
	end
	return m
end

local Ui = require(script:WaitForChild("Ui"))
local Anim = require(script:WaitForChild("Anim"))
local Juice = safeRequire(script:FindFirstChild("Juice"), "Juice")
local Fx = safeRequire(script:FindFirstChild("Fx"), "Fx") or { init = function() end, play = function() end }
local Fx2 = safeRequire(script:FindFirstChild("Fx2"), "Fx2")
local Anim2 = safeRequire(script:FindFirstChild("Anim2"), "Anim2") -- parti dei modelli veri e pose delle mosse
local Fx3 = safeRequire(script:FindFirstChild("Fx3"), "Fx3") -- suoni dei comportamenti, popup COMBO!
local Suoni = safeRequire(shared:FindFirstChild("Suoni"), "Suoni") or {}
local Parser = safeRequire(shared:FindFirstChild("Parser"), "Parser")
local Costo = safeRequire(shared:FindFirstChild("Costo"), "Costo")
local modelli = shared:FindFirstChild("Modelli")
local Elenco = safeRequire(modelli and modelli:FindFirstChild("Elenco"), "Elenco")
local Archivio = safeRequire(shared:FindFirstChild("Archivio"), "Archivio")

local fxFolder = Instance.new("Folder")
fxFolder.Name = "ArenaIdeeFxLocali"
fxFolder.Parent = workspace

local lastState = {}

---------------------------------------------------------------------
-- mira
---------------------------------------------------------------------
local aimParams = RaycastParams.new()
aimParams.FilterType = Enum.RaycastFilterType.Exclude

local function myRoot()
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function hum()
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function ignoreList()
	local list = { fxFolder }
	if player.Character then
		table.insert(list, player.Character)
	end
	local a = workspace:FindFirstChild("ArenaIdee")
	if a then
		local e = a:FindFirstChild("Effects")
		local p = a:FindFirstChild("Projectiles")
		if e then
			table.insert(list, e)
		end
		if p then
			table.insert(list, p)
		end
	end
	return list
end

-- tutti i combattenti nemici (giocatori e bot): modelli con l'attributo FighterName
local function enemies()
	local out = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character then
			table.insert(out, p.Character)
		end
	end
	local a = workspace:FindFirstChild("ArenaIdee")
	local bots = a and a:FindFirstChild("Bots")
	if bots then
		for _, m in ipairs(bots:GetChildren()) do
			table.insert(out, m)
		end
	end
	return out
end

-- il nemico piu' vicino davanti a te (telefono, e aiuto mira per il pugno)
local function autoAim(maxDist)
	local hrp = myRoot()
	if not hrp then
		return nil
	end
	local look = hrp.CFrame.LookVector
	local best, bestScore = nil, math.huge
	for _, m in ipairs(enemies()) do
		local h = m:FindFirstChildOfClass("Humanoid")
		local r = m:FindFirstChild("HumanoidRootPart")
		if h and r and h.Health > 0 then
			local d = r.Position - hrp.Position
			local dist = d.Magnitude
			if dist < (maxDist or 140) and dist > 0.1 then
				local facing = d.Unit:Dot(look)
				if facing > 0.2 then
					local score = dist * (2 - facing)
					if score < bestScore then
						best, bestScore = r.Position, score
					end
				end
			end
		end
	end
	return best or (hrp.Position + look * 60)
end

local function aimPoint()
	if Ui.isTouch() then
		return autoAim()
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return nil
	end
	local m = UserInputService:GetMouseLocation()
	local ray = cam:ViewportPointToRay(m.X, m.Y)
	aimParams.FilterDescendantsInstances = ignoreList()
	local hit = workspace:Raycast(ray.Origin, ray.Direction * 600, aimParams)
	if hit then
		return hit.Position
	end
	return ray.Origin + ray.Direction * 300
end

-- si gira verso il punto mirato (cosi' il colpo parte dove guardi)
local function faceAim(p)
	local hrp = myRoot()
	local char = player.Character
	if not hrp or not p or not char or char:GetAttribute("Riding") or hrp.Anchored then
		return
	end
	local flat = Vector3.new(p.X, hrp.Position.Y, p.Z)
	if (flat - hrp.Position).Magnitude > 1 then
		hrp.CFrame = CFrame.lookAt(hrp.Position, flat)
	end
end

---------------------------------------------------------------------
-- azioni
---------------------------------------------------------------------
local function use()
	local p = aimPoint()
	faceAim(p)
	R.Use:FireServer(nil, p)
end

local function finisher()
	local p = aimPoint()
	R.Ulti:FireServer(p)
end

local dashReady = 0
local motion -- definito sotto

local function dash()
	local now = os.clock()
	local hrp = myRoot()
	local h = hum()
	if now < dashReady or not hrp or not h or h.Health <= 0 or hrp.Anchored then
		return
	end
	dashReady = now + (Config.DashCooldown or 2.5)
	local dir = h.MoveDirection
	if dir.Magnitude < 0.1 then
		dir = hrp.CFrame.LookVector
	end
	dir = Vector3.new(dir.X, 0, dir.Z).Unit
	motion.drive = { vel = dir * (Config.DashSpeed or 90), untilT = now + 0.18 }
	if Juice then
		Juice.sound("dash", hrp.Position)
		Juice.fov(6, 0.25)
	end
	Fx.play("dash", { model = player.Character, pos = hrp.Position, dir = dir })
end

---------------------------------------------------------------------
-- anteprima costo e suggerimenti (stesso calcolo del server, solo per mostrarlo)
---------------------------------------------------------------------
local SUGGEST = {
	"fire dragon", "vending machine", "giant frog", "ice sword", "rain of sharks", "golden hammer",
	"thunder cloud", "laser cannon", "ninja cat", "lava golem", "magic wand", "tornado",
	"rocket", "flying shark", "zombie chicken", "black hole", "crystal shield", "spiky cactus",
	"ice bear", "banana bomb", "robot", "pirate ship", "volcano", "electric eel",
}

local Leggende = safeRequire(shared:FindFirstChild("Leggende"), "Leggende")

local function preview(text)
	if Leggende then
		local ok, leg = pcall(Leggende.match, text)
		if ok and leg then
			local used = type(lastState.legends) == "table" and lastState.legends[leg.id]
			return "★ " .. leg.label, used and nil or Leggende.COST
		end
	end
	if not Parser or not Costo then
		return nil, nil
	end
	local ok, r = pcall(Parser.parse, text)
	if not ok or type(r) ~= "table" or not r.ok then
		return nil, nil
	end
	if lastState.pen then
		return (r.label or "?") .. " (Golden Pen)", 0
	end
	if r.template and not r.ult then
		r.template = nil
	end
	local rep = 0
	if r.entry and type(lastState.rep) == "table" then
		rep = lastState.rep[r.entry.id] or 0
	end
	local ok2, cost = pcall(Costo.compute, r, rep, Config, Elenco)
	if not ok2 then
		cost = nil
	end
	local label = r.label
	if Parser.label then
		local ok3, l = pcall(Parser.label, r)
		if ok3 and l then
			label = l
		end
	end
	return label, cost
end

local MYTHIC_SUGGEST = { "dragon", "phoenix", "kraken", "ufo", "sun", "t rex", "black hole", "unicorn", "brainrot" }

local function suggest(n)
	local out, used = {}, {}
	local guard = 0
	-- GOD HOUR: suggerimenti Mythic
	local rs = game:GetService("ReplicatedStorage"):FindFirstChild("ArenaIdee")
	if rs and rs:GetAttribute("GodHour") then
		local m = MYTHIC_SUGGEST[math.random(1, #MYTHIC_SUGGEST)]
		used[m] = true
		table.insert(out, m)
	end
	while #out < n and guard < 50 do
		guard = guard + 1
		local s = SUGGEST[math.random(1, #SUGGEST)]
		if not used[s] then
			used[s] = true
			table.insert(out, s)
		end
	end
	return out
end

---------------------------------------------------------------------
-- interfaccia
---------------------------------------------------------------------
if Juice then
	Juice.init(Config, Suoni)
end

Ui.init(player, Config, {
	onIdea = function(text)
		R.Idea:FireServer(text)
		if Juice then
			Juice.sound("create")
		end
	end,
	onPunch = use,
	onDash = dash,
	onFinisher = finisher,
	archivio = Archivio,
	rarita = safeRequire(shared:FindFirstChild("Rarita"), "Rarita"),
	elenco = Elenco,
	shop = function(action, id)
		if R.Shop then
			R.Shop:FireServer(action, id)
		end
	end,
	suggest = suggest,
	preview = preview,
	sound = function(key)
		if Juice then
			Juice.sound(key)
		end
	end,
	vignette = function(x)
		if Juice then
			Juice.vignette(x)
		end
	end,
	dashWait = function()
		return math.max(0, dashReady - os.clock())
	end,
})

R.State.OnClientEvent:Connect(function(s)
	if type(s) == "table" then
		lastState = s
		Ui.setState(s)
	end
end)

R.Notify.OnClientEvent:Connect(function(text, kind)
	Ui.notify(text, kind)
end)

R.Event.OnClientEvent:Connect(function(name, d)
	if type(d) ~= "table" then
		d = {}
	end
	Ui.event(name, d)
	if not Juice then
		return
	end
	if name == "ko" then
		Juice.shake(0.8, 0.25)
	elseif name == "died" then
		Juice.flash(Color3.fromRGB(120, 0, 0), 0.5, 0.6)
		Juice.shake(1.2, 0.4)
	elseif name == "announce" and d.style == "legend" then
		Juice.shake(1.5, 0.6)
		Juice.sound("thunder")
	end
end)

Fx.init({ player = player, config = Config, folder = fxFolder })
if Fx2 then
	Fx2.init({ juice = Juice, folder = fxFolder, banner = function(t, sub)
		if Ui and Ui.announce then
			Ui.announce({ text = t, sub = sub, style = "legend" })
		end
	end })
end
if Fx3 then
	Fx3.init({ juice = Juice, folder = fxFolder, suoni = Suoni })
end
Anim.init()
if Anim2 then
	pcall(Anim2.init)
end

-- suoni e scossoni per gli effetti "vecchi" (Fx.luau non ne ha)
local FX_SOUND = {
	boom = "explosion", blast = "explosion", nova = "bigExplosion", nuke = "bigExplosion",
	bolt = "zap", beamhit = "laser", muzzle = "shoot", swing = "swing", dash = "dash",
	shieldhit = "shield", heal = "heal", quake = "quake", poof = "poof", spawn = "poof",
	hit = "hit", coins = "coin", geyser = "splash", build = "clank", bite = "hit",
}
local FX_SHAKE = { boom = 0.8, blast = 0.8, nova = 1.6, nuke = 2.4, quake = 1.4, crater = 1.2, uproot = 1 }

local function fxPos(data)
	if typeof(data.pos) == "Vector3" then
		return data.pos
	end
	if typeof(data.model) == "Instance" and data.model.Parent then
		local ok, p = pcall(function()
			return data.model:GetPivot().Position
		end)
		if ok then
			return p
		end
	end
	return nil
end

R.Fx.OnClientEvent:Connect(function(name, data)
	if type(data) ~= "table" then
		data = {}
	end
	if name == "use" then
		Anim.use(data.model, data.kind, data.style)
	end
	if Fx2 and Fx2.play(name, data) then
		return
	end
	if Fx3 and Fx3.play(name, data) then
		return
	end
	Fx.play(name, data)
	if Juice then
		local p = fxPos(data)
		if FX_SOUND[name] then
			Juice.sound(FX_SOUND[name], p)
		end
		if FX_SHAKE[name] and p then
			Juice.shakeAt(p, FX_SHAKE[name], 0.35, 60)
		end
	end
end)

---------------------------------------------------------------------
-- tastiera e mouse
---------------------------------------------------------------------
local holding = false

-- Double Jump (livello 10): un secondo salto in aria
local airJumped = false
UserInputService.JumpRequest:Connect(function()
	if not (lastState.unlocks and lastState.unlocks.doublejump) or Ui.isTyping() then
		return
	end
	local h, hrp = hum(), myRoot()
	if not h or not hrp or h.Health <= 0 or hrp.Anchored then
		return
	end
	if h.FloorMaterial ~= Enum.Material.Air then
		airJumped = false
		return
	end
	if airJumped then
		return
	end
	airJumped = true
	local v = hrp.AssemblyLinearVelocity
	hrp.AssemblyLinearVelocity = Vector3.new(v.X, 55, v.Z)
	if Juice then
		Juice.sound("dash", hrp.Position, 0.6, 1.4)
	end
	Fx.play("dash", { model = player.Character, pos = hrp.Position, dir = Vector3.new(0, 1, 0) })
end)

UserInputService.InputBegan:Connect(function(input, processed)
	if Ui.isTyping() then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if not processed then
			holding = true
			use()
		end
		return
	end
	if processed then
		return
	end
	local k = input.KeyCode
	if k == Enum.KeyCode.F then
		use()
	elseif k == Enum.KeyCode.Q or k == Enum.KeyCode.ButtonB then
		dash()
	elseif k == Enum.KeyCode.E or k == Enum.KeyCode.ButtonY then
		finisher()
	elseif k == Enum.KeyCode.R or k == Enum.KeyCode.ButtonL1 then
		-- Shield Burst (livello 20)
		if lastState.unlocks and lastState.unlocks.shieldburst and R.Ability then
			R.Ability:FireServer("shieldburst")
		end
	elseif k == Enum.KeyCode.G or k == Enum.KeyCode.ButtonL2 then
		-- Ground Slam (livello 30)
		if lastState.unlocks and lastState.unlocks.groundslam and R.Ability then
			R.Ability:FireServer("groundslam")
		end
	elseif k == Enum.KeyCode.ButtonR2 then
		use()
	elseif k == Enum.KeyCode.Return or k == Enum.KeyCode.T then
		task.defer(Ui.focusIdea)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		holding = false
	end
end)

---------------------------------------------------------------------
-- movimenti speciali mandati dal server (remote "Motion")
---------------------------------------------------------------------
motion = {
	drive = nil, -- { vel, untilT }      scatto: velocita' fissa per un po'
	push = Vector3.new(), -- spostamento da applicare (calamite, vortici, spinte)
	pushUntil = 0,
	glideUntil = 0,
	jetUntil = 0,
	freezeUntil = 0,
}

R.Motion.OnClientEvent:Connect(function(kind, a, b)
	local hrp = myRoot()
	local h = hum()
	if not hrp or not h then
		return
	end
	local now = os.clock()
	local k = Config.KnockScale or 1
	if kind == "knock" and typeof(a) == "Vector3" then
		local v = a * k
		hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, math.max(v.Y, 0), hrp.AssemblyLinearVelocity.Z)
		if v.Y > 4 then
			h:ChangeState(Enum.HumanoidStateType.Freefall)
		end
		motion.push = Vector3.new(v.X, 0, v.Z)
		motion.pushUntil = now + 0.35
		if Juice and v.Magnitude > 30 then
			Juice.shake(0.6, 0.2)
		end
	elseif kind == "push" and typeof(a) == "Vector3" then
		motion.push = Vector3.new(a.X, 0, a.Z)
		motion.pushUntil = now + 0.22
		if a.Y > 1 then
			hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity + Vector3.new(0, a.Y, 0)
		end
	elseif kind == "dash" and typeof(a) == "Vector3" then
		motion.drive = { vel = a, untilT = now + (tonumber(b) or 0.3) }
		if a.Y > 5 then
			h:ChangeState(Enum.HumanoidStateType.Freefall)
		end
	elseif kind == "impulse" and typeof(a) == "Vector3" then
		h:ChangeState(Enum.HumanoidStateType.Jumping)
		hrp.AssemblyLinearVelocity = a
	elseif kind == "glide" then
		motion.glideUntil = now + (tonumber(a) or 3)
	elseif kind == "jetpack" then
		motion.jetUntil = now + (tonumber(a) or 3)
	elseif kind == "freeze" then
		motion.freezeUntil = now + (tonumber(a) or 2)
		hrp.Anchored = true
	elseif kind == "ride" then
		-- stai in piedi sopra una cosa che si muove (mosse firma: asteroide, onda, slitta...)
		local part = a
		if typeof(part) == "Instance" and part:IsA("Model") then
			part = part.PrimaryPart
		end
		if typeof(part) == "Instance" and part:IsA("BasePart") then
			motion.ride = { part = part, untilT = now + math.clamp(tonumber(b) or 3, 0.2, 8) }
		else
			motion.ride = nil
		end
	end
end)

local function stepMotion(dt)
	local hrp = myRoot()
	local h = hum()
	if not hrp or not h or h.Health <= 0 then
		return
	end
	local now = os.clock()
	local char = player.Character
	if motion.freezeUntil > 0 then
		if now >= motion.freezeUntil then
			motion.freezeUntil = 0
			hrp.Anchored = false
		else
			return
		end
	end
	if char:GetAttribute("Riding") then
		return
	end
	if motion.ride then
		local r = motion.ride
		if now >= r.untilT or not r.part.Parent then
			motion.ride = nil
		else
			local p = r.part.Position + Vector3.new(0, r.part.Size.Y / 2 + 3, 0)
			local look = hrp.CFrame.LookVector
			local flat = Vector3.new(look.X, 0, look.Z)
			if flat.Magnitude < 0.01 then
				flat = Vector3.new(0, 0, -1)
			end
			hrp.CFrame = CFrame.lookAt(p, p + flat.Unit)
			hrp.AssemblyLinearVelocity = Vector3.new()
			return
		end
	end
	local v = hrp.AssemblyLinearVelocity
	if motion.drive then
		if now >= motion.drive.untilT then
			motion.drive = nil
		else
			local d = motion.drive.vel
			hrp.AssemblyLinearVelocity = Vector3.new(d.X, d.Y ~= 0 and d.Y or v.Y, d.Z)
			v = hrp.AssemblyLinearVelocity
		end
	end
	if now < motion.pushUntil then
		local left = motion.pushUntil - now
		local fade = math.clamp(left / 0.35, 0.2, 1)
		hrp.CFrame = hrp.CFrame + motion.push * dt * fade
	end
	if char:GetAttribute("Flying") then
		local up = 0
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.ButtonA) then
			up = 28
		elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
			up = -28
		end
		local mv = h.MoveDirection * (h.WalkSpeed * 1.4)
		hrp.AssemblyLinearVelocity = Vector3.new(mv.X, up, mv.Z)
		if h:GetState() ~= Enum.HumanoidStateType.Freefall then
			h:ChangeState(Enum.HumanoidStateType.Freefall)
		end
		return
	end
	if now < motion.jetUntil then
		local press = UserInputService:IsKeyDown(Enum.KeyCode.Space) or Ui.isTouch()
		if press then
			hrp.AssemblyLinearVelocity = Vector3.new(v.X + h.MoveDirection.X * 2, math.min(v.Y + 160 * dt, 34), v.Z + h.MoveDirection.Z * 2)
			if h:GetState() ~= Enum.HumanoidStateType.Freefall then
				h:ChangeState(Enum.HumanoidStateType.Freefall)
			end
		elseif v.Y < -10 then
			hrp.AssemblyLinearVelocity = Vector3.new(v.X, -10, v.Z)
		end
		return
	end
	if now < motion.glideUntil and v.Y < -6 then
		local mv = h.MoveDirection * (h.WalkSpeed * 1.6)
		hrp.AssemblyLinearVelocity = Vector3.new(mv.X, -6, mv.Z)
	end
	if char:GetAttribute("LowGravity") and v.Y < 0 then
		hrp.AssemblyLinearVelocity = v + Vector3.new(0, workspace.Gravity * 0.6 * dt, 0)
	end
end

---------------------------------------------------------------------
-- mira continua (armi a raggio/automatiche), tenere premuto, invisibilita'
---------------------------------------------------------------------
local aimT, holdT, invisT = 0, 0, 0
local lastAim = nil
local AIM_KINDS = { beam = true, force = true, shoot = true, aura = true }

local function stepAim(dt)
	aimT = aimT + dt
	holdT = holdT + dt
	local w = lastState.weapon
	if aimT >= 0.12 then
		aimT = 0
		if (w and AIM_KINDS[w.kind]) or holding then
			local p = aimPoint()
			if p and (not lastAim or (p - lastAim).Magnitude > 1.5) then
				lastAim = p
				R.Aim:FireServer(p)
			end
		end
	end
	-- tenendo premuto: con un'arma in mano spara/colpisce di continuo (il server limita la cadenza)
	if holding and w and holdT >= 0.15 then
		holdT = 0
		use()
	end
end

local function stepInvisible(dt)
	invisT = invisT + dt
	if invisT < 0.25 then
		return
	end
	invisT = 0
	for _, c in ipairs(enemies()) do
		local inv = c:GetAttribute("Invisible")
		local want = inv and 0.92 or 0
		if c:GetAttribute("ArenaIdeeLT") ~= want then
			c:SetAttribute("ArenaIdeeLT", want)
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = want
				end
			end
		end
	end
	local me = player.Character
	if me then
		local want = me:GetAttribute("Invisible") and 0.6 or 0
		if me:GetAttribute("ArenaIdeeLT") ~= want then
			me:SetAttribute("ArenaIdeeLT", want)
			for _, d in ipairs(me:GetDescendants()) do
				if d:IsA("BasePart") then
					d.LocalTransparencyModifier = want
				end
			end
		end
	end
end

RunService.Heartbeat:Connect(function(dt)
	stepMotion(dt)
	stepAim(dt)
	stepInvisible(dt)
	Ui.update(dt)
end)


player.CharacterAdded:Connect(function()
	motion.drive = nil
	motion.pushUntil = 0
	motion.glideUntil = 0
	motion.jetUntil = 0
	motion.freezeUntil = 0
	if Juice then
		Juice.vignette(0)
	end
end)

if Archivio and Archivio.load then
	task.defer(function()
		pcall(Archivio.load)
	end)
end

---------------------------------------------------------------------
-- aure (solo estetica): attributo "Aura" sul Player -> particelle intorno al personaggio
---------------------------------------------------------------------
local AURA_COLORS = {
	leaf = { Color3.fromRGB(110, 230, 90), Color3.fromRGB(40, 150, 60) },
	sparkle = { Color3.fromRGB(255, 255, 200), Color3.fromRGB(255, 220, 120) },
	rainbow = { Color3.fromRGB(255, 80, 80), Color3.fromRGB(80, 160, 255) },
	fire = { Color3.fromRGB(255, 200, 60), Color3.fromRGB(255, 60, 20) },
	ghost = { Color3.fromRGB(210, 230, 255), Color3.fromRGB(140, 150, 200) },
	stars = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(140, 120, 255) },
	gold = { Color3.fromRGB(255, 225, 90), Color3.fromRGB(255, 170, 30) },
	ice = { Color3.fromRGB(200, 245, 255), Color3.fromRGB(90, 180, 255) },
	storm = { Color3.fromRGB(230, 230, 255), Color3.fromRGB(120, 120, 255) },
	galaxy = { Color3.fromRGB(190, 110, 255), Color3.fromRGB(40, 30, 120) },
	hearts = { Color3.fromRGB(255, 140, 190), Color3.fromRGB(255, 60, 120) },
	neon = { Color3.fromRGB(60, 255, 220), Color3.fromRGB(255, 60, 240) },
	lava = { Color3.fromRGB(255, 140, 30), Color3.fromRGB(120, 20, 10) },
	prism = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(120, 255, 255) },
}
local function auraColors(id)
	local c = AURA_COLORS[id]
	if not c and string.sub(id, 1, 5) == "pass_" then
		c = { Color3.fromRGB(255, 240, 160), Color3.fromRGB(120, 200, 255) }
	end
	return c or AURA_COLORS.sparkle
end

local function updateAuras()
	for _, p in ipairs(Players:GetPlayers()) do
		local id = p:GetAttribute("Aura") or ""
		local char = p.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			local em = root:FindFirstChild("IdeaAura")
			if id == "" then
				if em then
					em:Destroy()
				end
			elseif not em or em:GetAttribute("Id") ~= id then
				if em then
					em:Destroy()
				end
				local c = auraColors(id)
				em = Instance.new("ParticleEmitter")
				em.Name = "IdeaAura"
				em:SetAttribute("Id", id)
				em.Color = ColorSequence.new(c[1], c[2])
				em.LightEmission = 0.8
				em.Rate = 14
				em.Lifetime = NumberRange.new(0.8, 1.4)
				em.Speed = NumberRange.new(1, 2.5)
				em.SpreadAngle = Vector2.new(180, 180)
				em.Size = NumberSequence.new(0.35, 0)
				em.Transparency = NumberSequence.new(0.2, 1)
				em.Parent = root
			end
		end
	end
	-- Team Arena: contorno rosso/blu sui personaggi
	for _, p in ipairs(Players:GetPlayers()) do
		local t = p:GetAttribute("ArenaTeam") or ""
		local char = p.Character
		if char then
			local h = char:FindFirstChild("TeamOutline")
			if t == "" then
				if h then
					h:Destroy()
				end
			elseif not h or h:GetAttribute("T") ~= t then
				if h then
					h:Destroy()
				end
				h = Instance.new("Highlight")
				h.Name = "TeamOutline"
				h:SetAttribute("T", t)
				h.FillTransparency = 1
				h.OutlineColor = t == "red" and Color3.fromRGB(255, 80, 80) or Color3.fromRGB(80, 150, 255)
				h.DepthMode = Enum.HighlightDepthMode.Occluded
				h.Parent = char
			end
		end
	end
	task.delay(1, updateAuras)
end
task.delay(1, updateAuras)

---------------------------------------------------------------------
-- KILLCAM: "fantasmi" rifanno gli ultimi secondi della giocata migliore
---------------------------------------------------------------------
local killcamOn = false
local function playKillcam(d)
	if killcamOn or type(d.path) ~= "table" or #d.path < 2 then
		return
	end
	killcamOn = true
	local cam = workspace.CurrentCamera
	local folder = Instance.new("Folder")
	folder.Name = "KillCam"
	folder.Parent = workspace
	local ghosts = {}
	local victims = {}
	for _, v in ipairs(type(d.victims) == "table" and d.victims or {}) do
		victims[v] = true
	end
	for _, f in ipairs(d.path) do
		for name in pairs(type(f.pos) == "table" and f.pos or {}) do
			if not ghosts[name] then
				local g = Instance.new("Part")
				g.Name = name
				g.Anchored = true
				g.CanCollide = false
				g.CanQuery = false
				g.Size = Vector3.new(2, 5, 1.2)
				g.Material = Enum.Material.Neon
				g.Transparency = 0.35
				g.Color = name == d.killer and Color3.fromRGB(255, 215, 80) or (victims[name] and Color3.fromRGB(255, 70, 70) or Color3.fromRGB(200, 200, 220))
				local bb = Instance.new("BillboardGui")
				bb.Size = UDim2.new(6, 0, 1, 0)
				bb.StudsOffset = Vector3.new(0, 4, 0)
				bb.AlwaysOnTop = true
				local tl = Instance.new("TextLabel")
				tl.Size = UDim2.new(1, 0, 1, 0)
				tl.BackgroundTransparency = 1
				tl.TextScaled = true
				tl.Font = Enum.Font.GothamBold
				tl.TextColor3 = g.Color
				tl.TextStrokeTransparency = 0.3
				tl.Text = name
				tl.Parent = bb
				bb.Parent = g
				g.Parent = folder
				ghosts[name] = g
			end
		end
	end
	local function posAt(name, t)
		local prev, nxt = nil, nil
		for _, f in ipairs(d.path) do
			local p = f.pos and f.pos[name]
			if p then
				if f.dt <= t then
					prev = { f.dt, p }
				elseif not nxt then
					nxt = { f.dt, p }
				end
			end
		end
		if prev and nxt then
			local k = (t - prev[1]) / math.max(0.01, nxt[1] - prev[1])
			return prev[2]:Lerp(nxt[2], math.clamp(k, 0, 1))
		end
		return (prev and prev[2]) or (nxt and nxt[2])
	end
	local length = d.path[#d.path].dt
	local dur = tonumber(d.dur) or 5
	local speed = math.max(0.4, length / math.max(1, dur - 1)) -- un filo al rallentatore
	if Ui and Ui.announce then
		Ui.announce({ text = d.text or "PLAY OF THE ROUND", sub = d.sub, style = "legend" })
	end
	local oldType = cam.CameraType
	cam.CameraType = Enum.CameraType.Scriptable
	local start = os.clock()
	local boomed = false
	local conn
	conn = game:GetService("RunService").RenderStepped:Connect(function()
		local t = (os.clock() - start) * speed
		for name, g in pairs(ghosts) do
			local p = posAt(name, math.min(t, length))
			if p then
				g.CFrame = CFrame.new(p)
			end
		end
		local kp = ghosts[d.killer] and ghosts[d.killer].Position
		if kp then
			local goal = CFrame.lookAt(kp + Vector3.new(14, 10, 14), kp)
			cam.CFrame = cam.CFrame:Lerp(goal, 0.12)
		end
		if not boomed and t >= (tonumber(d.koAt) or length) then
			boomed = true
			if Juice then
				Juice.flash(Color3.new(1, 1, 1), 0.3, 0.25)
				Juice.sound("bigExplosion")
			end
			for name, g in pairs(ghosts) do
				if victims[name] then
					g.Transparency = 0.8
				end
			end
		end
		if os.clock() - start >= dur then
			conn:Disconnect()
			folder:Destroy()
			cam.CameraType = (oldType == Enum.CameraType.Scriptable) and Enum.CameraType.Custom or oldType
			killcamOn = false
		end
	end)
end

R.Event.OnClientEvent:Connect(function(name, d)
	if name == "killcam" and type(d) == "table" then
		pcall(playKillcam, d)
	end
end)
