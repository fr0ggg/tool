--[[
	Ricette dei modelli: ARMI (cose da tenere in mano).
	Convenzione: il Root e' dove la mano impugna, la punta va verso +Y, il davanti (filo) verso -Z.
	Armi da tiro (pistole, fucili, archi, fionde...): la canna/freccia va verso +Y, il "sopra" dell'arma
	verso +Z e l'impugnatura scende verso -Z (il motore gira l'oggetto in avanti: +Y davanti, +Z su).
	Scudi: la faccia guarda verso +Y (davanti, quando e' in mano), la maniglia e' nell'origine.
	Ogni ricetta: function(k, p) ... end  (k = kit, p.v = variante). Vedi Kit per i metodi di k.
]]

local R = {}

-- ===================================================================== aiuti

-- rotazione {rx, 0, rz} che porta l'asse Y lungo la direzione (dx, dy, dz)
local function rotTo(dx, dy, dz)
	local L = math.sqrt(dx * dx + dy * dy + dz * dz)
	if L < 0.0001 then
		return nil
	end
	local s = dx / L
	if s > 1 then
		s = 1
	elseif s < -1 then
		s = -1
	end
	return { math.deg(math.atan2(dz, dy)), 0, -math.deg(math.asin(s)) }
end

local function dist(a, b)
	local dx, dy, dz = b[1] - a[1], b[2] - a[2], b[3] - a[3]
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function mid(a, b)
	return { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2 }
end

-- blocco da a a b (w = spessore lungo la X locale, d = lungo la Z locale), ext allunga per chiudere le giunture
local function bar(k, a, b, w, d, c, m, ext, tr)
	return k:box({ w, dist(a, b) + (ext or 0), d }, mid(a, b), rotTo(b[1] - a[1], b[2] - a[2], b[3] - a[3]), c, m, tr)
end

-- cilindro da a a b
local function rod(k, a, b, diam, c, m, ext, tr)
	return k:cyl(dist(a, b) + (ext or 0), diam, mid(a, b), rotTo(b[1] - a[1], b[2] - a[2], b[3] - a[3]), c, m, tr)
end

-- punto su un'ellisse in un piano
local function ept(plane, cx, cy, cz, ra, rb, t)
	local u, v = ra * math.cos(t), rb * math.sin(t)
	if plane == "XY" then
		return { cx + u, cy + v, cz }
	elseif plane == "XZ" then
		return { cx + u, cy, cz + v }
	end
	return { cx, cy + u, cz + v }
end

-- anello (ellisse) di n blocchi; a0..a1 in gradi per un arco (nil = giro intero)
local function ring(k, plane, cx, cy, cz, ra, rb, n, w, d, c, m, a0, a1, tr)
	local full = a0 == nil
	a0 = math.rad(a0 or 0)
	a1 = math.rad(a1 or 360)
	for i = 0, n - 1 do
		local t0 = a0 + (a1 - a0) * i / n
		local t1 = a0 + (a1 - a0) * (i + 1) / n
		local p0 = ept(plane, cx, cy, cz, ra, rb, t0)
		local p1 = ept(plane, cx, cy, cz, ra, rb, t1)
		bar(k, p0, p1, w, d, c, m, full and w * 0.6 or w * 0.3, tr)
	end
end

-- catena di segmenti nel piano YZ che curva: parte da p con angolo ang (0 = +Y, 90 = +Z), ogni pezzo gira di dAng
-- disegna con fn(kk, len, i) in un sotto-kit con l'origine alla base del pezzo e +Y lungo il pezzo; ritorna punto e angolo finali
local function chainYZ(k, p, ang, n, len, dAng, fn)
	local y, z = p[2], p[3]
	for i = 1, n do
		local kk = k:at({ p[1], y, z }, { ang, 0, 0 })
		fn(kk, len, i)
		local r = math.rad(ang)
		y = y + len * math.cos(r)
		z = z + len * math.sin(r)
		ang = ang + dAng
	end
	return { p[1], y, z }, ang
end

