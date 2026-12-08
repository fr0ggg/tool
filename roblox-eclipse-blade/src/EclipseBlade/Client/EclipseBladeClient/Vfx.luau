--[[
	Vfx: tutti gli effetti sono costruiti da codice (zero asset da caricare).
	Ogni funzione riceve "ctx" (il contesto della scena) e si ripulisce da sola.

	ctx.folder            cartella dove vivono gli effetti
	ctx.palette           colori (Config.Palette)
	ctx.textures          texture (Config.Textures)
	ctx.animate(d, f, e)  chiama f(alpha, dt) per d secondi, poi e()
	ctx.after(d, f)       chiama f dopo d secondi
	ctx.loop(f)           chiama f(dt) ogni frame finche' handle.stop non e' true
	ctx.rng               Random
	ctx.camPos()          posizione della camera
]]

local Fx = require(script.Parent.Fx)
local Shared = require(script.Parent.Shared)
local Timeline = Shared.Timeline

local Vfx = {}

local pi = math.pi
local sin = math.sin
local cos = math.cos
local rad = math.rad
local UP = Vector3.new(0, 1, 0)

local NEON = Enum.Material.Neon

---------------------------------------------------------------------
-- utilita'
---------------------------------------------------------------------

local function beam(host, a0, a1, color, width0, width1, texture)
	local b = Fx.new("Beam", {
		Attachment0 = a0,
		Attachment1 = a1,
		FaceCamera = true,
		Segments = 18,
		Width0 = width0,
		Width1 = width1,
		LightEmission = 1,
		LightInfluence = 0,
		Brightness = 3,
		Color = Fx.cs(color),
		Transparency = Fx.ns(0),
	}, host)
	if texture and texture ~= "" then
		b.Texture = texture
		b.TextureSpeed = 3
		b.TextureLength = 6
	end
	return b
end

-- punto e tangente su un arco nel piano XZ locale (0 gradi = davanti, cioe' -Z)
local function arcFrame(r, theta, dirSign)
	local s = sin(theta)
	local c = cos(theta)
	local pos = Vector3.new(r * s, 0, -r * c)
	local tangent = Vector3.new(c * dirSign, 0, s * dirSign)
	return CFrame.fromMatrix(pos, tangent, UP)
end

local function randomUnit(rng)
	local v = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1))
	if v.Magnitude < 0.05 then
		return UP
	end
	return v.Unit
end
Vfx.randomUnit = randomUnit

