--[[
	Interfaccia di Arena delle Idee (tutta costruita da codice, va bene su computer e telefono):
	  - barra "Scrivi un'idea" in basso al centro
	  - 5 slot con nome dell'oggetto, tipo e attesa (tasti 1-5 o tocco)
	  - pulsante/indicatore dell'ultimate (Q)
	  - vita, ondata, notifiche, descrizione dell'oggetto scelto
	  - sul telefono: pulsanti grandi USA e ULTI
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Ui = {}

local player, config, cb
local gui, ideaBox, slotsFrame, ultButton, ultFill, ultLabel, hpFill, hpLabel, waveLabel, feed, descLabel, useButton
local slots = {}
local state = nil
local readyAt = {} -- uid -> quando torna pronto (os.clock)
local typing = false
local touch = false

local KIND_NAMES = {
	melee = "corpo a corpo", shoot = "sparo", throw = "lancio", bomb = "bomba", uproot = "strappa e lancia",
	summon = "evocazione", mount = "cavalcatura", shield = "scudo", build = "costruzione", trap = "trappola",
	buff = "potenziamento", beam = "raggio", aura = "aura", strike = "colpo dal cielo", move = "movimento",
	transform = "trasformazione", force = "forza",
}
local KIND_COLORS = {
	melee = Color3.fromRGB(235, 90, 80), shoot = Color3.fromRGB(255, 170, 60), throw = Color3.fromRGB(240, 200, 90),
	bomb = Color3.fromRGB(255, 110, 40), uproot = Color3.fromRGB(170, 120, 70), summon = Color3.fromRGB(150, 110, 255),
	mount = Color3.fromRGB(90, 200, 255), shield = Color3.fromRGB(120, 180, 255), build = Color3.fromRGB(190, 160, 120),
	trap = Color3.fromRGB(200, 90, 200), buff = Color3.fromRGB(110, 230, 120), beam = Color3.fromRGB(255, 80, 200),
	aura = Color3.fromRGB(255, 230, 110), strike = Color3.fromRGB(120, 200, 255), move = Color3.fromRGB(100, 255, 220),
	transform = Color3.fromRGB(255, 140, 220), force = Color3.fromRGB(170, 140, 255),
}
local NOTE_COLORS = {
	info = Color3.fromRGB(235, 235, 245), warn = Color3.fromRGB(255, 170, 90), ult = Color3.fromRGB(255, 215, 90),
	feed = Color3.fromRGB(170, 200, 255), good = Color3.fromRGB(130, 255, 150), bad = Color3.fromRGB(255, 110, 110),
}

---------------------------------------------------------------------
-- piccoli aiuti per costruire
---------------------------------------------------------------------
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do
		o[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end

local function corner(parent, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r or 10) }, parent)
end

local function stroke(parent, color, thick, transp)
	return new("UIStroke", { Color = color or Color3.new(1, 1, 1), Thickness = thick or 1.5, Transparency = transp or 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end

local function panel(props, parent)
	local f = new("Frame", {
		BackgroundColor3 = Color3.fromRGB(18, 18, 28),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
	}, parent)
	for k, v in pairs(props) do
		f[k] = v
	end
	corner(f, 12)
	stroke(f, Color3.fromRGB(255, 255, 255), 1.2, 0.8)
	return f
end

local function label(props, parent)
	local l = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		TextStrokeTransparency = 0.6,
	}, parent)
	for k, v in pairs(props) do
		l[k] = v
	end
	return l
end

---------------------------------------------------------------------
-- costruzione
---------------------------------------------------------------------
local function buildIdeaBar()
	local bar = panel({
		Name = "Idea",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -112),
		Size = UDim2.new(0.5, 0, 0, 46),
	}, gui)
	new("UISizeConstraint", { MinSize = Vector2.new(280, 40), MaxSize = Vector2.new(620, 52) }, bar)
	ideaBox = new("TextBox", {
		Name = "Box",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, -110, 1, 0),
		Font = Enum.Font.GothamMedium,
		PlaceholderText = "Scrivi un'idea... (casa, drago, spada di fuoco)",
		PlaceholderColor3 = Color3.fromRGB(160, 160, 180),
		Text = "",
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false,
	}, bar)
	local send = new("TextButton", {
		Name = "Send",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -6, 0.5, 0),
		Size = UDim2.new(0, 88, 1, -10),
		BackgroundColor3 = Color3.fromRGB(255, 190, 60),
		Font = Enum.Font.GothamBlack,
		Text = "CREA",
		TextColor3 = Color3.fromRGB(30, 20, 10),
		TextSize = 18,
		AutoButtonColor = true,
	}, bar)
	corner(send, 9)
	-- pulsante "IDEE": suggerimenti presi a caso dall'archivio
	local tips = new("TextButton", {
		Name = "Tips",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -100, 0.5, 0),
		Size = UDim2.new(0, 64, 1, -10),
		BackgroundColor3 = Color3.fromRGB(70, 60, 110),
		Font = Enum.Font.GothamBlack,
		Text = "IDEE",
		TextColor3 = Color3.new(1, 1, 1),
		TextSize = 15,
	}, bar)
	corner(tips, 9)
	ideaBox.Size = UDim2.new(1, -180, 1, 0)
	tips.Activated:Connect(function()
		Ui.toggleTips()
	end)
	local function submit()
		local text = ideaBox.Text
		ideaBox.Text = ""
		if string.len(text) > 0 then
			cb.onIdea(text)
		end
	end
	send.Activated:Connect(submit)
	ideaBox.FocusLost:Connect(function(enter)
		typing = false
		if enter then
			submit()
		end
	end)
	ideaBox.Focused:Connect(function()
		typing = true
	end)
