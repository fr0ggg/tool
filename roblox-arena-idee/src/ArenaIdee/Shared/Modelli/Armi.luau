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

-- spada a pixel (stile a cubetti dei videogiochi): impugnatura 2, lama 1 con la riga chiara 3 e il bordo scuro
local function pixelSword(k)
	local u = 0.25
	k:box({ u, u * 3, u }, { 0, 0, 0 }, nil, 2) -- impugnatura
	k:box({ u * 2, u, u }, { 0, -u * 2, 0 }, nil, 1) -- pomolo
	k:box({ u * 5, u, u }, { 0, u * 2, 0 }, nil, 2) -- guardia
	k:box({ u, u, u }, { -u * 3, u * 2, 0 }, nil, 1)
	k:box({ u, u, u }, { u * 3, u * 2, 0 }, nil, 1)
	-- lama a colonne di cubetti che finiscono a gradini
	k:box({ u, u * 11, u }, { -u, u * 8, 0 }, nil, 1)
	k:box({ u, u * 12, u * 1.02 }, { 0, u * 8.5, 0 }, nil, 3)
	k:box({ u, u * 11, u }, { u, u * 8, 0 }, nil, 1)
	k:box({ u * 0.5, u * 10, u * 0.9 }, { -u * 1.75, u * 7.5, 0 }, nil, "nero")
	k:box({ u * 0.5, u * 10, u * 0.9 }, { u * 1.75, u * 7.5, 0 }, nil, "nero")
	k:box({ u, u, u * 0.9 }, { -u, u * 14, 0 }, nil, "nero")
	k:box({ u, u, u * 0.9 }, { u, u * 14, 0 }, nil, "nero")
	k:box({ u, u, u }, { 0, u * 15, 0 }, nil, 1)
	k:box({ u, u, u * 0.9 }, { 0, u * 16, 0 }, nil, "nero")
	k:mark("Tip", { 0, u * 16.5, 0 })
end

function R.sword(k, p)
	if p.v == "pixel" then
		pixelSword(k)
		return
	end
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
	local v = pick(p.v, { "axe", "battle", "pick", "ice", "pixel" })
	if v == "pixel" then
		-- piccone a pixel: manico a cubetti, testa ad arco fatta a gradini
		local u = 0.25
		k:box({ u, u * 13, u }, { 0, u * 4.5, 0 }, nil, 2)
		k:box({ u * 1.02, u, u * 1.02 }, { 0, u * 2, 0 }, nil, "nero")
		k:box({ u * 1.02, u, u * 1.02 }, { 0, u * 7, 0 }, nil, "nero")
		k:box({ u, u, u * 5 }, { 0, u * 12, 0 }, nil, 1)
		k:box({ u * 1.02, u, u * 3 }, { 0, u * 13, 0 }, nil, "nero")
		k:box({ u * 1.02, u * 0.5, u * 3 }, { 0, u * 12.25, 0 }, nil, 3)
		for s = -1, 1, 2 do
			k:box({ u, u, u }, { 0, u * 12, s * u * 3 }, nil, "nero")
			k:box({ u, u, u }, { 0, u * 11, s * u * 3 }, nil, 1)
			k:box({ u, u, u }, { 0, u * 11, s * u * 4 }, nil, "nero")
			k:box({ u, u * 2, u }, { 0, u * 9.5, s * u * 4 }, nil, 1)
			k:box({ u, u, u }, { 0, u * 8, s * u * 4 }, nil, "nero")
		end
		k:mark("Tip", { 0, u * 8, -u * 4 })
	elseif v == "battle" then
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
		tipXY(k:at({ 0, 0.68, 0.02 }, { 0, 0, 180 }), { 0, 0, 0 }, 0.7, 0.16, 0.16, 1, "Wood")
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

-- ===================================================================== aste

function R.spear(k, p)
	local v = pick(p.v, { "spear", "trident", "halberd", "naginata", "lance" })
	if v == "lance" then
		-- lancia da cavaliere: grande cono a strisce, rondella che protegge la mano
		k:cyl(1.6, 0.26, { 0, -0.5, 0 }, nil, 2, "Wood")
		k:cyl(0.3, 0.4, { 0, -1.35, 0 }, nil, 2, "Wood")
		k:cyl(0.12, 1.3, { 0, 0.42, 0 }, nil, 2, "Metal") -- rondella
		k:cyl(0.3, 0.9, { 0, 0.6, 0 }, nil, 2, "Metal")
		local ds = { 0.62, 0.52, 0.42, 0.32, 0.23, 0.15 }
		for i = 1, #ds do
			k:cyl(0.95, ds[i], { 0, 0.75 + (i - 0.5) * 0.92, 0 }, nil, (i % 2 == 0) and 3 or 1, "Wood")
		end
		k:ball(0.15, { 0, 6.3, 0 }, 1, "Wood")
		k:mark("Tip", { 0, 6.4, 0 })
		return
	end
	local shaftC, shaftM = 2, "Wood"
	if v == "trident" then
		shaftC, shaftM = 2, "Metal"
	end
	k:cyl(6.4, 0.2, { 0, 1.0, 0 }, nil, shaftC, shaftM)
	k:cyl(0.25, 0.26, { 0, -2.25, 0 }, nil, 3, "Metal") -- puntale
	k:cyl(0.9, 0.25, { 0, 0, 0 }, nil, 3, "Fabric") -- impugnatura
	if v == "trident" then
		k:cyl(0.3, 0.3, { 0, 4.25, 0 }, nil, 3, "Metal")
		k:box({ 1.15, 0.16, 0.16 }, { 0, 4.45, 0 }, nil, 1, "Metal")
		for i = -1, 1 do
			local h = (i == 0) and 1.1 or 0.75
			k:box({ 0.12, h, 0.12 }, { i * 0.5, 4.45 + h / 2, 0 }, nil, 1, "Metal")
			tipXY(k, { i * 0.5, 4.45 + h + 0.17, 0 }, 0.3, 0.34, 0.1, 1, "Metal")
		end
		k:mark("Tip", { 0, 5.9, 0 })
	elseif v == "halberd" then
		k:cyl(0.3, 0.27, { 0, 4.2, 0 }, nil, 3, "Metal")
		k:box({ 0.14, 0.9, 0.14 }, { 0, 4.75, 0 }, nil, 1, "Metal")
		tipYZ(k, { 0, 5.55, 0 }, 0.22, 0.7, 0.12, 1, "Metal")
		k:box({ 0.2, 0.7, 0.3 }, { 0, 4.6, 0 }, nil, 1, "Metal")
		axeBlade(k, 4.6, -1, 1.05, 0.7, 0.08, 1)
		-- uncino dietro
		bar(k, { 0, 4.6, 0.1 }, { 0, 4.65, 0.55 }, 0.08, 0.2, 1, "Metal", 0.05)
		local kk = k:at({ 0, 4.65, 0.55 }, rotTo(0, 0.5, 0.5))
		kk:wedge({ 0.08, 0.4, 0.2 }, { 0, 0.2, 0 }, nil, 1, "Metal")
		k:mark("Tip", { 0, 5.9, 0 })
	elseif v == "naginata" then
		for i = 0, 2 do
			k:cyl(0.1, 0.24, { 0, 1.6 + i * 1.0, 0 }, nil, 3, "Metal")
		end
		k:cyl(0.08, 0.55, { 0, 4.25, 0 }, nil, 3, "Metal") -- tsuba
		k:box({ 0.12, 0.25, 0.26 }, { 0, 4.4, 0 }, nil, 3, "Metal")
		local endp, ang = chainYZ(k, { 0, 4.5, 0 }, 0, 3, 0.55, 9, function(kk, len, i)
			local w = 0.26 + i * 0.05
			kk:box({ 0.07, len + 0.05, w }, { 0, len / 2, 0.02 - (w - 0.26) / 2 }, nil, 1, "Metal")
			kk:box({ 0.075, len + 0.05, 0.05 }, { 0, len / 2, -w + 0.15 - (w - 0.26) / 2 + 0.0 }, nil, "bianco", "Metal")
		end)
		local kt = k:at(endp, { ang - 9, 0, 0 })
		kt:wedge({ 0.07, 0.55, 0.41 }, { 0, 0.27, -0.055 }, nil, 1, "Metal")
		k:mark("Tip", { 0, endp[2] + 0.5, endp[3] + 0.1 })
	else
		k:cyl(0.4, 0.27, { 0, 4.35, 0 }, nil, 1, "Metal") -- gorbia
		local kk = k:at({ 0, 4.72, 0 }, { 0, 0, 180 })
		tipXY(kk, { 0, 0, 0 }, 0.55, 0.3, 0.08, 1, "Metal")
		tipXY(k, { 0, 5.27, 0 }, 0.55, 0.8, 0.08, 1, "Metal")
		k:box({ 0.06, 0.95, 0.1 }, { 0, 5.1, 0 }, nil, "bianco", "Metal")
		k:box({ 0.3, 0.12, 0.3 }, { 0, 4.12, 0 }, nil, 3, "Fabric") -- nappa
		for i = -1, 1 do
			k:box({ 0.08, 0.5, 0.08 }, { i * 0.1, 3.85, 0 }, { 0, 0, i * 12 }, 3, "Fabric")
		end
		k:mark("Tip", { 0, 5.7, 0 })
	end
end

function R.scythe(k, p)
	-- manico leggermente curvo, impugnatura a meta', lama lunga che pende verso il basso
	k:cyl(3.2, 0.22, { 0, 0.0, 0 }, nil, 2, "Wood")
	rod(k, { 0, 1.55, 0 }, { 0, 4.3, 0.18 }, 0.22, 2, "Wood", 0.1)
	k:cyl(0.3, 0.28, { 0, -1.7, 0 }, nil, 3, "Metal")
	rod(k, { 0, 1.0, 0 }, { 0, 1.15, -0.55 }, 0.14, 2, "Wood") -- manetta
	k:box({ 0.3, 0.35, 0.36 }, { 0, 4.25, 0.15 }, nil, 3, "Metal") -- collare
	local endp, ang = chainYZ(k, { 0, 4.35, 0.15 }, -95, 6, 0.55, -10, function(kk, len, i)
		local w = 0.68 - i * 0.075
		kk:box({ 0.06, len + 0.04, w }, { 0, len / 2, -w / 2 + 0.06 }, nil, 1, "Metal")
		kk:box({ 0.065, len + 0.04, 0.06 }, { 0, len / 2, -w + 0.08 }, nil, "bianco", "Metal")
	end)
	local kt = k:at(endp, { ang + 10, 0, 0 })
	kt:wedge({ 0.06, 0.55, 0.23 }, { 0, 0.27, -0.115 + 0.06 }, nil, 1, "Metal")
	k:mark("Tip", { 0, endp[2] - 0.3, endp[3] - 0.3 })
end

function R.staff(k, p)
	local v = pick(p.v, { "staff", "bo", "orb", "crystal", "nature" })
	if v == "bo" then
		k:cyl(6.0, 0.22, { 0, 0.2, 0 }, nil, 1, "Wood")
		k:cyl(0.25, 0.25, { 0, -2.6, 0 }, nil, 3, "Metal")
		k:cyl(0.25, 0.25, { 0, 3.0, 0 }, nil, 3, "Metal")
		k:cyl(0.1, 0.24, { 0, -2.3, 0 }, nil, 3, "Metal")
		k:cyl(0.1, 0.24, { 0, 2.7, 0 }, nil, 3, "Metal")
		k:cyl(1.0, 0.25, { 0, 0, 0 }, nil, 2, "Fabric")
		k:mark("Tip", { 0, 3.2, 0 })
		return
	end
	k:cyl(1.0, 0.27, { 0, 0, 0 }, nil, 2, "Fabric")
	if v == "orb" then
		k:cyl(5.4, 0.2, { 0, 1.0, 0 }, nil, 1, "Wood")
		k:cyl(0.3, 0.3, { 0, 3.6, 0 }, nil, 2, "Metal")
		k:ball(0.75, { 0, 4.25, 0 }, 3, "Neon")
		for i = 0, 2 do
			local a = math.rad(i * 120)
			local dx, dz = math.cos(a), math.sin(a)
			bar(k, { dx * 0.1, 3.7, dz * 0.1 }, { dx * 0.42, 4.05, dz * 0.42 }, 0.08, 0.08, 2, "Metal", 0.04)
			bar(k, { dx * 0.42, 4.05, dz * 0.42 }, { dx * 0.3, 4.65, dz * 0.3 }, 0.07, 0.07, 2, "Metal", 0.04)
		end
		k:light({ 0, 4.25, 0 }, 3, 10, 1.5)
		k:mark("Tip", { 0, 4.65, 0 })
	elseif v == "crystal" then
		k:cyl(5.4, 0.2, { 0, 1.0, 0 }, nil, 1, "Wood")
		k:cyl(0.25, 0.34, { 0, 3.65, 0 }, nil, 2, "Metal")
		for i = 0, 3 do
			local a = math.rad(i * 90 + 45)
			local dx, dz = math.cos(a), math.sin(a)
			bar(k, { dx * 0.12, 3.7, dz * 0.12 }, { dx * 0.3, 4.2, dz * 0.3 }, 0.07, 0.07, 2, "Metal", 0.04)
		end
		k:box({ 0.38, 0.8, 0.38 }, { 0, 4.3, 0 }, { 0, 45, 0 }, 3, "Neon", 0.15)
		spike(k, { 0, 4.7, 0 }, { 0, 1, 0 }, 0.27, 0.45, 3, "Neon")
		spike(k, { 0, 3.9, 0 }, { 0, -1, 0 }, 0.27, 0.3, 3, "Neon")
		k:box({ 0.16, 0.4, 0.16 }, { 0.3, 4.05, 0 }, { 0, 45, -25 }, 3, "Neon", 0.15)
		k:box({ 0.14, 0.34, 0.14 }, { -0.28, 4.0, 0.08 }, { 0, 45, 25 }, 3, "Neon", 0.15)
		k:light({ 0, 4.3, 0 }, 3, 10, 1.5)
		k:mark("Tip", { 0, 5.15, 0 })
	elseif v == "nature" then
		-- bastone di legno nodoso con rami e foglie
		rod(k, { 0, -2.0, 0 }, { 0.05, 1.2, 0 }, 0.24, 1, "Wood")
		rod(k, { 0.05, 1.2, 0 }, { -0.05, 3.4, 0.05 }, 0.22, 1, "Wood", 0.1)
		k:ball(0.3, { 0.04, 1.2, 0 }, 1, "Wood")
		rod(k, { -0.05, 3.4, 0.05 }, { -0.35, 4.1, 0 }, 0.14, 1, "Wood", 0.08)
		rod(k, { -0.05, 3.4, 0.05 }, { 0.3, 4.2, 0.1 }, 0.14, 1, "Wood", 0.08)
		rod(k, { -0.05, 3.4, 0.05 }, { 0, 4.3, -0.25 }, 0.12, 1, "Wood", 0.08)
		local leaves = { { -0.45, 4.15, 0.1, 30 }, { -0.25, 4.25, -0.2, -20 }, { 0.4, 4.3, 0.05, -35 }, { 0.15, 4.4, 0.3, 15 }, { 0, 4.45, -0.35, 5 }, { 0.25, 3.7, -0.1, -60 }, { -0.3, 3.6, 0.2, 60 } }
		for i = 1, #leaves do
			local l = leaves[i]
			k:box({ 0.3, 0.42, 0.05 }, { l[1], l[2], l[3] }, { 20 * (i % 3 - 1), l[4] * 2, l[4] }, "foglia", "Grass")
		end
		k:ball(0.24, { 0, 4.05, 0 }, 3, "Neon")
		k:light({ 0, 4.05, 0 }, 3, 8, 1)
		k:mark("Tip", { 0, 4.4, 0 })
	else
		-- bastone da mago con il ricciolo in cima
		k:cyl(5.4, 0.2, { 0, 1.0, 0 }, nil, 1, "Wood")
		k:ball(0.3, { 0, 2.2, 0 }, 1, "Wood")
		ring(k, "YZ", 0, 3.95, -0.4, 0.4, 0.4, 7, 0.17, 0.17, 1, "Wood", 90, -170)
		k:ball(0.3, { 0, 3.95, -0.4 }, 3, "Neon")
		k:light({ 0, 3.95, -0.4 }, 3, 8, 1)
		k:mark("Tip", { 0, 4.4, -0.4 })
	end
end

function R.wand(k, p)
	local v = pick(p.v, { "wand", "star", "bone" })
	if v == "star" then
		k:cyl(1.2, 0.08, { 0, 0.25, 0 }, nil, 1, nil)
		k:cyl(0.4, 0.12, { 0, -0.15, 0 }, nil, 2, nil)
		k:cyl(0.06, 0.24, { 0, 1.0, 0 }, { 90, 0, 0 }, 3, "Neon")
		for i = 0, 4 do
			local a = 90 + 72 * i
			local r = math.rad(a)
			local kk = k:at({ math.cos(r) * 0.08, 1.0 + math.sin(r) * 0.08, 0 }, { 0, 0, a - 90 })
			tipXY(kk, { 0, 0.12, 0 }, 0.17, 0.25, 0.06, 3, "Neon")
		end
		k:sparkles({ 0, 1.0, 0 }, 3)
		k:mark("Tip", { 0, 1.25, 0 })
	elseif v == "bone" then
		k:cyl(1.0, 0.1, { 0, 0.15, 0 }, nil, "osso", nil)
		k:ball(0.14, { -0.05, -0.38, 0 }, "osso", nil)
		k:ball(0.14, { 0.05, -0.38, 0 }, "osso", nil)
		k:ball(0.14, { 0, 0.3, 0 }, "osso", nil)
		k:ball(0.3, { 0, 0.85, 0 }, "osso", nil) -- teschietto
		k:box({ 0.18, 0.1, 0.18 }, { 0, 0.69, -0.02 }, nil, "osso", nil)
		k:ball(0.08, { -0.06, 0.87, -0.12 }, "nero", nil)
		k:ball(0.08, { 0.06, 0.87, -0.12 }, "nero", nil)
		k:ball(0.07, { 0, 0.85, 0 }, 3, "Neon")
		k:mark("Tip", { 0, 1.0, 0 })
	else
		k:cyl(0.5, 0.13, { 0, -0.1, 0 }, nil, 2, "Wood")
		k:ball(0.15, { 0, -0.36, 0 }, 2, "Wood")
		k:cyl(0.05, 0.16, { 0, 0.17, 0 }, nil, 2, "Wood")
		k:cyl(0.85, 0.08, { 0, 0.6, 0 }, nil, 1, "Wood")
		k:cyl(0.12, 0.08, { 0, 1.08, 0 }, nil, "bianco", "Neon")
		k:sparkles({ 0, 1.12, 0 }, 3)
		k:mark("Tip", { 0, 1.15, 0 })
	end
