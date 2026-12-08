--[[
	SCENA: "Drago Ascendente" - cosa succede a ogni evento della mossa.
	Ogni funzione corrisponde a un "name" negli Events di Shared/Moves/Drago.
	(gli eventi comuni a tutte le mosse stanno in Director)

	Qui dentro c'e' anche il DRAGO: una catena di anelli al neon con testa, corna, baffi
	e criniera, che insegue un percorso calcolato dal tempo della coreografia (ctx.ct).
	I numeri del percorso stanno nella mossa (move.Dragon).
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
local NEON = Enum.Material.Neon
local UP = Vector3.new(0, 1, 0)
local swordMid = K.swordMid
local swordTip = K.swordTip
local feetOf = K.feetOf
local flatRing = K.flatRing

local function smooth(u)
	if u <= 0 then
		return 0
	end
	if u >= 1 then
		return 1
	end
	return u * u * (3 - 2 * u)
end

local function bump(u)
	if u <= -1 or u >= 1 then
		return 0
	end
	local k = 1 - u * u
	return k * k
end

local function mist(ctx, pos, count, scale)
	return Vfx.dust(ctx, pos, count, scale, ctx.palette.Mist)
end

---------------------------------------------------------------------
-- IL DRAGO
-- o.pos (dove nasce), o.segments, o.spacing, o.forward (Vector3 mondo: il "davanti" di riserva
-- quando il corpo e' verticale), o.onSink(pos, indice) quando un anello entra nel terreno
--
-- dragon.follow(pos, dt)   sposta la testa: il corpo la segue lungo la strada gia' fatta
-- dragon.alpha, dragon.jaw (0 chiusa .. 1 spalancata), dragon.sinking
-- dragon.setEyes(true), dragon.headCFrame(), dragon.destroy()
---------------------------------------------------------------------
local HISTORY_STEP = 0.3

local function makeDragon(ctx, o)
	local palette = ctx.palette
	local count = o.segments or 30
	local spacing = o.spacing or 0.6 -- frazione del diametro tra un anello e il successivo
	local s = o.scale or 0.8 -- grandezza della testa
	local jade = palette.Edge
	local scale = palette.Scale or palette.Dark
	local gold = palette.Hot
	local groundY = ctx.groundY
	local folder = Fx.new("Folder", { Name = "Drago" }, ctx.folder)
	local start = CFrame.new(o.pos)
	local NECK = 2.5 * s -- distanza tra la testa e il primo anello

	local dragon = { alpha = 1, jaw = 0, sinking = false, pos = nil, time = 0 }

	local function piece(shape, size, color, transparency)
		local part = Fx.part(folder, shape, size, start, color, NEON, 1)
		return { part = part, base = transparency or 0 }
	end

	local function show(e, cf)
		e.part.CFrame = cf
		e.part.Transparency = 1 - (1 - e.base) * dragon.alpha
	end

	local function hide(e)
		e.part.Transparency = 1
	end

	-- posizione nello spazio della testa, gia' in scala
	local function P(x, y, z)
		return CFrame.new(x * s, y * s, z * s)
	end

	local function V(x, y, z)
		return Vector3.new(x * s, y * s, z * s)
	end

	-- corpo: anelli che si assottigliano verso la coda, a squame alterne, con la cresta d'oro
	local body = {}
	local at = NECK
	for i = 1, count do
		local u = (i - 1) / (count - 1)
		local d = 0.5 + 1.6 * (1 - u) ^ 0.8
		local color = jade
		if i % 2 == 0 then
			color = scale
		end
		local seg = { d = d, at = at, on = false, ball = piece("Ball", Vector3.new(d, d, d), color, 0) }
		if i % 2 == 1 and i < count - 1 then
			seg.fin = piece("Block", Vector3.new(0.14, d * 0.5, d * 0.5), gold, 0)
		end
		body[i] = seg
		at = at + d * spacing
	end
	local length = at
	local tuft = piece("Block", Vector3.new(0.16, 1.0, 1.7), gold, 0)

	-- testa (lo spazio della testa: -Z = davanti, +Y = sopra)
	local head = {}
	local function headPiece(shape, size, color, cf)
		local e = piece(shape, size * s, color, 0)
		head[#head + 1] = { e = e, cf = cf }
		return e
	end
	local skull = headPiece("Block", Vector3.new(2.6, 2.2, 3.4), jade, P(0, 0.2, 0))
	headPiece("Block", Vector3.new(1.9, 1.25, 2.6), jade, P(0, 0.05, -2.8)) -- muso
	headPiece("Block", Vector3.new(2.15, 0.5, 0.7), scale, P(0, 0.75, -3.9)) -- narici
	local eyes = {}
	for side = -1, 1, 2 do
		-- sopracciglia, corna a due punte, occhi, zanne
		headPiece("Block", Vector3.new(0.9, 0.34, 1.7), gold, P(side * 0.98, 1.38, -1.0) * CFrame.Angles(rad(14), 0, rad(side * 16)))
		local horn = P(side * 0.85, 1.3, 1.0) * CFrame.Angles(rad(-32), rad(side * 16), 0)
		headPiece("Block", Vector3.new(0.38, 0.38, 3.8), gold, horn * P(0, 0, 1.9))
		headPiece("Block", Vector3.new(0.26, 0.26, 1.6), gold, horn * P(0, 0, 2.3) * CFrame.Angles(rad(-55), 0, 0) * P(0, 0, 0.8))
		eyes[#eyes + 1] = headPiece("Ball", Vector3.new(0.9, 0.9, 0.9), palette.Dark, P(side * 1.2, 0.72, -1.25))
		headPiece("Block", Vector3.new(0.2, 0.75, 0.2), palette.Core, P(side * 0.72, -0.72, -3.5))
	end
	-- criniera a raggiera dietro la testa
	for i = 0, 6 do
		local a = rad(-30 + i * 40)
		local dir = Vector3.new(cos(a) * 0.55, sin(a) * 0.55, 1)
		local pos = V(cos(a) * 1.25, 0.2 + sin(a) * 1.05, 1.5)
		headPiece("Block", Vector3.new(0.3, 0.3, 2.3), gold, CFrame.lookAt(pos, pos - dir) * P(0, 0, 1.15))
	end
	-- mandibola (ruota attorno al suo perno) con la barba
	local JAW_PIVOT = P(0, -0.85, 0.9)
	local jaw = {
		{ e = piece("Block", Vector3.new(1.8, 0.5, 4.4) * s, scale, 0), cf = P(0, -0.1, -2.5) },
		{ e = piece("Block", Vector3.new(0.5, 1.0, 1.3) * s, gold, 0), cf = P(0, -0.7, -2.0) * CFrame.Angles(rad(20), 0, 0) },
		{ e = piece("Block", Vector3.new(0.18, 0.6, 0.18) * s, palette.Core, 0), cf = P(0.62, 0.45, -4.3) },
		{ e = piece("Block", Vector3.new(0.18, 0.6, 0.18) * s, palette.Core, 0), cf = P(-0.62, 0.45, -4.3) },
	}
	-- baffi: due catene di tre pezzi che ondeggiano
	local WHISKER = 2.1 * s
	local whiskers = {}
	for side = -1, 1, 2 do
		local chain = { side = side }
		for j = 1, 3 do
			chain[j] = piece("Block", Vector3.new(0.16 - j * 0.02, 0.16 - j * 0.02, WHISKER), gold, 0)
		end
		whiskers[#whiskers + 1] = chain
	end

	local light = Fx.new("PointLight", { Color = jade, Brightness = 3, Range = 26, Shadows = false }, skull.part)
	local glitter = Vfx.stream(ctx, skull.part, {
		rate = 28, speed = { 1, 5 }, life = { 0.4, 0.9 }, spread = 180,
		color = jade, color2 = gold, size = { { 0, 0.6 }, { 1, 0 } }, accel = Vector3.new(0, 2, 0),
	})

	-- la strada gia' percorsa dalla testa (il piu' recente per primo)
	local history = {}
	local maxHistory = math.ceil((length + 8) / HISTORY_STEP)
	local headPos = nil
	local headDir = UP

	local function frameOf(pos, dir)
		local up = UP
		if math.abs(dir.Y) > 0.92 then
			up = o.forward
		end
		return CFrame.lookAt(pos, pos + dir, up)
	end

	local function layout()
		local hcf = frameOf(headPos, headDir)
		if headPos.Y < groundY - 1.8 then
			for i = 1, #head do
				hide(head[i].e)
			end
			for i = 1, #jaw do
				hide(jaw[i].e)
			end
			for i = 1, #whiskers do
				for j = 1, 3 do
					hide(whiskers[i][j])
				end
			end
			glitter.Enabled = false
		else
			for i = 1, #head do
				show(head[i].e, hcf * head[i].cf)
			end
			local jcf = hcf * JAW_PIVOT * CFrame.Angles(rad(-34 * dragon.jaw), 0, 0)
			for i = 1, #jaw do
				show(jaw[i].e, jcf * jaw[i].cf)
			end
			for i = 1, #whiskers do
				local chain = whiskers[i]
				local p = V(chain.side * 0.98, 0.0, -3.5)
				for j = 1, 3 do
					local sway = 0.22 * sin(dragon.time * 6 + chain.side + j * 0.9)
					local dir = Vector3.new(chain.side * (1.0 - 0.34 * j), -0.1 - 0.1 * j + sway, 0.45 + 0.5 * j).Unit
					show(chain[j], hcf * (CFrame.lookAt(p, p - dir) * CFrame.new(0, 0, WHISKER / 2)))
					p = p + dir * WHISKER
				end
			end
		end

		-- il corpo: ogni anello sta a una distanza fissa dalla testa lungo la strada gia' fatta
		local prev = headPos
		local acc = 0
		local idx = 1
		local last = headPos
		local lastCf = hcf
		for i = 1, count do
			local seg = body[i]
			local want = seg.at
			local placed = nil
			while idx <= #history do
				local q = history[idx]
				local len = (q - prev).Magnitude
				if len > 0.0001 and acc + len >= want then
					placed = prev:Lerp(q, (want - acc) / len)
					break
				end
				acc = acc + len
				prev = q
				idx = idx + 1
			end
			if not placed or placed.Y < groundY - seg.d * 0.35 then
				if seg.on and placed and dragon.sinking and o.onSink then
					o.onSink(placed, i)
				end
				seg.on = false
				hide(seg.ball)
				if seg.fin then
					hide(seg.fin)
				end
			else
				seg.on = true
				local dir = last - placed
				local cf = CFrame.new(placed)
				if dir.Magnitude > 0.01 then
					cf = frameOf(placed, dir.Unit)
				end
				show(seg.ball, cf)
				if seg.fin then
					show(seg.fin, cf * CFrame.new(0, seg.d * 0.52, 0) * CFrame.Angles(rad(45), 0, 0))
				end
				lastCf = cf
			end
			if placed then
				last = placed
			end
		end
		if body[count].on then
			show(tuft, lastCf * CFrame.new(0, 0, 0.9))
		else
			hide(tuft)
		end
	end

	-- look (facoltativo): un punto verso cui girare il muso quando la testa sta quasi ferma
	function dragon.follow(p, dt, look)
		dragon.time = dragon.time + (dt or 0)
		if not headPos then
			headPos = p
			history[1] = p
		end
		local delta = p - headPos
		local want = nil
		if look and (look - p).Magnitude > 0.5 then
			want = (look - p).Unit
		elseif delta.Magnitude > 0.05 then
			want = delta.Unit
		end
		if want then
			local d = headDir:Lerp(want, 0.4)
			if d.Magnitude > 0.05 then
				headDir = d.Unit
			else
				headDir = want
			end
		end
		headPos = p
		dragon.pos = p
		if (p - history[1]).Magnitude >= HISTORY_STEP then
			table.insert(history, 1, p)
			if #history > maxHistory then
				history[#history] = nil
			end
		end
		layout()
	end

	function dragon.headCFrame()
		if not headPos then
			return start
		end
		return frameOf(headPos, headDir)
	end

	function dragon.setEyes(on)
		for i = 1, #eyes do
			if on then
				eyes[i].part.Color = gold
				eyes[i].part.Size = Vector3.new(1.15, 1.15, 1.15) * s
			else
				eyes[i].part.Color = palette.Dark
			end
		end
		if on then
			light.Color = gold
			light.Brightness = 5
		end
	end

	function dragon.destroy()
		folder:Destroy()
	end

	return dragon
end

---------------------------------------------------------------------
-- dove vuole andare la testa del drago al tempo t (mondo) + quanto e' pronta a seguirlo
---------------------------------------------------------------------
local function headTarget(ctx, t)
	local B = ctx.move.Beats
	local D = ctx.move.Dragon
	local base = ctx.state.dragonBase

	-- 1) esce da terra e gira attorno all'attaccante, poi resta sospesa sopra la spalla
	--    a fissare il bersaglio
	if t < B.rush then
		local u = (t - B.wake) / (B.eyes - 0.12 - B.wake)
		if u > 1 then
			u = 1
		end
		local e = 1 - (1 - u) * (1 - u)
		local ang = rad(80 - 560 * (1 - e))
		local r = 4.4 - 0.95 * e
		local y = -3.0 + 10.6 * e
		local look = nil
		if u >= 1 then
			y = y + 0.15 * sin((t - B.eyes) * 7)
			look = ctx.rigT.center()
		end
		return base + K.dir(ctx, r * sin(ang), y, r * cos(ang)), 28, look
	end

	local tc = ctx.rigT.center()

	-- 2) scavalca l'attaccante e piomba sul bersaglio (curva di Bezier)
	if t < B.rise then
		local u = (t - B.rush) / (B.rise - B.rush)
		local e = u ^ 1.5
		local p0 = base + K.dir(ctx, 3.4, 7.6, 0.6)
		local p1 = ctx.point(-2.5, 8.5, 10)
		local p2 = ctx.point(-3.2, 4.6, 4.6)
		local a = p0:Lerp(p1, e)
		local b = p1:Lerp(p2, e)
		local c = p2:Lerp(tc, e)
		return a:Lerp(b, e):Lerp(b:Lerp(c, e), e), 45
	end

	-- 3) la salita: spirale attorno al bersaglio; a ogni taglio la testa gli passa attraverso
	if t < D.coilFrom then
		local th = rad(180 + D.omega * (t - B.rise))
		local pulse = 0
		for i = 1, #D.passes do
			pulse = math.max(pulse, bump((t - D.passes[i]) / 0.15))
		end
		local r = D.radius * (1 - pulse)
		return tc + K.dir(ctx, r * sin(th), 1.4 * (1 - pulse), r * cos(th)), 45
	end

	-- 4) in cima: si avvolge stretto attorno al bersaglio, salendo dalle gambe alla testa
	if t < B.dive then
		local th = rad(180 + D.omega * (D.coilFrom - B.rise) + D.coilOmega * (t - D.coilFrom))
		local r = D.radius + (D.coilRadius - D.radius) * smooth((t - D.coilFrom) / 0.35)
		r = r - 0.9 * smooth((t - (B.squeeze - 0.05)) / 0.08)
		local y = 1.4 - 4.8 * smooth((t - D.coilFrom) / 0.3)
		y = y + 8.6 * smooth((t - (D.coilFrom + 0.3)) / (B.dive - 0.05 - D.coilFrom - 0.3))
		return tc + K.dir(ctx, r * sin(th), y, r * cos(th)), 45
	end

	-- 5) picchiata: la testa sta sopra il bersaglio e lo spinge giu'
	if t < B.crash then
		return tc + Vector3.new(0, 2.6, 0), 30 + 55 * smooth((t - B.dive) / 0.1)
	end

	-- 6) dopo lo schianto: la testa prosegue dentro il terreno, il corpo la segue
	local ground = ctx.point(0, 0, 0)
	return ground + Vector3.new(0, 2.6 - D.sinkSpeed * (t - B.crash), 0), 85
