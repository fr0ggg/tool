--[[
	Ricette dei modelli: GRANDI (edifici, natura, veicoli, pianeti, terreni).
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
local function hip(k, w, d, h, y, c, mat)
	k:cwedge({ w / 2, h, d / 2 }, { -w / 4, y + h / 2, d / 4 }, nil, c, mat)
	k:cwedge({ d / 2, h, w / 2 }, { w / 4, y + h / 2, d / 4 }, { 0, 90, 0 }, c, mat)
	k:cwedge({ w / 2, h, d / 2 }, { w / 4, y + h / 2, -d / 4 }, { 0, 180, 0 }, c, mat)
	k:cwedge({ d / 2, h, w / 2 }, { -w / 4, y + h / 2, -d / 4 }, { 0, -90, 0 }, c, mat)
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

return R
