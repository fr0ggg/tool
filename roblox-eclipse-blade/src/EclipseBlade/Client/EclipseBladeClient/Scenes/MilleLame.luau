--[[
	SCENA: "Mille Lame" - cosa succede a ogni evento della mossa.
	Ogni funzione corrisponde a un "name" negli Events di Shared/Moves/MilleLame.
	(gli eventi comuni a tutte le mosse stanno in Director)

	Le lame evocate sono tante e devono arrivare ESATTAMENTE sul loro colpo: per questo
	non usano ctx.animate (tempo reale) ma un piccolo "direttore" locale che legge ctx.ct,
	il tempo della coreografia. Cosi' durante gli impact frames restano ferme a mezz'aria.
]]

local Client = script.Parent.Parent
local Fx = require(Client.Fx)
local Vfx = require(Client.Vfx)
local K = require(Client.SceneKit)
local Timeline = require(Client.Shared).Timeline

local Scene = {}

local pi = math.pi
local sin = math.sin
local cos = math.cos
local rad = math.rad
local NEON = Enum.Material.Neon
local UP = Vector3.new(0, 1, 0)
local swordTip = K.swordTip
local feetOf = K.feetOf
local flatRing = K.flatRing
local ease = Timeline.ease
local lerp = Fx.lerp
local clamp01 = Fx.clamp01

-- il tono freddo di tutta la mossa
local COOL = { Brightness = -0.03, Contrast = 0.14, Saturation = -0.3, TintColor = Color3.fromRGB(214, 232, 255) }
local NIGHT = { Brightness = -0.1, Contrast = 0.24, Saturation = -0.18, TintColor = Color3.fromRGB(188, 214, 255) }

---------------------------------------------------------------------
-- aiuti locali
---------------------------------------------------------------------

-- punto dello stage scritto come tabella { x, y, z } -> mondo
local function P(ctx, t)
	return ctx.point(t[1], t[2], t[3])
end

local function leftHandPos(ctx)
	local hand = ctx.rigA.leftHand()
	if hand then
		return hand.Position
	end
	return ctx.rigA.center()
end

-- "direttore": segmenti { t0, t1, fn(a, ct), done } nel tempo della coreografia
local function driver(ctx)
	local d = ctx.state.driver
	if d then
		return d
	end
	d = { list = {} }
	ctx.state.driver = d
	ctx.loop(function()
		local ct = ctx.ct
		local list = d.list
		local i = 1
		while i <= #list do
			local s = list[i]
			if ct >= s.t0 then
				local a = 1
				if s.t1 > s.t0 then
					a = (ct - s.t0) / (s.t1 - s.t0)
				end
				if a >= 1 then
					s.fn(1, ct)
					table.remove(list, i)
					if s.done then
						s.done()
					end
				else
					s.fn(a, ct)
					i = i + 1
				end
			else
				i = i + 1
			end
		end
	end)
	return d
end

local function run(ctx, t0, t1, fn, done)
	local d = driver(ctx)
	d.list[#d.list + 1] = { t0 = t0, t1 = t1, fn = fn, done = done }
end

-- CFrame di una lama evocata con la punta in "tip" che guarda lungo "dir" (il piatto sta nel piano dir/up)
local function aimed(tip, dir, length, up)
	return CFrame.lookAt(tip - dir * length, tip, up or UP)
end

-- cerchio verticale: il piano del cerchio guarda lungo "dir"
local function facing(pos, dir)
	return CFrame.lookAt(pos, pos + dir) * CFrame.Angles(pi / 2, 0, 0)
end

--[[
	SIGILLO leggero nel tempo della coreografia (nel piano XZ di o.cf).
	o.cf, o.radius, o.t0, o.t1, o.points + o.skip (stella: ogni punta unita alla skip-esima successiva),
	o.segments, o.thickness, o.spin (rad/s), o.color, o.inner = false per togliere l'anello interno
]]
local function seal(ctx, o)
	local color = o.color or ctx.palette.Edge
	local n = o.segments or 14
	local th = o.thickness or 0.12
	local pieces = {}
	local function add(len, w, cf, c)
		pieces[#pieces + 1] = {
			part = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), o.cf, c, NEON, 1),
			len = len, w = w, cf = cf,
		}
	end
	local function ringOf(r, count, w, c)
		local step = (2 * pi) / count
		local len = 2 * r * math.tan(pi / count) * 1.05
		for i = 1, count do
			add(len, w, CFrame.Angles(0, (i - 1) * step, 0) * CFrame.new(0, 0, -r), c)
		end
	end
	ringOf(1, n, th, color)
	if o.inner ~= false then
		ringOf(0.74, math.max(n - 4, 6), th * 0.55, ctx.palette.Core)
	end
	local points = o.points or 3
	local skip = o.skip or 1
	for i = 1, points do
		local a0 = (i / points) * 2 * pi
		local a1 = ((i + skip) / points) * 2 * pi
		local p0 = Vector3.new(sin(a0), 0, -cos(a0)) * 0.74
		local p1 = Vector3.new(sin(a1), 0, -cos(a1)) * 0.74
		local len = (p1 - p0).Magnitude
		if len > 0.01 then
			add(len, th * 0.6, CFrame.lookAt((p0 + p1) / 2, p1, UP) * CFrame.Angles(0, pi / 2, 0), ctx.palette.Hot)
		end
	end
	local dur = math.max(o.t1 - o.t0, 0.05)
	local grow = o.grow or 0.22
	local fadeDur = o.fade or 0.3
	local spin = o.spin or 1.2
	local height = o.height or 0.08
	run(ctx, o.t0, o.t1, function(a)
		local t = a * dur
		local g = ease("quartOut", clamp01(t / grow))
		local fade = clamp01((t - (dur - fadeDur)) / fadeDur)
		local r = o.radius * g
		local base = o.cf * CFrame.Angles(0, t * spin, 0)
		for i = 1, #pieces do
			local p = pieces[i]
			local l = p.cf
			p.part.Size = Vector3.new(math.max(p.len * r, 0.05), height, math.max(p.w * (1 - fade * 0.6), 0.03))
			p.part.CFrame = base * ((l - l.Position) + l.Position * r)
			p.part.Transparency = fade
		end
	end, function()
		for i = 1, #pieces do
			pieces[i].part:Destroy()
		end
	end)
