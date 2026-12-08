--[[
	SCENA: "Danza dei Petali" - cosa succede a ogni evento della mossa.
	Ogni funzione corrisponde a un "name" negli Events di Shared/Moves/Petali.
	(gli eventi comuni a tutte le mosse stanno in Director)

	Il filo conduttore sono i petali:
	  - la SCIA A TERRA: a ogni passo della danza resta un petalo, e il percorso disegna un fiore
	  - la NUVOLA: gli stessi petali che nascono dai tagli diventano anello, poi colonna,
	    poi restano sospesi, poi tornano nel bersaglio e lo fanno sbocciare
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
local feetOf = K.feetOf
local flatRing = K.flatRing

local UP = Vector3.new(0, 1, 0)
local SPRING = { Brightness = 0.05, Contrast = 0.04, Saturation = 0.14, TintColor = Color3.fromRGB(255, 236, 240) }
local HUSH = { Brightness = 0.08, Contrast = -0.04, Saturation = -0.3, TintColor = Color3.fromRGB(255, 244, 246) }
local FULL = { Brightness = 0.14, Contrast = 0.06, Saturation = 0.25, TintColor = Color3.fromRGB(255, 226, 236) }

local BLUSH = Color3.fromRGB(255, 208, 224)

local CLOUD_COUNT = 64

---------------------------------------------------------------------
-- aiuti
---------------------------------------------------------------------
local function petalColor(ctx, i)
	local k = i % 4
	if k == 0 then
		return ctx.palette.Core
	elseif k == 1 then
		return ctx.palette.Hot
	end
	return ctx.palette.Edge
end

local function petalColors(ctx)
	return { ctx.palette.Edge, ctx.palette.Core, ctx.palette.Edge, ctx.palette.Hot }
end

-- uno sbuffo di petali (lamine sottili che svolazzano e cadono piano)
local function petals(ctx, pos, count, o)
	o = o or {}
	Vfx.shards(ctx, {
		pos = pos, count = count, size = o.size or { 0.3, 0.62 }, thin = 0.14, colors = petalColors(ctx),
		power = o.power or 12, dir = o.dir, cone = o.cone or 1, up = o.up or 5,
		gravity = o.gravity or 7, drag = o.drag or 1.4, flutter = o.flutter or 4,
		spread = o.spread or 0.8, dur = o.dur or 2.2, ground = o.ground,
	})
end

-- durata (in secondi) della sequenza di impact frame di un evento: gli effetti grossi
-- partono quando il disegno finisce, cosi' non restano nascosti dietro la tavola
local function afterImpact(ctx, ev, fn)
	local seq = ev.impact and ctx.move.Impact[ev.impact]
	local ticks = 0
	if seq then
		for i = 1, #seq do
			ticks = ticks + (seq[i].n or 1)
		end
	end
	local wait = ticks / 60 - 0.03
	if wait > 0.02 then
		ctx.after(wait, fn)
	else
		fn()
	end
	return math.max(wait, 0)
end

local function handPos(ctx)
	local hand = ctx.rigA.rightHand()
	if hand then
		return hand.Position
	end
	return ctx.rigA.center()
end

local function wind(ctx)
	return K.dir(ctx, -1, 0, 0.2)
end

---------------------------------------------------------------------
-- LA NUVOLA DI PETALI (anello -> colonna -> sospesi -> dentro il bersaglio)
---------------------------------------------------------------------
local function newCloud(ctx)
	local rng = ctx.rng
	local cloud = { list = {}, mode = "ring", shown = 0, time = 0, calm = 1, blend = 0, rush = 0 }
	local hidden = CFrame.new(ctx.point(0, -60, 0))
	for i = 1, CLOUD_COUNT do
		local s = rng:NextNumber(0.34, 0.62)
		local part = Fx.part(ctx.folder, "Block", Vector3.new(s, s * 0.14, s * 1.5), hidden, petalColor(ctx, i), Enum.Material.Neon, 1)
		part.Name = "Petal"
		cloud.list[i] = {
			part = part,
			size = part.Size,
			ang = rng:NextNumber(0, 2 * pi),
			r = rng:NextNumber(5.4, 8.8), -- raggio nell'anello
			rc = rng:NextNumber(2.3, 4.4), -- raggio nella colonna
			h = rng:NextNumber(0.5, 3.6),
			hc = rng:NextNumber(0.5, 12),
			w = rng:NextNumber(1.8, 3.2),
			climb = rng:NextNumber(1.6, 3.6),
			axis = Vfx.randomUnit(rng),
			spin = rng:NextNumber(2, 7),
			rot = rng:NextNumber(0, 6),
			phase = rng:NextNumber(0, 6),
			alpha = 0,
			pos = nil,
		}
	end

	cloud.handle = ctx.loop(function(dt)
		cloud.time = cloud.time + dt
		local mode = cloud.mode
		local calmGoal = 1
		if mode == "hang" then
			calmGoal = 0.04
		end
		cloud.calm = cloud.calm + (calmGoal - cloud.calm) * math.min(1, dt * 5)
		if mode ~= "ring" then
			cloud.blend = math.min(1, cloud.blend + dt / 0.9)
		end
		local center = nil
		if mode == "rush" then
			cloud.rush = cloud.rush + dt
			center = ctx.rigT.center()
		end
		local rate = cloud.calm
		local source = nil
		for i = 1, cloud.shown do
			local p = cloud.list[i]
			if not p.pos then
				-- nasce dalla lama
				source = source or K.swordMid(ctx)
				p.pos = source
			end
			p.alpha = math.min(1, p.alpha + dt * 4)
			local scale = 1
			if center then
				local k = math.min(1, (2 + cloud.rush * 44) * dt)
				p.pos = p.pos:Lerp(center, k)
				local d = (p.pos - center).Magnitude
				if d < 2 then
					scale = math.max(d / 2, 0.05)
				end
			else
				local b = cloud.blend
				p.ang = p.ang + p.w * (1 + 0.6 * b) * dt * rate
				if b > 0 then
					p.hc = p.hc + p.climb * dt * rate
					if p.hc > 12.5 then
						p.hc = p.hc - 12
					end
				end
				local r = Fx.lerp(p.r, p.rc, b)
				local h = Fx.lerp(p.h + 0.4 * sin(cloud.time * 2 + p.phase), p.hc, b)
				local goal = ctx.point(r * sin(p.ang), h, r * cos(p.ang))
				p.pos = p.pos:Lerp(goal, math.min(1, dt * 7))
			end
			p.rot = p.rot + p.spin * dt * math.max(rate, 0.06)
			p.part.Size = p.size * scale
			p.part.CFrame = CFrame.new(p.pos) * CFrame.fromAxisAngle(p.axis, p.rot)
			p.part.Transparency = 1 - p.alpha
		end
	end)

	function cloud.show(n)
		cloud.shown = math.min(CLOUD_COUNT, math.max(cloud.shown, n))
	end

	function cloud.destroy()
		cloud.handle.stop = true
		for i = 1, CLOUD_COUNT do
			cloud.list[i].part:Destroy()
		end
	end

	return cloud
end

---------------------------------------------------------------------
-- LA SCIA A TERRA: un petalo a ogni passo. Vista dall'alto, la danza disegna un fiore.
---------------------------------------------------------------------
local function startTrail(ctx)
	local last = nil
	local count = 0
	return ctx.loop(function()
		if count >= 190 then
			return
		end
		local feet = feetOf(ctx, ctx.rigA)
		feet = Vector3.new(feet.X, ctx.groundY + 0.09, feet.Z)
		if last and (feet - last).Magnitude < 1.05 then
			return
		end
		local cf = CFrame.new(feet)
		if last then
			cf = CFrame.lookAt(feet, feet + (feet - last))
		end
		count = count + 1
		local part = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.05, 0.1), cf, petalColor(ctx, count), Enum.Material.Neon, 0.1)
		part.Name = "GroundPetal"
		ctx.animate(0.25, function(a)
			part.Size = Vector3.new(0.8 * a + 0.05, 0.05, 1.8 * a + 0.05)
		end, nil)
		last = feet
	end)