-- punta simmetrica verso +Y larga w (lungo X), alta h, spessa t (lungo Z). pos = centro della punta
local function tipXY(k, pos, w, h, t, c, m)
	k:wedge({ t, h, w / 2 }, { pos[1] - w / 4, pos[2], pos[3] }, { 0, 90, 0 }, c, m)
	k:wedge({ t, h, w / 2 }, { pos[1] + w / 4, pos[2], pos[3] }, { 0, -90, 0 }, c, m)
end

-- punta simmetrica verso +Y larga w (lungo Z), spessa t (lungo X)
local function tipYZ(k, pos, w, h, t, c, m)
	k:wedge({ t, h, w / 2 }, { pos[1], pos[2], pos[3] - w / 4 }, nil, c, m)
	k:wedge({ t, h, w / 2 }, { pos[1], pos[2], pos[3] + w / 4 }, { 0, 180, 0 }, c, m)
end

-- spuntone (piramide) con la base in pos e la punta verso la direzione dir
local function spike(k, pos, dir, s, h, c, m)
	local kk = k:at(pos, rotTo(dir[1], dir[2], dir[3]))
	kk:cwedge({ s, h, s }, { -s / 2, h / 2, s / 2 }, nil, c, m)
	kk:cwedge({ s, h, s }, { s / 2, h / 2, -s / 2 }, { 0, 180, 0 }, c, m)
end

local function pick(v, list)
	for i = 1, #list do
		if list[i] == v then
			return v
		end
	end
	return list[1]
end

-- ===================================================================== lame

function R.sword(k, p)
	k:box({ 0.28, 1.1, 0.28 }, { 0, 0.05, 0 }, nil, 3, "Fabric") -- impugnatura
	k:ball(0.45, { 0, -0.6, 0 }, 2, "Metal") -- pomolo
	k:box({ 1.4, 0.22, 0.36 }, { 0, 0.68, 0 }, nil, 2, "Metal") -- guardia
	k:box({ 0.4, 3.0, 0.1 }, { 0, 2.3, 0 }, nil, 1, "Metal") -- lama
	-- punta: due cunei girati sull'asse Y, con le pareti verticali che si toccano al centro
	k:wedge({ 0.1, 0.55, 0.2 }, { -0.1, 4.07, 0 }, { 0, 90, 0 }, 1, "Metal")
	k:wedge({ 0.1, 0.55, 0.2 }, { 0.1, 4.07, 0 }, { 0, -90, 0 }, 1, "Metal")
	k:box({ 0.08, 2.6, 0.12 }, { 0, 2.2, 0 }, nil, "bianco", "Metal") -- filo lucido
	k:mark("Tip", { 0, 4.3, 0 })
end

function R.katana(k, p)
	-- impugnatura lunga fasciata, con i rombi della fasciatura
	k:box({ 0.2, 1.25, 0.26 }, { 0, 0.05, 0 }, nil, 2, "Fabric")
	for i = 0, 3 do
		k:box({ 0.22, 0.12, 0.12 }, { 0, -0.4 + i * 0.3, 0 }, { 45, 0, 0 }, 3, "Fabric")
	end
	k:box({ 0.24, 0.12, 0.3 }, { 0, -0.62, 0 }, nil, "nero", "Metal") -- kashira
	k:cyl(0.08, 0.6, { 0, 0.72, 0 }, nil, 3, "Metal") -- tsuba rotonda
	k:box({ 0.12, 0.16, 0.3 }, { 0, 0.84, 0 }, nil, "oro", "Metal") -- habaki
	-- lama curva: il filo (-Z) e' sul lato convesso, si piega verso il dorso (+Z)
	local endp, ang = chainYZ(k, { 0, 0.9, 0 }, 0, 4, 0.82, 3.5, function(kk, len, i)
		kk:box({ 0.07, len + 0.04, 0.24 }, { 0, len / 2, 0 }, nil, 1, "Metal")
		kk:box({ 0.075, len + 0.04, 0.06 }, { 0, len / 2, -0.1 }, nil, "bianco", "Metal") -- hamon
	end)
	local kt = k:at(endp, { ang - 3.5, 0, 0 })
	kt:wedge({ 0.07, 0.42, 0.24 }, { 0, 0.21, 0 }, nil, 1, "Metal")
	k:mark("Tip", { 0, endp[2] + 0.4, endp[3] + 0.05 })
