--[[
	SCENA: "Lama Stellare" - cosa succede a ogni evento della mossa.
	Ogni funzione corrisponde a un "name" negli Events di Shared/Moves/Stellare.
	(gli eventi comuni a tutte le mosse stanno in Director)

	Effetti fatti qui e solo qui: il cielo stellato, le stelle-cometa, la costellazione
	che resta appesa in aria (nodi + linee) e che poi collassa, le meteore grandi.
]]

local Client = script.Parent.Parent
local Fx = require(Client.Fx)
local Vfx = require(Client.Vfx)
local K = require(Client.SceneKit)

local Scene = {}

local pi = math.pi
local rad = math.rad
local sin = math.sin
local cos = math.cos
local NEON = Enum.Material.Neon
local UP = Vector3.new(0, 1, 0)
local flatRing = K.flatRing
local feetOf = K.feetOf
local swordTip = K.swordTip
local swordMid = K.swordMid

-- Gli effetti 3D grossi di un colpo ("bloom") non partono insieme agli impact frame, che li
-- coprirebbero: partono con un evento messo un attimo dopo, cioe' appena finisce l'hitstop.
-- Se pero' gli impact frame sono spenti dalle impostazioni, partono subito.
local Bloom = {}

local function framesOn(ctx)
	return ctx.config == nil or ctx.config.ImpactFrames ~= false
end

local function stagePoint(ctx, p)
	return ctx.point(p[1], p[2], p[3])
end

local function handPos(ctx)
	local hand = ctx.rigA.rightHand()
	if hand then
		return hand.Position
	end
	return ctx.rigA.center()
end

-- CFrame in "pos" rivolto alla camera (per i bagliori piatti)
local function facing(ctx, pos)
	local cam = ctx.camPos()
	if (cam - pos).Magnitude < 0.1 then
		return CFrame.new(pos)
	end
	return CFrame.lookAt(pos, cam)
end

---------------------------------------------------------------------
-- STELLA: pallina bianca + croce d'oro sempre rivolta alla camera
---------------------------------------------------------------------
local function makeStar(ctx, pos, size, color)
	local star = { pos = pos }
	local ball = Fx.part(ctx.folder, "Ball", Vector3.new(size, size, size), CFrame.new(pos), ctx.palette.Core, NEON, 0)
	local barV = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), CFrame.new(pos), color or ctx.palette.Edge, NEON, 0)
	local barH = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), CFrame.new(pos), color or ctx.palette.Edge, NEON, 0)

	function star.set(p, scale, alpha)
		star.pos = p
		local s = math.max(size * scale, 0.04)
		local tr = 1 - alpha
		local face = facing(ctx, p)
		ball.Size = Vector3.new(s, s, s)
		ball.CFrame = CFrame.new(p)
		ball.Transparency = tr
		barV.Size = Vector3.new(math.max(s * 0.16, 0.03), s * 5.2, 0.05)
		barV.CFrame = face
		barV.Transparency = tr
		barH.Size = Vector3.new(s * 3.8, math.max(s * 0.16, 0.03), 0.05)
		barH.CFrame = face
		barH.Transparency = tr
	end

	function star.destroy()
		ball:Destroy()
		barV:Destroy()
		barH:Destroy()
	end

	star.set(pos, 1, 1)
	return star
end

---------------------------------------------------------------------
-- COMETA: una stella che vola da un punto all'altro con la coda
-- o.from, o.to (oppure o.getTo()), o.dur, o.size, o.color, o.tail, o.ease ("in" / "out"), o.onArrive(pos)
---------------------------------------------------------------------
local function comet(ctx, o)
	local size = o.size or 0.6
	local head = makeStar(ctx, o.from, size, o.color)
	local w = size * 0.55
	local tail = Fx.part(ctx.folder, "Block", Vector3.new(w, w, 0.1), CFrame.new(o.from), o.color or ctx.palette.Edge, NEON, 0.3)
	local tailLen = o.tail or 8
	local last = o.from
	ctx.animate(o.dur, function(a)
		local to = o.to
		if o.getTo then
			to = o.getTo()
		end
		local e = a
		if o.ease == "in" then
			e = a * a
		elseif o.ease == "out" then
			e = 1 - (1 - a) * (1 - a)
		end
		local p = o.from:Lerp(to, e)
		head.set(p, 1, 1)
		local back = o.from - to
		local len = math.max(math.min(tailLen, (p - o.from).Magnitude), 0.1)
		if back.Magnitude > 0.05 then
			tail.Size = Vector3.new(w, w, len)
			tail.CFrame = CFrame.lookAt(p + back.Unit * (len / 2), p)
		end
		last = p
	end, function()
		head.destroy()
		tail:Destroy()
		if o.onArrive then
			o.onArrive(last)
		end
	end)
end

