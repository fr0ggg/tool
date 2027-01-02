--[[
	HUD of Arena delle Idee (PvP), built in code, English text. Works on computer and phone.

	  top center      phase pill + timer (FINALE = red pulse), scoreboard with all fighters
	  top right       kill feed (4 rows)
	  center          announcements (one at a time, queued by priority), +100 / +40 popups
	  bottom center   3 idea slots + weapon chip, health bar, Inspiration bar with cost preview,
	                  text box + CREATE (cost) button, 3 suggestion chips (one tap = create)
	  bottom right    FINISHER (charge), DASH, PUNCH (phone)
	  top left        coins, SHOP (finisher moves), DIARY (ideas discovered)
	  results         podium list, your place, coins, next round
	The text a player types is never shown to anyone else: only archive labels arrive from the server.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local StarterGui = game:GetService("StarterGui")

local Ui = {}

local player, config, cb
local gui
local touch = false
local typing = false
local state = nil
local stateAt = 0
local phase, phaseEnd, finale = "lobby", 0, false
local scores = {}
local suggestions = {}

-- palette
local C = {
	ink = Color3.fromRGB(20, 18, 34),
	panel = Color3.fromRGB(30, 28, 52),
	white = Color3.fromRGB(255, 255, 255),
	gold = Color3.fromRGB(255, 205, 60),
	insp = Color3.fromRGB(110, 200, 255),
	insp2 = Color3.fromRGB(170, 120, 255),
	hp = Color3.fromRGB(110, 235, 120),
	bad = Color3.fromRGB(255, 80, 90),
	good = Color3.fromRGB(120, 255, 150),
	finale = Color3.fromRGB(255, 95, 60),
}
local TITLE = Enum.Font.LuckiestGuy
local BODY = Enum.Font.FredokaOne

---------------------------------------------------------------------
-- building helpers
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
	return new("UICorner", { CornerRadius = r or UDim.new(0, 12) }, parent)
end

local function stroke(parent, thick, color, transp)
	return new("UIStroke", { Thickness = thick or 2.5, Color = color or C.ink, Transparency = transp or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
end

local function textStroke(parent, thick)
	return new("UIStroke", { Thickness = thick or 2, Color = C.ink, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, parent)
end

local function gradient(parent, top, bottom)
	return new("UIGradient", { Rotation = 90, Color = ColorSequence.new(top, bottom) }, parent)
end

local function panel(props, parent)
	local f = new("Frame", { BackgroundColor3 = C.panel, BackgroundTransparency = 0.12, BorderSizePixel = 0 }, parent)
	for k, v in pairs(props) do
		f[k] = v
	end
	corner(f)
	stroke(f, 2.5)
	return f
end

local function text(props, parent)
	local l = new("TextLabel", {
		BackgroundTransparency = 1,
		Font = BODY,
		TextColor3 = C.white,
		TextScaled = true,
	}, parent)
	for k, v in pairs(props) do
		l[k] = v
	end
	textStroke(l, props.Font == TITLE and 3 or 2)
	return l
end

local function button(props, parent, onClick)
	local b = new("TextButton", {
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Font = TITLE,
		TextColor3 = C.white,
		TextScaled = true,
		Text = "",
	}, parent)
	for k, v in pairs(props) do
		b[k] = v
	end
	corner(b)
	stroke(b, 3)
	textStroke(b, 2.5)
	new("UIPadding", { PaddingTop = UDim.new(0.12, 0), PaddingBottom = UDim.new(0.12, 0), PaddingLeft = UDim.new(0.08, 0), PaddingRight = UDim.new(0.08, 0) }, b)
	local scale = new("UIScale", {}, b)
	b.MouseEnter:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1.06 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play()
	end)
	b.Activated:Connect(function()
		scale.Scale = 0.9
		TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		if cb.sound then
			cb.sound("click")
		end
		if onClick then
			onClick()
		end
	end)
	return b
end

local function pop(o, from)
	local s = o:FindFirstChildOfClass("UIScale") or new("UIScale", {}, o)
	s.Scale = from or 0.6
	TweenService:Create(s, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local function fmtTime(sec)
	sec = math.max(0, math.ceil(sec))
	return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
end

---------------------------------------------------------------------
-- top: timer + scoreboard
---------------------------------------------------------------------
local timerPill, phaseLabel, timeLabel, scoreRow
local scoreEntries = {}

local PHASE_NAMES = { lobby = "ROUND STARTS IN", countdown = "GET READY", round = "ROUND", results = "RESULTS" }

local function buildTop()
	local inset = GuiService:GetGuiInset()
	timerPill = panel({
		Name = "Timer",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, inset.Y + 6),
		Size = UDim2.fromOffset(200, 58),
	}, gui)
	gradient(timerPill, Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 190, 215))
	phaseLabel = text({ Size = UDim2.new(1, -16, 0.34, 0), Position = UDim2.new(0, 8, 0, 4), Font = TITLE, Text = "ROUND STARTS IN", TextColor3 = C.gold }, timerPill)
	timeLabel = text({ Size = UDim2.new(1, -16, 0.58, 0), Position = UDim2.new(0, 8, 0.38, 0), Font = TITLE, Text = "0:00" }, timerPill)
	scoreRow = new("Frame", {
		Name = "Scores",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, inset.Y + 70),
		Size = UDim2.fromOffset(520, 30),
		BackgroundTransparency = 1,
	}, gui)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, scoreRow)
end

local function renderScores()
	for i = 1, math.max(#scores, #scoreEntries) do
		local s = scores[i]
		local e = scoreEntries[i]
		if s and not e then
			e = panel({ Size = UDim2.fromOffset(122, 28), LayoutOrder = i }, scoreRow)
			e.BackgroundTransparency = 0.25
			local dot = new("Frame", { Name = "Dot", Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 7, 0.5, -7), BorderSizePixel = 0 }, e)
			corner(dot, UDim.new(1, 0))
			stroke(dot, 2)
			text({ Name = "Title", Size = UDim2.new(1, -66, 0.8, 0), Position = UDim2.new(0, 26, 0.1, 0), TextXAlignment = Enum.TextXAlignment.Left }, e)
			text({ Name = "Pts", Size = UDim2.new(0, 38, 0.8, 0), Position = UDim2.new(1, -42, 0.1, 0), Font = TITLE, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = C.gold }, e)
			scoreEntries[i] = e
		end
		if e then
			e.Visible = s ~= nil
			if s then
				e.Dot.BackgroundColor3 = typeof(s.color) == "Color3" and s.color or C.white
				local pen = (s.me and state and state.pen) and " ✎" or ""
				e.Title.Text = (s.bot and "🤖 " or "") .. tostring(s.name) .. pen
				e.Pts.Text = tostring(s.points or 0)
				local st = e:FindFirstChildOfClass("UIStroke")
				if st then
					st.Color = s.me and C.gold or C.ink
					st.Thickness = s.me and 3 or 2.5
				end
			end
		end
	end
end

---------------------------------------------------------------------
-- kill feed
---------------------------------------------------------------------
local feedFrame
local feedRows = {}

local function buildFeed()
	local inset = GuiService:GetGuiInset()
	feedFrame = new("Frame", {
		Name = "Feed",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, inset.Y + 8),
		Size = UDim2.fromOffset(330, 140),
		BackgroundTransparency = 1,
	}, gui)
	new("UIListLayout", { Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }, feedFrame)
end

