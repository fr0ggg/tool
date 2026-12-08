--[[
	Director: cosa succede a ogni evento della coreografia.
	Ogni funzione qui sotto corrisponde a un "name" in Choreography.Events.

	ctx.point(x, y, z)      punto nello stage -> mondo
	ctx.frame(x, y, z)      CFrame nello stage -> mondo (stesso orientamento dello stage)
	ctx.shake(forza)        scossone di camera
	ctx.grade(valori, dur)  color grading del mondo
	ctx.sound(nome, volume, intonazione)
	ctx.screenFlash(colore, opacita', durata)
]]

local Fx = require(script.Parent.Fx)
local Vfx = require(script.Parent.Vfx)
local Shared = require(script.Parent.Shared)
local Choreography = Shared.Choreography

local Director = {}

local pi = math.pi
local rad = math.rad

local function swordTip(ctx)
	if ctx.sword then
		return ctx.sword.tip.WorldPosition
	end
	return ctx.rigA.center()
end

local function swordMid(ctx)
	if ctx.sword then
		return ctx.sword.mid.WorldPosition
	end
	return ctx.rigA.center()
end

local function feetOf(ctx, rig)
	local c = rig.center()
	return Vector3.new(c.X, ctx.groundY + 0.15, c.Z)
end

local function flatRing(ctx, pos, r0, r1, dur, color, thickness)
	Vfx.ring(ctx, { cf = CFrame.new(pos), r0 = r0, r1 = r1, dur = dur, color = color, thickness = thickness })
end

---------------------------------------------------------------------
-- 1. EVOCAZIONE
---------------------------------------------------------------------
function Director.aura(ctx)
	ctx.bars(0.11, 0.45)
	ctx.grade({ Brightness = -0.06, Contrast = 0.18, Saturation = -0.25, TintColor = Color3.fromRGB(205, 190, 255) }, 0.6)
	local feet = feetOf(ctx, ctx.rigA)
	local host = Fx.host(ctx.folder, CFrame.new(feet))
	host.Size = Vector3.new(5, 0.2, 5)
	local stream = Vfx.stream(ctx, host, { rate = 60, speed = { 5, 12 }, life = { 0.6, 1.2 }, spread = 12 })
	ctx.state.aura = stream
	ctx.after(1.2, function()
		Vfx.stopStream(ctx, stream, 1.4)
	end)
	Vfx.converge(ctx, {
		getPos = function()
			local hand = ctx.rigA.rightHand()
			if hand then
				return hand.Position
			end
			return ctx.rigA.center()
		end,
		radius = 10, count = 24, dur = 0.72,
	})
	flatRing(ctx, feet, 9, 1, 0.7, ctx.palette.Edge, 0.5)
	ctx.sound("Unsheath", 0.5, 0.55)
end

function Director.skyBolt(ctx)
	local tip = swordTip(ctx)
	local sky = tip + Vector3.new(ctx.rng:NextNumber(-6, 6), 150, ctx.rng:NextNumber(-6, 6))
	Vfx.bolt(ctx, { p0 = sky, p1 = tip, segments = 16, jitter = 6, thickness = 1.3, dur = 0.32, flickers = 5 })
	Vfx.bolt(ctx, { p0 = sky, p1 = tip, segments = 12, jitter = 9, thickness = 0.6, dur = 0.4, flickers = 6, color = ctx.palette.Edge })
	local feet = feetOf(ctx, ctx.rigA)
	Vfx.pillar(ctx, { pos = feet, radius = 2.4, height = 170, dur = 0.55 })
	flatRing(ctx, feet, 1, 18, 0.55, ctx.palette.Core, 0.9)
	ctx.after(0.08, function()
		flatRing(ctx, feet, 1, 13, 0.6, ctx.palette.Edge, 0.7)
	end)
	Vfx.shock(ctx, CFrame.new(feet), 30, ctx.palette.Edge)
	Vfx.sparks(ctx, tip, nil, 46, ctx.palette.Edge)
	Vfx.flash(ctx, tip, 14, ctx.palette.Core)
	Vfx.dust(ctx, feet, 16, 1.1)
	Vfx.light(ctx, tip, ctx.palette.Edge, 14, 46, 0.6)
	-- la spada si materializza
	if ctx.sword then
		local sword = ctx.sword
		sword.setEnergy(7, 1.6)
		ctx.animate(0.3, function(a)
			sword.setAlpha(a)
			sword.setGlow(6 * (1 - a) + 1.5)
			sword.setEnergy(7 * (1 - a), 1.6 * (1 - a) + 0.2)
		end, function()
			sword.setAlpha(1)
			sword.setEnergy(0)
			sword.setGlow(1.5)
		end)
	end
	ctx.shake(0.8)
	ctx.screenFlash("white", 0.85, 0.3)
	ctx.sound("Thunder", 0.9, 0.7)
	ctx.sound("Unsheath", 0.9, 0.8)
end

function Director.swordPulse(ctx)
	Vfx.sparks(ctx, swordTip(ctx), nil, 14, ctx.palette.Hot)
	Vfx.light(ctx, swordMid(ctx), ctx.palette.Edge, 6, 20, 0.35)
end

function Director.stanceCharge(ctx)
	Vfx.converge(ctx, {
		getPos = function()
			return swordMid(ctx)
		end,
		radius = 7, count = 26, dur = 0.5,
	})
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 8, 1.5, 0.5, ctx.palette.Edge, 0.4)
	Vfx.dust(ctx, feet, 8, 0.7)
	ctx.shake(0.18)
	ctx.grade({ Brightness = -0.1, Contrast = 0.24, Saturation = -0.3, TintColor = Color3.fromRGB(196, 180, 255) }, 0.4)
