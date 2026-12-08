--[[
	Ricette dei modelli: OGGETTI (parte 2) — simboli, cibo, bevande, piante, funghi, candele, contenitori.
	Convenzione: il Root e' il centro della base (l'oggetto sta sopra y = 0), +Y su, il davanti verso -Z.
	Ogni ricetta: function(k, p) ... end  (k = kit, p.v = variante). Vedi Kit per i metodi di k.
	Il cibo usa colori fissi quando il colore fa parte di "cosa e'" (pane, formaggio, pomodoro...);
	1/2/3 solo per le parti che ha senso ricolorare (piatti, tazze, glassa, vasi...).
]]

local R = {}

-- colore esatto (r, g, b) quando nessun nome di Colori va bene
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

-- ========================================================================= AIUTANTI

-- chiama la funzione della variante (sconosciuta o "" = la prima della lista)
local function run(tbl, order, k, p)
	local f = tbl[p.v or ""]
	if not f then
		f = tbl[order]
	end
	f(k)
end

-- triangolo isoscele nel piano XY (spessore t lungo Z): base larga w in "pos", punta verso +Y alta h
local function tri(k, w, h, t, pos, rot, c, mat)
	local kk = k:at(pos, rot)
	kk:wedge({ t, h, w / 2 }, { -w / 4, h / 2, 0 }, { 0, 90, 0 }, c, mat)
	kk:wedge({ t, h, w / 2 }, { w / 4, h / 2, 0 }, { 0, -90, 0 }, c, mat)
end

-- foglia a rombo nel piano XY: attaccata in pos, punta verso +Y (ruotata di rot)
local function leaf(k, len, w, pos, rot, c, t)
	local kk = k:at(pos, rot)
	tri(kk, w, len * 0.62, t or 0.04, { 0, len * 0.38, 0 }, nil, c or "foglia")
	tri(kk, w, len * 0.38, t or 0.04, { 0, len * 0.38, 0 }, { 0, 0, 180 }, c or "foglia")
end

-- arco di cilindri nel piano XY (centro cx,cy raggio r, angoli in gradi). d = numero o function(t)
local function arc(k, cx, cy, r, a0, a1, n, d, c, mat, joints, z)
	local step = (a1 - a0) / n
	local function dia(t)
		if type(d) == "function" then
			return d(t)
		end
		return d
	end
	for i = 1, n do
		local t = (i - 0.5) / n
		local a = a0 + step * (i - 0.5)
		local dd = dia(t)
		local len = math.abs(math.rad(step)) * r + dd * 0.3
		k:cyl(len, dd, { cx + r * math.cos(math.rad(a)), cy + r * math.sin(math.rad(a)), z or 0 }, { 0, 0, a }, c, mat)
		if joints and i < n then
			local b = a0 + step * i
			k:ball(dia(i / n), { cx + r * math.cos(math.rad(b)), cy + r * math.sin(math.rad(b)), z or 0 }, c, mat)
		end
	end
end

-- arco di blocchi nel piano XY: w = larghezza radiale (numero o function(t)), t = spessore lungo Z
local function boxArc(k, cx, cy, r, a0, a1, n, w, t, c, mat, z)
	local step = (a1 - a0) / n
	for i = 1, n do
		local f = (i - 0.5) / n
		local a = a0 + step * (i - 0.5)
		local ww = w
		if type(w) == "function" then
			ww = w(f)
		end
		local len = math.abs(math.rad(step)) * r * 1.12 + 0.02
		k:box({ ww, len, t }, { cx + r * math.cos(math.rad(a)), cy + r * math.sin(math.rad(a)), z or 0 }, { 0, 0, a }, c, mat)
	end
end

-- barra (blocco) nel piano XY da (x1,y1) a (x2,y2), larga w, spessa t
local function bar(k, x1, y1, x2, y2, w, t, c, mat, z)
	local dx = x2 - x1
	local dy = y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	local a = math.deg(math.atan2(-dx, dy))
	return k:box({ w, len, t }, { (x1 + x2) / 2, (y1 + y2) / 2, z or 0 }, { 0, 0, a }, c, mat)
end

-- cilindro fra due punti 3D
local function rod(k, p1, p2, d, c, mat)
	local vx = p2[1] - p1[1]
	local vy = p2[2] - p1[2]
	local vz = p2[3] - p1[3]
	local len = math.sqrt(vx * vx + vy * vy + vz * vz)
	local rz = math.deg(math.atan2(-vx, math.sqrt(vy * vy + vz * vz)))
	local rx = math.deg(math.atan2(vz, vy))
	return k:cyl(len, d, { (p1[1] + p2[1]) / 2, (p1[2] + p2[2]) / 2, (p1[3] + p2[3]) / 2 }, { rx, 0, rz }, c, mat)
end

-- disco con l'asse lungo Z (faccia verso il davanti)
local function discZ(k, d, t, pos, c, mat, transp)
	return k:cyl(t, d, pos, { 90, 0, 0 }, c, mat, transp)
end

-- righe "meridiane" su una sfera (dischi sottili verticali un po' piu' larghi della sfera)
local function meridians(k, n, d, c0, c, off, t)
	for i = 1, n do
		k:cyl(t or 0.03, d + 0.025, c0, { 0, (off or 0) + (i - 1) * 180 / n, 90 }, c)
	end
end

-- puntino appoggiato su una sfera (centro c0, raggio r) nella direzione (polare phi da +Y, azimut th)
local function dot(k, c0, r, phi, th, diam, c, mat)
	local s = math.sin(math.rad(phi))
	local x = c0[1] + (r - diam * 0.3) * s * math.sin(math.rad(th))
	local y = c0[2] + (r - diam * 0.3) * math.cos(math.rad(phi))
	local z = c0[3] - (r - diam * 0.3) * s * math.cos(math.rad(th))
	return k:ball(diam, { x, y, z }, c, mat)
end

-- piatto bianco
local function plate(k, d, c)
	k:cyl(0.03, d * 0.7, { 0, 0.015, 0 }, nil, c or "bianco")
	k:cyl(0.04, d, { 0, 0.05, 0 }, nil, c or "bianco")
	return 0.07
end

-- ciotola a gradini (colore c): ritorna la quota del bordo
local function bowl(k, d, c, mat)
	k:cyl(0.12, d * 0.55, { 0, 0.06, 0 }, nil, c, mat)
	k:cyl(0.16, d * 0.82, { 0, 0.2, 0 }, nil, c, mat)
	k:cyl(0.18, d, { 0, 0.37, 0 }, nil, c, mat)
	return 0.46
end

-- contenuto piatto dentro un bordo alto "top" (sporge appena sopra)
local function fill(k, d, top, c, mat)
	return k:cyl(0.04, d, { 0, top - 0.01, 0 }, nil, c, mat)
end

-- vaso da fiori (colore c): ritorna la quota della terra
local function flowerPot(k, d, h, c)
	k:cyl(h * 0.5, d * 0.78, { 0, h * 0.25, 0 }, nil, c)
	k:cyl(h * 0.5 - 0.1, d * 0.88, { 0, h * 0.75 - 0.05, 0 }, nil, c)
	k:cyl(0.14, d, { 0, h - 0.07, 0 }, nil, c)
	k:cyl(0.03, d * 0.86, { 0, h, 0 }, nil, "terra")
	return h
end

-- fiammella (sfera + punta) al neon, con luce
local function flame(k, pos, s)
	s = s or 1
	k:ball(0.13 * s, { pos[1], pos[2], pos[3] }, "fiamma", "Neon")
	k:ball(0.08 * s, { pos[1], pos[2] + 0.07 * s, pos[3] }, "giallo_chiaro", "Neon")
	k:ball(0.04 * s, { pos[1], pos[2] + 0.12 * s, pos[3] }, "giallo_chiaro", "Neon")
end

-- cappello a cono di n cunei (raggio r, alto h, base a quota y)
local function coneCap(k, y, r, h, n, c, mat)
	local w = 2 * r * math.tan(math.pi / n) * 1.04
	for i = 1, n do
		k:at({ 0, 0, 0 }, { 0, (i - 1) * 360 / n, 0 }):wedge({ w, h, r }, { 0, y + h / 2, -r / 2 }, nil, c, mat)
	end
end

-- ========================================================================= SYMBOL
local T = 0.35 -- spessore delle icone
local SYM = {}

function SYM.star(k)
	local cy = 0.82
	discZ(k, 0.9, T, { 0, cy, 0 }, 1)
	for i = 0, 4 do
		tri(k:at({ 0, cy, 0 }, { 0, 0, i * 72 }), 0.6, 0.62, T, { 0, 0.33, 0 }, nil, 1)
	end
	discZ(k, 0.3, 0.03, { 0.12, cy + 0.12, -T / 2 - 0.01 }, 3)
end

function SYM.heart(k)
	discZ(k, 1.0, T, { -0.42, 1.35, 0 }, 1)
	discZ(k, 1.0, T, { 0.42, 1.35, 0 }, 1)
	tri(k, 1.84, 1.28, T, { 0, 1.42, 0 }, { 0, 0, 180 }, 1)
	discZ(k, 0.26, 0.03, { 0.5, 1.55, -T / 2 - 0.01 }, 3)
end

function SYM.moon(k)
	-- falce: il bordo esterno resta sul cerchio (raggio 0.8), quello interno si allarga verso le punte
	local n = 11
	for i = 1, n do
		local t = (i - 0.5) / n
		local a = math.rad(55 + 250 * t)
		local w = 0.1 + 0.46 * math.sin(math.pi * t)
		local r = 0.8 - w / 2
		local len = math.rad(250 / n) * 0.8 * 1.12
		k:box({ w, len, T }, { math.cos(a) * r, 0.82 + math.sin(a) * r, 0 }, { 0, 0, math.deg(a) }, 1)
	end
end

function SYM.lightning(k)
	-- girato di 180 gradi: chi guarda il davanti (da -Z) vede il simbolo dritto
	k = k:at({ 0, 0, 0 }, { 0, 180, 0 })
	bar(k, 0.34, 1.97, -0.1, 1.05, 0.42, T, 1)
	k:box({ 0.66, 0.26, T }, { 0.02, 1.05, 0 }, nil, 1)
	tri(k, 0.46, 1.06, T, { 0.13, 0.98, 0 }, { 0, 0, 157.8 }, 1)
end

function SYM.skull(k)
	discZ(k, 1.3, 0.5, { 0, 1.22, 0 }, 1)
	k:box({ 0.8, 0.55, 0.42 }, { 0, 0.42, 0 }, nil, 1)
	discZ(k, 0.38, 0.06, { -0.28, 1.15, -0.25 }, "nero")
	discZ(k, 0.38, 0.06, { 0.28, 1.15, -0.25 }, "nero")
	tri(k, 0.2, 0.22, 0.06, { 0, 0.9, -0.25 }, { 0, 0, 180 }, "nero")
	k:box({ 0.62, 0.035, 0.03 }, { 0, 0.42, -0.215 }, nil, "nero")
	for i = -1, 1 do
		k:box({ 0.035, 0.36, 0.03 }, { i * 0.17, 0.4, -0.215 }, nil, "nero")
	end
end

function SYM.question(k)
	-- girato di 180 gradi: chi guarda il davanti (da -Z) vede il simbolo dritto
	k = k:at({ 0, 0, 0 }, { 0, 180, 0 })
	boxArc(k, 0, 1.38, 0.4, 165, -85, 8, 0.3, T, 1)
	k:box({ 0.3, 0.5, T }, { 0.035, 0.78, 0 }, nil, 1)
	discZ(k, 0.36, T, { 0.035, 0.19, 0 }, 1)
end

function SYM.exclamation(k)
	discZ(k, 0.46, T, { 0, 1.75, 0 }, 1)
	k:box({ 0.46, 0.7, T }, { 0, 1.4, 0 }, nil, 1)
	tri(k, 0.46, 0.5, T, { 0, 1.06, 0 }, { 0, 0, 180 }, 1)
	discZ(k, 0.4, T, { 0, 0.2, 0 }, 1)
end

function SYM.note(k)
	-- girato di 180 gradi: chi guarda il davanti (da -Z) vede il simbolo dritto
	k = k:at({ 0, 0, 0 }, { 0, 180, 0 })
	discZ(k, 0.52, T, { -0.42, 0.27, 0 }, 1)
	discZ(k, 0.52, T, { 0.45, 0.45, 0 }, 1)
	k:box({ 0.11, 1.38, T }, { -0.21, 0.98, 0 }, nil, 1)
	k:box({ 0.11, 1.38, T }, { 0.66, 1.16, 0 }, nil, 1)
	bar(k, -0.26, 1.6, 0.71, 1.8, 0.22, T, 1)
	bar(k, -0.26, 1.33, 0.71, 1.53, 0.14, T, 1)
end

function SYM.peace(k)
	boxArc(k, 0, 0.88, 0.75, 0, 360, 14, 0.2, T, 1)
	k:box({ 0.18, 1.5, T }, { 0, 0.88, 0 }, nil, 1)
	bar(k, 0, 0.88, -0.53, 0.35, 0.18, T, 1)
	bar(k, 0, 0.88, 0.53, 0.35, 0.18, T, 1)
end

function SYM.plus(k)
	k:box({ 0.6, 1.8, T }, { 0, 0.9, 0 }, nil, 1)
	k:box({ 1.8, 0.6, T }, { 0, 0.9, 0 }, nil, 1)
	k:box({ 0.72, 1.92, T * 0.6 }, { 0, 0.9, 0.05 }, nil, 2)
	k:box({ 1.92, 0.72, T * 0.6 }, { 0, 0.9, 0.05 }, nil, 2)
end

-- doppia elica del DNA: due file di palline che girano attorno all'asse, unite dai pioli
function SYM.helix(k)
	local r = 0.48
	for i = 0, 9 do
		local a = i * 36
		local y = 0.2 + i * 0.19
		local ca, sa = math.cos(math.rad(a)), math.sin(math.rad(a))
		k:ball(0.26, { r * ca, y, r * sa }, 1)
		k:ball(0.26, { -r * ca, y, -r * sa }, 2)
		k:box({ 2 * r - 0.15, 0.07, 0.07 }, { 0, y, 0 }, { 0, -a, 0 }, 3)
	end
end

-- freccina del mouse: punta in alto a sinistra, codino in basso a destra, bordo nero dietro
function SYM.cursor(k)
	-- girato di 180 gradi: chi guarda il davanti (da -Z) vede la freccia dritta
	k = k:at({ 0, 0, 0 }, { 0, 180, 0 })
	local a = k:at({ 0.25, 0.1, 0 }, { 0, 0, 24 })
	tri(a, 1.15, 1.25, T, { 0, 0.85, 0 }, nil, 1)
	a:box({ 0.32, 0.95, T }, { 0, 0.45, 0 }, nil, 1)
	tri(a, 1.45, 1.55, T * 0.6, { 0, 0.68, T * 0.45 }, nil, 2)
	a:box({ 0.56, 1.1, T * 0.6 }, { 0, 0.5, T * 0.45 }, nil, 2)
end

-- stemma dell'eroe sul petto: scudo a cinque punte col bordo e una stella al centro
function SYM.emblem(k)
	local function shield(w, top, mid, bot, z, t, c)
		k:box({ w, top - mid, t }, { 0, (top + mid) / 2, z }, nil, c)
		tri(k, w, mid - bot, t, { 0, mid, z }, { 0, 0, 180 }, c)
	end
	shield(1.9, 2.0, 1.25, 0.05, 0.08, T * 0.6, 2)
	shield(1.6, 1.86, 1.25, 0.32, 0, T, 1)
	local cy = 1.25
	discZ(k, 0.42, 0.06, { 0, cy, -T / 2 - 0.02 }, 3)
	for i = 0, 4 do
		tri(k:at({ 0, cy, -T / 2 - 0.02 }, { 0, 0, i * 72 }), 0.3, 0.32, 0.06, { 0, 0.16, 0 }, nil, 3)
	end
