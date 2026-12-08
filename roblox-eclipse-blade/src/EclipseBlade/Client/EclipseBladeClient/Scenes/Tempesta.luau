--[[
	Scena di "Gemelle Tempesta": gli eventi speciali della mossa (vedi Shared/Moves/Tempesta).

	Tutto qui e' VENTO: strisce bianche che corrono, archi che girano, foglie-scheggia,
	polvere, un ciclone fatto di nastri, una X di vento scagliata dall'alto.
	Niente fuoco, niente fulmini.

	Gli effetti nuovi stanno in questo file come funzioni locali (streaks, radial, swirl,
	leaves, il disco della trottola, il ciclone, la X volante, la cicatrice a terra).
	Niente yield: solo ctx.animate / ctx.after / ctx.loop.
]]

local Client = script.Parent.Parent
local Fx = require(Client.Fx)
local Vfx = require(Client.Vfx)
local K = require(Client.SceneKit)

local NEON = Enum.Material.Neon
local sin = math.sin
local cos = math.cos
local pi = math.pi
local rad = math.rad
local UP = Vector3.new(0, 1, 0)

local LEAF = Color3.fromRGB(84, 196, 150) -- verde foglia, per le schegge
local MIST = Color3.fromRGB(196, 222, 216) -- polvere chiara alzata dal vento

local FRESH = { Brightness = 0.02, Contrast = 0.1, Saturation = 0.08, TintColor = Color3.fromRGB(216, 255, 245) }
local STORM = { Brightness = -0.04, Contrast = 0.22, Saturation = -0.06, TintColor = Color3.fromRGB(186, 240, 228) }
local CLEAR = { Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) }

local Scene = {}

---------------------------------------------------------------------
-- piccoli aiuti
---------------------------------------------------------------------
local function quartOut(x)
	local k = 1 - x
	return 1 - k * k * k * k
end

local function quadOut(x)
	return 1 - (1 - x) * (1 - x)
end

-- assi dello stage nel mondo
local function axes(ctx)
	return K.dir(ctx, 1, 0, 0), K.dir(ctx, 0, 1, 0), K.dir(ctx, 0, 0, 1)
end

-- CFrame in "pos" con l'orientamento dello stage
local function stageCF(ctx, pos)
	return CFrame.new(pos) * ctx.stage.Rotation
end

local function ground(ctx, pos)
	return Vector3.new(pos.X, ctx.groundY + 0.15, pos.Z)
end

-- bianco / menta / turchese a rotazione
local function windColor(ctx, i)
	local k = i % 4
	if k == 0 then
		return ctx.palette.Hot
	elseif k == 2 then
		return ctx.palette.Edge
	end
	return ctx.palette.Core
end

-- lampo a schermo DOPO la sequenza di impact frame dell'evento (altrimenti la copre)
local function flashAfter(ctx, ticks, color, alpha, dur)
	ctx.after(ticks / 60 + 0.04, function()
		ctx.screenFlash(color, alpha, dur)
	end)
end

-- mezzaluna centrata in "from" e rivolta verso "to" (in piano), poi rollata e imbardata
local function slashCF(from, to, roll, yaw)
	local flat = Vector3.new(to.X, from.Y, to.Z)
	if (flat - from).Magnitude < 0.05 then
		flat = from + Vector3.new(0, 0, -1)
	end
	return CFrame.lookAt(from, flat) * CFrame.Angles(0, rad(yaw or 0), 0) * CFrame.Angles(0, 0, rad(roll or 0))
end

---------------------------------------------------------------------
-- STRISCE DI VENTO: lineette al neon che corrono in una direzione
-- o.pos (mondo), o.dir (mondo), o.count, o.box = {x, y, z} mezzo ingombro (stage)
-- o.len = {min, max}, o.speed = {min, max}, o.life, o.span (finestra di partenza), o.width
---------------------------------------------------------------------
local function streaks(ctx, o)
	local rng = ctx.rng
	local count = o.count or 12
	local life = o.life or 0.3
	local span = o.span or 0.2
	local len = o.len or { 2, 5 }
	local speed = o.speed or { 40, 70 }
	local box = o.box or { 2, 2, 2 }
	local width = o.width or 0.1
	local dir = o.dir.Unit
	local upHint = UP
	if math.abs(dir.Y) > 0.9 then
		upHint = K.dir(ctx, 0, 0, 1)
	end
	local list = {}
	for i = 1, count do
		local off = K.dir(ctx, rng:NextNumber(-1, 1) * box[1], rng:NextNumber(-1, 1) * box[2], rng:NextNumber(-1, 1) * box[3])
		local start = o.pos + off
		list[i] = {
			part = Fx.part(ctx.folder, "Block", Vector3.new(width, width, 0.1), CFrame.new(start), o.color or windColor(ctx, i), NEON, 1),
			start = start,
			delay = rng:NextNumber(0, span),
			len = rng:NextNumber(len[1], len[2]),
			speed = rng:NextNumber(speed[1], speed[2]),
		}
	end
	local total = span + life
	ctx.animate(total, function(a)
		local t = a * total
		for i = 1, count do
			local s = list[i]
			local x = (t - s.delay) / life
			if x <= 0 or x >= 1 then
				s.part.Transparency = 1
			else
				local env = sin(x * pi)
				local l = math.max(s.len * (0.3 + 0.7 * env), 0.1)
				local p = s.start + dir * (s.speed * life * x)
				s.part.Size = Vector3.new(width, width, l)
				s.part.CFrame = CFrame.lookAt(p, p + dir, upHint)
				s.part.Transparency = 1 - env * 0.88
			end
		end
	end, function()
		for i = 1, count do
			list[i].part:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- RAGGIERA DI VENTO: strisce rasoterra che scappano dal centro (o ci corrono dentro)
-- o.pos, o.count, o.r0, o.r1, o.dur, o.y = {min, max}, o.inward, o.len, o.width
---------------------------------------------------------------------
local function radial(ctx, o)
	local rng = ctx.rng
	local count = o.count or 16
	local X, Y, Z = axes(ctx)
	local yr = o.y or { 0.2, 1.2 }
	local len = o.len or { 2, 4.5 }
	local width = o.width or 0.11
	local list = {}
	for i = 1, count do
		local ang = (i / count) * 2 * pi + rng:NextNumber(-0.2, 0.2)
		list[i] = {
			part = Fx.part(ctx.folder, "Block", Vector3.new(width, width, 0.1), CFrame.new(o.pos), o.color or windColor(ctx, i), NEON, 1),
			dir = X * cos(ang) + Z * sin(ang),
			y = rng:NextNumber(yr[1], yr[2]),
			len = rng:NextNumber(len[1], len[2]),
			delay = rng:NextNumber(0, 0.3),
			reach = rng:NextNumber(0.75, 1.1),
		}
	end
	ctx.animate(o.dur or 0.4, function(a)
		for i = 1, count do
			local s = list[i]
			local x = (a - s.delay) / (1 - 0.3)
			if x <= 0 or x >= 1 then
				s.part.Transparency = 1
			else
				local r
				if o.inward then
					r = Fx.lerp(o.r1, o.r0, x * x) * s.reach
				else
					r = Fx.lerp(o.r0, o.r1, quadOut(x)) * s.reach
				end
				local env = sin(x * pi)
				local l = math.max(s.len * (0.25 + 0.75 * env), 0.1)
				local p = o.pos + s.dir * r + Y * s.y
				s.part.Size = Vector3.new(width, width, l)
				s.part.CFrame = CFrame.lookAt(p, p + s.dir)
				s.part.Transparency = 1 - env * 0.9
			end
		end
	end, function()
		for i = 1, count do
			list[i].part:Destroy()
		end
	end)
end

---------------------------------------------------------------------
-- MULINELLO: archi di vento che girano attorno a un asse verticale
-- o.pos oppure o.getPos(), o.count, o.r = {min, max}, o.y = {min, max}, o.arc = {min, max} (gradi)
-- o.spin (rad/s), o.rise (studs/s), o.grow (studs/s sul raggio), o.dur, o.width
---------------------------------------------------------------------
local SWIRL_SEGS = 5
local function swirl(ctx, o)
	local rng = ctx.rng
	local count = o.count or 4
	local X, Y, Z = axes(ctx)
	local rr = o.r or { 2, 4 }
	local yr = o.y or { 0.5, 3 }
	local ar = o.arc or { 50, 110 }
	local width = o.width or 0.35
	local spin = o.spin or 12
	local list = {}
	for i = 1, count do
		local parts = {}
		local color = o.color or windColor(ctx, i)
		for j = 1, SWIRL_SEGS do
			parts[j] = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.06, 0.1), CFrame.new(o.pos or o.getPos()), color, NEON, 1)
		end
		list[i] = {
			parts = parts,
			a0 = (i / count) * 2 * pi + rng:NextNumber(-0.4, 0.4),
			r = rng:NextNumber(rr[1], rr[2]),
			y = rng:NextNumber(yr[1], yr[2]),
			arc = rad(rng:NextNumber(ar[1], ar[2])),
			speed = rng:NextNumber(0.75, 1.25),
		}
	end
	local dur = o.dur or 0.5
	local rise = o.rise or 0
	local grow = o.grow or 0
	ctx.animate(dur, function(a)
		local t = a * dur
		local base = o.pos
		if o.getPos then
			base = o.getPos()
		end
		local env = sin(a * pi)
		for i = 1, count do
			local s = list[i]
			local r = math.max(s.r + grow * t, 0.2)
			local y = s.y + rise * t
			local head = s.a0 + spin * s.speed * t
			for j = 1, SWIRL_SEGS do
				local u0 = (j - 1) / SWIRL_SEGS
				local u1 = j / SWIRL_SEGS
				local ang0 = head - s.arc * (1 - u0)
				local ang1 = head - s.arc * (1 - u1)
				if spin < 0 then
					ang0 = head + s.arc * (1 - u0)
					ang1 = head + s.arc * (1 - u1)
				end
				local p0 = base + X * (cos(ang0) * r) + Z * (sin(ang0) * r) + Y * y
				local p1 = base + X * (cos(ang1) * r) + Z * (sin(ang1) * r) + Y * y
				local part = s.parts[j]
				-- la coda (j = 1) e' sottile, la testa (j = SEGS) piena
				part.Size = Vector3.new(math.max(width * u1, 0.04), 0.06, (p1 - p0).Magnitude * 1.1 + 0.02)
				part.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
				part.Transparency = 1 - env * (0.35 + 0.6 * u1)
			end
		end
	end, function()
		for i = 1, count do
			for j = 1, SWIRL_SEGS do
				list[i].parts[j]:Destroy()
			end
		end
	end)
