--[[
	ECLIPSE BLADE - script del server.

	INSTALLAZIONE: metti questo Script (con tutto quello che contiene) dentro
	ServerScriptService e premi Play. Fa tutto da solo:
	  - sposta i moduli condivisi in ReplicatedStorage.EclipseBlade
	  - consegna lo script del giocatore a tutti
	  - crea un manichino di prova (Config.SpawnTestDummy)

	Il server NON disegna niente: controlla che la mossa sia valida, blocca i due
	personaggi, dice a tutti i client di far partire la scena, applica il danno a
	tempo con i colpi e alla fine rimette tutti al loro posto.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

---------------------------------------------------------------------
-- installazione
---------------------------------------------------------------------
local sharedFolder = script:WaitForChild("Shared")
local clientFolder = script:WaitForChild("Client")
local clientScript = clientFolder:WaitForChild("EclipseBladeClient")

local root = Instance.new("Folder")
root.Name = "EclipseBlade"
sharedFolder.Parent = root

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = root

local requestEvent = Instance.new("RemoteEvent")
requestEvent.Name = "Request"
requestEvent.Parent = remotes

local playEvent = Instance.new("RemoteEvent")
playEvent.Name = "Play"
playEvent.Parent = remotes

root.Parent = ReplicatedStorage

local Config = require(sharedFolder:WaitForChild("Config"))
local Timeline = require(sharedFolder:WaitForChild("Timeline"))
local MoveList = require(sharedFolder:WaitForChild("MoveList"))

-- chi entra da adesso in poi riceve lo script da StarterPlayerScripts...
local starterScripts = StarterPlayer:WaitForChild("StarterPlayerScripts")
if not starterScripts:FindFirstChild(clientScript.Name) then
	clientScript:Clone().Parent = starterScripts
end

-- ...chi e' gia' dentro lo riceve nella PlayerGui (lo script si protegge dai doppioni)
local function deliver(player)
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui or playerGui:FindFirstChild("EclipseBladeLoader") then
		return
	end
	local holder = Instance.new("ScreenGui")
	holder.Name = "EclipseBladeLoader"
	holder.ResetOnSpawn = false
	clientScript:Clone().Parent = holder
	holder.Parent = playerGui
end

local existing = Players:GetPlayers()
for i = 1, #existing do
	deliver(existing[i])
end

---------------------------------------------------------------------
-- utilita'
---------------------------------------------------------------------
local busy = {} -- personaggi dentro una scena
local lastUse = {} -- giocatore -> os.clock() dell'ultimo uso

local function Shared_root_embedded()
	return root:GetAttribute("Embedded") == true
end

local LEAD = 0.25 -- anticipo, cosi' tutti i client partono insieme

local function parts(character)
	if typeof(character) ~= "Instance" or not character:IsA("Model") or not character.Parent then
		return nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not hrp or not hrp:IsA("BasePart") or humanoid.Health <= 0 then
		return nil, nil
	end
	return humanoid, hrp
end

-- altezza del terreno sotto un punto (ignorando i personaggi)
local function groundBelow(position, ignore, fallbackDrop)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(position + Vector3.new(0, 2, 0), Vector3.new(0, -80, 0), params)
	if hit then
		return hit.Position.Y, true
	end
	return position.Y - fallbackDrop, false
end

local function lock(character, humanoid, hrp)
	busy[character] = true
	hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
	hrp.Anchored = true
	humanoid.AutoRotate = false
	if Config.ProtectDuringCutscene then
		local shield = Instance.new("ForceField")
		shield.Name = "EclipseBladeShield"
		shield.Visible = false
		shield.Parent = character
	end
end

local function unlock(character)
	busy[character] = nil
	if not character or not character.Parent then
		return
	end
	local shield = character:FindFirstChild("EclipseBladeShield")
	if shield then
		shield:Destroy()
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if humanoid then
		humanoid.AutoRotate = true
	end
	if hrp and hrp:IsA("BasePart") then
		hrp.Anchored = false
	end
end

---------------------------------------------------------------------
-- la mossa
---------------------------------------------------------------------
--[[
	startScene(attacker, target, moveId, opts) -> durata in secondi (o nil se non parte)
	  attacker, target  modelli con Humanoid (giocatori, bot o NPC)
	  opts.player       giocatore che attacca (per la ricarica); nil = nessuna ricarica
	  opts.ignoreRange  true = nessun controllo di distanza
	  opts.damage       danno totale (default Config.TotalDamage); 0 = scena senza danno
	  opts.noKill       true = alla fine non da' il colpo di grazia
]]
local startScene

local function tryStart(player, target, moveId)
	if Shared_root_embedded() then
		return -- dentro un altro gioco le scene le fa partire solo quel gioco
	end
	return startScene(player.Character, target, moveId, { player = player })
end

startScene = function(attacker, target, moveId, opts)
	opts = opts or {}
	local player = opts.player
	if moveId == nil then
		moveId = MoveList.ids()[1]
	end
	if type(moveId) ~= "string" or not MoveList.has(moveId) then
		return
	end
	local move = MoveList.get(moveId)
	if not move then
		return
	end
	local aHumanoid, aRoot = parts(attacker)
	local tHumanoid, tRoot = parts(target)
	if not aHumanoid or not tHumanoid or attacker == target then
		return
	end
	if busy[attacker] or busy[target] then
		return
	end
	local now = os.clock()
	if player and lastUse[player] and now - lastUse[player] < Config.Cooldown then
		return
	end
	if player and not Config.CanTargetPlayers and Players:GetPlayerFromCharacter(target) then
		return
	end
	local aPos = aRoot.Position
	local tPos = tRoot.Position
	if not opts.ignoreRange and (aPos - tPos).Magnitude > Config.Range + 8 then
		return
	end

	-- lo "stage": origine a terra sotto il bersaglio, -Z = direzione attaccante -> bersaglio
	local flat = Vector3.new(tPos.X - aPos.X, 0, tPos.Z - aPos.Z)
	if flat.Magnitude < 0.5 then
		local look = aRoot.CFrame.LookVector
		flat = Vector3.new(look.X, 0, look.Z)
		if flat.Magnitude < 0.1 then
			flat = Vector3.new(0, 0, -1)
		end
	end
	local dir = flat.Unit
	local ignore = { attacker, target }
	local groundT = groundBelow(tPos, ignore, tHumanoid.HipHeight + tRoot.Size.Y / 2)
	local groundA = groundBelow(aPos, ignore, aHumanoid.HipHeight + aRoot.Size.Y / 2)
	local heightT = math.clamp(tPos.Y - groundT, 0.5, 12)
	local heightA = math.clamp(aPos.Y - groundA, 0.5, 12)
	local origin = Vector3.new(tPos.X, groundT, tPos.Z)
	local stage = CFrame.lookAt(origin, origin + dir)
	local feet = stage:PointToObjectSpace(Vector3.new(aPos.X, groundA, aPos.Z))
	local startOffset = feet - Vector3.new(0, 0, move.StartZ)

	if player then
		lastUse[player] = now
	end
	lock(attacker, aHumanoid, aRoot)
	lock(target, tHumanoid, tRoot)

	local holds = move.Holds
	local hits = move.Hits
	local realDuration = move.RealDuration
	local totalDamage = Config.TotalDamage
	if type(Config.DamageByMove) == "table" and type(Config.DamageByMove[moveId]) == "number" then
		totalDamage = Config.DamageByMove[moveId]
	end
	if type(opts.damage) == "number" then
		totalDamage = opts.damage
	end
	local startHealth = tHumanoid.Health
	local lethal = totalDamage >= startHealth and not opts.noKill

	playEvent:FireAllClients({
		move = moveId,
		attacker = attacker,
		target = target,
		stage = stage,
		heightA = heightA,
		heightT = heightT,
		startOffset = startOffset,
		startTime = workspace:GetServerTimeNow() + LEAD,
		seed = math.random(1, 1000000),
	})

	-- danno a tempo con i colpi (la vita non scende sotto 1 finche' la scena non e' finita)
	for i = 1, #hits do
		local hit = hits[i]
		task.delay(LEAD + Timeline.toReal(holds, hit.t), function()
			if busy[target] and tHumanoid.Parent and tHumanoid.Health > 0 then
				tHumanoid.Health = math.max(1, tHumanoid.Health - totalDamage * hit.f)
			end
		end)
	end

	-- fine scena: tutti al loro posto, poi (se serve) il colpo di grazia
	task.delay(LEAD + realDuration + 0.05, function()
		local function place(character, hrp, height, point, turn)
			if not character.Parent or not hrp.Parent then
				return
			end
			local world = stage:PointToWorldSpace(Vector3.new(point[1], 0, point[3]))
			local groundY, found = groundBelow(world + Vector3.new(0, 30, 0), ignore, 30)
			if found then
				hrp.CFrame = CFrame.new(world.X, groundY + height, world.Z) * stage.Rotation * CFrame.Angles(0, turn, 0)
			end
		end
		place(attacker, aRoot, heightA, move.EndAttacker, move.EndAttackerTurn or 0)
		place(target, tRoot, heightT, move.EndTarget, math.pi)
		unlock(attacker)
		unlock(target)
		if lethal and tHumanoid.Parent and tHumanoid.Health > 0 then
			tHumanoid.Health = 0
		end
	end)
	return LEAD + realDuration + 0.05
end

-- API per gli altri script del server (es. Arena delle Idee):
--   ServerStorage.EclipseBladeApi:Invoke("start", attacker, target, moveId, opts) -> durata
--   ServerStorage.EclipseBladeApi:Invoke("moves") -> lista degli id
--   ServerStorage.EclipseBladeApi:Invoke("embed")  -> spegne tasti e barra di Eclipse Blade
local api = Instance.new("BindableFunction")
api.Name = "EclipseBladeApi"
api.OnInvoke = function(action, a, b, c, d)
	if action == "start" then
		local ok, res = pcall(startScene, a, b, c, d)
		if not ok then
			warn("[EclipseBlade] " .. tostring(res))
			return nil
		end
		return res
	elseif action == "moves" then
		return MoveList.ids()
	elseif action == "embed" then
		root:SetAttribute("Embedded", true)
		return true
	elseif action == "busy" then
		return busy[a] == true
	end
	return nil
end
api.Parent = game:GetService("ServerStorage")

requestEvent.OnServerEvent:Connect(function(player, target, moveId)
	tryStart(player, target, moveId)
end)

Players.PlayerRemoving:Connect(function(player)
	lastUse[player] = nil
end)

---------------------------------------------------------------------
-- manichino di prova
---------------------------------------------------------------------
local function spawnDummy()
	local ok, model = pcall(function()
		return Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	end)
	if not ok or not model then
		warn("[EclipseBlade] non riesco a creare il manichino di prova: " .. tostring(model))
		return
	end
	local position = Vector3.new(0, 6, -24)
	local spawnLocation = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	if spawnLocation then
		position = spawnLocation.Position + Vector3.new(0, 6, -24)
	end
	model.Name = "Manichino"
	model:PivotTo(CFrame.new(position))
	model.Parent = workspace
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayName = "Manichino"
		humanoid.Died:Connect(function()
			task.delay(4, function()
				model:Destroy()
				spawnDummy()
			end)
		end)
	end
end

if Config.SpawnTestDummy then
	-- dentro un altro gioco (Arena delle Idee) niente manichino
	task.delay(2, function()
		if not Shared_root_embedded() and not ReplicatedStorage:FindFirstChild("ArenaIdee") then
			spawnDummy()
		end
	end)
end

print("[EclipseBlade] pronto: " .. tostring(#MoveList.ids()) .. " mosse. Avvicinati a un bersaglio, scegli con " .. Config.PrevKey.Name .. " / " .. Config.NextKey.Name .. " e premi " .. Config.Key.Name .. ".")
