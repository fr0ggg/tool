--[[
	FX2: effetti delle idee in PvP (client).
	  manifest  cerchio runico davanti a chi scrive mentre l'idea si forma
	  entrance  l'entrata spettacolare: portal, sky, cube, spin, orb (+ pop-in del modello)
	  punch     pugno (scia, colpo, terzo colpo con impact frame)
	  impact    onda d'urto a terra + impact frame se vicino
	  cast      un oggetto fermo "spara" (scossone del modello, sbuffo)
	Tutti i pezzi: Anchored, CanCollide/CanQuery/CanTouch spenti, mai complanari tra loro
	(ogni anello ha la sua altezza).
]]

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

local Fx2 = {}
local Juice
local folder
local player = Players.LocalPlayer

local function colr(c, def)
	if typeof(c) == "Color3" then
		return c
	end
	return def or Color3.new(1, 1, 1)
end

local function vec(v)
	if typeof(v) == "Vector3" then
		return v
	end
	return nil
end

local function myPos()
	local c = player.Character
	local h = c and c:FindFirstChild("HumanoidRootPart")
	return h and h.Position
end

local function far(pos, d)
	local me = myPos()
	return pos and me and (pos - me).Magnitude > d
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
	p.Size = props.size or Vector3.new(1, 1, 1)
	p.CFrame = props.cf or CFrame.new()
	p.Parent = folder
	Debris:AddItem(p, props.life or 3)
	return p
end

local function tween(obj, t, goal, style, dir)
	local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
	tw:Play()
	return tw
end

local UP = CFrame.Angles(0, 0, math.rad(90)) -- cilindro in piedi -> disco a terra

local function ring(pos, r, y, c, thick, life)
	return part({
		shape = Enum.PartType.Cylinder,
		size = Vector3.new(thick or 0.08, r * 2, r * 2),
		cf = CFrame.new(pos + Vector3.new(0, y, 0)) * UP,
		color = c,
		transp = 0.35,
		life = life or 2,
	})
end

local function sparks(pos, c, n, speed, life)
	for i = 1, n do
		local dir = Vector3.new(math.random() - 0.5, math.random() * 0.9 + 0.1, math.random() - 0.5).Unit
		local s = part({ size = Vector3.new(0.35, 0.35, 0.35), cf = CFrame.new(pos), color = c, life = (life or 0.6) + 0.1 })
		tween(s, life or 0.6, { CFrame = CFrame.new(pos + dir * (speed or 8)) * CFrame.Angles(math.random() * 6, math.random() * 6, 0), Size = Vector3.new(0.05, 0.05, 0.05), Transparency = 1 })
	end
end

local function dust(pos, r, n)
	for i = 1, n do
		local a = (i / n) * math.pi * 2
		local d = Vector3.new(math.cos(a), 0, math.sin(a))
		local s = part({ material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Ball, size = Vector3.new(1.4, 1.4, 1.4), cf = CFrame.new(pos + d * 0.5 + Vector3.new(0, 0.6, 0)), color = Color3.fromRGB(225, 215, 195), transp = 0.2, life = 1 })
		tween(s, 0.8, { CFrame = CFrame.new(pos + d * r + Vector3.new(0, 1.4, 0)), Size = Vector3.new(3, 3, 3), Transparency = 1 })
	end
end

local function groundAt(pos)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ex = { folder }
	if player.Character then
		table.insert(ex, player.Character)
	end
	params.FilterDescendantsInstances = ex
	local hit = workspace:Raycast(pos + Vector3.new(0, 6, 0), Vector3.new(0, -60, 0), params)
	if hit then
		return hit.Position
	end
	return pos
end

-- il modello appare "a molla": parte schiacciato, si allunga, rimbalza (solo client, sulle parti visibili)
local function popIn(model, dur)
	if typeof(model) ~= "Instance" or not model.Parent then
		return
	end
	local parts = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < 1 then
			table.insert(parts, d)
			if #parts > 60 then
				break
			end
		end
	end
	for _, p in ipairs(parts) do
		p.LocalTransparencyModifier = 1
	end
	local hl = Instance.new("Highlight")
	hl.FillColor = Color3.new(1, 1, 1)
	hl.FillTransparency = 0
	hl.OutlineTransparency = 1
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.Parent = model
	task.delay(0.04, function()
		for _, p in ipairs(parts) do
			if p.Parent then
				p.LocalTransparencyModifier = 0
			end
		end
	end)
	tween(hl, dur or 0.35, { FillTransparency = 1 })
	Debris:AddItem(hl, (dur or 0.35) + 0.1)