end

--[[
	LAMA GIGANTE. Origine sulla PUNTA, il resto sale lungo +Y dello stage; il piatto e' largo lungo X.
	Sezione a croce, cosi' si legge da ogni lato. set(tipY, alpha, visible): "visible" = quanti stud
	dalla punta sono gia' usciti dal cerchio nel cielo (il resto resta nascosto).
]]
local function giantBlade(ctx, g)
	local L = g.length
	local W = g.width
	local T = g.thick
	local Wc = W * 0.46 -- la lastra centrale; i fianchi a cuneo allargano la lama verso la guardia
	local tipLen = 6
	local gripLen = 7.5
	local guardLen = 1.4
	local pommel = 2.4
	local bladeLen = L - tipLen - gripLen - guardLen - pommel
	local zGuard = tipLen + bladeLen
	local zGrip = zGuard + guardLen
	local zPommel = zGrip + gripLen
	local flank = (W - Wc) / 2
	local edge = ctx.palette.Edge
	local hot = ctx.palette.Hot
	local core = ctx.palette.Core
	local far = CFrame.new(0, -500, 0)
	-- lastre lungo l'asse (Z locale = verso il pomo)
	local slabs = {}
	local function slab(sx, sy, z0, len, color, tr, spin)
		slabs[#slabs + 1] = {
			part = Fx.part(ctx.folder, "Block", Vector3.new(sx, sy, len), far, color, NEON, 1),
			sx = sx, sy = sy, z0 = z0, len = len, tr = tr, spin = spin,
		}
	end
	slab(T, Wc, tipLen, bladeLen, edge, 0.05) -- piatto
	slab(W * 0.3, T * 0.8, tipLen + 2, bladeLen - 2, hot, 0.25) -- costola di traverso
	slab(T * 1.6, Wc * 0.36, tipLen - 3, bladeLen + 3, core, 0) -- anima bianca
	slab(T * 2.2, W * 3.0, zGuard, guardLen, core, 0) -- guardia: larga e sottile
	slab(T * 2.6, T * 2.6, zGuard - 0.3, guardLen + 0.6, hot, 0)
	slab(T * 2.4, 1.2, zGuard - 0.5, guardLen + 1.0, edge, 0.1)
	slab(W * 0.8, T * 2.0, zGuard + 0.2, guardLen - 0.4, hot, 0.15)
	slab(T * 1.3, T * 1.3, zGrip, gripLen, edge, 0.3) -- impugnatura
	slab(T * 1.8, T * 1.8, zGrip + 1.4, 0.45, core, 0)
	slab(T * 1.8, T * 1.8, zGrip + gripLen * 0.5, 0.45, core, 0)
	slab(T * 1.8, T * 1.8, zGrip + gripLen - 1.8, 0.45, core, 0)
	slab(pommel, pommel, zPommel, pommel, core, 0, CFrame.Angles(0, 0, pi / 4)) -- pomo a rombo
	-- cunei: { parte, larghezza piena, z0, lunghezza, y del lato interno, lato (+1 / -1) }
	local wedges = {}
	local function wedge(h, z0, len, inner, side, color, tr)
		wedges[#wedges + 1] = {
			part = Fx.part(ctx.folder, "Wedge", Vector3.new(T * 0.8, h, len), far, color, NEON, 1),
			h = h, z0 = z0, len = len, inner = inner, side = side, tr = tr,
		}
	end
	wedge(Wc / 2, 0, tipLen, 0, 1, edge, 0.05) -- punta
	wedge(Wc / 2, 0, tipLen, 0, -1, edge, 0.05)
	wedge(flank, tipLen * 0.4, bladeLen + tipLen * 0.6, Wc / 2, 1, core, 0.1) -- fianchi: il filo
	wedge(flank, tipLen * 0.4, bladeLen + tipLen * 0.6, Wc / 2, -1, core, 0.1)
	local flip = CFrame.Angles(0, 0, pi)
	-- asse locale: Z = su (verso il pomo), Y = larghezza (X dello stage)
	local turn = CFrame.fromMatrix(Vector3.new(0, 0, 0), Vector3.new(0, 0, 1), Vector3.new(1, 0, 0))
	local api = { length = L, guardY = zGuard }
	function api.set(tipY, alpha, visible)
		local cf = ctx.frame(g.x, tipY, g.z) * turn
		visible = visible or L
		for i = 1, #wedges do
			local w = wedges[i]
			local len = math.min(w.len, visible - w.z0)
			if len > 0.05 then
				-- un pezzo di cuneo che parte dalla punta e' ancora un cuneo, piu' piccolo
				local h = math.max(w.h * len / w.len, 0.05)
				w.part.Size = Vector3.new(T * 0.8, h, len)
				local at = cf * CFrame.new(0, w.side * (w.inner + h / 2), w.z0 + len / 2)
				if w.side < 0 then
					at = at * flip
				end
				w.part.CFrame = at
				w.part.Transparency = 1 - (1 - w.tr) * alpha
			else
				w.part.Transparency = 1
			end
		end
		for i = 1, #slabs do
			local s = slabs[i]
			local len = math.min(s.len, visible - s.z0)
			if len > 0.05 then
				s.part.Size = Vector3.new(s.sx, s.sy, len)
				local at = cf * CFrame.new(0, 0, s.z0 + len / 2)
				if s.spin then
					at = at * s.spin
				end
				s.part.CFrame = at
				s.part.Transparency = 1 - (1 - s.tr) * alpha
			else
				s.part.Transparency = 1
			end
		end
	end
	function api.destroy()
		for i = 1, #wedges do
			wedges[i].part:Destroy()
		end
		for i = 1, #slabs do
			slabs[i].part:Destroy()
		end
	end
	return api
