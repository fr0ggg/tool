--[[
	Fx: gli effetti visivi lato client di Arena delle Idee.
	Il server manda Fx:FireAllClients(nome, dati); lo script del giocatore chiama Fx.play(nome, dati).

	  Fx.init({ player = ..., config = Config, folder = <Folder in workspace> })
	  Fx.play(nome, dati)                 -- non da' mai errore, ignora i nomi sconosciuti
	  Fx.damageNumber(pos, quanto, colore)

	Tutto e' fatto con Part (Neon), ParticleEmitter, Beam, Trail, BillboardGui e PointLight.
	Le animazioni girano in un'unica connessione a RenderStepped che si stacca da sola quando
	non c'e' piu' niente da animare. Niente attese (task.wait / wait / :Wait()).
	Fx.debug = true stampa con warn gli errori dei singoli effetti.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Fx = {}
Fx.debug = false

-- texture di particelle sempre disponibili
local TEX_SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local TEX_SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local TEX_FIRE = "rbxasset://textures/particles/fire_main.dds"

-- limiti
local MAX_DIST = 350 -- oltre questa distanza dalla camera gli effetti non si disegnano
local MAX_NUMBERS = 40 -- numeri del danno contemporanei
local MAX_STATUS = 60 -- indicatori di stato contemporanei
local BUSY_ANIMS = 450 -- oltre: si saltano gli effetti minori
local GRAVITY = 70 -- gravita' "da cartone" per i detriti

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local V0 = Vector3.new(0, 0, 0)
local UP = Vector3.new(0, 1, 0)
local CYL_UP = CFrame.Angles(0, 0, math.pi / 2) -- cilindro in piedi (asse X -> Y)
local CYL_FWD = CFrame.Angles(0, math.pi / 2, 0) -- cilindro lungo l'asse Z

local DIRT = Color3.fromRGB(110, 82, 55)
local DUST = Color3.fromRGB(165, 145, 120)
local SMOKE = Color3.fromRGB(70, 66, 62)

local state = { player = nil, config = nil, folder = nil }

-- ============================================================ utilita'

local function isVec(v)
	return typeof(v) == "Vector3"
end

local function num(v, def)
	if type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge then
		return v
	end
	return def
end

local function colr(c, def)
	if typeof(c) == "Color3" then
		return c
	end
	return def or WHITE
end

local function clamp(x, a, b)
	if x < a then
		return a
	end
	if x > b then
		return b
	end
	return x
end

local function rnd(a, b)
	return a + math.random() * (b - a)
end

local function lerp(a, b, t)
	return a + (b - a) * t
end

local function easeOut(t)
	return 1 - (1 - t) * (1 - t)
end

local function easeOutCubic(t)
	local u = 1 - t
	return 1 - u * u * u
end

local function linear(t)
	return t
end

local function alive(inst)
	return typeof(inst) == "Instance" and inst.Parent ~= nil
end

local function cfg(key)
	local c = state.config
	if type(c) == "table" then
		return c[key]
	end
	return nil
end

-- 1 = normale, piu' basso con ReducedFlashing
local function flashScale()
	if cfg("ReducedFlashing") then
		return 0.35
	end
	return 1
end

local function camPos()
	local cam = Workspace.CurrentCamera
	if cam then
		return cam.CFrame.Position
	end
	return nil
end

-- true se il punto e' troppo lontano dalla camera (o non valido)
local function far(pos, limit)
	if not isVec(pos) then
		return true
	end
	local cp = camPos()
	if not cp then
		return false
	end
	return (cp - pos).Magnitude > (limit or MAX_DIST)
end

local function ensureFolder()
	if alive(state.folder) then
		return state.folder
	end
	local f = Workspace:FindFirstChild("ArenaFxClient")
	if not f then
		f = Instance.new("Folder")
		f.Name = "ArenaFxClient"
		f.Parent = Workspace
	end
	state.folder = f
	return f
end

-- CFrame per un segmento da a a b (asse Z lungo il segmento), sicuro anche in verticale
local function segCF(a, b)
	local d = b - a
	local mid = a + d * 0.5
	if d.Magnitude < 1e-4 then
		return CFrame.new(mid)
	end
	local look = d.Unit
	local up = UP
	if math.abs(look:Dot(UP)) > 0.98 then
		up = Vector3.new(1, 0, 0)
	end
	return CFrame.lookAt(mid, mid + look, up)
end

-- un vettore casuale di lunghezza 1
local function randUnit()
	local v = Vector3.new(rnd(-1, 1), rnd(-1, 1), rnd(-1, 1))
	if v.Magnitude < 0.01 then
		return UP
	end
	return v.Unit
end

-- ============================================================ modelli

local function rootOf(m)
	if not alive(m) or m == Workspace then
		return nil
	end
	if m:IsA("BasePart") then
		return m
	end
	if m:IsA("Model") then
		local r = m.PrimaryPart
		if r then
			return r
		end
		r = m:FindFirstChild("HumanoidRootPart")
		if r and r:IsA("BasePart") then
			return r
		end
		return m:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

-- parte principale, scostamento del centro, dimensioni
local function bounds(m)
	local root = rootOf(m)
	if not root then
		return nil
	end
	local size = Vector3.new(4, 5, 4)
	local off = V0
	if m:IsA("Model") then
		local ok, cf, sz = pcall(function()
			return m:GetBoundingBox()
		end)
		if ok and typeof(cf) == "CFrame" and typeof(sz) == "Vector3" then
			size = sz
			off = cf.Position - root.Position
		end
	else
		size = root.Size
	end
	size = Vector3.new(clamp(size.X, 1, 40), clamp(size.Y, 1, 40), clamp(size.Z, 1, 40))
	if off.Magnitude > 40 then
		off = V0
	end
	return root, off, size
end

local function posOf(m)
	local r = rootOf(m)
	if r then
		return r.Position
	end
	return nil
end

-- distanza dal personaggio del giocatore locale
local function localDist(pos)
	local ch = state.player and state.player.Character
	local r = rootOf(ch)
	if not r then
		return math.huge
	end
	return (r.Position - pos).Magnitude
end

-- punto del terreno sotto pos (salta i personaggi)
local rayParams = nil
local function groundAt(pos)
	if not rayParams then
		rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
	end
	local list = { ensureFolder() }
	local ch = state.player and state.player.Character
	if ch then
		table.insert(list, ch)
	end
	rayParams.FilterDescendantsInstances = list
	local origin = pos + Vector3.new(0, 3, 0)
	local dir = Vector3.new(0, -16, 0)
	for _ = 1, 4 do
		local hit = Workspace:Raycast(origin, dir, rayParams)
		if not hit then
			return pos
		end
		local inst = hit.Instance
		local m = inst and inst:FindFirstAncestorOfClass("Model")
		if m and m:FindFirstChildOfClass("Humanoid") then
			table.insert(list, m)
			rayParams.FilterDescendantsInstances = list
		else
			return hit.Position
		end
	end
	return pos
end

-- ============================================================ animatore unico

local anims = {}
local animConn = nil

local function stepAnims(dt)
	if type(dt) ~= "number" or dt <= 0 then
		dt = 1 / 60
	end
	if dt > 0.1 then
		dt = 0.1
	end
	local i = 1
	while i <= #anims do
		local a = anims[i]
		a.t = a.t + dt
		local k = a.t / a.dur
		if k > 1 then
			k = 1
		end
		local ok, res = pcall(a.fn, k, a.t, dt)
		if not ok and Fx.debug then
			warn("[Fx] animazione: " .. tostring(res))
		end
		if (not ok) or res == false or k >= 1 then
			local n = #anims
			anims[i] = anims[n]
			anims[n] = nil
			if a.done then
				local ok2, err2 = pcall(a.done)
				if not ok2 and Fx.debug then
					warn("[Fx] fine animazione: " .. tostring(err2))
				end
			end
		else
			i = i + 1
		end
	end
	if #anims == 0 and animConn then
		animConn:Disconnect()
		animConn = nil
	end
end

-- fn(k 0..1, t secondi, dt): ritorna false per fermarsi prima; done() alla fine
local function anim(dur, fn, done)
	table.insert(anims, { t = 0, dur = math.max(dur, 0.001), fn = fn, done = done })
	if not animConn then
		animConn = RunService.RenderStepped:Connect(stepAnims)
	end
end

local function busy()
	return #anims > BUSY_ANIMS
end

-- ============================================================ mattoni

-- una Part per gli effetti: ancorata, senza collisioni, Neon
local function newPart(o)
	local p = Instance.new(o.class or "Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = o.mat or Enum.Material.Neon
	p.Color = o.color or WHITE
	p.Transparency = o.transp or 0
	if o.shape == "Ball" then
		p.Shape = Enum.PartType.Ball
	elseif o.shape == "Cylinder" then
		p.Shape = Enum.PartType.Cylinder
	end
	local s = o.size or 1
	if type(s) == "number" then
		s = Vector3.new(s, s, s)
	end
	p.Size = Vector3.new(math.max(s.X, 0.05), math.max(s.Y, 0.05), math.max(s.Z, 0.05))
	if o.cf then
		p.CFrame = o.cf
	else
		p.CFrame = CFrame.new(o.pos or V0)
	end
	p.Parent = o.parent or ensureFolder()
	Debris:AddItem(p, o.life or 10)
	return p
end

local function vec3(s)
	return Vector3.new(s, s, s)
end

-- fa crescere e sfumare una parte, poi la distrugge
local function grow(p, dur, s0, s1, t0, t1, ease)
	ease = ease or easeOut
	anim(dur, function(k)
		if not p.Parent then
			return false
		end
		p.Size = s0:Lerp(s1, ease(k))
		p.Transparency = t0 + (t1 - t0) * k
	end, function()
		p:Destroy()
	end)
end

local function addLight(parent, color, range, bright)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = clamp(range, 2, 60)
	l.Brightness = bright
	l.Shadows = false
	l.Parent = parent
	return l
end

-- lampo: sfera luminosa che si gonfia e svanisce, con luce
local function flash(pos, size, color, dur, bright)
	local fs = flashScale()
	local t0 = 0
	if fs < 1 then
		t0 = 0.55
	end
	local p = newPart({ shape = "Ball", size = size * 0.45, color = color, pos = pos, transp = t0, life = dur + 1 })
	local light = nil
	if bright and bright > 0 then
		light = addLight(p, color, size * 2.5, bright * fs)
	end
	local s0 = vec3(size * 0.45)
	local s1 = vec3(size)
	anim(dur, function(k)
		if not p.Parent then
			return false
		end
		p.Size = s0:Lerp(s1, easeOutCubic(k))
		p.Transparency = t0 + (1 - t0) * k
		if light then
			light.Brightness = bright * fs * (1 - k)
		end
	end, function()
		p:Destroy()
	end)
	return p
end

local function numSeq(v)
	if typeof(v) == "NumberSequence" then
		return v
	end
	if type(v) == "number" then
		return NumberSequence.new(v)
	end
	if type(v) == "table" then
		if type(v[1]) == "table" then
			local kps = {}
			for i = 1, #v do
				table.insert(kps, NumberSequenceKeypoint.new(v[i][1], v[i][2]))
			end
			return NumberSequence.new(kps)
		end
		return NumberSequence.new(v[1] or 1, v[2] or v[1] or 1)
	end
	return NumberSequence.new(1)
end

local function range(t, def0, def1)
	local a = def0
	local b = def1
	if type(t) == "table" then
		a = t[1] or def0
		b = t[2] or a
	elseif type(t) == "number" then
		a = t
		b = t
	end
	if b < a then
		a, b = b, a
	end
	return NumberRange.new(a, b)
end

--[[ ParticleEmitter configurato da una tabella:
	tex, color, color2, size {a,b}, transp {a,b}, life {a,b}, speed {a,b}, spread, accel, drag,
	light (LightEmission), lightInf, rotSpeed, dir (NormalId), rate, emit, zoff, locked,
	shape (Enum.ParticleEmitterShape), inOut, style
]]
local function emitter(parent, o)
	local e = Instance.new("ParticleEmitter")
	e.Texture = o.tex or TEX_SPARK
	local c1 = o.color or WHITE
	if typeof(c1) == "ColorSequence" then
		e.Color = c1
	else
		e.Color = ColorSequence.new(c1, o.color2 or c1)
	end
	e.Size = numSeq(o.size or { 1, 0 })
	e.Transparency = numSeq(o.transp or { 0, 1 })
	e.Lifetime = range(o.life, 0.5, 1)
	e.Speed = range(o.speed, 5, 10)
	local sp = o.spread or 180
	e.SpreadAngle = Vector2.new(sp, sp)
	e.Acceleration = o.accel or V0
	e.Drag = o.drag or 0
	e.LightEmission = o.light or 0.7
	e.LightInfluence = o.lightInf or 0
	e.Rotation = NumberRange.new(0, 360)
	local rs = o.rotSpeed or 0
	e.RotSpeed = NumberRange.new(-rs, rs)
	e.EmissionDirection = o.dir or Enum.NormalId.Top
	e.ZOffset = o.zoff or 0
	e.LockedToPart = o.locked or false
	if o.shape then
		e.Shape = o.shape
		e.ShapeInOut = o.inOut or Enum.ParticleEmitterShapeInOut.Outward
		e.ShapeStyle = o.style or Enum.ParticleEmitterShapeStyle.Volume
	end
	local rate = o.rate or 0
	e.Rate = rate
	e.Enabled = rate > 0
	e.Parent = parent
	if o.emit and o.emit > 0 then
		e:Emit(math.floor(o.emit))
	end
	return e
end

-- emettitore usa e getta in un punto (o su un CFrame)
local function burst(pos, o)
	local life = range(o.life, 0.5, 1).Max
	local p = newPart({ pos = pos, cf = o.cf, size = 0.2, transp = 1, life = (o.dur or 0) + life + 0.5 })
	local att = Instance.new("Attachment")
	att.Parent = p
	local e = emitter(att, o)
	if (o.rate or 0) > 0 then
		task.delay(o.dur or 0.2, function()
			if e.Parent then
				e.Enabled = false
			end
		end)
	end
	return e, p
end

-- emettitore su un'area piatta (box) al suolo: polvere che sale da tutta l'area
local function areaBurst(pos, r, o)
	local life = range(o.life, 0.5, 1).Max
	local p = newPart({ pos = pos, size = Vector3.new(r * 2, 0.2, r * 2), transp = 1, life = (o.dur or 0) + life + 0.5 })
	o.shape = Enum.ParticleEmitterShape.Box
	o.style = Enum.ParticleEmitterShapeStyle.Volume
	local e = emitter(p, o)
	if (o.rate or 0) > 0 then
		task.delay(o.dur or 0.2, function()
			if e.Parent then
				e.Enabled = false
			end
		end)
	end
	return e, p
end

local function sparks(pos, color, n, speed, size)
	return burst(pos, {
		tex = TEX_SPARK,
		color = color:Lerp(WHITE, 0.4),
		color2 = color,
		size = { size or 0.6, 0 },
		transp = { 0, 1 },
		life = { 0.2, 0.45 },
		speed = { speed * 0.5, speed },
		drag = 3,
		light = 1,
		emit = n,
	})
end

local function smoke(pos, r, color, n)
	return burst(pos, {
		tex = TEX_SMOKE,
		color = color,
		size = { r * 0.5, r * 1.1 },
		transp = { { 0, 0.35 }, { 0.6, 0.6 }, { 1, 1 } },
		life = { 1, 1.8 },
		speed = { r * 0.4, r * 1.1 },
		drag = 3,
		accel = Vector3.new(0, 2.5, 0),
		light = 0,
		lightInf = 1,
		rotSpeed = 40,
		emit = n,
	})
end

-- ---------------------------------------------------- anelli (due Beam curvi = un cerchio)

local function setRing(ring, radius, width, transp)
	radius = math.max(radius, 0.05)
	ring.a0.Position = Vector3.new(0, 0, radius)
	ring.a1.Position = Vector3.new(0, 0, -radius)
	local k = radius * 4 / 3
	ring.b1.CurveSize0 = k
	ring.b1.CurveSize1 = -k
	ring.b2.CurveSize0 = -k
	ring.b2.CurveSize1 = k
	if width then
		ring.b1.Width0 = width
		ring.b1.Width1 = width
		ring.b2.Width0 = width
		ring.b2.Width1 = width
	end
	if transp then
		local s = NumberSequence.new(clamp(transp, 0, 1))
		ring.b1.Transparency = s
		ring.b2.Transparency = s
	end
end

-- anello orizzontale (nel piano XZ del cf)
local function newRing(cf, radius, color, width, transp, life)
	local p = newPart({ cf = cf, size = 0.2, transp = 1, life = life or 10 })
	local a0 = Instance.new("Attachment")
	a0.Parent = p
	local a1 = Instance.new("Attachment")
	a1.Parent = p
	local ring = { part = p, a0 = a0, a1 = a1 }
	local function beam()
		local b = Instance.new("Beam")
		b.Attachment0 = a0
		b.Attachment1 = a1
		b.FaceCamera = true
		b.Segments = 24
		b.LightEmission = 1
		b.LightInfluence = 0
		b.Brightness = 2
		b.Color = ColorSequence.new(color)
		b.Parent = p
		return b
	end
	ring.b1 = beam()
	ring.b2 = beam()
	setRing(ring, radius, width, transp)
	return ring
end

-- anello che si allarga e sfuma
local function ringFx(cf, r0, r1, color, dur, w0, w1, t0, t1, ease)
	ease = ease or easeOutCubic
	local ring = newRing(cf, r0, color, w0, t0, dur + 1)
	anim(dur, function(k)
		if not ring.part.Parent then
			return false
		end
		local e = ease(k)
		setRing(ring, lerp(r0, r1, e), lerp(w0, w1, k), lerp(t0, t1, k))
	end, function()
		ring.part:Destroy()
	end)
	return ring
end

-- disco piatto (cilindro in piedi) che si allarga e sfuma
local function discFx(pos, d0, d1, color, dur, t0, t1, mat, thick)
	thick = thick or 0.15
	local p = newPart({
		shape = "Cylinder",
		size = Vector3.new(thick, d0, d0),
		cf = CFrame.new(pos) * CYL_UP,
		color = color,
		transp = t0,
		mat = mat,
		life = dur + 1,
	})
	grow(p, dur, Vector3.new(thick, d0, d0), Vector3.new(thick, d1, d1), t0, t1, easeOutCubic)
	return p
end

-- sfera che si allarga e sfuma
local function sphereFx(pos, d0, d1, color, dur, t0, t1, mat)
	local p = newPart({ shape = "Ball", size = d0, pos = pos, color = color, transp = t0, mat = mat, life = dur + 1 })
	grow(p, dur, vec3(d0), vec3(d1), t0, t1, easeOutCubic)
	return p
end

-- cilindro (tubo) tra due punti
local function tube(a, b, w, color, transp, life)
	local len = math.max((b - a).Magnitude, 0.05)
	return newPart({
		shape = "Cylinder",
		size = Vector3.new(len, w, w),
		cf = segCF(a, b) * CYL_FWD,
		color = color,
		transp = transp or 0,
		life = life or 3,
	})
end

local function setTube(p, a, b, w)
	local len = math.max((b - a).Magnitude, 0.05)
	p.Size = Vector3.new(len, w, w)
	p.CFrame = segCF(a, b) * CYL_FWD
end

-- detriti che volano con la gravita' e poi svaniscono
local function chunks(pos, n, color, size, speed, life, mat, floorY)
	for _ = 1, n do
		local s = size * rnd(0.6, 1.3)
		local sz = Vector3.new(s, s * rnd(0.6, 1), s * rnd(0.7, 1.2))
		local rot0 = CFrame.Angles(rnd(0, 6.28), rnd(0, 6.28), rnd(0, 6.28))
		local p = newPart({ size = sz, color = color, mat = mat or Enum.Material.Slate, cf = CFrame.new(pos) * rot0, life = life + 1 })
		local ang = rnd(0, math.pi * 2)
		local upk = rnd(0.45, 1)
		local v = Vector3.new(math.cos(ang) * (1.1 - upk), upk, math.sin(ang) * (1.1 - upk)).Unit * speed * rnd(0.6, 1.15)
		local wx, wy, wz = rnd(-9, 9), rnd(-9, 9), rnd(-9, 9)
		local landed = false
		anim(life, function(k, t)
			if not p.Parent then
				return false
			end
			local x = pos + v * t + Vector3.new(0, -0.5 * GRAVITY * t * t, 0)
			if floorY and x.Y < floorY + s * 0.4 then
				x = Vector3.new(x.X, floorY + s * 0.4, x.Z)
				landed = true
			end
			if not landed then
				p.CFrame = CFrame.new(x) * CFrame.Angles(wx * t, wy * t, wz * t) * rot0
			else
				p.Position = x
			end
			if k > 0.7 then
				p.Transparency = (k - 0.7) / 0.3
			end
		end, function()
			p:Destroy()
		end)
	end
end

-- crepe nel terreno: linee scure che partono dal centro
local function cracks(g, r, n, hold, color)
	color = color or Color3.fromRGB(35, 30, 26)
	for i = 1, n do
		local ang = (i / n) * math.pi * 2 + rnd(-0.3, 0.3)
		local len = r * rnd(0.6, 1.15)
		local w = clamp(r * 0.06, 0.25, 1.5)
		local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
		local a = g + Vector3.new(0, 0.06, 0)
		local p = newPart({
			size = Vector3.new(w, 0.1, 0.1),
			cf = CFrame.lookAt(a, a + dir),
			color = color,
			mat = Enum.Material.Slate,
			life = hold + 2,
		})
		anim(hold + 0.8, function(k, t)
			if not p.Parent then
				return false
			end
			local grow1 = clamp(t / 0.15, 0, 1)
			local l = math.max(len * grow1, 0.1)
			p.Size = Vector3.new(w * (1 - 0.5 * grow1 + 0.5), 0.1, l)
			p.CFrame = CFrame.lookAt(a + dir * (l * 0.5), a + dir * (l + 1))
			if t > hold then
				p.Transparency = clamp((t - hold) / 0.8, 0, 1)
			end
		end, function()
			p:Destroy()
		end)
	end
end

-- ---------------------------------------------------- scossa della camera (Humanoid.CameraOffset)

local shake = { amp = 0, t = 0, dur = 1, on = false }

local function cameraShake(amp, dur)
	if cfg("ReducedFlashing") then
		amp = amp * 0.25
	end
	amp = math.min(amp, 2.5)
	if amp < 0.03 then
		return
	end
	local left = 0
	if shake.on then
		left = shake.amp * (1 - shake.t / shake.dur)
	end
	if amp >= left then
		shake.amp = amp
		shake.t = 0
		shake.dur = dur
	end
	if shake.on then
		return
	end
	shake.on = true
	local hum = nil
	anim(60, function(_, _, dt)
		shake.t = shake.t + dt
		local ch = state.player and state.player.Character
		hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not hum then
			return false
		end
		local f = 1 - shake.t / shake.dur
		if f <= 0 then
			return false
		end
		local a = shake.amp * f
		hum.CameraOffset = Vector3.new(rnd(-a, a), rnd(-a, a) * 0.7, rnd(-a, a))
	end, function()
		shake.on = false
		shake.amp = 0
		if hum and hum.Parent then
			hum.CameraOffset = V0
		end
	end)
end

-- ---------------------------------------------------- correzione colore temporanea in Lighting

-- curve(k, t) -> peso 0..1 dell'effetto; props = valori pieni
local function colorFx(dur, props, curve)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "ArenaFx"
	cc.Brightness = 0
	cc.Contrast = 0
	cc.Saturation = 0
	cc.TintColor = WHITE
	cc.Parent = Lighting
	Debris:AddItem(cc, dur + 2)
	anim(dur, function(k, t)
		if not cc.Parent then
			return false
		end
		local w = curve(k, t)
		cc.Brightness = (props.Brightness or 0) * w
		cc.Contrast = (props.Contrast or 0) * w
		cc.Saturation = (props.Saturation or 0) * w
		cc.TintColor = WHITE:Lerp(props.TintColor or WHITE, w)
	end, function()
		cc:Destroy()
	end)
	return cc
end

-- ============================================================ numeri del danno

local numbers = {}

local function removeNumber(p)
	for i = 1, #numbers do
		if numbers[i] == p then
			table.remove(numbers, i)
			return
		end
	end
end

local function showNumber(pos, amount, color, prefix)
	if not isVec(pos) or far(pos, 220) then
		return
	end
	amount = math.abs(num(amount, 0))
	color = colr(color, WHITE)
	while #numbers >= MAX_NUMBERS do
		local old = table.remove(numbers, 1)
		if old then
			old:Destroy()
		end
	end
	local text
	if amount >= 10 or amount == math.floor(amount) then
		text = tostring(math.floor(amount + 0.5))
	else
		text = string.format("%.1f", amount)
	end
	if prefix then
		text = prefix .. text
	end
	local scale = 1 + clamp(amount / 120, 0, 0.9)
	local start = pos + Vector3.new(rnd(-1.2, 1.2), rnd(0, 1), rnd(-1.2, 1.2))
	local anchor = newPart({ pos = start, size = 0.2, transp = 1, life = 2 })
	local bb = Instance.new("BillboardGui")
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.MaxDistance = 220
	bb.Size = UDim2.fromOffset(10, 5)
	bb.Adornee = anchor
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.Text = text
	lbl.TextScaled = true
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextColor3 = color
	lbl.TextStrokeColor3 = BLACK
	lbl.TextStrokeTransparency = 0.15
	lbl.Parent = bb
	bb.Parent = anchor
	table.insert(numbers, anchor)
	local w = 92 * scale
	local h = 40 * scale
	local drift = Vector3.new(rnd(-1.5, 1.5), 0, rnd(-1.5, 1.5))
	anim(1, function(k, t)
		if not anchor.Parent then
			return false
		end
		-- "pop": cresce oltre misura, si assesta, poi rimpicciolisce svanendo
		local s
		if t < 0.08 then
			s = 0.3 + 1.2 * (t / 0.08)
		elseif t < 0.2 then
			s = 1.5 - 0.5 * ((t - 0.08) / 0.12)
		else
			s = 1 - 0.3 * clamp((k - 0.65) / 0.35, 0, 1)
		end
		bb.Size = UDim2.fromOffset(w * s, h * s)
		local e = easeOut(k)
		anchor.CFrame = CFrame.new(start + drift * e + Vector3.new(0, 4 * e, 0))
		local fade = clamp((k - 0.65) / 0.35, 0, 1)
		lbl.TextTransparency = fade
		lbl.TextStrokeTransparency = 0.15 + 0.85 * fade
	end, function()
		removeNumber(anchor)
		anchor:Destroy()
	end)
end

-- ============================================================ effetti che seguono un modello (stati, buff, aure)

local attached = {} -- [modello] = { [chiave] = rec }
local attachedCount = 0

local function dropRec(rec)
	if rec.dead then
		return
	end
	rec.dead = true
	local m = attached[rec.model]
	if m and m[rec.key] == rec then
		m[rec.key] = nil
		attachedCount = attachedCount - 1
		if next(m) == nil then
			attached[rec.model] = nil
		end
	end
	if rec.anchor then
		rec.anchor:Destroy()
	end
end

local function clearAttached(model, key)
	local m = attached[model]
	if m and m[key] then
		dropRec(m[key])
	end
end

--[[ Attacca un effetto a un modello per "time" secondi (uno solo per modello+chiave).
	build(rec) crea gli oggetti sotto rec.anchor (una Part invisibile grande come il corpo, che
	segue il modello e ruota con lui). Campi utili di rec: anchor, size, followers (lista di
	{ part, off, spin, rot } riposizionati ogni frame), update(rec, centro, t, dt, k).
]]
local function attachFx(model, key, time, build)
	if typeof(model) ~= "Instance" then
		return nil
	end
	clearAttached(model, key)
	time = num(time, 1)
	if time <= 0 then
		return nil
	end
	time = math.min(time, 120)
	if attachedCount >= MAX_STATUS then
		return nil
	end
	local root, off, size = bounds(model)
	if not root or far(root.Position) then
		return nil
	end
	local c = root.Position + off
	local anchor = newPart({
		size = Vector3.new(math.max(size.X * 0.7, 1), math.max(size.Y * 0.8, 1), math.max(size.Z * 0.7, 1)),
		cf = CFrame.new(c) * root.CFrame.Rotation,
		transp = 1,
		life = time + 2,
	})
	local rec = { model = model, key = key, root = root, off = off, size = size, anchor = anchor, followers = {}, dead = false }
	if not attached[model] then
		attached[model] = {}
	end
	attached[model][key] = rec
	attachedCount = attachedCount + 1
	build(rec)
	anim(time, function(k, t, dt)
		if rec.dead then
			return false
		end
		if not alive(model) or not alive(rec.root) then
			return false
		end
		local center = rec.root.Position + rec.off
		anchor.CFrame = CFrame.new(center) * rec.root.CFrame.Rotation
		local f = rec.followers
		for i = 1, #f do
			local fo = f[i]
			if fo.part.Parent then
				fo.part.CFrame = CFrame.new(center + fo.off) * CFrame.Angles(0, t * (fo.spin or 0), 0) * (fo.rot or CFrame.new())
			end
		end
		if rec.update then
			rec.update(rec, center, t, dt, k)
		end
	end, function()
		dropRec(rec)
	end)
	return rec
end

local function follower(rec, part, off, spin, rot)
	part.Parent = rec.anchor
	table.insert(rec.followers, { part = part, off = off or V0, spin = spin, rot = rot })
	return part
end

-- billboard sopra la testa (dimensioni in studs)
local function overhead(rec, w, h, extra)
	local bb = Instance.new("BillboardGui")
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.MaxDistance = 160
	bb.Size = UDim2.fromScale(w, h)
	bb.StudsOffsetWorldSpace = Vector3.new(0, rec.size.Y * 0.5 + (extra or 1.2), 0)
	bb.Adornee = rec.anchor
	bb.Parent = rec.anchor
	return bb
end

local function label(parent, text, color)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, 0.5)
	l.Text = text
	l.TextScaled = true
	l.Font = Enum.Font.GothamBlack
	l.TextColor3 = color
	l.TextStrokeColor3 = BLACK
	l.TextStrokeTransparency = 0.3
	l.Parent = parent
	return l
end

-- cuore fatto con tre Frame (un quadrato ruotato + due cerchi)
local function heartGui(parent, color)
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	holder.Parent = parent
	local a = 0.42
	local function piece(x, y, round, rot)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(x, y)
		f.Size = UDim2.fromScale(a, a)
		f.BackgroundColor3 = color
		f.BorderSizePixel = 0
		f.Rotation = rot or 0
		if round then
			local cr = Instance.new("UICorner")
			cr.CornerRadius = UDim.new(0.5, 0)
			cr.Parent = f
		end
		f.Parent = holder
	end
	piece(0.5, 0.6, false, 45)
	piece(0.351, 0.451, true, 0)
	piece(0.649, 0.451, true, 0)
	return holder
end

-- emettitore su tutto il corpo (volume dell'anchor)
local function bodyEmitter(rec, o)
	o.shape = Enum.ParticleEmitterShape.Box
	o.style = Enum.ParticleEmitterShapeStyle.Volume
	return emitter(rec.anchor, o)
end

-- guscio attorno al corpo (ghiaccio, tempo fermo...)
local function shell(rec, color, mat, transp, grow1)
	local s = rec.size * (grow1 or 1.08)
	local p = newPart({ size = s, cf = rec.anchor.CFrame, color = color, mat = mat, transp = transp, life = 130 })
	p.Parent = rec.anchor
	local prev = rec.update
	rec.update = function(r, c, t, dt, k)
		if p.Parent then
			p.CFrame = r.anchor.CFrame
		end
		if prev then
			prev(r, c, t, dt, k)
		end
	end
	return p
end

local function feetOff(rec)
	return Vector3.new(0, -rec.size.Y * 0.5 + 0.15, 0)
end

-- ---------------------------------------------------- indicatori di stato

local STATUS = {}

STATUS.burn = function(rec)
	local s = rec.size
	bodyEmitter(rec, {
		tex = TEX_FIRE,
		color = Color3.fromRGB(255, 200, 80),
		color2 = Color3.fromRGB(255, 60, 20),
		size = { clamp(s.X * 0.35, 0.8, 4), 0.1 },
		transp = { { 0, 0.2 }, { 0.7, 0.5 }, { 1, 1 } },
		life = { 0.35, 0.7 },
		speed = { 1, 3 },
		accel = Vector3.new(0, 9, 0),
		light = 1,
		rate = clamp(s.X * s.Y * 1.2, 15, 40),
		spread = 20,
		rotSpeed = 60,
	})
	local light = addLight(rec.anchor, Color3.fromRGB(255, 130, 40), 10, 1.5)
	rec.update = function(r, c, t)
		light.Brightness = 1.2 + math.sin(t * 23) * 0.4 + math.sin(t * 37) * 0.3
	end
end

STATUS.freeze = function(rec)
	shell(rec, Color3.fromRGB(150, 210, 255), Enum.Material.Ice, 0.4, 1.12)
	bodyEmitter(rec, {
		tex = TEX_SPARK,
		color = Color3.fromRGB(220, 245, 255),
		size = { 0.4, 0 },
		life = { 0.6, 1.2 },
		speed = { 0.2, 1 },
		accel = Vector3.new(0, -2, 0),
		light = 1,
		rate = 6,
	})
	addLight(rec.anchor, Color3.fromRGB(150, 210, 255), 8, 0.8)
end

STATUS.poison = function(rec)
	bodyEmitter(rec, {
		tex = TEX_SPARK,
		color = Color3.fromRGB(120, 255, 90),
		color2 = Color3.fromRGB(40, 180, 40),
		size = { { 0, 0.2 }, { 0.5, 0.6 }, { 1, 0 } },
		transp = { 0.1, 0.8 },
		life = { 0.8, 1.4 },
		speed = { 0.5, 1.5 },
		accel = Vector3.new(0, 3, 0),
		light = 0.6,
		rate = 9,
	})
end

STATUS.slow = function(rec)
	local r = math.max(rec.size.X, rec.size.Z) * 0.7
	local ring = newRing(CFrame.new(rec.anchor.Position), r, Color3.fromRGB(110, 120, 255), 0.35, 0.25, 130)
	follower(rec, ring.part, feetOff(rec), 2)
	bodyEmitter(rec, {
		tex = TEX_SPARK,
		color = Color3.fromRGB(130, 140, 255),
		size = { 0.35, 0 },
		life = { 0.5, 0.9 },
		speed = { 0, 0.5 },
		accel = Vector3.new(0, -6, 0),
		light = 0.8,
		rate = 6,
	})
end

local function gooAtFeet(rec, color)
	local d = math.max(rec.size.X, rec.size.Z) * 1.3
	local goo = newPart({
		shape = "Cylinder",
		size = Vector3.new(0.25, d, d),
		color = color,
		mat = Enum.Material.SmoothPlastic,
		transp = 0.15,
		life = 130,
	})
	follower(rec, goo, feetOff(rec), 0, CYL_UP)
	bodyEmitter(rec, {
		tex = TEX_SPARK,
		color = color,
		size = { 0.4, 0.1 },
		life = { 0.4, 0.8 },
		speed = { 0, 0.3 },
		accel = Vector3.new(0, -10, 0),
		light = 0.2,
		lightInf = 1,
		rate = 5,
	})
end

STATUS.sticky = function(rec)
	gooAtFeet(rec, Color3.fromRGB(205, 175, 60))
end
STATUS.glue = function(rec)
	gooAtFeet(rec, Color3.fromRGB(235, 235, 225))
end
STATUS.root = function(rec)
	gooAtFeet(rec, Color3.fromRGB(95, 120, 50))
end

STATUS.stun = function(rec)
	local r = math.max(rec.size.X, rec.size.Z) * 0.35 + 0.4
	local h = rec.size.Y * 0.5 + 0.6
	local stars = {}
	for i = 1, 3 do
		local p = newPart({ shape = "Ball", size = 0.55, color = Color3.fromRGB(255, 235, 80), life = 130 })
		p.Parent = rec.anchor
		stars[i] = p
	end
	rec.update = function(_, c, t)
		for i = 1, 3 do
			local a = t * 5 + i * (math.pi * 2 / 3)
			stars[i].CFrame = CFrame.new(c + Vector3.new(math.cos(a) * r, h + math.sin(t * 7 + i) * 0.15, math.sin(a) * r))
		end
	end
end

STATUS.confuse = function(rec)
	local bb = overhead(rec, 1.6, 1.6, 1.4)
	local l = label(bb, "?", Color3.fromRGB(200, 120, 255))
	rec.update = function(_, _, t)
		l.Rotation = math.sin(t * 5) * 25
	end
end

STATUS.charm = function(rec)
	local bb = overhead(rec, 1.3, 1.3, 1.4)
	heartGui(bb, Color3.fromRGB(255, 90, 160))
	bodyEmitter(rec, {
		tex = TEX_SPARK,
		color = Color3.fromRGB(255, 140, 200),
		size = { 0.4, 0 },
		life = { 0.6, 1 },
		speed = { 0.5, 1.5 },
		accel = Vector3.new(0, 3, 0),
		light = 1,
		rate = 5,
	})
	rec.update = function(_, _, t)
		local s = 1.3 * (1 + 0.18 * math.abs(math.sin(t * 5)))
		bb.Size = UDim2.fromScale(s, s)
	end
end

STATUS.blind = function(rec)
	local d = math.max(rec.size.X, rec.size.Z) * 0.6 + 0.6
	local p = newPart({ shape = "Ball", size = d, color = Color3.fromRGB(15, 15, 20), mat = Enum.Material.SmoothPlastic, transp = 0.2, life = 130 })
	follower(rec, p, Vector3.new(0, rec.size.Y * 0.5 - d * 0.35, 0))
end

STATUS.shrink = function(rec)
	local bb = overhead(rec, 1.4, 1.4, 1.2)
	local l = label(bb, "v", Color3.fromRGB(255, 130, 220))
	rec.update = function(_, _, t)
		l.Position = UDim2.fromScale(0.5, 0.5 + (t * 1.2 % 1) * 0.4)
		l.TextTransparency = (t * 1.2) % 1
	end
end

STATUS.sleep = function(rec)
	local bb = overhead(rec, 2.4, 2.4, 1.2)
	local zs = {}
	for i = 1, 3 do
		local l = label(bb, "Z", Color3.fromRGB(190, 220, 255))
		l.Size = UDim2.fromScale(0.4, 0.4)
		zs[i] = l
	end
	rec.update = function(_, _, t)
		for i = 1, 3 do
			local ph = (t * 0.55 + (i - 1) / 3) % 1
			local l = zs[i]
			l.Position = UDim2.fromScale(0.3 + ph * 0.45, 0.85 - ph * 0.7)
			local s = 0.25 + ph * 0.35
			l.Size = UDim2.fromScale(s, s)
			local tr = 0
			if ph < 0.15 then
				tr = 1 - ph / 0.15
			elseif ph > 0.7 then
				tr = (ph - 0.7) / 0.3
			end
			l.TextTransparency = tr
			l.TextStrokeTransparency = 0.3 + 0.7 * tr
		end
	end
end

STATUS.timestop = function(rec)
	shell(rec, Color3.fromRGB(200, 200, 215), Enum.Material.Glass, 0.55, 1.06)
	local bb = overhead(rec, 1.4, 1.4, 1.2)
	label(bb, "||", WHITE)
end

STATUS.grab = function(rec)
	local r = math.max(rec.size.X, rec.size.Z) * 0.75
	local ring = newRing(CFrame.new(rec.anchor.Position), r, Color3.fromRGB(255, 240, 150), 0.3, 0.2, 130)
	follower(rec, ring.part, V0, 4, CFrame.Angles(0.3, 0, 0))
end

STATUS.lift = function(rec)
	local r = math.max(rec.size.X, rec.size.Z) * 0.8
	local ring = newRing(CFrame.new(rec.anchor.Position), r, Color3.fromRGB(170, 230, 255), 0.3, 0.3, 130)
	follower(rec, ring.part, feetOff(rec) - Vector3.new(0, 0.5, 0), 3)
	bodyEmitter(rec, {
		tex = TEX_SPARK,
		color = Color3.fromRGB(190, 240, 255),
		size = { 0.4, 0 },
		life = { 0.5, 0.9 },
		speed = { 2, 4 },
		light = 1,
		rate = 8,
	})
end

STATUS.default = function(rec)
	local bb = overhead(rec, 1.2, 1.2, 1.2)
	label(bb, "!", Color3.fromRGB(255, 170, 60))
end

-- ---------------------------------------------------- colori dei buff

local BUFF_COLORS = {
	speed = Color3.fromRGB(255, 230, 60),
	jump = Color3.fromRGB(120, 255, 140),
	power = Color3.fromRGB(255, 70, 50),
	armor = Color3.fromRGB(160, 185, 215),
	regen = Color3.fromRGB(90, 255, 120),
	heal = Color3.fromRGB(90, 255, 120),
	invis = Color3.fromRGB(210, 210, 255),
	fly = Color3.fromRGB(150, 220, 255),
	giant = Color3.fromRGB(255, 150, 40),
	tiny = Color3.fromRGB(255, 130, 220),
	gravity = Color3.fromRGB(170, 110, 255),
	cleanse = WHITE,
	reflect = Color3.fromRGB(120, 240, 255),
	lifesteal = Color3.fromRGB(210, 20, 60),
}

-- ============================================================ gestori degli eventi

local H = {}

-- ESPLOSIONE: lampo + palla di fuoco + onda d'urto + scintille + fumo + detriti
H.boom = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 6), 1, 120)
	local c = colr(d.c, Color3.fromRGB(255, 150, 50))
	local hot = c:Lerp(WHITE, 0.6)
	flash(pos, r * 2.2, hot, 0.3, 8)
	sphereFx(pos, r * 0.6, r * 2, c, 0.55, 0.05, 1)
	ringFx(CFrame.new(pos), r * 0.3, r * 2.3, hot, 0.45, clamp(r * 0.3, 0.4, 6), 0.1, 0, 1)
	ringFx(CFrame.new(pos) * CFrame.Angles(rnd(-0.7, 0.7), 0, rnd(-0.7, 0.7)), r * 0.2, r * 1.6, c, 0.4, clamp(r * 0.2, 0.3, 4), 0.1, 0.2, 1)
	burst(pos, {
		tex = TEX_FIRE,
		color = c:Lerp(WHITE, 0.4),
		color2 = c,
		size = { clamp(r * 0.6, 1, 14), 0.2 },
		transp = { 0.05, 1 },
		life = { 0.3, 0.6 },
		speed = { r * 1.5, r * 3.5 },
		drag = 5,
		light = 1,
		rotSpeed = 90,
		emit = clamp(r * 2.5, 10, 36),
	})
	if not busy() then
		smoke(pos, clamp(r, 1, 30), SMOKE, clamp(r * 1.2, 5, 18))
		sparks(pos, c, clamp(r * 2, 8, 30), r * 6 + 10, clamp(r * 0.12, 0.4, 1.4))
		chunks(pos, clamp(math.floor(r * 0.7), 3, 10), Color3.fromRGB(60, 55, 50), clamp(r * 0.12, 0.4, 2), r * 3 + 14, 1.1)
	end
	if r >= 6 and localDist(pos) < r * 3 then
		cameraShake(clamp(r * 0.035, 0.12, 1), 0.4)
	end
end

-- colpo esplosivo piu' piccolo e senza fumo
H.blast = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 6), 1, 80)
	local c = colr(d.c, WHITE)
	flash(pos, r * 1.6, c:Lerp(WHITE, 0.5), 0.22, 5)
	sphereFx(pos, r * 0.4, r * 1.8, c, 0.35, 0.2, 1)
	ringFx(CFrame.new(pos), r * 0.2, r * 1.2, c, 0.35, clamp(r * 0.25, 0.3, 4), 0.05, 0, 1)
	sparks(pos, c, clamp(r * 2, 8, 24), r * 5 + 8, clamp(r * 0.12, 0.4, 1.2))
