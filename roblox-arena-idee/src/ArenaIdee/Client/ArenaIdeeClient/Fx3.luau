--[[
	FX3 (client): effetti dei comportamenti unici e delle combinazioni.
	  sfx    un suono di Shared/Suoni nel punto (d.key, d.pos, d.p = intonazione)
	  combo  popup grande "COMBO!" con il nome dello scenario, anelli, scintille, impact frame
	         per chi e' vicino, colonna di luce
	Pezzi sempre Anchored e senza collisioni; nessun pezzo complanare (ogni anello ha la sua altezza).
]]

local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

local Fx3 = {}
local Juice
local folder
local player = Players.LocalPlayer

local function colr(c, def)
	if typeof(c) == "Color3" then
		return c
	end
	return def or Color3.new(1, 1, 1)
end

local function myPos()
	local c = player.Character
	local h = c and c:FindFirstChild("HumanoidRootPart")
	return h and h.Position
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

local UP = CFrame.Angles(0, 0, math.rad(90))

local H = {}

H.sfx = function(d)
	if not Juice or type(d.key) ~= "string" then
		return
	end
	local pos = typeof(d.pos) == "Vector3" and d.pos or nil
	local me = myPos()
	if pos and me and (pos - me).Magnitude > 260 then
		return
	end
	Juice.sound(d.key, pos, tonumber(d.v) or 1, tonumber(d.p) or 1)
end

H.combo = function(d)
	local pos = typeof(d.pos) == "Vector3" and d.pos or nil
	if not pos then
		return
	end
	local me = myPos()
	local dist = me and (me - pos).Magnitude or 999
	if dist > 400 then
		return
	end
	local c = colr(d.c, Color3.fromRGB(255, 210, 60))
	local r = math.clamp(tonumber(d.r) or 10, 3, 40)
	-- anelli a terra (altezze diverse)
	for i = 1, 3 do
		local w = part({
			shape = Enum.PartType.Cylinder,
			size = Vector3.new(0.1, 2, 2),
			cf = CFrame.new(pos + Vector3.new(0, 0.2 + i * 0.07, 0)) * UP,
			color = i == 2 and Color3.new(1, 1, 1) or c,
			transp = 0.25,
			life = 1.4,
		})
		task.delay((i - 1) * 0.08, function()
			if w.Parent then
				tween(w, 0.6, { Size = Vector3.new(0.1, r * 2.2 * (1 + i * 0.15), r * 2.2 * (1 + i * 0.15)), Transparency = 1 })
			end
		end)
	end
	-- colonna di luce
	local beam = part({ shape = Enum.PartType.Cylinder, size = Vector3.new(70, 1, 1), cf = CFrame.new(pos + Vector3.new(0, 35, 0)) * UP, color = c, transp = 0.2, life = 1.3 })
	tween(beam, 0.15, { Size = Vector3.new(70, r * 0.6, r * 0.6) }, Enum.EasingStyle.Back)
	task.delay(0.35, function()
		if beam.Parent then
			tween(beam, 0.7, { Size = Vector3.new(70, 0.1, 0.1), Transparency = 1 })
		end
	end)
	-- scintille
	for i = 1, 18 do
		local dir = Vector3.new(math.random() - 0.5, math.random() * 0.9 + 0.2, math.random() - 0.5).Unit
		local s = part({ size = Vector3.new(0.5, 0.5, 0.5), cf = CFrame.new(pos + Vector3.new(0, 2, 0)), color = i % 3 == 0 and Color3.new(1, 1, 1) or c, life = 1 })
		tween(s, 0.8, { CFrame = CFrame.new(pos + Vector3.new(0, 2, 0) + dir * (r + 6)) * CFrame.Angles(math.random() * 6, math.random() * 6, 0), Size = Vector3.new(0.05, 0.05, 0.05), Transparency = 1 })
	end
	-- popup grande
	local holder = part({ size = Vector3.new(0.2, 0.2, 0.2), cf = CFrame.new(pos + Vector3.new(0, 7, 0)), transp = 1, life = 2.2 })
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(340, 130)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.MaxDistance = 400
	bb.Parent = holder
	local big = Instance.new("TextLabel")
	big.BackgroundTransparency = 1
	big.Size = UDim2.fromScale(1, 0.62)
	big.Font = Enum.Font.FredokaOne
	big.TextScaled = true
	big.Text = "COMBO!"
	big.TextColor3 = c
	big.TextStrokeTransparency = 0
	big.TextStrokeColor3 = Color3.new(0, 0, 0)
	big.Rotation = math.random(-8, 8)
	big.Parent = bb
	local sub = Instance.new("TextLabel")
	sub.BackgroundTransparency = 1
	sub.Position = UDim2.fromScale(0, 0.62)
	sub.Size = UDim2.fromScale(1, 0.38)
	sub.Font = Enum.Font.FredokaOne
	sub.TextScaled = true
	sub.Text = type(d.text) == "string" and string.sub(d.text, 1, 28) or ""
	sub.TextColor3 = Color3.new(1, 1, 1)
	sub.TextStrokeTransparency = 0
	sub.Parent = bb
	local sc = Instance.new("UIScale")
	sc.Scale = 0.1
	sc.Parent = bb
	tween(sc, 0.22, { Scale = 1.2 }, Enum.EasingStyle.Back)
	task.delay(0.22, function()
		if sc.Parent then
			tween(sc, 0.15, { Scale = 1 })
		end
	end)
	tween(holder, 2, { CFrame = CFrame.new(pos + Vector3.new(0, 11, 0)) })
	task.delay(1.4, function()
		if big.Parent then
			tween(big, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 })
			tween(sub, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 })
		end
	end)
	if Juice then
		Juice.sound("unlock", pos, 1, 0.9)
		if type(d.snd) == "string" then
			Juice.sound(d.snd, pos, 1, tonumber(d.p) or 1)
		end
		if dist < r * 3 then
			Juice.impact(nil, { color = c, shake = 1.6 })
			Juice.fov(5, 0.35)
		else
			Juice.shakeAt(pos, 1, 0.3, r * 6)
		end
	end