end

---------------------------------------------------------------------
-- FOGLIE: schegge sottili che svolazzano (turchese, menta, bianco, verde)
---------------------------------------------------------------------
local function leaves(ctx, pos, count, o)
	o = o or {}
	local p = ctx.palette
	Vfx.shards(ctx, {
		pos = pos,
		count = count,
		size = o.size or { 0.22, 0.5 },
		thin = 0.14,
		colors = { p.Edge, p.Hot, LEAF, p.Core },
		power = o.power or 18,
		dir = o.dir,
		cone = o.cone or 1,
		up = o.up or 8,
		gravity = o.gravity or 9,
		drag = o.drag or 1.6,
		flutter = o.flutter or 5,
		spread = o.spread or 1.5,
		dur = o.dur or 1.3,
	})
end

---------------------------------------------------------------------
-- VENTO D'AMBIENTE: qualche striscia ogni tanto per tutta la scena + tremolio da camera a mano.
-- ctx.state.windPower ne regola la forza; si ferma da solo dopo l'ultimo soffio.
---------------------------------------------------------------------
local function startWind(ctx)
	local st = ctx.state
	if st.wind then
		return
	end
	local B = ctx.move.Beats
	local windDir = K.dir(ctx, -0.22, 0.03, -1)
	st.windPower = 0.5
	local acc = 0
	local jitter = 0
	local handle
	handle = ctx.loop(function(dt)
		if ctx.ct > B.gust + 0.25 then
			handle.stop = true
			return
		end
		acc = acc + dt * 12 * (st.windPower or 0.5)
		while acc >= 1 do
			acc = acc - 1
			streaks(ctx, {
				pos = ctx.rigA.center() + K.dir(ctx, 0, 1.5, 5),
				dir = windDir, count = 1, box = { 10, 4.5, 9 },
				len = { 2, 6 }, speed = { 34, 60 }, life = 0.36, span = 0.01, width = 0.08,
			})
		end
		-- camera a mano: piccoli sussulti mentre si combatte
		jitter = jitter + dt
		if jitter > 0.28 and ctx.ct > B.go and ctx.ct < B.land then
			jitter = 0
			ctx.shake(0.07)
		end
	end)
	st.wind = handle
end

local function stopWind(ctx)
	local st = ctx.state
	if st.wind then
		st.wind.stop = true
		st.wind = nil
	end
end

---------------------------------------------------------------------
-- DISCO DELLA TROTTOLA: mentre l'attaccante gira, le due lame diventano un disco
---------------------------------------------------------------------
local RIM_ARCS = 3
local RIM_SEGS = 4
local function stopDisc(ctx)
	local d = ctx.state.disc
	if not d then
		return
	end
	ctx.state.disc = nil
	d.handle.stop = true
	d.disc:Destroy()
	for i = 1, #d.rim do
		d.rim[i]:Destroy()
	end
end

local function startDisc(ctx)
	local st = ctx.state
	if st.disc then
		return
	end
	local B = ctx.move.Beats
	local p = ctx.palette
	local c0 = ctx.rigA.center()
	local disc = Fx.part(ctx.folder, "Cylinder", Vector3.new(0.06, 2, 2), CFrame.new(c0), p.Edge, NEON, 1)
	local rim = {}
	for i = 1, RIM_ARCS * RIM_SEGS do
		rim[i] = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), CFrame.new(c0), p.Core, NEON, 1)
	end
	local X, Y, Z = axes(ctx)
	local age = 0
	local turn = 0
	local handle
	handle = ctx.loop(function(dt)
		if ctx.ct > B.cyclone + 0.03 then
			stopDisc(ctx)
			return
		end
		age = age + dt
		-- la trottola accelera: il disco si accende piano
		local k = Fx.clamp01((ctx.ct - B.topGo) / 0.3)
		turn = turn + dt * (10 + 22 * k)
		local c = ctx.rigA.center()
		local t1 = K.swordTip(ctx, 1)
		local t2 = K.swordTip(ctx, 2)
		local y = (t1.Y + t2.Y) / 2
		local r1 = Vector3.new(t1.X - c.X, 0, t1.Z - c.Z).Magnitude
		local r2 = Vector3.new(t2.X - c.X, 0, t2.Z - c.Z).Magnitude
		local r = math.max(r1, r2, 3.2)
		local centre = Vector3.new(c.X, y, c.Z)
		disc.Size = Vector3.new(0.06, 2 * r, 2 * r)
		disc.CFrame = CFrame.new(centre) * CFrame.Angles(0, 0, pi / 2)
		disc.Transparency = 1 - 0.2 * k
		local arc = rad(70)
		for i = 1, RIM_ARCS do
			local head = turn + (i / RIM_ARCS) * 2 * pi
			for j = 1, RIM_SEGS do
				local a0 = head - arc * (1 - (j - 1) / RIM_SEGS)
				local a1 = head - arc * (1 - j / RIM_SEGS)
				local p0 = centre + X * (cos(a0) * r) + Z * (sin(a0) * r)
				local p1 = centre + X * (cos(a1) * r) + Z * (sin(a1) * r)
				local part = rim[(i - 1) * RIM_SEGS + j]
				part.Size = Vector3.new(0.12 + 0.22 * j / RIM_SEGS, 0.1, (p1 - p0).Magnitude * 1.1)
				part.CFrame = CFrame.lookAt((p0 + p1) / 2, p1)
				part.Transparency = 1 - k * (0.3 + 0.6 * j / RIM_SEGS)
			end
		end
	end)
	st.disc = { handle = handle, disc = disc, rim = rim }
end

---------------------------------------------------------------------
-- CICLONE: due strati di nastri a elica + strisce di vento + sassi che girano.
-- Gira finche' la forbice non lo taglia (ctx.state.cycloneCut): allora le due meta'
-- si aprono di lato e svaniscono.
---------------------------------------------------------------------
local function stopCyclone(ctx)
	local cy = ctx.state.cyclone
	if not cy then
		return
	end
	ctx.state.cyclone = nil
	cy.handle.stop = true
	for i = 1, #cy.all do
		cy.all[i]:Destroy()
	end
end