end

---------------------------------------------------------------------
-- IL FIORE DI CILIEGIO: petali a terra che si aprono a raggiera. Ogni petalo e' fatto di
-- fette (larghe a due terzi, strette alla base) e ha la punta divisa in due, come nel sakura.
-- o.count, o.length, o.width, o.color, o.deep (colore verso il cuore), o.turn (gradi),
-- o.tilt (gradi: la punta si alza), o.notch, o.dur, o.open, o.y, o.frame (piano del fiore:
-- se manca e' steso a terra)
---------------------------------------------------------------------
local SLICES = 12
local function flower(ctx, center, o)
	local count = o.count or 5
	local deep = o.deep or o.color
	local list = {}
	for i = 1, count do
		local plane = o.frame or (CFrame.new(center + Vector3.new(0, o.y or 0.12, 0)) * ctx.stage.Rotation)
		local base = plane
			* CFrame.Angles(0, rad((o.turn or 0) + (i - 1) * (360 / count)), 0) * CFrame.Angles(rad(o.tilt or 0), 0, 0)
		local slices = {}
		for j = 1, SLICES do
			local u = (j - 0.5) / SLICES
			local color = o.color
			if u < 0.3 then
				color = deep
			end
			local slice = { u = u }
			slice.a = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.06, 0.1), base, color, Enum.Material.Neon, 1)
			if o.notch and u > 0.8 then
				slice.b = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.06, 0.1), base, color, Enum.Material.Neon, 1)
			end
			slices[j] = slice
		end
		list[i] = { base = base, slices = slices }
	end
	local dur = o.dur or 2
	local open = (o.open or 0.28) / dur
	local step = 1 / SLICES
	ctx.animate(dur, function(a)
		local g = math.min(a / open, 1)
		g = 1 - (1 - g) * (1 - g) * (1 - g)
		local tr = 0
		if a > 0.62 then
			tr = (a - 0.62) / 0.38
		end
		local len = o.length * g
		local thick = math.max(len * step * 1.06, 0.05)
		for i = 1, count do
			local petal = list[i]
			for j = 1, SLICES do
				local slice = petal.slices[j]
				local u = slice.u
				local w = math.max(o.width * (sin(pi * u ^ 1.35) ^ 0.75) * (0.3 + 0.7 * g), 0.05)
				local at = -(0.5 + u * len)
				if slice.b then
					-- la tacca in punta: due lembi che si allontanano
					local gap = w * 0.6 * (u - 0.8) / 0.2
					local half = math.max((w - gap) / 2, 0.05)
					local off = gap / 2 + half / 2
					slice.a.Size = Vector3.new(half, 0.06, thick)
					slice.b.Size = Vector3.new(half, 0.06, thick)
					slice.a.CFrame = petal.base * CFrame.new(-off, 0, at)
					slice.b.CFrame = petal.base * CFrame.new(off, 0, at)
					slice.b.Transparency = tr
				else
					slice.a.Size = Vector3.new(w, 0.06, thick)
					slice.a.CFrame = petal.base * CFrame.new(0, 0, at)
				end
				slice.a.Transparency = tr
			end
		end
	end, function()
		for i = 1, count do
			for j = 1, SLICES do
				local slice = list[i].slices[j]
				slice.a:Destroy()
				if slice.b then
					slice.b:Destroy()
				end
			end
		end
	end)