end

function R.greatsword(k, p)
	k:box({ 0.3, 1.7, 0.3 }, { 0, 0.2, 0 }, nil, 2, "Fabric") -- impugnatura a due mani
	k:ball(0.55, { 0, -0.75, 0 }, 3, "Metal")
	k:box({ 2.2, 0.26, 0.4 }, { 0, 1.15, 0 }, nil, 3, "Metal") -- guardia larga
	k:box({ 0.3, 0.4, 0.4 }, { -1.15, 0.95, 0 }, { 0, 0, -25 }, 3, "Metal") -- punte della guardia piegate
	k:box({ 0.3, 0.4, 0.4 }, { 1.15, 0.95, 0 }, { 0, 0, 25 }, 3, "Metal")
	k:ball(0.4, { 0, 1.15, -0.15 }, 1, "Metal") -- gemma
	k:box({ 0.5, 0.5, 0.16 }, { 0, 1.5, 0 }, nil, 3, "Metal") -- ricasso
	k:box({ 0.7, 3.9, 0.14 }, { 0, 3.65, 0 }, nil, 1, "Metal") -- lama larga
	k:box({ 0.16, 3.5, 0.16 }, { 0, 3.5, 0 }, nil, "grigio_scuro", "Metal") -- sguscio
	tipXY(k, { 0, 5.97, 0 }, 0.7, 0.75, 0.14, 1, "Metal")
	k:mark("Tip", { 0, 6.35, 0 })
end

function R.dagger(k, p)
	local v = pick(p.v, { "dagger", "kitchen", "cleaver" })
	if v == "kitchen" then
		-- coltello da cucina: manico nero con rivetti, lama larga con dorso dritto e pancia che sale alla punta
		k:box({ 0.14, 0.75, 0.22 }, { 0, 0, 0.02 }, nil, "nero", nil)
		for i = -1, 1 do
			k:cyl(0.16, 0.07, { 0, i * 0.24, 0.02 }, { 0, 0, 90 }, "argento", "Metal")
		end
		k:box({ 0.12, 0.1, 0.26 }, { 0, 0.42, 0 }, nil, "argento", "Metal") -- ghiera
		k:box({ 0.04, 0.8, 0.4 }, { 0, 0.87, -0.06 }, nil, 1, "Metal")
		k:wedge({ 0.04, 0.42, 0.4 }, { 0, 1.48, -0.06 }, nil, 1, "Metal")
		k:box({ 0.045, 0.78, 0.05 }, { 0, 0.86, -0.24 }, nil, "bianco", "Metal")
		k:mark("Tip", { 0, 1.7, 0.12 })
	elseif v == "cleaver" then
		-- mannaia: lama rettangolare enorme con il buco
		k:cyl(0.7, 0.2, { 0, 0, 0.18 }, nil, 2, "Wood")
		k:box({ 0.16, 0.08, 0.2 }, { 0, 0.38, 0.18 }, nil, "argento", "Metal")
		k:box({ 0.06, 1.05, 0.75 }, { 0, 0.92, -0.08 }, nil, 1, "Metal")
		k:box({ 0.065, 1.0, 0.08 }, { 0, 0.92, -0.44 }, nil, "bianco", "Metal") -- filo
		k:cyl(0.07, 0.15, { 0, 1.27, 0.15 }, { 0, 0, 90 }, "nero", nil) -- buco
		k:mark("Tip", { 0, 1.45, -0.3 })
	else
		-- pugnale: piccola spada a doppio filo
		k:box({ 0.18, 0.55, 0.18 }, { 0, 0, 0 }, nil, 2, "Fabric")
		k:ball(0.26, { 0, -0.32, 0 }, 3, "Metal")
		k:box({ 0.7, 0.1, 0.2 }, { 0, 0.3, 0 }, nil, 3, "Metal")
		k:ball(0.14, { -0.37, 0.3, 0 }, 3, "Metal")
		k:ball(0.14, { 0.37, 0.3, 0 }, 3, "Metal")
		k:box({ 0.3, 0.75, 0.06 }, { 0, 0.72, 0 }, nil, 1, "Metal")
		tipXY(k, { 0, 1.32, 0 }, 0.3, 0.45, 0.06, 1, "Metal")
		k:box({ 0.06, 0.95, 0.08 }, { 0, 0.85, 0 }, nil, "bianco", "Metal")
		k:mark("Tip", { 0, 1.55, 0 })
	end