local feedOrder = 0
local function feedRow(parts)
	feedOrder = feedOrder + 1
	local row = panel({ Size = UDim2.fromOffset(330, 30), LayoutOrder = feedOrder, AutomaticSize = Enum.AutomaticSize.None }, feedFrame)
	row.BackgroundTransparency = 0.3
	local rich = {}
	for i = 1, #parts do
		local p = parts[i]
		local c = p[2] or C.white
		rich[#rich + 1] = string.format('<font color="rgb(%d,%d,%d)">%s</font>', math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255), p[1])
	end
	local l = text({ Size = UDim2.new(1, -14, 0.8, 0), Position = UDim2.new(0, 7, 0.1, 0), RichText = true, Text = table.concat(rich, " "), TextXAlignment = Enum.TextXAlignment.Right }, row)
	l.TextScaled = true
	pop(row, 0.7)
	feedRows[#feedRows + 1] = { row = row, t = os.clock() }
	local max = touch and 3 or 4
	while #feedRows > max do
		local old = table.remove(feedRows, 1)
		old.row:Destroy()
	end
end

local function escape(s)
	s = tostring(s or "")
	s = string.gsub(s, "&", "&amp;")
	s = string.gsub(s, "<", "&lt;")
	s = string.gsub(s, ">", "&gt;")
	return s
end

---------------------------------------------------------------------
-- announcements (one at a time, priority queue)
---------------------------------------------------------------------
local annFrame, annText, annSub
local annQueue = {}
local annBusyUntil = 0
local ANN_STYLE = {
	ready = { C.white, 1.2, 1 }, count = { C.gold, 0.85, 2 }, go = { C.good, 1.3, 3 }, finale = { C.finale, 1.8, 5 },
	win = { C.gold, 3, 4 }, legend = { Color3.fromRGB(255, 120, 255), 1.8, 4 }, pen = { C.gold, 2, 3 },
	ko = { C.bad, 1, 2 }, finisher = { Color3.fromRGB(200, 120, 255), 1.6, 6 }, info = { C.white, 1.4, 1 },
}

local function buildAnnounce()
	annFrame = new("Frame", { Name = "Announce", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromScale(0.7, 0.2), BackgroundTransparency = 1, Visible = false }, gui)
	annText = text({ Size = UDim2.fromScale(1, 0.68), Font = TITLE, Text = "" }, annFrame)
	annText:FindFirstChildOfClass("UIStroke").Thickness = 5
	annSub = text({ Size = UDim2.fromScale(0.8, 0.26), Position = UDim2.fromScale(0.1, 0.72), Text = "" }, annFrame)
	new("UIScale", {}, annFrame)
end

local function showAnnounce(a)
	local st = ANN_STYLE[a.style] or ANN_STYLE.info
	annText.Text = escape(a.text)
	annText.TextColor3 = typeof(a.c) == "Color3" and a.c or st[1]
	annSub.Text = escape(a.sub or "")
	annSub.Visible = (a.sub or "") ~= ""
	annFrame.Visible = true
	pop(annFrame, a.style == "count" and 1.8 or 0.4)
	annBusyUntil = os.clock() + st[2]
	if cb.sound then
		if a.style == "count" then
			cb.sound("beep")
		elseif a.style == "go" then
			cb.sound("go")
		elseif a.style == "finale" then
			cb.sound("finale")
		elseif a.style == "win" then
			cb.sound("victory")
		end
	end
end

function Ui.announce(a)
	local st = ANN_STYLE[a.style] or ANN_STYLE.info
	a.prio = st[3]
	-- piu' importante di quella in corso: subito
	if os.clock() < annBusyUntil and annQueue.current and a.prio > (annQueue.current.prio or 0) then
		annQueue.current = a
		showAnnounce(a)
		return
	end
	if a.style == "count" or a.style == "go" then
		-- il conto alla rovescia non aspetta in coda
		annQueue.current = a
		showAnnounce(a)
		return
	end
	annQueue[#annQueue + 1] = a
	table.sort(annQueue, function(x, y)
		return x.prio > y.prio
	end)
	while #annQueue > 3 do
		table.remove(annQueue)
	end
end

local function stepAnnounce()
	local now = os.clock()
	if now >= annBusyUntil then
		if #annQueue > 0 then
			local a = table.remove(annQueue, 1)
			annQueue.current = a
			showAnnounce(a)
		elseif annFrame.Visible then
			annFrame.Visible = false
			annQueue.current = nil
		end
	end
end

-- +100 KO popup
local function popup(textStr, color)
	local l = text({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + (math.random() - 0.5) * 0.08, 0.55), Size = UDim2.fromScale(0.22, 0.06), Font = TITLE, Text = textStr, TextColor3 = color or C.gold }, gui)
	pop(l, 0.3)
	TweenService:Create(l, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = l.Position + UDim2.fromScale(0, -0.08), TextTransparency = 1 }):Play()
	task.delay(1.15, function()
		l:Destroy()
	end)
end

---------------------------------------------------------------------
-- bottom: slots, bars, input
---------------------------------------------------------------------
local bottom, chipsRow, ideaChips, weaponChip, hpBar, hpFill, hpText, inspBar, inspFill, inspGhost, inspText, inspShakeT
local inputRow, ideaBox, createBtn, suggRow, suggBtns, tipLabel, penCaption

local function bar(parent, name, color, height, order)
	local b = new("Frame", { Name = name, Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = C.ink, BackgroundTransparency = 0.2, BorderSizePixel = 0, LayoutOrder = order }, parent)
	corner(b, UDim.new(0, height / 2))
	stroke(b, 2.5)
	local fill = new("Frame", { Name = "Fill", Size = UDim2.fromScale(1, 1), BackgroundColor3 = color, BorderSizePixel = 0 }, b)
	corner(fill, UDim.new(0, height / 2))
	gradient(fill, Color3.new(1, 1, 1), Color3.fromRGB(190, 190, 200))
	local label = text({ Name = "Label", Size = UDim2.new(1, -16, 0.86, 0), Position = UDim2.new(0, 8, 0.07, 0), ZIndex = 3, Text = "" }, b)
	return b, fill, label
end

local function chip(parent, order)
	local f = panel({ Size = UDim2.new(0.235, 0, 1, 0), LayoutOrder = order }, parent)
	f.BackgroundTransparency = 0.35
	local name = text({ Name = "Title", Size = UDim2.new(1, -10, 0.58, 0), Position = UDim2.new(0, 5, 0.08, 0), Text = "" }, f)
	local life = new("Frame", { Name = "Life", Size = UDim2.new(1, -14, 0, 6), Position = UDim2.new(0, 7, 1, -12), BackgroundColor3 = C.ink, BorderSizePixel = 0 }, f)
	corner(life, UDim.new(0, 3))
	local fill = new("Frame", { Name = "Fill", Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = C.good }, life)
	corner(fill, UDim.new(0, 3))
	local cd = new("Frame", { Name = "Cd", Size = UDim2.fromScale(1, 0), Position = UDim2.fromScale(0, 1), AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = C.ink, BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 2, Visible = false }, f)
	corner(cd)
	return f
end

local function buildBottom()
	bottom = new("Frame", {
		Name = "Bottom",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -10),
		Size = UDim2.new(0.44, 0, 0, 236),
		BackgroundTransparency = 1,
	}, gui)
	new("UISizeConstraint", { MinSize = Vector2.new(340, 0), MaxSize = Vector2.new(640, 1000) }, bottom)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom }, bottom)

	tipLabel = text({ Name = "Tip", Size = UDim2.new(1, 0, 0, 24), LayoutOrder = 0, Text = "", TextColor3 = Color3.fromRGB(230, 230, 255) }, bottom)

	chipsRow = new("Frame", { Name = "Chips", Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, LayoutOrder = 1 }, bottom)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.02, 0), SortOrder = Enum.SortOrder.LayoutOrder }, chipsRow)
	ideaChips = {}
	for i = 1, 3 do
		ideaChips[i] = chip(chipsRow, i)
	end
	weaponChip = chip(chipsRow, 4)
	weaponChip.BackgroundColor3 = Color3.fromRGB(70, 45, 40)

	hpBar, hpFill, hpText = bar(bottom, "Health", C.hp, 18, 2)
	inspBar, inspFill, inspText = bar(bottom, "Inspiration", C.insp, 24, 3)
	inspFill.UIGradient.Color = ColorSequence.new(C.insp, C.insp2)
	inspGhost = new("Frame", { Name = "Ghost", Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.white, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 2 }, inspBar)
	corner(inspGhost, UDim.new(0, 12))
	for _, v in ipairs(config.CostByTier or {}) do
		local tick = new("Frame", { Size = UDim2.new(0, 2, 0.6, 0), Position = UDim2.new(v / (config.InspirationMax or 100), -1, 0.2, 0), BackgroundColor3 = C.ink, BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 2 }, inspBar)
		tick.Name = "Tick"
	end

	suggRow = new("Frame", { Name = "Suggestions", Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, LayoutOrder = 4 }, bottom)
	new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.02, 0), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }, suggRow)
	suggBtns = {}
	for i = 1, 3 do
		local b = button({ Size = UDim2.new(0.31, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(80, 70, 140), Font = BODY, LayoutOrder = i }, suggRow, function()
			local s = suggestions[i]
			if s then
				cb.onIdea(s)
				Ui.refreshSuggestions()
			end
		end)
		gradient(b, Color3.new(1, 1, 1), Color3.fromRGB(190, 180, 230))
		suggBtns[i] = b
	end

	inputRow = new("Frame", { Name = "Input", Size = UDim2.new(1, 0, 0, 52), BackgroundTransparency = 1, LayoutOrder = 5 }, bottom)
	local boxBack = panel({ Size = UDim2.new(0.7, 0, 1, 0) }, inputRow)
	boxBack.BackgroundColor3 = Color3.fromRGB(250, 248, 255)
	boxBack.BackgroundTransparency = 0
	ideaBox = new("TextBox", {
		Name = "IdeaBox",
		Size = UDim2.new(1, -20, 0.8, 0),
		Position = UDim2.new(0, 10, 0.1, 0),
		BackgroundTransparency = 1,
		Font = BODY,
		TextScaled = true,
		TextColor3 = C.ink,
		PlaceholderText = "type anything... try: fire frog",
		PlaceholderColor3 = Color3.fromRGB(140, 135, 165),
		Text = "",
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, boxBack)
	createBtn = button({ Size = UDim2.new(0.28, 0, 1, 0), Position = UDim2.new(0.72, 0, 0, 0), BackgroundColor3 = Color3.fromRGB(255, 170, 40), Text = "CREATE" }, inputRow, function()
		Ui.submit()
	end)
	gradient(createBtn, Color3.new(1, 1, 1), Color3.fromRGB(220, 160, 120))
	penCaption = text({ Name = "Pen", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 4, 0, -2), Size = UDim2.new(0.7, 0, 0, 18), Text = "GOLDEN PEN: NEXT IDEA HITS EVERYONE", TextColor3 = C.gold, Visible = false, TextXAlignment = Enum.TextXAlignment.Left }, inputRow)

	-- testo d'esempio che cambia ogni pochi secondi
	do
		local tips = { "type anything... try: fire frog", "type anything... try: giant sword", "type anything... try: ice dragon", "type anything... try: angry toaster", "type anything... try: rainbow shark" }
		local k = 0
		local function nextTip()
			if not ideaBox or not ideaBox.Parent then
				return
			end
			k = k % #tips + 1
			ideaBox.PlaceholderText = tips[k]
			task.delay(3, nextTip)
		end
		nextTip()
	end
	ideaBox.Focused:Connect(function()
		typing = true
		Ui.layoutTyping(true)
	end)
	ideaBox.FocusLost:Connect(function(enter)
		typing = false
		Ui.layoutTyping(false)
		if enter then
			Ui.submit()
		end
	end)
	ideaBox:GetPropertyChangedSignal("Text"):Connect(function()
		Ui.preview()
		if cb.sound and #ideaBox.Text > 0 then
			cb.sound("type")
		end
	end)
end

---------------------------------------------------------------------
-- right: finisher, dash, punch
---------------------------------------------------------------------
local right, finBtn, finFill, finLabel, dashBtn, punchBtn, dashFill
local finisherTarget = false

local function roundButton(name, size, color, label, parent, onClick)
	local b = button({ Name = name, Size = UDim2.fromScale(size, size), BackgroundColor3 = color, Text = "" }, parent, onClick)
	b.UICorner.CornerRadius = UDim.new(1, 0)
	new("UIAspectRatioConstraint", { AspectRatio = 1 }, b)
	new("UISizeConstraint", { MinSize = Vector2.new(60, 60) }, b)
	gradient(b, Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 190))
	local fill = new("Frame", { Name = "Fill", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0), BackgroundColor3 = C.ink, BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 2 }, b)
	corner(fill, UDim.new(1, 0))
	local l = text({ Name = "L", Size = UDim2.fromScale(1, 0.4), Position = UDim2.fromScale(0, 0.3), Font = TITLE, Text = label, ZIndex = 3 }, b)
	return b, fill, l