end

R.symbol = function(k, p)
	run(SYM, "star", k, p)
end

-- ========================================================================= FOOD_ROUND
local FR = {}

local function stalk(k, x, y, z, len, tilt, c)
	k:cyl(len, 0.06, { x - math.sin(math.rad(tilt or 0)) * len / 2, y + len / 2, z }, { 0, 0, tilt or 0 }, c or "marrone_scuro")
end

function FR.apple(k)
	k:ball(0.9, { 0, 0.45, 0 }, "rosso")
	k:cyl(0.03, 0.2, { 0, 0.895, 0 }, nil, "rosso_scuro")
	stalk(k, 0, 0.86, 0, 0.25, 12)
	leaf(k, 0.32, 0.16, { 0.02, 0.98, 0 }, { 0, 20, -60 })
end

function FR.orange(k)
	k:ball(0.85, { 0, 0.425, 0 }, "arancione")
	k:cyl(0.04, 0.14, { 0, 0.85, 0 }, nil, "verde_scuro")
	leaf(k, 0.3, 0.15, { 0.02, 0.86, 0 }, { 0, -30, -70 }, "verde")
end

function FR.lemon(k)
	k:ball(0.66, { 0, 0.33, 0 }, "giallo")
	k:cyl(0.12, 0.34, { -0.3, 0.33, 0 }, { 0, 0, 90 }, "giallo")
	k:cyl(0.12, 0.34, { 0.3, 0.33, 0 }, { 0, 0, 90 }, "giallo")
	k:cyl(0.1, 0.16, { -0.4, 0.33, 0 }, { 0, 0, 90 }, "giallo")
	k:cyl(0.1, 0.16, { 0.4, 0.33, 0 }, { 0, 0, 90 }, "giallo")
	leaf(k, 0.3, 0.15, { 0.05, 0.62, 0 }, { 0, 0, -65 }, "verde")
end

function FR.tomato(k)
	k:ball(0.85, { 0, 0.42, 0 }, "pomodoro")
	for i = 0, 4 do
		k:at({ 0, 0.84, 0 }, { 0, i * 72, 0 }):box({ 0.07, 0.03, 0.26 }, { 0, 0, -0.12 }, { -12, 0, 0 }, "verde")
	end
	stalk(k, 0, 0.84, 0, 0.12, 0, "verde")
end

function FR.cherry(k)
	k:ball(0.38, { -0.2, 0.19, 0 }, "rosso")
	k:ball(0.38, { 0.2, 0.19, 0.05 }, "rosso")
	rod(k, { -0.2, 0.36, 0 }, { 0.04, 0.95, 0.02 }, 0.035, "verde_scuro")
	rod(k, { 0.2, 0.36, 0.05 }, { 0.04, 0.95, 0.02 }, 0.035, "verde_scuro")
	leaf(k, 0.3, 0.14, { 0.04, 0.94, 0.02 }, { 0, 0, -55 }, "foglia")
end

function FR.peach(k)
	k:ball(0.85, { 0, 0.42, 0 }, "pesca")
	k:cyl(0.025, 0.87, { 0, 0.42, 0 }, { 0, 35, 90 }, "salmone")
	stalk(k, 0, 0.82, 0, 0.1, 0)
	leaf(k, 0.32, 0.16, { 0.02, 0.86, 0 }, { 0, 10, -55 })
end

function FR.grape(k)
	local rows = { { 4, 0.78 }, { 3, 0.58 }, { 2, 0.38 }, { 1, 0.17 } }
	for r = 1, #rows do
		local n = rows[r][1]
		for i = 1, n do
			local x = (i - (n + 1) / 2) * 0.22
			k:ball(0.27, { x, rows[r][2], (i % 2) * 0.08 - 0.04 }, rgb(106, 44, 142))
		end
		if n >= 2 then
			k:ball(0.25, { 0.03, rows[r][2] + 0.08, 0.14 }, rgb(90, 35, 120))
		end
	end
	stalk(k, 0, 0.88, 0, 0.18, 10, "marrone")
	leaf(k, 0.4, 0.26, { 0.0, 0.95, 0.05 }, { 0, 0, -70 }, "foglia")
end

function FR.coconut(k)
	k:ball(0.85, { 0, 0.42, 0 }, "marrone")
	meridians(k, 3, 0.85, { 0, 0.42, 0 }, "marrone_scuro", 15)
	k:cyl(0.05, 0.45, { 0, 0.8, 0 }, nil, "bianco")
	rod(k, { 0.04, 0.78, 0 }, { 0.2, 1.25, -0.05 }, 0.05, "rosa")
	k:cyl(0.025, 0.36, { -0.14, 0.97, 0 }, { 0, 0, 25 }, 3)
	k:cyl(0.5, 0.025, { -0.08, 0.86, 0 }, { 0, 0, 25 }, "legno")
end

function FR.watermelon(k)
	k:ball(1.0, { -0.12, 0.5, 0.15 }, "foglia")
	meridians(k, 6, 1.0, { -0.12, 0.5, 0.15 }, "verde_scuro", 0, 0.07)
	-- fetta davanti
	local s = k:at({ 0.38, 0.02, -0.45 }, { 0, -40, 0 })
	tri(s, 0.75, 0.55, 0.12, { 0, 0.6, 0 }, { 0, 0, 180 }, "fragola")
	s:box({ 0.78, 0.07, 0.14 }, { 0, 0.62, 0 }, nil, "verde_chiaro")
	s:box({ 0.78, 0.06, 0.14 }, { 0, 0.67, 0 }, nil, "verde_scuro")
	for i = -1, 1 do
		s:box({ 0.04, 0.06, 0.13 }, { i * 0.14, 0.42 - math.abs(i) * 0.04, -0.01 }, nil, "nero")
	end
end

function FR.pumpkin(k)
	for i = 0, 5 do
		local a = math.rad(i * 60)
		k:ball(0.56, { math.sin(a) * 0.24, 0.32, -math.cos(a) * 0.24 }, "arancione")
	end
	k:ball(0.62, { 0, 0.38, 0 }, "arancione")
	k:cyl(0.24, 0.12, { 0.02, 0.74, 0 }, { 0, 0, -12 }, "verde_scuro")
	leaf(k, 0.3, 0.2, { 0.02, 0.68, 0 }, { 0, 30, 70 }, "foglia")
end

-- zucca di Halloween intagliata: occhi e naso a triangolo, bocca a denti, luce dentro
function FR.jackolantern(k)
	for i = 0, 5 do
		local a = math.rad(i * 60)
		k:ball(0.56, { math.sin(a) * 0.24, 0.32, -math.cos(a) * 0.24 }, "arancione")
	end
	k:ball(0.62, { 0, 0.38, 0 }, "arancione")
	k:cyl(0.24, 0.12, { 0.02, 0.74, 0 }, { 0, 0, -12 }, "verde_scuro")
	local g = "fiamma"
	for sx = -1, 1, 2 do
		tri(k, 0.17, 0.14, 0.1, { sx * 0.12, 0.37, -0.43 }, { 22, -sx * 22, 0 }, g, "Neon")
	end
	tri(k, 0.09, 0.08, 0.1, { 0, 0.29, -0.48 }, nil, g, "Neon")
	k:box({ 0.3, 0.08, 0.1 }, { 0, 0.2, -0.44 }, { -22, 0, 0 }, g, "Neon")
	k:box({ 0.18, 0.05, 0.1 }, { 0, 0.15, -0.43 }, { -30, 0, 0 }, g, "Neon")
	for i = -1, 1, 2 do
		k:box({ 0.06, 0.06, 0.1 }, { i * 0.07, 0.25, -0.47 }, { -22, 0, 0 }, g, "Neon")
	end
	k:light({ 0, 0.35, -0.3 }, "fiamma", 10, 1.5)
end

function FR.onion(k)
	k:ball(0.78, { 0, 0.4, 0 }, "ocra")
	meridians(k, 3, 0.78, { 0, 0.4, 0 }, "pesca", 20)
	k:cyl(0.16, 0.24, { 0, 0.82, 0 }, nil, "ocra")
	k:cyl(0.14, 0.13, { 0, 0.96, 0 }, nil, "ocra")
	k:cyl(0.12, 0.06, { 0.01, 1.08, 0 }, { 0, 0, -10 }, "marrone")
	k:cyl(0.03, 0.18, { 0, 0.02, 0 }, nil, "beige")
end

function FR.potato(k)
	k:ball(0.6, { -0.12, 0.3, 0 }, "cartone")
	k:ball(0.5, { 0.18, 0.26, -0.04 }, "cartone")
	k:ball(0.46, { 0.02, 0.27, 0.14 }, "cartone")
	dot(k, { -0.12, 0.3, 0 }, 0.3, 70, -30, 0.06, "marrone")
	dot(k, { -0.12, 0.3, 0 }, 0.3, 40, 20, 0.06, "marrone")
	dot(k, { 0.18, 0.26, -0.04 }, 0.25, 80, 40, 0.06, "marrone")
	dot(k, { 0.18, 0.26, -0.04 }, 0.25, 45, 90, 0.06, "marrone")
end

function FR.egg(k)
	k:cyl(0.05, 0.42, { 0, 0.025, 0 }, nil, 1)
	k:cyl(0.14, 0.16, { 0, 0.12, 0 }, nil, 1)
	k:cyl(0.2, 0.46, { 0, 0.29, 0 }, nil, 1)
	k:ball(0.58, { 0, 0.5, 0 }, "crema")
	k:ball(0.5, { 0, 0.6, 0 }, "crema")
end

function FR.meatball(k)
	k:cyl(0.04, 0.95, { 0, 0.02, 0 }, nil, "bianco")
	k:ball(0.7, { 0, 0.39, 0 }, "marrone")
	dot(k, { 0, 0.39, 0 }, 0.35, 60, -20, 0.14, "marrone_scuro")
	dot(k, { 0, 0.39, 0 }, 0.35, 85, 40, 0.12, "marrone_scuro")
	dot(k, { 0, 0.39, 0 }, 0.35, 40, 120, 0.12, "marrone_scuro")
	k:cyl(0.08, 0.42, { 0, 0.71, 0 }, nil, "pomodoro")
	k:ball(0.2, { 0.05, 0.73, -0.05 }, "pomodoro")
	k:box({ 0.12, 0.03, 0.08 }, { -0.06, 0.77, 0.02 }, { 0, 30, 0 }, "foglia")
end

function FR.plum(k)
	k:ball(0.66, { 0, 0.33, 0 }, rgb(107, 42, 99))
	k:ball(0.5, { 0, 0.42, 0.04 }, rgb(107, 42, 99))
	k:cyl(0.02, 0.68, { 0, 0.33, 0 }, { 0, 20, 90 }, rgb(74, 26, 69))
	stalk(k, 0, 0.66, 0.02, 0.14, 8)
	leaf(k, 0.26, 0.13, { 0.02, 0.72, 0.02 }, { 0, 0, 60 }, "foglia")
end

function FR.lime(k)
	k:ball(0.56, { -0.2, 0.28, 0.15 }, "verde")
	k:cyl(0.1, 0.1, { -0.5, 0.28, 0.15 }, { 0, 0, 90 }, "verde")
	-- rotella
	local s = k:at({ 0.22, 0.29, -0.18 }, { 0, -40, 0 })
	discZ(s, 0.56, 0.11, { 0, 0, 0 }, "verde")
	discZ(s, 0.48, 0.13, { 0, 0, 0 }, "verde_chiaro")
	for i = 0, 2 do
		s:box({ 0.46, 0.025, 0.14 }, { 0, 0, 0 }, { 0, 0, i * 60 }, "crema")
	end
end

function FR.blueberry(k)
	local c = rgb(60, 76, 156)
	local pts = { { -0.17, 0.18, 0 }, { 0.17, 0.18, 0.02 }, { 0, 0.46, 0.04 } }
	for i = 1, 3 do
		local q = pts[i]
		k:ball(0.36, q, c)
		k:cyl(0.03, 0.12, { q[1], q[2] + 0.17, q[3] }, nil, "blu_notte")
	end
	leaf(k, 0.26, 0.14, { 0.05, 0.6, 0.04 }, { 0, 0, -60 }, "foglia")
end

R.food_round = function(k, p)
	run(FR, "apple", k, p)
end

-- ========================================================================= FOOD_LONG
local FL = {}

function FL.banana(k)
	arc(k, -0.85, 0.77, 1.0, -42, 42, 6, function(t)
		return 0.2 + 0.16 * math.sin(math.pi * t)
	end, "giallo", nil, true)
	k:cyl(0.1, 0.12, { -0.1, 0.07, 0 }, { 0, 0, -45 }, "marrone_scuro")
	k:cyl(0.24, 0.1, { -0.2, 1.52, 0 }, { 0, 0, 50 }, "oliva")
end

function FL.carrot(k)
	local s = k:at({ 0, 0.04, 0 }, { 0, 0, 12 })
	local d = { 0.1, 0.18, 0.26, 0.33, 0.38 }
	for i = 1, 5 do
		s:cyl(0.23, d[i], { 0, (i - 0.5) * 0.22, 0 }, nil, "arancione")
	end
	s:cyl(0.03, 0.39, { 0, 0.4, 0 }, nil, "rame")
	s:cyl(0.03, 0.34, { 0, 0.75, 0 }, nil, "rame")
	for i = -1, 1 do
		s:at({ 0, 1.1, 0 }, { 0, 0, i * 25 }):box({ 0.06, 0.55, 0.06 }, { 0, 0.27, 0 }, nil, "verde")
	end
	s:at({ 0, 1.1, 0 }, { -25, 0, 0 }):box({ 0.06, 0.5, 0.06 }, { 0, 0.25, 0 }, nil, "foglia")
end

function FL.corn(k)
	local s = k:at({ 0, 0.05, 0 }, { 0, 0, 10 })
	s:cyl(1.0, 0.38, { 0, 0.6, 0 }, nil, "giallo")
	s:ball(0.38, { 0, 1.1, 0 }, "giallo")
	for i = 1, 5 do
		s:cyl(0.025, 0.4, { 0, 0.2 + i * 0.16, 0 }, nil, "senape")
	end
	meridians(s, 3, 0.38, { 0, 0.65, 0 }, "senape", 0)
	for i = 0, 2 do
		local h = s:at({ 0, 0.05, 0 }, { 0, i * 120 + 20, 0 })
		tri(h, 0.3, 0.75, 0.04, { 0, 0, -0.19 }, { -14, 0, 0 }, "foglia")
	end
end

function FL.cucumber(k)
	local s = k:at({ 0, 0.12, 0 }, { 0, 0, 35 })
	s:cyl(1.0, 0.32, { 0, 0.5, 0 }, nil, "verde_scuro")
	s:ball(0.32, { 0, 0, 0 }, "verde_scuro")
	s:ball(0.32, { 0, 1.0, 0 }, "verde_scuro")
	s:cyl(0.1, 0.06, { 0, 1.2, 0 }, nil, "oliva")
	for i = 1, 6 do
		local a = math.rad(i * 110)
		s:ball(0.07, { math.sin(a) * 0.15, i * 0.14, -math.cos(a) * 0.15 }, "verde")
	end
end