end

H.nova = function(d)
	local pos = d.pos
	if far(pos, 600) then
		return
	end
	local r = clamp(num(d.r, 6), 1, 150)
	local c = colr(d.c, WHITE)
	local big = d.big == true
	local dur = 0.6
	if big then
		dur = 1.1
	end
	sphereFx(pos, 1, r * 2, c, dur, 0.25, 1)
	if big then
		sphereFx(pos, 1, r * 1.4, c:Lerp(WHITE, 0.7), dur * 0.7, 0.1, 1)
		flash(pos, math.min(r, 40), WHITE, 0.4, 10)
	else
		flash(pos, math.min(r, 20), c:Lerp(WHITE, 0.5), 0.25, 5)
	end
	ringFx(CFrame.new(pos), 0.5, r, c:Lerp(WHITE, 0.3), dur, clamp(r * 0.12, 0.3, 5), 0.1, 0, 1)
	ringFx(CFrame.new(pos) * CFrame.Angles(math.pi / 2, 0, rnd(0, 3)), 0.5, r * 0.8, c, dur * 0.9, clamp(r * 0.08, 0.3, 4), 0.1, 0.2, 1)
	if not busy() then
		sparks(pos, c, clamp(r * 1.5, 10, 40), r * 3 + 10, clamp(r * 0.05, 0.5, 2))
	end
	if big and localDist(pos) < r * 2 then
		cameraShake(0.5, 0.5)
	end