end

local function buildSlots()
	slotsFrame = new("Frame", {
		Name = "Slots",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.new(0, 5 * 96 + 4 * 8, 0, 92),
		BackgroundTransparency = 1,
	}, gui)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, slotsFrame)
	new("UIScale", { Name = "Scale", Scale = 1 }, slotsFrame)
	for i = 1, (config.MaxSlots or 5) do
		local b = new("TextButton", {
			Name = "Slot" .. i,
			LayoutOrder = i,
			Size = UDim2.new(0, 96, 0, 92),
			BackgroundColor3 = Color3.fromRGB(18, 18, 28),
			BackgroundTransparency = 0.25,
			Text = "",
			AutoButtonColor = false,
		}, slotsFrame)
		corner(b, 12)
		local st = stroke(b, Color3.new(1, 1, 1), 2, 0.75)
		local key = label({ Name = "Key", Position = UDim2.new(0, 6, 0, 4), Size = UDim2.new(0, 18, 0, 18), Text = tostring(i), TextColor3 = Color3.fromRGB(200, 200, 215), TextXAlignment = Enum.TextXAlignment.Left }, b)
		local chip = new("Frame", { Name = "Chip", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 6), Size = UDim2.new(0, 14, 0, 14), BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1) }, b)
		corner(chip, 7)
		local name = label({ Name = "Name", Position = UDim2.new(0, 6, 0, 24), Size = UDim2.new(1, -12, 0, 34), Text = "", TextWrapped = true }, b)
		local kind = label({ Name = "Kind", Position = UDim2.new(0, 6, 1, -26), Size = UDim2.new(1, -12, 0, 16), Text = "", Font = Enum.Font.GothamMedium, TextColor3 = Color3.fromRGB(190, 190, 210) }, b)
		local uses = label({ Name = "Uses", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -6, 1, -4), Size = UDim2.new(0, 30, 0, 14), Text = "", TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Color3.fromRGB(255, 220, 120) }, b)
		local shade = new("Frame", { Name = "Cooldown", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 3 }, b)
		corner(shade, 12)
		local cdText = label({ Name = "Wait", Size = UDim2.new(1, 0, 1, 0), Text = "", ZIndex = 4, TextSize = 26, TextScaled = false }, b)
		b.Activated:Connect(function()
			cb.onSelect(i)
		end)
		slots[i] = { button = b, stroke = st, key = key, chip = chip, name = name, kind = kind, uses = uses, shade = shade, wait = cdText }
	end
end

local function buildUlt()
	ultButton = new("TextButton", {
		Name = "Ult",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.new(0, 96, 0, 96),
		BackgroundColor3 = Color3.fromRGB(30, 22, 40),
		BackgroundTransparency = 0.15,
		Text = "",
		AutoButtonColor = false,
	}, gui)
	corner(ultButton, 48)
	stroke(ultButton, Color3.fromRGB(255, 215, 90), 3, 0.3)
	ultFill = new("Frame", { Name = "Fill", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = Color3.fromRGB(255, 200, 70), BackgroundTransparency = 0.35, BorderSizePixel = 0 }, ultButton)
	corner(ultFill, 48)
	ultLabel = label({ Name = "Text", Size = UDim2.new(1, -14, 0.5, 0), Position = UDim2.new(0, 7, 0.25, 0), Text = "ULTI", ZIndex = 2 }, ultButton)
	label({ Name = "Key", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -6), Size = UDim2.new(0, 30, 0, 14), Text = touch and "" or "Q", ZIndex = 2, TextColor3 = Color3.fromRGB(230, 230, 240) }, ultButton)
	ultButton.Activated:Connect(function()
		cb.onUlt()
	end)