end

---------------------------------------------------------------------
-- 1. APERTURA: la brezza, il petalo, la katana
---------------------------------------------------------------------
function Scene.breeze(ctx)
	ctx.bars(0.11, 0.45)
	ctx.grade(SPRING, 0.7)
	-- petali che attraversano la scena portati dal vento
	petals(ctx, ctx.point(8, 6, 11.5), 22, { dir = wind(ctx) + Vector3.new(0, -0.12, 0), cone = 0.22, power = 10, up = 0, gravity = 2.2, drag = 0.25, flutter = 3.5, spread = 6, dur = 2.6, ground = false })
	ctx.after(0.5, function()
		petals(ctx, ctx.point(10, 5, 6), 14, { dir = wind(ctx) + Vector3.new(0, -0.1, 0), cone = 0.2, power = 9, up = 0, gravity = 2, drag = 0.25, flutter = 3.5, spread = 5, dur = 2.4, ground = false })
	end)
	ctx.sound("Unsheath", 0.22, 0.45)
end

-- un petalo solo scende svolazzando fino alle dita
function Scene.petalCatch(ctx)
	local start = handPos(ctx) + K.dir(ctx, 3.4, 2.8, -1.2)
	local part = Fx.part(ctx.folder, "Block", Vector3.new(0.5, 0.07, 0.75), CFrame.new(start), ctx.palette.Edge, Enum.Material.Neon, 0)
	local side = K.dir(ctx, 0, 0, 1)
	ctx.animate(0.47, function(a)
		local e = a * a * (3 - 2 * a)
		local pos = start:Lerp(handPos(ctx) + Vector3.new(0, 0.25, 0), e)
		pos = pos + (side * sin(a * 9) * 0.7 + Vector3.new(0, sin(a * 13) * 0.25, 0)) * (1 - a)
		part.CFrame = CFrame.new(pos) * CFrame.Angles(a * 7, a * 4, sin(a * 9) * 0.8)
	end, function()
		part:Destroy()
	end)