end

local function buildRight()
	right = new("Frame", { Name = "Right", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -14), Size = UDim2.fromScale(0.26, 0.5), BackgroundTransparency = 1 }, gui)
	new("UIAspectRatioConstraint", { AspectRatio = 0.75 }, right)
	finBtn, finFill, finLabel = roundButton("Finisher", 0.46, Color3.fromRGB(150, 90, 255), "FINISH", right, function()
		cb.onFinisher()
	end)
	finBtn.Position = UDim2.fromScale(0.02, 0.05)
	dashBtn, dashFill = roundButton("Dash", 0.34, Color3.fromRGB(70, 190, 255), "DASH", right, function()
		cb.onDash()
	end)
	dashBtn.Position = UDim2.fromScale(0.62, 0.12)
	punchBtn = roundButton("Punch", 0.5, Color3.fromRGB(255, 90, 80), "PUNCH", right, function()
		cb.onPunch()
	end)
	punchBtn.Position = UDim2.fromScale(0.08, 0.5)
	local keys = text({ Name = "Keys", Size = UDim2.fromScale(1, 0.08), Position = UDim2.fromScale(0, 0.92), Text = "Click: use  Q: dash  E: finish  R: shield (Lv20)  G: slam (Lv30)", TextColor3 = Color3.fromRGB(220, 220, 240) }, right)
	keys.Visible = not touch
end

