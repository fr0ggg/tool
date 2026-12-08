--[[
	Ricette dei modelli: GRANDI 1 (edifici, natura; veicoli e il resto in Grandi2.luau).
	Convenzione: il Root e' il centro della base (tutto sta sopra y = 0), +Y su, il davanti verso -Z
	(auto e barche vanno verso -Z). Veicoli cavalcabili: k:mark("Seat", ...) dove si siede chi guida.
	Colori: 1 = principale (muri, carrozzeria), 2 = secondario (rifiniture), 3 = accento (tetti, dettagli).
	Ogni ricetta: function(k, p) ... end  (k = kit, p.v = variante). Vedi Kit per i metodi di k.
]]

local R = {}

-- ======================================================= aiuti

-- sceglie la funzione della variante (sconosciuta o "" = la prima)
local function pick(tbl, first)
	return function(k, p)
		local f = tbl[p.v or ""] or tbl[first]
		f(k, p)
	end
end

-- blocco appoggiato: y = quota della base
local function blk(k, w, h, d, x, y, z, col, mat, tr)
	return k:box({ w, h, d }, { x, y + h / 2, z }, nil, col, mat, tr)
end

-- cilindro in piedi appoggiato: y = quota della base
local function col(k, h, d, x, y, z, c, mat, tr)
	return k:cyl(h, d, { x, y + h / 2, z }, nil, c, mat, tr)
end

-- orientamento che porta l'asse Y lungo la direzione (dx, dy, dz)
local function dirRot(dx, dy, dz)
	local len = math.sqrt(dx * dx + dy * dy + dz * dz)
	if len < 0.0001 then
		return { 0, 0, 0 }, 0
	end
	local th = math.deg(math.acos(math.max(-1, math.min(1, dy / len))))
	local ph = math.deg(math.atan2(dz, -dx))
	return { 0, ph, th }, len
end

-- asta cilindrica da a a b
local function rod(k, a, b, d, c, mat, tr)
	local rot, len = dirRot(b[1] - a[1], b[2] - a[2], b[3] - a[3])
	return k:cyl(len, d, { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2 }, rot, c, mat, tr)
end

-- trave squadrata da a a b (sx = spessore, sz = larghezza orizzontale)
local function bar(k, a, b, sx, sz, c, mat, tr)
	local rot, len = dirRot(b[1] - a[1], b[2] - a[2], b[3] - a[3])
	return k:box({ sx, len, sz or sx }, { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2 }, rot, c, mat, tr)
end

-- tetto a capanna: colmo lungo X, centrato in x = 0, z = 0, gronda a quota y
local function gable(k, w, d, h, y, c, mat)
	k:wedge({ w, h, d / 2 }, { 0, y + h / 2, -d / 4 }, nil, c, mat)
	k:wedge({ w, h, d / 2 }, { 0, y + h / 2, d / 4 }, { 0, 180, 0 }, c, mat)
end