end

H.pulse = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 6), 1, 100)
	local c = colr(d.c, WHITE)
	local cf = CFrame.new(pos + Vector3.new(0, 0.3, 0))
	ringFx(cf, 0.5, r, c, 0.6, clamp(r * 0.1, 0.3, 3), 0.15, 0.05, 1)
	discFx(pos + Vector3.new(0, 0.15, 0), 1, r * 2, c, 0.6, 0.7, 1)
end

H.pop = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 6), 0.5, 60)
	local c = colr(d.c, WHITE)
	sphereFx(pos, r * 1.6, r * 2.3, c, 0.18, 0.4, 1)
	ringFx(CFrame.new(pos), r * 0.8, r * 1.5, c:Lerp(WHITE, 0.5), 0.25, 0.4, 0.05, 0, 1)
	sparks(pos, c, clamp(r * 3, 8, 24), r * 3 + 6, 0.5)
end

H.poof = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 4), 0.5, 40)
	local c = colr(d.c, Color3.fromRGB(200, 200, 200))
	smoke(pos, r, c:Lerp(Color3.fromRGB(150, 150, 150), 0.55), clamp(r * 3, 8, 20))
	sphereFx(pos, r * 0.8, r * 2, c, 0.25, 0.5, 1, Enum.Material.SmoothPlastic)
	if not busy() then
		sparks(pos, c, 10, r * 2 + 4, 0.5)
	end