end

---------------------------------------------------------------------
-- NUVOLE: uno strato a meta' salita (palloni morbidi tutto attorno)
---------------------------------------------------------------------
local function makeClouds(ctx, y, yTop)
	local rng = ctx.rng
	local list = {}
	local n = 0
	-- ogni nuvola e' un grappolo di palloni che si sovrappongono
	local function bank(deg, r, cy, big)
		local puffs = rng:NextInteger(6, 8)
		for j = 1, puffs do
			-- il primo pallone e' il cuore della nuvola, gli altri gli si ammucchiano attorno
			local d = big
			local side, up, depth = 0, 0, 0
			if j > 1 then
				d = big * rng:NextNumber(0.45, 0.8)
				side = rng:NextNumber(-1, 1) * big * 0.85
				up = rng:NextNumber(-0.12, 0.3) * big
				depth = rng:NextNumber(-0.4, 0.4) * big
			end
			n = n + 1
			list[n] = {
				ang = rad(deg + side / r * 57.3), r = r + depth, y = cy + up,
				part = Fx.part(ctx.folder, "Ball", Vector3.new(d, d, d), ctx.frame(0, cy, 0), Color3.fromRGB(240, 248, 242), Enum.Material.SmoothPlastic, 1),
			}
		end
	end
	for i = 1, 9 do
		bank((i / 9) * 360 + rng:NextNumber(-9, 9), rng:NextNumber(50, 70), y + rng:NextNumber(-3, 3), rng:NextNumber(13, 18))
	end
	for i = 1, 7 do
		bank((i / 7) * 360 + rng:NextNumber(-12, 12), rng:NextNumber(70, 95), yTop + rng:NextNumber(-9, 3), rng:NextNumber(17, 24))
	end
	local clouds = { alpha = 0, push = 1 }
	function clouds.update()
		for i = 1, n do
			local c = list[i]
			c.part.CFrame = ctx.frame(c.r * clouds.push * sin(c.ang), c.y, c.r * clouds.push * cos(c.ang))
			c.part.Transparency = 1 - 0.92 * clouds.alpha
		end
	end
	function clouds.destroy()
		for i = 1, n do
			list[i].part:Destroy()
		end
	end
	clouds.update()
	return clouds