end

-- schegge d'argento
local function silver(ctx, pos, count, power, o)
	o = o or {}
	Vfx.shards(ctx, {
		pos = pos, count = count, size = o.size or { 0.2, 0.7 }, thin = 0.1,
		colors = { ctx.palette.Hot, ctx.palette.Edge, ctx.palette.Core },
		power = power, dir = o.dir, cone = o.cone, up = o.up or 8, gravity = o.gravity or 42, drag = o.drag or 1.4,
		flutter = o.flutter, spread = o.spread or 0.8, dur = o.dur or 1.1, ground = o.ground,
	})
end

---------------------------------------------------------------------
-- APERTURA: la lama esce da un cerchio
---------------------------------------------------------------------
function Scene.intro(ctx)
	ctx.bars(0.11, 0.45)
	ctx.grade(COOL, 0.5)
	flatRing(ctx, feetOf(ctx, ctx.rigA), 0.8, 6.5, 0.7, ctx.palette.Hot, 0.25)
	ctx.sound("Unsheath", 0.3, 1.7)
end

function Scene.drawSigil(ctx)
	local m = ctx.move.DrawSigil
	local cf = ctx.frame(m[1], m[2], m[3]) * CFrame.Angles(0, 0, pi / 2)
	Vfx.sigil(ctx, { cf = cf, radius = 1.75, dur = 0.85, points = 6, spin = 2.6, thickness = 0.13, color = ctx.palette.Edge })
	Vfx.ring(ctx, { cf = cf, r0 = 0.2, r1 = 2.6, dur = 0.35, color = ctx.palette.Core, thickness = 0.22, height = 0.1 })
	Vfx.light(ctx, P(ctx, m), ctx.palette.Edge, 6, 20, 0.8)
	ctx.sound("Unsheath", 0.45, 2.0)
end

function Scene.drawOut(ctx)
	local m = ctx.move.DrawSigil
	local pos = P(ctx, m)
	local cf = ctx.frame(m[1], m[2], m[3]) * CFrame.Angles(0, 0, pi / 2)
	Vfx.ring(ctx, { cf = cf, r0 = 1.75, r1 = 0.3, dur = 0.3, color = ctx.palette.Edge, thickness = 0.3, height = 0.1 })
	Vfx.sparks(ctx, pos, K.dir(ctx, -1, 0.2, 0), 18, ctx.palette.Edge)
	Vfx.flash(ctx, pos, 3.5, ctx.palette.Core)
	ctx.sound("Slash", 0.35, 1.9)
end

function Scene.saluteGlint(ctx)
	local tip = swordTip(ctx)
	Vfx.glint(ctx, tip, 5, 0.35, ctx.palette.Core)
	flatRing(ctx, feetOf(ctx, ctx.rigA), 0.6, 5, 0.5, ctx.palette.Edge, 0.2)
	if ctx.sword then
		ctx.sword.setGlow(2.4)
	end
	ctx.sound("Unsheath", 0.4, 2.3)
end

---------------------------------------------------------------------
-- ARCO DI SETTE CERCHI + RAFFICA
---------------------------------------------------------------------
function Scene.arcOpen(ctx)
	local move = ctx.move
	local arc = move.Arc
	local beats = move.Beats
	local t0 = ctx.ct
	local len = 5.6
	local list = {}
	-- quando parte ogni cerchio (per sapere fino a quando tenerlo acceso)
	local fireAt = {}
	for k = 1, #move.VolleyOrder do
		fireAt[move.VolleyOrder[k]] = beats.volley[k] - beats.flight
	end
	local mid = (arc.count + 1) / 2
	for i = 1, arc.count do
		local th = rad((i - mid) * arc.step)
		local sx = sin(th)
		local sy = cos(th)
		local pos = ctx.point(arc.center[1] + arc.radius * sx, arc.center[2] + arc.radius * sy, arc.center[3])
		local dir = (ctx.point(0, 3.0, move.VolleyZ[1]) - pos).Unit
		local up = K.dir(ctx, sx, sy, 0) -- il piatto della lama segue il raggio dell'arco: un ventaglio
		local open = t0 + math.abs(i - mid) * 0.06
		local cf = facing(pos, dir)
		seal(ctx, {
			cf = cf, radius = 1.5, t0 = open, t1 = (fireAt[i] or (t0 + 1)) + 0.32,
			points = 3, segments = 16, thickness = 0.13, spin = 2.2 * (((i % 2) * 2) - 1),
		})
		local s = Vfx.spectralSword(ctx, { length = len, width = 0.7, color = ctx.palette.Edge })
		local rec = { s = s, pos = pos, dir = dir, up = up, len = len, off = -1.2, cf = cf }
		list[i] = rec
		run(ctx, open + 0.1, open + 0.42, function(a)
			rec.off = lerp(-1.2, 2.5, ease("backOut", a))
			s.set(aimed(pos + dir * rec.off, dir, len, up), clamp01(a * 2.5))
		end)
		ctx.after(math.abs(i - mid) * 0.06 + 0.02, function()
			Vfx.flash(ctx, pos, 2.6, ctx.palette.Core)
		end)
	end
	ctx.state.arc = list
	Vfx.light(ctx, P(ctx, arc.center), ctx.palette.Edge, 5, 40, 0.9)
	ctx.sound("Unsheath", 0.55, 1.5)
	ctx.sound("Lunge", 0.25, 2.2)
end

