--[[
	ECLIPSE BLADE - script del giocatore.
	- tiene la mossa scelta (tasti Q / R, frecce della barra in basso, oppure
	  l'attributo "EclipseBladeMove" del Player, che altri tuoi script possono scrivere)
	- ascolta il tasto d'attacco (PC / controller) e crea il bottone touch (telefono)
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
local Moves = Shared.Moves
local remotes = Shared.Root:WaitForChild("Remotes")
local requestEvent = remotes:WaitForChild("Request")
local playEvent = remotes:WaitForChild("Play")

local ACTION = "EclipseBlade"
local ACTION_PREV = "EclipseBladePrev"
local ACTION_NEXT = "EclipseBladeNext"
local ATTRIBUTE = "EclipseBladeMove"

local readyAt = 0

-- dentro un altro gioco (es. Arena delle Idee) le scene le fa partire quel gioco:
-- niente tasti, bottone touch o barra delle mosse di Eclipse Blade
local embedded = Shared.Root:GetAttribute("Embedded") == true
	or game:GetService("ReplicatedStorage"):WaitForChild("ArenaIdee", 3) ~= nil

---------------------------------------------------------------------
-- mossa scelta
---------------------------------------------------------------------
local ids = Moves.ids()
local selected = 1

local function currentId()
	return ids[selected]
end

local function currentMove()
	return Moves.get(currentId())
end

local onSelectionChanged = nil -- la barra in basso si aggancia qui

local function choose(index)
	if #ids == 0 then
		return
	end
	selected = ((index - 1) % #ids) + 1
	if player:GetAttribute(ATTRIBUTE) ~= currentId() then
		player:SetAttribute(ATTRIBUTE, currentId())
	end
	if onSelectionChanged then
		onSelectionChanged()
	end
end

player:GetAttributeChangedSignal(ATTRIBUTE):Connect(function()
	local wanted = player:GetAttribute(ATTRIBUTE)
	if wanted == currentId() then
		return
	end
	for i = 1, #ids do
		if ids[i] == wanted then
			choose(i)
			return
		end
	end
end)

---------------------------------------------------------------------
-- bersaglio
---------------------------------------------------------------------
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
	local id = currentId()
	if not id then
		return
	end
	local target = findTarget()
	if target then
		requestEvent:FireServer(target, id)
	end
end

---------------------------------------------------------------------
-- tasti
---------------------------------------------------------------------
if not embedded then
ContextActionService:BindAction(ACTION, function(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		tryUse()
	end
	return Enum.ContextActionResult.Pass
end, true, Config.Key, Config.GamepadKey)
ContextActionService:SetPosition(ACTION, UDim2.new(1, -70, 0, 10))

ContextActionService:BindAction(ACTION_PREV, function(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		choose(selected - 1)
	end
	return Enum.ContextActionResult.Pass
end, false, Config.PrevKey, Config.GamepadPrevKey)

ContextActionService:BindAction(ACTION_NEXT, function(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		choose(selected + 1)
	end
	return Enum.ContextActionResult.Pass
end, false, Config.NextKey, Config.GamepadNextKey)
end

---------------------------------------------------------------------
-- barra in basso: ◀  NOME DELLA MOSSA  ▶
---------------------------------------------------------------------
local nameLabel = nil
local countLabel = nil

if Config.ShowMoveBar and #ids > 1 and not embedded then
	local playerGui = player:WaitForChild("PlayerGui")
	local old = playerGui:FindFirstChild("EclipseBladeHud")
	if old then
		old:Destroy()
	end
	local hud = Instance.new("ScreenGui")
	hud.Name = "EclipseBladeHud"
	hud.ResetOnSpawn = false
	hud.DisplayOrder = 20

	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -14)
	bar.Size = UDim2.fromOffset(330, 46)
	bar.BackgroundColor3 = Color3.fromRGB(14, 12, 24)
	bar.BackgroundTransparency = 0.25
	bar.BorderSizePixel = 0
	bar.Parent = hud
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = bar

	local function arrow(name, text, anchorX, action)
		local button = Instance.new("TextButton")
		button.Name = name
		button.AnchorPoint = Vector2.new(anchorX, 0.5)
		button.Position = UDim2.new(anchorX, 0, 0.5, 0)
		button.Size = UDim2.fromOffset(50, 46)
		button.BackgroundTransparency = 1
		button.Font = Enum.Font.GothamBold
		button.TextSize = 22
		button.TextColor3 = Color3.new(1, 1, 1)
		button.Text = text
		button.Parent = bar
		button.Activated:Connect(action)
		return button
	end
	arrow("Prev", "<", 0, function()
		choose(selected - 1)
	end)
	arrow("Next", ">", 1, function()
		choose(selected + 1)
	end)

	nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "MoveName"
	nameLabel.AnchorPoint = Vector2.new(0.5, 0)
	nameLabel.Position = UDim2.new(0.5, 0, 0, 5)
	nameLabel.Size = UDim2.new(1, -110, 0, 22)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextSize = 17
	nameLabel.TextColor3 = Color3.new(1, 1, 1)
	nameLabel.Text = ""
	nameLabel.Parent = bar

	countLabel = Instance.new("TextLabel")
	countLabel.Name = "MoveCount"
	countLabel.AnchorPoint = Vector2.new(0.5, 1)
	countLabel.Position = UDim2.new(0.5, 0, 1, -4)
	countLabel.Size = UDim2.new(1, -110, 0, 14)
	countLabel.BackgroundTransparency = 1
	countLabel.Font = Enum.Font.Gotham
	countLabel.TextSize = 12
	countLabel.TextColor3 = Color3.fromRGB(190, 184, 214)
	countLabel.Text = ""
	countLabel.Parent = bar

	hud.Parent = playerGui
end

local shownTitle = ""

local function refresh()
	local move = currentMove()
	local left = readyAt - os.clock()
	local title = "?"
	if move then
		title = move.Button
	end
	if left > 0 then
		title = tostring(math.ceil(left))
	end
	if title ~= shownTitle then
		shownTitle = title
		ContextActionService:SetTitle(ACTION, title)
	end
	if nameLabel and move then
		nameLabel.Text = move.Name
		local hint = tostring(selected) .. " / " .. tostring(#ids) .. "   [" .. Config.PrevKey.Name .. "]  [" .. Config.NextKey.Name .. "]  cambia   [" .. Config.Key.Name .. "]  usa"
		if left > 0 then
			hint = "pronta tra " .. tostring(math.ceil(left)) .. " s"
		end
		countLabel.Text = hint
	end
end

onSelectionChanged = refresh

-- mossa iniziale: quella gia' scritta nell'attributo (se valida), altrimenti la prima
local initial = 1
local wantedAtStart = player:GetAttribute(ATTRIBUTE)
for i = 1, #ids do
	if ids[i] == wantedAtStart then
		initial = i
	end
end
choose(initial)

playEvent.OnClientEvent:Connect(function(info)
	if type(info) ~= "table" then
		return
	end
	if info.attacker and info.attacker == player.Character then
		readyAt = os.clock() + Config.Cooldown
	end
	Cutscene.play(info)
end)

-- conto alla rovescia (bottone touch e barra)
local lastShownSecond = -1
RunService.Heartbeat:Connect(function()
	local second = math.ceil(math.max(readyAt - os.clock(), 0))
	if second ~= lastShownSecond then
		lastShownSecond = second
		refresh()
	end
end)
