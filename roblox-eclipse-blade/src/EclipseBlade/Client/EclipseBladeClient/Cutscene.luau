--[[
	Cutscene: il motore della scena.
	A ogni frame: calcola il tempo della coreografia (con gli hitstop), lancia gli
	eventi, mette in posa i due personaggi, muove camera e impact frames, aggiorna i VFX.
	Niente wait(): tutto e' guidato dal tempo, quindi resta in sync con il server.
]]

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Fx = require(script.Parent.Fx)
local Shared = require(script.Parent.Shared)
local RigAnimator = require(script.Parent.RigAnimator)
local SwordBuilder = require(script.Parent.SwordBuilder)
local CameraDirector = require(script.Parent.CameraDirector)
local ImpactFrames = require(script.Parent.ImpactFrames)
local Director = require(script.Parent.Director)

local Config = Shared.Config
local Timeline = Shared.Timeline
local MoveKit = Shared.MoveKit
local Moves = Shared.Moves

local scenesFolder = script.Parent:WaitForChild("Scenes")
local sceneCache = {}
local NO_SCENE = {}

-- gli eventi speciali di una mossa (Scenes/<Id>), caricati la prima volta che servono
local function sceneOf(id)
	if sceneCache[id] then
		return sceneCache[id]
	end
	local scene = NO_SCENE
	local module = scenesFolder:FindFirstChild(id)
	if module and module:IsA("ModuleScript") then
		local ok, result = pcall(require, module)
		if ok and type(result) == "table" then
			scene = result
		else
			warn("[EclipseBlade] la scena '" .. id .. "' non si carica: " .. tostring(result))
		end
	end
	sceneCache[id] = scene
	return scene
end

local Cutscene = {}

local rad = math.rad
local counter = 0
local running = 0

function Cutscene.isRunning()
	return running > 0
end