---------------------------------------------------------------------
-- FENDENTE A MEZZALUNA
-- o.cf      centro e orientamento: l'arco sta nel piano XZ di cf, centrato su -Z
-- o.arc     apertura in gradi          o.r0 / o.r1   raggio iniziale / finale
-- o.width   spessore massimo           o.dur         durata
-- o.color   colore del bordo (il cuore e' sempre bianco)
-- o.move    Vector3 (mondo): la mezzaluna vola via di tanto durante la sua vita
---------------------------------------------------------------------
function Vfx.crescent(ctx, o)
	local cf = o.cf
	local host = Fx.host(ctx.folder, cf)
	local half = rad(o.arc or 180) / 2
	local color = o.color or ctx.palette.Edge
	local r0 = o.r0 or 3
	local r1 = o.r1 or 6
	local width = o.width or 2

	-- lama piatta: spicchi neon sottili, larghi al centro e a punta ai lati
	local SEGMENTS = 14
	local step = (half * 2) / SEGMENTS
	local layerDefs = {
		{ color = color, width = 1.0, thick = 0.05 },
		{ color = ctx.palette.Core, width = 0.42, thick = 0.09 },
	}
	local layers = {}
	for i = 1, #layerDefs do
		local d = layerDefs[i]
		local segs = {}
		for j = 1, SEGMENTS do
			segs[j] = Fx.part(ctx.folder, "Block", Vector3.new(0.1, d.thick, 0.1), cf, d.color, NEON, 0)
		end
		layers[i] = { def = d, segs = segs }
	end

	-- filo luminoso sul bordo esterno (si vede anche quando la lama e' di taglio)
	local kFactor = (4 / 3) * math.tan(half / 4)
	local a0 = Fx.new("Attachment", nil, host)
	local a1 = Fx.new("Attachment", nil, host)
	local b0 = Fx.new("Attachment", nil, host)
	local b1 = Fx.new("Attachment", nil, host)
	local beamA = beam(host, a0, a1, ctx.palette.Core, 1, 0, ctx.textures.Slash)
	local beamB = beam(host, b0, b1, ctx.palette.Core, 1, 0, ctx.textures.Slash)

	local function place(r, w, tr)
		for i = 1, #layers do
			local l = layers[i]
			for j = 1, SEGMENTS do
				local theta = -half + (j - 0.5) * step
				local u = theta / half
				local taper = math.max(1 - u * u, 0) ^ 0.75
				local sw = math.max(w * l.def.width * taper, 0.04)
				local rr = math.max(r - sw / 2, 0.05)
				local seg = l.segs[j]
				seg.Size = Vector3.new(2 * r * math.tan(step / 2) * 1.04, l.def.thick, sw)
				seg.CFrame = cf * arcFrame(rr, theta, 1)
				seg.Transparency = tr
			end
		end
		local k = r * kFactor
		a0.CFrame = arcFrame(r, 0, 1)
		a1.CFrame = arcFrame(r, half, 1)
		b0.CFrame = arcFrame(r, 0, -1)
		b1.CFrame = arcFrame(r, -half, -1)
		local seq = Fx.ns(tr)
		local bw = math.min(w * 0.22, 0.6)
		beamA.CurveSize0 = k
		beamA.CurveSize1 = k
		beamB.CurveSize0 = k
		beamB.CurveSize1 = k
		beamA.Width0 = bw
		beamB.Width0 = bw
		beamA.Transparency = seq
		beamB.Transparency = seq
	end
	place(r0, width, 0)
	local cf0 = cf
	ctx.animate(o.dur or 0.3, function(a)
		local e = Timeline.ease("quartOut", a)
		if o.move then
			cf = cf0 + o.move * Timeline.ease("quadOut", a)
			host.CFrame = cf
		end
		local tr = 0
		if a > 0.3 then
			tr = (a - 0.3) / 0.7
		end
		place(Fx.lerp(r0, r1, e), width * (1 - a * a * 0.7), tr)
	end, function()
		host:Destroy()
		for i = 1, #layers do
			local segs = layers[i].segs
			for j = 1, #segs do
				segs[j]:Destroy()
			end
		end
	end)
	return host
end

---------------------------------------------------------------------
-- LINEA DI TAGLIO dritta da p0 a p1 (affusolata alle punte)
-- o.grow = secondi per distendersi, o.hold = secondi a piena forza, o.dur = totale
---------------------------------------------------------------------
function Vfx.line(ctx, o)
	local p0 = o.p0
	local p1 = o.p1
	local mid = (p0 + p1) / 2
	local host = Fx.host(ctx.folder, CFrame.new(mid))
	local color = o.color or ctx.palette.Core
	local aMid = Fx.new("Attachment", nil, host)
	local aMid2 = Fx.new("Attachment", nil, host)
	local a0 = Fx.new("Attachment", nil, host)
	local a1 = Fx.new("Attachment", nil, host)
	local width = o.width or 1
	local beams = {
		beam(host, aMid, a0, color, width, 0, nil),
		beam(host, aMid2, a1, color, width, 0, nil),
		beam(host, aMid, a0, ctx.palette.Core, width * 0.35, 0, nil),
		beam(host, aMid2, a1, ctx.palette.Core, width * 0.35, 0, nil),
	}
	local half0 = p0 - mid
	local half1 = p1 - mid
	local dur = o.dur or 0.4
	local grow = o.grow or 0.05
	local hold = o.hold or 0
	ctx.animate(dur, function(a)
		local t = a * dur
		local g = Fx.clamp01(t / grow)
		a0.Position = half0 * g
		a1.Position = half1 * g
		local fade = 0
		if t > grow + hold then
			fade = Fx.clamp01((t - grow - hold) / math.max(dur - grow - hold, 0.01))
		end
		local seq = Fx.ns(fade)
		for i = 1, #beams do
			local scale = 1
			if i > 2 then
				scale = 0.35
			end
			beams[i].Width0 = width * scale * (1 - fade * 0.8)
			beams[i].Transparency = seq
		end
	end, function()
		host:Destroy()
	end)
	return host
end

---------------------------------------------------------------------
-- ANELLO / ONDA D'URTO (24 segmenti al neon nel piano XZ di o.cf)
---------------------------------------------------------------------
function Vfx.ring(ctx, o)
	local n = o.segments or 24
	local color = o.color or ctx.palette.Core
	local segs = {}
	for i = 1, n do
		segs[i] = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), o.cf, color, NEON, 0)
	end
	local step = (2 * pi) / n
	local tanStep = math.tan(pi / n)
	local thickness = o.thickness or 0.7
	local height = o.height or 0.25
	local easeName = o.ease or "quartOut"
	ctx.animate(o.dur or 0.5, function(a)
		local e = Timeline.ease(easeName, a)
		local r = Fx.lerp(o.r0, o.r1, e)
		local th = math.max(thickness * (1 - a), 0.03)
		local len = math.max(2 * r * tanStep * 1.06, 0.05)
		local tr = a * a
		for i = 1, n do
			local p = segs[i]
			p.Size = Vector3.new(len, height, th)
			p.CFrame = o.cf * CFrame.Angles(0, (i - 1) * step, 0) * CFrame.new(0, 0, -r)
			p.Transparency = tr
		end
	end, function()
		for i = 1, n do
			segs[i]:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- PILASTRO DI LUCE
---------------------------------------------------------------------
function Vfx.pillar(ctx, o)
	local height = o.height or 150
	local base = o.pos
	local cf = CFrame.new(base + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, pi / 2)
	local defs = {
		{ color = ctx.palette.Core, scale = 0.45, tr = 0 },
		{ color = o.color or ctx.palette.Edge, scale = 1.0, tr = 0.35 },
		{ color = ctx.palette.Hot, scale = 1.35, tr = 0.72 },
	}
	local parts = {}
	for i = 1, #defs do
		parts[i] = Fx.part(ctx.folder, "Cylinder", Vector3.new(height, 0.1, 0.1), cf, defs[i].color, NEON, defs[i].tr)
	end
	local d = (o.radius or 4) * 2
	ctx.animate(o.dur or 0.8, function(a)
		local s
		if a < 0.1 then
			s = Timeline.ease("quartOut", a / 0.1)
		elseif a < 0.5 then
			s = 1 + 0.06 * sin(a * 60)
		else
			s = 1 - Timeline.ease("quadIn", (a - 0.5) / 0.5)
		end
		for i = 1, #parts do
			local w = math.max(d * defs[i].scale * s, 0.05)
			parts[i].Size = Vector3.new(height, w, w)
			if a > 0.5 then
				parts[i].Transparency = Fx.lerp(defs[i].tr, 1, (a - 0.5) / 0.5)
			end
		end
	end, function()
		for i = 1, #parts do
			parts[i]:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- FULMINE a zig-zag da p0 a p1 (si ridisegna a ogni sfarfallio)
---------------------------------------------------------------------
function Vfx.bolt(ctx, o)
	local n = o.segments or 10
	local color = o.color or ctx.palette.Core
	local thickness = o.thickness or 0.6
	local jitter = o.jitter or 2
	local flickers = o.flickers or 3
	local rng = ctx.rng
	local parts = {}
	for i = 1, n do
		parts[i] = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), CFrame.new(o.p0), color, NEON, 0)
	end
	local function redraw(th)
		local prev = o.p0
		local delta = o.p1 - o.p0
		for i = 1, n do
			local nextPoint
			if i == n then
				nextPoint = o.p1
			else
				local a = i / n
				nextPoint = o.p0 + delta * a + randomUnit(rng) * (jitter * sin(a * pi) + jitter * 0.25)
			end
			local len = (nextPoint - prev).Magnitude
			if len > 0.01 then
				parts[i].Size = Vector3.new(th, th, len)
				parts[i].CFrame = CFrame.lookAt((prev + nextPoint) / 2, nextPoint)
			end
			prev = nextPoint
		end
	end
	local last = -1
	ctx.animate(o.dur or 0.25, function(a)
		local idx = math.floor(a * flickers)
		local th = math.max(thickness * (1 - a * 0.8), 0.04)
		if idx ~= last then
			last = idx
			redraw(th)
		end
		for i = 1, n do
			parts[i].Transparency = a * a
		end
	end, function()
		for i = 1, n do
			parts[i]:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- PARTICELLE: esplosione singola
-- o.cf (l'asse Y di cf e' la direzione di emissione) oppure o.pos
---------------------------------------------------------------------
function Vfx.burst(ctx, o)
	local cf = o.cf or CFrame.new(o.pos)
	local host = Fx.host(ctx.folder, cf)
	local life = o.life or { 0.3, 0.6 }
	local speed = o.speed or { 10, 30 }
	local spread = o.spread or 180
	local color = o.color or ctx.palette.Core
	if typeof(color) == "Color3" then
		color = Fx.cs(color)
	end
	local size = o.size or { { 0, 1 }, { 1, 0 } }
	local emitter = Fx.new("ParticleEmitter", {
		Enabled = false,
		Texture = o.texture or ctx.textures.Spark,
		Color = color,
		Size = Fx.ns(size),
		Transparency = Fx.ns(o.transparency or { { 0, 0 }, { 0.6, 0.2 }, { 1, 1 } }),
		Lifetime = NumberRange.new(life[1], life[2]),
		Speed = NumberRange.new(speed[1], speed[2]),
		SpreadAngle = Vector2.new(spread, spread),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-(o.rotSpeed or 120), o.rotSpeed or 120),
		Acceleration = o.accel or Vector3.new(0, 0, 0),
		Drag = o.drag or 2,
		LightEmission = o.emission or 1,
		LightInfluence = 0,
		Brightness = o.brightness or 2,
		ZOffset = o.zoffset or 0,
		EmissionDirection = Enum.NormalId.Top,
	}, host)
	if o.flat then
		emitter.Orientation = Enum.ParticleOrientation.VelocityPerpendicular
	end
	emitter:Emit(o.count or 20)
	ctx.after(life[2] + 0.2, function()
		host:Destroy()
	end)
	return emitter