---------------------------------------------------------------------
-- results
---------------------------------------------------------------------
local resultsFrame
local function buildResults()
	resultsFrame = panel({ Name = "Results", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.42, 0.52), Visible = false }, gui)
	new("UISizeConstraint", { MinSize = Vector2.new(320, 260), MaxSize = Vector2.new(560, 520) }, resultsFrame)
	gradient(resultsFrame, Color3.new(1, 1, 1), Color3.fromRGB(180, 180, 210))
	text({ Name = "Title", Size = UDim2.new(1, -20, 0.14, 0), Position = UDim2.new(0, 10, 0.03, 0), Font = TITLE, Text = "RESULTS", TextColor3 = C.gold }, resultsFrame)
	local list = new("Frame", { Name = "List", Size = UDim2.new(1, -30, 0.58, 0), Position = UDim2.new(0, 15, 0.19, 0), BackgroundTransparency = 1 }, resultsFrame)
	new("UIListLayout", { Padding = UDim.new(0.02, 0), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	text({ Name = "Mine", Size = UDim2.new(1, -20, 0.1, 0), Position = UDim2.new(0, 10, 0.79, 0), Text = "" , TextColor3 = C.gold }, resultsFrame)
	text({ Name = "Next", Size = UDim2.new(1, -20, 0.07, 0), Position = UDim2.new(0, 10, 0.9, 0), Text = "" }, resultsFrame)
end

local function showResults(d)
	local list = resultsFrame.List
	for _, c in ipairs(list:GetChildren()) do
		if c:IsA("Frame") then
			c:Destroy()
		end
	end
	local rank = d.ranking or {}
	local medals = { "1st", "2nd", "3rd", "4th", "5th", "6th", "7th", "8th" }
	for i = 1, #rank do
		local r = rank[i]
		local row = panel({ Size = UDim2.new(1, 0, 0.22, 0), LayoutOrder = i }, list)
		row.BackgroundColor3 = typeof(r.color) == "Color3" and r.color:Lerp(C.panel, 0.55) or C.panel
		text({ Size = UDim2.new(0.16, 0, 0.8, 0), Position = UDim2.new(0.02, 0, 0.1, 0), Font = TITLE, Text = medals[i] or tostring(i), TextColor3 = i == 1 and C.gold or C.white }, row)
		text({ Size = UDim2.new(0.44, 0, 0.6, 0), Position = UDim2.new(0.2, 0, 0.08, 0), Text = escape(r.name), TextXAlignment = Enum.TextXAlignment.Left }, row)
		text({ Size = UDim2.new(0.44, 0, 0.32, 0), Position = UDim2.new(0.2, 0, 0.64, 0), Text = r.best and ("Best idea: " .. escape(r.best)) or "", TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(220, 220, 240) }, row)
		text({ Size = UDim2.new(0.32, 0, 0.7, 0), Position = UDim2.new(0.66, 0, 0.15, 0), Font = TITLE, Text = tostring(r.points) .. " pts  " .. tostring(r.kos) .. " KO", TextXAlignment = Enum.TextXAlignment.Right }, row)
		if i > 4 then
			row.Visible = false
		end
	end
	resultsFrame.Mine.Text = string.format("You placed %s  +%d coins", medals[d.place or 1] or "?", d.coins or 0)
	resultsFrame.Visible = true
	pop(resultsFrame, 0.5)
	if cb.sound and (d.coins or 0) > 0 then
		task.delay(0.6, function()
			cb.sound("coin")
		end)
	end
end

---------------------------------------------------------------------
-- top left: coins, SHOP (finisher moves), DIARY (ideas discovered)
---------------------------------------------------------------------
local coinsLabel, shopFrame, diaryFrame, levelLabel, levelFill
local missionsPanel, missionLines
local shopRendered = ""

local function closePanels()
	if shopFrame then
		shopFrame.Visible = false
	end
	if diaryFrame then
		diaryFrame.Visible = false
	end
end

local function sheet(name, title)
	local f = panel({ Name = name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.4, 0.62), Visible = false, ZIndex = 20 }, gui)
	new("UISizeConstraint", { MinSize = Vector2.new(300, 300), MaxSize = Vector2.new(540, 600) }, f)
	gradient(f, Color3.new(1, 1, 1), Color3.fromRGB(180, 180, 210))
	text({ Name = "Title", Size = UDim2.new(0.8, 0, 0.1, 0), Position = UDim2.new(0.03, 0, 0.02, 0), Font = TITLE, Text = title, TextColor3 = C.gold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21 }, f)
	text({ Name = "Sub", Size = UDim2.new(0.94, 0, 0.06, 0), Position = UDim2.new(0.03, 0, 0.12, 0), Text = "", TextColor3 = Color3.fromRGB(220, 220, 240), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21 }, f)
	local x = button({ Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0.97, 0, 0.02, 0), Size = UDim2.fromScale(0.12, 0.1), BackgroundColor3 = C.bad, Text = "X", ZIndex = 22 }, f, function()
		f.Visible = false
	end)
	new("UIAspectRatioConstraint", { AspectRatio = 1 }, x)
	local list = new("ScrollingFrame", { Name = "List", Size = UDim2.new(0.94, 0, 0.78, 0), Position = UDim2.new(0.03, 0, 0.2, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 21 }, f)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)
	return f, list
end

local function clearList(list)
	for _, c in ipairs(list:GetChildren()) do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local function renderShop()
	if not shopFrame or not state or type(state.shop) ~= "table" then
		return
	end
	local owned = state.owned or {}
	local sig = tostring(state.coins) .. "|" .. tostring(state.move)
	for id in pairs(owned) do
		sig = sig .. id
	end
	for _, st in ipairs(type(state.store) == "table" and state.store or {}) do
		sig = sig .. (st.owned and "1" or "0")
	end
	if sig == shopRendered then
		return
	end
	shopRendered = sig
	shopFrame.Sub.Text = "Coins: " .. tostring(state.coins or 0) .. "   Finisher: press E on a low health enemy"
	local list = shopFrame.List
	clearList(list)
	for i = 1, #state.shop do
		local m = state.shop[i]
		local row = panel({ Size = UDim2.new(1, -8, 0, 46), LayoutOrder = i, ZIndex = 21 }, list)
		text({ Size = UDim2.new(0.58, 0, 0.7, 0), Position = UDim2.new(0.03, 0, 0.15, 0), Text = m.name, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 }, row)
		local label, col, action
		if state.move == m.id then
			label, col, action = "EQUIPPED", Color3.fromRGB(90, 90, 120), nil
		elseif owned[m.id] then
			label, col, action = "EQUIP", Color3.fromRGB(70, 190, 255), "equip"
		else
			label = tostring(m.price) .. " C"
			action = "buy"
			col = (state.coins or 0) >= m.price and C.gold:Lerp(Color3.fromRGB(255, 140, 40), 0.3) or Color3.fromRGB(110, 100, 120)
		end
		local id = m.id
		button({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.98, 0, 0.5, 0), Size = UDim2.fromScale(0.34, 0.8), BackgroundColor3 = col, Text = label, ZIndex = 22 }, row, function()
			if action and cb.shop then
				cb.shop(action, id)
			end
		end)
	end
	-- negozio Robux: solo estetica. Conferma con "No thanks" grande quanto "Buy".
	local store = type(state.store) == "table" and state.store or {}
	if #store > 0 then
		text({ Size = UDim2.new(1, -8, 0, 30), LayoutOrder = 500, Text = "STORE  (cosmetic only - never affects damage or health)", TextColor3 = C.gold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 }, list)
	end
	for i = 1, #store do
		local st = store[i]
		local row = panel({ Size = UDim2.new(1, -8, 0, 54), LayoutOrder = 500 + i, ZIndex = 21 }, list)
		text({ Size = UDim2.new(0.58, 0, 0.5, 0), Position = UDim2.new(0.03, 0, 0.06, 0), Text = escape(st.name or ""), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 }, row)
		text({ Size = UDim2.new(0.6, 0, 0.36, 0), Position = UDim2.new(0.03, 0, 0.58, 0), Text = escape(st.desc or ""), TextColor3 = Color3.fromRGB(200, 200, 225), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 }, row)
		local label, col = "R$ " .. tostring(st.price), Color3.fromRGB(60, 200, 120)
		if st.owned then
			label, col = "OWNED", Color3.fromRGB(90, 90, 120)
		elseif not st.ready then
			label, col = "SOON", Color3.fromRGB(110, 100, 120)
		end
		local key = st.key
		button({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.98, 0, 0.5, 0), Size = UDim2.fromScale(0.34, 0.74), BackgroundColor3 = col, Text = label, ZIndex = 22 }, row, function()
			if st.owned then
				return
			end
			Ui.confirmBuy(st, function()
				if cb.shop then
					cb.shop("store", key)
				end
			end)
		end)
	end
	-- codici (Config.Codes sul server)
	local codeRow = panel({ Size = UDim2.new(1, -8, 0, 46), LayoutOrder = 999, ZIndex = 21 }, list)
	local codeBox = new("TextBox", { Size = UDim2.new(0.58, 0, 0.7, 0), Position = UDim2.new(0.03, 0, 0.15, 0), BackgroundColor3 = Color3.fromRGB(250, 248, 255), Font = BODY, TextScaled = true, TextColor3 = C.ink, PlaceholderText = "Enter code", Text = "", ClearTextOnFocus = false, ZIndex = 22 }, codeRow)
	corner(codeBox)
	button({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.98, 0, 0.5, 0), Size = UDim2.fromScale(0.34, 0.8), BackgroundColor3 = Color3.fromRGB(80, 170, 110), Text = "REDEEM", ZIndex = 22 }, codeRow, function()
		if cb.shop and codeBox.Text ~= "" then
			cb.shop("code", codeBox.Text)
			codeBox.Text = ""
		end
	end)