end

-- terremoto: anello di polvere, crepe, scossa se il giocatore e' vicino
H.quake = function(d)
	local pos = d.pos
	if not isVec(pos) then
		return
	end
	local r = clamp(num(d.r, 6), 1, 120)
	local big = d.big == true
	if localDist(pos) < r * 2 then
		local amp = clamp(r * 0.035, 0.15, 1.2)
		if big then
			amp = amp * 1.5
		end
		cameraShake(amp, 0.55)
	end
	if far(pos) then
		return
	end
	local g = groundAt(pos)
	ringFx(CFrame.new(g + Vector3.new(0, 0.4, 0)), r * 0.2, r, DUST, 0.6, clamp(r * 0.15, 0.4, 5), 0.2, 0.1, 1)
	discFx(g + Vector3.new(0, 0.08, 0), r * 0.3, r * 1.6, Color3.fromRGB(80, 65, 50), 0.9, 0.5, 1, Enum.Material.Slate)
	areaBurst(g, r * 0.7, {
		tex = TEX_SMOKE,
		color = DUST,
		size = { clamp(r * 0.3, 1, 8), clamp(r * 0.6, 2, 14) },
		transp = { { 0, 0.4 }, { 0.5, 0.6 }, { 1, 1 } },
		life = { 0.7, 1.3 },
		speed = { 2, 6 },
		drag = 2,
		light = 0,
		lightInf = 1,
		rotSpeed = 30,
		emit = clamp(r * 1.2, 6, 24),
	})
	if not busy() then
		cracks(g, r * 0.8, clamp(math.floor(r * 0.4), 4, 9), 1.2)
		chunks(g + Vector3.new(0, 0.5, 0), clamp(math.floor(r * 0.4), 3, 10), DIRT, clamp(r * 0.08, 0.4, 1.6), r * 1.5 + 12, 0.9, Enum.Material.Ground, g.Y)
	end
end

H.crater = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 6), 1, 80)
	local g = groundAt(pos)
	local dd = r * 1.6
	local p = newPart({
		shape = "Cylinder",
		size = Vector3.new(0.12, dd * 0.3, dd * 0.3),
		cf = CFrame.new(g + Vector3.new(0, 0.06, 0)) * CYL_UP,
		color = Color3.fromRGB(40, 34, 30),
		mat = Enum.Material.Slate,
		life = 9,
	})
	anim(6.5, function(k, t)
		if not p.Parent then
			return false
		end
		local s = dd * (0.3 + 0.7 * easeOutCubic(clamp(t / 0.2, 0, 1)))
		p.Size = Vector3.new(0.12, s, s)
		if t > 5.5 then
			p.Transparency = (t - 5.5)
		end
	end, function()
		p:Destroy()
	end)
	cracks(g, r * 1.1, clamp(math.floor(r * 0.5), 5, 10), 5.5)
	smoke(g + Vector3.new(0, 1, 0), clamp(r * 0.6, 1, 12), DUST, 8)
end

H.pit = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 6), 1, 60)
	local g = groundAt(pos)
	local p = newPart({
		shape = "Cylinder",
		size = Vector3.new(0.14, 0.5, 0.5),
		cf = CFrame.new(g + Vector3.new(0, 0.07, 0)) * CYL_UP,
		color = Color3.fromRGB(8, 6, 6),
		mat = Enum.Material.SmoothPlastic,
		life = 6,
	})
	anim(3.4, function(k, t)
		if not p.Parent then
			return false
		end
		local s = math.max(r * 2 * easeOutCubic(clamp(t / 0.25, 0, 1)), 0.5)
		p.Size = Vector3.new(0.14, s, s)
		if t > 2.8 then
			p.Transparency = (t - 2.8) / 0.6
		end
	end, function()
		p:Destroy()
	end)
	ringFx(CFrame.new(g + Vector3.new(0, 0.3, 0)), r * 0.5, r * 1.1, DIRT, 0.5, 0.6, 0.1, 0, 1)
	smoke(g + Vector3.new(0, 0.5, 0), clamp(r * 0.5, 1, 10), DUST, 10)
	chunks(g + Vector3.new(0, 0.3, 0), clamp(math.floor(r * 0.5), 3, 8), DIRT, 0.6, 14, 0.8, Enum.Material.Ground, g.Y - 3)
end

H.thud = function(d)
	local pos = d.pos
	if far(pos) or busy() then
		return
	end
	local r = clamp(num(d.r, 2), 0.5, 40)
	local g = groundAt(pos)
	ringFx(CFrame.new(g + Vector3.new(0, 0.3, 0)), r * 0.5, r * 2.2, DUST, 0.45, clamp(r * 0.25, 0.3, 3), 0.1, 0.2, 1)
	areaBurst(g, r * 0.8, {
		tex = TEX_SMOKE,
		color = DUST,
		size = { clamp(r * 0.6, 0.8, 6), clamp(r * 1.2, 1.5, 10) },
		transp = { 0.4, 1 },
		life = { 0.5, 1 },
		speed = { 2, 5 },
		drag = 3,
		light = 0,
		lightInf = 1,
		emit = clamp(r * 3, 4, 14),
	})
	if r >= 2 then
		chunks(g + Vector3.new(0, 0.3, 0), clamp(math.floor(r), 2, 6), DIRT, clamp(r * 0.15, 0.3, 1), 12 + r * 2, 0.7, Enum.Material.Ground, g.Y)
	end
	if r >= 4 and localDist(g) < r * 2.5 then
		cameraShake(clamp(r * 0.03, 0.1, 0.5), 0.3)
	end
end

-- zolle e polvere che esplodono dal terreno (oggetto sradicato)
H.uproot = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 6), 1, 40)
	local g = groundAt(pos)
	chunks(g + Vector3.new(0, 0.5, 0), clamp(math.floor(r * 1.5), 6, 16), DIRT, clamp(r * 0.15, 0.5, 2.5), r * 3 + 16, 1.3, Enum.Material.Ground, g.Y)
	chunks(g + Vector3.new(0, 0.5, 0), clamp(math.floor(r * 0.6), 3, 8), Color3.fromRGB(80, 150, 60), clamp(r * 0.1, 0.3, 1.2), r * 3 + 12, 1.1, Enum.Material.Grass, g.Y)
	smoke(g + Vector3.new(0, 1, 0), clamp(r, 2, 16), DUST, clamp(r * 2, 8, 22))
	ringFx(CFrame.new(g + Vector3.new(0, 0.4, 0)), r * 0.4, r * 2, DUST, 0.5, clamp(r * 0.2, 0.4, 3), 0.1, 0.2, 1)
	-- buca che resta per un po'
	local dd = r * 1.4
	local hole = newPart({
		shape = "Cylinder",
		size = Vector3.new(0.12, dd, dd),
		cf = CFrame.new(g + Vector3.new(0, 0.06, 0)) * CYL_UP,
		color = Color3.fromRGB(60, 42, 28),
		mat = Enum.Material.Ground,
		life = 7,
	})
	anim(4, function(k, t)
		if not hole.Parent then
			return false
		end
		if t > 3 then
			hole.Transparency = t - 3
		end
	end, function()
		hole:Destroy()
	end)
	cracks(g, r * 1.3, 6, 3)
end

H.build = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 6), 1, 50)
	local c = colr(d.c, Color3.fromRGB(200, 170, 120))
	local g = groundAt(pos)
	areaBurst(g, r * 0.8, {
		tex = TEX_SMOKE,
		color = DUST:Lerp(c, 0.25),
		size = { clamp(r * 0.4, 1.5, 8), clamp(r * 0.8, 3, 14) },
		transp = { { 0, 0.3 }, { 0.5, 0.55 }, { 1, 1 } },
		life = { 0.8, 1.6 },
		speed = { 3, 8 },
		drag = 2.5,
		accel = Vector3.new(0, 2, 0),
		light = 0,
		lightInf = 1,
		rotSpeed = 30,
		emit = clamp(r * 1.5, 8, 26),
	})
	ringFx(CFrame.new(g + Vector3.new(0, 0.4, 0)), r * 0.6, r * 1.4, c, 0.5, 0.5, 0.1, 0.2, 1)
	chunks(g + Vector3.new(0, 1, 0), clamp(math.floor(r * 0.4), 3, 8), c, clamp(r * 0.08, 0.3, 1), 16, 0.9, Enum.Material.Wood, g.Y)
end

H.spawn = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 4), 1, 40)
	local c = colr(d.c, Color3.fromRGB(170, 120, 255))
	local g = groundAt(pos) + Vector3.new(0, 0.3, 0)
	local outer = newRing(CFrame.new(g), r * 0.3, c, 0.5, 0, 3)
	local inner = newRing(CFrame.new(g), r * 0.2, c:Lerp(WHITE, 0.5), 0.3, 0, 3)
	anim(1.3, function(k, t)
		if not outer.part.Parent then
			return false
		end
		local e = easeOutCubic(clamp(t / 0.3, 0, 1))
		local tr = clamp((k - 0.6) / 0.4, 0, 1)
		setRing(outer, r * (0.3 + 0.7 * e), 0.5, tr)
		setRing(inner, r * (0.2 + 0.5 * e), 0.3, tr)
		outer.part.CFrame = CFrame.new(g) * CFrame.Angles(0, t * 3, 0)
		inner.part.CFrame = CFrame.new(g) * CFrame.Angles(0, -t * 5, 0)
	end, function()
		outer.part:Destroy()
		inner.part:Destroy()
	end)
	discFx(g - Vector3.new(0, 0.15, 0), r * 0.5, r * 2, c, 1, 0.6, 1)
	-- colonna di luce
	local h = r * 3 + 4
	local col = newPart({ shape = "Cylinder", size = Vector3.new(h, r * 1.2, r * 1.2), cf = CFrame.new(g + Vector3.new(0, h * 0.5, 0)) * CYL_UP, color = c, transp = 0.5, life = 2 })
	grow(col, 0.7, Vector3.new(h, r * 1.2, r * 1.2), Vector3.new(h * 1.2, 0.1, 0.1), 0.5, 1, easeOut)
	areaBurst(g, r * 0.8, {
		tex = TEX_SPARK,
		color = c:Lerp(WHITE, 0.4),
		color2 = c,
		size = { 0.6, 0 },
		life = { 0.6, 1.1 },
		speed = { 4, 9 },
		light = 1,
		spread = 10,
		emit = clamp(r * 4, 10, 30),
	})
end

-- punte che spuntano dal terreno (due CornerWedgePart = una piramide)
H.spikes = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 6), 1, 40)
	local c = colr(d.c, Color3.fromRGB(180, 180, 190))
	local g = groundAt(pos)
	local n = clamp(math.floor(r * 1.2), 5, 14)
	for i = 1, n do
		local ang = rnd(0, math.pi * 2)
		local dist = r * math.sqrt(rnd(0.05, 1))
		local base = g + Vector3.new(math.cos(ang) * dist, 0, math.sin(ang) * dist)
		local h = clamp(r * rnd(0.4, 0.8), 1.5, 9)
		local w = h * 0.45
		local yaw = rnd(0, 6.28)
		local tilt = CFrame.Angles(rnd(-0.25, 0.25), 0, rnd(-0.25, 0.25))
		local hs = w * 0.5
		local w1 = newPart({ class = "CornerWedgePart", size = Vector3.new(hs, h, hs), color = c, mat = Enum.Material.Slate, life = 3 })
		local w2 = newPart({ class = "CornerWedgePart", size = Vector3.new(hs, h, hs), color = c, mat = Enum.Material.Slate, life = 3 })
		local off1 = CFrame.new(-hs * 0.5, h * 0.5, hs * 0.5)
		local off2 = CFrame.new(hs * 0.5, h * 0.5, -hs * 0.5) * CFrame.Angles(0, math.pi, 0)
		local delay = rnd(0, 0.12)
		anim(1.3 + delay, function(k, t)
			if not w1.Parent or not w2.Parent then
				return false
			end
			local tt = t - delay
			local y
			if tt < 0 then
				y = -h - 0.5
			elseif tt < 0.12 then
				y = -h + h * easeOutCubic(tt / 0.12)
			elseif tt < 0.9 then
				y = 0
			else
				y = -h * clamp((tt - 0.9) / 0.35, 0, 1)
			end
			local cf = CFrame.new(base + Vector3.new(0, y, 0)) * CFrame.Angles(0, yaw, 0) * tilt
			w1.CFrame = cf * off1
			w2.CFrame = cf * off2
		end, function()
			w1:Destroy()
			w2:Destroy()
		end)
	end
	ringFx(CFrame.new(g + Vector3.new(0, 0.3, 0)), r * 0.5, r * 1.3, c, 0.4, 0.5, 0.1, 0.2, 1)
	smoke(g + Vector3.new(0, 0.5, 0), clamp(r * 0.5, 1, 8), DUST, 8)