local function startCyclone(ctx)
	local st = ctx.state
	if st.cyclone then
		return
	end
	local move = ctx.move
	local B = move.Beats
	local p = ctx.palette
	local rng = ctx.rng
	local eye = move.CyclonePoint
	local H = move.CycloneHeight
	local base = ctx.point(eye[1], 0.1, eye[3])
	local X, Y, Z = axes(ctx)
	local all = {}

	local function make(shape, size, color, material, tr)
		local part = Fx.part(ctx.folder, shape, size, CFrame.new(base), color, material, tr)
		all[#all + 1] = part
		return part
	end

	-- nastri
	local layers = {
		{ strands = 5, segs = 16, r0 = 3.6, r1 = 10.5, turns = 1.5, spin = 8.5, width = 1.5, tr = 0.3, cA = p.Edge, cB = p.Core },
		{ strands = 3, segs = 14, r0 = 1.9, r1 = 6.4, turns = 2.3, spin = 14, width = 0.7, tr = 0.12, cA = p.Hot, cB = p.Core },
	}
	for li = 1, #layers do
		local l = layers[li]
		l.parts = {}
		l.side = {}
		for i = 1, l.strands do
			l.parts[i] = {}
			l.side[i] = {}
			local color = l.cA
			if i % 2 == 0 then
				color = l.cB
			end
			for j = 1, l.segs do
				l.parts[i][j] = make("Block", Vector3.new(0.1, 0.1, 0.1), color, NEON, 1)
				l.side[i][j] = 1
			end
		end
	end

	-- strisce che salgono a spirale
	local wisps = {}
	for i = 1, 30 do
		wisps[i] = {
			part = make("Block", Vector3.new(0.12, 0.12, 1), windColor(ctx, i), NEON, 1),
			u = rng:NextNumber(0, 1),
			ang = rng:NextNumber(0, 2 * pi),
			rf = rng:NextNumber(0.55, 1.25),
			av = rng:NextNumber(5, 9),
			uv = rng:NextNumber(0.5, 0.95),
			len = rng:NextNumber(2, 4.5),
			side = 1,
		}
	end

	-- sassi strappati da terra
	local rocks = {}
	for i = 1, 12 do
		local s = rng:NextNumber(0.5, 1.3)
		rocks[i] = {
			part = make("Block", Vector3.new(s, s * 0.7, s * 1.2), ctx.ground.color, ctx.ground.material, 1),
			u = rng:NextNumber(0, 0.8),
			ang = rng:NextNumber(0, 2 * pi),
			rf = rng:NextNumber(0.8, 1.2),
			av = rng:NextNumber(3.5, 6),
			uv = rng:NextNumber(0.25, 0.5),
			axis = Vfx.randomUnit(rng),
			pos = base,
			vel = nil,
		}
	end

	local time = 0
	local age = 0
	local cut = nil -- secondi dal taglio
	local dustT = 0
	local ringT = 0

	local function radiusAt(u)
		return 3.6 + (10.5 - 3.6) * u
	end

	local handle
	handle = ctx.loop(function(dt)
		age = age + dt
		if cut == nil and (st.cycloneCut or ctx.ct > B.shear + 0.04) then
			cut = 0
			-- ogni pezzo sceglie da che parte cadere
			for li = 1, #layers do
				local l = layers[li]
				for i = 1, l.strands do
					for j = 1, l.segs do
						local d = (l.parts[i][j].Position - base):Dot(X)
						if d < 0 then
							l.side[i][j] = -1
						else
							l.side[i][j] = 1
						end
					end
				end
			end
			for i = 1, #wisps do
				if (wisps[i].part.Position - base):Dot(X) < 0 then
					wisps[i].side = -1
				end
			end
			for i = 1, #rocks do
				local r = rocks[i]
				local out = r.pos - base
				out = Vector3.new(out.X, 0, out.Z)
				if out.Magnitude < 0.1 then
					out = X
				end
				r.vel = out.Unit * rng:NextNumber(18, 34) + Y * rng:NextNumber(4, 16)
			end
		end
		local s = 0
		if cut then
			cut = cut + dt
			s = cut / 0.75
			if s >= 1 then
				stopCyclone(ctx)
				return
			end
			time = time + dt * 0.12
		else
			time = time + dt
		end
		local grow = quartOut(math.min(age / 0.5, 1))
		local open = quartOut(s)

		-- nastri
		for li = 1, #layers do
			local l = layers[li]
			for i = 1, l.strands do
				local prev = nil
				for j = 0, l.segs do
					local u = j / l.segs
					local ang = (i / l.strands) * 2 * pi + u * l.turns * 2 * pi + time * l.spin
					local r = Fx.lerp(l.r0, l.r1, u) * (0.3 + 0.7 * grow)
					local pt = base + X * (cos(ang) * r) + Z * (sin(ang) * r) + Y * (u * H * grow)
					if prev then
						local part = l.parts[i][j]
						local mid = (prev + pt) / 2
						local len = (pt - prev).Magnitude
						local off = X * (l.side[i][j] * (15 * open + 1.2 * s)) + Y * (2.5 * s)
						-- piu' sottile in basso e in cima
						local taper = 0.45 + 0.55 * sin(u * pi)
						part.Size = Vector3.new(l.width * taper * (1 - 0.6 * s), 0.12, len * 1.08 + 0.02)
						part.CFrame = CFrame.lookAt(mid + off, pt + off)
						part.Transparency = l.tr + (1 - l.tr) * math.max(s, 1 - grow)
					end
					prev = pt
				end
			end
		end

		-- strisce
		for i = 1, #wisps do
			local w = wisps[i]
			if not cut then
				w.u = w.u + w.uv * dt
				if w.u > 1 then
					w.u = w.u - 1
				end
				w.ang = w.ang + w.av * dt
			end
			local r = radiusAt(w.u) * w.rf * (0.3 + 0.7 * grow)
			local pt = base + X * (cos(w.ang) * r) + Z * (sin(w.ang) * r) + Y * (w.u * H * grow)
			local tan = X * (-sin(w.ang)) + Z * cos(w.ang) + Y * 0.25
			local off = X * (w.side * 15 * open)
			w.part.Size = Vector3.new(0.12, 0.12, w.len)
			w.part.CFrame = CFrame.lookAt(pt + off, pt + off + tan)
			w.part.Transparency = 1 - sin(w.u * pi) * 0.85 * (1 - s) * grow
		end

		-- sassi
		for i = 1, #rocks do
			local r = rocks[i]
			if r.vel then
				r.vel = r.vel + Y * (-60 * dt)
				r.pos = r.pos + r.vel * dt
			else
				r.u = math.min(r.u + r.uv * dt, 0.96)
				r.ang = r.ang + r.av * dt
				local rr = radiusAt(r.u) * 0.8 * r.rf * (0.3 + 0.7 * grow)
				r.pos = base + X * (cos(r.ang) * rr) + Z * (sin(r.ang) * rr) + Y * (r.u * H * grow)
			end
			r.part.CFrame = CFrame.new(r.pos) * CFrame.fromAxisAngle(r.axis, age * 7 + i)
			r.part.Transparency = math.max(1 - grow * 1.5, 0) + s * s
			if r.part.Transparency > 1 then
				r.part.Transparency = 1
			end
		end

		-- la base solleva polvere e manda onde rasoterra
		if not cut then
			dustT = dustT + dt
			ringT = ringT + dt
			if dustT > 0.13 then
				dustT = 0
				local ang = rng:NextNumber(0, 2 * pi)
				Vfx.dust(ctx, base + X * (cos(ang) * 4.5) + Z * (sin(ang) * 4.5), 3, 1.3, MIST)
			end
			if ringT > 0.34 then
				ringT = 0
				K.flatRing(ctx, base, 3, 14, 0.5, p.Hot, 0.45)
			end
		end
	end)
	st.cyclone = { handle = handle, all = all }
end

---------------------------------------------------------------------
-- LA X DI VENTO che vola dall'attaccante al terreno.
-- Segue il tempo della coreografia (ctx.ct): si ferma durante gli impact frame.
---------------------------------------------------------------------
local WAVE_SEGS = 7
local function endWave(ctx)
	local w = ctx.state.wave
	if not w then
		return
	end
	ctx.state.wave = nil
	w.handle.stop = true
	for i = 1, #w.bars do
		w.bars[i].part:Destroy()
	end
	-- le scie restano un attimo e poi si assottigliano
	local tails = w.tails
	local sizes = {}
	for i = 1, #tails do
		sizes[i] = tails[i].Size
	end
	ctx.animate(0.4, function(a)
		for i = 1, #tails do
			tails[i].Size = Vector3.new(math.max(sizes[i].X * (1 - a), 0.02), math.max(sizes[i].Y * (1 - a), 0.02), sizes[i].Z)
			tails[i].Transparency = 0.45 + 0.55 * a
		end
	end, function()
		for i = 1, #tails do
			tails[i]:Destroy()
		end
	end)
end

local function startWave(ctx)
	local st = ctx.state
	if st.wave then
		return
	end
	local move = ctx.move
	local B = move.Beats
	local p = ctx.palette
	local scar = move.ScarPoint
	local p1 = ctx.point(scar[1], 0.6, scar[3])
	local p0 = ctx.rigA.center()
	local dir = (p1 - p0).Unit
	p0 = p0 + dir * 2.4
	local t0 = B.xThrow
	local t1 = B.xLand

	-- base ortonormale con -Z lungo la traiettoria
	local X = K.dir(ctx, 1, 0, 0)
	local vx = X - dir * X:Dot(dir)
	if vx.Magnitude < 0.05 then
		vx = K.dir(ctx, 0, 0, 1)
	end
	vx = vx.Unit
	local vy = (dir * -1):Cross(vx)
	local rot = CFrame.fromMatrix(Vector3.new(0, 0, 0), vx, vy)

	local bars = {}
	local defs = {
		{ color = p.Edge, thick = 0.18, depth = 2.4, long = 1.0, tr = 0.3 },
		{ color = p.Core, thick = 0.26, depth = 1.0, long = 0.94, tr = 0 },
	}
	for k = -1, 1, 2 do
		for d = 1, #defs do
			for j = 1, WAVE_SEGS do
				bars[#bars + 1] = {
					part = Fx.part(ctx.folder, "Block", Vector3.new(0.1, 0.1, 0.1), CFrame.new(p0), defs[d].color, NEON, defs[d].tr),
					k = k, def = defs[d], j = j,
				}
			end
		end
	end
	local tails = {}
	local tailStart = {}
	for i = 1, 4 do
		tails[i] = Fx.part(ctx.folder, "Block", Vector3.new(0.2, 0.2, 0.1), CFrame.new(p0), p.Hot, NEON, 1)
	end

	local nextRing = 0.22
	local handle
	handle = ctx.loop(function()
		local u = Fx.clamp01((ctx.ct - t0) / (t1 - t0))
		if u >= 1 then
			endWave(ctx)
			return
		end
		local pos = p0 + (p1 - p0) * u
		local L = 5.5 + 12 * u
		local cf = CFrame.new(pos) * rot
		for i = 1, #bars do
			local b = bars[i]
			local f = (b.j - 0.5) / WAVE_SEGS * 2 - 1 -- -1 .. 1 lungo la lama
			local taper = math.max(1 - f * f, 0) ^ 0.6
			local len = L * b.def.long
			local segLen = len / WAVE_SEGS
			-- le punte restano indietro: la X e' una coppia di mezzelune
			local seg = cf * CFrame.Angles(0, 0, rad(45 * b.k)) * CFrame.new(f * len / 2, 0, 2.4 * f * f)
			b.part.Size = Vector3.new(segLen * 1.12, b.def.thick, math.max(b.def.depth * taper, 0.08))
			b.part.CFrame = seg
		end
		-- scie dalle quattro punte
		local n = 0
		for k = -1, 1, 2 do
			for e = -1, 1, 2 do
				n = n + 1
				local tip = (cf * CFrame.Angles(0, 0, rad(45 * k)) * CFrame.new(e * L / 2, 0, 2.4)).Position
				if not tailStart[n] then
					tailStart[n] = tip
				end
				local from = tailStart[n]
				local dist = (tip - from).Magnitude
				if dist > 0.2 then
					tails[n].Size = Vector3.new(0.22, 0.22, dist)
					tails[n].CFrame = CFrame.lookAt((from + tip) / 2, tip)
					tails[n].Transparency = 0.45
				end
			end
		end
		-- anelli d'aria lasciati lungo la corsa
		if u >= nextRing then
			nextRing = nextRing + 0.24
			Vfx.ring(ctx, { cf = cf * CFrame.Angles(pi / 2, 0, 0), r0 = 1.5, r1 = 10, dur = 0.4, color = p.Hot, thickness = 0.6 })
		end
	end)
	st.wave = { handle = handle, bars = bars, tails = tails }
end

---------------------------------------------------------------------
-- LA CICATRICE: una X incisa nel terreno. Resta fino a fine scena.
---------------------------------------------------------------------
local SCAR_ARMS = { { 0.74, -0.67 }, { -0.74, -0.67 } }
local SCAR_HALF = 14

local function scar(ctx)
	local move = ctx.move
	local p = ctx.palette
	local sp = move.ScarPoint
	local centre = ctx.point(sp[1], 0, sp[3])
	local Y = K.dir(ctx, 0, 1, 0)
	local dark = ctx.ground.color:Lerp(Color3.new(0, 0, 0), 0.72)

	for i = 1, #SCAR_ARMS do
		local d = K.dir(ctx, SCAR_ARMS[i][1], 0, SCAR_ARMS[i][2]).Unit
		local cf = CFrame.lookAt(centre + Y * 0.07, centre + Y * 0.07 + d)
		local trench = Fx.part(ctx.folder, "Block", Vector3.new(2.6, 0.14, 0.2), cf, dark, Enum.Material.Slate, 0)
		local core = Fx.part(ctx.folder, "Block", Vector3.new(1.2, 0.2, 0.2), cf, p.Hot, NEON, 0)
		local edge = Fx.part(ctx.folder, "Block", Vector3.new(2.0, 0.16, 0.2), cf, p.Edge, NEON, 0.35)
		-- si apre dal centro verso fuori, poi la luce si spegne piano e resta il solco
		ctx.animate(5.5, function(a)
			local t = a * 5.5
			local g = quartOut(Fx.clamp01(t / 0.1))
			local len = math.max(SCAR_HALF * 2 * g, 0.2)
			local cool = Fx.clamp01((t - 0.6) / 3.6)
			trench.Size = Vector3.new(2.6, 0.14, len)
			core.Size = Vector3.new(math.max(1.2 * (1 - cool * 0.7), 0.05), 0.2, len * 0.98)
			core.Transparency = cool * 0.55
			edge.Size = Vector3.new(math.max(2.0 * (1 - cool), 0.05), 0.16, len)
			edge.Transparency = 0.35 + 0.65 * cool
		end, function()
			trench:Destroy()
			core:Destroy()
			edge:Destroy()
		end)
		Vfx.line(ctx, {
			p0 = centre - d * (SCAR_HALF + 3) + Y * 0.5, p1 = centre + d * (SCAR_HALF + 3) + Y * 0.5,
			width = 5, color = p.Edge, grow = 0.06, hold = 0.3, dur = 0.95,
		})
		-- i quattro bracci: lastre sollevate, polvere e vento che esce dal taglio
		for sgn = -1, 1, 2 do
			local arm = d * sgn
			Vfx.spikes(ctx, {
				pos = centre + arm * 2.4, line = arm * (SCAR_HALF - 3.4), count = 6, radius = 1.9,
				height = { 0.5, 1.5 }, width = 1.5, lean = 40, shape = "Wedge",
				color = ctx.ground.color, material = ctx.ground.material,
				rise = 0.1, hold = 5, fall = 0.4, stagger = 0.025,
			})
			for step = 1, 4 do
				ctx.after(step * 0.035, function()
					local at = centre + arm * (step * 3.4)
					Vfx.dust(ctx, at + Y * 0.3, 3, 1.1, MIST)
					Vfx.debris(ctx, { pos = at + Y * 0.1, count = 3, power = 26 + step * 3, scale = 0.7, color = ctx.ground.color, material = ctx.ground.material, dur = 1.2 })
					streaks(ctx, {
						pos = at + Y * 0.6, dir = Y, count = 5, box = { 1.2, 0.5, 1.2 },
						len = { 2.5, 6 }, speed = { 36, 60 }, life = 0.34, span = 0.22, width = 0.12,
					})
				end)
			end
		end
	end
	Vfx.cracks(ctx, { pos = centre, count = 9, reach = { 7, 13 }, color = p.Hot, width = 0.3, dur = 1.7 })
end

---------------------------------------------------------------------
-- EVENTI
---------------------------------------------------------------------

-- 0.02  il vento si alza attorno all'attaccante
function Scene.windRise(ctx)
	local p = ctx.palette
	startWind(ctx)
	ctx.grade(FRESH, 0.8)
	local feet = K.feetOf(ctx, ctx.rigA)
	streaks(ctx, {
		pos = ctx.rigA.center() + K.dir(ctx, 0, 0.5, 5), dir = K.dir(ctx, -0.25, 0.02, -1),
		count = 14, box = { 5, 3, 3 }, len = { 3, 7 }, speed = { 30, 50 }, life = 0.45, span = 0.5,
	})
	swirl(ctx, { pos = feet, count = 4, r = { 1.6, 3.2 }, y = { 0.2, 1.4 }, arc = { 60, 120 }, spin = 7, rise = 2.2, grow = 1.5, dur = 0.7, width = 0.28 })
	Vfx.dust(ctx, feet, 6, 0.8, MIST)
	leaves(ctx, feet + K.dir(ctx, 1.5, 0.4, 2.5), 7, { dir = K.dir(ctx, -0.3, 0.3, -1), cone = 0.5, power = 12, up = 5, gravity = 5, dur = 1.5 })
	ctx.sound("Lunge", 0.4, 0.55)
	Vfx.light(ctx, ctx.rigA.center(), p.Edge, 2.5, 20, 0.8)
end

-- 0.30  una folata attraversa il campo (ev.z = dove, ev.power)
function Scene.windGust(ctx, ev)
	local power = ev.power or 1
	local at = ctx.point(0, 2.2, (ev.z or 12) + 5)
	streaks(ctx, {
		pos = at, dir = K.dir(ctx, -0.15, 0, -1), count = math.floor(22 * power), box = { 7, 2.4, 3 },
		len = { 4, 9 }, speed = { 50, 80 }, life = 0.34, span = 0.3, width = 0.1,
	})
	local feet = K.feetOf(ctx, ctx.rigA)
	Vfx.dust(ctx, feet + K.dir(ctx, 0, 0, 1.5), 8, 1.1 * power, MIST)
	leaves(ctx, feet + K.dir(ctx, 0, 0.5, 3), 10, { dir = K.dir(ctx, -0.2, 0.25, -1), cone = 0.45, power = 26 * power, up = 6, gravity = 6, dur = 1.4 })
	ctx.shake(0.12 * power)
	ctx.sound("Lunge", 0.5, 0.72)
end

-- 0.59  avambracci incrociati: l'aria converge sul petto
function Scene.crossCharge(ctx)
	local p = ctx.palette
	local feet = K.feetOf(ctx, ctx.rigA)
	Vfx.converge(ctx, {
		getPos = function()
			return ctx.rigA.center() + K.dir(ctx, 0, 0.4, -0.6)
		end,
		radius = 9, count = 26, dur = 0.27, flatten = true,
	})
	K.flatRing(ctx, feet, 8, 1.2, 0.27, p.Hot, 0.4)
	swirl(ctx, {
		getPos = function()
			return K.feetOf(ctx, ctx.rigA)
		end,
		count = 5, r = { 2.4, 4.2 }, y = { 0.6, 4.2 }, arc = { 70, 130 }, spin = 15, grow = -6, dur = 0.28, width = 0.3,
	})
	Vfx.dust(ctx, feet, 5, 0.7, MIST)
	ctx.sound("Lunge", 0.45, 1.25)
end

-- 0.87  le braccia si aprono: le due sciabole compaiono in uno scoppio d'aria
function Scene.bladesOut(ctx)
	local p = ctx.palette
	local c = ctx.rigA.center()
	local feet = K.feetOf(ctx, ctx.rigA)
	local base = stageCF(ctx, c + K.dir(ctx, 0, 0.3, 0))
	-- due mezzelune che partono dalle mani, una per lato
	Vfx.crescent(ctx, { cf = base * CFrame.Angles(0, rad(-90), 0) * CFrame.Angles(0, 0, rad(-14)), arc = 150, r0 = 1.6, r1 = 6.5, width = 1.5, dur = 0.34, color = p.Edge })
	Vfx.crescent(ctx, { cf = base * CFrame.Angles(0, rad(90), 0) * CFrame.Angles(0, 0, rad(14)), arc = 150, r0 = 1.6, r1 = 6.5, width = 1.5, dur = 0.34, color = p.Hot })
	K.flatRing(ctx, feet, 1.5, 12, 0.5, p.Core, 0.6)
	K.flatRing(ctx, feet, 1, 7, 0.4, p.Edge, 0.4)
	radial(ctx, { pos = feet, count = 18, r0 = 1.5, r1 = 12, dur = 0.42, y = { 0.2, 3.6 } })
	leaves(ctx, c, 18, { power = 30, up = 10, gravity = 12, dur = 1.2 })
	Vfx.sparks(ctx, K.swordMid(ctx, 1), nil, 18, p.Hot)
	Vfx.sparks(ctx, K.swordMid(ctx, 2), nil, 18, p.Hot)
	Vfx.flash(ctx, c, 5, p.Core)
	Vfx.dust(ctx, feet, 10, 1.2, MIST)
	Vfx.light(ctx, c, p.Edge, 7, 30, 0.45)
	ctx.shake(0.32)
	ctx.sound("Slash", 0.6, 1.5)
	ctx.screenFlash("hot", 0.22, 0.14)
end

-- 1.20  le lame girano in presa rovescia: due piccoli vortici ai polsi
function Scene.twirl(ctx)
	local p = ctx.palette
	for which = 1, 2 do
		local mid = K.swordMid(ctx, which)
		local side = 1
		if which == 2 then
			side = -1
		end
		Vfx.crescent(ctx, {
			cf = stageCF(ctx, mid) * CFrame.Angles(0, 0, rad(90)) * CFrame.Angles(0, rad(60 * side), 0),
			arc = 300, r0 = 1.2, r1 = 2.8, width = 0.7, dur = 0.26, color = (which == 1) and p.Edge or p.Hot,
		})
	end
	swirl(ctx, {
		getPos = function()
			return K.feetOf(ctx, ctx.rigA)
		end,
		count = 3, r = { 2, 3 }, y = { 1.5, 4 }, arc = { 80, 120 }, spin = 16, dur = 0.3, width = 0.25,
	})
	ctx.sound("Lunge", 0.4, 1.9)
end

-- 1.38 / 6.40  bagliore su tutte e due le lame
function Scene.twinGlint(ctx, ev)
	local p = ctx.palette
	local size = ev.size or 5
	Vfx.glint(ctx, K.swordMid(ctx, 1), size, 0.26, p.Core)
	ctx.sound("Lunge", 0.5, 1.8)
	ctx.after(0.06, function()
		Vfx.glint(ctx, K.swordMid(ctx, 2), size, 0.26, p.Hot)
		ctx.sound("Lunge", 0.45, 2.1)
	end)
end

-- 1.58  si carica per lo scatto
function Scene.sprintSet(ctx)
	local p = ctx.palette
	local feet = K.feetOf(ctx, ctx.rigA)
	K.flatRing(ctx, feet, 6, 1, 0.14, p.Hot, 0.35)
	Vfx.dust(ctx, feet + K.dir(ctx, 0, 0, 0.8), 6, 0.8, MIST)
	streaks(ctx, {
		pos = ctx.rigA.center() + K.dir(ctx, 0, -1, -5), dir = K.dir(ctx, 0, 0, 1), count = 8, box = { 3, 1.6, 1.5 },
		len = { 2, 4 }, speed = { 30, 44 }, life = 0.14, span = 0.04,
	})
	ctx.state.windPower = 1
end

-- 1.72  scatto: una scia rasoterra da qui al bersaglio
function Scene.sprintGo(ctx)
	local p = ctx.palette
	local z0 = ctx.move.StartZ
	local start = ctx.point(0, 0.15, z0)
	K.flatRing(ctx, start, 1, 10, 0.4, p.Core, 0.6)
	Vfx.shock(ctx, ctx.frame(0, 2.6, z0 - 0.5) * CFrame.Angles(pi / 2, 0, 0), 15, p.Hot)
	Vfx.dust(ctx, start, 18, 1.5, MIST)
	Vfx.debris(ctx, { pos = start, count = 7, power = 22, scale = 0.6, color = ctx.ground.color, material = ctx.ground.material, dur = 1.1 })
	streaks(ctx, {
		pos = ctx.point(0, 2.4, z0 - 2), dir = K.dir(ctx, 0, 0, -1), count = 22, box = { 3.2, 2.2, 2 },
		len = { 5, 11 }, speed = { 70, 110 }, life = 0.24, span = 0.26, width = 0.11,
	})
	-- due binari di luce sul terreno
	Vfx.line(ctx, { p0 = ctx.point(0.9, 0.2, z0 - 0.5), p1 = ctx.point(0.7, 0.2, 3.2), width = 0.5, color = p.Edge, grow = 0.3, hold = 0.12, dur = 0.7 })
	Vfx.line(ctx, { p0 = ctx.point(-0.9, 0.2, z0 - 0.5), p1 = ctx.point(-0.7, 0.2, 3.2), width = 0.5, color = p.Hot, grow = 0.3, hold = 0.12, dur = 0.7 })
	for i = 1, 5 do
		ctx.after(0.05 + i * 0.055, function()
			local at = ctx.point(0, 0.2, z0 - i * 2.1)
			Vfx.dust(ctx, at, 4, 1.0, MIST)
			leaves(ctx, at, 4, { power = 14, up = 9, dur = 1.0 })
		end)
	end
	ctx.shake(0.36)
	ctx.sound("Lunge", 0.9, 1.0)
end

-- 2.14 .. 2.80  sei tagli alternati, destra e sinistra (ev.index)
local COMBO_ROLL = { 10, 170, 48, 132, -68, 0 }
function Scene.comboCut(ctx, ev)
	local p = ctx.palette
	local i = ev.index or 1
	local target = ctx.rigT.center()
	local a = ctx.rigA.center()
	local from = Vector3.new(a.X, target.Y, a.Z)
	local color = p.Edge
	if i % 2 == 0 then
		color = p.Hot
	end
	local cf = slashCF(from, target, COMBO_ROLL[i] or 0)
	-- direzione in cui il taglio attraversa il bersaglio
	local sweep = (cf * CFrame.Angles(0, rad(-90), 0)).LookVector
	if i == 6 then
		-- l'ultimo e' doppio: le due lame in parallelo, da sinistra a destra
		K.hit(ctx, { cf = cf * CFrame.new(0, 0.5, 0), arc = 190, r0 = 2.2, r1 = 6.6, width = 2.2, dur = 0.3, color = p.Edge, sparks = 36, sparkDir = sweep, flash = 7, shake = 0.55, pitch = 1.05, volume = 0.9 })
		Vfx.crescent(ctx, { cf = cf * CFrame.new(0, -0.5, 0), arc = 190, r0 = 2.2, r1 = 6.2, width = 1.8, dur = 0.3, color = p.Hot })
		K.flatRing(ctx, K.feetOf(ctx, ctx.rigT), 1, 8, 0.36, p.Core, 0.5)
		Vfx.dust(ctx, K.feetOf(ctx, ctx.rigT), 8, 1.1, MIST)
		leaves(ctx, target, 12, { dir = sweep, cone = 0.6, power = 34, dur = 1.1 })
	else
		K.hit(ctx, { cf = cf, arc = 170, r0 = 2.2, r1 = 5.8, width = 1.7, dur = 0.24, color = color, sparks = 20, sparkDir = sweep, flash = 4.5, shake = 0.24 + i * 0.03, pitch = 1.25 + i * 0.07, volume = 0.7 })
		leaves(ctx, target, 5, { dir = sweep, cone = 0.5, power = 26, dur = 0.9 })
	end
	streaks(ctx, {
		pos = target - sweep * 2.5, dir = sweep, count = 6, box = { 0.8, 0.8, 0.8 },
		len = { 2.5, 5 }, speed = { 60, 90 }, life = 0.16, span = 0.05, width = 0.1,
	})
end

-- 2.96  saltello indietro, le lame salgono sopra le spalle opposte
function Scene.crossWind(ctx)
	local p = ctx.palette
	Vfx.converge(ctx, {
		getPos = function()
			return ctx.rigA.center() + K.dir(ctx, 0, 1.2, 0)
		end,
		radius = 7, count = 16, dur = 0.24,
	})
	Vfx.dust(ctx, K.feetOf(ctx, ctx.rigA), 7, 0.9, MIST)
	Vfx.glint(ctx, K.swordTip(ctx, 1), 4, 0.24, p.Core)
	Vfx.glint(ctx, K.swordTip(ctx, 2), 4, 0.24, p.Hot)
	ctx.sound("Lunge", 0.6, 1.4)
end

-- 3.22  TAGLIO A CROCE: le due lame scendono incrociandosi sul bersaglio
function Scene.crossCut(ctx)
	local p = ctx.palette
	local target = ctx.rigT.center()
	local a = ctx.rigA.center()
	local from = Vector3.new(a.X, target.Y, a.Z)
	local back = K.dir(ctx, 0, 0, -1)
	Vfx.crescent(ctx, { cf = slashCF(from, target, 42), arc = 190, r0 = 2.6, r1 = 8.2, width = 2.6, dur = 0.42, color = p.Edge })
	Vfx.crescent(ctx, { cf = slashCF(from, target, 138), arc = 190, r0 = 2.6, r1 = 8.2, width = 2.6, dur = 0.42, color = p.Hot })
	-- le due linee della X, nel piano che guarda la camera di lato e di fronte
	Vfx.line(ctx, { p0 = target + K.dir(ctx, -5.5, 5, 0), p1 = target + K.dir(ctx, 5.5, -3.2, 0), width = 1.5, color = p.Edge, grow = 0.04, hold = 0.14, dur = 0.5 })
	Vfx.line(ctx, { p0 = target + K.dir(ctx, 5.5, 5, 0), p1 = target + K.dir(ctx, -5.5, -3.2, 0), width = 1.5, color = p.Hot, grow = 0.04, hold = 0.14, dur = 0.5 })
	-- la X continua oltre il bersaglio: due solchi di vento divergenti a terra
	local feet = K.feetOf(ctx, ctx.rigT)
	Vfx.line(ctx, { p0 = feet, p1 = feet + K.dir(ctx, 6, 0, -13), width = 0.9, color = p.Core, grow = 0.12, hold = 0.1, dur = 0.6 })
	Vfx.line(ctx, { p0 = feet, p1 = feet + K.dir(ctx, -6, 0, -13), width = 0.9, color = p.Core, grow = 0.12, hold = 0.1, dur = 0.6 })
	streaks(ctx, {
		pos = target + back * 2, dir = back, count = 24, box = { 3.5, 2.6, 1.5 },
		len = { 4, 9 }, speed = { 60, 100 }, life = 0.26, span = 0.16, width = 0.12,
	})
	Vfx.shock(ctx, CFrame.new(target) * ctx.stage.Rotation * CFrame.Angles(pi / 2, 0, 0), 22, p.Core)
	Vfx.sparks(ctx, target, back, 44, p.Hot)
	Vfx.flash(ctx, target, 9, p.Core)
	Vfx.light(ctx, target, p.Edge, 10, 34, 0.4)
	Vfx.dust(ctx, feet + back * 2, 12, 1.4, MIST)
	Vfx.debris(ctx, { pos = feet + back * 2.5, count = 9, power = 30, scale = 0.7, color = ctx.ground.color, material = ctx.ground.material, dur = 1.3 })
	leaves(ctx, target, 20, { dir = back, cone = 0.7, power = 40, dur = 1.2 })
	ctx.shake(0.8)
	ctx.sound("Slash", 1, 0.9)
	ctx.sound("Boom", 0.5, 1.5)
	flashAfter(ctx, 16, "edge", 0.26, 0.16)
end

-- 3.48  si abbassa a braccia larghe: parte la trottola
function Scene.topStart(ctx)
	local p = ctx.palette
	local feet = K.feetOf(ctx, ctx.rigA)
	K.flatRing(ctx, feet, 9, 2, 0.16, p.Hot, 0.4)
	Vfx.dust(ctx, feet, 8, 1.0, MIST)
	startDisc(ctx)
	ctx.state.windPower = 1.4
	ctx.sound("Lunge", 0.7, 0.8)
end

-- 3.66 .. 4.62  un fendente piatto a ogni mezzo giro (ev.index)
function Scene.topSlash(ctx, ev)
	local p = ctx.palette
	local i = ev.index or 1
	local c = ctx.rigA.center()
	local y = (K.swordTip(ctx, 1).Y + K.swordTip(ctx, 2).Y) / 2
	local at = Vector3.new(c.X, y, c.Z)
	local color = p.Edge
	if i % 2 == 0 then
		color = p.Hot
	end
	local tilt = 7
	if i % 2 == 0 then
		tilt = -7
	end
	Vfx.crescent(ctx, {
		cf = stageCF(ctx, at) * CFrame.Angles(0, rad(i * 97), 0) * CFrame.Angles(0, 0, rad(tilt)),
		arc = 215, r0 = 3.6, r1 = 6.2 + i * 0.22, width = 1.5, dur = 0.24, color = color,
	})
	local feet = K.feetOf(ctx, ctx.rigA)
	K.flatRing(ctx, feet, 2, 7 + i * 0.3, 0.3, p.Core, 0.3)
	swirl(ctx, { pos = feet, count = 2, r = { 4.5, 7 }, y = { 0.4, 3.2 }, arc = { 50, 90 }, spin = -13, grow = 5, dur = 0.3, width = 0.25 })
	if i % 2 == 1 then
		Vfx.dust(ctx, feet, 4, 0.9, MIST)
		leaves(ctx, at, 3, { power = 24, up = 6, dur = 0.9 })
	end
	ctx.shake(0.1)
	ctx.sound("Slash", 0.42, 1.5 + i * 0.05)
end

-- 3.88 .. 4.44  la trottola macina il bersaglio (ev.index)
function Scene.grindHit(ctx, ev)
	local p = ctx.palette
	local i = ev.index or 1
	local target = ctx.rigT.center()
	local a = ctx.rigA.center()
	local side = 1
	if i % 2 == 0 then
		side = -1
	end
	local sweep = K.dir(ctx, side, 0.25, -0.3)
	local color = p.Hot
	if i % 2 == 0 then
		color = p.Edge
	end
	K.hit(ctx, {
		cf = slashCF(Vector3.new(a.X, target.Y, a.Z), target, 8 * side), arc = 200, r0 = 3, r1 = 6.4, width = 1.8, dur = 0.24,
		color = color, sparks = 24, sparkDir = sweep, flash = 5, shake = 0.3 + i * 0.04, pitch = 1.1 + i * 0.1, volume = 0.75,
	})
	leaves(ctx, target, 5, { dir = sweep, cone = 0.6, power = 30, dur = 0.9 })
	if i == 5 then
		K.flatRing(ctx, K.feetOf(ctx, ctx.rigT), 1, 9, 0.36, p.Core, 0.5)
		Vfx.dust(ctx, K.feetOf(ctx, ctx.rigT), 8, 1.2, MIST)
	end
end

-- 4.70  IL CICLONE si alza e porta via il bersaglio
function Scene.cycloneRise(ctx)
	local p = ctx.palette
	local eye = ctx.move.CyclonePoint
	local base = ctx.point(eye[1], 0.15, eye[3])
	stopDisc(ctx)
	startCyclone(ctx)
	K.flatRing(ctx, base, 2, 18, 0.55, p.Core, 0.9)
	K.flatRing(ctx, base, 1, 11, 0.45, p.Edge, 0.6)
	radial(ctx, { pos = base, count = 22, r0 = 2, r1 = 17, dur = 0.5, y = { 0.2, 2.4 }, len = { 3, 7 } })
	Vfx.dust(ctx, base, 22, 1.9, MIST)
	Vfx.debris(ctx, { pos = base, count = 16, power = 34, scale = 0.8, color = ctx.ground.color, material = ctx.ground.material, dur = 1.5 })
	Vfx.cracks(ctx, { pos = base, count = 8, reach = { 6, 11 }, color = p.Hot, width = 0.28, dur = 1.3 })
	leaves(ctx, base + K.dir(ctx, 0, 1, 0), 26, { power = 26, up = 34, gravity = 5, flutter = 9, spread = 4, dur = 1.5 })
	Vfx.light(ctx, base + K.dir(ctx, 0, 4, 0), p.Edge, 10, 46, 0.6)
	ctx.grade(STORM, 0.3)
	ctx.state.windPower = 2.2
	ctx.shake(0.9)
	ctx.sound("Boom", 0.9, 0.8)
	ctx.sound("Lunge", 0.9, 0.6)
	flashAfter(ctx, 10, "hot", 0.22, 0.16)
end

-- 4.95  il ciclone risucchia aria e foglie da tutto il campo
function Scene.cycloneWind(ctx)
	local p = ctx.palette
	local eye = ctx.move.CyclonePoint
	local base = ctx.point(eye[1], 0.15, eye[3])
	radial(ctx, { pos = base, count = 26, r0 = 4, r1 = 22, dur = 0.5, y = { 0.2, 3 }, len = { 3, 7 }, inward = true })
	K.flatRing(ctx, base, 20, 4, 0.5, p.Hot, 0.5)
	for i = 1, 4 do
		local ang = i * pi / 2 + 0.6
		leaves(ctx, base + K.dir(ctx, cos(ang) * 7, 0.6, sin(ang) * 7), 8, { dir = K.dir(ctx, -sin(ang), 0.4, cos(ang)), cone = 0.4, power = 26, up = 30, gravity = 3, flutter = 10, dur = 1.3 })
	end
	ctx.shake(0.4)
	ctx.sound("Lunge", 0.8, 0.5)
end

-- 5.16  si raccoglie nell'occhio del ciclone
function Scene.jumpSet(ctx)
	local p = ctx.palette
	local feet = K.feetOf(ctx, ctx.rigA)
	K.flatRing(ctx, feet, 5, 1, 0.14, p.Core, 0.4)
	Vfx.dust(ctx, feet, 6, 0.9, MIST)
	ctx.sound("Lunge", 0.5, 1.2)
end

-- 5.30  salto dentro l'occhio: una lancia d'aria fino in cima
function Scene.eyeJump(ctx)
	local p = ctx.palette
	local eye = ctx.move.CyclonePoint
	local base = ctx.point(eye[1], 0.15, eye[3])
	local Y = K.dir(ctx, 0, 1, 0)
	K.flatRing(ctx, base, 1, 10, 0.4, p.Core, 0.7)
	Vfx.shock(ctx, CFrame.new(base + Y * 0.3) * ctx.stage.Rotation, 18, p.Hot)
	Vfx.dust(ctx, base, 14, 1.4, MIST)
	Vfx.debris(ctx, { pos = base, count = 7, power = 26, scale = 0.6, color = ctx.ground.color, material = ctx.ground.material, dur = 1.1 })
	Vfx.line(ctx, { p0 = base, p1 = base + Y * 21, width = 1.4, color = p.Hot, grow = 0.26, hold = 0.06, dur = 0.6 })
	streaks(ctx, {
		pos = base + Y * 3, dir = Y, count = 18, box = { 1.8, 2, 1.8 },
		len = { 4, 9 }, speed = { 50, 80 }, life = 0.3, span = 0.3, width = 0.12,
	})
	ctx.shake(0.5)
	ctx.sound("Lunge", 1, 0.9)
end

-- 5.95  LA FORBICE: le due lame si chiudono sul bersaglio e tagliano il ciclone in due
function Scene.shearCut(ctx)
	local p = ctx.palette
	local target = ctx.rigT.center()
	local a = ctx.rigA.center()
	local from = Vector3.new(a.X, target.Y, a.Z)
	ctx.state.cycloneCut = true
	-- due archi che si chiudono da sinistra e da destra
	Vfx.crescent(ctx, { cf = slashCF(from, target, 7, 46), arc = 150, r0 = 3, r1 = 9.5, width = 2.6, dur = 0.42, color = p.Edge })
	Vfx.crescent(ctx, { cf = slashCF(from, target, -7, -46), arc = 150, r0 = 3, r1 = 9.5, width = 2.6, dur = 0.42, color = p.Hot })
	-- le due lame della forbice continuano fino al bordo del ciclone
	Vfx.line(ctx, { p0 = target + K.dir(ctx, -13, 0.3, 4), p1 = target + K.dir(ctx, 13, -0.3, -4), width = 1.4, color = p.Core, grow = 0.04, hold = 0.16, dur = 0.55 })
	Vfx.line(ctx, { p0 = target + K.dir(ctx, 13, 0.3, 4), p1 = target + K.dir(ctx, -13, -0.3, -4), width = 1.4, color = p.Core, grow = 0.04, hold = 0.16, dur = 0.55 })
	-- l'onda del taglio, piatta, a quell'altezza
	local flat = CFrame.new(target) * ctx.stage.Rotation
	Vfx.ring(ctx, { cf = flat, r0 = 2, r1 = 26, dur = 0.6, color = p.Core, thickness = 1.1 })
	Vfx.ring(ctx, { cf = flat, r0 = 1, r1 = 15, dur = 0.5, color = p.Edge, thickness = 0.7 })
	Vfx.shock(ctx, flat, 34, p.Hot)
	radial(ctx, { pos = target - K.dir(ctx, 0, 0.6, 0), count = 22, r0 = 2, r1 = 20, dur = 0.45, y = { 0, 1.2 }, len = { 4, 8 } })
	Vfx.sparks(ctx, target, nil, 54, p.Hot)
	Vfx.flash(ctx, target, 10, p.Core)
	Vfx.light(ctx, target, p.Edge, 12, 44, 0.5)
	leaves(ctx, target, 30, { power = 40, up = 6, gravity = 10, flutter = 8, dur = 1.5 })
	ctx.grade(FRESH, 0.4)
	ctx.state.windPower = 1.2
	ctx.shake(0.95)
	ctx.sound("Slash", 1, 0.8)
	ctx.sound("Boom", 0.7, 1.2)
	flashAfter(ctx, 18, "core", 0.32, 0.18)
end

-- 6.12  sospeso in cima, lame incrociate dietro la testa: l'aria si raccoglie
function Scene.xCharge(ctx)
	local p = ctx.palette
	local function chest()
		return ctx.rigA.center() + K.dir(ctx, 0, 0.8, 0.4)
	end
	Vfx.converge(ctx, { getPos = chest, radius = 13, count = 32, dur = 0.4 })
	swirl(ctx, {
		getPos = function()
			return ctx.rigA.center() - K.dir(ctx, 0, 3, 0)
		end,
		count = 6, r = { 5, 8 }, y = { 0.5, 6.5 }, arc = { 80, 150 }, spin = 14, grow = -9, dur = 0.42, width = 0.36,
	})
	Vfx.light(ctx, chest(), p.Edge, 8, 36, 0.45)
	ctx.sound("Lunge", 0.7, 0.62)
end

-- 6.55  scaglia la X
function Scene.xThrow(ctx)
	local p = ctx.palette
	local c = ctx.rigA.center()
	local sp = ctx.move.ScarPoint
	local to = ctx.point(sp[1], 0.6, sp[3])
	local dir = (to - c).Unit
	startWave(ctx)
	local face = CFrame.lookAt(c + dir * 2, c + dir * 3, K.dir(ctx, 1, 0, 0))
	Vfx.shock(ctx, face * CFrame.Angles(-pi / 2, 0, 0), 20, p.Core)
	Vfx.ring(ctx, { cf = face * CFrame.Angles(pi / 2, 0, 0), r0 = 1, r1 = 9, dur = 0.4, color = p.Core, thickness = 0.7 })
	Vfx.sparks(ctx, c + dir * 2, dir, 34, p.Hot)
	Vfx.flash(ctx, c + dir * 2, 8, p.Core)
	Vfx.light(ctx, c, p.Edge, 9, 40, 0.4)
	streaks(ctx, {
		pos = c + dir * 4, dir = dir, count = 14, box = { 2.4, 2.4, 2.4 },
		len = { 4, 9 }, speed = { 90, 130 }, life = 0.2, span = 0.1, width = 0.12,
	})
	ctx.shake(0.6)
	ctx.sound("Slash", 1, 0.7)
	ctx.sound("Lunge", 0.8, 1.4)
end

-- 6.67  la X prende il bersaglio a mezz'aria
function Scene.xPass(ctx)
	local p = ctx.palette
	local target = ctx.rigT.center()
	local sp = ctx.move.ScarPoint
	local dir = (ctx.point(sp[1], 0.6, sp[3]) - target).Unit
	Vfx.afterimage(ctx, ctx.target, p.Hot, 0.3)
	Vfx.sparks(ctx, target, dir, 40, p.Hot)
	Vfx.flash(ctx, target, 8, p.Core)
	Vfx.light(ctx, target, p.Edge, 9, 34, 0.3)
	leaves(ctx, target, 12, { dir = dir, cone = 0.6, power = 40, dur = 1.0 })
	ctx.shake(0.5)
	ctx.sound("Slash", 0.9, 1.2)
end

-- 6.76  LA X INCIDE IL TERRENO
function Scene.xImpact(ctx)
	local p = ctx.palette
	local sp = ctx.move.ScarPoint
	local centre = ctx.point(sp[1], 0.15, sp[3])
	local Y = K.dir(ctx, 0, 1, 0)
	endWave(ctx)
	scar(ctx)
	K.flatRing(ctx, centre, 2, 28, 0.7, p.Core, 1.2)
	K.flatRing(ctx, centre, 1, 17, 0.55, p.Edge, 0.8)
	Vfx.shock(ctx, CFrame.new(centre + Y * 0.3) * ctx.stage.Rotation, 44, p.Core)
	radial(ctx, { pos = centre, count = 30, r0 = 2, r1 = 26, dur = 0.55, y = { 0.2, 3.5 }, len = { 4, 9 }, width = 0.13 })
	Vfx.sparks(ctx, centre + Y * 0.5, Y, 70, p.Hot)
	Vfx.flash(ctx, centre + Y * 1.5, 15, p.Core)
	Vfx.light(ctx, centre + Y * 3, p.Edge, 14, 60, 0.7)
	Vfx.dust(ctx, centre, 12, 1.6, MIST)
	Vfx.debris(ctx, { pos = centre, count = 20, power = 44, scale = 0.9, color = ctx.ground.color, material = ctx.ground.material, dur = 1.7 })
	leaves(ctx, centre + Y, 40, { power = 44, up = 26, gravity = 12, flutter = 9, spread = 3, dur = 1.8 })
	ctx.state.windPower = 0.8
	ctx.shake(1.4)
	ctx.sound("Boom", 1, 0.75)
	ctx.sound("Slash", 0.9, 0.6)
	flashAfter(ctx, 33, "core", 0.45, 0.25)
end

-- 7.40  atterra davanti alla X
function Scene.landing(ctx)
	local p = ctx.palette
	local feet = K.feetOf(ctx, ctx.rigA)
	K.flatRing(ctx, feet, 1, 9, 0.42, p.Core, 0.6)
	radial(ctx, { pos = feet, count = 14, r0 = 1.5, r1 = 10, dur = 0.4, y = { 0.15, 1.2 } })
	Vfx.dust(ctx, feet, 14, 1.3, MIST)
	Vfx.debris(ctx, { pos = feet, count = 6, power = 20, scale = 0.5, color = ctx.ground.color, material = ctx.ground.material, dur = 1.0 })
	leaves(ctx, feet + K.dir(ctx, 0, 0.5, 0), 8, { power = 20, up = 12, dur = 1.1 })
	ctx.shake(0.45)
	ctx.sound("Boom", 0.5, 1.6)
	ctx.sound("Lunge", 0.5, 1.1)
end

-- 7.95  l'ultimo soffio: il vento passa sulla cicatrice e si calma
function Scene.lastGust(ctx)
	local a = ctx.rigA.center()
	stopWind(ctx)
	streaks(ctx, {
		pos = a + K.dir(ctx, 0, -0.5, 2), dir = K.dir(ctx, -0.1, 0.02, -1), count = 26, box = { 8, 2.6, 3 },
		len = { 4, 9 }, speed = { 40, 66 }, life = 0.5, span = 0.6, width = 0.09,
	})
	leaves(ctx, a + K.dir(ctx, 0, 1, -3), 24, { dir = K.dir(ctx, -0.15, 0.3, -1), cone = 0.6, power = 16, up = 6, gravity = 3.5, flutter = 9, spread = 6, dur = 1.7 })
	Vfx.dust(ctx, K.feetOf(ctx, ctx.rigA) + K.dir(ctx, 0, 0, -3), 6, 1.2, MIST)
	ctx.grade(CLEAR, 0.9)
	ctx.sound("Lunge", 0.45, 0.6)
end

-- 8.34  le lame fanno un giro nei polsi e si fermano dietro le spalle
function Scene.bladeSpin(ctx)
	local p = ctx.palette
	for which = 1, 2 do
		local side = 1
		if which == 2 then
			side = -1
		end
		local handPart = ctx.rigA.rightHand()
		if which == 2 then
			handPart = ctx.rigA.leftHand()
		end
		local hand = K.swordMid(ctx, which)
		if handPart then
			hand = handPart.Position
		end
		Vfx.crescent(ctx, {
			cf = stageCF(ctx, hand) * CFrame.Angles(0, 0, rad(90)) * CFrame.Angles(0, rad(40 * side), 0),
			arc = 320, r0 = 1.6, r1 = 4.2, width = 0.9, dur = 0.34, color = (which == 1) and p.Edge or p.Hot,
		})
	end
	ctx.sound("Lunge", 0.5, 2.0)
	ctx.after(0.34, function()
		Vfx.glint(ctx, K.swordTip(ctx, 1), 5, 0.3, p.Core)
		Vfx.glint(ctx, K.swordTip(ctx, 2), 5, 0.3, p.Hot)
		ctx.sound("Unsheath", 0.45, 1.5)
	end)
end

return Scene