end

function Fx3.init(opts)
	Juice = opts.juice
	folder = opts.folder or workspace
	-- suoni in piu' (dalla stessa lista di ricerche web, models/suoni-trovati.tsv): si aggiungono
	-- alla tabella dei suoni senza cambiare quelli che ci sono
	local S = opts.suoni
	if type(S) == "table" then
		local extra = {
			fire2 = { 9114444328, 0.6, 1, 0.1 },
			scifi = { 9118787127, 0.5, 1, 0.1 },
			thud = { 9113476681, 0.7, 1, 0.1 },
			ding = { 9126073011, 0.5, 1, 0.05 },
			ding2 = { 9126072433, 0.5, 1, 0.05 },
			pop = { 9113263649, 0.5, 1.1, 0.15 },
			bass = { 12221944, 0.6, 1, 0.05 },
			whoosh = { 9116410978, 0.5, 1, 0.1 },
			shimmer = { 9116420445, 0.5, 1, 0.1 },
			lunge = { 12222208, 0.5, 1, 0.1 },
			swish = { 9119749822, 0.5, 1, 0.1 },
			body = { 9113511616, 0.6, 1, 0.1 },
			boom = { 9120705982, 0.8, 1, 0.1 },
			casings = { 9113630798, 0.5, 1, 0.1 },
			slap = { 9113511616, 0.6, 1.2, 0.1 },
		}
		for k, v in pairs(extra) do
			if S[k] == nil then
				S[k] = v
			end
		end
	end
end

function Fx3.play(name, data)
	local h = H[name]
	if not h or type(data) ~= "table" then
		return false
	end
	pcall(h, data)
	return true
end

return Fx3
