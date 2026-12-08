--[[
	ImpactFrames: disegna a schermo i frame descritti nella tabella "Impact" di una mossa.

	Come funziona un frame:
	  - il MONDO diventa bianco / nero piatto con un ColorCorrectionEffect locale
	  - i PERSONAGGI diventano silhouette piene con degli Highlight
	  - sopra, in una ScreenGui, vengono disegnati i tratti: raggi, tagli, pennellate,
	    tratteggi, linee di velocita', crepe, cerchi, retini, schizzi e kanji

	Niente immagini: ogni forma e' fatta di Frame ruotati.

	TRATTO A MANO ("line boil"): i tratti non stanno mai fermi. Ogni pochi tick vengono
	ridisegnati con un piccolo tremolio, come i fotogrammi disegnati a mano degli anime.

	CAMPI DI UN FRAME (tutti opzionali tranne n)
	  n       = durata in tick (1 tick = 1/60 s)
	  bg      = mondo: "white" | "black" | "tone" (bianco/nero contrastato) | "none"
	  tint    = colore che tinge il mondo (es. bg = "white", tint = "paper" -> foglio di carta)
	  fig     = colore pieno del bersaglio (silhouette); figA = attaccante (se manca usa fig)
	  out     = colore del contorno delle silhouette
	  flash   = { colore, opacita' }  velo a tutto schermo
	  focus   = "T" | "A" | "C" (centro schermo): da dove partono le coordinate (di base quello della sequenza)
	  boil    = quanto tremano i tratti (0 = fermi, 1 = normale, 2 = nervoso)
	  cam     = { dx, dy, zoom, roll }  scossone di camera di QUEL frame

	  rays    = { n, seed, r0, r1, w, col }                 linee di concentrazione dal punto d'impatto
	  streaks = { {x, y, angolo, lunghezza, spessore, col}, ... }   tagli netti
	  ink     = { {x, y, angolo, lunghezza, spessore, col, seed}, ... }   pennellate d'inchiostro (setole + schizzi)
	  hatch   = { {x, y, w, h, angolo, n, seed, col, spessore}, ... }    tratteggio a penna dentro un rettangolo
	  lines   = { angle, n, seed, w, col, gap, len }        linee di velocita' parallele su tutto lo schermo
	  cracks  = { n, seed, len, w, col, r0 }                crepe a zig-zag dal punto d'impatto
	  rings   = { {x, y, raggio, spessore, col, a0, a1}, ... }   cerchi (o archi a0..a1 gradi) tracciati a mano
	  rects   = { {x, y, w, h, rot, col, opacita'}, ... }   lastre piene (bande, vignette)
	  dots    = { {x, y, w, h, angolo, passo, raggio, col}, ... }   retino a puntini che sfuma
	  splat   = { {x, y, raggio, col, seed}, ... }          schizzo d'inchiostro con goccioline
	  blobs   = { {x, y, raggio, col}, ... }                macchie tonde
	  glyph   = { testo, x, y, grandezza, rotazione, col }  (oppure una lista di glyph)

	Coordinate: l'origine e' il punto d'impatto a schermo (focus), l'unita' e' l'altezza
	dello schermo (0.5 = meta' schermo). y positivo = verso il basso. Angoli in gradi,
	positivi = la linea sale verso destra.

	Colori: "white", "black", "paper" (carta), "ink" (china), "red", oppure una chiave
	della tavolozza in minuscolo ("core", "edge", "hot", "dark", "gold", "steel").
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

local Fx = require(script.Parent.Fx)
local Shared = require(script.Parent.Shared)
local MoveKit = Shared.MoveKit

local ImpactFrames = {}

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local NAMED = {
	white = WHITE,
	black = BLACK,
	paper = Color3.fromRGB(250, 243, 226),
	ink = Color3.fromRGB(16, 14, 26),
	red = Color3.fromRGB(226, 30, 44),
}

local WORLD = {
	white = { Brightness = 1, Contrast = 1, Saturation = -1, TintColor = WHITE },
	black = { Brightness = -1, Contrast = 1, Saturation = -1, TintColor = BLACK },
	tone = { Brightness = 0.06, Contrast = 0.9, Saturation = -0.9, TintColor = Color3.fromRGB(236, 230, 255) },
}

local BOIL_EVERY = 3 -- ogni quanti tick i tratti vengono ridisegnati ("a passo tre")
local DEFAULT_BOIL = 0.7

local cos = math.cos
local sin = math.sin
local rad = math.rad

function ImpactFrames.new(ctx)
	local self = {}
	local config = ctx.config
	local sequences = ctx.move.Impact

	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local camera = workspace.CurrentCamera

	-- colori per nome: quelli fissi + la tavolozza della mossa in minuscolo
	local colors = {}
	for k, v in pairs(NAMED) do
		colors[k] = v
	end
	for k, v in pairs(ctx.palette) do
		colors[string.lower(k)] = v
	end

	local function colorOf(name)
		return colors[name] or WHITE
	end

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
	--   ray  = sfuma da un capo (spina)        pen = sfuma ai due capi (tratto di penna)
	--   pill = bordi tondi                     bar = rettangolo pieno
	-----------------------------------------------------------------
	local CENTER = Vector2.new(0.5, 0.5)
	local makers = {}

	function makers.ray()
		local f = Fx.new("Frame", { AnchorPoint = CENTER, BorderSizePixel = 0, ZIndex = 3 }, canvas)
		Fx.new("UIGradient", { Transparency = Fx.ns({ { 0, 1 }, { 0.4, 0 }, { 1, 0 } }) }, f)
		return f
	end

	function makers.pen()
		local f = Fx.new("Frame", { AnchorPoint = CENTER, BorderSizePixel = 0, ZIndex = 4 }, canvas)
		Fx.new("UIGradient", { Transparency = Fx.ns({ { 0, 1 }, { 0.12, 0 }, { 0.8, 0 }, { 1, 1 } }) }, f)
		return f
	end

	function makers.pill()
		local f = Fx.new("Frame", { AnchorPoint = CENTER, BorderSizePixel = 0, ZIndex = 4 }, canvas)
		Fx.new("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
		return f
	end

	function makers.bar()
		return Fx.new("Frame", { AnchorPoint = CENTER, BorderSizePixel = 0, ZIndex = 3 }, canvas)
	end

	function makers.label()
		return Fx.new("TextLabel", {
			AnchorPoint = CENTER,
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBlack,
			TextScaled = true,
			Text = "",
			ZIndex = 4,
		}, canvas)
	end

	local pools = {}
	local used = {}
	for kind in pairs(makers) do
		pools[kind] = {}
		used[kind] = 0
	end

	local function get(kind)
		local n = used[kind] + 1
		used[kind] = n
		local f = pools[kind][n]
		if not f then
			f = makers[kind]()
			pools[kind][n] = f
		end
		f.Visible = true
		return f
	end

	local function resetPools()
		for kind in pairs(used) do
			used[kind] = 0
		end
	end

	local function hideUnused()
		for kind, pool in pairs(pools) do
			for i = used[kind] + 1, #pool do
				pool[i].Visible = false
			end
		end
	end

	-- una forma: centro (px), lunghezza, spessore, angolo in gradi (positivo = sale verso destra)
	local function shape(kind, color, cx, cy, len, thick, angle, alpha)
		local f = get(kind)
		f.BackgroundColor3 = color
		f.BackgroundTransparency = 1 - (alpha or 1)
		f.Rotation = -angle
		f.Size = UDim2.fromOffset(math.max(len, 1), math.max(thick, 1))
		f.Position = UDim2.fromOffset(cx, cy)
		return f
	end

	-----------------------------------------------------------------
	-- disegno. "b" = generatore del tremolio di QUESTO ridisegno, "k" = quanto trema
	-----------------------------------------------------------------
	local boilRng = Random.new(1)
	local boilK = 0

	local function jit(amount)
		if boilK <= 0 then
			return 0
		end
		return boilRng:NextNumber(-amount, amount) * boilK
	end

	local function drawRays(r, fx, fy, h)
		local rng = Random.new(r.seed or 1)
		local color = colorOf(r.col)
		local n = r.n
		for i = 1, n do
			local angle = ((i - 1) + rng:NextNumber(-0.35, 0.35)) * (360 / n) + jit(0.5)
			local inner = r.r0 * rng:NextNumber(0.7, 1.6) * h * (1 + jit(0.07))
			local outer = r.r1 * h
			local w = math.max(r.w * rng:NextNumber(0.5, 1.5) * h * (1 + jit(0.2)), 1)
			local a = rad(angle)
			local dx = cos(a)
			local dy = sin(a)
			-- spina lunga e sottile
			local len = outer - inner
			local f = shape("ray", color, fx + dx * (inner + len / 2), fy + dy * (inner + len / 2), len, w, -angle)
			f.ZIndex = 3
			-- base larga verso il bordo dello schermo
			local len2 = len * 0.45
			shape("ray", color, fx + dx * (outer - len2 / 2), fy + dy * (outer - len2 / 2), len2, w * 2.4, -angle)
		end
	end

	local STREAK_LAYERS = { { 1, 0.28 }, { 0.72, 0.62 }, { 0.42, 1 } }

	local function drawStreak(s, fx, fy, h)
		local color = colorOf(s[6])
		local cx = fx + (s[1] + jit(0.003)) * h
		local cy = fy + (s[2] + jit(0.003)) * h
		local angle = s[3] + jit(0.35)
		for i = 1, #STREAK_LAYERS do
			local layer = STREAK_LAYERS[i]
			shape("pill", color, cx, cy, s[4] * layer[1] * h, s[5] * layer[2] * h * (1 + jit(0.08)), angle)
		end
	end

	local function drawBlob(b, fx, fy, h)
		local d = b[3] * 2 * h * (1 + jit(0.05))
		shape("pill", colorOf(b[4]), fx + b[1] * h, fy + b[2] * h, d, d, 0)
	end

	-- pennellata: un fascio di setole lunghe e irregolari + un corpo pieno + schizzi in coda
	local function drawInk(s, fx, fy, h)
		local color = colorOf(s[6])
		local rng = Random.new(s[7] or 7)
		local angle = s[3] + jit(0.5)
		local a = rad(angle)
		local dx = cos(a)
		local dy = -sin(a)
		local px = -dy
		local py = dx
		local cx = fx + (s[1] + jit(0.004)) * h
		local cy = fy + (s[2] + jit(0.004)) * h
		local len = s[4] * h
		local w = s[5] * h
		local bristles = 7
		for i = 1, bristles do
			local off = ((i - (bristles + 1) / 2) / bristles) * w * 1.1
			local l = len * rng:NextNumber(0.68, 1.0) * (1 + jit(0.03))
			local along = len * rng:NextNumber(-0.07, 0.07)
			local th = (w / bristles) * rng:NextNumber(0.9, 1.9)
			shape("pen", color, cx + dx * along + px * off, cy + dy * along + py * off, l, th, angle + rng:NextNumber(-1.1, 1.1) + jit(0.4))
		end
		shape("pill", color, cx, cy, len * 0.74, w * 0.5, angle)
		-- setole che scappano e goccioline verso la punta
		for i = 1, 3 do
			local side = rng:NextNumber(-1, 1)
			local at = rng:NextNumber(0.3, 0.56)
			shape("pen", color, cx + dx * len * at + px * side * w * 0.9, cy + dy * len * at + py * side * w * 0.9, len * rng:NextNumber(0.12, 0.3), math.max(w * 0.06, 1), angle + side * 3 + jit(1))
		end
		for i = 1, 4 do
			local at = rng:NextNumber(0.46, 0.62)
			local side = rng:NextNumber(-1.4, 1.4)
			local d = w * rng:NextNumber(0.1, 0.34) * (1 + jit(0.15))
			shape("pill", color, cx + dx * len * at + px * side * w, cy + dy * len * at + py * side * w, d, d, 0)
		end
	end

	-- tratteggio: n tratti di penna paralleli dentro un rettangolo ruotato
	local function drawHatch(t, fx, fy, h)
		local color = colorOf(t[8])
		local rng = Random.new(t[7] or 3)
		local angle = t[5]
		local a = rad(angle)
		local dx = cos(a)
		local dy = -sin(a)
		local px = -dy
		local py = dx
		local cx = fx + t[1] * h
		local cy = fy + t[2] * h
		local w = t[3] * h
		local hh = t[4] * h
		local n = t[6]
		local lw = (t[9] or 0.005) * h
		for i = 1, n do
			local v = ((i - 0.5) / n - 0.5) * hh + rng:NextNumber(-0.3, 0.3) * (hh / n) + jit(0.002) * h
			local l = w * rng:NextNumber(0.5, 1.0) * (1 + jit(0.05))
			local u = w * rng:NextNumber(-0.18, 0.18)
			shape("pen", color, cx + dx * u + px * v, cy + dy * u + py * v, l, lw * rng:NextNumber(0.7, 1.6), angle + rng:NextNumber(-1.5, 1.5) + jit(0.6))
		end
	end

	-- linee di velocita': tratti paralleli lungo "angle", sparsi su tutto lo schermo
	local function drawLines(l, fx, fy, h)
		local color = colorOf(l.col)
		local rng = Random.new(l.seed or 5)
		local angle = l.angle or 0
		local a = rad(angle)
		local dx = cos(a)
		local dy = -sin(a)
		local px = -dy
		local py = dx
		local gap = (l.gap or 0.12) * h
		local n = l.n or 24
		for i = 1, n do
			local side = 1
			if i % 2 == 0 then
				side = -1
			end
			local v = side * (gap + rng:NextNumber(0, 1) ^ 1.4 * 0.95 * h) + jit(0.004) * h
			local len = (l.len or 1.6) * h * rng:NextNumber(0.35, 1.0)
			local u = rng:NextNumber(-0.9, 0.9) * h + jit(0.02) * h
			local w = math.max((l.w or 0.008) * h * rng:NextNumber(0.4, 1.8), 1)
			local kind = "pen"
			if i % 3 == 0 then
				kind = "ray"
			end
			shape(kind, color, fx + dx * u + px * v, fy + dy * u + py * v, len, w, angle)
		end
	end

	-- crepe: spezzate a zig-zag che partono dal punto d'impatto, con un rametto
	local function drawCracks(c, fx, fy, h)
		local color = colorOf(c.col)
		local rng = Random.new(c.seed or 9)
		local n = c.n or 7
		for i = 1, n do
			local angle = ((i - 1) + rng:NextNumber(-0.3, 0.3)) * (360 / n)
			local x = fx + cos(rad(angle)) * (c.r0 or 0.03) * h
			local y = fy - sin(rad(angle)) * (c.r0 or 0.03) * h
			local total = (c.len or 0.6) * h * rng:NextNumber(0.6, 1.2)
			local pieces = 4
			local w = (c.w or 0.012) * h
			for j = 1, pieces do
				local bend = angle + rng:NextNumber(-34, 34) + jit(1.2)
				local len = (total / pieces) * rng:NextNumber(0.7, 1.3)
				local ex = x + cos(rad(bend)) * len
				local ey = y - sin(rad(bend)) * len
				shape("bar", color, (x + ex) / 2, (y + ey) / 2, len * 1.04, math.max(w * (1 - (j - 1) / pieces * 0.75), 1), bend)
				if j == 2 then
					local fork = bend + rng:NextNumber(30, 60) * (rng:NextInteger(0, 1) * 2 - 1)
					local fl = len * rng:NextNumber(0.5, 0.9)
					shape("bar", color, x + cos(rad(fork)) * fl / 2, y - sin(rad(fork)) * fl / 2, fl, math.max(w * 0.4, 1), fork)
				end
				x = ex
				y = ey
			end
		end
	end

	-- cerchio (o arco) tracciato a mano: tanti trattini che non chiudono mai perfettamente
	local function drawRing(r, fx, fy, h)
		local color = colorOf(r[5])
		local a0 = r[6] or 0
		local a1 = r[7] or 360
		local radius = r[3] * h
		local span = a1 - a0
		local segs = math.max(6, math.floor(26 * math.abs(span) / 360 + 0.5))
		local cx = fx + (r[1] + jit(0.003)) * h
		local cy = fy + (r[2] + jit(0.003)) * h
		local step = span / segs
		for i = 1, segs do
			local mid = a0 + (i - 0.5) * step
			local rr = radius * (1 + jit(0.012))
			local len = 2 * rr * math.tan(rad(math.abs(step)) / 2) * 1.12
			shape("bar", color, cx + cos(rad(mid)) * rr, cy - sin(rad(mid)) * rr, len, r[4] * h * (1 + jit(0.18)), mid + 90)
		end
	end

	local function drawRect(r, fx, fy, h)
		shape("bar", colorOf(r[6]), fx + r[1] * h, fy + r[2] * h, r[3] * h, r[4] * h, r[5] or 0, r[7])
	end

	-- retino: griglia di puntini che rimpiccioliscono lungo il rettangolo
	local function drawDots(d, fx, fy, h)
		local color = colorOf(d[8])
		local a = rad(d[5] or 0)
		local dx = cos(a)
		local dy = -sin(a)
		local px = -dy
		local py = dx
		local step = math.max(d[6], 0.012)
		local cols = math.floor(d[3] / step)
		local rows = math.floor(d[4] / step)
		while cols * rows > 220 do
			step = step * 1.15
			cols = math.floor(d[3] / step)
			rows = math.floor(d[4] / step)
		end
		local cx = fx + d[1] * h
		local cy = fy + d[2] * h
		for i = 0, cols - 1 do
			local u = (i + 0.5) / cols
			local size = d[7] * 2 * h * (1 - u * 0.85)
			if size >= 1.5 then
				for j = 0, rows - 1 do
					local uu = (u - 0.5) * d[3] * h
					local vv = ((j + 0.5) / rows - 0.5) * d[4] * h
					if i % 2 == 1 then
						vv = vv + step * h * 0.5
					end
					shape("pill", color, cx + dx * uu + px * vv, cy + dy * uu + py * vv, size, size, 0)
				end
			end
		end
	end

	-- schizzo: macchia + goccioline + colature radiali
	local function drawSplat(s, fx, fy, h)
		local color = colorOf(s[4])
		local rng = Random.new(s[5] or 11)
		local cx = fx + s[1] * h
		local cy = fy + s[2] * h
		local r = s[3] * h
		shape("pill", color, cx, cy, r * 2 * (1 + jit(0.06)), r * 1.8 * (1 + jit(0.06)), rng:NextNumber(0, 180))
		for i = 1, 8 do
			local ang = rad(rng:NextNumber(0, 360))
			local dist = r * rng:NextNumber(1.2, 3.2) * (1 + jit(0.05))
			local d = r * rng:NextNumber(0.1, 0.42)
			shape("pill", color, cx + cos(ang) * dist, cy + sin(ang) * dist, d, d, 0)
		end
		for i = 1, 4 do
			local angle = rng:NextNumber(0, 360)
			local len = r * rng:NextNumber(1.4, 3.4)
			local ang = rad(angle)
			shape("ray", color, cx + cos(ang) * (r * 0.6 + len / 2), cy - sin(ang) * (r * 0.6 + len / 2), len, math.max(r * rng:NextNumber(0.1, 0.24), 1), angle + 180)
		end
	end

	local function drawGlyph(g, fx, fy, h)
		local f = get("label")
		f.Text = g[1]
		f.Position = UDim2.fromOffset(fx + (g[2] + jit(0.004)) * h, fy + (g[3] + jit(0.004)) * h)
		f.Size = UDim2.fromOffset(g[4] * h, g[4] * h)
		f.Rotation = (g[5] or 0) + jit(0.8)
		f.TextColor3 = colorOf(g[6])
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

	local function setWorld(mode, tint)
		local w = WORLD[mode]
		if not w then
			cc.Enabled = false
			return
		end
		cc.Brightness = w.Brightness
		cc.Contrast = w.Contrast
		cc.Saturation = w.Saturation
		if tint and mode ~= "black" then
			cc.TintColor = colorOf(tint)
		else
			cc.TintColor = w.TintColor
		end
		cc.Enabled = true
	end

	local function focusOf(which)
		local size = camera.ViewportSize
		if which == "C" then
			return size.X / 2, size.Y / 2, size.Y
		end
		local p = camera:WorldToViewportPoint(ctx.focusPoint(which))
		if p.Z <= 0 then
			return size.X / 2, size.Y / 2, size.Y
		end
		local x = math.clamp(p.X, size.X * 0.1, size.X * 0.9)
		local y = math.clamp(p.Y, size.Y * 0.1, size.Y * 0.9)
		return x, y, size.Y
	end

	local function each(list, fn, fx, fy, h)
		if list then
			for i = 1, #list do
				fn(list[i], fx, fy, h)
			end
		end
	end

	local current = nil
	local currentStep = -1

	local function render(seq, frame, index, boilStep)
		resetPools()
		local reduced = config.ReducedFlashing
		local fx, fy, h = focusOf(frame.focus or seq.focus or "T")

		boilK = frame.boil or seq.boil or DEFAULT_BOIL
		boilRng = Random.new(index * 7919 + boilStep * 104729 + 17)

		if reduced then
			setWorld("tone")
			setHighlight(hlTarget, nil)
			setHighlight(hlAttacker, nil)
		else
			setWorld(frame.bg, frame.tint)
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

		each(frame.rects, drawRect, fx, fy, h)
		each(frame.dots, drawDots, fx, fy, h)
		if frame.lines then
			drawLines(frame.lines, fx, fy, h)
		end
		if frame.rays then
			drawRays(frame.rays, fx, fy, h)
		end
		each(frame.hatch, drawHatch, fx, fy, h)
		if frame.cracks then
			drawCracks(frame.cracks, fx, fy, h)
		end
		each(frame.rings, drawRing, fx, fy, h)
		each(frame.ink, drawInk, fx, fy, h)
		each(frame.streaks, drawStreak, fx, fy, h)
		each(frame.splat, drawSplat, fx, fy, h)
		each(frame.blobs, drawBlob, fx, fy, h)
		if frame.glyph and config.Kanji then
			local g = frame.glyph
			if type(g[1]) == "table" then
				each(g, drawGlyph, fx, fy, h)
			else
				drawGlyph(g, fx, fy, h)
			end
		end
		hideUnused()
	end

	local function clear()
		resetPools()
		hideUnused()
		veil.BackgroundTransparency = 1
		cc.Enabled = false
		setHighlight(hlTarget, nil)
		setHighlight(hlAttacker, nil)
		current = nil
		currentStep = -1
	end

	-- Mostra il frame giusto della sequenza. elapsed = secondi dall'inizio della sequenza.
	-- Ritorna l'offset di camera del frame (o nil).
	function self.show(name, elapsed)
		if not config.ImpactFrames then
			return nil
		end
		local seq = sequences[name]
		local frame, index = MoveKit.frameAt(seq, elapsed)
		if not seq or not frame then
			if current then
				clear()
			end
			return nil
		end
		local boilStep = math.floor(elapsed * MoveKit.TickRate / BOIL_EVERY + 0.001)
		if frame ~= current or boilStep ~= currentStep then
			current = frame
			currentStep = boilStep
			render(seq, frame, index, boilStep)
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