end

-- conferma d'acquisto: due bottoni uguali, nessun conto alla rovescia
local confirmFrame
function Ui.confirmBuy(st, onBuy)
	if confirmFrame then
		confirmFrame:Destroy()
	end
	local f = panel({ Name = "Confirm", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.3, 0.26), ZIndex = 40 }, gui)
	new("UISizeConstraint", { MinSize = Vector2.new(260, 160), MaxSize = Vector2.new(420, 240) }, f)
	confirmFrame = f
	text({ Size = UDim2.new(0.9, 0, 0.3, 0), Position = UDim2.new(0.05, 0, 0.06, 0), Font = TITLE, Text = escape(st.name or ""), TextColor3 = C.gold, ZIndex = 41 }, f)
	text({ Size = UDim2.new(0.9, 0, 0.22, 0), Position = UDim2.new(0.05, 0, 0.38, 0), Text = "R$ " .. tostring(st.price) .. "  -  " .. escape(st.desc or ""), ZIndex = 41 }, f)
	button({ Position = UDim2.new(0.05, 0, 0.66, 0), Size = UDim2.fromScale(0.42, 0.26), BackgroundColor3 = Color3.fromRGB(60, 200, 120), Text = "Buy", ZIndex = 41 }, f, function()
		f:Destroy()
		confirmFrame = nil
		onBuy()
	end)
	button({ Position = UDim2.new(0.53, 0, 0.66, 0), Size = UDim2.fromScale(0.42, 0.26), BackgroundColor3 = Color3.fromRGB(110, 100, 140), Text = "No thanks", ZIndex = 41 }, f, function()
		f:Destroy()
		confirmFrame = nil
	end)
end

local function buildMenu()
	local bar = new("Frame", { Name = "Menu", Position = UDim2.new(0, 14, 0, 58), Size = UDim2.fromScale(0.2, 0.06), BackgroundTransparency = 1 }, gui)
	new("UISizeConstraint", { MinSize = Vector2.new(220, 36), MaxSize = Vector2.new(340, 52) }, bar)
	local coin = panel({ Name = "Coins", Size = UDim2.fromScale(0.36, 1) }, bar)
	coinsLabel = text({ Name = "N", Size = UDim2.fromScale(0.9, 0.8), Position = UDim2.fromScale(0.05, 0.1), Font = TITLE, Text = "0 C", TextColor3 = C.gold }, coin)
	local shopBtn = button({ Name = "ShopBtn", Position = UDim2.fromScale(0.39, 0), Size = UDim2.fromScale(0.29, 1), BackgroundColor3 = Color3.fromRGB(150, 90, 255), Text = "SHOP" }, bar, function()
		local open = not shopFrame.Visible
		closePanels()
		shopFrame.Visible = open
		if open then
			shopRendered = ""
			renderShop()
			pop(shopFrame, 0.6)
		end
	end)
	local diaryBtn = button({ Name = "DiaryBtn", Position = UDim2.fromScale(0.71, 0), Size = UDim2.fromScale(0.29, 1), BackgroundColor3 = Color3.fromRGB(80, 170, 110), Text = "INDEX" }, bar, function()
		local open = not diaryFrame.Visible
		closePanels()
		diaryFrame.Visible = open
		if open then
			pop(diaryFrame, 0.6)
			if cb.shop then
				cb.shop("index")
			end
		end
	end)
	local lv = panel({ Name = "Level", Position = UDim2.new(0, 0, 1, 6), Size = UDim2.fromScale(1, 0.62) }, bar)
	local track = new("Frame", { Name = "Track", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 6, 1, -4), Size = UDim2.new(1, -12, 0.22, 0), BackgroundColor3 = C.ink, BorderSizePixel = 0 }, lv)
	corner(track)
	levelFill = new("Frame", { Name = "Fill", Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.insp2, BorderSizePixel = 0 }, track)
	corner(levelFill)
	levelLabel = text({ Name = "L", Position = UDim2.new(0, 6, 0, 2), Size = UDim2.new(1, -12, 0.62, 0), Text = "Lv 1", TextXAlignment = Enum.TextXAlignment.Left }, lv)
	-- missioni + parola del giorno (solo fuori dal turno)
	missionsPanel = panel({ Name = "Missions", Position = UDim2.new(0, 0, 1.62, 12), Size = UDim2.fromScale(1, 3), Visible = false }, bar)
	missionLines = {}
	for i = 1, 7 do
		missionLines[i] = text({ Name = "M" .. i, Position = UDim2.new(0, 6, (i - 1) / 7, 2), Size = UDim2.new(1, -12, 1 / 7, -2), Text = "", TextXAlignment = Enum.TextXAlignment.Left }, missionsPanel)
	end
	missionLines[1].TextColor3 = C.gold
	shopFrame = sheet("Shop", "SHOP")
	diaryFrame = sheet("Diary", "IDEA INDEX")
	diaryFrame.Sub.Text = "Every new idea you create: +coins (rarer = more)"
	Ui._menu = { shop = shopBtn, diary = diaryBtn }
end

-- Idea Index: set a tema + una categoria alla volta (griglia con sagome per quelle non trovate)
local indexIds, indexSets, indexCat = {}, {}, 1
local catsCache = nil

