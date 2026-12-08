--[[
	JUICE: le sensazioni dei colpi sul client.
	  Juice.shake(forza, durata)         scossone di camera (si sommano, poi si spengono)
	  Juice.impact(modello, opzioni)     impact frame: 2 fotogrammi nero/bianco con la sagoma del
	                                     bersaglio + linee radiali (spento con Config.ReducedFlashing)
	  Juice.flash(colore, alfa, durata)  lampo a tutto schermo
	  Juice.fov(quanto, durata)          "pugno" di campo visivo (zoom indietro e ritorno)
	  Juice.sound(chiave, posizione)     suono della tabella Shared/Suoni (3D se c'e' la posizione)
	  Juice.vignette(quanto)             bordo rosso (vita bassa)
]]

local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")

local Juice = {}
local config = {}
local Suoni = {}
local gui
local flashFrame, linesFrame, vignetteFrame
local shakes = {}
local fovKick = { amt = 0, t0 = 0, dur = 0 }
local cc
local lastSound = {}

local function cam()
	return workspace.CurrentCamera
end

function Juice.init(cfg, suoni)
	config = cfg or {}
	Suoni = suoni or {}
	local player = Players.LocalPlayer
	gui = Instance.new("ScreenGui")
	gui.Name = "ArenaIdeeJuice"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 50
	gui.Parent = player:WaitForChild("PlayerGui")
	flashFrame = Instance.new("Frame")
	flashFrame.Size = UDim2.fromScale(1, 1)
	flashFrame.BackgroundTransparency = 1
	flashFrame.BorderSizePixel = 0
	flashFrame.Parent = gui
	linesFrame = Instance.new("Frame")
	linesFrame.Size = UDim2.fromScale(1, 1)
	linesFrame.BackgroundTransparency = 1
	linesFrame.Visible = false
	linesFrame.Parent = gui
	for i = 1, 26 do
		local l = Instance.new("Frame")
		l.Name = "Linea"
		l.AnchorPoint = Vector2.new(0, 0.5)
		l.BorderSizePixel = 0
		l.BackgroundColor3 = Color3.new(1, 1, 1)
		l.Parent = linesFrame
	end
	-- bordo rosso: 4 strisce con sfumatura (niente immagini da caricare)
	vignetteFrame = Instance.new("Frame")
	vignetteFrame.Size = UDim2.fromScale(1, 1)
	vignetteFrame.BackgroundTransparency = 1
	vignetteFrame.Parent = gui
	local sides = {
		{ UDim2.fromScale(1, 0.22), UDim2.fromScale(0, 0), 90 },
		{ UDim2.fromScale(1, 0.22), UDim2.fromScale(0, 0.78), -90 },
		{ UDim2.fromScale(0.16, 1), UDim2.fromScale(0, 0), 0 },
		{ UDim2.fromScale(0.16, 1), UDim2.fromScale(0.84, 0), 180 },
	}
	for i = 1, 4 do
		local f = Instance.new("Frame")
		f.Name = "Bordo"
		f.Size = sides[i][1]
		f.Position = sides[i][2]
		f.BorderSizePixel = 0
		f.BackgroundColor3 = Color3.fromRGB(255, 20, 30)
		f.BackgroundTransparency = 0
		local g = Instance.new("UIGradient")
		g.Rotation = sides[i][3]
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = f
		f.Parent = vignetteFrame
	end
	vignetteFrame.Visible = false
	cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "ArenaIdeeImpatto"
	cc.Enabled = false
	cc.Parent = Lighting
	RunService:BindToRenderStep("ArenaIdeeShake", Enum.RenderPriority.Camera.Value + 1, Juice.step)
end