---------------------------------------------------------------------
-- CIELO STELLATO: puntini lontani che compaiono, tremolano e a fine scena svaniscono
---------------------------------------------------------------------
local function buildSky(ctx)
	local rng = ctx.rng
	local origin = ctx.point(0, 0, 0)
	local colors = { ctx.palette.Core, ctx.palette.Hot, ctx.palette.Core, ctx.palette.Edge }
	local sky = { list = {}, alpha = 0, target = 1, time = 0, boost = 0, gone = false }
	for i = 1, 84 do
		local az = rng:NextNumber(0, 2 * pi)
		local el = rad(rng:NextNumber(7, 80))
		local dist = rng:NextNumber(170, 230)
		local dir = Vector3.new(cos(el) * cos(az), sin(el), cos(el) * sin(az))
		local size = rng:NextNumber(0.9, 2.3)
		if i % 9 == 0 then
			size = size * 1.7
		end
		sky.list[i] = {
			part = Fx.part(ctx.folder, "Ball", Vector3.new(size, size, size), CFrame.new(origin + dir * dist), colors[(i % 4) + 1], NEON, 1),
			size = size,
			base = rng:NextNumber(0, 0.3),
			phase = rng:NextNumber(0, 6),
			speed = rng:NextNumber(2, 6),
			twinkle = i % 6 == 0,
		}
	end
	sky.loop = ctx.loop(function(dt)
		if sky.gone then
			return
		end
		sky.time = sky.time + dt
		local changed = false
		if sky.alpha ~= sky.target then
			local step = dt * 1.4
			if sky.target <= 0 then
				step = dt * 2.2
			end
			if sky.alpha < sky.target then
				sky.alpha = math.min(sky.target, sky.alpha + step)
			else
				sky.alpha = math.max(sky.target, sky.alpha - step)
			end
			changed = true
		end
		local boosting = sky.boost > 0
		if boosting then
			sky.boost = math.max(0, sky.boost - dt * 1.6)
		end
		for i = 1, #sky.list do
			local s = sky.list[i]
			if changed or s.twinkle or boosting then
				local vis = (1 - s.base) * sky.alpha
				if s.twinkle then
					vis = vis * (0.55 + 0.45 * sin(sky.time * s.speed + s.phase))
				end
				s.part.Transparency = 1 - vis
				if boosting or changed then
					local d = s.size * (1 + sky.boost * 1.2)
					s.part.Size = Vector3.new(d, d, d)
				end
			end
		end
		if sky.target <= 0 and sky.alpha <= 0 then
			sky.gone = true
			sky.loop.stop = true
			for i = 1, #sky.list do
				sky.list[i].part:Destroy()
			end
		end
	end)
	return sky
end

---------------------------------------------------------------------
-- COSTELLAZIONE: nodi (stelle appuntate) e linee che restano in aria.
-- con.k = 1 figura aperta, 0 = tutta raccolta nel centro. con.flash = lampo che decade.
---------------------------------------------------------------------
local function constellation(ctx)
	local con = ctx.state.con
	if con then
		return con
	end
	local data = ctx.move.Constellation
	con = { center = stagePoint(ctx, data.center), points = {}, nodes = {}, lines = {}, k = 1, flash = 0, time = 0 }
	-- dove si raccoglie quando collassa: un passo davanti al petto del bersaglio, cosi' il punto si vede
	con.sink = ctx.point(data.center[1], data.center[2], data.center[3] + 1.5)
	for i = 1, #data.points do
		con.points[i] = stagePoint(ctx, data.points[i])
	end
	con.loop = ctx.loop(function(dt)
		con.time = con.time + dt
		con.flash = math.max(0, con.flash - dt * 2.4)
		local k = con.k
		local center = con.center:Lerp(con.sink, 1 - k)
		for i = 1, #con.nodes do
			local node = con.nodes[i]
			local p = center + (node.home - center) * k
			local pulse = 1 + 0.14 * sin(con.time * 5 + i * 1.7) + con.flash * 0.9
			node.star.set(p, pulse * node.grow * (0.4 + 0.6 * k), 1)
		end
		for i = 1, #con.lines do
			local l = con.lines[i]
			local p0 = center + (l.p0 - center) * k
			local p1 = p0:Lerp(center + (l.p1 - center) * k, l.g)
			local len = (p1 - p0).Magnitude
			if len > 0.05 then
				local th = l.th * (1 + con.flash * 1.6) * (0.5 + 0.5 * k)
				local cf = CFrame.lookAt((p0 + p1) / 2, p1)
				l.part.Size = Vector3.new(th, th, len)
				l.part.CFrame = cf
				l.part.Transparency = 0.45
				l.core.Size = Vector3.new(th * 0.42, th * 0.42, len)
				l.core.CFrame = cf
				l.core.Transparency = 0
			else
				l.part.Transparency = 1
				l.core.Transparency = 1
			end
		end
	end)
	ctx.state.con = con
	return con
end