end

-- cerchio rosso di avvertimento che si riempie nel tempo
H.warn = function(d)
	local pos = d.pos
	if far(pos, 500) then
		return
	end
	local r = clamp(num(d.r, 6), 1, 150)
	local time = clamp(num(d.time, 1), 0.1, 15)
	local c = colr(d.c, Color3.fromRGB(255, 50, 50))
	local g = groundAt(pos)
	local ring = newRing(CFrame.new(g + Vector3.new(0, 0.35, 0)), r, c, clamp(r * 0.04, 0.35, 2), 0.2, time + 2)
	local fill = newPart({
		shape = "Cylinder",
		size = Vector3.new(0.08, 0.2, 0.2),
		cf = CFrame.new(g + Vector3.new(0, 0.16, 0)) * CYL_UP,
		color = c,
		transp = 0.55,
		life = time + 2,
	})
	local base = newPart({
		shape = "Cylinder",
		size = Vector3.new(0.06, r * 2, r * 2),
		cf = CFrame.new(g + Vector3.new(0, 0.05, 0)) * CYL_UP,
		color = c,
		transp = 0.85,
		life = time + 2,
	})
	anim(time, function(k, t)
		if not ring.part.Parent then
			return false
		end
		local s = math.max(r * 2 * k, 0.2)
		fill.Size = Vector3.new(0.12, s, s)
		setRing(ring, r, nil, 0.15 + 0.25 * (0.5 + 0.5 * math.sin(t * (8 + k * 14))))
	end, function()
		ring.part:Destroy()
		base:Destroy()
		-- lampo finale del disco
		if fill.Parent then
			grow(fill, 0.25, fill.Size, Vector3.new(0.08, r * 2.1, r * 2.1), 0.3, 1, linear)
		end
	end)
end

-- ---------------------------------------------------- linee, fulmini, raggi

-- fulmine a zig-zag che sfarfalla
H.bolt = function(d)
	local from, to = d.from, d.to
	if not isVec(from) or not isVec(to) then
		return
	end
	if far(to) and far(from) then
		return
	end
	local big = d.big == true
	local c = colr(d.c, Color3.fromRGB(170, 210, 255))
	local len = (to - from).Magnitude
	if len < 0.2 then
		return
	end
	local width = 0.3
	local jitter = math.min(len * 0.07, 2.5)
	if big then
		width = 0.9
		jitter = math.min(len * 0.06, 6)
	end
	local segs = clamp(math.floor(len / 4), 4, 16)
	local core = {}
	local glow = {}
	for i = 1, segs do
		core[i] = newPart({ size = Vector3.new(width, width, 1), color = c:Lerp(WHITE, 0.75), life = 2 })
		glow[i] = newPart({ size = Vector3.new(width * 3, width * 3, 1), color = c, transp = 0.7, life = 2 })
	end
	-- rami secondari per i fulmini grossi
	local branches = {}
	if big then
		for i = 1, 3 do
			branches[i] = newPart({ size = Vector3.new(width * 0.5, width * 0.5, 1), color = c:Lerp(WHITE, 0.5), life = 2 })
		end
	end
	local dir = (to - from).Unit
	local side = dir:Cross(UP)
	if side.Magnitude < 0.1 then
		side = Vector3.new(1, 0, 0)
	end
	side = side.Unit
	local side2 = dir:Cross(side).Unit
	local pts = {}
	local function regen()
		pts[1] = from
		for i = 1, segs - 1 do
			local p = from:Lerp(to, i / segs)
			pts[i + 1] = p + side * rnd(-jitter, jitter) + side2 * rnd(-jitter, jitter)
		end
		pts[segs + 1] = to
		for i = 1, segs do
			local a, b = pts[i], pts[i + 1]
			local l = math.max((b - a).Magnitude, 0.1)
			local cf = segCF(a, b)
			core[i].Size = Vector3.new(width, width, l)
			core[i].CFrame = cf
			glow[i].Size = Vector3.new(width * 3, width * 3, l)
			glow[i].CFrame = cf
		end
		for i = 1, #branches do
			local a = pts[math.random(2, segs)]
			local b = a + (dir * rnd(0.2, 0.6) + randUnit() * 0.8).Unit * len * rnd(0.08, 0.18)
			branches[i].Size = Vector3.new(width * 0.5, width * 0.5, math.max((b - a).Magnitude, 0.1))
			branches[i].CFrame = segCF(a, b)
		end
	end
	regen()
	local fs = flashScale()
	local nextFlick = 0
	local dur = 0.35
	if big then
		dur = 0.5
	end
	anim(dur, function(k, t)
		if t >= nextFlick then
			nextFlick = t + rnd(0.04, 0.07)
			regen()
			local on = math.random() < 0.75
			for i = 1, segs do
				if on then
					core[i].Transparency = k * 0.8
					glow[i].Transparency = 0.65 + k * 0.35
				else
					core[i].Transparency = 0.6 + 0.4 * (1 - fs)
					glow[i].Transparency = 0.9
				end
			end
		end
	end, function()
		for i = 1, segs do
			core[i]:Destroy()
			glow[i]:Destroy()
		end
		for i = 1, #branches do
			branches[i]:Destroy()
		end
	end)
	flash(to, 4, c:Lerp(WHITE, 0.5), 0.25, 6)
	sparks(to, c, 12, 18, 0.6)
	if big then
		flash(to, 10, WHITE, 0.35, 10)
		ringFx(CFrame.new(to + Vector3.new(0, 0.3, 0)), 1, 10, c, 0.5, 1, 0.1, 0, 1)
		if localDist(to) < 30 then
			cameraShake(0.35, 0.3)
		end
	end
end

-- laser / fendente: tubo luminoso con anima bianca che si assottiglia
H.line = function(d)
	local from, to = d.from, d.to
	if not isVec(from) or not isVec(to) then
		return
	end
	if far(to) and far(from) then
		return
	end
	local w = clamp(num(d.w, 1), 0.1, 30)
	local c = colr(d.c, Color3.fromRGB(255, 80, 80))
	local big = d.big == true
	local dur = 0.25
	if big then
		dur = 0.5
	end
	local outer = tube(from, to, w, c, 0.15, dur + 1)
	local inner = tube(from, to, w * 0.4, c:Lerp(WHITE, 0.8), 0, dur + 1)
	anim(dur, function(k)
		if not outer.Parent then
			return false
		end
		local s = 1 - easeOut(k)
		setTube(outer, from, to, math.max(w * (1 + 0.3 * k) * (0.3 + 0.7 * s), 0.05))
		setTube(inner, from, to, math.max(w * 0.4 * s, 0.05))
		outer.Transparency = 0.15 + 0.85 * k
		inner.Transparency = k * k
	end, function()
		outer:Destroy()
		inner:Destroy()
	end)
	flash(to, w * 2 + 1, c:Lerp(WHITE, 0.5), 0.25, 4)
	if big then
		flash(from, w * 1.5, c, 0.3, 3)
		sparks(to, c, 20, 25, 1)
		ringFx(CFrame.new(to), 1, w * 2 + 4, c, 0.4, 0.6, 0.1, 0, 1)
	end
end

H.beamhit = function(d)
	local pos = d.pos
	if far(pos) or busy() then
		return
	end
	local c = colr(d.c, WHITE)
	flash(pos, 2.5, c:Lerp(WHITE, 0.5), 0.15, 3)
	sparks(pos, c, 6, 14, 0.5)
end

H.muzzle = function(d)
	local pos = d.pos
	if far(pos, 250) or busy() then
		return
	end
	local c = colr(d.c, Color3.fromRGB(255, 220, 120))
	flash(pos, 1.4, c:Lerp(WHITE, 0.5), 0.09, 3)
	sparks(pos, c, 4, 12, 0.35)
end

-- teletrasporto: implosione all'inizio, esplosione all'arrivo
H.blink = function(d)
	local from, to = d.from, d.to
	local c = colr(d.c, Color3.fromRGB(190, 140, 255))
	if isVec(from) and not far(from) then
		sphereFx(from, 6, 0.3, c, 0.25, 0.3, 1)
		burst(from, {
			tex = TEX_SPARK,
			color = c:Lerp(WHITE, 0.5),
			size = { 0.6, 0 },
			life = { 0.3, 0.5 },
			speed = { 6, 12 },
			drag = 4,
			light = 1,
			emit = 16,
		})
	end
	if isVec(to) and not far(to) then
		flash(to, 6, c:Lerp(WHITE, 0.4), 0.3, 6)
		ringFx(CFrame.new(to), 0.5, 5, c, 0.35, 0.5, 0.1, 0, 1)
		sparks(to, c, 14, 14, 0.6)
	end
	if isVec(from) and isVec(to) and (to - from).Magnitude > 1 and not (far(from) and far(to)) then
		local p = tube(from, to, 0.6, c, 0.4, 1)
		anim(0.25, function(k)
			if not p.Parent then
				return false
			end
			setTube(p, from, to, math.max(0.6 * (1 - k), 0.05))
			p.Transparency = 0.4 + 0.6 * k
		end, function()
			p:Destroy()
		end)
	end
end

-- cono di energia in una direzione
H.cone = function(d)
	local from, dir = d.from, d.dir
	if not isVec(from) or not isVec(dir) or dir.Magnitude < 0.01 then
		return
	end
	if far(from) then
		return
	end
	local range1 = clamp(num(d.range, 15), 2, 120)
	local c = colr(d.c, Color3.fromRGB(255, 200, 120))
	local u = dir.Unit
	local cf = segCF(from, from + u)
	local lifeMax = 0.45
	burst(from, {
		cf = cf,
		tex = TEX_SMOKE,
		color = c:Lerp(WHITE, 0.3),
		color2 = c,
		size = { 1, clamp(range1 * 0.25, 2, 12) },
		transp = { { 0, 0.15 }, { 0.6, 0.5 }, { 1, 1 } },
		life = { 0.3, lifeMax },
		speed = { range1 / lifeMax * 0.8, range1 / lifeMax * 1.1 },
		spread = 22,
		dir = Enum.NormalId.Front,
		light = 0.8,
		rotSpeed = 120,
		emit = 28,
	})
	-- strisce di energia che si aprono a ventaglio
	if not busy() then
		for _ = 1, 8 do
			local yaw = math.rad(rnd(-22, 22))
			local pitch = math.rad(rnd(-12, 12))
			local sdir = (cf * CFrame.Angles(pitch, yaw, 0)).LookVector
			local p = newPart({ size = Vector3.new(0.25, 0.25, 3), color = c:Lerp(WHITE, 0.5), life = 1 })
			local delay = rnd(0, 0.08)
			anim(0.35 + delay, function(k, t)
				if not p.Parent then
					return false
				end
				local tt = clamp((t - delay) / 0.35, 0, 1)
				local a = from + sdir * (range1 * easeOut(tt))
				p.CFrame = segCF(a - sdir * 3, a)
				p.Transparency = tt
			end, function()
				p:Destroy()
			end)
		end
	end
	flash(from + u * 1.5, 3, c:Lerp(WHITE, 0.5), 0.15, 4)
end

-- ---------------------------------------------------- personaggi

-- fendente: una scia (Trail) che spazza un arco davanti al modello
H.swing = function(d)
	local root = rootOf(d.model)
	if not root or far(root.Position, 250) then
		return
	end
	local arc = clamp(num(d.arc, 110), 20, 360)
	local reach = clamp(num(d.reach, 5), 2, 40)
	local c = colr(d.c, WHITE)
	local n = num(d.n, 1)
	local spin = d.spin == true or arc >= 360
	if spin then
		arc = 360
	end
	local half = math.rad(arc) * 0.5
	local dirSign = 1
	if n % 2 == 0 then
		dirSign = -1
	end
	local tilt = 0
	if not spin then
		tilt = math.rad(rnd(10, 30)) * dirSign
	end
	local dur = 0.13 + arc / 360 * 0.12
	local holder = newPart({ size = 0.2, transp = 1, cf = root.CFrame, life = dur + 1 })
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 0, -reach * 0.3)
	a0.Parent = holder
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, 0, -reach)
	a1.Parent = holder
	local tr = Instance.new("Trail")
	tr.Attachment0 = a0
	tr.Attachment1 = a1
	tr.Lifetime = 0.16
	tr.LightEmission = 1
	tr.LightInfluence = 0
	tr.Brightness = 2
	tr.MinLength = 0
	tr.FaceCamera = false
	tr.Color = ColorSequence.new(c:Lerp(WHITE, 0.6), c)
	tr.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.05),
		NumberSequenceKeypoint.new(0.5, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	tr.WidthScale = NumberSequence.new(1, 0.4)
	tr.Parent = holder
	local tip = newPart({ shape = "Ball", size = math.max(reach * 0.12, 0.4), color = c:Lerp(WHITE, 0.5), transp = 0.2, life = dur + 1 })
	local function place(k)
		if not root.Parent then
			return false
		end
		local look = root.CFrame.LookVector
		local yaw = math.atan2(-look.X, -look.Z)
		local ang = (-half + 2 * half * easeOut(k)) * dirSign
		local center = root.Position + Vector3.new(0, 0.6, 0)
		local cf = CFrame.new(center) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(0, 0, tilt) * CFrame.Angles(0, ang, 0)
		holder.CFrame = cf
		tip.CFrame = cf * CFrame.new(0, 0, -reach)
		tip.Transparency = 0.2 + 0.8 * k
	end
	place(0)
	tr.Enabled = true
	anim(dur, place, function()
		tr.Enabled = false
		tip:Destroy()
		Debris:AddItem(holder, 0.3)
	end)
end

-- scatto: scia lungo il percorso del modello
H.dash = function(d)
	local root = rootOf(d.model)
	if not root or far(root.Position) then
		return
	end
	local c = colr(d.c, Color3.fromRGB(210, 235, 255))
	local holder = newPart({ size = 0.2, transp = 1, cf = root.CFrame, life = 2 })
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, 1.6, 0)
	a0.Parent = holder
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, -1.6, 0)
	a1.Parent = holder
	local tr = Instance.new("Trail")
	tr.Attachment0 = a0
	tr.Attachment1 = a1
	tr.Lifetime = 0.35
	tr.LightEmission = 1
	tr.LightInfluence = 0
	tr.MinLength = 0
	tr.Color = ColorSequence.new(c)
	tr.Transparency = NumberSequence.new(0.35, 1)
	tr.Parent = holder
	local start = root.Position
	ringFx(CFrame.new(start - Vector3.new(0, 2.5, 0)), 0.5, 4, c, 0.3, 0.4, 0.05, 0.1, 1)
	burst(start, {
		tex = TEX_SMOKE,
		color = c,
		size = { 1, 2.5 },
		transp = { 0.5, 1 },
		life = { 0.3, 0.6 },
		speed = { 3, 6 },
		drag = 4,
		light = 0.3,
		emit = 8,
	})
	anim(0.5, function()
		if not root.Parent or not holder.Parent then
			return false
		end
		holder.CFrame = root.CFrame
	end, function()
		tr.Enabled = false
		Debris:AddItem(holder, 0.45)
	end)