end

-- scintille veloci
function Vfx.sparks(ctx, pos, direction, count, color)
	local cf = CFrame.new(pos)
	local spread = 180
	if direction then
		cf = CFrame.lookAt(pos, pos + direction) * CFrame.Angles(-pi / 2, 0, 0)
		spread = 38
	end
	return Vfx.burst(ctx, {
		cf = cf,
		count = count or 30,
		color = Fx.cs(ctx.palette.Core, color or ctx.palette.Edge),
		size = { { 0, 0.55 }, { 0.3, 0.35 }, { 1, 0 } },
		life = { 0.18, 0.5 },
		speed = { 35, 95 },
		spread = spread,
		drag = 4,
		brightness = 4,
	})
end

-- polvere / fumo
function Vfx.dust(ctx, pos, count, scale, color)
	scale = scale or 1
	return Vfx.burst(ctx, {
		cf = CFrame.new(pos),
		count = count or 14,
		texture = ctx.textures.Smoke,
		color = color or Color3.fromRGB(150, 140, 160),
		size = { { 0, 1.5 * scale }, { 0.4, 4.5 * scale }, { 1, 6 * scale } },
		transparency = { { 0, 0.35 }, { 0.5, 0.6 }, { 1, 1 } },
		life = { 0.6, 1.3 },
		speed = { 4 * scale, 16 * scale },
		spread = 80,
		drag = 3,
		emission = 0,
		brightness = 1,
		rotSpeed = 40,
	})
end

-- lampo (sprite grande e brevissimo)
function Vfx.flash(ctx, pos, size, color)
	return Vfx.burst(ctx, {
		cf = CFrame.new(pos),
		count = 2,
		texture = ctx.textures.Flash,
		color = color or ctx.palette.Core,
		size = { { 0, size * 0.4 }, { 0.2, size }, { 1, size * 1.3 } },
		transparency = { { 0, 0 }, { 0.3, 0.1 }, { 1, 1 } },
		life = { 0.14, 0.22 },
		speed = { 0, 0.1 },
		spread = 180,
		brightness = 6,
		zoffset = 2,
		rotSpeed = 0,
	})
end

-- onda d'urto piatta (texture) sul piano di cf
function Vfx.shock(ctx, cf, size, color)
	return Vfx.burst(ctx, {
		cf = cf,
		count = 1,
		texture = ctx.textures.Shockwave,
		color = color or ctx.palette.Core,
		size = { { 0, size * 0.1 }, { 1, size } },
		transparency = { { 0, 0 }, { 0.5, 0.3 }, { 1, 1 } },
		life = { 0.4, 0.5 },
		speed = { 0.01, 0.02 },
		spread = 0,
		brightness = 4,
		flat = true,
		rotSpeed = 0,
	})
end

-- emettitore continuo attaccato a una parte (aura). Ritorna l'emettitore.
function Vfx.stream(ctx, part, o)
	local life = o.life or { 0.6, 1.2 }
	local speed = o.speed or { 3, 8 }
	local emitter = Fx.new("ParticleEmitter", {
		Texture = o.texture or ctx.textures.Spark,
		Color = Fx.cs(o.color or ctx.palette.Edge, o.color2 or ctx.palette.Hot),
		Size = Fx.ns(o.size or { { 0, 0.7 }, { 1, 0 } }),
		Transparency = Fx.ns({ { 0, 0.1 }, { 1, 1 } }),
		Lifetime = NumberRange.new(life[1], life[2]),
		Speed = NumberRange.new(speed[1], speed[2]),
		SpreadAngle = Vector2.new(o.spread or 25, o.spread or 25),
		Rate = o.rate or 30,
		Acceleration = o.accel or Vector3.new(0, 6, 0),
		LightEmission = 1,
		LightInfluence = 0,
		Brightness = 3,
		EmissionDirection = Enum.NormalId.Top,
	}, part)
	return emitter
end

function Vfx.stopStream(ctx, emitter, linger)
	if emitter and emitter.Parent then
		emitter.Enabled = false
		ctx.after(linger or 1.5, function()
			emitter:Destroy()
		end)
	end
end

---------------------------------------------------------------------
-- LUCE che si spegne
---------------------------------------------------------------------
function Vfx.light(ctx, pos, color, brightness, range, dur)
	local host = Fx.host(ctx.folder, CFrame.new(pos))
	local light = Fx.new("PointLight", {
		Color = color or ctx.palette.Edge,
		Brightness = brightness or 6,
		Range = range or 30,
		Shadows = false,
	}, host)
	local b0 = brightness or 6
	ctx.animate(dur or 0.4, function(a)
		light.Brightness = b0 * (1 - a) * (1 - a)
	end, function()
		host:Destroy()
	end)
end

