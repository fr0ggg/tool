--[[
	SCENA: "Giudizio del Tuono" - cosa succede a ogni evento della mossa.
	Ogni funzione corrisponde a un "name" negli Events di Shared/Moves/Tuono.
	(gli eventi comuni a tutte le mosse stanno in Director)

	Idea: chi attacca NON si vede mai muoversi. Sparisce (ctx.fade), ricompare gia'
	a fine colpo, e al suo posto si vede il fulmine che ha percorso la strada.
]]

local Client = script.Parent.Parent
local Fx = require(Client.Fx)
local Vfx = require(Client.Vfx)
local K = require(Client.SceneKit)
local MoveKit = require(Client.Shared).MoveKit

local Scene = {}

local pi = math.pi
local swordTip = K.swordTip
local swordMid = K.swordMid
local feetOf = K.feetOf
local flatRing = K.flatRing

local NEON = Enum.Material.Neon
local CHEST = 2.6 -- altezza a cui passano i fulmini dei colpi

---------------------------------------------------------------------
-- mattoni locali
---------------------------------------------------------------------
local function P(ctx, v, dy)
	return ctx.point(v[1], v[2] + (dy or 0), v[3])
end

-- un fulmine "pieno": anima bianca sottile dentro a uno gialla piu' larga
local function zap(ctx, p0, p1, thickness, dur, jitter)
	local len = (p1 - p0).Magnitude
	if len < 0.2 then
		return
	end
	local segments = math.max(4, math.min(16, math.floor(len / 2.2)))
	Vfx.bolt(ctx, { p0 = p0, p1 = p1, segments = segments, jitter = jitter or len * 0.07, thickness = thickness, dur = dur, flickers = 4, color = ctx.palette.Edge })
	Vfx.bolt(ctx, { p0 = p0, p1 = p1, segments = segments, jitter = (jitter or len * 0.07) * 0.6, thickness = thickness * 0.28, dur = dur * 0.8, flickers = 3, color = ctx.palette.Core })
end

-- archetti che scappano da un punto
local function arcs(ctx, pos, count, reach, thickness, color, dur)
	local rng = ctx.rng
	for _ = 1, count do
		Vfx.bolt(ctx, {
			p0 = pos,
			p1 = pos + Vfx.randomUnit(rng) * rng:NextNumber(reach * 0.5, reach),
			segments = 5, jitter = reach * 0.16, thickness = thickness or 0.12, dur = dur or 0.16, flickers = 2,
			color = color or ctx.palette.Edge,
		})
	end
end

-- scarica verso terra, li' vicino
local function groundArc(ctx, pos, spread, thickness, color, dur)
	local rng = ctx.rng
	local foot = Vector3.new(pos.X + rng:NextNumber(-spread, spread), ctx.groundY + 0.06, pos.Z + rng:NextNumber(-spread, spread))
	Vfx.bolt(ctx, { p0 = pos, p1 = foot, segments = 6, jitter = 0.45, thickness = thickness or 0.08, dur = dur or 0.14, flickers = 2, color = color or ctx.palette.Edge })
	return foot
end

-- scintille gialle fin dalla nascita (quelle di Vfx partono bianche)
local function sparks(ctx, pos, direction, count)
	local cf = CFrame.new(pos)
	local spread = 180
	if direction then
		cf = CFrame.lookAt(pos, pos + direction) * CFrame.Angles(-pi / 2, 0, 0)
		spread = 38
	end
	return Vfx.burst(ctx, {
		cf = cf,
		count = count or 30,
		color = Fx.cs(ctx.palette.Edge, ctx.palette.Hot),
		size = { { 0, 0.5 }, { 0.3, 0.32 }, { 1, 0 } },
		life = { 0.18, 0.5 },
		speed = { 35, 95 },
		spread = spread,
		drag = 4,
		brightness = 4,
	})
end

local function setSword(ctx, alpha, glow)
	local sword = ctx.sword
	if sword then
		sword.setAlpha(alpha)
		sword.setGlow(glow)
	end
end

local function leftPalm(ctx)
	local hand = ctx.rigA.leftHand()
	if hand then
		return hand.Position + Vector3.new(0, 0.6, 0)
	end
	return ctx.rigA.center()
end

---------------------------------------------------------------------
-- 1. APERTURA: statica, globo, stocco
---------------------------------------------------------------------
function Scene.stormStart(ctx)
	ctx.bars(0.11, 0.45)
	ctx.grade({ Brightness = -0.08, Contrast = 0.22, Saturation = -0.1, TintColor = Color3.fromRGB(228, 230, 240) }, 0.7)
	-- scariche statiche sottili fra il corpo e il terreno, finche' non sparisce
	local static = { wait = 0.1 }
	ctx.state.static = static
	static.loop = ctx.loop(function(dt)
		static.wait = static.wait - dt
		if static.wait <= 0 then
			static.wait = ctx.rng:NextNumber(0.07, 0.2)
			local c = ctx.rigA.center()
			local from = c + Vector3.new(ctx.rng:NextNumber(-0.9, 0.9), ctx.rng:NextNumber(-1.6, 1.2), ctx.rng:NextNumber(-0.6, 0.6))
			groundArc(ctx, from, 2.2, 0.06, ctx.palette.Edge, 0.12)
		end
	end)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 0.5, 6, 0.5, ctx.palette.Edge, 0.25)
	ctx.sound("Thunder", 0.25, 2.4)