end

-- testa d'ascia nel piano YZ: il filo verso la direzione dir (-1 = -Z, 1 = +Z), centro della testa in y
local function axeBlade(k, y, dir, reach, half, t, c)
	local neck = 0.18
	local zn = dir * (neck + (reach - neck) * 0.25)
	k:box({ t, half * 0.9, reach - neck }, { 0, y, dir * (neck + (reach - neck) / 2) }, nil, c, "Metal")
	local fl = half * 0.6
	local zw = dir * (reach - (reach - neck) * 0.3)
	local wz = (reach - neck) * 0.6
	-- svasature sopra e sotto verso il filo
	if dir < 0 then
		k:wedge({ t, fl, wz }, { 0, y + half * 0.45 + fl / 2, zw }, { 0, 180, 0 }, c, "Metal")
		k:wedge({ t, fl, wz }, { 0, y - half * 0.45 - fl / 2, zw }, { 180, 0, 0 }, c, "Metal")
	else
		k:wedge({ t, fl, wz }, { 0, y + half * 0.45 + fl / 2, zw }, nil, c, "Metal")
		k:wedge({ t, fl, wz }, { 0, y - half * 0.45 - fl / 2, zw }, { 0, 0, 180 }, c, "Metal")
	end
	k:box({ t + 0.02, half * 0.9 + fl * 2, 0.07 }, { 0, y, dir * (reach - 0.03) }, nil, "bianco", "Metal")
	return zn
end