end

H.jump = function(d)
	local pos = d.pos
	if far(pos) or busy() then
		return
	end
	local c = colr(d.c, WHITE)
	local g = groundAt(pos)
	ringFx(CFrame.new(g + Vector3.new(0, 0.3, 0)), 0.5, 5, c, 0.35, 0.5, 0.05, 0.1, 1)
	burst(g + Vector3.new(0, 0.5, 0), {
		tex = TEX_SMOKE,
		color = DUST:Lerp(c, 0.4),
		size = { 1, 2.5 },
		transp = { 0.45, 1 },
		life = { 0.4, 0.7 },
		speed = { 3, 6 },
		spread = 80,
		drag = 4,
		light = 0,
		lightInf = 1,
		emit = 8,
	})
end

H.grab = function(d)
	local ra = rootOf(d.model)
	local rb = rootOf(d.target)
	if not ra or not rb or far(rb.Position) then
		return
	end
	local c = Color3.fromRGB(255, 240, 160)
	local p = tube(ra.Position, rb.Position, 0.35, c, 0.3, 2)
	anim(0.45, function(k)
		if not p.Parent or not ra.Parent or not rb.Parent then
			return false
		end
		setTube(p, ra.Position, rb.Position, math.max(0.35 * (1 - k), 0.05))
		p.Transparency = 0.3 + 0.7 * k
	end, function()
		p:Destroy()
	end)
	ringFx(CFrame.new(rb.Position), 4, 1.5, c, 0.3, 0.4, 0.2, 0, 1)
	sparks(rb.Position, c, 8, 8, 0.5)
end

-- rampino: corda dalla mano al punto
H.grapple = function(d)
	local m = d.model
	local to = d.to
	local root = rootOf(m)
	if not root or not isVec(to) or far(root.Position) then
		return
	end
	local c = colr(d.c, Color3.fromRGB(190, 170, 140))
	local hand = nil
	if m:IsA("Model") then
		hand = m:FindFirstChild("RightHand") or m:FindFirstChild("Right Arm")
	end
	if not (hand and hand:IsA("BasePart")) then
		hand = root
	end
	local p = tube(hand.Position, to, 0.18, c, 0, 2)
	anim(0.55, function(k)
		if not p.Parent or not hand.Parent then
			return false
		end
		setTube(p, hand.Position, to, 0.18)
		if k > 0.7 then
			p.Transparency = (k - 0.7) / 0.3
		end
	end, function()
		p:Destroy()
	end)
	flash(to, 1.6, c:Lerp(WHITE, 0.5), 0.2, 2)
	sparks(to, c, 6, 8, 0.4)
end

H.bite = function(d)
	local pos = d.pos
	if not isVec(pos) then
		pos = posOf(d.model)
	end
	if far(pos) then
		return
	end
	local look = Vector3.new(0, 0, -1)
	local root = rootOf(d.model)
	if root then
		local dd = pos - root.Position
		dd = Vector3.new(dd.X, 0, dd.Z)
		if dd.Magnitude > 0.1 then
			look = dd.Unit
		end
	end
	local base = CFrame.lookAt(pos, pos + look)
	local teeth = {}
	for jaw = 1, 2 do
		for i = 1, 4 do
			local p = newPart({ size = Vector3.new(0.5, 0.5, 0.5), color = Color3.fromRGB(250, 250, 240), mat = Enum.Material.SmoothPlastic, life = 1 })
			table.insert(teeth, { part = p, jaw = jaw, x = (i - 2.5) * 0.7 })
		end
	end
	anim(0.35, function(k, t)
		local close = easeOutCubic(clamp(t / 0.12, 0, 1))
		local gap = 1.6 * (1 - close) + 0.15
		for i = 1, #teeth do
			local th = teeth[i]
			if th.part.Parent then
				local y = gap
				local rot = CFrame.Angles(0, 0, math.pi / 4)
				if th.jaw == 2 then
					y = -gap
				end
				th.part.CFrame = base * CFrame.new(th.x, y, 0) * rot
				if t > 0.2 then
					th.part.Transparency = (t - 0.2) / 0.15
				end
			end
		end
	end, function()
		for i = 1, #teeth do
			teeth[i].part:Destroy()
		end
	end)
	task.delay(0.1, function()
		sparks(pos, Color3.fromRGB(230, 30, 40), 12, 10, 0.6)
	end)
end

H.shieldhit = function(d)
	local pos = d.pos
	local root, off, size = bounds(d.model)
	local c = Color3.fromRGB(120, 220, 255)
	if root and not far(root.Position) then
		local dd = math.max(size.X, size.Y, size.Z) * 1.1 + 1
		local p = newPart({ shape = "Ball", size = dd, pos = root.Position + off, color = c, mat = Enum.Material.ForceField, transp = 0, life = 1 })
		anim(0.35, function(k)
			if not p.Parent then
				return false
			end
			if root.Parent then
				p.CFrame = CFrame.new(root.Position + off)
			end
			p.Transparency = k
		end, function()
			p:Destroy()
		end)
	end
	if isVec(pos) and not far(pos) then
		flash(pos, 2, c:Lerp(WHITE, 0.5), 0.15, 3)
		sparks(pos, c, 8, 12, 0.5)
	end
end

-- getto sotto i piedi
H.jet = function(d)
	attachFx(d.model, "jet", d.time, function(rec)
		local att = Instance.new("Attachment")
		att.Position = Vector3.new(0, -rec.size.Y * 0.4, 0.4)
		att.Parent = rec.anchor
		emitter(att, {
			tex = TEX_FIRE,
			color = Color3.fromRGB(255, 230, 120),
			color2 = Color3.fromRGB(255, 70, 20),
			size = { 1.2, 0.1 },
			transp = { 0.1, 1 },
			life = { 0.2, 0.35 },
			speed = { 10, 16 },
			spread = 12,
			dir = Enum.NormalId.Bottom,
			light = 1,
			rate = 60,
		})
		emitter(att, {
			tex = TEX_SMOKE,
			color = Color3.fromRGB(120, 115, 110),
			size = { 0.8, 2.5 },
			transp = { 0.5, 1 },
			life = { 0.5, 0.9 },
			speed = { 6, 10 },
			spread = 15,
			dir = Enum.NormalId.Bottom,
			light = 0,
			lightInf = 1,
			rate = 12,
		})
		addLight(att, Color3.fromRGB(255, 150, 60), 10, 1.5)
	end)
end

-- aura: sfera a campo di forza + anello ai piedi che gira, segue il modello
H.aura = function(d)
	local r = clamp(num(d.r, 6), 1, 60)
	local c = colr(d.c, Color3.fromRGB(140, 200, 255))
	attachFx(d.model, "aura", d.time, function(rec)
		local ball = newPart({ shape = "Ball", size = r * 2, color = c, mat = Enum.Material.ForceField, transp = 0.2, life = 130 })
		follower(rec, ball, V0)
		local ring = newRing(CFrame.new(rec.anchor.Position), r, c, 0.4, 0.3, 130)
		follower(rec, ring.part, feetOff(rec), 1.5)
		bodyEmitter(rec, {
			tex = TEX_SPARK,
			color = c:Lerp(WHITE, 0.4),
			size = { 0.5, 0 },
			life = { 0.6, 1.1 },
			speed = { 1, 3 },
			light = 1,
			rate = 8,
		})
		rec.update = function(_, _, t)
			setRing(ring, r * (0.95 + 0.05 * math.sin(t * 6)), nil, nil)
		end
	end)
	local pos = posOf(d.model)
	if pos and not far(pos) then
		sphereFx(pos, r * 0.5, r * 2.2, c, 0.4, 0.4, 1)
	end
end

H.buff = function(d)
	local stat = tostring(d.stat or "")
	local c = BUFF_COLORS[stat] or colr(d.c, Color3.fromRGB(255, 230, 120))
	local root, off, size = bounds(d.model)
	if not root or far(root.Position) then
		return
	end
	local center = root.Position + off
	local feet = center - Vector3.new(0, size.Y * 0.5 - 0.2, 0)
	local r = math.max(size.X, size.Z) * 0.6 + 1
	-- lampo d'inizio: anello che sale lungo il corpo
	local ring = newRing(CFrame.new(feet), r, c, 0.4, 0.1, 2)
	anim(0.5, function(k)
		if not ring.part.Parent then
			return false
		end
		local cp = feet
		if root.Parent then
			cp = root.Position + off - Vector3.new(0, size.Y * 0.5 - 0.2, 0)
		end
		ring.part.CFrame = CFrame.new(cp + Vector3.new(0, size.Y * easeOut(k), 0))
		setRing(ring, r * (1 - 0.4 * k), nil, 0.1 + 0.9 * k)
	end, function()
		ring.part:Destroy()
	end)
	if stat == "invis" then
		smoke(center, 3, Color3.fromRGB(200, 200, 230), 10)
		return
	end
	if stat == "cleanse" then
		sphereFx(center, 2, size.Y * 1.6, WHITE, 0.4, 0.3, 1)
		sparks(center, WHITE, 20, 12, 0.6)
		return
	end
	if stat == "giant" or stat == "tiny" then
		ringFx(CFrame.new(feet), 1, r * 2.5, c, 0.5, 0.6, 0.1, 0, 1)
	end
	sparks(center, c, 14, 10, 0.6)
	attachFx(d.model, "buff:" .. stat, math.min(num(d.time, 1), 60), function(rec)
		bodyEmitter(rec, {
			tex = TEX_SPARK,
			color = c:Lerp(WHITE, 0.3),
			color2 = c,
			size = { 0.45, 0 },
			life = { 0.5, 1 },
			speed = { 0.5, 2 },
			accel = Vector3.new(0, 3, 0),
			light = 1,
			rate = 7,
		})
	end)
end

H.status = function(d)
	local name = tostring(d.name or "")
	local time = num(d.time, 1)
	local m = d.model
	if typeof(m) ~= "Instance" then
		return
	end
	if time <= 0 then
		clearAttached(m, "status:" .. name)
		return
	end
	local build = STATUS[name] or STATUS.default
	attachFx(m, "status:" .. name, time, build)
end

H.heal = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local green = Color3.fromRGB(90, 255, 120)
	local amt = num(d.amt, 0)
	if amt > 0 and cfg("DamageNumbers") ~= false then
		showNumber(pos + Vector3.new(0, 2, 0), amt, green, "+")
	end
	burst(pos, {
		tex = TEX_SPARK,
		color = Color3.fromRGB(200, 255, 200),
		color2 = green,
		size = { 0.6, 0 },
		life = { 0.6, 1 },
		speed = { 1, 3 },
		accel = Vector3.new(0, 5, 0),
		light = 1,
		emit = 14,
	})
	ringFx(CFrame.new(pos - Vector3.new(0, 2.5, 0)), 3, 1, green, 0.5, 0.35, 0.1, 0.1, 1)
end

H.hit = function(d)
	local pos = d.pos
	if far(pos, 250) then
		return
	end
	local c = colr(d.c, WHITE)
	if cfg("DamageNumbers") ~= false then
		local nc = c
		-- i colpi "normali" (bianchi) in giallo chiaro, piu' leggibili
		if c.R > 0.95 and c.G > 0.95 and c.B > 0.95 then
			nc = Color3.fromRGB(255, 245, 190)
		end
		showNumber(pos, d.amt, nc)
	end
	if not busy() then
		flash(pos, 1.6, c:Lerp(WHITE, 0.5), 0.12, 0)
		sparks(pos, c, 5, 12, 0.4)
	end
end

H.coins = function(d)
	local pos = d.pos
	if far(pos) or busy() then
		return
	end
	local gold = Color3.fromRGB(255, 205, 50)
	for _ = 1, 8 do
		local p = newPart({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = gold, mat = Enum.Material.Metal, pos = pos, life = 2 })
		p.Reflectance = 0.3
		local v = Vector3.new(rnd(-6, 6), rnd(18, 26), rnd(-6, 6))
		local spin = rnd(8, 14)
		anim(1, function(k, t)
			if not p.Parent then
				return false
			end
			local x = pos + v * t + Vector3.new(0, -0.5 * GRAVITY * t * t, 0)
			p.CFrame = CFrame.new(x) * CFrame.Angles(0, t * spin, 0)
			if k > 0.7 then
				p.Transparency = (k - 0.7) / 0.3
			end
		end, function()
			p:Destroy()
		end)
	end
	sparks(pos, gold, 12, 10, 0.5)
end

H.drop = function(d)
	local pos = d.pos
	if far(pos) or busy() then
		return
	end
	local c = colr(d.c, Color3.fromRGB(120, 190, 255))
	ringFx(CFrame.new(pos + Vector3.new(0, 0.2, 0)), 0.3, 2.5, c, 0.35, 0.25, 0.05, 0.1, 1)
	burst(pos, {
		tex = TEX_SPARK,
		color = c,
		size = { 0.35, 0.1 },
		life = { 0.3, 0.5 },
		speed = { 5, 9 },
		spread = 50,
		accel = Vector3.new(0, -40, 0),
		light = 0.5,
		emit = 8,
	})
end