-- info (dal server): move, attacker, target, stage, heightA, heightT, startOffset, startTime, seed
function Cutscene.play(info)
	local attacker = info.attacker
	local target = info.target
	if not attacker or not target or not attacker.Parent or not target.Parent then
		return
	end
	local move = Moves.get(info.move)
	if not move then
		return
	end
	local scene = sceneOf(move.Id)

	counter = counter + 1
	local id = counter
	local localPlayer = Players.LocalPlayer
	local localCharacter = localPlayer.Character
	local participant = localCharacter ~= nil and (localCharacter == attacker or localCharacter == target)

	local ctx = {}
	ctx.config = Config
	ctx.move = move
	-- tavolozza: quella della mossa sopra a quella di Config
	local palette = {}
	for k, v in pairs(Config.Palette) do
		palette[k] = v
	end
	if move.Palette then
		for k, v in pairs(move.Palette) do
			palette[k] = v
		end
	end
	ctx.palette = palette
	ctx.textures = Config.Textures
	ctx.attacker = attacker
	ctx.target = target
	ctx.stage = info.stage
	ctx.groundY = info.stage.Position.Y
	ctx.participant = participant
	ctx.rng = Random.new(info.seed or 1)
	ctx.state = {}
	ctx.ct = 0
	ctx.now = 0
	ctx.folder = Fx.new("Folder", { Name = "EclipseBladeFx" }, workspace)

	ctx.rigA = RigAnimator.new(attacker)
	ctx.rigT = RigAnimator.new(target)
	if not ctx.rigA.valid or not ctx.rigT.valid then
		ctx.folder:Destroy()
		return
	end

	-----------------------------------------------------------------
	-- mini-scheduler (animazioni, timer, loop) guidato dal frame
	-----------------------------------------------------------------
	local anims = {}
	local timers = {}
	local loops = {}

	function ctx.animate(dur, fn, done)
		anims[#anims + 1] = { t = 0, dur = math.max(dur, 0.001), fn = fn, done = done }
		fn(0, 0)
	end

	function ctx.after(delay, fn)
		timers[#timers + 1] = { t = delay, fn = fn }
	end

	function ctx.loop(fn)
		local handle = { stop = false, fn = fn }
		loops[#loops + 1] = handle
		return handle
	end

	local function runScheduler(dt)
		-- timer
		local i = 1
		while i <= #timers do
			local timer = timers[i]
			timer.t = timer.t - dt
			if timer.t <= 0 then
				table.remove(timers, i)
				timer.fn()
			else
				i = i + 1
			end
		end
		-- animazioni
		i = 1
		while i <= #anims do
			local anim = anims[i]
			anim.t = anim.t + dt
			local a = anim.t / anim.dur
			if a >= 1 then
				anim.fn(1, dt)
				table.remove(anims, i)
				if anim.done then
					anim.done()
				end
			else
				anim.fn(a, dt)
				i = i + 1
			end
		end
		-- loop
		i = 1
		while i <= #loops do
			local handle = loops[i]
			if handle.stop then
				table.remove(loops, i)
			else
				handle.fn(dt)
				i = i + 1
			end
		end
	end

	-----------------------------------------------------------------
	-- servizi per Director / Vfx
	-----------------------------------------------------------------
	function ctx.point(x, y, z)
		return ctx.stage:PointToWorldSpace(Vector3.new(x, y, z))
	end

	function ctx.frame(x, y, z)
		return ctx.stage * CFrame.new(x, y, z)
	end

	function ctx.camPos()
		return workspace.CurrentCamera.CFrame.Position
	end

	function ctx.focusPoint(who)
		if who == "A" then
			return ctx.rigA.center()
		end
		return ctx.rigT.center()
	end

	function ctx.shake(amount)
		if ctx.camera then
			ctx.camera.shake(amount)
		end
	end

	function ctx.screenFlash(colorName, alpha, dur)
		if ctx.impact then
			ctx.impact.flash(colorName, alpha, dur)
		end
	end

	function ctx.bars(amount, dur)
		if ctx.impact then
			ctx.impact.setBars(amount, dur)
		end
	end

	-- suoni: posizionali, cosi' chi e' lontano li sente piano
	local soundHost = Fx.host(ctx.folder, ctx.stage * CFrame.new(0, 3, 0))
	function ctx.sound(name, volume, pitch)
		if not Config.Sounds then
			return
		end
		local soundId = Config.SoundIds[name]
		if not soundId or soundId == "" then
			return
		end
		local sound = Fx.new("Sound", {
			SoundId = soundId,
			Volume = volume or 0.8,
			PlaybackSpeed = pitch or 1,
			RollOffMinDistance = 40,
			RollOffMaxDistance = 260,
		}, soundHost)
		sound:Play()
		ctx.after(6, function()
			sound:Destroy()
		end)
	end

	-- colore e materiale del terreno, per detriti e cratere
	ctx.ground = { color = Color3.fromRGB(92, 88, 104), material = Enum.Material.Slate }
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { attacker, target, ctx.folder }
	local hit = workspace:Raycast(ctx.stage.Position + Vector3.new(0, 4, 0), Vector3.new(0, -12, 0), params)
	if hit and hit.Instance and hit.Instance:IsA("BasePart") and not hit.Instance:IsA("Terrain") then
		ctx.ground.color = hit.Instance.Color
		ctx.ground.material = hit.Instance.Material
	end

	-- color grading del mondo (solo per chi partecipa)
	local gradeEffect = nil
	local grade = {
		cur = { Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) },
		from = nil,
		to = nil,
		t = 0,
		dur = 0,
	}
	if participant then
		gradeEffect = Fx.new("ColorCorrectionEffect", { Name = "EclipseBladeGrade" }, Lighting)
	end

	function ctx.grade(values, dur)
		grade.from = {
			Brightness = grade.cur.Brightness,
			Contrast = grade.cur.Contrast,
			Saturation = grade.cur.Saturation,
			TintColor = grade.cur.TintColor,
		}
		grade.to = values
		grade.t = 0
		grade.dur = math.max(dur, 0.001)
	end

	local function updateGrade(dt)
		if not grade.to then
			return
		end
		grade.t = grade.t + dt
		local a = math.min(grade.t / grade.dur, 1)
		local from = grade.from
		local to = grade.to
		grade.cur.Brightness = from.Brightness + (to.Brightness - from.Brightness) * a
		grade.cur.Contrast = from.Contrast + (to.Contrast - from.Contrast) * a
		grade.cur.Saturation = from.Saturation + (to.Saturation - from.Saturation) * a
		grade.cur.TintColor = from.TintColor:Lerp(to.TintColor, a)
		if gradeEffect then
			gradeEffect.Brightness = grade.cur.Brightness
			gradeEffect.Contrast = grade.cur.Contrast
			gradeEffect.Saturation = grade.cur.Saturation
			gradeEffect.TintColor = grade.cur.TintColor
		end
		if a >= 1 then
			grade.to = nil
		end
	end

	-----------------------------------------------------------------
	-- attori
	-----------------------------------------------------------------
	ctx.sword = SwordBuilder.build(ctx, ctx.rigA, move.Sword, 1)
	if ctx.sword then
		ctx.sword.setAlpha(0)
	end
	if move.Sword2 then
		ctx.sword2 = SwordBuilder.build(ctx, ctx.rigA, move.Sword2, 2)
		if ctx.sword2 then
			ctx.sword2.setAlpha(0)
		end
	end

	-- far sparire / riapparire un personaggio: ctx.fade("A" o "T", 0..1)
	local fades = {}
	local function fadeList(who)
		if fades[who] then
			return fades[who]
		end
		local character = attacker
		if who == "T" then
			character = target
		end
		local list = {}
		local all = character:GetDescendants()
		for i = 1, #all do
			local d = all[i]
			local inSword = (ctx.sword and d:IsDescendantOf(ctx.sword.model)) or (ctx.sword2 and d:IsDescendantOf(ctx.sword2.model))
			if not inSword and d.Name ~= "HumanoidRootPart" and (d:IsA("BasePart") or d:IsA("Decal")) then
				list[#list + 1] = { inst = d, base = d.Transparency }
			end
		end
		fades[who] = list
		return list
	end

	function ctx.fade(who, alpha)
		local list = fadeList(who)
		for i = 1, #list do
			local entry = list[i]
			if entry.inst.Parent then
				entry.inst.Transparency = 1 - (1 - entry.base) * alpha
			end
		end
	end

	local function restoreFades()
		for _, list in pairs(fades) do
			for i = 1, #list do
				local entry = list[i]
				if entry.inst.Parent then
					entry.inst.Transparency = entry.base
				end
			end
		end
	end

	if participant then
		ctx.impact = ImpactFrames.new(ctx)
		if Config.CinematicCamera then
			ctx.camera = CameraDirector.new(ctx)
		end
	end

	-----------------------------------------------------------------
	-- tempo
	-----------------------------------------------------------------
	local holds = move.Holds
	local realDuration = move.RealDuration
	local events = move.Events
	local joints = MoveKit.Joints
	local nextEvent = 1

	local lead = (info.startTime or 0) - workspace:GetServerTimeNow()
	if lead > 1 or lead < -3 then
		lead = 0
	end
	local t0 = os.clock() + lead

	local poseA = {}
	local poseT = {}
	local tmpPos = { 0, 0, 0 }
	local tmpRot = { 0, 0, 0 }
	local heightA = info.heightA or 3
	local heightT = info.heightT or 3
	local startOffset = info.startOffset or Vector3.new(0, 0, 0)

	local function rootCFrame(keys, ct, pose, height, offset, blend)
		Timeline.sampleVec(keys, ct, "pos", tmpPos)
		Timeline.sampleVec(keys, ct, "rot", tmpRot)
		local off = pose.Off
		local x = tmpPos[1] + off[1] + offset.X * blend
		local y = tmpPos[2] + off[2] + height + offset.Y * blend
		local z = tmpPos[3] + off[3] + offset.Z * blend
		return ctx.stage * CFrame.new(x, y, z) * CFrame.fromEulerAnglesYXZ(rad(tmpRot[1]), rad(tmpRot[2]), rad(tmpRot[3]))
	end

	-- l'impugnatura non si interpola in gradi come gli altri giunti: tra due pose la spada
	-- fa sempre la rotazione piu' corta (cosi' non "spazza" in giro passando dentro al terreno)
	local ZERO3 = { 0, 0, 0 }
	local function gripCFrame(keys, ct, joint)
		local i0, i1, a = Timeline.locate(keys, ct)
		local g0 = keys[i0].p[joint] or ZERO3
		local g1 = keys[i1].p[joint] or ZERO3
		local c0 = CFrame.fromEulerAnglesYXZ(rad(g0[1]), rad(g0[2]), rad(g0[3]))
		if i0 == i1 or a <= 0 then
			return c0
		end
		return c0:Lerp(CFrame.fromEulerAnglesYXZ(rad(g1[1]), rad(g1[2]), rad(g1[3])), a)
	end

	local finished = false
	local steppedConnection = nil
	local renderName = "EclipseBladeRender" .. id
	local ZERO = Vector3.new(0, 0, 0)

	local function finish()
		if finished then
			return
		end
		finished = true
		running = running - 1
		if steppedConnection then
			steppedConnection:Disconnect()
		end
		RunService:UnbindFromRenderStep(renderName)
		ctx.rigA.reset()
		ctx.rigT.reset()
		if ctx.sword then
			ctx.sword.destroy()
		end
		if ctx.sword2 then
			ctx.sword2.destroy()
		end
		restoreFades()
		if ctx.camera then
			ctx.camera.release()
		end
		if ctx.impact then
			ctx.impact.destroy()
		end
		if gradeEffect then
			gradeEffect:Destroy()
		end
		ctx.folder:Destroy()
	end

	local function step(dt)
		if finished then
			return
		end
		if not attacker.Parent or not target.Parent then
			finish()
			return
		end
		local realT = os.clock() - t0
		if realT < 0 then
			return
		end
		local ct = Timeline.toChoreo(holds, realT)
		ctx.ct = ct
		ctx.now = realT

		-- pose (prima degli eventi: cosi' gli effetti leggono la posa di questo istante)
		Timeline.samplePose(move.AttackerPoses, ct, joints, poseA)
		Timeline.samplePose(move.TargetPoses, ct, joints, poseT)
		poseA.Gcf = gripCFrame(move.AttackerPoses, ct, "G")
		if ctx.sword2 then
			poseA.G2cf = gripCFrame(move.AttackerPoses, ct, "G2")
		end
		local blend = 1 - Timeline.ease("cubicInOut", math.min(ct / 0.45, 1))
		ctx.rigA.apply(rootCFrame(move.AttackerRoot, ct, poseA, heightA, startOffset, blend), poseA)
		ctx.rigT.apply(rootCFrame(move.TargetRoot, ct, poseT, heightT, ZERO, 0), poseT)

		-- eventi
		while nextEvent <= #events and events[nextEvent].t <= ct do
			local ev = events[nextEvent]
			nextEvent = nextEvent + 1
			local handler = scene[ev.name] or Director[ev.name]
			if handler then
				local ok, err = pcall(handler, ctx, ev)
				if not ok then
					warn("[EclipseBlade] " .. move.Id .. ", evento '" .. tostring(ev.name) .. "': " .. tostring(err))
				end
			else
				warn("[EclipseBlade] " .. move.Id .. ": nessuno sa cosa fare con l'evento '" .. tostring(ev.name) .. "'")
			end
		end

		runScheduler(dt)
		updateGrade(dt)

		if realT >= realDuration then
			finish()
		end
	end

	local function render(dt)
		if finished then
			return
		end
		local realT = os.clock() - t0
		if realT < 0 then
			return
		end
		local ct, holdIndex, holdElapsed = Timeline.toChoreo(holds, realT)
		local frameCam = nil
		if ctx.impact then
			if holdIndex > 0 then
				frameCam = ctx.impact.show(holds[holdIndex].seq, holdElapsed)
			else
				ctx.impact.hide()
			end
			ctx.impact.update(dt)
		end
		if ctx.camera then
			ctx.camera.update(ct, realT, dt, frameCam)
		end
	end

	running = running + 1
	-- Stepped arriva dopo l'Animator: e' il momento giusto per scrivere Motor6D.Transform
	steppedConnection = RunService.Stepped:Connect(function(_, dt)
		step(dt)
	end)
	RunService:BindToRenderStep(renderName, Enum.RenderPriority.Camera.Value + 1, render)
end

return Cutscene