function R.axe(k, p)
	local v = pick(p.v, { "axe", "battle", "pick", "ice" })
	if v == "battle" then
		-- ascia da battaglia: doppia lama grande, manico di metallo fasciato, punta sopra
		k:cyl(3.5, 0.2, { 0, 0.9, 0 }, nil, 2, "Metal")
		k:cyl(1.1, 0.25, { 0, 0, 0 }, nil, 3, "Fabric")
		k:ball(0.32, { 0, -0.85, 0 }, 3, "Metal")
		k:box({ 0.3, 0.75, 0.42 }, { 0, 2.35, 0 }, nil, 3, "Metal")
		axeBlade(k, 2.35, -1, 1.15, 0.8, 0.1, 1)
		axeBlade(k, 2.35, 1, 1.15, 0.8, 0.1, 1)
		tipYZ(k, { 0, 2.95, 0 }, 0.3, 0.45, 0.12, 1, "Metal")
		k:mark("Tip", { 0, 2.35, -1.15 })
	elseif v == "pick" then
		-- piccone: testa curva con due punte
		k:cyl(3.1, 0.22, { 0, 0.85, 0 }, nil, 2, "Wood")
		k:box({ 0.3, 0.35, 0.34 }, { 0, 2.35, 0 }, nil, 1, "Metal")
		for s = -1, 1, 2 do
			bar(k, { 0, 2.45, 0 }, { 0, 2.38, s * 0.65 }, 0.2, 0.24, 1, "Metal", 0.06)
			bar(k, { 0, 2.38, s * 0.65 }, { 0, 2.12, s * 1.05 }, 0.16, 0.18, 1, "Metal", 0.05)
			local kk = k:at({ 0, 2.12, s * 1.05 }, rotTo(0, -0.6, s * 0.6))
			kk:wedge({ 0.16, 0.25, 0.09 }, { 0, 0.12, -0.045 }, nil, 1, "Metal")
			kk:wedge({ 0.16, 0.25, 0.09 }, { 0, 0.12, 0.045 }, { 0, 180, 0 }, 1, "Metal")
		end
		k:mark("Tip", { 0, 2.0, -1.2 })
	elseif v == "ice" then
		-- piccozza: manico di metallo con puntale, becco dentato davanti, paletta dietro, laccio
		k:cyl(2.6, 0.18, { 0, 0.6, 0 }, nil, 2, "Metal")
		k:box({ 0.22, 0.9, 0.24 }, { 0, -0.1, 0 }, nil, 3, "Rubber")
		k:box({ 0.12, 0.3, 0.12 }, { 0, -0.82, 0 }, nil, 1, "Metal")
		tipYZ(k, { 0, -1.05, 0 }, 0.12, 0.2, 0.1, 1, "Metal")
		k:box({ 0.2, 0.3, 0.3 }, { 0, 2.0, 0 }, nil, 1, "Metal")
		bar(k, { 0, 2.1, -0.1 }, { 0, 1.95, -0.65 }, 0.1, 0.16, 1, "Metal", 0.05)
		bar(k, { 0, 1.95, -0.65 }, { 0, 1.7, -0.95 }, 0.1, 0.12, 1, "Metal", 0.05)
		for i = 1, 3 do
			k:wedge({ 0.1, 0.08, 0.08 }, { 0, 1.84 - i * 0.02, -0.25 - i * 0.16 }, { 180, 0, 0 }, 1, "Metal")
		end
		k:box({ 0.08, 0.14, 0.45 }, { 0, 2.06, 0.3 }, { -12, 0, 0 }, 1, "Metal")
		k:box({ 0.45, 0.06, 0.25 }, { 0, 2.0, 0.6 }, { -20, 0, 0 }, 1, "Metal") -- paletta
		ring(k, "YZ", 0.12, -0.35, 0, 0.35, 0.15, 6, 0.04, 0.06, 3, "Fabric", 90, 450) -- laccio
		k:mark("Tip", { 0, 1.7, -0.98 })
	else
		-- ascia da boscaiolo: manico di legno, una lama svasata
		k:cyl(3.1, 0.22, { 0, 0.85, 0 }, nil, 2, "Wood")
		k:box({ 0.26, 0.6, 0.36 }, { 0, 2.3, 0 }, nil, 1, "Metal")
		k:box({ 0.24, 0.35, 0.18 }, { 0, 2.3, 0.25 }, nil, 1, "Metal")
		axeBlade(k, 2.3, -1, 0.95, 0.55, 0.09, 1)
		k:mark("Tip", { 0, 2.3, -0.95 })
	end
end