function FL.eggplant(k)
	local s = k:at({ 0, 0, 0 }, { 0, 0, 18 })
	local c = rgb(74, 31, 92)
	s:ball(0.62, { 0, 0.31, 0 }, c)
	s:ball(0.5, { 0, 0.62, 0 }, c)
	s:ball(0.38, { 0, 0.88, 0 }, c)
	s:cyl(0.1, 0.3, { 0, 1.06, 0 }, nil, "verde")
	for i = 0, 3 do
		s:at({ 0, 1.03, 0 }, { 0, i * 90 + 45, 0 }):wedge({ 0.12, 0.2, 0.08 }, { 0, -0.06, -0.16 }, { 180, 0, 0 }, "verde")
	end
	s:cyl(0.2, 0.08, { 0, 1.2, 0 }, nil, "verde_scuro")
end

function FL.baguette(k)
	local s = k:at({ 0, 0.14, 0 }, { 0, 0, 24 })
	s:cyl(1.3, 0.3, { 0, 0.65, 0 }, nil, "pane")
	s:ball(0.3, { 0, 0, 0 }, "pane")
	s:ball(0.3, { 0, 1.3, 0 }, "pane")
	for i = 1, 4 do
		s:box({ 0.2, 0.05, 0.04 }, { 0, i * 0.26, -0.13 }, { 0, 0, 40 }, "crema")
	end
	s:box({ 0.34, 0.4, 0.34 }, { 0, 0.18, 0 }, nil, "carta")
end

function FL.sausage(k)
	local c = "ruggine"
	arc(k, -0.7, 0.42, 0.75, -32, 32, 3, 0.3, c, nil, true)
	k:ball(0.3, { -0.7 + 0.75 * math.cos(math.rad(-32)), 0.42 + 0.75 * math.sin(math.rad(-32)), 0 }, c)
	k:ball(0.3, { -0.7 + 0.75 * math.cos(math.rad(32)), 0.42 + 0.75 * math.sin(math.rad(32)), 0 }, c)
	k:cyl(0.12, 0.08, { -0.06, 0.88, 0 }, nil, "beige")
	arc(k, 0.58, 1.32, 0.75, 148, 212, 3, 0.3, c, nil, true)
	k:ball(0.3, { 0.58 + 0.75 * math.cos(math.rad(212)), 1.32 + 0.75 * math.sin(math.rad(212)), 0 }, c)
	k:ball(0.3, { 0.58 + 0.75 * math.cos(math.rad(148)), 1.32 + 0.75 * math.sin(math.rad(148)), 0 }, c)
	k:cyl(0.12, 0.08, { -0.05, 1.8, 0 }, nil, "beige")
end

function FL.hotdog(k)
	local s = k:at({ 0, 0.4, 0 }, { 0, 0, 25 })
	s:cyl(1.1, 0.3, { 0, 0, -0.14 }, { 0, 0, 90 }, "pane")
	s:cyl(1.1, 0.3, { 0, 0, 0.14 }, { 0, 0, 90 }, "pane")
	s:cyl(1.2, 0.27, { 0, 0.15, 0 }, { 0, 0, 90 }, "ruggine")
	s:ball(0.27, { -0.6, 0.15, 0 }, "ruggine")
	s:ball(0.27, { 0.6, 0.15, 0 }, "ruggine")
	for i = 0, 4 do
		s:box({ 0.22, 0.04, 0.05 }, { -0.4 + i * 0.2, 0.29, 0 }, { 0, 45 * ((i % 2) * 2 - 1), 0 }, "giallo")
	end
end

function FL.fries(k)
	k:box({ 0.6, 0.55, 0.36 }, { 0, 0.275, 0 }, nil, 1)
	k:box({ 0.3, 0.2, 0.02 }, { 0, 0.3, -0.185 }, nil, 3)
	local f = { { -0.2, 0, -8 }, { -0.1, 0.08, 4 }, { 0, -0.05, -3 }, { 0.1, 0.06, 10 }, { 0.2, -0.02, 5 },
		{ -0.15, -0.1, 12 }, { 0.05, 0.1, -10 }, { 0.15, -0.1, -6 }, { -0.05, 0.02, 2 } }
	for i = 1, #f do
		k:box({ 0.075, 0.6, 0.075 }, { f[i][1], 0.62 + (i % 3) * 0.06, f[i][2] }, { 0, i * 20, f[i][3] }, "giallo_chiaro")
	end
end

function FL.churro(k)
	local s = k:at({ 0, 0, 0 }, { 0, 0, 15 })
	s:cyl(0.4, 0.34, { 0, 0.2, 0 }, nil, 1)
	s:cyl(0.04, 0.36, { 0, 0.38, 0 }, nil, 3)
	s:cyl(1.25, 0.2, { 0, 0.75, 0 }, nil, "caramello")
	for i = 0, 3 do
		s:box({ 0.06, 1.25, 0.27 }, { 0, 0.75, 0 }, { 0, i * 45, 0 }, "caramello")
	end
	for i = 1, 5 do
		s:box({ 0.04, 0.04, 0.04 }, { (i % 2) * 0.1 - 0.05, 0.5 + i * 0.15, -0.13 }, { 0, i * 30, 0 }, "bianco")
	end
end

function FL.leek(k)
	local s = k:at({ 0, 0.04, 0 }, { 0, 0, 8 })
	s:cyl(0.55, 0.3, { 0, 0.3, 0 }, nil, "bianco")
	s:cyl(0.35, 0.28, { 0, 0.75, 0 }, nil, "verde_chiaro")
	for i = -1, 1 do
		s:at({ 0, 0.9, 0 }, { 0, 0, i * 18 }):box({ 0.2, 0.7, 0.05 }, { 0, 0.33, 0 }, nil, "verde_scuro")
	end
	s:at({ 0, 0.9, 0 }, { -18, 0, 0 }):box({ 0.05, 0.6, 0.2 }, { 0, 0.3, 0 }, nil, "verde")
	for i = -1, 1 do
		s:cyl(0.08, 0.03, { i * 0.07, 0.0, 0 }, { 0, 0, i * 30 }, "beige")
	end
end

function FL.pepper(k)
	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		k:ball(0.42, { math.sin(a) * 0.14, 0.24, -math.cos(a) * 0.14 }, 1)
		k:ball(0.48, { math.sin(a) * 0.15, 0.56, -math.cos(a) * 0.15 }, 1)
	end
	k:cyl(0.5, 0.5, { 0, 0.45, 0 }, nil, 1)
	k:cyl(0.06, 0.3, { 0, 0.8, 0 }, nil, "verde_scuro")
	k:cyl(0.24, 0.1, { 0.02, 0.92, 0 }, { 0, 0, -12 }, "verde_scuro")
end

function FL.chili(k)
	arc(k, 0.55, 0.72, 0.75, 245, 165, 6, function(t)
		return 0.05 + 0.18 * t
	end, "rosso", nil, true)
	local x = 0.55 + 0.75 * math.cos(math.rad(165))
	local y = 0.72 + 0.75 * math.sin(math.rad(165))
	k:ball(0.24, { x, y, 0 }, "verde")
	rod(k, { x, y, 0 }, { x + 0.15, y + 0.25, 0 }, 0.06, "verde_scuro")
end

function FL.fishfood(k)
	k:cyl(1.45, 0.06, { 0, 0.725, 0 }, nil, "legno_chiaro")
	local c = "caramello"
	k:ball(0.42, { 0, 0.82, 0 }, c)
	k:ball(0.4, { 0, 1.02, 0 }, c)
	k:ball(0.3, { 0, 0.62, 0 }, c)
	k:ball(0.22, { 0, 0.48, 0 }, c)
	tri(k, 0.4, 0.3, 0.05, { 0, 0.2, 0 }, nil, "ocra")
	tri(k, 0.16, 0.22, 0.04, { 0.17, 0.85, 0 }, { 0, 0, -70 }, "ocra")
	tri(k, 0.16, 0.22, 0.04, { -0.17, 0.85, 0 }, { 0, 0, 70 }, "ocra")
	k:ball(0.08, { 0.07, 1.1, -0.15 }, "bianco")
	k:ball(0.04, { 0.07, 1.1, -0.19 }, "nero")
	for i = 0, 2 do
		k:box({ 0.3, 0.035, 0.03 }, { 0, 0.66 + i * 0.14, -0.2 + math.abs(i - 1) * 0.02 }, { 0, 0, 30 }, "marrone_scuro")
	end
end

-- spiedino in piedi: bastoncino a punta con pezzi di carne (1) alternati a verdure (2 e 3)
function FL.skewer(k)
	k:cyl(1.9, 0.05, { 0, 0.95, 0 }, nil, "legno_chiaro")
	k:cyl(0.12, 0.03, { 0, 1.96, 0 }, nil, "legno_chiaro")
	local C = { 1, 2, 1, 3, 1, 2 }
	for i = 1, #C do
		local y = 0.35 + (i - 1) * 0.24
		if C[i] == 1 then
			k:box({ 0.3, 0.22, 0.3 }, { 0, y, 0 }, { 0, i * 25, 8 }, 1)
		else
			k:box({ 0.36, 0.1, 0.32 }, { 0, y, 0 }, { 0, i * 40, 0 }, C[i])
		end
	end
	k:box({ 0.32, 0.03, 0.04 }, { 0, 0.42, -0.16 }, { 0, 0, 10 }, "marrone_scuro")
	k:box({ 0.32, 0.03, 0.04 }, { 0, 0.9, -0.16 }, { 0, 0, -10 }, "marrone_scuro")
end

R.food_long = function(k, p)
	run(FL, "banana", k, p)
end

-- ========================================================================= FOOD_DISH
local FD = {}

function FD.pizza(k)
	k:cyl(0.14, 1.4, { 0, 0.07, 0 }, nil, "pane")
	k:cyl(0.04, 1.26, { 0, 0.14, 0 }, nil, "pomodoro")
	k:cyl(0.04, 1.14, { 0, 0.155, 0 }, nil, "formaggio")
	for i = 0, 5 do
		local a = math.rad(i * 60 + 30)
		k:cyl(0.04, 0.22, { math.sin(a) * 0.38, 0.17, -math.cos(a) * 0.38 }, nil, rgb(180, 50, 42))
	end
	k:cyl(0.04, 0.22, { 0, 0.17, 0 }, nil, rgb(180, 50, 42))
	for i = 0, 2 do
		k:box({ 1.36, 0.05, 0.03 }, { 0, 0.165, 0 }, { 0, i * 60, 0 }, "ocra")
	end
	k:box({ 0.14, 0.03, 0.08 }, { 0.2, 0.185, 0.1 }, { 0, 30, 0 }, "foglia")
	k:box({ 0.14, 0.03, 0.08 }, { -0.25, 0.185, -0.15 }, { 0, -40, 0 }, "foglia")
	k:ball(0.08, { -0.12, 0.17, 0.3 }, "nero")
	k:ball(0.08, { 0.3, 0.17, -0.12 }, "nero")
end

function FD.burger(k)
	k:cyl(0.2, 1.0, { 0, 0.1, 0 }, nil, "pane")
	k:cyl(0.18, 1.06, { 0, 0.29, 0 }, nil, "marrone_scuro")
	k:box({ 0.92, 0.04, 0.92 }, { 0, 0.4, 0 }, { 0, 45, 0 }, "formaggio")
	k:cyl(0.05, 1.12, { 0, 0.445, 0 }, nil, "foglia")
	k:cyl(0.06, 0.96, { 0, 0.5, 0 }, nil, "pomodoro")
	k:cyl(0.1, 1.0, { 0, 0.57, 0 }, nil, "pane")
	k:ball(1.0, { 0, 0.54, 0 }, "pane")
	local seeds = { { 0, 60 }, { 120, 45 }, { 240, 50 }, { 60, 25 }, { 200, 20 }, { 300, 35 } }
	for i = 1, #seeds do
		dot(k, { 0, 0.54, 0 }, 0.5, seeds[i][2], seeds[i][1], 0.07, "crema")
	end
end

function FD.sandwich(k)
	local function half(s)
		local layers = { { 0.1, "beige", 0 }, { 0.04, "foglia", 0.07 }, { 0.06, "rosa", 0.02 }, { 0.04, "formaggio", 0.04 }, { 0.1, "beige", 0 } }
		local y = 0
		for i = 1, #layers do
			local L = layers[i]
			s:wedge({ L[1], 0.9 + L[3], 0.9 + L[3] }, { 0, y + L[1] / 2, 0 }, { 0, 0, 90 }, L[2])
			y = y + L[1]
		end
	end
	half(k:at({ 0.06, 0, 0.06 }, nil))
	half(k:at({ -0.08, 0, -0.08 }, { 0, 190, 0 }))
	k:cyl(0.6, 0.03, { 0.25, 0.45, 0.25 }, nil, "legno_chiaro")
	k:ball(0.12, { 0.25, 0.72, 0.25 }, "verde_scuro")
end

function FD.cake(k)
	plate(k, 1.4)
	k:cyl(0.28, 1.1, { 0, 0.21, 0 }, nil, "crema_gelato")
	k:cyl(0.06, 1.12, { 0, 0.38, 0 }, nil, 1)
	k:cyl(0.24, 1.1, { 0, 0.53, 0 }, nil, "crema_gelato")
	k:cyl(0.07, 1.16, { 0, 0.68, 0 }, nil, 1)
	for i = 0, 7 do
		local a = math.rad(i * 45)
		k:ball(0.17, { math.sin(a) * 0.47, 0.74, -math.cos(a) * 0.47 }, "bianco")
	end
	for i = 0, 3 do
		local a = math.rad(i * 90 + 20)
		k:box({ 0.1, 0.18, 0.05 }, { math.sin(a) * 0.57, 0.6, -math.cos(a) * 0.57 }, { 0, -i * 90 - 20, 0 }, 1)
	end
	k:cyl(0.3, 0.06, { 0, 0.86, 0 }, nil, 3)
	flame(k, { 0, 1.06, 0 }, 1)
	k:ball(0.14, { 0.2, 0.78, -0.15 }, "rosso")
end

function FD.pie(k)
	k:cyl(0.06, 1.24, { 0, 0.03, 0 }, nil, "argento")
	k:cyl(0.24, 1.18, { 0, 0.16, 0 }, nil, "pane")
	k:cyl(0.04, 1.02, { 0, 0.28, 0 }, nil, 1)
	for i = 0, 13 do
		local a = math.rad(i * 360 / 14)
		k:ball(0.17, { math.sin(a) * 0.54, 0.29, -math.cos(a) * 0.54 }, "pane")
	end
	for i = -1, 1 do
		k:box({ 1.02, 0.04, 0.1 }, { 0, 0.31, i * 0.26 }, nil, "pane")
		k:box({ 0.1, 0.04, 1.02 }, { i * 0.26, 0.32, 0 }, nil, "pane")
	end
end

-- torta alla panna (quella da tirare in faccia): teglia, bordo di pasta, montagna di panna (1) con i ciuffi (2) e la ciliegina
function FD.pie_cream(k)
	k:cyl(0.06, 1.32, { 0, 0.03, 0 }, nil, "argento", "Metal")
	k:cyl(0.2, 1.22, { 0, 0.15, 0 }, nil, "pane")
	for i = 0, 13 do
		local a = math.rad(i * 360 / 14)
		k:ball(0.17, { math.sin(a) * 0.56, 0.27, -math.cos(a) * 0.56 }, "pane")
	end
	k:cyl(0.16, 1.02, { 0, 0.32, 0 }, nil, 1)
	k:cyl(0.16, 0.8, { 0, 0.46, 0 }, nil, 1)
	k:ball(0.72, { 0, 0.52, 0 }, 1)
	for i = 0, 7 do
		local a = math.rad(i * 45 + 22)
		k:ball(0.26, { math.sin(a) * 0.4, 0.46, -math.cos(a) * 0.4 }, 2)
		k:ball(0.14, { math.sin(a) * 0.4, 0.6, -math.cos(a) * 0.4 }, 2)
	end
	k:ball(0.3, { 0, 0.86, 0 }, 2)
	k:ball(0.22, { 0.03, 1.04, -0.02 }, "rosso")
	k:cyl(0.16, 0.025, { 0.06, 1.18, 0.02 }, { 0, 0, -25 }, "verde_scuro")