end

local function buildHud()
	local hp = panel({ Name = "Vita", Position = UDim2.new(0, 16, 1, -58), AnchorPoint = Vector2.new(0, 0), Size = UDim2.new(0, 230, 0, 26) }, gui)
	hpFill = new("Frame", { Name = "Fill", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(90, 220, 110), BorderSizePixel = 0 }, hp)
	corner(hpFill, 12)
	hpLabel = label({ Name = "Text", Size = UDim2.new(1, 0, 1, -6), Position = UDim2.new(0, 0, 0, 3), Text = "", ZIndex = 2 }, hp)

	waveLabel = label({ Name = "Ondata", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.new(0, 360, 0, 30), Text = "" }, gui)

	descLabel = label({
		Name = "Descrizione",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -162),
		Size = UDim2.new(0.6, 0, 0, 22),
		Font = Enum.Font.GothamMedium,
		Text = "",
		TextColor3 = Color3.fromRGB(230, 230, 240),
	}, gui)
	new("UISizeConstraint", { MaxSize = Vector2.new(700, 24) }, descLabel)

	feed = new("Frame", { Name = "Notifiche", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 50), Size = UDim2.new(0, 320, 0, 260), BackgroundTransparency = 1 }, gui)
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Top, HorizontalAlignment = Enum.HorizontalAlignment.Right }, feed)

	if touch then
		useButton = new("TextButton", {
			Name = "Usa",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -124, 1, -40),
			Size = UDim2.new(0, 86, 0, 86),
			BackgroundColor3 = Color3.fromRGB(235, 90, 80),
			BackgroundTransparency = 0.1,
			Font = Enum.Font.GothamBlack,
			Text = "USA",
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 22,
		}, gui)
		corner(useButton, 43)
		stroke(useButton, Color3.new(1, 1, 1), 2, 0.4)
		useButton.Activated:Connect(function()
			cb.onUse()
		end)
	end
end

---------------------------------------------------------------------
-- suggerimenti
---------------------------------------------------------------------
local tipsPanel = nil
local MOD_TIPS = { " di fuoco", " gigante", " d'oro", " di ghiaccio", " fantasma", " turbo", " elettrico", " mini" }
local COUNT_TIPS = { "tre ", "due " }
local TEMPLATE_TIPS = { "pioggia di ", "esercito di ", "ulti " }
local archivio = nil

