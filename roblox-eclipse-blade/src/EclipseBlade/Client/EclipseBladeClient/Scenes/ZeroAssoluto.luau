--[[
	SCENA: "Zero Assoluto" - cosa succede a ogni evento della mossa.
	Ogni funzione corrisponde a un "name" negli Events di Shared/Moves/ZeroAssoluto.
	(gli eventi comuni a tutte le mosse stanno in Director)

	Tutto il ghiaccio che resta in scena (cristalli, brina, corsia, guscio sul bersaglio,
	neve) vive in ctx.state e viene rotto in "shatter" oppure sciolto in "frostFade".
]]

local Client = script.Parent.Parent
local Fx = require(Client.Fx)
local Vfx = require(Client.Vfx)
local K = require(Client.SceneKit)
local Timeline = require(Client.Shared).Timeline

local Scene = {}

local pi = math.pi
local rad = math.rad
local sin = math.sin
local cos = math.cos
local swordTip = K.swordTip
local swordMid = K.swordMid
local feetOf = K.feetOf
local flatRing = K.flatRing

local NEON = Enum.Material.Neon
local ICE = Enum.Material.Ice
local GLASS = Enum.Material.Glass

---------------------------------------------------------------------
-- piccoli aiuti
---------------------------------------------------------------------
local function frostColor(ctx)
	return ctx.palette.Frost or ctx.palette.Core
end

-- lo stesso punto, appoggiato a terra
local function onGround(ctx, v, lift)
	return Vector3.new(v.X, ctx.groundY + (lift or 0.06), v.Z)
end

local function flat(v)
	local f = Vector3.new(v.X, 0, v.Z)
	if f.Magnitude < 0.01 then
		return Vector3.new(0, 0, -1)
	end
	return f.Unit
end

local function randomUnit(rng)
	local v = Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1))
	if v.Magnitude < 0.05 then
		return Vector3.new(0, 1, 0)
	end
	return v.Unit
end

local function handPos(ctx)
	local hand = ctx.rigA.rightHand()
	if hand then
		return hand.Position
	end
	return ctx.rigA.center()
end

local function headPos(ctx, rig)
	local head = rig.part("Head")
	if head then
		return head.Position
	end
	return rig.center() + Vector3.new(0, 1.4, 0)
end

-- dove guarda un personaggio (in piano)
local function facing(ctx, rig)
	local root = rig.part("HumanoidRootPart")
	if root then
		return flat(root.CFrame.LookVector)
	end
	return flat(K.dir(ctx, 0, 0, -1))
end