end

function FD.donut(k)
	-- in piedi, inclinata verso il davanti: si vede il buco
	local s = k:at({ 0, 0.62, 0.05 }, { 0, -30, 0 }):at({ 0, 0, 0 }, { -62, 0, 0 })
	for i = 0, 9 do
		local a = math.rad(i * 36)
		s:ball(0.4, { math.sin(a) * 0.4, 0, -math.cos(a) * 0.4 }, "pane")
		s:ball(0.36, { math.sin(a) * 0.4, 0.07, -math.cos(a) * 0.4 }, 1)
	end
	local cols = { "giallo", "azzurro", "bianco", "verde_chiaro", "viola", "giallo", "azzurro" }
	for i = 1, 7 do
		local a = math.rad(i * 51)
		s:box({ 0.12, 0.03, 0.035 }, { math.sin(a) * 0.4, 0.255, -math.cos(a) * 0.4 }, { 0, i * 47, 0 }, cols[i])
	end
end

function FD.cookie(k)
	local c = "caramello"
	k:cyl(0.12, 0.85, { -0.1, 0.06, 0.15 }, nil, c)
	k:box({ 0.1, 0.06, 0.1 }, { -0.35, 0.13, 0.05 }, { 0, 20, 0 }, "cioccolato")
	k:box({ 0.1, 0.06, 0.1 }, { 0.1, 0.13, 0.4 }, { 0, -30, 0 }, "cioccolato")
	local s = k:at({ 0.1, 0.42, -0.05 }, { 0, -35, 0 }):at({ 0, 0, 0 }, { -62, 0, 0 })
	s:cyl(0.12, 0.85, { 0, 0, 0 }, nil, c)
	local chips = { { 0, 0 }, { 0.2, 0.15 }, { -0.22, 0.1 }, { 0.1, -0.24 }, { -0.15, -0.2 }, { 0.26, -0.08 }, { -0.05, 0.25 } }
	for i = 1, #chips do
		s:box({ 0.1, 0.06, 0.1 }, { chips[i][1], 0.07, chips[i][2] }, { 0, i * 33, 0 }, "cioccolato")
	end
end

function FD.pancake(k)
	local top = plate(k, 1.3)
	for i = 0, 3 do
		local d = 0.95 - (i % 2) * 0.04
		k:cyl(0.1, d, { (i % 2) * 0.03 - 0.015, top + 0.05 + i * 0.105, 0 }, nil, "pane")
	end
	local y = top + 0.42
	k:cyl(0.03, 0.72, { 0, y, 0 }, nil, "caramello")
	for i = 0, 2 do
		local a = math.rad(i * 70 - 60)
		k:box({ 0.09, 0.26, 0.05 }, { math.sin(a) * 0.47, y - 0.12, -math.cos(a) * 0.47 }, { 0, -i * 70 + 60, 0 }, "caramello")
	end
	k:box({ 0.22, 0.12, 0.22 }, { 0.02, y + 0.07, 0 }, { 0, 20, 0 }, "giallo_chiaro")
end

function FD.sushi(k)
	k:box({ 1.5, 0.08, 0.75 }, { 0, 0.04, 0 }, nil, "legno_chiaro")
	-- maki
	k:cyl(0.38, 0.5, { -0.38, 0.27, 0 }, nil, rgb(30, 42, 30))
	k:cyl(0.04, 0.44, { -0.38, 0.45, 0 }, nil, "bianco")
	k:cyl(0.04, 0.18, { -0.38, 0.46, 0 }, nil, "salmone")
	k:box({ 0.06, 0.04, 0.06 }, { -0.33, 0.47, 0.05 }, nil, "verde")
	-- nigiri
	local s = k:at({ 0.33, 0.08, 0.02 }, { 0, 20, 0 })
	s:box({ 0.36, 0.2, 0.58 }, { 0, 0.1, 0 }, nil, "bianco")
	s:box({ 0.42, 0.08, 0.68 }, { 0, 0.24, 0 }, nil, "salmone")
	for i = -1, 1 do
		s:box({ 0.43, 0.085, 0.03 }, { 0, 0.245, i * 0.18 }, { 0, 25, 0 }, "pesca")
	end
	s:box({ 0.44, 0.31, 0.12 }, { 0, 0.15, 0 }, nil, rgb(30, 42, 30))
	k:cyl(1.1, 0.04, { 0.05, 0.11, 0.3 }, { 0, 5, 90 }, "legno_scuro")
	k:cyl(1.1, 0.04, { 0.05, 0.11, 0.24 }, { 0, -3, 90 }, "legno_scuro")
end

function FD.taco(k)
	local shell = rgb(230, 180, 90)
	boxArc(k, 0, 0.5, 0.45, 165, 375, 10, 0.06, 0.95, shell)
	k:box({ 0.68, 0.2, 0.86 }, { 0, 0.42, 0 }, nil, "marrone")
	for i = 0, 4 do
		k:box({ 0.24, 0.14, 0.1 }, { (i % 2) * 0.2 - 0.1, 0.58, -0.36 + i * 0.18 }, { 30 * (i % 3 - 1), i * 40, 20 }, "verde_chiaro")
	end
	for i = 0, 2 do
		k:box({ 0.12, 0.1, 0.12 }, { 0.15 - i * 0.15, 0.6, -0.25 + i * 0.25 }, { 0, i * 30, 0 }, "pomodoro")
	end
	for i = 0, 2 do
		k:box({ 0.3, 0.03, 0.03 }, { 0.05 - i * 0.05, 0.66, -0.3 + i * 0.3 }, { 0, 30 + i * 50, 0 }, "formaggio")
	end
end

function FD.cheese(k)
	local s = k:at({ 0, 0.3, 0 }, { 0, -35, 0 })
	s:wedge({ 0.9, 0.6, 1.1 }, { 0, 0, 0 }, nil, "formaggio")
	local side = { { 0.3, -0.06, 0.2 }, { 0.02, -0.18, 0.16 }, { 0.43, 0.14, 0.12 }, { -0.3, -0.22, 0.1 } }
	for i = 1, #side do
		s:cyl(0.03, side[i][3], { 0.45, side[i][2], side[i][1] }, { 0, 0, 90 }, "senape")
		s:cyl(0.03, side[i][3] * 0.9, { -0.45, side[i][2] + 0.02, side[i][1] - 0.05 }, { 0, 0, 90 }, "senape")
	end
	local top = { { -0.15, -0.2 }, { 0.2, 0.25 }, { 0.1, -0.35 } }
	for i = 1, #top do
		local z = top[i][2]
		local y = -0.3 + (z + 0.55) * 0.6 / 1.1
		s:cyl(0.03, 0.18, { top[i][1], y, z }, { -28.6, 0, 0 }, "senape")
	end
end

function FD.bread(k)
	local s = k:at({ 0, 0, 0 }, { 0, 70, 0 })
	s:cyl(0.9, 0.78, { 0, 0.39, 0 }, { 90, 0, 0 }, "pane")
	s:ball(0.78, { 0, 0.39, -0.45 }, "pane")
	s:ball(0.78, { 0, 0.39, 0.45 }, "pane")
	s:box({ 0.7, 0.16, 1.5 }, { 0, 0.08, 0 }, nil, "caramello")
	for i = -1, 1 do
		s:box({ 0.5, 0.06, 0.12 }, { 0, 0.77, i * 0.36 }, { 0, 35, 0 }, "crema")
	end
end

function FD.steak(k)
	local top = plate(k, 1.35)
	k:cyl(0.12, 0.86, { 0.05, top + 0.06, 0 }, nil, "crema")
	k:cyl(0.16, 0.8, { 0.05, top + 0.09, 0 }, nil, "marrone")
	k:cyl(0.16, 0.6, { -0.25, top + 0.09, 0.15 }, nil, "marrone")
	for i = -1, 2 do
		k:box({ 0.75, 0.02, 0.05 }, { -0.05 + i * 0.12, top + 0.175, i * 0.05 }, { 0, 45, 0 }, "marrone_scuro")
	end
	k:cyl(0.4, 0.1, { 0.6, top + 0.1, -0.05 }, { 0, 0, 90 }, "osso")
	k:ball(0.13, { 0.8, top + 0.1, -0.11 }, "osso")
	k:ball(0.13, { 0.8, top + 0.1, 0.01 }, "osso")
	k:box({ 0.14, 0.03, 0.08 }, { -0.2, top + 0.2, -0.1 }, { 0, 30, 0 }, "foglia")
	k:box({ 0.12, 0.03, 0.07 }, { -0.12, top + 0.2, -0.16 }, { 0, -40, 0 }, "verde")
end

function FD.bowl(k)
	local top = bowl(k, 1.0, 1)
	fill(k, 0.9, top, "caramello")
	for i = 0, 3 do
		k:cyl(0.5, 0.05, { (i - 1.5) * 0.08, top + 0.02, 0.05 }, { 90, i * 25 - 30, 0 }, "giallo_chiaro")
	end
	k:cyl(0.04, 0.24, { -0.18, top + 0.03, -0.18 }, nil, "bianco")
	k:cyl(0.045, 0.11, { -0.18, top + 0.035, -0.18 }, nil, "arancione")
	k:box({ 0.3, 0.32, 0.02 }, { 0.1, top + 0.08, 0.3 }, { -15, 0, 0 }, rgb(30, 42, 30))
	k:box({ 0.08, 0.03, 0.08 }, { 0.2, top + 0.025, -0.1 }, nil, "verde")
	k:box({ 0.08, 0.03, 0.08 }, { 0.05, top + 0.025, -0.25 }, nil, "verde")
	k:cyl(1.3, 0.04, { 0.1, top + 0.05, 0.12 }, { 0, 10, 90 }, "legno_chiaro")
	k:cyl(1.3, 0.04, { 0.1, top + 0.05, 0.2 }, { 0, 4, 90 }, "legno_chiaro")
end

function FD.spaghetti(k)
	local top = plate(k, 1.35)
	k:cyl(0.12, 0.85, { 0, top + 0.06, 0 }, nil, "giallo_chiaro")
	k:cyl(0.12, 0.6, { 0, top + 0.16, 0 }, nil, "giallo_chiaro")
	for i = 0, 5 do
		local y = top + 0.12 + (i % 2) * 0.1
		k:cyl(0.75 - (i % 2) * 0.2, 0.045, { 0, y, 0 }, { 90, i * 30, 0 }, "pane")
	end
	k:cyl(0.07, 0.45, { 0, top + 0.24, 0 }, nil, "pomodoro")
	k:ball(0.2, { 0.08, top + 0.3, 0 }, "marrone")
	k:ball(0.2, { -0.1, top + 0.3, 0.08 }, "marrone")
	k:ball(0.2, { -0.02, top + 0.3, -0.12 }, "marrone")
	k:box({ 0.12, 0.03, 0.08 }, { 0.05, top + 0.4, -0.02 }, { 0, 30, 0 }, "foglia")
	local f = k:at({ 0.3, top + 0.25, 0.05 }, { 0, 0, -18 })
	f:cyl(0.16, 0.18, { 0, 0, 0 }, nil, "giallo_chiaro")
	f:box({ 0.05, 0.55, 0.025 }, { 0, 0.32, 0 }, nil, "argento", "Metal")
end

function FD.icecream(k)
	local d = { 0.08, 0.18, 0.28, 0.38, 0.46 }
	for i = 1, 5 do
		k:cyl(0.135, d[i], { 0, 0.07 + (i - 1) * 0.125, 0 }, nil, "caramello")
	end
	k:cyl(0.07, 0.5, { 0, 0.64, 0 }, nil, "caramello")
	k:ball(0.56, { 0, 0.84, 0 }, "crema_gelato")
	k:ball(0.5, { 0, 1.18, 0 }, 1)
	k:ball(0.1, { 0.15, 0.65, -0.21 }, "crema_gelato")
	k:ball(0.13, { 0, 1.47, 0 }, "rosso")
	k:cyl(0.12, 0.02, { 0.02, 1.57, 0 }, { 0, 0, -15 }, "verde_scuro")
end

function FD.cupcake(k)
	k:cyl(0.2, 0.5, { 0, 0.1, 0 }, nil, 1)
	k:cyl(0.18, 0.58, { 0, 0.29, 0 }, nil, 1)
	for i = 0, 7 do
		local a = math.rad(i * 45)
		k:box({ 0.04, 0.37, 0.04 }, { math.sin(a) * 0.27, 0.19, -math.cos(a) * 0.27 }, { 0, -i * 45, 0 }, 3)
	end
	k:cyl(0.08, 0.62, { 0, 0.42, 0 }, nil, "caramello")
	k:ball(0.58, { 0, 0.58, 0 }, 2)
	k:ball(0.42, { 0, 0.8, 0 }, 2)
	k:ball(0.26, { 0, 0.97, 0 }, 2)
	k:ball(0.14, { 0, 1.12, 0 }, "rosso")
	local cols = { "giallo", "azzurro", "verde_chiaro" }
	for i = 1, 3 do
		dot(k, { 0, 0.58, 0 }, 0.29, 70, i * 110, 0.06, cols[i])
	end
end

function FD.popcorn(k)
	k:box({ 0.6, 0.8, 0.6 }, { 0, 0.4, 0 }, nil, "bianco")
	k:box({ 0.12, 0.8, 0.62 }, { -0.18, 0.4, 0 }, nil, "rosso")
	k:box({ 0.12, 0.8, 0.62 }, { 0.18, 0.4, 0 }, nil, "rosso")
	k:box({ 0.62, 0.8, 0.12 }, { 0, 0.4, -0.18 }, nil, "rosso")
	k:box({ 0.62, 0.8, 0.12 }, { 0, 0.4, 0.18 }, nil, "rosso")
	local pc = { { 0, 0.92, 0, 0.3 }, { -0.18, 0.86, -0.15, 0.26 }, { 0.18, 0.86, -0.12, 0.26 }, { -0.16, 0.86, 0.16, 0.26 },
		{ 0.17, 0.87, 0.17, 0.26 }, { 0.02, 1.08, 0.03, 0.24 }, { -0.1, 1.0, -0.05, 0.22 }, { 0.12, 1.0, 0.05, 0.22 },
		{ 0.24, 0.82, -0.25, 0.18 }, { -0.25, 0.83, 0.0, 0.2 } }
	for i = 1, #pc do
		k:ball(pc[i][4], { pc[i][1], pc[i][2], pc[i][3] }, "crema")
	end
	k:ball(0.16, { 0.45, 0.08, -0.3 }, "crema")
end