end

function R.whip(k, p)
	local v = pick(p.v, { "whip", "chain", "vine" })
	if v == "chain" then
		k:cyl(0.85, 0.2, { 0, 0, 0 }, nil, 2, "Metal")
		for i = 0, 2 do
			k:cyl(0.06, 0.24, { 0, -0.25 + i * 0.25, 0 }, nil, 3, "Metal")
		end
		k:ball(0.24, { 0, -0.48, 0 }, 2, "Metal")
		k:cyl(0.1, 0.26, { 0, 0.45, 0 }, nil, 2, "Metal")
		local endp = chainYZ(k, { 0, 0.5, 0 }, 0, 6, 0.17, -24, function(kk, len, i)
			if i % 2 == 0 then
				kk:box({ 0.03, len + 0.04, 0.1 }, { 0, len / 2, 0 }, nil, 1, "Metal")
			else
				kk:box({ 0.1, len + 0.04, 0.03 }, { 0, len / 2, 0 }, nil, 1, "Metal")
			end
		end)
		k:ball(0.16, endp, 1, "Metal")
		k:mark("Tip", endp)
	elseif v == "vine" then
		rod(k, { 0, -0.45, 0 }, { 0.03, 0.45, 0 }, 0.2, 2, "Wood")
		ring(k, "XZ", 0, -0.2, 0, 0.11, 0.11, 5, 0.05, 0.05, 1, "Grass")
		ring(k, "XZ", 0, 0.15, 0, 0.11, 0.11, 5, 0.05, 0.05, 1, "Grass")
		local endp = chainYZ(k, { 0.03, 0.45, 0 }, 0, 5, 0.22, -30, function(kk, len, i)
			kk:box({ 0.07, len + 0.04, 0.07 }, { 0, len / 2, 0 }, nil, 1, "Grass")
			if i % 2 == 1 then
				kk:box({ 0.2, 0.12, 0.03 }, { 0.1, len / 2, 0 }, { 0, 0, -30 }, 1, "Grass")
			end
		end)
		k:box({ 0.18, 0.12, 0.03 }, { -0.12, 0.3, 0 }, { 0, 0, 30 }, 1, "Grass")
		k:mark("Tip", endp)
	else
		k:cyl(0.85, 0.18, { 0, 0, 0 }, nil, 2, "Fabric")
		for i = 0, 3 do
			k:box({ 0.14, 0.14, 0.14 }, { 0, -0.3 + i * 0.2, 0 }, { 45, 0, 0 }, 2, "Fabric")
		end
		k:ball(0.24, { 0, -0.47, 0 }, 3, "Metal")
		k:cyl(0.08, 0.22, { 0, 0.45, 0 }, nil, 3, "Metal")
		local endp = chainYZ(k, { 0, 0.48, 0 }, 0, 6, 0.2, -28, function(kk, len, i)
			local d = 0.12 - i * 0.012
			kk:box({ d, len + 0.03, d }, { 0, len / 2, 0 }, nil, 1, "Fabric")
		end)
		k:mark("Tip", endp)
	end
end

function R.nunchaku(k, p)
	k:cyl(1.0, 0.2, { 0, 0.15, 0 }, nil, 1, "Wood")
	k:cyl(0.08, 0.22, { 0, -0.35, 0 }, nil, 3, "Metal")
	k:cyl(0.08, 0.22, { 0, 0.65, 0 }, nil, 3, "Metal")
	k:cyl(0.3, 0.21, { 0, 0.05, 0 }, nil, 2, "Fabric")
	-- catena
	local pts = { { 0, 0.69, 0 }, { 0.09, 0.82, 0 }, { 0.22, 0.86, 0 }, { 0.34, 0.8, 0 }, { 0.4, 0.68, 0 } }
	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]
		local kk = k:at(mid(a, b), rotTo(b[1] - a[1], b[2] - a[2], b[3] - a[3]))
		if i % 2 == 0 then
			kk:box({ 0.03, 0.16, 0.08 }, nil, nil, "ferro", "Metal")
		else
			kk:box({ 0.08, 0.16, 0.03 }, nil, nil, "ferro", "Metal")
		end
	end
	-- secondo bastone che pende
	local a, b = { 0.4, 0.66, 0 }, { 0.62, -0.32, 0.05 }
	rod(k, a, b, 0.2, 1, "Wood")
	local d = { (b[1] - a[1]) / dist(a, b), (b[2] - a[2]) / dist(a, b), (b[3] - a[3]) / dist(a, b) }
	rod(k, a, { a[1] + d[1] * 0.08, a[2] + d[2] * 0.08, a[3] + d[3] * 0.08 }, 0.22, 3, "Metal", 0.04)
	rod(k, b, { b[1] - d[1] * 0.08, b[2] - d[2] * 0.08, b[3] - d[3] * 0.08 }, 0.22, 3, "Metal", 0.04)
	k:mark("Tip", b)
end

