--[[
	SCENA: "Fenice Cremisi" - cosa succede a ogni evento della mossa.
	Ogni funzione corrisponde a un "name" negli Events di Shared/Moves/Fenice.
	(gli eventi comuni a tutte le mosse stanno in Director)
]]

local Client = script.Parent.Parent
local Fx = require(Client.Fx)
local Vfx = require(Client.Vfx)
local K = require(Client.SceneKit)

local Scene = {}

local pi = math.pi
local rad = math.rad
local swordTip = K.swordTip
local swordMid = K.swordMid
local feetOf = K.feetOf
local flatRing = K.flatRing

---------------------------------------------------------------------
-- aiuti locali
---------------------------------------------------------------------

-- punto dello stage scritto come tabella { x, y, z } -> mondo
local function P(ctx, t)
	return ctx.point(t[1], t[2], t[3])
end

-- vampata: lingue di fuoco che salgono
local function flames(ctx, pos, count, scale)
	Vfx.burst(ctx, {
		cf = CFrame.new(pos),
		count = count,
		texture = ctx.textures.Fire,
		color = Fx.cs(ctx.palette.Core, ctx.palette.Edge, ctx.palette.Hot),
		size = { { 0, 1.2 * scale }, { 0.4, 2.6 * scale }, { 1, 0.4 * scale } },
		transparency = { { 0, 0.1 }, { 0.6, 0.4 }, { 1, 1 } },
		life = { 0.35, 0.8 },
		speed = { 4 * scale, 14 * scale },
		spread = 50,
		accel = Vector3.new(0, 14, 0),
		drag = 2,
		brightness = 3,
		rotSpeed = 90,
	})
end

-- piume di fuoco: lamine che svolazzano
local function feathers(ctx, pos, count, power, o)
	o = o or {}
	Vfx.shards(ctx, {
		pos = pos, count = count, power = power,
		size = { 0.45, 1.0 }, thin = 0.12,
		colors = { ctx.palette.Edge, ctx.palette.Hot, ctx.palette.Gold },
		up = o.up or 8, gravity = o.gravity or 10, drag = o.drag or 1.4,
		flutter = o.flutter or 5, spread = o.spread or 1.5, dur = o.dur or 2.0,
		dir = o.dir, cone = o.cone, ground = o.ground,
	})
end