end

function Director.glint(ctx)
	Vfx.glint(ctx, swordMid(ctx), 6, 0.28)
	ctx.sound("Lunge", 0.5, 1.7)
end

function Director.trailOn(ctx)
	if ctx.sword then
		ctx.sword.trail.Enabled = true
	end
end

function Director.trailOff(ctx)
	if ctx.sword then
		ctx.sword.trail.Enabled = false
	end
end

function Director.ghost(ctx, ev)
	local character = ctx.attacker
	if ev.who == "T" then
		character = ctx.target
	end
	Vfx.afterimage(ctx, character, ctx.palette.Edge, 0.32)
end

---------------------------------------------------------------------
-- 2. SCATTO E COMBO
---------------------------------------------------------------------
function Director.dashStart(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	Vfx.dust(ctx, feet, 14, 1)
	Vfx.ring(ctx, { cf = ctx.frame(0, 2.4, 13) * CFrame.Angles(pi / 2, 0, 0), r0 = 1, r1 = 8, dur = 0.35, thickness = 0.6 })
	Vfx.line(ctx, { p0 = ctx.point(0, 2.3, 14), p1 = ctx.point(-1.6, 2.3, -5.5), width = 0.7, color = ctx.palette.Edge, dur = 0.4, grow = 0.08 })
	ctx.shake(0.3)
	ctx.sound("Lunge", 0.8, 1)
end

function Director.cutDash(ctx)
	local target = ctx.rigT.center()
	Vfx.crescent(ctx, {
		cf = ctx.frame(-0.8, 2.9, -0.4) * CFrame.Angles(0, 0, rad(-7)),
		arc = 210, r0 = 3.2, r1 = 7, width = 2.4, dur = 0.34,
	})
	Vfx.sparks(ctx, target, ctx.stage:VectorToWorldSpace(Vector3.new(0.4, 0.2, -1)), 54, ctx.palette.Edge)
	Vfx.flash(ctx, target, 9, ctx.palette.Core)
	Vfx.light(ctx, target, ctx.palette.Edge, 10, 30, 0.35)
	for i = 0, 3 do
		Vfx.dust(ctx, ctx.point(-1.2, 0.2, 10 - i * 4), 4, 0.6)
	end
	ctx.shake(0.65)
	ctx.sound("Slash", 0.9, 0.9)
end

function Director.cutRise(ctx)
	local target = ctx.rigT.center()
	Vfx.crescent(ctx, {
		cf = ctx.frame(0.3, 3.0, -0.9) * CFrame.Angles(0, pi, 0) * CFrame.Angles(0, 0, rad(-58)),
		arc = 170, r0 = 2.8, r1 = 6, width = 1.9, dur = 0.28,
	})
	Vfx.sparks(ctx, target, ctx.stage:VectorToWorldSpace(Vector3.new(0.6, 1, 0.5)), 30, ctx.palette.Hot)
	Vfx.flash(ctx, target, 6, ctx.palette.Core)
	ctx.shake(0.42)
	ctx.sound("Slash", 0.8, 1.12)
end

function Director.cutDown(ctx)
	local target = ctx.rigT.center()
	Vfx.crescent(ctx, {
		cf = ctx.frame(0.4, 2.8, -0.2) * CFrame.Angles(0, pi, 0) * CFrame.Angles(0, 0, rad(56)),
		arc = 180, r0 = 2.8, r1 = 6.4, width = 2.1, dur = 0.3,
	})
	Vfx.sparks(ctx, target, ctx.stage:VectorToWorldSpace(Vector3.new(-0.5, -0.6, 0.6)), 30, ctx.palette.Edge)
	Vfx.flash(ctx, target, 6, ctx.palette.Core)
	Vfx.dust(ctx, feetOf(ctx, ctx.rigT), 8, 0.8)
	ctx.shake(0.48)
	ctx.sound("Slash", 0.85, 0.96)
end

function Director.upCharge(ctx)
	Vfx.converge(ctx, {
		getPos = function()
			return swordMid(ctx)
		end,
		radius = 5, count = 12, dur = 0.14,
	})
	flatRing(ctx, feetOf(ctx, ctx.rigA), 5, 1, 0.14, ctx.palette.Hot, 0.35)
end

function Director.cutLaunch(ctx)
	local target = ctx.rigT.center()
	local feet = feetOf(ctx, ctx.rigT)
	Vfx.crescent(ctx, {
		cf = ctx.frame(0.1, 3.2, -1.4) * CFrame.Angles(0, pi, 0) * CFrame.Angles(0, 0, pi / 2),
		arc = 200, r0 = 3.4, r1 = 8.5, width = 2.8, dur = 0.38,
	})
	Vfx.line(ctx, { p0 = feet, p1 = feet + Vector3.new(0, 19, 0), width = 1.6, color = ctx.palette.Edge, dur = 0.45, grow = 0.07 })
	flatRing(ctx, feet, 1, 14, 0.5, ctx.palette.Core, 0.8)
	Vfx.shock(ctx, CFrame.new(feet), 26, ctx.palette.Edge)
	Vfx.dust(ctx, feet, 18, 1.3)
	Vfx.debris(ctx, { pos = feet, count = 9, power = 34, scale = 0.6, color = ctx.ground.color, material = ctx.ground.material, dur = 1.2 })
	Vfx.sparks(ctx, target, Vector3.new(0, 1, 0), 50, ctx.palette.Edge)
	Vfx.flash(ctx, target, 10, ctx.palette.Core)
	Vfx.light(ctx, target, ctx.palette.Edge, 10, 34, 0.4)
	ctx.shake(0.85)
	ctx.sound("Slash", 1, 0.72)
	ctx.sound("Boom", 0.6, 1.2)
end

---------------------------------------------------------------------
-- 3. RAFFICA IN ARIA
---------------------------------------------------------------------
function Director.jumpBurst(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 1, 10, 0.4, ctx.palette.Core, 0.6)
	Vfx.dust(ctx, feet, 12, 1)
	ctx.shake(0.3)
	ctx.sound("Lunge", 0.7, 1.25)
end

function Director.flurryCut(ctx, ev)
	local points = Choreography.FlurryPoints
	local i = ev.index
	local cur = ctx.point(points[i][1], points[i][2], points[i][3])
	local prev
	if i == 1 then
		prev = ctx.point(0, 2, -2)
	else
		prev = ctx.point(points[i - 1][1], points[i - 1][2], points[i - 1][3])
	end
	local center = ctx.rigT.center()
	local dir = cur - prev
	if dir.Magnitude < 0.1 then
		dir = Vector3.new(0, 1, 0)
	end
	dir = dir.Unit
	local color = ctx.palette.Edge
	if i % 2 == 0 then
		color = ctx.palette.Hot
	end
	Vfx.line(ctx, { p0 = center - dir * 12, p1 = center + dir * 12, width = 1.2, color = color, dur = 0.32, grow = 0.04, hold = 0.06 })
	Vfx.crescent(ctx, {
		cf = CFrame.lookAt(center - dir * 1.5, center + dir) * CFrame.Angles(0, 0, ctx.rng:NextNumber(-pi, pi)),
		arc = 150, r0 = 2.4, r1 = 5.6, width = 1.5, dur = 0.24, color = color,
	})
	Vfx.sparks(ctx, center, dir, 22, color)
	Vfx.flash(ctx, center, 5, ctx.palette.Core)
	ctx.shake(0.32)
	ctx.sound("Slash", 0.6, 1.15 + i * 0.07)
end

---------------------------------------------------------------------
-- 4. LAMA D'ENERGIA E SCHIANTO
---------------------------------------------------------------------
function Director.energyBladeOn(ctx)
	local sword = ctx.sword
	if sword then
		ctx.animate(0.32, function(a)
			local e = 1 - (1 - a) * (1 - a) * (1 - a)
			sword.setEnergy(27 * e, 1.2 + 2.2 * e)
			sword.setGlow(2 + 6 * e)
		end, nil)
	end
	local c = ctx.rigA.center()
	flatRing(ctx, c, 1, 12, 0.45, ctx.palette.Core, 0.8)
	Vfx.converge(ctx, {
		getPos = function()
			return swordMid(ctx)
		end,
		radius = 13, count = 30, dur = 0.42,
	})
	Vfx.light(ctx, c, ctx.palette.Edge, 12, 50, 0.6)
	ctx.grade({ Brightness = -0.16, Contrast = 0.3, Saturation = -0.3, TintColor = Color3.fromRGB(176, 150, 255) }, 0.3)
	ctx.shake(0.4)
	ctx.sound("Thunder", 0.7, 1.4)
end

function Director.energyArcs(ctx)
	local tip = swordTip(ctx)
	local mid = swordMid(ctx)
	for i = 1, 5 do
		local from = mid
		if i % 2 == 0 then
			from = tip
		end
		Vfx.bolt(ctx, {
			p0 = from,
			p1 = from + Vfx.randomUnit(ctx.rng) * ctx.rng:NextNumber(7, 13),
			segments = 6, jitter = 1.6, thickness = 0.35, dur = 0.22, flickers = 3,
			color = ctx.palette.Core,
		})
	end
	ctx.shake(0.22)
end

function Director.cutSlam(ctx)
	local target = ctx.rigT.center()
	Vfx.crescent(ctx, {
		cf = ctx.frame(0, 18, 0.6) * CFrame.Angles(rad(-42), 0, 0) * CFrame.Angles(0, 0, pi / 2),
		arc = 190, r0 = 6, r1 = 14, width = 4.6, dur = 0.42,
	})
	Vfx.line(ctx, { p0 = ctx.point(0, 34, 2.4), p1 = ctx.point(0, 0, 0), width = 3, color = ctx.palette.Edge, dur = 0.4, grow = 0.05, hold = 0.05 })
	Vfx.sparks(ctx, target, Vector3.new(0, -1, 0), 70, ctx.palette.Hot)
	Vfx.flash(ctx, target, 14, ctx.palette.Core)
	Vfx.light(ctx, target, ctx.palette.Edge, 14, 50, 0.45)
	ctx.shake(1.0)
	ctx.sound("Slash", 1, 0.6)
end

function Director.energyBladeOff(ctx)
	local sword = ctx.sword
	if sword then
		local from = sword.energyLength
		ctx.animate(0.18, function(a)
			sword.setEnergy(from * (1 - a), 3.4 * (1 - a))
			sword.setGlow(8 * (1 - a) + 1.5)
		end, function()
			sword.setEnergy(0)
			sword.setGlow(1.5)
		end)
	end
end

function Director.groundCrash(ctx)
	local pos = ctx.point(0, 0.05, 0)
	ctx.state.crater = Vfx.crater(ctx, { pos = pos, radius = 7.5, count = 14, color = ctx.ground.color, material = ctx.ground.material })
	Vfx.debris(ctx, { pos = pos, count = 26, power = 56, color = ctx.ground.color, material = ctx.ground.material })
	flatRing(ctx, pos, 2, 24, 0.55, ctx.palette.Core, 1.1)
	ctx.after(0.07, function()
		flatRing(ctx, pos, 2, 17, 0.6, ctx.palette.Edge, 0.9)
	end)
	ctx.after(0.14, function()
		flatRing(ctx, pos, 2, 30, 0.8, ctx.palette.Hot, 0.6)
	end)
	Vfx.shock(ctx, CFrame.new(pos), 46, ctx.palette.Core)
	Vfx.pillar(ctx, { pos = pos, radius = 3.2, height = 46, dur = 0.5 })
	Vfx.dust(ctx, pos, 34, 2)
	Vfx.sparks(ctx, pos + Vector3.new(0, 1, 0), Vector3.new(0, 1, 0), 60, ctx.palette.Edge)
	Vfx.flash(ctx, pos + Vector3.new(0, 2, 0), 20, ctx.palette.Core)
	Vfx.light(ctx, pos + Vector3.new(0, 3, 0), ctx.palette.Edge, 16, 60, 0.6)
	-- crepe di luce che corrono sul terreno
	for i = 1, 7 do
		local ang = (i / 7) * 2 * pi + ctx.rng:NextNumber(-0.3, 0.3)
		local reach = ctx.rng:NextNumber(9, 15)
		Vfx.bolt(ctx, {
			p0 = pos + Vector3.new(0, 0.2, 0),
			p1 = pos + Vector3.new(math.cos(ang) * reach, 0.2, math.sin(ang) * reach),
			segments = 6, jitter = 1.1, thickness = 0.4, dur = 0.55, flickers = 2,
			color = ctx.palette.Edge,
		})
	end
	ctx.shake(1.25)
	ctx.screenFlash("white", 0.45, 0.25)
	ctx.sound("Boom", 1, 0.6)
	ctx.sound("Thunder", 0.6, 0.9)
end

function Director.landingDust(ctx)
	Vfx.dust(ctx, ctx.point(0, 0.2, 13.2), 10, 0.9)
	ctx.after(0.1, function()
		Vfx.dust(ctx, ctx.point(0, 0.2, 14.2), 8, 0.8)
	end)
	flatRing(ctx, ctx.point(0, 0.15, 13.4), 1, 7, 0.4, ctx.palette.Core, 0.4)
	ctx.shake(0.28)
end

---------------------------------------------------------------------
-- 5. CARICA FINALE
---------------------------------------------------------------------
function Director.eclipseStart(ctx)
	ctx.state.eclipse = Vfx.eclipse(ctx, { pos = ctx.point(Choreography.EclipsePoint[1], Choreography.EclipsePoint[2], Choreography.EclipsePoint[3]), radius = 11 })
	ctx.grade({ Brightness = -0.2, Contrast = 0.36, Saturation = -0.45, TintColor = Color3.fromRGB(160, 136, 255) }, 0.9)
	Vfx.converge(ctx, {
		getPos = function()
			return swordMid(ctx)
		end,
		radius = 17, count = 64, dur = 1.1, flatten = true,
	})
	local torso = ctx.rigA.part("UpperTorso") or ctx.rigA.part("Torso")
	if torso then
		ctx.state.chargeAura = Vfx.stream(ctx, torso, { rate = 70, speed = { 6, 14 }, life = { 0.5, 1.0 }, spread = 40, size = { { 0, 0.9 }, { 1, 0 } } })
	end
	if ctx.sword then
		ctx.sword.setGlow(3)
	end
	ctx.shake(0.2)
	ctx.sound("Unsheath", 0.7, 0.5)
end

function Director.chargeLoop(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 15, 2, 0.5, ctx.palette.Edge, 0.5)
	Vfx.dust(ctx, feet, 6, 0.8)
	Vfx.light(ctx, swordMid(ctx), ctx.palette.Hot, 8, 30, 0.4)
	if ctx.sword then
		ctx.sword.setGlow(4.5)
	end
	ctx.shake(0.2)
end

function Director.chargePeak(ctx)
	local mid = swordMid(ctx)
	Vfx.burst(ctx, {
		cf = CFrame.new(mid), count = 2, texture = ctx.textures.Implosion, color = ctx.palette.Edge,
		size = { { 0, 16 }, { 1, 1 } }, transparency = { { 0, 1 }, { 0.3, 0 }, { 1, 0.2 } },
		life = { 0.25, 0.3 }, speed = { 0, 0.1 }, brightness = 5, rotSpeed = 0,
	})
	Vfx.ring(ctx, { cf = CFrame.lookAt(mid, ctx.camPos()) * CFrame.Angles(pi / 2, 0, 0), r0 = 9, r1 = 0.4, dur = 0.26, thickness = 0.6, ease = "quadIn" })
	Vfx.light(ctx, mid, ctx.palette.Core, 12, 40, 0.3)
	Vfx.stopStream(ctx, ctx.state.chargeAura, 1.2)
	ctx.state.chargeAura = nil
	if ctx.sword then
		ctx.sword.setGlow(7)
	end
	ctx.shake(0.4)
end

---------------------------------------------------------------------
-- 6. IAI
---------------------------------------------------------------------
function Director.cutIai(ctx)
	local target = ctx.rigT.center()
	local p0 = ctx.point(0, 2.5, 14.6)
	local p1 = ctx.point(-1.5, 2.5, -10.5)
	-- la riga resta sospesa in aria per tutto il silenzio
	Vfx.line(ctx, { p0 = p0, p1 = p1, width = 0.75, color = ctx.palette.Core, dur = 1.5, grow = 0.03, hold = 1.2 })
	Vfx.line(ctx, { p0 = p0, p1 = p1, width = 2.6, color = ctx.palette.Edge, dur = 0.4, grow = 0.03 })
	Vfx.ring(ctx, { cf = CFrame.new(target) * ctx.stage.Rotation * CFrame.Angles(pi / 2, 0, 0), r0 = 1, r1 = 9, dur = 0.4, thickness = 0.7 })
	Vfx.sparks(ctx, target, ctx.stage:VectorToWorldSpace(Vector3.new(0, 0.2, -1)), 60, ctx.palette.Core)
	Vfx.flash(ctx, target, 8, ctx.palette.Core)
	for i = 0, 5 do
		Vfx.dust(ctx, ctx.point(-0.8, 0.2, 12 - i * 4), 4, 0.6)
	end
	if ctx.sword then
		ctx.sword.setGlow(2)
	end
	ctx.shake(0.9)
	ctx.sound("Slash", 1, 0.75)
	ctx.sound("Lunge", 0.8, 0.8)
end

function Director.freezeStart(ctx)
	-- tutto si spegne: mondo quasi in bianco e nero
	ctx.grade({ Brightness = -0.1, Contrast = 0.45, Saturation = -1, TintColor = Color3.fromRGB(214, 214, 236) }, 0.25)
	if ctx.state.eclipse then
		ctx.state.eclipse.setSpin(0.05)
	end
end

function Director.flickSpark(ctx)
	local tip = swordTip(ctx)
	Vfx.sparks(ctx, tip, Vector3.new(0, -1, 0), 16, ctx.palette.Hot)
	Vfx.crescent(ctx, {
		cf = CFrame.new(swordMid(ctx)) * ctx.stage.Rotation * CFrame.Angles(0, rad(-70), 0) * CFrame.Angles(0, 0, rad(70)),
		arc = 110, r0 = 2, r1 = 3.6, width = 0.8, dur = 0.2,
	})
	ctx.sound("Slash", 0.4, 1.55)
end

---------------------------------------------------------------------
-- 7. FINALE
---------------------------------------------------------------------
function Director.finalBurst(ctx)
	local rng = ctx.rng
	local colors = { ctx.palette.Core, ctx.palette.Edge, ctx.palette.Hot }
	-- i tagli ritardati: nove linee che attraversano il bersaglio una dopo l'altra
	for i = 1, 9 do
		ctx.after((i - 1) * 0.035, function()
			local center = ctx.rigT.center()
			local dir = Vfx.randomUnit(rng)
			dir = Vector3.new(dir.X, dir.Y * 0.8, dir.Z).Unit
			Vfx.line(ctx, {
				p0 = center - dir * 14, p1 = center + dir * 14,
				width = 1.7, color = colors[(i % 3) + 1], dur = 0.5, grow = 0.03, hold = 0.12,
			})
			if i % 2 == 1 then
				Vfx.crescent(ctx, {
					cf = CFrame.lookAt(center, center + dir) * CFrame.Angles(0, 0, rng:NextNumber(-pi, pi)),
					arc = 200, r0 = 2.5, r1 = 7.5, width = 2.2, dur = 0.34, color = colors[(i % 3) + 1],
				})
			end
			Vfx.sparks(ctx, center, dir, 16, ctx.palette.Hot)
		end)
	end
	local center = ctx.rigT.center()
	Vfx.flash(ctx, center, 16, ctx.palette.Core)
	Vfx.light(ctx, center, ctx.palette.Core, 16, 60, 0.6)
	if ctx.state.eclipse then
		ctx.state.eclipse.shatter()
		ctx.state.eclipse = nil
	end
	ctx.shake(1.4)
	ctx.sound("Slash", 1, 0.6)
	ctx.sound("Slash", 0.9, 0.82)
	ctx.sound("Slash", 0.8, 1.05)
end

function Director.pillar(ctx)
	local pos = ctx.point(0, 0.05, 0.3)
	Vfx.pillar(ctx, { pos = pos, radius = 8, height = 240, dur = 1.3 })
	for i = 0, 3 do
		ctx.after(i * 0.09, function()
			local color = ctx.palette.Core
			if i % 2 == 1 then
				color = ctx.palette.Edge
			end
			flatRing(ctx, pos, 3, 26 + i * 8, 0.7, color, 1.3)
		end)
	end
	Vfx.shock(ctx, CFrame.new(pos), 70, ctx.palette.Edge)
	Vfx.debris(ctx, { pos = pos, count = 34, power = 72, color = ctx.ground.color, material = ctx.ground.material, dur = 1.9 })
	Vfx.dust(ctx, pos, 40, 2.4)
	Vfx.sparks(ctx, pos + Vector3.new(0, 2, 0), Vector3.new(0, 1, 0), 120, ctx.palette.Edge)
	Vfx.light(ctx, pos + Vector3.new(0, 6, 0), ctx.palette.Core, 20, 90, 1.1)
	-- fulmini attorno al pilastro
	for i = 1, 7 do
		ctx.after(i * 0.08, function()
			local ang = ctx.rng:NextNumber(0, 2 * pi)
			local r = ctx.rng:NextNumber(7, 16)
			local foot = pos + Vector3.new(math.cos(ang) * r, 0, math.sin(ang) * r)
			Vfx.bolt(ctx, {
				p0 = foot + Vector3.new(ctx.rng:NextNumber(-8, 8), 120, ctx.rng:NextNumber(-8, 8)), p1 = foot,
				segments = 12, jitter = 5, thickness = 0.8, dur = 0.26, flickers = 4, color = ctx.palette.Core,
			})
			Vfx.sparks(ctx, foot, Vector3.new(0, 1, 0), 14, ctx.palette.Edge)
		end)
	end
	ctx.grade({ Brightness = 0.12, Contrast = 0.2, Saturation = 0.1, TintColor = Color3.fromRGB(255, 246, 255) }, 0.12)
	ctx.after(0.35, function()
		ctx.grade({ Brightness = -0.04, Contrast = 0.12, Saturation = -0.1, TintColor = Color3.fromRGB(226, 214, 255) }, 0.9)
	end)
	ctx.shake(1.6)
	ctx.screenFlash("white", 0.9, 0.5)
	ctx.sound("Boom", 1, 0.5)
	ctx.sound("Thunder", 0.9, 0.8)
end

function Director.embers(ctx)
	local pos = ctx.point(0, 0.4, 0.3)
	Vfx.burst(ctx, {
		cf = CFrame.new(pos), count = 70, color = Fx.cs(ctx.palette.Core, ctx.palette.Hot, ctx.palette.Edge),
		size = { { 0, 0.5 }, { 1, 0 } }, life = { 1.2, 2.4 }, speed = { 6, 26 }, spread = 70,
		accel = Vector3.new(0, 5, 0), drag = 1.4, brightness = 3,
	})
	Vfx.dust(ctx, pos, 16, 2.2)
	ctx.grade({ Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) }, 1.0)
end

function Director.swordDissolve(ctx)
	local sword = ctx.sword
	if not sword then
		return
	end
	sword.trail.Enabled = false
	Vfx.sparks(ctx, swordMid(ctx), nil, 34, ctx.palette.Edge)
	Vfx.sparks(ctx, swordTip(ctx), nil, 20, ctx.palette.Hot)
	Vfx.light(ctx, swordMid(ctx), ctx.palette.Edge, 6, 20, 0.4)
	ctx.animate(0.45, function(a)
		sword.setAlpha(1 - a)
		sword.setGlow(1.5 * (1 - a))
	end, function()
		sword.setAlpha(0)
		sword.setGlow(0)
	end)
	ctx.sound("Unsheath", 0.5, 1.3)
end

function Director.cameraRelease(ctx)
	ctx.bars(0, 0.35)
end

return Director
