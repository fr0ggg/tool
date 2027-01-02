--[[
	SCENA: "Mietitore d'Ombre" - cosa succede a ogni evento della mossa.
	Ogni funzione corrisponde a un "name" negli Events di Shared/Moves/Ombra.
	(gli eventi comuni a tutte le mosse stanno in Director)

	Qui quasi niente brilla: pozze, cloni, mezzelune e spine sono materia NERA opaca,
	con un filo cremisi. Le cose che devono restare ferme durante gli impact frame
	(pozze, cloni, spine) seguono il tempo della coreografia (ctx.ct), non l'orologio.
]]

local Client = script.Parent.Parent
local Fx = require(Client.Fx)
local Vfx = require(Client.Vfx)
local K = require(Client.SceneKit)
local Shared = require(Client.Shared)
local Timeline = Shared.Timeline

local Scene = {}

local pi = math.pi
local rad = math.rad
local swordTip = K.swordTip
local swordMid = K.swordMid
local feetOf = K.feetOf

local BLACK = Color3.fromRGB(7, 5, 9)
local SMOKE = Color3.fromRGB(22, 18, 26)
local PLASTIC = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local UP = Vector3.new(0, 1, 0)

local function clamp01(x)
	return Fx.clamp01(x)
end

---------------------------------------------------------------------
-- fumo nero (particelle senza luce propria)
---------------------------------------------------------------------
local function smoke(ctx, pos, count, scale, rise, thin)
	scale = scale or 1
	thin = thin or 0.3
	Vfx.burst(ctx, {
		cf = CFrame.new(pos),
		count = count or 8,
		texture = ctx.textures.Smoke,
		color = Fx.cs(BLACK, SMOKE),
		size = { { 0, 0.8 * scale }, { 0.4, 2.6 * scale }, { 1, 3.6 * scale } },
		transparency = { { 0, thin }, { 0.5, 0.5 + thin * 0.5 }, { 1, 1 } },
		life = { 0.6, 1.3 },
		speed = { 2 * scale, 9 * scale },
		spread = 50,
		accel = Vector3.new(0, rise or 7, 0),
		drag = 2.5,
		emission = 0,
		brightness = 1,
		rotSpeed = 50,
	})
end

-- scintille cremisi (niente bianco: qui la luce e' poca e rossa)
local function embers(ctx, pos, dir, count)
	local cf = CFrame.new(pos)
	local spread = 180
	if dir then
		cf = CFrame.lookAt(pos, pos + dir) * CFrame.Angles(-pi / 2, 0, 0)
		spread = 34
	end
	Vfx.burst(ctx, {
		cf = cf,
		count = count or 20,
		color = Fx.cs(ctx.palette.Edge, ctx.palette.Hot),
		size = { { 0, 0.42 }, { 0.3, 0.26 }, { 1, 0 } },
		life = { 0.2, 0.55 },
		speed = { 30, 80 },
		spread = spread,
		drag = 4,
		emission = 0.5,
		brightness = 2.5,
	})
end

---------------------------------------------------------------------
-- POZZE D'OMBRA: dischi neri con un filo rosso, che si allargano, strisciano e rientrano.
-- Ogni pozza ha due "tween" in tempo di coreografia: raggio e posizione.
---------------------------------------------------------------------
local RIM = 18

local function placePool(ctx, p)
	local r = p.r
	local rim = p.rim
	if r < 0.04 then
		p.disc.Transparency = 1
		for j = 1, RIM do
			rim[j].Transparency = 1
		end
		p.emitter.Enabled = false
		return
	end
	local base = ctx.frame(p.x, 0, p.z) * CFrame.Angles(0, p.yaw, 0)
	local long = 2 * r * p.stretch
	-- un cilindro ha l'asse lungo X: lo metto in piedi (asse verso l'alto)
	p.disc.Size = Vector3.new(0.07, 2 * r, long)
	p.disc.CFrame = base * CFrame.new(0, 0.06, 0) * CFrame.Angles(0, 0, pi / 2)
	p.disc.Transparency = 0
	-- il filo rosso: un anello di segmenti lungo il bordo (ellisse quando la pozza corre)
	local w = math.min(r * 0.1, 0.16)
	local rx = r + w * 0.3
	local rz = r * p.stretch + w * 0.3
	local step = 2 * pi / RIM
	for j = 1, RIM do
		local th = (j - 0.5) * step
		local cs = math.cos(th)
		local sn = math.sin(th)
		local at = Vector3.new(rx * cs, 0.09, rz * sn)
		local tan = Vector3.new(-rx * sn, 0, rz * cs)
		rim[j].Size = Vector3.new(w, 0.05, tan.Magnitude * step * 1.12)
		rim[j].CFrame = base * CFrame.lookAt(at, at + tan)
		rim[j].Transparency = 0.1
	end
	p.host.Size = Vector3.new(math.max(1.4 * r, 0.2), 0.2, math.max(1.4 * r * p.stretch, 0.2))
	p.host.CFrame = base * CFrame.new(0, 0.2, 0)
	p.emitter.Enabled = true
	p.emitter.Rate = 5 + r * 5