end

-- il petalo si allunga in una lama
function Scene.swordBloom(ctx, ev)
	local sword = ctx.sword
	if sword then
		Vfx.line(ctx, { p0 = sword.base.WorldPosition, p1 = sword.tip.WorldPosition, width = 0.55, color = ctx.palette.Edge, dur = 0.5, grow = 0.2 })
		ctx.animate(0.34, function(a)
			sword.setAlpha(a)
			sword.setGlow(5 * (1 - a) + 1.4)
		end, function()
			sword.setAlpha(1)
			sword.setGlow(1.4)
		end)
	end
	ctx.sound("Unsheath", 0.7, 1.3)
	afterImpact(ctx, ev, function()
		local mid = K.swordMid(ctx)
		petals(ctx, mid, 20, { power = 9, up = 4, gravity = 5, flutter = 4, spread = 2.4, dur = 1.6 })
		Vfx.glint(ctx, K.swordTip(ctx), 3.4, 0.3, ctx.palette.Edge)
		Vfx.light(ctx, mid, ctx.palette.Edge, 5, 22, 0.5)
	end)
end

function Scene.bowPetals(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	petals(ctx, feet, 12, { power = 6, up = 5, gravity = 6, flutter = 3, spread = 1.6, dur = 1.8 })
	flatRing(ctx, feet, 0.6, 4.5, 0.6, ctx.palette.Edge, 0.18)
end

---------------------------------------------------------------------
-- 2-3. LA DANZA
---------------------------------------------------------------------
function Scene.danceStart(ctx)
	ctx.state.trail = startTrail(ctx)
	ctx.state.cloud = newCloud(ctx)
	ctx.state.cloud.show(6)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 1, 6, 0.5, ctx.palette.Core, 0.25)
	ctx.sound("Lunge", 0.4, 1.5)
end

local CUT_PETALS = { 14, 22, 30, 38, 46, 56 }
local CUT_FAN = { 14, 18, 16, 18, 20, 26 }

-- un taglio per piroetta: la lama passa attraverso il bersaglio e lascia un ventaglio di petali
function Scene.danceCut(ctx, ev)
	local i = ev.index
	local color = ctx.palette.Edge
	if i % 2 == 0 then
		color = ctx.palette.Hot
	end
	if ctx.state.cloud then
		ctx.state.cloud.show(CUT_PETALS[i] or CLOUD_COUNT)
	end
	ctx.shake(0.2 + i * 0.03)
	ctx.sound("Slash", 0.55, 1.15 + i * 0.09)
	afterImpact(ctx, ev, function()
		local tc = ctx.rigT.center()
		local ac = ctx.rigA.center()
		local y = K.swordMid(ctx).Y
		local from = Vector3.new(ac.X, y, ac.Z)
		local to = Vector3.new(tc.X, y, tc.Z)
		local dist = (to - from).Magnitude
		if dist < 0.5 then
			return
		end
		local tilt = 14
		if i % 2 == 0 then
			tilt = -12
		end
		Vfx.crescent(ctx, {
			cf = CFrame.lookAt(from, to) * CFrame.Angles(0, 0, rad(tilt)),
			arc = 140, r0 = math.max(dist - 2.4, 1), r1 = dist + 2.6, width = 1.5, dur = 0.34, color = color,
		})
		-- la lama viaggia nella direzione in cui guarda il corpo
		local forward = (to - from).Unit:Cross(UP) * -1
		local hrp = ctx.attacker:FindFirstChild("HumanoidRootPart")
		if hrp then
			forward = hrp.CFrame.LookVector
		end
		petals(ctx, tc, CUT_FAN[i] or 16, { dir = forward + Vector3.new(0, 0.25, 0), cone = 0.55, power = 15 + i, up = 5, gravity = 8, flutter = 4, dur = 2.4 })
		Vfx.sparks(ctx, tc, forward, 8 + i, color)
		Vfx.flash(ctx, tc, 3.2, ctx.palette.Core)
		Vfx.light(ctx, tc, color, 4, 20, 0.3)
	end)
