--[[
	SCENA: "Fenditura del Vuoto" - cosa succede a ogni evento della mossa.
	Ogni funzione corrisponde a un "name" negli Events di Shared/Moves/Vuoto.
	(gli eventi comuni a tutte le mosse stanno in Director)

	Tutto qui e' bianco o nero: gli squarci sono nero pieno con un filo bianco sul bordo.
	L'unico colore e' il blu oltremare della lama (palette.Edge).

	Un solo "motore" (ctx.loop) tiene vivi squarci, risucchi, buco nero e riga finale,
	e fa sparire / riapparire l'attaccante seguendo il tempo della coreografia (ctx.ct):
	cosi' resta tutto in sincrono anche quando un impact frame ferma il tempo.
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
local NEON = Enum.Material.Neon
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local GREY = Color3.fromRGB(150, 150, 156)

-- il mondo in bianco e nero
local MONO = { Brightness = -0.03, Contrast = 0.32, Saturation = -1, TintColor = Color3.fromRGB(238, 242, 255) }
local NORMAL = { Brightness = 0, Contrast = 0, Saturation = 0, TintColor = WHITE }

---------------------------------------------------------------------
-- aiuti locali
---------------------------------------------------------------------

-- punto dello stage scritto come tabella { x, y, z } -> mondo
local function P(ctx, t)
	return ctx.point(t[1], t[2], t[3])
end

-- direzione dello stage scritta come tabella { x, y, z } -> mondo (lunga 1)
local function D(ctx, t)
	return K.dir(ctx, t[1], t[2], t[3]).Unit
end

-- valore di una lista di chiavi { tempo, valore } al tempo t (tratti dritti)
local function sampleKeys(keys, t)
	if t <= keys[1][1] then
		return keys[1][2]
	end
	for i = 2, #keys do
		local b = keys[i]
		if t <= b[1] then
			local a = keys[i - 1]
			local span = b[1] - a[1]
			if span <= 0 then
				return b[2]
			end
			return a[2] + (b[2] - a[2]) * ((t - a[1]) / span)
		end
	end
	return keys[#keys][2]
end

-- quanto dura (in secondi veri) l'impact frame di un evento: gli effetti che devono
-- vedersi DOPO il fermo immagine partono con ctx.after(holdOf(...))
local function holdOf(ctx, ev)
	if not ev or not ev.impact then
		return 0
	end
	local holds = ctx.move.Holds
	for i = 1, #holds do
		if holds[i].seq == ev.impact then
			return holds[i].d + 0.02
		end
	end
	return 0
end

-- piccole animazioni di un campo numerico (obj[field] -> to), mosse dal motore
local function tween(obj, field, to, dur, ease, delay)
	obj.tweens[#obj.tweens + 1] = {
		field = field, to = to, dur = math.max(dur, 0.001), ease = ease or "quadOut", wait = delay or 0, t = 0,
	}
end

local function runTweens(obj, dt)
	local list = obj.tweens
	local i = 1
	while i <= #list do
		local tw = list[i]
		if tw.wait > 0 then
			tw.wait = tw.wait - dt
			i = i + 1
		else
			if not tw.from then
				tw.from = obj[tw.field]
			end
			tw.t = tw.t + dt
			local a = math.min(tw.t / tw.dur, 1)
			obj[tw.field] = tw.from + (tw.to - tw.from) * Timeline.ease(tw.ease, a)
			if a >= 1 then
				table.remove(list, i)
			else
				i = i + 1
			end
		end
	end
end

---------------------------------------------------------------------
-- SQUARCIO: una ferita nera nello spazio, a forma di lente frastagliata.
-- E' fatto di fette nere una sopra l'altra, con due fili chiari lungo i bordi.
--   open = quanto e' aperto (0 = solo un filo bianco)   grow = quanto e' lungo (0..1)
---------------------------------------------------------------------
local function updateRift(ctx, rift, time)
	local def = rift.def
	local up = rift.up
	local normal = rift.normal
	if def.bill then
		-- gira attorno al suo asse lungo per farsi sempre vedere di faccia
		local toCam = ctx.camPos() - rift.pos
		local flat = toCam - up * toCam:Dot(up)
		if flat.Magnitude > 0.05 then
			normal = flat.Unit
			rift.normal = normal
		end
	end
	local base = CFrame.fromMatrix(rift.pos, up:Cross(normal), up, normal)
	local nodes = rift.nodes
	local n = #nodes - 1
	local len = def.len * rift.grow
	local open = math.max(rift.open, 0)
	local sway = math.min(open, 1)
	local rimW = rift.rimW
	local xs = rift.xs
	local hs = rift.hs
	local ys = rift.ys
	for j = 1, n + 1 do
		local node = nodes[j]
		local wob = 1 + rift.pulse * 0.1 * sin(time * 11 + rift.phase + j * 1.7)
		xs[j] = node.c * sway
		hs[j] = node.h * open * wob
		ys[j] = (node.u - 0.5) * len
	end
	for j = 1, n do
		local y0 = ys[j]
		local y1 = ys[j + 1]
		local cx = (xs[j] + xs[j + 1]) / 2
		local cy = (y0 + y1) / 2
		local width = hs[j] + hs[j + 1]
		local fill = rift.fill[j]
		if width < 0.02 then
			fill.Transparency = 1
		else
			fill.Transparency = 0
			fill.Size = Vector3.new(width, math.max((y1 - y0) * 1.04, 0.02), 0.08)
			fill.CFrame = base * CFrame.new(cx, cy, 0)
		end
		-- i due fili del bordo, da un nodo al successivo
		for side = 1, 2 do
			local sgn = -1
			local rim = rift.rimL[j]
			if side == 2 then
				sgn = 1
				rim = rift.rimR[j]
			end
			local ax = xs[j] + sgn * (hs[j] + rimW * 0.5)
			local bx = xs[j + 1] + sgn * (hs[j + 1] + rimW * 0.5)
			local dx = bx - ax
			local dy = y1 - y0
			local l = math.sqrt(dx * dx + dy * dy)
			if l < 0.01 then
				rim.Transparency = 1
			else
				rim.Transparency = 0
				rim.Size = Vector3.new(rimW, l * 1.06, 0.1)
				rim.CFrame = base * CFrame.new((ax + bx) / 2, cy, 0) * CFrame.Angles(0, 0, -math.atan2(dx, dy))
			end
		end
	end
end

local function destroyRift(rift)
	for j = 1, #rift.fill do
		rift.fill[j]:Destroy()
		rift.rimL[j]:Destroy()
		rift.rimR[j]:Destroy()
	end
	rift.dead = true
end

local ensure -- (definita piu' sotto)

-- def = una voce di move.Rifts   id = nome con cui ritrovarlo   o.blue = bordo blu (la "casa" della lama)
local function makeRift(ctx, def, id, o)
	o = o or {}
	local st = ensure(ctx)
	if st.rifts[id] then
		destroyRift(st.rifts[id])
	end
	local rng = ctx.rng
	local n = 9
	local power = 0.8
	local jagX = 0.2
	if def.door then
		n = 12
		power = 0.34
		jagX = 0.045
	end
	local nodes = {}
	for j = 0, n do
		-- nodi piu' fitti verso le punte
		local u = 0.5 - 0.5 * cos(pi * j / n)
		local h = 0
		local c = 0
		if j > 0 and j < n then
			h = 0.5 * def.wid * (sin(pi * u) ^ power) * rng:NextNumber(0.78, 1.12)
			c = rng:NextNumber(-1, 1) * def.wid * jagX
		end
		nodes[j + 1] = { u = u, h = h, c = c }
	end
	local rimColor = WHITE
	if o.blue then
		rimColor = ctx.palette.Edge
	end
	local pos = P(ctx, def.pos)
	local rift = {
		def = def, id = id,
		pos = pos, up = D(ctx, def.up), normal = D(ctx, def.normal),
		nodes = nodes, xs = {}, hs = {}, ys = {},
		fill = {}, rimL = {}, rimR = {},
		rimW = (def.door and 0.09) or 0.07,
		open = 0, grow = 0, pulse = 0, phase = rng:NextNumber(0, 6),
		tweens = {},
	}
	local cf = CFrame.new(pos)
	for j = 1, n do
		rift.fill[j] = Fx.part(ctx.folder, "Block", Vector3.new(0.05, 0.05, 0.05), cf, BLACK, NEON, 1)
		rift.rimL[j] = Fx.part(ctx.folder, "Block", Vector3.new(0.05, 0.05, 0.05), cf, rimColor, NEON, 1)
		rift.rimR[j] = Fx.part(ctx.folder, "Block", Vector3.new(0.05, 0.05, 0.05), cf, rimColor, NEON, 1)
	end
	st.rifts[id] = rift
	return rift
end

-- prima un filo che corre, poi si spalanca
local function openRift(rift, dur)
	tween(rift, "grow", 1, 0.06, "quartOut")
	tween(rift, "open", 1, dur or 0.16, "backOut", 0.05)
end

-- si richiude: si stringe a un filo, poi il filo si ritira
local function closeRift(rift, dur)
	if rift.closing then
		return
	end
	rift.closing = true
	rift.tweens = {}
	dur = dur or 0.16
	tween(rift, "open", 0, dur, "quadIn")
	tween(rift, "grow", 0, 0.1, "quadIn", dur)
	rift.life = dur + 0.12
end

-- il lampo bianco lungo il taglio, nell'attimo in cui lo spazio si apre
local function cutFlash(ctx, def, stretch, width)
	local pos = P(ctx, def.pos)
	local up = D(ctx, def.up)
	local half = def.len * 0.5 * (stretch or 1.3)
	Vfx.line(ctx, { p0 = pos - up * half, p1 = pos + up * half, width = width or 0.35, color = WHITE, dur = 0.22, grow = 0.04, hold = 0.03 })
end

---------------------------------------------------------------------
-- RISUCCHIO: schegge di luce tirate verso un punto.
--   o.from() / o.to() = funzioni che danno partenza e arrivo di ogni scheggia (mondo)
--   o.dur, o.rate (schegge al secondo), o.life, o.len, o.width, o.color
---------------------------------------------------------------------
local function streams(ctx, o)
	local st = ensure(ctx)
	local s = { o = o, t = 0, acc = 0, list = {}, stop = false }
	st.streams[#st.streams + 1] = s
	return s
end

local function updateStream(ctx, s, dt)
	local o = s.o
	s.t = s.t + dt
	if not s.stop and s.t < o.dur then
		s.acc = s.acc + (o.rate or 40) * dt
		while s.acc >= 1 do
			s.acc = s.acc - 1
			local p0 = o.from()
			local p1 = o.to()
			if (p1 - p0).Magnitude > 0.3 then
				local w = o.width or 0.06
				s.list[#s.list + 1] = {
					part = Fx.part(ctx.folder, "Block", Vector3.new(w, w, 0.1), CFrame.new(p0), o.color or WHITE, NEON, 0),
					p0 = p0, p1 = p1, t = 0,
					life = (o.life or 0.32) * ctx.rng:NextNumber(0.8, 1.25),
					len = (o.len or 1.4) * ctx.rng:NextNumber(0.6, 1.3),
					w = w,
				}
			end
		end
	end
	local i = 1
	while i <= #s.list do
		local r = s.list[i]
		r.t = r.t + dt
		local a = r.t / r.life
		if a >= 1 then
			r.part:Destroy()
			table.remove(s.list, i)
		else
			local e = a * a
			local pos = r.p0:Lerp(r.p1, e)
			local l = math.max(r.len * (0.25 + a) * (1 - e * 0.7), 0.06)
			r.part.Size = Vector3.new(r.w, r.w, l)
			r.part.CFrame = CFrame.lookAt(pos, r.p1)
			i = i + 1
		end
	end
	return (s.stop or s.t >= o.dur) and #s.list == 0
end

---------------------------------------------------------------------
-- ANELLI fatti a mano (servono fermi, che girano, di faccia alla camera)
---------------------------------------------------------------------
local function ringParts(ctx, n, color)
	local list = {}
	for i = 1, n do
		list[i] = Fx.part(ctx.folder, "Block", Vector3.new(0.05, 0.05, 0.05), CFrame.new(ctx.point(0, -50, 0)), color, NEON, 0)
	end
	return list
end

-- anello nel piano XZ di cf
local function placeRing(list, cf, r, thickness, height)
	local n = #list
	local step = (2 * pi) / n
	local len = math.max(2 * r * math.tan(pi / n) * 1.08, 0.03)
	local size = Vector3.new(len, math.max(height, 0.02), math.max(thickness, 0.02))
	for i = 1, n do
		list[i].Size = size
		list[i].CFrame = cf * CFrame.Angles(0, (i - 1) * step, 0) * CFrame.new(0, 0, -r)
	end
end

local function destroyList(list)
	for i = 1, #list do
		list[i]:Destroy()
	end
end

-- un piano che guarda la camera (il suo XZ e' lo schermo)
local function facing(ctx, pos)
	return CFrame.lookAt(pos, ctx.camPos()) * CFrame.Angles(pi / 2, 0, 0)
end

---------------------------------------------------------------------
-- BUCO NERO: sfera nera, un filo bianco attorno (sempre di faccia), un disco che gira
-- quasi di taglio e un filo blu inclinato dall'altra parte.
---------------------------------------------------------------------
local function makeHole(ctx)
	local st = ensure(ctx)
	if st.hole then
		return st.hole
	end
	local pos = P(ctx, ctx.move.HolePoint)
	local hole = {
		pos = pos, r = 0.05, spin = 0, tweens = {},
		ball = Fx.part(ctx.folder, "Ball", Vector3.new(0.1, 0.1, 0.1), CFrame.new(pos), BLACK, NEON, 0),
		photon = ringParts(ctx, 30, WHITE),
		disc = ringParts(ctx, 30, WHITE),
		disc2 = ringParts(ctx, 30, GREY),
		blue = ringParts(ctx, 26, ctx.palette.Edge),
	}
	st.hole = hole
	return hole
end

local function updateHole(ctx, hole, dt, time)
	runTweens(hole, dt)
	local r = math.max(hole.r, 0.02)
	hole.spin = hole.spin + dt * 2.6
	local wob = 1 + 0.025 * sin(time * 17)
	local d = r * 2 * wob
	hole.ball.Size = Vector3.new(d, d, d)
	hole.ball.CFrame = CFrame.new(hole.pos)
	placeRing(hole.photon, facing(ctx, hole.pos), r * 1.06 * wob, math.max(r * 0.045, 0.03), 0.05)
	local tilt = ctx.stage.Rotation * CFrame.Angles(math.rad(74), 0, math.rad(14))
	local plane = CFrame.new(hole.pos) * tilt * CFrame.Angles(0, hole.spin, 0)
	placeRing(hole.disc, plane, r * 1.55, r * 0.16, 0.04)
	placeRing(hole.disc2, plane * CFrame.Angles(0, 0.4, 0), r * 1.95, r * 0.05, 0.03)
	local tilt2 = ctx.stage.Rotation * CFrame.Angles(math.rad(60), 0, math.rad(-58))
	placeRing(hole.blue, CFrame.new(hole.pos) * tilt2 * CFrame.Angles(0, -hole.spin * 0.6, 0), r * 2.3, math.max(r * 0.02, 0.025), 0.03)
end

local function destroyHole(st)
	local hole = st.hole
	if not hole then
		return
	end
	hole.ball:Destroy()
	destroyList(hole.photon)
	destroyList(hole.disc)
	destroyList(hole.disc2)
	destroyList(hole.blue)
	st.hole = nil
end

---------------------------------------------------------------------
-- LA RIGA: un filo bianco che attraversa tutto il mondo all'altezza del bersaglio.
-- Segue il tempo della coreografia; allo "split" si apre in una fascia nera e si richiude.
---------------------------------------------------------------------
local LINE_HALF = 70 -- mezza lunghezza finale
local LINE_FROM = -24 -- da dove comincia a correre (appena fuori campo)

local function makeLine(ctx)
	local st = ensure(ctx)
	if st.line then
		return st.line
	end
	local move = ctx.move
	local cf = CFrame.new(ctx.point(0, move.LineY, 0))
	local line = {
		gap = 0, tweens = {},
		show = move.Beats.lineEnd - 0.44, -- la riga parte quando la camera la puo' vedere
		fill = Fx.part(ctx.folder, "Block", Vector3.new(0.05, 0.05, 0.05), cf, BLACK, NEON, 1),
		top = Fx.part(ctx.folder, "Block", Vector3.new(0.05, 0.05, 0.05), cf, WHITE, NEON, 1),
		bottom = Fx.part(ctx.folder, "Block", Vector3.new(0.05, 0.05, 0.05), cf, WHITE, NEON, 1),
	}
	st.line = line
	return line
end

local function updateLine(ctx, line, dt)
	runTweens(line, dt)
	local move = ctx.move
	local ct = ctx.ct
	if ct < line.show then
		return
	end
	local x0 = LINE_FROM
	local x1 = LINE_FROM + (-LINE_FROM * 2) * Fx.clamp01((ct - line.show) / (move.Beats.lineEnd - line.show))
	if ct >= move.Beats.lineEnd then
		x0 = -LINE_HALF
		x1 = LINE_HALF
	end
	local length = math.max(x1 - x0, 0.05)
	local center = ctx.point((x0 + x1) / 2, move.LineY, 0)
	-- sempre di faccia: gira attorno alla propria lunghezza
	local along = K.dir(ctx, 1, 0, 0).Unit
	local toCam = ctx.camPos() - center
	local flat = toCam - along * toCam:Dot(along)
	local normal = K.dir(ctx, 0, 0, 1).Unit
	if flat.Magnitude > 0.05 then
		normal = flat.Unit
	end
	local base = CFrame.fromMatrix(center, along, normal:Cross(along), normal)
	local gap = math.max(line.gap, 0)
	local thick = 0.12 + gap * 0.05
	line.top.Transparency = 0
	line.top.Size = Vector3.new(length, thick, 0.1)
	line.top.CFrame = base * CFrame.new(0, gap * 0.5 + thick * 0.5, 0)
	if gap > 0.03 then
		line.fill.Transparency = 0
		line.fill.Size = Vector3.new(length, gap, 0.08)
		line.fill.CFrame = base
		line.bottom.Transparency = 0
		line.bottom.Size = Vector3.new(length, thick, 0.1)
		line.bottom.CFrame = base * CFrame.new(0, -gap * 0.5 - thick * 0.5, 0)
	else
		line.fill.Transparency = 1
		line.bottom.Transparency = 1
	end
end

local function destroyLine(st)
	local line = st.line
	if not line then
		return
	end
	line.fill:Destroy()
	line.top:Destroy()
	line.bottom:Destroy()
	st.line = nil
end

---------------------------------------------------------------------
-- TRACCIA: un filo che resta dove passa un punto (le dita, la punta della lama),
-- tra due tempi della coreografia; sparisce a "kill".
---------------------------------------------------------------------
local function tracer(ctx, o)
	local st = ensure(ctx)
	local tr = { o = o, parts = {}, last = nil }
	st.tracers[#st.tracers + 1] = tr
	return tr
end

local function updateTracer(ctx, tr)
	local o = tr.o
	local ct = ctx.ct
	if ct >= o.kill then
		destroyList(tr.parts)
		return true
	end
	if ct >= o.t0 and ct <= o.t1 then
		local p = o.getPos()
		if p then
			if not tr.last then
				tr.last = p
			elseif (p - tr.last).Magnitude > (o.step or 0.18) then
				local l = (p - tr.last).Magnitude
				local w = o.width or 0.05
				tr.parts[#tr.parts + 1] = Fx.part(ctx.folder, "Block", Vector3.new(w, w, l * 1.1), CFrame.lookAt((p + tr.last) / 2, p), o.color or WHITE, NEON, 0)
				tr.last = p
			end
		end
	end
	return false
end

---------------------------------------------------------------------
-- IL MOTORE: una sola volta per scena
---------------------------------------------------------------------
ensure = function(ctx)
	local st = ctx.state.vuoto
	if st then
		return st
	end
	st = { rifts = {}, streams = {}, tracers = {}, time = 0, alpha = -1, swordAlpha = -1 }
	ctx.state.vuoto = st
	local move = ctx.move
	st.loop = ctx.loop(function(dt)
		st.time = st.time + dt
		local ct = ctx.ct

		-- l'attaccante entra ed esce dagli squarci; la lama compare e scompare con lui
		local alpha = sampleKeys(move.FadeKeys, ct)
		if math.abs(alpha - st.alpha) > 0.004 then
			st.alpha = alpha
			ctx.fade("A", alpha)
		end
		local sword = ctx.sword
		if sword then
			local sa = sampleKeys(move.SwordKeys, ct) * alpha
			if math.abs(sa - st.swordAlpha) > 0.004 then
				st.swordAlpha = sa
				sword.setAlpha(sa)
			end
		end

		-- squarci
		for id, rift in pairs(st.rifts) do
			runTweens(rift, dt)
			if rift.merge then
				-- risucchiato verso il buco nero
				local m = rift.merge
				m.t = m.t + dt
				local a = math.min(m.t / m.dur, 1)
				local e = a * a
				rift.pos = m.from:Lerp(m.to, e)
				rift.grow = m.grow * (1 - e * 0.85)
				if a >= 1 then
					destroyRift(rift)
				end
			elseif rift.life then
				rift.life = rift.life - dt
				if rift.life <= 0 then
					if rift.onClosed then
						rift.onClosed()
					end
					destroyRift(rift)
				end
			end
			if rift.dead then
				st.rifts[id] = nil
			else
				updateRift(ctx, rift, st.time)
			end
		end

		-- risucchi
		local i = 1
		while i <= #st.streams do
			if updateStream(ctx, st.streams[i], dt) then
				table.remove(st.streams, i)
			else
				i = i + 1
			end
		end

		-- tracce
		i = 1
		while i <= #st.tracers do
			if updateTracer(ctx, st.tracers[i]) then
				table.remove(st.tracers, i)
			else
				i = i + 1
			end
		end

		if st.hole then
			updateHole(ctx, st.hole, dt, st.time)
			if st.hole.gone and #st.hole.tweens == 0 then
				destroyHole(st)
			end
		end
		if st.line then
			updateLine(ctx, st.line, dt)
			if st.line.gone and #st.line.tweens == 0 then
				destroyLine(st)
			end
		end
	end)
	return st
end

-- posizione (mondo) di uno squarcio ancora aperto, oppure nil
local function riftPos(ctx, id)
	local st = ensure(ctx)
	local rift = st.rifts[id]
	if rift then
		return rift.pos
	end
	return nil
end

-- schegge sottili bianche / grigie / nere: i "cocci" dello spazio
local function slivers(ctx, pos, count, power, o)
	o = o or {}
	Vfx.shards(ctx, {
		pos = pos, count = count, power = power,
		size = o.size or { 0.2, 0.7 }, thin = o.thin or 0.08,
		colors = o.colors or { WHITE, WHITE, GREY },
		up = o.up or 4, gravity = o.gravity or 26, drag = o.drag or 1.6,
		flutter = o.flutter or 0, spread = o.spread or 0.6, dur = o.dur or 1.0,
		dir = o.dir, cone = o.cone, ground = o.ground,
	})
end

---------------------------------------------------------------------
-- 1) IL COLORE SE NE VA
---------------------------------------------------------------------
function Scene.drain(ctx)
	ensure(ctx)
	ctx.grade(MONO, 0.35)
	ctx.sound("Lunge", 0.35, 0.5)
end

-- due dita tracciano un filo nell'aria
function Scene.fingerLine(ctx, ev)
	local B = ctx.move.Beats
	local down = K.dir(ctx, 0, -1, 0)
	tracer(ctx, {
		t0 = ev.t, t1 = B.rift0 + 0.02, kill = B.rift0 + 0.08, width = 0.05, step = 0.12,
		getPos = function()
			local hand = ctx.rigA.rightHand()
			if hand then
				-- la punta delle dita, non il polso
				return hand.Position + hand.CFrame:VectorToWorldSpace(Vector3.new(0, -0.45, 0)) + down * 0
			end
			return nil
		end,
	})
	ctx.sound("Unsheath", 0.3, 1.6)
end

---------------------------------------------------------------------
-- SQUARCI (aprire / chiudere per nome)
---------------------------------------------------------------------
function Scene.riftOpen(ctx, ev)
	local def = ctx.move.Rifts[ev.id]
	if not def then
		return
	end
	local rift = makeRift(ctx, def, ev.id, { blue = ev.blue })
	openRift(rift, ev.dur)
	cutFlash(ctx, def, 1.25, (def.door and 0.5) or 0.3)
	if def.door then
		ctx.shake(0.18)
		ctx.sound("Slash", 0.55, 0.62)
		Vfx.light(ctx, rift.pos, WHITE, 4, 22, 0.3)
	else
		ctx.sound("Slash", 0.4, 0.8)
	end
end

function Scene.riftClose(ctx, ev)
	local st = ensure(ctx)
	local rift = st.rifts[ev.id]
	if not rift then
		return
	end
	closeRift(rift, ev.dur)
	if ev.glint then
		local pos = rift.pos
		rift.onClosed = function()
			Vfx.glint(ctx, pos, 3.2, 0.4, WHITE)
			ctx.sound("Unsheath", 0.5, 1.5)
		end
	end
end

---------------------------------------------------------------------
-- 2) LA LAMA ESCE DAL VUOTO (la mano e' dentro lo squarcio: la tira fuori)
---------------------------------------------------------------------
function Scene.swordPull(ctx)
	local pos = riftPos(ctx, "r0") or ctx.rigA.center()
	local st = ensure(ctx)
	local rift = st.rifts.r0
	if rift then
		rift.pulse = 1
		tween(rift, "open", 1.35, 0.12, "quadOut")
		tween(rift, "open", 0.8, 0.2, "sineInOut", 0.12)
	end
	Vfx.glint(ctx, pos, 3.4, 0.35, WHITE)
	Vfx.sparks(ctx, pos, K.dir(ctx, -0.3, 0.2, 1), 14, WHITE)
	Vfx.light(ctx, pos, ctx.palette.Edge, 5, 20, 0.5)
	if ctx.sword then
		ctx.sword.setGlow(1.1)
	end
	ctx.sound("Unsheath", 0.85, 0.78)
	ctx.shake(0.16)
end

---------------------------------------------------------------------
-- 3) TAGLI A DISTANZA: taglia l'aria davanti a se', la ferita si apre sul bersaglio
---------------------------------------------------------------------
function Scene.remoteCut(ctx, ev)
	local rifts = ctx.move.Rifts
	local nearDef = rifts[ev.near]
	local farDef = rifts[ev.far]
	local near = makeRift(ctx, nearDef, ev.near)
	tween(near, "grow", 1, 0.04, "quartOut")
	tween(near, "open", 1, 0.1, "backOut", 0.03)
	ctx.sound("Slash", 0.9, 1.25)
	ctx.shake(0.4)
	-- quello che si vede dopo il fermo immagine
	ctx.after(holdOf(ctx, ev), function()
		local far = makeRift(ctx, farDef, ev.far)
		far.grow = 1
		tween(far, "open", 1, 0.12, "backOut")
		cutFlash(ctx, farDef, 1.7, 0.4)
		cutFlash(ctx, nearDef, 1.2, 0.25)
		local pos = P(ctx, farDef.pos)
		local up = D(ctx, farDef.up)
		Vfx.sparks(ctx, pos, up, 12, WHITE)
		Vfx.sparks(ctx, pos, -up, 8, WHITE)
		Vfx.light(ctx, pos, WHITE, 6, 24, 0.3)
		slivers(ctx, pos, 10, 16, { dir = up, cone = 0.6, dur = 0.8 })
		ctx.shake(0.25)
	end)
end

---------------------------------------------------------------------
-- 4) VISITE: esce da una porta alle spalle, poi da una botola in cielo
---------------------------------------------------------------------
function Scene.visitThrust(ctx, ev)
	local center = ctx.rigT.center()
	local forward = K.dir(ctx, 0, 0, 1).Unit -- la lama esce dal petto verso +Z
	ctx.sound("Lunge", 0.9, 1.2)
	ctx.sound("Slash", 0.8, 0.9)
	ctx.shake(0.5)
	ctx.after(holdOf(ctx, ev), function()
		Vfx.line(ctx, { p0 = center - forward * 3, p1 = center + forward * 9, width = 0.3, color = WHITE, dur = 0.3, grow = 0.04, hold = 0.05 })
		Vfx.ring(ctx, {
			cf = CFrame.lookAt(center + forward * 0.8, center + forward * 3) * CFrame.Angles(pi / 2, 0, 0),
			r0 = 0.3, r1 = 3.6, dur = 0.35, color = WHITE, thickness = 0.22, height = 0.06,
		})
		Vfx.sparks(ctx, center + forward * 0.8, forward, 20, WHITE)
		slivers(ctx, center + forward * 0.8, 8, 20, { dir = forward, cone = 0.35, dur = 0.7 })
		-- dove la punta e' uscita resta una fessura
		local def = ctx.move.Rifts.p1
		local rift = makeRift(ctx, def, "p1")
		rift.grow = 1
		tween(rift, "open", 1, 0.1, "backOut")
		ctx.after(0.5, function()
			closeRift(rift, 0.16)
		end)
	end)
end

function Scene.visitFall(ctx, ev)
	local feet = K.feetOf(ctx, ctx.rigT)
	ctx.sound("Slash", 1, 0.8)
	ctx.sound("Boom", 0.55, 1.3)
	ctx.shake(0.7)
	ctx.after(holdOf(ctx, ev), function()
		local def = ctx.move.Rifts.f1
		local rift = makeRift(ctx, def, "f1")
		rift.grow = 1
		tween(rift, "open", 1, 0.12, "backOut")
		cutFlash(ctx, def, 1.9, 0.45)
		K.flatRing(ctx, feet, 0.8, 8, 0.45, WHITE, 0.35)
		Vfx.dust(ctx, feet, 12, 1.1, GREY)
		Vfx.cracks(ctx, { pos = feet, count = 6, reach = { 3.5, 7 }, color = WHITE, width = 0.14, dur = 1.3 })
		Vfx.sparks(ctx, feet + Vector3.new(0, 2.5, 0), nil, 18, WHITE)
		ctx.shake(0.3)
	end)
end

---------------------------------------------------------------------
-- 5) IL RISUCCHIO: tutti gli squarci tirano il bersaglio, poi si fondono
---------------------------------------------------------------------
function Scene.pullStart(ctx)
	local st = ensure(ctx)
	local ids = ctx.move.MergeRifts
	local live = {}
	for i = 1, #ids do
		local rift = st.rifts[ids[i]]
		if rift and not rift.closing then
			rift.pulse = 1
			tween(rift, "open", 1.35, 0.25, "backOut")
			live[#live + 1] = rift
		end
	end
	if #live > 0 then
		local rng = ctx.rng
		streams(ctx, {
			dur = 0.8, rate = 90, life = 0.3, len = 1.5, width = 0.09,
			from = function()
				return ctx.rigT.center() + Vfx.randomUnit(rng) * rng:NextNumber(0.3, 1.6)
			end,
			to = function()
				return live[rng:NextInteger(1, #live)].pos
			end,
		})
	end
	ctx.sound("Lunge", 0.7, 0.55)
	ctx.shake(0.2)
end

function Scene.dragHit(ctx, ev)
	local st = ensure(ctx)
	ctx.sound("Slash", 0.8, 0.6)
	ctx.shake(0.5)
	ctx.after(holdOf(ctx, ev), function()
		local center = ctx.rigT.center()
		local ids = ctx.move.MergeRifts
		for i = 1, #ids do
			local rift = st.rifts[ids[i]]
			if rift then
				-- i fili che lo strattonano
				Vfx.line(ctx, { p0 = center, p1 = rift.pos, width = 0.14, color = WHITE, dur = 0.3, grow = 0.05, hold = 0.08 })
			end
		end
		Vfx.sparks(ctx, center, nil, 20, WHITE)
	end)
end

function Scene.merge(ctx)
	local st = ensure(ctx)
	local move = ctx.move
	local to = P(ctx, move.HolePoint)
	local ids = move.MergeRifts
	for i = 1, #ids do
		local rift = st.rifts[ids[i]]
		if rift then
			rift.tweens = {}
			rift.closing = true
			rift.merge = { t = 0, dur = 0.22 + i * 0.03, from = rift.pos, to = to, grow = rift.grow }
			tween(rift, "open", 0.5, 0.22, "quadIn")
		end
	end
	local rng = ctx.rng
	ctx.after(0.16, function()
		local hole = makeHole(ctx)
		tween(hole, "r", move.HoleRadius * 0.62, 0.26, "backOut")
		Vfx.light(ctx, to, WHITE, 5, 30, 0.4)
	end)
	st.holeStream = streams(ctx, {
		dur = 3.2, rate = 60, life = 0.42, len = 2.0, width = 0.08,
		from = function()
			-- per lo piu' dal terreno e dall'aria attorno; ogni tanto dal bersaglio
			if rng:NextNumber() < 0.3 then
				return ctx.rigT.center() + Vfx.randomUnit(rng) * rng:NextNumber(0.2, 1.2)
			end
			local dir = Vfx.randomUnit(rng)
			return to + Vector3.new(dir.X, math.abs(dir.Y) * 0.6 - 0.45, dir.Z) * rng:NextNumber(8, 15)
		end,
		to = function()
			return to
		end,
	})
	ctx.sound("Thunder", 0.5, 0.5)
	ctx.shake(0.3)
end

function Scene.holeCrush(ctx, ev)
	local st = ensure(ctx)
	local move = ctx.move
	local to = P(ctx, move.HolePoint)
	ctx.sound("Boom", 1, 0.6)
	ctx.shake(0.8)
	ctx.after(holdOf(ctx, ev), function()
		local hole = st.hole
		if hole then
			hole.tweens = {}
			tween(hole, "r", move.HoleRadius, 0.22, "backOut")
		end
		local cf = facing(ctx, to)
		Vfx.ring(ctx, { cf = cf, r0 = 1.5, r1 = 11, dur = 0.5, color = WHITE, thickness = 0.3, height = 0.06 })
		Vfx.ring(ctx, { cf = cf, r0 = 1, r1 = 6.5, dur = 0.6, color = ctx.palette.Edge, thickness = 0.14, height = 0.05 })
		slivers(ctx, ctx.rigT.center(), 14, 10, { gravity = -4, up = 0, drag = 0.5, dur = 0.9, ground = false })
		ctx.shake(0.4)
	end)
end

---------------------------------------------------------------------
-- 6) LA RIGA: un solo taglio orizzontale, lento. Poi il mondo si apre.
---------------------------------------------------------------------
function Scene.worldLine(ctx, ev)
	local B = ctx.move.Beats
	makeLine(ctx)
	-- il filo che resta dietro la punta della lama
	tracer(ctx, {
		t0 = ev.t, t1 = B.lineEnd + 0.02, kill = B.split + 0.02, width = 0.045, step = 0.22,
		getPos = function()
			if ctx.sword then
				return ctx.sword.tip.WorldPosition
			end
			return nil
		end,
	})
	if ctx.sword then
		ctx.sword.setGlow(2.2)
	end
	ctx.sound("Unsheath", 0.6, 0.6)
end

function Scene.split(ctx)
	ctx.sound("Slash", 1, 0.55)
	ctx.sound("Boom", 0.9, 0.8)
	ctx.shake(1)
end

-- subito dopo il fermo immagine: la fascia nera si spalanca e si richiude, tutto va in pezzi
function Scene.shatter(ctx)
	local st = ensure(ctx)
	local move = ctx.move
	local center = ctx.rigT.center()
	ctx.screenFlash("white", 0.55, 0.3)
	local line = st.line
	if line then
		line.gap = 1.5
		tween(line, "gap", 2.1, 0.1, "quadOut")
		tween(line, "gap", 0, 0.34, "quadIn", 0.16)
		line.gone = true
	end
	-- il buco nero collassa
	local hole = st.hole
	if hole then
		hole.tweens = {}
		tween(hole, "r", move.HoleRadius * 1.15, 0.07, "quadOut")
		tween(hole, "r", 0.02, 0.2, "quadIn", 0.07)
		hole.gone = true
		local pos = hole.pos
		ctx.after(0.28, function()
			local cf = facing(ctx, pos)
			Vfx.ring(ctx, { cf = cf, r0 = 0.4, r1 = 14, dur = 0.55, color = WHITE, thickness = 0.4, height = 0.06 })
			Vfx.glint(ctx, pos, 7, 0.4, WHITE)
		end)
	end
	if st.holeStream then
		st.holeStream.stop = true
	end
	-- squarci rimasti
	for _, rift in pairs(st.rifts) do
		closeRift(rift, 0.1)
	end
	-- i cocci dello spazio
	local out = K.dir(ctx, 0.3, 0.7, 0.2)
	slivers(ctx, center, 46, 40, { size = { 0.35, 1.4 }, colors = { WHITE, BLACK, GREY, WHITE }, up = 10, gravity = 30, drag = 2.6, dur = 1.0, spread = 1.6 })
	slivers(ctx, center, 22, 30, { size = { 0.5, 1.8 }, colors = { BLACK, WHITE }, dir = out, cone = 0.7, up = 8, gravity = 26, drag = 2.4, dur = 1.05, spread = 1.2 })
	Vfx.sparks(ctx, center, nil, 40, WHITE)
	Vfx.light(ctx, center, WHITE, 9, 40, 0.5)
	local feet = K.feetOf(ctx, ctx.rigT)
	K.flatRing(ctx, feet, 1, 16, 0.6, WHITE, 0.5)
	Vfx.cracks(ctx, { pos = feet, count = 8, reach = { 6, 12 }, color = WHITE, width = 0.2, dur = 1.6 })
	if ctx.sword then
		ctx.sword.setGlow(1.1)
	end
	ctx.shake(0.9)
end

---------------------------------------------------------------------
-- 7) IL MONDO SI RICUCE: polvere chiara che sale, il colore torna
---------------------------------------------------------------------
function Scene.floatUp(ctx)
	local feet = K.feetOf(ctx, ctx.rigT)
	Vfx.shards(ctx, {
		pos = feet + Vector3.new(0, 0.6, 0), count = 34, power = 3,
		size = { 0.1, 0.28 }, thin = 0.5, colors = { WHITE, GREY, WHITE },
		up = 2, gravity = -5, drag = 0.9, flutter = 1.2, spread = 9, dur = 1.8, ground = false,
	})
	Vfx.dust(ctx, feet, 8, 1.2, GREY)
end

function Scene.colorBack(ctx)
	ctx.grade(NORMAL, 1.3)
end

---------------------------------------------------------------------
-- FINE: non deve restare niente
---------------------------------------------------------------------
function Scene.endScene(ctx)
	local st = ctx.state.vuoto
	if not st then
		return
	end
	if st.loop then
		st.loop.stop = true
	end
	for id, rift in pairs(st.rifts) do
		destroyRift(rift)
		st.rifts[id] = nil
	end
	for i = 1, #st.streams do
		local list = st.streams[i].list
		for j = 1, #list do
			list[j].part:Destroy()
		end
	end
	st.streams = {}
	for i = 1, #st.tracers do
		destroyList(st.tracers[i].parts)
	end
	st.tracers = {}
	destroyHole(st)
	destroyLine(st)
	ctx.fade("A", 1)
	if ctx.sword then
		ctx.sword.setAlpha(0)
	end
end

return Scene