function Scene.volleyFire(ctx, ev)
	local arc = ctx.state.arc
	if not arc then
		return
	end
	local slot = ctx.move.VolleyOrder[ev.index]
	local rec = arc[slot]
	if not rec or rec.fired then
		return
	end
	rec.fired = true
	local s = rec.s
	local len = rec.len
	local from = rec.pos + rec.dir * rec.off
	local to = ctx.point((slot - 4) * 0.12, 3.0 + ((ev.index % 3) - 1) * 0.35, ev.tz)
	local dir = (to - from).Unit
	local up = UP -- in volo si mette di piatto: di profilo si vede tutta la lama
	local stopT = ctx.move.Beats.volley[#ctx.move.Beats.volley] + 0.08
	-- il cerchio rincula, una riga tesa segna il tiro
	Vfx.ring(ctx, { cf = rec.cf, r0 = 1.5, r1 = 2.7, dur = 0.25, color = ctx.palette.Core, thickness = 0.26, height = 0.1 })
	Vfx.line(ctx, { p0 = rec.pos, p1 = to, width = 0.32, color = ctx.palette.Edge, dur = 0.2, grow = 0.07 })
	ctx.sound("Lunge", 0.4, 1.5 + ev.index * 0.1)
	-- volo, poi resta conficcata e segue il bersaglio, infine lo attraversa
	local rel
	run(ctx, ev.t, ev.hitT, function(a)
		s.set(aimed(from:Lerp(to, a * a), dir, len, up), 1)
	end, function()
		rel = to + dir * 1.7 - ctx.rigT.center()
		run(ctx, ev.hitT, stopT, function()
			s.set(aimed(ctx.rigT.center() + rel, dir, len, up), 1)
		end, function()
			local start = ctx.rigT.center() + rel
			run(ctx, stopT, stopT + 0.2, function(a)
				s.set(aimed(start + dir * (9 * a), dir, len, up), 1 - a)
			end, function()
				s.destroy()
			end)
		end)
	end)
end

function Scene.volleyHit(ctx, ev)
	local pos = ctx.rigT.center()
	local dir = K.dir(ctx, 0, -0.25, -1).Unit
	local cf = facing(pos, dir)
	Vfx.sparks(ctx, pos, dir, 16, ctx.palette.Edge)
	local flash = 2.4
	if ev.big then
		flash = 6
	end
	Vfx.flash(ctx, pos, flash, ctx.palette.Core)
	Vfx.ring(ctx, { cf = cf, r0 = 0.4, r1 = 3.0, dur = 0.22, color = ctx.palette.Hot, thickness = 0.2, height = 0.1 })
	Vfx.light(ctx, pos, ctx.palette.Edge, 6, 22, 0.25)
	ctx.sound("Slash", 0.6, 1.1 + ev.index * 0.08)
	if not ev.big then
		ctx.shake(0.2 + ev.index * 0.03)
		return
	end
	-- l'ultima: quella in cima all'arco
	Vfx.shock(ctx, cf, 18, ctx.palette.Core)
	Vfx.ring(ctx, { cf = cf, r0 = 0.6, r1 = 6.5, dur = 0.35, color = ctx.palette.Edge, thickness = 0.4, height = 0.12 })
	Vfx.dust(ctx, feetOf(ctx, ctx.rigT), 10, 0.8, ctx.palette.Steel)
	silver(ctx, pos, 26, 40, { dir = dir, cone = 0.5 })
	ctx.shake(0.85)
	ctx.sound("Boom", 0.7, 1.4)
	ctx.after(0.3, function()
		ctx.screenFlash("edge", 0.3, 0.22)
	end)
end

---------------------------------------------------------------------
-- LA GABBIA: dodici lame dal cielo
---------------------------------------------------------------------
function Scene.armUp(ctx)
	Vfx.converge(ctx, {
		getPos = function()
			return swordTip(ctx)
		end,
		radius = 6, count = 14, dur = 0.3,
	})
	flatRing(ctx, feetOf(ctx, ctx.rigA), 1, 6, 0.45, ctx.palette.Edge, 0.25)
	if ctx.sword then
		ctx.sword.setGlow(3)
	end
	ctx.sound("Unsheath", 0.5, 0.9)
end

function Scene.skyRing(ctx)
	local move = ctx.move
	local cage = move.Cage
	local beats = move.Beats
	local c = cage.center
	local t0 = ctx.ct
	local len = 6.4
	local order = cage.order
	local list = {}
	for k = 1, cage.count do
		local j = order[k]
		local th = rad(15 + (j - 1) * (360 / cage.count))
		local rx = sin(th)
		local rz = cos(th)
		local x = c[1] + rx * cage.radius
		local z = c[3] + rz * cage.radius
		local fallT = beats.rain + (k - 1) * beats.rainStep
		seal(ctx, {
			cf = ctx.frame(x, cage.sky, z), radius = 0.95, t0 = t0 + (j - 1) * 0.012, t1 = fallT + 0.4,
			points = 3, segments = 12, thickness = 0.16, spin = 3, inner = false,
		})
		local radial = K.dir(ctx, rx, 0, rz)
		local tangent = K.dir(ctx, rz, 0, -rx)
		-- piantata: appena inclinata verso l'interno, il piatto lungo la circonferenza
		local dir = (K.dir(ctx, 0, -1, 0) * cos(rad(6)) + radial * sin(rad(6))).Unit
		local s = Vfx.spectralSword(ctx, { length = len, width = 0.8, color = ctx.palette.Edge })
		local rec = {
			s = s, len = len, dir = dir, up = tangent, radial = radial, order = k, fallT = fallT,
			front = (1 - rz) * 5.5, -- 0 = la lama piu' vicina a chi attacca, 11 = la piu' lontana
			top = ctx.point(x, cage.sky - 1.4, z), tip = ctx.point(x, -1.1, z),
		}
		list[j] = rec
		run(ctx, t0 + 0.02, t0 + 0.22, function(a)
			s.set(aimed(rec.top + UP * (1.4 * (1 - a)), dir, len, tangent), a)
		end)
	end
	ctx.state.cage = list
	local sky = ctx.frame(c[1], cage.sky + 0.6, c[3])
	seal(ctx, { cf = sky, radius = 6.6, t0 = t0, t1 = beats.cage + 0.15, points = 6, skip = 2, segments = 28, thickness = 0.22, spin = -0.8 })
	Vfx.ring(ctx, { cf = sky, r0 = 1, r1 = 8, dur = 0.4, color = ctx.palette.Core, thickness = 0.4, height = 0.12 })
	Vfx.light(ctx, ctx.point(c[1], cage.sky - 2, c[3]), ctx.palette.Edge, 6, 50, 0.8)
	ctx.sound("Unsheath", 0.6, 0.7)
	ctx.sound("Lunge", 0.3, 2.0)
end

function Scene.rainFall(ctx)
	local cage = ctx.state.cage
	if not cage then
		return
	end
	local beats = ctx.move.Beats
	for j = 1, #cage do
		local rec = cage[j]
		local s = rec.s
		run(ctx, rec.fallT, rec.fallT + beats.rainFall, function(a)
			s.set(aimed(rec.top:Lerp(rec.tip, a), rec.dir, rec.len, rec.up), 1)
		end, function()
			rec.planted = true
			local ground = Vector3.new(rec.tip.X, ctx.groundY + 0.15, rec.tip.Z)
			Vfx.sparks(ctx, ground, UP, 10, ctx.palette.Edge)
			Vfx.dust(ctx, ground, 4, 0.45, ctx.palette.Steel)
			flatRing(ctx, ground, 0.3, 2.4, 0.3, ctx.palette.Hot, 0.2)
			Vfx.line(ctx, { p0 = ground + UP * 14, p1 = ground, width = 0.3, color = ctx.palette.Edge, dur = 0.16, grow = 0.02 })
			ctx.shake(0.16 + rec.order * 0.012)
			if rec.order > 1 then
				ctx.sound("Slash", 0.45, 1.25 + rec.order * 0.05)
			end
		end)
	end
	ctx.sound("Lunge", 0.6, 0.8)
	ctx.sound("Slash", 0.5, 1.25)
end

function Scene.cageLock(ctx)
	local move = ctx.move
	local c = move.Cage.center
	local r = move.Cage.radius
	local ground = ctx.point(c[1], 0.15, c[3])
	seal(ctx, {
		cf = ctx.frame(c[1], 0.14, c[3]), radius = r, t0 = ctx.ct, t1 = move.Beats.judge,
		points = 6, skip = 2, segments = 24, thickness = 0.2, spin = 0.5, fade = 0.05,
	})
	flatRing(ctx, ground, r, 11, 0.5, ctx.palette.Core, 0.5)
	Vfx.dust(ctx, ground, 10, 0.9, ctx.palette.Steel)
	local cage = ctx.state.cage
	if cage then
		for j = 1, #cage do
			local rec = cage[j]
			local top = rec.tip - rec.dir * rec.len
			Vfx.line(ctx, { p0 = rec.tip, p1 = top - rec.dir * 3.5, width = 0.5, color = ctx.palette.Edge, dur = 0.45, grow = 0.05, hold = 0.1 })
		end
	end
	Vfx.light(ctx, ground + UP * 3, ctx.palette.Edge, 7, 40, 0.5)
	ctx.shake(0.5)
	ctx.sound("Boom", 0.6, 1.6)
	ctx.after(0.27, function()
		ctx.screenFlash("edge", 0.22, 0.2)
	end)
end

---------------------------------------------------------------------
-- SEDICI LAME IN CERCHIO, IL PUGNO, TUTTE DENTRO
---------------------------------------------------------------------
function Scene.palm(ctx)
	Vfx.converge(ctx, {
		getPos = function()
			return leftHandPos(ctx)
		end,
		radius = 4, count = 10, dur = 0.35,
	})
	Vfx.light(ctx, leftHandPos(ctx), ctx.palette.Edge, 5, 16, 0.5)
	ctx.sound("Unsheath", 0.4, 1.4)
end

-- mette le sedici lame: R = distanza della punta dal centro (negativa = uscite dall'altra parte)
local function placeRing(ctx, ring, R, alpha, ct)
	local list = ring.list
	for i = 1, #list do
		local b = list[i]
		local ang = b.phase + ring.turn
		local rx = sin(ang)
		local rz = cos(ang)
		local radial = K.dir(ctx, rx, 0, rz)
		local tangent = K.dir(ctx, rz, 0, -rx)
		-- rollio: la lama gira su se stessa e luccica, poi si mette di piatto
		local roll = lerp(ct * 7 + i * 0.8, pi / 2, ring.flat)
		local up = (UP * cos(roll) + tangent * sin(roll)).Unit
		local bob = sin(ct * 5 + i * 1.3) * 0.22 * (1 - ring.flat)
		local tip = ring.center + radial * R + UP * bob
		local a = alpha
		if b.fadeIn then
			a = alpha * clamp01((ct - b.fadeIn) / 0.2)
		end
		b.s.set(aimed(tip, radial * -1, ring.len, up), a)
	end
end

function Scene.ringForm(ctx, ev)
	local move = ctx.move
	local def = move.Ring
	local c = move.Cage.center
	local t0 = ctx.ct
	local ring = {
		list = {}, len = 4.4, turn = 0, flat = 0, R = def.r0,
		center = ctx.point(c[1], def.y, c[3]),
	}
	for i = 1, def.count do
		ring.list[i] = {
			s = Vfx.spectralSword(ctx, { length = ring.len, width = 0.62, color = ctx.palette.Edge }),
			phase = (i - 1) * (2 * pi / def.count),
			fadeIn = t0 + (i - 1) * 0.028,
		}
	end
	ctx.state.ring = ring
	run(ctx, t0, ev.thrustT, function(a, ct)
		ring.turn = 2 * pi * (0.5 * a + 1.05 * a * a)
		ring.R = lerp(def.r0, def.r1, ease("sineInOut", a))
		ring.flat = ease("quadInOut", clamp01((ct - (ev.thrustT - 0.24)) / 0.2))
		placeRing(ctx, ring, ring.R, 1, ct)
	end, function()
		ring.flat = 1
		run(ctx, ev.thrustT, ev.pierceT, function(a, ct)
			ring.R = lerp(def.r1, 0.75, a * a)
			placeRing(ctx, ring, ring.R, 1, ct)
		end)
	end)
	seal(ctx, {
		cf = ctx.frame(c[1], 0.2, c[3]), radius = 9.5, t0 = t0, t1 = ev.pierceT + 0.1,
		points = 8, skip = 3, segments = 32, thickness = 0.16, spin = -0.9, inner = false, fade = 0.08,
	})
	flatRing(ctx, ctx.point(c[1], 0.15, c[3]), 4.2, 10, 0.5, ctx.palette.Edge, 0.3)
	ctx.sound("Unsheath", 0.6, 1.1)
	ctx.sound("Lunge", 0.3, 1.8)
end

function Scene.ringTick(ctx, ev)
	local c = ctx.move.Cage.center
	local index = ev.index or 1
	flatRing(ctx, ctx.point(c[1], 0.15, c[3]), 10 - index, 4.2, 0.28, ctx.palette.Edge, 0.3)
	Vfx.glint(ctx, leftHandPos(ctx), 1.6 + index * 0.3, 0.2, ctx.palette.Core)
	ctx.shake(0.08 + index * 0.03)
	ctx.sound("Lunge", 0.22 + index * 0.03, 1.1 + index * 0.22)
end

function Scene.fist(ctx)
	Vfx.glint(ctx, leftHandPos(ctx), 4, 0.2, ctx.palette.Core)
	ctx.grade({ Brightness = -0.1, Contrast = 0.28, Saturation = -0.55, TintColor = Color3.fromRGB(190, 220, 255) }, 0.06)
	ctx.sound("Unsheath", 0.5, 2.4)
end

function Scene.pierce(ctx)
	local ring = ctx.state.ring
	local pos = ctx.rigT.center()
	local c = ctx.move.Cage.center
	local mid = ctx.point(c[1], ctx.move.Ring.y, c[3])
	Vfx.flash(ctx, pos, 9, ctx.palette.Core)
	Vfx.sparks(ctx, pos, nil, 44, ctx.palette.Edge)
	Vfx.ring(ctx, { cf = CFrame.new(mid), r0 = 0.8, r1 = 9, dur = 0.4, color = ctx.palette.Core, thickness = 0.5, height = 0.14 })
	if ring then
		for i = 1, #ring.list do
			local ang = ring.list[i].phase + ring.turn
			local radial = K.dir(ctx, sin(ang), 0, cos(ang))
			Vfx.line(ctx, { p0 = mid + radial * 11, p1 = mid + radial * 0.4, width = 0.3, color = ctx.palette.Edge, dur = 0.3, grow = 0.03 })
		end
	end
	Vfx.light(ctx, pos, ctx.palette.Edge, 10, 40, 0.5)
	ctx.shake(1.0)
	ctx.sound("Slash", 0.9, 0.9)
	ctx.sound("Slash", 0.6, 1.6)
	ctx.sound("Lunge", 0.6, 1.3)
	ctx.after(0.46, function()
		ctx.screenFlash("white", 0.45, 0.25)
		ctx.grade(COOL, 0.4)
	end)
end

function Scene.scatter(ctx)
	local ring = ctx.state.ring
	local pos = ctx.rigT.center()
	local c = ctx.move.Cage.center
	local mid = ctx.frame(c[1], ctx.move.Ring.y, c[3])
	if ring then
		local t0 = ctx.ct
		local from = ring.R
		run(ctx, t0, t0 + 0.24, function(a, ct)
			placeRing(ctx, ring, lerp(from, -15, ease("quadOut", a)), 1 - clamp01((a - 0.45) / 0.55), ct)
		end, function()
			for i = 1, #ring.list do
				ring.list[i].s.destroy()
			end
			ctx.state.ring = nil
		end)
	end
	silver(ctx, pos, 36, 46, { up = 10 })
	Vfx.shock(ctx, mid, 28, ctx.palette.Core)
	Vfx.ring(ctx, { cf = mid, r0 = 1, r1 = 14, dur = 0.45, color = ctx.palette.Edge, thickness = 0.5, height = 0.14 })
	Vfx.flash(ctx, pos, 7, ctx.palette.Core)
	ctx.shake(0.7)
	ctx.sound("Slash", 0.8, 0.8)
	ctx.sound("Boom", 0.5, 1.8)
end

---------------------------------------------------------------------
-- LA LAMA GIGANTE
---------------------------------------------------------------------
function Scene.raiseCall(ctx)
	Vfx.converge(ctx, {
		getPos = function()
			return swordTip(ctx)
		end,
		radius = 7, count = 18, dur = 0.45,
	})
	local g = ctx.move.Giant
	local tip = swordTip(ctx)
	Vfx.line(ctx, { p0 = tip, p1 = ctx.point(g.x, g.sky, g.z), width = 0.45, color = ctx.palette.Edge, dur = 0.7, grow = 0.18, hold = 0.2 })
	flatRing(ctx, feetOf(ctx, ctx.rigA), 1, 8, 0.6, ctx.palette.Edge, 0.3)
	if ctx.sword then
		ctx.sword.setGlow(3.5)
	end
	ctx.sound("Unsheath", 0.7, 0.6)
end

function Scene.skySigil(ctx)
	local move = ctx.move
	local g = move.Giant
	local t0 = ctx.ct
	local t1 = move.Beats.dissolve + 0.55
	seal(ctx, {
		cf = ctx.frame(g.x, g.sky, g.z), radius = 15, t0 = t0, t1 = t1, grow = 0.4, fade = 0.5,
		points = 8, skip = 3, segments = 40, thickness = 0.7, height = 0.3, spin = 0.5,
	})
	seal(ctx, {
		cf = ctx.frame(g.x, g.sky + 0.4, g.z), radius = 8.2, t0 = t0 + 0.08, t1 = t1, grow = 0.4, fade = 0.5,
		points = 4, skip = 1, segments = 24, thickness = 0.5, height = 0.3, spin = -1.3, color = ctx.palette.Hot,
	})
	seal(ctx, {
		cf = ctx.frame(g.x, g.sky - 0.4, g.z), radius = 19, t0 = t0 + 0.16, t1 = t1, grow = 0.5, fade = 0.5,
		points = 0, segments = 44, thickness = 0.35, height = 0.25, spin = 0.2, inner = false,
	})
	ctx.grade(NIGHT, 0.5)
	Vfx.light(ctx, ctx.point(g.x, g.sky - 6, g.z), ctx.palette.Edge, 7, 90, 1.4)
	ctx.sound("Thunder", 0.5, 1.4)
	ctx.sound("Boom", 0.4, 0.6)
end

function Scene.giantEmerge(ctx, ev)
	local g = ctx.move.Giant
	local blade = giantBlade(ctx, g)
	local rec = { blade = blade, tipY = g.sky, alpha = 0.95 }
	ctx.state.giant = rec
	run(ctx, ev.t, ev.snapT, function(a, ct)
		rec.tipY = lerp(g.sky, g.hang, ease("quadOut", a)) + sin(ct * 40) * 0.05
		blade.set(rec.tipY, rec.alpha, g.sky - rec.tipY)
	end)
	Vfx.ring(ctx, { cf = ctx.frame(g.x, g.sky - 0.5, g.z), r0 = 1, r1 = 12, dur = 0.6, color = ctx.palette.Core, thickness = 0.8, height = 0.3 })
	ctx.sound("Lunge", 0.6, 0.4)
end

function Scene.giantHum(ctx)
	local g = ctx.move.Giant
	local ground = ctx.point(g.x, 0.15, g.z)
	flatRing(ctx, ground, 13, 3, 0.4, ctx.palette.Edge, 0.35)
	Vfx.dust(ctx, ground, 6, 0.7, ctx.palette.Steel)
	local rec = ctx.state.giant
	if rec then
		local tip = ctx.point(g.x, rec.tipY, g.z)
		Vfx.line(ctx, { p0 = tip, p1 = ground, width = 0.25, color = ctx.palette.Edge, dur = 0.3, grow = 0.08 })
		Vfx.glint(ctx, tip, 5, 0.3, ctx.palette.Core)
	end
	ctx.shake(0.22)
	ctx.sound("Lunge", 0.4, 0.45)
end

function Scene.giantFall(ctx, ev)
	local g = ctx.move.Giant
	local rec = ctx.state.giant
	if not rec then
		return
	end
	local from = rec.tipY
	run(ctx, ev.t, ev.hitT, function(a)
		rec.tipY = lerp(from, g.buried, a * a)
		rec.blade.set(rec.tipY, rec.alpha, g.sky - rec.tipY)
	end)
	for i = 1, 6 do
		local x = g.x + (i - 3.5) * 2.6
		Vfx.line(ctx, { p0 = ctx.point(x, g.sky - 2, g.z + 0.8), p1 = ctx.point(x, 1 + (i % 2) * 3, g.z + 0.8), width = 0.35, color = ctx.palette.Hot, dur = 0.28, grow = 0.05 })
	end
	ctx.sound("Lunge", 0.9, 0.5)
end

function Scene.judgement(ctx)
	local move = ctx.move
	local g = move.Giant
	local ground = ctx.point(g.x, 0.05, g.z)
	local flat = ctx.frame(g.x, 0.3, g.z)
	Vfx.crater(ctx, { pos = ground, radius = 8.5, count = 16, color = ctx.ground.color, material = ctx.ground.material })
	Vfx.debris(ctx, { pos = ground, count = 26, power = 62, scale = 1.2, color = ctx.ground.color, material = ctx.ground.material })
	Vfx.cracks(ctx, { pos = ground, count = 9, reach = { 9, 17 }, color = ctx.palette.Edge, width = 0.4, dur = 2.4 })
	Vfx.shock(ctx, flat, 64, ctx.palette.Core)
	flatRing(ctx, ground, 2, 26, 0.6, ctx.palette.Core, 0.9)
	ctx.after(0.08, function()
		flatRing(ctx, ground, 2, 34, 0.8, ctx.palette.Edge, 0.6)
	end)
	ctx.after(0.18, function()
		flatRing(ctx, ground, 2, 42, 1.0, ctx.palette.Hot, 0.4)
	end)
	-- righe dritte a raggiera sul terreno: l'urto di una lama
	for i = 1, 14 do
		local ang = (i / 14) * 2 * pi + 0.2
		local radial = K.dir(ctx, sin(ang), 0, cos(ang))
		Vfx.line(ctx, { p0 = ground + radial * 3 + UP * 0.3, p1 = ground + radial * (16 + (i % 3) * 5) + UP * 0.3, width = 0.55, color = ctx.palette.Edge, dur = 0.5, grow = 0.07, hold = 0.1 })
	end
	Vfx.dust(ctx, ground, 26, 2.4, ctx.palette.Steel)
	Vfx.sparks(ctx, ground + UP, UP, 60, ctx.palette.Edge)
	Vfx.flash(ctx, ground + UP * 3, 18, ctx.palette.Core)
	Vfx.light(ctx, ground + UP * 5, ctx.palette.Edge, 10, 80, 0.9)
	silver(ctx, ground + UP * 2, 40, 56, { up = 30, size = { 0.3, 1.0 }, dur = 1.5 })
	-- la gabbia viene spalancata
	local cage = ctx.state.cage
	if cage then
		local t0 = ctx.ct
		for j = 1, #cage do
			local rec = cage[j]
			local dir0 = rec.dir
			local tip0 = rec.tip
			local lean = rad(34 + (j % 3) * 7)
			local dir1 = (K.dir(ctx, 0, -1, 0) * cos(lean) - rec.radial * sin(lean)).Unit
			local tip1 = tip0 + rec.radial * 2.2
			run(ctx, t0, t0 + 0.26, function(a)
				local e = ease("quartOut", a)
				rec.dir = dir0:Lerp(dir1, e).Unit
				rec.tip = tip0:Lerp(tip1, e)
				rec.s.set(aimed(rec.tip, rec.dir, rec.len, rec.up), 1)
			end)
		end
	end
	ctx.shake(1.7)
	ctx.sound("Boom", 1, 0.7)
	ctx.sound("Thunder", 0.8, 0.9)
	ctx.sound("Slash", 0.7, 0.6)
	ctx.after(0.64, function()
		ctx.screenFlash("white", 0.65, 0.35)
	end)
end

function Scene.aftershock(ctx)
	local g = ctx.move.Giant
	local ground = ctx.point(g.x, 0.15, g.z)
	flatRing(ctx, ground, 6, 24, 0.8, ctx.palette.Hot, 0.4)
	Vfx.dust(ctx, ground, 14, 1.8, ctx.palette.Steel)
	silver(ctx, ground + UP, 20, 20, { up = 26, spread = 6 })
	ctx.shake(0.5)
	ctx.sound("Boom", 0.5, 0.5)
end

function Scene.giantDissolve(ctx)
	local g = ctx.move.Giant
	local rec = ctx.state.giant
	local t0 = ctx.ct
	if rec then
		local from = rec.tipY
		run(ctx, t0, t0 + 0.75, function(a)
			rec.tipY = from + 3.5 * a
			rec.blade.set(rec.tipY, rec.alpha * (1 - a) * (1 - a), g.sky - rec.tipY)
		end, function()
			rec.blade.destroy()
			ctx.state.giant = nil
		end)
	end
	-- si scioglie dal basso verso l'alto in schegge che salgono
	for k = 0, 7 do
		local h = 2 + k * 5
		ctx.after(k * 0.05, function()
			Vfx.shards(ctx, {
				pos = ctx.point(g.x, h, g.z), count = 12, size = { 0.3, 1.0 }, thin = 0.1,
				colors = { ctx.palette.Edge, ctx.palette.Hot, ctx.palette.Core },
				power = 13, up = 7, gravity = -9, drag = 1.1, flutter = 3, spread = 3.2, dur = 1.3, ground = false,
			})
		end)
	end
	-- ... e in piccole lame che tornano al cielo
	for k = 1, 12 do
		local ang = k * 2.4
		local out = K.dir(ctx, sin(ang), 0, cos(ang))
		local start = ctx.point(g.x, 4 + (k % 6) * 5.5, g.z) + out * 1.5
		local s = Vfx.spectralSword(ctx, { length = 3.2, width = 0.45, color = ctx.palette.Edge })
		local dir = (UP + out * 0.35).Unit
		local tk = t0 + 0.04 + k * 0.03
		run(ctx, tk, tk + 0.6, function(a)
			s.set(aimed(start + dir * (3.2 + 20 * a * a), dir, 3.2, out), clamp01(a * 5) * (1 - a))
		end, function()
			s.destroy()
		end)
	end
	Vfx.light(ctx, ctx.point(g.x, 18, g.z), ctx.palette.Edge, 6, 70, 1.0)
	ctx.sound("Unsheath", 0.7, 0.5)
	ctx.sound("Slash", 0.3, 2.0)
end

---------------------------------------------------------------------
-- CHIUSURA: la gabbia si spegne, inchino, la lama torna nel cerchio
---------------------------------------------------------------------
function Scene.cageFade(ctx)
	local cage = ctx.state.cage
	if not cage then
		return
	end
	local t0 = ctx.ct
	for j = 1, #cage do
		local rec = cage[j]
		local wait = rec.front * 0.04
		local tk = t0 + wait
		run(ctx, tk, tk + 0.34, function(a)
			rec.s.set(aimed(rec.tip - rec.dir * (2.2 * a * a), rec.dir, rec.len, rec.up), 1 - a)
		end, function()
			rec.s.destroy()
		end)
		ctx.after(wait, function()
			Vfx.glint(ctx, rec.tip - rec.dir * rec.len, 1.8, 0.25, ctx.palette.Core)
		end)
	end
	ctx.state.cage = nil
	ctx.sound("Unsheath", 0.4, 1.8)
end

function Scene.bowChime(ctx)
	flatRing(ctx, feetOf(ctx, ctx.rigA), 0.6, 5.5, 0.7, ctx.palette.Hot, 0.2)
	ctx.sound("Unsheath", 0.3, 2.1)
end

function Scene.sheathSigil(ctx)
	local m = ctx.move.SheathSigil
	local cf = ctx.frame(m[1], m[2], m[3]) * CFrame.Angles(0, 0, pi / 2)
	Vfx.sigil(ctx, { cf = cf, radius = 1.7, dur = 0.62, points = 6, spin = -2.6, thickness = 0.13, color = ctx.palette.Edge })
	Vfx.light(ctx, P(ctx, m), ctx.palette.Edge, 5, 18, 0.6)
	ctx.sound("Unsheath", 0.4, 1.9)
end

function Scene.sheathe(ctx)
	local m = ctx.move.SheathSigil
	local pos = P(ctx, m)
	local cf = ctx.frame(m[1], m[2], m[3]) * CFrame.Angles(0, 0, pi / 2)
	local sword = ctx.sword
	if sword then
		ctx.animate(0.24, function(a)
			sword.setAlpha(1 - a)
			sword.setGlow(2 * (1 - a))
		end, function()
			sword.setAlpha(0)
			sword.setGlow(0)
		end)
	end
	Vfx.ring(ctx, { cf = cf, r0 = 1.8, r1 = 0.2, dur = 0.3, color = ctx.palette.Core, thickness = 0.3, height = 0.1 })
	Vfx.sparks(ctx, pos, K.dir(ctx, -1, 0.3, 0), 14, ctx.palette.Edge)
	Vfx.glint(ctx, pos, 3, 0.3, ctx.palette.Core)
	ctx.sound("Unsheath", 0.6, 1.2)
end

return Scene
