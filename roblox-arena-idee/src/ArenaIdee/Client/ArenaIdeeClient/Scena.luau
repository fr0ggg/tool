--[[
	SCENA (client): gli "eventi di scena" dei comportamenti (Server/Behaviors ACT.show -> Fx "bhfx").
	Solo effetti: niente danni, niente collisioni. Pezzi Anchored, CanCollide/CanQuery/CanTouch spenti.
	  glyphs   simboli che piovono / esplodono / salgono / girano (tx = i simboli: "01", "$", "ZZZ", "?!")
	  screen   uno schermo sopra la cosa con righe che scorrono (tx = parole da mescolare: "ERROR_404_HACK")
	  label    scritta grande che salta fuori (tx = "HACKED!", "BONK", "404")
	  tint     colora il modello (Highlight) a impulsi
	  glitch   il modello sfarfalla di colori, quadratini che saltano intorno
	  props    pezzetti che schizzano fuori e rimbalzano (mode = cube ball cyl wedge)
	  bolt     fulmine dal cielo          spot   colonna di luce        ring   anelli che si allargano
	  confetti coriandoli                 holo   ologramma che gira (tx = scritta sopra)
	  smoke    sbuffi di fumo colorato    sparkle scintille            beamto raggio da chi lo fa al punto
	  bubble   fumetto che parla sopra la cosa (tx = la frase, scritta lettera per lettera)
	  meter    barra che si riempie (tx = etichetta: "LOADING", "CHARGE"), poi lampeggia FULL
	  count    conto alla rovescia sopra la cosa (n = da quanto parte, tx = la parola finale: "BOOM!")
	  flash    lampo di colore sullo schermo di chi e' vicino (r = raggio)
	  shake    la telecamera di chi e' vicino trema (r = raggio, size = forza)
	  rainbow  arcobaleno ad arco sopra la cosa
	  firework razzetti che salgono ed esplodono in scintille
]]

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

local Scena = {}
local folder = workspace
local player = Players.LocalPlayer

local V3 = Vector3.new
local rnd = math.random

local function myPos()
	local c = player.Character
	local h = c and c:FindFirstChild("HumanoidRootPart")
	return h and h.Position
end

local function tween(obj, t, goal, style, dir)
	local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
	tw:Play()
	return tw
end

local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = props.material or Enum.Material.Neon
	p.Color = props.color or Color3.new(1, 1, 1)
	p.Transparency = props.transp or 0
	p.Shape = props.shape or Enum.PartType.Block
	p.Size = props.size or V3(1, 1, 1)
	p.CFrame = props.cf or CFrame.new()
	p.Parent = folder
	Debris:AddItem(p, props.life or 3)
	return p
end

local RunService = game:GetService("RunService")

-- chiama fn(tempo trascorso) ogni frame (ogni "step" secondi se dato) finche' dura o finche' fn ritorna false
local function every(dur, step, fn)
	local t0 = os.clock()
	local nextT = 0
	local conn
	conn = RunService.Heartbeat:Connect(function()
		local k = os.clock() - t0
		if k >= dur then
			conn:Disconnect()
			return
		end
		if step and k < nextT then
			return
		end
		nextT = k + (step or 0)
		local ok, more = pcall(fn, k)
		if not ok or more == false then
			conn:Disconnect()
		end
	end)
end

local function text(tx)
	if type(tx) ~= "string" or tx == "" then
		return nil
	end
	return (string.gsub(tx, "_", " "))
end