function FD.croissant(k)
	-- mezzaluna inclinata verso il davanti: si vede la forma a "n" con le punte in giu'
	local s = k:at({ 0, 0.3, 0 }, { 0, -30, 0 }):at({ 0, 0, 0 }, { 55, 0, 0 })
	local d = { 0.16, 0.24, 0.32, 0.4, 0.44, 0.4, 0.32, 0.24, 0.16 }
	local n = #d
	for i = 1, n do
		local a = math.rad(180 + (i - 1) * (180 / (n - 1)))
		local c = "caramello"
		if i % 2 == 0 then
			c = "pane"
		end
		s:ball(d[i], { math.cos(a) * 0.45, 0, 0.15 + math.sin(a) * 0.45 }, c)
	end
	s:cyl(0.14, 0.09, { -0.46, 0, 0.26 }, { 90, 0, 0 }, "caramello")
	s:cyl(0.14, 0.09, { 0.46, 0, 0.26 }, { 90, 0, 0 }, "caramello")
end

function FD.waffle(k)
	local function waffle(s)
		s:box({ 0.9, 0.1, 0.9 }, { 0, 0.05, 0 }, nil, "ocra")
		for i = 0, 3 do
			local o = -0.39 + i * 0.26
			s:box({ 0.9, 0.06, 0.07 }, { 0, 0.12, o }, nil, "pane")
			s:box({ 0.07, 0.06, 0.9 }, { o, 0.12, 0 }, nil, "pane")
		end
	end
	waffle(k:at({ 0, 0, 0 }, nil))
	waffle(k:at({ 0.05, 0.16, -0.03 }, { 0, 25, 0 }))
	k:box({ 0.2, 0.1, 0.2 }, { 0.05, 0.36, -0.03 }, { 0, 10, 0 }, "giallo_chiaro")
	k:cyl(0.03, 0.4, { 0.05, 0.315, -0.03 }, nil, "caramello")
end

function FD.salad(k)
	local top = bowl(k, 1.05, 1)
	fill(k, 0.94, top, "foglia")
	for i = 0, 5 do
		local a = i * 60
		local c = "verde_chiaro"
		if i % 2 == 0 then
			c = "foglia"
		end
		k:at({ 0, top, 0 }, { 0, a, 0 }):box({ 0.3, 0.04, 0.22 }, { 0, 0.07, -0.25 }, { 35, 0, 15 }, c)
	end
	k:ball(0.16, { 0.15, top + 0.06, -0.1 }, "pomodoro")
	k:ball(0.16, { -0.2, top + 0.06, 0.05 }, "pomodoro")
	k:ball(0.14, { 0.05, top + 0.06, 0.25 }, "pomodoro")
	k:cyl(0.03, 0.16, { -0.05, top + 0.05, -0.2 }, { 20, 0, 0 }, "verde_chiaro")
	k:cyl(0.03, 0.16, { 0.22, top + 0.05, 0.12 }, { -20, 0, 10 }, "verde_chiaro")
	k:box({ 0.2, 0.03, 0.03 }, { 0, top + 0.08, 0 }, { 0, 30, 0 }, "arancione")
	k:box({ 0.2, 0.03, 0.03 }, { -0.1, top + 0.08, 0.15 }, { 0, -40, 0 }, "arancione")
end

function FD.soup(k)
	local top = bowl(k, 1.0, 1)
	fill(k, 0.9, top, "arancione")
	k:cyl(0.04, 0.22, { -0.12, top + 0.005, 0.05 }, nil, "crema")
	for i = 0, 3 do
		k:box({ 0.09, 0.07, 0.09 }, { 0.2 - i * 0.12, top + 0.03, -0.2 + (i % 2) * 0.3 }, { 0, i * 25, 0 }, "pane")
	end
	for i = 0, 2 do
		k:box({ 0.05, 0.02, 0.05 }, { -0.25 + i * 0.12, top + 0.02, -0.1 + i * 0.1 }, nil, "verde")
	end
	rod(k, { 0.15, top - 0.02, 0.05 }, { 0.55, top + 0.35, 0.15 }, 0.05, "argento", "Metal")
end

function FD.rice(k)
	local top = bowl(k, 1.0, 1)
	k:cyl(0.06, 1.02, { 0, top - 0.12, 0 }, nil, 3)
	k:ball(0.8, { 0, top - 0.08, 0 }, "bianco")
	for i = 0, 3 do
		dot(k, { 0, top - 0.08, 0 }, 0.4, 20 + i * 12, i * 80, 0.04, "nero")
	end
	k:box({ 0.12, 0.03, 0.08 }, { 0.05, top + 0.33, 0 }, { 0, 30, 0 }, "foglia")
	k:cyl(1.3, 0.04, { 0.1, top + 0.04, 0.33 }, { 0, 8, 90 }, "legno_scuro")
	k:cyl(1.3, 0.04, { 0.1, top + 0.04, 0.4 }, { 0, 3, 90 }, "legno_scuro")
end

function FD.chocolate(k)
	k:box({ 0.7, 0.95, 0.12 }, { 0, 0.475, 0 }, nil, "cioccolato")
	k:box({ 0.35, 0.15, 0.12 }, { -0.175, 1.02, 0 }, nil, "cioccolato")
	for r = 0, 1 do
		for c = 0, 1 do
			k:box({ 0.28, 0.18, 0.04 }, { -0.16 + c * 0.32, 0.7 + r * 0.22, -0.07 }, nil, "marrone_scuro")
		end
	end
	k:box({ 0.72, 0.08, 0.15 }, { 0, 0.52, 0 }, nil, "argento", "Metal")
	k:box({ 0.74, 0.5, 0.16 }, { 0, 0.25, 0 }, nil, 1)
	k:box({ 0.46, 0.2, 0.02 }, { 0, 0.26, -0.085 }, nil, 3)
end

function FD.candy(k)
	k:ball(0.5, { 0, 0.25, 0 }, 1)
	k:cyl(0.04, 0.52, { 0, 0.25, 0 }, { 0, 0, 60 }, "bianco")
	k:cyl(0.04, 0.52, { 0, 0.25, 0 }, { 0, 0, 120 }, "bianco")
	k:cyl(0.1, 0.12, { -0.27, 0.25, 0 }, { 0, 0, 90 }, 1)
	k:cyl(0.1, 0.12, { 0.27, 0.25, 0 }, { 0, 0, 90 }, 1)
	tri(k, 0.42, 0.3, 0.05, { -0.6, 0.25, 0 }, { 0, 0, -90 }, 1)
	tri(k, 0.42, 0.3, 0.05, { 0.6, 0.25, 0 }, { 0, 0, 90 }, 1)
	tri(k, 0.42, 0.3, 0.05, { -0.6, 0.25, 0 }, { 90, 0, -90 }, 1)
	tri(k, 0.42, 0.3, 0.05, { 0.6, 0.25, 0 }, { 90, 0, 90 }, 1)
end

-- mais candito (candy corn): chicco a punta in tre fasce, giallo, arancione e bianco
function FD.candycorn(k)
	local t = 0.42
	local function band(y, h, wb, wt, c)
		local e = (wb - wt) / 2
		k:box({ wt, h, t }, { 0, y + h / 2, 0 }, nil, c)
		k:wedge({ t, h, e }, { wt / 2 + e / 2, y + h / 2, 0 }, { 0, -90, 0 }, c)
		k:wedge({ t, h, e }, { -wt / 2 - e / 2, y + h / 2, 0 }, { 0, 90, 0 }, c)
	end
	band(0, 0.36, 0.8, 0.62, "giallo")
	band(0.36, 0.4, 0.62, 0.34, "arancione")
	tri(k, 0.34, 0.36, t, { 0, 0.76, 0 }, nil, "bianco")
	k:ball(0.14, { 0, 1.05, 0 }, "bianco")
end

function FD.lollipop(k)
	k:cyl(0.76, 0.07, { 0, 0.38, 0 }, nil, "bianco")
	local cy = 1.12
	discZ(k, 0.82, 0.14, { 0, cy, 0 }, 1)
	local n = 18
	for i = 1, n do
		local t = (i - 0.5) / n
		local a = t * 720
		local r = 0.04 + 0.34 * t
		local len = math.rad(720 / n) * r * 1.15 + 0.02
		k:box({ 0.07, len, 0.02 }, { r * math.cos(math.rad(a)), cy + r * math.sin(math.rad(a)), -0.075 }, { 0, 0, a }, "bianco")
	end
end

function FD.jelly(k)
	local top = plate(k, 1.15)
	local tr = 0.2
	k:cyl(0.28, 0.85, { 0, top + 0.14, 0 }, nil, 1, nil, tr)
	k:cyl(0.22, 0.7, { 0, top + 0.39, 0 }, nil, 1, nil, tr)
	k:cyl(0.16, 0.52, { 0, top + 0.58, 0 }, nil, 1, nil, tr)
	for i = 0, 7 do
		local a = math.rad(i * 45)
		k:box({ 0.1, 0.28, 0.1 }, { math.sin(a) * 0.42, top + 0.14, -math.cos(a) * 0.42 }, { 0, -i * 45, 0 }, 1, nil, tr)
	end
	k:ball(0.3, { 0, top + 0.72, 0 }, "bianco")
	k:ball(0.14, { 0, top + 0.89, 0 }, "rosso")
	k:cyl(0.12, 0.02, { 0.02, top + 0.99, 0 }, { 0, 0, -15 }, "verde_scuro")
end

function FD.marshmallow(k)
	local s = k:at({ 0.15, 0, 0 }, { 0, 0, 18 })
	s:cyl(1.45, 0.05, { 0, 0.725, 0 }, nil, "legno_chiaro")
	s:cyl(0.28, 0.32, { 0, 0.62, 0 }, nil, "bianco")
	s:cyl(0.28, 0.32, { 0, 0.93, 0 }, nil, "rosa_chiaro")
	s:cyl(0.28, 0.32, { 0, 1.24, 0 }, nil, "caramello")
	s:cyl(0.03, 0.3, { 0, 1.385, 0 }, nil, "marrone")
	k:cyl(0.26, 0.28, { -0.3, 0.14, -0.15 }, { 0, 30, 90 }, "bianco")
	k:cyl(0.26, 0.28, { 0.35, 0.14, -0.25 }, { 0, -20, 90 }, "rosa_chiaro")
end

function FD.pretzel(k)
	local c = rgb(165, 96, 42)
	local cy = 0.55
	arc(k, 0, cy, 0.42, 110, 430, 12, 0.17, c)
	local x1 = 0.42 * math.cos(math.rad(70))
	local y1 = cy + 0.42 * math.sin(math.rad(70))
	local x2 = 0.42 * math.cos(math.rad(240))
	local y2 = cy + 0.42 * math.sin(math.rad(240))
	rod(k, { x1, y1, -0.03 }, { x2, y2, -0.03 }, 0.17, c)
	rod(k, { -x1, y1, 0.03 }, { -x2, y2, 0.03 }, 0.17, c)
	k:ball(0.17, { x1, y1, -0.03 }, c)
	k:ball(0.17, { -x1, y1, 0.03 }, c)
	local salt = { { -0.3, 0.75 }, { 0.32, 0.4 }, { 0.0, 0.17 }, { -0.36, 0.35 }, { 0.3, 0.8 }, { 0.0, 0.62 } }
	for i = 1, #salt do
		k:box({ 0.045, 0.045, 0.045 }, { salt[i][1], salt[i][2], -0.09 }, { i * 20, i * 30, 0 }, "bianco")
	end
end

function FD.toast(k)
	k:box({ 0.82, 0.62, 0.12 }, { 0, 0.31, 0 }, nil, "marrone")
	discZ(k, 0.46, 0.12, { -0.2, 0.66, 0 }, "marrone")
	discZ(k, 0.46, 0.12, { 0.2, 0.66, 0 }, "marrone")
	k:box({ 0.7, 0.56, 0.14 }, { 0, 0.33, 0 }, nil, "caramello")
	discZ(k, 0.36, 0.14, { -0.2, 0.66, 0 }, "caramello")
	discZ(k, 0.36, 0.14, { 0.2, 0.66, 0 }, "caramello")
	k:box({ 0.22, 0.2, 0.05 }, { 0.05, 0.45, -0.08 }, { 0, 0, 18 }, "giallo_chiaro")
end

-- ravioli cinesi (gyoza): due mezzelune di pasta con le pieghe sul dorso, su un piattino con la ciotolina di soia
function FD.dumpling(k)
	local top = plate(k, 1.7, "bianco")
	local D = { { 0.32, 0.08, 20 }, { -0.34, -0.1, -30 } }
	for i = 1, #D do
		local d = k:at({ D[i][1], top, D[i][2] }, { 0, D[i][3], 0 })
		-- pancia a mezzaluna (vista da sopra) fatta di palline, schiacciata sul piatto
		local B = { { 10, 0.24 }, { 50, 0.42 }, { 90, 0.48 }, { 130, 0.42 }, { 170, 0.24 } }
		for j = 1, #B do
			local a = math.rad(B[j][1])
			d:ball(B[j][2], { 0.34 * math.cos(a), B[j][2] * 0.22, 0.22 - 0.34 * math.sin(a) }, 1)
		end
		-- crestina con le pieghe sul dorso
		for j = 0, 2 do
			local a = 60 + j * 30
			d:box({ 0.06, 0.1, 0.16 }, { 0.34 * math.cos(math.rad(a)), 0.33, 0.22 - 0.34 * math.sin(math.rad(a)) }, { 0, 90 - a, 0 }, 1)
		end
	end
	k:cyl(0.12, 0.42, { 0.1, top + 0.06, 0.55 }, nil, "nero")
	k:cyl(0.02, 0.34, { 0.1, top + 0.12, 0.55 }, nil, "marrone_scuro")
end

-- ciotolona di ramen con le bacchette che tirano su i noodles (che pendono), uovo, alga e narutomaki
function FD.noodlebowl(k)
	local top = bowl(k, 1.3, 1)
	k:cyl(0.04, 1.18, { 0, top - 0.01, 0 }, nil, "caramello")
	for i = 0, 3 do
		k:cyl(0.7, 0.06, { (i - 1.5) * 0.12, top + 0.03, 0.15 }, { 90, i * 30 - 45, 0 }, "giallo_chiaro")
	end
	-- uovo sodo tagliato, alga, narutomaki
	k:cyl(0.06, 0.34, { -0.32, top + 0.04, -0.22 }, nil, "bianco")
	k:cyl(0.07, 0.17, { -0.32, top + 0.05, -0.22 }, nil, "arancione")
	k:box({ 0.36, 0.42, 0.03 }, { 0.3, top + 0.12, 0.4 }, { -20, 0, 0 }, rgb(30, 42, 30))
	k:cyl(0.05, 0.28, { 0.3, top + 0.04, -0.25 }, nil, "bianco")
	k:cyl(0.06, 0.1, { 0.3, top + 0.05, -0.25 }, nil, "rosa")
	-- bacchette alzate e noodles che pendono
	local tx, ty = -0.05, top + 0.85
	rod(k, { tx - 0.03, ty, -0.05 }, { 0.55, ty + 0.55, 0.25 }, 0.05, "legno_chiaro")
	rod(k, { tx + 0.03, ty - 0.04, 0.03 }, { 0.6, ty + 0.45, 0.32 }, 0.05, "legno_chiaro")
	for i = 0, 3 do
		local x = tx - 0.09 + i * 0.06
		local h = 0.75 + (i % 2) * 0.12
		k:cyl(h, 0.05, { x, ty - h / 2 + 0.02, -0.01 + (i % 2) * 0.04 }, { 0, 0, (i - 1.5) * 4 }, "giallo_chiaro")
	end
end