end

---------------------------------------------------------------------
-- 1. APERTURA
---------------------------------------------------------------------
function Scene.mist(ctx)
	ctx.bars(0.11, 0.45)
	ctx.grade({ Brightness = -0.03, Contrast = 0.12, Saturation = -0.22, TintColor = Color3.fromRGB(212, 236, 214) }, 0.7)
	-- nebbia bassa che scorre tra i due
	for i = 0, 3 do
		ctx.after(i * 0.2, function()
			mist(ctx, ctx.point(ctx.rng:NextNumber(-9, 9), 0.3, 17 + i * 2.5), 3, 1.4)
		end)
	end
	mist(ctx, feetOf(ctx, ctx.rigA), 4, 1.0)
	ctx.sound("Unsheath", 0.4, 0.45)
end

function Scene.hipGlow(ctx)
	local function hand()
		local h = ctx.rigA.rightHand()
		if h then
			return h.Position
		end
		return ctx.rigA.center()
	end
	Vfx.converge(ctx, { getPos = hand, radius = 6, count = 16, dur = 0.16, color = ctx.palette.Edge })
	Vfx.orb(ctx, { getPos = hand, r0 = 0.2, r1 = 1.7, dur = 0.34, color = ctx.palette.Edge, tr0 = 0.25, tr1 = 1, core = true })
	Vfx.light(ctx, hand(), ctx.palette.Edge, 6, 18, 0.4)