-- un simbolo a caso del testo (rispetta le lettere UTF-8: ♥ ♪ ★ sono piu' byte)
local function chars(tx)
	local out = {}
	for ch in string.gmatch(tx, "[%z\1-\127\194-\244][\128-\191]*") do
		if ch ~= " " then
			out[#out + 1] = ch
		end
	end
	if #out == 0 then
		out[1] = "?"
	end
	return out
end

local function billboard(adornee, size, txt, color, font)
	local bb = Instance.new("BillboardGui")
	bb.Size = size
	bb.AlwaysOnTop = false
	bb.LightInfluence = 0
	bb.MaxDistance = 220
	bb.Adornee = adornee
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = font or Enum.Font.FredokaOne
	l.TextScaled = true
	l.Text = txt
	l.TextColor3 = color
	l.TextStrokeTransparency = 0.2
	l.TextStrokeColor3 = Color3.new(0, 0, 0)
	l.Parent = bb
	bb.Parent = adornee
	return bb, l
end

local function holder(pos, life)
	return part({ size = V3(0.2, 0.2, 0.2), cf = CFrame.new(pos), transp = 1, life = life })
end

local function topOf(d)
	local h = math.clamp(tonumber(d.h) or 4, 1, 40)
	if typeof(d.model) == "Instance" and d.model.Parent then
		local ok, cf, size = pcall(function()
			return d.model:GetBoundingBox()
		end)
		if ok then
			return cf.Position + V3(0, size.Y / 2, 0), size.Y
		end
	end
	return d.pos + V3(0, h, 0), h
end

local H = {}

H.glyphs = function(d)
	local list = chars(text(d.tx) or "01")
	local n = math.clamp(d.n or 18, 1, 40)
	local r = math.clamp(d.r or 6, 1, 30)
	local dur = math.clamp(d.dur or 2, 0.4, 6)
	local mode = d.mode or "rain"
	local size = math.clamp(d.size or 1.6, 0.5, 6)
	local center = d.pos
	for i = 1, n do
		task.delay((i / n) * dur * (mode == "rain" and 0.7 or 0.25), function()
			local ch = list[rnd(1, #list)]
			local c = (d.c2 and rnd() < 0.4) and d.c2 or d.c
			local a = rnd() * math.pi * 2
			local dd = rnd() * r
			local start, goal
			if mode == "burst" then
				start = center + V3(0, 2, 0)
				goal = start + V3(math.cos(a) * r, rnd() * r * 0.6 + 1, math.sin(a) * r)
			elseif mode == "rise" then
				start = center + V3(math.cos(a) * dd, 0.5, math.sin(a) * dd)
				goal = start + V3(0, 6 + rnd() * 4, 0)
			elseif mode == "orbit" or mode == "swirl" then
				start = center + V3(math.cos(a) * r, 1 + rnd() * 3, math.sin(a) * r)
				goal = nil
			else -- rain
				start = center + V3(math.cos(a) * dd, 10 + rnd() * 4, math.sin(a) * dd)
				goal = V3(start.X, center.Y + 0.3, start.Z)
			end
			local hp = holder(start, dur + 0.6)
			local bb, l = billboard(hp, UDim2.fromScale(size, size), ch, c, mode == "rain" and Enum.Font.Code or Enum.Font.FredokaOne)
			bb.Size = UDim2.new(size, 0, size, 0)
			local life = dur * 0.6 + rnd() * 0.4
			if goal then
				tween(hp, life, { CFrame = CFrame.new(goal) }, mode == "rain" and Enum.EasingStyle.Linear or Enum.EasingStyle.Quad)
			else
				local spin = (mode == "swirl" and 4 or 2) * (rnd() < 0.5 and 1 or -1)
				every(life, nil, function(k)
					if not hp.Parent then
						return false
					end
					local rr = mode == "swirl" and r * (1 - k / life) or r
					hp.CFrame = CFrame.new(center + V3(math.cos(a + k * spin) * rr, 1.5 + k * (mode == "swirl" and 2 or 0.3), math.sin(a + k * spin) * rr))
				end)
			end
			task.delay(life * 0.7, function()
				if l.Parent then
					tween(l, life * 0.3, { TextTransparency = 1, TextStrokeTransparency = 1 })
				end
			end)
		end)
	end
end


-- righe che scorrono su una faccia di una parte vera del modello (solo su questo client, poi si toglie)
H.screenOn = function(d, p, face, dur)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face
	sg.CanvasSize = Vector2.new(400, 240)
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	sg.LightInfluence = 0
	sg.Brightness = 2
	sg.Adornee = p
	sg.Parent = p
	Debris:AddItem(sg, dur + 0.2)
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.new(0, 0.02, 0.02)
	bg.BackgroundTransparency = 0.05
	bg.BorderSizePixel = 0
	bg.Parent = sg
	local words = {}
	for wd in string.gmatch(d.tx or "01", "[^_]+") do
		words[#words + 1] = wd
	end
	local lines = {}
	for i = 1, 8 do
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(1, -10, 0, 30)
		l.Position = UDim2.fromOffset(5, (i - 1) * 30)
		l.Font = Enum.Font.Code
		l.TextSize = 26
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextColor3 = d.c
		l.Text = ""
		l.Parent = bg
		lines[i] = l
	end
	every(dur, 0.09, function()
		if not sg.Parent then
			return false
		end
		for i = 1, 7 do
			lines[i].Text = lines[i + 1].Text
			lines[i].TextColor3 = lines[i + 1].TextColor3
		end
		local t = {}
		for _ = 1, rnd(2, 5) do
			local wd = words[rnd(1, #words)]
			if #words == 1 and #wd <= 3 then
				local cs = chars(wd)
				local g = {}
				for _ = 1, rnd(4, 8) do
					g[#g + 1] = cs[rnd(1, #cs)]
				end
				wd = table.concat(g)
			end
			t[#t + 1] = wd
		end
		lines[8].Text = table.concat(t, " ")
		lines[8].TextColor3 = (d.c2 and rnd() < 0.3) and d.c2 or d.c
	end)
	-- lo schermo si accende anche di luce
	local light = Instance.new("SurfaceLight")
	light.Face = face
	light.Color = d.c
	light.Brightness = 2
	light.Range = 10
	light.Parent = p
	Debris:AddItem(light, dur + 0.2)
end

-- lo schermo vero del modello (computer, tv, telefono...): una parte con un nome da schermo
local SCREEN_WORDS = { "screen", "monitor", "display", "lcd", "tv", "schermo", "panel", "glass", "visor", "face" }
local FACES = {
	{ Enum.NormalId.Front, Vector3.new(0, 0, -1) },
	{ Enum.NormalId.Back, Vector3.new(0, 0, 1) },
	{ Enum.NormalId.Left, Vector3.new(-1, 0, 0) },
	{ Enum.NormalId.Right, Vector3.new(1, 0, 0) },
	{ Enum.NormalId.Top, Vector3.new(0, 1, 0) },
}
local function realScreen(model)
	if typeof(model) ~= "Instance" or not model.Parent then
		return nil
	end
	local best, bestA = nil, 0
	for _, p in ipairs(model:GetDescendants()) do
		if p:IsA("BasePart") then
			local n = string.lower(p.Name)
			for _, w in ipairs(SCREEN_WORDS) do
				if string.find(n, w, 1, true) then
					local sz = p.Size
					local a = math.max(sz.X * sz.Y, sz.X * sz.Z, sz.Y * sz.Z)
					if a > bestA and a > 0.5 then
						best, bestA = p, a
					end
					break
				end
			end
		end
	end
	if not best then
		-- modelli del kit (parti senza nome): il pannello Neon sottile piu' grande e' lo schermo
		for _, p in ipairs(model:GetDescendants()) do
			if p:IsA("BasePart") and p.Material == Enum.Material.Neon then
				local sz = p.Size
				local dims = { sz.X, sz.Y, sz.Z }
				table.sort(dims)
				if dims[1] <= 0.12 and dims[2] >= 0.45 then
					local a = dims[2] * dims[3]
					if a > bestA and a > 0.4 then
						best, bestA = p, a
					end
				end
			end
		end
	end
	if not best then
		return nil
	end
	-- la faccia grande piu' girata verso la telecamera
	local cam = workspace.CurrentCamera
	local toCam = cam and (cam.CFrame.Position - best.Position).Unit or V3(0, 0, 1)
	local face, score = Enum.NormalId.Front, -2
	local sz = best.Size
	for _, fv in ipairs(FACES) do
		local f, loc = fv[1], fv[2]
		local nrm = best.CFrame:VectorToWorldSpace(loc)
		local area = (loc.X ~= 0 and sz.Y * sz.Z) or (loc.Y ~= 0 and sz.X * sz.Z) or sz.X * sz.Y
		local sc = nrm:Dot(toCam) + math.min(area / bestA, 1) * 0.6
		if sc > score then
			face, score = f, sc
		end
	end
	return best, face
end

H.screen = function(d)
	local top, hgt = topOf(d)
	local w = math.clamp((d.size or 1) * math.max(4, hgt * 0.9), 3, 16)
	local dur = math.clamp(d.dur or 3, 0.5, 8)
	local onPart, onFace = realScreen(d.model)
	if onPart then
		return H.screenOn(d, onPart, onFace, dur)
	end
	local scr = part({ size = V3(w, w * 0.6, 0.15), cf = CFrame.new(top + V3(0, w * 0.4 + 0.6, 0)), color = Color3.new(0.02, 0.03, 0.03), material = Enum.Material.SmoothPlastic, transp = 0.1, life = dur + 0.5 })
	local cam = workspace.CurrentCamera
	if cam then
		local look = cam.CFrame.Position - scr.Position
		look = V3(look.X, 0, look.Z)
		if look.Magnitude > 0.1 then
			scr.CFrame = CFrame.lookAt(scr.Position, scr.Position + look)
		end
	end
	local frame = part({ size = V3(w + 0.4, w * 0.6 + 0.4, 0.1), cf = scr.CFrame * CFrame.new(0, 0, 0.06), color = d.c, transp = 0.2, life = dur + 0.5 })
	frame.Transparency = 0.3
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.CanvasSize = Vector2.new(400, 240)
	sg.LightInfluence = 0
	sg.Brightness = 2
	sg.Adornee = scr
	sg.Parent = scr
	local words = {}
	for wd in string.gmatch(d.tx or "01", "[^_]+") do
		words[#words + 1] = wd
	end
	local lines = {}
	for i = 1, 8 do
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.new(1, -10, 0, 30)
		l.Position = UDim2.fromOffset(5, (i - 1) * 30)
		l.Font = Enum.Font.Code
		l.TextSize = 26
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextColor3 = d.c
		l.Text = ""
		l.Parent = sg
		lines[i] = l
	end
	local function newLine()
		local s = {}
		for _ = 1, rnd(2, 5) do
			local wd = words[rnd(1, #words)]
			if #words == 1 and #wd <= 3 then
				-- pochi simboli: una riga di simboli a caso ("01" -> 0110 1001...)
				local cs = chars(wd)
				local g = {}
				for _ = 1, rnd(4, 8) do
					g[#g + 1] = cs[rnd(1, #cs)]
				end
				wd = table.concat(g)
			end
			s[#s + 1] = wd
		end
		return table.concat(s, " ")
	end
	every(dur, 0.09, function()
		if not scr.Parent then
			return false
		end
		for i = 1, 7 do
			lines[i].Text = lines[i + 1].Text
			lines[i].TextColor3 = lines[i + 1].TextColor3
		end
		lines[8].Text = newLine()
		lines[8].TextColor3 = (d.c2 and rnd() < 0.3) and d.c2 or d.c
	end)
	task.delay(dur - 0.3, function()
		if scr.Parent then
			tween(scr, 0.3, { Size = V3(w, 0.05, 0.15) })
			tween(frame, 0.3, { Size = V3(w + 0.4, 0.05, 0.1), Transparency = 1 })
		end
	end)
end

H.label = function(d)
	local top = topOf(d)
	local dur = math.clamp(d.dur or 1.6, 0.5, 5)
	local hp = holder(top + V3(rnd() - 0.5, 1.5, rnd() - 0.5), dur + 0.3)
	local s = math.clamp(d.size or 1, 0.4, 3)
	local bb, l = billboard(hp, UDim2.fromOffset(220 * s, 80 * s), text(d.tx) or "!", d.c)
	bb.AlwaysOnTop = true
	l.Rotation = rnd(-12, 12)
	local sc = Instance.new("UIScale")
	sc.Scale = 0.1
	sc.Parent = bb
	tween(sc, 0.18, { Scale = 1.25 }, Enum.EasingStyle.Back)
	task.delay(0.18, function()
		if sc.Parent then
			tween(sc, 0.12, { Scale = 1 })
		end
	end)
	tween(hp, dur, { CFrame = hp.CFrame + V3(0, 2.5, 0) })
	task.delay(dur * 0.7, function()
		if l.Parent then
			tween(l, dur * 0.3, { TextTransparency = 1, TextStrokeTransparency = 1 })
		end
	end)
end

local function highlight(model, color, dur)
	if typeof(model) ~= "Instance" or not model.Parent then
		return nil
	end
	local hl = Instance.new("Highlight")
	hl.FillColor = color
	hl.OutlineColor = color
	hl.FillTransparency = 0.4
	hl.OutlineTransparency = 0
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.Adornee = model
	hl.Parent = model
	Debris:AddItem(hl, dur)
	return hl
end

H.tint = function(d)
	local dur = math.clamp(d.dur or 1.5, 0.3, 6)
	local hl = highlight(d.model, d.c, dur)
	if not hl then
		return
	end
	every(dur, nil, function(t)
		if not hl.Parent then
			return false
		end
		local k = t / dur
		hl.FillTransparency = 0.3 + 0.5 * math.abs(math.sin(k * 12)) + 0.2 * k
	end)
end

H.glitch = function(d)
	local dur = math.clamp(d.dur or 1.5, 0.3, 5)
	local hl = highlight(d.model, d.c, dur)
	local top, hgt = topOf(d)
	local mid = top - V3(0, hgt / 2, 0)
	local cols = { d.c, d.c2 or Color3.fromRGB(255, 0, 140), Color3.fromRGB(0, 255, 255), Color3.new(1, 1, 1) }
	every(dur, 0.06, function()
		do
			if hl and hl.Parent then
				hl.FillColor = cols[rnd(1, #cols)]
				hl.FillTransparency = rnd() < 0.3 and 0 or 0.6
				hl.Enabled = rnd() > 0.15
			end
			for _ = 1, 2 do
				local sz = 0.3 + rnd() * hgt * 0.25
				part({ size = V3(sz, sz * 0.4, 0.1), cf = CFrame.new(mid + V3((rnd() - 0.5) * hgt, (rnd() - 0.5) * hgt, (rnd() - 0.5) * hgt)), color = cols[rnd(1, #cols)], life = 0.12, transp = 0.1 })
			end
		end
	end)
end

local SHAPES = { cube = Enum.PartType.Block, ball = Enum.PartType.Ball, cyl = Enum.PartType.Cylinder, wedge = Enum.PartType.Wedge }

H.props = function(d)
	local n = math.clamp(d.n or 8, 1, 24)
	local r = math.clamp(d.r or 8, 2, 30)
	local s = math.clamp(d.size or 0.8, 0.2, 4)
	local shape = SHAPES[d.mode or "cube"] or Enum.PartType.Block
	local from = (d.pos or d.from) + V3(0, 2, 0)
	for i = 1, n do
		local a = rnd() * math.pi * 2
		local dist = r * (0.4 + rnd() * 0.6)
		local land = V3(from.X + math.cos(a) * dist, d.pos.Y + s / 2, from.Z + math.sin(a) * dist)
		local p = part({ size = V3(s, s, s), shape = shape, cf = CFrame.new(from), color = (d.c2 and i % 2 == 0) and d.c2 or d.c, material = Enum.Material.SmoothPlastic, life = 2.6 })
		local up = from + (land - from) * 0.5 + V3(0, 3 + rnd() * 4, 0)
		tween(p, 0.25, { CFrame = CFrame.new(up) * CFrame.Angles(rnd() * 6, rnd() * 6, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		task.delay(0.25, function()
			if p.Parent then
				tween(p, 0.35, { CFrame = CFrame.new(land) * CFrame.Angles(rnd() * 6, rnd() * 6, 0) }, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)
			end
		end)
		task.delay(1.8, function()
			if p.Parent then
				tween(p, 0.6, { Transparency = 1, Size = V3(0.05, 0.05, 0.05) })
			end
		end)
	end
end

H.bolt = function(d)
	local to = d.pos
	local from = to + V3((rnd() - 0.5) * 6, 40, (rnd() - 0.5) * 6)
	local prev = from
	for i = 1, 8 do
		local k = i / 8
		local nxt = i == 8 and to or (from:Lerp(to, k) + V3((rnd() - 0.5) * 3, 0, (rnd() - 0.5) * 3))
		local len = (nxt - prev).Magnitude
		local seg = part({ size = V3(0.35, 0.35, len), cf = CFrame.lookAt((prev + nxt) / 2, nxt), color = d.c, life = 0.35 })
		tween(seg, 0.3, { Transparency = 1 })
		prev = nxt
	end
	local flash = part({ shape = Enum.PartType.Ball, size = V3(1, 1, 1), cf = CFrame.new(to), color = d.c, life = 0.5 })
	tween(flash, 0.4, { Size = V3(8, 8, 8), Transparency = 1 })
end

H.spot = function(d)
	local dur = math.clamp(d.dur or 1.5, 0.3, 5)
	local r = math.clamp(d.r or 3, 1, 15)
	local col = part({ shape = Enum.PartType.Cylinder, size = V3(60, 0.2, 0.2), cf = CFrame.new(d.pos + V3(0, 30, 0)) * CFrame.Angles(0, 0, math.rad(90)), color = d.c, transp = 0.5, life = dur + 0.5 })
	tween(col, 0.2, { Size = V3(60, r * 2, r * 2) }, Enum.EasingStyle.Back)
	task.delay(dur, function()
		if col.Parent then
			tween(col, 0.4, { Size = V3(60, 0.1, 0.1), Transparency = 1 })
		end
	end)
end

H.ring = function(d)
	local n = math.clamp(d.n or 3, 1, 6)
	local r = math.clamp(d.r or 8, 2, 30)
	for i = 1, n do
		task.delay((i - 1) * 0.15, function()
			local w = part({ shape = Enum.PartType.Cylinder, size = V3(0.1, 1, 1), cf = CFrame.new(d.pos + V3(0, 0.25 + i * 0.06, 0)) * CFrame.Angles(0, 0, math.rad(90)), color = (d.c2 and i % 2 == 0) and d.c2 or d.c, transp = 0.2, life = 1 })
			tween(w, 0.6, { Size = V3(0.1, r * 2, r * 2), Transparency = 1 })
		end)
	end
end

H.confetti = function(d)
	local n = math.clamp(d.n or 30, 5, 60)
	local r = math.clamp(d.r or 6, 2, 20)
	local cols = { d.c, d.c2 or Color3.fromRGB(255, 220, 60), Color3.fromRGB(80, 200, 255), Color3.fromRGB(255, 90, 160), Color3.fromRGB(120, 255, 120) }
	for _ = 1, n do
		local a, dd = rnd() * math.pi * 2, rnd() * r
		local start = d.pos + V3(math.cos(a) * dd, 8 + rnd() * 5, math.sin(a) * dd)
		local p = part({ size = V3(0.35, 0.05, 0.25), cf = CFrame.new(start), color = cols[rnd(1, #cols)], material = Enum.Material.SmoothPlastic, life = 3 })
		tween(p, 2 + rnd(), { CFrame = CFrame.new(start.X + (rnd() - 0.5) * 3, d.pos.Y + 0.2, start.Z + (rnd() - 0.5) * 3) * CFrame.Angles(rnd() * 9, rnd() * 9, rnd() * 9) }, Enum.EasingStyle.Sine)
	end
end

H.holo = function(d)
	local top, hgt = topOf(d)
	local dur = math.clamp(d.dur or 2.5, 0.5, 6)
	local s = math.clamp((d.size or 1) * hgt * 0.5, 1.5, 10)
	local shape = (d.mode == "ball") and Enum.PartType.Ball or Enum.PartType.Block
	local p = part({ shape = shape, size = V3(s, s, s), cf = CFrame.new(top + V3(0, s * 0.8, 0)), color = d.c, transp = 0.6, material = Enum.Material.ForceField, life = dur + 0.4 })
	every(dur, nil, function(k)
		if not p.Parent then
			return false
		end
		p.CFrame = CFrame.new(top + V3(0, s * 0.8 + math.sin(k * 3) * 0.3, 0)) * CFrame.Angles(k * 0.7, k * 1.5, 0)
	end)
	if text(d.tx) then
		local bb = billboard(p, UDim2.fromOffset(200, 50), text(d.tx), d.c2 or d.c, Enum.Font.Code)
		bb.StudsOffset = V3(0, s * 0.7, 0)
	end
end

H.smoke = function(d)
	local n = math.clamp(d.n or 8, 2, 20)
	local r = math.clamp(d.r or 4, 1, 15)
	for i = 1, n do
		task.delay(i * 0.05, function()
			local a, dd = rnd() * math.pi * 2, rnd() * r
			local p = part({ shape = Enum.PartType.Ball, size = V3(1, 1, 1), cf = CFrame.new(d.pos + V3(math.cos(a) * dd, 1, math.sin(a) * dd)), color = (d.c2 and i % 2 == 0) and d.c2 or d.c, material = Enum.Material.SmoothPlastic, transp = 0.3, life = 2 })
			local g = 2 + rnd() * 3
			tween(p, 1.6, { Size = V3(g, g, g), Transparency = 1, CFrame = p.CFrame + V3(0, 2 + rnd() * 2, 0) })
		end)
	end
end

H.sparkle = function(d)
	local n = math.clamp(d.n or 14, 3, 40)
	local r = math.clamp(d.r or 4, 1, 15)
	for i = 1, n do
		task.delay(rnd() * 0.4, function()
			local a = rnd() * math.pi * 2
			local p0 = d.pos + V3(math.cos(a) * rnd() * r, 1 + rnd() * 4, math.sin(a) * rnd() * r)
			local p = part({ size = V3(0.3, 0.3, 0.3), cf = CFrame.new(p0) * CFrame.Angles(0, 0, math.rad(45)), color = (d.c2 and i % 2 == 0) and d.c2 or d.c, life = 0.8 })
			tween(p, 0.6, { Size = V3(0.02, 0.9, 0.02), Transparency = 1 })
		end)
	end
end

H.beamto = function(d)
	local a = (d.from or d.pos) + V3(0, 0.5, 0)
	local b = d.pos + V3(0, 1, 0)
	local len = (b - a).Magnitude
	if len < 0.5 then
		return
	end
	local w = math.clamp(d.size or 0.6, 0.1, 4)
	local p = part({ size = V3(w, w, len), cf = CFrame.lookAt((a + b) / 2, b), color = d.c, transp = 0.1, life = math.clamp(d.dur or 0.6, 0.2, 3) + 0.4 })
	tween(p, math.clamp(d.dur or 0.6, 0.2, 3), { Size = V3(0.05, 0.05, len), Transparency = 1 })
end

H.bubble = function(d)
	local top = topOf(d)
	local msg = text(d.tx) or "..."
	local dur = math.clamp(d.dur or 2.5, 1, 6)
	local hp = holder(top + V3(0, 2.5, 0), dur + 0.3)
	local s = math.clamp(d.size or 1, 0.5, 2.5)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(260 * s, 90 * s)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.MaxDistance = 200
	bb.Adornee = hp
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(1, 0.8)
	f.BackgroundColor3 = Color3.new(1, 1, 1)
	f.BorderSizePixel = 0
	f.Parent = bb
	local cr = Instance.new("UICorner")
	cr.CornerRadius = UDim.new(0.3, 0)
	cr.Parent = f
	local st = Instance.new("UIStroke")
	st.Color = d.c
	st.Thickness = 3
	st.Parent = f
	local tail = Instance.new("Frame")
	tail.Size = UDim2.fromScale(0.08, 0.25)
	tail.Position = UDim2.fromScale(0.3, 0.72)
	tail.Rotation = 45
	tail.BackgroundColor3 = Color3.new(1, 1, 1)
	tail.BorderSizePixel = 0
	tail.Parent = bb
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(0.9, 0.8)
	l.Position = UDim2.fromScale(0.05, 0)
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = Color3.fromRGB(30, 30, 40)
	l.Text = ""
	l.ZIndex = 2
	l.Parent = bb
	bb.Parent = hp
	local letters = chars(string.gsub(msg, " ", "\1"))
	local n = #letters
	every(dur, 0.04, function(k)
		local shown = math.min(n, math.floor(k / 0.04) + 1)
		l.Text = (string.gsub(table.concat(letters, "", 1, shown), "\1", " "))
		return true
	end)
end

H.meter = function(d)
	local top = topOf(d)
	local dur = math.clamp(d.dur or 2, 0.6, 5)
	local hp = holder(top + V3(0, 2, 0), dur + 0.8)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(200, 50)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.MaxDistance = 200
	bb.Adornee = hp
	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 0.45)
	back.Position = UDim2.fromScale(0, 0.55)
	back.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
	back.BorderSizePixel = 0
	back.Parent = bb
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = d.c
	fill.BorderSizePixel = 0
	fill.Parent = back
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 0.55)
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.2
	local label = text(d.tx) or "CHARGING"
	l.Text = label
	l.Parent = bb
	bb.Parent = hp
	tween(fill, dur, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Linear)
	every(dur + 0.7, 0.1, function(k)
		if k < dur then
			l.Text = label .. " " .. math.floor(k / dur * 100) .. "%"
		else
			l.Text = "FULL!"
			fill.BackgroundColor3 = (math.floor(k * 10) % 2 == 0) and (d.c2 or Color3.new(1, 1, 1)) or d.c
		end
		return true
	end)
end

H.count = function(d)
	local top = topOf(d)
	local from = math.clamp(math.floor(tonumber(d.n) or 3), 1, 10)
	local step = math.clamp((d.dur or from * 0.6) / (from + 1), 0.25, 1)
	local hp = holder(top + V3(0, 2.5, 0), step * (from + 1) + 0.6)
	local s = math.clamp(d.size or 1, 0.5, 3)
	local bb, l = billboard(hp, UDim2.fromOffset(140 * s, 120 * s), tostring(from), d.c)
	bb.AlwaysOnTop = true
	local sc = Instance.new("UIScale")
	sc.Parent = bb
	local last = -1
	every(step * (from + 1) + 0.5, nil, function(k)
		local i = math.floor(k / step)
		if i ~= last then
			last = i
			if i < from then
				l.Text = tostring(from - i)
				l.TextColor3 = (i % 2 == 0) and d.c or (d.c2 or Color3.new(1, 1, 1))
			else
				l.Text = text(d.tx) or "GO!"
				l.TextColor3 = d.c2 or d.c
				bb.Size = UDim2.fromOffset(260 * s, 120 * s)
			end
			sc.Scale = 1.5
			tween(sc, step * 0.8, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		return true
	end)
end

local function nearMe(d)
	local me = myPos()
	local r = math.clamp(tonumber(d.r) or 30, 4, 120)
	return me and (me - d.pos).Magnitude <= r
end

H.flash = function(d)
	if not nearMe(d) then
		return
	end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "ScenaFlash"
	cc.TintColor = d.c
	cc.Brightness = 0.35
	cc.Parent = game:GetService("Lighting")
	Debris:AddItem(cc, 2)
	tween(cc, math.clamp(d.dur or 0.6, 0.2, 2), { Brightness = 0, TintColor = Color3.new(1, 1, 1) })
end

local shakeN = 0
H.shake = function(d)
	if not nearMe(d) then
		return
	end
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	local dur = math.clamp(d.dur or 0.6, 0.2, 2)
	local power = math.clamp(d.size or 1, 0.2, 3) * 0.6
	shakeN = shakeN + 1
	local name = "ScenaShake" .. shakeN
	local t0 = os.clock()
	RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, function()
		local k = os.clock() - t0
		if k > dur then
			RunService:UnbindFromRenderStep(name)
			return
		end
		local a = power * (1 - k / dur)
		cam.CFrame = cam.CFrame * CFrame.Angles(math.rad((rnd() - 0.5) * a), math.rad((rnd() - 0.5) * a), 0)
			+ V3((rnd() - 0.5) * a * 0.4, (rnd() - 0.5) * a * 0.4, 0)
	end)
end

local RAINBOW = {
	Color3.fromRGB(255, 60, 60), Color3.fromRGB(255, 150, 40), Color3.fromRGB(255, 230, 50),
	Color3.fromRGB(70, 220, 90), Color3.fromRGB(60, 150, 255), Color3.fromRGB(150, 80, 255),
}
H.rainbow = function(d)
	local top = topOf(d)
	local r = math.clamp(tonumber(d.r) or 8, 3, 25)
	local dur = math.clamp(d.dur or 2.5, 1, 6)
	local yaw = rnd() * math.pi
	for band = 1, #RAINBOW do
		local rr = r - band * 0.5
		for i = 0, 12 do
			local a = math.pi * i / 12
			local p = part({
				size = V3(math.max(0.6, rr * math.pi / 12 * 1.15), 0.55, 0.4),
				color = RAINBOW[band],
				transp = 1,
				cf = CFrame.new(top) * CFrame.Angles(0, yaw, 0) * CFrame.new(math.cos(a) * rr, math.sin(a) * rr - r * 0.3, 0) * CFrame.Angles(0, 0, a + math.pi / 2),
				life = dur + 0.5,
			})
			task.delay(i * 0.03, function()
				if p.Parent then
					tween(p, 0.2, { Transparency = 0.25 })
				end
			end)
			task.delay(dur * 0.75, function()
				if p.Parent then
					tween(p, dur * 0.25, { Transparency = 1 })
				end
			end)
		end
	end
end

H.firework = function(d)
	local n = math.clamp(math.floor(tonumber(d.n) or 3), 1, 8)
	local r = math.clamp(tonumber(d.r) or 6, 2, 20)
	for i = 1, n do
		task.delay((i - 1) * 0.25, function()
			local from = d.pos + V3((rnd() - 0.5) * r, 0, (rnd() - 0.5) * r)
			local up = from + V3(0, 14 + rnd() * 8, 0)
			local col = (i % 2 == 0 and d.c2) or d.c
			local rk = part({ size = V3(0.4, 1.2, 0.4), color = col, cf = CFrame.new(from), life = 1.2 })
			tween(rk, 0.7, { CFrame = CFrame.new(up) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			task.delay(0.7, function()
				if rk.Parent then
					rk:Destroy()
				end
				for j = 1, 14 do
					local dir = V3(rnd() - 0.5, rnd() - 0.5, rnd() - 0.5).Unit
					local sp = part({ size = V3(0.35, 0.35, 0.35), color = col, shape = Enum.PartType.Ball, cf = CFrame.new(up), life = 1.4 })
					tween(sp, 1.1, { CFrame = CFrame.new(up + dir * (5 + rnd() * 4) - V3(0, 2, 0)), Transparency = 1 })
				end
			end)
		end)
	end
end

function Scena.init(f)
	folder = f or workspace
end

function Scena.play(d)
	if type(d) ~= "table" or typeof(d.pos) ~= "Vector3" then
		return
	end
	local me = myPos()
	if me and (d.pos - me).Magnitude > 260 then
		return
	end
	if typeof(d.c) ~= "Color3" then
		d.c = Color3.new(1, 1, 1)
	end
	if d.c2 ~= nil and typeof(d.c2) ~= "Color3" then
		d.c2 = nil
	end
	local h = H[d.k]
	if h then
		h(d)
	end
end

return Scena