function R.hammer(k, p)
	local v = pick(p.v, { "hammer", "war", "mallet", "judge" })
	if v == "war" then
		-- martello da guerra: testa a blocco con fasce, spuntone sopra, manico fasciato
		k:cyl(2.6, 0.24, { 0, 0.6, 0 }, nil, 2, "Metal")
		k:cyl(1.0, 0.3, { 0, -0.05, 0 }, nil, 3, "Fabric")
		k:box({ 0.4, 0.3, 0.4 }, { 0, -0.7, 0 }, nil, 1, "Metal")
		k:box({ 0.95, 0.95, 1.6 }, { 0, 2.3, 0 }, nil, 1, "Metal")
		k:box({ 1.0, 1.0, 0.16 }, { 0, 2.3, -0.55 }, nil, 3, "Metal")
		k:box({ 1.0, 1.0, 0.16 }, { 0, 2.3, 0.55 }, nil, 3, "Metal")
		k:box({ 1.05, 1.05, 0.1 }, { 0, 2.3, -0.82 }, nil, 3, "Metal")
		k:box({ 1.05, 1.05, 0.1 }, { 0, 2.3, 0.82 }, nil, 3, "Metal")
		spike(k, { 0, 2.77, 0 }, { 0, 1, 0 }, 0.35, 0.5, 3, "Metal")
		k:mark("Tip", { 0, 2.3, -0.9 })
	elseif v == "mallet" then
		-- mazzuolo gigante: barile di legno con cerchi di ferro
		k:cyl(2.6, 0.24, { 0, 0.6, 0 }, nil, 2, "Wood")
		k:cyl(1.7, 1.1, { 0, 2.45, 0 }, { 90, 0, 0 }, 1, "Wood")
		k:cyl(0.14, 1.18, { 0, 2.45, -0.7 }, { 90, 0, 0 }, "ferro", "Metal")
		k:cyl(0.14, 1.18, { 0, 2.45, 0.7 }, { 90, 0, 0 }, "ferro", "Metal")
		k:cyl(0.06, 0.9, { 0, 2.45, -0.86 }, { 90, 0, 0 }, 3, "Wood")
		k:cyl(0.06, 0.9, { 0, 2.45, 0.86 }, { 90, 0, 0 }, 3, "Wood")
		k:ball(0.3, { 0, -0.75, 0 }, 2, "Wood")
		k:mark("Tip", { 0, 2.45, -0.9 })
	elseif v == "judge" then
		-- martelletto del giudice: piccolo, legno scuro, fasce d'oro
		k:cyl(1.2, 0.14, { 0, 0.2, 0 }, nil, 1, "Wood")
		k:ball(0.2, { 0, -0.42, 0 }, 1, "Wood")
		k:cyl(0.06, 0.18, { 0, 0.1, 0 }, nil, 3, "Metal")
		k:cyl(0.7, 0.36, { 0, 0.95, 0 }, { 90, 0, 0 }, 1, "Wood")
		k:cyl(0.12, 0.44, { 0, 0.95, -0.3 }, { 90, 0, 0 }, 1, "Wood")
		k:cyl(0.12, 0.44, { 0, 0.95, 0.3 }, { 90, 0, 0 }, 1, "Wood")
		k:cyl(0.05, 0.38, { 0, 0.95, -0.16 }, { 90, 0, 0 }, 3, "Metal")
		k:cyl(0.05, 0.38, { 0, 0.95, 0.16 }, { 90, 0, 0 }, 3, "Metal")
		k:mark("Tip", { 0, 0.95, -0.37 })
	else
		-- martello da carpentiere: faccia tonda davanti, granchio a due denti dietro
		k:cyl(2.5, 0.2, { 0, 0.55, 0 }, nil, 2, "Wood")
		k:box({ 0.26, 0.9, 0.28 }, { 0, -0.2, 0 }, nil, 3, "Rubber")
		k:box({ 0.3, 0.32, 0.5 }, { 0, 2.0, -0.1 }, nil, 1, "Metal")
		k:cyl(0.35, 0.36, { 0, 2.0, -0.45 }, { 90, 0, 0 }, 1, "Metal")
		for s = -1, 1, 2 do
			bar(k, { s * 0.06, 2.05, 0.12 }, { s * 0.07, 1.9, 0.55 }, 0.1, 0.2, 1, "Metal", 0.05)
			bar(k, { s * 0.07, 1.9, 0.55 }, { s * 0.08, 1.65, 0.75 }, 0.08, 0.14, 1, "Metal", 0.05)
		end
		k:mark("Tip", { 0, 2.0, -0.63 })
	end
end