end

local function stopStatic(ctx)
	local static = ctx.state.static
	if static then
		static.loop.stop = true
		ctx.state.static = nil
	end
end

function Scene.orbForm(ctx)
	local p = leftPalm(ctx)
	local ball = Fx.part(ctx.folder, "Ball", Vector3.new(0.2, 0.2, 0.2), CFrame.new(p), ctx.palette.Edge, NEON, 0.08)
	local core = Fx.part(ctx.folder, "Ball", Vector3.new(0.1, 0.1, 0.1), CFrame.new(p), ctx.palette.Core, NEON, 0)
	local light = Fx.new("PointLight", { Color = ctx.palette.Edge, Brightness = 0, Range = 16, Shadows = false }, ball)
	local orb = { ball = ball, core = core, t = 0, wait = 0 }
	ctx.state.orb = orb
	orb.loop = ctx.loop(function(dt)
		orb.t = orb.t + dt
		local grow = math.min(orb.t / 0.5, 1)
		local size = (0.25 + 1.0 * grow) * (1 + 0.14 * math.sin(orb.t * 47))
		local pos = leftPalm(ctx)
		ball.Size = Vector3.new(size, size, size)
		ball.CFrame = CFrame.new(pos)
		core.Size = Vector3.new(size * 0.34, size * 0.34, size * 0.34)
		core.CFrame = CFrame.new(pos)
		light.Brightness = 5 * grow
		orb.wait = orb.wait - dt
		if orb.wait <= 0 then
			orb.wait = 0.06
			arcs(ctx, pos, 1, 0.7 + 1.1 * grow, 0.07, ctx.palette.Edge, 0.1)
		end
	end)
	Vfx.converge(ctx, {
		getPos = function()
			return leftPalm(ctx)
		end,
		radius = 6, count = 18, dur = 0.5,
	})
	ctx.sound("Thunder", 0.35, 2.0)
end

function Scene.orbGrasp(ctx)
	local p = leftPalm(ctx)
	arcs(ctx, p, 5, 2.4, 0.1, ctx.palette.Edge, 0.2)
	Vfx.light(ctx, p, ctx.palette.Edge, 8, 22, 0.3)
	sparks(ctx, p, nil, 14)
	ctx.shake(0.15)
	ctx.sound("Lunge", 0.4, 1.8)
end

function Scene.swordDraw(ctx)
	local p = leftPalm(ctx)
	local orb = ctx.state.orb
	if orb then
		orb.loop.stop = true
		p = orb.ball.Position
		orb.ball:Destroy()
		orb.core:Destroy()
		ctx.state.orb = nil
	end
	-- lo stocco prende corpo mentre esce
	local sword = ctx.sword
	if sword then
		ctx.animate(0.16, function(a)
			sword.setAlpha(a)
			sword.setGlow(7 * (1 - a) + 2)
		end, function()
			sword.setAlpha(1)
			sword.setGlow(2)
		end)
	end
	arcs(ctx, p, 8, 5, 0.2, ctx.palette.Edge, 0.34)
	arcs(ctx, p, 5, 3, 0.1, ctx.palette.Core, 0.26)
	for _ = 1, 4 do
		groundArc(ctx, p, 3.5, 0.16, ctx.palette.Edge, 0.3)
	end
	Vfx.ring(ctx, { cf = CFrame.lookAt(p, ctx.camPos()) * CFrame.Angles(pi / 2, 0, 0), r0 = 0.3, r1 = 5, dur = 0.3, thickness = 0.35, color = ctx.palette.Edge })
	sparks(ctx, p, nil, 40)
	Vfx.flash(ctx, p, 7, ctx.palette.Core)
	Vfx.light(ctx, p, ctx.palette.Edge, 10, 30, 0.45)
	ctx.shake(0.4)
	ctx.sound("Unsheath", 0.9, 1.35)
	ctx.sound("Thunder", 0.5, 1.7)
end

function Scene.salute(ctx)
	Vfx.glint(ctx, swordTip(ctx), 4.5, 0.3, ctx.palette.Edge)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 1, 7, 0.45, ctx.palette.Edge, 0.3)
	Vfx.dust(ctx, feet, 6, 0.6)
	ctx.sound("Lunge", 0.4, 1.9)
end

-- tuono lontano: due fulmini all'orizzonte, il cielo si incupisce
function Scene.rumble(ctx)
	local rng = ctx.rng
	for i = 1, 2 do
		ctx.after((i - 1) * 0.12, function()
			local foot = ctx.point(rng:NextNumber(-70, 70), 0, -rng:NextNumber(90, 130))
			Vfx.bolt(ctx, {
				p0 = foot + Vector3.new(rng:NextNumber(-20, 20), 130, 0), p1 = foot,
				segments = 12, jitter = 9, thickness = 1.1, dur = 0.3, flickers = 4, color = ctx.palette.Core,
			})
		end)
	end
	ctx.grade({ Brightness = -0.13, Contrast = 0.26, Saturation = -0.12, TintColor = Color3.fromRGB(220, 224, 238) }, 0.5)
	ctx.screenFlash("white", 0.16, 0.25)
	ctx.sound("Thunder", 0.5, 0.5)
