--[[
	ECLIPSE BLADE - script del giocatore.
	- ascolta il tasto (PC / controller) e crea il bottone touch (telefono)
	- sceglie il bersaglio e chiede al server di partire
	- quando il server da' il via, fa partire la scena su questo schermo
]]

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- evita doppioni se lo script arriva due volte
if player:GetAttribute("EclipseBladeClient") then
	return
end
player:SetAttribute("EclipseBladeClient", true)

local Shared = require(script:WaitForChild("Shared"))
local Cutscene = require(script:WaitForChild("Cutscene"))

local Config = Shared.Config
local remotes = Shared.Root:WaitForChild("Remotes")
local requestEvent = remotes:WaitForChild("Request")
local playEvent = remotes:WaitForChild("Play")

local ACTION = "EclipseBlade"
local readyAt = 0

local function aliveCharacter(model)
	if not model or not model:IsA("Model") then
		return nil
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local hrp = model:FindFirstChild("HumanoidRootPart")
	if humanoid and hrp and humanoid.Health > 0 then
		return hrp
	end
	return nil
end

-- il bersaglio migliore: vicino e davanti alla camera
local function findTarget()
	local character = player.Character
	local myRoot = aliveCharacter(character)
	if not myRoot then
		return nil
	end
	local camera = workspace.CurrentCamera
	local look = camera.CFrame.LookVector
	local best = nil
	local bestScore = math.huge
	local seen = {}
	local parts = workspace:GetPartBoundsInRadius(myRoot.Position, Config.Range)
	for i = 1, #parts do
		local part = parts[i]
		if part.Name == "HumanoidRootPart" then
			local model = part.Parent
			if model and model ~= character and not seen[model] then
				seen[model] = true
				local root = aliveCharacter(model)
				local allowed = Config.CanTargetPlayers or Players:GetPlayerFromCharacter(model) == nil
				if root and allowed then
					local delta = root.Position - myRoot.Position
					local distance = delta.Magnitude
					if distance > 0.5 and distance <= Config.Range then
						local score = distance - 25 * look:Dot(delta.Unit)
						if score < bestScore then
							bestScore = score
							best = model
						end
					end
				end
			end
		end
	end
	return best
end

local function tryUse()
	if Cutscene.isRunning() then
		return
	end
	if os.clock() < readyAt then
		return
	end
	local target = findTarget()
	if target then
		requestEvent:FireServer(target)
	end
end

ContextActionService:BindAction(ACTION, function(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		tryUse()
	end
	return Enum.ContextActionResult.Pass
end, true, Config.Key, Config.GamepadKey)
ContextActionService:SetTitle(ACTION, Config.ButtonTitle)
ContextActionService:SetPosition(ACTION, UDim2.new(1, -70, 0, 10))

playEvent.OnClientEvent:Connect(function(info)
	if type(info) ~= "table" then
		return
	end
	if info.attacker and info.attacker == player.Character then
		readyAt = os.clock() + Config.Cooldown
	end
	Cutscene.play(info)
end)

-- conto alla rovescia sul bottone touch
local shown = ""
RunService.Heartbeat:Connect(function()
	local left = readyAt - os.clock()
	local text = Config.ButtonTitle
	if left > 0 then
		text = tostring(math.ceil(left))
	end
	if text ~= shown then
		shown = text
		ContextActionService:SetTitle(ACTION, text)
	end
end)