function R.club(k, p)
	local v = pick(p.v, { "club", "bat", "baseball", "spiked", "bone" })
	if v == "bat" then
		-- mazza da cricket: lama piatta con dorso, manico fasciato
		k:cyl(1.3, 0.22, { 0, 0.05, 0 }, nil, 2, "Fabric")
		k:box({ 0.7, 2.2, 0.16 }, { 0, 1.85, 0.02 }, nil, 1, "Wood")
		k:box({ 0.32, 2.0, 0.14 }, { 0, 1.85, 0.12 }, nil, 1, "Wood")
		tipXY(k, { 0, 0.68, 0.02 }, 0.7, 0.16, 0.16, 1, "Wood")
		k:box({ 0.72, 0.12, 0.17 }, { 0, 1.15, 0.02 }, nil, 3, nil)
		k:mark("Tip", { 0, 2.95, 0 })
	elseif v == "baseball" then
		-- mazza da baseball: cilindri sempre piu' grossi, pomello, nastro
		k:cyl(0.12, 0.34, { 0, -0.62, 0 }, nil, 1, "Wood")
		k:cyl(0.95, 0.2, { 0, -0.1, 0 }, nil, 2, "Fabric")
		k:cyl(0.6, 0.24, { 0, 0.65, 0 }, nil, 1, "Wood")
		k:cyl(0.6, 0.3, { 0, 1.2, 0 }, nil, 1, "Wood")
		k:cyl(0.6, 0.36, { 0, 1.75, 0 }, nil, 1, "Wood")
		k:cyl(0.8, 0.42, { 0, 2.43, 0 }, nil, 1, "Wood")
		k:ball(0.42, { 0, 2.83, 0 }, 1, "Wood")
		k:box({ 0.02, 0.45, 0.2 }, { -0.21, 2.0, 0 }, nil, 3, nil) -- marchio
		k:mark("Tip", { 0, 3.0, 0 })
	elseif v == "spiked" then
		-- mazza chiodata: legno grosso pieno di chiodi
		k:cyl(1.2, 0.26, { 0, 0, 0 }, nil, 2, "Fabric")
		k:cyl(0.9, 0.36, { 0, 1.0, 0 }, nil, 1, "Wood")
		k:cyl(1.3, 0.5, { 0, 2.05, 0 }, nil, 1, "Wood")
		k:ball(0.5, { 0, 2.7, 0 }, 1, "Wood")
		local n = 0
		for row = 0, 2 do
			for j = 0, 3 do
				local a = math.rad(j * 90 + row * 45)
				local y = 1.65 + row * 0.42
				local dx, dz = math.cos(a), math.sin(a)
				rod(k, { dx * 0.15, y, dz * 0.15 }, { dx * 0.5, y + 0.04, dz * 0.5 }, 0.07, "ferro", "Metal")
				n = n + 1
			end
		end
		rod(k, { 0, 2.8, 0 }, { 0, 3.15, 0 }, 0.07, "ferro", "Metal")
		k:mark("Tip", { 0, 3.15, 0 })
	elseif v == "bone" then
		-- osso gigante da cartone animato
		k:cyl(2.6, 0.38, { 0, 0.95, 0 }, nil, "osso", nil)
		k:ball(0.6, { -0.22, -0.4, 0 }, "osso", nil)
		k:ball(0.6, { 0.22, -0.4, 0 }, "osso", nil)
		k:ball(0.7, { -0.27, 2.35, 0 }, "osso", nil)
		k:ball(0.7, { 0.27, 2.35, 0 }, "osso", nil)
		k:cyl(0.5, 0.48, { 0, 2.0, 0 }, nil, "osso", nil)
		k:mark("Tip", { 0, 2.7, 0 })
	else
		-- clava da cavernicolo: legno che si ingrossa, nodi
		k:cyl(1.3, 0.28, { 0, 0, 0 }, nil, 1, "Wood")
		k:cyl(0.7, 0.42, { 0, 0.9, 0.02 }, { 4, 0, 0 }, 1, "Wood")
		k:cyl(0.7, 0.6, { 0, 1.5, 0.05 }, { 4, 0, 0 }, 1, "Wood")
		k:cyl(0.7, 0.78, { 0, 2.1, 0.08 }, { 4, 0, 0 }, 1, "Wood")
		k:ball(0.85, { 0, 2.55, 0.1 }, 1, "Wood")
		k:ball(0.3, { 0.32, 1.7, -0.2 }, 2, "Wood")
		k:ball(0.34, { -0.35, 2.2, 0.15 }, 2, "Wood")
		k:ball(0.28, { 0.1, 2.4, -0.42 }, 2, "Wood")
		k:box({ 0.32, 0.18, 0.32 }, { 0, -0.2, 0 }, { 0, 30, 0 }, 3, "Fabric") -- laccio
		k:mark("Tip", { 0, 2.95, 0.1 })
	end
end

