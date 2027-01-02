--[[
	Director: gli eventi comuni a tutte le mosse.
	Gli eventi speciali di una mossa stanno in Scenes/<Id>: se una scena definisce
	un evento con lo stesso nome, vince la scena.

	ctx.point(x, y, z)      punto nello stage -> mondo
	ctx.frame(x, y, z)      CFrame nello stage -> mondo (stesso orientamento dello stage)
	ctx.shake(forza)        scossone di camera
	ctx.grade(valori, dur)  color grading del mondo
	ctx.sound(nome, volume, intonazione)
	ctx.screenFlash(colore, opacita', durata)
	ctx.bars(quanto, dur)   bande cinema
]]

local Vfx = require(script.Parent.Vfx)
local K = require(script.Parent.SceneKit)

local Director = {}

local swordMid = K.swordMid

function Director.glint(ctx, ev)
	Vfx.glint(ctx, swordMid(ctx), ev.size or 6, ev.dur or 0.28, ev.color and ctx.palette[ev.color] or nil)
	ctx.sound("Lunge", 0.5, ev.pitch or 1.7)
end

function Director.trailOn(ctx)
	if ctx.sword then
		ctx.sword.trail.Enabled = true
	end
	if ctx.sword2 then
		ctx.sword2.trail.Enabled = true
	end
end

function Director.trailOff(ctx)
	if ctx.sword then
		ctx.sword.trail.Enabled = false
	end
	if ctx.sword2 then
		ctx.sword2.trail.Enabled = false
	end
end

-- immagine residua: ev.who = "A" / "T", ev.color = chiave della tavolozza, ev.dur
function Director.ghost(ctx, ev)
	local character = ctx.attacker
	if ev.who == "T" then
		character = ctx.target
	end
	Vfx.afterimage(ctx, character, ctx.palette[ev.color or "Edge"], ev.dur or 0.32)
end

local function dissolve(ctx, sword)
	sword.trail.Enabled = false
	Vfx.sparks(ctx, sword.mid.WorldPosition, nil, 34, ctx.palette.Edge)
	Vfx.sparks(ctx, sword.tip.WorldPosition, nil, 20, ctx.palette.Hot)
	Vfx.light(ctx, sword.mid.WorldPosition, ctx.palette.Edge, 6, 20, 0.4)
	ctx.animate(0.45, function(a)
		sword.setAlpha(1 - a)
		sword.setGlow(1.5 * (1 - a))
	end, function()
		sword.setAlpha(0)
		sword.setGlow(0)
	end)
end

function Director.swordDissolve(ctx)
	if ctx.sword then
		dissolve(ctx, ctx.sword)
	end
	if ctx.sword2 then
		dissolve(ctx, ctx.sword2)
	end
	if ctx.sword or ctx.sword2 then
		ctx.sound("Unsheath", 0.5, 1.3)
	end
end

function Director.cameraRelease(ctx)
	ctx.bars(0, 0.35)
end

-- bande cinema + leggero color grading d'ingresso (ev.grade opzionale)
function Director.barsOn(ctx, ev)
	ctx.bars(ev.amount or 0.11, ev.dur or 0.45)
end

-- la spada compare nella mano con un lampo (ev.dur, ev.which = 2 per la seconda spada)
function Director.swordAppear(ctx, ev)
	local sword = ctx.sword
	if ev.which == 2 then
		sword = ctx.sword2
	end
	if not sword then
		return
	end
	Vfx.sparks(ctx, sword.mid.WorldPosition, nil, 26, ctx.palette.Edge)
	Vfx.light(ctx, sword.mid.WorldPosition, ctx.palette.Edge, 8, 26, 0.4)
	ctx.animate(ev.dur or 0.25, function(a)
		sword.setAlpha(a)
		sword.setGlow(5 * (1 - a) + 1.5)
	end, function()
		sword.setAlpha(1)
		sword.setGlow(1.5)
	end)
	if not ev.silent then
		ctx.sound("Unsheath", 0.8, ev.pitch or 1)
	end
end

function Director.swordGlow(ctx, ev)
	if ctx.sword then
		ctx.sword.setGlow(ev.k or 3)
	end
	if ctx.sword2 then
		ctx.sword2.setGlow(ev.k or 3)
	end
end

-- color grading da dati: ev.values = { Brightness, Contrast, Saturation, TintColor }, ev.dur
function Director.grade(ctx, ev)
	ctx.grade(ev.values, ev.dur or 0.5)
end

function Director.gradeReset(ctx, ev)
	ctx.grade({ Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) }, ev.dur or 0.8)
end

function Director.shake(ctx, ev)
	ctx.shake(ev.amount or 0.4)
end

function Director.sound(ctx, ev)
	ctx.sound(ev.sound, ev.volume, ev.pitch)
end

return Director