-- miccia: scintille e luce rossa che lampeggia sempre piu' in fretta
H.fuse = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local time = clamp(num(d.time, 1), 0.1, 10)
	burst(pos, {
		tex = TEX_SPARK,
		color = Color3.fromRGB(255, 240, 150),
		color2 = Color3.fromRGB(255, 120, 30),
		size = { 0.35, 0 },
		life = { 0.15, 0.35 },
		speed = { 4, 9 },
		spread = 70,
		accel = Vector3.new(0, -20, 0),
		light = 1,
		rate = 40,
		dur = time,
	})
	local bulb = newPart({ shape = "Ball", size = 0.6, pos = pos + Vector3.new(0, 0.3, 0), color = Color3.fromRGB(255, 40, 30), life = time + 1 })
	local light = addLight(bulb, Color3.fromRGB(255, 80, 40), 8, 1.5)
	local ph = 0
	anim(time, function(k, t, dt)
		if not bulb.Parent then
			return false
		end
		ph = ph + dt * (3 + 14 * k)
		local on = (ph % 1) < 0.5
		if on then
			bulb.Transparency = 0
			light.Brightness = 2 * flashScale()
		else
			bulb.Transparency = 0.7
			light.Brightness = 0.2
		end
	end, function()
		bulb:Destroy()
	end)
end

H.geyser = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 4), 1, 30)
	local c = colr(d.c, Color3.fromRGB(130, 200, 255))
	local g = groundAt(pos)
	local h = r * 5 + 6
	local col = newPart({ shape = "Cylinder", size = Vector3.new(0.5, r * 1.2, r * 1.2), cf = CFrame.new(g) * CYL_UP, color = c, transp = 0.25, life = 3 })
	anim(1.2, function(k, t)
		if not col.Parent then
			return false
		end
		local up = easeOutCubic(clamp(t / 0.25, 0, 1))
		local hh = math.max(h * up, 0.5)
		local w = r * 1.2 * (1 - 0.6 * clamp((t - 0.5) / 0.7, 0, 1))
		col.Size = Vector3.new(hh, w, w)
		col.CFrame = CFrame.new(g + Vector3.new(0, hh * 0.5, 0)) * CYL_UP
		col.Transparency = 0.25 + 0.75 * clamp((t - 0.5) / 0.7, 0, 1)
	end, function()
		col:Destroy()
	end)
	burst(g + Vector3.new(0, 0.5, 0), {
		tex = TEX_SPARK,
		color = c:Lerp(WHITE, 0.4),
		color2 = c,
		size = { clamp(r * 0.4, 0.5, 3), 0.2 },
		life = { 0.8, 1.3 },
		speed = { h * 0.9, h * 1.4 },
		spread = 18,
		accel = Vector3.new(0, -45, 0),
		light = 0.6,
		rate = 50,
		dur = 0.5,
	})
	ringFx(CFrame.new(g + Vector3.new(0, 0.3, 0)), r * 0.5, r * 2, c, 0.5, 0.6, 0.1, 0.1, 1)
	smoke(g + Vector3.new(0, 1, 0), clamp(r * 0.6, 1, 10), Color3.fromRGB(220, 230, 240), 8)
end

-- forza: strisce che vanno verso il centro (magnet/vacuum/vortex/gravity) o se ne allontanano
H.force = function(d)
	local m = d.model
	local fixed = d.pos
	local function center()
		if isVec(fixed) then
			return fixed
		end
		return posOf(m)
	end
	local c0 = center()
	if not c0 or far(c0) then
		return
	end
	local mode = tostring(d.mode or "magnet")
	local r = clamp(num(d.r, 12), 2, 80)
	local time = clamp(num(d.time, 1), 0.1, 15)
	local c = colr(d.c, Color3.fromRGB(150, 200, 255))
	local inward = mode == "magnet" or mode == "vacuum" or mode == "vortex" or mode == "gravity"
	local swirl = 0
	if mode == "vortex" then
		swirl = 4
	elseif mode == "gravity" or mode == "vacuum" then
		swirl = 1.2
	end
	-- anello al centro che pulsa
	local ring = newRing(CFrame.new(c0), r * 0.3, c, 0.35, 0.3, time + 2)
	local acc = 0
	local interval = 0.06
	if mode == "vortex" then
		interval = 0.04
	end
	local function streak(cp)
		local dir
		local start
		local stop
		local root = rootOf(m)
		if mode == "wind" and root then
			-- vento: in avanti dal modello
			local look = root.CFrame.LookVector
			local side = Vector3.new(-look.Z, 0, look.X)
			start = root.Position + side * rnd(-r * 0.3, r * 0.3) + Vector3.new(0, rnd(-1.5, 2), 0)
			stop = start + look * r * 1.4 + side * rnd(-r * 0.3, r * 0.3)
		else
			local ang = rnd(0, math.pi * 2)
			dir = Vector3.new(math.cos(ang), rnd(-0.25, 0.6), math.sin(ang)).Unit
			if inward then
				start = cp + dir * r * rnd(0.8, 1.1)
				stop = cp + dir * 0.8
			else
				start = cp + dir * 1.5
				stop = cp + dir * r * rnd(0.9, 1.2)
			end
		end
		local p = newPart({ size = Vector3.new(0.2, 0.2, 2.5), color = c:Lerp(WHITE, 0.4), transp = 0.2, life = 1 })
		local last = start
		anim(0.38, function(k)
			if not p.Parent then
				return false
			end
			local e = k
			if not inward then
				e = easeOut(k)
			end
			local x = start:Lerp(stop, e)
			if swirl ~= 0 then
				local rel = x - cp
				local a = swirl * e
				local ca, sa = math.cos(a), math.sin(a)
				x = cp + Vector3.new(rel.X * ca - rel.Z * sa, rel.Y, rel.X * sa + rel.Z * ca)
			end
			if (x - last).Magnitude > 0.05 then
				p.CFrame = segCF(last, x)
			end
			last = x
			p.Transparency = 0.2 + 0.8 * k * k
		end, function()
			p:Destroy()
		end)
	end
	anim(time, function(k, t, dt)
		local cp = center()
		if not cp then
			return false
		end
		if ring.part.Parent then
			ring.part.CFrame = CFrame.new(cp) * CFrame.Angles(0, t * 3, 0)
			local ph = (t * 1.5) % 1
			if inward then
				ph = 1 - ph
			end
			setRing(ring, r * (0.2 + 0.8 * ph), nil, 0.3 + 0.7 * ph)
		end
		acc = acc + dt
		local guard = 0
		while acc >= interval and guard < 4 do
			acc = acc - interval
			guard = guard + 1
			if not busy() then
				streak(cp)
			end
		end
	end, function()
		ring.part:Destroy()
	end)
end

H.vortex = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local r = clamp(num(d.r, 8), 1, 80)
	local time = clamp(num(d.time, 1), 0.1, 15)
	local c = colr(d.c, Color3.fromRGB(170, 140, 255))
	local rings = {}
	for i = 1, 3 do
		rings[i] = newRing(CFrame.new(pos), r, c, 0.5, 0.3, time + 2)
	end
	local ball = newPart({ shape = "Ball", size = r * 2, pos = pos, transp = 1, life = time + 2 })
	local e = emitter(ball, {
		tex = TEX_SPARK,
		color = c:Lerp(WHITE, 0.4),
		color2 = c,
		size = { 0.6, 0.1 },
		life = { 0.5, 0.7 },
		speed = { r * 1.4, r * 1.8 },
		light = 1,
		rate = clamp(r * 4, 15, 50),
		shape = Enum.ParticleEmitterShape.Sphere,
		inOut = Enum.ParticleEmitterShapeInOut.Inward,
		style = Enum.ParticleEmitterShapeStyle.Surface,
	})
	anim(time, function(k, t)
		local fade = clamp((k - 0.85) / 0.15, 0, 1)
		for i = 1, 3 do
			local rg = rings[i]
			if rg.part.Parent then
				local ph = (t * 1.2 + i / 3) % 1
				rg.part.CFrame = CFrame.new(pos + Vector3.new(0, (i - 1) * r * 0.35, 0)) * CFrame.Angles(0, t * (6 + i * 2), 0)
				setRing(rg, r * (1 - ph * 0.85), nil, 0.2 + 0.6 * ph + 0.2 * fade)
			end
		end
	end, function()
		for i = 1, 3 do
			rings[i].part:Destroy()
		end
		e.Enabled = false
		Debris:AddItem(ball, 0.8)
	end)
end

H.cloud = function(d)
	local pos = d.pos
	if far(pos, 500) then
		return
	end
	local r = clamp(num(d.r, 8), 2, 80)
	local time = clamp(num(d.time, 1), 0.2, 20)
	local base = colr(d.c, Color3.fromRGB(70, 70, 80)):Lerp(Color3.fromRGB(55, 55, 65), 0.7)
	local puffs = {}
	for i = 1, 7 do
		local ang = (i / 7) * math.pi * 2 + rnd(-0.3, 0.3)
		local dist = r * rnd(0.2, 0.75)
		if i == 1 then
			dist = 0
		end
		local s = r * rnd(0.7, 1.1)
		local off = Vector3.new(math.cos(ang) * dist, rnd(-r * 0.12, r * 0.15), math.sin(ang) * dist)
		local p = newPart({ shape = "Ball", size = s, pos = pos + off, color = base:Lerp(Color3.fromRGB(90, 90, 100), rnd(0, 0.5)), mat = Enum.Material.SmoothPlastic, transp = 1, life = time + 2 })
		puffs[i] = { part = p, off = off, ph = rnd(0, 6) }
	end
	anim(time, function(k, t)
		local tr = 0.15
		if t < 0.4 then
			tr = 1 - 0.85 * (t / 0.4)
		elseif t > time - 0.6 then
			tr = 0.15 + 0.85 * clamp((t - (time - 0.6)) / 0.6, 0, 1)
		end
		for i = 1, #puffs do
			local pf = puffs[i]
			if pf.part.Parent then
				pf.part.Transparency = tr
				pf.part.Position = pos + pf.off + Vector3.new(math.sin(t * 0.7 + pf.ph) * 0.6, math.sin(t * 1.3 + pf.ph) * 0.4, 0)
			end
		end
	end, function()
		for i = 1, #puffs do
			puffs[i].part:Destroy()
		end
	end)
end

H.trap = function(d)
	local pos = d.pos
	if far(pos) then
		return
	end
	local mode = tostring(d.mode or "")
	local c = colr(d.c, Color3.fromRGB(255, 200, 80))
	if mode == "mine" then
		H.boom({ pos = pos, r = 6, c = Color3.fromRGB(255, 130, 40) })
		return
	end
	if mode == "teleport" then
		H.blink({ to = pos, c = c })
		return
	end
	local g = groundAt(pos)
	if mode == "bounce" then
		ringFx(CFrame.new(g + Vector3.new(0, 0.5, 0)), 1, 5, c, 0.4, 0.6, 0.1, 0, 1)
		local col = newPart({ shape = "Cylinder", size = Vector3.new(8, 3, 3), cf = CFrame.new(g + Vector3.new(0, 4, 0)) * CYL_UP, color = c, transp = 0.4, life = 2 })
		grow(col, 0.35, Vector3.new(8, 3, 3), Vector3.new(14, 0.2, 0.2), 0.4, 1)
		return
	end
	-- trappola che si chiude (snare, grab, root, ...)
	ringFx(CFrame.new(g + Vector3.new(0, 0.5, 0)), 4.5, 1, c, 0.25, 0.6, 0.3, 0, 1, easeOut)
	flash(g + Vector3.new(0, 1, 0), 3, c:Lerp(WHITE, 0.4), 0.2, 4)
	sparks(g + Vector3.new(0, 1, 0), c, 12, 10, 0.5)
	if mode == "root" or mode == "grab" or mode == "snare" then
		H.spikes({ pos = g, r = 2.5, c = c:Lerp(Color3.fromRGB(90, 70, 50), 0.5) })
	end
end

-- ---------------------------------------------------- ultimate e cielo

local ULT_COLORS = {
	timestop = Color3.fromRGB(220, 220, 235),
	freeze = Color3.fromRGB(160, 220, 255),
	nuke = Color3.fromRGB(255, 140, 40),
	blackhole = Color3.fromRGB(150, 80, 255),
	storm = Color3.fromRGB(180, 210, 255),
	volcano = Color3.fromRGB(255, 90, 30),
	zone = Color3.fromRGB(120, 255, 160),
}

H.ult = function(d)
	local root, off, size = bounds(d.model)
	if not root or far(root.Position, 500) then
		return
	end
	local c = colr(d.c, ULT_COLORS[tostring(d.type or "")] or Color3.fromRGB(255, 220, 90))
	local center = root.Position + off
	local feet = center - Vector3.new(0, size.Y * 0.5 - 0.3, 0)
	-- colonna di luce
	local h = 60
	local col = newPart({ shape = "Cylinder", size = Vector3.new(h, 7, 7), cf = CFrame.new(feet + Vector3.new(0, h * 0.5, 0)) * CYL_UP, color = c:Lerp(WHITE, 0.3), transp = 0.2, life = 2 })
	grow(col, 0.8, Vector3.new(h, 7, 7), Vector3.new(h, 0.2, 0.2), 0.2, 1, easeOut)
	flash(center, 12, c:Lerp(WHITE, 0.6), 0.45, 10)
	ringFx(CFrame.new(feet), 1, 22, c, 0.7, 1.2, 0.1, 0, 1)
	ringFx(CFrame.new(feet + Vector3.new(0, 1, 0)), 1, 14, c:Lerp(WHITE, 0.5), 0.55, 0.8, 0.1, 0, 1)
	ringFx(CFrame.new(center) * CFrame.Angles(math.pi / 2, 0, 0), 1, 10, c, 0.5, 0.6, 0.1, 0.1, 1)
	burst(feet, {
		tex = TEX_SPARK,
		color = c:Lerp(WHITE, 0.5),
		color2 = c,
		size = { 1.2, 0 },
		life = { 0.6, 1.2 },
		speed = { 15, 35 },
		spread = 35,
		drag = 2,
		light = 1,
		emit = 40,
	})
	if localDist(center) < 25 then
		cameraShake(0.35, 0.4)
	end
end