-- la fiamma che corre lungo la lama (resta accesa finche' non la spegne "fireOut")
local function lightBlade(ctx)
	local sword = ctx.sword
	if not sword or ctx.state.bladeFire then
		return
	end
	ctx.state.bladeFire = Vfx.stream(ctx, sword.blade, {
		texture = ctx.textures.Fire, rate = 46, speed = { 2, 6 }, life = { 0.3, 0.6 }, spread = 30,
		size = { { 0, 1.5 }, { 1, 0 } }, color = ctx.palette.Edge, color2 = ctx.palette.Hot,
	})
end

-- mezzaluna verticale davanti all'attaccante (piano che contiene "avanti" e "su").
-- tilt = gradi: 0 = centrata in avanti, positivo = verso l'alto
local function verticalCrescent(ctx, x, y, z, tilt, o)
	o.cf = ctx.frame(x, y, z) * CFrame.Angles(rad(tilt), 0, 0) * CFrame.Angles(0, 0, pi / 2)
	Vfx.crescent(ctx, o)
end

-- Il lampo a tutto schermo sta SOPRA gli impact frame e li slava: negli eventi che hanno una
-- sequenza ("impact") lo faccio partire quando la sequenza e' finita, cosi' il mondo "torna" nel lampo.
local function flashAfterImpact(ctx, ev, color, alpha, dur)
	local ticks = 0
	local seq = ev and ev.impact and ctx.move.Impact[ev.impact]
	if seq then
		for i = 1, #seq do
			ticks = ticks + (seq[i].n or 1)
		end
	end
	ctx.after(ticks / 60, function()
		ctx.screenFlash(color, alpha, dur)
	end)
end

-- la picchiata: direzione (mondo) dall'apice al punto d'impatto
local function diveDir(ctx)
	return (P(ctx, ctx.move.CrashPoint) - P(ctx, ctx.move.Apex)).Unit
end

---------------------------------------------------------------------
-- 1. LA METEORA
---------------------------------------------------------------------
function Scene.embersRise(ctx)
	ctx.bars(0.11, 0.45)
	ctx.grade({ Brightness = -0.04, Contrast = 0.16, Saturation = -0.1, TintColor = Color3.fromRGB(255, 222, 190) }, 0.6)
	local feet = feetOf(ctx, ctx.rigA)
	local host = Fx.host(ctx.folder, CFrame.new(feet))
	host.Size = Vector3.new(6, 0.2, 6)
	local stream = Vfx.stream(ctx, host, {
		rate = 40, speed = { 3, 9 }, life = { 0.7, 1.4 }, spread = 14,
		color = ctx.palette.Edge, color2 = ctx.palette.Hot, size = { { 0, 0.5 }, { 1, 0 } },
	})
	ctx.after(1.3, function()
		Vfx.stopStream(ctx, stream, 1.5)
	end)
	flatRing(ctx, feet, 8, 1, 0.6, ctx.palette.Edge, 0.4)
	ctx.sound("Unsheath", 0.4, 0.5)
end

function Scene.skyCall(ctx)
	local hand = ctx.rigA.rightHand()
	local pos = ctx.rigA.center() + Vector3.new(0, 3, 0)
	if hand then
		pos = hand.Position
	end
	Vfx.glint(ctx, pos + Vector3.new(0, 0.6, 0), 5, 0.3, ctx.palette.Gold)
	Vfx.sigil(ctx, { cf = CFrame.new(feetOf(ctx, ctx.rigA) + Vector3.new(0, 17, 0)), radius = 7, dur = 0.75, color = ctx.palette.Edge, points = 6, spin = 3 })
	Vfx.line(ctx, { p0 = pos, p1 = pos + Vector3.new(0, 60, 0), width = 0.5, color = ctx.palette.Gold, dur = 0.5, grow = 0.2 })
	ctx.sound("Lunge", 0.4, 1.8)
end

-- lo spadone-meteora: una spada di luce che scende lungo l'asse in cui restera' piantata
function Scene.meteorFall(ctx)
	local planted = ctx.move.Planted
	local hilt = P(ctx, planted.hilt)
	local dir = K.dir(ctx, planted.dir[1], planted.dir[2], planted.dir[3]).Unit
	local edge = K.dir(ctx, planted.edge[1], planted.edge[2], planted.edge[3]).Unit
	local length = 8.9
	if ctx.sword then
		length = ctx.sword.length
	end
	-- la spada di luce parte dal pomolo: 1.1 dietro l'impugnatura
	local cf = CFrame.lookAt(hilt - dir * 1.1, hilt + dir, -edge)
	local ghost = Vfx.spectralSword(ctx, { length = length + 1.1, width = 1.5, color = ctx.palette.Edge })
	ctx.state.planted = { api = ghost, cf = cf }
	local far = 170
	local fall = 0.37
	ctx.animate(fall, function(a)
		ghost.set(cf * CFrame.new(0, 0, far * (1 - a) * (1 - a)), 1)
	end, function()
		ghost.set(cf, 1)
	end)
	-- la coda della cometa
	local sky = hilt - dir * far
	Vfx.ray(ctx, { p0 = sky, p1 = hilt, radius = 1.0, dur = 0.8, color = ctx.palette.Edge, grow = fall })
	Vfx.line(ctx, { p0 = sky, p1 = hilt + dir * 4, width = 2.6, color = ctx.palette.Hot, dur = 0.7, grow = fall * 0.5, hold = 0.1 })
	ctx.sound("Thunder", 0.6, 1.5)
end

function Scene.meteorLand(ctx, ev)
	local planted = ctx.move.Planted
	local entry = P(ctx, ctx.move.Entry)
	local dir = K.dir(ctx, planted.dir[1], planted.dir[2], planted.dir[3]).Unit
	Vfx.debris(ctx, { pos = entry, count = 14, power = 40, scale = 0.7, color = ctx.ground.color, material = ctx.ground.material, dur = 1.3 })
	flatRing(ctx, entry, 1, 15, 0.5, ctx.palette.Core, 0.9)
	ctx.after(0.07, function()
		flatRing(ctx, entry, 1, 10, 0.55, ctx.palette.Edge, 0.7)
	end)
	Vfx.shock(ctx, CFrame.new(entry), 28, ctx.palette.Edge)
	Vfx.pillar(ctx, { pos = entry, radius = 1.5, height = 46, dur = 0.45 })
	Vfx.cracks(ctx, { pos = entry, count = 7, reach = { 4, 8 }, color = ctx.palette.Edge, width = 0.3, dur = 2.6 })
	Vfx.dust(ctx, entry, 20, 1.4)
	Vfx.sparks(ctx, entry + Vector3.new(0, 0.5, 0), -dir + Vector3.new(0, 0.6, 0), 60, ctx.palette.Edge)
	Vfx.sparks(ctx, entry + Vector3.new(0, 0.5, 0), Vector3.new(0, 1, 0), 30, ctx.palette.Hot)
	flames(ctx, entry, 16, 1.2)
	Vfx.flash(ctx, entry + Vector3.new(0, 1, 0), 14, ctx.palette.Core)
	Vfx.light(ctx, entry + Vector3.new(0, 2, 0), ctx.palette.Edge, 14, 46, 0.6)
	-- la lama piantata resta rovente
	local host = Fx.host(ctx.folder, CFrame.new(P(ctx, planted.hilt) + dir * 3.4))
	host.Size = Vector3.new(0.6, 0.6, 5)
	ctx.state.plantFire = Vfx.stream(ctx, host, {
		texture = ctx.textures.Fire, rate = 34, speed = { 3, 7 }, life = { 0.4, 0.8 }, spread = 24,
		size = { { 0, 1.6 }, { 1, 0 } }, color = ctx.palette.Edge, color2 = ctx.palette.Hot,
	})
	ctx.shake(0.95)
	flashAfterImpact(ctx, ev, "gold", 0.45, 0.3)
	ctx.sound("Boom", 1, 0.7)
	ctx.sound("Thunder", 0.7, 0.9)
end

---------------------------------------------------------------------
-- 2. LO STRAPPO E L'ACCENSIONE
---------------------------------------------------------------------
function Scene.grabHilt(ctx)
	local hilt = P(ctx, ctx.move.Planted.hilt)
	Vfx.flash(ctx, hilt, 7, ctx.palette.Core)
	Vfx.light(ctx, hilt, ctx.palette.Edge, 10, 30, 0.4)
	Vfx.converge(ctx, {
		getPos = function()
			return swordMid(ctx)
		end,
		radius = 7, count = 18, dur = 0.24,
	})
	-- la spada di luce diventa quella vera
	local planted = ctx.state.planted
	if planted then
		ctx.state.planted = nil
		ctx.animate(0.14, function(a)
			planted.api.set(planted.cf, 1 - a)
		end, function()
			planted.api.destroy()
		end)
	end
	local sword = ctx.sword
	if sword then
		ctx.animate(0.16, function(a)
			sword.setAlpha(a)
			sword.setGlow(6 * (1 - a) + 2.5)
		end, function()
			sword.setAlpha(1)
			sword.setGlow(2.5)
		end)
	end
	Vfx.stopStream(ctx, ctx.state.plantFire, 0.6)
	ctx.state.plantFire = nil
	ctx.shake(0.2)
	ctx.sound("Unsheath", 0.8, 0.6)
end

-- la lama esce dal terreno salendo: lo squarcia
function Scene.groundRip(ctx)
	local entry = P(ctx, ctx.move.Entry)
	verticalCrescent(ctx, 0.6, 3.4, 12.2, 38, { arc = 150, r0 = 4, r1 = 9.5, width = 2.6, dur = 0.34 })
	Vfx.debris(ctx, { pos = entry, count = 9, power = 32, scale = 0.6, color = ctx.ground.color, material = ctx.ground.material, dur = 1.1 })
	Vfx.dust(ctx, entry, 12, 1.1)
	Vfx.sparks(ctx, entry + Vector3.new(0, 0.4, 0), K.dir(ctx, 0, 0.7, -0.7), 40, ctx.palette.Edge)
	Vfx.line(ctx, { p0 = entry, p1 = entry + K.dir(ctx, 0, 0.2, -6), width = 0.9, color = ctx.palette.Edge, dur = 0.9, grow = 0.08, hold = 0.3 })
	flames(ctx, entry, 12, 1)
	lightBlade(ctx)
	ctx.shake(0.5)
	ctx.sound("Slash", 0.9, 0.7)
end

function Scene.ignite(ctx, ev)
	local feet = feetOf(ctx, ctx.rigA)
	local tip = swordTip(ctx)
	local mid = swordMid(ctx)
	Vfx.pillar(ctx, { pos = feet, radius = 2.8, height = 150, dur = 0.75 })
	flatRing(ctx, feet, 1, 17, 0.55, ctx.palette.Core, 0.9)
	ctx.after(0.08, function()
		flatRing(ctx, feet, 1, 12, 0.6, ctx.palette.Edge, 0.7)
	end)
	Vfx.shock(ctx, CFrame.new(feet), 32, ctx.palette.Edge)
	Vfx.sparks(ctx, tip, Vector3.new(0, 1, 0), 50, ctx.palette.Edge)
	Vfx.sparks(ctx, mid, nil, 30, ctx.palette.Hot)
	flames(ctx, mid, 22, 1.5)
	flames(ctx, feet, 16, 1.2)
	Vfx.flash(ctx, tip, 12, ctx.palette.Core)
	Vfx.dust(ctx, feet, 14, 1.2)
	Vfx.light(ctx, mid, ctx.palette.Edge, 14, 50, 0.7)
	feathers(ctx, mid, 18, 16, { up = 12, dur = 1.6 })
	lightBlade(ctx)
	if ctx.sword then
		local sword = ctx.sword
		ctx.animate(0.5, function(a)
			sword.setGlow(8 * (1 - a) + 2.5)
		end, nil)
	end
	ctx.grade({ Brightness = -0.02, Contrast = 0.24, Saturation = 0.05, TintColor = Color3.fromRGB(255, 208, 160) }, 0.25)
	ctx.shake(0.85)
	flashAfterImpact(ctx, ev, "gold", 0.5, 0.3)
	ctx.sound("Thunder", 0.9, 0.6)
	ctx.sound("Boom", 0.6, 1.3)
end

function Scene.heatUp(ctx)
	Vfx.converge(ctx, {
		getPos = function()
			return swordMid(ctx)
		end,
		radius = 8, count = 22, dur = 0.26,
	})
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 8, 1.5, 0.3, ctx.palette.Edge, 0.4)
	Vfx.dust(ctx, feet, 8, 0.7)
	ctx.grade({ Brightness = -0.08, Contrast = 0.28, Saturation = 0, TintColor = Color3.fromRGB(255, 196, 150) }, 0.3)
	ctx.shake(0.15)