end

function Scene.gardeSpark(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	Vfx.dust(ctx, feet, 8, 0.7)
	for _ = 1, 3 do
		groundArc(ctx, ctx.rigA.center(), 2.6, 0.1, ctx.palette.Edge, 0.2)
	end
	flatRing(ctx, feet, 6, 1, 0.22, ctx.palette.Edge, 0.3)
	setSword(ctx, 1, 4)
	ctx.shake(0.15)
end

---------------------------------------------------------------------
-- 2. I SEI COLPI
---------------------------------------------------------------------

-- sparisce: resta un'immagine gialla e un fascio di archetti
function Scene.vanish(ctx)
	stopStatic(ctx)
	local c = ctx.rigA.center()
	Vfx.afterimage(ctx, ctx.attacker, ctx.palette.Edge, 0.42)
	ctx.fade("A", 0)
	setSword(ctx, 0, 0)
	arcs(ctx, c, 4, 3, 0.14, ctx.palette.Edge, 0.22)
	groundArc(ctx, c, 1.6, 0.12, ctx.palette.Core, 0.2)
	groundArc(ctx, c, 1.6, 0.12, ctx.palette.Edge, 0.2)
	Vfx.flash(ctx, c, 2.4, ctx.palette.Edge)
	ctx.state.prev = Vector3.new(c.X, ctx.groundY + CHEST, c.Z)
	ctx.sound("Lunge", 0.4, 2.1)
end

-- un nodo: la scintilla che resta dove e' ricomparso
local function makeNode(ctx, index, pos)
	local ball = Fx.part(ctx.folder, "Ball", Vector3.new(0.9, 0.9, 0.9), CFrame.new(pos), ctx.palette.Edge, NEON, 0.15)
	local core = Fx.part(ctx.folder, "Ball", Vector3.new(0.45, 0.45, 0.45), CFrame.new(pos), ctx.palette.Core, NEON, 0)
	Fx.new("PointLight", { Color = ctx.palette.Edge, Brightness = 3, Range = 12, Shadows = false }, ball)
	local nodes = ctx.state.nodes
	if not nodes then
		nodes = { list = {}, t = 0, lift = 0 }
		ctx.state.nodes = nodes
		-- pulsano finche' non arriva il fulmine
		nodes.loop = ctx.loop(function(dt)
			nodes.t = nodes.t + dt
			for i, node in pairs(nodes.list) do
				local size = 0.85 + 0.2 * math.sin(nodes.t * 31 + i * 1.7)
				local where = node.pos + Vector3.new(0, nodes.lift, 0)
				node.ball.Size = Vector3.new(size, size, size)
				node.ball.CFrame = CFrame.new(where)
				node.core.Size = Vector3.new(size * 0.5, size * 0.5, size * 0.5)
				node.core.CFrame = CFrame.new(where)
			end
		end)
	end
	nodes.list[index] = { pos = pos, ball = ball, core = core }
end

local function nodePos(ctx, index)
	local nodes = ctx.state.nodes
	if nodes and nodes.list[index] then
		return nodes.list[index].pos + Vector3.new(0, nodes.lift, 0)
	end
	return P(ctx, ctx.move.Nodes[index], CHEST)
end

function Scene.strike(ctx, ev)
	local i = ev.index
	local here = P(ctx, ctx.move.Nodes[i], CHEST)
	local target = ctx.rigT.center()
	local prev = ctx.state.prev or ctx.point(0, CHEST, ctx.move.StartZ)
	local dir = here - target
	if dir.Magnitude < 0.1 then
		dir = Vector3.new(0, 0, -1)
	end
	dir = dir.Unit

	-- ricompare, gia' a fine colpo
	ctx.fade("A", 1)
	setSword(ctx, 1, 3)

	-- la strada che ha fatto: dal punto di prima, attraverso il bersaglio, fin qui
	zap(ctx, prev, target, 0.6, 0.5)
	zap(ctx, target, here, 0.6, 0.5)
	Vfx.line(ctx, { p0 = target - dir * 9, p1 = target + dir * 9, width = 0.5, color = ctx.palette.Edge, dur = 0.34, grow = 0.02, hold = 0.08 })
	if i % 2 == 1 then
		-- stoccata: un anello che si apre attorno alla riga
		Vfx.ring(ctx, { cf = CFrame.lookAt(target, target + dir) * CFrame.Angles(pi / 2, 0, 0), r0 = 0.4, r1 = 4.6, dur = 0.3, thickness = 0.3, color = ctx.palette.Edge })
	else
		-- taglio: una mezzaluna stretta
		Vfx.crescent(ctx, {
			cf = CFrame.lookAt(target - dir * 1.2, target + dir) * CFrame.Angles(0, 0, ctx.rng:NextNumber(-pi, pi)),
			arc = 130, r0 = 2.2, r1 = 5, width = 1.1, dur = 0.24, color = ctx.palette.Edge,
		})
	end
	makeNode(ctx, i, here)

	sparks(ctx, target, dir, 26)
	Vfx.flash(ctx, target, 3.2, ctx.palette.Edge)
	Vfx.light(ctx, target, ctx.palette.Edge, 8, 26, 0.3)
	arcs(ctx, target, 4, 2.8, 0.12, ctx.palette.Edge, 0.3)
	Vfx.dust(ctx, feetOf(ctx, ctx.rigA), 5, 0.6)
	groundArc(ctx, here, 1.8, 0.1, ctx.palette.Edge, 0.3)
	ctx.shake(0.3 + i * 0.04)
	ctx.sound("Slash", 0.7, 1.25 + i * 0.1)
	ctx.sound("Thunder", 0.22, 2.2 + i * 0.1)
end

---------------------------------------------------------------------
-- 3. LA GABBIA
---------------------------------------------------------------------
function Scene.cageOn(ctx)
	local nodes = ctx.state.nodes
	if not nodes then
		return
	end
	local ring = ctx.move.CageRing
	local n = #ring
	-- esagono (ogni nodo al vicino) + stella (ogni nodo al secondo vicino) + piloni fino a terra
	local beams = {}
	local function beam(a, b, th, color)
		beams[#beams + 1] = {
			a = a, b = b, th = th,
			part = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), CFrame.new(nodePos(ctx, a)), color, NEON, 1),
		}
	end
	for k = 1, n do
		beam(ring[k], ring[(k % n) + 1], 0.2, ctx.palette.Edge)
		beam(ring[k], ring[((k + 1) % n) + 1], 0.12, ctx.palette.Core)
	end
	local pylons = {}
	for k = 1, n do
		pylons[k] = { index = ring[k], part = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), CFrame.new(nodePos(ctx, ring[k])), ctx.palette.Edge, NEON, 1) }
	end
	local cage = { beams = beams, pylons = pylons, t = 0, wait = 0 }
	ctx.state.cage = cage
	cage.loop = ctx.loop(function(dt)
		cage.t = cage.t + dt
		-- la gabbia sale insieme al bersaglio
		nodes.lift = 2.6 * Fx.clamp01((cage.t - 0.15) / 0.95)
		local grow = Fx.clamp01(cage.t / 0.12)
		for k = 1, #beams do
			local b = beams[k]
			local p0 = nodePos(ctx, b.a)
			local p1 = p0 + (nodePos(ctx, b.b) - p0) * grow
			local len = (p1 - p0).Magnitude
			if len > 0.05 then
				local th = b.th * (0.6 + 0.8 * ctx.rng:NextNumber())
				b.part.Size = Vector3.new(th, th, len)
				b.part.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
				b.part.Transparency = 0.1 + 0.4 * ctx.rng:NextNumber()
			end
		end
		for k = 1, #pylons do
			local top = nodePos(ctx, pylons[k].index)
			local h = math.max(top.Y - ctx.groundY, 0.1)
			pylons[k].part.Size = Vector3.new(0.07, h, 0.07)
			pylons[k].part.CFrame = CFrame.new(top.X, ctx.groundY + h / 2, top.Z)
			pylons[k].part.Transparency = 0.35 + 0.4 * ctx.rng:NextNumber()
		end
		-- scariche continue dai nodi al bersaglio
		cage.wait = cage.wait - dt
		if cage.wait <= 0 then
			cage.wait = ctx.rng:NextNumber(0.07, 0.14)
			local from = nodePos(ctx, ring[ctx.rng:NextInteger(1, n)])
			Vfx.bolt(ctx, { p0 = from, p1 = ctx.rigT.center(), segments = 6, jitter = 0.9, thickness = 0.16, dur = 0.16, flickers = 2, color = ctx.palette.Edge })
		end
	end)
	-- il sigillo a terra, sotto
	local center = ctx.point(0, 0.15, 0)
	Vfx.sigil(ctx, { cf = CFrame.new(center) * ctx.stage.Rotation, radius = 6.6, dur = 3.4, color = ctx.palette.Edge, points = 6, spin = 0.9, thickness = 0.18 })
	flatRing(ctx, center, 9, 6.6, 0.25, ctx.palette.Core, 0.4)
	ctx.sound("Unsheath", 0.6, 0.6)