H.ultsky = function(d)
	local pos = d.pos
	if far(pos, 900) then
		return
	end
	local r = clamp(num(d.r, 30), 5, 150)
	local time = clamp(num(d.time, 3), 0.5, 20)
	local c = colr(d.c, Color3.fromRGB(150, 120, 255))
	local skyY = 70
	local g = groundAt(pos)
	local top = g + Vector3.new(0, skyY, 0)
	-- disco scuro nel cielo
	local dd = r * 2.6
	local disc = newPart({
		shape = "Cylinder",
		size = Vector3.new(2, dd, dd),
		cf = CFrame.new(top) * CYL_UP,
		color = c:Lerp(BLACK, 0.75),
		mat = Enum.Material.SmoothPlastic,
		transp = 1,
		life = time + 2,
	})
	local swirl = newRing(CFrame.new(top - Vector3.new(0, 1.5, 0)), r, c, 2, 1, time + 2)
	local column = newPart({
		shape = "Cylinder",
		size = Vector3.new(skyY, r * 0.3, r * 0.3),
		cf = CFrame.new(g + Vector3.new(0, skyY * 0.5, 0)) * CYL_UP,
		color = c,
		transp = 1,
		life = time + 2,
	})
	anim(time, function(k, t)
		if not disc.Parent then
			return false
		end
		local w = 1
		if t < 0.6 then
			w = t / 0.6
		elseif t > time - 0.6 then
			w = clamp((time - t) / 0.6, 0, 1)
		end
		disc.Transparency = 1 - 0.65 * w
		column.Transparency = 1 - (0.2 + 0.1 * math.sin(t * 8)) * w
		swirl.part.CFrame = CFrame.new(top - Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, t * 1.5, 0)
		setRing(swirl, r * (0.9 + 0.1 * math.sin(t * 3)), nil, 1 - 0.7 * w)
	end, function()
		disc:Destroy()
		column:Destroy()
		swirl.part:Destroy()
	end)
	-- il cielo si scurisce se siamo vicini
	local cp = camPos()
	if cp and (cp - pos).Magnitude < r * 4 then
		colorFx(time, { Brightness = -0.12, Contrast = 0.12, TintColor = WHITE:Lerp(c, 0.25) }, function(k, t)
			if t < 0.6 then
				return t / 0.6
			elseif t > time - 0.6 then
				return clamp((time - t) / 0.6, 0, 1)
			end
			return 1
		end)
	end
end

-- fungo atomico: lampo, palla di fuoco che sale, gambo, cappello di fumo, onda a terra
H.nuke = function(d)
	local pos = d.pos
	if not isVec(pos) or far(pos, 1500) then
		return
	end
	local r = clamp(num(d.r, 40), 5, 200)
	local fs = flashScale()
	local g = groundAt(pos)
	local orange = Color3.fromRGB(255, 140, 40)
	local hot = Color3.fromRGB(255, 240, 200)
	flash(g + Vector3.new(0, r * 0.3, 0), r * 1.4, hot, 0.6, 15)
	-- palla di fuoco che sale
	local ball = newPart({ shape = "Ball", size = r * 0.4, pos = g, color = hot, life = 6 })
	local stem = newPart({ shape = "Cylinder", size = Vector3.new(1, r * 0.25, r * 0.25), cf = CFrame.new(g) * CYL_UP, color = orange, transp = 0.2, life = 6 })
	local capH = r * 0.9
	local puffs = {}
	for i = 1, 8 do
		local p = newPart({ shape = "Ball", size = 1, pos = g, color = Color3.fromRGB(90, 80, 75), mat = Enum.Material.SmoothPlastic, transp = 1, life = 6 })
		puffs[i] = { part = p, ang = (i / 8) * math.pi * 2 }
	end
	anim(4, function(k, t)
		local rise = easeOutCubic(clamp(t / 1.6, 0, 1))
		local top = g + Vector3.new(0, capH * rise, 0)
		if ball.Parent then
			local s = r * (0.4 + 0.5 * rise)
			ball.Size = vec3(s)
			ball.CFrame = CFrame.new(top)
			ball.Color = hot:Lerp(orange, clamp(t / 1.2, 0, 1)):Lerp(Color3.fromRGB(80, 70, 65), clamp((t - 1.5) / 2, 0, 1))
			ball.Transparency = clamp((t - 2.6) / 1.4, 0, 1)
		end
		if stem.Parent then
			local hh = math.max(capH * rise, 1)
			stem.Size = Vector3.new(hh, r * 0.22, r * 0.22)
			stem.CFrame = CFrame.new(g + Vector3.new(0, hh * 0.5, 0)) * CYL_UP
			stem.Color = orange:Lerp(Color3.fromRGB(110, 100, 95), clamp(t / 2.5, 0, 1))
			stem.Transparency = 0.2 + 0.8 * clamp((t - 2.4) / 1.6, 0, 1)
		end
		local spread = r * 0.55 * easeOut(clamp((t - 0.3) / 1.8, 0, 1))
		for i = 1, #puffs do
			local pf = puffs[i]
			if pf.part.Parent then
				local a = pf.ang + t * 0.3
				pf.part.Size = vec3(math.max(r * 0.5 * rise, 1))
				pf.part.CFrame = CFrame.new(top + Vector3.new(math.cos(a) * spread, -r * 0.05, math.sin(a) * spread))
				local tr = 1 - clamp((t - 0.4) / 0.5, 0, 1) * 0.85
				if t > 2.8 then
					tr = 0.15 + 0.85 * clamp((t - 2.8) / 1.2, 0, 1)
				end
				pf.part.Transparency = tr
			end
		end
	end, function()
		ball:Destroy()
		stem:Destroy()
		for i = 1, #puffs do
			puffs[i].part:Destroy()
		end
	end)
	ringFx(CFrame.new(g + Vector3.new(0, 0.6, 0)), r * 0.2, r * 2.2, hot, 1.4, clamp(r * 0.12, 1, 10), 0.5, 0, 1)
	discFx(g + Vector3.new(0, 0.1, 0), r * 0.4, r * 3, orange, 1.4, 0.5, 1)
	areaBurst(g, r * 0.8, {
		tex = TEX_SMOKE,
		color = Color3.fromRGB(120, 105, 95),
		size = { r * 0.25, r * 0.5 },
		transp = { { 0, 0.3 }, { 0.6, 0.6 }, { 1, 1 } },
		life = { 2, 3.5 },
		speed = { 6, 14 },
		drag = 1.5,
		light = 0,
		lightInf = 1,
		rotSpeed = 20,
		emit = 30,
	})
	H.crater({ pos = g, r = r * 0.6 })
	-- lampo a tutto schermo (attenuato con ReducedFlashing)
	colorFx(1.2, { Brightness = 0.6 * fs, Contrast = 0.2 * fs, TintColor = Color3.fromRGB(255, 225, 190) }, function(k)
		return (1 - k) * (1 - k)
	end)
	if localDist(g) < r * 3 then
		cameraShake(clamp(r * 0.03, 0.6, 2), 1.4)
	end
end

-- tempo fermo: schermo grigio per "time" secondi (un solo effetto, si prolunga se ripetuto)
local timeStop = { cc = nil, endAt = 0 }
H.timestop = function(d)
	local time = clamp(num(d.time, 1), 0.1, 30)
	local now = os.clock()
	local root = rootOf(d.model)
	if root and not far(root.Position) then
		sphereFx(root.Position, 2, 70, Color3.fromRGB(220, 220, 235), 0.8, 0.4, 1)
		ringFx(CFrame.new(root.Position), 1, 35, WHITE, 0.8, 1, 0.2, 0, 1)
	end
	timeStop.endAt = math.max(timeStop.endAt, now + time)
	if alive(timeStop.cc) then
		return
	end
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Name = "ArenaTimeStop"
	cc.Saturation = 0
	cc.Contrast = 0
	cc.TintColor = WHITE
	cc.Parent = Lighting
	timeStop.cc = cc
	local w = 0
	anim(60, function(_, _, dt)
		if not cc.Parent then
			return false
		end
		local left = timeStop.endAt - os.clock()
		if left > 0 then
			w = math.min(1, w + dt / 0.3)
		else
			w = w - dt / 0.4
			if w <= 0 then
				return false
			end
		end
		cc.Saturation = -0.9 * w
		cc.Contrast = 0.15 * w
		cc.TintColor = WHITE:Lerp(Color3.fromRGB(215, 222, 235), w)
	end, function()
		cc:Destroy()
		if timeStop.cc == cc then
			timeStop.cc = nil
		end
	end)
end

-- uso di un oggetto: lo script principale anima il braccio; qui solo un piccolo bagliore alla mano
-- ============================================================ cinema (mosse firma)
-- dati: { shots = { { from = Vector3, at = Vector3, t = secondi, fov = numero }, ... }, title = "TESTO", c = Color3, bars = true }
-- Arriva solo a chi ha usato l'oggetto. Senza shots mostra solo il titolo.
local cineState = { conn = nil, gui = nil, token = nil }

local function cineGui()
	local player = state.player or Players.LocalPlayer
	if not player then
		return nil
	end
	local pg = player:FindFirstChildOfClass("PlayerGui") or player:FindFirstChild("PlayerGui")
	if not pg then
		return nil
	end
	local gui = pg:FindFirstChild("ArenaIdeeCinema")
	if not gui then
		gui = Instance.new("ScreenGui")
		gui.Name = "ArenaIdeeCinema"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.DisplayOrder = 50
		local top = Instance.new("Frame")
		top.Name = "Top"
		top.BackgroundColor3 = BLACK
		top.BorderSizePixel = 0
		top.Size = UDim2.new(1, 0, 0, 0)
		top.Parent = gui
		local bottom = top:Clone()
		bottom.Name = "Bottom"
		bottom.AnchorPoint = Vector2.new(0, 1)
		bottom.Position = UDim2.new(0, 0, 1, 0)
		bottom.Parent = gui
		local title = Instance.new("TextLabel")
		title.Name = "Title"
		title.BackgroundTransparency = 1
		title.AnchorPoint = Vector2.new(0.5, 0.5)
		title.Position = UDim2.new(0.5, 0, 0.78, 0)
		title.Size = UDim2.new(0.8, 0, 0.1, 0)
		title.Font = Enum.Font.FredokaOne
		title.TextScaled = true
		title.TextColor3 = WHITE
		title.TextStrokeTransparency = 0
		title.TextTransparency = 1
		title.TextStrokeTransparency = 1
		title.Text = ""
		title.Parent = gui
		gui.Parent = pg
	end
	return gui
end

local function cineRestore(camToo)
	if cineState.conn then
		cineState.conn:Disconnect()
		cineState.conn = nil
	end
	local cam = Workspace.CurrentCamera
	if cam and camToo then
		cam.CameraType = Enum.CameraType.Custom
		cam.FieldOfView = 70
		local player = state.player or Players.LocalPlayer
		local char = player and player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			cam.CameraSubject = hum
		end
	end
	local gui = cineState.gui
	if gui then
		local top, bottom = gui:FindFirstChild("Top"), gui:FindFirstChild("Bottom")
		if top then
			top.Size = UDim2.new(1, 0, 0, 0)
		end
		if bottom then
			bottom.Size = UDim2.new(1, 0, 0, 0)
		end
	end
end

H.cine = function(d)
	local gui = cineGui()
	cineState.gui = gui
	local token = {}
	cineState.token = token
	local shots = type(d.shots) == "table" and d.shots or nil
	local valid = {}
	if shots then
		for i = 1, math.min(#shots, 6) do
			local s = shots[i]
			if type(s) == "table" and isVec(s.from) and isVec(s.at) then
				valid[#valid + 1] = { from = s.from, at = s.at, t = math.clamp(num(s.t, 1), 0.2, 2.5), fov = math.clamp(num(s.fov, 60), 20, 100), to = isVec(s.to) and s.to or nil }
			end
		end
	end
	local total = 0
	for i = 1, #valid do
		total = total + valid[i].t
	end
	total = math.min(total, 4)
	local titleTime = math.max(total, 1.6)
	local title = gui and gui:FindFirstChild("Title")
	local top = gui and gui:FindFirstChild("Top")
	local bottom = gui and gui:FindFirstChild("Bottom")
	if title then
		title.Text = type(d.title) == "string" and d.title or ""
		title.TextColor3 = typeof(d.c) == "Color3" and d.c or WHITE
	end
	local wasCam = cineState.camOn
	if cineState.conn then
		cineState.conn:Disconnect()
		cineState.conn = nil
	end
	local cam = Workspace.CurrentCamera
	local useCam = #valid > 0 and cam ~= nil
	cineState.camOn = useCam or wasCam
	if useCam then
		cam.CameraType = Enum.CameraType.Scriptable
	end
	local t = 0
	cineState.conn = RunService.RenderStepped:Connect(function(dt)
		if cineState.token ~= token then
			return
		end
		local ok = pcall(function()
			t = t + dt
			-- bande nere e titolo
			local bars = (useCam and d.bars ~= false) and math.clamp(math.min(t / 0.25, (total - t) / 0.25), 0, 1) or 0
			if top then
				top.Size = UDim2.new(1, 0, 0.11 * bars, 0)
				bottom.Size = UDim2.new(1, 0, 0.11 * bars, 0)
			end
			if title then
				local a = math.clamp(math.min(t / 0.2, (titleTime - t) / 0.3), 0, 1)
				title.TextTransparency = 1 - a
				title.TextStrokeTransparency = 1 - a
				title.Size = UDim2.new(0.8, 0, 0.1 + 0.02 * (1 - a), 0)
			end
			-- inquadrature
			if useCam then
				local acc = 0
				for i = 1, #valid do
					local s = valid[i]
					if t <= acc + s.t or i == #valid then
						local a = math.clamp((t - acc) / s.t, 0, 1)
						local e = a * a * (3 - 2 * a)
						local from = s.from
						if s.to then
							from = s.from:Lerp(s.to, e)
						end
						cam.CFrame = CFrame.lookAt(from, s.at)
						cam.FieldOfView = s.fov
						break
					end
					acc = acc + s.t
				end
			end
		end)
		if not ok or t >= math.max(total, titleTime) then
			cineState.token = nil
			if title then
				title.TextTransparency = 1
				title.TextStrokeTransparency = 1
			end
			cineRestore(cineState.camOn)
			cineState.camOn = false
		end
	end)
end

H.use = function(d)
	local m = d.model
	if not alive(m) or busy() or not m:IsA("Model") then
		return
	end
	local hand = m:FindFirstChild("RightHand") or m:FindFirstChild("Right Arm")
	if not (hand and hand:IsA("BasePart")) or far(hand.Position, 120) then
		return
	end
	local c = colr(d.c, WHITE)
	sphereFx(hand.Position, 0.6, 2, c:Lerp(WHITE, 0.4), 0.15, 0.3, 1)
end

H.wave = function(d)
	-- nessun effetto 3D: l'annuncio dell'ondata lo fa l'interfaccia
end

-- ============================================================ API

function Fx.init(opts)
	opts = opts or {}
	state.player = opts.player or Players.LocalPlayer
	state.config = opts.config
	if typeof(opts.folder) == "Instance" then
		state.folder = opts.folder
	end
	ensureFolder()
end

function Fx.play(name, data)
	local h = H[name]
	if not h then
		return
	end
	if type(data) ~= "table" then
		data = {}
	end
	local ok, err = pcall(function()
		ensureFolder()
		h(data)
	end)
	if not ok and Fx.debug then
		warn("[Fx] " .. tostring(name) .. ": " .. tostring(err))
	end
end

function Fx.damageNumber(pos, amount, color)
	local ok, err = pcall(function()
		ensureFolder()
		showNumber(pos, amount, color)
	end)
	if not ok and Fx.debug then
		warn("[Fx] damageNumber: " .. tostring(err))
	end
end

-- per i test: quante animazioni e quanti effetti attaccati sono attivi
function Fx.stats()
	return #anims, attachedCount, #numbers
end

return Fx