end

function Scene.drawBlade(ctx)
	local sword = ctx.sword
	if sword then
		ctx.animate(0.2, function(a)
			sword.setAlpha(a)
			sword.setGlow(6 * (1 - a) + 1.5)
		end, function()
			sword.setAlpha(1)
			sword.setGlow(1.5)
		end)
	end
	local c = ctx.rigA.center()
	Vfx.crescent(ctx, {
		cf = CFrame.new(c + Vector3.new(0, 0.4, 0)) * ctx.stage.Rotation * CFrame.Angles(0, rad(-50), 0) * CFrame.Angles(0, 0, rad(-18)),
		arc = 150, r0 = 2.2, r1 = 5.2, width = 1.2, dur = 0.3, color = ctx.palette.Edge,
	})
	Vfx.sparks(ctx, swordMid(ctx), nil, 22, ctx.palette.Edge)
	Vfx.sparks(ctx, swordTip(ctx), nil, 12, ctx.palette.Hot)
	ctx.sound("Unsheath", 0.9, 1.15)
end

function Scene.stanceStomp(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 1, 7.5, 0.4, ctx.palette.Mist, 0.4)
	mist(ctx, feet, 4, 0.8)
	Vfx.dust(ctx, feet, 5, 0.6)
	ctx.shake(0.22)
	ctx.sound("Boom", 0.4, 1.5)
end

---------------------------------------------------------------------
-- 2. IL DRAGO SI SVEGLIA
---------------------------------------------------------------------
function Scene.dragonWake(ctx)
	local B = ctx.move.Beats
	local D = ctx.move.Dragon
	local feet = feetOf(ctx, ctx.rigA)
	local base = Vector3.new(feet.X, ctx.groundY, feet.Z)
	ctx.state.dragonBase = base

	local sunk = 0
	local dragon = makeDragon(ctx, {
		pos = base, segments = D.segments, spacing = D.spacing, scale = D.scale, forward = K.dir(ctx, 0, 0, -1),
		onSink = function(pos, index)
			-- il corpo entra nel terreno: scintille d'oro a ogni anello
			sunk = sunk + 1
			local at = Vector3.new(pos.X, ctx.groundY + 0.4, pos.Z)
			Vfx.sparks(ctx, at, UP, 9, ctx.palette.Hot)
			if sunk % 4 == 1 then
				flatRing(ctx, at, 1.5, 9 + sunk * 0.3, 0.3, ctx.palette.Edge, 0.5)
				Vfx.dust(ctx, at, 4, 1.2)
				ctx.shake(0.25)
			end
		end,
	})
	dragon.alpha = 0
	ctx.state.dragon = dragon

	local cur = nil
	local jaw = 0
	ctx.state.dragonLoop = ctx.loop(function(dt)
		local t = ctx.ct
		local want, k, look = headTarget(ctx, t)
		if not cur then
			cur = want
		else
			cur = cur:Lerp(want, math.min(1, k * dt))
		end
		dragon.alpha = smooth((t - B.wake) / 0.3)
		dragon.sinking = t >= B.crash
		-- bocca: ruggito quando si accendono gli occhi, spalancata quando attraversa e in picchiata
		local open = 0.12
		if t >= B.eyes and t < B.rush then
			open = 0.8
		elseif t >= B.rise - 0.16 and t < B.rise + 0.2 then
			open = 1
		elseif t >= B.dive then
			open = 1
		else
			for i = 2, #D.passes do
				if math.abs(t - D.passes[i]) < 0.13 then
					open = 0.9
				end
			end
		end
		jaw = jaw + (open - jaw) * math.min(1, 14 * dt)
		dragon.jaw = jaw
		dragon.follow(cur, dt, look)
	end)

	-- il terreno si apre sotto i piedi
	Vfx.cracks(ctx, { pos = base, count = 6, reach = { 4, 8 }, color = ctx.palette.Edge, width = 0.3, dur = 1.3 })
	flatRing(ctx, feet, 1.5, 10, 0.55, ctx.palette.Edge, 0.6)
	ctx.after(0.1, function()
		flatRing(ctx, feet, 1.5, 7, 0.5, ctx.palette.Hot, 0.4)
	end)
	Vfx.dust(ctx, feet, 8, 1.0)
	Vfx.light(ctx, feet + Vector3.new(0, 2, 0), ctx.palette.Edge, 8, 30, 0.9)
	ctx.grade({ Brightness = -0.08, Contrast = 0.2, Saturation = -0.1, TintColor = Color3.fromRGB(190, 240, 206) }, 0.5)
	ctx.shake(0.45)
	ctx.sound("Thunder", 0.7, 0.45)
	ctx.sound("Boom", 0.6, 0.5)