end

-- i petali ormai sono un anello che gira attorno ai due
function Scene.ringStart(ctx)
	if ctx.state.cloud then
		ctx.state.cloud.show(26)
	end
	local ground = ctx.point(0, 0.15, 0)
	flatRing(ctx, ground, 3, 9, 0.7, ctx.palette.Edge, 0.22)
	ctx.sound("Unsheath", 0.3, 0.7)
end

---------------------------------------------------------------------
-- 4. LA COLONNA DI PETALI
---------------------------------------------------------------------
function Scene.columnRise(ctx)
	local cloud = ctx.state.cloud
	if cloud then
		cloud.show(CLOUD_COUNT)
		cloud.mode = "column"
	end
	local ground = ctx.point(0, 0.2, 0)
	-- un vortice lento e largo, fatto di nastri chiari: niente di violento
	Vfx.tornado(ctx, {
		pos = ground, height = 13, r0 = 3.4, r1 = 5.4, dur = 2.5,
		color = ctx.palette.Edge, color2 = ctx.palette.Core, strands = 4, turns = 1.1, spin = 3, width = 0.5,
	})
	for i = 0, 2 do
		ctx.after(i * 0.22, function()
			Vfx.ring(ctx, { cf = CFrame.new(ground + Vector3.new(0, 1 + i * 3, 0)), r0 = 6.5, r1 = 3.6, dur = 0.8, color = ctx.palette.Edge, thickness = 0.2, ease = "quadOut" })
		end)
	end
	petals(ctx, ground, 30, { power = 5, up = 15, gravity = 2, drag = 0.8, flutter = 4, spread = 4.5, dur = 2.4, ground = false })
	Vfx.light(ctx, ground + Vector3.new(0, 6, 0), ctx.palette.Edge, 5, 40, 1.6)
	ctx.sound("Unsheath", 0.5, 0.6)
end

function Scene.columnPulse(ctx)
	local ground = ctx.point(0, 0.2, 0)
	flatRing(ctx, ground, 8, 3, 0.6, ctx.palette.Core, 0.2)
	petals(ctx, ground, 18, { power = 4, up = 13, gravity = 2, drag = 0.8, flutter = 4, spread = 4, dur = 2, ground = false })
end

---------------------------------------------------------------------
-- 5. IL SALTO ATTRAVERSO LA COLONNA
---------------------------------------------------------------------
function Scene.leap(ctx)
	if ctx.state.trail then
		ctx.state.trail.stop = true
		ctx.state.trail = nil
	end
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 1, 8, 0.4, ctx.palette.Core, 0.4)
	Vfx.dust(ctx, feet, 8, 0.8, ctx.palette.Steel)
	petals(ctx, feet, 16, { power = 10, up = 8, gravity = 7, flutter = 3, dur = 1.8 })
	ctx.shake(0.22)
	ctx.sound("Lunge", 0.8, 1.3)
end