end

local H = {}
local banner = nil

-- cerchio runico che si chiude davanti a chi scrive
H.manifest = function(d)
	local pos = vec(d.pos)
	if not pos or far(pos, 400) then
		return
	end
	local t = math.clamp(tonumber(d.time) or 0.5, 0.2, 2)
	local c = colr(d.c)
	local own = colr(d.owner, c)
	local g = groundAt(pos)
	local r = d.big and 9 or 5
	local outer = ring(g, r, 0.12, own, 0.08, t + 0.4)
	local inner = ring(g, r * 0.25, 0.22, c, 0.08, t + 0.4)
	outer.Transparency = 0.6
	tween(outer, t, { Size = Vector3.new(0.08, r * 0.5, r * 0.5), Transparency = 0.1 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	tween(inner, t, { Size = Vector3.new(0.08, r * 1.2, r * 1.2), Transparency = 0.2 })
	-- 6 rune che girano
	for i = 1, 6 do
		local a0 = i / 6 * math.pi * 2
		local rune = part({ size = Vector3.new(0.5, 1.2, 0.2), color = own, life = t + 0.3 })
		local t0 = os.clock()
		local conn
		conn = game:GetService("RunService").Heartbeat:Connect(function()
			local k = (os.clock() - t0) / t
			if k >= 1 or not rune.Parent then
				conn:Disconnect()
				if rune.Parent then
					rune:Destroy()
				end
				return
			end
			local a = a0 + k * 5
			local rr = r * (1 - k * 0.7)
			rune.CFrame = CFrame.new(g + Vector3.new(math.cos(a) * rr, 0.8 + k * 2, math.sin(a) * rr)) * CFrame.Angles(0, -a, 0)
		end)
	end
	if Juice then
		Juice.sound("manifest", pos)
	end
end

local ENTR = {}

-- portale verticale che si apre e "sputa" la creatura
ENTR.portal = function(d, pos, c, own, h)
	local g = groundAt(pos)
	local disc = part({ shape = Enum.PartType.Cylinder, size = Vector3.new(0.3, 0.2, 0.2), cf = CFrame.new(g + Vector3.new(0, h * 0.5 + 1, 0)) * CFrame.Angles(0, math.rad(90), 0), color = own, transp = 0.15, life = 1.2 })
	tween(disc, 0.18, { Size = Vector3.new(0.3, h + 3, h + 3) }, Enum.EasingStyle.Back)
	task.delay(0.6, function()
		if disc.Parent then
			tween(disc, 0.25, { Size = Vector3.new(0.3, 0.1, 0.1), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end
	end)
	ring(g, h * 0.6 + 2, 0.14, c, 0.08, 0.6)
	sparks(g + Vector3.new(0, h * 0.5, 0), c, 12, 9, 0.6)
	dust(g, h * 0.5 + 3, 8)
	if Juice then
		Juice.sound("portal", pos)
		Juice.shakeAt(pos, 0.5, 0.25, 50)
	end
end

-- cade dal cielo con una scia e un tonfo
ENTR.sky = function(d, pos, c, own, h)
	local g = groundAt(pos)
	local beam = part({ size = Vector3.new(1.2, 60, 1.2), cf = CFrame.new(g + Vector3.new(0, 30, 0)), color = c, transp = 0.3, life = 0.8 })
	tween(beam, 0.5, { Size = Vector3.new(0.1, 60, 0.1), Transparency = 1 })
	task.delay(0.12, function()
		local w = ring(g, 1, 0.16, own, 0.1, 0.7)
		tween(w, 0.5, { Size = Vector3.new(0.1, h * 2 + 10, h * 2 + 10), Transparency = 1 })
		dust(g, h + 5, 12)
		if Juice then
			Juice.sound("land", pos)
			Juice.shakeAt(pos, 1.2, 0.35, 70)
		end
	end)
	if Juice then
		Juice.sound("skydrop", pos)
	end
end

-- un cubo luminoso che si apre (oggetti, costruzioni)
ENTR.cube = function(d, pos, c, own, h)
	local g = groundAt(pos)
	local s = math.clamp(h, 2, 14)
	local cube = part({ size = Vector3.new(1, 1, 1), cf = CFrame.new(g + Vector3.new(0, s * 0.5, 0)), color = own, transp = 0.2, life = 1, material = Enum.Material.ForceField })
	tween(cube, 0.2, { Size = Vector3.new(s, s, s), CFrame = CFrame.new(g + Vector3.new(0, s * 0.5, 0)) * CFrame.Angles(0, math.rad(45), 0) }, Enum.EasingStyle.Back)
	task.delay(0.3, function()
		if cube.Parent then
			tween(cube, 0.25, { Size = Vector3.new(s * 1.4, s * 1.4, s * 1.4), Transparency = 1 })
		end
		sparks(g + Vector3.new(0, s * 0.5, 0), c, 14, s + 4, 0.5)
	end)
	if Juice then
		Juice.sound("cube", pos)
	end
end

-- l'arma gira in aria e vola in mano
ENTR.spin = function(d, pos, c, own, h)
	local hand = typeof(d.model) == "Instance" and d.model.Parent and d.model:GetPivot().Position or pos
	local blade = part({ size = Vector3.new(0.4, math.clamp(h, 2, 8), 0.4), cf = CFrame.new(pos), color = c, transp = 0.1, life = 1 })
	local t0 = os.clock()
	local conn
	conn = game:GetService("RunService").Heartbeat:Connect(function()
		local k = (os.clock() - t0) / 0.55
		if k >= 1 or not blade.Parent then
			conn:Disconnect()
			if blade.Parent then
				blade:Destroy()
			end
			sparks(hand + Vector3.new(0, 1, 0), c, 8, 5, 0.4)
			if Juice then
				Juice.sound("swing", hand)
			end
			return
		end
		local e = k * k
		local p = pos:Lerp(hand + Vector3.new(0, 1, 0), e) + Vector3.new(0, math.sin(k * math.pi) * 3, 0)
		blade.CFrame = CFrame.new(p) * CFrame.Angles(k * 18, 0, k * 6)
	end)
	if Juice then
		Juice.sound("spin", pos)
	end
end

-- una sfera di luce scende sulla testa (poteri)
ENTR.orb = function(d, pos, c, own, h)
	local m = d.model
	local top = typeof(m) == "Instance" and m.Parent and (m:GetPivot().Position + Vector3.new(0, 3, 0)) or pos
	local orb = part({ shape = Enum.PartType.Ball, size = Vector3.new(2.5, 2.5, 2.5), cf = CFrame.new(top + Vector3.new(0, 8, 0)), color = c, transp = 0.1, life = 1.2 })
	tween(orb, 0.5, { CFrame = CFrame.new(top), Size = Vector3.new(1.2, 1.2, 1.2) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(0.5, function()
		if orb.Parent then
			tween(orb, 0.3, { Size = Vector3.new(9, 9, 9), Transparency = 1 })
		end
		sparks(top, c, 12, 7, 0.5)
		if Juice then
			Juice.sound("orb", top)
		end
	end)
end

H.entrance = function(d)
	local pos = vec(d.pos)
	if not pos and typeof(d.model) == "Instance" and d.model.Parent then
		pos = d.model:GetPivot().Position
	end
	if not pos or far(pos, 450) then
		return
	end
	local c = colr(d.c)
	local own = colr(d.owner, c)
	local h = math.clamp(tonumber(d.h) or 5, 1, 40)
	local f = ENTR[d.style] or ENTR.portal
	f(d, pos, c, own, h)
	if d.style ~= "spin" and d.style ~= "orb" then
		popIn(d.model, 0.35)
	end
end

H.punch = function(d)
	local pos = vec(d.pos)
	if not pos or far(pos, 250) then
		return
	end
	local c = colr(d.c, Color3.fromRGB(255, 230, 120))
	local mine = typeof(d.model) == "Instance" and d.model == player.Character
	if d.hit then
		local s = part({ shape = Enum.PartType.Ball, size = Vector3.new(1, 1, 1), cf = CFrame.new(pos), color = Color3.new(1, 1, 1), transp = 0, life = 0.3 })
		tween(s, 0.15, { Size = Vector3.new(d.final and 7 or 4, d.final and 7 or 4, d.final and 7 or 4), Transparency = 1 })
		sparks(pos, c, d.final and 14 or 6, d.final and 10 or 5, 0.35)
		if Juice then
			Juice.sound(d.final and "punchFinal" or "punch", pos)
			if d.final then
				local victimIsMe = typeof(d.target) == "Instance" and d.target == player.Character
				if mine or victimIsMe then
					Juice.impact(d.target, { color = c, shake = 2 })
					Juice.fov(4, 0.25)
				else
					Juice.shakeAt(pos, 0.8, 0.2, 40)
				end
			elseif mine then
				Juice.shake(0.35, 0.12)
			end
		end
	else
		local s = part({ size = Vector3.new(0.2, 0.2, 2.5), cf = CFrame.new(pos), color = c, transp = 0.4, life = 0.25 })
		tween(s, 0.15, { Transparency = 1 })
		if Juice then
			Juice.sound("punchMiss", pos)
		end
	end
end

H.impact = function(d)
	local pos = vec(d.pos)
	if not pos or far(pos, 500) then
		return
	end
	local r = math.clamp(tonumber(d.r) or 10, 2, 80)
	local c = colr(d.c)
	local g = groundAt(pos)
	local w = ring(g, 1, 0.18, c, 0.12, 0.8)
	tween(w, 0.45, { Size = Vector3.new(0.12, r * 2, r * 2), Transparency = 1 })
	local w2 = ring(g, 1, 0.3, Color3.new(1, 1, 1), 0.08, 0.6)
	tween(w2, 0.3, { Size = Vector3.new(0.08, r * 1.3, r * 1.3), Transparency = 1 })
	dust(g, r * 0.7, 10)
	if Juice then
		Juice.sound(d.big and "bigExplosion" or "explosion", pos)
		local me = myPos()
		local dist = me and (me - pos).Magnitude or 999
		if d.big and dist < r * 2.5 then
			Juice.impact(nil, { color = c, shake = 2.2 })
		else
			Juice.shakeAt(pos, d.big and 2 or 1, 0.4, r * 4)
		end
	end
end

local CAST_SOUND = { shoot = "can", beam = "laser", force = "zap", summon = "portal", explode = "explosion", spray = "splash" }

H.cast = function(d)
	local m = d.model
	if typeof(m) ~= "Instance" or not m.Parent then
		return
	end
	local pos = m:GetPivot().Position
	if far(pos, 300) then
		return
	end
	local c = colr(d.c)
	sparks(pos + Vector3.new(0, 2, 0), c, 6, 4, 0.35)
	local s = part({ material = Enum.Material.SmoothPlastic, shape = Enum.PartType.Ball, size = Vector3.new(1.5, 1.5, 1.5), cf = CFrame.new(pos + Vector3.new(0, 2, 0)), color = Color3.fromRGB(235, 235, 235), transp = 0.3, life = 0.6 })
	tween(s, 0.4, { Size = Vector3.new(4, 4, 4), Transparency = 1 })
	if Juice then
		Juice.sound(CAST_SOUND[d.kind] or "clank", pos)
	end
end

-- leggenda: colonna di luce dal cielo, raggi che girano, scossone (e impact frame per chi la chiama)
H.legend = function(d)
	local pos = vec(d.pos)
	if not pos or far(pos, 600) then
		return
	end
	local c = colr(d.c, Color3.fromRGB(255, 230, 140))
	local r = math.clamp(tonumber(d.r) or 8, 2, 30)
	local h = d.big and 160 or 90
	local beam = part({ shape = Enum.PartType.Cylinder, size = Vector3.new(h, r * 0.4, r * 0.4), cf = CFrame.new(pos + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)), color = c, transp = 0.15, life = 1.6 })
	tween(beam, 0.15, { Size = Vector3.new(h, r * 1.4, r * 1.4) }, Enum.EasingStyle.Back)
	task.delay(0.5, function()
		if beam.Parent then
			tween(beam, 0.8, { Size = Vector3.new(h, 0.2, 0.2), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end
	end)
	local w = ring(pos, 1, 0.2, c, 0.12, 1.2)
	tween(w, 0.6, { Size = Vector3.new(0.12, r * 3, r * 3), Transparency = 1 })
	for i = 1, (d.big and 10 or 6) do
		local a = i / (d.big and 10 or 6) * math.pi * 2
		local ray = part({ size = Vector3.new(0.6, 0.6, r * 2.5), cf = CFrame.new(pos + Vector3.new(0, 1, 0)) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -r * 1.25), color = c, transp = 0.3, life = 1 })
		tween(ray, 0.7, { Transparency = 1, Size = Vector3.new(0.1, 0.1, r * 4) })
	end
	sparks(pos + Vector3.new(0, 3, 0), c, d.big and 24 or 12, r + 6, 0.8)
	if Juice then
		Juice.sound(d.big and "thunder" or "zap", pos)
		if d.entrance then
			Juice.sound("unlock", pos)
		end
		local mine = typeof(d.model) == "Instance" and d.model == player.Character
		if mine and d.entrance then
			Juice.impact(d.model, { color = c, shake = 2.5 })
			Juice.fov(8, 0.5)
		else
			Juice.shakeAt(pos, d.big and 2.2 or 1, 0.5, d.big and 120 or 60)
		end
	end
end

-- scritta "SUPER!" quando un elemento batte l'altro
H.super = function(d)
	local pos = vec(d.pos)
	if not pos or far(pos, 200) then
		return
	end
	local c = colr(d.c, Color3.fromRGB(255, 220, 60))
	local holder = part({ size = Vector3.new(0.2, 0.2, 0.2), cf = CFrame.new(pos), transp = 1, life = 1.2 })
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(160, 60)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Parent = holder
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.Text = type(d.text) == "string" and string.sub(d.text, 1, 16) or "SUPER!"
	l.TextColor3 = c
	l.TextStrokeTransparency = 0
	l.Rotation = math.random(-12, 12)
	l.Parent = bb
	local sc = Instance.new("UIScale")
	sc.Scale = 0.2
	sc.Parent = l
	tween(sc, 0.18, { Scale = 1.15 }, Enum.EasingStyle.Back)
	tween(holder, 1, { CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) })
	task.delay(0.6, function()
		if l.Parent then
			tween(l, 0.4, { TextTransparency = 1, TextStrokeTransparency = 1 })
		end
	end)
	sparks(pos, c, 8, 5, 0.4)
	if Juice then
		Juice.sound("unlock", pos, 0.8, 1.3)
		Juice.shakeAt(pos, 0.5, 0.15, 40)
	end
end

-- combo: due idee vicine fanno una scena. Linea tra le due, anello, scritta grande "COMBO!" + nome
H.combo = function(d)
	local pos = vec(d.pos)
	if not pos or far(pos, 400) then
		return
	end
	local c = colr(d.c, Color3.fromRGB(255, 120, 220))
	local a, b = vec(d.a), vec(d.b)
	if a and b then
		local mid = (a + b) / 2
		local len = (b - a).Magnitude
		if len > 0.5 then
			local beam = part({ size = Vector3.new(0.5, 0.5, len), cf = CFrame.lookAt(mid, b), color = c, transp = 0.1, life = 0.7 })
			tween(beam, 0.5, { Size = Vector3.new(0.05, 0.05, len), Transparency = 1 })
		end
	end
	local g = groundAt(pos)
	local w = ring(g, 1, 0.22, c, 0.14, 1)
	tween(w, 0.5, { Size = Vector3.new(0.14, 26, 26), Transparency = 1 })
	local w2 = ring(g, 1, 0.35, Color3.new(1, 1, 1), 0.1, 0.7)
	tween(w2, 0.35, { Size = Vector3.new(0.1, 16, 16), Transparency = 1 })
	local flash = part({ shape = Enum.PartType.Ball, size = Vector3.new(2, 2, 2), cf = CFrame.new(pos + Vector3.new(0, 2, 0)), color = Color3.new(1, 1, 1), transp = 0, life = 0.35 })
	tween(flash, 0.25, { Size = Vector3.new(12, 12, 12), Transparency = 1 })
	sparks(pos + Vector3.new(0, 2, 0), c, 18, 12, 0.6)
	local holder = part({ size = Vector3.new(0.2, 0.2, 0.2), cf = CFrame.new(pos + Vector3.new(0, 6, 0)), transp = 1, life = 1.8 })
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(300, 110)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Parent = holder
	local top = Instance.new("TextLabel")
	top.BackgroundTransparency = 1
	top.Size = UDim2.fromScale(1, 0.62)
	top.Font = Enum.Font.LuckiestGuy
	top.TextScaled = true
	top.Text = "COMBO!"
	top.TextColor3 = c
	top.TextStrokeTransparency = 0
	top.Rotation = math.random(-8, 8)
	top.Parent = bb
	local sub = Instance.new("TextLabel")
	sub.BackgroundTransparency = 1
	sub.Position = UDim2.fromScale(0, 0.62)
	sub.Size = UDim2.fromScale(1, 0.38)
	sub.Font = Enum.Font.FredokaOne
	sub.TextScaled = true
	sub.Text = type(d.name) == "string" and string.sub(d.name, 1, 28) or ""
	sub.TextColor3 = Color3.new(1, 1, 1)
	sub.TextStrokeTransparency = 0
	sub.Parent = bb
	local sc = Instance.new("UIScale")
	sc.Scale = 0.1
	sc.Parent = top
	tween(sc, 0.22, { Scale = 1.2 }, Enum.EasingStyle.Back)
	tween(holder, 1.6, { CFrame = CFrame.new(pos + Vector3.new(0, 10, 0)) })
	task.delay(1.1, function()
		if top.Parent then
			tween(top, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 })
			tween(sub, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 })
		end
	end)
	if Juice then
		Juice.sound("unlock", pos, 1, 1.1)
		Juice.sound("explosion", pos, 0.6, 1.4)
		local mine = typeof(d.owner) == "Instance" and d.owner == player
		if mine then
			Juice.impact(nil, { color = c, shake = 1.8 })
			Juice.fov(5, 0.3)
		else
			Juice.shakeAt(pos, 1, 0.3, 60)
		end
	end
end

-- evocazione: lampo bianco (3 fotogrammi), fermo 0,08 s, scossone 0,25 s, suono secondo la rarita'.
-- Mythic/Secret: rallentatore locale 0,5 s, colonna di luce dal cielo, striscione per tutti.
local RARITY_COL = {
	Color3.fromRGB(200, 200, 205), Color3.fromRGB(110, 220, 110), Color3.fromRGB(80, 160, 255), Color3.fromRGB(180, 90, 255),
	Color3.fromRGB(255, 170, 40), Color3.fromRGB(255, 70, 120), Color3.fromRGB(40, 255, 230),
}
local RARITY_NAME = { "COMMON", "UNCOMMON", "RARE", "EPIC", "LEGENDARY", "MYTHIC", "SECRET" }
H.summon = function(d)
	local pos = vec(d.pos)
	if not pos or far(pos, 500) then
		return
	end
	local r = math.clamp(tonumber(d.rarity) or 1, 1, 7)
	local c = RARITY_COL[r]
	local mine = typeof(d.owner) == "Instance" and d.owner == player
	local w = ring(groundAt(pos), 1, 0.2, c, 0.1, 0.6)
	tween(w, 0.35, { Size = Vector3.new(0.1, 6 + r * 2, 6 + r * 2), Transparency = 1 })
	if r >= 3 then
		sparks(pos + Vector3.new(0, 2, 0), c, 4 + r * 2, 4 + r, 0.5)
	end
	if Juice then
		Juice.sound("unlock", pos, 0.5 + r * 0.08, 0.75 + r * 0.08)
		if r >= 4 then
			Juice.sound("zap", pos, 0.6, 0.8 + r * 0.05)
		end
	end
	if mine and Juice then
		Juice.flash(Color3.new(1, 1, 1), 0.55, 0.05)
		Juice.shake(0.6 + r * 0.1, 0.25)
		local ch = player.Character
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		if h and h.Health > 0 then
			-- fermo (hitstop): il personaggio si blocca un attimo
			local ws = h.WalkSpeed
			h.WalkSpeed = 0
			task.delay(0.08, function()
				if h.Parent and h.WalkSpeed == 0 then
					h.WalkSpeed = ws
				end
			end)
		end
	end
	if r >= 6 then
		H.legend({ pos = pos, r = 6, c = c, big = true, entrance = mine, model = mine and player.Character or nil })
		if mine and Juice then
			-- rallentatore locale: colori spenti, campo visivo stretto, passo lento
			Juice.fov(-10, 0.5)
			local ch = player.Character
			local h = ch and ch:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 then
				local ws = h.WalkSpeed
				h.WalkSpeed = ws * 0.3
				task.delay(0.5, function()
					if h.Parent then
						h.WalkSpeed = ws
					end
				end)
			end
		end
		if banner then
			banner(RARITY_NAME[r] .. " IDEA!", (type(d.who) == "string" and d.who or "") .. "  -  " .. (type(d.label) == "string" and string.sub(d.label, 1, 30) or ""))
		end
	end
end

function Fx2.init(opts)
	Juice = opts.juice
	banner = opts.banner
	folder = opts.folder or workspace
end

function Fx2.has(name)
	return H[name] ~= nil
end

function Fx2.play(name, data)
	local h = H[name]
	if not h or type(data) ~= "table" then
		return false
	end
	local ok, err = pcall(h, data)
	if not ok and Fx2.debug then
		warn("[Fx2] " .. tostring(name) .. ": " .. tostring(err))
	end
	return true
end

return Fx2