end

function Scene.coilRing(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 8, 2, 0.3, ctx.palette.Hot, 0.35)
	local dragon = ctx.state.dragon
	if dragon and dragon.pos then
		Vfx.sparks(ctx, dragon.pos, nil, 12, ctx.palette.Hot)
	end
	ctx.shake(0.14)
end

function Scene.dragonEyes(ctx)
	local dragon = ctx.state.dragon
	if not dragon or not dragon.pos then
		return
	end
	dragon.setEyes(true)
	local hcf = dragon.headCFrame()
	local front = hcf * Vector3.new(0, 0.3, -3)
	Vfx.glint(ctx, front, 7, 0.3, ctx.palette.Hot)
	Vfx.light(ctx, dragon.pos, ctx.palette.Hot, 10, 30, 0.5)
	-- il ruggito: un soffio di scintille dalla bocca
	Vfx.sparks(ctx, front, hcf.LookVector, 40, ctx.palette.Edge)
	Vfx.ring(ctx, { cf = hcf * CFrame.new(0, 0, -4) * CFrame.Angles(pi / 2, 0, 0), r0 = 0.6, r1 = 6, dur = 0.35, thickness = 0.35, color = ctx.palette.Hot })
	ctx.shake(0.35)
	ctx.sound("Thunder", 0.85, 1.5)
	ctx.sound("Lunge", 0.5, 0.6)
end