end

local function stopCage(ctx)
	local cage = ctx.state.cage
	if cage then
		cage.loop.stop = true
		for k = 1, #cage.beams do
			cage.beams[k].part:Destroy()
		end
		for k = 1, #cage.pylons do
			cage.pylons[k].part:Destroy()
		end
		ctx.state.cage = nil
	end
	local nodes = ctx.state.nodes
	if nodes then
		nodes.loop.stop = true
		for _, node in pairs(nodes.list) do
			sparks(ctx, node.ball.Position, nil, 12)
			node.ball:Destroy()
			node.core:Destroy()
		end
		ctx.state.nodes = nil
	end
end

-- tutti e sei i nodi scaricano insieme
function Scene.cageShock(ctx)
	local target = ctx.rigT.center()
	for i = 1, 6 do
		zap(ctx, nodePos(ctx, i), target, 0.4, 0.5, 1.0)
	end
	sparks(ctx, target, nil, 50)
	Vfx.flash(ctx, target, 9, ctx.palette.Core)
	Vfx.light(ctx, target, ctx.palette.Edge, 12, 36, 0.5)
	flatRing(ctx, feetOf(ctx, ctx.rigT), 1, 10, 0.45, ctx.palette.Edge, 0.5)
	Vfx.dust(ctx, feetOf(ctx, ctx.rigT), 10, 0.9)
	local torso = ctx.rigT.part("UpperTorso") or ctx.rigT.part("Torso")
	if torso then
		ctx.state.shockStream = Vfx.stream(ctx, torso, { rate = 46, speed = { 6, 16 }, life = { 0.2, 0.45 }, spread = 180, size = { { 0, 0.5 }, { 1, 0 } }, color = ctx.palette.Core, color2 = ctx.palette.Edge, accel = Vector3.new(0, 0, 0) })
	end
	ctx.shake(0.7)
	ctx.sound("Thunder", 0.7, 1.5)
	ctx.sound("Slash", 0.6, 0.8)