-- rotolo tagliato (maki o involtino): tronchetto sdraiato e tre fette in piedi che mostrano gli strati (1 fuori, 2 dentro, 3 ripieno)
function FD.roll(k)
	k:box({ 2.1, 0.1, 0.9 }, { 0, 0.05, 0 }, nil, "legno_chiaro")
	local y = 0.1 + 0.24
	k:cyl(0.85, 0.48, { 0.55, y, 0.05 }, { 0, 0, 90 }, 1)
	k:cyl(0.02, 0.4, { 0.12, y, 0.05 }, { 0, 0, 90 }, 2)
	k:cyl(0.03, 0.16, { 0.115, y, 0.05 }, { 0, 0, 90 }, 3)
	for i = 0, 2 do
		local x = -0.2 - i * 0.36
		local z = 0.08 - (i % 2) * 0.16
		k:cyl(0.3, 0.48, { x, 0.25, z }, nil, 1)
		k:cyl(0.02, 0.4, { x, 0.41, z }, nil, 2)
		k:cyl(0.03, 0.16, { x, 0.42, z }, nil, 3)
	end
	k:ball(0.16, { 0.75, 0.16, -0.32 }, "verde_chiaro")
	k:box({ 0.24, 0.05, 0.16 }, { 0.45, 0.13, -0.33 }, { 0, 20, 0 }, "rosa_chiaro")
end

R.food_dish = function(k, p)
	run(FD, "pizza", k, p)
end

-- ========================================================================= DRINK
local DR = {}

function DR.cup(k)
	k:cyl(0.28, 0.5, { 0, 0.14, 0 }, nil, 1)
	k:cyl(0.28, 0.56, { 0, 0.42, 0 }, nil, 1)
	k:cyl(0.26, 0.62, { 0, 0.69, 0 }, nil, 1)
	k:cyl(0.24, 0.6, { 0, 0.42, 0 }, nil, "cartone")
	discZ(k, 0.16, 0.04, { 0, 0.42, -0.3 }, 3)
	k:cyl(0.06, 0.68, { 0, 0.85, 0 }, nil, "bianco")
	k:cyl(0.06, 0.56, { 0, 0.91, 0 }, nil, "bianco")
	k:box({ 0.1, 0.02, 0.05 }, { 0, 0.94, -0.2 }, nil, "nero")
end

function DR.mug(k)
	k:cyl(0.75, 0.66, { 0, 0.375, 0 }, nil, 1)
	fill(k, 0.56, 0.75, "cioccolato")
	k:cyl(0.06, 0.67, { 0, 0.62, 0 }, nil, 3)
	boxArc(k, 0.33, 0.4, 0.2, -80, 80, 5, 0.08, 0.1, 1)
end

function DR.glass(k)
	k:cyl(0.04, 0.45, { 0, 0.02, 0 }, nil, "vetro", "Glass")
	k:cyl(0.36, 0.06, { 0, 0.2, 0 }, nil, "vetro", "Glass")
	k:ball(0.56, { 0, 0.65, 0 }, "vetro", "Glass")
	k:cyl(0.33, 0.56, { 0, 0.815, 0 }, nil, "vetro", "Glass")
	k:ball(0.48, { 0, 0.65, 0 }, 1)
	k:cyl(0.12, 0.48, { 0, 0.71, 0 }, nil, 1)
end

function DR.soda(k)
	k:cyl(0.04, 0.44, { 0, 0.02, 0 }, nil, "argento", "Metal")
	k:cyl(0.82, 0.5, { 0, 0.45, 0 }, nil, 1)
	k:cyl(0.32, 0.51, { 0, 0.45, 0 }, nil, 2)
	discZ(k, 0.22, 0.04, { 0, 0.45, -0.25 }, 3)
	k:cyl(0.05, 0.46, { 0, 0.885, 0 }, nil, "argento", "Metal")
	k:box({ 0.12, 0.02, 0.18 }, { 0, 0.915, -0.04 }, nil, "argento", "Metal")
	rod(k, { 0.02, 0.85, 0.05 }, { 0.12, 1.25, 0.1 }, 0.05, "bianco")
end

function DR.juice(k)
	k:box({ 0.5, 0.75, 0.34 }, { 0, 0.375, 0 }, nil, 1)
	k:box({ 0.51, 0.16, 0.35 }, { 0, 0.62, 0 }, nil, 2)
	discZ(k, 0.28, 0.03, { 0, 0.32, -0.17 }, "arancione")
	k:box({ 0.08, 0.04, 0.02 }, { 0.04, 0.48, -0.18 }, { 0, 0, 30 }, "foglia")
	rod(k, { 0.14, 0.7, 0.08 }, { 0.14, 1.0, 0.08 }, 0.045, "bianco")
	rod(k, { 0.14, 1.0, 0.08 }, { 0.26, 1.12, 0.08 }, 0.045, "bianco")
end

function DR.coffee(k)
	k:cyl(0.04, 0.72, { 0, 0.02, 0 }, nil, 2)
	k:cyl(0.04, 0.3, { 0, 0.06, 0 }, nil, 2)
	k:cyl(0.34, 0.42, { 0, 0.25, 0 }, nil, 2)
	fill(k, 0.36, 0.42, "cioccolato")
	k:cyl(0.04, 0.16, { 0.03, 0.42, 0 }, nil, "caramello")
	boxArc(k, 0.22, 0.27, 0.1, -80, 80, 4, 0.05, 0.06, 2)
	k:box({ 0.06, 0.02, 0.3 }, { -0.28, 0.05, -0.05 }, { 0, 20, 0 }, "argento", "Metal")
	k:ball(0.16, { 0, 0.58, 0 }, "bianco", nil, 0.6)
	k:ball(0.13, { 0.06, 0.72, 0 }, "bianco", nil, 0.65)
	k:ball(0.1, { -0.02, 0.84, 0 }, "bianco", nil, 0.7)
end

function DR.tea(k)
	k:cyl(0.06, 0.42, { 0, 0.03, 0 }, nil, 1)
	k:ball(0.72, { 0, 0.41, 0 }, 1)
	k:cyl(0.05, 0.74, { 0, 0.41, 0 }, nil, 3)
	k:cyl(0.06, 0.4, { 0, 0.75, 0 }, nil, 1)
	k:ball(0.13, { 0, 0.83, 0 }, 3)
	rod(k, { -0.25, 0.32, 0 }, { -0.55, 0.62, 0 }, 0.11, 1)
	k:cyl(0.06, 0.13, { -0.57, 0.64, 0 }, { 0, 0, 45 }, 1)
	boxArc(k, 0.36, 0.42, 0.19, -90, 90, 5, 0.07, 0.08, 1)
end

function DR.milkshake(k)
	k:cyl(0.12, 0.3, { 0, 0.06, 0 }, nil, "vetro", "Glass")
	k:cyl(0.68, 0.46, { 0, 0.46, 0 }, nil, "vetro", "Glass")
	k:cyl(0.6, 0.4, { 0, 0.44, 0 }, nil, 1)
	k:ball(0.44, { 0, 0.84, 0 }, "bianco")
	k:ball(0.32, { 0, 1.0, 0 }, "bianco")
	k:ball(0.18, { 0, 1.13, 0 }, "bianco")
	k:ball(0.13, { 0.03, 1.25, 0 }, "rosso")
	rod(k, { 0.05, 0.6, 0.05 }, { 0.2, 1.42, 0.08 }, 0.06, 3)
end

function DR.wine(k)
	local g = rgb(30, 60, 30)
	k:cyl(0.6, 0.36, { 0, 0.3, 0 }, nil, g, "Glass", 0.1)
	k:ball(0.36, { 0, 0.6, 0 }, g, "Glass", 0.1)
	k:cyl(0.35, 0.12, { 0, 0.85, 0 }, nil, g, "Glass", 0.1)
	k:cyl(0.16, 0.14, { 0, 0.98, 0 }, nil, "bordeaux")
	k:cyl(0.25, 0.37, { 0, 0.3, 0 }, nil, "carta")
	discZ(k, 0.14, 0.02, { 0, 0.3, -0.185 }, 1)
end

function DR.energy(k)
	k:cyl(0.04, 0.32, { 0, 0.02, 0 }, nil, "argento", "Metal")
	k:cyl(1.0, 0.36, { 0, 0.54, 0 }, nil, 1)
	k:cyl(0.05, 0.33, { 0, 1.065, 0 }, nil, "argento", "Metal")
	k:box({ 0.1, 0.02, 0.14 }, { 0, 1.095, -0.03 }, nil, "argento", "Metal")
	bar(k, 0.08, 0.85, -0.04, 0.58, 0.1, 0.04, 3, "Neon", -0.17)
	k:box({ 0.18, 0.06, 0.04 }, { 0.0, 0.58, -0.17 }, nil, 3, "Neon")
	bar(k, 0.06, 0.58, -0.06, 0.32, 0.08, 0.04, 3, "Neon", -0.17)
end

R.drink = function(k, p)
	run(DR, "cup", k, p)
end

-- ========================================================================= PLANT
local PL = {}

function PL.pot(k)
	local top = flowerPot(k, 0.8, 0.6, 2)
	for i = 0, 5 do
		local len = 0.8 + (i % 3) * 0.15
		local c = "foglia"
		if i % 2 == 1 then
			c = "verde"
		end
		local s = k:at({ 0, top, 0 }, { 0, i * 60 + 15, 0 }):at({ 0, 0, -0.08 }, { -12 - (i % 2) * 14, 0, 0 })
		s:box({ 0.22, len, 0.04 }, { 0, len / 2, 0 }, nil, c)
		tri(s, 0.22, 0.2, 0.04, { 0, len, 0 }, nil, c)
	end
end

function PL.flower(k)
	k:cyl(0.06, 0.4, { 0, 0.03, 0 }, nil, "terra")
	k:cyl(1.45, 0.07, { 0, 0.75, 0 }, nil, "foglia")
	leaf(k, 0.42, 0.2, { 0, 0.35, 0 }, { 0, 0, -50 })
	leaf(k, 0.38, 0.18, { 0, 0.6, 0 }, { 0, 0, 50 })
	local cy = 1.55
	for i = 0, 5 do
		local a = math.rad(i * 60)
		discZ(k, 0.3, 0.06, { math.sin(a) * 0.21, cy + math.cos(a) * 0.21, 0.01 }, 1)
	end
	discZ(k, 0.24, 0.1, { 0, cy, -0.01 }, 3)
end

function PL.rose(k)
	k:cyl(1.3, 0.06, { 0, 0.65, 0 }, nil, "verde_scuro")
	for i = 0, 2 do
		local y = 0.3 + i * 0.3
		local sd = (i % 2) * 2 - 1
		k:wedge({ 0.03, 0.06, 0.06 }, { sd * 0.05, y, 0 }, { 0, sd * 90, 0 }, "verde_scuro")
	end
	leaf(k, 0.36, 0.2, { 0, 0.5, 0 }, { 0, 0, -55 }, "verde_scuro")
	leaf(k, 0.32, 0.18, { 0, 0.85, 0 }, { 0, 0, 55 }, "verde_scuro")
	k:cyl(0.08, 0.16, { 0, 1.32, 0 }, nil, "verde_scuro")
	local cy = 1.5
	k:ball(0.26, { 0, cy, 0 }, 1)
	for i = 0, 4 do
		k:at({ 0, cy - 0.1, 0 }, { 0, i * 72, 0 }):box({ 0.2, 0.24, 0.05 }, { 0, 0.08, -0.13 }, { -22, 0, 0 }, 1)
	end
	for i = 0, 2 do
		k:at({ 0, cy - 0.04, 0 }, { 0, i * 120 + 36, 0 }):box({ 0.14, 0.2, 0.04 }, { 0, 0.08, -0.07 }, { -10, 0, 0 }, 1)
	end
end

function PL.sunflower(k)
	k:cyl(1.8, 0.1, { 0, 0.9, 0 }, nil, "foglia")
	leaf(k, 0.55, 0.36, { 0, 0.55, 0 }, { 0, 0, -55 })
	leaf(k, 0.5, 0.32, { 0, 0.95, 0 }, { 0, 0, 55 })
	local h = k:at({ 0, 1.9, 0 }, { -10, 0, 0 })
	for i = 0, 11 do
		h:at({ 0, 0, 0 }, { 0, 0, i * 30 }):box({ 0.13, 0.3, 0.05 }, { 0, 0.36, 0.02 }, nil, "giallo")
	end
	discZ(h, 0.52, 0.12, { 0, 0, 0 }, "marrone_scuro")
	discZ(h, 0.32, 0.13, { 0, 0, -0.005 }, "marrone")
end

function PL.tulip(k)
	k:cyl(1.15, 0.06, { 0, 0.575, 0 }, nil, "verde")
	tri(k, 0.24, 0.85, 0.04, { -0.06, 0, 0 }, { 0, 20, 14 }, "verde")
	tri(k, 0.22, 0.7, 0.04, { 0.06, 0, 0 }, { 0, -30, -16 }, "verde")
	local cy = 1.28
	k:ball(0.36, { 0, cy, 0 }, 1)
	for i = 0, 2 do
		local s = k:at({ 0, cy, 0 }, { 0, i * 120, 0 })
		tri(s, 0.28, 0.3, 0.05, { 0, -0.02, -0.12 }, { -8, 0, 0 }, 1)
	end
	for i = 0, 2 do
		local s = k:at({ 0, cy, 0 }, { 0, i * 120 + 60, 0 })
		tri(s, 0.24, 0.26, 0.05, { 0, -0.02, -0.1 }, { -4, 0, 0 }, 1)
	end
end

function PL.bamboo(k)
	local stalks = { { -0.2, 0.05, 2.1, 4 }, { 0.15, -0.1, 1.7, 3 }, { 0.05, 0.25, 1.3, 2 } }
	for i = 1, #stalks do
		local x = stalks[i][1]
		local z = stalks[i][2]
		local h = stalks[i][3]
		local n = stalks[i][4]
		k:cyl(h, 0.16, { x, h / 2, z }, nil, "verde")
		for j = 1, n do
			k:cyl(0.04, 0.19, { x, j * h / (n + 1), z }, nil, "verde_chiaro")
		end
		local sd = (i % 2) * 2 - 1
		tri(k, 0.12, 0.45, 0.03, { x, h * 0.75, z }, { 0, 0, sd * 60 }, "foglia")
		if i < 3 then
			tri(k, 0.1, 0.38, 0.03, { x, h * 0.9, z }, { 0, 0, -sd * 55 }, "verde")
		end
	end
end

function PL.vine(k)
	local pts = { { 0, 0 }, { 0.16, 0.4 }, { -0.12, 0.8 }, { 0.14, 1.2 }, { -0.1, 1.6 }, { 0.06, 1.95 } }
	for i = 1, #pts - 1 do
		rod(k, { pts[i][1], pts[i][2], 0 }, { pts[i + 1][1], pts[i + 1][2], 0 }, 0.06, "verde_scuro")
		k:ball(0.06, { pts[i + 1][1], pts[i + 1][2], 0 }, "verde_scuro")
	end
	for i = 2, #pts do
		local sd = (i % 2) * 2 - 1
		local x = pts[i][1] + sd * 0.16
		k:box({ 0.22, 0.22, 0.03 }, { x, pts[i][2] - 0.04, -0.02 }, { 0, 0, 45 }, "foglia")
		k:box({ 0.14, 0.14, 0.03 }, { pts[i][1] - sd * 0.12, pts[i][2] - 0.18, -0.02 }, { 0, 0, 45 }, "verde")
	end
	arc(k, 0.3, 1.0, 0.1, 180, 450, 4, 0.025, "verde_chiaro")
	arc(k, -0.28, 1.45, 0.08, 0, -270, 4, 0.025, "verde_chiaro")
end

