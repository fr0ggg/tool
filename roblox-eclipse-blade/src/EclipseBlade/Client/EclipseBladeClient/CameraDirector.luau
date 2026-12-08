--[[
	CameraDirector: camera cinematografica guidata dai keyframe di Choreography.Camera.
	- stacchi netti (e = "hold") e movimenti morbidi
	- scossoni (trauma) e offset per-frame degli impact frames
	- restituisce la camera al giocatore a fine scena
]]

local Shared = require(script.Parent.Shared)
local Timeline = Shared.Timeline
local Choreography = Shared.Choreography

local CameraDirector = {}

local rad = math.rad

function CameraDirector.new(ctx)
	local camera = workspace.CurrentCamera
	local self = {}

	local saved = {
		type = camera.CameraType,
		subject = camera.CameraSubject,
		fov = camera.FieldOfView,
		cf = camera.CFrame,
	}
	camera.CameraType = Enum.CameraType.Scriptable

	local keys = Choreography.Camera
	local beats = Choreography.Beats
	local trauma = 0
	local released = false

	local function lookPoint(key)
		if key.follow then
			local base = ctx.focusPoint(key.follow)
			local lo = key.lo
			if lo then
				base = base + ctx.stage:VectorToWorldSpace(Vector3.new(lo[1], lo[2], lo[3]))
			end
			return base
		end
		local l = key.look
		return ctx.stage:PointToWorldSpace(Vector3.new(l[1], l[2], l[3]))
	end

	local function keyPos(key)
		local p = key.pos
		return ctx.stage:PointToWorldSpace(Vector3.new(p[1], p[2], p[3]))
	end

	function self.shake(amount)
		trauma = math.min(1.6, math.max(trauma, amount))
	end

	-- ct = tempo coreografia, realT = tempo reale, frameCam = offset dell'impact frame attivo (o nil)
	function self.update(ct, realT, dt, frameCam)
		if released then
			return
		end
		local i0, i1, a = Timeline.locate(keys, ct)
		local k0 = keys[i0]
		local k1 = keys[i1]
		local pos = keyPos(k0):Lerp(keyPos(k1), a)
		local look = lookPoint(k0):Lerp(lookPoint(k1), a)
		local fov = k0.fov + (k1.fov - k0.fov) * a
		local roll = (k0.roll or 0) + ((k1.roll or 0) - (k0.roll or 0)) * a

		if (look - pos).Magnitude < 0.05 then
			look = pos + Vector3.new(0, 0, -1)
		end
		local cf = CFrame.lookAt(pos, look)
		if roll ~= 0 then
			cf = cf * CFrame.Angles(0, 0, rad(roll))
		end

		-- scossone
		trauma = math.max(0, trauma - dt * 1.9)
		if trauma > 0 then
			local s = trauma * trauma
			local nx = math.noise(realT * 31, 1.5) * 2
			local ny = math.noise(realT * 29, 7.5) * 2
			local nr = math.noise(realT * 23, 13.5) * 2
			cf = cf * CFrame.new(nx * s * 0.9, ny * s * 0.9, 0) * CFrame.Angles(0, 0, rad(nr * s * 3))
		end

		-- offset disegnato a mano dell'impact frame
		if frameCam then
			cf = cf * CFrame.new(frameCam.dx or 0, frameCam.dy or 0, 0) * CFrame.Angles(0, 0, rad(frameCam.roll or 0))
			fov = fov / (frameCam.zoom or 1)
		end

		-- ingresso morbido dalla camera del giocatore
		if realT < 0.3 then
			cf = saved.cf:Lerp(cf, Timeline.ease("quartOut", realT / 0.3))
			fov = saved.fov + (fov - saved.fov) * (realT / 0.3)
		end

		-- uscita: torna dietro all'attaccante
		if ct > beats.release then
			local x = Timeline.ease("sineInOut", math.min((ct - beats.release) / (beats.finish - beats.release), 1))
			local e = Choreography.EndAttacker
			local back = ctx.stage:PointToWorldSpace(Vector3.new(e[1], e[2] + 6.5, e[3] + 12))
			local at = ctx.stage:PointToWorldSpace(Vector3.new(e[1], e[2] + 3.5, e[3]))
			cf = cf:Lerp(CFrame.lookAt(back, at), x)
			fov = fov + (saved.fov - fov) * x
		end

		camera.CFrame = cf
		camera.FieldOfView = fov
	end

	function self.release()
		if released then
			return
		end
		released = true
		camera.FieldOfView = saved.fov
		camera.CameraType = saved.type
		if saved.subject and saved.subject.Parent then
			camera.CameraSubject = saved.subject
		end
	end

	return self
end

return CameraDirector