-- direzione della lama (dall'elsa alla punta); senza spada: quella in cui guarda l'attaccante
local function bladeDir(ctx)
	local sword = ctx.sword
	if sword then
		local d = sword.tip.WorldPosition - sword.base.WorldPosition
		if d.Magnitude > 0.1 then
			return d.Unit
		end
	end
	return facing(ctx, ctx.rigA)
end

-- nebbia fredda: sbuffo lento e pallido (dir = verso dove va, opzionale)
local function mist(ctx, pos, count, scale, dir)
	scale = scale or 1
	local cf = CFrame.new(pos)
	local spread = 180
	if dir and math.abs(dir.Unit.Y) < 0.95 then
		cf = CFrame.lookAt(pos, pos + dir) * CFrame.Angles(-pi / 2, 0, 0)
		spread = 24
	end
	return Vfx.burst(ctx, {
		cf = cf,
		count = count or 8,
		texture = ctx.textures.Smoke,
		color = Fx.cs(frostColor(ctx), ctx.palette.Edge),
		size = { { 0, 0.5 * scale }, { 0.5, 1.8 * scale }, { 1, 2.6 * scale } },
		transparency = { { 0, 0.5 }, { 0.5, 0.72 }, { 1, 1 } },
		life = { 0.7, 1.4 },
		speed = { 1.5 * scale, 5.5 * scale },
		spread = spread,
		drag = 2.5,
		emission = 0.35,
		brightness = 1.3,
		rotSpeed = 30,
		accel = Vector3.new(0, 0.9, 0),
	})
end

-- polvere di ghiaccio: puntini bianchi lenti che brillano
local function glitter(ctx, pos, count, power, dir)
	local cf = CFrame.new(pos)
	local spread = 180
	if dir and math.abs(dir.Unit.Y) < 0.95 then
		cf = CFrame.lookAt(pos, pos + dir) * CFrame.Angles(-pi / 2, 0, 0)
		spread = 34
	end
	power = power or 14
	return Vfx.burst(ctx, {
		cf = cf,
		count = count or 16,
		color = Fx.cs(ctx.palette.Core, ctx.palette.Edge),
		size = { { 0, 0 }, { 0.15, 0.34 }, { 0.45, 0.12 }, { 0.7, 0.3 }, { 1, 0 } },
		transparency = { { 0, 0 }, { 0.7, 0.1 }, { 1, 1 } },
		life = { 0.5, 1.2 },
		speed = { power * 0.25, power },
		spread = spread,
		drag = 3.2,
		accel = Vector3.new(0, -5, 0),
		brightness = 3,
		rotSpeed = 60,
	})
end

---------------------------------------------------------------------
-- BRINA A TERRA: dischi piatti che si allargano e restano fino a "frostFade"
---------------------------------------------------------------------
local function frostDisc(ctx, pos, r0, r1, dur, tr, color)
	local list = ctx.state.frost
	if not list then
		list = {}
		ctx.state.frost = list
	end
	local lift = 0.03 + #list * 0.012
	local cf = CFrame.new(onGround(ctx, pos, lift)) * CFrame.Angles(0, 0, pi / 2)
	local disc = Fx.part(ctx.folder, "Cylinder", Vector3.new(0.05, 0.1, 0.1), cf, color or frostColor(ctx), ICE, 1)
	local entry = { part = disc, tr = tr or 0.55, dead = false }
	list[#list + 1] = entry
	ctx.animate(dur, function(a)
		if entry.dead then
			return
		end
		local e = Timeline.ease("quartOut", a)
		local d = math.max(Fx.lerp(r0, r1, e) * 2, 0.1)
		disc.Size = Vector3.new(0.05, d, d)
		disc.Transparency = Fx.lerp(1, entry.tr, math.min(a * 5, 1))
	end)
	return entry
end

---------------------------------------------------------------------
-- CRISTALLI che restano: fusto + punta (e un'anima di luce per quelli grandi).
-- Vivono in ctx.state[bucket] finche' qualcuno non li rompe.
-- o.cf = base a terra (l'asse Y e' quello di crescita)   o.h, o.w   o.delay, o.rise   o.tr   o.glow
---------------------------------------------------------------------
local function layoutCrystal(c, g)
	local hh = math.max(c.h * g, 0.06)
	local ww = c.w * (0.5 + 0.5 * math.min(g, 1))
	if c.cap then
		local bodyH = hh * 0.72
		local capH = hh * 0.28
		c.body.Size = Vector3.new(ww, bodyH, ww)
		c.body.CFrame = c.cf * CFrame.new(0, bodyH / 2 - 0.2, 0)
		c.cap.Size = Vector3.new(ww, capH, ww)
		c.cap.CFrame = c.cf * CFrame.new(0, bodyH + capH / 2 - 0.2, 0)
		c.cap.Transparency = c.tr
	else
		c.body.Size = Vector3.new(ww, hh, ww)
		c.body.CFrame = c.cf * CFrame.new(0, hh / 2 - 0.2, 0)
	end
	c.body.Transparency = c.tr
	if c.core then
		c.core.Size = Vector3.new(ww * 0.2, hh * 0.78, ww * 0.2)
		c.core.CFrame = c.cf * CFrame.new(0, hh * 0.4 - 0.2, 0)
		c.core.Transparency = 0.25
	end
end

local function addCrystal(ctx, bucket, o)
	local list = ctx.state[bucket]
	if not list then
		list = {}
		ctx.state[bucket] = list
	end
	local color = o.color or ctx.palette.Edge
	local c = { cf = o.cf, h = o.h, w = o.w, tr = o.tr or 0.3, dead = false }
	if o.h >= 1.6 then
		c.body = Fx.part(ctx.folder, "Block", Vector3.new(0.05, 0.05, 0.05), o.cf, color, ICE, 1)
		c.cap = Fx.part(ctx.folder, "Wedge", Vector3.new(0.05, 0.05, 0.05), o.cf, color, ICE, 1)
	else
		c.body = Fx.part(ctx.folder, "Wedge", Vector3.new(0.05, 0.05, 0.05), o.cf, color, ICE, 1)
	end
	if o.glow then
		c.core = Fx.part(ctx.folder, "Block", Vector3.new(0.05, 0.05, 0.05), o.cf, ctx.palette.Core, NEON, 1)
	end
	list[#list + 1] = c
	local delay = o.delay or 0
	local rise = o.rise or 0.14
	local total = delay + rise
	ctx.animate(total, function(a)
		if c.dead then
			return
		end
		local t = a * total - delay
		if t > 0 then
			layoutCrystal(c, Timeline.ease("backOut", Fx.clamp01(t / rise)))
		end
	end, function()
		if not c.dead then
			layoutCrystal(c, 1)
		end
	end)
	return c
end

local function killCrystal(c)
	c.dead = true
	c.body:Destroy()
	if c.cap then
		c.cap:Destroy()
	end
	if c.core then
		c.core:Destroy()
	end
end

-- rompe tutti i cristalli di un gruppo in schegge di vetro che volano via da "origin"
local function shatterBucket(ctx, bucket, origin, power, perCrystal)
	local list = ctx.state[bucket]
	if not list then
		return
	end
	ctx.state[bucket] = nil
	local colors = { ctx.palette.Core, ctx.palette.Edge, frostColor(ctx) }
	for i = 1, #list do
		local c = list[i]
		if not c.dead then
			local mid = (c.cf * CFrame.new(0, c.h * 0.45, 0)).Position
			local away = mid - origin
			if away.Magnitude < 0.1 then
				away = Vector3.new(0, 1, 0)
			end
			local n = perCrystal or 3
			if c.h >= 4 then
				n = n + 2
			end
			Vfx.shards(ctx, {
				pos = mid, count = n, size = { 0.3 + c.w * 0.3, 0.6 + c.w * 1.0 }, thin = 0.1,
				colors = colors, material = GLASS, transparency = 0.15,
				power = power or 30, dir = flat(away) + Vector3.new(0, 0.5, 0), cone = 0.7,
				up = 12, gravity = 42, drag = 1.1, spread = c.h * 0.3, dur = 1.35,
			})
			killCrystal(c)
		end
	end
end

-- toglie un gruppo senza effetti
local function clearBucket(ctx, bucket)
	local list = ctx.state[bucket]
	if not list then
		return
	end
	ctx.state[bucket] = nil
	for i = 1, #list do
		if not list[i].dead then
			killCrystal(list[i])
		end
	end
end

-- base di un cristallo: a terra in "pos", inclinato di "lean" gradi verso "toward"
local function crystalBase(ctx, pos, toward, lean, twist)
	local p = onGround(ctx, pos, 0.02)
	local f = flat(toward)
	return CFrame.lookAt(p, p + f) * CFrame.Angles(-rad(lean), 0, 0) * CFrame.Angles(0, twist or 0, 0)
end

---------------------------------------------------------------------
-- NEVE: una quarantina di fiocchi che cadono piano. "want" e' la velocita' voluta:
-- 1 = cade, 0 = sospesa a mezz'aria (il tempo e' fermo), poi polvere di diamante.
---------------------------------------------------------------------
local SNOW_TOP = 13

local function startSnow(ctx)
	if ctx.state.snow then
		return
	end
	local rng = ctx.rng
	local snow = { flakes = {}, speed = 1, want = 1, alpha = 0, wantAlpha = 1, glitter = 0, rate = 3 }
	for i = 1, 44 do
		local s = rng:NextNumber(0.12, 0.26)
		local flake = {
			x = rng:NextNumber(-17, 17), y = rng:NextNumber(0.4, SNOW_TOP), z = rng:NextNumber(-20, 18),
			s = s, fall = rng:NextNumber(1.5, 3.0), phase = rng:NextNumber(0, 6.28), sway = rng:NextNumber(0.3, 0.9),
		}
		flake.part = Fx.part(ctx.folder, "Block", Vector3.new(s, s, s), CFrame.new(ctx.point(flake.x, flake.y, flake.z)), ctx.palette.Core, NEON, 1)
		snow.flakes[i] = flake
	end
	local time = 0
	snow.handle = ctx.loop(function(dt)
		local k = math.min(dt * snow.rate, 1)
		snow.speed = snow.speed + (snow.want - snow.speed) * k
		snow.alpha = snow.alpha + (snow.wantAlpha - snow.alpha) * math.min(dt * 3, 1)
		time = time + dt * snow.speed
		local tr = 1 - snow.alpha * 0.9
		local cam = ctx.camPos()
		for i = 1, #snow.flakes do
			local f = snow.flakes[i]
			f.y = f.y - f.fall * snow.speed * dt
			if f.y < 0.15 then
				f.y = f.y + SNOW_TOP
			end
			local px = f.x + sin(time * 0.9 + f.phase) * f.sway
			local world = ctx.point(px, f.y, f.z)
			f.part.CFrame = CFrame.new(world) * CFrame.Angles(time * f.fall * 0.5 + f.phase, f.phase, 0)
			-- un fiocco a un palmo dalla camera coprirebbe mezza inquadratura: quelli vicini spariscono
			if (world - cam).Magnitude < 5 then
				f.part.Transparency = 1
			else
				f.part.Transparency = tr
			end
			if snow.glitter > 0 then
				local pulse = 1 + snow.glitter * (0.5 + 0.5 * sin(ctx.now * 9 + f.phase * 3))
				f.part.Size = Vector3.new(f.s * pulse, f.s * pulse, f.s * pulse)
			end
		end
	end)
	ctx.state.snow = snow
end

local function stopSnow(ctx)
	local snow = ctx.state.snow
	if not snow then
		return
	end
	ctx.state.snow = nil
	snow.handle.stop = true
	for i = 1, #snow.flakes do
		snow.flakes[i].part:Destroy()
	end
end

---------------------------------------------------------------------
-- GUSCIO DI GHIACCIO sul bersaglio: una copia un po' piu' grande di ogni parte del corpo
---------------------------------------------------------------------
local function freezeTarget(ctx)
	if ctx.state.shell then
		return
	end
	local character = ctx.target
	if not character or not character.Parent then
		return
	end
	local shell = { pieces = {} }
	local list = character:GetDescendants()
	for i = 1, #list do
		local d = list[i]
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Transparency < 0.95 then
			local g = d:Clone()
			g:ClearAllChildren()
			g.Anchored = true
			g.CanCollide = false
			g.CanQuery = false
			g.CanTouch = false
			g.CastShadow = false
			g.Material = ICE
			g.Color = frostColor(ctx)
			g.Transparency = 1
			g.Size = d.Size * 1.16 + Vector3.new(0.1, 0.1, 0.1)
			g.CFrame = d.CFrame
			g.Parent = ctx.folder
			shell.pieces[#shell.pieces + 1] = { part = g, source = d }
		end
	end
	shell.alpha = 0
	shell.handle = ctx.loop(function(dt)
		shell.alpha = math.min(shell.alpha + dt / 0.18, 1)
		local tr = 1 - 0.62 * shell.alpha
		for i = 1, #shell.pieces do
			local piece = shell.pieces[i]
			if piece.source.Parent then
				piece.part.CFrame = piece.source.CFrame
			end
			piece.part.Transparency = tr
		end
	end)
	ctx.state.shell = shell
end

local function breakShell(ctx)
	local shell = ctx.state.shell
	if not shell then
		return
	end
	ctx.state.shell = nil
	shell.handle.stop = true
	for i = 1, #shell.pieces do
		shell.pieces[i].part:Destroy()
	end
end

-- la riga del taglio sulla prigione
local function clearScar(ctx)
	local scar = ctx.state.scar
	if scar then
		ctx.state.scar = nil
		for i = 1, #scar do
			scar[i]:Destroy()
		end
	end
end

-- corsia di ghiaccio: smette di allungarsi
local function stopStrip(ctx)
	local strip = ctx.state.strip
	if strip and strip.handle then
		strip.handle.stop = true
		strip.handle = nil
	end
end

local function clearStrip(ctx, fade)
	local strip = ctx.state.strip
	if not strip then
		return
	end
	stopStrip(ctx)
	ctx.state.strip = nil
	local parts = strip.parts
	if fade and #parts > 0 then
		ctx.animate(fade, function(a)
			for i = 1, #parts do
				parts[i].Transparency = Fx.lerp(0.35, 1, a)
			end
		end, function()
			for i = 1, #parts do
				parts[i]:Destroy()
			end
		end)
	else
		for i = 1, #parts do
			parts[i]:Destroy()
		end
	end
end

local function prisonCenter(ctx)
	local p = ctx.move and ctx.move.PrisonPoint
	if p then
		return ctx.point(p[1], 0, p[3])
	end
	return onGround(ctx, ctx.rigT.center(), 0)
end

---------------------------------------------------------------------
-- 1) APERTURA: il freddo arriva
---------------------------------------------------------------------
function Scene.coldOpen(ctx)
	ctx.bars(0.11, 0.5)
	ctx.grade({ Brightness = -0.04, Contrast = 0.12, Saturation = -0.35, TintColor = Color3.fromRGB(190, 215, 255) }, 0.8)
	-- il fiato
	local dir = facing(ctx, ctx.rigA)
	mist(ctx, headPos(ctx, ctx.rigA) + dir * 0.5 - Vector3.new(0, 0.2, 0), 5, 0.55, dir - Vector3.new(0, 0.25, 0))
	ctx.sound("Unsheath", 0.3, 0.45)
end

function Scene.frostRing(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	frostDisc(ctx, feet, 0.4, 7.5, 1.2, 0.5)
	Vfx.ring(ctx, { cf = CFrame.new(feet), r0 = 0.5, r1 = 7.6, dur = 1.1, color = ctx.palette.Core, thickness = 0.22, height = 0.1, ease = "quadOut" })
	ctx.after(0.22, function()
		Vfx.ring(ctx, { cf = CFrame.new(feet), r0 = 0.5, r1 = 5.2, dur = 0.9, color = ctx.palette.Edge, thickness = 0.16, height = 0.1, ease = "quadOut" })
	end)
	Vfx.cracks(ctx, { pos = feet, count = 6, reach = { 3, 6.5 }, color = frostColor(ctx), width = 0.12, dur = 1.5 })
	-- qualche cristallo piccolo sul bordo della brina
	local rng = ctx.rng
	for i = 1, 6 do
		local ang = (i / 6) * 2 * pi + rng:NextNumber(-0.3, 0.3)
		local out = Vector3.new(cos(ang), 0, sin(ang))
		addCrystal(ctx, "rim", {
			cf = crystalBase(ctx, feet + out * rng:NextNumber(4.6, 6.6), out, rng:NextNumber(8, 24), rng:NextNumber(0, 3)),
			h = rng:NextNumber(0.6, 1.4), w = rng:NextNumber(0.3, 0.5), delay = 0.35 + i * 0.09, rise = 0.25, tr = 0.25,
		})
	end
	mist(ctx, feet + Vector3.new(0, 0.3, 0), 8, 1.1)
	startSnow(ctx)
end

function Scene.mistGather(ctx)
	Vfx.converge(ctx, {
		getPos = function()
			return handPos(ctx)
		end,
		radius = 2.6, count = 14, dur = 0.3, flatten = true, color = frostColor(ctx),
	})
	mist(ctx, handPos(ctx), 5, 0.5)
end

-- la katana si condensa dalla nebbia, dall'elsa verso la punta
function Scene.condense(ctx)
	local sword = ctx.sword
	if sword then
		local base = sword.base.WorldPosition
		local tip = sword.tip.WorldPosition
		Vfx.line(ctx, { p0 = base, p1 = tip, width = 0.5, color = ctx.palette.Edge, dur = 0.5, grow = 0.22, hold = 0.08 })
		for i = 0, 3 do
			ctx.after(i * 0.06, function()
				local p = sword.base.WorldPosition:Lerp(sword.tip.WorldPosition, i / 3)
				mist(ctx, p, 3, 0.45)
				glitter(ctx, p, 5, 7)
			end)
		end
		ctx.animate(0.45, function(a)
			sword.setAlpha(a)
			sword.setGlow(4 * (1 - a) + 1.5)
		end, function()
			sword.setAlpha(1)
			sword.setGlow(1.5)
		end)
		Vfx.light(ctx, sword.mid.WorldPosition, ctx.palette.Edge, 7, 24, 0.5)
	end
	flatRing(ctx, feetOf(ctx, ctx.rigA), 1, 5, 0.5, ctx.palette.Edge, 0.25)
	ctx.sound("Unsheath", 0.8, 1.35)
end

function Scene.stanceSet(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 0.6, 3.6, 0.45, ctx.palette.Core, 0.2)
	mist(ctx, feet + Vector3.new(0, 0.3, 0), 4, 0.7)
	-- una riga sottile dalla punta al bersaglio: la mira
	local tip = swordTip(ctx)
	Vfx.line(ctx, { p0 = tip, p1 = ctx.rigT.center(), width = 0.14, color = ctx.palette.Edge, dur = 0.55, grow = 0.28, hold = 0.05 })
	ctx.sound("Lunge", 0.35, 0.7)
end

---------------------------------------------------------------------
-- 2) TRE AFFONDI
---------------------------------------------------------------------
function Scene.thrust(ctx, ev)
	local index = ev.index or 1
	Vfx.light(ctx, ctx.rigT.center(), ctx.palette.Edge, 8, 26, 0.3)
	ctx.shake(0.22 + 0.1 * index)
	ctx.sound("Lunge", 0.9, 1.25 + 0.12 * index)
	ctx.sound("Slash", 0.55, 1.45 + 0.1 * index)
end

-- dove spuntano i cristalli lasciati da ogni affondo (stage: x, z, altezza, larghezza)
local BLOOMS = {
	{ { -1.5, -3.9, 3.0, 0.7 }, { -2.3, -4.9, 2.2, 0.55 } },
	{ { -0.5, -5.2, 3.6, 0.75 }, { 0.7, -5.8, 2.6, 0.6 } },
	{ { -1.1, -6.1, 4.2, 0.85 }, { 0.2, -6.7, 3.2, 0.7 }, { -2.2, -6.4, 2.4, 0.55 } },
}

-- parte quando l'hitstop dell'affondo e' finito: la riga, il cerchio, il fiore di brina
function Scene.iceBloom(ctx, ev)
	local index = ev.index or 1
	local rng = ctx.rng
	local dir = bladeDir(ctx)
	local c = ctx.rigT.center()
	if ctx.sword then
		-- il punto della lama piu' vicino al busto del bersaglio
		local base = ctx.sword.base.WorldPosition
		local along = (c - base):Dot(dir)
		c = base + dir * along
	end
	Vfx.line(ctx, { p0 = c - dir * 9, p1 = c + dir * 7, width = 0.42, color = ctx.palette.Edge, dur = 0.48, grow = 0.03, hold = 0.18 })
	local ringCf = CFrame.lookAt(c, c + dir) * CFrame.Angles(pi / 2, 0, 0)
	Vfx.ring(ctx, { cf = ringCf, r0 = 0.4, r1 = 2.8 + 0.6 * index, dur = 0.42, color = ctx.palette.Core, thickness = 0.32, height = 0.12 })
	ctx.after(0.05, function()
		Vfx.ring(ctx, { cf = ringCf + dir * 2.2, r0 = 0.3, r1 = 1.8 + 0.4 * index, dur = 0.38, color = ctx.palette.Edge, thickness = 0.22, height = 0.1 })
	end)
	-- fiore di brina: aghi dritti che escono dalla schiena
	local exit = c + dir * 1.1
	for i = 1, 5 + index do
		local d = (dir + randomUnit(rng) * 0.6).Unit
		Vfx.line(ctx, { p0 = exit, p1 = exit + d * rng:NextNumber(2.2, 4.4), width = 0.2, color = ctx.palette.Core, dur = 0.42, grow = 0.04, hold = 0.14 })
	end
	mist(ctx, exit, 6 + index, 0.9, dir)
	glitter(ctx, exit, 14 + 4 * index, 26, dir)
	-- i cristalli che restano a terra, piegati nella direzione del colpo
	local spots = BLOOMS[index] or BLOOMS[1]
	local lean = K.dir(ctx, 0, 0, -1)
	for i = 1, #spots do
		local s = spots[i]
		addCrystal(ctx, "bloom", {
			cf = crystalBase(ctx, ctx.point(s[1], 0, s[2]), lean, rng:NextNumber(30, 46), rng:NextNumber(0, 3)),
			h = s[3], w = s[4], delay = 0.04 * i, rise = 0.12, tr = 0.3, glow = (i == 1),
		})
		frostDisc(ctx, ctx.point(s[1], 0, s[2]), 0.2, 1.4, 0.4, 0.5)
	end
	ctx.shake(0.12)
end

---------------------------------------------------------------------
-- 3) SCIVOLATA: la corsia di ghiaccio si forma sotto i piedi
---------------------------------------------------------------------
function Scene.slideCharge(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 5, 0.8, 0.3, ctx.palette.Edge, 0.25)
	mist(ctx, feet + Vector3.new(0, 0.3, 0), 5, 0.8)
	Vfx.converge(ctx, {
		getPos = function()
			return swordMid(ctx)
		end,
		radius = 4.5, count = 12, dur = 0.24, color = ctx.palette.Core,
	})
	ctx.sound("Unsheath", 0.4, 1.6)
end

function Scene.slideStart(ctx)
	local rng = ctx.rng
	local strip = { parts = {}, last = nil, n = 0 }
	ctx.state.strip = strip
	local function lay()
		local feet = feetOf(ctx, ctx.rigA)
		local p = onGround(ctx, feet, 0.05)
		if strip.last and (p - strip.last).Magnitude < 1.25 then
			return
		end
		local dir = Vector3.new(0, 0, -1)
		if strip.last then
			dir = flat(p - strip.last)
		end
		strip.last = p
		strip.n = strip.n + 1
		if #strip.parts >= 30 then
			return
		end
		-- lastra
		local cf = CFrame.lookAt(p, p + dir) * CFrame.Angles(0, rng:NextNumber(-0.2, 0.2), 0)
		local plate = Fx.part(ctx.folder, "Block", Vector3.new(rng:NextNumber(2.3, 3.0), 0.07, 1.7), cf, ctx.palette.Edge, ICE, 0.35)
		strip.parts[#strip.parts + 1] = plate
		-- un cristallo basso sul bordo, a lati alterni
		local side = Vector3.new(-dir.Z, 0, dir.X)
		if strip.n % 2 == 0 then
			side = -side
		end
		addCrystal(ctx, "lane", {
			cf = crystalBase(ctx, p + side * rng:NextNumber(1.3, 1.7), side - dir * 0.6, rng:NextNumber(22, 40), rng:NextNumber(0, 3)),
			h = rng:NextNumber(0.5, 1.3), w = rng:NextNumber(0.28, 0.42), rise = 0.1, tr = 0.25,
		})
		if strip.n % 4 == 0 then
			glitter(ctx, p + Vector3.new(0, 0.3, 0), 4, 8)
		end
	end
	strip.handle = ctx.loop(function()
		lay()
	end)
	local feet = feetOf(ctx, ctx.rigA)
	local dir = facing(ctx, ctx.rigA)
	mist(ctx, feet + Vector3.new(0, 0.4, 0), 5, 0.8, -dir)
	Vfx.line(ctx, { p0 = feet + Vector3.new(0, 0.2, 0), p1 = feet + dir * 17 + Vector3.new(0, 0.2, 0), width = 0.5, color = ctx.palette.Edge, dur = 0.5, grow = 0.14, hold = 0.05 })
	ctx.shake(0.2)
	ctx.sound("Lunge", 0.9, 0.9)
end

function Scene.sweepCut(ctx)
	Vfx.light(ctx, feetOf(ctx, ctx.rigT), ctx.palette.Edge, 9, 26, 0.3)
	ctx.shake(0.4)
	ctx.sound("Slash", 0.9, 1.25)
end

-- dopo l'hitstop: la riga bassa e i piedi del bersaglio presi nel ghiaccio
function Scene.footIce(ctx)
	local rng = ctx.rng
	local feet = feetOf(ctx, ctx.rigT)
	local side = K.dir(ctx, -1, 0, 0)
	local knee = feet + Vector3.new(0, 0.9, 0)
	Vfx.line(ctx, { p0 = knee - side * 4.6, p1 = knee + side * 5.4, width = 0.55, color = ctx.palette.Core, dur = 0.42, grow = 0.03, hold = 0.14 })
	flatRing(ctx, feet, 0.5, 4.6, 0.45, ctx.palette.Edge, 0.35)
	frostDisc(ctx, feet, 0.3, 3.4, 0.5, 0.45)
	for i = 1, 7 do
		local ang = (i / 7) * 2 * pi + rng:NextNumber(-0.3, 0.3)
		local out = Vector3.new(cos(ang), 0, sin(ang))
		addCrystal(ctx, "foot", {
			cf = crystalBase(ctx, feet + out * rng:NextNumber(0.8, 1.35), out, rng:NextNumber(-12, 10), rng:NextNumber(0, 3)),
			h = rng:NextNumber(1.0, 2.3), w = rng:NextNumber(0.4, 0.65), delay = i * 0.02, rise = 0.12, tr = 0.3,
		})
	end
	mist(ctx, feet + Vector3.new(0, 0.5, 0), 8, 0.9)
	glitter(ctx, knee, 18, 20, side)
end

function Scene.slideStop(ctx)
	stopStrip(ctx)
	local rng = ctx.rng
	local feet = feetOf(ctx, ctx.rigA)
	local back = K.dir(ctx, 0, 0, -1)
	mist(ctx, feet + Vector3.new(0, 0.4, 0), 10, 1.2, back + Vector3.new(0, 0.3, 0))
	glitter(ctx, feet + Vector3.new(0, 0.4, 0), 16, 22, back + Vector3.new(0, 0.5, 0))
	flatRing(ctx, feet, 0.6, 5, 0.45, ctx.palette.Core, 0.3)
	frostDisc(ctx, feet, 0.5, 3.6, 0.5, 0.5)
	-- la frenata alza una cresta di ghiaccio
	for i = 1, 4 do
		local out = (back + K.dir(ctx, (i - 2.5) * 0.5, 0, 0)).Unit
		addCrystal(ctx, "lane", {
			cf = crystalBase(ctx, feet + out * rng:NextNumber(2.1, 2.9), out, rng:NextNumber(26, 42), rng:NextNumber(0, 3)),
			h = rng:NextNumber(1.0, 2.0), w = rng:NextNumber(0.35, 0.55), delay = i * 0.02, rise = 0.1, tr = 0.28,
		})
	end
	ctx.shake(0.15)
	ctx.sound("Lunge", 0.5, 0.7)
end

---------------------------------------------------------------------
-- 4) LA SPADA NEL TERRENO: l'onda di cristalli e la prigione
---------------------------------------------------------------------
function Scene.plantRaise(ctx)
	Vfx.converge(ctx, {
		getPos = function()
			return swordMid(ctx)
		end,
		radius = 6, count = 16, dur = 0.3, color = ctx.palette.Core,
	})
	if ctx.sword then
		ctx.sword.setGlow(3.5)
	end
	ctx.sound("Unsheath", 0.5, 1.8)
end

-- il punto in cui la lama attraversa il terreno
local function plantPoint(ctx)
	local sword = ctx.sword
	if sword then
		local base = sword.base.WorldPosition
		local tip = sword.tip.WorldPosition
		if base.Y > ctx.groundY and tip.Y < ctx.groundY then
			local k = (base.Y - ctx.groundY) / (base.Y - tip.Y)
			return onGround(ctx, base:Lerp(tip, k))
		end
		return onGround(ctx, tip)
	end
	local p = ctx.move and ctx.move.PlantPoint
	if p then
		return ctx.point(p[1], 0.06, p[3])
	end
	return onGround(ctx, ctx.rigA.center() + facing(ctx, ctx.rigA) * 4.5)
end

function Scene.plantHit(ctx)
	local rng = ctx.rng
	local p = plantPoint(ctx)
	local goal = prisonCenter(ctx)
	local line = goal - p
	local dist = line.Magnitude
	local dir = flat(line)
	local side = Vector3.new(-dir.Z, 0, dir.X)
	Vfx.cracks(ctx, { pos = p, count = 7, reach = { 3, 6 }, color = ctx.palette.Edge, width = 0.22, dur = 1.1 })
	flatRing(ctx, p, 0.5, 7, 0.45, ctx.palette.Core, 0.5)
	Vfx.shock(ctx, CFrame.new(p), 16, ctx.palette.Edge)
	frostDisc(ctx, p, 0.5, 4.2, 0.5, 0.45)
	mist(ctx, p + Vector3.new(0, 0.4, 0), 10, 1.1)
	glitter(ctx, p + Vector3.new(0, 0.4, 0), 20, 24, Vector3.new(0, 1, 0) + dir * 0.4)
	Vfx.light(ctx, p + Vector3.new(0, 1, 0), ctx.palette.Edge, 10, 30, 0.4)
	-- l'onda: i cristalli crescono mentre corrono verso il bersaglio (e si fermano prima della prigione)
	local reach = math.max(dist - 2.4, 1)
	local count = 11
	for i = 1, count do
		local k = i / count
		local q = p + dir * (reach * (0.08 + 0.92 * k))
		local wobble = -0.25 + (i % 2) * 0.5 + rng:NextNumber(-0.2, 0.2)
		q = q + side * wobble * (0.4 + 0.8 * k)
		addCrystal(ctx, "wave", {
			cf = crystalBase(ctx, q, dir + side * wobble * 0.6, rng:NextNumber(10, 24), rng:NextNumber(0, 3)),
			h = Fx.lerp(1.3, 4.6, k) * rng:NextNumber(0.85, 1.15), w = Fx.lerp(0.45, 1.05, k),
			delay = 0.03 + (i - 1) * 0.029, rise = 0.1, tr = 0.3, glow = (i % 3 == 0),
		})
	end
	frostDisc(ctx, p + dir * (reach * 0.5), 0.5, reach * 0.62, 0.45, 0.55)
	if ctx.sword then
		ctx.sword.setGlow(1.5)
	end
	ctx.shake(0.7)
	ctx.sound("Boom", 0.8, 1.35)
	ctx.sound("Slash", 0.6, 0.8)
end

-- La prigione: guglie alte dietro e ai lati che si chiudono sopra la testa, davanti
-- resta aperta, cosi' il bersaglio congelato si legge bene.
-- { angolo (gradi, 0 = davanti al bersaglio, 90 = alla sua sinistra), altezza, larghezza, raggio, inclinazione verso il centro }
local PRISON_SPIRES = {
	{ 110, 6.6, 0.85, 2.3, 11 }, { 145, 7.6, 0.9, 2.3, 12 }, { 180, 8.6, 1.0, 2.4, 12 },
	{ 215, 7.4, 0.9, 2.3, 12 }, { 250, 6.8, 0.85, 2.3, 11 },
	{ 76, 4.4, 0.75, 2.25, 6 }, { 284, 4.8, 0.75, 2.25, 6 },
}
local PRISON_LOW = {
	{ 38, 1.7, 0.5, 2.0 }, { 322, 2.0, 0.5, 2.0 }, { 128, 3.0, 0.65, 2.9 }, { 165, 3.6, 0.75, 3.1 },
	{ 198, 3.2, 0.7, 3.1 }, { 236, 2.8, 0.65, 2.9 },
}

function Scene.prisonClose(ctx)
	local rng = ctx.rng
	local center = prisonCenter(ctx)
	local front = K.dir(ctx, 0, 0, 1)
	local right = K.dir(ctx, 1, 0, 0)
	-- le guglie sono di un blu piu' profondo: il bersaglio, chiaro di brina, ci si staglia contro
	local deep = ctx.palette.Edge:Lerp(ctx.palette.Hot, 0.4)
	for i = 1, #PRISON_SPIRES do
		local s = PRISON_SPIRES[i]
		local a = rad(s[1])
		local out = front * cos(a) + right * sin(a)
		addCrystal(ctx, "prison", {
			cf = crystalBase(ctx, center + out * s[4], -out, s[5] + rng:NextNumber(-1, 1), rng:NextNumber(0, 3)),
			h = s[2], w = s[3], delay = 0, rise = 0.1, tr = 0.5, glow = (i % 2 == 1), color = deep,
		})
	end
	for i = 1, #PRISON_LOW do
		local s = PRISON_LOW[i]
		local a = rad(s[1])
		local out = front * cos(a) + right * sin(a)
		addCrystal(ctx, "prison", {
			cf = crystalBase(ctx, center + out * s[4], out, rng:NextNumber(8, 22), rng:NextNumber(0, 3)),
			h = s[2], w = s[3], delay = 0.02, rise = 0.1, tr = 0.4,
		})
	end
	freezeTarget(ctx)
	Vfx.light(ctx, center + Vector3.new(0, 3, 0), ctx.palette.Core, 12, 36, 0.5)
	ctx.shake(0.6)
	ctx.sound("Thunder", 0.55, 1.8)
	ctx.sound("Boom", 0.7, 1.7)
end

function Scene.prisonSeal(ctx)
	local center = prisonCenter(ctx)
	flatRing(ctx, center, 1.5, 10, 0.5, ctx.palette.Core, 0.45)
	ctx.after(0.07, function()
		flatRing(ctx, center, 1.5, 7, 0.5, ctx.palette.Edge, 0.3)
	end)
	Vfx.cracks(ctx, { pos = center, count = 8, reach = { 4, 7.5 }, color = ctx.palette.Edge, width = 0.2, dur = 1.0 })
	frostDisc(ctx, center, 1, 6, 0.5, 0.42)
	for i = 1, 4 do
		local a = (i / 4) * 2 * pi + 0.6
		mist(ctx, center + Vector3.new(cos(a) * 2.6, 0.6, sin(a) * 2.6), 4, 1.0)
	end
	glitter(ctx, center + Vector3.new(0, 4, 0), 30, 20)
	ctx.screenFlash("edge", 0.22, 0.25)
end

---------------------------------------------------------------------
-- 5) IL TEMPO SI FERMA
---------------------------------------------------------------------
function Scene.timeStop(ctx)
	ctx.bars(0.125, 0.5)
	ctx.grade({ Brightness = -0.1, Contrast = 0.32, Saturation = -0.86, TintColor = Color3.fromRGB(150, 190, 255) }, 0.4)
	local snow = ctx.state.snow
	if snow then
		-- la neve resta sospesa a mezz'aria
		snow.want = 0
		snow.rate = 9
		snow.glitter = 0.5
	end
	local center = prisonCenter(ctx)
	Vfx.ring(ctx, { cf = CFrame.new(center + Vector3.new(0, 0.1, 0)), r0 = 2, r1 = 34, dur = 0.9, color = ctx.palette.Edge, thickness = 0.3, height = 0.08, ease = "quadOut", segments = 36 })
	Vfx.orb(ctx, { pos = center + Vector3.new(0, 2.5, 0), r0 = 3, r1 = 40, dur = 0.7, color = ctx.palette.Hot, tr0 = 0.82, tr1 = 1, ease = "quadOut" })
	-- la brina copre tutto il campo
	frostDisc(ctx, ctx.point(1.5, 0, -4), 3, 24, 1.3, 0.72)
	ctx.sound("Boom", 0.5, 0.5)
	ctx.sound("Unsheath", 0.4, 0.4)
end

function Scene.pullFree(ctx)
	local p = plantPoint(ctx)
	mist(ctx, p + Vector3.new(0, 0.4, 0), 6, 0.8)
	Vfx.shards(ctx, {
		pos = p + Vector3.new(0, 0.3, 0), count = 6, size = { 0.2, 0.5 }, thin = 0.12,
		colors = { ctx.palette.Core, ctx.palette.Edge }, material = GLASS, transparency = 0.15,
		power = 7, up = 6, gravity = 30, dur = 0.9,
	})
	ctx.sound("Unsheath", 0.45, 0.9)
end

-- ogni passo lascia un cerchio di brina
function Scene.step(ctx, ev)
	local feet = feetOf(ctx, ctx.rigA)
	local dir = facing(ctx, ctx.rigA)
	local p = feet + dir * 0.7
	if ev.halt then
		p = feet
	end
	Vfx.ring(ctx, { cf = CFrame.new(p), r0 = 0.3, r1 = 2.0, dur = 0.7, color = ctx.palette.Core, thickness = 0.14, height = 0.06, ease = "quadOut" })
	mist(ctx, p + Vector3.new(0, 0.25, 0), 2, 0.5)
	if ev.halt then
		flatRing(ctx, p, 0.4, 3.4, 0.6, ctx.palette.Edge, 0.2)
		ctx.sound("Lunge", 0.3, 0.6)
	else
		ctx.sound("Lunge", 0.14, 0.55)
	end
end

---------------------------------------------------------------------
-- 6) UN TAGLIO SOLO
---------------------------------------------------------------------
function Scene.drawCut(ctx)
	ctx.shake(0.22)
	ctx.sound("Slash", 0.9, 1.6)
	ctx.sound("Lunge", 0.5, 2.0)