end

function Scene.cagePulse(ctx)
	local target = ctx.rigT.center()
	local rng = ctx.rng
	for _ = 1, 2 do
		zap(ctx, nodePos(ctx, rng:NextInteger(1, 6)), target, 0.28, 0.24, 0.9)
	end
	arcs(ctx, target, 3, 2.2, 0.08, ctx.palette.Core, 0.18)
	Vfx.light(ctx, target, ctx.palette.Edge, 6, 24, 0.25)
	ctx.shake(0.1)
	ctx.sound("Thunder", 0.2, 2.5)
end

---------------------------------------------------------------------
-- 4. DI SPALLE: CAMMINA, PUNTA A TERRA, PUNTA AL CIELO
---------------------------------------------------------------------
function Scene.appearWalk(ctx)
	local c = ctx.rigA.center()
	ctx.animate(0.18, function(a)
		ctx.fade("A", a)
		setSword(ctx, a, 1.5)
	end, function()
		ctx.fade("A", 1)
		setSword(ctx, 1, 1.5)
	end)
	groundArc(ctx, c, 1.8, 0.12, ctx.palette.Edge, 0.22)
	groundArc(ctx, c, 1.8, 0.1, ctx.palette.Core, 0.22)
	Vfx.flash(ctx, c, 3, ctx.palette.Core)
	ctx.state.lastTip = nil
	ctx.sound("Lunge", 0.35, 0.8)
end

-- la punta dello stocco striscia a terra: scintille e un graffio che resta acceso
function Scene.tipSparks(ctx)
	local tip = swordTip(ctx)
	local onGround = Vector3.new(tip.X, ctx.groundY + 0.08, tip.Z)
	sparks(ctx, onGround, Vector3.new(0, 1, 0), 8)
	local last = ctx.state.lastTip
	if last and (last - onGround).Magnitude > 0.1 then
		Vfx.line(ctx, { p0 = last, p1 = onGround, width = 0.14, color = ctx.palette.Edge, dur = 1.5, grow = 0.03, hold = 1.0 })
	end
	ctx.state.lastTip = onGround
	ctx.sound("Slash", 0.12, 2.6)
end

function Scene.pointTap(ctx)
	local tip = swordTip(ctx)
	local onGround = Vector3.new(tip.X, ctx.groundY + 0.1, tip.Z)
	flatRing(ctx, onGround, 0.3, 4, 0.4, ctx.palette.Edge, 0.2)
	sparks(ctx, onGround, Vector3.new(0, 1, 0), 12)
	for _ = 1, 3 do
		groundArc(ctx, onGround + Vector3.new(0, 0.4, 0), 2.4, 0.08, ctx.palette.Edge, 0.2)
	end
	ctx.sound("Boom", 0.3, 1.9)
end