local function categories()
	if catsCache then
		return catsCache
	end
	local A = cb.archivio
	local out, by = {}, {}
	if A and A.Items then
		for _, e in ipairs(A.Items) do
			local c = e.cat or "?"
			if not by[c] then
				by[c] = {}
				out[#out + 1] = c
			end
			table.insert(by[c], e)
		end
	end
	catsCache = { list = out, by = by }
	return catsCache
end

local function rarityOf(e)
	local R = cb.rarita
	if not R then
		return 1
	end
	local ok, r = pcall(R.of, e, cb.elenco)
	return ok and r or 1
end

local function renderIndex()
	if not diaryFrame then
		return
	end
	local list = diaryFrame.List
	clearList(list)
	local R = cb.rarita
	local order = 0
	local function nextOrder()
		order = order + 1
		return order
	end
	-- set a tema
	if R and R.SETS then
		text({ Size = UDim2.new(1, -8, 0, 24), LayoutOrder = nextOrder(), Font = TITLE, Text = "THEMED SETS", TextColor3 = C.gold, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 }, list)
		for _, set in ipairs(R.SETS) do
			local n = 0
			for _, id in ipairs(set.ids) do
				if indexIds[id] then
					n = n + 1
				end
			end
			local done = indexSets[set.id] or n >= #set.ids
			text({ Size = UDim2.new(1, -8, 0, 22), LayoutOrder = nextOrder(), Text = string.format("%s  %d/%d  -  title: %s%s", set.name, n, #set.ids, set.title, done and "  (done!)" or ""), TextColor3 = done and C.good or C.white, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 }, list)
		end
	end
	-- una categoria
	local cats = categories()
	if #cats.list == 0 then
		return
	end
	indexCat = ((indexCat - 1) % #cats.list) + 1
	local cat = cats.list[indexCat]
	local entries = cats.by[cat]
	local found = 0
	for _, e in ipairs(entries) do
		if indexIds[e.id] then
			found = found + 1
		end
	end
	local nav = new("Frame", { Size = UDim2.new(1, -8, 0, 34), LayoutOrder = nextOrder(), BackgroundTransparency = 1, ZIndex = 21 }, list)
	button({ Size = UDim2.fromScale(0.16, 1), BackgroundColor3 = Color3.fromRGB(90, 90, 130), Text = "<", ZIndex = 22 }, nav, function()
		indexCat = indexCat - 1
		renderIndex()
	end)
	text({ Position = UDim2.fromScale(0.18, 0), Size = UDim2.fromScale(0.64, 1), Font = TITLE, Text = string.format("%s  %d/%d", string.upper(cat), found, #entries), ZIndex = 22 }, nav)
	button({ Position = UDim2.fromScale(0.84, 0), Size = UDim2.fromScale(0.16, 1), BackgroundColor3 = Color3.fromRGB(90, 90, 130), Text = ">", ZIndex = 22 }, nav, function()
		indexCat = indexCat + 1
		renderIndex()
	end)
	local grid = new("Frame", { Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(), BackgroundTransparency = 1, ZIndex = 21 }, list)
	new("UIGridLayout", { CellSize = UDim2.fromOffset(84, 46), CellPadding = UDim2.fromOffset(5, 5), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	for i, e in ipairs(entries) do
		local r = rarityOf(e)
		local col = (R and R.COLORS and R.COLORS[r]) or C.white
		local got = indexIds[e.id]
		local tile = new("Frame", { LayoutOrder = i, BackgroundColor3 = got and col:Lerp(C.panel, 0.45) or Color3.fromRGB(16, 16, 24), BorderSizePixel = 0, ZIndex = 22 }, grid)
		corner(tile)
		stroke(tile, 2, col, got and 0 or 0.4)
		text({ Size = UDim2.new(1, -6, 1, -6), Position = UDim2.fromOffset(3, 3), Text = got and escape(e.name or e.id) or "?", TextColor3 = got and C.white or col, ZIndex = 23 }, tile)
	end
end

local function showIndex(d)
	indexIds = {}
	for _, id in ipairs(type(d.ids) == "table" and d.ids or {}) do
		indexIds[id] = true
	end
	indexSets = {}
	for _, id in ipairs(type(d.sets) == "table" and d.sets or {}) do
		indexSets[id] = true
	end
	if diaryFrame then
		diaryFrame.Sub.Text = string.format("Discovered %d / %d   (rarer ideas give more coins)", d.count or 0, d.total or 0)
	end
	renderIndex()
end

local function showDiary(d)
	if not diaryFrame then
		return
	end
	diaryFrame.Sub.Text = string.format("Discovered %d / %d   (new idea = +coins)", d.count or 0, d.total or 0)
	local list = diaryFrame.List
	clearList(list)
	local items = type(d.list) == "table" and d.list or {}
	if #items == 0 then
		text({ Size = UDim2.new(1, -8, 0, 30), Text = "Nothing yet: create your first idea!", ZIndex = 22 }, list)
	end
	for i = 1, #items do
		text({ Size = UDim2.new(1, -8, 0, 26), LayoutOrder = i, Text = escape(items[i]), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 22 }, list)
	end
end

---------------------------------------------------------------------
-- enemy markers: name, health bar, skull when finishable
---------------------------------------------------------------------
local markers = {} -- model -> billboard
local function markerFor(model)
	local bb = markers[model]
	if bb and bb.Parent then
		return bb
	end
	local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
	if not head then
		return nil
	end
	bb = new("BillboardGui", { Name = "ArenaIdeeMarker", Size = UDim2.fromOffset(110, 34), StudsOffset = Vector3.new(0, 2.6, 0), AlwaysOnTop = true, MaxDistance = 160, LightInfluence = 0, ResetOnSpawn = false }, nil)
	text({ Name = "Title", Size = UDim2.new(1, 0, 0.5, 0), Text = "" }, bb)
	local back = new("Frame", { Name = "Back", Size = UDim2.new(0.8, 0, 0.22, 0), Position = UDim2.new(0.1, 0, 0.58, 0), BackgroundColor3 = C.ink, BorderSizePixel = 0 }, bb)
	corner(back, UDim.new(0, 4))
	local fill = new("Frame", { Name = "Fill", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.hp, BorderSizePixel = 0 }, back)
	corner(fill, UDim.new(0, 4))
	text({ Name = "Skull", Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -2, 0.1, 0), Text = "☠", TextColor3 = Color3.fromRGB(220, 160, 255), Visible = false }, bb)
	bb.Adornee = head
	bb.Parent = gui
	markers[model] = bb
	return bb
end

local markT = 0
local function stepMarkers(dt)
	markT = markT + dt
	if markT < 0.15 then
		return
	end
	markT = 0
	local me = player.Character
	local myRoot = me and me:FindFirstChild("HumanoidRootPart")
	local seen = {}
	local anyFinishable = false
	local chars = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character then
			chars[#chars + 1] = p.Character
		end
	end
	local a = workspace:FindFirstChild("ArenaIdee")
	local botFolder = a and a:FindFirstChild("Bots")
	if botFolder then
		for _, c in ipairs(botFolder:GetChildren()) do
			chars[#chars + 1] = c
		end
	end
	local charged = state and (state.charge or 0) >= 100 and not state.finisherUsed
	for _, c in ipairs(chars) do
		local hum = c:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 and c:GetAttribute("FighterName") then
			seen[c] = true
			local bb = markerFor(c)
			if bb then
				local col = c:GetAttribute("FighterColor")
				bb.Title.Text = escape(c:GetAttribute("FighterName"))
				bb.Title.TextColor3 = typeof(col) == "Color3" and col or C.white
				local f = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
				bb.Back.Fill.Size = UDim2.fromScale(f, 1)
				bb.Back.Fill.BackgroundColor3 = f < (config.FinisherHpThreshold or 0.35) and C.bad or C.hp
				local inRange = myRoot and (c:GetPivot().Position - myRoot.Position).Magnitude <= (config.FinisherRange or 40)
				local finishable = f < (config.FinisherHpThreshold or 0.35) and inRange and not c:GetAttribute("Protected")
				bb.Skull.Visible = finishable and charged or false
				if finishable then
					anyFinishable = true
				end
			end
		end
	end
	for m, bb in pairs(markers) do
		if not seen[m] then
			bb:Destroy()
			markers[m] = nil
		end
	end
	finisherTarget = anyFinishable
end

---------------------------------------------------------------------
-- public
---------------------------------------------------------------------
function Ui.init(p, cfg, callbacks)
	player = p
	config = cfg
	cb = callbacks
	touch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
	end)
	gui = new("ScreenGui", { Name = "ArenaIdeeUI", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 10 }, nil)
	buildTop()
	buildFeed()
	buildAnnounce()
	buildBottom()
	buildRight()
	buildResults()
	buildMenu()
	punchBtn.Visible = touch
	gui.Parent = p:WaitForChild("PlayerGui")
	Ui.refreshSuggestions()
	Ui.preview()
end

function Ui.isTyping()
	return typing
end

function Ui.isTouch()
	return touch
end

function Ui.focusIdea()
	if ideaBox then
		ideaBox:CaptureFocus()
	end
end

-- while typing on a phone the keyboard covers half the screen: hide the fighting buttons
function Ui.layoutTyping(on)
	if right then
		right.Visible = not (on and touch)
	end
	if suggRow then
		suggRow.Visible = not (on and touch)
	end
end

function Ui.submit()
	local s = ideaBox.Text
	if string.match(s, "%S") then
		cb.onIdea(s)
		ideaBox.Text = ""
		Ui.refreshSuggestions()
	elseif not touch then
		ideaBox:CaptureFocus()
	end
end

function Ui.refreshSuggestions()
	if cb.suggest then
		suggestions = cb.suggest(3)
	end
	for i = 1, 3 do
		local s = suggestions[i]
		local b = suggBtns and suggBtns[i]
		if b then
			b.Visible = s ~= nil
			if s then
				local cost = cb.preview and select(2, cb.preview(s)) or nil
				b.Text = string.upper(s) .. (cost and ("  " .. cost) or "")
			end
		end
	end
end

-- live cost preview on CREATE and on the Inspiration bar
local previewCost = nil
function Ui.preview()
	if not ideaBox then
		return
	end
	local s = ideaBox.Text
	previewCost = nil
	if string.match(s, "%S") and cb.preview then
		local label, cost = cb.preview(s)
		previewCost = cost
		if state and state.pen then
			previewCost = 0
		end
	end
end

function Ui.setState(s)
	state = s
	stateAt = os.clock()
	if coinsLabel and s.coins then
		coinsLabel.Text = tostring(s.coins) .. " C"
	end
	if levelLabel and s.level then
		levelLabel.Text = "Lv " .. tostring(s.level) .. (s.rookie and "  ROOKIE" or "") .. (s.title and ("  " .. escape(s.title)) or "")
		levelFill.Size = UDim2.fromScale(math.clamp((s.xp or 0) / math.max(1, s.xpNext or 100), 0, 1), 1)
	end
	if shopFrame and shopFrame.Visible then
		renderShop()
	end
	if missionLines then
		missionLines[1].Text = s.wotd and ("WORD OF THE DAY: " .. escape(s.wotd)) or ""
		local m = type(s.missions) == "table" and s.missions or {}
		local daily = type(m.daily) == "table" and m.daily or {}
		for i = 1, 3 do
			local d = daily[i]
			missionLines[i + 1].Text = d and ((d.done and "[done] " or "") .. escape(d.text or "") .. "  " .. tostring(d.p or 0) .. "/" .. tostring(d.n or 0)) or ""
			missionLines[i + 1].TextColor3 = (d and d.done) and C.good or C.white
		end
		local w = m.weekly
		missionLines[5].Text = w and ("WEEKLY: " .. escape(w.text or "") .. "  " .. tostring(w.p or 0) .. "/" .. tostring(w.n or 0)) or ""
		missionsPanel:SetAttribute("ResetAt", m.resetIn and (os.clock() + m.resetIn) or 0)
	end
	if s.pen ~= Ui._pen then
		Ui._pen = s.pen
		penCaption.Visible = s.pen and true or false
	end
end

function Ui.notify(msg, kind)
	local col = C.white
	if kind == "warn" then
		col = Color3.fromRGB(255, 180, 90)
	elseif kind == "item" or kind == "good" then
		col = C.good
	end
	feedRow({ { escape(msg), col } })
end

function Ui.event(name, d)
	if type(d) ~= "table" then
		d = {}
	end
	if name == "announce" then
		Ui.announce(d)
	elseif name == "kill" then
		local parts = {}
		if d.killer and d.killer ~= "" then
			parts[#parts + 1] = { escape(d.killer), d.kc }
			parts[#parts + 1] = { d.void and "pushed off" or "KO", C.bad }
		else
			parts[#parts + 1] = { d.void and "FELL:" or "KO:", C.bad }
		end
		parts[#parts + 1] = { escape(d.victim), d.vc }
		if d.what and d.what ~= "" and not d.void then
			parts[#parts + 1] = { "(" .. escape(d.what) .. ")", Color3.fromRGB(200, 200, 220) }
		end
		feedRow(parts)
	elseif name == "scores" then
		scores = d
		renderScores()
	elseif name == "points" then
		popup("+" .. tostring(d.amt) .. " " .. tostring(d.why or ""), d.why == "KO" and C.gold or C.good)
		if cb.sound then
			cb.sound(d.why == "KO" and "ko" or "assist")
		end
	elseif name == "ko" then
		Ui.announce({ text = "KO!", sub = escape(d.victim), style = "ko" })
	elseif name == "died" then
		Ui.announce({ text = "KNOCKED OUT", sub = d.by ~= "" and ("by " .. escape(d.by)) or "", style = "ko" })
		if cb.sound then
			cb.sound("died")
		end
	elseif name == "nocost" then
		inspShakeT = os.clock()
		if cb.sound then
			cb.sound("nocost")
		end
	elseif name == "results" then
		showResults(d)
	elseif name == "diary" then
		showDiary(d)
	elseif name == "index" then
		showIndex(d)
	elseif name == "tutorial" then
		Ui.announce({ text = d.text or "", sub = d.sub, style = "ready" })
		Ui.focusIdea()
		if d.openIndex and diaryFrame then
			closePanels()
			diaryFrame.Visible = true
			pop(diaryFrame, 0.6)
			task.delay(tonumber(d.openIndex) or 3, function()
				diaryFrame.Visible = false
			end)
		end
	elseif name == "levelup" then
		Ui.announce({ text = "LEVEL UP!", sub = "Level " .. tostring(d.level) .. (d.unlock and ("  -  Unlocked: " .. tostring(d.unlock)) or (d.fav and "  -  +1 favourite slot" or "")), style = "legend" })
		if cb.sound then
			cb.sound("coin")
		end
	elseif name == "discovery" then
		local R = cb.rarita
		local col = (R and R.COLORS and R.COLORS[d.rarity or 1]) or C.gold
		feedRow({ { "★ " .. escape(d.who), d.color }, { "discovered", C.white }, { escape(d.label) .. "!", col } })
	elseif name == "discover" then
		local R = cb.rarita
		local rn = R and R.NAMES and R.NAMES[d.rarity or 1] or ""
		local col = (R and R.COLORS and R.COLORS[d.rarity or 1]) or C.gold
		popup("NEW IDEA! " .. string.upper(rn) .. "  +" .. tostring(d.coins or 0) .. " C", col)
		if cb.sound then
			cb.sound("coin")
		end
	end
end

local TIPS = {
	"Type anything: DRAGON, VENDING MACHINE, GIANT FIRE FROG...",
	"Add a word to change it: FIRE, ICE, GOLDEN, GIANT, TINY, ELECTRIC",
	"Big things fall from the sky onto the enemy in front of you",
	"Weapons fly into your hand for 15 seconds",
	"Low health enemies show a skull: hit FINISH!",
	"Repeating the same word costs more each time",
	"Last place gets the GOLDEN PEN: the next idea rains on everyone",
	"Push enemies off the island for a KO",
}
local tipI = 1
local tipT = 0

function Ui.update(dt)
	dt = dt or 1 / 60
	local now = os.clock()
	local root = game:GetService("ReplicatedStorage"):FindFirstChild("ArenaIdee")
	if root then
		phase = root:GetAttribute("Phase") or phase
		phaseEnd = root:GetAttribute("PhaseEnd") or phaseEnd
		finale = root:GetAttribute("Finale") or false
	end
	local left = phaseEnd - workspace:GetServerTimeNow()
	timeLabel.Text = fmtTime(left)
	if missionsPanel then
		missionsPanel.Visible = phase ~= "round" and phase ~= "countdown" and missionLines[2].Text ~= ""
		local ra = missionsPanel:GetAttribute("ResetAt") or 0
		if missionsPanel.Visible and ra > 0 then
			local r = math.max(0, ra - now)
			missionLines[6].Text = string.format("New missions in %dh %02dm", math.floor(r / 3600), math.floor(r % 3600 / 60))
		end
		if missionsPanel.Visible and root then
			local at = root:GetAttribute("GodHourAt") or 0
			local r = math.max(0, at - workspace:GetServerTimeNow())
			if root:GetAttribute("GodHour") then
				missionLines[7].Text = string.format("GOD HOUR! x2 POINTS  %d:%02d left", math.floor(r / 60), math.floor(r % 60))
				missionLines[7].TextColor3 = C.gold
			elseif at > 0 then
				local dd = math.floor(r / 86400)
				missionLines[7].Text = string.format("GOD HOUR in %s%dh %02dm", dd > 0 and (dd .. "d ") or "", math.floor(r % 86400 / 3600), math.floor(r % 3600 / 60))
				missionLines[7].TextColor3 = C.white
			end
		end
	end
	phaseLabel.Text = finale and "FINAL RUSH x2" or (PHASE_NAMES[phase] or "")
	if finale then
		local k = 0.5 + 0.5 * math.sin(now * 8)
		timerPill.BackgroundColor3 = C.finale:Lerp(C.panel, k * 0.6)
		phaseLabel.TextColor3 = C.white
	else
		timerPill.BackgroundColor3 = C.panel
		phaseLabel.TextColor3 = C.gold
	end
	if phase ~= "results" and resultsFrame.Visible then
		resultsFrame.Visible = false
	end
	if resultsFrame.Visible then
		resultsFrame.Next.Text = "Next round soon..."
	end
	-- lobby tips
	local inRound = phase == "round"
	tipLabel.Visible = not inRound
	if not inRound then
		tipT = tipT + dt
		if tipT > 4 then
			tipT = 0
			tipI = tipI % #TIPS + 1
		end
		tipLabel.Text = phase == "lobby" and TIPS[tipI] or ""
	end
	-- health
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		local f = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
		hpFill.Size = UDim2.fromScale(f, 1)
		hpFill.BackgroundColor3 = f < 0.35 and C.bad or C.hp
		hpText.Text = math.ceil(hum.Health) .. " / " .. math.floor(hum.MaxHealth)
		if cb.vignette then
			cb.vignette(f < 0.35 and hum.Health > 0 and (0.35 - f) * 1.8 + 0.15 * (0.5 + 0.5 * math.sin(now * 6)) or 0)
		end
	end
	-- inspiration (predicted between server updates)
	local insp, max = 0, config.InspirationMax or 100
	if state then
		insp = math.min(max, (state.insp or 0) + (inRound and (state.regen or 0) * (now - stateAt) or 0))
	end
	inspFill.Size = UDim2.fromScale(insp / max, 1)
	local shake = 0
	if inspShakeT and now - inspShakeT < 0.4 then
		shake = math.sin((now - inspShakeT) * 60) * 6 * (1 - (now - inspShakeT) / 0.4)
	end
	inspBar.Position = UDim2.fromOffset(shake, 0)
	if previewCost and previewCost > 0 then
		local a = math.max(0, insp - previewCost) / max
		inspGhost.Visible = true
		inspGhost.Position = UDim2.fromScale(a, 0)
		inspGhost.Size = UDim2.fromScale(math.min(previewCost, insp) / max, 1)
		local can = insp + 0.5 >= previewCost
		createBtn.Text = "CREATE " .. previewCost
		createBtn.BackgroundColor3 = can and Color3.fromRGB(255, 170, 40) or Color3.fromRGB(150, 90, 90)
		inspText.Text = can and "INSPIRATION" or string.format("ready in %.1fs", (previewCost - insp) / math.max(1, state and state.regen or 10))
	else
		inspGhost.Visible = false
		createBtn.Text = (state and state.pen) and "CREATE ✎" or "CREATE"
		createBtn.BackgroundColor3 = Color3.fromRGB(255, 170, 40)
		inspText.Text = "INSPIRATION " .. math.floor(insp)
	end
	-- pen glow on the text box
	local boxStroke = ideaBox.Parent:FindFirstChildOfClass("UIStroke")
	if boxStroke then
		if state and state.pen then
			boxStroke.Color = C.gold:Lerp(Color3.new(1, 1, 1), 0.5 + 0.5 * math.sin(now * 6))
			boxStroke.Thickness = 4
		else
			boxStroke.Color = C.ink
			boxStroke.Thickness = 2.5
		end
	end
	-- idea chips (always 3: empty ones are ghosts)
	local elapsed = now - stateAt
	for i = 1, 3 do
		local ch = ideaChips[i]
		local a = state and state.active and state.active[i]
		if a then
			local lft = math.max(0, (a.left or 0) - elapsed)
			ch.Title.Text = escape(a.label)
			ch.BackgroundTransparency = 0.15
			ch.Life.Visible = true
			ch.Life.Fill.Size = UDim2.fromScale(lft / math.max(1, a.life or 20), 1)
			ch.Life.Fill.BackgroundColor3 = typeof(a.color) == "Color3" and a.color or C.good
			ch.Life.Fill.BackgroundTransparency = (lft < 3 and math.sin(now * 14) > 0) and 0.7 or 0
		else
			ch.Title.Text = "-"
			ch.BackgroundTransparency = 0.7
			ch.Life.Visible = false
		end
	end
	local w = state and state.weapon
	weaponChip.Visible = w ~= nil
	if w then
		local lft = math.max(0, (w.left or 0) - elapsed)
		local wait = math.max(0, (w.wait or 0) - elapsed)
		weaponChip.Title.Text = "✋ " .. escape(w.label)
		weaponChip.Life.Fill.Size = UDim2.fromScale(lft / math.max(1, w.life or 15), 1)
		weaponChip.Life.Fill.BackgroundColor3 = Color3.fromRGB(255, 190, 90)
		weaponChip.Cd.Visible = wait > 0
		weaponChip.Cd.Size = UDim2.fromScale(1, math.clamp(wait / math.max(0.1, w.cd or 1), 0, 1))
	end
	-- finisher
	local charge = state and state.charge or 0
	local used = state and state.finisherUsed
	finFill.Size = UDim2.fromScale(1, 1 - math.clamp(charge / 100, 0, 1))
	if used then
		finLabel.Text = "USED"
		finBtn.BackgroundColor3 = Color3.fromRGB(90, 80, 110)
	elseif charge >= 100 and finisherTarget then
		finLabel.Text = "READY!"
		finBtn.BackgroundColor3 = Color3.fromRGB(190, 110, 255):Lerp(Color3.new(1, 1, 1), 0.3 + 0.3 * math.sin(now * 10))
	elseif charge >= 100 then
		finLabel.Text = "FINISH"
		finBtn.BackgroundColor3 = Color3.fromRGB(170, 110, 255)
	else
		finLabel.Text = math.floor(charge) .. "%"
		finBtn.BackgroundColor3 = Color3.fromRGB(110, 80, 170)
	end
	-- dash cooldown
	if cb.dashWait then
		local wdash = cb.dashWait()
		dashFill.Size = UDim2.fromScale(1, math.clamp(wdash / (config.DashCooldown or 2.5), 0, 1))
	end
	-- feed fade
	for i = #feedRows, 1, -1 do
		local r = feedRows[i]
		if now - r.t > 6 then
			r.row:Destroy()
			table.remove(feedRows, i)
		end
	end
	stepAnnounce()
	stepMarkers(dt)
end

return Ui