end

-- dopo l'hitstop: una riga sottile attraversa la prigione, e ci resta
function Scene.drawLine(ctx)
	clearScar(ctx)
	local center = prisonCenter(ctx) + Vector3.new(0, 3.1, 0)
	local side = (K.dir(ctx, 1, 0, 0) + Vector3.new(0, -0.05, 0)).Unit
	Vfx.line(ctx, { p0 = center + side * 7, p1 = center - side * 7.5, width = 0.5, color = ctx.palette.Core, dur = 0.5, grow = 0.03, hold = 0.12 })
	local cf = CFrame.lookAt(center, center + side)
	local scar = {
		Fx.part(ctx.folder, "Block", Vector3.new(0.07, 0.07, 6.6), cf, ctx.palette.Core, NEON, 0),
		Fx.part(ctx.folder, "Block", Vector3.new(0.22, 0.22, 6.2), cf, ctx.palette.Edge, NEON, 0.7),
	}
	ctx.state.scar = scar
	for i = -2, 2 do
		glitter(ctx, center + side * (i * 1.3), 5, 6)
	end
	Vfx.light(ctx, center, ctx.palette.Core, 6, 22, 0.4)
end

function Scene.lowerBlade(ctx)
	local dir = facing(ctx, ctx.rigA)
	mist(ctx, headPos(ctx, ctx.rigA) + dir * 0.5 - Vector3.new(0, 0.2, 0), 5, 0.55, dir - Vector3.new(0, 0.25, 0))