-- tetto a padiglione / piramide (4 cunei d'angolo), base w x d a quota y
local function hip(k, w, d, h, y, c, mat, tr)
	k:cwedge({ w / 2, h, d / 2 }, { -w / 4, y + h / 2, d / 4 }, nil, c, mat, tr)
	k:cwedge({ d / 2, h, w / 2 }, { w / 4, y + h / 2, d / 4 }, { 0, 90, 0 }, c, mat, tr)
	k:cwedge({ w / 2, h, d / 2 }, { w / 4, y + h / 2, -d / 4 }, { 0, 180, 0 }, c, mat, tr)
	k:cwedge({ d / 2, h, w / 2 }, { -w / 4, y + h / 2, -d / 4 }, { 0, -90, 0 }, c, mat, tr)
end

-- cono a gradini (dischi sovrapposti che si stringono)
local function cone(k, d, h, y, n, c, mat, tr, x, z)
	local step = h / n
	for i = 0, n - 1 do
		local dd = d * (1 - i / n)
		k:cyl(step, dd, { x or 0, y + step * i + step / 2, z or 0 }, nil, c, mat, tr)
	end
end

-- finestra con cornice; nx = true se il muro guarda verso X
local function win(k, x, y, z, w, h, nx, c)
	if nx then
		k:box({ 0.12, h + 0.3, w + 0.3 }, { x, y, z }, nil, c or 2)
		k:box({ 0.2, h, w }, { x, y, z }, nil, "vetro", "Glass")
	else
		k:box({ w + 0.3, h + 0.3, 0.12 }, { x, y, z }, nil, c or 2)
		k:box({ w, h, 0.2 }, { x, y, z }, nil, "vetro", "Glass")
	end
end

-- ruota con asse lungo X
local function wheel(k, x, y, z, d, w, hub)
	k:cyl(w, d, { x, y, z }, { 0, 0, 90 }, "gomma")
	k:cyl(w + 0.06, d * 0.55, { x, y, z }, { 0, 0, 90 }, hub or "argento", "Metal")
end

-- quattro (o piu') ruote: xs = mezza carreggiata, zs = lista di posizioni z
local function wheels(k, hx, zs, d, w, hub)
	for i = 1, #zs do
		wheel(k, -hx, d / 2, zs[i], d, w, hub)
		wheel(k, hx, d / 2, zs[i], d, w, hub)
	end
end

-- pezzi disposti in cerchio orizzontale (Z locale verso l'esterno)
local function ring(k, n, r, y, size, c, mat, tr, start)
	for i = 0, n - 1 do
		local a = (start or 0) + 360 * i / n
		local ra = math.rad(a)
		k:box(size, { r * math.sin(ra), y, r * math.cos(ra) }, { 0, a, 0 }, c, mat, tr)
	end
end

-- pezzi disposti su un arco verticale nel piano XY (centro cx, cy), angoli in gradi
local function vring(k, n, r, cx, cy, a0, a1, th, dp, c, mat, z)
	local step = (a1 - a0) / n
	local seg = 2 * r * math.sin(math.rad(math.abs(step) / 2)) + 0.1
	for i = 0, n - 1 do
		local a = a0 + step * (i + 0.5)
		local ra = math.rad(a)
		k:box({ th, seg, dp }, { cx + r * math.cos(ra), cy + r * math.sin(ra), z or 0 }, { 0, 0, a }, c, mat)
	end
end

-- prua appuntita verso -Z: triangolo in pianta, alto h, largo w, lungo l, dietro a z = zb
local function bow(k, w, l, h, y, zb, c, mat)
	k:wedge({ h, w / 2, l }, { -w / 4, y, zb - l / 2 }, { 0, 0, 90 }, c, mat)
	k:wedge({ h, w / 2, l }, { w / 4, y, zb - l / 2 }, { 0, 0, -90 }, c, mat)
end

-- stella a 5 punte nel piano XY (guarda verso -Z)
local function star(k, x, y, z, r, t, c, mat)
	local s = k:at({ x, y, z })
	s:cyl(t, r * 0.8, { 0, 0, 0 }, { 90, 0, 0 }, c, mat)
	for i = 0, 4 do
		local a = s:at({ 0, 0, 0 }, { 0, 0, 72 * i })
		local w = r * 0.62
		a:wedge({ t, r * 0.75, w / 2 }, { -w / 4, r * 0.6, 0 }, { 0, 90, 0 }, c, mat)
		a:wedge({ t, r * 0.75, w / 2 }, { w / 4, r * 0.6, 0 }, { 0, -90, 0 }, c, mat)
	end
end

-- direzione normalizzata * r (per mettere cose sulla superficie di una sfera)
local function onSphere(cx, cy, cz, r, dx, dy, dz)
	local l = math.sqrt(dx * dx + dy * dy + dz * dz)
	return { cx + dx / l * r, cy + dy / l * r, cz + dz / l * r }
end

-- ======================================================= HOUSE

local HOUSE = {}

function HOUSE.house(k)
	blk(k, 10.4, 0.5, 8.4, 0, 0, 0, 2, "Concrete")
	blk(k, 10, 7, 8, 0, 0.5, 0, 1, "Brick")
	gable(k, 11, 9.4, 4.5, 7.5, 3, "Slate")
	blk(k, 1.2, 3.5, 1.2, 3, 8.2, 2, 1, "Brick")
	blk(k, 1.8, 3.4, 0.2, 0, 0.5, -4.05, "legno", "Wood")
	k:ball(0.25, { 0.6, 2.1, -4.2 }, "oro", "Metal")
	blk(k, 2.6, 0.3, 1, 0, 0, -4.6, 2, "Concrete")
	win(k, -3, 4.5, -4.05, 1.8, 1.8)
	win(k, 3, 4.5, -4.05, 1.8, 1.8)
	win(k, 5.05, 4.5, 0, 2, 1.8, true)
	win(k, -5.05, 4.5, 0, 2, 1.8, true)
	win(k, 0, 4.5, 4.05, 3, 1.8)
end

function HOUSE.cottage(k)
	blk(k, 8, 4.5, 7, 0, 0, 0, 1, "Concrete")
	-- travi a vista
	for i = -1, 1 do
		blk(k, 0.35, 4.5, 0.2, i * 3.8, 0, -3.55, "legno_scuro", "Wood")
	end
	blk(k, 8, 0.35, 0.2, 0, 4.2, -3.55, "legno_scuro", "Wood")
	gable(k, 9.2, 8.6, 6, 4.5, 3, "Grass")
	-- abbaino
	blk(k, 2, 1.8, 2, -1.5, 6.2, -2.6, 1, "Concrete")
	gable(k:at({ -1.5, 0, -2.6 }, { 0, 90, 0 }), 2.6, 2.6, 1.2, 8, 3, "Grass")
	win(k, -1.5, 7.1, -3.65, 1, 1)
	-- porta tonda
	blk(k, 1.6, 2.4, 0.2, 1.6, 0, -3.6, "legno", "Wood")
	k:cyl(0.2, 1.6, { 1.6, 2.4, -3.6 }, { 90, 0, 0 }, "legno", "Wood")
	win(k, -2.2, 2.4, -3.6, 1.4, 1.2)
	blk(k, 1.8, 0.4, 0.5, -2.2, 1.4, -3.85, "legno", "Wood")
	k:ball(0.5, { -2.7, 2, -3.9 }, "rosa")
	k:ball(0.5, { -1.7, 2, -3.9 }, "giallo")
	blk(k, 1, 3, 1, 2.5, 7, 2, "pietra", "Slate")
	k:smoke({ 2.5, 10.3, 2 }, 1.5)
	win(k, 4.05, 2.4, 0, 1.6, 1.2, true)
end

function HOUSE.villa(k)
	blk(k, 16, 0.4, 12, 0, 0, 0, "cemento", "Concrete")
	blk(k, 14, 4.5, 9, 0, 0.4, 1, 1, "Concrete")
	blk(k, 15, 0.5, 10, 0, 4.9, 1, 2, "Concrete")
	blk(k, 8, 4, 7, 2.5, 5.4, 2, 1, "Concrete")
	blk(k, 9, 0.5, 8, 2.5, 9.4, 2, 2, "Concrete")
	blk(k, 7, 3.2, 0.2, 2.5, 5.8, -1.55, "vetro", "Glass")
	blk(k, 8, 3.4, 0.2, -2, 0.6, -3.55, "vetro", "Glass")
	blk(k, 1.8, 3.4, 0.2, 4.5, 0.4, -3.55, "legno", "Wood")
	-- piscina
	blk(k, 7, 0.3, 3.5, -3, 0.4, -5.2, "acqua", "Glass")
	blk(k, 7.6, 0.25, 0.3, -3, 0.4, -7.05, 2, "Concrete")
	-- ringhiera della terrazza
	blk(k, 5.8, 0.9, 0.12, -3.6, 5.4, -3.8, "vetro", "Glass")
	col(k, 4.5, 0.5, 6.6, 0.4, -3.6, 2)
	col(k, 4.5, 0.5, -6.6, 0.4, -3.6, 2)
	-- palme in vaso
	col(k, 1, 1, 7.2, 0.4, -5.2, "terra")
	k:ball(1.6, { 7.2, 2.2, -5.2 }, "foglia", "Grass")
end

function HOUSE.cabin(k)
	blk(k, 9, 4.5, 7, 0, 0, 0, "legno", "WoodPlanks")
	for i = 0, 4 do
		local y = 0.45 + i * 0.9
		k:cyl(9.6, 0.9, { 0, y, -3.5 }, { 0, 0, 90 }, "legno", "Wood")
		k:cyl(7.6, 0.9, { -4.5, y, 0 }, { 90, 0, 0 }, "legno_chiaro", "Wood")
		k:cyl(7.6, 0.9, { 4.5, y, 0 }, { 90, 0, 0 }, "legno_chiaro", "Wood")
	end
	gable(k, 9, 7, 3, 4.5, "legno", "WoodPlanks")
	gable(k, 10.4, 8.6, 3.4, 4.6, 3, "WoodPlanks")
	blk(k, 1.6, 3.2, 0.3, 0, 0, -3.95, "legno_scuro", "Wood")
	win(k, -2.6, 2.5, -4.0, 1.4, 1.2, false, "legno_scuro")
	win(k, 2.6, 2.5, -4.0, 1.4, 1.2, false, "legno_scuro")
	blk(k, 1.6, 8.5, 1.6, -3.6, 0, 2.2, "pietra", "Slate")
	k:smoke({ -3.6, 9, 2.2 }, 1.5)
	blk(k, 9.6, 0.25, 2, 0, 0, -5, "legno_scuro", "WoodPlanks")
end

function HOUSE.igloo(k)
	local ds = { 10, 9.6, 8.6, 7, 4.6 }
	for i = 1, #ds do
		k:cyl(1.3, ds[i], { 0, (i - 0.5) * 1.3, 0 }, nil, "neve", "Ice")
	end
	k:ball(3.2, { 0, 6.3, 0 }, "neve", "Ice")
	-- linee tra i blocchi
	for i = 1, 4 do
		k:cyl(0.12, ds[i] + 0.1, { 0, i * 1.3, 0 }, nil, "ghiaccio", "Ice")
	end
	blk(k, 3.4, 1.8, 3, 0, 0, -5, "neve", "Ice")
	k:cyl(3, 3.4, { 0, 1.8, -5 }, { 90, 0, 0 }, "neve", "Ice")
	blk(k, 1.8, 2.2, 0.2, 0, 0, -6.45, "nero")
	k:cyl(0.2, 1.8, { 0, 2.2, -6.45 }, { 90, 0, 0 }, "nero")
	k:light({ 0, 1.5, -6.6 }, "luce", 8)
end

function HOUSE.hut(k)
	col(k, 3.5, 7, 0, 0, 0, "terra", "Slate")
	col(k, 0.6, 7.4, 0, 0, 0, "marrone_scuro", "Slate")
	-- tetto di paglia conico
	cone(k, 9, 5, 3.3, 5, "ocra", "Grass")
	col(k, 1.2, 0.3, 0, 8.2, 0, "legno", "Wood")
	blk(k, 1.6, 2.6, 0.3, 0, 0, -3.45, "nero")
	blk(k, 1.9, 0.25, 0.4, 0, 2.6, -3.5, "legno", "Wood")
	-- pali che reggono la gronda
	ring(k, 6, 4.1, 1.8, { 0.3, 3.6, 0.3 }, "legno", "Wood", nil, 30)
	-- fuoco da campo con le pietre
	local f = k:at({ 4.5, 0, -4.5 })
	ring(f, 6, 0.8, 0.15, { 0.5, 0.3, 0.5 }, "pietra", "Slate")
	f:box({ 1.4, 0.2, 0.2 }, { 0, 0.2, 0 }, { 0, 40, 0 }, "legno", "Wood")
	f:box({ 1.4, 0.2, 0.2 }, { 0, 0.2, 0 }, { 0, -40, 0 }, "legno", "Wood")
	f:fire({ 0, 0.4, 0 }, 2)
end

function HOUSE.mansion(k)
	blk(k, 26, 0.6, 12, 0, 0, 0, 2, "Concrete")
	blk(k, 10, 10, 9, 0, 0.6, 0, 1, "Brick")
	blk(k, 7.6, 8, 8, -8.8, 0.6, 0.5, 1, "Brick")
	blk(k, 7.6, 8, 8, 8.8, 0.6, 0.5, 1, "Brick")
	hip(k, 10.8, 9.8, 4, 10.6, 3, "Slate")
	hip(k:at({ 8.8, 0, 0.5 }), 8.4, 8.8, 3, 8.6, 3, "Slate")
	hip(k:at({ -8.8, 0, 0.5 }), 8.4, 8.8, 3, 8.6, 3, "Slate")
	-- portico con colonne e frontone
	for i = 0, 3 do
		col(k, 7.4, 0.8, -3 + i * 2, 0.6, -5.6, 2, "Concrete")
	end
	blk(k, 8, 0.8, 2.2, 0, 8, -5.4, 2, "Concrete")
	gable(k:at({ 0, 0, -5.4 }, { 0, 90, 0 }), 8.2, 2.2, 1.8, 8.8, 2, "Concrete")
	blk(k, 2, 3.6, 0.2, 0, 0.6, -4.55, "legno_scuro", "Wood")
	win(k, -3, 7, -4.55, 1.2, 2)
	win(k, 3, 7, -4.55, 1.2, 2)
	for s = -1, 1, 2 do
		for j = 0, 1 do
			win(k, s * (7.3 + j * 3), 2.8, -3.55, 1.3, 2)
			win(k, s * (7.3 + j * 3), 6.4, -3.55, 1.3, 2)
		end
	end
	blk(k, 6, 0.3, 2, 0, 0, -7.2, 2, "Concrete")
end

function HOUSE.barn(k)
	blk(k, 9, 6, 12, 0, 0, 0, 1, "WoodPlanks")
	-- tetto a mansarda, colmo lungo Z: disegnato con colmo lungo X e girato
	local r = k:at({ 0, 6, 0 }, { 0, 90, 0 })
	blk(r, 12, 2.4, 6.6, 0, 0, 0, 1, "WoodPlanks")
	r:wedge({ 12, 2.4, 1.2 }, { 0, 1.2, -3.9 }, nil, 1, "WoodPlanks")
	r:wedge({ 12, 2.4, 1.2 }, { 0, 1.2, 3.9 }, { 0, 180, 0 }, 1, "WoodPlanks")
	r:wedge({ 12, 1.6, 3.3 }, { 0, 3.2, -1.65 }, nil, 1, "WoodPlanks")
	r:wedge({ 12, 1.6, 3.3 }, { 0, 3.2, 1.65 }, { 0, 180, 0 }, 1, "WoodPlanks")
	r:wedge({ 12.6, 2.6, 1.3 }, { 0, 1.3, -4.05 }, nil, 3, "Slate")
	r:wedge({ 12.6, 2.6, 1.3 }, { 0, 1.3, 4.05 }, { 0, 180, 0 }, 3, "Slate")
	r:wedge({ 12.6, 1.8, 3.4 }, { 0, 3.5, -1.7 }, nil, 3, "Slate")
	r:wedge({ 12.6, 1.8, 3.4 }, { 0, 3.5, 1.7 }, { 0, 180, 0 }, 3, "Slate")
	-- portone con la X bianca
	blk(k, 4.4, 4.4, 0.2, 0, 0, -6.05, 1, "WoodPlanks")
	k:box({ 4.6, 0.35, 0.1 }, { 0, 4.4, -6.15 }, nil, "bianco")
	k:box({ 0.35, 4.4, 0.1 }, { -2.2, 2.2, -6.15 }, nil, "bianco")
	k:box({ 0.35, 4.4, 0.1 }, { 2.2, 2.2, -6.15 }, nil, "bianco")
	k:box({ 0.3, 6, 0.1 }, { 0, 2.2, -6.17 }, { 0, 0, 45 }, "bianco")
	k:box({ 0.3, 6, 0.1 }, { 0, 2.2, -6.17 }, { 0, 0, -45 }, "bianco")
	blk(k, 1.6, 1.4, 0.2, 0, 6.6, -6.25, "nero")
	blk(k, 1.4, 0.8, 0.3, 0, 5.9, -6.3, "ocra", "Grass")
	-- silos
	col(k, 11, 4, 7, 0, 3, "grigio_chiaro", "Metal")
	k:ball(4, { 7, 11, 3 }, "argento", "Metal")
end

function HOUSE.haunted(k)
	local W, D = "grigio_scuro", "nero"
	blk(k, 10, 0.5, 8.6, 0, 0, 0, "pietra_scura", "Slate")
	k:box({ 9, 6.5, 8 }, { 0, 3.7, 0 }, { 0, 0, 2 }, W, "WoodPlanks")
	k:box({ 7, 4, 6 }, { 0.4, 8.6, 0.3 }, { 0, 0, -3 }, W, "WoodPlanks")
	gable(k:at({ 0.6, 10.3, 0.3 }, { 0, 0, 7 }), 8.4, 7.6, 3.8, 0, D, "Slate")
	-- torretta storta con guglia
	local t = k:at({ -5.2, 0, -1 }, { 0, 0, -5 })
	blk(t, 3, 12, 3, 0, 0, 0, W, "WoodPlanks")
	hip(t, 3.8, 3.8, 5, 12, D, "Slate")
	win(t, 0, 9.5, -1.55, 1, 1.6, false, D)
	-- finestre accese e assi inchiodate
	k:box({ 1.6, 1.8, 0.2 }, { 2.5, 3.6, -4.05 }, { 0, 0, 2 }, "neon_giallo", "Neon")
	k:box({ 1.6, 1.8, 0.2 }, { 1.2, 8.6, -2.75 }, { 0, 0, -3 }, "neon_verde", "Neon")
	k:box({ 1.6, 1.8, 0.2 }, { -1.7, 3.6, -4.05 }, { 0, 0, 2 }, D)
	k:box({ 2.2, 0.3, 0.15 }, { -1.7, 3.6, -4.2 }, { 0, 0, 30 }, "legno", "Wood")
	k:box({ 2.2, 0.3, 0.15 }, { -1.7, 3.6, -4.2 }, { 0, 0, -25 }, "legno", "Wood")
	k:box({ 1.8, 3.2, 0.2 }, { 0.6, 2.1, -4.1 }, { 0, 0, 2 }, "legno_scuro", "Wood")
	-- recinto rotto
	for i = 0, 4 do
		k:box({ 0.3, 1.8, 0.3 }, { -4 + i * 2, 0.9, -6.5 }, { 0, 0, (i % 2) * 12 - 6 }, D)
	end
	k:box({ 8.5, 0.25, 0.2 }, { 0, 1.3, -6.5 }, { 0, 0, 3 }, D)
	-- albero secco
	rod(k, { 6.5, 0, -4 }, { 6.8, 4, -4 }, 0.6, "corteccia")
	rod(k, { 6.8, 3.6, -4 }, { 8, 5.2, -4.3 }, 0.3, "corteccia")
	rod(k, { 6.8, 3, -4 }, { 5.6, 4.6, -3.8 }, 0.3, "corteccia")
	k:light({ 2.5, 3.6, -5 }, "neon_verde", 10)
end

function HOUSE.candy(k)
	blk(k, 9, 5.5, 7.5, 0, 0, 0, "pane", "Sand")
	gable(k, 10.6, 9.2, 4.5, 5.5, "bianco", "Sand")
	gable(k, 9.8, 8.4, 4.1, 5.7, "cioccolato")
	-- caramelle sul tetto
	local cs = { "rosso", "verde", "rosa", "giallo", "azzurro", "rosso" }
	for i = 1, 6 do
		local x = -4 + (i - 1) * 1.6
		k:ball(0.7, { x, 7.7, -2.35 + (i % 2) * 0.6 }, cs[i], "Neon")
	end
	-- glassa sul bordo
	ring(k, 1, 0, 5.4, { 9.3, 0.35, 7.8 }, "bianco")
	blk(k, 1.8, 3.2, 0.2, 0, 0, -3.8, "cioccolato")
	k:cyl(0.2, 1.8, { 0, 3.2, -3.8 }, { 90, 0, 0 }, "cioccolato")
	win(k, -2.8, 3, -3.8, 1.4, 1.4, false, "bianco")
	win(k, 2.8, 3, -3.8, 1.4, 1.4, false, "bianco")
	-- bastoncini di zucchero ai lati della porta
	for s = -1, 1, 2 do
		for j = 0, 3 do
			col(k, 0.8, 0.5, s * 1.5, j * 0.8, -4.6, (j % 2 == 0) and "rosso" or "bianco")
		end
		rod(k, { s * 1.5, 3.1, -4.6 }, { s * 1.9, 3.6, -4.6 }, 0.5, "rosso")
		rod(k, { s * 1.9, 3.6, -4.6 }, { s * 2.2, 3.2, -4.6 }, 0.5, "bianco")
	end
	-- lecca-lecca in giardino
	col(k, 3, 0.25, -5.5, 0, -4, "bianco")
	k:cyl(0.3, 2, { -5.5, 3.6, -4 }, { 90, 0, 0 }, "fucsia", "Neon")
	k:cyl(0.35, 1.1, { -5.5, 3.6, -4 }, { 90, 0, 0 }, "bianco")
end

R.house = pick(HOUSE, "house")

-- ======================================================= TREE (foglie "foglia", tronco "corteccia")

local TREE = {}

function TREE.oak(k)
	col(k, 1, 2.6, 0, 0, 0, "corteccia", "Wood")
	col(k, 8, 1.6, 0, 0, 0, "corteccia", "Wood")
	rod(k, { 0, 5.5, 0 }, { 2.8, 8.5, 0.6 }, 0.8, "corteccia", "Wood")
	rod(k, { 0, 6, 0 }, { -2.5, 8.6, -1 }, 0.8, "corteccia", "Wood")
	k:ball(8, { 0, 11.5, 0 }, "foglia", "Grass")
	k:ball(6, { 3.4, 10, 0.8 }, "foglia", "Grass")
	k:ball(6, { -3.2, 10, -0.6 }, "verde", "Grass")
	k:ball(5.5, { 0.4, 10, -3.2 }, "verde", "Grass")
	k:ball(5.5, { -0.6, 10.4, 3.1 }, "foglia", "Grass")
	k:ball(5, { 0.8, 14.6, 0.4 }, "verde", "Grass")
end

function TREE.pine(k)
	col(k, 4, 1.2, 0, 0, 0, "corteccia", "Wood")
	for i = 0, 3 do
		local a = 9 - 2 * i
		hip(k:at({ 0, 0, 0 }, { 0, 45 * i, 0 }), a, a, 5, 3 + i * 3.2, "verde_scuro", "Grass")
	end
end

function TREE.palm(k)
	local x, y, a = 0, 0, 0
	for i = 1, 6 do
		a = a + 4
		local nx = x + math.sin(math.rad(a)) * 2.2
		local ny = y + math.cos(math.rad(a)) * 2.2
		rod(k, { x, y, 0 }, { nx, ny + 0.15, 0 }, 1.1 - i * 0.06, (i % 2 == 0) and "legno" or "corteccia", "Wood")
		x, y = nx, ny
	end
	local tx, ty = x, y
	for i = 0, 6 do
		local f = math.rad(i * 360 / 7 + 10)
		local cx, cz = math.cos(f), math.sin(f)
		local m = { tx + cx * 2.6, ty + 0.9, cz * 2.6 }
		bar(k, { tx, ty, 0 }, m, 0.15, 1.4, "verde", "Grass")
		bar(k, m, { tx + cx * 5, ty - 1.4, cz * 5 }, 0.15, 1.1, "verde", "Grass")
	end
	k:ball(0.8, { tx + 0.5, ty - 0.5, 0.3 }, "marrone")
	k:ball(0.8, { tx - 0.3, ty - 0.6, 0.4 }, "marrone")
	k:ball(0.8, { tx, ty - 0.5, -0.5 }, "marrone")
end

function TREE.birch(k)
	col(k, 12, 0.9, 0, 0, 0, "bianco", "Wood")
	local ys = { 1.5, 3.2, 4.6, 6.4, 8 }
	for i = 1, #ys do
		local a = i * 70
		k:box({ 0.5, 0.18, 0.2 }, { math.sin(math.rad(a)) * 0.42, ys[i], math.cos(math.rad(a)) * 0.42 }, { 0, a + 90, 0 }, "nero")
	end
	rod(k, { 0, 7, 0 }, { 1.4, 9, 0.3 }, 0.35, "bianco", "Wood")
	k:ball(4.6, { 0, 10, 0 }, "verde_chiaro", "Grass")
	k:ball(4.2, { 0.2, 13, 0.2 }, "verde_chiaro", "Grass")
	k:ball(3.6, { 1.4, 11.4, 0.8 }, "lime", "Grass")
	k:ball(3.6, { -1.2, 8.6, -0.6 }, "lime", "Grass")
	k:ball(3, { 0, 15.2, 0 }, "verde_chiaro", "Grass")
end

function TREE.willow(k)
	col(k, 7, 1.8, 0, 0, 0, "corteccia", "Wood")
	col(k, 0.8, 2.6, 0, 0, 0, "corteccia", "Wood")
	k:ball(8.5, { 0, 9.5, 0 }, "verde_chiaro", "Grass")
	k:ball(5, { 0, 12.6, 0 }, "verde_chiaro", "Grass")
	-- rami che pendono fino a terra
	for i = 0, 13 do
		local a = i * 360 / 14
		local ra = math.rad(a)
		local h = 5.2 + (i % 3) * 0.7
		local r = 4.1 - (i % 2) * 0.5
		k:box({ 0.8, h, 0.25 }, { math.sin(ra) * r, 9.2 - h / 2, math.cos(ra) * r }, { 0, a, 0 }, (i % 2 == 0) and "verde_chiaro" or "verde", "Grass")
	end
end

function TREE.sakura(k)
	col(k, 5, 1.3, 0, 0, 0, "marrone_scuro", "Wood")
	rod(k, { 0, 4.6, 0 }, { 3.4, 7.6, 0.4 }, 0.7, "marrone_scuro", "Wood")
	rod(k, { 0, 4.6, 0 }, { -3, 7.2, -1 }, 0.7, "marrone_scuro", "Wood")
	rod(k, { 0, 4.8, 0 }, { 0.4, 8, 3 }, 0.6, "marrone_scuro", "Wood")
	local bl = { { 0, 9.5, 0, 5.5 }, { 3.6, 8.6, 0.4, 4.6 }, { -3.3, 8.3, -1, 4.6 }, { 0.4, 8.6, 3.2, 4.2 }, { 0.8, 8.4, -3, 4.2 }, { -2.2, 10, 2, 3.8 }, { 2.2, 10.6, -1.4, 3.6 } }
	for i = 1, #bl do
		local b = bl[i]
		k:ball(b[4], { b[1], b[2], b[3] }, (i % 2 == 0) and "rosa" or "rosa_chiaro", "Grass")
	end
	for i = 0, 5 do
		local a = math.rad(i * 61)
		k:box({ 0.5, 0.08, 0.5 }, { math.sin(a) * (2.5 + i % 3), 0.04, math.cos(a) * (2.5 + i % 3) }, { 0, i * 30, 0 }, "rosa_chiaro")
	end
end

function TREE.dead(k)
	local c = "grigio_scuro"
	rod(k, { 0, 0, 0 }, { 0.4, 4, 0 }, 1.4, c, "Wood")
	rod(k, { 0.4, 3.8, 0 }, { -0.3, 7.5, 0.3 }, 1.1, c, "Wood")
	rod(k, { -0.3, 7.3, 0.3 }, { 0.3, 10.5, 0 }, 0.7, c, "Wood")
	rod(k, { 0.4, 3.5, 0 }, { 3.2, 6.2, 0.5 }, 0.6, c, "Wood")
	rod(k, { 3.2, 6.2, 0.5 }, { 4.2, 8.6, 0.2 }, 0.35, c, "Wood")
	rod(k, { 3.2, 6.2, 0.5 }, { 5, 6.6, 1 }, 0.3, c, "Wood")
	rod(k, { -0.2, 6.5, 0.2 }, { -3, 8.6, -0.8 }, 0.5, c, "Wood")
	rod(k, { -3, 8.6, -0.8 }, { -3.4, 10.4, -0.4 }, 0.3, c, "Wood")
	rod(k, { -3, 8.6, -0.8 }, { -4.6, 8.8, -1.8 }, 0.25, c, "Wood")
	rod(k, { 0.2, 9, 0.1 }, { 1.8, 11, -1 }, 0.3, c, "Wood")
	rod(k, { 0, 5.4, 0.2 }, { -0.6, 6.8, 2.6 }, 0.35, c, "Wood")
	rod(k, { 0, 0.3, 0 }, { 1.4, 0.1, 1.1 }, 0.5, c, "Wood")
	rod(k, { 0, 0.3, 0 }, { -1.3, 0.1, 0.8 }, 0.5, c, "Wood")
end

function TREE.christmas(k)
	blk(k, 2.4, 1.4, 2.4, 0, 0, 0, "rosso", "Fabric")
	col(k, 2, 1, 0, 1.4, 0, "corteccia", "Wood")
	local orn = { "rosso", "oro", "blu", "argento" }
	for i = 0, 3 do
		local a = 9 - 2 * i
		local y0 = 2.8 + i * 3.2
		local s = k:at({ 0, 0, 0 }, { 0, 45 * i, 0 })
		hip(s, a, a, 5, y0, "verde_scuro", "Grass")
		s:ball(0.8, { 0.6, y0 + 1, -a / 2 * 0.78 }, orn[i + 1], "Metal")
		s:ball(0.8, { a / 2 * 0.78, y0 + 1.4, 0.4 }, orn[(i + 1) % 4 + 1], "Metal")
		s:ball(0.8, { -a / 2 * 0.7, y0 + 1.2, -0.6 }, orn[(i + 2) % 4 + 1], "Metal")
	end
	star(k, 0, 18.2, 0, 1.3, 0.4, "oro", "Neon")
	k:light({ 0, 18, 0 }, "giallo", 12)
	blk(k, 1.6, 1.2, 1.6, -2.6, 0, -2.4, "blu")
	blk(k, 0.3, 1.25, 1.65, -2.6, 0, -2.4, "oro")
	blk(k, 1.2, 1, 1.2, 2.4, 0, -2.6, "verde")
	blk(k, 1.25, 1.05, 0.3, 2.4, 0, -2.6, "rosso")
end

function TREE.apple(k)
	col(k, 6, 1.4, 0, 0, 0, "corteccia", "Wood")
	rod(k, { 0, 4.5, 0 }, { 2, 6.5, 0 }, 0.6, "corteccia", "Wood")
	k:ball(9, { 0, 9, 0 }, "foglia", "Grass")
	k:ball(6, { 3, 8, 0.5 }, "foglia", "Grass")
	k:ball(6, { -2.8, 8.2, -0.5 }, "verde", "Grass")
	local dirs = { { 0, 0.2, -1 }, { 0.7, 0.5, -0.6 }, { -0.7, 0.1, -0.7 }, { 0.4, -0.5, -0.8 }, { -0.4, 0.7, -0.6 }, { 1, -0.1, -0.2 }, { -1, -0.3, 0.1 }, { 0.2, 1, -0.2 }, { 0.3, -0.2, 1 } }
	for i = 1, #dirs do
		local d = dirs[i]
		k:ball(0.8, onSphere(0, 9, 0, 4.45, d[1], d[2], d[3]), "rosso")
	end
	k:ball(0.8, { 1.5, 0.4, -2 }, "rosso")
	k:ball(0.8, { -2, 0.4, -1.2 }, "rosso")
end

function TREE.baobab(k)
	col(k, 9, 4.4, 0, 0, 0, "corteccia", "Wood")
	k:ball(5.2, { 0, 3.4, 0 }, "corteccia", "Wood")
	col(k, 1, 3.2, 0, 9, 0, "corteccia", "Wood")
	for i = 0, 5 do
		local a = math.rad(i * 60 + 15)
		local e = { math.sin(a) * 4, 12 + (i % 2) * 0.8, math.cos(a) * 4 }
		rod(k, { math.sin(a) * 0.8, 9.5, math.cos(a) * 0.8 }, e, 0.8, "corteccia", "Wood")
		k:cyl(1, 3.4, { e[1], e[2] + 0.4, e[3] }, nil, "foglia", "Grass")
	end
	k:cyl(1, 3, { 0, 11, 0 }, nil, "verde", "Grass")
end

function TREE.giant(k)
	col(k, 2, 5.2, 0, 0, 0, "ruggine", "Wood")
	col(k, 20, 3.4, 0, 0, 0, "ruggine", "Wood")
	k:ball(9, { 0, 18, 0 }, "verde_scuro", "Grass")
	k:ball(8, { 0, 22.5, 0 }, "verde_scuro", "Grass")
	k:ball(6.5, { 0, 26.8, 0 }, "foglia", "Grass")
	k:ball(5, { 0, 30.2, 0 }, "verde_scuro", "Grass")
	k:ball(3.4, { 0, 33.2, 0 }, "foglia", "Grass")
	rod(k, { 0, 12, 0 }, { 3, 14.5, 0.6 }, 0.6, "ruggine", "Wood")
	k:ball(3.4, { 3.2, 14.8, 0.6 }, "verde_scuro", "Grass")
	rod(k, { 0, 10, 0 }, { -2.6, 12, -1 }, 0.6, "ruggine", "Wood")
	k:ball(3, { -2.8, 12.4, -1 }, "foglia", "Grass")
end

function TREE.bonsai(k)
	blk(k, 6, 1.4, 4, 0, 0, 0, "rosso_scuro", "Slate")
	blk(k, 6.4, 0.3, 4.4, 0, 1.4, 0, "rosso_scuro", "Slate")
	blk(k, 5.6, 0.2, 3.6, 0, 1.6, 0, "terra", "Grass")
	rod(k, { 0.4, 1.6, 0 }, { 1.2, 3.2, 0 }, 0.9, "corteccia", "Wood")
	rod(k, { 1.2, 3.2, 0 }, { -0.6, 4.6, 0.2 }, 0.75, "corteccia", "Wood")
	rod(k, { -0.6, 4.6, 0.2 }, { 0.2, 5.8, 0 }, 0.6, "corteccia", "Wood")
	rod(k, { 1.2, 3.2, 0 }, { 2.6, 3.8, -0.2 }, 0.45, "corteccia", "Wood")
	rod(k, { -0.6, 4.6, 0.2 }, { -2.2, 4.8, 0.3 }, 0.4, "corteccia", "Wood")
	k:cyl(0.8, 2.6, { 2.7, 4.2, -0.2 }, nil, "verde_scuro", "Grass")
	k:cyl(0.8, 2.6, { -2.3, 5.2, 0.3 }, nil, "verde_scuro", "Grass")
	k:cyl(0.9, 3.2, { 0.2, 6.2, 0 }, nil, "verde_scuro", "Grass")
	k:ball(1.6, { 0.3, 6.8, 0 }, "foglia", "Grass")
	k:ball(1.2, { 2.6, 4.7, -0.2 }, "foglia", "Grass")
	k:ball(1.2, { -2.4, 5.7, 0.3 }, "foglia", "Grass")
	k:ball(0.6, { -2, 1.9, -1.2 }, "pietra")
end

function TREE.mushroom_tree(k)
	col(k, 9, 2.6, 0, 0, 0, "crema")
	k:cyl(0.4, 3.8, { 0, 6.6, 0 }, nil, "crema")
	k:cyl(0.3, 11.4, { 0, 8.9, 0 }, nil, "beige")
	local ds = { 12, 11.2, 9.6, 7, 3.6 }
	for i = 1, #ds do
		k:cyl(1, ds[i], { 0, 9.1 + i * 0.9, 0 }, nil, "rosso")
	end
	local sp = { { 4.6, 10.3, 0 }, { -3, 11.2, -2.2 }, { 0.6, 12.1, 2.4 }, { -1.4, 13.2, 0 }, { 2, 11.1, -3.6 }, { -4, 10.3, 2.6 }, { 1.6, 13, -0.8 } }
	for i = 1, #sp do
		k:ball(1.2, sp[i], "bianco")
	end
	k:ball(0.9, { 2, 0.4, -2 }, "rosso")
end

function TREE.candy_tree(k)
	for i = 0, 5 do
		col(k, 1.25, 1, 0, i * 1.25, 0, (i % 2 == 0) and "rosso" or "bianco")
	end
	k:cyl(0.6, 7, { 0, 11, 0 }, { 90, 0, 0 }, "fucsia")
	k:cyl(0.7, 5.2, { 0, 11, 0 }, { 90, 0, 0 }, "bianco")
	k:cyl(0.8, 3.4, { 0, 11, 0 }, { 90, 0, 0 }, "azzurro")
	k:cyl(0.9, 1.6, { 0, 11, 0 }, { 90, 0, 0 }, "bianco")
	rod(k, { 0, 6.5, 0 }, { 3.6, 8.6, 0.3 }, 0.5, "bianco")
	rod(k, { 0, 6.2, 0 }, { -3.4, 8, 0.3 }, 0.5, "bianco")
	k:cyl(0.5, 3, { 3.8, 8.8, 0.3 }, { 90, 0, 0 }, "giallo")
	k:cyl(0.6, 1.4, { 3.8, 8.8, 0.3 }, { 90, 0, 0 }, "arancione")
	k:cyl(0.5, 3, { -3.6, 8.2, 0.3 }, { 90, 0, 0 }, "verde_chiaro")
	k:cyl(0.6, 1.4, { -3.6, 8.2, 0.3 }, { 90, 0, 0 }, "lime")
	local gs = { { 2.6, 13.2, 1, "rosso" }, { -2.8, 12.6, 1, "viola" }, { 0, 14.6, 0.6, "arancione" }, { 3.6, 11.2, 1.2, "verde" }, { -3.4, 10.4, 1.2, "giallo" } }
	for i = 1, #gs do
		local g = gs[i]
		k:ball(1.3, { g[1], g[2], g[3] }, g[4], "Neon")
	end
	k:ball(1, { 1.6, 0.5, -1.5 }, "rosa", "Neon")
end

R.tree = pick(TREE, "oak")

-- ======================================================= BUILDING

local BUILDING = {}

function BUILDING.skyscraper(k)
	blk(k, 10.4, 2.6, 10.4, 0, 0, 0, "vetro", "Glass")
	blk(k, 10, 34, 10, 0, 0, 0, 1, "Concrete")
	for i = 0, 7 do
		blk(k, 10.3, 2, 10.3, 0, 3.6 + i * 3.8, 0, "azzurro", "Glass", 0.1)
	end
	blk(k, 7, 5, 7, 0, 34, 0, 1, "Concrete")
	blk(k, 7.3, 1.6, 7.3, 0, 35.6, 0, "azzurro", "Glass", 0.1)
	blk(k, 5, 1.2, 5, 0, 39, 0, 2, "Metal")
	col(k, 6, 0.4, 0, 40.2, 0, "argento", "Metal")
	k:ball(0.6, { 0, 46.3, 0 }, "neon_rosso", "Neon")
	blk(k, 2.6, 2.2, 0.3, 0, 0, -5.25, "grigio_scuro", "Metal")
	blk(k, 4.4, 0.3, 2, 0, 2.6, -5.8, 2, "Metal")
end

function BUILDING.apartment(k)
	blk(k, 14, 20, 10, 0, 0, 0, 1, "Brick")
	blk(k, 14.4, 0.8, 10.4, 0, 20, 0, 2, "Concrete")
	for f = 0, 3 do
		local y = 4.5 + f * 4
		for s = -1, 1, 2 do
			blk(k, 3.4, 0.3, 1.4, s * 3.5, y, -5.7, 2, "Concrete")
			blk(k, 3.4, 1, 0.12, s * 3.5, y + 0.3, -6.35, "grigio_scuro", "Metal")
			blk(k, 1.6, 2.4, 0.2, s * 3.5, y + 0.3, -5.05, "vetro", "Glass")
		end
		blk(k, 0.2, 1.8, 1.6, 7.05, y + 0.6, 1, "vetro", "Glass")
	end
	blk(k, 2.4, 2.8, 0.2, 0, 0, -5.05, "legno", "Wood")
	blk(k, 3.6, 0.3, 1.6, 0, 2.9, -5.6, 2, "Concrete")
	col(k, 2.4, 2.4, 3.5, 20.8, 2, "legno", "WoodPlanks")
	hip(k:at({ 3.5, 0, 2 }), 2.6, 2.6, 1, 23.2, "legno_scuro")
end

function BUILDING.office(k)
	blk(k, 12, 24, 12, 0, 0, 0, "azzurro", "Glass", 0.05)
	for i = -1, 1 do
		blk(k, 0.5, 24, 0.5, i * 3, 0, -6.05, 1, "Metal")
		blk(k, 0.5, 24, 0.5, 6.05, 0, i * 3, 1, "Metal")
		blk(k, 0.5, 24, 0.5, -6.05, 0, i * 3, 1, "Metal")
		blk(k, 0.5, 24, 0.5, i * 3, 0, 6.05, 1, "Metal")
	end
	for i = 1, 7 do
		blk(k, 12.3, 0.35, 12.3, 0, i * 3, 0, 1, "Metal")
	end
	blk(k, 12.6, 0.8, 12.6, 0, 24, 0, 1, "Metal")
	blk(k, 4, 2, 4, 2, 24.8, 2, "grigio", "Metal")
	col(k, 1.5, 2.4, -3, 24.8, -2, "grigio", "Metal")
	blk(k, 6, 0.4, 3, 0, 3.2, -7.4, 2, "Metal")
	blk(k, 3, 2.8, 0.2, 0, 0, -6.15, "grigio_scuro", "Glass")
end

function BUILDING.hotel(k)
	blk(k, 22, 4, 12, 0, 0, 0, 2, "Concrete")
	blk(k, 18, 22, 8, 0, 4, 1, 1, "Concrete")
	for f = 0, 6 do
		blk(k, 16, 1.4, 0.2, 0, 5.6 + f * 2.9, -3.05, "azzurro", "Glass", 0.1)
		blk(k, 0.2, 1.4, 6, 9.05, 5.6 + f * 2.9, 1, "azzurro", "Glass", 0.1)
	end
	blk(k, 18.6, 0.6, 8.6, 0, 26, 1, 2, "Concrete")
	-- insegna HOTEL
	blk(k, 0.4, 2, 0.4, -4, 26.6, 1, "grigio_scuro", "Metal")
	blk(k, 0.4, 2, 0.4, 4, 26.6, 1, "grigio_scuro", "Metal")
	blk(k, 11, 3, 0.6, 0, 28.4, 1, "rosso", "Neon")
	for i = 0, 4 do
		blk(k, 1.4, 2, 0.2, -4 + i * 2, 28.9, 0.6, "bianco", "Neon")
	end
	-- pensilina e porta girevole
	blk(k, 8, 0.4, 4, 0, 3.4, -8, 3, "Metal")
	col(k, 3.4, 0.3, -3.6, 0, -9.6, "oro", "Metal")
	col(k, 3.4, 0.3, 3.6, 0, -9.6, "oro", "Metal")
	col(k, 3, 2.6, 0, 0, -6.2, "vetro", "Glass")
	blk(k, 4, 0.06, 6, 0, 0, -10, "rosso", "Fabric")
	win(k, -7, 2, -6.05, 4, 2)
	win(k, 7, 2, -6.05, 4, 2)
end

function BUILDING.hospital(k)
	local W = "bianco"
	blk(k, 16, 15, 10, 0, 0, 0, W, "Concrete")
	blk(k, 8, 9, 10, -12, 0, 1, W, "Concrete")
	for f = 0, 3 do
		blk(k, 14, 1.6, 0.2, 0, 2 + f * 3.3, -5.05, "azzurro", "Glass", 0.1)
		if f < 2 then
			blk(k, 6.6, 1.6, 0.2, -12, 2 + f * 3.3, -4.05, "azzurro", "Glass", 0.1)
		end
	end
	-- croce rossa
	blk(k, 4.2, 1.3, 0.3, 0, 13.4, -5.1, "rosso", "Neon")
	blk(k, 1.3, 4.2, 0.3, 0, 11.95, -5.1, "rosso", "Neon")
	-- eliporto
	k:cyl(0.2, 8, { 0, 15.1, 0 }, nil, "grigio_scuro")
	k:box({ 0.6, 0.1, 3.4 }, { -1, 15.25, 0 }, nil, W)
	k:box({ 0.6, 0.1, 3.4 }, { 1, 15.25, 0 }, nil, W)
	k:box({ 1.4, 0.1, 0.6 }, { 0, 15.25, 0 }, nil, W)
	-- pronto soccorso
	blk(k, 8, 0.5, 4, 5, 3.4, -7, "rosso", "Metal")
	col(k, 3.4, 0.4, 8.6, 0, -8.6, W, "Metal")
	col(k, 3.4, 0.4, 1.4, 0, -8.6, W, "Metal")
	blk(k, 4, 3, 0.2, 5, 0, -5.1, "vetro", "Glass")
	blk(k, 2, 0.6, 0.3, 0, 9, -4.3, "rosso", "Neon")
end

function BUILDING.school(k)
	blk(k, 24, 8, 10, 0, 0, 0, 1, "Brick")
	blk(k, 24.4, 0.6, 10.4, 0, 8, 0, 2, "Concrete")
	blk(k, 7, 11, 11, 0, 0, -0.5, 1, "Brick")
	gable(k:at({ 0, 0, -0.5 }, { 0, 90, 0 }), 11.4, 7.6, 2.6, 11, 2, "Concrete")
	-- orologio
	k:cyl(0.3, 3, { 0, 9, -6.1 }, { 90, 0, 0 }, "bianco")
	k:box({ 0.2, 1.2, 0.1 }, { 0, 9.5, -6.3 }, nil, "nero")
	k:box({ 0.9, 0.2, 0.1 }, { 0.4, 9, -6.3 }, nil, "nero")
	-- campanile
	blk(k, 2.4, 2.4, 2.4, 0, 13.6, 0, 2, "Concrete")
	hip(k, 3, 3, 1.6, 16, 3, "Slate")
	k:ball(1, { 0, 14.6, -0.4 }, "oro", "Metal")
	blk(k, 2.6, 3.4, 0.2, 0, 0, -6.05, "legno", "Wood")
	blk(k, 5, 0.4, 1.4, 0, 0, -6.6, 2, "Concrete")
	for s = -1, 1, 2 do
		for i = 0, 2 do
			blk(k, 2, 2, 0.2, s * (5.8 + i * 2.6), 1.6, -5.05, "vetro", "Glass")
			blk(k, 2, 2, 0.2, s * (5.8 + i * 2.6), 5, -5.05, "vetro", "Glass")
		end
	end
	col(k, 10, 0.25, 9, 0, -9, "argento", "Metal")
	blk(k, 2.2, 1.4, 0.1, 10.1, 8.4, -9, "verde")
	blk(k, 0.75, 1.4, 0.12, 10.1, 8.4, -9, "bianco")
end

function BUILDING.factory(k)
	blk(k, 18, 7, 12, 0, 0, 1, 1, "Brick")
	for i = 0, 3 do
		local z = -5 + i * 3 + 1.5
		k:wedge({ 18, 2.6, 3 }, { 0, 8.3, z }, nil, 3, "Metal")
		blk(k, 17.6, 2.3, 0.2, 0, 7, z + 1.45, "vetro", "Glass")
	end
	for s = 0, 1 do
		local x = -5 + s * 4
		col(k, 18, 1.8, x, 0, 9, 1, "Brick")
		col(k, 1, 2.1, x, 15, 9, "rosso", "Brick")
		col(k, 0.6, 2.1, x, 17, 9, "bianco", "Brick")
		k:smoke({ x, 18.6, 9 }, 3, "fumo")
	end
	blk(k, 5, 4, 0.2, 3, 0, -5.05, "grigio", "Metal")
	for i = 1, 4 do
		blk(k, 5, 0.12, 0.25, 3, i * 0.9, -5.1, "grigio_scuro", "Metal")
	end
	blk(k, 6, 4, 4, -5, 0, -7, 2, "Concrete")
	win(k, -6, 2.4, -9.05, 2, 1.4)
	blk(k, 1.4, 2.6, 0.2, -3.5, 0, -9.05, "legno", "Wood")
	col(k, 6, 3, 11, 0, 4, "argento", "Metal")
	col(k, 6, 3, 11, 0, 0, "argento", "Metal")
end

function BUILDING.shop(k)
	blk(k, 12, 11, 9, 0, 0, 0, 1, "Brick")
	blk(k, 12.4, 0.6, 9.4, 0, 11, 0, 2, "Concrete")
	blk(k, 4.4, 3.4, 0.2, -3.4, 0.6, -4.55, "vetro", "Glass")
	blk(k, 2, 3.6, 0.2, 2, 0, -4.55, "vetro", "Glass")
	blk(k, 2.4, 3.8, 0.12, 2, 0, -4.52, 2, "Metal")
	blk(k, 2.6, 1.4, 0.2, 4.4, 2, -4.55, "vetro", "Glass")
	-- tendone a strisce
	for i = 0, 5 do
		k:box({ 2, 0.15, 2.4 }, { -5 + i * 2, 4.6, -5.5 }, { 25, 0, 0 }, (i % 2 == 0) and 3 or "bianco", "Fabric")
	end
	blk(k, 12, 0.5, 0.2, 0, 3.9, -6.6, 3, "Fabric")
	-- insegna
	blk(k, 9, 1.6, 0.4, 0, 6, -4.7, 2, "Wood")
	blk(k, 7, 0.8, 0.2, 0, 6.4, -4.95, 3, "Neon")
	win(k, -3, 8.6, -4.55, 1.6, 2)
	win(k, 3, 8.6, -4.55, 1.6, 2)
	blk(k, 0.8, 2.2, 0.15, -4.3, 7.5, -4.6, "verde_scuro", "Wood")
	blk(k, 0.8, 2.2, 0.15, 4.3, 7.5, -4.6, "verde_scuro", "Wood")
	-- cassette di frutta
	blk(k, 1.4, 0.8, 1, -3.4, 0, -5.6, "legno", "Wood")
	k:ball(0.7, { -3.7, 1, -5.6 }, "arancione")
	k:ball(0.7, { -3.1, 1, -5.6 }, "rosso")
end

local function classical(k, w, d, h, ncol, c)
	blk(k, w + 3, 0.6, d + 3, 0, 0, 0, c, "Concrete")
	blk(k, w + 1.6, 0.6, d + 1.6, 0, 0.6, 0, c, "Concrete")
	blk(k, w - 2, h, d - 3, 0, 1.2, 1, c, "Concrete")
	for i = 0, ncol - 1 do
		col(k, h, 1.1, -w / 2 + 0.8 + i * (w - 1.6) / (ncol - 1), 1.2, -d / 2 + 0.6, c, "Concrete")
	end
	blk(k, w, 1.2, d, 0, 1.2 + h, 0, c, "Concrete")
	gable(k:at({ 0, 0, 0 }, { 0, 90, 0 }), d, w, 2.6, 2.4 + h, c, "Concrete")
end

function BUILDING.bank(k)
	classical(k, 16, 11, 8, 6, 1)
	k:cyl(0.3, 1.8, { 0, 10.9, -5.55 }, { 90, 0, 0 }, "oro", "Metal")
	blk(k, 3, 5, 0.2, 0, 1.2, -4.1, "oro", "Metal")
	blk(k, 0.2, 5, 0.25, 0, 1.2, -4.15, "grigio_scuro", "Metal")
	blk(k, 14, 0.5, 0.2, 0, 8.4, -5.6, "grigio_scuro")
	blk(k, 1.4, 1.4, 1.4, -9.5, 0, -8, "grigio_scuro", "Metal")
	k:cyl(0.2, 0.9, { -9.5, 0.7, -8.75 }, { 90, 0, 0 }, "oro", "Metal")
end

function BUILDING.police_station(k)
	blk(k, 16, 9, 10, 0, 0, 0, 1, "Concrete")
	blk(k, 16.4, 0.6, 10.4, 0, 9, 0, 2, "Concrete")
	blk(k, 16.1, 1.6, 10.1, 0, 6.4, 0, "blu_scuro")
	blk(k, 9, 0.6, 0.2, 0, 6.9, -5.12, "bianco", "Neon")
	star(k, 0, 4.4, -5.15, 1.3, 0.3, "oro", "Metal")
	blk(k, 2.6, 3.2, 0.2, -4, 0, -5.05, "vetro", "Glass")
	for s = -1, 1, 2 do
		col(k, 3.4, 0.25, -4 + s * 2, 0, -5.8, "grigio_scuro", "Metal")
		k:box({ 0.8, 1, 0.8 }, { -4 + s * 2, 3.8, -5.8 }, nil, "neon_blu", "Neon")
	end
	k:light({ -4, 4, -6.5 }, "neon_blu", 10)
	blk(k, 5, 4, 0.2, 4.5, 0, -5.05, "grigio", "Metal")
	win(k, -4, 4.8, -5.05, 4, 1.2)
	-- antenna radio e bandiera
	rod(k, { 5, 9.6, 2 }, { 5, 16, 2 }, 0.3, "argento", "Metal")
	k:ball(0.5, { 5, 16, 2 }, "neon_rosso", "Neon")
	col(k, 7, 0.2, -7, 9.6, -3, "argento", "Metal")
	blk(k, 2, 1.2, 0.1, -6, 15.8, -3, "blu")
	blk(k, 5, 0.8, 1.2, 4.5, 4, -5.7, 2, "Metal")
end

function BUILDING.fire_station(k)
	blk(k, 18, 9, 10, 0, 0, 0, 1, "Brick")
	blk(k, 18.4, 0.6, 10.4, 0, 9, 0, 2, "Concrete")
	for i = -1, 1 do
		blk(k, 4.4, 5.6, 0.2, i * 5.4, 0, -5.05, "bianco")
		blk(k, 3.8, 5.2, 0.25, i * 5.4, 0, -5.08, "rosso", "Metal")
		blk(k, 3.6, 0.8, 0.3, i * 5.4, 3.6, -5.1, "vetro", "Glass")
	end
	blk(k, 14, 1.4, 0.3, 0, 6.6, -5.1, "rosso")
	blk(k, 11, 0.6, 0.2, 0, 6.9, -5.3, "bianco", "Neon")
	-- torre per asciugare le manichette
	blk(k, 4, 17, 4, 10.5, 0, 2, 1, "Brick")
	hip(k:at({ 10.5, 0, 2 }), 4.8, 4.8, 2.4, 17, 3, "Slate")
	win(k, 10.5, 14, -0.05, 1.2, 2)
	-- campana
	k:ball(1.4, { -7, 10.4, -3 }, "oro", "Metal")
	blk(k, 2, 0.3, 0.3, -7, 11.2, -3, "grigio_scuro", "Metal")
	blk(k, 0.3, 1.4, 0.3, -7.85, 9.6, -3, "grigio_scuro", "Metal")
	blk(k, 0.3, 1.4, 0.3, -6.15, 9.6, -3, "grigio_scuro", "Metal")
end

function BUILDING.mall(k)
	blk(k, 26, 8, 16, 0, 0, 0, 1, "Concrete")
	blk(k, 26.4, 0.6, 16.4, 0, 8, 0, 2, "Concrete")
	col(k, 1.2, 9, 0, 8.6, 0, 2, "Concrete")
	k:ball(8.6, { 0, 9.6, 0 }, "azzurro", "Glass", 0.2)
	blk(k, 8, 6, 2, 0, 0, -8.6, "vetro", "Glass")
	blk(k, 9, 0.6, 3, 0, 6, -8.6, 3, "Metal")
	blk(k, 6, 1.2, 0.3, 0, 6.8, -10.1, 2, "Neon")
	local logo = { "rosso", "giallo", "verde", "azzurro" }
	for i = 1, 4 do
		local x = -12 + (i - 1) * 3 + ((i > 2) and 12 or 0)
		blk(k, 2.4, 1.4, 0.3, x, 5.6, -8.1, logo[i], "Neon")
		blk(k, 2.4, 3.2, 0.2, x, 0, -8.05, "vetro", "Glass")
	end
	blk(k, 3, 1.6, 3, 8, 8.6, 4, "grigio", "Metal")
	blk(k, 2, 1, 2, -8, 8.6, 3, "grigio", "Metal")
	blk(k, 0.2, 6, 4, 13.05, 0, 0, "vetro", "Glass")
end

function BUILDING.stadium(k)
	k:box({ 15, 0.2, 22 }, { 0, 0.1, 0 }, nil, "erba", "Grass")
	k:box({ 15, 0.05, 0.25 }, { 0, 0.22, 0 }, nil, "bianco")
	k:cyl(0.05, 4, { 0, 0.22, 0 }, nil, "bianco")
	k:cyl(0.06, 3.4, { 0, 0.23, 0 }, nil, "erba", "Grass")
	for i = 0, 11 do
		local a = i * 30
		local s = k:at({ 0, 0, 0 }, { 0, a, 0 })
		local sc = 1 + 0.35 * math.abs(math.cos(math.rad(a)))
		s:box({ 7.6 * sc, 0.8, 8 }, { 0, 3, 11 * sc + 2.5 }, { -26, 0, 0 }, (i % 2 == 0) and 1 or 3, "Concrete")
		s:box({ 7.6 * sc + 0.4, 7.2, 0.8 }, { 0, 3.6, 11 * sc + 6.4 }, nil, 2, "Concrete")
	end
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			col(k, 13, 0.5, sx * 13, 0, sz * 17, "grigio", "Metal")
			k:box({ 2.6, 1.4, 0.4 }, { sx * 13, 13.6, sz * 17 }, { 0, sx * sz * 35, 0 }, "luce", "Neon")
		end
	end
end

function BUILDING.museum(k)
	-- piramide di vetro davanti a un palazzo classico
	hip(k, 14, 14, 9, 0, "azzurro", "Glass", 0.3)
	for i = 0, 3 do
		local s = k:at({ 0, 0, 0 }, { 0, 90 * i, 0 })
		bar(s, { -7, 0, -7 }, { 0, 9, 0 }, 0.25, 0.25, "grigio_scuro", "Metal")
	end
	hip(k:at({ -11, 0, -4 }), 4, 4, 2.6, 0, "azzurro", "Glass", 0.3)
	hip(k:at({ 11, 0, -4 }), 4, 4, 2.6, 0, "azzurro", "Glass", 0.3)
	blk(k, 30, 9, 6, 0, 0, 13, 1, "Concrete")
	blk(k, 30.4, 1, 6.4, 0, 9, 13, 2, "Concrete")
	hip(k:at({ 0, 0, 13 }), 30, 6.4, 2, 10, 3, "Slate")
	for i = 0, 5 do
		win(k, -12.5 + i * 5, 4.5, 9.95, 1.6, 3.4)
	end
	blk(k, 5, 0.3, 9, -9, 0, 3, "acqua", "Glass")
	blk(k, 5, 0.3, 9, 9, 0, 3, "acqua", "Glass")
end

function BUILDING.cinema(k)
	blk(k, 14, 11, 12, 0, 0, 2, 1, "Concrete")
	blk(k, 14.4, 0.6, 12.4, 0, 11, 2, 2, "Concrete")
	-- pensilina con le lampadine
	blk(k, 12, 2, 3.4, 0, 3.8, -5.6, "nero")
	blk(k, 12.1, 0.25, 3.5, 0, 3.8, -5.6, "neon_giallo", "Neon")
	blk(k, 12.1, 0.25, 3.5, 0, 5.6, -5.6, "neon_giallo", "Neon")
	blk(k, 10, 1, 0.2, 0, 4.3, -7.35, "bianco", "Neon")
	-- insegna verticale
	blk(k, 1.2, 9, 2.6, -5.4, 5, -5.2, 3, "Metal")
	blk(k, 1.3, 9.1, 0.2, -5.4, 5, -6.5, "neon_rosa", "Neon")
	blk(k, 1.3, 9.1, 0.2, -5.4, 5, -3.9, "neon_rosa", "Neon")
	k:light({ 0, 4, -8 }, "neon_giallo", 12)
	blk(k, 5, 3.4, 0.2, 0, 0, -4.05, "vetro", "Glass")
	blk(k, 2, 3, 0.2, -5, 0.4, -4.05, "viola", "Neon")
	blk(k, 2, 3, 0.2, 5, 0.4, -4.05, "azzurro", "Neon")
	blk(k, 3, 0.06, 5, 0, 0, -6.5, "rosso", "Fabric")
	-- bobina di pellicola sul tetto
	k:cyl(0.6, 5, { 2, 14.6, 4 }, { 90, 0, 0 }, "grigio_scuro", "Metal")
	k:cyl(0.7, 1, { 2, 14.6, 4 }, { 90, 0, 0 }, "argento", "Metal")
	for i = 0, 3 do
		local a = math.rad(45 + i * 90)
		k:cyl(0.7, 1.1, { 2 + math.cos(a) * 1.4, 14.6 + math.sin(a) * 1.4, 4 }, { 90, 0, 0 }, "nero")
	end
	blk(k, 0.6, 2.2, 0.6, 2, 11.6, 4, "grigio_scuro", "Metal")
end

function BUILDING.supermarket(k)
	blk(k, 26, 7, 16, 0, 0, 0, 1, "Concrete")
	blk(k, 26.4, 2, 0.6, 0, 6.6, -8.1, 3)
	blk(k, 14, 1.2, 0.2, 0, 7, -8.45, "bianco", "Neon")
	blk(k, 20, 3.6, 0.2, -2, 0, -8.05, "vetro", "Glass")
	blk(k, 3, 3, 0.25, 0, 0, -8.15, "grigio_scuro", "Glass")
	blk(k, 26, 0.4, 3, 0, 4.2, -9.4, 2, "Metal")
	for i = 0, 3 do
		col(k, 4.2, 0.3, -12 + i * 8, 0, -10.6, 2, "Metal")
	end
	-- carrelli della spesa
	for i = 0, 1 do
		local c = k:at({ 7 + i * 1.6, 0, -12 }, { 0, 20, 0 })
		blk(c, 1.2, 0.9, 1.6, 0, 0.7, 0, "argento", "Metal", 0.3)
		c:box({ 1.2, 0.1, 0.1 }, { 0, 1.8, 1 }, nil, "rosso")
		c:ball(0.35, { -0.45, 0.18, -0.6 }, "gomma")
		c:ball(0.35, { 0.45, 0.18, 0.6 }, "gomma")
	end
	blk(k, 4, 2, 4, 6, 7, 3, "grigio", "Metal")
end

R.building = pick(BUILDING, "skyscraper")

-- ======================================================= TOWER

local TOWER = {}

function TOWER.tower(k)
	col(k, 1.6, 8.4, 0, 0, 0, 2, "Slate")
	col(k, 22, 7, 0, 0, 0, 1, "Slate")
	col(k, 0.8, 8.2, 0, 22, 0, 2, "Slate")
	ring(k, 8, 3.6, 23.8, { 1.6, 2, 0.9 }, 1, "Slate")
	for i = 0, 2 do
		local a = math.rad(i * 130 + 200)
		k:box({ 0.4, 2, 0.4 }, { math.sin(a) * 3.45, 8 + i * 5, math.cos(a) * 3.45 }, { 0, math.deg(a), 0 }, "nero")
	end
	blk(k, 2, 3.4, 0.6, 0, 0, -3.3, "legno", "Wood")
	k:cyl(0.6, 2, { 0, 3.4, -3.3 }, { 90, 0, 0 }, "legno", "Wood")
	col(k, 4, 0.2, 0, 23, 0, "legno", "Wood")
	blk(k, 1.8, 1.2, 0.08, 0.9, 26.2, 0, 3, "Fabric")
end

function TOWER.lighthouse(k)
	k:ball(4, { -2.5, 0.6, 2 }, "pietra", "Slate")
	k:ball(3, { 2.8, 0.4, 1.5 }, "pietra", "Slate")
	col(k, 1.5, 8, 0, 0, 0, "pietra", "Slate")
	for i = 0, 5 do
		col(k, 3.4, 6.2 - i * 0.4, 0, 1.5 + i * 3.4, 0, (i % 2 == 0) and "rosso" or "bianco", "Concrete")
	end
	local top = 1.5 + 6 * 3.4
	col(k, 0.5, 5.6, 0, top, 0, "grigio_scuro", "Metal")
	col(k, 0.9, 5.4, 0, top + 0.5, 0, "grigio_scuro", "Metal", 0.6)
	col(k, 2.6, 3.4, 0, top + 0.5, 0, "vetro", "Glass")
	k:ball(1.8, { 0, top + 1.8, 0 }, "neon_giallo", "Neon")
	k:light({ 0, top + 1.8, 0 }, "luce", 40, 3)
	cone(k, 4, 2, top + 3.1, 3, "rosso", "Metal")
	k:ball(0.6, { 0, top + 5.2, 0 }, "grigio_scuro", "Metal")
	blk(k, 1.6, 2.8, 0.2, 0, 1.5, -3.05, "legno", "Wood")
	k:box({ 0.8, 1.2, 0.2 }, { 0, 12, -2.4 }, nil, "vetro", "Glass")
end

function TOWER.eiffel(k)
	local function low(sx, sz, y)
		local h = 6.5 - 4.3 * (y / 12)
		return { sx * h, y, sz * h }
	end
	local function mid(sx, sz, y)
		local h = 2.2 - 1.2 * ((y - 12) / 10)
		return { sx * h, y, sz * h }
	end
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			bar(k, low(sx, sz, 0), low(sx, sz, 12), 1.1, 1.1, 1, "Metal")
			bar(k, mid(sx, sz, 12.6), mid(sx, sz, 22), 0.6, 0.6, 1, "Metal")
		end
	end
	for f = 0, 3 do
		local s = k:at({ 0, 0, 0 }, { 0, 90 * f, 0 })
		bar(s, low(-1, -1, 4.6), low(1, -1, 4.6), 0.5, 0.5, 1, "Metal")
		bar(s, low(-1, -1, 5), low(1, -1, 11.4), 0.3, 0.3, 1, "Metal")
		bar(s, low(1, -1, 5), low(-1, -1, 11.4), 0.3, 0.3, 1, "Metal")
		bar(s, mid(-1, -1, 13), mid(1, -1, 21.5), 0.22, 0.22, 1, "Metal")
		bar(s, mid(1, -1, 13), mid(-1, -1, 21.5), 0.22, 0.22, 1, "Metal")
	end
	blk(k, 6.6, 0.8, 6.6, 0, 12, 0, 2, "Metal")
	blk(k, 2.6, 0.6, 2.6, 0, 22, 0, 2, "Metal")
	for i = 0, 3 do
		local s = k:at({ 0, 0, 0 }, { 0, 90 * i, 0 })
		bar(s, { -0.8, 22.5, -0.8 }, { -0.2, 31, -0.2 }, 0.35, 0.35, 1, "Metal")
	end
	blk(k, 1.2, 1, 1.2, 0, 30, 0, 2, "Metal")
	col(k, 3, 0.25, 0, 31, 0, "argento", "Metal")
	k:light({ 0, 33, 0 }, "luce", 20)
end

function TOWER.clocktower(k)
	blk(k, 7.4, 2, 7.4, 0, 0, 0, 2, "Slate")
	blk(k, 6, 17, 6, 0, 2, 0, 1, "Brick")
	blk(k, 7, 5.4, 7, 0, 19, 0, 2, "Slate")
	for i = 0, 3 do
		local s = k:at({ 0, 0, 0 }, { 0, 90 * i, 0 })
		s:cyl(0.3, 4.4, { 0, 21.7, -3.55 }, { 90, 0, 0 }, "crema", "Neon")
		s:box({ 0.25, 1.7, 0.12 }, { 0, 22.4, -3.75 }, nil, "nero")
		s:box({ 1.3, 0.25, 0.12 }, { 0.5, 21.7, -3.75 }, nil, "nero")
		s:box({ 1.2, 2, 0.2 }, { 0, 25.6, -2.75 }, nil, "nero")
		s:box({ 0.6, 3, 0.15 }, { 0, 10, -3.05 }, nil, "vetro", "Glass")
	end
	blk(k, 5.6, 2.8, 5.6, 0, 24.4, 0, 2, "Slate")
	hip(k, 6.4, 6.4, 7, 27.2, 3, "Slate")
	col(k, 2, 0.25, 0, 34, 0, "oro", "Metal")
	blk(k, 2, 3.2, 0.2, 0, 2, -3.05, "legno", "Wood")
end

function TOWER.watchtower(k)
	local W = "legno"
	local function leg(sx, sz, y)
		local h = 3.2 - 0.9 * (y / 11)
		return { sx * h, y, sz * h }
	end
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			bar(k, leg(sx, sz, 0), leg(sx, sz, 11), 0.6, 0.6, W, "Wood")
			bar(k, leg(sx, sz, 11), { sx * 2.3, 14.2, sz * 2.3 }, 0.35, 0.35, W, "Wood")
		end
	end
	for f = 0, 3 do
		local s = k:at({ 0, 0, 0 }, { 0, 90 * f, 0 })
		bar(s, leg(-1, -1, 1), leg(1, -1, 9.6), 0.3, 0.3, W, "Wood")
		bar(s, leg(1, -1, 1), leg(-1, -1, 9.6), 0.3, 0.3, W, "Wood")
		s:box({ 4.8, 1.2, 0.2 }, { 0, 11.9, -2.35 }, nil, "legno_scuro", "WoodPlanks")
	end
	blk(k, 5.6, 0.4, 5.6, 0, 11, 0, "legno_scuro", "WoodPlanks")
	hip(k, 6.2, 6.2, 2.4, 14.2, 3, "Wood")
	-- scala a pioli davanti
	bar(k, { -0.6, 0, -4.6 }, { -0.6, 11, -2.8 }, 0.2, 0.2, W, "Wood")
	bar(k, { 0.6, 0, -4.6 }, { 0.6, 11, -2.8 }, 0.2, 0.2, W, "Wood")
	for i = 1, 6 do
		local t = i / 7
		k:box({ 1.2, 0.15, 0.15 }, { 0, 11 * t, -4.6 + 1.8 * t }, nil, W, "Wood")
	end
	k:box({ 0.8, 0.8, 1.2 }, { 1.6, 13.2, -1.6 }, { 0, 30, 0 }, "grigio_scuro", "Metal")
	k:light({ 1.6, 13.2, -2.4 }, "luce", 20)
end

function TOWER.wizard_tower(k)
	col(k, 1, 7.6, 0, 0, 0, "pietra_scura", "Slate")
	col(k, 7, 6.4, 0, 1, 0, 1, "Slate")
	local a = k:at({ 0, 8, 0 }, { 0, 0, 4 })
	col(a, 6.5, 5.6, 0, 0, 0, 1, "Slate")
	a:box({ 0.8, 1.6, 0.3 }, { 0, 3.4, -2.75 }, nil, "neon_viola", "Neon")
	local b = a:at({ 0, 6.5, 0 }, { 0, 0, -7 })
	col(b, 0.6, 7.2, 0, 0, 0, 2, "Slate")
	col(b, 5, 4.8, 0, 0.6, 0, 1, "Slate")
	b:box({ 0.9, 1.6, 0.3 }, { 0, 2.6, -2.35 }, nil, "neon_viola", "Neon")
	b:box({ 0.9, 1.6, 0.3 }, { 2.35, 2.6, 0 }, nil, "neon_viola", "Neon")
	local c = b:at({ 0, 5.6, 0 }, { 0, 0, 6 })
	cone(c, 7.2, 4, 0, 4, "viola", "Fabric")
	local d = c:at({ 0, 4, 0 }, { 0, 0, -12 })
	cone(d, 3.6, 3.4, 0, 3, "viola", "Fabric")
	star(d, 0, 4.2, 0, 0.9, 0.3, "oro", "Neon")
	d:sparkles({ 0, 4.2, 0 }, "magia")
	blk(k, 1.8, 3, 0.3, 0, 1, -3.2, "legno_scuro", "Wood")
	k:ball(1.2, { 4, 0.6, -2 }, "magia", "Neon")
	k:light({ 0, 10, -3 }, "magia", 14)
end

function TOWER.water_tower(k)
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			bar(k, { sx * 3.6, 0, sz * 3.6 }, { sx * 2.6, 12, sz * 2.6 }, 0.6, 0.6, "grigio", "Metal")
		end
	end
	for f = 0, 3 do
		local s = k:at({ 0, 0, 0 }, { 0, 90 * f, 0 })
		bar(s, { -3.5, 1, -3.5 }, { 2.8, 10.5, -2.8 }, 0.2, 0.2, "grigio", "Metal")
		bar(s, { 3.5, 1, -3.5 }, { -2.8, 10.5, -2.8 }, 0.2, 0.2, "grigio", "Metal")
	end
	cone(k, 5, 1.4, 11, 2, 1, "Metal")
	col(k, 5.6, 8, 0, 12.2, 0, 1, "Metal")
	k:cyl(0.3, 8.8, { 0, 13, 0 }, nil, 2, "Metal", 0.3)
	k:cyl(0.3, 8.1, { 0, 16, 0 }, nil, 2, "Metal")
	cone(k, 8.4, 2.4, 17.8, 3, 2, "Metal")
	k:ball(0.7, { 0, 20.4, 0 }, 2, "Metal")
	bar(k, { 0, 0, -4 }, { 0, 12.8, -4.4 }, 0.15, 0.9, "grigio_scuro", "Metal")
end

function TOWER.radio_tower(k)
	local function leg(i, y)
		local a = math.rad(i * 120)
		local r = 3 - 2.6 * (y / 32)
		return { math.sin(a) * r, y, math.cos(a) * r }
	end
	for i = 0, 2 do
		for j = 0, 3 do
			bar(k, leg(i, j * 8), leg(i, j * 8 + 8), 0.4, 0.4, (j % 2 == 0) and "rosso" or "bianco", "Metal")
		end
		for j = 0, 4 do
			local y0 = j * 6.2
			bar(k, leg(i, y0), leg((i + 1) % 3, y0 + 6.2), 0.15, 0.15, "argento", "Metal")
		end
	end
	k:cyl(0.6, 2.4, { 1.2, 22, -0.6 }, { 90, 30, 0 }, "bianco", "Metal")
	k:cyl(0.6, 2, { -1, 17, 0.4 }, { 90, -60, 0 }, "bianco", "Metal")
	col(k, 4, 0.2, 0, 32, 0, "argento", "Metal")
	k:ball(0.6, { 0, 36, 0 }, "neon_rosso", "Neon")
	k:ball(0.4, { 0, 24, 0 }, "neon_rosso", "Neon")
	blk(k, 3, 2.4, 3, 4, 0, 3, "grigio_chiaro", "Concrete")
	k:light({ 0, 36, 0 }, "neon_rosso", 12)
end

function TOWER.leaning(k)
	local t = k:at({ 0, 0, 0 }, { 0, 0, -5 })
	for i = 0, 6 do
		local d = 6
		local h = 3.4
		if i == 6 then
			d = 4.4
			h = 3
		end
		col(t, h, d, 0, 0.6 + i * 3.8, 0, 1, "Marble")
		col(t, 0.4, d + 0.8, 0, 0.6 + i * 3.8 + h, 0, 2, "Marble")
		if i > 0 and i < 6 then
			ring(t, 8, d / 2 + 0.02, 0.6 + i * 3.8 + 1.7, { 0.9, 2.2, 0.1 }, "grigio_scuro", nil, nil, 22.5)
		end
	end
	col(t, 0.6, 7, 0, 0, 0, 2, "Marble")
	col(t, 1, 3.4, 0, 0.6 + 6 * 3.8 + 3.4, 0, 1, "Marble")
	blk(t, 1.6, 2.6, 0.3, 0, 0.6, -3.05, "nero")
end

function TOWER.windmill(k)
	col(k, 1, 8, 0, 0, 0, "pietra", "Slate")
	cone(k, 7.4, 13, 1, 4, 1, "WoodPlanks")
	k:ball(4.6, { 0, 14.4, 0 }, 3, "Wood")
	col(k, 0.5, 7.4, 0, 6, 0, "legno_scuro", "WoodPlanks")
	blk(k, 1.6, 2.8, 0.3, 0, 1, -3.6, "legno_scuro", "Wood")
	win(k, 0, 9, -2.2, 1, 1.2, false, "bianco")
	k:cyl(2, 0.8, { 0, 14.4, -2.4 }, { 90, 0, 0 }, "legno_scuro", "Wood")
	for i = 0, 3 do
		local b = k:at({ 0, 14.4, -3.4 }, { 0, 0, 45 + i * 90 })
		b:box({ 0.4, 8, 0.3 }, { 0, 4, 0 }, nil, "legno", "Wood")
		b:box({ 1.8, 6, 0.15 }, { 1.1, 4.8, 0.1 }, nil, "bianco", "Fabric")
	end
end

function TOWER.minaret(k)
	blk(k, 4.4, 3, 4.4, 0, 0, 0, 1, "Marble")
	col(k, 16, 3, 0, 3, 0, 1, "Marble")
	for i = 0, 1 do
		local y = 11 + i * 7.5
		cone(k:at({ 0, 0, 0 }, { 180, 0, 0 }), 3, 1, -y, 2, 2, "Marble")
		col(k, 0.4, 4.6, 0, y, 0, 2, "Marble")
		col(k, 0.8, 4.4, 0, y + 0.4, 0, 2, "Marble", 0.5)
	end
	col(k, 4, 2.4, 0, 19, 0, 1, "Marble")
	k:ball(3, { 0, 23.4, 0 }, 3, "Metal")
	cone(k, 1.4, 2, 24.6, 3, 3, "Metal")
	col(k, 1.6, 0.15, 0, 26.6, 0, "oro", "Metal")
	k:ball(0.4, { 0, 28.3, 0 }, "oro", "Metal")
	blk(k, 1.4, 2.4, 0.2, 0, 0, -2.25, "legno_scuro", "Wood")
end

R.tower = pick(TOWER, "tower")

-- ======================================================= CASTLE

local CASTLE = {}

function CASTLE.castle(k)
	local S = 9
	-- mura con la porta davanti
	blk(k, 6.4, 7, 1.6, -5.8, 0, -S, 1, "Slate")
	blk(k, 6.4, 7, 1.6, 5.8, 0, -S, 1, "Slate")
	blk(k, 5.2, 2.6, 1.6, 0, 4.4, -S, 1, "Slate")
	blk(k, 18, 7, 1.6, 0, 0, S, 1, "Slate")
	blk(k, 1.6, 7, 18, -S, 0, 0, 1, "Slate")
	blk(k, 1.6, 7, 18, S, 0, 0, 1, "Slate")
	blk(k, 4.4, 4.4, 0.3, 0, 0, -S - 0.7, "nero")
	for i = -2, 2 do
		blk(k, 0.2, 4.2, 0.2, i * 0.9, 0.2, -S - 0.9, "ferro", "Metal")
	end
	blk(k, 4.2, 0.25, 4, 0, 0, -S - 2.8, "legno", "WoodPlanks")
	-- merli
	for i = 0, 3 do
		local x = -6 + i * 4
		blk(k, 1.4, 1.2, 1.6, x, 7, S, 1, "Slate")
		blk(k, 1.6, 1.2, 1.4, -S, 7, x, 1, "Slate")
		blk(k, 1.6, 1.2, 1.4, S, 7, x, 1, "Slate")
		if i == 0 or i == 3 then
			blk(k, 1.4, 1.2, 1.6, x, 7, -S, 1, "Slate")
		end
	end
	-- torri d'angolo
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			col(k, 10, 4.4, sx * S, 0, sz * S, 1, "Slate")
			cone(k, 5.4, 4.5, 10, 3, 3, "Slate", nil, sx * S, sz * S)
		end
	end
	-- mastio con bandiera
	blk(k, 6, 13, 6, 0, 0, 1.5, 2, "Slate")
	ring(k, 4, 2.4, 13.6, { 1.4, 1.2, 1.4 }, 2, "Slate", nil, 45)
	win(k, 0, 9, -1.55, 1, 1.8, false, "nero")
	col(k, 4, 0.2, 0, 13, 1.5, "legno", "Wood")
	blk(k, 2.2, 1.4, 0.1, 1.1, 16.2, 1.5, 3, "Fabric")
end

function CASTLE.fort(k)
	local S = 8
	for f = 0, 3 do
		local s = k:at({ 0, 0, 0 }, { 0, 90 * f, 0 })
		for i = 0, 7 do
			local x = -S + 1 + i * 2
			if not (f == 0 and (i == 3 or i == 4)) then
				col(s, 6 + (i % 3) * 0.5, 1.1, x, 0, -S, (i % 2 == 0) and "legno" or "legno_chiaro", "Wood")
			end
		end
		s:box({ 2 * S, 0.4, 0.2 }, { 0, 4.6, -S + 0.6 }, nil, "legno_scuro", "Wood")
	end
	-- portone aperto
	k:box({ 2, 5.2, 0.3 }, { -2.4, 2.6, -S - 0.9 }, { 0, -60, 0 }, "legno_scuro", "WoodPlanks")
	k:box({ 2, 5.2, 0.3 }, { 2.4, 2.6, -S - 0.9 }, { 0, 60, 0 }, "legno_scuro", "WoodPlanks")
	-- torrette di guardia agli angoli davanti
	for sx = -1, 1, 2 do
		blk(k, 3.4, 9, 3.4, sx * S, 0, -S, "legno", "WoodPlanks")
		blk(k, 3.6, 0.3, 0.3, sx * S, 8, -S - 1.8, "legno_scuro", "Wood")
		hip(k:at({ sx * S, 0, -S }), 4.4, 4.4, 2.4, 9, 3, "Wood")
	end
	blk(k, 5, 3.4, 4, 3, 0, 3, "legno_chiaro", "WoodPlanks")
	gable(k:at({ 3, 0, 3 }), 5.6, 4.8, 1.8, 3.4, 3, "Wood")
	col(k, 11, 0.25, -3, 0, 2, "argento", "Metal")
	blk(k, 2.4, 1.5, 0.1, -1.7, 10, 2, "blu")
	blk(k, 0.8, 0.6, 0.12, -2.5, 10.4, 2, "bianco")
end

function CASTLE.palace(k)
	blk(k, 24, 1.4, 24, 0, 0, 0, 2, "Marble")
	blk(k, 13, 9, 13, 0, 1.4, 0, 1, "Marble")
	-- grande arco (iwan) sul davanti
	blk(k, 5, 7.6, 0.4, 0, 1.4, -6.6, 2, "Marble")
	blk(k, 3.6, 5, 0.3, 0, 1.4, -6.8, "nero")
	k:cyl(0.3, 3.6, { 0, 6.4, -6.8 }, { 90, 0, 0 }, "nero")
	-- cupola a cipolla
	col(k, 2, 7, 0, 10.4, 0, 1, "Marble")
	k:ball(9, { 0, 15.4, 0 }, 1, "Marble")
	cone(k, 3.6, 3, 18.8, 3, 1, "Marble")
	col(k, 2, 0.2, 0, 21.6, 0, "oro", "Metal")
	k:ball(0.5, { 0, 23.6, 0 }, "oro", "Metal")
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			col(k, 1.2, 2.4, sx * 4.8, 10.4, sz * 4.8, 1, "Marble")
			k:ball(2.6, { sx * 4.8, 12.2, sz * 4.8 }, 1, "Marble")
			-- minareti
			col(k, 15, 1.6, sx * 10.8, 1.4, sz * 10.8, 1, "Marble")
			col(k, 0.5, 2.4, sx * 10.8, 7, sz * 10.8, 2, "Marble")
			col(k, 0.5, 2.4, sx * 10.8, 12, sz * 10.8, 2, "Marble")
			k:ball(1.8, { sx * 10.8, 16.8, sz * 10.8 }, 1, "Marble")
		end
	end
	blk(k, 2.6, 0.2, 9, 0, 0, -16.5, "acqua", "Glass")
end

function CASTLE.temple(k)
	blk(k, 17, 0.6, 25, 0, 0, 0, 1, "Marble")
	blk(k, 15.6, 0.6, 23.6, 0, 0.6, 0, 1, "Marble")
	for i = 0, 5 do
		local x = -6.2 + i * 2.48
		col(k, 7.4, 1.1, x, 1.2, -10.8, 1, "Marble")
		col(k, 7.4, 1.1, x, 1.2, 10.8, 1, "Marble")
	end
	for i = 1, 4 do
		local z = -10.8 + i * 4.32
		col(k, 7.4, 1.1, -6.2, 1.2, z, 1, "Marble")
		col(k, 7.4, 1.1, 6.2, 1.2, z, 1, "Marble")
	end
	blk(k, 9, 7.4, 15, 0, 1.2, 0, 2, "Marble")
	blk(k, 15, 1.3, 23.4, 0, 8.6, 0, 1, "Marble")
	gable(k:at({ 0, 0, 0 }, { 0, 90, 0 }), 23.8, 15.4, 3.2, 9.9, 1, "Marble")
	blk(k, 2.4, 4, 0.2, 0, 1.2, -7.55, "oro", "Metal")
end

function CASTLE.church(k)
	blk(k, 9, 8, 16, 0, 0, 3, 1, "Concrete")
	gable(k:at({ 0, 0, 3 }, { 0, 90, 0 }), 16.6, 10, 5, 8, 3, "Slate")
	blk(k, 5, 14, 5, 0, 0, -7.5, 1, "Concrete")
	hip(k:at({ 0, 0, -7.5 }), 5.4, 5.4, 9, 14, 3, "Slate")
	blk(k, 0.4, 3.4, 0.4, 0, 23, -7.5, "oro", "Metal")
	blk(k, 2, 0.4, 0.4, 0, 25, -7.5, "oro", "Metal")
	k:cyl(0.2, 2.6, { 0, 10, -10.05 }, { 90, 0, 0 }, "viola", "Glass", 0.1)
	k:box({ 1.2, 1.4, 0.3 }, { 0, 12.4, -10.05 }, nil, "nero")
	blk(k, 2.2, 3.4, 0.2, 0, 0, -10.05, "legno", "Wood")
	k:cyl(0.2, 2.2, { 0, 3.4, -10.05 }, { 90, 0, 0 }, "legno", "Wood")
	for s = -1, 1, 2 do
		for i = 0, 2 do
			blk(k, 0.2, 3.6, 1.2, s * 4.55, 2.4, -1 + i * 4.4, "azzurro", "Glass", 0.1)
		end
	end
	blk(k, 3, 0.4, 2, 0, 0, -10.8, 2, "Concrete")
end

function CASTLE.pyramid(k)
	hip(k, 26, 26, 17, 0, 1, "Sand")
	hip(k, 3.4, 3.4, 2.2, 14.8, "oro", "Metal")
	blk(k, 2, 2.6, 2, 0, 0, -12.4, "nero")
	hip(k:at({ 0, 0, -12.4 }), 2.6, 2.6, 1, 2.6, 1, "Sand")
	hip(k:at({ -18, 0, 6 }), 9, 9, 6, 0, 1, "Sand")
	hip(k:at({ 17, 0, 9 }), 7, 7, 4.6, 0, 1, "Sand")
	-- sfinge
	local s = k:at({ 7, 0, -17 })
	blk(s, 2.4, 1.8, 5, 0, 0, 0, 1, "Sand")
	blk(s, 2, 2, 1.6, 0, 1.6, -2.4, 1, "Sand")
	s:wedge({ 2.6, 1.6, 1.2 }, { 0, 2.9, -2.2 }, { 0, 180, 0 }, 1, "Sand")
	blk(s, 0.7, 0.6, 2, -0.8, 0, -3.4, 1, "Sand")
	blk(s, 0.7, 0.6, 2, 0.8, 0, -3.4, 1, "Sand")
end

function CASTLE.colosseum(k)
	local n = 14
	for i = 0, n - 1 do
		local a = i * 360 / n
		local s = k:at({ 0, 0, 0 }, { 0, a, 0 })
		local h = 10
		if i >= 5 and i <= 7 then
			h = 5 + (i - 5) * 1.6
		end
		local w = 2 * 12 * math.sin(math.rad(180 / n)) + 0.2
		s:box({ w, h, 1.4 }, { 0, h / 2, 12 }, nil, 1, "Slate")
		s:box({ 2, 2.6, 0.2 }, { 0, 1.5, 12.71 }, nil, "nero")
		if h > 6 then
			s:box({ 2, 2.2, 0.2 }, { 0, 5, 12.71 }, nil, "nero")
		end
		s:box({ w - 0.4, 0.6, 5 }, { 0, 3.2, 9.4 }, { -22, 0, 0 }, 2, "Slate")
	end
	k:cyl(0.2, 15, { 0, 0.1, 0 }, nil, "sabbia", "Sand")
end

function CASTLE.pagoda(k)
	blk(k, 13, 1, 13, 0, 0, 0, "pietra", "Slate")
	local y = 1
	for i = 0, 4 do
		local w = 8 - i * 1.2
		blk(k, w, 2.8, w, 0, y, 0, 1, "Wood")
		blk(k, w * 0.5, 2, 0.2, 0, y + 0.3, -w / 2 - 0.05, "oro", "Wood")
		hip(k, w + 3.6, w + 3.6, 1.8, y + 2.6, 3, "Slate")
		y = y + 3.4
	end
	for i = 0, 3 do
		k:cyl(0.5, 1.6 - i * 0.3, { 0, y + 1 + i * 0.7, 0 }, nil, "oro", "Metal")
	end
	col(k, 3, 0.3, 0, y, 0, "oro", "Metal")
end

function CASTLE.ruins(k)
	local c = 1
	k:box({ 12, 0.8, 9 }, { -1, 0.4, 0 }, { 0, 0, 1 }, c, "Slate")
	k:box({ 6, 0.8, 6 }, { 5, 0.3, 2 }, { 2, 15, -2 }, c, "Slate")
	local hs = { 9, 5.5, 3, 7.5 }
	for i = 1, 4 do
		local x = -5.5 + (i - 1) * 3.3
		col(k, hs[i], 1.4, x, 0.8, -3, c, "Marble")
		if hs[i] > 7 then
			blk(k, 2, 0.6, 2, x, 0.8 + hs[i], -3, c, "Marble")
		end
	end
	blk(k, 8.6, 1, 2, -2.2, 9.8, -3, c, "Marble")
	-- colonna caduta
	k:cyl(4, 1.4, { 2, 0.7, 4 }, { 0, 70, 90 }, c, "Marble")
	k:cyl(3, 1.4, { 4.5, 0.7, 5.6 }, { 0, 50, 90 }, c, "Marble")
	-- muro diroccato
	blk(k, 2.4, 6, 1.2, -6, 0.8, 3, 2, "Slate")
	blk(k, 2.4, 3.6, 1.2, -3.6, 0.8, 3, 2, "Slate")
	blk(k, 2, 1.8, 1.2, -1.4, 0.8, 3, 2, "Slate")
	k:box({ 1.6, 1, 1.2 }, { -4.6, 5.4, 3 }, { 0, 0, 20 }, 2, "Slate")
	local rb = { { 1, 0.3, -1 }, { 3.2, 0.3, -5.2 }, { -3, 0.3, 6 }, { 6, 0.3, -2 }, { -7.6, 0.3, -1 } }
	for i = 1, #rb do
		k:box({ 1.2, 0.9, 1 }, rb[i], { 10 * i, 25 * i, 5 * i }, c, "Slate")
	end
	k:box({ 3, 0.1, 2 }, { -2, 0.85, 0 }, nil, "verde", "Grass")
	k:box({ 0.3, 4, 0.2 }, { -5.5, 4.5, -3.75 }, nil, "verde_scuro", "Grass")
	k:box({ 1.6, 1, 2 }, { -6, 7.3, 3 }, nil, "verde", "Grass")
end

function CASTLE.dungeon(k)
	local c = 1
	blk(k, 14, 9, 12, 0, 0, 0, c, "Slate")
	blk(k, 14.6, 0.8, 12.6, 0, 9, 0, 2, "Slate")
	for i = 0, 3 do
		blk(k, 1.4, 1, 1.4, -6 + i * 4, 9.8, -5.6, 2, "Slate")
	end
	-- cella con le sbarre
	blk(k, 6, 5, 0.3, -2.5, 0, -6.05, "nero")
	for i = 0, 6 do
		col(k, 5, 0.25, -5.2 + i * 0.9, 0, -6.3, "ferro", "Metal")
	end
	k:box({ 6.2, 0.3, 0.3 }, { -2.5, 4.9, -6.3 }, nil, "ferro", "Metal")
	k:box({ 6.2, 0.3, 0.3 }, { -2.5, 2.4, -6.3 }, nil, "ferro", "Metal")
	k:ball(0.9, { -3, 0.45, -5.6 }, "osso")
	-- portone di ferro
	blk(k, 2.6, 4, 0.3, 4, 0, -6.05, "legno_scuro", "WoodPlanks")
	blk(k, 2.7, 0.3, 0.35, 4, 1, -6.1, "ferro", "Metal")
	blk(k, 2.7, 0.3, 0.35, 4, 3, -6.1, "ferro", "Metal")
	-- torce
	for s = -1, 1, 2 do
		local x = 4 + s * 2.2
		rod(k, { x, 3.6, -6.1 }, { x, 4.6, -6.6 }, 0.25, "legno", "Wood")
		k:ball(0.5, { x, 4.8, -6.65 }, "fiamma", "Neon")
		k:fire({ x, 5, -6.65 }, 1.2)
	end
	-- finestre a feritoia con sbarre
	for i = 0, 2 do
		blk(k, 0.6, 1.6, 0.2, -4 + i * 4, 6.4, -6.05, "nero")
		blk(k, 0.12, 1.6, 0.3, -4 + i * 4, 6.4, -6.1, "ferro", "Metal")
	end
	-- catene
	for i = 0, 3 do
		k:box({ 0.2, 0.45, 0.1 }, { 6.3, 7.6 - i * 0.4, -6.15 }, { 0, 0, (i % 2) * 90 }, "ferro", "Metal")
	end
	k:light({ 4, 5, -7 }, "fuoco", 10)
end

R.castle = pick(CASTLE, "castle")

-- ======================================================= STRUCTURE

local STRUCT = {}

function STRUCT.wall(k)
	blk(k, 12, 6, 1.6, 0, 0, 0, 1, "Brick")
	blk(k, 12.2, 0.5, 2, 0, 6, 0, 2, "Concrete")
	for s = -1, 1, 2 do
		blk(k, 2, 7, 2.2, s * 6.6, 0, 0, 1, "Brick")
		blk(k, 2.4, 0.5, 2.6, s * 6.6, 7, 0, 2, "Concrete")
		k:ball(1, { s * 6.6, 7.9, 0 }, 2, "Concrete")
	end
	blk(k, 12.2, 0.6, 1.8, 0, 0, 0, 2, "Concrete")
	local br = { { -3.5, 1.6 }, { 1.2, 2.8 }, { 4, 4.6 }, { -1.5, 4.2 }, { -4.6, 3.4 }, { 2.6, 1.2 } }
	for i = 1, #br do
		k:box({ 1.2, 0.5, 0.2 }, { br[i][1], br[i][2], -0.85 }, nil, 1, "Brick")
	end
end

function STRUCT.fence(k)
	for s = -1, 1, 2 do
		blk(k, 0.6, 3.6, 0.6, s * 5.2, 0, 0, 1, "Wood")
		k:box({ 0.6, 0.6, 0.6 }, { s * 5.2, 3.6, 0 }, { 0, 45, 0 }, 1, "Wood")
	end
	k:box({ 10.4, 0.35, 0.15 }, { 0, 0.9, 0.2 }, nil, 1, "Wood")
	k:box({ 10.4, 0.35, 0.15 }, { 0, 2.4, 0.2 }, nil, 1, "Wood")
	for i = 0, 7 do
		local x = -4.2 + i * 1.2
		blk(k, 0.7, 2.8, 0.15, x, 0.1, 0, 1, "Wood")
		k:box({ 0.5, 0.5, 0.15 }, { x, 2.9, 0 }, { 0, 0, 45 }, 1, "Wood")
	end
end

function STRUCT.bridge(k)
	blk(k, 3, 5, 5, -7.5, 0, 0, 1, "Slate")
	blk(k, 3, 5, 5, 7.5, 0, 0, 1, "Slate")
	vring(k, 8, 6.6, 0, -1.6, 20, 160, 1.4, 4.6, 1, "Slate")
	blk(k, 4.4, 1.2, 4.6, -3.6, 4, 0, 1, "Slate")
	blk(k, 4.4, 1.2, 4.6, 3.6, 4, 0, 1, "Slate")
	blk(k, 18, 0.6, 5, 0, 5, 0, 2, "Slate")
	for s = -1, 1, 2 do
		blk(k, 18, 1, 0.5, 0, 5.6, s * 2.25, 2, "Slate")
		for i = -2, 2 do
			blk(k, 0.7, 1.4, 0.7, i * 4, 5.6, s * 2.25, 1, "Slate")
		end
	end
	k:box({ 9, 0.3, 7 }, { 0, 0.15, 0 }, nil, "acqua", "Glass")
end

function STRUCT.arch(k)
	for s = -1, 1, 2 do
		blk(k, 2.6, 0.8, 2.6, s * 4, 0, 0, 2, "Slate")
		blk(k, 2, 5.6, 2, s * 4, 0.8, 0, 1, "Slate")
	end
	vring(k, 8, 4, 0, 6.4, 0, 180, 1.4, 2, 1, "Slate")
	k:box({ 1.6, 1.6, 2.2 }, { 0, 10.5, 0 }, nil, 3, "Slate")
	k:box({ 0.15, 4, 0.15 }, { -4, 3.4, -1.05 }, nil, "verde_scuro", "Grass")
	k:ball(1.2, { 4.4, 0.4, -1.6 }, "pietra", "Slate")
end

function STRUCT.fountain(k)
	col(k, 1.2, 9, 0, 0, 0, 1, "Marble")
	col(k, 0.25, 8.2, 0, 1, 0, "acqua", "Glass")
	col(k, 3.2, 1, 0, 1.2, 0, 1, "Marble")
	col(k, 0.6, 4.2, 0, 4.2, 0, 1, "Marble")
	col(k, 0.2, 3.6, 0, 4.7, 0, "acqua", "Glass")
	col(k, 1.2, 0.6, 0, 4.8, 0, 1, "Marble")
	col(k, 0.4, 2, 0, 6, 0, 1, "Marble")
	k:ball(1, { 0, 6.9, 0 }, "acqua", "Glass", 0.3)
	k:ball(0.6, { 0, 7.6, 0 }, "celeste", "Glass", 0.4)
	ring(k, 8, 2.1, 3.2, { 0.4, 2.4, 0.2 }, "acqua", "Glass", 0.4)
	ring(k, 6, 0.95, 5.5, { 0.25, 1.2, 0.15 }, "acqua", "Glass", 0.4)
	ring(k, 8, 4.4, 1.4, { 0.6, 0.6, 0.6 }, 2, "Marble", nil, 22.5)
end

function STRUCT.well(k)
	col(k, 2.2, 4.4, 0, 0, 0, 1, "Slate")
	col(k, 0.3, 4.8, 0, 2.2, 0, 2, "Slate")
	k:cyl(0.1, 3.4, { 0, 2.52, 0 }, nil, "nero")
	for s = -1, 1, 2 do
		blk(k, 0.4, 4.6, 0.4, s * 2.1, 2, 0, "legno", "Wood")
	end
	gable(k, 5.6, 3.6, 1.6, 6.4, 3, "WoodPlanks")
	k:cyl(4.6, 0.4, { 0, 5.3, 0 }, { 0, 0, 90 }, "legno", "Wood")
	k:box({ 0.2, 1, 0.2 }, { 2.7, 4.9, 0 }, nil, "ferro", "Metal")
	k:box({ 0.6, 0.2, 0.2 }, { 2.9, 4.4, 0 }, nil, "ferro", "Metal")
	k:box({ 0.08, 2, 0.08 }, { 0, 4.2, 0 }, nil, "beige")
	col(k, 0.8, 0.9, 0, 2.8, 0, "legno", "Wood")
	k:box({ 1, 0.1, 0.1 }, { 0, 3.6, 0 }, nil, "ferro", "Metal")
end

function STRUCT.statue(k)
	blk(k, 3.6, 0.6, 3.6, 0, 0, 0, 2, "Slate")
	blk(k, 2.8, 2.4, 2.8, 0, 0.6, 0, 2, "Slate")
	blk(k, 3.2, 0.4, 3.2, 0, 3, 0, 2, "Slate")
	local c = 1
	blk(k, 0.7, 2.2, 0.8, -0.4, 3.4, 0, c, "Marble")
	blk(k, 0.7, 2.2, 0.8, 0.4, 3.4, 0, c, "Marble")
	k:wedge({ 1.9, 2.4, 1.2 }, { 0, 4.6, -0.1 }, { 0, 180, 0 }, c, "Marble")
	blk(k, 1.8, 2.2, 1, 0, 5.6, 0, c, "Marble")
	k:ball(1.1, { 0, 8.4, 0 }, c, "Marble")
	blk(k, 0.6, 0.4, 0.6, 0, 7.8, 0, c, "Marble")
	ring(k, 7, 0.55, 9.05, { 0.3, 0.6, 0.15 }, c, "Marble")
	bar(k, { 1.1, 7.4, 0 }, { 1.4, 10, -0.2 }, 0.5, 0.5, c, "Marble")
	k:cyl(1, 0.5, { 1.45, 10.4, -0.2 }, nil, c, "Marble")
	k:ball(0.8, { 1.45, 11.2, -0.2 }, "fiamma", "Neon")
	bar(k, { -1.1, 7.4, 0 }, { -1.4, 5.8, -0.6 }, 0.5, 0.5, c, "Marble")
	k:box({ 0.3, 1.4, 1 }, { -1.5, 6, -0.7 }, { 0, 0, 10 }, c, "Marble")
	k:light({ 1.45, 11.3, -0.2 }, "fiamma", 8)
end

function STRUCT.obelisk(k)
	blk(k, 4.6, 0.8, 4.6, 0, 0, 0, 2, "Slate")
	blk(k, 3.4, 0.8, 3.4, 0, 0.8, 0, 2, "Slate")
	blk(k, 2.2, 6, 2.2, 0, 1.6, 0, 1, "Slate")
	blk(k, 1.9, 5.4, 1.9, 0, 7.6, 0, 1, "Slate")
	hip(k, 1.9, 1.9, 1.6, 13, "oro", "Metal")
	for i = 0, 4 do
		k:box({ 0.8, 0.3, 0.1 }, { 0, 3 + i * 1.6, -1.12 }, nil, "pietra_scura")
		k:box({ 0.3, 0.6, 0.1 }, { (i % 2) * 0.4 - 0.2, 3.6 + i * 1.6, -1.12 }, nil, "pietra_scura")
	end
end

function STRUCT.totem(k)
	local cs = { 1, 2, 3, 1 }
	for i = 0, 3 do
		local y = i * 2.3
		local c = cs[i + 1]
		blk(k, 2.4, 2.3, 2.4, 0, y, 0, c, "Wood")
		k:box({ 0.6, 0.4, 0.15 }, { -0.55, y + 1.5, -1.25 }, nil, "bianco")
		k:box({ 0.6, 0.4, 0.15 }, { 0.55, y + 1.5, -1.25 }, nil, "bianco")
		k:box({ 0.25, 0.25, 0.2 }, { -0.55, y + 1.5, -1.3 }, nil, "nero")
		k:box({ 0.25, 0.25, 0.2 }, { 0.55, y + 1.5, -1.3 }, nil, "nero")
		if i % 2 == 0 then
			k:wedge({ 0.8, 0.9, 1.2 }, { 0, y + 0.7, -1.8 }, { 0, 180, 0 }, "giallo", "Wood")
		else
			k:box({ 1.6, 0.35, 0.3 }, { 0, y + 0.6, -1.25 }, nil, "rosso", "Wood")
		end
	end
	-- uccello del tuono in cima con le ali aperte
	blk(k, 1.8, 1.4, 1.8, 0, 9.2, 0, 3, "Wood")
	k:wedge({ 0.8, 0.8, 1 }, { 0, 9.8, -1.4 }, { 0, 180, 0 }, "giallo", "Wood")
	k:box({ 0.3, 0.3, 0.15 }, { -0.5, 10.1, -0.95 }, nil, "nero")
	k:box({ 0.3, 0.3, 0.15 }, { 0.5, 10.1, -0.95 }, nil, "nero")
	k:wedge({ 0.4, 1.6, 3 }, { -2.6, 8.4, 0 }, { 0, -90, 0 }, 2, "Wood")
	k:wedge({ 0.4, 1.6, 3 }, { 2.6, 8.4, 0 }, { 0, 90, 0 }, 2, "Wood")
end

function STRUCT.gazebo(k)
	col(k, 0.6, 8.4, 0, 0, 0, "legno", "WoodPlanks")
	for i = 0, 5 do
		local a = math.rad(i * 60 + 30)
		col(k, 4.2, 0.5, math.sin(a) * 3.6, 0.6, math.cos(a) * 3.6, 1, "Wood")
	end
	ring(k, 6, 3.3, 1.5, { 3.6, 0.25, 0.15 }, 1, "Wood", nil, 0)
	ring(k, 6, 3.3, 1, { 3.6, 0.25, 0.15 }, 1, "Wood", nil, 0)
	col(k, 0.5, 8.4, 0, 4.8, 0, 1, "Wood")
	cone(k, 9.4, 3.4, 5.3, 5, 3, "Slate")
	col(k, 1.2, 0.2, 0, 8.6, 0, "oro", "Metal")
	k:ball(0.5, { 0, 9.9, 0 }, "oro", "Metal")
	blk(k, 2, 0.3, 1.4, 0, 0, -4.6, "legno", "WoodPlanks")
end

function STRUCT.tent(k)
	gable(k:at({ 0, 0, 0 }, { 0, 90, 0 }), 7, 6, 4.4, 0, 1, "Fabric")
	gable(k:at({ 0, 0, -3.52 }, { 0, 90, 0 }), 0.1, 3, 2.4, 0, "nero")
	k:box({ 1.6, 2.6, 0.1 }, { -1, 1.2, -3.8 }, { 0, -40, 25 }, 2, "Fabric")
	col(k, 5, 0.15, 0, 0, -3.65, "grigio_scuro", "Metal")
	col(k, 5, 0.15, 0, 0, 3.65, "grigio_scuro", "Metal")
	k:box({ 0.08, 0.08, 7.6 }, { 0, 4.7, 0 }, nil, "grigio_scuro")
	rod(k, { 0, 4.8, -3.65 }, { 0, 0, -6.4 }, 0.06, "beige")
	rod(k, { 0, 4.8, 3.65 }, { 0, 0, 6.4 }, 0.06, "beige")
	for s = -1, 1, 2 do
		rod(k, { s * 2.5, 1.2, -2 }, { s * 4.2, 0, -2 }, 0.06, "beige")
		rod(k, { s * 2.5, 1.2, 2 }, { s * 4.2, 0, 2 }, 0.06, "beige")
	end
	local f = k:at({ 3.6, 0, -5.6 })
	ring(f, 6, 0.8, 0.15, { 0.5, 0.3, 0.5 }, "pietra", "Slate")
	f:box({ 1.4, 0.2, 0.2 }, { 0, 0.2, 0 }, { 0, 40, 0 }, "legno", "Wood")
	f:box({ 1.4, 0.2, 0.2 }, { 0, 0.2, 0 }, { 0, -40, 0 }, "legno", "Wood")
	f:fire({ 0, 0.4, 0 }, 2)
end

function STRUCT.stage(k)
	for s = -1, 1, 2 do
		blk(k, 7, 1.6, 8, s * 3.5, 0, 0, "legno_scuro", "WoodPlanks")
		blk(k, 7, 7, 0.5, s * 3.5, 1.6, 3.8, "nero")
	end
	for s = -1, 1, 2 do
		blk(k, 2.6, 6.4, 0.6, s * 5.6, 1.6, 2.8, 1, "Fabric")
		k:box({ 0.8, 9, 0.8 }, { s * 7.4, 4.5, -3.6 }, nil, "argento", "Metal")
		blk(k, 1.6, 2.6, 1.2, s * 6, 1.6, -2.6, "nero")
		k:cyl(0.1, 1, { s * 6, 3.4, -3.25 }, { 90, 0, 0 }, "grigio", "Metal")
	end
	blk(k, 7, 1.4, 0.6, -3.5, 7.4, 2.8, 1, "Fabric")
	blk(k, 7, 1.4, 0.6, 3.5, 7.4, 2.8, 1, "Fabric")
	k:box({ 7.8, 0.8, 0.8 }, { -3.9, 9.4, -3.6 }, nil, "argento", "Metal")
	k:box({ 7.8, 0.8, 0.8 }, { 3.9, 9.4, -3.6 }, nil, "argento", "Metal")
	local lc = { "neon_rosa", "neon_blu", "neon_giallo" }
	for i = 0, 2 do
		local x = -4 + i * 4
		k:cyl(1, 0.8, { x, 8.6, -3.6 }, { 30, 0, 0 }, "nero", "Metal")
		k:cyl(0.1, 0.7, { x, 8.15, -3.85 }, { 30, 0, 0 }, lc[i + 1], "Neon")
		k:light({ x, 7.9, -4 }, lc[i + 1], 12)
	end
	col(k, 2.6, 0.12, 0, 1.6, -1.6, "grigio_scuro", "Metal")
	k:ball(0.35, { 0, 4.3, -1.6 }, "grigio_scuro", "Metal")
	blk(k, 2.4, 0.8, 1, 4, 0, -4.4, "legno_scuro", "WoodPlanks")
end

function STRUCT.ferris_wheel(k)
	local cy, r = 9.4, 7.4
	blk(k, 6, 0.6, 4.4, 0, 0, 0, 2, "Concrete")
	vring(k, 16, r, 0, cy, 0, 360, 0.5, 0.9, 1, "Metal")
	for i = 0, 7 do
		local a = math.rad(i * 45)
		bar(k, { 0, cy, 0 }, { math.cos(a) * r, cy + math.sin(a) * r, 0 }, 0.25, 0.25, 2, "Metal")
		local gx, gy = math.cos(a) * r, cy + math.sin(a) * r
		k:box({ 0.12, 0.8, 0.12 }, { gx, gy - 0.4, 0 }, nil, "grigio_scuro", "Metal")
		k:box({ 1.4, 1.3, 1.6 }, { gx, gy - 1.3, 0 }, nil, 3, "Metal")
	end
	k:cyl(2.6, 1.4, { 0, cy, 0 }, { 90, 0, 0 }, 2, "Metal")
	for s = -1, 1, 2 do
		bar(k, { -2.8, 0.6, s * 1.8 }, { 0, cy, s * 1.2 }, 0.5, 0.5, 2, "Metal")
		bar(k, { 2.8, 0.6, s * 1.8 }, { 0, cy, s * 1.2 }, 0.5, 0.5, 2, "Metal")
	end
	k:ball(0.8, { 0, cy, -1.4 }, "neon_giallo", "Neon")
	blk(k, 2, 2, 1.4, 3.6, 0, -3, 3, "Wood")
end

function STRUCT.rollercoaster(k)
	local cy, r = 5.6, 4.4
	vring(k, 14, r, 0, cy, -90, 270, 0.4, 1.6, 1, "Metal")
	-- salita e discesa prima del giro della morte
	bar(k, { -13, 0.6, 0 }, { -9, 7.5, 0 }, 0.4, 1.6, 1, "Metal")
	bar(k, { -9, 7.5, 0 }, { -6.5, 7.5, 0 }, 0.4, 1.6, 1, "Metal")
	bar(k, { -6.5, 7.5, 0 }, { -1, 1.2, 0 }, 0.4, 1.6, 1, "Metal")
	bar(k, { 0.5, 1.2, 0 }, { 9, 1.2, 0 }, 0.4, 1.6, 1, "Metal")
	for i = 0, 3 do
		local x = -11 + i * 2
		local h = 3.4 + i * 2
		if i == 3 then
			h = 6.6
		end
		col(k, h, 0.35, x, 0, -0.6, 2, "Metal")
		col(k, h, 0.35, x, 0, 0.6, 2, "Metal")
	end
	col(k, 4, 0.35, -3.8, 0, 0, 2, "Metal")
	col(k, 1, 0.35, 5, 0, 0, 2, "Metal")
	col(k, 1, 0.35, 8, 0, 0, 2, "Metal")
	bar(k, { -2, 0, 1.6 }, { 0, cy + r, 0.9 }, 0.35, 0.35, 2, "Metal")
	bar(k, { 2, 0, 1.6 }, { 0, cy + r, 0.9 }, 0.35, 0.35, 2, "Metal")
	-- carrello
	local c = k:at({ 6, 1.4, 0 })
	blk(c, 2.4, 1, 1.4, 0, 0, 0, 3, "Metal")
	c:wedge({ 1.4, 0.8, 0.6 }, { -1.5, 0.4, 0 }, { 0, 90, 0 }, 3, "Metal")
	c:box({ 0.15, 0.6, 1.4 }, { 0.3, 1.2, 0 }, nil, "nero")
end

function STRUCT.carousel(k)
	col(k, 0.8, 10, 0, 0, 0, 2, "Wood")
	col(k, 7, 1.2, 0, 0.8, 0, "oro", "Metal")
	local cl = { 1, "bianco", 1, "bianco" }
	for i = 0, 3 do
		k:cyl(0.8, 11 - i * 2.4, { 0, 8.2 + i * 0.8, 0 }, nil, cl[i + 1], "Fabric")
	end
	col(k, 1.6, 0.15, 0, 11.4, 0, "oro", "Metal")
	blk(k, 1, 0.7, 0.1, 0.5, 12.3, 0, 3, "Fabric")
	ring(k, 12, 5.35, 7.5, { 2.8, 0.8, 0.12 }, 3, "Fabric")
	for i = 0, 5 do
		local a = i * 60
		local ra = math.rad(a)
		local x, z = math.sin(ra) * 3.8, math.cos(ra) * 3.8
		col(k, 7, 0.15, x, 0.8, z, "oro", "Metal")
		local h = k:at({ x, 2.6 + (i % 2) * 0.8, z }, { 0, a + 90, 0 })
		h:box({ 0.7, 0.9, 2 }, { 0, 0, 0 }, nil, (i % 2 == 0) and "bianco" or "marrone")
		h:box({ 0.5, 1, 0.6 }, { 0, 0.7, -1 }, { -25, 0, 0 }, (i % 2 == 0) and "bianco" or "marrone")
		h:box({ 0.2, 1, 0.2 }, { 0, -0.8, -0.7 }, nil, "nero")
		h:box({ 0.2, 1, 0.2 }, { 0, -0.8, 0.7 }, nil, "nero")
	end
	k:light({ 0, 7, 0 }, "luce", 14)
end

function STRUCT.slide(k)
	local F = 2
	for sx = -1, 1, 2 do
		col(k, 6.4, 0.3, sx * 1.1, 0, 0.2, F, "Metal")
		col(k, 6.4, 0.3, sx * 1.1, 0, 2.4, F, "Metal")
		bar(k, { sx * 0.8, 6.2, -1.2 }, { sx * 0.8, 0.5, -7.6 }, 0.2, 0.6, 1, "Plastic")
	end
	for i = 1, 5 do
		k:box({ 2.2, 0.15, 0.15 }, { 0, i * 1.1, 2.4 }, nil, F, "Metal")
	end
	blk(k, 2.6, 0.3, 2.6, 0, 6, 1.3, 3, "WoodPlanks")
	k:box({ 0.15, 1.2, 2.4 }, { -1.15, 6.9, 1.3 }, nil, F, "Metal")
	k:box({ 0.15, 1.2, 2.4 }, { 1.15, 6.9, 1.3 }, nil, F, "Metal")
	bar(k, { 0, 6.1, -0.2 }, { 0, 0.4, -7.6 }, 0.2, 1.8, 1, "Plastic")
	k:box({ 1.8, 0.2, 1.4 }, { 0, 0.5, -8.2 }, nil, 1, "Plastic")
	col(k, 3, 0.3, 0, 0, -4.4, F, "Metal")
	hip(k:at({ 0, 0, 1.3 }), 3, 3, 1.4, 8, 3, "Plastic")
	for sx = -1, 1, 2 do
		col(k, 1.7, 0.2, sx * 1.2, 6.3, 0.1, F, "Metal")
		col(k, 1.7, 0.2, sx * 1.2, 6.3, 2.5, F, "Metal")
	end
end

function STRUCT.swing(k)
	local F = 1
	for sx = -1, 1, 2 do
		bar(k, { sx * 4.4, 0, -2 }, { sx * 4, 7, 0 }, 0.4, 0.4, F, "Metal")
		bar(k, { sx * 4.4, 0, 2 }, { sx * 4, 7, 0 }, 0.4, 0.4, F, "Metal")
	end
	k:cyl(8.6, 0.45, { 0, 7, 0 }, { 0, 0, 90 }, F, "Metal")
	for i = 0, 1 do
		local x = -1.8 + i * 3.6
		local tilt = i * 20
		local s = k:at({ x, 7, 0 }, { tilt, 0, 0 })
		s:box({ 0.08, 5.4, 0.08 }, { -0.7, -2.7, 0 }, nil, "grigio_scuro", "Metal")
		s:box({ 0.08, 5.4, 0.08 }, { 0.7, -2.7, 0 }, nil, "grigio_scuro", "Metal")
		s:box({ 1.7, 0.2, 0.8 }, { 0, -5.45, 0 }, nil, (i == 0) and 2 or 3, "Plastic")
	end
end

function STRUCT.billboard(k)
	for s = -1, 1, 2 do
		col(k, 8, 0.7, s * 3.4, 0, 0.4, "grigio", "Metal")
	end
	blk(k, 12.4, 6.4, 0.4, 0, 8, 0.4, 2, "Metal")
	blk(k, 12, 6, 0.2, 0, 8.2, 0.15, 1)
	k:cyl(0.2, 3.2, { 3.4, 12.3, 0.02 }, { 90, 0, 0 }, 3, "Neon")
	blk(k, 6, 0.8, 0.1, -2.2, 12, 0.02, "bianco")
	blk(k, 4.4, 0.6, 0.1, -3, 10.8, 0.02, "bianco")
	blk(k, 9, 1.2, 0.1, 0, 8.8, 0.02, 3)
	blk(k, 12.4, 0.2, 1.2, 0, 7.6, -0.3, "grigio_scuro", "Metal")
	for i = -1, 1 do
		bar(k, { i * 4, 7.8, -0.8 }, { i * 4, 8.6, -1.6 }, 0.12, 0.12, "grigio_scuro", "Metal")
		k:box({ 0.8, 0.3, 0.4 }, { i * 4, 8.7, -1.6 }, { -30, 0, 0 }, "luce", "Neon")
	end
end

function STRUCT.dam(k)
	local d = k:at({ 0, 0, -12 })
	local as = { -28, -14, 0, 14, 28 }
	for i = 1, 5 do
		local s = d:at({ 0, 0, 0 }, { 0, as[i], 0 })
		s:box({ 7.2, 10, 2.4 }, { 0, 5, 14 }, nil, 1, "Concrete")
		s:wedge({ 7.2, 6, 2 }, { 0, 3, 12 }, { 0, 180, 0 }, 1, "Concrete")
		s:box({ 7.2, 0.5, 3 }, { 0, 10.25, 14 }, nil, 2, "Concrete")
	end
	k:box({ 9, 8.6, 6 }, { -5, 4.3, 6.5 }, nil, "acqua", "Glass", 0.25)
	k:box({ 9, 8.6, 6 }, { 5, 4.3, 6.5 }, nil, "acqua", "Glass", 0.25)
	k:box({ 2.4, 8.4, 0.3 }, { 0, 4.6, -0.6 }, { -8, 0, 0 }, "celeste", "Glass", 0.3)
	k:ball(1.8, { -0.6, 0.6, -1.8 }, "bianco", nil, 0.3)
	k:ball(1.6, { 0.8, 0.5, -2.2 }, "bianco", nil, 0.3)
	k:box({ 3, 0.2, 5 }, { 0, 0.1, -4.4 }, nil, "acqua", "Glass")
	blk(k, 2, 3, 2, 8.6, 10.5, 0.6, 2, "Concrete")
	blk(k, 2.2, 0.4, 2.2, 8.6, 13.5, 0.6, "grigio_scuro", "Metal")
end

-- acquedotto romano: due ordini di archi lungo X, il canale dell'acqua in cima
function STRUCT.aqueduct(k)
	local M = "Slate"
	-- ordine basso: 3 archi grandi su 4 piloni
	for i = 0, 3 do
		local x = -9 + i * 6
		blk(k, 1.6, 4.2, 2.4, x, 0, 0, 1, M)
		blk(k, 2.2, 0.4, 2.6, x, 3.8, 0, 2, M)
	end
	for i = 0, 2 do
		vring(k, 6, 2.75, -6 + i * 6, 4.2, 0, 180, 1.1, 2.4, 1, M)
	end
	for i = 0, 3 do
		blk(k, 1.8, 2.4, 2.4, -9 + i * 6, 4.2, 0, 1, M)
	end
	blk(k, 20, 1.0, 2.6, 0, 6.6, 0, 2, M)
	-- ordine alto: 6 archi piccoli
	for i = 0, 6 do
		blk(k, 0.9, 1.4, 2, -10 + i * 10 / 3, 7.6, 0, 1, M)
	end
	for i = 0, 5 do
		vring(k, 4, 1.55, -10 + 5 / 3 + i * 10 / 3, 9.0, 0, 180, 0.7, 2, 1, M)
	end
	blk(k, 21, 1.0, 2.2, 0, 9.9, 0, 1, M)
	-- canale con l'acqua
	for s = -1, 1, 2 do
		blk(k, 21, 0.6, 0.35, 0, 10.9, s * 0.92, 2, M)
	end
	blk(k, 21, 0.4, 1.5, 0, 10.9, 0, 3, "Glass", 0.2)
end

-- sipario da teatro: palco, boccascena dorato, mantovana smerlata e due tende raccolte ai lati
function STRUCT.curtain(k)
	blk(k, 13, 1.2, 4, 0, 0, 0, 3, "WoodPlanks")
	k:box({ 13.1, 0.25, 0.1 }, { 0, 1.05, -2.02 }, nil, 2, "Metal")
	blk(k, 12, 9, 0.2, 0, 1.2, 1.6, "nero")
	for s = -1, 1, 2 do
		blk(k, 0.8, 9.6, 0.9, s * 6.5, 1.2, 0.7, 2, "Metal")
	end
	blk(k, 13.8, 1, 0.9, 0, 10.6, 0.7, 2, "Metal")
	-- mantovana con i festoni
	blk(k, 12.2, 1.5, 0.4, 0, 9.1, 0.2, 1, "Fabric")
	for i = 0, 5 do
		k:cyl(0.4, 2.05, { -5.1 + i * 2.04, 9.1, 0.2 }, { 90, 0, 0 }, 1, "Fabric")
	end
	k:box({ 12.3, 0.2, 0.45 }, { 0, 10.45, 0.2 }, nil, 2, "Metal")
	-- tende: pieghe dall'alto al fermatenda e dal fermatenda a terra
	for s = -1, 1, 2 do
		for i = 0, 4 do
			local z = 0.55 + (i % 2) * 0.22
			local top = { s * (5.9 - i * 0.9), 9.2, z }
			local tie = { s * (5.9 - i * 0.32), 4.2, z }
			local bot = { s * (5.9 - i * 0.5), 1.2, z }
			rod(k, top, tie, 0.95, 1, "Fabric")
			rod(k, tie, bot, 0.95, 1, "Fabric")
		end
		k:box({ 2.2, 0.28, 1.3 }, { s * 5.2, 4.2, 0.65 }, nil, 2, "Fabric")
		k:ball(0.5, { s * 4.1, 3.9, 0.1 }, 2, "Fabric")
	end
	-- luci di ribalta
	for i = 0, 3 do
		k:box({ 0.7, 0.3, 0.4 }, { -3.6 + i * 2.4, 1.35, -1.7 }, nil, "luce", "Neon")
	end
end

-- torre di caduta libera (luna park): colonna altissima con l'anello dei sedili a meta'
function STRUCT.drop_tower(k)
	local H = 19
	col(k, 0.6, 7, 0, 0, 0, 2, "Concrete")
	ring(k, 8, 3.3, 1.1, { 2.6, 1, 0.12 }, 2, "Metal", nil, 22.5)
	col(k, H, 1.8, 0, 0.6, 0, 1, "Metal")
	for i = 1, 4 do
		col(k, 0.45, 1.86, 0, 0.6 + i * 3.8, 0, 3, "Neon")
	end
	-- anello dei sedili (riders con le gambe a penzoloni verso fuori)
	local y = 11
	col(k, 0.8, 5, 0, y, 0, 2, "Metal")
	for i = 0, 7 do
		local s = k:at({ 0, 0, 0 }, { 0, i * 45, 0 })
		s:box({ 1, 1.6, 0.25 }, { 0, y + 0.4, 2.55 }, nil, 3, "Plastic")
		s:box({ 1, 0.25, 0.9 }, { 0, y - 0.35, 2.9 }, nil, 3, "Plastic")
		s:box({ 0.9, 0.18, 0.18 }, { 0, y + 0.9, 3.15 }, nil, "giallo", "Metal")
	end
	-- cabina in cima con antenna e luce rossa
	col(k, 1.4, 2.8, 0, H + 0.6, 0, 2, "Metal")
	k:ball(2.4, { 0, H + 2.1, 0 }, 1, "Metal")
	col(k, 1.4, 0.15, 0, H + 3.2, 0, "grigio_scuro", "Metal")
	k:ball(0.4, { 0, H + 4.7, 0 }, "neon_rosso", "Neon")
	k:light({ 0, H + 4.7, 0 }, "neon_rosso", 10)
	blk(k, 2, 2, 1.4, 3.8, 0, -3, 3, "Wood")
end

-- tazze rotanti (luna park): pedana tonda, teiera al centro e quattro tazzone sui piattini
function STRUCT.teacups(k)
	col(k, 0.4, 13.4, 0, 0, 0, 3, "Metal")
	col(k, 0.2, 12.6, 0, 0.4, 0, 2)
	-- teiera
	col(k, 0.8, 2.2, 0, 0.6, 0, "bianco")
	k:ball(3.2, { 0, 2.9, 0 }, 1)
	col(k, 0.4, 1.6, 0, 4.3, 0, "bianco")
	k:ball(0.5, { 0, 4.85, 0 }, 3)
	rod(k, { 1.2, 2.5, 0 }, { 2.5, 3.8, 0 }, 0.45, 1)
	k:box({ 0.4, 1.7, 0.4 }, { -2.1, 2.9, 0 }, nil, 1)
	k:box({ 0.8, 0.35, 0.4 }, { -1.75, 3.6, 0 }, nil, 1)
	k:box({ 0.8, 0.35, 0.4 }, { -1.75, 2.2, 0 }, nil, 1)
	-- tazze
	local cc = { 1, 3, 1, 3 }
	for i = 0, 3 do
		local a = 45 + i * 90
		local ra = math.rad(a)
		local c = k:at({ math.sin(ra) * 4.3, 0.5, math.cos(ra) * 4.3 }, { 0, a, 0 })
		c:cyl(0.25, 3.7, { 0, 0.12, 0 }, nil, "bianco")
		c:cyl(1.7, 3, { 0, 1.1, 0 }, nil, cc[i + 1])
		c:cyl(0.3, 3.05, { 0, 1.2, 0 }, nil, "bianco")
		c:cyl(0.2, 3.25, { 0, 1.95, 0 }, nil, "bianco")
		c:cyl(0.06, 2.75, { 0, 2.07, 0 }, nil, "grigio_scuro")
		c:box({ 0.35, 1, 0.35 }, { 0, 1.15, 1.85 }, nil, cc[i + 1])
		c:box({ 0.35, 0.3, 0.5 }, { 0, 1.6, 1.6 }, nil, cc[i + 1])
		c:box({ 0.35, 0.3, 0.5 }, { 0, 0.7, 1.6 }, nil, cc[i + 1])
		c:cyl(0.12, 0.9, { 0, 2.6, 0 }, { 20, 0, 0 }, "argento", "Metal")
		c:cyl(0.5, 0.15, { 0, 2.3, 0 }, nil, "argento", "Metal")
	end
end

-- scaletta d'imbarco su camioncino: telaio con ruote, cabina bassa davanti, rampa di scalini fino al pianerottolo
function STRUCT.airstair(k)
	local c, g = 1, 2
	blk(k, 2.8, 0.6, 8.4, 0, 0.8, 0.2, g, "Metal")
	wheels(k, 1.25, { -2.8, 3.2 }, 1.6, 0.6)
	blk(k, 2.8, 1.8, 1.8, 0, 1.4, -3.2, c, "Metal")
	k:box({ 2.85, 0.9, 1.4 }, { 0, 2.6, -3.1 }, nil, "vetro", "Glass")
	k:box({ 2.4, 0.9, 0.1 }, { 0, 2.6, -4.12 }, nil, "vetro", "Glass")
	-- scalini dal fondo (z = 4) fino al pianerottolo (y = 6.4)
	local n = 9
	local z0, y0, z1, y1 = 4.2, 1.6, -1.4, 6.4
	for i = 0, n - 1 do
		local t = (i + 0.5) / n
		k:box({ 2.0, 0.15, 0.6 }, { 0, y0 + (y1 - y0) * t, z0 + (z1 - z0) * t }, nil, g, "DiamondPlate")
	end
	for s = -1, 1, 2 do
		bar(k, { s * 1.05, y0 - 0.2, z0 + 0.2 }, { s * 1.05, y1 - 0.2, z1 }, 0.15, 0.5, c, "Metal")
		bar(k, { s * 1.15, y0 + 1.4, z0 }, { s * 1.15, y1 + 1.4, z1 }, 0.1, 0.1, 3, "Metal")
		bar(k, { s * 1.15, y0, z0 }, { s * 1.15, y0 + 1.4, z0 }, 0.1, 0.1, 3, "Metal")
		-- puntoni sotto la rampa e ringhiera del pianerottolo
		bar(k, { s * 1.0, 1.4, -1.0 }, { s * 1.0, y1 - 0.3, -1.6 }, 0.25, 0.25, g, "Metal")
		bar(k, { s * 1.0, 1.4, 1.2 }, { s * 1.0, 3.6, 1.5 }, 0.25, 0.25, g, "Metal")
		k:box({ 0.1, 0.1, 2.4 }, { s * 1.15, y1 + 1.4, -2.6 }, nil, 3, "Metal")
		col(k, 1.4, 0.1, s * 1.15, y1, -3.7, 3, "Metal")
	end
	k:box({ 2.4, 0.3, 2.6 }, { 0, y1, -2.6 }, nil, c, "Metal")
	k:box({ 2.6, 0.12, 2.6 }, { 0, y1 + 2.6, -2.6 }, nil, c, "Metal")
	for s = -1, 1, 2 do
		col(k, 2.4, 0.12, s * 1.2, y1 + 0.2, -1.4, c, "Metal")
	end
	k:box({ 0.7, 0.3, 0.5 }, { 0, 3.5, -3.2 }, nil, "arancione", "Neon")
end

-- seggiovia: pilone d'acciaio con la traversa, le pulegge, le funi e due seggiolini appesi (uno sale, uno scende)
function STRUCT.ski_lift(k)
	local P = 2
	blk(k, 2.0, 0.6, 2.0, 0, 0, 0, "cemento", "Concrete")
	col(k, 9.0, 0.9, 0, 0.6, 0, P, "Metal")
	for i = 1, 4 do
		k:box({ 0.6, 0.08, 0.08 }, { 0, 0.6 + i * 1.8, -0.5 }, nil, "grigio_scuro", "Metal")
	end
	k:box({ 5.4, 0.5, 0.6 }, { 0, 9.4, 0 }, nil, P, "Metal")
	k:box({ 1.6, 0.3, 1.2 }, { 0, 9.8, 0 }, nil, P, "Metal")
	for s = -1, 1, 2 do
		k:box({ 0.4, 0.4, 2.2 }, { s * 2.4, 9.0, 0 }, nil, P, "Metal")
		k:cyl(0.2, 0.6, { s * 2.4, 8.75, -0.7 }, { 0, 0, 90 }, "grigio_scuro", "Metal")
		k:cyl(0.2, 0.6, { s * 2.4, 8.75, 0.7 }, { 0, 0, 90 }, "grigio_scuro", "Metal")
		for i = -1, 1 do
			k:cyl(4.7, 0.12, { s * 2.4, 8.5, i * 4.6 }, { 90, 0, 0 }, "nero", "Metal")
		end
	end
	-- seggiolini: braccio dalla fune, sedile, schienale, barra di sicurezza col poggiapiedi
	local chairs = { { 2.4, -5.2, 0 }, { -2.4, 5.2, 180 } }
	for i = 1, 2 do
		local q = chairs[i]
		local h = k:at({ q[1], 0, q[2] }, { 0, q[3], 0 })
		h:box({ 0.3, 0.35, 0.5 }, { 0, 8.5, 0 }, nil, "grigio_scuro", "Metal")
		h:box({ 0.15, 4.2, 0.15 }, { 0, 6.3, 0.5 }, nil, "grigio", "Metal")
		h:box({ 0.15, 0.15, 0.6 }, { 0, 8.3, 0.25 }, nil, "grigio", "Metal")
		h:box({ 2.6, 0.25, 0.15 }, { 0, 4.25, 0.5 }, nil, "grigio", "Metal")
		h:box({ 2.6, 0.25, 1.0 }, { 0, 3.3, 0.1 }, nil, 1, "Plastic")
		h:box({ 2.6, 1.1, 0.2 }, { 0, 3.95, 0.55 }, { -10, 0, 0 }, 1, "Plastic")
		h:box({ 2.3, 0.1, 0.1 }, { 0, 4.4, -0.6 }, nil, 3, "Metal")
		for s = -1, 1, 2 do
			h:box({ 0.1, 0.1, 1.1 }, { s * 1.15, 4.4, -0.05 }, nil, 3, "Metal")
		end
		h:box({ 0.1, 1.6, 0.1 }, { 0, 3.6, -0.6 }, nil, 3, "Metal")
		h:box({ 2.0, 0.1, 0.4 }, { 0, 2.8, -0.75 }, nil, 3, "Metal")
	end
end

R.structure = pick(STRUCT, "wall")

-- ======================================================= BUSH

local BUSH = {}

function BUSH.bush(k)
	k:ball(2.6, { 0, 1.3, 0 }, "foglia", "Grass")
	k:ball(2.1, { 1.2, 1, 0.4 }, "verde", "Grass")
	k:ball(2.1, { -1.2, 1, -0.2 }, "verde", "Grass")
	k:ball(1.8, { 0.3, 0.9, -1.1 }, "foglia", "Grass")
	k:ball(1.8, { -0.3, 1, 1.1 }, "foglia", "Grass")
	k:ball(1.6, { 0.2, 2.4, 0.1 }, "verde", "Grass")
	local b = { { 0.8, 1.6, -1.25 }, { -1.1, 1.4, -0.9 }, { 1.9, 1.1, -0.2 }, { -0.4, 2.2, -0.7 } }
	for i = 1, #b do
		k:ball(0.35, b[i], "rosso")
	end
end

function BUSH.hedge(k)
	for i = -1, 1 do
		blk(k, 2.5, 2.4 + (i % 2) * 0.15, 1.6, i * 2.45, 0, 0, "verde_scuro", "Grass")
		k:ball(0.5, { i * 2.45 + 0.6, 2.3, -0.75 }, "verde", "Grass")
	end
	k:ball(0.4, { -1.5, 1.4, -0.85 }, "bianco")
	k:ball(0.4, { 1.8, 0.9, -0.85 }, "rosa")
	k:ball(0.4, { 0.2, 1.7, -0.85 }, "bianco")
end

function BUSH.cactus(k)
	local G = "verde"
	k:cyl(0.3, 3, { 0, 0.15, 0 }, nil, "sabbia", "Sand")
	col(k, 3.6, 1, 0, 0, 0, G, "Grass")
	k:ball(1, { 0, 3.6, 0 }, G, "Grass")
	rod(k, { 0, 1.6, 0 }, { -1.1, 1.6, 0 }, 0.6, G, "Grass")
	col(k, 1.4, 0.6, -1.1, 1.6, 0, G, "Grass")
	k:ball(0.6, { -1.1, 3, 0 }, G, "Grass")
	rod(k, { 0, 2.2, 0 }, { 1, 2.2, 0 }, 0.55, G, "Grass")
	col(k, 1, 0.55, 1, 2.2, 0, G, "Grass")
	k:ball(0.55, { 1, 3.2, 0 }, G, "Grass")
	for i = 0, 5 do
		local a = math.rad(i * 60)
		k:box({ 0.06, 3.2, 0.06 }, { math.sin(a) * 0.5, 1.8, math.cos(a) * 0.5 }, nil, "verde_scuro")
	end
	k:ball(0.5, { 0.1, 4.1, 0 }, "rosa", "Neon")
	k:ball(0.4, { 1.4, 0.2, -0.8 }, "pietra")
end

function BUSH.flowerbed(k)
	blk(k, 4.4, 0.5, 2.6, 0, 0, 0, "terra", "Grass")
	blk(k, 4.6, 0.6, 0.2, 0, 0, -1.4, "legno", "Wood")
	blk(k, 4.6, 0.6, 0.2, 0, 0, 1.4, "legno", "Wood")
	blk(k, 0.2, 0.6, 2.6, -2.3, 0, 0, "legno", "Wood")
	blk(k, 0.2, 0.6, 2.6, 2.3, 0, 0, "legno", "Wood")
	local fc = { "rosso", "giallo", "rosa", "viola", "bianco", "arancione", "fucsia", "azzurro" }
	for i = 0, 7 do
		local x = -1.6 + (i % 4) * 1.05
		local z = (math.floor(i / 4) - 0.5) * 1.1
		local h = 1 + ((i * 3) % 4) * 0.25
		col(k, h, 0.1, x, 0.5, z, "verde")
		k:ball(0.6, { x, 0.5 + h, z }, fc[i + 1])
		k:ball(0.25, { x, 0.5 + h + 0.15, z - 0.2 }, "giallo")
	end
end

function BUSH.reeds(k)
	k:box({ 3.4, 0.1, 3 }, { 0, 0.05, 0 }, nil, "acqua", "Glass")
	local pts = { { -1, -0.6 }, { -0.4, 0.3 }, { 0.2, -0.3 }, { 0.8, 0.5 }, { 1.2, -0.7 }, { -1.3, 0.8 }, { 0.4, 1 }, { -0.2, -1.1 }, { 1.5, 0.2 } }
	for i = 1, #pts do
		local p = pts[i]
		local h = 2.6 + (i % 4) * 0.45
		local tx = p[1] * 1.2
		rod(k, { p[1], 0, p[2] }, { tx, h, p[2] * 1.2 }, 0.1, "oliva", "Grass")
		if i % 2 == 1 then
			rod(k, { tx * 0.98, h - 1, p[2] * 1.18 }, { tx, h - 0.3, p[2] * 1.2 }, 0.28, "marrone")
		end
	end
	k:box({ 1.6, 0.1, 0.3 }, { -0.6, 1.2, 0.2 }, { 0, 30, 50 }, "oliva", "Grass")
end

function BUSH.fern(k)
	for i = 0, 8 do
		local a = math.rad(i * 40)
		local cx, cz = math.sin(a), math.cos(a)
		local m = { cx * 1.4, 1.6 + (i % 2) * 0.3, cz * 1.4 }
		bar(k, { 0, 0.2, 0 }, m, 0.08, 0.7, (i % 2 == 0) and "verde" or "foglia", "Grass")
		bar(k, m, { cx * 2.9, 0.7, cz * 2.9 }, 0.08, 0.55, (i % 2 == 0) and "verde" or "foglia", "Grass")
	end
	k:ball(0.7, { 0, 0.3, 0 }, "verde_scuro", "Grass")
	k:ball(0.35, { 0.2, 2.2, 0.1 }, "verde_chiaro", "Grass")
	k:ball(0.3, { -0.3, 2, -0.2 }, "verde_chiaro", "Grass")
end

R.bush = pick(BUSH, "bush")

-- ======================================================= BOULDER

local BOULDER = {}

function BOULDER.boulder(k)
	k:ball(5, { 0, 2.3, 0 }, 1, "Slate")
	k:ball(4, { 1.8, 1.7, 0.6 }, 1, "Slate")
	k:ball(3.6, { -1.6, 1.5, -0.6 }, 1, "Slate")
	k:box({ 3, 2.4, 2.6 }, { 0.4, 3.2, -0.6 }, { 20, 35, 15 }, 1, "Slate")
	k:box({ 2.4, 2, 2.4 }, { -1.2, 2.6, 1 }, { -15, 10, 30 }, 1, "Slate")
	k:box({ 2, 1.6, 2 }, { 2.4, 1, -1 }, { 30, 45, 10 }, 1, "Slate")
	k:box({ 2, 0.2, 1.6 }, { -0.4, 4.6, 0.2 }, { 0, 20, 8 }, "verde", "Grass")
	k:ball(1, { 3, 0.4, -2 }, 1, "Slate")
end

function BOULDER.mountain(k)
	local M = 1
	hip(k:at({ 0, 0, 0 }, { 0, 45, 0 }), 11, 11, 12, 0, M, "Slate")
	hip(k:at({ 0, 0, 0 }, { 0, 45, 0 }), 4.3, 4.3, 4.6, 7.6, "neve", "Snow")
	hip(k:at({ 5, 0, 3 }, { 0, 20, 0 }), 8, 8, 8, 0, M, "Slate")
	hip(k:at({ 5, 0, 3 }, { 0, 20, 0 }), 2.4, 2.4, 2.4, 5.6, "neve", "Snow")
	hip(k:at({ -5, 0, 2 }, { 0, 60, 0 }), 6, 6, 5.4, 0, M, "Slate")
	for i = 0, 2 do
		local x = -4 + i * 2.4
		col(k, 0.6, 0.3, x, 0, -6, "corteccia")
		hip(k:at({ x, 0, -6 }), 1.4, 1.4, 2.2, 0.6, "verde_scuro", "Grass")
	end
end

function BOULDER.volcano(k)
	local c = "pietra_scura"
	col(k, 1.6, 10, 0, 0, 0, c, "Slate")
	col(k, 1.8, 8.4, 0, 1.6, 0, c, "Slate")
	col(k, 1.8, 6.8, 0, 3.4, 0, c, "Slate")
	col(k, 1.6, 5.4, 0, 5.2, 0, c, "Slate")
	col(k, 0.3, 4, 0, 6.6, 0, "lava", "Neon")
	bar(k, { 0.4, 6.8, -2.5 }, { 0.8, 0.6, -4.9 }, 0.3, 1, "lava", "Neon")
	bar(k, { -2.4, 6.8, 0.6 }, { -4.8, 0.6, 1.4 }, 0.3, 0.9, "lava", "Neon")
	bar(k, { 2, 6.8, 1.4 }, { 3.9, 0.6, 3.2 }, 0.3, 0.8, "lava", "Neon")
	k:ball(1, { 0.4, 7.1, 0.2 }, "fuoco", "Neon")
	k:fire({ 0, 7.6, 0 }, 4, "lava")
	k:smoke({ 0, 8.5, 0 }, 5, "fumo")
	k:light({ 0, 8, 0 }, "lava", 20, 3)
	k:box({ 1.2, 0.8, 1 }, { 4.6, 0.4, -3 }, { 10, 30, 0 }, c, "Slate")
end

function BOULDER.iceberg(k)
	local I = "ghiaccio"
	k:cyl(0.3, 9, { 0, 0.15, 0 }, nil, "acqua", "Glass")
	k:box({ 4, 5.6, 3.4 }, { 0, 2.8, 0 }, { 6, 20, 8 }, I, "Ice")
	k:box({ 3, 3.6, 3.2 }, { 2, 1.8, 1 }, { -10, 50, -6 }, "bianco", "Ice")
	k:box({ 3, 2.6, 2.6 }, { -2.2, 1.3, -0.5 }, { 8, -20, 12 }, I, "Ice")
	k:wedge({ 2.6, 2.6, 2.4 }, { 0.2, 6.6, 0.2 }, { 0, 30, 8 }, "bianco", "Ice")
	k:wedge({ 2, 1.6, 2 }, { 2.2, 4.4, 1.2 }, { 0, -60, 0 }, I, "Ice")
	k:box({ 1.6, 1, 1.4 }, { -3.4, 0.4, 2 }, { 0, 30, 15 }, "bianco", "Ice")
	k:box({ 1.2, 0.8, 1 }, { 3.4, 0.4, -2.4 }, { 10, 10, 0 }, I, "Ice")
end

function BOULDER.hill(k)
	local G = "erba"
	k:cyl(1.2, 12, { 0, 0.6, 0 }, nil, G, "Grass")
	k:cyl(1.2, 10, { 0, 1.8, 0 }, nil, G, "Grass")
	k:cyl(1, 7.6, { 0, 2.9, 0 }, nil, "verde", "Grass")
	k:cyl(0.8, 4.6, { 0, 3.8, 0 }, nil, "verde", "Grass")
	k:ball(3, { 0, 3.6, 0 }, "verde", "Grass")
	col(k, 1.6, 0.4, 2, 3.4, 1, "corteccia", "Wood")
	k:ball(1.8, { 2, 5.4, 1 }, "foglia", "Grass")
	col(k, 1.2, 0.35, -3.6, 2.4, 2, "corteccia", "Wood")
	k:ball(1.4, { -3.6, 4, 2 }, "foglia", "Grass")
	k:ball(1, { 3.8, 1.4, -3 }, "pietra", "Slate")
	k:ball(0.4, { -2, 1.3, -4.2 }, "giallo")
	k:ball(0.4, { -1.4, 2.5, -3.5 }, "bianco")
	k:ball(0.4, { 1, 2.5, -3.6 }, "rosa")
end

function BOULDER.cliff(k)
	local c = 1
	blk(k, 7, 2.8, 5.2, 0, 0, 0.4, c, "Slate")
	blk(k, 6.4, 2.8, 4.6, 0.4, 2.8, 0.8, c, "Slate")
	blk(k, 5.6, 2.2, 4, -0.2, 5.6, 1.2, c, "Slate")
	k:box({ 5.8, 0.4, 4.2 }, { -0.2, 7.9, 1.2 }, nil, "erba", "Grass")
	k:box({ 3, 1.6, 2 }, { -2.2, 3, -1.6 }, { 0, 10, 0 }, c, "Slate")
	k:box({ 2.4, 2.2, 1.6 }, { 2.2, 5.4, -1.2 }, { 0, -12, 5 }, c, "Slate")
	k:box({ 1.6, 1.2, 1.4 }, { -3, 0.5, -3 }, { 10, 30, 0 }, c, "Slate")
	k:box({ 1.2, 0.9, 1 }, { 2.2, 0.4, -3.2 }, { 0, 50, 10 }, c, "Slate")
	k:box({ 3.2, 0.3, 0.8 }, { 1, 2.9, -1.9 }, nil, "erba", "Grass")
	col(k, 1, 0.35, 1.4, 8.1, 2, "corteccia", "Wood")
	k:ball(1.6, { 1.4, 9.6, 2 }, "foglia", "Grass")
end

function BOULDER.stalagmite(k)
	local c = 1
	cone(k, 3, 6, 0, 5, c, "Slate")
	col(k, 1, 0.3, 0, 6, 0, c, "Slate")
	cone(k, 1.8, 3.4, 0, 4, c, "Slate", nil, 2.2, 0.6)
	cone(k, 1.4, 2.4, 0, 3, c, "Slate", nil, -1.8, -1)
	cone(k, 1, 1.4, 0, 2, c, "Slate", nil, 0.6, -2)
	k:ball(0.25, { 0, 7.3, 0 }, "acqua", "Glass")
end

function BOULDER.geode(k)
	k:ball(5, { 0, 2, 0 }, "pietra_scura", "Slate")
	k:box({ 3.4, 1.6, 3.4 }, { 0, 0.8, 0 }, { 0, 30, 0 }, "pietra_scura", "Slate")
	local cr = { { 0, 1, -0.4 }, { 0.6, 1, -0.9 }, { -0.7, 0.8, -0.8 }, { 0.2, 1, 0.4 }, { -0.6, 1, 0.3 }, { 0.9, 0.5, 0.1 }, { -0.4, 0.6, -1 }, { 0.3, 0.4, -1 } }
	for i = 1, #cr do
		local d = cr[i]
		local a = onSphere(0, 2.4, 0, 1.6, d[1], d[2], d[3])
		local b = onSphere(0, 2.4, 0, 3.6 + (i % 3) * 0.5, d[1], d[2], d[3])
		bar(k, a, b, 0.55, 0.55, (i % 2 == 0) and "viola" or "magia", "Neon", 0.15)
	end
	k:light({ 0, 4, -1 }, "magia", 12)
	k:sparkles({ 0, 4, 0 }, "magia")
end

function BOULDER.asteroid(k)
	local c = 1
	k:ball(6, { 0, 3.4, 0 }, c, "Slate")
	k:ball(3, { 2.4, 4.6, 0.6 }, c, "Slate")
	k:ball(2.8, { -2.2, 2.4, 0.8 }, c, "Slate")
	k:ball(2.4, { 0.4, 5.8, 1.2 }, c, "Slate")
	local cr = { { 0, 0.2, -1 }, { 0.6, 0.6, -0.7 }, { -0.7, -0.3, -0.6 }, { 0.8, -0.4, -0.4 }, { -0.4, 0.8, -0.4 } }
	for i = 1, #cr do
		local d = cr[i]
		k:ball(1.4 - (i % 2) * 0.4, onSphere(0, 3.4, 0, 2.75, d[1], d[2], d[3]), "pietra_scura", "Slate")
	end
	k:ball(0.8, { 4.6, 6, -1 }, c, "Slate")
	k:ball(0.6, { -4, 5.4, -1.4 }, c, "Slate")
	k:box({ 0.5, 0.4, 0.5 }, { 3.6, 1.2, -2.6 }, { 20, 30, 10 }, c, "Slate")
end

R.boulder = pick(BOULDER, "boulder")

return R