function PL.carnivore(k)
	local top = flowerPot(k, 0.6, 0.45, 2)
	rod(k, { 0, top, 0 }, { 0.06, 0.85, 0 }, 0.07, "verde")
	rod(k, { 0.06, 0.85, 0 }, { 0, 1.12, 0.1 }, 0.07, "verde")
	tri(k, 0.16, 0.3, 0.03, { -0.08, top, 0 }, { 0, 0, 40 }, "verde")
	tri(k, 0.16, 0.3, 0.03, { 0.08, top, 0 }, { 0, 0, -40 }, "verde")
	local function jaw(angle, up)
		local j = k:at({ 0, 1.16, 0.2 }, { angle, 0, 0 })
		j:cyl(0.07, 0.52, { 0, 0, -0.26 }, nil, "verde")
		j:cyl(0.02, 0.42, { 0, 0.045 * up, -0.26 }, nil, "rosso")
		for i = -2, 2 do
			local ph = math.rad(i * 30)
			j:box({ 0.03, 0.13, 0.03 }, { 0.25 * math.sin(ph), 0.08 * up, -0.26 - 0.25 * math.cos(ph) }, nil, "bianco")
		end
	end
	jaw(-12, 1)
	jaw(38, -1)
end

function PL.grass(k)
	k:cyl(0.08, 0.6, { 0, 0.04, 0 }, nil, "terra")
	local cols = { "erba", "verde", "verde_chiaro" }
	for i = 0, 9 do
		local a = i * 37
		local h = 0.6 + (i % 4) * 0.15
		local r = 0.08 + (i % 3) * 0.06
		local s = k:at({ math.sin(math.rad(a)) * r, 0.06, -math.cos(math.rad(a)) * r }, { 0, a, 0 })
		s:wedge({ 0.04, h, 0.14 }, { 0, h / 2, 0 }, { -8 - (i % 3) * 7, 0, 0 }, cols[(i % 3) + 1])
	end
end

function PL.clover(k)
	rod(k, { 0, 0, 0 }, { 0.08, 0.6, 0 }, 0.06, "verde")
	rod(k, { 0.08, 0.6, 0 }, { 0, 1.12, 0 }, 0.06, "verde")
	local cy = 1.15
	for i = 0, 3 do
		local s = k:at({ 0, cy, 0 }, { 0, 0, i * 90 + 45 })
		tri(s, 0.48, 0.3, 0.05, { 0, 0.32, 0 }, { 0, 0, 180 }, "verde")
		discZ(s, 0.27, 0.05, { -0.115, 0.37, 0 }, "verde")
		discZ(s, 0.27, 0.05, { 0.115, 0.37, 0 }, "verde")
		s:box({ 0.03, 0.25, 0.06 }, { 0, 0.17, 0 }, nil, "verde_chiaro")
	end
end

function PL.leaf(k)
	local s = k:at({ 0, 0, 0 }, { 0, 0, -8 })
	s:cyl(0.35, 0.06, { 0, 0.17, 0 }, nil, "verde_scuro")
	tri(s, 1.0, 1.25, 0.05, { 0, 0.65, 0 }, nil, "foglia")
	tri(s, 1.0, 0.33, 0.05, { 0, 0.65, 0 }, { 0, 0, 180 }, "foglia")
	s:box({ 0.04, 1.5, 0.07 }, { 0, 1.07, 0 }, nil, "verde_chiaro")
	for i = 0, 2 do
		local y = 0.6 + i * 0.32
		local l = 0.4 - i * 0.08
		s:at({ 0, y, 0 }, { 0, 0, -55 }):box({ 0.03, l, 0.065 }, { 0, l / 2, 0 }, nil, "verde_chiaro")
		s:at({ 0, y, 0 }, { 0, 0, 55 }):box({ 0.03, l, 0.065 }, { 0, l / 2, 0 }, nil, "verde_chiaro")
	end
end

function PL.seed(k)
	k:cyl(0.12, 0.75, { 0, 0.06, 0 }, nil, "terra")
	k:cyl(0.08, 0.5, { 0, 0.16, 0 }, nil, "terra")
	k:ball(0.26, { 0.12, 0.23, -0.12 }, "legno")
	k:ball(0.2, { 0.2, 0.26, -0.1 }, "legno")
	rod(k, { 0, 0.18, 0 }, { 0.05, 0.5, 0 }, 0.06, "verde_chiaro")
	rod(k, { 0.05, 0.5, 0 }, { 0, 0.82, 0 }, 0.06, "verde_chiaro")
	leaf(k, 0.32, 0.2, { 0, 0.8, 0 }, { 0, 0, 55 }, "verde")
	leaf(k, 0.3, 0.18, { 0, 0.8, 0 }, { 0, 0, -50 }, "verde")
end

R.plant = function(k, p)
	run(PL, "pot", k, p)
end

-- ========================================================================= MUSHROOM
local MU = {}

function MU.red(k)
	k:ball(0.42, { 0, 0.18, 0 }, "crema")
	k:cyl(0.7, 0.3, { 0, 0.5, 0 }, nil, "crema")
	local c0 = { 0, 0.98, 0 }
	k:ball(1.1, c0, 1)
	k:ball(1.04, { 0, 0.84, 0 }, "crema")
	local sp = { { 10, 0, 0.2 }, { 50, -20, 0.18 }, { 55, 60, 0.16 }, { 45, 150, 0.17 }, { 60, 230, 0.15 }, { 40, 300, 0.16 }, { 70, 15, 0.13 } }
	for i = 1, #sp do
		dot(k, c0, 0.55, sp[i][1], sp[i][2], sp[i][3], "bianco")
	end
end

function MU.brown(k)
	k:ball(0.62, { 0, 0.31, 0 }, "beige")
	k:cyl(0.45, 0.42, { 0, 0.6, 0 }, nil, "beige")
	k:cyl(0.06, 1.0, { 0, 0.8, 0 }, nil, "ocra")
	k:cyl(0.12, 1.1, { 0, 0.89, 0 }, nil, "marrone")
	coneCap(k, 0.95, 0.55, 0.26, 8, "marrone")
	k:ball(0.8, { 0, 0.97, 0 }, "marrone")
	dot(k, { 0, 0.97, 0 }, 0.4, 25, -30, 0.12, "legno_chiaro")
end

function MU.glow(k)
	k:cyl(0.06, 0.8, { 0, 0.03, 0 }, nil, "verde_scuro")
	local m = { { 0, 0.05, 1.0, 0.5 }, { -0.25, -0.12, 0.65, 0.36 }, { 0.24, -0.08, 0.5, 0.3 } }
	for i = 1, #m do
		local x = m[i][1]
		local z = m[i][2]
		local h = m[i][3]
		local d = m[i][4]
		k:cyl(h, 0.09 + d * 0.1, { x, h / 2, z }, nil, "celeste")
		k:ball(d, { x, h + d * 0.12, z }, 1, "Neon")
		k:cyl(0.03, d * 0.85, { x, h - d * 0.12, z }, nil, 3, "Neon")
	end
	k:ball(0.06, { 0.1, 1.35, -0.1 }, 1, "Neon")
	k:ball(0.05, { -0.3, 1.05, 0 }, 1, "Neon")
	k:ball(0.05, { 0.35, 0.85, -0.05 }, 1, "Neon")
	k:light({ 0, 0.8, 0 }, 1, 8, 1.5)
end

function MU.giant_cap(k)
	k:cyl(1.1, 0.2, { 0, 0.55, 0 }, nil, "crema")
	k:cyl(0.06, 0.34, { 0, 0.8, 0 }, nil, "crema")
	k:cyl(0.04, 1.75, { 0, 1.1, 0 }, nil, "crema")
	coneCap(k, 1.12, 0.95, 0.24, 10, 1)
	k:ball(0.5, { 0, 1.2, 0 }, 1)
	for i = 0, 4 do
		local a = math.rad(i * 72 + 20)
		local r = 0.55 + (i % 2) * 0.15
		local y = 1.12 + 0.24 * (1 - r / 0.95) + 0.02
		k:ball(0.12, { math.sin(a) * r, y, -math.cos(a) * r }, "bianco")
	end
end

R.mushroom = function(k, p)
	run(MU, "red", k, p)
end

-- ========================================================================= CANDLE
local CA = {}

function CA.candle(k)
	k:cyl(0.05, 0.6, { 0, 0.025, 0 }, nil, 3, "Metal")
	k:cyl(0.08, 0.38, { 0, 0.08, 0 }, nil, 3, "Metal")
	boxArc(k, 0.36, 0.06, 0.08, -90, 90, 3, 0.04, 0.05, 3, "Metal")
	k:cyl(0.55, 0.3, { 0, 0.395, 0 }, nil, 1)
	k:cyl(0.02, 0.32, { 0, 0.66, 0 }, nil, 1)
	for i = 0, 2 do
		local a = math.rad(i * 120 + 30)
		k:box({ 0.06, 0.16 - i * 0.03, 0.05 }, { math.sin(a) * 0.15, 0.6 - i * 0.02, -math.cos(a) * 0.15 }, { 0, -i * 120 - 30, 0 }, 1)
	end
	k:cyl(0.08, 0.025, { 0, 0.7, 0 }, nil, "nero")
	flame(k, { 0, 0.79, 0 }, 1)
	k:light({ 0, 0.85, 0 }, "fiamma", 8, 1.2)
end

function CA.candles(k)
	k:cyl(0.08, 0.5, { 0, 0.04, 0 }, nil, 3, "Metal")
	k:cyl(0.8, 0.08, { 0, 0.48, 0 }, nil, 3, "Metal")
	k:ball(0.16, { 0, 0.25, 0 }, 3, "Metal")
	arc(k, 0, 0.75, 0.35, 180, 360, 5, 0.06, 3, "Metal")
	local c = { { -0.35, 0.75, 0.35 }, { 0.35, 0.75, 0.35 }, { 0, 0.88, 0.42 } }
	for i = 1, 3 do
		local x = c[i][1]
		local y = c[i][2]
		local h = c[i][3]
		k:cyl(0.05, 0.16, { x, y + 0.025, 0 }, nil, 3, "Metal")
		k:cyl(h, 0.12, { x, y + 0.05 + h / 2, 0 }, nil, 1)
		k:cyl(0.06, 0.02, { x, y + 0.08 + h, 0 }, nil, "nero")
		flame(k, { x, y + 0.15 + h, 0 }, 0.8)
	end
	k:light({ 0, 1.4, 0 }, "fiamma", 10, 1.4)
end

function CA.torch_wall(k)
	k:box({ 0.36, 0.62, 0.06 }, { 0, 0.31, 0.3 }, nil, "ferro", "Metal")
	k:box({ 0.06, 0.06, 0.26 }, { 0, 0.35, 0.15 }, nil, "ferro", "Metal")
	k:cyl(0.06, 0.18, { 0, 0.35, 0.02 }, nil, "ferro", "Metal")
	local s = k:at({ 0, 0.35, 0.02 }, { -20, 0, 0 })
	s:cyl(0.8, 0.1, { 0, 0.1, 0 }, nil, "legno")
	s:cyl(0.2, 0.17, { 0, 0.55, 0 }, nil, "marrone_scuro", "Fabric")
	s:cyl(0.03, 0.18, { 0, 0.48, 0 }, nil, "ferro", "Metal")
	s:ball(0.24, { 0, 0.72, 0 }, "fuoco", "Neon")
	s:ball(0.16, { 0, 0.85, 0 }, "fiamma", "Neon")
	s:ball(0.08, { 0, 0.96, 0 }, "giallo_chiaro", "Neon")
	k:fire({ 0, 1.05, -0.25 }, 1.2, "fuoco")
	k:light({ 0, 1.05, -0.25 }, "fiamma", 12, 1.5)
end

function CA.campfire(k)
	for i = 0, 8 do
		local a = math.rad(i * 40)
		local c = "pietra"
		if i % 2 == 1 then
			c = "pietra_scura"
		end
		k:ball(0.24, { math.sin(a) * 0.47, 0.1, -math.cos(a) * 0.47 }, c)
	end
	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		rod(k, { math.sin(a) * 0.32, 0.04, -math.cos(a) * 0.32 }, { math.sin(a) * 0.03, 0.62, -math.cos(a) * 0.03 }, 0.11, "legno")
	end
	k:ball(0.32, { 0, 0.2, 0 }, "fuoco", "Neon")
	k:ball(0.22, { 0, 0.4, 0 }, "fiamma", "Neon")
	tri(k, 0.32, 0.55, 0.05, { 0, 0.12, 0 }, nil, "fuoco", "Neon")
	tri(k, 0.32, 0.55, 0.05, { 0, 0.12, 0 }, { 0, 90, 0 }, "fiamma", "Neon")
	k:fire({ 0, 0.35, 0 }, 1.5, "fuoco")
	k:light({ 0, 0.6, 0 }, "fiamma", 14, 1.6)
end

function CA.fireplace(k)
	-- camino piccolo (alto ~1.3): pezzi lunghi divisi in due per non superare le misure
	for sx = -1, 1, 2 do
		k:box({ 0.65, 0.08, 0.6 }, { sx * 0.325, 0.04, -0.06 }, nil, "pietra")
		k:box({ 0.26, 0.85, 0.4 }, { sx * 0.5, 0.505, 0 }, nil, 1, "Brick")
		k:box({ 0.64, 0.24, 0.4 }, { sx * 0.31, 1.05, 0 }, nil, 1, "Brick")
		k:box({ 0.72, 0.07, 0.5 }, { sx * 0.36, 1.2, -0.04 }, nil, 2)
	end
	k:box({ 0.76, 0.85, 0.08 }, { 0, 0.505, 0.16 }, nil, 1, "Brick")
	k:box({ 0.74, 0.83, 0.02 }, { 0, 0.5, 0.11 }, nil, "pietra_scura")
	rod(k, { -0.24, 0.13, 0 }, { 0.24, 0.13, -0.04 }, 0.1, "legno")
	rod(k, { -0.2, 0.13, -0.08 }, { 0.2, 0.13, 0.05 }, 0.1, "legno_scuro")
	k:ball(0.2, { 0, 0.22, -0.02 }, "fuoco", "Neon")
	tri(k, 0.28, 0.42, 0.04, { 0, 0.14, -0.02 }, nil, "fuoco", "Neon")
	tri(k, 0.2, 0.32, 0.04, { -0.1, 0.14, -0.02 }, { 0, 90, 0 }, "fiamma", "Neon")
	tri(k, 0.18, 0.28, 0.04, { 0.11, 0.14, -0.02 }, { 0, 90, 0 }, "fiamma", "Neon")
	k:cyl(0.16, 0.07, { -0.45, 1.315, -0.05 }, nil, "crema")
	flame(k, { -0.45, 1.44, -0.05 }, 0.6)
	k:fire({ 0, 0.3, 0 }, 1.2, "fuoco")
	k:light({ 0, 0.5, -0.3 }, "fiamma", 14, 1.6)
end

R.candle = function(k, p)
	run(CA, "candle", k, p)
end

-- ========================================================================= CONTAINER
local CO = {}

function CO.bucket(k)
	k:cyl(0.42, 0.8, { 0, 0.21, 0 }, nil, 1, "Metal")
	k:cyl(0.44, 0.92, { 0, 0.63, 0 }, nil, 1, "Metal")
	k:cyl(0.05, 0.86, { 0, 0.42, 0 }, nil, 2, "Metal")
	k:cyl(0.06, 0.98, { 0, 0.82, 0 }, nil, 2, "Metal")
	fill(k, 0.86, 0.85, "acqua")
	arc(k, 0, 0.75, 0.49, 0, 180, 7, 0.04, "ferro", "Metal")
	k:ball(0.08, { 0.48, 0.75, 0 }, "ferro", "Metal")
	k:ball(0.08, { -0.48, 0.75, 0 }, "ferro", "Metal")