end

---------------------------------------------------------------------
-- 3. RINCORSA E SPAZZATA
---------------------------------------------------------------------
function Scene.runStart(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	Vfx.dust(ctx, feet, 14, 1)
	Vfx.ring(ctx, { cf = CFrame.new(ctx.rigA.center()) * ctx.stage.Rotation * CFrame.Angles(pi / 2, 0, 0), r0 = 1, r1 = 8, dur = 0.35, thickness = 0.6, color = ctx.palette.Edge })
	ctx.state.lastDrag = nil
	ctx.shake(0.3)
	ctx.sound("Lunge", 0.8, 0.8)
end

-- la punta striscia a terra: scintille e una riga rovente
function Scene.dragSparks(ctx)
	local tip = swordTip(ctx)
	local ground = Vector3.new(tip.X, ctx.groundY + 0.12, tip.Z)
	Vfx.sparks(ctx, ground, K.dir(ctx, 0, 0.8, 0.6), 14, ctx.palette.Hot)
	Vfx.dust(ctx, ground, 3, 0.5)
	flames(ctx, ground, 4, 0.6)
	local last = ctx.state.lastDrag
	if last then
		Vfx.line(ctx, { p0 = last, p1 = ground, width = 0.5, color = ctx.palette.Edge, dur = 0.8, grow = 0.02, hold = 0.35 })
	end
	ctx.state.lastDrag = ground
	ctx.shake(0.1)
end

function Scene.fireSweep(ctx)
	local target = ctx.rigT.center()
	-- la falce attorno all'attaccante
	Vfx.crescent(ctx, { cf = ctx.frame(0.4, 3.1, 6.4), arc = 210, r0 = 5, r1 = 10.5, width = 3.6, dur = 0.34 })
	-- l'onda di fuoco che parte, attraversa il bersaglio e continua
	Vfx.crescent(ctx, { cf = ctx.frame(0.4, 3.1, 3), arc = 150, r0 = 6, r1 = 9.5, width = 3.2, dur = 0.6, color = ctx.palette.Hot, move = K.dir(ctx, 0, 0, -32) })
	Vfx.crescent(ctx, { cf = ctx.frame(0.4, 2.0, 3), arc = 120, r0 = 5, r1 = 7.5, width = 2, dur = 0.5, color = ctx.palette.Gold, move = K.dir(ctx, 0, 0, -24) })
	Vfx.sparks(ctx, target, K.dir(ctx, -1, 0.2, -0.4), 60, ctx.palette.Edge)
	Vfx.flash(ctx, target, 10, ctx.palette.Core)
	Vfx.light(ctx, target, ctx.palette.Edge, 12, 34, 0.4)
	flames(ctx, target, 14, 1.2)
	for i = 0, 4 do
		ctx.after(i * 0.03, function()
			local p = ctx.point(-3 + i * 1.5, 0.2, -1 - i * 3)
			Vfx.dust(ctx, p, 4, 0.7)
			flames(ctx, p, 3, 0.8)
		end)
	end
	feathers(ctx, target, 10, 22, { dir = K.dir(ctx, -1, 0.3, -0.5), cone = 0.6, dur = 1.4 })
	ctx.shake(0.9)
	ctx.sound("Slash", 1, 0.7)
	ctx.sound("Boom", 0.5, 1.1)
end

---------------------------------------------------------------------
-- 4. LO SCHIANTO
---------------------------------------------------------------------
function Scene.hopUp(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	Vfx.dust(ctx, feet, 10, 0.9)
	flatRing(ctx, feet, 1, 8, 0.35, ctx.palette.Edge, 0.5)
	ctx.shake(0.25)
	ctx.sound("Lunge", 0.7, 1.1)
end

function Scene.overheadCharge(ctx)
	Vfx.glint(ctx, swordTip(ctx), 9, 0.26, ctx.palette.Gold)
	Vfx.converge(ctx, {
		getPos = function()
			return swordMid(ctx)
		end,
		radius = 7, count = 14, dur = 0.16,
	})
	Vfx.light(ctx, swordMid(ctx), ctx.palette.Edge, 8, 30, 0.3)
	if ctx.sword then
		ctx.sword.setGlow(6)
	end
	ctx.sound("Lunge", 0.5, 1.6)
end

function Scene.smashDown(ctx, ev)
	local p = P(ctx, ctx.move.SmashPoint)
	local along = K.dir(ctx, 0, 0, -1)
	verticalCrescent(ctx, 0.4, 3.6, 5.0, 20, { arc = 170, r0 = 5, r1 = 10.5, width = 3.4, dur = 0.36 })
	Vfx.debris(ctx, { pos = p, count = 18, power = 46, color = ctx.ground.color, material = ctx.ground.material, dur = 1.4 })
	Vfx.shock(ctx, CFrame.new(p), 34, ctx.palette.Edge)
	flatRing(ctx, p, 1, 16, 0.5, ctx.palette.Core, 1)
	ctx.after(0.07, function()
		flatRing(ctx, p, 1, 22, 0.6, ctx.palette.Hot, 0.7)
	end)
	Vfx.cracks(ctx, { pos = p, count = 7, reach = { 5, 10 }, color = ctx.palette.Edge, dur = 2.2 })
	Vfx.dust(ctx, p, 22, 1.6)
	Vfx.sparks(ctx, p + Vector3.new(0, 0.6, 0), Vector3.new(0, 1, 0), 60, ctx.palette.Edge)
	Vfx.flash(ctx, p + Vector3.new(0, 1.5, 0), 14, ctx.palette.Core)
	Vfx.light(ctx, p + Vector3.new(0, 2, 0), ctx.palette.Edge, 14, 50, 0.5)
	-- il terreno erutta in fila: tre file di lingue di fuoco, una dentro l'altra
	Vfx.spikes(ctx, {
		pos = p, line = along * 14, count = 9, radius = 0.7, height = { 4.5, 9.5 }, width = 1.9, lean = 8,
		color = ctx.palette.Edge, rise = 0.1, hold = 0.45, fall = 0.3, stagger = 0.03,
	})
	Vfx.spikes(ctx, {
		pos = p, line = along * 14, count = 9, radius = 0.4, height = { 2.5, 5.5 }, width = 0.9, lean = 6,
		color = ctx.palette.Core, rise = 0.1, hold = 0.4, fall = 0.3, stagger = 0.03,
	})
	Vfx.spikes(ctx, {
		pos = p, line = along * 13, count = 8, radius = 2.0, height = { 2, 5 }, width = 1.4, lean = 16,
		color = ctx.palette.Hot, rise = 0.12, hold = 0.35, fall = 0.3, stagger = 0.035,
	})
	for i = 0, 3 do
		ctx.after(0.04 + i * 0.06, function()
			local q = p + along * (1.5 + i * 3.6)
			Vfx.pillar(ctx, { pos = q, radius = 1.2, height = 28, dur = 0.45 })
			flames(ctx, q, 8, 1.4)
			Vfx.dust(ctx, q, 5, 1)
		end)
	end
	if ctx.sword then
		ctx.sword.setGlow(2.5)
	end
	ctx.shake(1.2)
	flashAfterImpact(ctx, ev, "white", 0.4, 0.22)
	ctx.sound("Boom", 1, 0.6)
	ctx.sound("Thunder", 0.7, 0.9)
end

-- le fiamme arrivano sotto il bersaglio e lo sbalzano in aria
function Scene.eruptHit(ctx)
	local target = ctx.rigT.center()
	local feet = feetOf(ctx, ctx.rigT)
	Vfx.pillar(ctx, { pos = feet, radius = 2.1, height = 44, dur = 0.5 })
	Vfx.flash(ctx, target, 10, ctx.palette.Core)
	Vfx.sparks(ctx, target, Vector3.new(0, 1, 0), 50, ctx.palette.Edge)
	flames(ctx, feet, 18, 1.6)
	Vfx.light(ctx, target, ctx.palette.Hot, 10, 34, 0.4)
	Vfx.afterimage(ctx, ctx.target, ctx.palette.Hot, 0.35)
	feathers(ctx, target, 12, 20, { up = 16, dur = 1.5 })
	ctx.shake(0.7)
	ctx.sound("Boom", 0.8, 0.9)
end

---------------------------------------------------------------------
-- 5. IL VORTICE
---------------------------------------------------------------------
function Scene.coilCharge(ctx)
	Vfx.converge(ctx, {
		getPos = function()
			return swordMid(ctx)
		end,
		radius = 6, count = 14, dur = 0.12,
	})
	flatRing(ctx, feetOf(ctx, ctx.rigA), 7, 1, 0.14, ctx.palette.Hot, 0.4)
	if ctx.sword then
		ctx.sword.setGlow(5)
	end
end

function Scene.whirlStart(ctx)
	Vfx.tornado(ctx, {
		getPos = function()
			return feetOf(ctx, ctx.rigA)
		end,
		height = 12, r0 = 4, r1 = 8.5, dur = 1.1, color = ctx.palette.Edge, color2 = ctx.palette.Gold,
		strands = 3, turns = 1.1, spin = 17, width = 0.55,
	})
	-- braci dalla punta della lama finche' gira
	local clock = 0
	ctx.state.whirlLoop = ctx.loop(function(dt)
		clock = clock + dt
		if clock >= 0.045 then
			clock = 0
			local tip = swordTip(ctx)
			Vfx.sparks(ctx, tip, Vector3.new(0, 1, 0), 5, ctx.palette.Hot)
			flames(ctx, tip, 2, 0.9)
		end
	end)
	Vfx.dust(ctx, feetOf(ctx, ctx.rigA), 14, 1.1)
	ctx.shake(0.3)
	ctx.sound("Lunge", 0.9, 0.7)
end

function Scene.whirlHit(ctx, ev)
	local i = ev.index
	local c = ctx.rigA.center()
	local target = ctx.rigT.center()
	local color = ctx.palette.Edge
	if i % 2 == 0 then
		color = ctx.palette.Hot
	end
	-- un giro intero di fuoco all'altezza della lama
	Vfx.crescent(ctx, {
		cf = CFrame.new(c + Vector3.new(0, 0.6, 0)) * ctx.stage.Rotation * CFrame.Angles(0, rad(40 * i), 0),
		arc = 320, r0 = 6, r1 = 10.5, width = 2.6, dur = 0.3, color = color,
	})
	flatRing(ctx, feetOf(ctx, ctx.rigA), 2, 13, 0.4, ctx.palette.Gold, 0.5)
	K.hit(ctx, {
		color = color, sparks = 40, sparkDir = K.dir(ctx, -1, 0.5, 0.2), flash = 7 + i,
		shake = 0.5 + 0.12 * i, pitch = 0.8 + i * 0.12, volume = 0.85,
	})
	flames(ctx, target, 10, 1.1)
	Vfx.dust(ctx, feetOf(ctx, ctx.rigA), 6, 0.9)
	if i == 3 then
		-- il vortice si stringe sul bersaglio e lo porta su
		if ctx.state.whirlLoop then
			ctx.state.whirlLoop.stop = true
			ctx.state.whirlLoop = nil
		end
		Vfx.tornado(ctx, {
			getPos = function()
				return ctx.rigT.center() - Vector3.new(0, 4, 0)
			end,
			height = 11, r0 = 1.5, r1 = 5, dur = 1.0, color = ctx.palette.Hot, color2 = ctx.palette.Core,
			strands = 3, turns = 1.6, spin = 20, width = 0.6,
		})
		local air = P(ctx, ctx.move.AirPoint)
		Vfx.line(ctx, { p0 = feetOf(ctx, ctx.rigT), p1 = air + Vector3.new(0, 4, 0), width = 1.5, color = ctx.palette.Edge, dur = 0.5, grow = 0.1 })
		Vfx.pillar(ctx, { pos = feetOf(ctx, ctx.rigT), radius = 1.6, height = 30, dur = 0.5 })
		feathers(ctx, target, 16, 24, { up = 20, dur = 1.8 })
		ctx.sound("Boom", 0.7, 1.2)
	end
end

---------------------------------------------------------------------
-- 6. IL SALTO E LE ALI
---------------------------------------------------------------------
function Scene.squatCharge(ctx)
	Vfx.converge(ctx, {
		getPos = function()
			return ctx.rigA.center()
		end,
		radius = 9, count = 20, dur = 0.14,
	})
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 9, 1, 0.15, ctx.palette.Edge, 0.5)
	Vfx.dust(ctx, feet, 8, 0.8)
	if ctx.sword then
		ctx.sword.setGlow(5)
	end
end

function Scene.leapBurst(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 1, 14, 0.45, ctx.palette.Core, 0.8)
	ctx.after(0.06, function()
		flatRing(ctx, feet, 1, 9, 0.5, ctx.palette.Edge, 0.6)
	end)
	Vfx.shock(ctx, CFrame.new(feet), 26, ctx.palette.Edge)
	Vfx.dust(ctx, feet, 18, 1.3)
	Vfx.debris(ctx, { pos = feet, count = 8, power = 30, scale = 0.6, color = ctx.ground.color, material = ctx.ground.material, dur = 1.1 })
	Vfx.line(ctx, { p0 = feet, p1 = P(ctx, ctx.move.Apex), width = 1.4, color = ctx.palette.Edge, dur = 0.65, grow = 0.3 })
	flames(ctx, feet, 12, 1.3)
	ctx.shake(0.6)
	ctx.sound("Lunge", 1, 0.7)
	ctx.sound("Boom", 0.5, 1.4)
end

-- il sole dietro di lui (visto dalla camera delle ali)
function Scene.sunRise(ctx)
	local sun = P(ctx, ctx.move.SunPoint)
	local cam = P(ctx, ctx.move.WingCam)
	Vfx.orb(ctx, { pos = sun, r0 = 10, r1 = 13, dur = 1.0, color = ctx.palette.Gold, tr0 = 0.05, tr1 = 0.7, ease = "quadOut" })
	Vfx.ring(ctx, { cf = CFrame.lookAt(sun, cam) * CFrame.Angles(pi / 2, 0, 0), r0 = 13, r1 = 22, dur = 0.9, thickness = 1.2, color = ctx.palette.Edge, ease = "quadOut" })
	ctx.grade({ Brightness = 0.03, Contrast = 0.3, Saturation = 0.1, TintColor = Color3.fromRGB(255, 212, 150) }, 0.2)
end

-- la base per disegnare le ali: centro, verso la camera, destra e alto sullo schermo
local function wingBasis(ctx)
	local pos = ctx.rigA.center()
	local n = (P(ctx, ctx.move.WingCam) - pos).Unit
	local right = K.dir(ctx, 1, 0, 0)
	right = (right - n * right:Dot(n)).Unit
	local up = n:Cross(right)
	if up.Y < 0 then
		up = -up
	end
	return pos, n, right, up
end

-- un ventaglio di penne di luce per lato
local function wingFan(ctx, reach, count, dur)
	local pos, _, right, up = wingBasis(ctx)
	local colors = { ctx.palette.Gold, ctx.palette.Edge, ctx.palette.Hot }
	for side = -1, 1, 2 do
		for k = 1, count do
			local e = rad(-14 + k * (62 / count))
			local dir = (right * (side * math.cos(e)) + up * math.sin(e)).Unit
			Vfx.line(ctx, {
				p0 = pos + dir * 1.2, p1 = pos + dir * (reach - k * 0.9),
				width = 1.2, color = colors[(k % 3) + 1], dur = dur, grow = 0.12, hold = dur * 0.4,
			})
		end
	end
end

function Scene.wingsOpen(ctx)
	local pos, n, right, up = wingBasis(ctx)
	for side = -1, 1, 2 do
		local dir = (right * (side * math.cos(rad(24))) + up * math.sin(rad(24))).Unit
		Vfx.crescent(ctx, { cf = CFrame.lookAt(pos, pos + dir, n), arc = 112, r0 = 3, r1 = 15, width = 6.5, dur = 0.8, color = ctx.palette.Edge })
		Vfx.crescent(ctx, { cf = CFrame.lookAt(pos - n * 0.4, pos - n * 0.4 + dir, n), arc = 84, r0 = 4, r1 = 19, width = 4, dur = 0.95, color = ctx.palette.Hot })
	end
	wingFan(ctx, 16, 5, 0.8)
	feathers(ctx, pos, 46, 22, { up = 6, gravity = 8, drag = 1.1, flutter = 6, dur = 2.4, ground = false })
	Vfx.flash(ctx, pos, 12, ctx.palette.Core)
	Vfx.sparks(ctx, pos, nil, 60, ctx.palette.Gold)
	Vfx.light(ctx, pos, ctx.palette.Edge, 16, 70, 0.8)
	if ctx.sword then
		ctx.sword.setGlow(6)
	end
	ctx.shake(0.5)
	ctx.sound("Thunder", 0.7, 1.5)
	ctx.sound("Unsheath", 0.8, 0.5)
end

function Scene.wingsPulse(ctx)
	local pos = ctx.rigA.center()
	wingFan(ctx, 12, 4, 0.5)
	feathers(ctx, pos, 16, 14, { up = 4, gravity = 8, flutter = 6, dur = 1.8, ground = false })
	Vfx.sparks(ctx, pos, nil, 24, ctx.palette.Edge)
end

---------------------------------------------------------------------
-- 7. LA PICCHIATA
---------------------------------------------------------------------
function Scene.diveCharge(ctx)
	local pos = ctx.rigA.center()
	Vfx.converge(ctx, {
		getPos = function()
			return ctx.rigA.center()
		end,
		radius = 12, count = 26, dur = 0.14,
	})
	Vfx.ring(ctx, { cf = CFrame.lookAt(pos, ctx.camPos()) * CFrame.Angles(pi / 2, 0, 0), r0 = 9, r1 = 0.5, dur = 0.15, thickness = 0.6, color = ctx.palette.Gold, ease = "quadIn" })
	Vfx.glint(ctx, pos, 12, 0.22, ctx.palette.Core)
	if ctx.sword then
		ctx.sword.setGlow(8)
	end
	ctx.sound("Unsheath", 0.6, 1.6)
end

-- due mezzelune incrociate che viaggiano con lui: l'onda di prua dell'uccello di fuoco
local function bowWave(ctx, from, to, color)
	local cf = CFrame.lookAt(from, to)
	local travel = to - from
	Vfx.crescent(ctx, { cf = cf, arc = 200, r0 = 3, r1 = 6.5, width = 2.6, dur = 0.3, color = color, move = travel })
	Vfx.crescent(ctx, { cf = cf * CFrame.Angles(0, 0, pi / 2), arc = 200, r0 = 3, r1 = 6.5, width = 2.6, dur = 0.3, color = color, move = travel })
end

function Scene.diveGo(ctx)
	local apex = ctx.rigA.center()
	local air = P(ctx, ctx.move.AirPoint)
	local dir = diveDir(ctx)
	Vfx.ray(ctx, { p0 = apex, p1 = air, radius = 2.2, dur = 0.55, color = ctx.palette.Edge, grow = 0.1 })
	bowWave(ctx, apex, air, ctx.palette.Gold)
	-- la testa della cometa segue l'attaccante fino a terra
	Vfx.orb(ctx, {
		getPos = function()
			return ctx.rigA.center()
		end,
		r0 = 2.6, r1 = 3.6, dur = 0.42, color = ctx.palette.Edge, tr0 = 0.35, tr1 = 0.6, ease = "quadOut",
	})
	Vfx.ring(ctx, { cf = CFrame.lookAt(apex, apex + dir) * CFrame.Angles(pi / 2, 0, 0), r0 = 1, r1 = 12, dur = 0.4, thickness = 0.9, color = ctx.palette.Core })
	feathers(ctx, apex, 20, 18, { dir = -dir, cone = 0.7, up = 0, gravity = 6, flutter = 6, dur = 2.0, ground = false })
	ctx.shake(0.5)
	ctx.sound("Lunge", 1, 0.6)
	ctx.sound("Thunder", 0.8, 1.3)
end

function Scene.pierce(ctx)
	local target = ctx.rigT.center()
	local dir = diveDir(ctx)
	local face = CFrame.lookAt(target, target + dir) * CFrame.Angles(pi / 2, 0, 0)
	Vfx.ring(ctx, { cf = face, r0 = 1, r1 = 14, dur = 0.45, thickness = 1, color = ctx.palette.Core })
	ctx.after(0.05, function()
		Vfx.ring(ctx, { cf = face, r0 = 1, r1 = 9, dur = 0.5, thickness = 0.8, color = ctx.palette.Hot })
	end)
	Vfx.sparks(ctx, target, dir, 70, ctx.palette.Core)
	Vfx.sparks(ctx, target, nil, 40, ctx.palette.Edge)
	Vfx.flash(ctx, target, 13, ctx.palette.Core)
	Vfx.light(ctx, target, ctx.palette.Edge, 14, 50, 0.4)
	flames(ctx, target, 16, 1.5)
	feathers(ctx, target, 26, 30, { up = 4, dur = 2.2 })
	ctx.shake(1.0)
	ctx.sound("Slash", 1, 0.6)
	ctx.sound("Boom", 0.7, 1.1)
end

function Scene.diveThrough(ctx)
	local air = P(ctx, ctx.move.AirPoint)
	local crash = P(ctx, ctx.move.CrashPoint)
	Vfx.ray(ctx, { p0 = air, p1 = crash, radius = 2.7, dur = 0.5, color = ctx.palette.Hot, grow = 0.1 })
	bowWave(ctx, air, crash, ctx.palette.Edge)
end

function Scene.crash(ctx, ev)
	local pos = P(ctx, ctx.move.CrashPoint) + Vector3.new(0, 0.05, 0)
	ctx.state.crater = Vfx.crater(ctx, { pos = pos, radius = 7.5, count = 16, color = ctx.ground.color, material = ctx.ground.material })
	Vfx.debris(ctx, { pos = pos, count = 32, power = 62, color = ctx.ground.color, material = ctx.ground.material, dur = 1.9 })
	-- la palla di fuoco
	Vfx.orb(ctx, { pos = pos + Vector3.new(0, 1, 0), r0 = 2, r1 = 16, dur = 0.95, color = ctx.palette.Edge, tr0 = 0.1, tr1 = 1, core = true })
	ctx.after(0.06, function()
		Vfx.orb(ctx, { pos = pos + Vector3.new(0, 1, 0), r0 = 3, r1 = 22, dur = 1.15, color = ctx.palette.Hot, tr0 = 0.55, tr1 = 1 })
	end)
	Vfx.pillar(ctx, { pos = pos, radius = 6.5, height = 220, dur = 1.25 })
	for i = 0, 3 do
		ctx.after(i * 0.08, function()
			local color = ctx.palette.Core
			if i % 2 == 1 then
				color = ctx.palette.Edge
			end
			flatRing(ctx, pos, 3, 24 + i * 8, 0.7, color, 1.3)
		end)
	end
	Vfx.shock(ctx, CFrame.new(pos), 70, ctx.palette.Edge)
	Vfx.cracks(ctx, { pos = pos, count = 9, reach = { 10, 18 }, color = ctx.palette.Edge, width = 0.45, dur = 3.0 })
	-- corona di lingue di fuoco
	Vfx.spikes(ctx, {
		pos = pos, count = 12, radius = 8, height = { 5, 10 }, width = 2.2, lean = 34,
		color = ctx.palette.Edge, rise = 0.1, hold = 1.0, fall = 0.5, stagger = 0.015,
	})
	Vfx.spikes(ctx, {
		pos = pos, count = 8, radius = 4.5, height = { 3, 6.5 }, width = 1.3, lean = 20,
		color = ctx.palette.Core, rise = 0.1, hold = 0.7, fall = 0.4, stagger = 0.02,
	})
	Vfx.dust(ctx, pos, 40, 2.4)
	Vfx.sparks(ctx, pos + Vector3.new(0, 2, 0), Vector3.new(0, 1, 0), 120, ctx.palette.Edge)
	flames(ctx, pos, 40, 2.6)
	Vfx.flash(ctx, pos + Vector3.new(0, 3, 0), 24, ctx.palette.Core)
	Vfx.light(ctx, pos + Vector3.new(0, 6, 0), ctx.palette.Edge, 20, 90, 1.2)
	feathers(ctx, pos + Vector3.new(0, 3, 0), 60, 44, { up = 30, gravity = 14, drag = 1.2, flutter = 4, spread = 3, dur = 3.0 })
	ctx.grade({ Brightness = 0.14, Contrast = 0.22, Saturation = 0.15, TintColor = Color3.fromRGB(255, 236, 200) }, 0.12)
	ctx.after(0.4, function()
		ctx.grade({ Brightness = -0.06, Contrast = 0.2, Saturation = -0.05, TintColor = Color3.fromRGB(255, 200, 160) }, 0.9)
	end)
	ctx.shake(1.7)
	flashAfterImpact(ctx, ev, "white", 0.6, 0.3)
	ctx.sound("Boom", 1, 0.5)
	ctx.sound("Thunder", 0.9, 0.8)
end

-- le ali della fenice restano impresse nel terreno
function Scene.wingScorch(ctx)
	local c = ctx.move.CrashPoint
	for side = -1, 1, 2 do
		Vfx.crescent(ctx, {
			cf = ctx.frame(c[1], 0.5, c[3]) * CFrame.Angles(0, side * rad(62), 0),
			arc = 120, r0 = 6, r1 = 22, width = 7, dur = 0.9, color = ctx.palette.Hot,
		})
	end
	-- la scia dell'attaccante che esce dall'esplosione
	Vfx.line(ctx, { p0 = P(ctx, c) + Vector3.new(0, 1.6, 0), p1 = P(ctx, ctx.move.EndAttacker) + Vector3.new(0, 1.2, 0), width = 1.6, color = ctx.palette.Edge, dur = 0.6, grow = 0.12, hold = 0.1 })
end

---------------------------------------------------------------------
-- 8. CHIUSURA
---------------------------------------------------------------------
function Scene.skidDust(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	Vfx.dust(ctx, feet, 8, 0.9)
	Vfx.sparks(ctx, feet, K.dir(ctx, 0, 0.5, 1), 10, ctx.palette.Hot)
	flames(ctx, feet, 3, 0.7)
	ctx.shake(0.12)
end

function Scene.feathersFall(ctx)
	local crash = P(ctx, ctx.move.CrashPoint)
	local opts = { up = 0, gravity = 6, drag = 0.7, flutter = 7, dur = 3.4 }
	opts.spread = 14
	feathers(ctx, crash + Vector3.new(0, 22, 0), 56, 4, opts)
	local near = { up = 0, gravity = 6, drag = 0.7, flutter = 7, dur = 3.4, spread = 7 }
	feathers(ctx, ctx.rigA.center() + Vector3.new(0, 13, 0), 26, 3, near)
	-- il cratere continua a bruciare
	local host = Fx.host(ctx.folder, CFrame.new(crash + Vector3.new(0, 0.3, 0)))
	host.Size = Vector3.new(9, 0.2, 9)
	ctx.state.craterFire = Vfx.stream(ctx, host, {
		texture = ctx.textures.Fire, rate = 30, speed = { 4, 10 }, life = { 0.6, 1.2 }, spread = 18,
		size = { { 0, 2.4 }, { 1, 0 } }, color = ctx.palette.Edge, color2 = ctx.palette.Hot,
	})
	Vfx.burst(ctx, {
		cf = CFrame.new(crash + Vector3.new(0, 0.5, 0)), count = 60,
		color = Fx.cs(ctx.palette.Core, ctx.palette.Edge, ctx.palette.Hot),
		size = { { 0, 0.5 }, { 1, 0 } }, life = { 1.2, 2.4 }, speed = { 6, 24 }, spread = 70,
		accel = Vector3.new(0, 5, 0), drag = 1.4, brightness = 3,
	})
	Vfx.dust(ctx, crash, 16, 2.2)
	ctx.grade({ Brightness = -0.04, Contrast = 0.14, Saturation = -0.08, TintColor = Color3.fromRGB(255, 214, 180) }, 1.0)
end

function Scene.shoulderSet(ctx)
	Vfx.sparks(ctx, swordMid(ctx), Vector3.new(0, 1, 0), 14, ctx.palette.Hot)
	flatRing(ctx, feetOf(ctx, ctx.rigA), 1, 5, 0.4, ctx.palette.Edge, 0.3)
	ctx.sound("Unsheath", 0.4, 0.7)
end

function Scene.fireOut(ctx)
	Vfx.stopStream(ctx, ctx.state.bladeFire, 0.8)
	ctx.state.bladeFire = nil
	Vfx.stopStream(ctx, ctx.state.craterFire, 1.2)
	ctx.state.craterFire = nil
	ctx.grade({ Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) }, 0.9)
end

return Scene