end

---------------------------------------------------------------------
-- 7) ZERO ASSOLUTO
---------------------------------------------------------------------
-- il "click": il polso gira il filo (gli impact frame coprono il resto)
function Scene.absoluteZero(ctx)
	Vfx.glint(ctx, swordMid(ctx), 5, 0.3, ctx.palette.Core)
	ctx.sound("Lunge", 0.6, 2.4)
	ctx.sound("Slash", 0.4, 2.2)
end

-- parte appena finiti gli impact frame: tutto il ghiaccio va in frantumi
function Scene.shatter(ctx)
	local ground = prisonCenter(ctx)
	local center = ground + Vector3.new(0, 2.8, 0)
	clearScar(ctx)
	breakShell(ctx)
	shatterBucket(ctx, "prison", ground, 38, 4)
	shatterBucket(ctx, "foot", ground, 26, 2)
	shatterBucket(ctx, "wave", ground, 26, 2)
	shatterBucket(ctx, "bloom", ground, 26, 2)
	shatterBucket(ctx, "lane", ground, 14, 1)
	shatterBucket(ctx, "rim", ground, 10, 1)
	clearStrip(ctx, 0.5)
	-- le lastre grandi e sottili del guscio
	Vfx.shards(ctx, {
		pos = center, count = 34, size = { 0.7, 2.3 }, thin = 0.05,
		colors = { ctx.palette.Core, ctx.palette.Edge, frostColor(ctx) }, material = GLASS, transparency = 0.2,
		power = 48, up = 16, gravity = 38, drag = 1.0, flutter = 1.5, spread = 1.8, dur = 1.6,
	})
	glitter(ctx, center, 70, 60)
	Vfx.flash(ctx, center, 16, ctx.palette.Core)
	Vfx.light(ctx, center, ctx.palette.Core, 16, 60, 0.7)
	-- la cupola pallida
	Vfx.orb(ctx, { pos = center, r0 = 1.5, r1 = 17, dur = 0.7, color = frostColor(ctx), tr0 = 0.25, tr1 = 1, core = true })
	Vfx.orb(ctx, { pos = center, r0 = 1, r1 = 11, dur = 0.5, color = ctx.palette.Edge, tr0 = 0.45, tr1 = 1 })
	flatRing(ctx, ground, 1, 22, 0.6, ctx.palette.Core, 0.9)
	ctx.after(0.07, function()
		flatRing(ctx, ground, 1, 17, 0.65, ctx.palette.Edge, 0.6)
	end)
	ctx.after(0.14, function()
		flatRing(ctx, ground, 1, 12, 0.7, ctx.palette.Hot, 0.4)
	end)
	Vfx.shock(ctx, CFrame.new(ground), 34, ctx.palette.Edge)
	Vfx.cracks(ctx, { pos = ground, count = 9, reach = { 8, 15 }, color = ctx.palette.Edge, width = 0.3, dur = 1.4 })
	-- una corona di schegge che spunta e rientra subito
	Vfx.spikes(ctx, {
		pos = ground, count = 10, radius = 3.0, height = { 2.0, 3.8 }, width = 0.8, lean = 24,
		color = ctx.palette.Edge, material = ICE, transparency = 0.25, rise = 0.07, hold = 0.3, fall = 0.3,
	})
	ctx.grade({ Brightness = 0.06, Contrast = 0.2, Saturation = -0.5, TintColor = Color3.fromRGB(205, 228, 255) }, 0.2)
	local snow = ctx.state.snow
	if snow then
		-- il tempo riparte: polvere di diamante
		snow.want = 0.35
		snow.rate = 4
		snow.glitter = 1.3
	end
	ctx.screenFlash("white", 0.5, 0.3)
	ctx.shake(1.2)
	ctx.sound("Boom", 1, 1.5)
	ctx.sound("Thunder", 0.5, 1.9)
	ctx.sound("Slash", 0.8, 1.7)