end

function CO.basket(k)
	k:cyl(0.55, 1.0, { 0, 0.275, 0 }, nil, "legno_chiaro", "Wood")
	for i = 0, 2 do
		k:cyl(0.05, 1.02, { 0, 0.12 + i * 0.16, 0 }, nil, "legno", "Wood")
	end
	k:cyl(0.08, 1.06, { 0, 0.57, 0 }, nil, "legno", "Wood")
	arc(k, 0, 0.58, 0.5, 0, 180, 7, 0.07, "legno", "Wood")
	k:ball(0.3, { 0.18, 0.62, -0.1 }, "rosso")
	k:ball(0.28, { -0.05, 0.62, 0.15 }, "verde_chiaro")
	local s = k:at({ -0.25, 0.6, -0.1 }, { 0, 30, 0 })
	s:box({ 0.42, 0.04, 0.42 }, { 0, 0.02, 0 }, { 0, 0, 10 }, 1, "Fabric")
	s:box({ 0.21, 0.045, 0.21 }, { -0.1, 0.03, -0.1 }, { 0, 0, 10 }, 2, "Fabric")
	s:box({ 0.21, 0.045, 0.21 }, { 0.1, 0.05, 0.1 }, { 0, 0, 10 }, 2, "Fabric")
	s:box({ 0.04, 0.3, 0.42 }, { -0.25, -0.12, 0 }, { 0, 0, -15 }, 1, "Fabric")
end

function CO.bag(k)
	k:box({ 0.9, 0.6, 0.35 }, { 0, 0.32, 0 }, nil, 1)
	k:box({ 0.92, 0.05, 0.37 }, { 0, 0.025, 0 }, nil, 2)
	k:box({ 0.92, 0.3, 0.04 }, { 0, 0.47, -0.19 }, nil, 2)
	k:box({ 0.92, 0.04, 0.37 }, { 0, 0.63, 0 }, nil, 2)
	k:box({ 0.12, 0.1, 0.05 }, { 0, 0.32, -0.21 }, nil, 3, "Metal")
	arc(k, 0, 0.64, 0.28, 0, 180, 5, 0.06, 2)
	k:ball(0.07, { 0.28, 0.66, 0 }, 3, "Metal")
	k:ball(0.07, { -0.28, 0.66, 0 }, 3, "Metal")
end

function CO.backpack(k)
	k:box({ 0.8, 0.95, 0.4 }, { 0, 0.475, 0 }, nil, 1, "Fabric")
	k:cyl(0.8, 0.4, { 0, 0.95, 0 }, { 0, 0, 90 }, 1, "Fabric")
	k:box({ 0.6, 0.4, 0.15 }, { 0, 0.3, -0.25 }, nil, 2, "Fabric")
	k:cyl(0.6, 0.15, { 0, 0.5, -0.25 }, { 0, 0, 90 }, 2, "Fabric")
	k:box({ 0.5, 0.03, 0.02 }, { 0, 0.48, -0.33 }, nil, 3)
	k:box({ 0.06, 0.06, 0.03 }, { 0.2, 0.47, -0.34 }, nil, 3, "Metal")
	k:box({ 0.1, 0.85, 0.05 }, { -0.22, 0.55, 0.22 }, nil, 2, "Fabric")
	k:box({ 0.1, 0.85, 0.05 }, { 0.22, 0.55, 0.22 }, nil, 2, "Fabric")
	arc(k, 0, 1.13, 0.1, 0, 180, 3, 0.04, 2, "Fabric")
	k:box({ 0.08, 0.35, 0.3 }, { -0.43, 0.25, 0 }, nil, 2, "Fabric")
	k:box({ 0.08, 0.35, 0.3 }, { 0.43, 0.25, 0 }, nil, 2, "Fabric")
end

function CO.suitcase(k)
	k:box({ 0.9, 1.15, 0.45 }, { 0, 0.655, 0 }, nil, 1)
	k:box({ 0.94, 1.17, 0.05 }, { 0, 0.655, 0 }, nil, 2)
	for i = -1, 1 do
		k:box({ 0.06, 1.05, 0.03 }, { i * 0.25, 0.655, -0.235 }, nil, 2)
	end
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			k:cyl(0.06, 0.16, { sx * 0.36, 0.08, sz * 0.17 }, { 0, 0, 90 }, "gomma")
		end
	end
	k:box({ 0.04, 0.5, 0.04 }, { -0.25, 1.48, 0.15 }, nil, "argento", "Metal")
	k:box({ 0.04, 0.5, 0.04 }, { 0.25, 1.48, 0.15 }, nil, "argento", "Metal")
	k:box({ 0.6, 0.07, 0.08 }, { 0, 1.75, 0.15 }, nil, "nero")
	k:box({ 0.14, 0.18, 0.02 }, { 0.47, 0.95, -0.1 }, { 0, 90, 10 }, 3)
end

function CO.cauldron(k)
	for i = 0, 2 do
		local a = math.rad(i * 120 + 60)
		rod(k, { math.sin(a) * 0.48, 0, -math.cos(a) * 0.48 }, { math.sin(a) * 0.32, 0.35, -math.cos(a) * 0.32 }, 0.12, "grigio_scuro", "Metal")
	end
	k:ball(1.3, { 0, 0.78, 0 }, "grigio_scuro", "Metal")
	k:cyl(0.22, 1.02, { 0, 1.35, 0 }, nil, "grigio_scuro", "Metal")
	k:cyl(0.04, 0.86, { 0, 1.45, 0 }, nil, 1, "Neon")
	k:ball(0.2, { 0.15, 1.5, -0.1 }, 1, "Neon")
	k:ball(0.15, { -0.2, 1.5, 0.05 }, 1, "Neon")
	k:ball(0.12, { 0.05, 1.5, 0.25 }, 1, "Neon")
	discZ(k, 0.24, 0.06, { 0.66, 1.1, 0 }, "grigio_scuro", "Metal")
	k:cyl(0.06, 0.24, { 0.66, 1.1, 0 }, { 0, 0, 90 }, "grigio_scuro", "Metal")
	k:cyl(0.06, 0.24, { -0.66, 1.1, 0 }, { 0, 0, 90 }, "grigio_scuro", "Metal")
	k:smoke({ 0, 1.6, 0 }, 1.5, 1)
	k:light({ 0, 1.6, 0 }, 1, 8, 1)
end

function CO.vase(k)
	k:cyl(0.08, 0.36, { 0, 0.04, 0 }, nil, 1)
	k:cyl(0.22, 0.26, { 0, 0.18, 0 }, nil, 1)
	k:ball(0.82, { 0, 0.66, 0 }, 1)
	k:cyl(0.08, 0.84, { 0, 0.7, 0 }, nil, 3)
	k:cyl(0.5, 0.28, { 0, 1.2, 0 }, nil, 1)
	k:cyl(0.08, 0.42, { 0, 1.46, 0 }, nil, 1)
	k:cyl(0.04, 0.3, { 0, 1.1, 0 }, nil, 3)
	boxArc(k, 0.22, 1.13, 0.18, -100, 100, 4, 0.06, 0.08, 1)
	boxArc(k, -0.22, 1.13, 0.18, 80, 280, 4, 0.06, 0.08, 1)
end

function CO.pot(k)
	k:cyl(0.75, 1.2, { 0, 0.385, 0 }, nil, 1, "Metal")
	k:cyl(0.04, 1.1, { 0, 0.02, 0 }, nil, "grigio_scuro", "Metal")
	k:cyl(0.06, 1.22, { 0, 0.68, 0 }, nil, 2, "Metal")
	k:cyl(0.06, 1.26, { 0, 0.79, 0 }, nil, 1, "Metal")
	k:cyl(0.06, 1.0, { 0, 0.85, 0 }, nil, 1, "Metal")
	k:cyl(0.1, 0.1, { 0, 0.92, 0 }, nil, "nero")
	k:ball(0.2, { 0, 0.99, 0 }, "nero")
	k:box({ 0.22, 0.08, 0.34 }, { 0.68, 0.6, 0 }, nil, "nero")
	k:box({ 0.22, 0.08, 0.34 }, { -0.68, 0.6, 0 }, nil, "nero")
end

function CO.jar_big(k)
	local c = rgb(192, 112, 63)
	k:cyl(0.1, 0.6, { 0, 0.05, 0 }, nil, c)
	k:ball(1.3, { 0, 0.72, 0 }, c)
	k:cyl(0.1, 1.32, { 0, 0.72, 0 }, nil, 1)
	k:cyl(0.05, 1.22, { 0, 0.98, 0 }, nil, 1)
	k:cyl(0.22, 0.6, { 0, 1.42, 0 }, nil, c)
	k:cyl(0.08, 0.72, { 0, 1.55, 0 }, nil, c)
	k:cyl(0.06, 0.62, { 0, 1.42, 0 }, nil, "beige", "Fabric")
	k:cyl(0.12, 0.56, { 0, 1.64, 0 }, nil, "legno", "Wood")
	k:cyl(0.2, 0.03, { 0.3, 1.32, -0.05 }, { 0, 0, 10 }, "beige", "Fabric")
	k:cyl(0.16, 0.03, { 0.26, 1.33, -0.12 }, { 0, 0, -12 }, "beige", "Fabric")
end

-- imbuto: tubetto in basso, cono che si allarga, bordo e linguetta per appenderlo
function CO.funnel(k)
	k:cyl(0.6, 0.2, { 0, 0.3, 0 }, nil, 1, "Metal")
	k:cyl(0.06, 0.24, { 0, 0.03, 0 }, nil, 2, "Metal")
	local list = { 0.3, 0.48, 0.68, 0.9, 1.12, 1.32 }
	for i = 1, #list do
		k:cyl(0.14, list[i], { 0, 0.6 + (i - 0.5) * 0.14, 0 }, nil, 1, "Metal")
	end
	k:cyl(0.08, 1.42, { 0, 1.48, 0 }, nil, 2, "Metal")
	k:cyl(0.02, 1.2, { 0, 1.52, 0 }, nil, "grigio_scuro", "Metal")
	k:box({ 0.08, 0.3, 0.3 }, { 0.78, 1.38, 0 }, nil, 2, "Metal")
	k:cyl(0.1, 0.12, { 0.84, 1.42, 0 }, { 0, 0, 90 }, "nero")
end

function CO.trashbag(k)
	local c = "gomma"
	k:ball(1.0, { 0, 0.5, 0 }, c)
	k:ball(0.8, { 0.14, 0.42, -0.1 }, c)
	k:ball(0.75, { -0.16, 0.44, 0.12 }, c)
	k:cyl(0.25, 0.26, { 0, 1.05, 0 }, nil, c)
	k:cyl(0.05, 0.28, { 0, 1.1, 0 }, nil, 3)
	tri(k, 0.24, 0.3, 0.04, { -0.03, 1.12, 0 }, { 0, 0, 35 }, c)
	tri(k, 0.24, 0.3, 0.04, { 0.03, 1.12, 0 }, { 0, 0, -35 }, c)
	k:box({ 0.03, 0.4, 0.03 }, { 0.15, 0.6, -0.48 }, { 0, 0, 10 }, "grigio_scuro")
	k:box({ 0.03, 0.3, 0.03 }, { -0.2, 0.5, -0.46 }, { 0, 0, -15 }, "grigio_scuro")
end

-- tajine: piatto largo e basso con il coperchio a cono e il pomello in cima
function CO.tajine(k)
	k:cyl(0.12, 1.5, { 0, 0.06, 0 }, nil, 2)
	k:cyl(0.16, 2.1, { 0, 0.2, 0 }, nil, 2)
	k:cyl(0.06, 1.9, { 0, 0.31, 0 }, nil, 3)
	k:cyl(0.1, 1.8, { 0, 0.37, 0 }, nil, 1)
	coneCap(k, 0.42, 0.9, 1.35, 12, 1)
	k:cyl(0.1, 1.84, { 0, 0.47, 0 }, nil, 3)
	k:cyl(0.25, 0.26, { 0, 1.55, 0 }, nil, 1)
	k:ball(0.36, { 0, 1.78, 0 }, 1)
end

-- mortaio di pietra col pestello appoggiato dentro
function CO.mortar(k)
	k:cyl(0.14, 0.9, { 0, 0.07, 0 }, nil, 1)
	k:cyl(0.3, 1.1, { 0, 0.29, 0 }, nil, 1)
	k:cyl(0.3, 1.25, { 0, 0.58, 0 }, nil, 1)
	k:cyl(0.16, 1.36, { 0, 0.81, 0 }, nil, 1)
	k:cyl(0.03, 1.1, { 0, 0.89, 0 }, nil, 2)
	for i = 0, 1 do
		k:cyl(0.04, 1.3 - i * 0.05, { 0, 0.35 + i * 0.3, 0 }, nil, 3)
	end
	local s = k:at({ 0.1, 0.8, 0.05 }, { 0, 0, -28 })
	s:cyl(1.1, 0.16, { 0, 0.3, 0 }, nil, 3)
	s:ball(0.28, { 0, -0.2, 0 }, 3)
	s:ball(0.2, { 0, 0.85, 0 }, 3)
end

-- valigia aperta sdraiata: coperchio alzato dietro, vestiti piegati che strabordano, calzino che pende fuori
function CO.suitcase_open(k)
	local W, D, H = 1.9, 1.3, 0.42
	k:box({ W, 0.08, D }, { 0, 0.04, 0 }, nil, 1)
	k:box({ W, H, 0.08 }, { 0, H / 2, -D / 2 + 0.04 }, nil, 1)
	k:box({ 0.08, H, D }, { W / 2 - 0.04, H / 2, 0 }, nil, 1)
	k:box({ 0.08, H, D }, { -W / 2 + 0.04, H / 2, 0 }, nil, 1)
	k:box({ W, H, 0.08 }, { 0, H / 2, D / 2 - 0.04 }, nil, 1)
	local lid = k:at({ 0, H, D / 2 }, { 105, 0, 0 })
	lid:box({ W, 0.1, D }, { 0, 0.05, -D / 2 }, nil, 1)
	lid:box({ W - 0.2, 0.04, D - 0.2 }, { 0, -0.02, -D / 2 }, nil, 2, "Fabric")
	lid:box({ 0.6, 0.06, 0.1 }, { 0, 0.1, -D + 0.05 }, nil, "nero")
	-- vestiti
	local C = { { 0.4, 0.2, 2, 0.75, 0.3, 0.55, -10 }, { -0.4, -0.15, 3, 0.8, 0.28, 0.5, 15 }, { 0.35, 0.05, "bianco", 0.7, 0.2, 0.5, 30 }, { -0.35, 0.1, "azzurro", 0.65, 0.22, 0.55, -20 } }
	for i = 1, #C do
		local y = 0.2 + C[i][5] / 2 + math.floor((i - 1) / 2) * 0.3
		k:box({ C[i][4], C[i][5], C[i][6] }, { C[i][1], y, C[i][2] }, { 0, C[i][7], 0 }, C[i][3], "Fabric")
	end
	k:box({ 0.14, 0.5, 0.04 }, { -0.5, 0.3, -D / 2 - 0.05 }, { 0, 0, 8 }, 3, "Fabric")
	k:box({ 0.24, 0.12, 0.04 }, { -0.57, 0.07, -D / 2 - 0.05 }, nil, 3, "Fabric")
end

R.container = function(k, p)
	run(CO, "bucket", k, p)
end

return R