local function randomIdeas(n)
	if not archivio then
		local ok, res = pcall(function()
			local a = require(game:GetService("ReplicatedStorage"):WaitForChild("ArenaIdee"):WaitForChild("Shared"):WaitForChild("Archivio"))
			a.load()
			return a
		end)
		archivio = ok and res or false
	end
	local out = {}
	local items = archivio and archivio.Items or nil
	for i = 1, n do
		local word = "casa"
		if items and #items > 0 then
			local e = items[math.random(1, #items)]
			word = string.lower(e.name or e.id)
		end
		local r = math.random()
		if r < 0.18 then
			word = word .. MOD_TIPS[math.random(1, #MOD_TIPS)]
		elseif r < 0.24 then
			word = TEMPLATE_TIPS[math.random(1, #TEMPLATE_TIPS)] .. word
		elseif r < 0.28 then
			word = COUNT_TIPS[math.random(1, #COUNT_TIPS)] .. word
		end
		out[i] = word
	end
	return out
end

local function fillTips()
	for _, c in ipairs(tipsPanel.List:GetChildren()) do
		if c:IsA("TextButton") then
			c:Destroy()
		end
	end
	local list = randomIdeas(12)
	for i = 1, #list do
		local word = list[i]
		local b = new("TextButton", {
			Name = "Tip" .. i,
			LayoutOrder = i,
			Size = UDim2.new(0, 0, 0, 34),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundColor3 = Color3.fromRGB(40, 36, 60),
			Font = Enum.Font.GothamBold,
			Text = "  " .. word .. "  ",
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 16,
		}, tipsPanel.List)
		corner(b, 8)
		b.Activated:Connect(function()
			tipsPanel.Visible = false
			cb.onIdea(word)
		end)
	end
end

function Ui.toggleTips()
	if not tipsPanel then
		tipsPanel = panel({
			Name = "Suggerimenti",
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.new(0.5, 0, 0, 150),
			Visible = false,
		}, gui)
		new("UISizeConstraint", { MinSize = Vector2.new(280, 120), MaxSize = Vector2.new(620, 170) }, tipsPanel)
		label({ Name = "Title", Position = UDim2.new(0, 12, 0, 6), Size = UDim2.new(1, -110, 0, 20), Text = "Prova a scrivere... (tocca per crearla)", TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamMedium }, tipsPanel)
		local more = new("TextButton", { Name = "More", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 4), Size = UDim2.new(0, 90, 0, 26), BackgroundColor3 = Color3.fromRGB(255, 190, 60), Font = Enum.Font.GothamBlack, Text = "ALTRE", TextColor3 = Color3.fromRGB(30, 20, 10), TextSize = 14 }, tipsPanel)
		corner(more, 8)
		more.Activated:Connect(fillTips)
		local list = new("Frame", { Name = "List", Position = UDim2.new(0, 10, 0, 34), Size = UDim2.new(1, -20, 1, -40), BackgroundTransparency = 1 }, tipsPanel)
		new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Wraps = true, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	end
	local bar = gui:FindFirstChild("Idea")
	if bar then
		tipsPanel.Position = UDim2.new(bar.Position.X.Scale, bar.Position.X.Offset, bar.Position.Y.Scale, bar.Position.Y.Offset - 56)
	end
	tipsPanel.Visible = not tipsPanel.Visible
	if tipsPanel.Visible then
		fillTips()
	end
end

-- telefono: tutto un po' piu' piccolo e la barra delle idee piu' in alto
local function layout()
	local cam = workspace.CurrentCamera
	local size = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local scale = math.clamp(size.X / 760, 0.6, 1)
	slotsFrame.Scale.Scale = scale
	if touch then
		slotsFrame.Position = UDim2.new(0.5, -40, 1, -8)
		ultButton.Position = UDim2.new(1, -12, 1, -140)
		ultButton.Size = UDim2.new(0, 78, 0, 78)
	end
	local bar = gui:FindFirstChild("Idea")
	if bar then
		bar.Position = UDim2.new(0.5, touch and -40 or 0, 1, -(92 * scale + 22))
	end
	descLabel.Position = UDim2.new(0.5, 0, 1, -(92 * scale + 76))
end

---------------------------------------------------------------------
-- pubblico
---------------------------------------------------------------------
function Ui.init(p, cfg, callbacks)
	player = p
	config = cfg
	cb = callbacks
	touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	local pg = player:FindFirstChildOfClass("PlayerGui")
	local old = pg and pg:FindFirstChild("ArenaIdeeUI")
	if old then
		old:Destroy()
	end
	gui = new("ScreenGui", { Name = "ArenaIdeeUI", ResetOnSpawn = false, IgnoreGuiInset = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, nil)
	buildIdeaBar()
	buildSlots()
	buildUlt()
	buildHud()
	gui.Parent = pg
	layout()
	local cam = workspace.CurrentCamera
	if cam then
		cam:GetPropertyChangedSignal("ViewportSize"):Connect(layout)
	end
	Ui.setState({ slots = {}, selected = 0, ult = { label = "", desc = "" } })
end

function Ui.isTyping()
	return typing or UserInputService:GetFocusedTextBox() ~= nil
end

function Ui.focusIdea()
	if ideaBox then
		ideaBox:CaptureFocus()
	end
end

function Ui.isTouch()
	return touch
end

function Ui.selected()
	return state and state.selected or 0
end

function Ui.selectedItem()
	if not state or not state.slots then
		return nil
	end
	return state.slots[state.selected] or nil
end

function Ui.setState(s)
	state = s
	local now = os.clock()
	for i = 1, #slots do
		local ui = slots[i]
		local it = s.slots and s.slots[i]
		if it then
			ui.name.Text = it.label or "?"
			ui.kind.Text = KIND_NAMES[it.kind] or it.kind or ""
			ui.chip.BackgroundColor3 = it.color or KIND_COLORS[it.kind] or Color3.new(1, 1, 1)
			ui.uses.Text = (it.uses and it.uses > 0) and ("x" .. it.uses) or ""
			readyAt[it.uid] = now + (it.wait or 0)
			ui.uid = it.uid
			ui.cd = it.cd or 1
		else
			ui.name.Text = ""
			ui.kind.Text = ""
			ui.uses.Text = ""
			ui.chip.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
			ui.uid = nil
		end
		local sel = (s.selected == i)
		ui.stroke.Color = sel and Color3.fromRGB(255, 210, 80) or Color3.new(1, 1, 1)
		ui.stroke.Transparency = sel and 0 or 0.75
		ui.stroke.Thickness = sel and 3 or 2
	end
	local it = Ui.selectedItem()
	descLabel.Text = it and it.desc or ""
	if s.ult then
		ultLabel.Text = string.upper(s.ult.label or "ULTI")
	end
	if useButton then
		useButton.Text = s.riding and "SCENDI" or "USA"
	end
end

-- dopo un uso: il server manda lo stato, ma l'attesa parte subito anche qui
function Ui.markUsed(i)
	local ui = slots[i]
	if ui and ui.uid then
		readyAt[ui.uid] = os.clock() + (ui.cd or 1)
	end
end

function Ui.notify(text, kind)
	if not feed then
		return
	end
	local n = #feed:GetChildren()
	if n > 8 then
		local oldest, order = nil, math.huge
		for _, c in ipairs(feed:GetChildren()) do
			if c:IsA("TextLabel") and c.LayoutOrder < order then
				oldest, order = c, c.LayoutOrder
			end
		end
		if oldest then
			oldest:Destroy()
		end
	end
	local l = new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundColor3 = Color3.fromRGB(15, 15, 25),
		BackgroundTransparency = 0.35,
		Font = Enum.Font.GothamBold,
		Text = "  " .. tostring(text) .. "  ",
		TextColor3 = NOTE_COLORS[kind] or NOTE_COLORS.info,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Right,
		AutomaticSize = Enum.AutomaticSize.X,
		LayoutOrder = math.floor(os.clock() * 100),
	}, feed)
	corner(l, 8)
	task.delay(5, function()
		if l.Parent then
			local t = TweenService:Create(l, TweenInfo.new(0.6), { TextTransparency = 1, BackgroundTransparency = 1 })
			t:Play()
			task.delay(0.65, function()
				l:Destroy()
			end)
		end
	end)
end

function Ui.update()
	local now = os.clock()
	for i = 1, #slots do
		local ui = slots[i]
		if ui.uid then
			local left = (readyAt[ui.uid] or 0) - now
			if left > 0 then
				ui.shade.Size = UDim2.new(1, 0, math.clamp(left / math.max(ui.cd or 1, 0.1), 0, 1), 0)
				ui.wait.Text = left >= 1 and tostring(math.ceil(left)) or string.format("%.1f", left)
			else
				ui.shade.Size = UDim2.new(1, 0, 0, 0)
				ui.wait.Text = ""
			end
		else
			ui.shade.Size = UDim2.new(1, 0, 0, 0)
			ui.wait.Text = ""
		end
	end
	-- ultimate
	local charge = player:GetAttribute("UltCharge") or 0
	ultFill.Size = UDim2.new(1, 0, math.clamp(charge / 100, 0, 1), 0)
	ultFill.BackgroundTransparency = charge >= 100 and (0.1 + 0.2 * math.abs(math.sin(now * 5))) or 0.35
	-- vita
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		local f = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
		hpFill.Size = UDim2.new(f, 0, 1, 0)
		hpFill.BackgroundColor3 = Color3.fromRGB(255, 80, 70):Lerp(Color3.fromRGB(90, 220, 110), f)
		hpLabel.Text = math.floor(hum.Health + 0.5) .. " / " .. math.floor(hum.MaxHealth + 0.5)
	end
	-- ondata
	local wave = workspace:GetAttribute("Wave")
	local wstate = workspace:GetAttribute("WaveState")
	local left = workspace:GetAttribute("WaveLeft")
	if wave and wave > 0 then
		if wstate == "break" then
			waveLabel.Text = "Prossima ondata: " .. (wave + 1)
		else
			waveLabel.Text = "Ondata " .. wave .. ((left and left > 0) and ("  -  nemici: " .. left) or "")
		end
	else
		waveLabel.Text = ""
	end
end

return Ui