end

function Scene.domeWave(ctx)
	local ground = prisonCenter(ctx)
	local center = ground + Vector3.new(0, 2.5, 0)
	Vfx.orb(ctx, { pos = center, r0 = 4, r1 = 27, dur = 0.8, color = ctx.palette.Edge, tr0 = 0.72, tr1 = 1, ease = "quadOut" })
	Vfx.ring(ctx, { cf = CFrame.new(ground + Vector3.new(0, 0.1, 0)), r0 = 3, r1 = 30, dur = 0.8, color = ctx.palette.Core, thickness = 0.4, height = 0.1, segments = 36 })
	for i = 1, 6 do
		local a = (i / 6) * 2 * pi
		mist(ctx, ground + Vector3.new(cos(a) * 5, 0.6, sin(a) * 5), 4, 1.5, Vector3.new(cos(a), 0.15, sin(a)))
	end
	ctx.shake(0.4)
end

function Scene.diamondDust(ctx)
	ctx.grade({ Brightness = 0.02, Contrast = 0.1, Saturation = -0.3, TintColor = Color3.fromRGB(214, 232, 255) }, 0.8)
	ctx.bars(0.11, 0.5)
	local rng = ctx.rng
	-- scintille lente che scendono attorno all'attaccante
	local around = ctx.rigA.center()
	for i = 1, 5 do
		ctx.after((i - 1) * 0.12, function()
			local p = around + Vector3.new(rng:NextNumber(-5, 5), rng:NextNumber(2, 5.5), rng:NextNumber(-5, 5))
			Vfx.burst(ctx, {
				cf = CFrame.new(p), count = 9,
				color = Fx.cs(ctx.palette.Core, ctx.palette.Edge),
				size = { { 0, 0 }, { 0.2, 0.36 }, { 0.5, 0.1 }, { 0.8, 0.3 }, { 1, 0 } },
				transparency = { { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } },
				life = { 1.0, 1.7 }, speed = { 0.5, 3 }, spread = 180, drag = 1,
				accel = Vector3.new(0, -2.2, 0), brightness = 3, rotSpeed = 40,
			})
		end)
	end
	local dir = facing(ctx, ctx.rigA)
	mist(ctx, headPos(ctx, ctx.rigA) + dir * 0.5 - Vector3.new(0, 0.2, 0), 5, 0.55, dir - Vector3.new(0, 0.2, 0))