function R.glove(k, p)
	local v = pick(p.v, { "boxing", "claw", "gauntlet", "hand", "finger", "thumb", "thumb_down" })
	if v == "finger" then
		-- mano col dito indice alzato (manone di gommapiuma da stadio): pugno chiuso, indice dritto verso +Y
		k:cyl(0.5, 0.62, { 0, -0.25, 0 }, nil, 2, "Fabric")
		k:cyl(0.12, 0.7, { 0, 0.02, 0 }, nil, 3, "Fabric")
		k:box({ 0.9, 0.75, 0.62 }, { 0, 0.45, 0 }, nil, 1, "Fabric")
		for i = 0, 2 do
			local x = -0.05 + i * 0.22
			k:cyl(0.22, 0.26, { x, 0.62, -0.3 }, { 0, 0, 90 }, 1, "Fabric") -- dita piegate
			k:ball(0.26, { x, 0.82, -0.22 }, 1, "Fabric")
		end
		k:box({ 0.55, 0.22, 0.24 }, { 0.02, 0.36, -0.36 }, { 0, 0, 12 }, 1, "Fabric") -- pollice sopra le dita
		k:cyl(1.0, 0.28, { -0.3, 1.25, 0 }, nil, 1, "Fabric") -- indice
		k:ball(0.28, { -0.3, 1.75, 0 }, 1, "Fabric")
		k:box({ 0.18, 0.2, 0.04 }, { -0.3, 1.66, -0.13 }, nil, 3, "Fabric") -- unghia
		k:box({ 0.2, 0.03, 0.29 }, { -0.3, 1.2, 0 }, nil, 2, "Fabric")
		k:mark("Tip", { -0.3, 1.9, 0 })
	elseif v == "thumb" or v == "thumb_down" then
		-- pollice in su (o in giu'): pugno di lato con le quattro dita piegate davanti, il pollice dritto
		local h = k
		if v == "thumb_down" then
			h = k:at({ 0, 0, 0 }, { 0, 0, 180 })
		end
		h:cyl(0.5, 0.62, { 0, -0.25, 0 }, nil, 2, "Fabric")
		h:cyl(0.12, 0.7, { 0, 0.02, 0 }, nil, 3, "Fabric")
		h:box({ 0.62, 0.95, 0.75 }, { 0, 0.55, 0.05 }, nil, 1, "Fabric")
		for i = 0, 3 do
			h:cyl(0.6, 0.24, { 0.02, 0.2 + i * 0.22, -0.36 }, { 0, 0, 90 }, 1, "Fabric") -- dita piegate
		end
		h:box({ 0.1, 0.8, 0.04 }, { 0.02, 0.53, -0.49 }, nil, 2, "Fabric")
		h:cyl(0.6, 0.3, { -0.05, 1.25, -0.12 }, { 0, 0, 8 }, 1, "Fabric") -- pollice
		h:ball(0.3, { -0.09, 1.55, -0.12 }, 1, "Fabric")
		h:box({ 0.2, 0.18, 0.04 }, { -0.08, 1.48, -0.27 }, { 0, 0, 8 }, 3, "Fabric")
		if v == "thumb_down" then
			k:mark("Tip", { 0.09, -1.6, -0.12 })
		else
			k:mark("Tip", { -0.09, 1.7, -0.12 })
		end
	elseif v == "claw" then
		k:box({ 0.5, 0.7, 0.5 }, { 0, -0.15, 0 }, nil, 2, "Metal")
		k:box({ 0.54, 0.12, 0.54 }, { 0, -0.45, 0 }, nil, 3, "Metal")
		k:box({ 0.46, 0.35, 0.4 }, { 0, 0.32, 0 }, nil, "nero", "Fabric")
		k:box({ 0.5, 0.14, 0.2 }, { 0, 0.48, 0.05 }, nil, 2, "Metal")
		for i = -1, 1 do
			k:box({ 0.04, 0.85, 0.1 }, { i * 0.16, 0.95, 0.05 }, nil, 1, "Metal")
			tipYZ(k, { i * 0.16, 1.5, 0.05 }, 0.1, 0.25, 0.04, 1, "Metal")
		end
		k:mark("Tip", { 0, 1.62, 0.05 })
	elseif v == "gauntlet" then
		k:cyl(0.55, 0.6, { 0, -0.35, 0 }, nil, 1, "Metal")
		k:cyl(0.1, 0.68, { 0, -0.6, 0 }, nil, 3, "Metal")
		k:box({ 0.55, 0.4, 0.38 }, { 0, 0.12, 0 }, nil, 1, "Metal")
		k:box({ 0.5, 0.22, 0.12 }, { 0, 0.1, 0.22 }, nil, 3, "Metal")
		for i = 0, 3 do
			local x = -0.21 + i * 0.14
			k:box({ 0.12, 0.2, 0.4 }, { x, 0.42, -0.02 }, nil, 1, "Metal")
			k:box({ 0.12, 0.22, 0.12 }, { x, 0.32, -0.25 }, nil, 1, "Metal")
			spike(k, { x, 0.52, 0.02 }, { 0, 1, 0 }, 0.07, 0.14, 3, "Metal")
		end
		k:box({ 0.14, 0.3, 0.2 }, { -0.33, 0.2, -0.12 }, { 0, 0, 15 }, 1, "Metal")
		k:mark("Tip", { 0, 0.6, 0 })
	elseif v == "hand" then
		-- mano gigante di gommapiuma, aperta
		k:cyl(0.5, 0.6, { 0, -0.25, 0 }, nil, 2, "Fabric")
		k:box({ 0.95, 0.9, 0.32 }, { 0, 0.45, 0 }, nil, 1, "Fabric")
		local f = { { -0.33, 0.6 }, { -0.11, 0.72 }, { 0.11, 0.7 }, { 0.33, 0.55 } }
		for i = 1, #f do
			local x, L = f[i][1], f[i][2]
			local tilt = x * 12
			k:cyl(L, 0.22, { x - math.sin(math.rad(tilt)) * L / 2, 0.9 + L / 2, 0 }, { 0, 0, tilt }, 1, "Fabric")
			k:ball(0.22, { x - math.sin(math.rad(tilt)) * L, 0.9 + L, 0 }, 1, "Fabric")
		end
		rod(k, { -0.42, 0.35, 0 }, { -0.8, 0.85, -0.05 }, 0.25, 1, "Fabric")
		k:ball(0.25, { -0.8, 0.85, -0.05 }, 1, "Fabric")
		k:mark("Tip", { 0, 1.75, 0 })
	else
		-- guantone da boxe
		k:cyl(0.5, 0.6, { 0, -0.35, 0 }, nil, 3, "Fabric")
		k:ball(0.9, { 0, 0.32, 0.02 }, 1, "Fabric")
		k:ball(0.78, { 0, 0.02, 0 }, 1, "Fabric")
		k:box({ 0.7, 0.4, 0.62 }, { 0, 0.15, 0.02 }, nil, 1, "Fabric")
		k:ball(0.36, { -0.36, 0.12, -0.2 }, 1, "Fabric") -- pollice
		k:box({ 0.3, 0.3, 0.04 }, { 0, 0.15, 0.34 }, nil, 3, "Fabric")
		k:mark("Tip", { 0, 0.78, 0 })
	end
end

function R.shield(k, p)
	local v = pick(p.v, { "round", "kite", "tower", "lid", "energy", "pixel" })
	-- maniglia nell'origine, faccia verso +Y
	local function handle(c)
		k:box({ 0.7, 0.12, 0.14 }, { 0, 0, 0 }, nil, c or 2, "Fabric")
		k:box({ 0.1, 0.2, 0.14 }, { -0.35, 0.08, 0 }, nil, c or 2, "Metal")
		k:box({ 0.1, 0.2, 0.14 }, { 0.35, 0.08, 0 }, nil, c or 2, "Metal")
	end
	if v == "pixel" then
		-- scudo a pixel: righe di cubetti che si stringono verso il basso (-Z), bordo scuro, croce chiara
		handle()
		local u = 0.32
		local rows = { 8, 8, 8, 8, 8, 6, 4, 2 }
		for i = 1, #rows do
			local z = (4.5 - i) * u
			k:box({ (rows[i] + 1) * u, 0.18, u }, { 0, 0.26, z }, nil, "nero")
			k:box({ (rows[i] - 1) * u, 0.2, u * 1.01 }, { 0, 0.28, z }, nil, 1)
		end
		k:box({ 9 * u, 0.18, u }, { 0, 0.26, 4.5 * u }, nil, "nero")
		k:box({ u, 0.18, u }, { 0, 0.26, -4.5 * u }, nil, "nero")
		k:box({ u, 0.24, 6 * u }, { 0, 0.3, 1 * u }, nil, 3)
		k:box({ 5 * u, 0.24, u }, { 0, 0.3, 1.5 * u }, nil, 3)
		k:box({ u, 0.24, u }, { -2 * u, 0.3, -1.5 * u }, nil, 2)
		k:box({ u, 0.24, u }, { 2 * u, 0.3, 2.5 * u }, nil, 2)
	elseif v == "kite" then
		handle()
		k:cyl(0.16, 2.2, { 0, 0.25, 0.55 }, nil, 1, "Metal")
		tipXY(k:at({ 0, 0.25, 0.55 }, { -90, 0, 0 }), { 0, 0.95, 0 }, 2.2, 1.9, 0.16, 1, "Metal")
		k:box({ 0.3, 0.06, 2.5 }, { 0, 0.34, 0.1 }, nil, 3, "Metal")
		k:box({ 1.6, 0.06, 0.3 }, { 0, 0.34, 0.6 }, nil, 3, "Metal")
		k:ball(0.3, { 0, 0.34, 0.6 }, 3, "Metal")
	elseif v == "tower" then
		handle()
		k:box({ 1.0, 0.16, 3.4 }, { 0, 0.3, 0 }, nil, 1, "Metal")
		for s = -1, 1, 2 do
			k:box({ 0.62, 0.16, 3.4 }, { s * 0.78, 0.2, 0 }, { 0, 0, -s * 20 }, 1, "Metal")
		end
		k:box({ 2.2, 0.2, 0.18 }, { 0, 0.28, 1.65 }, nil, 3, "Metal")
		k:box({ 2.2, 0.2, 0.18 }, { 0, 0.28, -1.65 }, nil, 3, "Metal")
		k:box({ 0.7, 0.18, 0.1 }, { 0, 0.32, 1.15 }, nil, "nero", nil) -- feritoia
		k:box({ 0.2, 0.2, 2.6 }, { 0, 0.38, -0.15 }, nil, 3, "Metal")
		k:box({ 0.8, 0.2, 0.2 }, { 0, 0.38, 0.2 }, nil, 3, "Metal")
	elseif v == "lid" then
		-- coperchio del bidone: cerchi a gradini
		handle("grigio_scuro")
		local ds = { 2.3, 1.95, 1.5, 0.95 }
		for i = 1, #ds do
			k:cyl(0.09, ds[i], { 0, 0.18 + i * 0.07, 0 }, nil, (i % 2 == 0) and "grigio" or 1, "DiamondPlate")
		end
		k:cyl(0.06, 2.4, { 0, 0.16, 0 }, nil, "grigio_scuro", "Metal")
		k:box({ 0.6, 0.08, 0.1 }, { 0, 0.62, 0 }, nil, "grigio_scuro", "Metal")
		k:box({ 0.08, 0.25, 0.1 }, { -0.26, 0.5, 0 }, nil, "grigio_scuro", "Metal")
		k:box({ 0.08, 0.25, 0.1 }, { 0.26, 0.5, 0 }, nil, "grigio_scuro", "Metal")
	elseif v == "energy" then
		-- bracciale con emettitore e scudo esagonale di luce
		k:box({ 0.55, 0.35, 0.4 }, { 0, 0, 0 }, nil, 2, "Metal")
		k:cyl(0.12, 0.3, { 0, 0.22, 0 }, nil, 3, "Neon")
		local R0 = 1.55
		for i = 0, 2 do
			k:box({ R0, 0.05, R0 * 1.732 }, { 0, 0.5, 0 }, { 0, i * 60, 0 }, 1, "Neon", 0.6)
		end
		ring(k, "XZ", 0, 0.5, 0, R0, R0, 6, 0.1, 0.08, 1, "Neon", 0, 360)
		k:light({ 0, 0.6, 0 }, 1, 10, 1.5)
	else
		-- rotondo vichingo
		handle()
		k:cyl(0.18, 3.0, { 0, 0.25, 0 }, nil, 1, "Wood")
		k:cyl(0.13, 3.15, { 0, 0.25, 0 }, nil, 3, "Metal")
		k:ball(0.75, { 0, 0.33, 0 }, 3, "Metal")
		k:box({ 0.06, 0.04, 2.95 }, { -0.55, 0.34, 0 }, nil, 2, "Wood")
		k:box({ 0.06, 0.04, 2.95 }, { 0.55, 0.34, 0 }, nil, 2, "Wood")
		k:box({ 0.06, 0.04, 2.6 }, { -1.05, 0.34, 0 }, nil, 2, "Wood")
		k:box({ 0.06, 0.04, 2.6 }, { 1.05, 0.34, 0 }, nil, 2, "Wood")
	end
end

-- ===================================================================== armi da tiro
-- canna verso +Y, sopra verso +Z, impugnatura (nell'origine) che scende verso -Z

local function gunGrip(k, c, m, len, rake, y)
	len = len or 0.75
	k:box({ 0.22, 0.3, len }, { 0, y or 0, 0 }, { -(rake or 15), 0, 0 }, c, m)
end

-- ponticello e grilletto: y = davanti all'impugnatura, z = sotto il corpo
local function trigger(k, y, z)
	k:box({ 0.05, 0.34, 0.05 }, { 0, y + 0.17, z - 0.24 }, nil, "nero", "Metal")
	k:box({ 0.05, 0.05, 0.26 }, { 0, y + 0.34, z - 0.12 }, nil, "nero", "Metal")
	k:box({ 0.04, 0.05, 0.16 }, { 0, y + 0.14, z - 0.09 }, { -20, 0, 0 }, "nero", "Metal")
end

function R.bow(k, p)
	local v = pick(p.v, { "bow", "long", "crossbow" })
	if v == "crossbow" then
		-- balestra: calcio lungo, arco orizzontale (lungo X), dardo sopra
		k:box({ 0.22, 2.5, 0.24 }, { 0, 0.2, 0.32 }, nil, 2, "Wood")
		k:box({ 0.28, 0.6, 0.42 }, { 0, -1.25, 0.24 }, nil, 2, "Wood")
		gunGrip(k, 2, "Wood", 0.6, 15)
		trigger(k, 0.15, 0.2)
		k:box({ 0.3, 0.3, 0.3 }, { 0, 1.35, 0.34 }, nil, 3, "Metal")
		for s = -1, 1, 2 do
			bar(k, { 0, 1.38, 0.38 }, { s * 0.75, 1.25, 0.38 }, 0.14, 0.1, 1, "Metal", 0.06)
			bar(k, { s * 0.75, 1.25, 0.38 }, { s * 1.25, 0.98, 0.38 }, 0.11, 0.08, 1, "Metal", 0.05)
			bar(k, { s * 1.25, 0.98, 0.38 }, { 0, 0.35, 0.47 }, 0.03, 0.03, "bianco", nil, 0.02)
		end
		ring(k, "XY", 0, 1.68, 0.34, 0.2, 0.18, 4, 0.06, 0.06, 1, "Metal", 0, 180) -- staffa
		k:cyl(1.4, 0.06, { 0, 1.05, 0.5 }, nil, "legno", "Wood")
		tipXY(k, { 0, 1.85, 0.5 }, 0.14, 0.2, 0.04, "acciaio", "Metal")
		k:box({ 0.02, 0.18, 0.1 }, { 0, 0.42, 0.56 }, nil, 3, nil)
		k:mark("Muzzle", { 0, 1.95, 0.5 })
		return
	end
	local long = v == "long"
	local half = long and 2.7 or 2.15
	local bend = long and 0.75 or 0.55
	local th = long and 0.12 or 0.15
	k:box({ 0.18, 0.22, 0.6 }, { 0, 0, 0 }, nil, long and 1 or 2, "Fabric")
	local n = 4
	local tips = {}
	for s = -1, 1, 2 do
		local prev = { 0, 0, s * 0.25 }
		for i = 1, n do
			local t = i / n
			local z = s * (0.25 + (half - 0.25) * t)
			local y = -bend * t * t
			local cur = { 0, y, z }
			bar(k, prev, cur, th, th * (1.25 - t * 0.5), 1, "Wood", 0.06)
			prev = cur
		end
		if not long then
			-- punte ricurve in avanti
			local cur = { 0, prev[2] + 0.12, prev[3] + s * 0.3 }
			bar(k, prev, cur, th * 0.8, th * 0.7, 1, "Wood", 0.04)
			prev = cur
			k:ball(0.1, cur, 3, "Metal")
		end
		tips[#tips + 1] = prev
	end
	local sy = tips[1][2] - (long and 0 or 0.12)
	bar(k, { 0, sy, tips[1][3] }, { 0, sy, tips[2][3] }, 0.03, 0.03, "bianco", nil)
	if not long then
		bar(k, tips[1], { 0, sy, tips[1][3] }, 0.03, 0.03, "bianco", nil)
		bar(k, tips[2], { 0, sy, tips[2][3] }, 0.03, 0.03, "bianco", nil)
	end
	-- freccia incoccata
	k:cyl(2.5, 0.05, { 0.1, sy + 1.25, 0.05 }, nil, "legno", "Wood")
	tipXY(k, { 0.1, sy + 2.6, 0.05 }, 0.16, 0.22, 0.04, "acciaio", "Metal")
	k:box({ 0.02, 0.3, 0.14 }, { 0.1, sy + 0.25, 0.12 }, nil, 3, nil)
	k:box({ 0.14, 0.3, 0.02 }, { 0.17, sy + 0.25, 0.05 }, nil, 3, nil)
	k:mark("Muzzle", { 0.1, sy + 2.7, 0.05 })
end

function R.pistol(k, p)
	local v = pick(p.v, { "pistol", "revolver", "flare", "raygun" })
	if v == "revolver" then
		gunGrip(k, 2, "Wood", 0.75, 22)
		k:ball(0.3, { 0, -0.17, -0.33 }, 2, "Wood")
		k:box({ 0.24, 0.65, 0.3 }, { 0, 0.2, 0.5 }, nil, 1, "Metal")
		k:cyl(0.42, 0.44, { 0, 0.3, 0.55 }, nil, 1, "Metal") -- tamburo
		for i = 0, 5 do
			local a = math.rad(i * 60 + 30)
			k:cyl(0.43, 0.08, { math.cos(a) * 0.15, 0.3, 0.55 + math.sin(a) * 0.15 }, nil, "nero", "Metal")
		end
		k:cyl(1.0, 0.16, { 0, 1.0, 0.62 }, nil, 1, "Metal")
		k:box({ 0.06, 1.0, 0.1 }, { 0, 1.0, 0.72 }, nil, 1, "Metal")
		k:box({ 0.06, 0.08, 0.12 }, { 0, 1.45, 0.78 }, nil, 1, "Metal")
		k:box({ 0.08, 0.16, 0.22 }, { 0, -0.12, 0.68 }, { -35, 0, 0 }, 1, "Metal") -- cane
		trigger(k, 0.12, 0.36)
		k:mark("Muzzle", { 0, 1.52, 0.62 })
	elseif v == "flare" then
		gunGrip(k, 1, nil, 0.75, 12)
		k:box({ 0.3, 0.6, 0.3 }, { 0, 0.1, 0.48 }, nil, 1, nil)
		k:cyl(1.0, 0.44, { 0, 0.85, 0.55 }, nil, 1, nil)
		k:cyl(0.12, 0.52, { 0, 1.32, 0.55 }, nil, 3, nil)
		k:cyl(0.06, 0.34, { 0, 1.37, 0.55 }, nil, "rosso", "Neon")
		k:cyl(0.36, 0.14, { 0.24, 0.4, 0.45 }, { 0, 0, 90 }, 3, nil) -- cerniera
		k:box({ 0.1, 0.18, 0.18 }, { 0, -0.15, 0.68 }, { -30, 0, 0 }, 3, nil)
		trigger(k, 0.12, 0.33)
		k:mark("Muzzle", { 0, 1.4, 0.55 })
	elseif v == "raygun" then
		gunGrip(k, 2, nil, 0.72, 18)
		k:ball(0.62, { 0, 0.15, 0.55 }, 1, "Metal")
		k:cyl(1.05, 0.14, { 0, 0.85, 0.55 }, nil, 1, "Metal")
		local ds = { 0.55, 0.45, 0.35 }
		for i = 1, 3 do
			k:cyl(0.06, ds[i], { 0, 0.45 + i * 0.2, 0.55 }, nil, 3, "Metal")
		end
		k:ball(0.2, { 0, 1.4, 0.55 }, 3, "Neon")
		k:wedge({ 0.06, 0.35, 0.3 }, { 0, -0.25, 0.85 }, { 0, 180, 0 }, 3, "Metal")
		k:ball(0.16, { 0.28, 0.15, 0.6 }, 3, "Neon")
		trigger(k, 0.12, 0.33)
		k:light({ 0, 1.4, 0.55 }, 3, 6, 1)
		k:mark("Muzzle", { 0, 1.5, 0.55 })
	else
		gunGrip(k, 2, nil, 0.78, 15)
		k:box({ 0.2, 0.12, 0.24 }, { 0, -0.1, -0.38 }, { -15, 0, 0 }, "nero", nil)
		k:box({ 0.22, 1.35, 0.3 }, { 0, 0.42, 0.52 }, nil, 1, "Metal") -- carrello
		k:box({ 0.2, 0.9, 0.12 }, { 0, 0.62, 0.34 }, nil, 2, nil)
		for i = 0, 2 do
			k:box({ 0.23, 0.04, 0.22 }, { 0, -0.12 + i * 0.08, 0.53 }, nil, "nero", nil)
		end
		k:cyl(0.06, 0.12, { 0, 1.1, 0.55 }, nil, "nero", "Metal")
		k:box({ 0.05, 0.06, 0.06 }, { 0, 1.0, 0.7 }, nil, "nero", nil)
		k:box({ 0.12, 0.06, 0.06 }, { 0, -0.18, 0.7 }, nil, "nero", nil)
		trigger(k, 0.15, 0.3)
		k:mark("Muzzle", { 0, 1.13, 0.55 })
	end
end

function R.rifle(k, p)
	local v = pick(p.v, { "rifle", "sniper", "musket", "shotgun", "smg" })
	if v == "sniper" then
		gunGrip(k, 2, nil, 0.7, 20)
		trigger(k, 0.15, 0.32)
		k:box({ 0.24, 1.2, 0.34 }, { 0, 0.45, 0.48 }, nil, 1, "Metal")
		k:box({ 0.18, 0.9, 0.14 }, { 0, -0.6, 0.55 }, nil, 2, nil) -- calcio scheletrato
		k:box({ 0.18, 0.7, 0.12 }, { 0, -0.65, 0.12 }, { -8, 0, 0 }, 2, nil)
		k:box({ 0.22, 0.14, 0.6 }, { 0, -1.1, 0.32 }, nil, 2, "Rubber")
		k:box({ 0.24, 1.0, 0.26 }, { 0, 1.5, 0.45 }, nil, 2, nil)
		k:cyl(2.0, 0.11, { 0, 2.6, 0.5 }, nil, 1, "Metal")
		k:cyl(0.3, 0.18, { 0, 3.65, 0.5 }, nil, 1, "Metal") -- freno di bocca
		-- cannocchiale
		k:cyl(1.0, 0.2, { 0, 0.5, 0.88 }, nil, "nero", "Metal")
		k:cyl(0.25, 0.3, { 0, 1.05, 0.88 }, nil, "nero", "Metal")
		k:cyl(0.2, 0.26, { 0, -0.05, 0.88 }, nil, "nero", "Metal")
		k:cyl(0.02, 0.26, { 0, 1.18, 0.88 }, nil, "vetro", "Glass")
		k:box({ 0.08, 0.1, 0.22 }, { 0, 0.15, 0.72 }, nil, "nero", nil)
		k:box({ 0.08, 0.1, 0.22 }, { 0, 0.85, 0.72 }, nil, "nero", nil)
		k:box({ 0.12, 0.1, 0.1 }, { 0.12, 0.88, 0.95 }, nil, "nero", nil)
		k:ball(0.12, { 0.25, 0.1, 0.52 }, "nero", "Metal") -- otturatore
		-- bipiede
		bar(k, { -0.05, 2.2, 0.4 }, { -0.25, 2.35, -0.25 }, 0.05, 0.05, "nero", "Metal")
		bar(k, { 0.05, 2.2, 0.4 }, { 0.25, 2.35, -0.25 }, 0.05, 0.05, "nero", "Metal")
		k:mark("Muzzle", { 0, 3.82, 0.5 })
	elseif v == "musket" then
		-- moschetto: calcio di legno lungo fino alla bocca, acciarino, baionetta
		k:box({ 0.2, 2.6, 0.24 }, { 0, 1.0, 0.38 }, nil, 2, "Wood")
		k:box({ 0.22, 0.8, 0.28 }, { 0, -0.55, 0.3 }, { 8, 0, 0 }, 2, "Wood")
		k:box({ 0.24, 0.6, 0.5 }, { 0, -1.15, 0.17 }, { 10, 0, 0 }, 2, "Wood")
		k:cyl(3.3, 0.11, { 0, 1.45, 0.55 }, nil, 1, "Metal")
		for i = 0, 2 do
			k:cyl(0.06, 0.3, { 0, 0.9 + i * 0.75, 0.45 }, nil, 3, "Metal")
		end
		k:box({ 0.06, 0.3, 0.18 }, { 0.12, -0.05, 0.5 }, nil, "ferro", "Metal") -- acciarino
		k:box({ 0.05, 0.08, 0.2 }, { 0.15, -0.15, 0.62 }, { -30, 0, 0 }, "ferro", "Metal")
		trigger(k, -0.2, 0.26)
		k:cyl(0.12, 0.13, { 0, 3.0, 0.42 }, nil, "acciaio", "Metal")
		k:box({ 0.12, 0.8, 0.03 }, { 0, 3.45, 0.42 }, nil, "acciaio", "Metal")
		tipXY(k, { 0, 3.95, 0.42 }, 0.12, 0.2, 0.03, "acciaio", "Metal")
		k:mark("Muzzle", { 0, 3.12, 0.55 })
	elseif v == "shotgun" then
		gunGrip(k, 2, "Wood", 0.65, 20)
		trigger(k, 0.12, 0.32)
		k:box({ 0.26, 0.9, 0.36 }, { 0, 0.35, 0.5 }, nil, 1, "Metal")
		k:box({ 0.24, 1.0, 0.4 }, { 0, -0.6, 0.38 }, { 6, 0, 0 }, 2, "Wood")
		k:box({ 0.26, 0.12, 0.55 }, { 0, -1.12, 0.3 }, { 6, 0, 0 }, "nero", "Rubber")
		k:cyl(1.55, 0.17, { 0, 1.55, 0.6 }, nil, 1, "Metal")
		k:cyl(1.2, 0.15, { 0, 1.35, 0.42 }, nil, 1, "Metal")
		k:box({ 0.26, 0.6, 0.26 }, { 0, 1.35, 0.4 }, nil, 2, "Wood") -- pompa
		for i = 0, 3 do
			k:box({ 0.28, 0.04, 0.28 }, { 0, 1.12 + i * 0.15, 0.4 }, nil, "nero", nil)
		end
		k:ball(0.07, { 0, 2.28, 0.7 }, 3, "Metal")
		k:mark("Muzzle", { 0, 2.33, 0.6 })
	elseif v == "smg" then
		gunGrip(k, "nero", nil, 0.6, 5)
		k:box({ 0.16, 0.22, 0.6 }, { 0, -0.02, -0.55 }, nil, "nero", "Metal") -- caricatore nell'impugnatura
		trigger(k, 0.14, 0.3)
		k:box({ 0.26, 1.0, 0.36 }, { 0, 0.32, 0.5 }, nil, 1, "Metal")
		k:cyl(0.7, 0.2, { 0, 1.15, 0.52 }, nil, "nero", "Metal") -- silenziatore
		k:box({ 0.14, 0.16, 0.4 }, { 0, 0.68, 0.18 }, nil, "nero", nil) -- impugnatura anteriore
		bar(k, { -0.1, -0.15, 0.6 }, { -0.1, -0.95, 0.55 }, 0.04, 0.04, "nero", "Metal")
		bar(k, { 0.1, -0.15, 0.6 }, { 0.1, -0.95, 0.55 }, 0.04, 0.04, "nero", "Metal")
		bar(k, { 0, -0.15, 0.38 }, { 0, -0.95, 0.4 }, 0.04, 0.04, "nero", "Metal")
		k:box({ 0.26, 0.06, 0.38 }, { 0, -0.97, 0.47 }, nil, "nero", "Metal")
		k:box({ 0.06, 0.5, 0.06 }, { 0, 0.35, 0.72 }, nil, "nero", nil)
		k:mark("Muzzle", { 0, 1.5, 0.52 })
	else
		-- fucile d'assalto
		gunGrip(k, "nero", nil, 0.65, 18)
		trigger(k, 0.12, 0.32)
		k:box({ 0.26, 1.2, 0.4 }, { 0, 0.4, 0.5 }, nil, 1, "Metal")
		k:box({ 0.22, 0.9, 0.42 }, { 0, -0.65, 0.42 }, nil, 2, nil)
		k:box({ 0.24, 0.14, 0.55 }, { 0, -1.12, 0.37 }, nil, "nero", "Rubber")
		k:box({ 0.3, 0.9, 0.34 }, { 0, 1.45, 0.5 }, nil, 2, nil)
		k:cyl(0.65, 0.1, { 0, 2.2, 0.52 }, nil, "nero", "Metal")
		k:cyl(0.15, 0.15, { 0, 2.5, 0.52 }, nil, "nero", "Metal")
		k:box({ 0.06, 0.08, 0.3 }, { 0, 1.95, 0.75 }, nil, "nero", nil)
		k:box({ 0.14, 0.85, 0.08 }, { 0, 0.4, 0.76 }, nil, "nero", nil)
		-- caricatore curvo
		k:box({ 0.17, 0.3, 0.4 }, { 0, 0.65, 0.15 }, { -8, 0, 0 }, "nero", nil)
		k:box({ 0.17, 0.3, 0.35 }, { 0, 0.75, -0.17 }, { -25, 0, 0 }, "nero", nil)
		k:mark("Muzzle", { 0, 2.58, 0.52 })
	end
end

function R.minigun(k, p)
	-- impugnatura posteriore nell'origine, sei canne attorno all'asse
	gunGrip(k, "nero", nil, 0.65, 8)
	trigger(k, 0.12, 0.32)
	local cz = 0.62
	k:cyl(1.0, 0.68, { 0, 0.3, cz }, nil, 1, "Metal") -- motore
	k:cyl(0.12, 0.72, { 0, -0.2, cz }, nil, 2, "Metal")
	k:cyl(0.3, 0.42, { 0, 0.9, cz }, nil, 2, "Metal")
	for i = 0, 5 do
		local a = math.rad(i * 60)
		k:cyl(2.0, 0.1, { math.cos(a) * 0.15, 2.0, cz + math.sin(a) * 0.15 }, nil, 1, "Metal")
	end
	k:cyl(0.6, 0.12, { 0, 1.3, cz }, nil, 2, "Metal")
	k:cyl(0.1, 0.48, { 0, 1.7, cz }, nil, 2, "Metal")
	k:cyl(0.12, 0.48, { 0, 2.85, cz }, nil, 2, "Metal")
	-- maniglia sopra
	bar(k, { 0, -0.05, cz + 0.32 }, { 0, -0.05, cz + 0.6 }, 0.08, 0.08, "nero", "Metal")
	bar(k, { 0, 0.75, cz + 0.2 }, { 0, 0.75, cz + 0.6 }, 0.08, 0.08, "nero", "Metal")
	bar(k, { 0, -0.05, cz + 0.6 }, { 0, 0.75, cz + 0.6 }, 0.12, 0.12, "nero", "Rubber", 0.06)
	-- cassetta munizioni e nastro
	k:box({ 0.5, 0.6, 0.5 }, { -0.62, 0.3, 0.2 }, nil, 3, "Metal")
	for i = 0, 2 do
		k:box({ 0.12, 0.2, 0.06 }, { -0.36 + i * 0.03, 0.3, 0.48 + i * 0.07 }, { 0, 0, 0 }, "oro", "Metal")
	end
	k:mark("Muzzle", { 0, 3.0, cz })
end

function R.launcher(k, p)
	local v = pick(p.v, { "bazooka", "grenade", "cannon", "net" })
	if v == "grenade" then
		-- lanciagranate a tamburo
		gunGrip(k, "nero", nil, 0.65, 15)
		trigger(k, 0.12, 0.32)
		k:box({ 0.28, 0.6, 0.3 }, { 0, 0.25, 0.48 }, nil, 2, "Metal")
		k:cyl(0.6, 0.95, { 0, 0.85, 0.6 }, nil, 1, "Metal")
		for i = 0, 5 do
			local a = math.rad(i * 60)
			k:cyl(0.62, 0.24, { math.cos(a) * 0.3, 0.85, 0.6 + math.sin(a) * 0.3 }, nil, "nero", "Metal")
		end
		k:cyl(0.9, 0.36, { 0, 1.6, 0.6 }, nil, 2, "Metal")
		k:cyl(0.1, 0.44, { 0, 2.05, 0.6 }, nil, 2, "Metal")
		k:box({ 0.14, 0.18, 0.4 }, { 0, 1.5, 0.25 }, nil, "nero", nil)
		bar(k, { -0.1, -0.05, 0.55 }, { -0.1, -1.0, 0.5 }, 0.06, 0.06, "nero", "Metal")
		bar(k, { 0.1, -0.05, 0.55 }, { 0.1, -1.0, 0.5 }, 0.06, 0.06, "nero", "Metal")
		k:box({ 0.28, 0.12, 0.5 }, { 0, -1.02, 0.4 }, nil, "nero", "Rubber")
		k:mark("Muzzle", { 0, 2.12, 0.6 })
	elseif v == "cannon" then
		-- cannone a mano di bronzo
		gunGrip(k, 2, "Wood", 0.65, 0)
		local cz = 0.72
		k:ball(0.3, { 0, -1.05, cz }, 1, "Metal")
		k:cyl(0.5, 0.85, { 0, -0.65, cz }, nil, 1, "Metal")
		k:cyl(0.12, 0.95, { 0, -0.38, cz }, nil, 3, "Metal")
		k:cyl(1.0, 0.75, { 0, 0.2, cz }, nil, 1, "Metal")
		k:cyl(0.12, 0.85, { 0, 0.75, cz }, nil, 3, "Metal")
		k:cyl(1.1, 0.62, { 0, 1.35, cz }, nil, 1, "Metal")
		k:cyl(0.25, 0.8, { 0, 2.0, cz }, nil, 3, "Metal")
		k:cyl(0.27, 0.4, { 0, 2.0, cz }, nil, "nero", nil)
		k:box({ 0.3, 1.4, 0.2 }, { 0, 0.1, 0.32 }, nil, 2, "Wood") -- supporto
		k:cyl(0.15, 0.06, { 0, -0.6, cz + 0.45 }, nil, "nero", nil)
		k:sparkles({ 0, -0.6, cz + 0.55 }, "fiamma")
		k:mark("Muzzle", { 0, 2.15, cz })
	elseif v == "net" then
		-- spararete: bocca larga con quattro pesi
		gunGrip(k, "nero", nil, 0.65, 15)
		trigger(k, 0.12, 0.32)
		k:box({ 0.45, 1.1, 0.45 }, { 0, 0.25, 0.58 }, nil, 1, nil)
		k:cyl(0.3, 0.4, { 0, 0.95, 0.58 }, nil, 2, nil)
		k:cyl(0.3, 0.62, { 0, 1.22, 0.58 }, nil, 2, nil)
		k:cyl(0.12, 0.6, { 0, 1.38, 0.58 }, nil, "verde", "Fabric")
		for i = 0, 3 do
			local a = math.rad(45 + i * 90)
			local dx, dz = math.cos(a), math.sin(a)
			bar(k, { dx * 0.2, 1.2, 0.58 + dz * 0.2 }, { dx * 0.5, 1.5, 0.58 + dz * 0.5 }, 0.05, 0.05, "grigio_scuro", "Metal")
			k:ball(0.17, { dx * 0.52, 1.52, 0.58 + dz * 0.52 }, 3, "Metal")
		end
		k:box({ 0.1, 0.4, 0.1 }, { 0, 0.3, 0.86 }, nil, 3, nil)
		k:mark("Muzzle", { 0, 1.45, 0.58 })
	else
		-- bazooka: tubo lungo in spalla, razzo che spunta davanti
		gunGrip(k, "nero", nil, 0.6, 10)
		trigger(k, 0.1, 0.3)
		local cz = 0.58
		k:cyl(3.8, 0.5, { 0, 0.1, cz }, nil, 1, "Metal")
		k:cyl(0.35, 0.64, { 0, -1.75, cz }, nil, 2, "Metal")
		k:cyl(0.2, 0.58, { 0, 1.95, cz }, nil, 2, "Metal")
		k:cyl(0.3, 0.3, { 0, 2.15, cz }, nil, 3, "Metal")
		spike(k, { 0, 2.3, cz }, { 0, 1, 0 }, 0.2, 0.3, 3, "Metal")
		k:box({ 0.14, 0.2, 0.5 }, { 0, 0.9, 0.2 }, nil, "nero", nil)
		k:box({ 0.12, 0.3, 0.2 }, { -0.3, 0.6, cz + 0.2 }, nil, "nero", nil) -- mirino
		k:box({ 0.3, 0.6, 0.14 }, { 0, -0.8, cz - 0.3 }, nil, 2, "Fabric") -- spallaccio
		k:mark("Muzzle", { 0, 2.0, cz })
	end
end

function R.slingshot(k, p)
	-- fionda: forcella che sale verso +Z, elastico tirato indietro (-Y)
	k:cyl(0.7, 0.2, { 0, 0, -0.15 }, { 90, 0, 0 }, 2, "Fabric")
	rod(k, { 0, 0, 0.18 }, { -0.4, 0, 0.75 }, 0.17, 1, "Wood", 0.08)
	rod(k, { 0, 0, 0.18 }, { 0.4, 0, 0.75 }, 0.17, 1, "Wood", 0.08)
	k:ball(0.24, { 0, 0, 0.2 }, 1, "Wood")
	k:ball(0.19, { -0.4, 0, 0.75 }, 1, "Wood")
	k:ball(0.19, { 0.4, 0, 0.75 }, 1, "Wood")
	k:ball(0.22, { 0, 0, -0.52 }, 1, "Wood")
	bar(k, { -0.4, 0, 0.78 }, { -0.1, -0.5, 0.74 }, 0.05, 0.05, 3, "Rubber")
	bar(k, { 0.4, 0, 0.78 }, { 0.1, -0.5, 0.74 }, 0.05, 0.05, 3, "Rubber")
	k:box({ 0.26, 0.08, 0.16 }, { 0, -0.52, 0.74 }, nil, "cuoio", "Fabric")
	k:ball(0.14, { 0, -0.45, 0.74 }, "pietra", "Slate")
	k:mark("Muzzle", { 0, 0.05, 0.75 })
end

function R.blaster(k, p)
	local v = pick(p.v, { "blaster", "plasma", "freeze", "toy" })
	if v == "plasma" then
		gunGrip(k, 2, nil, 0.7, 15)
		trigger(k, 0.12, 0.34)
		k:box({ 0.42, 1.3, 0.45 }, { 0, 0.35, 0.58 }, nil, 1, "Metal")
		k:cyl(1.0, 0.36, { 0, 0.35, 1.0 }, nil, "vetro", "Glass")
		k:cyl(1.05, 0.15, { 0, 0.35, 1.0 }, nil, 3, "Neon")
		k:cyl(0.12, 0.42, { 0, -0.18, 1.0 }, nil, 2, "Metal")
		k:cyl(0.12, 0.42, { 0, 0.88, 1.0 }, nil, 2, "Metal")
		bar(k, { -0.15, 0.95, 0.6 }, { -0.15, 1.7, 0.6 }, 0.1, 0.18, 2, "Metal")
		bar(k, { 0.15, 0.95, 0.6 }, { 0.15, 1.7, 0.6 }, 0.1, 0.18, 2, "Metal")
		k:ball(0.22, { 0, 1.55, 0.6 }, 3, "Neon")
		k:light({ 0, 1.55, 0.6 }, 3, 8, 1.5)
		k:mark("Muzzle", { 0, 1.75, 0.6 })
	elseif v == "freeze" then
		gunGrip(k, 2, nil, 0.7, 15)
		trigger(k, 0.12, 0.34)
		k:box({ 0.34, 1.0, 0.36 }, { 0, 0.3, 0.55 }, nil, 1, "Metal")
		k:ball(0.6, { 0, 0.05, 1.0 }, "ghiaccio", "Glass")
		k:ball(0.3, { 0, 0.05, 1.0 }, "ciano", "Neon")
		k:cyl(0.12, 0.2, { 0, 0.05, 0.72 }, nil, 2, "Metal")
		local ds = { 0.24, 0.34, 0.46, 0.6 }
		for i = 1, 4 do
			k:cyl(0.16, ds[i], { 0, 0.85 + i * 0.15, 0.55 }, nil, (i == 4) and "ghiaccio" or 1, "Metal")
		end
		spike(k, { 0.18, 1.5, 0.7 }, { 0.3, 1, 0.4 }, 0.1, 0.3, "ghiaccio", "Ice")
		spike(k, { -0.2, 1.5, 0.5 }, { -0.4, 1, -0.2 }, 0.1, 0.25, "ghiaccio", "Ice")
		k:light({ 0, 1.5, 0.55 }, "ciano", 6, 1)
		k:mark("Muzzle", { 0, 1.55, 0.55 })
	elseif v == "toy" then
		-- pistola giocattolo tipo freccette: forme grosse, punta arancione, tamburo
		gunGrip(k, 2, nil, 0.7, 12)
		trigger(k, 0.12, 0.34)
		k:box({ 0.36, 1.4, 0.42 }, { 0, 0.45, 0.6 }, nil, 1, nil)
		k:box({ 0.3, 0.6, 0.18 }, { 0, -0.1, 0.88 }, nil, 3, nil) -- carrello
		for i = 0, 2 do
			k:box({ 0.32, 0.05, 0.2 }, { 0, -0.3 + i * 0.12, 0.9 }, nil, 2, nil)
		end
		k:cyl(0.4, 0.85, { 0, 0.75, 0.25 }, nil, 3, nil) -- tamburo
		k:cyl(0.42, 0.25, { 0, 0.75, 0.25 }, nil, 2, nil)
		k:cyl(0.5, 0.26, { 0, 1.3, 0.62 }, nil, 1, nil)
		k:cyl(0.2, 0.32, { 0, 1.62, 0.62 }, nil, "arancione", nil)
		k:mark("Muzzle", { 0, 1.72, 0.62 })
	else
		-- blaster sci-fi: canna con alette di raffreddamento e mirino
		gunGrip(k, 2, nil, 0.72, 15)
		trigger(k, 0.12, 0.34)
		k:cyl(1.6, 0.32, { 0, 0.45, 0.55 }, nil, 1, "Metal")
		for i = 0, 3 do
			k:cyl(0.08, 0.42, { 0, 0.75 + i * 0.18, 0.55 }, nil, 2, "Metal")
		end
		k:cyl(0.4, 0.2, { 0, 1.45, 0.55 }, nil, 2, "Metal")
		k:cyl(0.7, 0.14, { 0, 0.3, 0.86 }, nil, "nero", "Metal")
		k:box({ 0.06, 0.12, 0.14 }, { 0, 0.3, 0.74 }, nil, "nero", nil)
		k:box({ 0.18, 0.5, 0.25 }, { 0.2, 0.15, 0.5 }, nil, 2, "Metal")
		k:box({ 0.02, 0.9, 0.06 }, { 0.165, 0.5, 0.55 }, nil, 3, "Neon")
		k:mark("Muzzle", { 0, 1.68, 0.55 })
	end
end

function R.watergun(k, p)
	local v = pick(p.v, { "water", "bubble", "paint" })
	if v == "bubble" then
		gunGrip(k, 1, nil, 0.65, 12)
		trigger(k, 0.12, 0.32)
		k:box({ 0.34, 0.9, 0.4 }, { 0, 0.3, 0.55 }, nil, 1, nil)
		k:ball(0.42, { 0, -0.15, 0.62 }, 1, nil)
		k:cyl(0.3, 0.24, { 0, 0.9, 0.55 }, nil, 2, nil)
		ring(k, "XZ", 0, 1.1, 0.55, 0.3, 0.3, 8, 0.06, 0.06, 3, nil)
		k:cyl(0.5, 0.36, { 0, 0.55, 0.05 }, { 90, 0, 0 }, "acqua", "Glass")
		k:cyl(0.1, 0.4, { 0, 0.55, 0.3 }, { 90, 0, 0 }, 2, nil)
		k:ball(0.45, { 0.1, 1.55, 0.6 }, "celeste", "Glass", 0.6)
		k:ball(0.3, { -0.15, 1.95, 0.75 }, "rosa_chiaro", "Glass", 0.6)
		k:ball(0.22, { 0.15, 2.2, 0.5 }, "celeste", "Glass", 0.6)
		k:mark("Muzzle", { 0, 1.15, 0.55 })
	elseif v == "paint" then
		gunGrip(k, "nero", nil, 0.65, 12)
		trigger(k, 0.12, 0.32)
		k:box({ 0.28, 0.85, 0.36 }, { 0, 0.3, 0.52 }, nil, 1, "Metal")
		k:cyl(1.0, 0.12, { 0, 1.2, 0.55 }, nil, 1, "Metal")
		k:cyl(0.12, 0.2, { 0, 0.3, 0.75 }, nil, "nero", nil)
		k:ball(0.62, { 0, 0.3, 1.05 }, 3, nil, 0.25) -- serbatoio palline
		k:ball(0.16, { 0.1, 0.25, 1.0 }, "giallo", nil)
		k:ball(0.16, { -0.1, 0.38, 1.05 }, "rosa", nil)
		k:cyl(0.75, 0.3, { 0, -0.55, 0.35 }, nil, "argento", "Metal") -- bombola
		k:box({ 0.12, 0.12, 0.4 }, { 0, 0.62, 0.15 }, nil, "nero", nil)
		k:mark("Muzzle", { 0, 1.72, 0.55 })
	else
		-- super pistola ad acqua: serbatoio trasparente sopra, pompa sotto la canna
		gunGrip(k, 1, nil, 0.65, 15)
		trigger(k, 0.12, 0.32)
		k:box({ 0.3, 1.2, 0.36 }, { 0, 0.35, 0.52 }, nil, 1, nil)
		k:cyl(0.6, 0.13, { 0, 1.25, 0.58 }, nil, 3, nil)
		k:cyl(0.1, 0.18, { 0, 1.58, 0.58 }, nil, "arancione", nil)
		k:cyl(0.85, 0.52, { 0, 0.0, 0.95 }, nil, "acqua", "Glass")
		k:cyl(0.1, 0.56, { 0, -0.42, 0.95 }, nil, 2, nil)
		k:cyl(0.1, 0.56, { 0, 0.42, 0.95 }, nil, 2, nil)
		k:cyl(0.5, 0.22, { 0, 1.05, 0.25 }, nil, 3, nil) -- pompa
		k:cyl(0.6, 0.08, { 0, 0.95, 0.38 }, nil, 2, nil)
		k:mark("Muzzle", { 0, 1.65, 0.58 })
	end
end

function R.flamethrower(k, p)
	gunGrip(k, "nero", nil, 0.65, 12)
	trigger(k, 0.12, 0.32)
	local cz = 0.55
	k:box({ 0.3, 0.9, 0.36 }, { 0, 0.2, cz }, nil, 1, "Metal")
	k:cyl(2.0, 0.2, { 0, 1.5, cz }, nil, 1, "Metal")
	for i = 0, 3 do
		k:cyl(0.1, 0.3, { 0, 1.2 + i * 0.3, cz }, nil, 2, "Metal")
	end
	k:cyl(0.35, 0.34, { 0, 2.55, cz }, nil, 2, "Metal")
	k:cyl(1.2, 0.42, { 0, 0.55, 0.0 }, nil, 3, "Metal") -- serbatoio
	k:ball(0.42, { 0, 1.15, 0.0 }, 3, "Metal")
	k:ball(0.42, { 0, -0.05, 0.0 }, 3, "Metal")
	k:box({ 0.14, 0.18, 0.45 }, { 0, 1.7, 0.2 }, nil, "nero", nil) -- impugnatura davanti
	k:cyl(0.06, 0.2, { 0, 0.3, cz + 0.2 }, nil, "bianco", nil) -- manometro
	k:ball(0.14, { 0, 2.78, cz }, "fuoco", "Neon")
	k:light({ 0, 2.8, cz }, "fuoco", 6, 1)
	k:mark("Muzzle", { 0, 2.8, cz })
end

function R.chainsaw(k, p)
	-- impugnatura posteriore nell'origine, motore, barra con catena verso +Y
	k:box({ 0.2, 0.7, 0.2 }, { 0, -0.15, 0 }, nil, "nero", "Rubber")
	k:box({ 0.2, 0.15, 0.4 }, { 0, -0.5, 0.2 }, nil, "nero", nil)
	k:box({ 0.2, 0.15, 0.4 }, { 0, 0.2, 0.2 }, nil, "nero", nil)
	k:box({ 0.6, 1.0, 0.65 }, { 0, 0.55, 0.65 }, nil, 1, nil) -- motore
	k:box({ 0.62, 0.5, 0.3 }, { 0, 0.5, 1.02 }, nil, 2, nil)
	k:cyl(0.06, 0.3, { 0.32, 0.4, 0.7 }, { 0, 0, 90 }, "nero", nil)
	ring(k, "XZ", 0, 0.95, 0.7, 0.45, 0.55, 5, 0.1, 0.1, "nero", "Rubber", 180, 360)
	k:box({ 0.12, 1.8, 0.42 }, { 0, 1.95, 0.6 }, nil, "acciaio", "Metal") -- barra
	k:cyl(0.12, 0.42, { 0, 2.85, 0.6 }, { 0, 0, 90 }, "acciaio", "Metal")
	k:box({ 0.08, 1.85, 0.5 }, { 0, 1.95, 0.6 }, nil, "grigio_scuro", "DiamondPlate") -- catena
	k:cyl(0.08, 0.5, { 0, 2.85, 0.6 }, { 0, 0, 90 }, "grigio_scuro", "DiamondPlate")
	k:mark("Tip", { 0, 3.1, 0.6 })
end

-- ===================================================================== da lancio e varie

function R.boomerang(k, p)
	-- piatto nel piano XY, si impugna un'estremita'
	local a, e, b = { 0, -0.2, 0 }, { 0.15, 1.05, 0 }, { 1.0, 0.4, 0 }
	bar(k, a, e, 0.32, 0.08, 1, "Wood")
	bar(k, e, b, 0.32, 0.08, 1, "Wood")
	k:cyl(0.08, 0.32, a, { 90, 0, 0 }, 1, "Wood")
	k:cyl(0.08, 0.32, e, { 90, 0, 0 }, 1, "Wood")
	k:cyl(0.08, 0.32, b, { 90, 0, 0 }, 1, "Wood")
	bar(k, { 0.0, 0.42, -0.03 }, { 0.12, 0.44, -0.03 }, 0.06, 0.05, 3, nil, 0.24)
	bar(k, { 0.0, 0.62, -0.03 }, { 0.12, 0.64, -0.03 }, 0.06, 0.05, 3, nil, 0.24)
	bar(k, { 0.55, 0.85, -0.03 }, { 0.48, 0.75, -0.03 }, 0.06, 0.05, 3, nil, 0.24)
	bar(k, { 0.7, 0.74, -0.03 }, { 0.63, 0.64, -0.03 }, 0.06, 0.05, 3, nil, 0.24)
	k:mark("Tip", e)
end

function R.shuriken(k, p)
	local v = pick(p.v, { "shuriken", "kunai", "card" })
	if v == "kunai" then
		k:cyl(0.6, 0.12, { 0, 0, 0 }, nil, 2, "Fabric")
		for i = 0, 2 do
			k:box({ 0.13, 0.08, 0.13 }, { 0, -0.2 + i * 0.2, 0 }, { 0, 45, 0 }, 2, "Fabric")
		end
		ring(k, "XY", 0, -0.45, 0, 0.14, 0.14, 6, 0.04, 0.04, 1, "Metal")
		local kk = k:at({ 0, 0.38, 0 }, { 0, 0, 180 })
		tipXY(kk, { 0, 0, 0 }, 0.32, 0.12, 0.05, 1, "Metal")
		tipXY(k, { 0, 0.74, 0 }, 0.32, 0.6, 0.05, 1, "Metal")
		k:box({ 0.03, 0.6, 0.07 }, { 0, 0.68, 0 }, nil, "bianco", "Metal")
		k:mark("Tip", { 0, 1.05, 0 })
	elseif v == "card" then
		k:box({ 0.65, 0.95, 0.02 }, { 0, 0.35, 0 }, nil, "bianco", nil)
		k:ball(0.17, { -0.07, 0.42, 0 }, 1, nil)
		k:ball(0.17, { 0.07, 0.42, 0 }, 1, nil)
		k:box({ 0.15, 0.15, 0.03 }, { 0, 0.34, 0 }, { 0, 0, 45 }, 1, nil)
		k:box({ 0.06, 0.1, 0.03 }, { -0.25, 0.72, 0 }, nil, 1, nil)
		k:box({ 0.06, 0.1, 0.03 }, { 0.25, -0.02, 0 }, nil, 1, nil)
		k:box({ 0.67, 0.03, 0.025 }, { 0, 0.82, 0 }, nil, 3, nil)
		k:box({ 0.67, 0.03, 0.025 }, { 0, -0.12, 0 }, nil, 3, nil)
		k:mark("Tip", { 0, 0.82, 0 })
	else
		local c = { 0, 0.35, 0 }
		k:cyl(0.06, 0.32, c, { 90, 0, 0 }, 1, "Metal")
		k:cyl(0.07, 0.1, c, { 90, 0, 0 }, "nero", nil)
		for i = 0, 3 do
			local kk = k:at(c, { 0, 0, 45 + i * 90 })
			tipXY(kk, { 0, 0.32, 0 }, 0.22, 0.4, 0.05, 1, "Metal")
			k:at(c, { 0, 0, 45 + i * 90 }):box({ 0.03, 0.3, 0.06 }, { 0, 0.25, 0 }, nil, "bianco", "Metal")
		end
		k:mark("Tip", { 0, 0.85, 0 })
	end
end

function R.energysword(k, p)
	k:cyl(1.1, 0.26, { 0, 0.05, 0 }, nil, 2, "Metal")
	for i = 0, 2 do
		k:cyl(0.08, 0.29, { 0, -0.25 + i * 0.22, 0 }, nil, "nero", "Rubber")
	end
	k:cyl(0.16, 0.3, { 0, -0.55, 0 }, nil, 3, "Metal")
	k:cyl(0.2, 0.34, { 0, 0.68, 0 }, nil, 3, "Metal")
	k:box({ 0.1, 0.12, 0.08 }, { 0, 0.35, -0.14 }, nil, 1, "Neon")
	k:box({ 0.06, 0.4, 0.1 }, { 0.14, 0.4, 0 }, nil, 3, "Metal")
	k:cyl(3.6, 0.17, { 0, 2.6, 0 }, nil, 1, "Neon")
	k:cyl(3.6, 0.3, { 0, 2.6, 0 }, nil, 1, "Neon", 0.65)
	k:ball(0.17, { 0, 4.4, 0 }, 1, "Neon")
	k:ball(0.3, { 0, 4.4, 0 }, 1, "Neon", 0.65)
	k:light({ 0, 2.6, 0 }, 1, 12, 2)
	k:mark("Tip", { 0, 4.55, 0 })
end

function R.pan(k, p)
	local v = pick(p.v, { "pan", "pot", "wok" })
	-- il fondo (la faccia che colpisce) guarda verso -Z
	if v == "pot" then
		k:cyl(1.0, 0.18, { 0, 0.15, 0.35 }, nil, 2, nil)
		k:box({ 0.14, 0.3, 0.12 }, { 0, 0.75, 0.35 }, nil, 1, "Metal")
		k:cyl(0.8, 1.1, { 0, 1.4, 0.3 }, { 90, 0, 0 }, 1, "Metal")
		k:cyl(0.06, 1.18, { 0, 1.4, 0.69 }, { 90, 0, 0 }, 3, "Metal")
		k:cyl(0.02, 0.98, { 0, 1.4, 0.72 }, { 90, 0, 0 }, "grigio_scuro", "Metal")
		k:mark("Tip", { 0, 1.95, 0.3 })
	elseif v == "wok" then
		k:cyl(1.1, 0.2, { 0, 0.0, 0.3 }, nil, "legno", "Wood")
		k:cyl(0.3, 0.12, { 0, 0.68, 0.3 }, nil, 1, "Metal")
		k:cyl(0.12, 0.95, { 0, 1.7, -0.08 }, { 90, 0, 0 }, 1, "Metal")
		k:cyl(0.12, 1.45, { 0, 1.7, 0.04 }, { 90, 0, 0 }, 1, "Metal")
		k:cyl(0.12, 1.8, { 0, 1.7, 0.16 }, { 90, 0, 0 }, 1, "Metal")
		k:cyl(0.1, 1.95, { 0, 1.7, 0.27 }, { 90, 0, 0 }, 1, "Metal")
		k:cyl(0.02, 1.75, { 0, 1.7, 0.33 }, { 90, 0, 0 }, "grigio_scuro", "Metal")
		ring(k, "YZ", 0, 2.8, 0.3, 0.12, 0.1, 4, 0.06, 0.06, 1, "Metal", -90, 90) -- maniglietta
		k:mark("Tip", { 0, 2.7, 0.2 })
	else
		k:cyl(1.3, 0.18, { 0, 0.05, 0.12 }, nil, 2, nil)
		k:cyl(0.06, 0.08, { 0, -0.55, 0.12 }, { 0, 0, 90 }, 1, "Metal")
		k:box({ 0.12, 0.25, 0.1 }, { 0, 0.78, 0.12 }, nil, 1, "Metal")
		k:cyl(0.24, 1.5, { 0, 1.6, 0.05 }, { 90, 0, 0 }, 1, "Metal")
		k:cyl(0.02, 1.3, { 0, 1.6, 0.17 }, { 90, 0, 0 }, "grigio_scuro", "Metal")
		k:mark("Tip", { 0, 2.35, 0.05 })
	end
end

function R.broom(k, p)
	local v = pick(p.v, { "broom", "mop", "rake", "shovel", "hoe" })
	k:cyl(4.9, 0.16, { 0, 0.85, 0 }, nil, 2, "Wood")
	k:cyl(0.12, 0.2, { 0, -1.6, 0 }, nil, 3, nil)
	if v == "mop" then
		k:cyl(0.3, 0.3, { 0, 3.35, 0 }, nil, 3, nil)
		for i = 0, 8 do
			local a = math.rad(i * 40)
			local r = 0.32 + (i % 2) * 0.1
			rod(k, { math.cos(a) * 0.08, 3.4, math.sin(a) * 0.08 }, { math.cos(a) * r, 4.15 + (i % 3) * 0.08, math.sin(a) * r }, 0.15, "bianco", "Fabric")
		end
		k:mark("Tip", { 0, 4.25, 0 })
	elseif v == "rake" then
		k:box({ 1.3, 0.12, 0.12 }, { 0, 3.35, 0 }, nil, 1, "Metal")
		bar(k, { 0, 3.0, 0 }, { -0.5, 3.33, 0 }, 0.05, 0.05, 1, "Metal")
		bar(k, { 0, 3.0, 0 }, { 0.5, 3.33, 0 }, 0.05, 0.05, 1, "Metal")
		for i = 0, 6 do
			local x = -0.6 + i * 0.2
			bar(k, { x, 3.37, 0 }, { x, 3.4, -0.32 }, 0.05, 0.05, 1, "Metal", 0.03)
			bar(k, { x, 3.4, -0.32 }, { x, 3.3, -0.45 }, 0.05, 0.05, 1, "Metal", 0.02)
		end
		k:mark("Tip", { 0, 3.4, -0.45 })
	elseif v == "shovel" then
		k:box({ 0.5, 0.1, 0.12 }, { 0, -1.7, 0 }, nil, 2, "Wood") -- manico a T
		k:cyl(0.5, 0.22, { 0, 3.4, 0 }, nil, 1, "Metal")
		k:box({ 0.8, 0.9, 0.06 }, { 0, 4.05, -0.05 }, nil, 1, "Metal")
		tipXY(k, { 0, 4.67, -0.05 }, 0.8, 0.35, 0.06, 1, "Metal")
		k:box({ 0.06, 0.85, 0.14 }, { -0.4, 4.05, -0.02 }, nil, 1, "Metal")
		k:box({ 0.06, 0.85, 0.14 }, { 0.4, 4.05, -0.02 }, nil, 1, "Metal")
		k:box({ 0.6, 0.06, 0.12 }, { 0, 3.62, -0.02 }, nil, 1, "Metal")
		k:mark("Tip", { 0, 4.85, -0.05 })
	elseif v == "hoe" then
		k:cyl(0.25, 0.2, { 0, 3.3, 0 }, nil, 1, "Metal")
		bar(k, { 0, 3.38, 0 }, { 0, 3.5, -0.4 }, 0.08, 0.1, 1, "Metal", 0.05)
		k:box({ 0.75, 0.5, 0.05 }, { 0, 3.28, -0.42 }, { -10, 0, 0 }, 1, "Metal")
		k:box({ 0.76, 0.06, 0.06 }, { 0, 3.04, -0.38 }, { -10, 0, 0 }, "bianco", "Metal")
		k:mark("Tip", { 0, 3.05, -0.4 })
	else
		-- scopa di saggina a ventaglio
		k:cyl(0.2, 0.24, { 0, 3.3, 0 }, nil, 3, nil)
		k:box({ 0.5, 0.35, 0.16 }, { 0, 3.55, 0 }, nil, 1, "Fabric")
		k:box({ 0.45, 1.05, 0.15 }, { 0, 4.15, 0 }, nil, 1, "Fabric")
		k:box({ 0.35, 1.0, 0.14 }, { -0.25, 4.1, 0 }, { 0, 0, 12 }, 1, "Fabric")
		k:box({ 0.35, 1.0, 0.14 }, { 0.25, 4.1, 0 }, { 0, 0, -12 }, 1, "Fabric")
		k:box({ 0.6, 0.05, 0.18 }, { 0, 3.65, 0 }, nil, 3, nil)
		k:box({ 0.75, 0.05, 0.18 }, { 0, 3.85, 0 }, nil, 3, nil)
		k:mark("Tip", { 0, 4.65, 0 })
	end
end

function R.umbrella(k, p)
	-- impugnatura a uncino nell'origine, cupola a spicchi alternati
	k:cyl(0.7, 0.16, { 0, -0.05, 0 }, nil, 2, "Wood")
	ring(k, "YZ", 0, -0.4, 0.2, 0.2, 0.2, 5, 0.15, 0.15, 2, "Wood", -90, -270)
	k:cyl(2.8, 0.07, { 0, 1.65, 0 }, nil, "grigio_scuro", "Metal")
	local r, h, base = 1.55, 0.75, 2.45
	-- otto spicchi triangolari piatti (due cunei ciascuno) che formano una piramide a otto facce
	local rc = r * math.cos(math.rad(22.5))
	local chord = 2 * r * math.sin(math.rad(22.5)) + 0.03
	local slant = math.sqrt(rc * rc + h * h)
	local tilt = math.deg(math.atan2(rc, h))
	for i = 0, 7 do
		local kk = k:at({ 0, 0, 0 }, { 0, i * 45, 0 }):at({ 0, base, -rc }, { tilt, 0, 0 })
		tipXY(kk, { 0, slant / 2, 0 }, chord, slant, 0.04, (i % 2 == 0) and 1 or 3, "Fabric")
	end
	k:cyl(0.3, 0.06, { 0, base + h + 0.12, 0 }, nil, "grigio_scuro", "Metal")
	k:mark("Tip", { 0, base + h + 0.3, 0 })
end

function R.tool(k, p)
	local v = pick(p.v, { "wrench", "screwdriver", "saw", "drill", "plunger", "scissors", "pliers", "hose", "gear" })
	if v == "gear" then
		-- ingranaggio (ruota dentata) che guarda verso -Z, impugnato per il mozzo nell'origine
		k:cyl(0.24, 1.5, nil, { 90, 0, 0 }, 1, "Metal")
		for i = 0, 9 do
			k:at({ 0, 0, 0 }, { 0, 0, i * 36 }):box({ 0.3, 0.3, 0.24 }, { 0, 0.85, 0 }, nil, 1, "Metal")
		end
		k:cyl(0.34, 0.5, nil, { 90, 0, 0 }, 2, "Metal")
		k:cyl(0.4, 0.2, nil, { 90, 0, 0 }, "nero")
		for i = 0, 3 do
			local a = math.rad(i * 90 + 45)
			k:cyl(0.25, 0.3, { math.cos(a) * 0.5, math.sin(a) * 0.5, 0 }, { 90, 0, 0 }, "grigio_scuro", "Metal")
		end
		k:mark("Tip", { 0, 1.0, 0 })
	elseif v == "hose" then
		-- lancia antincendio: tubo (1) in mano, raccordo e lancia d'ottone (2) verso +Y, il resto del tubo arrotolato sotto
		k:cyl(1.0, 0.34, { 0, 0, 0 }, nil, 1, "Fabric")
		k:cyl(0.2, 0.46, { 0, 0.55, 0 }, nil, 2, "Metal") -- raccordo
		k:box({ 0.6, 0.1, 0.12 }, { 0, 0.55, 0 }, nil, 2, "Metal") -- alette del raccordo
		k:cyl(0.35, 0.36, { 0, 0.82, 0 }, nil, 2, "Metal")
		k:cyl(0.3, 0.28, { 0, 1.13, 0 }, nil, 2, "Metal")
		k:cyl(0.25, 0.2, { 0, 1.4, 0 }, nil, 2, "Metal")
		k:cyl(0.08, 0.24, { 0, 1.55, 0 }, nil, "nero", "Rubber")
		k:box({ 0.08, 0.5, 0.08 }, { 0.26, 0.95, 0 }, nil, "nero", "Metal") -- leva
		k:box({ 0.08, 0.08, 0.2 }, { 0.26, 1.18, 0 }, nil, "nero", "Metal")
		-- tubo che scende e si avvolge in un rotolo piatto
		rod(k, { 0, -0.5, 0 }, { 0.25, -0.85, 0.05 }, 0.3, 1, "Fabric", 0.15)
		local c = { 0.85, -1.15, 0.05 }
		local ds = { 1.5, 1.2, 0.9, 0.6 }
		for i = 1, #ds do
			local col = 1
			if i % 2 == 0 then
				col = 3
			end
			k:cyl(0.3 + i * 0.03, ds[i], c, { 90, 0, 0 }, col, "Fabric")
		end
		k:cyl(0.46, 0.3, c, { 90, 0, 0 }, 2, "Metal")
		k:mark("Tip", { 0, 1.6, 0 })
		k:mark("Muzzle", { 0, 1.6, 0 })
	elseif v == "screwdriver" then
		k:cyl(0.75, 0.32, { 0, 0, 0 }, nil, 1, nil)
		for i = 0, 3 do
			k:at({ 0, 0, 0 }, { 0, i * 45, 0 }):box({ 0.36, 0.6, 0.06 }, { 0, 0, 0 }, nil, 3, nil)
		end
		k:ball(0.32, { 0, -0.38, 0 }, 1, nil)
		k:cyl(0.12, 0.18, { 0, 0.42, 0 }, nil, "acciaio", "Metal")
		k:cyl(0.85, 0.08, { 0, 0.88, 0 }, nil, "acciaio", "Metal")
		k:box({ 0.13, 0.12, 0.03 }, { 0, 1.35, 0 }, nil, "acciaio", "Metal")
		k:mark("Tip", { 0, 1.42, 0 })
	elseif v == "saw" then
		ring(k, "YZ", 0, 0, -0.2, 0.32, 0.22, 6, 0.12, 0.12, 2, "Wood")
		k:box({ 0.14, 0.4, 0.14 }, { 0, 0, -0.06 }, nil, 2, "Wood")
		k:box({ 0.03, 1.3, 0.3 }, { 0, 0.95, -0.37 }, nil, 1, "Metal")
		k:wedge({ 0.03, 1.3, 0.25 }, { 0, 0.95, -0.095 }, { 0, 180, 0 }, 1, "Metal")
		for i = 0, 6 do
			k:box({ 0.03, 0.08, 0.08 }, { 0, 0.4 + i * 0.19, -0.52 }, { 45, 0, 0 }, 1, "Metal")
		end
		k:cyl(0.06, 0.07, { 0, 0.4, -0.12 }, { 0, 0, 90 }, "oro", "Metal")
		k:mark("Tip", { 0, 1.6, -0.4 })
	elseif v == "drill" then
		-- trapano: come una pistola, punta verso +Y
		gunGrip(k, 1, nil, 0.7, 10)
		k:box({ 0.34, 0.4, 0.3 }, { 0, -0.05, -0.45 }, nil, "nero", nil) -- batteria
		k:box({ 0.32, 0.75, 0.42 }, { 0, 0.15, 0.55 }, nil, 1, nil)
		k:cyl(0.36, 0.42, { 0, -0.25, 0.55 }, nil, "nero", nil)
		k:cyl(0.25, 0.26, { 0, 0.65, 0.55 }, nil, "nero", nil)
		k:cyl(0.55, 0.07, { 0, 1.05, 0.55 }, nil, "acciaio", "Metal")
		for i = 0, 3 do
			k:box({ 0.1, 0.04, 0.04 }, { 0, 0.88 + i * 0.12, 0.55 }, { 0, i * 45, 0 }, "acciaio", "Metal")
		end
		k:box({ 0.08, 0.1, 0.15 }, { 0, 0.22, 0.27 }, nil, "nero", nil)
		k:mark("Tip", { 0, 1.33, 0.55 })
	elseif v == "plunger" then
		k:cyl(1.4, 0.13, { 0, 0.3, 0 }, nil, "legno", "Wood")
		k:ball(0.72, { 0, 1.25, 0 }, 1, "Rubber")
		k:cyl(0.16, 0.76, { 0, 1.47, 0 }, nil, 1, "Rubber")
		k:cyl(0.02, 0.6, { 0, 1.56, 0 }, nil, "nero", nil)
		k:mark("Tip", { 0, 1.56, 0 })
	elseif v == "scissors" then
		local pv = { 0, 0.4, 0 }
		bar(k, { -0.2, 0.08, 0.02 }, { 0.1, 1.35, 0.02 }, 0.1, 0.03, "acciaio", "Metal")
		bar(k, { 0.2, 0.08, -0.02 }, { -0.1, 1.35, -0.02 }, 0.1, 0.03, "acciaio", "Metal")
		k:cyl(0.1, 0.08, pv, { 90, 0, 0 }, "nero", "Metal")
		ring(k, "XY", -0.24, -0.12, 0.02, 0.14, 0.18, 6, 0.07, 0.07, 1, nil)
		ring(k, "XY", 0.24, -0.12, -0.02, 0.14, 0.18, 6, 0.07, 0.07, 1, nil)
		k:mark("Tip", { 0, 1.35, 0 })
	elseif v == "pliers" then
		local pv = { 0, 0.4, 0 }
		bar(k, { 0.02, 0.4, 0.02 }, { -0.25, -0.65, 0.02 }, 0.12, 0.06, 1, "Rubber")
		bar(k, { -0.02, 0.4, -0.02 }, { 0.25, -0.65, -0.02 }, 0.12, 0.06, 1, "Rubber")
		bar(k, { -0.04, 0.3, 0.02 }, { 0.05, 1.05, 0.02 }, 0.1, 0.06, "acciaio", "Metal")
		bar(k, { 0.04, 0.3, -0.02 }, { -0.05, 1.05, -0.02 }, 0.1, 0.06, "acciaio", "Metal")
		k:cyl(0.12, 0.15, pv, { 90, 0, 0 }, "acciaio", "Metal")
		k:box({ 0.3, 0.08, 0.06 }, { 0, 0.52, 0 }, nil, "acciaio", "Metal")
		k:mark("Tip", { 0, 1.05, 0 })
	else
		-- chiave inglese: bocca aperta sopra, anello sotto
		k:box({ 0.2, 1.0, 0.07 }, { 0, 0.1, 0 }, nil, 1, "Metal")
		k:box({ 0.48, 0.2, 0.08 }, { 0, 0.68, 0 }, nil, 1, "Metal")
		k:box({ 0.14, 0.34, 0.08 }, { -0.17, 0.92, 0 }, { 0, 0, -8 }, 1, "Metal")
		k:box({ 0.14, 0.34, 0.08 }, { 0.17, 0.92, 0 }, { 0, 0, 8 }, 1, "Metal")
		ring(k, "XY", 0, -0.55, 0, 0.17, 0.17, 6, 0.1, 0.08, 1, "Metal")
		k:mark("Tip", { 0, 1.1, 0 })
	end
end

function R.rod(k, p)
	local v = pick(p.v, { "fishing", "golf", "hockey", "racket", "tennis", "pool", "oar" })
	if v == "golf" then
		k:cyl(1.0, 0.13, { 0, 0.1, 0 }, nil, "nero", "Rubber")
		k:cyl(4.2, 0.07, { 0, 2.7, 0 }, nil, "acciaio", "Metal")
		k:box({ 0.34, 0.3, 0.5 }, { 0, 4.85, -0.18 }, nil, 1, "Metal")
		k:ball(0.42, { 0, 4.85, -0.42 }, 1, "Metal")
		k:box({ 0.36, 0.32, 0.03 }, { 0, 4.85, -0.5 }, nil, 3, "Metal")
		k:mark("Tip", { 0, 4.9, -0.3 })
	elseif v == "hockey" then
		k:box({ 0.14, 4.6, 0.2 }, { 0, 1.7, 0 }, nil, 1, "Wood")
		k:box({ 0.16, 0.6, 0.22 }, { 0, -0.3, 0 }, nil, "nero", "Fabric")
		k:box({ 0.08, 0.32, 0.95 }, { 0, 4.0, -0.38 }, { -12, 0, 0 }, 1, "Wood")
		k:box({ 0.09, 0.2, 0.5 }, { 0, 4.0, -0.5 }, { -12, 0, 0 }, "nero", "Fabric")
		k:mark("Tip", { 0, 4.0, -0.85 })
	elseif v == "racket" then
		-- racchetta da badminton: manico sottile, testa piccola
		k:cyl(1.1, 0.16, { 0, 0, 0 }, nil, 2, "Fabric")
		k:cyl(3.1, 0.06, { 0, 2.1, 0 }, nil, "acciaio", "Metal")
		ring(k, "XY", 0, 4.15, 0, 0.42, 0.55, 12, 0.07, 0.07, 1, nil)
		k:box({ 0.78, 1.05, 0.01 }, { 0, 4.15, 0 }, nil, "bianco", nil, 0.55)
		k:cyl(0.2, 0.1, { 0, 3.55, 0 }, nil, 1, nil)
		k:mark("Tip", { 0, 4.7, 0 })
	elseif v == "tennis" then
		k:box({ 0.24, 1.1, 0.24 }, { 0, 0, 0 }, nil, 2, "Fabric")
		k:box({ 0.18, 0.5, 0.16 }, { 0, 0.75, 0 }, nil, 1, nil)
		bar(k, { 0, 0.95, 0 }, { -0.4, 1.75, 0 }, 0.1, 0.14, 1, nil, 0.05)
		bar(k, { 0, 0.95, 0 }, { 0.4, 1.75, 0 }, 0.1, 0.14, 1, nil, 0.05)
		ring(k, "XY", 0, 2.6, 0, 0.75, 0.95, 14, 0.12, 0.14, 1, nil)
		k:box({ 1.4, 1.8, 0.01 }, { 0, 2.6, 0 }, nil, "bianco", nil, 0.6)
		for i = -2, 2 do
			k:box({ 0.02, 1.75 - math.abs(i) * 0.25, 0.02 }, { i * 0.25, 2.6, 0 }, nil, "bianco", nil)
			k:box({ 1.35 - math.abs(i) * 0.18, 0.02, 0.02 }, { 0, 2.6 + i * 0.32, 0 }, nil, "bianco", nil)
		end
		k:mark("Tip", { 0, 3.55, 0 })
	elseif v == "pool" then
		k:cyl(0.06, 0.22, { 0, -1.25, 0 }, nil, "nero", "Rubber")
		k:cyl(2.0, 0.2, { 0, -0.22, 0 }, nil, 2, "Wood")
		k:cyl(0.1, 0.21, { 0, 0.82, 0 }, nil, 3, "Metal")
		k:cyl(2.0, 0.15, { 0, 1.87, 0 }, nil, 1, "Wood")
		k:cyl(1.7, 0.11, { 0, 3.72, 0 }, nil, 1, "Wood")
		k:cyl(0.12, 0.11, { 0, 4.63, 0 }, nil, "bianco", nil)
		k:cyl(0.05, 0.1, { 0, 4.71, 0 }, nil, "blu", nil)
		k:mark("Tip", { 0, 4.75, 0 })
	elseif v == "oar" then
		k:cyl(4.8, 0.18, { 0, 1.2, 0 }, nil, 2, "Wood")
		k:cyl(0.5, 0.22, { 0, -1.1, 0 }, nil, 2, "Fabric")
		k:cyl(0.12, 0.26, { 0, 0.9, 0 }, nil, 3, nil)
		k:box({ 0.6, 1.3, 0.07 }, { 0, 4.2, 0 }, nil, 1, "Wood")
		tipXY(k:at({ 0, 3.37, 0 }, { 0, 0, 180 }), { 0, 0, 0 }, 0.6, 0.35, 0.07, 1, "Wood")
		tipXY(k, { 0, 4.95, 0 }, 0.6, 0.2, 0.07, 1, "Wood")
		k:box({ 0.6, 0.08, 0.08 }, { 0, 4.6, 0 }, nil, 3, nil)
		k:mark("Tip", { 0, 5.05, 0 })
	else
		-- canna da pesca: mulinello, anelli, filo con galleggiante
		k:cyl(1.0, 0.17, { 0, -0.1, 0 }, nil, 2, "Fabric")
		k:cyl(2.4, 0.09, { 0, 1.6, 0 }, nil, 1, nil)
		k:cyl(2.2, 0.055, { 0, 3.9, 0 }, nil, 1, nil)
		k:box({ 0.06, 0.15, 0.2 }, { 0, 0.6, -0.12 }, nil, 3, "Metal")
		k:cyl(0.18, 0.36, { 0, 0.6, -0.32 }, { 0, 0, 90 }, 3, "Metal")
		k:box({ 0.04, 0.22, 0.04 }, { 0.12, 0.66, -0.4 }, nil, "nero", nil)
		for i = 0, 2 do
			ring(k, "XY", 0, 1.4 + i * 1.2, -0.07, 0.05, 0.05, 4, 0.02, 0.02, "grigio", "Metal")
		end
		bar(k, { 0, 5.0, -0.03 }, { 0, 4.3, -0.35 }, 0.015, 0.015, "bianco", nil)
		k:ball(0.16, { 0, 4.25, -0.37 }, "rosso", nil)
		k:ball(0.12, { 0, 4.15, -0.37 }, "bianco", nil)
		k:mark("Tip", { 0, 5.0, 0 })
	end
end

function R.torch(k, p)
	local v = pick(p.v, { "torch", "flashlight", "candle", "lantern" })
	if v == "flashlight" then
		k:cyl(1.3, 0.28, { 0, 0.15, 0 }, nil, 1, "Metal")
		k:cyl(0.2, 0.32, { 0, -0.5, 0 }, nil, 2, "Rubber")
		k:cyl(0.2, 0.34, { 0, 0.85, 0 }, nil, 1, "Metal")
		k:cyl(0.3, 0.44, { 0, 1.08, 0 }, nil, 1, "Metal")
		k:cyl(0.06, 0.48, { 0, 1.23, 0 }, nil, 3, "Metal")
		k:cyl(0.04, 0.38, { 0, 1.25, 0 }, nil, "luce", "Neon")
		k:box({ 0.1, 0.16, 0.06 }, { 0, 0.4, -0.15 }, nil, 3, "Rubber")
		k:light({ 0, 1.4, 0 }, "luce", 16, 2)
		k:mark("Tip", { 0, 1.3, 0 })
	elseif v == "candle" then
		-- candeliere con anello per il dito
		k:cyl(0.06, 0.75, { 0, -0.2, 0 }, nil, 1, "Metal")
		k:cyl(0.2, 0.36, { 0, -0.08, 0 }, nil, 1, "Metal")
		ring(k, "XY", 0.5, -0.12, 0, 0.12, 0.12, 6, 0.05, 0.05, 1, "Metal")
		k:cyl(1.15, 0.26, { 0, 0.6, 0 }, nil, "crema", nil)
		k:ball(0.1, { 0.12, 1.0, -0.05 }, "crema", nil)
		k:ball(0.08, { -0.1, 0.8, 0.08 }, "crema", nil)
		k:cyl(0.12, 0.03, { 0, 1.24, 0 }, nil, "nero", nil)
		k:ball(0.17, { 0, 1.38, 0 }, "fiamma", "Neon")
		spike(k, { 0, 1.42, 0 }, { 0, 1, 0 }, 0.08, 0.2, "fiamma", "Neon")
		k:light({ 0, 1.4, 0 }, "fiamma", 8, 1)
		k:mark("Tip", { 0, 1.55, 0 })
	elseif v == "lantern" then
		k:cyl(0.5, 0.16, { 0, -0.15, 0 }, nil, 2, "Wood") -- impugnatura sotto
		k:box({ 0.65, 0.15, 0.65 }, { 0, 0.15, 0 }, nil, 1, "Metal")
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				k:box({ 0.06, 0.75, 0.06 }, { sx * 0.27, 0.6, sz * 0.27 }, nil, 1, "Metal")
			end
		end
		k:box({ 0.48, 0.72, 0.48 }, { 0, 0.6, 0 }, nil, "vetro", "Glass")
		k:ball(0.2, { 0, 0.55, 0 }, "fiamma", "Neon")
		k:box({ 0.65, 0.1, 0.65 }, { 0, 1.02, 0 }, nil, 1, "Metal")
		spike(k, { 0, 1.07, 0 }, { 0, 1, 0 }, 0.3, 0.3, 1, "Metal")
		ring(k, "XY", 0, 1.38, 0, 0.18, 0.15, 5, 0.05, 0.05, 1, "Metal", 0, 180)
		k:light({ 0, 0.6, 0 }, "fiamma", 12, 1.5)
		k:mark("Tip", { 0, 1.5, 0 })
	else
		k:cyl(1.3, 0.18, { 0, 0.15, 0 }, nil, 2, "Wood")
		k:cyl(0.6, 0.25, { 0, 1.05, 0 }, nil, 2, "Wood")
		k:cyl(0.42, 0.38, { 0, 1.5, 0 }, nil, 3, "Fabric")
		k:cyl(0.08, 0.4, { 0, 1.3, 0 }, nil, "ferro", "Metal")
		k:ball(0.42, { 0, 1.85, 0 }, "fuoco", "Neon", 0.15)
		spike(k, { 0, 1.9, 0 }, { 0, 1, 0 }, 0.2, 0.45, "fiamma", "Neon")
		k:fire({ 0, 1.85, 0 }, 2, nil)
		k:light({ 0, 2.0, 0 }, "fuoco", 14, 2)
		k:mark("Tip", { 0, 2.1, 0 })
	end
end

-- telo di bandiera che sventola: n pezzi a zig-zag attaccati all'asta (x = 0.06), alto H, ogni pezzo largo L
-- cols = colori dei pezzi; fn(kk, i) disegna sopra il pezzo i (sotto-kit con l'origine al bordo verso l'asta)
local function flagCloth(k, y, H, L, cols, fn)
	local x, z = 0.06, 0
	for i = 1, #cols do
		local a = 16
		if i % 2 == 0 then
			a = -16
		end
		local kk = k:at({ x, y, z }, { 0, a, 0 })
		kk:box({ L * 1.04, H, 0.05 }, { L / 2, 0, 0 }, nil, cols[i], "Fabric")
		if fn then
			fn(kk, i)
		end
		x = x + L * math.cos(math.rad(a))
		z = z - L * math.sin(math.rad(a))
	end
end

function R.sign_held(k, p)
	local v = pick(p.v, { "sign", "flag", "pirate", "sail" })
	if v == "flag" or v == "pirate" then
		k:cyl(5.6, 0.13, { 0, 1.6, 0 }, nil, "acciaio", "Metal")
		k:ball(0.26, { 0, 4.45, 0 }, "oro", "Metal")
		k:cyl(0.12, 0.2, { 0, -1.2, 0 }, nil, "grigio_scuro", "Metal")
		if v == "flag" then
			flagCloth(k, 3.55, 1.45, 0.72, { 1, 2, 1 }, nil)
		else
			-- jolly roger: telo nero con teschio e ossa incrociate (si vedono dai due lati)
			flagCloth(k, 3.5, 1.6, 0.8, { 1, 1, 1 }, function(kk, i)
				if i == 2 then
					kk:box({ 0.78, 0.09, 0.08 }, { 0.4, -0.2, 0 }, { 0, 0, 32 }, 2, nil)
					kk:box({ 0.78, 0.09, 0.08 }, { 0.4, -0.2, 0 }, { 0, 0, -32 }, 2, nil)
					kk:cyl(0.11, 0.48, { 0.4, 0.2, 0 }, { 90, 0, 0 }, 2, nil)
					kk:box({ 0.28, 0.16, 0.11 }, { 0.4, -0.02, 0 }, nil, 2, nil)
					kk:cyl(0.14, 0.13, { 0.31, 0.22, 0 }, { 90, 0, 0 }, 1, nil)
					kk:cyl(0.14, 0.13, { 0.49, 0.22, 0 }, { 90, 0, 0 }, 1, nil)
				end
			end)
		end
		k:mark("Tip", { 0, 4.55, 0 })
	elseif v == "sail" then
		-- albero con boma, randa triangolare e fiocco
		k:cyl(6.4, 0.2, { 0, 2.0, 0 }, nil, "legno", "Wood")
		k:cyl(2.9, 0.14, { 1.45, 0.45, 0 }, { 0, 0, 90 }, "legno", "Wood")
		k:wedge({ 0.06, 4.4, 2.7 }, { 1.47, 2.75, 0 }, { 0, -90, 0 }, 1, "Fabric")
		k:wedge({ 0.07, 1.0, 0.62 }, { 0.41, 4.45, 0 }, { 0, -90, 0 }, 2, "Fabric")
		k:box({ 2.7, 0.14, 0.08 }, { 1.47, 0.62, 0 }, nil, 2, "Fabric")
		k:wedge({ 0.05, 3.6, 1.3 }, { -0.75, 2.5, 0 }, { 0, 90, 0 }, 1, "Fabric")
		k:wedge({ 0.04, 0.35, 0.8 }, { 0.42, 5.2, 0 }, { 0, -90, 0 }, 3, "Fabric")
		k:cyl(0.12, 0.26, { 0, 5.24, 0 }, nil, "legno_scuro", "Wood")
		k:mark("Tip", { 0, 5.3, 0 })
	else
		-- cartello di stop strappato dal marciapiede, con il pezzo di cemento
		k:cyl(4.6, 0.14, { 0, 0.8, 0.1 }, nil, "acciaio", "Metal")
		k:box({ 0.6, 0.45, 0.55 }, { 0, -1.65, 0.1 }, { 10, 25, 5 }, "cemento", "Concrete")
		k:box({ 0.3, 0.25, 0.3 }, { 0.2, -1.45, -0.1 }, { 30, 10, 20 }, "cemento", "Concrete")
		local cy = 3.75
		local D, Db = 1.6, 1.75
		for i = 0, 3 do
			k:box({ D, D * 0.414, 0.08 }, { 0, cy, 0 }, { 0, 0, i * 45 }, 1, nil)
			k:box({ Db, Db * 0.414, 0.04 }, { 0, cy, 0.07 }, { 0, 0, i * 45 }, "bianco", nil)
		end
		k:box({ 1.0, 0.28, 0.02 }, { 0, cy, -0.05 }, nil, "bianco", nil)
		k:box({ 0.1, 0.5, 0.1 }, { 0, cy - 0.2, 0.1 }, nil, "grigio", "Metal")
		k:mark("Tip", { 0, cy + 0.85, 0 })
	end
end

function R.instrument(k, p)
	local v = pick(p.v, { "guitar", "electric", "violin", "trumpet", "sax", "flute", "microphone", "drumstick", "trombone", "tuba", "maracas", "bagpipe", "triangle", "harmonica", "castanets", "megaphone", "accordion", "banjo", "mandolin", "sitar", "balalaika", "alphorn" })
	-- si impugna per il manico; il corpo sta verso +Y, la faccia (corde) verso -Z
	if v == "electric" then
		k:box({ 0.2, 1.8, 0.1 }, { 0, 0.35, 0 }, nil, "nero", "Wood")
		k:wedge({ 0.32, 0.6, 0.1 }, { 0.06, -0.85, 0 }, { 0, 90, 180 }, 1, nil)
		for i = 0, 2 do
			k:cyl(0.12, 0.06, { 0.2, -0.65 - i * 0.16, 0 }, { 0, 0, 90 }, "argento", "Metal")
		end
		k:box({ 0.5, 0.55, 0.22 }, { 0, 1.45, 0.02 }, nil, 1, nil)
		bar(k, { -0.1, 1.35, 0.02 }, { -0.62, 2.95, 0.02 }, 0.42, 0.2, 1, nil)
		bar(k, { 0.1, 1.35, 0.02 }, { 0.62, 2.95, 0.02 }, 0.42, 0.2, 1, nil)
		k:box({ 0.34, 0.12, 0.06 }, { 0, 1.35, -0.1 }, nil, "nero", nil)
		k:box({ 0.34, 0.12, 0.06 }, { 0, 1.6, -0.1 }, nil, "nero", nil)
		for i = 0, 2 do
			k:cyl(0.06, 0.1, { 0.3 + i * 0.1, 2.0 + i * 0.2, -0.1 }, { 90, 0, 0 }, 3, "Metal")
		end
		k:box({ 0.12, 2.1, 0.01 }, { 0, 0.65, -0.065 }, nil, "bianco", "Metal", 0.3)
		k:mark("Tip", { 0, 3.0, 0 })
	elseif v == "violin" then
		k:ball(0.22, { 0, -0.75, 0 }, 1, "Wood") -- riccio
		k:box({ 0.12, 0.35, 0.12 }, { 0, -0.5, 0 }, nil, 1, "Wood")
		k:cyl(0.3, 0.04, { 0, -0.45, 0 }, { 0, 0, 90 }, "nero", nil)
		k:cyl(0.3, 0.04, { 0, -0.58, 0 }, { 0, 0, 90 }, "nero", nil)
		k:box({ 0.12, 1.6, 0.06 }, { 0, 0.45, -0.1 }, nil, "nero", nil)
		k:box({ 0.1, 0.9, 0.08 }, { 0, 0.0, 0 }, nil, 1, "Wood")
		k:cyl(0.22, 0.66, { 0, 0.85, 0 }, { 90, 0, 0 }, 1, "Wood")
		k:box({ 0.48, 0.4, 0.22 }, { 0, 1.2, 0 }, nil, 1, "Wood")
		k:cyl(0.22, 0.8, { 0, 1.55, 0 }, { 90, 0, 0 }, 1, "Wood")
		k:box({ 0.03, 0.3, 0.02 }, { -0.16, 1.32, -0.11 }, { 0, 0, 8 }, "nero", nil)
		k:box({ 0.03, 0.3, 0.02 }, { 0.16, 1.32, -0.11 }, { 0, 0, -8 }, "nero", nil)
		k:box({ 0.28, 0.05, 0.1 }, { 0, 1.4, -0.14 }, nil, "beige", "Wood") -- ponticello
		k:box({ 0.14, 0.35, 0.04 }, { 0, 1.72, -0.12 }, nil, "nero", nil)
		k:box({ 0.06, 1.85, 0.01 }, { 0, 0.6, -0.14 }, nil, "bianco", "Metal", 0.3)
		-- archetto appoggiato sulle corde
		rod(k, { -0.75, 0.75, -0.2 }, { 0.75, 1.85, -0.2 }, 0.04, 2, "Wood")
		rod(k, { -0.72, 0.7, -0.17 }, { 0.72, 1.76, -0.17 }, 0.025, "bianco", nil)
		k:box({ 0.06, 0.1, 0.08 }, { -0.7, 0.75, -0.18 }, nil, "nero", nil)
		k:mark("Tip", { 0, 1.95, 0 })
	elseif v == "trumpet" then
		local zt, zb = 0.35, -0.05
		for i = 0, 2 do
			k:cyl(0.5, 0.13, { 0, -0.1 + i * 0.16, 0.18 }, { 90, 0, 0 }, 1, "Metal")
			k:cyl(0.06, 0.16, { 0, -0.1 + i * 0.16, 0.45 }, { 90, 0, 0 }, 3, "Metal")
		end
		k:cyl(1.3, 0.08, { 0, -0.3, zt }, nil, 1, "Metal")
		k:cyl(0.15, 0.1, { 0, -1.0, zt }, nil, 1, "Metal")
		k:cyl(0.06, 0.16, { 0, -1.08, zt }, nil, 1, "Metal")
		k:cyl(1.2, 0.09, { 0, 0.45, zb }, nil, 1, "Metal")
		ring(k, "YZ", 0, -0.35, (zt + zb) / 2, 0.2, (zt - zb) / 2, 4, 0.08, 0.08, 1, "Metal", 90, 270)
		local ds = { 0.2, 0.32, 0.48, 0.7 }
		for i = 1, 4 do
			k:cyl(0.12, ds[i], { 0, 1.0 + i * 0.1, zb }, nil, 1, "Metal")
		end
		k:cyl(0.02, 0.6, { 0, 1.47, zb }, nil, "nero", nil)
		k:mark("Tip", { 0, 1.5, zb })
	elseif v == "sax" then
		k:cyl(0.8, 0.26, { 0, -0.15, 0 }, nil, 1, "Metal")
		k:cyl(0.8, 0.2, { 0, 0.6, 0 }, nil, 1, "Metal")
		bar(k, { 0, 0.95, 0 }, { 0, 1.15, -0.3 }, 0.1, 0.1, 1, "Metal", 0.05)
		bar(k, { 0, 1.15, -0.3 }, { 0, 1.1, -0.5 }, 0.08, 0.08, "nero", nil, 0.03)
		ring(k, "YZ", 0, -0.55, 0.25, 0.25, 0.25, 4, 0.28, 0.28, 1, "Metal", -90, -270)
		k:cyl(0.6, 0.3, { 0, -0.25, 0.5 }, { -6, 0, 0 }, 1, "Metal")
		k:cyl(0.12, 0.42, { 0, 0.08, 0.52 }, { -6, 0, 0 }, 1, "Metal")
		k:cyl(0.04, 0.5, { 0, 0.15, 0.53 }, { -6, 0, 0 }, 1, "Metal")
		for i = 0, 4 do
			k:cyl(0.04, 0.1, { 0, -0.4 + i * 0.22, -0.13 + i * 0.008 }, { 90, 0, 0 }, 3, "Metal")
		end
		k:mark("Tip", { 0, 0.2, 0.55 })
	elseif v == "alphorn" then
		-- corno delle alpi: lunghissimo tubo di legno che si allarga, fasce intrecciate, in fondo curva in avanti col padiglione
		local P = { { 0, -0.4, 0 }, { 0, 1.4, 0 }, { 0, 3.0, 0 }, { 0, 4.3, -0.05 }, { 0, 4.9, -0.3 }, { 0, 5.2, -0.7 }, { 0, 5.3, -1.05 } }
		local D = { 0.12, 0.17, 0.23, 0.3, 0.38, 0.48 }
		for i = 1, #P - 1 do
			rod(k, P[i], P[i + 1], D[i], 1, "Wood", 0.06)
		end
		for i = 1, 3 do
			k:cyl(0.12, D[i] + 0.06, { 0, 0.5 + (i - 1) * 1.5, 0 }, nil, 2, "Wood")
		end
		k:cyl(0.12, 0.2, { 0, -0.45, 0 }, nil, 3, "Wood")
		local b = k:at({ 0, 5.3, -1.05 }, { -90, 0, 0 })
		b:cyl(0.2, 0.62, { 0, 0.1, 0 }, nil, 1, "Wood")
		b:cyl(0.16, 0.85, { 0, 0.28, 0 }, nil, 1, "Wood")
		b:cyl(0.1, 1.05, { 0, 0.41, 0 }, nil, 2, "Wood")
		b:cyl(0.03, 0.85, { 0, 0.47, 0 }, nil, "nero")
		k:mark("Tip", { 0, 5.3, -1.5 })
	elseif v == "flute" then
		k:cyl(2.8, 0.12, { 0, 0.8, 0 }, nil, 1, "Metal")
		k:cyl(0.1, 0.14, { 0, 2.22, 0 }, nil, 1, "Metal")
		k:box({ 0.1, 0.18, 0.04 }, { 0, 1.85, -0.07 }, nil, 1, "Metal")
		k:cyl(0.02, 0.05, { 0, 1.85, -0.09 }, { 90, 0, 0 }, "nero", nil)
		for i = 0, 5 do
			k:cyl(0.03, 0.1, { 0, 0.25 + i * 0.22, -0.065 }, { 90, 0, 0 }, 3, "Metal")
		end
		k:mark("Tip", { 0, 2.25, 0 })
	elseif v == "microphone" then
		k:cyl(0.5, 0.22, { 0, 0.15, 0 }, nil, 1, nil)
		k:cyl(0.4, 0.17, { 0, -0.27, 0 }, nil, 1, nil)
		k:cyl(0.1, 0.3, { 0, 0.42, 0 }, nil, 3, "Metal")
		k:ball(0.5, { 0, 0.7, 0 }, "grigio", "DiamondPlate")
		k:box({ 0.06, 0.12, 0.03 }, { 0, 0.15, -0.11 }, nil, 3, nil)
		bar(k, { 0, -0.47, 0 }, { 0, -0.6, 0.12 }, 0.05, 0.05, "nero", "Rubber", 0.03)
		bar(k, { 0, -0.6, 0.12 }, { 0.1, -0.65, 0.35 }, 0.05, 0.05, "nero", "Rubber", 0.03)
		k:mark("Tip", { 0, 0.95, 0 })
	elseif v == "drumstick" then
		k:cyl(1.5, 0.14, { 0, 0.15, 0 }, nil, 1, "Wood")
		k:cyl(0.4, 0.1, { 0, 1.1, 0 }, nil, 1, "Wood")
		k:cyl(0.12, 0.07, { 0, 1.35, 0 }, nil, 1, "Wood")
		k:ball(0.13, { 0, 1.45, 0 }, 1, "Wood")
		k:cyl(0.04, 0.15, { 0, -0.4, 0 }, nil, 3, nil)
		k:mark("Tip", { 0, 1.5, 0 })
	elseif v == "trombone" then
		-- coulisse lunga in avanti (due tubi con la curva in cima), campana sopra (+Z) che guarda avanti
		for sx = -1, 1, 2 do
			k:cyl(2.5, 0.09, { sx * 0.13, 1.15, 0 }, nil, 1, "Metal")
		end
		k:cyl(0.36, 0.1, { 0, 2.42, 0 }, { 0, 0, 90 }, 1, "Metal")
		k:box({ 0.34, 0.06, 0.06 }, { 0, 0.15, 0 }, nil, 3, "Metal")
		k:cyl(0.25, 0.12, { -0.13, -0.2, 0 }, nil, 1, "Metal")
		k:cyl(0.08, 0.2, { -0.13, -0.36, 0 }, nil, 1, "Metal")
		k:cyl(1.7, 0.1, { 0.13, 0.55, 0.42 }, nil, 1, "Metal")
		ring(k, "YZ", 0.13, -0.3, 0.21, 0.2, 0.21, 4, 0.1, 0.1, 1, "Metal", 90, 270)
		local ds = { 0.2, 0.32, 0.5, 0.75 }
		for i = 1, 4 do
			k:cyl(0.12, ds[i], { 0.13, 1.4 + i * 0.11, 0.42 }, nil, 1, "Metal")
		end
		k:cyl(0.02, 0.65, { 0.13, 1.89, 0.42 }, nil, "nero", nil)
		k:box({ 0.06, 0.06, 0.42 }, { 0.13, 1.1, 0.21 }, nil, 3, "Metal")
		k:mark("Tip", { 0, 2.5, 0 })
	elseif v == "tuba" then
		-- corpo a spirale (ruota di tubi), pistoni davanti, campana enorme verso l'alto
		k:cyl(0.5, 1.15, { 0, 0.45, 0.05 }, { 90, 0, 0 }, 1, "Metal")
		k:cyl(0.54, 0.62, { 0, 0.45, 0.05 }, { 90, 0, 0 }, 2, "Metal")
		k:cyl(1.3, 0.32, { 0.32, 1.25, 0.05 }, nil, 1, "Metal")
		local ds = { 0.45, 0.62, 0.85, 1.1, 1.35 }
		for i = 1, 5 do
			k:cyl(0.14, ds[i], { 0.32, 1.85 + i * 0.12, 0.05 }, nil, 1, "Metal")
		end
		k:cyl(0.03, 1.2, { 0.32, 2.56, 0.05 }, nil, "nero", nil)
		for i = 0, 2 do
			k:cyl(0.5, 0.11, { -0.32 + i * 0.15, 1.05, -0.3 }, nil, 3, "Metal")
			k:cyl(0.06, 0.14, { -0.32 + i * 0.15, 1.33, -0.3 }, nil, 3, "Metal")
		end
		k:box({ 0.5, 0.08, 0.3 }, { -0.17, 0.82, -0.18 }, nil, 1, "Metal")
		bar(k, { -0.4, 0.9, 0 }, { -0.55, 1.45, -0.15 }, 0.08, 0.08, 1, "Metal", 0.04)
		k:cyl(0.12, 0.14, { -0.55, 1.5, -0.15 }, nil, 3, "Metal")
		k:mark("Tip", { 0.32, 2.6, 0.05 })
	elseif v == "maracas" then
		k:cyl(0.9, 0.16, { 0, 0.15, 0 }, nil, 2, "Wood")
		k:cyl(0.12, 0.22, { 0, -0.3, 0 }, nil, 2, "Wood")
		k:ball(0.78, { 0, 0.92, 0 }, 1, nil)
		k:cyl(0.06, 0.8, { 0, 0.92, 0 }, nil, 3, nil)
		k:cyl(0.05, 0.6, { 0, 1.12, 0 }, nil, 3, nil)
		k:cyl(0.05, 0.6, { 0, 0.72, 0 }, nil, 3, nil)
		k:ball(0.12, { 0, 0.92, -0.38 }, 2, nil)
		k:ball(0.12, { 0.38, 0.92, 0 }, 2, nil)
		k:ball(0.12, { 0, 1.3, 0 }, 3, nil)
		k:mark("Tip", { 0, 1.32, 0 })
	elseif v == "bagpipe" then
		-- sacca di stoffa scozzese, tre bordoni in alto, chanter in basso e cannello per soffiare
		k:ball(1.0, { 0, 0.6, 0 }, 1, "Fabric")
		k:ball(0.8, { 0.15, 0.25, 0.05 }, 1, "Fabric")
		k:cyl(1.02, 0.07, { 0, 0.6, 0 }, { 0, 0, 90 }, 2, "Fabric")
		k:cyl(1.02, 0.07, { 0, 0.6, 0 }, { 90, 0, 0 }, 2, "Fabric")
		local L = { 1.8, 1.3, 1.3 }
		for i = 1, 3 do
			local x = -0.2 + (i - 1) * 0.2
			local a = (i - 2) * 10
			local kk = k:at({ x, 0.95, 0.15 }, { -12, 0, -a })
			kk:cyl(L[i], 0.09, { 0, L[i] / 2, 0 }, nil, "legno_scuro", "Wood")
			kk:cyl(0.18, 0.18, { 0, L[i] * 0.55, 0 }, nil, "osso", nil)
			kk:cyl(0.22, 0.2, { 0, L[i], 0 }, nil, "legno_scuro", "Wood")
			k:at({ x, 0.95, 0.15 }, { -12, 0, -a }):cyl(0.06, 0.22, { 0, L[i] + 0.1, 0 }, nil, 3, "Metal")
		end
		k:cyl(0.9, 0.1, { 0.05, -0.45, -0.1 }, { 8, 0, 0 }, "legno_scuro", "Wood")
		k:cyl(0.14, 0.18, { 0.05, -0.92, -0.17 }, nil, "legno_scuro", "Wood")
		bar(k, { -0.2, 0.75, -0.4 }, { -0.3, 1.0, -0.9 }, 0.07, 0.07, "legno_scuro", "Wood", 0.03)
		k:mark("Tip", { 0, 2.6, 0 })
	elseif v == "triangle" then
		-- triangolo d'acciaio aperto in un angolo, appeso al cordino, con la bacchetta
		local A, B, C = { -0.55, 0.25, 0 }, { 0.55, 0.25, 0 }, { 0, 1.2, 0 }
		bar(k, { A[1] + 0.12, A[2], 0 }, B, 0.07, 0.07, 1, "Metal", 0.05)
		bar(k, B, C, 0.07, 0.07, 1, "Metal", 0.05)
		bar(k, C, { A[1] + 0.06, A[2] + 0.1, 0 }, 0.07, 0.07, 1, "Metal", 0.05)
		bar(k, { 0, 1.2, 0 }, { 0, 1.55, 0 }, 0.025, 0.025, "nero", nil)
		k:box({ 0.2, 0.4, 0.1 }, { 0, 1.62, 0 }, nil, 2, nil)
		k:box({ 0.12, 0.25, 0.12 }, { 0, 0.0, 0 }, nil, 2, "Rubber")
		rod(k, { 0, 0.05, -0.15 }, { 0.2, 0.75, -0.25 }, 0.05, 1, "Metal")
		k:mark("Tip", { 0, 1.75, 0 })
	elseif v == "harmonica" then
		-- armonica a bocca: barretta orizzontale con la fila di buchi verso -Z
		k:box({ 1.3, 0.3, 0.2 }, { 0, 0.3, 0 }, nil, 2, "Wood")
		k:box({ 1.34, 0.08, 0.3 }, { 0, 0.47, 0 }, nil, 1, "Metal")
		k:box({ 1.34, 0.08, 0.3 }, { 0, 0.13, 0 }, nil, 1, "Metal")
		for i = 0, 6 do
			k:box({ 0.1, 0.12, 0.04 }, { -0.48 + i * 0.16, 0.3, -0.1 }, nil, "nero", nil)
		end
		k:box({ 0.5, 0.05, 0.02 }, { 0.2, 0.47, -0.16 }, nil, 3, "Metal")
		k:box({ 0.14, 0.2, 0.14 }, { 0, 0.0, 0 }, nil, 1, "Metal")
		k:mark("Tip", { 0, 0.55, 0 })
	elseif v == "castanets" then
		-- due conchiglie di legno legate dal cordino (aperte, si vede il dentro)
		k:box({ 0.1, 0.35, 0.1 }, { 0, 0.1, 0 }, nil, "rosso", "Fabric")
		ring(k, "YZ", 0, 0.35, 0, 0.1, 0.1, 5, 0.04, 0.04, "rosso", "Fabric")
		local s1 = k:at({ 0, 0.45, 0 }, { -18, 0, 0 })
		s1:cyl(0.1, 0.7, { 0, 0.35, -0.05 }, { 90, 0, 0 }, 1, "Wood")
		s1:cyl(0.04, 0.5, { 0, 0.35, -0.12 }, { 90, 0, 0 }, 2, "Wood")
		local s2 = k:at({ 0, 0.45, 0 }, { 18, 0, 0 })
		s2:cyl(0.1, 0.7, { 0, 0.35, 0.05 }, { 90, 0, 0 }, 1, "Wood")
		s2:cyl(0.04, 0.5, { 0, 0.35, 0.12 }, { 90, 0, 0 }, 2, "Wood")
		k:mark("Tip", { 0, 0.85, 0 })
	elseif v == "megaphone" then
		-- impugnatura a pistola, cono che si allarga in avanti (+Y)
		k:box({ 0.18, 0.55, 0.22 }, { 0, -0.05, 0.25 }, { -15, 0, 0 }, 2, nil)
		k:box({ 0.06, 0.15, 0.08 }, { 0, 0.1, 0.05 }, nil, 3, nil)
		k:cyl(0.3, 0.3, { 0, 0.15, 0.5 }, nil, 2, nil)
		local ds = { 0.38, 0.52, 0.68, 0.86, 1.05, 1.25 }
		for i = 1, 6 do
			k:cyl(0.2, ds[i], { 0, 0.2 + i * 0.19, 0.5 }, nil, 1, nil)
		end
		k:cyl(0.12, 1.32, { 0, 1.42, 0.5 }, nil, 3, nil)
		k:cyl(0.02, 1.15, { 0, 1.49, 0.5 }, nil, "grigio_scuro", nil)
		k:box({ 0.3, 0.12, 0.04 }, { 0, 0.7, 0.12 }, nil, 3, nil)
		k:mark("Tip", { 0, 1.5, 0.5 })
	elseif v == "accordion" then
		-- tastiera a destra, mantice a fisarmonica al centro, bottoni a sinistra
		local y = 0.75
		k:box({ 0.25, 1.3, 0.75 }, { 0.62, y, 0 }, nil, 1, nil)
		k:box({ 0.06, 1.1, 0.3 }, { 0.62, y, -0.36 }, nil, "bianco", nil)
		for i = 0, 4 do
			k:box({ 0.07, 0.1, 0.14 }, { 0.62, y - 0.42 + i * 0.21, -0.45 }, nil, "nero", nil)
		end
		k:box({ 0.25, 1.3, 0.75 }, { -0.62, y, 0 }, nil, 1, nil)
		for i = 0, 3 do
			k:cyl(0.06, 0.1, { -0.62 + (i % 2) * 0.06, y - 0.36 + i * 0.24, -0.39 }, { 90, 0, 0 }, "bianco", nil)
		end
		for i = 0, 6 do
			local c = 2
			local d = 0.7
			if i % 2 == 1 then
				c = "nero"
				d = 0.62
			end
			k:box({ 0.14, 1.22 * d / 0.7, d }, { -0.42 + i * 0.14, y, 0 }, nil, c, "Fabric")
		end
		k:box({ 0.12, 0.12, 0.6 }, { 0, y + 0.72, 0.1 }, nil, "nero", "Fabric")
		k:box({ 0.12, 0.65, 0.06 }, { 0.62, y, 0.4 }, nil, "nero", "Fabric")
		k:mark("Tip", { 0, 1.5, 0 })
	elseif v == "banjo" then
		-- banjo: manico lungo con la quinta chiavetta di lato, cassa tonda a tamburo con la pelle chiara (1)
		k:box({ 0.3, 0.45, 0.08 }, { 0, -0.85, 0.02 }, nil, 2, "Wood")
		for s = -1, 1, 2 do
			for i = 0, 1 do
				k:cyl(0.1, 0.06, { s * 0.2, -0.75 - i * 0.18, 0.02 }, { 0, 0, 90 }, "argento", "Metal")
			end
		end
		k:box({ 0.18, 2.1, 0.1 }, { 0, 0.4, 0 }, nil, 2, "Wood")
		k:cyl(0.1, 0.06, { 0.14, 0.5, 0 }, { 0, 0, 90 }, "argento", "Metal") -- quinta chiavetta
		local c = { 0, 2.15, 0.12 }
		k:cyl(0.36, 1.45, c, { 90, 0, 0 }, 2, "Wood")
		k:cyl(0.06, 1.55, { 0, 2.15, -0.06 }, { 90, 0, 0 }, "argento", "Metal")
		k:cyl(0.04, 1.3, { 0, 2.15, -0.09 }, { 90, 0, 0 }, 1, "Fabric")
		for i = 0, 7 do
			local a = math.rad(i * 45 + 22.5)
			k:box({ 0.06, 0.14, 0.4 }, { 0.74 * math.cos(a), 2.15 + 0.74 * math.sin(a), 0.12 }, { 0, 0, i * 45 + 22.5 + 90 }, "argento", "Metal")
		end
		k:box({ 0.3, 0.06, 0.04 }, { 0, 2.0, -0.12 }, nil, 2, "Wood") -- ponticello
		k:wedge({ 0.04, 0.35, 0.22 }, { 0, 2.62, -0.11 }, { 90, 0, 0 }, "argento", "Metal")
		k:box({ 0.1, 2.7, 0.01 }, { 0, 1.15, -0.06 }, nil, "bianco", "Metal", 0.3)
		k:mark("Tip", { 0, 2.9, 0.12 })
	elseif v == "mandolin" then
		-- mandolino: manico corto, cassa a goccia col dorso a pancia (a "bacello"), buca ovale
		k:box({ 0.3, 0.45, 0.08 }, { 0, -0.75, 0.02 }, { -12, 0, 0 }, 2, "Wood")
		for s = -1, 1, 2 do
			for i = 0, 1 do
				k:cyl(0.1, 0.06, { s * 0.2, -0.65 - i * 0.16, 0.05 }, { 0, 0, 90 }, "argento", "Metal")
			end
		end
		k:box({ 0.18, 1.25, 0.1 }, { 0, 0.05, 0 }, nil, 2, "Wood")
		local c = { 0, 1.5, 0.08 }
		k:cyl(0.12, 1.15, c, { 90, 0, 0 }, 1, "Wood")
		k:ball(1.1, { 0, 1.48, 0.22 }, 1, "Wood")
		tipXY(k:at({ 0, 1.2, 0.08 }, { 0, 0, 180 }), { 0, 0.35, 0 }, 0.9, 0.7, 0.12, 1, "Wood")
		k:box({ 0.28, 0.1, 0.24 }, { 0, 0.72, 0.15 }, nil, 1, "Wood")
		k:cyl(0.02, 0.32, { 0, 1.25, -0.02 }, { 90, 0, 0 }, "nero", nil)
		k:box({ 0.22, 0.12, 0.04 }, { 0, 1.75, -0.03 }, nil, 2, "Wood")
		k:box({ 0.36, 0.05, 0.03 }, { 0, 1.98, -0.02 }, nil, "argento", "Metal")
		k:box({ 0.12, 2.0, 0.01 }, { 0, 0.85, -0.06 }, nil, "bianco", "Metal", 0.3)
		k:mark("Tip", { 0, 2.05, 0.1 })
	elseif v == "sitar" then
		-- sitar: manico lunghissimo con i tasti ad arco, zucca grande in fondo e zucchetta in cima al manico
		k:box({ 0.32, 4.2, 0.16 }, { 0, 0.6, 0.04 }, nil, 2, "Wood")
		k:box({ 0.34, 4.0, 0.04 }, { 0, 0.6, -0.06 }, nil, 3, "Wood")
		for i = 0, 6 do
			k:cyl(0.36, 0.05, { 0, -1.1 + i * 0.42, -0.1 }, { 0, 0, 90 }, "argento", "Metal")
		end
		for i = 0, 3 do
			k:cyl(0.2, 0.06, { 0.22, -0.6 + i * 0.5, 0.04 }, { 0, 0, 90 }, 2, "Wood")
			k:ball(0.1, { 0.33, -0.6 + i * 0.5, 0.04 }, 3, "Wood")
		end
		k:ball(0.7, { 0, -1.55, 0.25 }, 1, "Wood") -- zucchetta in cima
		k:cyl(0.1, 0.4, { 0, -1.55, 0.12 }, nil, 3, "Wood")
		k:box({ 0.3, 0.5, 0.12 }, { 0, -1.65, 0.04 }, nil, 2, "Wood")
		k:ball(1.55, { 0, 3.15, 0.3 }, 1, "Wood") -- zucca
		k:cyl(0.1, 1.2, { 0, 3.15, -0.43 }, { 90, 0, 0 }, 3, "Wood")
		k:cyl(0.06, 0.6, { 0, 3.15, -0.5 }, { 90, 0, 0 }, 2, "Wood")
		k:box({ 0.36, 0.08, 0.1 }, { 0, 3.1, -0.55 }, nil, "osso", nil) -- ponticello
		k:box({ 0.1, 4.6, 0.01 }, { 0, 1.0, -0.1 }, nil, "bianco", "Metal", 0.3)
		k:mark("Tip", { 0, 3.9, 0.3 })
	elseif v == "balalaika" then
		-- balalaika: cassa a triangolo con la punta verso il manico, tre corde, paletta con tre chiavette
		k:box({ 0.3, 0.45, 0.08 }, { 0, -0.75, 0.02 }, nil, 2, "Wood")
		for i = 0, 2 do
			local x = 0.2
			if i == 1 then
				x = -0.2
			end
			k:cyl(0.1, 0.06, { x, -0.62 - i * 0.14, 0.02 }, { 0, 0, 90 }, "argento", "Metal")
		end
		k:box({ 0.18, 1.6, 0.1 }, { 0, 0.25, 0 }, nil, 2, "Wood")
		tipXY(k:at({ 0, 2.75, 0.12 }, { 0, 0, 180 }), { 0, 0.85, 0 }, 1.9, 1.7, 0.32, 1, "Wood")
		k:box({ 1.9, 0.08, 0.34 }, { 0, 2.75, 0.12 }, nil, 2, "Wood")
		k:cyl(0.02, 0.26, { 0, 1.85, -0.05 }, { 90, 0, 0 }, "nero", nil)
		k:box({ 0.28, 0.06, 0.04 }, { 0, 2.35, -0.06 }, nil, 2, "Wood")
		k:box({ 0.5, 0.35, 0.02 }, { 0, 1.7, -0.05 }, nil, 3, "Wood")
		k:box({ 0.08, 2.4, 0.01 }, { 0, 0.95, -0.06 }, nil, "bianco", "Metal", 0.3)
		k:mark("Tip", { 0, 2.8, 0.12 })
	else
		-- chitarra acustica
		k:box({ 0.32, 0.5, 0.08 }, { 0, -0.78, 0.02 }, nil, 2, "Wood")
		for s = -1, 1, 2 do
			for i = 0, 2 do
				k:cyl(0.1, 0.06, { s * 0.2, -0.62 - i * 0.15, 0.02 }, { 0, 0, 90 }, "argento", "Metal")
			end
		end
		k:box({ 0.2, 1.75, 0.1 }, { 0, 0.33, 0 }, nil, 2, "Wood")
		k:cyl(0.4, 1.1, { 0, 1.55, 0.12 }, { 90, 0, 0 }, 1, "Wood")
		k:box({ 0.95, 0.5, 0.4 }, { 0, 1.95, 0.12 }, nil, 1, "Wood")
		k:cyl(0.4, 1.45, { 0, 2.4, 0.12 }, { 90, 0, 0 }, 1, "Wood")
		k:cyl(0.02, 0.4, { 0, 1.85, -0.08 }, { 90, 0, 0 }, "nero", nil)
		k:box({ 0.45, 0.1, 0.04 }, { 0, 2.6, -0.09 }, nil, 2, "Wood")
		k:box({ 0.14, 3.3, 0.01 }, { 0, 1.0, -0.06 }, nil, "bianco", "Metal", 0.3)
		k:mark("Tip", { 0, 3.1, 0.12 })
	end
end

return R