end

local function getPool(ctx, key, x, z)
	local pools = ctx.state.pools
	local p = pools[key]
	if p then
		return p
	end
	p = {
		x = x or 0, z = z or 0, r = 0, stretch = 1, yaw = 0,
		disc = Fx.part(ctx.folder, "Cylinder", Vector3.new(0.07, 0.1, 0.1), ctx.frame(x or 0, 0, z or 0), BLACK, PLASTIC, 1),
		rim = {},
		host = Fx.host(ctx.folder, ctx.frame(x or 0, 0.2, z or 0)),
	}
	p.disc.Name = "ShadowPool"
	for j = 1, RIM do
		p.rim[j] = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.05, 0.1), p.disc.CFrame, ctx.palette.Edge, NEON, 1)
	end
	-- fili di fumo nero che salgono dalla pozza
	p.emitter = Fx.new("ParticleEmitter", {
		Enabled = false,
		Texture = ctx.textures.Smoke,
		Color = Fx.cs(BLACK, SMOKE),
		Size = Fx.ns({ { 0, 0.5 }, { 0.5, 1.5 }, { 1, 0.4 } }),
		Transparency = Fx.ns({ { 0, 0.3 }, { 0.7, 0.6 }, { 1, 1 } }),
		Lifetime = NumberRange.new(0.7, 1.5),
		Speed = NumberRange.new(2, 6),
		SpreadAngle = Vector2.new(8, 8),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-40, 40),
		Rate = 8,
		Acceleration = Vector3.new(0, 3, 0),
		Drag = 1,
		LightEmission = 0,
		LightInfluence = 0,
		Brightness = 1,
		EmissionDirection = Enum.NormalId.Top,
	}, p.host)
	pools[key] = p
	return p
end

local function poolRadius(ctx, p, r, dur)
	p.rt = { from = p.r, to = r, t0 = ctx.ct, dur = math.max(dur or 0.3, 0.01) }
end

local function updatePools(ctx)
	local ct = ctx.ct
	for _, p in pairs(ctx.state.pools) do
		local dirty = false
		local rt = p.rt
		if rt then
			local a = clamp01((ct - rt.t0) / rt.dur)
			p.r = Fx.lerp(rt.from, rt.to, Timeline.ease("quadOut", a))
			if a >= 1 then
				p.rt = nil
			end
			dirty = true
		end
		local mt = p.mt
		if mt then
			local a = clamp01((ct - mt.t0) / mt.dur)
			local e = Timeline.ease("quadInOut", a)
			p.x = Fx.lerp(mt.fx, mt.tx, e)
			p.z = Fx.lerp(mt.fz, mt.tz, e)
			-- in corsa si allunga e si stringe, poi torna tonda
			local run = math.sin(a * pi)
			p.stretch = 1 + (mt.stretch - 1) * run
			p.r = Fx.lerp(mt.r0, mt.r, math.min(run * 1.6, 1))
			if a >= 1 then
				p.mt = nil
				p.stretch = 1
			end
			dirty = true
		end
		if dirty then
			placePool(ctx, p)
		end
	end
end

---------------------------------------------------------------------
-- CLONI D'OMBRA: statue nere dell'attaccante, in due pose fotografate dal vivo
-- ("wind" = caricamento, "cut" = colpo). Salgono dalla pozza, scattano, colpiscono
-- cambiando posa di colpo e poi colano di nuovo a terra.
---------------------------------------------------------------------
local RISE = 0.34 -- secondi per uscire dalla pozza
local LUNGE = 0.09 -- lo scatto prima del colpo
local STAY = 0.2 -- resta in posa dopo il colpo
local MELT = 0.32 -- torna nella pozza
local DEPTH = 6.6

local function showSlot(parts, base, alpha)
	local tr = 1 - alpha
	for i = 1, #parts do
		local e = parts[i]
		e.part.CFrame = base * e.rel
		e.part.Transparency = tr
	end
end

local function hideSlot(parts)
	for i = 1, #parts do
		parts[i].part.Transparency = 1
	end
end

local function updateClones(ctx)
	local clones = ctx.state.clones
	if not clones then
		return
	end
	local ct = ctx.ct
	local move = ctx.move
	local reach = move.CloneReach
	for i = 1, #clones do
		local c = clones[i]
		local def = c.def
		local lt = ct - def.rise
		local st = ct - def.strike
		if c.done then
			-- niente
		elseif lt < 0 then
			-- non ancora
		elseif st >= STAY + MELT then
			hideSlot(c.wind)
			hideSlot(c.cut)
			c.done = true
		else
			local dist = c.dist
			local y = 0
			local slot = c.wind
			local other = c.cut
			if st < -LUNGE then
				y = -DEPTH * (1 - Timeline.ease("quartOut", clamp01(lt / RISE)))
			elseif st < 0 then
				dist = Fx.lerp(c.dist, reach + 0.4, Timeline.ease("quadIn", (st + LUNGE) / LUNGE))
			else
				slot = c.cut
				other = c.wind
				dist = reach
				if st > STAY then
					y = -DEPTH * Timeline.ease("quadIn", (st - STAY) / MELT)
					if not c.melting then
						c.melting = true
						smoke(ctx, ctx.point(c.tx - c.dx * dist, 0.6, c.tz - c.dz * dist), 10, 1.2, 5)
					end
				end
			end
			local base = ctx.frame(c.tx - c.dx * dist, y, c.tz - c.dz * dist) * CFrame.Angles(0, rad(def.yaw), 0)
			hideSlot(other)
			showSlot(slot, base, 1)
		end
	end