function Scene.riseCut(ctx, ev)
	local l = ctx.move.LeapDir
	local d = K.dir(ctx, l[1], l[2], l[3])
	ctx.shake(0.7)
	ctx.sound("Slash", 0.95, 0.82)
	ctx.sound("Lunge", 0.6, 0.9)
	afterImpact(ctx, ev, function()
		local c = ctx.rigT.center()
		-- mezzaluna verticale lungo la direzione del salto, che sale
		local y = Vector3.new(0, -1, 0):Cross(d)
		Vfx.crescent(ctx, {
			cf = CFrame.fromMatrix(c - UP * 3.2 - d, d, y), arc = 150, r0 = 3, r1 = 9.5, width = 3, dur = 0.46,
			move = UP * 3,
		})
		ctx.after(0.06, function()
			Vfx.crescent(ctx, {
				cf = CFrame.fromMatrix(c - UP * 2.4, d, y), arc = 120, r0 = 2.4, r1 = 6.5, width = 1.8, dur = 0.4,
				color = ctx.palette.Hot, move = UP * 2,
			})
		end)
		Vfx.line(ctx, { p0 = c - d * 5 - UP * 5, p1 = c + d * 6 + UP * 9, width = 1.3, color = ctx.palette.Edge, dur = 0.55, grow = 0.05, hold = 0.1 })
		Vfx.ring(ctx, { cf = CFrame.lookAt(c, c + d) * CFrame.Angles(pi / 2, 0, 0), r0 = 1, r1 = 9, dur = 0.45, color = ctx.palette.Core, thickness = 0.45 })
		petals(ctx, c, 46, { dir = d + UP * 0.8, cone = 0.7, power = 24, up = 6, gravity = 6, flutter = 5, dur = 2.6 })
		Vfx.sparks(ctx, c, d + UP, 30, ctx.palette.Edge)
		Vfx.flash(ctx, c, 8, ctx.palette.Core)
		Vfx.light(ctx, c, ctx.palette.Edge, 9, 36, 0.5)
	end)
end

-- la posa finale: tutto si ferma, i petali restano sospesi
function Scene.stillness(ctx)
	if ctx.state.cloud then
		ctx.state.cloud.mode = "hang"
	end
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 1, 7, 0.5, ctx.palette.Core, 0.3)
	Vfx.dust(ctx, feet, 7, 0.7, ctx.palette.Steel)
	ctx.grade(HUSH, 0.3)
	ctx.shake(0.2)
	ctx.sound("Unsheath", 0.25, 0.5)
end

---------------------------------------------------------------------
-- 6. LA FIORITURA
---------------------------------------------------------------------
-- i petali sospesi si rimettono in moto e si infilano nel bersaglio
function Scene.gather(ctx)
	if ctx.state.cloud then
		ctx.state.cloud.mode = "rush"
	end
	Vfx.converge(ctx, {
		getPos = function()
			return ctx.rigT.center()
		end,
		radius = 12, count = 30, dur = 0.45,
	})
	ctx.sound("Unsheath", 0.4, 1.7)
end

function Scene.wristTurn(ctx)
	local mid = K.swordMid(ctx)
	Vfx.glint(ctx, mid, 4.2, 0.24, ctx.palette.Edge)
	if ctx.sword then
		ctx.sword.setGlow(5)
	end
	ctx.sound("Lunge", 0.45, 2.2)
end