---------------------------------------------------------------------
-- camera
---------------------------------------------------------------------
function Juice.shake(amp, dur)
	if not amp or amp <= 0 then
		return
	end
	if config.ReducedFlashing then
		amp = amp * 0.5
	end
	shakes[#shakes + 1] = { amp = math.min(amp, 3), dur = dur or 0.25, t0 = os.clock(), seed = math.random() * 100 }
end

-- scossone in base alla distanza da un punto (piu' lontano = piu' debole)
function Juice.shakeAt(pos, amp, dur, range)
	local c = cam()
	if not c or typeof(pos) ~= "Vector3" then
		return
	end
	local d = (c.Focus.Position - pos).Magnitude
	range = range or 80
	if d < range then
		Juice.shake(amp * (1 - d / range), dur)
	end
end

function Juice.fov(amt, dur)
	fovKick.amt = amt
	fovKick.t0 = os.clock()
	fovKick.dur = dur or 0.25
end

local baseFov = nil
function Juice.step(dt)
	local c = cam()
	if not c then
		return
	end
	local now = os.clock()
	local ox, oy, rz = 0, 0, 0
	local keep = {}
	for i = 1, #shakes do
		local s = shakes[i]
		local k = (now - s.t0) / s.dur
		if k < 1 then
			local a = s.amp * (1 - k) * (1 - k)
			local t = now * 38 + s.seed
			ox = ox + math.noise(t, 0, s.seed) * a
			oy = oy + math.noise(0, t, s.seed) * a
			rz = rz + math.noise(t, t, s.seed) * a * 0.02
			keep[#keep + 1] = s
		end
	end
	shakes = keep
	if ox ~= 0 or oy ~= 0 then
		c.CFrame = c.CFrame * CFrame.new(ox, oy, 0) * CFrame.Angles(0, 0, rz)
	end
	local fk = (now - fovKick.t0) / math.max(0.01, fovKick.dur)
	if fovKick.amt ~= 0 and fk < 1 then
		baseFov = baseFov or c.FieldOfView
		c.FieldOfView = baseFov + fovKick.amt * math.sin(fk * math.pi)
	elseif baseFov then
		c.FieldOfView = baseFov
		baseFov = nil
		fovKick.amt = 0
	end
end

---------------------------------------------------------------------
-- schermo
---------------------------------------------------------------------
function Juice.flash(color, alpha, dur)
	if config.ReducedFlashing then
		alpha = (alpha or 0.5) * 0.35
	end
	flashFrame.BackgroundColor3 = color or Color3.new(1, 1, 1)
	local t0 = os.clock()
	dur = dur or 0.2
	local a0 = alpha or 0.5
	flashFrame.BackgroundTransparency = 1 - a0
	local conn
	conn = RunService.RenderStepped:Connect(function()
		local k = (os.clock() - t0) / dur
		if k >= 1 then
			flashFrame.BackgroundTransparency = 1
			conn:Disconnect()
		else
			flashFrame.BackgroundTransparency = 1 - a0 * (1 - k)
		end
	end)
end

local function drawLines(color, center)
	local vp = cam() and cam().ViewportSize or Vector2.new(1280, 720)
	local cx, cy = center.X, center.Y
	local i = 0
	for _, l in ipairs(linesFrame:GetChildren()) do
		i = i + 1
		local a = (i / 26) * math.pi * 2 + math.random() * 0.2
		local inner = 0.18 * vp.Y + math.random() * 0.12 * vp.Y
		local len = vp.X
		l.BackgroundColor3 = color
		l.Size = UDim2.fromOffset(len, 2 + math.random() * 7)
		l.Position = UDim2.fromOffset(cx + math.cos(a) * inner, cy + math.sin(a) * inner)
		l.Rotation = math.deg(a)
		l.BackgroundTransparency = math.random() * 0.3
	end
end

-- impact frame: il mondo diventa nero con la sagoma bianca, poi bianco con la sagoma nera
function Juice.impact(model, opts)
	opts = opts or {}
	if config.ReducedFlashing then
		Juice.shake(opts.shake or 1.2, 0.3)
		return
	end
	local c = cam()
	local center = Vector2.new(640, 360)
	if c then
		center = c.ViewportSize / 2
		if model and model.Parent then
			local ok, p = pcall(function()
				return model:GetPivot().Position
			end)
			if ok then
				local sp, on = c:WorldToViewportPoint(p)
				if on then
					center = Vector2.new(sp.X, sp.Y)
				end
			end
		end
	end
	local hl
	if model and model.Parent then
		hl = Instance.new("Highlight")
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillTransparency = 0
		hl.OutlineTransparency = 0
		hl.Parent = model
	end
	local f = opts.frame or 0.055
	local tint = opts.color or Color3.new(1, 1, 1)
	cc.Enabled = true
	-- fotogramma 1: buio
	cc.TintColor = Color3.new(0.02, 0.02, 0.04)
	cc.Brightness = -0.2
	cc.Contrast = 1
	cc.Saturation = -1
	if hl then
		hl.FillColor = tint
		hl.OutlineColor = Color3.new(0, 0, 0)
	end
	linesFrame.Visible = true
	drawLines(tint, center)
	Juice.shake(opts.shake or 1.6, 0.35)
	task.delay(f, function()
		-- fotogramma 2: luce
		cc.TintColor = Color3.new(1, 1, 1)
		cc.Brightness = 0.8
		cc.Contrast = 2
		if hl then
			hl.FillColor = Color3.new(0, 0, 0)
			hl.OutlineColor = Color3.new(1, 1, 1)
		end
		drawLines(Color3.new(0, 0, 0), center)
		task.delay(f, function()
			cc.Enabled = false
			linesFrame.Visible = false
			if hl then
				hl:Destroy()
			end
		end)
	end)
end

function Juice.vignette(amount)
	if not vignetteFrame then
		return
	end
	amount = math.clamp(amount or 0, 0, 1)
	vignetteFrame.Visible = amount > 0.02
	for _, f in ipairs(vignetteFrame:GetChildren()) do
		if f:IsA("Frame") then
			f.BackgroundTransparency = 1 - amount
		end
	end
end

---------------------------------------------------------------------
-- suoni
---------------------------------------------------------------------
function Juice.sound(key, pos, volMul, pitchMul)
	if config.Sounds == false then
		return
	end
	local s = Suoni[key]
	if not s then
		return
	end
	-- lo stesso suono non piu' di una volta ogni 50 ms (raffiche, sciami)
	local now = os.clock()
	if lastSound[key] and now - lastSound[key] < 0.05 then
		return
	end
	lastSound[key] = now
	local snd = Instance.new("Sound")
	snd.SoundId = "rbxassetid://" .. tostring(s[1])
	snd.Volume = (s[2] or 0.5) * (volMul or 1)
	local var = s[4] or 0
	snd.PlaybackSpeed = (s[3] or 1) * (pitchMul or 1) * (1 + (math.random() * 2 - 1) * var)
	if typeof(pos) == "Vector3" then
		local att = Instance.new("Attachment")
		att.WorldPosition = pos
		att.Parent = workspace.Terrain
		snd.RollOffMinDistance = 12
		snd.RollOffMaxDistance = 220
		snd.Parent = att
		Debris:AddItem(att, 6)
	else
		snd.Parent = SoundService
		Debris:AddItem(snd, 6)
	end
	snd:Play()
end

return Juice