---------------------------------------------------------------------
-- DETRITI: rocce che volano (balistica fatta a mano, niente fisica)
---------------------------------------------------------------------
function Vfx.debris(ctx, o)
	local rng = ctx.rng
	local count = o.count or 16
	local power = o.power or 40
	local groundY = o.pos.Y
	local rocks = {}
	for i = 1, count do
		local s = rng:NextNumber(0.5, 1.9) * (o.scale or 1)
		local shape = "Block"
		if i % 3 == 0 then
			shape = "Wedge"
		end
		local ang = rng:NextNumber(0, 2 * pi)
		local out = rng:NextNumber(0.25, 1)
		local p = Fx.part(
			ctx.folder,
			shape,
			Vector3.new(s, s * rng:NextNumber(0.5, 1), s * rng:NextNumber(0.7, 1.3)),
			CFrame.new(o.pos),
			o.color or Color3.fromRGB(90, 85, 100),
			o.material or Enum.Material.Slate,
			0
		)
		rocks[i] = {
			part = p,
			size = p.Size,
			pos = o.pos + Vector3.new(cos(ang), 0, sin(ang)) * rng:NextNumber(0.5, 3),
			vel = Vector3.new(cos(ang) * out * power * 0.55, rng:NextNumber(0.5, 1) * power, sin(ang) * out * power * 0.55),
			axis = randomUnit(rng),
			spin = rng:NextNumber(4, 14),
			angle = rng:NextNumber(0, 6),
			rest = false,
		}
	end
	local gravity = Vector3.new(0, -130, 0)
	local dur = o.dur or 1.6
	ctx.animate(dur, function(a, dt)
		for i = 1, count do
			local r = rocks[i]
			if not r.rest then
				r.vel = r.vel + gravity * dt
				r.pos = r.pos + r.vel * dt
				r.angle = r.angle + r.spin * dt
				if r.pos.Y < groundY + 0.3 and r.vel.Y < 0 then
					r.pos = Vector3.new(r.pos.X, groundY + 0.3, r.pos.Z)
					r.rest = true
				end
				r.part.CFrame = CFrame.new(r.pos) * CFrame.fromAxisAngle(r.axis, r.angle)
			end
			if a > 0.7 then
				local k = 1 - (a - 0.7) / 0.3
				r.part.Size = r.size * math.max(k, 0.02)
			end
		end
	end, function()
		for i = 1, count do
			rocks[i].part:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- CRATERE: lastre di roccia che si sollevano a corona. Resta fino a fine scena.
---------------------------------------------------------------------
function Vfx.crater(ctx, o)
	local rng = ctx.rng
	local count = o.count or 14
	local radius = o.radius or 7
	local slabs = {}
	for i = 1, count do
		local ang = (i / count) * 2 * pi + rng:NextNumber(-0.15, 0.15)
		local w = rng:NextNumber(2.2, 3.8)
		local h = rng:NextNumber(0.7, 1.5)
		local len = rng:NextNumber(3, 5.5)
		local r = radius * rng:NextNumber(0.8, 1.1)
		local tilt = rad(rng:NextNumber(24, 48))
		local base = CFrame.new(o.pos) * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -r)
		local p = Fx.part(
			ctx.folder,
			"Block",
			Vector3.new(w, h, len),
			base,
			o.color or Color3.fromRGB(80, 76, 92),
			o.material or Enum.Material.Slate,
			0
		)
		slabs[i] = { part = p, base = base, tilt = tilt, roll = rad(rng:NextNumber(-14, 14)) }
	end
	-- fondo scuro del cratere
	local scorch = Fx.part(
		ctx.folder,
		"Cylinder",
		Vector3.new(0.12, radius * 1.7, radius * 1.7),
		CFrame.new(o.pos + Vector3.new(0, 0.07, 0)) * CFrame.Angles(0, 0, pi / 2),
		ctx.palette.Dark,
		Enum.Material.Slate,
		0.15
	)
	ctx.animate(0.16, function(a)
		local e = Timeline.ease("backOut", a)
		for i = 1, count do
			local s = slabs[i]
			-- l'asse X locale punta lungo la circonferenza: inclinando su X la lastra si alza verso l'esterno
			s.part.CFrame = s.base * CFrame.new(0, -1.2 + 1.5 * e, 0) * CFrame.Angles(-s.tilt * e, 0, s.roll)
		end
	end, nil)
	return { slabs = slabs, scorch = scorch }
end

---------------------------------------------------------------------
-- IMMAGINE RESIDUA di un personaggio (copia al neon che svanisce)
---------------------------------------------------------------------
function Vfx.afterimage(ctx, character, color, dur)
	if not character or not character.Parent then
		return
	end
	local ghosts = {}
	local list = character:GetDescendants()
	for i = 1, #list do
		local d = list[i]
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency < 0.95 then
			local g = d:Clone()
			g:ClearAllChildren()
			g.Anchored = true
			g.CanCollide = false
			g.CanQuery = false
			g.CanTouch = false
			g.CastShadow = false
			g.Material = NEON
			g.Color = color or ctx.palette.Edge
			g.Transparency = 0.35
			g.CFrame = d.CFrame
			g.Parent = ctx.folder
			ghosts[#ghosts + 1] = g
		end
	end
	ctx.animate(dur or 0.3, function(a)
		local tr = 0.35 + 0.65 * a
		for i = 1, #ghosts do
			ghosts[i].Transparency = tr
		end
	end, function()
		for i = 1, #ghosts do
			ghosts[i]:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- BAGLIORE A STELLA (il "ting" sulla lama)
---------------------------------------------------------------------
function Vfx.glint(ctx, pos, size, dur, color)
	local face = CFrame.lookAt(pos, ctx.camPos())
	local bars = {}
	local angles = { 0, 90, 45, -45 }
	local scales = { 1, 0.8, 0.4, 0.4 }
	for i = 1, #angles do
		bars[i] = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), face, color or ctx.palette.Core, NEON, 0)
	end
	ctx.animate(dur or 0.3, function(a)
		local s
		if a < 0.25 then
			s = Timeline.ease("quartOut", a / 0.25)
		else
			s = 1 - (a - 0.25) / 0.75
		end
		for i = 1, #bars do
			local len = math.max(size * scales[i] * s, 0.05)
			bars[i].Size = Vector3.new(len, math.max(0.16 * s * scales[i], 0.02), 0.05)
			bars[i].CFrame = face * CFrame.Angles(0, 0, rad(angles[i] + a * 40))
		end
	end, function()
		for i = 1, #bars do
			bars[i]:Destroy()
		end
	end)
	Vfx.light(ctx, pos, color or ctx.palette.Core, 5, 18, dur or 0.3)
end

