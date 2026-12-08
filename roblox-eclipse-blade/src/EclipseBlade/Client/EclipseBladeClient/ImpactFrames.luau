--[[
	ImpactFrames: disegna a schermo i frame descritti in ImpactFrameData.

	Come funziona un frame:
	  - il MONDO diventa bianco / nero piatto con un ColorCorrectionEffect locale
	  - i PERSONAGGI diventano silhouette piene con degli Highlight
	  - sopra, in una ScreenGui, vengono disegnati raggi, tagli, macchie e kanji

	Niente immagini: ogni forma e' fatta di Frame ruotati.
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

local Fx = require(script.Parent.Fx)
local Shared = require(script.Parent.Shared)
local Data = Shared.ImpactFrameData

local ImpactFrames = {}

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)

local WORLD = {
	white = { Brightness = 1, Contrast = 1, Saturation = -1, TintColor = WHITE },
	black = { Brightness = -1, Contrast = 1, Saturation = -1, TintColor = BLACK },
	tone = { Brightness = 0.06, Contrast = 0.9, Saturation = -0.9, TintColor = Color3.fromRGB(236, 230, 255) },
}

function ImpactFrames.new(ctx)
	local self = {}
	local config = ctx.config
	local palette = ctx.palette

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local camera = workspace.CurrentCamera

	local gui = Fx.new("ScreenGui", {
		Name = "EclipseBladeImpact",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 900,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)

	local function fullFrame(name, zindex)
		return Fx.new("Frame", {
			Name = name,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = zindex,
		}, gui)
	end

	local veil = fullFrame("Veil", 1) -- velo colorato dei frame
	local canvas = fullFrame("Canvas", 2) -- contenitore delle forme
	local wash = fullFrame("Wash", 5) -- lampi normali (non impact frame)

	-- bande cinema
	local barTop = Fx.new("Frame", {
		Name = "BarTop", AnchorPoint = Vector2.new(0, 0), Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = BLACK, BorderSizePixel = 0, ZIndex = 8,
	}, gui)
	local barBottom = Fx.new("Frame", {
		Name = "BarBottom", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0),
		BackgroundColor3 = BLACK, BorderSizePixel = 0, ZIndex = 8,
	}, gui)

	local cc = Fx.new("ColorCorrectionEffect", { Name = "EclipseBladeImpactCC", Enabled = false }, Lighting)

	local function makeHighlight(character)
		if not character then
			return nil
		end
		return Fx.new("Highlight", {
			Name = "EclipseBladeSilhouette",
			Adornee = character,
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			FillTransparency = 0,
			OutlineTransparency = 0,
			Enabled = false,
		}, character)
	end
	local hlTarget = makeHighlight(ctx.target)
	local hlAttacker = makeHighlight(ctx.attacker)

	-----------------------------------------------------------------
	-- pool di forme
	-----------------------------------------------------------------
	local pools = { ray = {}, pill = {} }
	local used = { ray = 0, pill = 0 }

	local function getRay()
		used.ray = used.ray + 1
		local f = pools.ray[used.ray]
		if not f then
			f = Fx.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, ZIndex = 3 }, canvas)
			Fx.new("UIGradient", { Transparency = Fx.ns({ { 0, 1 }, { 0.4, 0 }, { 1, 0 } }) }, f)
			pools.ray[used.ray] = f
		end
		f.Visible = true
		return f
	end

	local function getPill()
		used.pill = used.pill + 1
		local f = pools.pill[used.pill]
		if not f then
			f = Fx.new("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, ZIndex = 4 }, canvas)
			Fx.new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
			pools.pill[used.pill] = f
		end
		f.Visible = true
		return f
	end

	local glyph = Fx.new("TextLabel", {
		Name = "Glyph",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack,
		TextScaled = true,
		Text = "",
		Visible = false,
		ZIndex = 4,
	}, canvas)

	local function resetPools()
		used.ray = 0
		used.pill = 0
	end

	local function hideUnused()
		for i = used.ray + 1, #pools.ray do
			pools.ray[i].Visible = false
		end
		for i = used.pill + 1, #pools.pill do
			pools.pill[i].Visible = false
		end
	end

	local function colorOf(name)
		if name == "white" then
			return WHITE
		elseif name == "black" then
			return BLACK
		elseif name == "core" then
			return palette.Core
		elseif name == "edge" then
			return palette.Edge
		elseif name == "hot" then
			return palette.Hot
		elseif name == "dark" then
			return palette.Dark
		elseif name == "gold" then
			return palette.Gold
		end
		return WHITE
	end

	-----------------------------------------------------------------
	-- disegno
	-----------------------------------------------------------------
	local function drawRays(r, fx, fy, h)
		local rng = Random.new(r.seed or 1)
		local color = colorOf(r.col)
		local n = r.n
		for i = 1, n do
			local angle = ((i - 1) + rng:NextNumber(-0.35, 0.35)) * (360 / n)
			local inner = r.r0 * rng:NextNumber(0.7, 1.6) * h
			local outer = r.r1 * h
			local w = math.max(r.w * rng:NextNumber(0.5, 1.5) * h, 1)
			local a = math.rad(angle)
			local dx = math.cos(a)
			local dy = math.sin(a)
			-- spina lunga e sottile
			local len = outer - inner
			local f = getRay()
			f.BackgroundColor3 = color
			f.Rotation = angle
			f.Size = UDim2.fromOffset(len, w)
			f.Position = UDim2.fromOffset(fx + dx * (inner + len / 2), fy + dy * (inner + len / 2))
			-- base larga verso il bordo dello schermo
			local len2 = len * 0.45
			local f2 = getRay()
			f2.BackgroundColor3 = color
			f2.Rotation = angle
			f2.Size = UDim2.fromOffset(len2, w * 2.4)
			f2.Position = UDim2.fromOffset(fx + dx * (outer - len2 / 2), fy + dy * (outer - len2 / 2))
		end
	end

	local STREAK_LAYERS = { { 1, 0.28 }, { 0.72, 0.62 }, { 0.42, 1 } }

	local function drawStreak(s, fx, fy, h)
		local color = colorOf(s[6])
		for i = 1, #STREAK_LAYERS do
			local layer = STREAK_LAYERS[i]
			local f = getPill()
			f.BackgroundColor3 = color
			f.Rotation = -s[3]
			f.Size = UDim2.fromOffset(s[4] * layer[1] * h, math.max(s[5] * layer[2] * h, 1))
			f.Position = UDim2.fromOffset(fx + s[1] * h, fy + s[2] * h)
		end
	end

	local function drawBlob(b, fx, fy, h)
		local f = getPill()
		f.BackgroundColor3 = colorOf(b[4])
		f.Rotation = 0
		f.Size = UDim2.fromOffset(b[3] * 2 * h, b[3] * 2 * h)
		f.Position = UDim2.fromOffset(fx + b[1] * h, fy + b[2] * h)
	end

	local function setHighlight(hl, fill, outline)
		if not hl or not hl.Parent then
			return
		end
		if not fill then
			hl.Enabled = false
			return
		end
		local c = colorOf(fill)
		hl.FillColor = c
		if outline then
			hl.OutlineColor = colorOf(outline)
		else
			hl.OutlineColor = c
		end
		hl.Enabled = true
	end

	local function setWorld(mode)
		local w = WORLD[mode]
		if not w then
			cc.Enabled = false
			return
		end
		cc.Brightness = w.Brightness
		cc.Contrast = w.Contrast
		cc.Saturation = w.Saturation
		cc.TintColor = w.TintColor
		cc.Enabled = true
	end

	local function focusOf(seq)
		local size = camera.ViewportSize
		local which = seq.focus or "T"
		if which == "C" then
			return size.X / 2, size.Y / 2, size.Y
		end
		local p, onScreen = camera:WorldToViewportPoint(ctx.focusPoint(which))
		if p.Z <= 0 then
			return size.X / 2, size.Y / 2, size.Y
		end
		local x = math.clamp(p.X, size.X * 0.1, size.X * 0.9)
		local y = math.clamp(p.Y, size.Y * 0.1, size.Y * 0.9)
		return x, y, size.Y
	end

	local current = nil

	local function render(seq, frame)
		resetPools()
		local reduced = config.ReducedFlashing
		local fx, fy, h = focusOf(seq)

		if reduced then
			setWorld("tone")
			setHighlight(hlTarget, nil)
			setHighlight(hlAttacker, nil)
		else
			setWorld(frame.bg)
			setHighlight(hlTarget, frame.fig, frame.out)
			setHighlight(hlAttacker, frame.figA or frame.fig, frame.out)
		end

		if frame.flash then
			veil.BackgroundColor3 = colorOf(frame.flash[1])
			local alpha = frame.flash[2]
			if reduced then
				alpha = alpha * 0.35
			end
			veil.BackgroundTransparency = 1 - alpha
		else
			veil.BackgroundTransparency = 1
		end

		if frame.rays then
			drawRays(frame.rays, fx, fy, h)
		end
		if frame.streaks then
			for i = 1, #frame.streaks do
				drawStreak(frame.streaks[i], fx, fy, h)
			end
		end
		if frame.blobs then
			for i = 1, #frame.blobs do
				drawBlob(frame.blobs[i], fx, fy, h)
			end
		end
		if frame.glyph and config.Kanji then
			local g = frame.glyph
			glyph.Text = g[1]
			glyph.Position = UDim2.fromOffset(fx + g[2] * h, fy + g[3] * h)
			glyph.Size = UDim2.fromOffset(g[4] * h, g[4] * h)
			glyph.Rotation = g[5]
			glyph.TextColor3 = colorOf(g[6])
			glyph.Visible = true
		else
			glyph.Visible = false
		end
		hideUnused()
	end

	local function clear()
		resetPools()
		hideUnused()
		glyph.Visible = false
		veil.BackgroundTransparency = 1
		cc.Enabled = false
		setHighlight(hlTarget, nil)
		setHighlight(hlAttacker, nil)
		current = nil
	end

	-- Mostra il frame giusto della sequenza. elapsed = secondi dall'inizio della sequenza.
	-- Ritorna l'offset di camera del frame (o nil).
	function self.show(name, elapsed)
		if not config.ImpactFrames then
			return nil
		end
		local seq = Data.Sequences[name]
		local frame = Data.frameAt(name, elapsed)
		if not seq or not frame then
			if current then
				clear()
			end
			return nil
		end
		if frame ~= current then
			current = frame
			render(seq, frame)
		end
		return frame.cam
	end

	function self.hide()
		if current then
			clear()
		end
	end

	-----------------------------------------------------------------
	-- lampi "normali" e bande cinema (fuori dagli impact frame)
	-----------------------------------------------------------------
	local washState = { alpha = 0, decay = 1 }

	function self.flash(colorName, alpha, dur)
		if config.ReducedFlashing then
			alpha = alpha * 0.3
		end
		wash.BackgroundColor3 = colorOf(colorName)
		washState.alpha = alpha
		washState.decay = alpha / math.max(dur, 0.01)
		wash.BackgroundTransparency = 1 - alpha
	end

	local barState = { value = 0, target = 0, speed = 1 }

	function self.setBars(amount, dur)
		if not config.Letterbox then
			return
		end
		barState.target = amount
		barState.speed = math.abs(amount - barState.value) / math.max(dur, 0.01)
	end

	function self.update(dt)
		if washState.alpha > 0 then
			washState.alpha = math.max(0, washState.alpha - washState.decay * dt)
			wash.BackgroundTransparency = 1 - washState.alpha
		end
		if barState.value ~= barState.target then
			local step = barState.speed * dt
			if barState.value < barState.target then
				barState.value = math.min(barState.target, barState.value + step)
			else
				barState.value = math.max(barState.target, barState.value - step)
			end
			barTop.Size = UDim2.fromScale(1, barState.value)
			barBottom.Size = UDim2.fromScale(1, barState.value)
		end
	end

	function self.destroy()
		gui:Destroy()
		cc:Destroy()
		if hlTarget then
			hlTarget:Destroy()
		end
		if hlAttacker then
			hlAttacker:Destroy()
		end
	end

	return self
end

return ImpactFrames