---------------------------------------------------------------------
-- 3. CARICA E TAGLIO ASCENDENTE
---------------------------------------------------------------------
function Scene.rushStart(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	Vfx.dust(ctx, feet, 14, 1)
	mist(ctx, feet, 8, 1.4)
	Vfx.ring(ctx, { cf = ctx.frame(0, 2.4, 13) * CFrame.Angles(pi / 2, 0, 0), r0 = 1, r1 = 7, dur = 0.32, thickness = 0.5, color = ctx.palette.Edge })
	Vfx.line(ctx, { p0 = ctx.point(0, 1.3, 13.6), p1 = ctx.point(-0.6, 1.3, 2.4), width = 0.6, color = ctx.palette.Edge, dur = 0.45, grow = 0.12 })
	for i = 1, 3 do
		ctx.after(i * 0.09, function()
			Vfx.dust(ctx, ctx.point(-0.3, 0.2, 13.6 - i * 3.4), 4, 0.7)
		end)
	end
	ctx.shake(0.3)
	ctx.sound("Lunge", 0.8, 0.9)
end

function Scene.cutRise(ctx)
	local target = ctx.rigT.center()
	local feet = feetOf(ctx, ctx.rigT)
	Vfx.crescent(ctx, {
		cf = ctx.frame(0, 3.2, 0.2) * CFrame.Angles(0, 0, pi / 2),
		arc = 200, r0 = 3.4, r1 = 8.5, width = 2.8, dur = 0.4, color = ctx.palette.Edge, move = Vector3.new(0, 16, 0),
	})
	Vfx.sparks(ctx, target, UP, 60, ctx.palette.Hot)
	Vfx.flash(ctx, target, 10, ctx.palette.Core)
	Vfx.light(ctx, target, ctx.palette.Edge, 10, 34, 0.4)
	Vfx.shards(ctx, {
		pos = target, count = 16, size = { 0.3, 0.7 }, thin = 0.25, power = 24, up = 16,
		colors = { ctx.palette.Edge, ctx.palette.Hot, ctx.palette.Scale }, gravity = 34, dur = 1.0,
	})
	Vfx.dust(ctx, feet, 10, 1.1)
	ctx.shake(0.9)
	ctx.sound("Slash", 1, 0.7)
	ctx.sound("Boom", 0.7, 1.1)
	ctx.sound("Thunder", 0.6, 0.6)
end

-- (subito dopo l'impact frame) decollo: colonna di polvere, il terreno crepa, compaiono le nuvole
function Scene.liftOff(ctx)
	local D = ctx.move.Dragon
	local pos = ctx.point(0, 0.05, -0.4)
	Vfx.pillar(ctx, { pos = pos, radius = 2.2, height = 70, dur = 0.6, color = ctx.palette.Edge })
	Vfx.line(ctx, { p0 = pos, p1 = pos + Vector3.new(0, 44, 0), width = 2, color = ctx.palette.Edge, dur = 0.5, grow = 0.08 })
	flatRing(ctx, pos, 1, 15, 0.5, ctx.palette.Core, 0.8)
	ctx.after(0.08, function()
		flatRing(ctx, pos, 1, 11, 0.55, ctx.palette.Hot, 0.6)
	end)
	Vfx.shock(ctx, CFrame.new(pos), 28, ctx.palette.Edge)
	Vfx.cracks(ctx, { pos = pos, count = 7, reach = { 5, 9 }, color = ctx.palette.Edge, width = 0.3, dur = 1.4 })
	Vfx.debris(ctx, { pos = pos, count = 10, power = 36, scale = 0.6, color = ctx.ground.color, material = ctx.ground.material, dur = 1.2 })
	for i = 0, 3 do
		ctx.after(i * 0.06, function()
			Vfx.dust(ctx, pos + Vector3.new(0, i * 3.5, 0), 8, 1.3)
		end)
	end
	ctx.shake(0.5)

	local clouds = makeClouds(ctx, D.cloudsY, D.apexHeight)
	ctx.state.clouds = clouds
	ctx.animate(0.7, function(a)
		clouds.alpha = a
		clouds.update()
	end, nil)
	ctx.grade({ Brightness = -0.02, Contrast = 0.16, Saturation = -0.05, TintColor = Color3.fromRGB(206, 244, 222) }, 0.5)
end

---------------------------------------------------------------------
-- 4. LA SALITA A SPIRALE
---------------------------------------------------------------------
function Scene.spiralCut(ctx, ev)
	local i = ev.index or 1
	local center = ctx.rigT.center()
	local from = ctx.rigA.center()
	local flat = Vector3.new(center.X - from.X, 0, center.Z - from.Z)
	if flat.Magnitude < 0.1 then
		flat = K.dir(ctx, 0, 0, -1)
	end
	flat = flat.Unit
	local color = ctx.palette.Edge
	local tilt = 26
	if i % 2 == 0 then
		color = ctx.palette.Hot
		tilt = -26
	end
	-- mezzaluna verticale che continua a salire
	Vfx.crescent(ctx, {
		cf = CFrame.lookAt(center - flat * 1.4, center + flat) * CFrame.Angles(0, 0, pi / 2 + rad(tilt)),
		arc = 190, r0 = 2.6, r1 = 6.4, width = 1.9, dur = 0.3, color = color, move = Vector3.new(0, 13, 0),
	})
	Vfx.line(ctx, { p0 = center - Vector3.new(0, 9, 0), p1 = center + Vector3.new(0, 13, 0), width = 1.0, color = color, dur = 0.3, grow = 0.04, hold = 0.05 })
	Vfx.ring(ctx, { cf = CFrame.new(center), r0 = 1.5, r1 = 8.5, dur = 0.36, thickness = 0.5, color = ctx.palette.Hot })
	Vfx.sparks(ctx, center, UP, 26, color)
	Vfx.flash(ctx, center, 6, ctx.palette.Core)
	Vfx.light(ctx, center, color, 8, 28, 0.3)
	Vfx.shards(ctx, {
		pos = center, count = 8, size = { 0.3, 0.6 }, thin = 0.25, power = 20, up = 6,
		colors = { ctx.palette.Edge, ctx.palette.Hot }, gravity = 30, dur = 0.8, ground = false,
	})
	ctx.shake(0.42)
	ctx.sound("Slash", 0.7, 0.95 + i * 0.09)
	ctx.sound("Lunge", 0.4, 1.2 + i * 0.05)
end

function Scene.cloudBreak(ctx)
	local D = ctx.move.Dragon
	local y = D.cloudsY
	Vfx.ring(ctx, { cf = ctx.frame(0, y, 0), r0 = 3, r1 = 32, dur = 0.75, thickness = 1.3, color = ctx.palette.Mist })
	Vfx.ring(ctx, { cf = ctx.frame(0, y + 1.5, 0), r0 = 2, r1 = 18, dur = 0.6, thickness = 0.6, color = ctx.palette.Core })
	for i = 1, 8 do
		local a = (i / 8) * 2 * pi
		Vfx.dust(ctx, ctx.point(9 * sin(a), y, 9 * cos(a)), 3, 3, Color3.fromRGB(236, 246, 240))
	end
	local clouds = ctx.state.clouds
	if clouds then
		ctx.animate(0.6, function(a)
			clouds.push = 1 + 0.18 * (1 - (1 - a) * (1 - a))
			clouds.update()
		end, nil)
	end
	ctx.grade({ Brightness = 0.03, Contrast = 0.14, Saturation = 0, TintColor = Color3.fromRGB(226, 250, 232) }, 0.5)
	ctx.shake(0.25)
	ctx.sound("Boom", 0.5, 1.6)
end

---------------------------------------------------------------------
-- 5. IN CIMA
---------------------------------------------------------------------
function Scene.apexBloom(ctx)
	local D = ctx.move.Dragon
	local y = D.apexHeight
	ctx.grade({ Brightness = 0.08, Contrast = 0.12, Saturation = 0.06, TintColor = Color3.fromRGB(255, 246, 214) }, 0.5)
	Vfx.ring(ctx, { cf = ctx.frame(0, y - 4, 0), r0 = 4, r1 = 36, dur = 0.9, thickness = 0.8, color = ctx.palette.Hot })
	Vfx.light(ctx, ctx.point(0, y + 6, 0), ctx.palette.Hot, 6, 80, 1.4)
end

function Scene.coilStart(ctx)
	local center = ctx.rigT.center()
	Vfx.ring(ctx, { cf = CFrame.new(center + Vector3.new(0, -2, 0)), r0 = 10, r1 = 3.2, dur = 0.4, thickness = 0.5, color = ctx.palette.Hot, ease = "quadIn" })
	Vfx.ring(ctx, { cf = CFrame.new(center + Vector3.new(0, 2, 0)), r0 = 12, r1 = 3.2, dur = 0.5, thickness = 0.4, color = ctx.palette.Edge, ease = "quadIn" })
	ctx.sound("Thunder", 0.6, 0.55)
	ctx.shake(0.2)
end

function Scene.squeeze(ctx)
	local center = ctx.rigT.center()
	Vfx.sparks(ctx, center, nil, 50, ctx.palette.Hot)
	Vfx.flash(ctx, center, 9, ctx.palette.Core)
	Vfx.light(ctx, center, ctx.palette.Hot, 10, 34, 0.4)
	ctx.shake(0.8)
	ctx.sound("Boom", 0.9, 0.8)
	ctx.sound("Slash", 0.6, 0.6)
end

-- (subito dopo l'impact frame) anelli d'oro che si chiudono, scaglie che volano
function Scene.squeezeBurst(ctx)
	local center = ctx.rigT.center()
	for i = -1, 1 do
		Vfx.ring(ctx, {
			cf = CFrame.new(center + Vector3.new(0, i * 2, 0)), r0 = 7, r1 = 1.8, dur = 0.28 + (i + 1) * 0.05,
			thickness = 0.55, color = ctx.palette.Hot, ease = "quadIn",
		})
	end
	Vfx.ring(ctx, { cf = CFrame.new(center), r0 = 2, r1 = 13, dur = 0.5, thickness = 0.5, color = ctx.palette.Core })
	Vfx.shards(ctx, {
		pos = center, count = 18, size = { 0.3, 0.7 }, thin = 0.25, power = 28, up = 4,
		colors = { ctx.palette.Edge, ctx.palette.Hot, ctx.palette.Scale }, gravity = 22, dur = 1.1, ground = false,
	})
	ctx.shake(0.4)
end

function Scene.daoRaise(ctx)
	Vfx.converge(ctx, {
		getPos = function()
			return swordMid(ctx)
		end,
		radius = 12, count = 30, dur = 0.34, color = ctx.palette.Hot,
	})
	local sword = ctx.sword
	if sword then
		ctx.animate(0.36, function(a)
			sword.setGlow(1.5 + 6 * a)
		end, nil)
	end
	Vfx.light(ctx, ctx.rigA.center(), ctx.palette.Hot, 8, 40, 0.5)
	ctx.sound("Unsheath", 0.7, 0.6)
end

---------------------------------------------------------------------
-- 6. PICCHIATA E SCHIANTO
---------------------------------------------------------------------
function Scene.diveStart(ctx)
	local B = ctx.move.Beats
	local top = ctx.rigA.center()
	Vfx.ring(ctx, { cf = CFrame.new(top), r0 = 2, r1 = 22, dur = 0.5, thickness = 1.0, color = ctx.palette.Hot })
	Vfx.ring(ctx, { cf = CFrame.new(top - Vector3.new(0, 5, 0)), r0 = 2, r1 = 14, dur = 0.45, thickness = 0.6, color = ctx.palette.Edge })
	Vfx.shock(ctx, CFrame.new(top), 30, ctx.palette.Core)
	-- il vento della caduta: strisce verticali attorno ai due, finche' non toccano terra
	local wait = 0
	local handle
	handle = ctx.loop(function(dt)
		if ctx.ct >= B.crash - 0.02 then
			handle.stop = true
			return
		end
		wait = wait - dt
		if wait <= 0 then
			wait = 0.035
			local rng = ctx.rng
			local c = ctx.rigT.center()
			local p = c + K.dir(ctx, rng:NextNumber(-9, 9), rng:NextNumber(6, 22), rng:NextNumber(-9, 9))
			local color = ctx.palette.Core
			if rng:NextInteger(0, 2) == 0 then
				color = ctx.palette.Edge
			end
			Vfx.line(ctx, { p0 = p, p1 = p + Vector3.new(0, rng:NextNumber(10, 18), 0), width = 0.35, color = color, dur = 0.22, grow = 0.03 })
		end
	end)
	ctx.state.windLoop = handle
	ctx.shake(0.5)
	ctx.sound("Lunge", 1, 0.7)
	ctx.sound("Thunder", 0.8, 0.5)
end

function Scene.crash(ctx)
	local pos = ctx.point(0, 0.05, 0)
	Vfx.sparks(ctx, pos + Vector3.new(0, 1, 0), UP, 60, ctx.palette.Hot)
	Vfx.flash(ctx, pos + Vector3.new(0, 2, 0), 18, ctx.palette.Core)
	ctx.shake(1.4)
	ctx.sound("Boom", 1, 0.5)
	ctx.sound("Slash", 1, 0.6)
end

-- (subito dopo l'impact frame) il terreno esplode
function Scene.crater(ctx)
	local pos = ctx.point(0, 0.05, 0)
	ctx.state.crater = Vfx.crater(ctx, { pos = pos, radius = 5.6, count = 13, color = ctx.ground.color, material = ctx.ground.material })
	Vfx.debris(ctx, { pos = pos, count = 32, power = 60, color = ctx.ground.color, material = ctx.ground.material, dur = 1.8 })
	-- corona di cristalli di giada e di rocce
	Vfx.spikes(ctx, {
		pos = pos, count = 9, radius = 14, height = { 3.5, 7.5 }, width = 1.6, lean = 28,
		color = ctx.palette.Edge, transparency = 0.1, rise = 0.14, hold = 0.5, fall = 0.4, stagger = 0.012,
	})
	Vfx.spikes(ctx, {
		pos = pos, count = 7, radius = 18.5, height = { 2.5, 4.5 }, width = 2.2, lean = 34,
		color = ctx.ground.color, material = ctx.ground.material, rise = 0.12, hold = 0.5, fall = 0.4, stagger = 0.015,
	})
	flatRing(ctx, pos, 2, 26, 0.55, ctx.palette.Core, 1.1)
	ctx.after(0.07, function()
		flatRing(ctx, pos, 2, 19, 0.6, ctx.palette.Edge, 0.9)
	end)
	ctx.after(0.14, function()
		flatRing(ctx, pos, 2, 33, 0.8, ctx.palette.Hot, 0.6)
	end)
	Vfx.shock(ctx, CFrame.new(pos), 62, ctx.palette.Core)
	Vfx.pillar(ctx, { pos = pos, radius = 4, height = 90, dur = 0.7, color = ctx.palette.Edge })
	Vfx.cracks(ctx, { pos = pos, count = 10, reach = { 11, 19 }, color = ctx.palette.Edge, width = 0.4, dur = 2.4 })
	Vfx.dust(ctx, pos, 18, 2.0)
	for i = 1, 3 do
		ctx.after(i * 0.07, function()
			Vfx.dust(ctx, pos + Vector3.new(0, i * 4, 0), 10, 2)
		end)
	end
	Vfx.sparks(ctx, pos + Vector3.new(0, 1, 0), UP, 100, ctx.palette.Edge)
	Vfx.light(ctx, pos + Vector3.new(0, 4, 0), ctx.palette.Edge, 18, 70, 0.8)
	ctx.grade({ Brightness = 0.1, Contrast = 0.2, Saturation = 0.1, TintColor = Color3.fromRGB(236, 255, 240) }, 0.1)
	ctx.after(0.3, function()
		ctx.grade({ Brightness = -0.04, Contrast = 0.14, Saturation = -0.16, TintColor = Color3.fromRGB(212, 236, 214) }, 0.9)
	end)
	ctx.screenFlash("white", 0.5, 0.3)
	ctx.shake(1.3)
	ctx.sound("Thunder", 0.9, 0.7)
end

-- tutto il corpo e' entrato nel terreno: il drago si disperde in scaglie di giada e oro
function Scene.dragonBurst(ctx)
	local pos = ctx.point(0, 0.6, 0)
	if ctx.state.dragonLoop then
		ctx.state.dragonLoop.stop = true
		ctx.state.dragonLoop = nil
	end
	if ctx.state.dragon then
		ctx.state.dragon.destroy()
		ctx.state.dragon = nil
	end
	if ctx.state.windLoop then
		ctx.state.windLoop.stop = true
		ctx.state.windLoop = nil
	end
	Vfx.shards(ctx, {
		pos = pos, count = 50, size = { 0.4, 1.1 }, thin = 0.25, power = 46, up = 34, spread = 3,
		colors = { ctx.palette.Edge, ctx.palette.Scale, ctx.palette.Hot, ctx.palette.Core },
		gravity = 30, drag = 1.2, flutter = 2, dur = 1.9,
	})
	Vfx.orb(ctx, { pos = pos, r0 = 2, r1 = 15, dur = 0.55, color = ctx.palette.Edge, tr0 = 0.4, tr1 = 1, core = true })
	Vfx.burst(ctx, {
		cf = CFrame.new(pos), count = 60, color = Fx.cs(ctx.palette.Core, ctx.palette.Hot, ctx.palette.Edge),
		size = { { 0, 0.5 }, { 1, 0 } }, life = { 1.0, 2.0 }, speed = { 6, 24 }, spread = 60,
		accel = Vector3.new(0, 6, 0), drag = 1.4, brightness = 3,
	})
	flatRing(ctx, pos, 2, 22, 0.6, ctx.palette.Hot, 0.7)
	Vfx.light(ctx, pos + Vector3.new(0, 3, 0), ctx.palette.Hot, 12, 50, 0.7)
	ctx.shake(0.6)
	ctx.sound("Thunder", 0.7, 1.2)
	ctx.sound("Boom", 0.6, 0.9)

	local clouds = ctx.state.clouds
	if clouds then
		ctx.state.clouds = nil
		ctx.animate(1.2, function(a)
			clouds.alpha = 1 - a
			clouds.update()
		end, function()
			clouds.destroy()
		end)
	end
end

---------------------------------------------------------------------
-- 7. FINALE
---------------------------------------------------------------------
function Scene.kneelDust(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 0.6, 5, 0.5, ctx.palette.Mist, 0.3)
	Vfx.dust(ctx, feet, 4, 0.7)
	-- la nebbia torna, lontano, dietro di lui
	for i = 0, 3 do
		ctx.after(i * 0.25, function()
			mist(ctx, ctx.point(ctx.rng:NextNumber(-12, 12), 0.3, 18 + i * 2), 3, 1.6)
		end)
	end
end

function Scene.formSweep(ctx)
	local c = ctx.rigA.center()
	Vfx.crescent(ctx, {
		cf = CFrame.new(c + Vector3.new(0, 0.3, 0)) * ctx.stage.Rotation * CFrame.Angles(0, rad(30), 0),
		arc = 210, r0 = 2.6, r1 = 5.6, width = 1.2, dur = 0.36, color = ctx.palette.Edge,
	})
	ctx.sound("Slash", 0.5, 1.3)
end

function Scene.formWrap(ctx)
	local c = ctx.rigA.center()
	Vfx.ring(ctx, { cf = CFrame.new(c + Vector3.new(0, 2.6, 0)), r0 = 4.5, r1 = 1.2, dur = 0.3, thickness = 0.3, color = ctx.palette.Hot, ease = "quadIn" })
	Vfx.glint(ctx, swordMid(ctx), 5, 0.26, ctx.palette.Hot)
	ctx.sound("Lunge", 0.4, 1.5)
end

function Scene.salute(ctx)
	local feet = feetOf(ctx, ctx.rigA)
	flatRing(ctx, feet, 1, 9, 0.7, ctx.palette.Edge, 0.35)
	mist(ctx, ctx.point(0, 0.3, 15), 4, 1.4)
	-- le ultime scaglie salgono piano attorno a lui
	Vfx.shards(ctx, {
		pos = feet + Vector3.new(0, 1.5, 0), count = 22, size = { 0.2, 0.45 }, thin = 0.25, power = 3, up = 5, spread = 5,
		colors = { ctx.palette.Edge, ctx.palette.Hot }, gravity = -5, drag = 0.6, flutter = 2.5, dur = 1.6, ground = false,
	})
	ctx.grade({ Brightness = -0.03, Contrast = 0.1, Saturation = -0.2, TintColor = Color3.fromRGB(212, 236, 214) }, 0.5)
	ctx.sound("Unsheath", 0.5, 0.7)
end

return Scene