---------------------------------------------------------------------
-- CONVERGENZA: strisce di energia che volano verso un punto
-- o.getPos = funzione che ritorna il centro (cosi' segue la spada)
---------------------------------------------------------------------
function Vfx.converge(ctx, o)
	local rng = ctx.rng
	local count = o.count or 20
	local radius = o.radius or 8
	local dur = o.dur or 0.6
	local streaks = {}
	for i = 1, count do
		local dir = randomUnit(rng)
		if o.flatten then
			dir = Vector3.new(dir.X, math.abs(dir.Y) * 0.35, dir.Z).Unit
		end
		local color = ctx.palette.Edge
		if i % 3 == 0 then
			color = ctx.palette.Core
		elseif i % 3 == 1 then
			color = ctx.palette.Hot
		end
		streaks[i] = {
			part = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), CFrame.new(o.getPos()), o.color or color, NEON, 1),
			dir = dir,
			start = rng:NextNumber(0, 0.6),
			span = rng:NextNumber(0.25, 0.4),
			len = rng:NextNumber(1.5, 4),
			dist = radius * rng:NextNumber(0.7, 1.2),
		}
	end
	ctx.animate(dur, function(a)
		local center = o.getPos()
		for i = 1, count do
			local s = streaks[i]
			local x = (a - s.start) / s.span
			if x <= 0 or x >= 1 then
				s.part.Transparency = 1
			else
				local e = x * x
				local d = s.dist * (1 - e)
				local len = s.len * (1 - e * 0.7)
				local p = center + s.dir * (d + len / 2)
				s.part.Size = Vector3.new(0.12, 0.12, len)
				s.part.CFrame = CFrame.lookAt(p, center)
				s.part.Transparency = 0.1
			end
		end
	end, function()
		for i = 1, count do
			streaks[i].part:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- ECLISSI: disco nero + corona + raggi, sempre rivolta alla camera
---------------------------------------------------------------------
function Vfx.eclipse(ctx, o)
	local pos = o.pos
	local radius = o.radius or 11
	local rng = ctx.rng
	local disc = Fx.part(ctx.folder, "Ball", Vector3.new(1, 1, 1), CFrame.new(pos), Color3.new(0, 0, 0), Enum.Material.SmoothPlastic, 0)
	local corona = Fx.part(ctx.folder, "Cylinder", Vector3.new(0.3, 1, 1), CFrame.new(pos), ctx.palette.Core, NEON, 0)
	local halo = Fx.part(ctx.folder, "Cylinder", Vector3.new(0.2, 1, 1), CFrame.new(pos), ctx.palette.Edge, NEON, 0.55)
	local rays = {}
	for i = 1, 12 do
		rays[i] = {
			part = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), CFrame.new(pos), ctx.palette.Core, NEON, 0.2),
			angle = (i / 12) * 2 * pi + rng:NextNumber(-0.1, 0.1),
			len = rng:NextNumber(0.5, 1.5),
			phase = rng:NextNumber(0, 6),
		}
	end
	local light = Fx.new("PointLight", { Color = ctx.palette.Edge, Brightness = 2, Range = 60, Shadows = false }, disc)
	local state = { grow = 0, time = 0, shatter = -1, spin = 0.25 }
	local handle
	handle = ctx.loop(function(dt)
		state.time = state.time + dt
		state.grow = math.min(state.grow + dt / 0.9, 1)
		local g = Timeline.ease("quartOut", state.grow)
		local r = radius * g
		local fade = 0
		if state.shatter >= 0 then
			state.shatter = state.shatter + dt / 0.35
			fade = math.min(state.shatter, 1)
			r = r * (1 + fade * 0.9)
		end
		local face = CFrame.lookAt(pos, ctx.camPos())
		local d = math.max(r * 2, 0.1)
		disc.Size = Vector3.new(d, d, d)
		disc.CFrame = face
		disc.Transparency = fade
		local flat = face * CFrame.Angles(0, pi / 2, 0)
		local pulse = 1 + 0.03 * sin(state.time * 9)
		corona.Size = Vector3.new(0.3, d * 1.16 * pulse, d * 1.16 * pulse)
		corona.CFrame = flat
		corona.Transparency = fade
		halo.Size = Vector3.new(0.2, d * 1.6 * pulse, d * 1.6 * pulse)
		halo.CFrame = flat + face.LookVector * -0.4
		halo.Transparency = 0.55 + 0.45 * fade
		light.Brightness = 2 * (1 - fade)
		for i = 1, #rays do
			local ray = rays[i]
			local len = math.max(r * ray.len * (0.8 + 0.3 * sin(state.time * 5 + ray.phase)), 0.05)
			ray.part.Size = Vector3.new(math.max(0.3 * g, 0.03), len, 0.15)
			ray.part.CFrame = face * CFrame.Angles(0, 0, ray.angle + state.time * state.spin) * CFrame.new(0, r * 1.2 + len / 2, 0.3)
			ray.part.Transparency = 0.2 + 0.8 * fade
		end
		if fade >= 1 then
			handle.stop = true
			disc:Destroy()
			corona:Destroy()
			halo:Destroy()
			for i = 1, #rays do
				rays[i].part:Destroy()
			end
		end
	end)
	local api = {}
	function api.shatter()
		if state.shatter < 0 then
			state.shatter = 0
		end
	end
	function api.setSpin(v)
		state.spin = v
	end
	return api
end