function Scene.bloom(ctx, ev)
	if ctx.state.cloud then
		ctx.state.cloud.destroy()
		ctx.state.cloud = nil
	end
	if ctx.sword then
		ctx.sword.setGlow(1.4)
	end
	ctx.shake(1.0)
	ctx.sound("Boom", 0.85, 1.15)
	ctx.sound("Slash", 0.7, 1.5)
	local wait = afterImpact(ctx, ev, function()
		local c = ctx.rigT.center()
		local ground = Vector3.new(c.X, ctx.groundY, c.Z)
		-- il fiore di ciliegio: cinque petali, una seconda corona piu' chiara, gli stami d'oro
		-- (ruotato in modo che lei, ferma dov'e' atterrata, resti nello spazio tra due petali)
		local land = ctx.move.Land
		local turn = math.deg(math.atan2(-land[1], -land[3])) - 36
		flower(ctx, ground, { count = 5, length = 13, width = 7.8, color = ctx.palette.Edge, deep = ctx.palette.Hot, turn = turn, tilt = 3, notch = true, dur = 2.5, y = 0.12 })
		flower(ctx, ground, { count = 5, length = 6.4, width = 4.4, color = BLUSH, deep = ctx.palette.Edge, turn = turn + 36, tilt = 12, notch = true, dur = 2.5, open = 0.36, y = 0.2 })
		flower(ctx, ground, { count = 10, length = 3.4, width = 0.42, color = ctx.palette.Gold, turn = 9, tilt = 30, dur = 2.5, open = 0.46, y = 0.3 })
		flatRing(ctx, ground + UP * 0.2, 2, 20, 0.6, ctx.palette.Core, 0.7)
		ctx.after(0.09, function()
			flatRing(ctx, ground + UP * 0.2, 2, 27, 0.8, ctx.palette.Edge, 0.5)
		end)
		Vfx.shock(ctx, CFrame.new(ground + UP * 0.3), 40, ctx.palette.Edge)
		-- e uno in aria, attorno al bersaglio, rivolto a chi guarda: e' lui che sboccia
		local eye = ctx.camPos()
		if (eye - c).Magnitude > 1 then
			local facing = CFrame.lookAt(c, eye) * CFrame.Angles(-pi / 2, 0, 0)
			flower(ctx, c, { frame = facing, count = 5, length = 7.4, width = 4.8, color = ctx.palette.Edge, deep = ctx.palette.Hot, turn = 36, notch = true, dur = 0.46, open = 0.16 })
			flower(ctx, c, { frame = facing * CFrame.new(0, 0.15, 0), count = 5, length = 2.6, width = 0.36, color = ctx.palette.Gold, turn = 0, dur = 0.46, open = 0.2 })
		end
		Vfx.orb(ctx, { pos = c, r0 = 0.6, r1 = 3.4, dur = 0.4, color = ctx.palette.Core, tr0 = 0.5, tr1 = 1 })
		-- l'esplosione di petali verso l'alto
		petals(ctx, c, 90, { size = { 0.36, 0.8 }, power = 32, up = 24, gravity = 15, drag = 1.2, flutter = 5, dur = 3.4 })
		petals(ctx, ground + UP, 40, { power = 20, up = 4, gravity = 6, drag = 1.6, flutter = 5, spread = 2, dur = 3.2 })
		Vfx.sparks(ctx, c, UP, 60, ctx.palette.Edge)
		Vfx.flash(ctx, c, 6, ctx.palette.Core)
		Vfx.light(ctx, c + UP * 2, ctx.palette.Edge, 12, 70, 1.0)
		ctx.grade(FULL, 0.12)
		ctx.after(0.45, function()
			ctx.grade(SPRING, 0.8)
		end)
		ctx.shake(0.8)
		ctx.screenFlash("white", 0.32, 0.3)
		ctx.sound("Unsheath", 0.6, 0.9)
	end)
	return wait
end

-- pioggia di petali: cadono piano e fanno un tappeto
function Scene.petalRain(ctx)
	local top = ctx.point(0, 15, 0)
	petals(ctx, top, 70, { power = 3, up = 0, gravity = 5, drag = 0.7, flutter = 5, spread = 12, dur = 3.4 })
	ctx.after(0.4, function()
		petals(ctx, top, 40, { power = 3, up = 0, gravity = 4, drag = 0.7, flutter = 5, spread = 14, dur = 3 })
	end)
end

---------------------------------------------------------------------
-- 7. FINALE: la katana torna petali e il vento li porta via
---------------------------------------------------------------------
function Scene.swordToPetals(ctx)
	local sword = ctx.sword
	if not sword then
		return
	end
	sword.trail.Enabled = false
	local base = sword.base.WorldPosition
	local tip = sword.tip.WorldPosition
	local blow = wind(ctx) + Vector3.new(0, 0.15, 0)
	for i = 0, 5 do
		ctx.after(i * 0.07, function()
			-- dalla punta verso l'elsa
			local p = tip:Lerp(base, i / 5)
			petals(ctx, p, 6, { dir = blow, cone = 0.3, power = 13, up = 1, gravity = 3, drag = 0.5, flutter = 4, spread = 0.3, dur = 1.5, ground = false })
		end)
	end
	Vfx.light(ctx, sword.mid.WorldPosition, ctx.palette.Edge, 4, 18, 0.5)
	ctx.animate(0.5, function(a)
		sword.setAlpha(1 - a)
		sword.setGlow(1.4 * (1 - a))
	end, function()
		sword.setAlpha(0)
		sword.setGlow(0)
	end)
	ctx.sound("Unsheath", 0.4, 1.5)
end

return Scene