end

local function buildSlot(ctx, list)
	local parts = {}
	if not list then
		return parts
	end
	for j = 1, #list do
		local e = list[j]
		if e.src.Parent then
			local g = e.src:Clone()
			g:ClearAllChildren()
			g.Anchored = true
			g.CanCollide = false
			g.CanQuery = false
			g.CanTouch = false
			g.CastShadow = false
			if g:IsA("MeshPart") then
				g.TextureID = ""
			end
			if e.edge then
				g.Material = NEON
				g.Color = ctx.palette.Edge
			else
				g.Material = PLASTIC
				g.Color = BLACK
			end
			g.Transparency = 1
			g.Parent = ctx.folder
			parts[#parts + 1] = { part = g, rel = e.rel }
			if e.head then
				-- due occhi rossi
				for s = -1, 1, 2 do
					local eye = Fx.part(ctx.folder, "Ball", Vector3.new(0.17, 0.17, 0.17), g.CFrame, ctx.palette.Edge, NEON, 1)
					parts[#parts + 1] = { part = eye, rel = e.rel * CFrame.new(0.22 * s, 0.1, -e.size.Z / 2 - 0.02) }
				end
			end
		end
	end
	return parts
end

---------------------------------------------------------------------
-- SPINE NERE: lame triangolari (due cunei schiena contro schiena) che escono dalla pozza
---------------------------------------------------------------------
local SPIKE_RISE = 0.12

local function updateSpikes(ctx)
	local spikes = ctx.state.spikes
	if not spikes or spikes.settled then
		return
	end
	local lt = ctx.ct - spikes.t0
	local all = true
	for i = 1, #spikes.list do
		local s = spikes.list[i]
		local a = clamp01((lt - s.delay) / SPIKE_RISE)
		if a < 1 then
			all = false
		end
		local g = Timeline.ease("backOut", a)
		if g <= 0.01 then
			s.a.Transparency = 1
			s.b.Transparency = 1
			s.core.Transparency = 1
		else
			local h = math.max(s.h * g, 0.1)
			local w = s.w * (0.5 + 0.5 * math.min(g, 1))
			local mid = s.base * CFrame.new(0, h / 2 - 0.3, 0)
			s.a.Size = Vector3.new(s.thick, h, w / 2)
			s.a.CFrame = mid * CFrame.new(0, 0, -w / 4)
			s.b.Size = Vector3.new(s.thick, h, w / 2)
			s.b.CFrame = mid * CFrame.new(0, 0, w / 4) * CFrame.Angles(0, pi, 0)
			s.a.Transparency = 0
			s.b.Transparency = 0
			-- una vena rossa nel cuore della spina
			s.core.Size = Vector3.new(s.thick + 0.04, h * 0.7, 0.06)
			s.core.CFrame = mid * CFrame.new(0, -h * 0.12, 0)
			s.core.Transparency = 0.1
		end
	end
	if all then
		spikes.settled = true
	end
end

---------------------------------------------------------------------
-- MEZZALUNA NERA con il filo cremisi (o.cf: l'arco sta nel piano XZ, centrato su -Z)
---------------------------------------------------------------------
local function darkCrescent(ctx, o)
	local cf0 = o.cf
	local half = rad(o.arc or 170) / 2
	local n = 12
	local step = (half * 2) / n
	local body = {}
	local rim = {}
	for j = 1, n do
		body[j] = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), cf0, BLACK, PLASTIC, 0)
		rim[j] = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), cf0, o.color or ctx.palette.Edge, NEON, 0)
	end
	local r0 = o.r0 or 2.8
	local r1 = o.r1 or 6.2
	local width = o.width or 2.2
	local tanStep = math.tan(step / 2)
	ctx.animate(o.dur or 0.4, function(a)
		local r = Fx.lerp(r0, r1, Timeline.ease("quartOut", a))
		local cf = cf0
		if o.move then
			cf = cf0 + o.move * Timeline.ease("quadOut", a)
		end
		local tr = 0
		if a > 0.45 then
			tr = (a - 0.45) / 0.55
		end
		local w = width * (1 - a * a * 0.6)
		local len = 2 * r * tanStep * 1.08
		for j = 1, n do
			local theta = -half + (j - 0.5) * step
			local u = theta / half
			local sw = math.max(w * math.max(1 - u * u, 0) ^ 0.75, 0.05)
			local seg = cf * CFrame.Angles(0, -theta, 0)
			body[j].Size = Vector3.new(len, 0.08, sw)
			body[j].CFrame = seg * CFrame.new(0, 0, -(r - sw / 2))
			body[j].Transparency = tr
			rim[j].Size = Vector3.new(len, 0.1, math.max(sw * 0.13, 0.05))
			rim[j].CFrame = seg * CFrame.new(0, 0, -r)
			rim[j].Transparency = tr
		end
	end, function()
		for j = 1, n do
			body[j]:Destroy()
			rim[j]:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- OCCHI ROSSI: due puntini che seguono la testa e si spengono
---------------------------------------------------------------------
local function redEyes(ctx, character, dur, glint)
	local head = character and character:FindFirstChild("Head")
	if not head then
		return
	end
	local depth = head.Size.Z / 2 + 0.03
	for s = -1, 1, 2 do
		local offset = CFrame.new(0.22 * s, 0.1, -depth)
		local eye = Fx.part(ctx.folder, "Ball", Vector3.new(0.18, 0.18, 0.18), head.CFrame * offset, ctx.palette.Edge, NEON, 0)
		ctx.animate(dur, function(a)
			if head.Parent then
				eye.CFrame = head.CFrame * offset
			end
			eye.Transparency = a * a * a
		end, function()
			eye:Destroy()
		end)
		if glint then
			Vfx.glint(ctx, (head.CFrame * offset).Position, glint, 0.34, ctx.palette.Edge)
		end
	end
end

-- Gli impact frame coprono lo schermo e fermano la coreografia, ma l'orologio degli effetti
-- continua: quello che deve vedersi parte quando la sequenza e' finita.
local function afterImpact(ctx, name, fn)
	local seq = ctx.move.Impact and ctx.move.Impact[name]
	local wait = 0
	if seq then
		wait = Shared.MoveKit.seqDuration(seq) + 0.02
	end
	ctx.after(wait, fn)
end

---------------------------------------------------------------------
-- il "motore" della scena: aggiorna pozze, cloni e spine a ogni frame
---------------------------------------------------------------------
local function ensure(ctx)
	local S = ctx.state
	if S.ready then
		return
	end
	S.ready = true
	S.pools = {}
	S.snaps = {}
	ctx.loop(function()
		updatePools(ctx)
		updateClones(ctx)
		updateSpikes(ctx)
	end)
end

---------------------------------------------------------------------
-- 1. LA LUCE SE NE VA, LA POZZA, LA LAMA
---------------------------------------------------------------------
function Scene.drain(ctx)
	ensure(ctx)
	ctx.bars(0.12, 0.6)
	ctx.grade({ Brightness = -0.14, Contrast = 0.24, Saturation = -0.45, TintColor = Color3.fromRGB(200, 190, 208) }, 1.3)
	ctx.sound("Unsheath", 0.45, 0.38)
end

-- ev.key, ev.at = { x, z }, ev.r, ev.dur: una pozza nuova che si allarga
function Scene.pool(ctx, ev)
	ensure(ctx)
	local p = getPool(ctx, ev.key, ev.at[1], ev.at[2])
	poolRadius(ctx, p, ev.r, ev.dur)
	smoke(ctx, ctx.point(ev.at[1], 0.3, ev.at[2]), 6, 0.8, 4)
end

function Scene.poolTo(ctx, ev)
	ensure(ctx)
	local p = ctx.state.pools[ev.key]
	if p then
		poolRadius(ctx, p, ev.r, ev.dur)
	end
end

-- la pozza striscia fino a ev.to = { x, z } allungandosi (ev.stretch) e stringendosi (ev.r)
function Scene.poolMove(ctx, ev)
	ensure(ctx)
	local p = ctx.state.pools[ev.key]
	if not p then
		return
	end
	local dx = ev.to[1] - p.x
	local dz = ev.to[2] - p.z
	p.rt = nil
	p.yaw = math.atan2(dx, dz)
	p.mt = { fx = p.x, fz = p.z, tx = ev.to[1], tz = ev.to[2], t0 = ctx.ct, dur = math.max(ev.dur or 0.5, 0.01), r0 = p.r, r = ev.r or p.r, stretch = ev.stretch or 2.5 }
	-- un filo rosso raso terra lungo il percorso
	Vfx.line(ctx, {
		p0 = ctx.point(p.x, 0.12, p.z), p1 = ctx.point(ev.to[1], 0.12, ev.to[2]),
		width = 0.22, color = ctx.palette.Hot, dur = (ev.dur or 0.5) + 0.5, grow = ev.dur or 0.5, hold = 0.1,
	})
	ctx.sound("Lunge", 0.5, 0.45)
end

function Scene.grab(ctx)
	local hand = ctx.rigA.rightHand()
	local pos = feetOf(ctx, ctx.rigA)
	if hand then
		pos = Vector3.new(hand.Position.X, ctx.groundY + 0.15, hand.Position.Z)
	end
	K.flatRing(ctx, pos, 0.3, 2.6, 0.5, ctx.palette.Hot, 0.22)
	smoke(ctx, pos, 8, 0.8, 6)
	ctx.sound("Lunge", 0.35, 0.4)
end

-- la lama esce dalla pozza: compare mentre il braccio sale
function Scene.swordRise(ctx)
	local sword = ctx.sword
	if not sword then
		return
	end
	ctx.animate(0.34, function(a)
		sword.setAlpha(a)
		sword.setGlow(2.4 * (1 - a) + 0.8)
	end, function()
		sword.setAlpha(1)
		sword.setGlow(0.8)
	end)
	local feet = feetOf(ctx, ctx.rigA)
	K.flatRing(ctx, feet, 0.4, 4.2, 0.7, ctx.palette.Edge, 0.18)
	for i = 0, 3 do
		ctx.after(i * 0.09, function()
			smoke(ctx, swordMid(ctx), 5, 0.7, 2)
		end)
	end
	Vfx.light(ctx, feet + UP * 2, ctx.palette.Edge, 3, 16, 0.8)
	ctx.sound("Unsheath", 0.8, 0.55)
end

function Scene.eyes(ctx)
	redEyes(ctx, ctx.attacker, 0.9, 1.5)
	ctx.sound("Lunge", 0.3, 2.2)
end

---------------------------------------------------------------------
-- 2. AFFONDA, STRISCIA, RIEMERGE
---------------------------------------------------------------------
function Scene.sinkStart(ctx)
	local feet = ctx.point(0, 0.15, ctx.move.StartZ)
	for i = 0, 2 do
		ctx.after(i * 0.13, function()
			K.flatRing(ctx, feet, 0.6, 5.2, 0.6, ctx.palette.Hot, 0.2)
			smoke(ctx, feet + UP * (0.4 + i * 0.8), 7, 1, 3)
		end)
	end
	ctx.sound("Unsheath", 0.6, 0.3)
end

-- far sparire / ricomparire l'attaccante insieme alla lama: ev.to = 0 o 1, ev.dur
function Scene.fadeA(ctx, ev)
	local S = ctx.state
	local from = S.alphaA
	if from == nil then
		from = 1
	end
	local to = ev.to
	S.alphaA = to
	local sword = ctx.sword
	if sword and to < 1 then
		sword.trail.Enabled = false
	end
	ctx.animate(ev.dur or 0.2, function(a)
		local v = Fx.lerp(from, to, a)
		ctx.fade("A", v)
		if sword then
			sword.setAlpha(v)
		end
	end, function()
		ctx.fade("A", to)
		if sword then
			sword.setAlpha(to)
		end
	end)
end

function Scene.emerge(ctx)
	local b = ctx.move.Beats
	local p = ctx.state.pools and ctx.state.pools.a
	local x = 0
	local z = 0
	if p then
		x = p.x
		z = p.z
	end
	local feet = ctx.point(x, 0.15, z)
	for i = 0, 3 do
		ctx.after(i * 0.07, function()
			smoke(ctx, feet + UP * (0.5 + i * 1.1), 8, 1.1, 5)
		end)
	end
	K.flatRing(ctx, feet, 0.5, 4.5, 0.55, ctx.palette.Hot, 0.2)
	ctx.sound("Lunge", 0.5, 0.35)
	if b then
		ctx.shake(0.1)
	end
end

function Scene.eyesCut(ctx)
	redEyes(ctx, ctx.attacker, 1.1, 1.8)
	ctx.sound("Unsheath", 0.7, 1.9)
	ctx.sound("Thunder", 0.25, 0.35)
end

---------------------------------------------------------------------
-- 3. PRIMA FALCIATA + I CLONI
---------------------------------------------------------------------
-- fotografa la posa dell'attaccante: ev.slot = "wind" / "cut", ev.at = { x, z }, ev.yaw (gradi, stage)
function Scene.snap(ctx, ev)
	ensure(ctx)
	local ref = ctx.frame(ev.at[1], 0, ev.at[2]) * CFrame.Angles(0, rad(ev.yaw), 0)
	local list = {}
	local all = ctx.attacker:GetDescendants()
	for i = 1, #all do
		local d = all[i]
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency < 0.95 then
			list[#list + 1] = { src = d, rel = ref:ToObjectSpace(d.CFrame), size = d.Size, edge = d.Name == "Edge", head = d.Name == "Head" }
		end
	end
	ctx.state.snaps[ev.slot] = list
end

function Scene.reapOne(ctx)
	afterImpact(ctx, "reap1", function()
		local target = ctx.rigT.center()
		darkCrescent(ctx, {
			cf = ctx.frame(0.3, 3.1, -2.6) * CFrame.Angles(0, pi, 0) * CFrame.Angles(rad(8), 0, rad(-22)),
			arc = 210, r0 = 2.6, r1 = 6.6, width = 2.6, dur = 0.42, move = K.dir(ctx, 0, 0, 1.6),
		})
		Vfx.line(ctx, { p0 = target + K.dir(ctx, 9, 0.3, 0), p1 = target + K.dir(ctx, -9, -0.3, 0), width = 0.5, color = ctx.palette.Edge, dur = 0.5, grow = 0.03, hold = 0.12 })
		embers(ctx, target, K.dir(ctx, -0.3, 0.2, 1), 26)
		smoke(ctx, target, 10, 1.2, 3)
		ctx.shake(0.4)
	end)
	ctx.sound("Slash", 0.9, 0.62)
	ctx.sound("Lunge", 0.6, 0.6)
end

function Scene.clonesRise(ctx)
	ensure(ctx)
	local S = ctx.state
	local move = ctx.move
	local defs = move.Clones
	local center = move.Center
	local clones = {}
	for i = 1, #defs do
		local def = defs[i]
		local dx = center[1] - def.x
		local dz = center[3] - def.z
		local dist = math.sqrt(dx * dx + dz * dz)
		clones[i] = {
			def = def, dist = dist, dx = dx / dist, dz = dz / dist, tx = center[1], tz = center[3],
			wind = buildSlot(ctx, S.snaps.wind), cut = buildSlot(ctx, S.snaps.cut),
		}
		-- la sua pozza: si apre un attimo prima che salga e si chiude quando torna giu'
		local p = getPool(ctx, "c" .. i, def.x, def.z)
		ctx.after(math.max(def.rise - ctx.ct, 0), function()
			poolRadius(ctx, p, 1.9, 0.2)
			smoke(ctx, ctx.point(def.x, 0.4, def.z), 8, 1, 6)
		end)
	end
	S.clones = clones
	ctx.sound("Unsheath", 0.6, 0.42)
	ctx.sound("Lunge", 0.4, 0.3)
end

local CUT_ROLL = { 68, -18, -62, 14 }

function Scene.cloneHit(ctx, ev)
	local S = ctx.state
	local i = ev.index
	local def = ctx.move.Clones[i]
	local center = ctx.move.Center
	local target = ctx.rigT.center()
	local dir = K.dir(ctx, center[1] - def.x, 0, center[3] - def.z).Unit
	local roll = rad(CUT_ROLL[i] or 0)
	darkCrescent(ctx, {
		cf = CFrame.lookAt(target - dir * 2.2, target + dir) * CFrame.Angles(0, 0, roll),
		arc = 170, r0 = 2.2, r1 = 5.4, width = 2.0, dur = 0.34, move = dir * 2.4,
	})
	local side = (CFrame.lookAt(target, target + dir) * CFrame.Angles(0, 0, roll)).RightVector
	Vfx.line(ctx, { p0 = target - side * 7, p1 = target + side * 7, width = 0.4, color = ctx.palette.Edge, dur = 0.36, grow = 0.03, hold = 0.06 })
	embers(ctx, target, dir, 16)
	smoke(ctx, target, 6, 0.9, 2)
	-- la pozza del clone si richiude mentre lui cola via
	local p = S.pools and S.pools["c" .. i]
	if p then
		ctx.after(STAY + MELT * 0.5, function()
			poolRadius(ctx, p, 0, 0.3)
		end)
	end
	ctx.shake(0.26)
	ctx.sound("Slash", 0.7, 0.6 + i * 0.06)
end

---------------------------------------------------------------------
-- 4. LE SPINE
---------------------------------------------------------------------
function Scene.commandLow(ctx)
	local center = ctx.move.Center
	ensure(ctx)
	local p = getPool(ctx, "t", center[1], center[3])
	poolRadius(ctx, p, 3.4, 0.12)
	K.flatRing(ctx, ctx.point(center[1], 0.15, center[3]), 5, 0.8, 0.14, ctx.palette.Edge, 0.2)
	ctx.sound("Lunge", 0.5, 0.5)
end

function Scene.spikesUp(ctx)
	ensure(ctx)
	local S = ctx.state
	local rng = ctx.rng
	local center = ctx.move.Center
	local lift = ctx.move.Lift
	local list = {}
	local n = 11
	for i = 1, n do
		local ang = (i / n) * 2 * pi + rng:NextNumber(-0.25, 0.25)
		local dist = rng:NextNumber(0.6, 2.0)
		local h = rng:NextNumber(lift + 2.2, lift + 4.8)
		local lean = rad(rng:NextNumber(4, 13))
		if i == 1 then
			dist = 0.15
			h = lift + 4.2
			lean = 0
		elseif i > 7 then
			-- una corona esterna piu' bassa
			dist = rng:NextNumber(2.2, 3.1)
			h = rng:NextNumber(1.6, 3.4)
			lean = -rad(rng:NextNumber(6, 20))
		end
		-- lean > 0: si piega verso il centro (dove sta il bersaglio)
		local base = ctx.frame(center[1], 0, center[3]) * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -dist) * CFrame.Angles(lean, 0, 0) * CFrame.Angles(0, rng:NextNumber(-0.6, 0.6), 0)
		local w = rng:NextNumber(1.0, 1.7)
		list[i] = {
			a = Fx.part(ctx.folder, "Wedge", Vector3.new(0.2, 0.1, 0.2), base, BLACK, PLASTIC, 1),
			b = Fx.part(ctx.folder, "Wedge", Vector3.new(0.2, 0.1, 0.2), base, BLACK, PLASTIC, 1),
			core = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), base, ctx.palette.Hot, NEON, 1),
			base = base, h = h, w = w, thick = rng:NextNumber(0.3, 0.5), delay = rng:NextNumber(0, 0.035),
		}
	end
	S.spikes = { t0 = ctx.ct, list = list }

	local pos = ctx.point(center[1], 0.1, center[3])
	-- dopo gli impact frame: terreno, polvere, botto
	afterImpact(ctx, "spikes", function()
		Vfx.cracks(ctx, { pos = pos, count = 8, reach = { 5, 9 }, color = ctx.palette.Hot, width = 0.3, dur = 1.6 })
		Vfx.debris(ctx, { pos = pos, count = 12, power = 30, scale = 0.6, color = ctx.ground.color, material = ctx.ground.material, dur = 1.3 })
		Vfx.dust(ctx, pos, 16, 1.3, SMOKE)
		K.flatRing(ctx, pos, 1, 11, 0.5, ctx.palette.Edge, 0.35)
		Vfx.shards(ctx, { pos = pos + UP * 1.5, count = 16, size = { 0.2, 0.5 }, thin = 0.4, color = BLACK, material = PLASTIC, power = 20, up = 16, gravity = 46, dur = 1.1 })
		Vfx.light(ctx, pos + UP * 3, ctx.palette.Edge, 5, 26, 0.7)
		ctx.shake(0.95)
		ctx.sound("Boom", 0.9, 0.5)
	end)
	embers(ctx, ctx.rigT.center(), UP, 30)
	ctx.sound("Slash", 0.9, 0.5)
