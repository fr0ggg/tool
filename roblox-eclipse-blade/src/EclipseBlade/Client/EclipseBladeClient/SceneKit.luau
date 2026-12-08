--[[
	SceneKit: piccoli aiuti condivisi dalle scene (Scenes/<Id>) e dal Director.
]]

local Vfx = require(script.Parent.Vfx)

local K = {}

function K.swordTip(ctx, which)
	local sword = ctx.sword
	if which == 2 then
		sword = ctx.sword2
	end
	if sword then
		return sword.tip.WorldPosition
	end
	return ctx.rigA.center()
end

function K.swordMid(ctx, which)
	local sword = ctx.sword
	if which == 2 then
		sword = ctx.sword2
	end
	if sword then
		return sword.mid.WorldPosition
	end
	return ctx.rigA.center()
end

-- punto a terra sotto un personaggio
function K.feetOf(ctx, rig)
	local c = rig.center()
	return Vector3.new(c.X, ctx.groundY + 0.15, c.Z)
end

-- anello piatto a terra
function K.flatRing(ctx, pos, r0, r1, dur, color, thickness)
	Vfx.ring(ctx, { cf = CFrame.new(pos), r0 = r0, r1 = r1, dur = dur, color = color, thickness = thickness })
end

-- vettore nello spazio dello stage -> mondo
function K.dir(ctx, x, y, z)
	return ctx.stage:VectorToWorldSpace(Vector3.new(x, y, z))
end

--[[
	Colpo "standard" sul bersaglio: mezzaluna + scintille + lampo + luce + scossone + suono.
	o.cf      CFrame della mezzaluna (mondo)        o.arc, o.r0, o.r1, o.width, o.dur
	o.color   colore (default palette.Edge)         o.sparks (numero), o.sparkDir (Vector3 mondo)
	o.flash   grandezza del lampo                   o.shake, o.pitch, o.volume, o.sound
]]
function K.hit(ctx, o)
	local target = o.at or ctx.rigT.center()
	local color = o.color or ctx.palette.Edge
	if o.cf then
		Vfx.crescent(ctx, {
			cf = o.cf, arc = o.arc or 180, r0 = o.r0 or 2.8, r1 = o.r1 or 6.4,
			width = o.width or 2, dur = o.dur or 0.3, color = color, move = o.move,
		})
	end
	Vfx.sparks(ctx, target, o.sparkDir, o.sparks or 30, color)
	Vfx.flash(ctx, target, o.flash or 6, ctx.palette.Core)
	if o.light ~= false then
		Vfx.light(ctx, target, color, 8, 28, 0.35)
	end
	ctx.shake(o.shake or 0.45)
	ctx.sound(o.sound or "Slash", o.volume or 0.85, o.pitch or 1)
end

return K