-- le nuvole: tre giri fitti di palle scure che si sovrappongono (un banco a grumi) e
-- girano attorno a un occhio vuoto, proprio sopra al bersaglio: nell'occhio si apre il sigillo
function Scene.cloudsGather(ctx)
	local rng = ctx.rng
	local sky = P(ctx, ctx.move.SkyPoint, 9)
	local clouds = { list = {}, t = 0, alpha = 0, target = 1, wait = 0.3 }
	local rings = { { r = 25, n = 14, size = 20 }, { r = 38, n = 16, size = 26 }, { r = 54, n = 18, size = 33 } }
	for k = 1, #rings do
		local ring = rings[k]
		for i = 1, ring.n do
			local size = ring.size * rng:NextNumber(0.8, 1.2)
			clouds.list[#clouds.list + 1] = {
				part = Fx.part(ctx.folder, "Ball", Vector3.new(size, size, size), CFrame.new(sky), ctx.palette.Dark, Enum.Material.SmoothPlastic, 1),
				ang = (i / ring.n) * 2 * pi + rng:NextNumber(-0.12, 0.12),
				r = ring.r + rng:NextNumber(-2.5, 2.5),
				y = rng:NextNumber(-2, 2) + k * 3,
				size = size, lit = 0,
				speed = 0.55 - k * 0.12,
			}
		end
	end
	ctx.state.clouds = clouds
	clouds.loop = ctx.loop(function(dt)
		clouds.t = clouds.t + dt
		if clouds.alpha < clouds.target then
			clouds.alpha = math.min(clouds.target, clouds.alpha + dt / 0.9)
		elseif clouds.alpha > clouds.target then
			clouds.alpha = math.max(clouds.target, clouds.alpha - dt / 0.7)
		end
		for i = 1, #clouds.list do
			local c = clouds.list[i]
			local ang = c.ang + clouds.t * c.speed
			-- arrivano da lontano e si stringono attorno all'occhio
			local r = c.r * (1.6 - 0.6 * clouds.alpha)
			c.part.CFrame = CFrame.new(sky + Vector3.new(math.cos(ang) * r, c.y, math.sin(ang) * r))
			c.lit = math.max(0, c.lit - dt * 6)
			c.part.Color = ctx.palette.Dark:Lerp(ctx.palette.Edge, math.min(c.lit, 1) * 0.7)
			c.part.Transparency = 1 - 0.9 * clouds.alpha
		end
		-- lampi dentro alle nuvole
		clouds.wait = clouds.wait - dt
		if clouds.wait <= 0 and clouds.alpha > 0.5 and clouds.target > 0 then
			clouds.wait = rng:NextNumber(0.12, 0.3)
			local k = rng:NextInteger(1, #clouds.list)
			local a = clouds.list[k]
			local b = clouds.list[(k % #clouds.list) + 1]
			a.lit = 1
			b.lit = 0.7
			Vfx.bolt(ctx, { p0 = a.part.Position - Vector3.new(0, a.size * 0.45, 0), p1 = b.part.Position - Vector3.new(0, b.size * 0.45, 0), segments = 8, jitter = 3, thickness = 0.6, dur = 0.18, flickers = 3, color = ctx.palette.Edge })
		end
	end)
	ctx.grade({ Brightness = -0.18, Contrast = 0.3, Saturation = -0.14, TintColor = Color3.fromRGB(212, 218, 236) }, 0.8)
	ctx.sound("Thunder", 0.4, 0.6)
end

function Scene.cloudsClear(ctx)
	local clouds = ctx.state.clouds
	if not clouds then
		return
	end
	clouds.target = 0
	ctx.after(0.75, function()
		clouds.loop.stop = true
		for i = 1, #clouds.list do
			clouds.list[i].part:Destroy()
		end
	end)
	ctx.state.clouds = nil
end

function Scene.skyPoint(ctx)
	local tip = swordTip(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	Vfx.glint(ctx, tip, 7, 0.4, ctx.palette.Edge)
	-- un filo di luce dalla punta alle nuvole
	Vfx.bolt(ctx, { p0 = tip, p1 = tip + Vector3.new(0, 46, 0), segments = 12, jitter = 1.6, thickness = 0.3, dur = 0.6, flickers = 5, color = ctx.palette.Core })
	Vfx.line(ctx, { p0 = tip, p1 = tip + Vector3.new(0, 46, 0), width = 0.3, color = ctx.palette.Edge, dur = 0.7, grow = 0.12, hold = 0.2 })
	flatRing(ctx, feet, 1, 12, 0.5, ctx.palette.Edge, 0.5)
	ctx.after(0.1, function()
		flatRing(ctx, feet, 1, 8, 0.5, ctx.palette.Core, 0.3)
	end)
	for _ = 1, 4 do
		groundArc(ctx, ctx.rigA.center(), 3.5, 0.12, ctx.palette.Edge, 0.3)
	end
	Vfx.dust(ctx, feet, 10, 0.9)
	Vfx.light(ctx, tip, ctx.palette.Edge, 10, 34, 0.6)
	setSword(ctx, 1, 6)
	ctx.grade({ Brightness = -0.24, Contrast = 0.36, Saturation = -0.16, TintColor = Color3.fromRGB(204, 212, 234) }, 0.5)
	ctx.shake(0.35)
	ctx.sound("Unsheath", 0.8, 0.7)
	ctx.sound("Thunder", 0.5, 0.9)
end

-- il sigillo si apre sopra al bersaglio e la gabbia gli manda su la carica
function Scene.skySigil(ctx)
	local sky = P(ctx, ctx.move.SkyPoint)
	local flat = CFrame.new(sky) * ctx.stage.Rotation
	Vfx.sigil(ctx, { cf = flat, radius = 15, dur = 1.25, color = ctx.palette.Edge, points = 6, spin = 2.4, thickness = 0.5 })
	Vfx.sigil(ctx, { cf = flat * CFrame.new(0, -9, 0), radius = 8, dur = 1.15, color = ctx.palette.Hot, points = 3, spin = -3.2, thickness = 0.4 })
	Vfx.sigil(ctx, { cf = flat * CFrame.new(0, -17, 0), radius = 4, dur = 1.05, color = ctx.palette.Core, points = 6, spin = 4.5, thickness = 0.3 })
	for i = 1, 6 do
		local from = nodePos(ctx, i)
		Vfx.line(ctx, { p0 = from, p1 = sky + (from - sky) * 0.12, width = 0.3, color = ctx.palette.Edge, dur = 0.8, grow = 0.45, hold = 0.1 })
	end
	Vfx.converge(ctx, {
		getPos = function()
			return sky
		end,
		radius = 22, count = 40, dur = 0.7,
	})
	Vfx.light(ctx, sky, ctx.palette.Edge, 10, 70, 1.0)
	ctx.sound("Unsheath", 0.6, 0.45)
end

function Scene.skyCharge(ctx)
	local sky = P(ctx, ctx.move.SkyPoint)
	arcs(ctx, sky, 6, 14, 0.4, ctx.palette.Core, 0.3)
	Vfx.ring(ctx, { cf = CFrame.new(sky), r0 = 22, r1 = 2, dur = 0.3, thickness = 0.6, color = ctx.palette.Edge, ease = "quadIn" })
	setSword(ctx, 1, 8)
	ctx.shake(0.2)
	ctx.sound("Thunder", 0.4, 1.4)
end

---------------------------------------------------------------------
-- 5. IL GIUDIZIO
---------------------------------------------------------------------

-- la prima scarica: sottile, tutta spigoli, cerca il bersaglio
function Scene.leader(ctx)
	local sky = P(ctx, ctx.move.SkyPoint)
	local target = ctx.rigT.center()
	Vfx.bolt(ctx, { p0 = sky, p1 = target, segments = 16, jitter = 2.4, thickness = 0.22, dur = 0.16, flickers = 5, color = ctx.palette.Core })
	Vfx.glint(ctx, target, 5, 0.14, ctx.palette.Core)
	ctx.sound("Lunge", 0.5, 2.3)
end

local function skyBolt(ctx, foot, thickness, dur, color)
	local rng = ctx.rng
	local top = foot + Vector3.new(rng:NextNumber(-12, 12), 135, rng:NextNumber(-12, 12))
	Vfx.bolt(ctx, { p0 = top, p1 = foot, segments = 16, jitter = 7, thickness = thickness, dur = dur, flickers = 6, color = color })
	-- rami che scappano di lato a mezza altezza
	for _ = 1, 3 do
		local a = rng:NextNumber(0.25, 0.75)
		local from = top + (foot - top) * a + Vfx.randomUnit(rng) * 3
		local out = Vector3.new(rng:NextNumber(-1, 1), -rng:NextNumber(0.3, 0.9), rng:NextNumber(-1, 1))
		Vfx.bolt(ctx, { p0 = from, p1 = from + out.Unit * rng:NextNumber(14, 26), segments = 7, jitter = 2.4, thickness = thickness * 0.35, dur = dur * 0.8, flickers = 4, color = color })
	end
end

function Scene.judgement(ctx)
	local pos = ctx.point(0, 0.05, 0)
	local rng = ctx.rng
	stopCage(ctx)
	Vfx.stopStream(ctx, ctx.state.shockStream, 0.4)
	ctx.state.shockStream = nil

	-- la colonna
	Vfx.ray(ctx, { p0 = pos + Vector3.new(0, 135, 0), p1 = pos, radius = 4.6, dur = 0.8, grow = 0.04, color = ctx.palette.Edge })
	Vfx.pillar(ctx, { pos = pos, radius = 6.5, height = 210, dur = 0.95, color = ctx.palette.Edge })
	skyBolt(ctx, pos, 2.4, 0.55, ctx.palette.Core)
	skyBolt(ctx, pos + Vector3.new(1.5, 0, -1), 1.4, 0.6, ctx.palette.Edge)
	skyBolt(ctx, pos + Vector3.new(-1.2, 0, 1.4), 1.2, 0.65, ctx.palette.Hot)

	-- il terreno
	ctx.state.crater = Vfx.crater(ctx, { pos = pos, radius = 5.2, count = 11, color = ctx.ground.color, material = ctx.ground.material })
	Vfx.cracks(ctx, { pos = pos, count = 9, reach = { 10, 21 }, color = ctx.palette.Edge, width = 0.5, dur = 2.0 })
	for i = 1, 8 do
		local ang = (i / 8) * 2 * pi + rng:NextNumber(-0.3, 0.3)
		local reach = rng:NextNumber(11, 19)
		Vfx.bolt(ctx, {
			p0 = pos + Vector3.new(0, 0.3, 0),
			p1 = pos + Vector3.new(math.cos(ang) * reach, 0.3, math.sin(ang) * reach),
			segments = 7, jitter = 1.3, thickness = 0.45, dur = 0.6, flickers = 4, color = ctx.palette.Core,
		})
	end
	flatRing(ctx, pos, 2, 26, 0.55, ctx.palette.Core, 1.2)
	ctx.after(0.08, function()
		flatRing(ctx, pos, 2, 19, 0.6, ctx.palette.Edge, 0.9)
	end)
	ctx.after(0.16, function()
		flatRing(ctx, pos, 2, 34, 0.8, ctx.palette.Hot, 0.6)
	end)
	Vfx.shock(ctx, CFrame.new(pos), 56, ctx.palette.Edge)
	Vfx.debris(ctx, { pos = pos, count = 30, power = 62, color = ctx.ground.color, material = ctx.ground.material, dur = 1.8 })
	Vfx.dust(ctx, pos, 34, 2.2)
	sparks(ctx, pos + Vector3.new(0, 1.5, 0), Vector3.new(0, 1, 0), 120)
	Vfx.flash(ctx, pos + Vector3.new(0, 3, 0), 24, ctx.palette.Core)
	Vfx.light(ctx, pos + Vector3.new(0, 5, 0), ctx.palette.Edge, 22, 95, 1.0)

	local clouds = ctx.state.clouds
	if clouds then
		for i = 1, #clouds.list do
			clouds.list[i].lit = 1.6
		end
	end
	setSword(ctx, 1, 4)

	-- il lampo bianco arriva DOPO gli impact frame (se no li copre)
	local wait = MoveKit.seqDuration(ctx.move.Impact.judge)
	ctx.grade({ Brightness = 0.16, Contrast = 0.2, Saturation = -0.2, TintColor = Color3.fromRGB(255, 250, 226) }, 0.08)
	ctx.after(wait + 0.02, function()
		ctx.screenFlash("white", 0.85, 0.5)
		ctx.grade({ Brightness = -0.1, Contrast = 0.24, Saturation = -0.12, TintColor = Color3.fromRGB(224, 228, 238) }, 0.8)
	end)
	ctx.shake(1.8)
	ctx.sound("Thunder", 1, 0.55)
	ctx.sound("Boom", 1, 0.5)
	ctx.sound("Thunder", 0.8, 1.2)
end

-- le scariche di ritorno, sempre piu' deboli
function Scene.afterBolt(ctx, ev)
	local rng = ctx.rng
	local k = ev.k or 1
	local pos = ctx.point(rng:NextNumber(-2.5, 2.5), 0.05, rng:NextNumber(-2.5, 2.5))
	local color = ctx.palette.Core
	if k % 2 == 0 then
		color = ctx.palette.Edge
	end
	skyBolt(ctx, pos, 1.6 / k, 0.4, color)
	Vfx.ray(ctx, { p0 = pos + Vector3.new(0, 135, 0), p1 = pos, radius = 1.8 / k, dur = 0.35, grow = 0.03, color = ctx.palette.Edge })
	flatRing(ctx, pos, 1, 16 / k + 6, 0.45, color, 0.6)
	sparks(ctx, pos + Vector3.new(0, 1, 0), Vector3.new(0, 1, 0), 40)
	Vfx.light(ctx, pos + Vector3.new(0, 4, 0), ctx.palette.Edge, 14, 70, 0.4)
	local clouds = ctx.state.clouds
	if clouds then
		for i = 1, #clouds.list do
			clouds.list[i].lit = 1
		end
	end
	ctx.screenFlash("white", 0.4 / k, 0.2)
	ctx.shake(0.8 / k)
	ctx.sound("Thunder", 0.8 / k, 0.7 + 0.25 * k)
end

function Scene.smoke(ctx)
	local torso = ctx.rigT.part("UpperTorso") or ctx.rigT.part("Torso")
	if torso then
		local stream = Vfx.stream(ctx, torso, {
			texture = ctx.textures.Smoke, rate = 12, speed = { 2, 5 }, life = { 1.0, 1.8 }, spread = 24,
			size = { { 0, 0.9 }, { 1, 4 } }, color = Color3.fromRGB(120, 122, 132), color2 = Color3.fromRGB(40, 42, 52),
			accel = Vector3.new(0, 3, 0),
		})
		ctx.after(1.9, function()
			Vfx.stopStream(ctx, stream, 2)
		end)
	end
	Vfx.dust(ctx, ctx.point(0, 0.3, 0.3), 14, 1.4, Color3.fromRGB(70, 70, 82))
end

-- le ultime scintille sul corpo
function Scene.twitch(ctx)
	local c = ctx.rigT.center()
	arcs(ctx, c, 3, 1.8, 0.07, ctx.palette.Edge, 0.16)
	groundArc(ctx, c, 2.5, 0.08, ctx.palette.Core, 0.18)
	Vfx.light(ctx, c, ctx.palette.Edge, 4, 14, 0.2)
	ctx.sound("Thunder", 0.14, 2.8)
end

---------------------------------------------------------------------
-- 6. FINE
---------------------------------------------------------------------
function Scene.flick(ctx)
	local tip = swordTip(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	sparks(ctx, tip, Vector3.new(0, -1, 0), 18)
	for _ = 1, 4 do
		groundArc(ctx, tip, 2.2, 0.09, ctx.palette.Edge, 0.22)
	end
	flatRing(ctx, feet, 1, 6, 0.35, ctx.palette.Edge, 0.25)
	setSword(ctx, 1, 2)
	ctx.sound("Slash", 0.5, 1.7)
end

-- la carica rimasta corre lungo la lama
function Scene.bladeArcs(ctx)
	local sword = ctx.sword
	if not sword then
		return
	end
	local base = sword.base.WorldPosition
	local tip = sword.tip.WorldPosition
	Vfx.bolt(ctx, { p0 = base, p1 = tip, segments = 7, jitter = 0.28, thickness = 0.09, dur = 0.2, flickers = 3, color = ctx.palette.Edge })
	sparks(ctx, tip, nil, 6)
	groundArc(ctx, tip, 1.2, 0.06, ctx.palette.Core, 0.16)
	ctx.sound("Thunder", 0.1, 3)
end

return Scene