end

---------------------------------------------------------------------
-- 5. IL BUIO E LA FALCIATA
---------------------------------------------------------------------
function Scene.darkness(ctx)
	ctx.grade({ Brightness = -0.34, Contrast = 0.5, Saturation = -0.35, TintColor = Color3.fromRGB(190, 164, 176) }, 0.4)
	local center = ctx.move.Center
	-- un solo lume cremisi sotto il bersaglio
	Vfx.light(ctx, ctx.point(center[1], 1.2, center[3]), ctx.palette.Edge, 4, 22, 3.2)
	smoke(ctx, feetOf(ctx, ctx.rigA) + UP, 8, 0.9, 3)
	ctx.sound("Unsheath", 0.5, 0.3)
	ctx.sound("Thunder", 0.3, 0.3)
end

function Scene.eyesWalk(ctx)
	redEyes(ctx, ctx.attacker, 1.5, nil)
	local feet = feetOf(ctx, ctx.rigA)
	for i = 0, 3 do
		ctx.after(i * 0.08, function()
			smoke(ctx, feet + UP * (0.6 + i * 1.2), 7, 1.1, 2)
		end)
	end
	ctx.sound("Lunge", 0.35, 0.3)
end

-- primo tempo: la riga rossa resta sospesa nel buio finche' non arriva lo strappo
function Scene.reapLine(ctx)
	ensure(ctx)
	local S = ctx.state
	local target = ctx.rigT.center()
	local e = ctx.move.EndAttacker
	local dir = K.dir(ctx, e[1] - 2.5, 0, e[3] - 4.7).Unit
	local cf = CFrame.lookAt(target, target + dir)
	local length = 46
	local glow = Fx.part(ctx.folder, "Block", Vector3.new(0.34, 0.34, 0.1), cf, ctx.palette.Edge, NEON, 0)
	local core = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), cf, ctx.palette.Core, NEON, 0)
	S.redLine = { glow = glow, core = core, cf = cf, length = length, dir = dir, at = target }
	ctx.animate(0.06, function(a)
		local l = math.max(length * a, 0.1)
		glow.Size = Vector3.new(0.34, 0.34, l)
		core.Size = Vector3.new(0.1, 0.1, l)
	end, nil)
	afterImpact(ctx, "reapA", function()
		embers(ctx, target, dir, 24)
		Vfx.light(ctx, target, ctx.palette.Edge, 6, 24, 0.5)
		ctx.shake(0.4)
	end)
	ctx.sound("Slash", 1, 0.5)
	ctx.sound("Lunge", 0.8, 0.7)