---------------------------------------------------------------------
-- SPINE / CRISTALLI che spuntano da terra, restano e rientrano
-- o.pos (a terra)   o.count   o.radius (anello; 0 = mucchio)
-- o.line = Vector3 (mondo): in fila da pos lungo quel vettore (radius = quanto sbandano di lato)
-- o.height = {min, max}   o.width   o.lean (gradi verso l'esterno)   o.shape = "Wedge" | "Block"
-- o.color, o.material, o.transparency   o.rise, o.hold, o.fall (secondi)   o.stagger (ritardo tra una e l'altra)
---------------------------------------------------------------------
function Vfx.spikes(ctx, o)
	local rng = ctx.rng
	local count = o.count or 8
	local height = o.height or { 3, 6 }
	local color = o.color or ctx.palette.Edge
	local material = o.material or NEON
	local tr = o.transparency or 0
	local stagger = o.stagger or 0
	local list = {}
	for i = 1, count do
		local base
		if o.line then
			local dir = o.line.Unit
			local perp = Vector3.new(-dir.Z, 0, dir.X)
			local p = o.pos + o.line * ((i - 0.5) / count) + perp * (rng:NextNumber(-1, 1) * (o.radius or 0.6))
			base = CFrame.new(p) * CFrame.Angles(0, rng:NextNumber(0, 2 * pi), 0)
		else
			local ang = (i / count) * 2 * pi + rng:NextNumber(-0.25, 0.25)
			base = CFrame.new(o.pos) * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -(o.radius or 0) * rng:NextNumber(0.75, 1.15))
		end
		local lean = rad((o.lean or 18) * rng:NextNumber(0.4, 1.3))
		local w = (o.width or 1.2) * rng:NextNumber(0.7, 1.3)
		list[i] = {
			part = Fx.part(ctx.folder, o.shape or "Wedge", Vector3.new(w, 0.1, w), base, color, material, 1),
			base = base * CFrame.Angles(-lean, 0, 0),
			h = rng:NextNumber(height[1], height[2]),
			w = w,
			delay = (i - 1) * stagger,
		}
	end
	local rise = o.rise or 0.12
	local hold = o.hold or 0.8
	local fall = o.fall or 0.35
	local total = rise + hold + fall + (count - 1) * stagger
	ctx.animate(total, function(a)
		local t = a * total
		for i = 1, count do
			local s = list[i]
			local lt = t - s.delay
			local g = 0
			if lt > 0 then
				if lt < rise then
					g = Timeline.ease("backOut", lt / rise)
				elseif lt < rise + hold then
					g = 1
				else
					g = 1 - Timeline.ease("quadIn", math.min((lt - rise - hold) / fall, 1))
				end
			end
			if g <= 0.01 then
				s.part.Transparency = 1
			else
				local hh = math.max(s.h * g, 0.05)
				local ww = s.w * (0.45 + 0.55 * math.min(g, 1))
				s.part.Size = Vector3.new(ww, hh, ww)
				s.part.CFrame = s.base * CFrame.new(0, hh / 2 - 0.25, 0)
				s.part.Transparency = tr
			end
		end
	end, function()
		for i = 1, count do
			list[i].part:Destroy()
		end
	end)
	return list
end

---------------------------------------------------------------------
-- SCIAME di schegge / petali / piume / braci: piccole parti con balistica e svolazzo
-- o.pos   o.count   o.size = {min, max}   o.thin (0.1 = lamina, 1 = cubetto)
-- o.color oppure o.colors = { Color3, ... }   o.material
-- o.power (velocita' iniziale)   o.dir (Vector3 mondo, opzionale) + o.cone (0 = tutte in dir, 1 = sfera)
-- o.up (spinta in su)   o.gravity   o.drag   o.flutter (svolazzo)   o.spread (raggio di partenza)   o.dur
-- o.ground = false per non fermarle a terra
---------------------------------------------------------------------
function Vfx.shards(ctx, o)
	local rng = ctx.rng
	local count = o.count or 24
	local size = o.size or { 0.25, 0.6 }
	local thin = o.thin or 0.15
	local power = o.power or 30
	local cone = o.cone or 1
	local colors = o.colors
	local groundY = ctx.groundY + 0.1
	local list = {}
	for i = 1, count do
		local s = rng:NextNumber(size[1], size[2])
		local dir = randomUnit(rng)
		if o.dir then
			dir = (o.dir.Unit + dir * cone)
			if dir.Magnitude < 0.05 then
				dir = o.dir.Unit
			else
				dir = dir.Unit
			end
		end
		local color = o.color or ctx.palette.Edge
		if colors then
			color = colors[(i % #colors) + 1]
		end
		local start = o.pos + randomUnit(rng) * (rng:NextNumber(0, 1) * (o.spread or 0.5))
		list[i] = {
			part = Fx.part(ctx.folder, "Block", Vector3.new(s, s * thin, s * rng:NextNumber(0.6, 1.4)), CFrame.new(start), color, o.material or NEON, o.transparency or 0),
			size = Vector3.new(s, s * thin, s),
			pos = start,
			vel = dir * (power * rng:NextNumber(0.35, 1)) + Vector3.new(0, (o.up or 0) * rng:NextNumber(0.5, 1), 0),
			axis = randomUnit(rng),
			spin = rng:NextNumber(3, 12),
			angle = rng:NextNumber(0, 6),
			phase = rng:NextNumber(0, 6),
			rest = false,
		}
		list[i].size = list[i].part.Size
	end
	local gravity = Vector3.new(0, -(o.gravity or 40), 0)
	local drag = o.drag or 1.5
	local flutter = o.flutter or 0
	local dur = o.dur or 1.4
	local stopAtGround = o.ground ~= false
	local time = 0
	ctx.animate(dur, function(a, dt)
		time = time + dt
		local keep = math.max(1 - drag * dt, 0)
		for i = 1, count do
			local r = list[i]
			if not r.rest then
				r.vel = (r.vel + gravity * dt) * keep
				r.pos = r.pos + r.vel * dt
				if flutter > 0 then
					r.pos = r.pos + Vector3.new(sin(time * 5 + r.phase), 0, cos(time * 4.3 + r.phase)) * (flutter * dt)
				end
				r.angle = r.angle + r.spin * dt
				if stopAtGround and r.pos.Y < groundY and r.vel.Y < 0 then
					r.pos = Vector3.new(r.pos.X, groundY, r.pos.Z)
					r.rest = true
				end
				r.part.CFrame = CFrame.new(r.pos) * CFrame.fromAxisAngle(r.axis, r.angle)
			end
			if a > 0.7 then
				r.part.Size = r.size * math.max(1 - (a - 0.7) / 0.3, 0.02)
			end
		end
	end, function()
		for i = 1, count do
			list[i].part:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- SFERA che cresce / implode (esplosione, buco nero, cupola)
-- o.pos oppure o.getPos()   o.r0, o.r1   o.dur   o.color   o.material   o.tr0, o.tr1   o.ease   o.core (nucleo bianco)
---------------------------------------------------------------------
function Vfx.orb(ctx, o)
	local function where()
		if o.getPos then
			return o.getPos()
		end
		return o.pos
	end
	local ball = Fx.part(ctx.folder, "Ball", Vector3.new(0.2, 0.2, 0.2), CFrame.new(where()), o.color or ctx.palette.Edge, o.material or NEON, o.tr0 or 0)
	local core = nil
	if o.core then
		core = Fx.part(ctx.folder, "Ball", Vector3.new(0.1, 0.1, 0.1), CFrame.new(where()), ctx.palette.Core, NEON, 0)
	end
	local tr0 = o.tr0 or 0
	local tr1 = o.tr1 or 1
	local easeName = o.ease or "quartOut"
	ctx.animate(o.dur or 0.5, function(a)
		local e = Timeline.ease(easeName, a)
		local d = math.max(Fx.lerp(o.r0 or 1, o.r1 or 8, e) * 2, 0.05)
		local cf = CFrame.new(where())
		ball.Size = Vector3.new(d, d, d)
		ball.CFrame = cf
		ball.Transparency = Fx.lerp(tr0, tr1, a * a)
		if core then
			local dc = math.max(d * 0.55 * (1 - a), 0.05)
			core.Size = Vector3.new(dc, dc, dc)
			core.CFrame = cf
			core.Transparency = a
		end
	end, function()
		ball:Destroy()
		if core then
			core:Destroy()
		end
	end)
	return ball
end

---------------------------------------------------------------------
-- TORNADO: nastri a elica che girano e salgono
-- o.pos (base) oppure o.getPos()   o.height   o.r0 (raggio in basso)   o.r1 (in alto)   o.dur
-- o.color, o.color2   o.strands (3)   o.turns (2)   o.spin (rad/s)   o.width
---------------------------------------------------------------------
function Vfx.tornado(ctx, o)
	local strands = o.strands or 3
	local segs = o.segments or 14
	local height = o.height or 20
	local r0 = o.r0 or 2
	local r1 = o.r1 or 7
	local turns = o.turns or 2
	local spin = o.spin or 14
	local width = o.width or 0.9
	local parts = {}
	for i = 1, strands do
		parts[i] = {}
		local color = o.color or ctx.palette.Edge
		if i % 2 == 0 then
			color = o.color2 or ctx.palette.Core
		end
		for j = 1, segs do
			parts[i][j] = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), CFrame.new(o.pos or o.getPos()), color, NEON, 1)
		end
	end
	local time = 0
	local function pointAt(base, i, u, grow)
		local ang = (i / strands) * 2 * pi + u * turns * 2 * pi + time * spin
		local r = Fx.lerp(r0, r1, u) * (0.3 + 0.7 * grow)
		return base + Vector3.new(cos(ang) * r, u * height * grow, sin(ang) * r)
	end
	ctx.animate(o.dur or 1.2, function(a, dt)
		time = time + dt
		local grow = Timeline.ease("quartOut", math.min(a / 0.25, 1))
		local fade = 0
		if a > 0.7 then
			fade = (a - 0.7) / 0.3
		end
		local base = o.pos
		if o.getPos then
			base = o.getPos()
		end
		for i = 1, strands do
			for j = 1, segs do
				local p0 = pointAt(base, i, (j - 1) / segs, grow)
				local p1 = pointAt(base, i, j / segs, grow)
				local len = (p1 - p0).Magnitude
				local part = parts[i][j]
				if len > 0.02 then
					part.Size = Vector3.new(width * (1 - fade * 0.7), 0.12, len * 1.08)
					part.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
				end
				part.Transparency = 0.15 + 0.85 * fade
			end
		end
	end, function()
		for i = 1, strands do
			for j = 1, segs do
				parts[i][j]:Destroy()
			end
		end
	end)
end

---------------------------------------------------------------------
-- SPADA DI LUCE (per piogge di lame, lame evocate...). La punta guarda verso -Z del CFrame.
-- o.length, o.width, o.color.  Ritorna { set(cf, alpha), destroy() }
---------------------------------------------------------------------
function Vfx.spectralSword(ctx, o)
	local length = o.length or 6
	local width = o.width or 0.7
	local color = o.color or ctx.palette.Edge
	local cf0 = o.cf or CFrame.new(0, -500, 0)
	local bladeLen = length * 0.62
	local tipLen = length * 0.16
	local gripLen = length * 0.22
	local defs = {
		{ Fx.part(ctx.folder, "Block", Vector3.new(0.14, width, bladeLen), cf0, color, NEON, 1), CFrame.new(0, 0, -(gripLen + bladeLen / 2)), 0.15 },
		{ Fx.part(ctx.folder, "Block", Vector3.new(0.2, width * 0.3, bladeLen * 0.9), cf0, ctx.palette.Core, NEON, 1), CFrame.new(0, 0, -(gripLen + bladeLen / 2)), 0 },
		{ Fx.part(ctx.folder, "Wedge", Vector3.new(0.14, width / 2, tipLen), cf0, color, NEON, 1), CFrame.new(0, width / 4, -(gripLen + bladeLen + tipLen / 2)), 0.15 },
		{ Fx.part(ctx.folder, "Wedge", Vector3.new(0.14, width / 2, tipLen), cf0, color, NEON, 1), CFrame.new(0, -width / 4, -(gripLen + bladeLen + tipLen / 2)) * CFrame.Angles(0, 0, pi), 0.15 },
		{ Fx.part(ctx.folder, "Block", Vector3.new(0.2, width * 2.2, 0.22), cf0, ctx.palette.Core, NEON, 1), CFrame.new(0, 0, -gripLen), 0 },
		{ Fx.part(ctx.folder, "Block", Vector3.new(0.16, 0.2, gripLen), cf0, color, NEON, 1), CFrame.new(0, 0, -gripLen / 2), 0.3 },
	}
	local api = { length = length }
	function api.set(cf, alpha)
		for i = 1, #defs do
			local d = defs[i]
			d[1].CFrame = cf * d[2]
			d[1].Transparency = 1 - (1 - d[3]) * (alpha or 1)
		end
	end
	function api.destroy()
		for i = 1, #defs do
			defs[i][1]:Destroy()
		end
	end
	return api
end

---------------------------------------------------------------------
-- RAGGIO dritto da p0 a p1 (cannonata di luce). o.radius, o.dur, o.color, o.grow (secondi per allungarsi)
---------------------------------------------------------------------
function Vfx.ray(ctx, o)
	local p0 = o.p0
	local delta = o.p1 - o.p0
	local length = delta.Magnitude
	if length < 0.05 then
		return
	end
	local dirCF = CFrame.lookAt(p0, o.p1) * CFrame.Angles(0, pi / 2, 0)
	local defs = {
		{ color = ctx.palette.Core, scale = 0.5, tr = 0 },
		{ color = o.color or ctx.palette.Edge, scale = 1.0, tr = 0.3 },
		{ color = ctx.palette.Hot, scale = 1.4, tr = 0.7 },
	}
	local parts = {}
	for i = 1, #defs do
		parts[i] = Fx.part(ctx.folder, "Cylinder", Vector3.new(0.1, 0.1, 0.1), dirCF, defs[i].color, NEON, defs[i].tr)
	end
	local d = (o.radius or 1.5) * 2
	local grow = o.grow or 0.06
	local dur = o.dur or 0.5
	ctx.animate(dur, function(a)
		local t = a * dur
		local g = Fx.clamp01(t / grow)
		local s = 1
		if a > 0.4 then
			s = 1 - Timeline.ease("quadIn", (a - 0.4) / 0.6)
		end
		local len = math.max(length * g, 0.1)
		local cf = (dirCF - dirCF.Position) + (p0 + delta.Unit * (len / 2))
		for i = 1, #parts do
			local w = math.max(d * defs[i].scale * s * (1 + 0.05 * sin(a * 70)), 0.05)
			parts[i].Size = Vector3.new(len, w, w)
			parts[i].CFrame = cf
			if a > 0.4 then
				parts[i].Transparency = Fx.lerp(defs[i].tr, 1, (a - 0.4) / 0.6)
			end
		end
	end, function()
		for i = 1, #parts do
			parts[i]:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- SIGILLO: cerchio magico (due anelli + stella) nel piano XZ di o.cf, che ruota
-- o.cf, o.radius, o.dur, o.color, o.points (punte della stella), o.spin (rad/s), o.thickness
---------------------------------------------------------------------
function Vfx.sigil(ctx, o)
	local radius = o.radius or 8
	local color = o.color or ctx.palette.Edge
	local thickness = o.thickness or 0.22
	local points = o.points or 5
	local spin = o.spin or 1.2
	local pieces = {}
	local function add(len, th, local0, c)
		pieces[#pieces + 1] = {
			part = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), o.cf, c or color, NEON, 1),
			len = len, th = th, cf = local0,
		}
	end
	local function ringOf(r, n, th, c)
		local step = (2 * pi) / n
		local len = 2 * r * math.tan(pi / n) * 1.05
		for i = 1, n do
			add(len, th, CFrame.Angles(0, (i - 1) * step, 0) * CFrame.new(0, 0, -r), c)
		end
	end
	ringOf(1, 22, thickness)
	ringOf(0.9, 22, thickness * 0.45, ctx.palette.Core)
	ringOf(0.55, 14, thickness * 0.7)
	-- stella: ogni punta e' unita alla seconda successiva
	for i = 1, points do
		local a0 = (i / points) * 2 * pi
		local a1 = ((i + 2) / points) * 2 * pi
		local p0 = Vector3.new(sin(a0), 0, -cos(a0)) * 0.9
		local p1 = Vector3.new(sin(a1), 0, -cos(a1)) * 0.9
		local len = (p1 - p0).Magnitude
		if len > 0.01 then
			add(len, thickness * 0.6, CFrame.lookAt((p0 + p1) / 2, p1, UP) * CFrame.Angles(0, pi / 2, 0), ctx.palette.Core)
		end
	end
	local dur = o.dur or 1.5
	local time = 0
	ctx.animate(dur, function(a, dt)
		time = time + dt
		local t = a * dur
		local g = Timeline.ease("quartOut", Fx.clamp01(t / 0.25))
		local fade = Fx.clamp01((t - (dur - 0.3)) / 0.3)
		local r = radius * g
		local base = o.cf * CFrame.Angles(0, time * spin, 0)
		for i = 1, #pieces do
			local p = pieces[i]
			local l = p.cf
			p.part.Size = Vector3.new(math.max(p.len * r, 0.05), 0.08, math.max(p.th * (1 - fade * 0.6), 0.03))
			p.part.CFrame = base * ((l - l.Position) + l.Position * r)
			p.part.Transparency = fade
		end
	end, function()
		for i = 1, #pieces do
			pieces[i].part:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- CREPE DI LUCE sul terreno, a raggiera da o.pos (restano per o.dur)
-- o.pos, o.count, o.reach = {min, max}, o.color, o.width, o.dur
---------------------------------------------------------------------
function Vfx.cracks(ctx, o)
	local rng = ctx.rng
	local count = o.count or 7
	local reach = o.reach or { 8, 14 }
	local width = o.width or 0.35
	local parts = {}
	for i = 1, count do
		local ang = (i / count) * 2 * pi + rng:NextNumber(-0.3, 0.3)
		local total = rng:NextNumber(reach[1], reach[2])
		local prev = o.pos + Vector3.new(0, 0.12, 0)
		local pieces = 4
		for j = 1, pieces do
			local bend = ang + rng:NextNumber(-0.5, 0.5)
			local nextPoint = prev + Vector3.new(cos(bend), 0, sin(bend)) * (total / pieces)
			local len = (nextPoint - prev).Magnitude
			local p = Fx.part(ctx.folder, "Block", Vector3.new(width * (1 - (j - 1) / pieces * 0.7), 0.1, len * 1.05), CFrame.lookAt((prev + nextPoint) / 2, nextPoint), o.color or ctx.palette.Edge, NEON, 0)
			parts[#parts + 1] = { part = p, order = j / pieces, size = p.Size }
			prev = nextPoint
		end
	end
	local dur = o.dur or 1.2
	ctx.animate(dur, function(a)
		local t = a * dur
		local fade = Fx.clamp01((t - (dur - 0.4)) / 0.4)
		for i = 1, #parts do
			local p = parts[i]
			-- la crepa corre verso l'esterno
			local shown = Fx.clamp01((t / 0.15 - p.order) * 4 + 1)
			if shown <= 0 then
				p.part.Transparency = 1
			else
				p.part.Transparency = fade
				p.part.Size = Vector3.new(math.max(p.size.X * (1 - fade * 0.8), 0.03), 0.1, p.size.Z)
			end
		end
	end, function()
		for i = 1, #parts do
			parts[i].part:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- PIOGGIA di strisce di luce che cadono dentro un cerchio
-- o.center (a terra), o.radius, o.count, o.height, o.dur (quanto dura la pioggia), o.fall (tempo di caduta)
-- o.len, o.width, o.color, o.tilt (Vector3: da dove arrivano, es. inclinata), o.onLand(pos)
---------------------------------------------------------------------
function Vfx.rain(ctx, o)
	local rng = ctx.rng
	local count = o.count or 20
	local dur = o.dur or 1
	local fall = o.fall or 0.18
	local height = o.height or 40
	local from = (o.tilt or Vector3.new(0, 1, 0)).Unit * height
	local drops = {}
	for i = 1, count do
		local ang = rng:NextNumber(0, 2 * pi)
		local r = math.sqrt(rng:NextNumber(0, 1)) * (o.radius or 10)
		local land = o.center + Vector3.new(cos(ang) * r, 0, sin(ang) * r)
		local color = o.color or ctx.palette.Edge
		if i % 3 == 0 then
			color = ctx.palette.Core
		end
		drops[i] = {
			part = Fx.part(ctx.folder, "Block", Vector3.new(o.width or 0.3, o.width or 0.3, o.len or 7), CFrame.new(land + from), color, NEON, 1),
			land = land,
			start = (i - 1) / count * dur,
			done = false,
		}
	end
	local total = dur + fall + 0.05
	ctx.animate(total, function(a)
		local t = a * total
		for i = 1, count do
			local d = drops[i]
			local x = (t - d.start) / fall
			if x <= 0 or d.done then
				d.part.Transparency = 1
			elseif x >= 1 then
				d.done = true
				d.part.Transparency = 1
				if o.onLand then
					o.onLand(d.land)
				end
			else
				local p = d.land + from * (1 - x)
				d.part.CFrame = CFrame.lookAt(p, d.land)
				d.part.Transparency = 0.05
			end
		end
	end, function()
		for i = 1, count do
			drops[i].part:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- LASTRA piatta (squarcio, specchio, lastra di ghiaccio...). Ritorna la parte.
-- o.cf, o.size (Vector3), o.color, o.material, o.dur, o.tr0, o.tr1, o.open (secondi per aprirsi lungo X)
---------------------------------------------------------------------
function Vfx.panel(ctx, o)
	local size = o.size or Vector3.new(4, 8, 0.1)
	local part = Fx.part(ctx.folder, "Block", Vector3.new(0.05, size.Y, size.Z), o.cf, o.color or ctx.palette.Dark, o.material or NEON, o.tr0 or 0)
	local open = o.open or 0.1
	local dur = o.dur or 1
	local tr0 = o.tr0 or 0
	local tr1 = o.tr1 or 1
	ctx.animate(dur, function(a)
		local t = a * dur
		local g = Timeline.ease("quartOut", Fx.clamp01(t / open))
		part.Size = Vector3.new(math.max(size.X * g, 0.05), size.Y, size.Z)
		local fade = Fx.clamp01((t - dur * 0.7) / (dur * 0.3))
		part.Transparency = Fx.lerp(tr0, tr1, fade)
	end, function()
		part:Destroy()
	end)
	return part
end

return Vfx