function R.mace(k, p)
	local v = pick(p.v, { "mace", "morningstar", "flail" })
	if v == "morningstar" then
		k:cyl(2.2, 0.24, { 0, 0.4, 0 }, nil, 2, "Wood")
		k:cyl(0.25, 0.32, { 0, -0.7, 0 }, nil, 3, "Metal")
		k:cyl(0.25, 0.3, { 0, 1.5, 0 }, nil, 3, "Metal")
		k:ball(0.9, { 0, 2.1, 0 }, 1, "Metal")
		local dirs = { { 1, 0, 0 }, { -1, 0, 0 }, { 0, 0, 1 }, { 0, 0, -1 }, { 0, 1, 0 }, { 0.7, 0.7, 0.7 }, { -0.7, 0.7, -0.7 }, { 0.7, -0.5, -0.7 }, { -0.7, -0.5, 0.7 } }
		for i = 1, #dirs do
			local d = dirs[i]
			local L = math.sqrt(d[1] * d[1] + d[2] * d[2] + d[3] * d[3])
			local u = { d[1] / L, d[2] / L, d[3] / L }
			spike(k, { u[1] * 0.38, 2.1 + u[2] * 0.38, u[3] * 0.38 }, u, 0.16, 0.38, 3, "Metal")
		end
		k:mark("Tip", { 0, 2.95, 0 })
	elseif v == "flail" then
		-- flagello: manico, catena, palla chiodata che pende di lato
		k:cyl(1.5, 0.24, { 0, 0.15, 0 }, nil, 2, "Wood")
		k:cyl(0.2, 0.3, { 0, 0.95, 0 }, nil, 3, "Metal")
		local pts = { { 0, 1.05, 0 }, { 0.15, 1.3, 0 }, { 0.32, 1.52, 0 }, { 0.52, 1.68, 0 }, { 0.75, 1.75, 0 } }
		for i = 1, #pts - 1 do
			local a, b = pts[i], pts[i + 1]
			local kk = k:at(mid(a, b), rotTo(b[1] - a[1], b[2] - a[2], b[3] - a[3]))
			if i % 2 == 0 then
				kk:box({ 0.05, 0.3, 0.14 }, nil, nil, "ferro", "Metal")
			else
				kk:box({ 0.14, 0.3, 0.05 }, nil, nil, "ferro", "Metal")
			end
		end
		local c = { 1.1, 1.75, 0 }
		k:ball(0.65, c, 1, "Metal")
		local dirs = { { 1, 0, 0 }, { 0, 1, 0 }, { 0, -1, 0 }, { 0, 0, 1 }, { 0, 0, -1 }, { 0.7, 0.7, 0 }, { 0.7, -0.7, 0 } }
		for i = 1, #dirs do
			local d = dirs[i]
			local L = math.sqrt(d[1] * d[1] + d[2] * d[2] + d[3] * d[3])
			local u = { d[1] / L, d[2] / L, d[3] / L }
			spike(k, { c[1] + u[1] * 0.27, c[2] + u[2] * 0.27, c[3] + u[3] * 0.27 }, u, 0.12, 0.3, 3, "Metal")
		end
		k:mark("Tip", { 1.45, 1.75, 0 })
	else
		-- mazza ferrata: testa a flange
		k:cyl(2.2, 0.22, { 0, 0.4, 0 }, nil, 2, "Metal")
		k:cyl(0.9, 0.28, { 0, -0.1, 0 }, nil, 3, "Fabric")
		k:ball(0.34, { 0, -0.7, 0 }, 2, "Metal")
		k:cyl(0.9, 0.34, { 0, 2.0, 0 }, nil, 1, "Metal")
		for i = 0, 5 do
			local a = i * 60
			local kk = k:at({ 0, 2.0, 0 }, { 0, a, 0 })
			kk:box({ 0.08, 0.6, 0.32 }, { 0, 0, -0.27 }, nil, 1, "Metal")
			kk:wedge({ 0.08, 0.25, 0.32 }, { 0, 0.42, -0.27 }, { 0, 180, 0 }, 1, "Metal")
			kk:wedge({ 0.08, 0.25, 0.32 }, { 0, -0.42, -0.27 }, { 180, 0, 0 }, 1, "Metal")
		end
		k:ball(0.3, { 0, 2.5, 0 }, 3, "Metal")
		k:mark("Tip", { 0, 2.65, 0 })
	end
end

return R