end

function Scene.landPool(ctx)
	ensure(ctx)
	local e = ctx.move.EndAttacker
	local p = getPool(ctx, "end", e[1], e[3])
	poolRadius(ctx, p, 2.6, 0.3)
	smoke(ctx, ctx.point(e[1], 0.3, e[3]), 8, 1, 3)
	Vfx.dust(ctx, ctx.point(e[1], 0.2, e[3]), 6, 0.7, SMOKE)
end

-- secondo tempo: lo strappo. La riga si spalanca e tutto quello che era fermo si rompe
function Scene.reapBurst(ctx)
	local S = ctx.state
	afterImpact(ctx, "reapB", function()
		local target = ctx.rigT.center()
		local line = S.redLine
		local dir = K.dir(ctx, 0, 0, -1)
		if line then
			S.redLine = nil
			dir = line.dir
			local glow = line.glow
			local core = line.core
			ctx.animate(0.42, function(a)
				local w = 0.34 + 1.8 * Timeline.ease("quartOut", a)
				glow.Size = Vector3.new(0.12, w * (1 - a), line.length)
				core.Size = Vector3.new(0.05, w * 0.35 * (1 - a), line.length)
				glow.Transparency = a * a
				core.Transparency = a * a
			end, function()
				glow:Destroy()
				core:Destroy()
			end)
		end
		-- due mezzelune nere che si spalancano sopra e sotto la riga (nel piano verticale della corsa)
		local along = CFrame.lookAt(target, target + dir) * CFrame.Angles(0, pi / 2, 0)
		darkCrescent(ctx, { cf = along * CFrame.Angles(pi / 2, 0, 0), arc = 190, r0 = 1.6, r1 = 8.5, width = 3.4, dur = 0.5, move = UP * 1.2 })
		darkCrescent(ctx, { cf = along * CFrame.Angles(-pi / 2, 0, 0), arc = 190, r0 = 1.6, r1 = 7.5, width = 3.0, dur = 0.5, move = UP * -0.8, color = ctx.palette.Hot })
		Vfx.ring(ctx, { cf = CFrame.lookAt(target, target + dir) * CFrame.Angles(pi / 2, 0, 0), r0 = 1, r1 = 13, dur = 0.5, thickness = 0.5, color = ctx.palette.Edge })
		embers(ctx, target, dir, 50)
		embers(ctx, target, -dir, 34)
		Vfx.shards(ctx, { pos = target, count = 26, size = { 0.15, 0.45 }, thin = 0.2, colors = { ctx.palette.Edge, ctx.palette.Hot, BLACK }, power = 34, up = 6, gravity = 30, flutter = 1.5, dur = 1.5 })
		smoke(ctx, target, 12, 1.4, 2, 0.45)
		Vfx.light(ctx, target, ctx.palette.Edge, 10, 40, 0.6)
		ctx.screenFlash("edge", 0.26, 0.28)
		ctx.shake(1.25)
	end)
	ctx.sound("Slash", 1, 0.45)
	ctx.sound("Slash", 0.8, 0.7)
	ctx.sound("Thunder", 0.7, 0.45)