end

-- la spada torna nebbia
function Scene.swordMelt(ctx)
	local sword = ctx.sword
	if not sword then
		return
	end
	sword.trail.Enabled = false
	for i = 0, 3 do
		local p = sword.base.WorldPosition:Lerp(sword.tip.WorldPosition, i / 3)
		mist(ctx, p, 4, 0.55)
		glitter(ctx, p, 6, 6)
	end
	Vfx.light(ctx, sword.mid.WorldPosition, ctx.palette.Edge, 5, 18, 0.4)
	ctx.animate(0.5, function(a)
		sword.setAlpha(1 - a)
		sword.setGlow(1.5 * (1 - a))
	end, function()
		sword.setAlpha(0)
		sword.setGlow(0)
	end)
	ctx.sound("Unsheath", 0.4, 1.5)
end

-- fine: la brina e la neve se ne vanno, niente resta in scena
function Scene.frostFade(ctx)
	ctx.grade({ Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) }, 0.3)
	clearScar(ctx)
	breakShell(ctx)
	clearBucket(ctx, "prison")
	clearBucket(ctx, "foot")
	clearBucket(ctx, "wave")
	clearBucket(ctx, "bloom")
	clearBucket(ctx, "lane")
	clearBucket(ctx, "rim")
	clearStrip(ctx, nil)
	local snow = ctx.state.snow
	if snow then
		snow.wantAlpha = 0
	end
	local frost = ctx.state.frost
	ctx.state.frost = nil
	ctx.animate(0.26, function(a)
		if frost then
			for i = 1, #frost do
				local entry = frost[i]
				entry.dead = true
				entry.part.Transparency = Fx.lerp(entry.tr, 1, a)
			end
		end
	end, function()
		if frost then
			for i = 1, #frost do
				frost[i].part:Destroy()
			end
		end
		stopSnow(ctx)
	end)
end

return Scene