local function addNode(ctx, con, pos)
	local node = { star = makeStar(ctx, pos, 0.78, ctx.palette.Edge), home = pos, grow = 0 }
	con.nodes[#con.nodes + 1] = node
	ctx.animate(0.22, function(a)
		-- spunta un po' troppo grande e poi si assesta
		node.grow = 1 + 0.5 * sin(a * pi) * (1 - a) + (a - 1) * (1 - a)
		if a < 0.3 then
			node.grow = a / 0.3 * 1.4
		end
	end, function()
		node.grow = 1
	end)
	return node
end

local function addLine(ctx, con, p0, p1, thickness, growTime)
	local line = {
		part = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), CFrame.new(p0), ctx.palette.Edge, NEON, 1),
		core = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), CFrame.new(p0), ctx.palette.Core, NEON, 1),
		p0 = p0, p1 = p1, th = thickness, g = 0,
	}
	con.lines[#con.lines + 1] = line
	ctx.animate(growTime, function(a)
		line.g = a
	end, function()
		line.g = 1
	end)
	return line
end

local function destroyConstellation(ctx)
	local con = ctx.state.con
	if not con then
		return
	end
	con.loop.stop = true
	for i = 1, #con.nodes do
		con.nodes[i].star.destroy()
	end
	for i = 1, #con.lines do
		con.lines[i].part:Destroy()
		con.lines[i].core:Destroy()
	end
	con.nodes = {}
	con.lines = {}
end

-- anello nel piano della costellazione (in piedi, rivolto all'attaccante)
local function figureRing(ctx, pos, r0, r1, dur, color, thickness)
	Vfx.ring(ctx, {
		cf = CFrame.new(pos) * ctx.stage.Rotation * CFrame.Angles(pi / 2, 0, 0),
		r0 = r0, r1 = r1, dur = dur, color = color, thickness = thickness,
	})
end

-- tinta chiara: una tinta scura moltiplica anche i neon e l'oro diventerebbe grigio
local NIGHT = { Brightness = -0.2, Contrast = 0.34, Saturation = -0.1, TintColor = Color3.fromRGB(198, 208, 255) }
local DEEP_NIGHT = { Brightness = -0.24, Contrast = 0.38, Saturation = -0.08, TintColor = Color3.fromRGB(184, 196, 255) }

---------------------------------------------------------------------
-- 1. LA NOTTE E LA STELLA
---------------------------------------------------------------------
function Scene.nightFall(ctx)
	ctx.bars(0.11, 0.5)
	ctx.grade(NIGHT, 0.55)
	ctx.state.sky = buildSky(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 13, 2, 0.9, ctx.palette.Hot, 0.3)
	ctx.sound("Unsheath", 0.35, 0.5)
end

function Scene.starDescend(ctx, ev)
	local from = ctx.point(3.5, 72, 8)
	local dur = ev.dur or 0.65
	comet(ctx, {
		from = from, dur = dur, size = 0.7, tail = 16, ease = "out", color = ctx.palette.Edge,
		getTo = function()
			return handPos(ctx)
		end,
	})
	-- il filo di luce che lascia nel cielo
	Vfx.line(ctx, { p0 = from, p1 = handPos(ctx), width = 0.35, color = ctx.palette.Hot, dur = dur + 0.35, grow = dur, hold = 0.05 })
	ctx.sound("Lunge", 0.35, 2.4)
end

function Scene.starCatch(ctx)
	local hand = handPos(ctx)
	Vfx.glint(ctx, hand, 8, 0.42, ctx.palette.Core)
	Vfx.flash(ctx, hand, 5, ctx.palette.Core)
	Vfx.sparks(ctx, hand, nil, 22, ctx.palette.Edge)
	Vfx.light(ctx, hand, ctx.palette.Edge, 9, 30, 0.6)
	Vfx.ring(ctx, { cf = facing(ctx, hand) * CFrame.Angles(pi / 2, 0, 0), r0 = 0.4, r1 = 4.5, dur = 0.45, thickness = 0.3, color = ctx.palette.Edge })
	-- la stella si allunga in una lama di luce, poi la lama vera prende il suo posto
	local sword = ctx.sword
	if sword then
		local full = sword.length
		ctx.animate(0.4, function(a)
			if a < 0.5 then
				local g = a / 0.5
				sword.setEnergy(full * (1 - (1 - g) * (1 - g)), 0.55)
			else
				local f = (a - 0.5) / 0.5
				sword.setEnergy(full, 0.55 * (1 - f) + 0.06)
			end
			sword.setAlpha(Fx.clamp01((a - 0.4) / 0.6))
			sword.setGlow(6 * (1 - a) + 1.5)
		end, function()
			sword.setEnergy(0)
			sword.setAlpha(1)
			sword.setGlow(1.5)
		end)
	end
	ctx.shake(0.15)
	ctx.sound("Unsheath", 0.7, 1.9)
	ctx.sound("Lunge", 0.4, 2.7)
end

function Scene.liftOff(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 0.5, 6.5, 0.7, ctx.palette.Edge, 0.35)
	ctx.after(0.12, function()
		flatRing(ctx, feet, 0.5, 4.5, 0.7, ctx.palette.Hot, 0.25)
	end)
	Vfx.burst(ctx, {
		cf = CFrame.new(feet), count = 26, color = Fx.cs(ctx.palette.Core, ctx.palette.Edge),
		size = { { 0, 0.32 }, { 1, 0 } }, life = { 0.8, 1.5 }, speed = { 2, 7 }, spread = 50,
		accel = Vector3.new(0, 3, 0), drag = 1, brightness = 3,
	})
	-- polvere di stelle che cade dai piedi finche' resta sospeso
	local torso = ctx.rigA.part("LowerTorso") or ctx.rigA.part("Torso")
	if torso then
		ctx.state.dustStream = Vfx.stream(ctx, torso, {
			rate = 16, speed = { 1, 3 }, life = { 0.8, 1.4 }, spread = 180,
			accel = Vector3.new(0, -5, 0), color = ctx.palette.Edge, color2 = ctx.palette.Hot,
			size = { { 0, 0.3 }, { 1, 0 } },
		})
	end
	ctx.sound("Lunge", 0.3, 0.6)
end

---------------------------------------------------------------------
-- 2. LA PRIMA STELLA
---------------------------------------------------------------------
function Scene.flickStar(ctx, ev)
	local tip = swordTip(ctx)
	comet(ctx, {
		from = tip, dur = ev.dur or 0.27, size = 0.55, tail = 7, color = ctx.palette.Edge,
		getTo = function()
			return ctx.rigT.center()
		end,
	})
	Vfx.crescent(ctx, {
		cf = CFrame.lookAt(swordMid(ctx), ctx.rigT.center()),
		arc = 120, r0 = 1.8, r1 = 3.2, width = 0.55, dur = 0.24, color = ctx.palette.Edge,
	})
	Vfx.glint(ctx, tip, 3.5, 0.22, ctx.palette.Core)
	ctx.sound("Slash", 0.35, 1.9)
	ctx.sound("Lunge", 0.3, 2.4)
end

function Scene.starPop(ctx)
	local c = ctx.rigT.center()
	Vfx.light(ctx, c, ctx.palette.Edge, 8, 26, 0.35)
	ctx.shake(0.35)
	ctx.sound("Boom", 0.4, 2.2)
	ctx.sound("Slash", 0.5, 1.7)
	if not framesOn(ctx) then
		Bloom.pop(ctx)
	end
end

function Bloom.pop(ctx)
	local c = ctx.rigT.center()
	Vfx.glint(ctx, c, 10, 0.36, ctx.palette.Core)
	Vfx.flash(ctx, c, 5, ctx.palette.Core)
	Vfx.sparks(ctx, c, K.dir(ctx, 0, 0.2, -1), 28, ctx.palette.Edge)
	figureRing(ctx, c, 0.5, 5, 0.4, ctx.palette.Edge, 0.35)
	Vfx.shards(ctx, {
		pos = c, count = 14, size = { 0.12, 0.3 }, thin = 1, colors = { ctx.palette.Core, ctx.palette.Edge },
		power = 16, gravity = 14, drag = 1.5, flutter = 2, dur = 0.9,
	})
end

---------------------------------------------------------------------
-- 3. LA COSTELLAZIONE
---------------------------------------------------------------------
-- un tratto di spada: una scintilla parte dalla punta verso il suo posto nella figura
function Scene.drawCut(ctx, ev)
	local con = constellation(ctx)
	local i = ev.index
	local tip = swordTip(ctx)
	comet(ctx, { from = tip, to = con.points[i], dur = ev.dur or 0.1, size = 0.45, tail = 6, color = ctx.palette.Core })
	local rolls = { 70, -40, 0, 25, -75 }
	Vfx.crescent(ctx, {
		cf = CFrame.lookAt(swordMid(ctx), con.center) * CFrame.Angles(0, 0, rad(rolls[i] or 0)),
		arc = 110, r0 = 1.8, r1 = 3.4, width = 0.5, dur = 0.22, color = ctx.palette.Edge,
	})
	Vfx.glint(ctx, tip, 3, 0.2, ctx.palette.Core)
	-- ogni tratto suona una nota piu' alta
	ctx.sound("Slash", 0.3, 1.5 + i * 0.12)
	ctx.sound("Lunge", 0.25, 2.0 + i * 0.15)
end

-- la stella si appunta: nodo, linea dalla stella precedente, filo di luce che tira su il bersaglio
function Scene.pinStar(ctx, ev)
	local con = constellation(ctx)
	local i = ev.index
	local pos = con.points[i]
	addNode(ctx, con, pos)
	if i > 1 then
		addLine(ctx, con, con.points[i - 1], pos, 0.24, 0.1)
	end
	Vfx.glint(ctx, pos, 6, 0.3, ctx.palette.Core)
	Vfx.sparks(ctx, pos, nil, 10, ctx.palette.Edge)
	Vfx.light(ctx, pos, ctx.palette.Edge, 5, 22, 0.4)
	local c = ctx.rigT.center()
	Vfx.line(ctx, { p0 = pos, p1 = c, width = 0.3, color = ctx.palette.Hot, dur = 0.5, grow = 0.06, hold = 0.1 })
	Vfx.sparks(ctx, c, UP, 8, ctx.palette.Hot)
	ctx.shake(0.12)
	ctx.sound("Unsheath", 0.25, 2.2 + i * 0.15)
end

function Scene.sealFigure(ctx)
	local con = constellation(ctx)
	addLine(ctx, con, con.points[#con.points], con.points[1], 0.24, 0.08)
	con.flash = 1
	Vfx.light(ctx, con.center, ctx.palette.Edge, 10, 44, 0.7)
	ctx.shake(0.5)
	ctx.sound("Boom", 0.5, 1.8)
	ctx.sound("Unsheath", 0.7, 1.4)
	if not framesOn(ctx) then
		Bloom.seal(ctx)
	end
end

function Bloom.seal(ctx)
	local con = constellation(ctx)
	con.flash = 1
	local c = con.center
	for i = 1, #con.points do
		Vfx.glint(ctx, con.points[i], 7, 0.4, ctx.palette.Core)
		Vfx.sparks(ctx, con.points[i], nil, 8, ctx.palette.Edge)
	end
	figureRing(ctx, c, 2, 10, 0.6, ctx.palette.Edge, 0.5)
	ctx.after(0.1, function()
		figureRing(ctx, c, 1, 7.2, 0.6, ctx.palette.Core, 0.35)
	end)
	Vfx.converge(ctx, {
		getPos = function()
			return c
		end,
		radius = 10, count = 22, dur = 0.45, color = ctx.palette.Edge,
	})
	Vfx.flash(ctx, c, 8, ctx.palette.Core)
	-- i cinque fili che tengono su il bersaglio si accendono insieme
	local t = ctx.rigT.center()
	for i = 1, #con.points do
		Vfx.line(ctx, { p0 = con.points[i], p1 = t, width = 0.22, color = ctx.palette.Hot, dur = 0.7, grow = 0.08, hold = 0.2 })
	end
end

---------------------------------------------------------------------
-- 4. IL CIELO RISPONDE
---------------------------------------------------------------------
function Scene.riseHigh(ctx)
	local c = ctx.rigA.center()
	Vfx.ring(ctx, { cf = CFrame.new(c - Vector3.new(0, 2.5, 0)), r0 = 0.8, r1 = 7, dur = 0.55, thickness = 0.3, color = ctx.palette.Hot })
	Vfx.burst(ctx, {
		cf = CFrame.new(c) * CFrame.Angles(pi, 0, 0), count = 22, color = Fx.cs(ctx.palette.Core, ctx.palette.Edge),
		size = { { 0, 0.3 }, { 1, 0 } }, life = { 0.6, 1.2 }, speed = { 3, 10 }, spread = 40, drag = 1, brightness = 3,
	})
	ctx.sound("Lunge", 0.4, 0.7)
end

function Scene.skyCall(ctx)
	local tip = swordTip(ctx)
	Vfx.light(ctx, tip, ctx.palette.Edge, 10, 40, 0.6)
	if ctx.state.sky then
		ctx.state.sky.boost = 0.8
	end
	if ctx.sword then
		ctx.sword.setGlow(4)
	end
	ctx.grade(DEEP_NIGHT, 0.4)
	ctx.shake(0.3)
	ctx.sound("Thunder", 0.35, 1.9)
	ctx.sound("Unsheath", 0.6, 0.9)
	if not framesOn(ctx) then
		Bloom.sky(ctx)
	end
end

function Bloom.sky(ctx)
	local tip = swordTip(ctx)
	local sky = stagePoint(ctx, ctx.move.SkyPoint)
	Vfx.line(ctx, { p0 = tip, p1 = sky, width = 0.7, color = ctx.palette.Edge, dur = 0.9, grow = 0.12, hold = 0.3 })
	Vfx.glint(ctx, tip, 9, 0.42, ctx.palette.Core)
	-- la costellazione gigante: un sigillo nel cielo, inclinato verso chi guarda da terra
	local skyCF = CFrame.new(sky) * ctx.stage.Rotation * CFrame.Angles(rad(-28), 0, 0)
	Vfx.sigil(ctx, { cf = skyCF, radius = 40, dur = 2.8, color = ctx.palette.Edge, points = 5, spin = 0.35, thickness = 0.9 })
	Vfx.ring(ctx, { cf = skyCF, r0 = 5, r1 = 56, dur = 0.9, thickness = 1.6, color = ctx.palette.Core })
	Vfx.converge(ctx, {
		getPos = function()
			return swordTip(ctx)
		end,
		radius = 16, count = 40, dur = 0.6,
	})
end

function Scene.rainStart(ctx)
	local landed = 0
	local tilt = K.dir(ctx, 0.5, 1, 0.15)
	Vfx.rain(ctx, {
		center = ctx.point(0, 0.1, 0), radius = 10, count = 52, height = 80, dur = 2.2, fall = 0.16,
		len = 10, width = 0.4, color = ctx.palette.Edge, tilt = tilt,
		onLand = function(pos)
			landed = landed + 1
			Vfx.sparks(ctx, pos, UP, 5, ctx.palette.Edge)
			Vfx.ring(ctx, { cf = CFrame.new(pos), r0 = 0.4, r1 = 2.6, dur = 0.28, thickness = 0.25, color = ctx.palette.Core, segments = 10 })
			if landed % 3 == 0 then
				Vfx.dust(ctx, pos, 3, 0.5)
			end
			if landed % 4 == 0 then
				ctx.shake(0.14)
			end
			if landed % 7 == 0 then
				ctx.sound("Boom", 0.2, 2.2 + (landed % 5) * 0.12)
			end
		end,
	})
	-- qualche striscia passa da parte a parte del bersaglio
	for i = 0, 8 do
		ctx.after(0.1 + i * 0.24, function()
			local c = ctx.rigT.center()
			local dir = (tilt.Unit + Vfx.randomUnit(ctx.rng) * 0.25).Unit
			local color = ctx.palette.Hot
			if i % 2 == 0 then
				color = ctx.palette.Edge
			end
			Vfx.line(ctx, { p0 = c + dir * 34, p1 = c - dir * 12, width = 0.5, color = color, dur = 0.24, grow = 0.05 })
			Vfx.sparks(ctx, c, -dir, 8, color)
		end)
	end
	ctx.sound("Lunge", 0.5, 0.5)
end

function Scene.meteorFall(ctx, ev)
	local m = ctx.move.Meteors[ev.index]
	local dir = K.dir(ctx, m.from[1], m.from[2], m.from[3]).Unit
	local hit = stagePoint(ctx, ctx.move.Constellation.center)
	local color = ctx.palette.Edge
	if ev.index == 3 then
		color = ctx.palette.Core
	end
	comet(ctx, { from = hit + dir * 120, to = hit, dur = m.fall, size = m.size, tail = 36, color = color })
	ctx.sound("Lunge", 0.5, 0.75 - ev.index * 0.08)
end

function Scene.meteorHit(ctx, ev)
	local i = ev.index
	local c = ctx.rigT.center()
	Vfx.light(ctx, c, ctx.palette.Edge, 12, 46, 0.45)
	local con = ctx.state.con
	if con then
		con.flash = 0.7
	end
	ctx.shake(0.45 + i * 0.18)
	ctx.sound("Boom", 0.8, 1.15 - i * 0.15)
	ctx.sound("Slash", 0.5, 0.7)
	if not framesOn(ctx) then
		Bloom.meteor(ctx, ev)
	end
end

function Bloom.meteor(ctx, ev)
	local i = ev.index
	local m = ctx.move.Meteors[i]
	local dir = K.dir(ctx, m.from[1], m.from[2], m.from[3]).Unit
	local c = ctx.rigT.center()
	local size = m.size
	Vfx.orb(ctx, { pos = c, r0 = 0.6, r1 = size * 2.2, dur = 0.36, color = ctx.palette.Edge, core = true, tr0 = 0.15 })
	Vfx.flash(ctx, c, size * 4, ctx.palette.Core)
	Vfx.sparks(ctx, c, -dir, 40, ctx.palette.Edge)
	Vfx.ring(ctx, { cf = CFrame.lookAt(c, c + dir) * CFrame.Angles(pi / 2, 0, 0), r0 = 1, r1 = size * 4, dur = 0.4, thickness = 0.5, color = ctx.palette.Core })
	Vfx.shards(ctx, {
		pos = c, count = 10 + i * 6, size = { 0.15, 0.4 }, thin = 0.6, colors = { ctx.palette.Core, ctx.palette.Edge },
		power = 30, dir = -dir, cone = 60, gravity = 20, drag = 1.2, dur = 1.0,
	})
	local con = ctx.state.con
	if con then
		con.flash = 0.6
	end
	-- la scia resta accesa un attimo, i frammenti proseguono fino a terra
	local ground = c - dir * ((c.Y - (ctx.groundY + 0.1)) / math.max(dir.Y, 0.2))
	Vfx.line(ctx, { p0 = c + dir * 70, p1 = ground, width = size * 0.5, color = ctx.palette.Edge, dur = 0.5, grow = 0.02, hold = 0.1 })
	comet(ctx, {
		from = c, to = ground, dur = 0.09, size = size * 0.5, tail = 6, color = ctx.palette.Edge,
		onArrive = function(pos)
			flatRing(ctx, pos, 1, 8 + i * 4, 0.5, ctx.palette.Core, 0.7)
			ctx.after(0.07, function()
				flatRing(ctx, pos, 1, 5 + i * 3, 0.55, ctx.palette.Edge, 0.5)
			end)
			Vfx.shock(ctx, CFrame.new(pos), 14 + i * 8, ctx.palette.Edge)
			Vfx.dust(ctx, pos, 6 + i * 3, 0.8 + i * 0.2)
			Vfx.debris(ctx, { pos = pos, count = 5 + i * 4, power = 22 + i * 8, scale = 0.5 + i * 0.1, color = ctx.ground.color, material = ctx.ground.material, dur = 1.2 })
			Vfx.cracks(ctx, { pos = pos, count = 4 + i, reach = { 3 + i, 6 + i * 2 }, color = ctx.palette.Edge, width = 0.3, dur = 1.3 })
			Vfx.sparks(ctx, pos, UP, 20 + i * 10, ctx.palette.Edge)
			ctx.shake(0.2 + i * 0.1)
			if i == 3 then
				ctx.state.crater = Vfx.crater(ctx, { pos = pos, radius = 4.2, count = 11, color = ctx.ground.color, material = ctx.ground.material })
				Vfx.pillar(ctx, { pos = pos, radius = 1.6, height = 60, dur = 0.45 })
			end
		end,
	})
end

---------------------------------------------------------------------
-- 5. COLLASSO, SILENZIO, SUPERNOVA
---------------------------------------------------------------------
function Scene.collapse(ctx, ev)
	local con = constellation(ctx)
	local dur = ev.dur or 0.45
	ctx.animate(dur, function(a)
		con.k = 1 - 0.97 * a * a
	end, nil)
	Vfx.converge(ctx, {
		getPos = function()
			return con.center
		end,
		radius = 15, count = 40, dur = dur, color = ctx.palette.Edge,
	})
	if ctx.state.sky then
		ctx.state.sky.target = 0.3
	end
	ctx.grade({ Brightness = -0.32, Contrast = 0.42, Saturation = -0.4, TintColor = Color3.fromRGB(170, 184, 255) }, dur)
	ctx.sound("Unsheath", 0.6, 0.45)
end

function Scene.silence(ctx)
	local center = constellation(ctx).sink
	destroyConstellation(ctx)
	-- resta un punto solo
	local point = makeStar(ctx, center, 0.5, ctx.palette.Core)
	ctx.state.point = point
	local t = 0
	ctx.state.pointLoop = ctx.loop(function(dt)
		t = t + dt
		point.set(center, 1 + 0.25 * sin(t * 30), 1)
	end)
	-- due anelli che si chiudono sul punto
	figureRing(ctx, center, 5, 0.4, 0.22, ctx.palette.Edge, 0.18)
	ctx.after(0.08, function()
		figureRing(ctx, center, 3.2, 0.3, 0.2, ctx.palette.Core, 0.14)
	end)
	Vfx.light(ctx, center, ctx.palette.Core, 6, 18, 0.5)
	if ctx.sword then
		ctx.sword.setGlow(1)
	end
	ctx.sound("Lunge", 0.15, 3)
end

function Scene.nova(ctx)
	if ctx.state.pointLoop then
		ctx.state.pointLoop.stop = true
		ctx.state.pointLoop = nil
	end
	if ctx.state.point then
		ctx.state.point.destroy()
		ctx.state.point = nil
	end
	local c = stagePoint(ctx, ctx.move.Constellation.center)
	Vfx.light(ctx, c, ctx.palette.Core, 20, 90, 1.2)
	if ctx.sword then
		ctx.sword.setGlow(5)
	end
	ctx.shake(1.5)
	ctx.sound("Boom", 1, 0.55)
	ctx.sound("Thunder", 0.8, 1.3)
	ctx.sound("Slash", 0.6, 2.0)
	if not framesOn(ctx) then
		Bloom.nova(ctx)
	end
end

-- l'esplosione vera, quando gli impact frame sono finiti (se no resterebbe nascosta, e il lampo li coprirebbe)
function Bloom.nova(ctx)
	local c = stagePoint(ctx, ctx.move.Constellation.center)
	-- la stella: quattro raggi lunghi in croce e quattro corti di traverso
	for i = 0, 7 do
		local a = i * pi / 4
		local len = 50
		local width = 2.8
		local color = ctx.palette.Edge
		if i % 2 == 1 then
			len = 26
			width = 1.3
			color = ctx.palette.Hot
		end
		local dir = K.dir(ctx, cos(a), sin(a), 0)
		Vfx.line(ctx, { p0 = c, p1 = c + dir * len, width = width, color = color, dur = 1.0, grow = 0.07, hold = 0.3 })
	end
	Vfx.orb(ctx, { pos = c, r0 = 1, r1 = 15, dur = 0.7, color = ctx.palette.Edge, core = true, tr0 = 0.1 })
	ctx.after(0.1, function()
		Vfx.orb(ctx, { pos = c, r0 = 2, r1 = 23, dur = 0.8, color = ctx.palette.Hot, tr0 = 0.55 })
	end)
	figureRing(ctx, c, 2, 27, 0.8, ctx.palette.Core, 1.2)
	Vfx.ring(ctx, { cf = CFrame.new(c), r0 = 2, r1 = 30, dur = 0.9, thickness = 1.0, color = ctx.palette.Edge })
	ctx.after(0.12, function()
		Vfx.ring(ctx, { cf = CFrame.new(c) * ctx.stage.Rotation * CFrame.Angles(rad(55), 0, rad(30)), r0 = 2, r1 = 22, dur = 0.8, thickness = 0.7, color = ctx.palette.Hot })
	end)
	Vfx.shards(ctx, {
		pos = c, count = 60, size = { 0.25, 0.7 }, thin = 0.2,
		colors = { ctx.palette.Core, ctx.palette.Edge, ctx.palette.Hot },
		power = 70, gravity = 12, drag = 1.2, dur = 1.6,
	})
	Vfx.sparks(ctx, c, nil, 120, ctx.palette.Edge)
	Vfx.flash(ctx, c, 26, ctx.palette.Core)
	if ctx.state.sky then
		ctx.state.sky.target = 1
		ctx.state.sky.boost = 1
	end
	ctx.screenFlash("white", 0.55, 0.4)
	ctx.grade({ Brightness = 0.08, Contrast = 0.16, Saturation = 0, TintColor = Color3.fromRGB(255, 246, 226) }, 0.08)
	ctx.after(0.35, function()
		ctx.grade(NIGHT, 0.8)
	end)
	ctx.shake(0.8)

	-- l'onda a terra
	local pos = ctx.point(0, 0.05, 0)
	for i = 0, 2 do
		ctx.after(i * 0.09, function()
			local color = ctx.palette.Core
			if i == 1 then
				color = ctx.palette.Edge
			end
			flatRing(ctx, pos, 3, 20 + i * 8, 0.75, color, 1.0)
		end)
	end
	Vfx.shock(ctx, CFrame.new(pos), 60, ctx.palette.Edge)
	Vfx.dust(ctx, pos, 16, 1.6)
	Vfx.cracks(ctx, { pos = pos, count = 9, reach = { 8, 15 }, color = ctx.palette.Edge, width = 0.4, dur = 1.4 })
	Vfx.debris(ctx, { pos = pos, count = 14, power = 44, color = ctx.ground.color, material = ctx.ground.material, dur = 1.5 })
end

---------------------------------------------------------------------
-- 6. POLVERE DI STELLE E ALBA
---------------------------------------------------------------------
function Scene.stardust(ctx)
	local colors = { ctx.palette.Core, ctx.palette.Edge, ctx.palette.Hot }
	Vfx.shards(ctx, {
		pos = ctx.point(0, 13, -3), count = 70, size = { 0.14, 0.34 }, thin = 1, colors = colors,
		power = 5, gravity = 3.2, drag = 0.6, flutter = 2.2, spread = 15, dur = 2.6,
	})
	Vfx.shards(ctx, {
		pos = ctx.point(0, 14, 12), count = 34, size = { 0.12, 0.3 }, thin = 1, colors = colors,
		power = 4, gravity = 3.2, drag = 0.6, flutter = 2.2, spread = 9, dur = 2.4,
	})
	if ctx.sword then
		ctx.sword.setGlow(1.5)
	end
end

function Scene.softLanding(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 0.6, 5, 0.5, ctx.palette.Edge, 0.3)
	Vfx.dust(ctx, feet, 5, 0.5)
	if ctx.state.dustStream then
		Vfx.stopStream(ctx, ctx.state.dustStream, 1.4)
		ctx.state.dustStream = nil
	end
	ctx.sound("Lunge", 0.25, 0.5)
end

-- la lama torna quello che era: scintille che salgono a spirale
function Scene.starDissolve(ctx)
	local sword = ctx.sword
	if not sword then
		return
	end
	sword.trail.Enabled = false
	local base = sword.mid.WorldPosition
	local motes = {}
	for i = 1, 16 do
		local color = ctx.palette.Edge
		if i % 3 == 0 then
			color = ctx.palette.Core
		elseif i % 3 == 1 then
			color = ctx.palette.Hot
		end
		motes[i] = Fx.part(ctx.folder, "Ball", Vector3.new(0.28, 0.28, 0.28), CFrame.new(base), color, NEON, 1)
	end
	ctx.animate(1.1, function(a)
		for i = 1, #motes do
			local x = Fx.clamp01((a - (i - 1) * 0.022) / 0.66)
			if x <= 0 or x >= 1 then
				motes[i].Transparency = 1
			else
				local ang = i * 0.8 + x * 7
				local r = 0.4 + 1.3 * x
				local d = math.max(0.3 * (1 - x), 0.03)
				motes[i].Size = Vector3.new(d, d, d)
				motes[i].CFrame = CFrame.new(base + Vector3.new(cos(ang) * r, x * 7.5 + (i % 4) * 0.3, sin(ang) * r))
				motes[i].Transparency = 0
			end
		end
	end, function()
		for i = 1, #motes do
			motes[i]:Destroy()
		end
	end)
	ctx.animate(0.45, function(a)
		sword.setAlpha(1 - a)
		sword.setGlow(2.5 * (1 - a))
	end, function()
		sword.setAlpha(0)
		sword.setGlow(0)
	end)
	Vfx.sparks(ctx, base, UP, 24, ctx.palette.Edge)
	Vfx.glint(ctx, base, 4, 0.3, ctx.palette.Core)
	ctx.sound("Unsheath", 0.45, 1.8)
end

function Scene.dawn(ctx)
	ctx.grade({ Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) }, 1.0)
	if ctx.state.sky then
		ctx.state.sky.target = 0
	end
end

---------------------------------------------------------------------
-- gli eventi "bloom" (vedi in cima)
---------------------------------------------------------------------
function Scene.popBloom(ctx)
	if framesOn(ctx) then
		Bloom.pop(ctx)
	end
end

function Scene.sealBloom(ctx)
	if framesOn(ctx) then
		Bloom.seal(ctx)
	end
end

function Scene.skyBloom(ctx)
	if framesOn(ctx) then
		Bloom.sky(ctx)
	end
end

function Scene.meteorBurst(ctx, ev)
	if framesOn(ctx) then
		Bloom.meteor(ctx, ev)
	end
end

function Scene.novaWave(ctx)
	if framesOn(ctx) then
		Bloom.nova(ctx)
	end
end

return Scene
