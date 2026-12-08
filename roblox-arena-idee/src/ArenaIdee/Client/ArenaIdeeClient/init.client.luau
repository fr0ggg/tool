--[[
	ARENA DELLE IDEE - script del giocatore (lo consegna da solo lo Script del server).

	Comandi:
	  computer: scrivi nella barra in basso (o premi Invio / T) e poi CREA;  clic sinistro = usa;
	            1-5 = scegli lo slot (di nuovo lo stesso = mani libere);  Q = ultimate;  F = usa
	            in volo: Spazio sale, Ctrl scende
	  telefono: barra in basso, slot da toccare, pulsanti USA e ULTI (la mira va da sola sul nemico
	            davanti a te)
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
for _, name in ipairs({ "Idea", "Use", "Select", "Ulti", "Aim", "Steer", "State", "Notify", "Fx", "Motion" }) do
	R[name] = remotes:WaitForChild(name)
end

local Ui = require(script:WaitForChild("Ui"))
local Anim = require(script:WaitForChild("Anim"))
local fxModule = script:FindFirstChild("Fx")
local okFx, Fx = false, "manca il modulo Fx"
if fxModule then
	okFx, Fx = pcall(require, fxModule)
end
if not okFx then
	warn("[ArenaIdee] effetti non caricati: " .. tostring(Fx))
	Fx = { init = function() end, play = function() end }
end

local fxFolder = Instance.new("Folder")
fxFolder.Name = "ArenaIdeeFxLocali"
fxFolder.Parent = workspace

---------------------------------------------------------------------
-- mira
---------------------------------------------------------------------
local aimParams = RaycastParams.new()
aimParams.FilterType = Enum.RaycastFilterType.Exclude

local function myRoot()
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart")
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

-- telefono: il nemico piu' vicino davanti a te
local function autoAim()
	local hrp = myRoot()
	if not hrp then
		return nil
	end
	local look = hrp.CFrame.LookVector
	local best, bestScore = nil, math.huge
	local a = workspace:FindFirstChild("ArenaIdee")
	local npcs = a and a:FindFirstChild("Npcs")
	if npcs then
		for _, m in ipairs(npcs:GetChildren()) do
			if m:GetAttribute("Team") == "enemies" then
				local p = m:GetPivot().Position
				local d = p - hrp.Position
				local dist = d.Magnitude
				if dist < 140 and dist > 0.1 then
					local facing = d.Unit:Dot(look)
					if facing > 0.2 then
						local score = dist * (2 - facing)
						if score < bestScore then
							best, bestScore = p + Vector3.new(0, 2, 0), score
						end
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

---------------------------------------------------------------------
-- azioni
---------------------------------------------------------------------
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

local function useSelected()
	local sel = Ui.selected()
	if sel and sel > 0 then
		local p = aimPoint()
		faceAim(p)
		R.Use:FireServer(sel, p)
		Ui.markUsed(sel)
	end
end

local function ulti()
	local p = aimPoint()
	faceAim(p)
	R.Ulti:FireServer(p)
end

Ui.init(player, Config, {
	onIdea = function(text)
		R.Idea:FireServer(text)
	end,
	onSelect = function(i)
		R.Select:FireServer(i)
	end,
	onUlt = ulti,
	onUse = useSelected,
})

R.State.OnClientEvent:Connect(function(s)
	if type(s) == "table" then
		Ui.setState(s)
	end
end)

R.Notify.OnClientEvent:Connect(function(text, kind)
	Ui.notify(text, kind)
end)

Fx.init({ player = player, config = Config, folder = fxFolder })
Anim.init()

R.Fx.OnClientEvent:Connect(function(name, data)
	if name == "use" and type(data) == "table" then
		Anim.use(data.model, data.kind, data.style)
	end
	Fx.play(name, data or {})
end)

---------------------------------------------------------------------
-- tastiera e mouse
---------------------------------------------------------------------
local holding = false
local KEYS = {
	[Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3, [Enum.KeyCode.Four] = 4, [Enum.KeyCode.Five] = 5,
	[Enum.KeyCode.KeypadOne] = 1, [Enum.KeyCode.KeypadTwo] = 2, [Enum.KeyCode.KeypadThree] = 3, [Enum.KeyCode.KeypadFour] = 4, [Enum.KeyCode.KeypadFive] = 5,
}

UserInputService.InputBegan:Connect(function(input, processed)
	if Ui.isTyping() then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if not processed then
			holding = true
			useSelected()
		end
		return
	end
	if processed then
		return
	end
	local k = input.KeyCode
	if KEYS[k] then
		R.Select:FireServer(KEYS[k])
	elseif k == Enum.KeyCode.Q then
		ulti()
	elseif k == Enum.KeyCode.F then
		useSelected()
	elseif k == Enum.KeyCode.Return or k == Enum.KeyCode.T then
		task.defer(Ui.focusIdea)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		holding = false
	end
end)

local jumpQueued = false
UserInputService.JumpRequest:Connect(function()
	jumpQueued = true
end)

---------------------------------------------------------------------
-- movimenti speciali mandati dal server (remote "Motion")
---------------------------------------------------------------------
local motion = {
	drive = nil, -- { vel, untilT }      scatto: velocita' fissa per un po'
	push = Vector3.new(), -- spostamento da applicare (calamite, vortici, spinte)
	pushUntil = 0,
	glideUntil = 0,
	jetUntil = 0,
	freezeUntil = 0,
}

local function hum()
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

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
	-- congelato (tempo fermo)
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
	local v = hrp.AssemblyLinearVelocity
	-- scatto
	if motion.drive then
		if now >= motion.drive.untilT then
			motion.drive = nil
		else
			local d = motion.drive.vel
			hrp.AssemblyLinearVelocity = Vector3.new(d.X, d.Y ~= 0 and d.Y or v.Y, d.Z)
			v = hrp.AssemblyLinearVelocity
		end
	end
	-- spinte: si sposta il personaggio (il controllo del passo non le annulla)
	if now < motion.pushUntil then
		local left = motion.pushUntil - now
		local fade = math.clamp(left / 0.35, 0.2, 1)
		hrp.CFrame = hrp.CFrame + motion.push * dt * fade
	end
	-- volo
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
	-- jetpack: sale tenendo premuto salto (sul telefono sale da solo)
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
	-- planata: cade piano e va avanti
	if now < motion.glideUntil and v.Y < -6 then
		local mv = h.MoveDirection * (h.WalkSpeed * 1.6)
		hrp.AssemblyLinearVelocity = Vector3.new(mv.X, -6, mv.Z)
	end
	-- gravita' bassa: quando sei in aria si cade piu' piano
	if char:GetAttribute("LowGravity") and v.Y < 0 then
		hrp.AssemblyLinearVelocity = v + Vector3.new(0, workspace.Gravity * 0.6 * dt, 0)
	end
end

---------------------------------------------------------------------
-- guida dei veicoli e cavalcature
---------------------------------------------------------------------
local steerT = 0
local lastSent = nil
local function stepSteer(dt)
	local char = player.Character
	if not char or not char:GetAttribute("Riding") then
		jumpQueued = false
		return
	end
	steerT = steerT + dt
	if steerT < 1 / 15 and not jumpQueued then
		return
	end
	steerT = 0
	local h = hum()
	local cam = workspace.CurrentCamera
	local move = h and h.MoveDirection or Vector3.new()
	local look = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
	local key = string.format("%.2f %.2f %.2f %.2f", move.X, move.Z, look.X, look.Z)
	if key ~= lastSent or jumpQueued then
		lastSent = key
		R.Steer:FireServer(move, look, jumpQueued)
		jumpQueued = false
	end
end

---------------------------------------------------------------------
-- mira continua (raggi, armi automatiche), tenere premuto, invisibilita'
---------------------------------------------------------------------
local aimT, holdT, invisT = 0, 0, 0
local lastAim = nil
local AIM_KINDS = { beam = true, force = true, shoot = true, mount = true, aura = true }

local function stepAim(dt)
	aimT = aimT + dt
	holdT = holdT + dt
	if aimT >= 0.12 then
		aimT = 0
		local it = Ui.selectedItem()
		if (it and AIM_KINDS[it.kind]) or holding or (player.Character and player.Character:GetAttribute("Riding")) then
			local p = aimPoint()
			if p and (not lastAim or (p - lastAim).Magnitude > 1.5) then
				lastAim = p
				R.Aim:FireServer(p)
			end
		end
	end
	if holding and holdT >= 0.15 then
		holdT = 0
		local it = Ui.selectedItem()
		if it and it.kind ~= "mount" and it.kind ~= "move" then
			useSelected()
		end
	end
end

local function stepInvisible(dt)
	invisT = invisT + dt
	if invisT < 0.25 then
		return
	end
	invisT = 0
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		if c then
			local inv = c:GetAttribute("Invisible")
			local want = 0
			if inv then
				want = (p == player) and 0.6 or 0.92
			end
			if c:GetAttribute("ArenaIdeeLT") ~= want then
				c:SetAttribute("ArenaIdeeLT", want)
				for _, d in ipairs(c:GetDescendants()) do
					if d:IsA("BasePart") then
						d.LocalTransparencyModifier = want
					end
				end
			end
		end
	end
end

RunService.Heartbeat:Connect(function(dt)
	stepMotion(dt)
	stepSteer(dt)
	stepAim(dt)
	stepInvisible(dt)
	Ui.update()
end)

player.CharacterAdded:Connect(function()
	motion.drive = nil
	motion.pushUntil = 0
	motion.glideUntil = 0
	motion.jetUntil = 0
	motion.freezeUntil = 0
end)

Ui.notify("Scrivi una parola e trasformala in un'arma! (casa, drago, spada di fuoco...)", "ult")