end

function Scene.spikesCrumble(ctx)
	local S = ctx.state
	local spikes = S.spikes
	S.spikes = nil
	if spikes then
		for i = 1, #spikes.list do
			local s = spikes.list[i]
			local mid = (s.base * CFrame.new(0, s.h * 0.45, 0)).Position
			Vfx.shards(ctx, { pos = mid, count = 5, size = { 0.5, 1.3 }, thin = 0.45, color = BLACK, material = PLASTIC, power = 12, up = 5, gravity = 58, spread = s.h * 0.35, dur = 1.3 })
			s.a:Destroy()
			s.b:Destroy()
			s.core:Destroy()
		end
	end
	local center = ctx.move.Center
	local pos = ctx.point(center[1], 0.2, center[3])
	Vfx.dust(ctx, pos, 14, 1.4, SMOKE)
	smoke(ctx, pos + UP * 2, 14, 1.5, 2)
	local p = S.pools and S.pools.t
	if p then
		poolRadius(ctx, p, 0, 0.5)
	end
	ctx.shake(0.5)
	ctx.sound("Boom", 0.6, 1.2)
end

function Scene.bodyDrop(ctx)
	local pos = feetOf(ctx, ctx.rigT)
	Vfx.dust(ctx, pos, 10, 1, SMOKE)
	ctx.shake(0.28)
	ctx.sound("Boom", 0.5, 0.8)
end

---------------------------------------------------------------------
-- 6. FINALE: la lama torna fumo (al posto della dissolvenza luminosa del Director)
---------------------------------------------------------------------
function Scene.swordDissolve(ctx)
	local sword = ctx.sword
	if not sword then
		return
	end
	sword.trail.Enabled = false
	for i = 0, 3 do
		ctx.after(i * 0.1, function()
			smoke(ctx, swordMid(ctx), 4, 0.5, 4, 0.6)
			smoke(ctx, swordTip(ctx), 4, 0.45, 4, 0.6)
		end)
	end
	ctx.animate(0.5, function(a)
		sword.setAlpha(1 - a)
		sword.setGlow(0.8 * (1 - a))
	end, function()
		sword.setAlpha(0)
		sword.setGlow(0)
	end)
	ctx.sound("Unsheath", 0.45, 0.5)
end

return Scene
