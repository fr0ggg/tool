--[[
	Ricette dei modelli: OGGETTI (terza parte).
	Convenzione: il Root e' il centro della base (l'oggetto sta sopra y = 0), +Y su, davanti verso -Z.
	Eccezione: jetpack (e ali ecc.) si portano sulla schiena: Root = attacco sulla schiena, i pezzi
	stanno dietro (+Z) e si allargano di lato / in alto.
	Ogni ricetta: function(k, p) ... end  (k = kit, p.v = variante). Vedi Kit per i metodi di k.
]]

local R = {}

-- ============================================================ aiuti

-- sceglie la funzione della variante (sconosciuta o "" = la prima)
local function run(V, first, k, p)
	local f = V[p.v] or V[first]
	f(k, p)
end

-- cono a gradini di cilindri lungo +Y: base in pos, diametro d0 in basso e d1 in alto
local function cone(k, pos, h, d0, d1, n, c, m, t)
	local step = h / n
	for i = 0, n - 1 do
		local f = (i + 0.5) / n
		k:cyl(step * 1.02, d0 + (d1 - d0) * f, { pos[1], pos[2] + step * (i + 0.5), pos[3] }, nil, c, m, t)
	end
end

-- blocchi lungo un arco nel piano XY locale (centro nell'origine), angoli in gradi
local function arc(k, r, a0, a1, n, th, dp, c, m, t)
	local step = (a1 - a0) / n
	local len = 2 * r * math.sin(math.rad(math.abs(step)) / 2) + th * 0.5
	for i = 0, n - 1 do
		local a = a0 + step * (i + 0.5)
		local ra = math.rad(a)
		k:box({ th, len, dp }, { r * math.cos(ra), r * math.sin(ra), 0 }, { 0, 0, a }, c, m, t)
	end
end

-- anello di blocchi (nel piano XY del sotto-kit: guarda verso -Z se rot = nil)
local function ring(k, pos, rot, r, th, dp, n, c, m, t)
	arc(k:at(pos, rot), r, 0, 360, n, th, dp, c, m, t)
end

-- anello di sfere (ciambelle, toroidi)
local function balls(k, pos, rot, r, d, n, c, m, t)
	local s = k:at(pos, rot)
	for i = 0, n - 1 do
		local a = math.rad(i * 360 / n)
		s:ball(d, { r * math.cos(a), r * math.sin(a), 0 }, c, m, t)
	end
end

-- punta simmetrica nel piano XY (due cunei): base in pos, punta verso +Y
local function tip(k, pos, w, h, d, c, m, t)
	k:wedge({ d, h, w / 2 }, { pos[1] - w / 4, pos[2] + h / 2, pos[3] }, { 0, 90, 0 }, c, m, t)
	k:wedge({ d, h, w / 2 }, { pos[1] + w / 4, pos[2] + h / 2, pos[3] }, { 0, -90, 0 }, c, m, t)
end

-- trapezio nel piano XY: base in pos, larghezza wb in basso e wt in alto, spessore d
local function trap(k, pos, h, wb, wt, d, c, m, t)
	local w = math.min(wb, wt)
	local e = math.abs(wb - wt) / 2
	local y = pos[2] + h / 2
	if w > 0.01 then
		k:box({ w, h, d }, { pos[1], y, pos[3] }, nil, c, m, t)
	end
	if e > 0.01 then
		local fx = 0
		if wt > wb then
			fx = 180
		end
		k:wedge({ d, h, e }, { pos[1] + w / 2 + e / 2, y, pos[3] }, { fx, -90, 0 }, c, m, t)
		k:wedge({ d, h, e }, { pos[1] - w / 2 - e / 2, y, pos[3] }, { fx, 90, 0 }, c, m, t)
	end
end

-- ottagono nel piano XY (quattro strisce), largo W
local function octagon(k, pos, W, d, c, m, t)
	for i = 0, 3 do
		k:box({ W, W * 0.4142, d }, pos, { 0, 0, i * 45 }, c, m, t)
	end
end

-- sotto-kit con l'asse +Y che punta verso (inclinazione tilt dalla verticale, azimut yaw)
local function radial(k, center, yaw, tilt)
	return k:at(center, { 0, yaw, tilt })
end

-- disco che guarda verso -Z
local function disc(k, pos, d, th, c, m, t)
	return k:cyl(th, d, pos, { 90, 0, 0 }, c, m, t)
end

-- blocco da a a b nel piano XY (z = a[3] o 0)
local function seg(k, a, b, th, dp, c, m, t)
	local dx = b[1] - a[1]
	local dy = b[2] - a[2]
	local len = math.sqrt(dx * dx + dy * dy)
	return k:box({ th, len + th * 0.5, dp }, { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, a[3] or 0 }, { 0, 0, math.deg(math.atan2(dy, dx)) - 90 }, c, m, t)
end

-- salsicciotto (cilindro con le punte tonde) lungo l'asse Y del sotto-kit; caps = 1 solo in alto
local function saus(k, pos, rot, len, d, c, m, caps)
	local s = k:at(pos, rot)
	s:cyl(len, d, { 0, 0, 0 }, nil, c, m)
	s:ball(d, { 0, len / 2, 0 }, c, m)
	if caps ~= 1 then
		s:ball(d, { 0, -len / 2, 0 }, c, m)
	end
end

-- triangolo rettangolo nel piano XY: angolo retto in F, altri vertici A e W (z = F[3] o 0)
local function rtri(k, F, A, W, t, c, m, tr)
	local ux = A[1] - F[1]
	local uy = A[2] - F[2]
	local vx = W[1] - F[1]
	local vy = W[2] - F[2]
	local d = math.sqrt(ux * ux + uy * uy)
	local h = math.sqrt(vx * vx + vy * vy)
	if d < 0.02 or h < 0.02 then
		return
	end
	local cx = F[1] + ux / 2 + vx / 2
	local cy = F[2] + uy / 2 + vy / 2
	ux = ux / d
	uy = uy / d
	local th = 0
	local ry = 90
	if ux * vy - uy * vx > 0 then
		th = math.deg(math.atan2(uy, ux))
		ry = -90
	else
		th = math.deg(math.atan2(-uy, -ux))
	end
	k:at({ cx, cy, F[3] or 0 }, { 0, 0, th }):wedge({ t, h, d }, nil, { 0, ry, 0 }, c, m, tr)
end

-- triangolo qualsiasi nel piano XY (due cunei), spessore t
local function tri(k, A, B, C, t, c, m, tr)
	local function d2(P, Q)
		return (P[1] - Q[1]) ^ 2 + (P[2] - Q[2]) ^ 2
	end
	-- il lato piu' lungo fa da base (BC)
	if d2(A, B) > d2(B, C) and d2(A, B) >= d2(A, C) then
		A, B, C = C, A, B
	elseif d2(A, C) > d2(B, C) then
		A, B, C = B, C, A
	end
	local bx = C[1] - B[1]
	local by = C[2] - B[2]
	local f = ((A[1] - B[1]) * bx + (A[2] - B[2]) * by) / (bx * bx + by * by)
	local F = { B[1] + bx * f, B[2] + by * f, A[3] or 0 }
	rtri(k, F, B, A, t, c, m, tr)
	rtri(k, F, C, A, t, c, m, tr)
end

-- ============================================================ BOMBE

local BOMB = {}

function BOMB.bomb(k)
	k:ball(1.3, { 0, 0.65, 0 }, 1, "Metal")
	k:ball(0.25, { -0.3, 0.95, -0.42 }, "grigio", "Metal")
	k:cyl(0.22, 0.45, { 0, 1.35, 0 }, nil, 2, "Metal")
	k:cyl(0.4, 0.08, { 0.07, 1.62, 0 }, { 0, 0, -20 }, "beige", "Fabric")
	k:ball(0.14, { 0.14, 1.82, 0 }, "fiamma", "Neon")
	k:sparkles({ 0.14, 1.85, 0 }, "fiamma")
end

function BOMB.grenade(k)
	k:ball(0.8, { 0, 0.4, 0 }, 1)
	k:cyl(0.4, 0.8, { 0, 0.6, 0 }, nil, 1)
	k:ball(0.8, { 0, 0.8, 0 }, 1)
	k:cyl(0.06, 0.84, { 0, 0.45, 0 }, nil, 2)
	k:cyl(0.06, 0.84, { 0, 0.75, 0 }, nil, 2)
	k:box({ 0.84, 0.9, 0.06 }, { 0, 0.6, 0 }, nil, 2)
	k:box({ 0.06, 0.9, 0.84 }, { 0, 0.6, 0 }, nil, 2)
	k:cyl(0.25, 0.32, { 0, 1.27, 0 }, nil, "grigio", "Metal")
	k:box({ 0.12, 0.75, 0.14 }, { 0.3, 1.0, 0 }, { 0, 0, -12 }, "grigio", "Metal")
	ring(k, { -0.25, 1.32, 0 }, { 0, 90, 0 }, 0.13, 0.04, 0.04, 6, "argento", "Metal")
end

function BOMB.dynamite(k)
	local xs = { { -0.34, -0.1 }, { 0, -0.1 }, { 0.34, -0.1 }, { -0.17, 0.2 }, { 0.17, 0.2 } }
	for i = 1, #xs do
		k:cyl(1.4, 0.34, { xs[i][1], 0.7, xs[i][2] }, nil, 1)
		k:cyl(0.04, 0.3, { xs[i][1], 1.41, xs[i][2] }, nil, 2)
	end
	k:box({ 1.08, 0.16, 0.7 }, { 0, 0.35, 0.05 }, nil, "nero", "Fabric")
	k:box({ 1.08, 0.16, 0.7 }, { 0, 1.05, 0.05 }, nil, "nero", "Fabric")
	k:cyl(0.35, 0.06, { 0.04, 1.58, -0.1 }, { 0, 0, -15 }, "beige", "Fabric")
	k:cyl(0.25, 0.06, { 0.16, 1.82, -0.1 }, { 0, 0, -45 }, "beige", "Fabric")
	k:ball(0.13, { 0.26, 1.92, -0.1 }, "fiamma", "Neon")
	k:sparkles({ 0.26, 1.95, -0.1 }, "fiamma")
end

function BOMB.mine(k)
	local c = { 0, 0.95, 0 }
	k:ball(1.25, c, 1, "Metal")
	k:cyl(0.12, 1.3, c, nil, "nero", "Metal")
	local dirs = { { 0, 0 }, { 45, 55 }, { 135, 55 }, { 225, 55 }, { 315, 55 }, { 0, 100 }, { 90, 100 }, { 180, 100 }, { 270, 100 } }
	for i = 1, #dirs do
		local s = radial(k, c, dirs[i][1], dirs[i][2])
		s:cyl(0.3, 0.1, { 0, 0.7, 0 }, nil, "grigio", "Metal")
		s:ball(0.15, { 0, 0.86, 0 }, 2, "Metal")
	end
	k:cyl(0.3, 0.12, { 0, 0.2, 0 }, nil, "ferro", "Metal")
	k:box({ 0.7, 0.1, 0.7 }, { 0, 0.05, 0 }, nil, "ferro", "Metal")
end

function BOMB.nuke(k)
	local b = k:at({ 0, 0.78, 0 }, { 90, 0, 0 }) -- asse +Y locale = dietro (+Z)
	b:cyl(1.6, 1.5, { 0, 0, 0 }, nil, 1, "Metal")
	b:ball(1.5, { 0, -0.8, 0 }, 1, "Metal")
	cone(b, { 0, 0.8, 0 }, 0.7, 1.4, 0.6, 3, 1, "Metal")
	b:cyl(0.22, 1.54, { 0, -0.35, 0 }, nil, "giallo")
	b:cyl(0.12, 1.54, { 0, 0.55, 0 }, nil, "nero")
	b:box({ 1.5, 0.8, 0.07 }, { 0, 1.35, 0 }, nil, 2, "Metal")
	b:box({ 0.07, 0.8, 1.5 }, { 0, 1.35, 0 }, nil, 2, "Metal")
	b:cyl(0.06, 0.25, { 0, -1.55, 0 }, nil, "grigio_scuro", "Metal")
	-- simbolo radioattivo sul fianco
	k:cyl(0.04, 0.42, { 0.76, 0.95, -0.35 }, { 0, 0, 90 }, "giallo")
	k:ball(0.12, { 0.78, 0.95, -0.35 }, "nero")
	k:box({ 1.1, 0.24, 0.3 }, { 0, 0.12, -0.45 }, nil, "grigio_scuro", "Metal")
	k:box({ 1.1, 0.24, 0.3 }, { 0, 0.12, 0.45 }, nil, "grigio_scuro", "Metal")
end

function BOMB.c4(k)
	for i = -1, 1 do
		k:box({ 0.4, 0.42, 1.0 }, { i * 0.42, 0.21, 0 }, nil, "beige")
	end
	k:box({ 1.32, 0.44, 0.12 }, { 0, 0.21, -0.28 }, nil, "nero", "Fabric")
	k:box({ 1.32, 0.44, 0.12 }, { 0, 0.21, 0.28 }, nil, "nero", "Fabric")
	k:box({ 0.7, 0.14, 0.42 }, { 0, 0.49, -0.05 }, nil, "nero")
	k:box({ 0.5, 0.03, 0.22 }, { 0, 0.57, -0.08 }, nil, "neon_rosso", "Neon")
	k:box({ 0.05, 0.05, 0.6 }, { 0.22, 0.52, 0.3 }, { 25, 0, 0 }, "rosso")
	k:box({ 0.05, 0.05, 0.6 }, { -0.22, 0.52, 0.3 }, { 25, 0, 0 }, "blu")
	k:cyl(0.35, 0.04, { 0.28, 0.72, -0.05 }, nil, "nero")
	k:light({ 0, 0.7, -0.1 }, "neon_rosso", 4, 1)
end

function BOMB.firework(k)
	k:box({ 1.3, 0.8, 1.3 }, { 0, 0.4, 0 }, nil, 1)
	k:box({ 1.32, 0.15, 1.32 }, { 0, 0.55, 0 }, nil, 3)
	k:box({ 1.32, 0.1, 1.32 }, { 0, 0.2, 0 }, nil, 2)
	local cols = { "giallo", "azzurro", "verde", "rosa", "giallo", "viola", "arancione", "bianco", "azzurro" }
	local n = 1
	for x = -1, 1 do
		for z = -1, 1 do
			k:cyl(0.12, 0.3, { x * 0.4, 0.86, z * 0.4 }, nil, cols[n])
			n = n + 1
		end
	end
	k:cyl(0.4, 0.06, { 0.7, 0.45, -0.5 }, { 0, 0, -60 }, "verde_scuro", "Fabric")
	k:sparkles({ 0, 1.2, 0 }, "giallo")
end

function BOMB.cherry(k)
	k:ball(0.85, { 0, 0.43, 0 }, 1)
	k:ball(0.2, { -0.18, 0.62, -0.28 }, "bianco", nil, 0.4)
	k:cyl(0.45, 0.07, { 0.06, 1.02, 0 }, { 0, 0, -18 }, 2, "Fabric")
	k:box({ 0.3, 0.04, 0.16 }, { -0.1, 0.92, 0 }, { 0, 0, 25 }, "verde")
	k:ball(0.12, { 0.14, 1.25, 0 }, "fiamma", "Neon")
	k:sparkles({ 0.14, 1.28, 0 }, "fiamma")
end

function R.bomb(k, p)
	run(BOMB, "bomb", k, p)
end

-- ============================================================ MISSILI

local MISSILE = {}

local function fins(k, y, h, w, n, th, c, m, r)
	for i = 0, n - 1 do
		local s = k:at({ 0, 0, 0 }, { 0, i * 360 / n, 0 })
		s:wedge({ th, h, w }, { 0, y + h / 2, -(r + w / 2) }, nil, c, m)
	end
end

function MISSILE.missile(k)
	k:cyl(2.8, 0.6, { 0, 1.7, 0 }, nil, 3, "Metal")
	cone(k, { 0, 3.1, 0 }, 0.9, 0.56, 0.12, 4, 1, "Metal")
	cone(k, { 0, 0.02, 0 }, 0.3, 0.46, 0.36, 2, "grigio_scuro", "Metal")
	k:cyl(0.15, 0.62, { 0, 2.6, 0 }, nil, 1)
	k:cyl(0.15, 0.62, { 0, 1.0, 0 }, nil, 1)
	fins(k, 0.15, 0.9, 0.5, 4, 0.06, 1, "Metal", 0.3)
	fins(k, 2.0, 0.4, 0.25, 4, 0.05, 1, "Metal", 0.3)
	k:fire({ 0, -0.1, 0 }, 1.5)
end

function MISSILE.rocket_small(k)
	k:cyl(1.3, 1.0, { 0, 1.15, 0 }, nil, "bianco")
	cone(k, { 0, 1.8, 0 }, 0.9, 0.95, 0.15, 4, 1)
	cone(k, { 0, 0.15, 0 }, 0.35, 0.6, 0.9, 2, "grigio_scuro", "Metal")
	disc(k, { 0, 1.3, -0.5 }, 0.42, 0.06, 2)
	disc(k, { 0, 1.3, -0.53 }, 0.3, 0.04, "vetro", "Glass")
	for i = 0, 2 do
		local s = k:at({ 0, 0, 0 }, { 0, i * 120 + 60, 0 })
		s:wedge({ 0.1, 1.0, 0.5 }, { 0, 0.5, -0.72 }, nil, 1)
	end
	k:cyl(0.1, 1.02, { 0, 0.62, 0 }, nil, 1)
	k:fire({ 0, 0.05, 0 }, 1.2)
end

function MISSILE.torpedo(k)
	local b = k:at({ 0, 1.0, 0 }, { 90, 0, 0 }) -- +Y locale = dietro
	b:cyl(2.6, 1.0, { 0, 0, 0 }, nil, 1, "Metal")
	b:ball(1.0, { 0, -1.3, 0 }, 1, "Metal")
	cone(b, { 0, 1.3, 0 }, 0.5, 0.95, 0.4, 3, 1, "Metal")
	b:cyl(0.12, 1.03, { 0, -0.9, 0 }, nil, "giallo")
	b:box({ 1.3, 0.35, 0.05 }, { 0, 1.55, 0 }, nil, 2, "Metal")
	b:box({ 0.05, 0.35, 1.3 }, { 0, 1.55, 0 }, nil, 2, "Metal")
	b:cyl(0.15, 0.15, { 0, 1.9, 0 }, nil, "grigio_scuro", "Metal")
	for i = 0, 2 do
		local s = b:at({ 0, 2.0, 0 }, { 0, i * 120, 0 })
		s:box({ 0.55, 0.05, 0.16 }, { 0.3, 0, 0 }, { 25, 0, 0 }, "bronzo", "Metal")
	end
	k:box({ 1.1, 0.5, 0.3 }, { 0, 0.25, -0.7 }, nil, "legno", "Wood")
	k:box({ 1.1, 0.5, 0.3 }, { 0, 0.25, 0.7 }, nil, "legno", "Wood")
end

function MISSILE.firework_big(k)
	k:cyl(2.8, 0.1, { 0.3, 1.4, 0 }, nil, "legno", "Wood")
	k:cyl(1.4, 0.55, { 0, 2.35, 0 }, nil, 1)
	for i = 0, 2 do
		k:cyl(0.12, 0.57, { 0, 1.9 + i * 0.42, 0 }, nil, 3)
	end
	cone(k, { 0, 3.05, 0 }, 0.75, 0.6, 0.1, 3, 2)
	k:box({ 0.08, 0.6, 0.08 }, { 0.34, 2.9, 0 }, nil, "nero")
	k:cyl(0.4, 0.06, { 0, 1.48, 0 }, nil, "verde_scuro", "Fabric")
	k:ball(0.1, { 0, 1.27, 0 }, "fiamma", "Neon")
	k:sparkles({ 0, 1.25, 0 }, "giallo")
end

function R.missile(k, p)
	run(MISSILE, "missile", k, p)
end

-- ============================================================ CALAMITA

function R.magnet(k, p)
	local c = { 0, 0.65, 0 }
	arc(k:at(c), 0.45, 180, 360, 8, 0.4, 0.4, 1)
	k:box({ 0.4, 0.6, 0.4 }, { -0.45, 0.95, 0 }, nil, 1)
	k:box({ 0.4, 0.6, 0.4 }, { 0.45, 0.95, 0 }, nil, 1)
	k:box({ 0.42, 0.3, 0.42 }, { -0.45, 1.4, 0 }, nil, 2, "Metal")
	k:box({ 0.42, 0.3, 0.42 }, { 0.45, 1.4, 0 }, nil, 2, "Metal")
	k:box({ 0.2, 0.05, 0.02 }, { -0.45, 0.95, -0.21 }, nil, "bianco")
	k:box({ 0.2, 0.05, 0.02 }, { 0.45, 0.95, -0.21 }, nil, "bianco")
	k:box({ 0.05, 0.2, 0.02 }, { 0.45, 0.95, -0.21 }, nil, "bianco")
	k:sparkles({ 0, 1.6, 0 }, "azzurro")
end

-- ============================================================ ELETTRODOMESTICI

local APP = {}

function APP.fan(k)
	k:cyl(0.12, 1.2, { 0, 0.06, 0 }, nil, 1)
	k:cyl(1.65, 0.12, { 0, 0.9, 0 }, nil, 1, "Metal")
	k:box({ 0.36, 0.36, 0.6 }, { 0, 1.85, 0.2 }, nil, 1)
	disc(k, { 0, 1.85, -0.22 }, 0.26, 0.2, 3)
	for i = 0, 3 do
		local s = k:at({ 0, 1.85, -0.25 }, { 0, 0, i * 90 + 20 })
		s:box({ 0.3, 0.55, 0.03 }, { 0, 0.36, 0 }, { 0, 20, 0 }, 2, nil, 0.1)
	end
	ring(k, { 0, 1.85, -0.25 }, nil, 0.76, 0.05, 0.05, 12, 1, "Metal")
	k:box({ 1.5, 0.04, 0.04 }, { 0, 1.85, -0.32 }, nil, 1, "Metal")
	k:box({ 0.04, 1.5, 0.04 }, { 0, 1.85, -0.32 }, nil, 1, "Metal")
	k:box({ 0.3, 0.06, 0.3 }, { 0.3, 0.14, -0.2 }, nil, 3)
end

function APP.vacuum(k)
	k:box({ 1.2, 0.3, 0.75 }, { 0, 0.2, -0.3 }, nil, 2)
	k:box({ 1.1, 0.06, 0.06 }, { 0, 0.2, -0.69 }, nil, "nero")
	k:cyl(0.12, 0.34, { -0.62, 0.17, 0.05 }, { 0, 0, 90 }, "gomma")
	k:cyl(0.12, 0.34, { 0.62, 0.17, 0.05 }, { 0, 0, 90 }, "gomma")
	k:box({ 0.7, 1.4, 0.45 }, { 0, 1.1, 0.12 }, { -10, 0, 0 }, 1)
	k:cyl(0.8, 0.42, { 0, 1.05, -0.12 }, { -10, 0, 0 }, "vetro", "Glass")
	k:cyl(0.6, 0.3, { 0, 1.05, -0.12 }, { -10, 0, 0 }, "grigio", nil, 0.3)
	k:cyl(0.9, 0.12, { 0, 2.2, 0.32 }, { -10, 0, 0 }, "grigio", "Metal")
	k:box({ 0.5, 0.14, 0.14 }, { 0, 2.68, 0.4 }, nil, 2)
	k:box({ 0.12, 0.25, 0.1 }, { 0, 2.55, 0.4 }, nil, 2)
	k:box({ 0.15, 0.1, 0.05 }, { 0, 1.65, -0.08 }, { -10, 0, 0 }, 3, "Neon")
end

function APP.blender(k)
	k:box({ 0.85, 0.55, 0.85 }, { 0, 0.28, 0 }, nil, 2)
	for i = -1, 1 do
		k:box({ 0.14, 0.08, 0.04 }, { i * 0.22, 0.25, -0.44 }, nil, 3)
	end
	cone(k, { 0, 0.55, 0 }, 1.0, 0.55, 0.78, 3, 1, "Glass")
	k:cyl(0.5, 0.52, { 0, 0.85, 0 }, nil, "fragola", nil, 0.15)
	k:cyl(0.1, 0.82, { 0, 1.6, 0 }, nil, 2)
	k:cyl(0.15, 0.25, { 0, 1.72, 0 }, nil, 2)
	k:box({ 0.12, 0.75, 0.14 }, { 0.55, 1.05, 0 }, nil, 2)
	k:box({ 0.2, 0.1, 0.12 }, { 0.42, 1.38, 0 }, nil, 2)
	k:box({ 0.2, 0.1, 0.12 }, { 0.42, 0.72, 0 }, nil, 2)
	k:box({ 0.4, 0.03, 0.06 }, { 0, 0.62, 0 }, { 0, 30, 0 }, 3, "Metal")
end

function APP.toaster(k)
	k:box({ 1.25, 0.08, 0.8 }, { 0, 0.04, 0 }, nil, "nero")
	k:box({ 1.2, 0.7, 0.75 }, { 0, 0.43, 0 }, nil, 1, "Metal")
	k:cyl(1.2, 0.3, { 0, 0.78, 0 }, { 0, 0, 90 }, 1, "Metal")
	k:box({ 1.2, 0.3, 0.45 }, { 0, 0.78, 0 }, nil, 1, "Metal")
	k:box({ 0.85, 0.04, 0.12 }, { 0, 0.94, -0.13 }, nil, "nero")
	k:box({ 0.85, 0.04, 0.12 }, { 0, 0.94, 0.13 }, nil, "nero")
	k:box({ 0.7, 0.45, 0.08 }, { 0, 1.05, -0.13 }, nil, "pane")
	k:box({ 0.7, 0.45, 0.08 }, { 0, 1.0, 0.13 }, nil, "pane")
	k:box({ 0.74, 0.06, 0.1 }, { 0, 1.28, -0.13 }, nil, "caramello")
	k:box({ 0.08, 0.1, 0.18 }, { 0.64, 0.6, 0 }, nil, "nero")
	disc(k, { 0.3, 0.3, -0.38 }, 0.16, 0.05, 2)
end

function APP.microwave(k)
	k:box({ 1.8, 1.1, 1.2 }, { 0, 0.6, 0 }, nil, 1)
	k:box({ 1.3, 0.95, 0.04 }, { -0.22, 0.6, -0.61 }, nil, 2)
	k:box({ 1.05, 0.7, 0.03 }, { -0.25, 0.6, -0.635 }, nil, "nero", "Glass", 0.15)
	k:box({ 0.06, 0.7, 0.08 }, { 0.36, 0.6, -0.66 }, nil, 3)
	k:box({ 0.42, 0.95, 0.04 }, { 0.66, 0.6, -0.61 }, nil, "nero")
	k:box({ 0.3, 0.12, 0.02 }, { 0.66, 0.92, -0.635 }, nil, "neon_verde", "Neon")
	for r = 0, 2 do
		for c = 0, 1 do
			k:box({ 0.1, 0.08, 0.03 }, { 0.6 + c * 0.13, 0.68 - r * 0.14, -0.64 }, nil, "grigio_chiaro")
		end
	end
	k:box({ 0.2, 0.06, 0.2 }, { -0.7, 0.03, 0 }, nil, "nero")
	k:box({ 0.2, 0.06, 0.2 }, { 0.7, 0.03, 0 }, nil, "nero")
end

function APP.hairdryer(k)
	k:box({ 0.26, 0.8, 0.3 }, { 0, 0.45, 0.12 }, { -15, 0, 0 }, 1)
	k:cyl(0.95, 0.52, { 0, 1.0, -0.05 }, { 90, 0, 0 }, 1)
	disc(k, { 0, 1.0, 0.43 }, 0.46, 0.04, "nero")
	cone(k:at({ 0, 1.0, -0.52 }, { -90, 0, 0 }), { 0, 0, 0 }, 0.3, 0.42, 0.28, 2, 2)
	k:box({ 0.08, 0.15, 0.1 }, { 0, 0.68, -0.05 }, { -15, 0, 0 }, 3)
	k:cyl(0.4, 0.06, { 0, 0.02, 0.35 }, { 90, 0, 0 }, "nero")
end

function APP.iron(k)
	k:box({ 0.7, 0.12, 0.6 }, { 0, 0.06, 0.25 }, nil, 2, "Metal")
	k:wedge({ 0.12, 0.35, 0.55 }, { 0.175, 0.06, -0.325 }, { 0, 0, -90 }, 2, "Metal")
	k:wedge({ 0.12, 0.35, 0.55 }, { -0.175, 0.06, -0.325 }, { 0, 0, 90 }, 2, "Metal")
	k:box({ 0.6, 0.3, 0.55 }, { 0, 0.27, 0.25 }, nil, 1)
	k:wedge({ 0.4, 0.3, 0.45 }, { 0, 0.27, -0.25 }, nil, 1)
	k:box({ 0.16, 0.12, 0.75 }, { 0, 0.78, 0.12 }, nil, 2)
	k:box({ 0.16, 0.4, 0.12 }, { 0, 0.56, -0.2 }, { 20, 0, 0 }, 2)
	k:box({ 0.16, 0.4, 0.12 }, { 0, 0.58, 0.45 }, nil, 2)
	disc(k, { 0, 0.32, -0.04 }, 0.15, 0.03, 3)
	k:smoke({ 0, 0.05, -0.5 }, 0.8, "bianco")
end

function APP.kettle(k)
	k:cyl(0.12, 1.05, { 0, 0.06, 0 }, nil, "nero")
	cone(k, { 0, 0.12, 0 }, 0.9, 0.95, 0.72, 3, 1, "Metal")
	k:cyl(0.08, 0.6, { 0, 1.05, 0 }, nil, 2)
	k:ball(0.16, { 0, 1.12, 0 }, 2)
	k:cyl(0.5, 0.16, { 0, 0.72, -0.58 }, { -50, 0, 0 }, 1, "Metal")
	k:box({ 0.12, 0.7, 0.15 }, { 0, 0.62, 0.65 }, nil, 2)
	k:box({ 0.12, 0.12, 0.3 }, { 0, 0.95, 0.5 }, nil, 2)
	k:box({ 0.12, 0.12, 0.3 }, { 0, 0.3, 0.5 }, nil, 2)
	k:box({ 0.08, 0.08, 0.05 }, { 0, 0.25, -0.47 }, nil, "neon_blu", "Neon")
end

function APP.radio(k)
	k:box({ 1.6, 1.0, 0.6 }, { 0, 0.55, 0 }, nil, 1, "Wood")
	disc(k, { -0.38, 0.55, -0.3 }, 0.72, 0.04, "grigio_scuro", "Fabric")
	disc(k, { -0.38, 0.55, -0.32 }, 0.2, 0.03, "nero")
	k:box({ 0.55, 0.3, 0.03 }, { 0.42, 0.72, -0.31 }, nil, 2)
	k:box({ 0.03, 0.26, 0.02 }, { 0.38, 0.72, -0.33 }, nil, "rosso")
	disc(k, { 0.3, 0.32, -0.33 }, 0.16, 0.08, 3)
	disc(k, { 0.55, 0.32, -0.33 }, 0.16, 0.08, 3)
	k:box({ 0.12, 0.3, 0.12 }, { -0.45, 1.2, 0 }, nil, "nero")
	k:box({ 0.12, 0.3, 0.12 }, { 0.45, 1.2, 0 }, nil, "nero")
	k:box({ 1.02, 0.1, 0.14 }, { 0, 1.35, 0 }, nil, "nero")
	k:cyl(1.3, 0.05, { 0.6, 1.6, 0.15 }, { 0, 0, -20 }, "argento", "Metal")
	k:box({ 1.5, 0.06, 0.5 }, { 0, 0.03, 0 }, nil, "nero")
end

function APP.speaker(k)
	k:box({ 1.1, 1.9, 0.9 }, { 0, 1.0, 0 }, nil, 1)
	disc(k, { 0, 0.68, -0.45 }, 0.82, 0.04, "nero")
	disc(k, { 0, 0.68, -0.47 }, 0.68, 0.04, 2)
	disc(k, { 0, 0.68, -0.5 }, 0.25, 0.04, 3)
	disc(k, { 0, 1.45, -0.45 }, 0.42, 0.04, "nero")
	disc(k, { 0, 1.45, -0.48 }, 0.22, 0.04, 2)
	k:box({ 0.5, 0.05, 0.02 }, { 0, 1.82, -0.46 }, nil, 3, "Neon")
	k:box({ 0.2, 0.06, 0.2 }, { -0.4, 0.03, -0.3 }, nil, "gomma")
	k:box({ 0.2, 0.06, 0.2 }, { 0.4, 0.03, -0.3 }, nil, "gomma")
end

function APP.printer(k)
	k:box({ 1.6, 0.6, 1.1 }, { 0, 0.32, 0 }, nil, 1)
	k:box({ 1.62, 0.06, 1.12 }, { 0, 0.04, 0 }, nil, 2)
	k:box({ 1.0, 0.04, 0.55 }, { 0, 0.75, 0.6 }, { 35, 0, 0 }, 2)
	k:box({ 0.85, 0.65, 0.02 }, { 0, 0.92, 0.5 }, { -20, 0, 0 }, "carta")
	k:box({ 1.1, 0.06, 0.05 }, { 0, 0.42, -0.56 }, nil, "nero")
	k:box({ 0.85, 0.02, 0.6 }, { 0, 0.37, -0.82 }, { -8, 0, 0 }, "carta")
	k:box({ 0.6, 0.03, 0.04 }, { 0, 0.39, -0.75 }, { -8, 0, 0 }, "grigio_scuro")
	k:box({ 0.5, 0.03, 0.04 }, { -0.05, 0.4, -0.9 }, { -8, 0, 0 }, "grigio_scuro")
	k:box({ 0.3, 0.02, 0.15 }, { 0.5, 0.63, -0.35 }, nil, "neon_blu", "Neon")
	k:box({ 0.08, 0.04, 0.08 }, { 0.3, 0.63, -0.35 }, nil, 3)
end

-- registratore di cassa: cassetto, tastiera inclinata, display sul paletto, rotolo dello scontrino
function APP.register(k)
	k:box({ 1.7, 0.45, 1.3 }, { 0, 0.225, 0 }, nil, 1)
	k:box({ 1.4, 0.3, 0.9 }, { 0, 0.22, -0.32 }, nil, 2)
	k:box({ 0.4, 0.06, 0.06 }, { 0, 0.25, -0.79 }, nil, 3, "Metal")
	for i = 0, 3 do
		disc(k, { -0.45 + i * 0.3, 0.38, -0.55 }, 0.16, 0.04, "oro", "Metal")
	end
	k:box({ 1.7, 0.4, 0.75 }, { 0, 0.62, 0.27 }, nil, 1)
	k:wedge({ 1.7, 0.35, 0.55 }, { 0, 0.62, -0.38 }, { 0, 180, 0 }, 1)
	local kp = k:at({ 0, 0.82, -0.36 }, { 32, 0, 0 })
	for r = 0, 2 do
		for c = 0, 3 do
			local cc = "grigio_chiaro"
			if c == 3 then
				cc = 3
			end
			kp:box({ 0.2, 0.06, 0.12 }, { -0.4 + c * 0.27, 0, -0.15 + r * 0.16 }, nil, cc)
		end
	end
	k:box({ 0.1, 0.5, 0.1 }, { 0, 1.05, 0.45 }, nil, 2)
	local d = k:at({ 0, 1.42, 0.45 }, { -10, 0, 0 })
	d:box({ 1.0, 0.36, 0.18 }, { 0, 0, 0 }, nil, 1)
	d:box({ 0.84, 0.22, 0.02 }, { 0, 0, -0.1 }, nil, "neon_verde", "Neon")
	k:cyl(0.3, 0.3, { 0.55, 0.95, 0.35 }, { 0, 0, 90 }, "bianco")
	k:box({ 0.26, 0.02, 0.45 }, { 0.55, 1.02, 0.05 }, { -20, 0, 0 }, "bianco")
end

-- macchina da scrivere: corpo (1), tastiera a gradini di tasti tondi, rullo nero col foglio, leva del ritorno
function APP.typewriter(k)
	k:box({ 1.7, 0.3, 1.3 }, { 0, 0.15, 0 }, nil, 1)
	k:box({ 1.7, 0.35, 0.6 }, { 0, 0.47, 0.35 }, nil, 1)
	k:wedge({ 1.7, 0.35, 0.7 }, { 0, 0.47, -0.3 }, nil, 1)
	k:box({ 0.9, 0.05, 0.3 }, { 0, 0.65, 0.2 }, nil, "nero")
	for r = 0, 2 do
		for c = 0, 4 do
			local y = 0.36 + r * 0.1
			local z = -0.55 + r * 0.18
			k:cyl(0.1, 0.16, { -0.56 + c * 0.28 + (r % 2) * 0.12, y + 0.06, z }, nil, "nero")
		end
	end
	k:box({ 0.8, 0.07, 0.12 }, { 0, 0.34, -0.72 }, nil, "nero")
	k:cyl(1.9, 0.3, { 0, 0.82, 0.45 }, { 0, 0, 90 }, "nero", "Rubber")
	for sx = -1, 1, 2 do
		k:cyl(0.12, 0.22, { sx * 1.0, 0.82, 0.45 }, { 0, 0, 90 }, 2)
	end
	k:box({ 1.0, 0.9, 0.02 }, { 0, 1.25, 0.55 }, { -12, 0, 0 }, "carta")
	k:box({ 0.6, 0.03, 0.02 }, { -0.1, 1.4, 0.52 }, { -12, 0, 0 }, "grigio")
	k:box({ 0.5, 0.03, 0.02 }, { -0.15, 1.3, 0.5 }, { -12, 0, 0 }, "grigio")
	k:box({ 0.5, 0.05, 0.05 }, { -1.2, 0.9, 0.35 }, { 0, 25, 15 }, 2, "Metal") -- leva del ritorno
end

-- spillatrice: base lunga, braccio sopra appena aperto, cerniera dietro, piastrina davanti
function APP.stapler(k)
	k:box({ 0.5, 0.1, 1.7 }, { 0, 0.05, 0 }, nil, "nero")
	k:box({ 0.3, 0.03, 0.3 }, { 0, 0.115, -0.65 }, nil, "argento", "Metal")
	k:box({ 0.36, 0.14, 1.5 }, { 0, 0.2, 0.1 }, nil, "argento", "Metal")
	local a = k:at({ 0, 0.32, 0.75 }, { 6, 0, 0 })
	a:box({ 0.46, 0.24, 1.6 }, { 0, 0.08, -0.78 }, nil, 1)
	a:wedge({ 0.46, 0.12, 0.3 }, { 0, 0.26, -0.15 }, { 0, 180, 0 }, 1)
	a:box({ 0.48, 0.05, 1.0 }, { 0, 0.22, -0.95 }, nil, 2)
	k:cyl(0.5, 0.2, { 0, 0.3, 0.75 }, { 0, 0, 90 }, 2, "Metal")
end

-- arcolaio: grande ruota coi raggi su una panca inclinata a tre gambe, fuso col rocchetto, conocchia con la lana, pedale
function APP.spinning_wheel(k)
	local wx, wy, r = 0.45, 2.05, 1.0
	-- panca inclinata e gambe
	k:box({ 2.8, 0.18, 0.6 }, { 0, 1.0, 0 }, { 0, 0, -8 }, 1, "Wood")
	k:box({ 0.14, 1.1, 0.14 }, { 1.15, 0.6, -0.22 }, { 12, 0, 0 }, 1, "Wood")
	k:box({ 0.14, 1.1, 0.14 }, { 1.15, 0.6, 0.22 }, { -12, 0, 0 }, 1, "Wood")
	k:box({ 0.14, 0.86, 0.14 }, { -1.2, 0.5, 0 }, nil, 1, "Wood")
	-- montanti della ruota
	for sz = -1, 1, 2 do
		k:box({ 0.12, 1.1, 0.1 }, { wx, 1.55, sz * 0.2 }, nil, 1, "Wood")
	end
	-- ruota: cerchio, raggi e mozzo
	local w = k:at({ wx, wy, 0 })
	arc(w, r, 0, 360, 12, 0.12, 0.12, 2, "Wood")
	for i = 0, 2 do
		w:box({ 0.05, 2 * r, 0.05 }, nil, { 0, 0, i * 60 }, 2, "Wood")
	end
	w:cyl(0.5, 0.2, nil, { 90, 0, 0 }, 3, "Wood")
	-- fuso e rocchetto a sinistra (-X)
	k:box({ 0.1, 0.55, 0.1 }, { -1.05, 1.42, -0.12 }, nil, 1, "Wood")
	k:box({ 0.1, 0.55, 0.1 }, { -1.05, 1.42, 0.12 }, nil, 1, "Wood")
	k:cyl(0.9, 0.06, { -1.05, 1.7, 0 }, { 0, 0, 90 }, "grigio", "Metal")
	k:cyl(0.3, 0.26, { -1.05, 1.7, 0 }, { 0, 0, 90 }, 3)
	-- cinghia dalla ruota al rocchetto
	seg(k, { wx - r * 0.95, wy + 0.25, 0 }, { -1.05, 1.82, 0 }, 0.03, 0.03, "beige")
	-- conocchia con la lana
	k:cyl(1.3, 0.06, { -1.3, 1.75, 0.15 }, { 0, 0, 10 }, 1, "Wood")
	k:ball(0.42, { -1.43, 2.45, 0.15 }, "bianco", "Fabric")
	-- pedale
	k:box({ 0.5, 0.06, 0.4 }, { wx, 0.12, -0.15 }, { 0, 0, 0 }, 1, "Wood")
end

function R.appliance(k, p)
	run(APP, "fan", k, p)
end

-- ============================================================ ARREDO STRADALE

local STREET = {}

local function pole(k, h, d, c)
	k:cyl(h, d, { 0, h / 2, 0 }, nil, c or "argento", "Metal")
end

function STREET.sign(k)
	pole(k, 5.6, 0.2)
	k:box({ 2.5, 2.5, 0.06 }, { 0, 6.1, -0.12 }, { 0, 0, 45 }, "nero")
	k:box({ 2.2, 2.2, 0.06 }, { 0, 6.1, -0.16 }, { 0, 0, 45 }, "giallo")
	k:box({ 0.22, 0.9, 0.04 }, { 0, 6.3, -0.2 }, nil, "nero")
	k:box({ 0.22, 0.22, 0.04 }, { 0, 5.55, -0.2 }, nil, "nero")
	k:cyl(0.15, 0.5, { 0, 0.07, 0 }, nil, "grigio_scuro", "Metal")
end

function STREET.stop(k)
	pole(k, 5.6, 0.2)
	octagon(k, { 0, 6.3, -0.12 }, 2.5, 0.05, "bianco")
	octagon(k, { 0, 6.3, -0.16 }, 2.25, 0.05, "rosso")
	for i = 0, 3 do
		k:box({ 0.32, 0.55, 0.04 }, { -0.6 + i * 0.4, 6.3, -0.2 }, nil, "bianco")
	end
	k:cyl(0.15, 0.5, { 0, 0.07, 0 }, nil, "grigio_scuro", "Metal")
end

function STREET.lamppost(k)
	k:cyl(0.7, 0.75, { 0, 0.35, 0 }, nil, 1, "Metal")
	k:cyl(0.15, 0.9, { 0, 0.72, 0 }, nil, 1, "Metal")
	k:cyl(6.8, 0.25, { 0, 4.1, 0 }, nil, 1, "Metal")
	arc(k:at({ 0, 7.2, -0.6 }, { 0, 90, 0 }), 0.6, 0, 180, 4, 0.18, 0.18, 1, "Metal")
	cone(k:at({ 0, 7.35, -1.2 }, { 180, 0, 0 }), { 0, 0, 0 }, 0.5, 0.3, 0.95, 2, 1, "Metal")
	k:ball(0.45, { 0, 6.82, -1.2 }, 2, "Neon")
	k:ball(0.25, { 0, 7.45, 0 }, 1, "Metal")
	k:light({ 0, 6.6, -1.2 }, 2, 16, 1.5)
end

function STREET.hydrant(k)
	k:cyl(0.18, 1.1, { 0, 0.09, 0 }, nil, 1, "Metal")
	k:cyl(1.3, 0.8, { 0, 0.82, 0 }, nil, 1, "Metal")
	k:cyl(0.16, 0.98, { 0, 1.55, 0 }, nil, 1, "Metal")
	k:ball(0.8, { 0, 1.65, 0 }, 1, "Metal")
	k:cyl(0.25, 0.25, { 0, 2.1, 0 }, nil, 2, "Metal")
	for s = -1, 1, 2 do
		k:cyl(0.4, 0.36, { s * 0.55, 1.05, 0 }, { 0, 0, 90 }, 1, "Metal")
		k:cyl(0.08, 0.44, { s * 0.77, 1.05, 0 }, { 0, 0, 90 }, 2, "Metal")
	end
	k:cyl(0.4, 0.5, { 0, 0.95, -0.52 }, { 90, 0, 0 }, 1, "Metal")
	k:cyl(0.1, 0.58, { 0, 0.95, -0.75 }, { 90, 0, 0 }, 2, "Metal")
	k:cyl(0.12, 0.2, { 0, 0.95, -0.83 }, { 90, 0, 0 }, 2, "Metal")
end

function STREET.mailbox(k)
	k:box({ 0.3, 2.7, 0.3 }, { 0, 1.35, 0.1 }, nil, "legno", "Wood")
	k:box({ 0.95, 0.6, 1.7 }, { 0, 2.95, 0 }, nil, 1, "Metal")
	k:cyl(1.7, 0.95, { 0, 3.25, 0 }, { 90, 0, 0 }, 1, "Metal")
	k:box({ 0.97, 0.62, 0.04 }, { 0, 2.95, -0.86 }, nil, 2, "Metal")
	disc(k, { 0, 3.25, -0.86 }, 0.97, 0.04, 2, "Metal")
	k:box({ 0.2, 0.08, 0.08 }, { 0, 3.3, -0.92 }, nil, "argento", "Metal")
	k:box({ 0.06, 0.8, 0.12 }, { 0.5, 3.2, 0.35 }, nil, 2)
	k:box({ 0.06, 0.3, 0.4 }, { 0.5, 3.48, 0.5 }, nil, 2)
end

function STREET.trashcan(k)
	cone(k, { 0, 0, 0 }, 2.2, 1.15, 1.35, 2, 1, "Metal")
	k:cyl(0.1, 1.38, { 0, 0.5, 0 }, nil, 2, "Metal")
	k:cyl(0.1, 1.42, { 0, 1.6, 0 }, nil, 2, "Metal")
	for i = 0, 3 do
		local s = k:at({ 0, 0, 0 }, { 0, i * 90 + 45, 0 })
		s:box({ 0.12, 1.9, 0.06 }, { 0, 1.05, -0.64 }, { 3, 0, 0 }, 2, "Metal")
	end
	k:cyl(0.12, 1.5, { 0, 2.26, 0 }, nil, 2, "Metal")
	cone(k, { 0, 2.32, 0 }, 0.25, 1.35, 0.5, 2, 2, "Metal")
	k:box({ 0.5, 0.12, 0.12 }, { 0, 2.66, 0 }, nil, "nero")
end

function STREET.bench(k)
	for s = -1, 1, 2 do
		k:box({ 0.15, 1.1, 0.15 }, { s * 2.1, 0.55, -0.45 }, nil, 2, "Metal")
		k:box({ 0.15, 2.6, 0.15 }, { s * 2.1, 1.3, 0.48 }, { -8, 0, 0 }, 2, "Metal")
		k:box({ 0.18, 0.12, 1.1 }, { s * 2.1, 1.65, -0.05 }, nil, 2, "Metal")
		k:box({ 0.15, 0.55, 0.15 }, { s * 2.1, 1.38, -0.5 }, nil, 2, "Metal")
		k:box({ 0.15, 0.12, 1.0 }, { s * 2.1, 1.05, 0 }, nil, 2, "Metal")
	end
	for i = 0, 2 do
		k:box({ 4.6, 0.12, 0.3 }, { 0, 1.15, -0.45 + i * 0.33 }, nil, 1, "Wood")
	end
	k:box({ 4.6, 0.32, 0.1 }, { 0, 1.7, 0.56 }, { -8, 0, 0 }, 1, "Wood")
	k:box({ 4.6, 0.32, 0.1 }, { 0, 2.2, 0.62 }, { -8, 0, 0 }, 1, "Wood")
end

function STREET.cone(k)
	k:box({ 1.2, 0.12, 1.2 }, { 0, 0.06, 0 }, nil, 1)
	local n = 6
	local h = 1.7
	local cols = { 1, 1, 2, 1, 2, 1 }
	for i = 0, n - 1 do
		local f = (i + 0.5) / n
		k:cyl(h / n * 1.02, 0.9 - 0.72 * f, { 0, 0.12 + h / n * (i + 0.5), 0 }, nil, cols[i + 1])
	end
end

function STREET.trafficlight(k)
	k:cyl(0.3, 0.7, { 0, 0.15, 0 }, nil, "grigio_scuro", "Metal")
	k:cyl(5.0, 0.3, { 0, 2.6, 0 }, nil, "grigio_scuro", "Metal")
	k:box({ 1.4, 3.1, 0.06 }, { 0, 6.35, 0.38 }, nil, "nero")
	k:box({ 1.0, 2.7, 0.8 }, { 0, 6.35, 0 }, nil, 1)
	local L = { { 7.2, "rosso_scuro", nil }, { 6.35, "senape", nil }, { 5.5, "neon_verde", "Neon" } }
	for i = 1, 3 do
		disc(k, { 0, L[i][1], -0.42 }, 0.66, 0.06, L[i][2], L[i][3])
		k:box({ 0.8, 0.06, 0.4 }, { 0, L[i][1] + 0.38, -0.6 }, { -10, 0, 0 }, "nero")
	end
	k:light({ 0, 5.5, -0.8 }, "neon_verde", 10, 2)
end

function STREET.phonebooth(k)
	k:box({ 3.0, 0.3, 3.0 }, { 0, 0.15, 0 }, nil, 1)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			k:box({ 0.35, 6.2, 0.35 }, { x * 1.3, 3.4, z * 1.3 }, nil, 1)
		end
	end
	k:box({ 2.3, 5.0, 0.08 }, { 0, 3.0, 1.32 }, nil, 1)
	k:box({ 2.3, 4.6, 0.05 }, { 0, 2.9, -1.33 }, nil, "vetro", "Glass")
	k:box({ 0.05, 4.6, 2.3 }, { 1.33, 2.9, 0 }, nil, "vetro", "Glass")
	k:box({ 0.05, 4.6, 2.3 }, { -1.33, 2.9, 0 }, nil, "vetro", "Glass")
	for i = 0, 3 do
		k:box({ 2.3, 0.1, 0.1 }, { 0, 1.0 + i * 1.3, -1.36 }, nil, 1)
		k:box({ 0.1, 0.1, 2.3 }, { 1.36, 1.0 + i * 1.3, 0 }, nil, 1)
	end
	k:box({ 0.1, 4.6, 0.1 }, { 0, 2.9, -1.36 }, nil, 1)
	k:box({ 0.1, 4.6, 0.1 }, { 1.36, 2.9, 0 }, nil, 1)
	k:box({ 2.4, 0.45, 0.08 }, { 0, 5.75, -1.36 }, nil, "nero")
	k:box({ 1.8, 0.18, 0.04 }, { 0, 5.75, -1.41 }, nil, "bianco", "Neon")
	k:box({ 0.08, 0.45, 2.4 }, { 1.36, 5.75, 0 }, nil, "nero")
	k:box({ 0.04, 0.18, 1.8 }, { 1.41, 5.75, 0 }, nil, "bianco", "Neon")
	k:box({ 3.15, 0.3, 3.15 }, { 0, 6.65, 0 }, nil, 1)
	k:box({ 2.6, 0.3, 2.6 }, { 0, 6.95, 0 }, nil, 1)
	k:ball(0.45, { 0, 7.2, 0 }, 1)
	k:box({ 0.1, 0.4, 0.1 }, { 1.0, 2.6, -1.42 }, nil, "nero")
	k:light({ 0, 5.75, -1.6 }, "luce", 6, 1)
end

function STREET.barrier(k)
	for s = -1, 1, 2 do
		k:box({ 0.15, 2.8, 0.15 }, { s * 1.7, 1.35, -0.35 }, { -12, 0, 0 }, 2)
		k:box({ 0.15, 2.8, 0.15 }, { s * 1.7, 1.35, 0.35 }, { 12, 0, 0 }, 2)
	end
	for i = 0, 5 do
		local c = 1
		if i % 2 == 1 then
			c = 2
		end
		k:box({ 0.65, 0.5, 0.1 }, { -1.625 + i * 0.65, 2.45, -0.06 }, nil, c)
		k:box({ 0.65, 0.35, 0.1 }, { -1.625 + i * 0.65, 1.4, -0.3 }, nil, c)
	end
	k:cyl(0.2, 0.18, { -1.7, 2.82, -0.06 }, nil, "nero")
	k:ball(0.34, { -1.7, 3.05, -0.06 }, "arancione", "Neon")
	k:light({ -1.7, 3.1, -0.3 }, "arancione", 8, 1.5)
end

function STREET.parkingmeter(k)
	k:cyl(0.15, 0.6, { 0, 0.07, 0 }, nil, "grigio_scuro", "Metal")
	pole(k, 3.4, 0.2, "grigio_scuro")
	k:box({ 0.72, 0.9, 0.5 }, { 0, 3.85, 0 }, nil, 1, "Metal")
	k:cyl(0.5, 0.72, { 0, 4.3, 0 }, { 90, 0, 0 }, 1, "Metal")
	k:box({ 0.5, 0.4, 0.04 }, { 0, 4.15, -0.26 }, nil, "vetro", "Glass")
	k:box({ 0.3, 0.15, 0.03 }, { 0, 4.08, -0.24 }, nil, "rosso")
	k:box({ 0.3, 0.12, 0.02 }, { 0, 3.85, -0.26 }, nil, "neon_verde", "Neon")
	k:box({ 0.25, 0.05, 0.04 }, { 0, 3.65, -0.26 }, nil, "nero")
	disc(k, { 0.18, 3.5, -0.27 }, 0.14, 0.08, "argento", "Metal")
end

-- banderuola: palo, croce dei punti cardinali, freccia che gira e gallo di ferro sopra
function STREET.weathervane(k)
	k:box({ 1.2, 0.2, 1.2 }, { 0, 0.1, 0 }, nil, 2, "Metal")
	pole(k, 3.6, 0.14, 1)
	k:ball(0.3, { 0, 2.35, 0 }, 1, "Metal")
	k:box({ 2.2, 0.08, 0.08 }, { 0, 2.35, 0 }, nil, 1, "Metal")
	k:box({ 0.08, 0.08, 2.2 }, { 0, 2.35, 0 }, nil, 1, "Metal")
	-- N (sul lato -Z), S, E, O come placchette
	local let = { { 0, -1.15 }, { 0, 1.15 }, { 1.15, 0 }, { -1.15, 0 } }
	for i = 1, 4 do
		k:box({ 0.24, 0.3, 0.24 }, { let[i][1], 2.35, let[i][2] }, nil, 3, "Metal")
	end
	-- freccia (lungo X) con la coda
	k:box({ 2.6, 0.08, 0.08 }, { 0, 3.3, 0 }, nil, 1, "Metal")
	tip(k:at({ -1.3, 3.3, 0 }, { 0, 0, 90 }), { 0, 0, 0 }, 0.4, 0.45, 0.06, 1, "Metal")
	k:wedge({ 0.06, 0.55, 0.6 }, { 1.1, 3.6, 0 }, { 0, -90, 0 }, 1, "Metal")
	k:wedge({ 0.06, 0.55, 0.6 }, { 1.1, 3.0, 0 }, { 180, -90, 0 }, 1, "Metal")
	-- gallo (di profilo, guarda verso -X come la freccia)
	local g = k:at({ 0, 3.35, 0 })
	g:box({ 0.08, 0.5, 0.06 }, { 0.05, 0.25, 0 }, nil, 1, "Metal")
	g:ball(0.6, { 0, 0.62, 0 }, 1, "Metal")
	g:ball(0.42, { -0.25, 0.68, 0 }, 1, "Metal")
	g:ball(0.32, { -0.4, 1.0, 0 }, 1, "Metal")
	g:box({ 0.2, 0.06, 0.06 }, { -0.6, 1.0, 0 }, nil, 3, "Metal")
	g:box({ 0.08, 0.2, 0.06 }, { -0.42, 1.2, 0 }, nil, 3, "Metal")
	g:box({ 0.08, 0.16, 0.06 }, { -0.32, 1.2, 0 }, nil, 3, "Metal")
	for i = 0, 2 do
		g:at({ 0.25, 0.65, 0 }, { 0, 0, -20 - i * 30 }):box({ 0.16, 0.7, 0.06 }, { 0, 0.35, 0 }, nil, 1, "Metal")
	end
end

-- fermata dell'autobus: pensilina con tetto e vetro dietro, panca, palina col cartello tondo
function STREET.busstop(k)
	k:box({ 3.6, 0.15, 0.08 }, { 0, 3.3, 0.6 }, nil, 2, "Metal")
	k:box({ 4.0, 0.15, 1.8 }, { 0, 3.45, 0.05 }, { -3, 0, 0 }, 1, "Metal")
	k:box({ 3.4, 2.8, 0.06 }, { 0, 1.75, 0.6 }, nil, "vetro", "Glass")
	for sx = -1, 1, 2 do
		k:box({ 0.15, 3.4, 0.15 }, { sx * 1.8, 1.7, 0.6 }, nil, 2, "Metal")
		k:box({ 0.06, 2.6, 1.0 }, { sx * 1.8, 1.7, 0.05 }, nil, "vetro", "Glass")
	end
	k:box({ 2.4, 0.12, 0.45 }, { 0, 0.85, 0.3 }, nil, 3, "Wood")
	for sx = -1, 1, 2 do
		k:box({ 0.1, 0.8, 0.1 }, { sx * 1.0, 0.4, 0.35 }, nil, 2, "Metal")
	end
	k:box({ 1.2, 1.6, 0.04 }, { -1.0, 1.9, 0.56 }, nil, "bianco")
	k:box({ 1.0, 0.25, 0.03 }, { -1.0, 2.4, 0.53 }, nil, 3)
	pole(k:at({ 2.6, 0, -0.6 }), 3.8, 0.14, 2)
	disc(k, { 2.6, 3.9, -0.68 }, 1.0, 0.06, 1)
	disc(k, { 2.6, 3.9, -0.72 }, 0.7, 0.03, "bianco")
	k:box({ 0.5, 0.18, 0.02 }, { 2.6, 3.9, -0.74 }, nil, 1)
	k:box({ 0.5, 0.7, 0.05 }, { 2.6, 2.8, -0.68 }, nil, "giallo")
end

-- palo del barbiere: base e paletto, cilindro di vetro bianco (2) con le due spirali (1 e 3), cappucci cromati
function STREET.barberpole(k)
	k:cyl(0.15, 1.0, { 0, 0.075, 0 }, nil, "argento", "Metal")
	k:cyl(1.0, 0.18, { 0, 0.6, 0 }, nil, "argento", "Metal")
	k:cyl(0.25, 0.9, { 0, 1.2, 0 }, nil, "argento", "Metal")
	local y0, h, r = 1.32, 2.4, 0.36
	k:cyl(h, r * 2, { 0, y0 + h / 2, 0 }, nil, 2, "Glass", 0.1)
	k:cyl(0.25, 0.9, { 0, y0 + h + 0.12, 0 }, nil, "argento", "Metal")
	k:ball(0.5, { 0, y0 + h + 0.32, 0 }, "argento", "Metal")
	local n, turns = 10, 2
	local step = 360 * turns / n
	local dy = h / n
	local seg = 2 * math.pi * r * turns / n
	local tilt = math.deg(math.atan2(dy, seg))
	for i = 0, n - 1 do
		for j = 0, 1 do
			local col = 1
			if j == 1 then
				col = 3
			end
			k:at({ 0, y0 + dy * (i + 0.5), 0 }, { 0, i * step + j * 180, 0 }):box({ seg * 1.15, 0.2, 0.05 }, { 0, 0, -r }, { 0, 0, tilt }, col, "Glass")
		end
	end
end

-- strisce pedonali: striscia d'asfalto (2) con le strisce bianche (1)
function STREET.crosswalk(k)
	k:box({ 6.4, 0.04, 3.4 }, { 0, 0.02, 0 }, nil, 2, "Concrete")
	for i = 0, 5 do
		k:box({ 0.55, 0.06, 3.0 }, { -2.75 + i * 1.1, 0.03, 0 }, nil, 1, "Concrete")
	end
end

-- dosso: gobba bassa a strisce gialle (1) e nere (2), con le rampe davanti e dietro
function STREET.speedbump(k)
	local n, L = 6, 4.2
	local w = L / n
	for i = 0, n - 1 do
		local col = 1
		if i % 2 == 1 then
			col = 2
		end
		local x = -L / 2 + w * (i + 0.5)
		k:box({ w, 0.22, 0.5 }, { x, 0.11, 0 }, nil, col, "Rubber")
		k:wedge({ w, 0.22, 0.45 }, { x, 0.11, -0.475 }, nil, col, "Rubber")
		k:wedge({ w, 0.22, 0.45 }, { x, 0.11, 0.475 }, { 0, 180, 0 }, col, "Rubber")
	end
end

-- manica a vento: palo, anello in cima, manica a cono a fasce (1 e 2) gonfiata dal vento
function STREET.windsock(k)
	k:cyl(0.12, 1.0, { 0, 0.06, 0 }, nil, "grigio_scuro", "Metal")
	k:cyl(5.4, 0.14, { 0, 2.8, 0 }, nil, "argento", "Metal")
	k:ball(0.2, { 0, 5.55, 0 }, "argento", "Metal")
	local s = k:at({ 0.15, 5.2, 0 }, { 0, 0, -8 })
	s:cyl(0.06, 0.9, { 0.05, 0, 0 }, { 0, 0, 90 }, "argento", "Metal")
	for i = 0, 4 do
		local col = 1
		if i % 2 == 1 then
			col = 2
		end
		s:cyl(0.5, 0.82 - i * 0.11, { 0.35 + i * 0.5, -i * 0.04, 0 }, { 0, 0, 90 }, col, "Fabric")
	end
	k:box({ 0.3, 0.06, 0.06 }, { 0.12, 5.2, 0 }, nil, "argento", "Metal")
end

-- anemometro: palo con la scatoletta, tre bracci con le coppette, banderuola sotto
function STREET.anemometer(k)
	k:cyl(0.12, 1.0, { 0, 0.06, 0 }, nil, "grigio_scuro", "Metal")
	k:cyl(3.6, 0.14, { 0, 1.9, 0 }, nil, "argento", "Metal")
	k:box({ 0.5, 0.6, 0.35 }, { 0, 1.6, -0.25 }, nil, 2)
	k:box({ 0.3, 0.12, 0.02 }, { 0, 1.7, -0.43 }, nil, "neon_verde", "Neon")
	k:cyl(0.3, 0.26, { 0, 3.85, 0 }, nil, 1, "Metal")
	k:cyl(0.12, 0.12, { 0, 4.06, 0 }, nil, "argento", "Metal")
	for i = 0, 2 do
		local a = k:at({ 0, 4.1, 0 }, { 0, i * 120, 0 })
		a:box({ 0.06, 0.06, 0.8 }, { 0, 0, -0.4 }, nil, "argento", "Metal")
		a:ball(0.4, { 0.1, 0, -0.85 }, 1, "Metal")
		a:cyl(0.04, 0.3, { 0.18, 0, -0.85 }, { 0, 0, 90 }, "nero")
	end
	local v = k:at({ 0, 3.45, 0 }, { 0, 30, 0 })
	v:box({ 0.06, 0.06, 1.1 }, { 0, 0, 0 }, nil, "argento", "Metal")
	v:box({ 0.03, 0.4, 0.4 }, { 0, 0, 0.55 }, nil, 1, "Metal")
	tip(v:at({ 0, 0, -0.55 }, { -90, 0, 0 }), { 0, 0, 0 }, 0.25, 0.25, 0.04, 1, "Metal")
end

-- riflettore da segnalazione: base con piatto girevole, forcella e grosso faro puntato in cielo col fascio di luce
function STREET.searchlight(k)
	k:box({ 2.6, 0.5, 2.2 }, { 0, 0.25, 0 }, nil, 2, "Metal")
	k:cyl(0.3, 2.0, { 0, 0.65, 0 }, nil, "grigio_scuro", "Metal")
	k:box({ 2.5, 0.25, 0.6 }, { 0, 0.92, 0 }, nil, 1, "Metal")
	local cy = 2.4
	for sx = -1, 1, 2 do
		k:box({ 0.2, cy - 0.9, 0.5 }, { sx * 1.15, (cy + 0.9) / 2, 0 }, nil, 1, "Metal")
		k:cyl(0.25, 0.4, { sx * 1.0, cy, 0 }, { 0, 0, 90 }, "grigio_scuro", "Metal")
	end
	local d = k:at({ 0, cy, 0 }, { -35, 0, 0 })
	d:cyl(1.7, 1.8, nil, nil, 1, "Metal")
	d:cyl(0.2, 2.0, { 0, 0.85, 0 }, nil, 1, "Metal")
	d:cyl(0.06, 1.7, { 0, 0.97, 0 }, nil, 3, "Neon")
	d:cyl(0.3, 1.1, { 0, -0.95, 0 }, nil, "grigio_scuro", "Metal")
	cone(d, { 0, 1.0, 0 }, 5.0, 1.7, 2.8, 4, 3, "Neon", 0.8)
	k:light({ 0, cy + 1.2, -0.9 }, 3, 20, 2)
end

function R.street(k, p)
	run(STREET, "sign", k, p)
end

-- ============================================================ PNEUMATICI E CIAMBELLE

local TIRE = {}

function TIRE.tire(k)
	local c = { 0, 1.2, 0 }
	k:cyl(0.9, 2.4, c, { 90, 0, 0 }, 1)
	k:cyl(0.94, 1.4, c, { 90, 0, 0 }, 2)
	k:cyl(0.96, 1.15, c, { 90, 0, 0 }, "nero")
	for i = 0, 11 do
		local a = i * 30
		local ra = math.rad(a)
		k:box({ 0.12, 0.28, 0.95 }, { 1.2 * math.cos(ra), 1.2 + 1.2 * math.sin(ra), 0 }, { 0, 0, a }, 1)
	end
end

function TIRE.wheel(k)
	local c = { 0, 1.2, 0 }
	k:cyl(0.85, 2.4, c, { 90, 0, 0 }, 1)
	k:cyl(0.9, 1.65, c, { 90, 0, 0 }, 2, "Metal")
	disc(k, { 0, 1.2, -0.46 }, 1.35, 0.02, "grigio_scuro", "Metal")
	disc(k, { 0, 1.2, -0.5 }, 0.42, 0.08, 2, "Metal")
	for i = 0, 4 do
		local s = k:at(c, { 0, 0, i * 72 })
		s:box({ 0.2, 0.5, 0.06 }, { 0, 0.42, -0.48 }, nil, 2, "Metal")
		s:cyl(0.06, 0.08, { 0, 0.12, -0.55 }, { 90, 0, 0 }, "nero", "Metal")
	end
	disc(k, { 0, 1.2, -0.55 }, 0.16, 0.04, 3, "Metal")
end

function TIRE.donut_float(k)
	local c = { 0, 1.28, 0 }
	balls(k, c, nil, 0.85, 0.86, 12, 1)
	balls(k, { 0, 1.28, -0.2 }, nil, 0.85, 0.7, 12, 2)
	local cols = { "giallo", "azzurro", "bianco", "verde", "viola", "bianco" }
	for i = 0, 5 do
		local a = math.rad(i * 60 + 20)
		k:box({ 0.2, 0.07, 0.07 }, { 0.85 * math.cos(a), 1.28 + 0.85 * math.sin(a), -0.56 }, { 0, 0, i * 47 }, cols[i + 1])
	end
end

function TIRE.lifebuoy(k)
	local c = { 0, 1.3, 0 }
	local s = k:at(c)
	for i = 0, 15 do
		local a = math.rad(i * 22.5 + 11.25)
		local col = 1
		if math.floor(i / 4) % 2 == 1 then
			col = 2
		end
		s:ball(0.78, { 0.9 * math.cos(a), 0.9 * math.sin(a), 0 }, col)
	end
	for i = 0, 3 do
		arc(s, 1.32, i * 90 + 8, i * 90 + 82, 3, 0.07, 0.07, "beige", "Fabric")
	end
end

-- timone della nave: ruota a raggi con le maniglie che sporgono, mozzo d'ottone, colonnina dietro
function TIRE.helm(k)
	local c = { 0, 1.45, 0 }
	ring(k, c, nil, 0.95, 0.18, 0.2, 10, 1, "Wood")
	disc(k, c, 0.55, 0.3, 1, "Wood")
	disc(k, { 0, 1.45, -0.17 }, 0.3, 0.06, 2, "Metal")
	for i = 0, 3 do
		k:at(c, { 0, 0, i * 45 + 22.5 }):cyl(2.3, 0.1, { 0, 0, 0 }, nil, 1, "Wood")
	end
	for i = 0, 7 do
		local s = k:at(c, { 0, 0, i * 45 + 22.5 })
		s:cyl(0.32, 0.13, { 0, 1.28, 0 }, nil, 1, "Wood")
		s:ball(0.14, { 0, 1.44, 0 }, 1, "Wood")
	end
	k:cyl(0.6, 0.14, { 0, 1.45, 0.4 }, { 90, 0, 0 }, 2, "Metal")
	k:box({ 0.45, 1.25, 0.45 }, { 0, 0.62, 0.75 }, nil, 1, "Wood")
	k:box({ 0.6, 0.12, 0.6 }, { 0, 1.28, 0.75 }, nil, 2, "Metal")
end

function R.tire(k, p)
	run(TIRE, "tire", k, p)
end

-- ============================================================ MUSICA

local MUSIC = {}

-- pianoforte verticale (s = scala, lo usa anche weight:piano_small)
local function piano(k, s)
	local function B(size, pos, rot, c, m)
		return k:box({ size[1] * s, size[2] * s, size[3] * s }, { pos[1] * s, pos[2] * s, pos[3] * s }, rot, c, m)
	end
	B({ 4.4, 2.7, 1.0 }, { 0, 2.65, 0.35 }, nil, 1)
	B({ 4.4, 1.3, 0.8 }, { 0, 0.65, 0.45 }, nil, 1)
	B({ 4.5, 0.12, 1.1 }, { 0, 4.06, 0.35 }, nil, 1)
	B({ 4.1, 0.25, 0.85 }, { 0, 1.42, -0.35 }, nil, 1)
	B({ 3.8, 0.14, 0.6 }, { 0, 1.6, -0.45 }, nil, "bianco")
	local wk = 3.8 / 22
	for i = 0, 20 do
		local m = i % 7
		if m == 0 or m == 1 or m == 3 or m == 4 or m == 5 then
			B({ 0.1, 0.1, 0.36 }, { -1.9 + (i + 1) * wk, 1.71, -0.33 }, nil, "nero")
		end
	end
	for x = -1, 1, 2 do
		B({ 0.18, 1.0, 1.0 }, { x * 2.15, 1.6, -0.3 }, nil, 1)
		B({ 0.2, 1.3, 0.2 }, { x * 2.0, 0.65, -0.65 }, nil, 1)
	end
	B({ 3.6, 0.5, 0.06 }, { 0, 2.2, -0.18 }, { -12, 0, 0 }, 1)
	B({ 0.8, 0.55, 0.03 }, { 0, 2.3, -0.24 }, { -12, 0, 0 }, "carta")
	if s >= 1 then
		B({ 0.12, 0.05, 0.3 }, { -0.25, 0.15, -0.05 }, nil, "oro", "Metal")
		B({ 0.12, 0.05, 0.3 }, { 0.25, 0.15, -0.05 }, nil, "oro", "Metal")
	end
end

function MUSIC.piano(k)
	piano(k, 1)
end

function MUSIC.drum(k)
	k:cyl(1.0, 1.4, { 0, 0.62, 0 }, nil, 1)
	k:cyl(0.1, 1.48, { 0, 1.1, 0 }, nil, 3, "Metal")
	k:cyl(0.1, 1.48, { 0, 0.14, 0 }, nil, 3, "Metal")
	k:cyl(0.04, 1.4, { 0, 1.16, 0 }, nil, 2)
	for i = 0, 7 do
		local a = 25
		if i % 2 == 1 then
			a = -25
		end
		local s = k:at({ 0, 0, 0 }, { 0, i * 45, 0 })
		s:box({ 0.05, 0.95, 0.05 }, { 0, 0.62, -0.72 }, { a, 0, 0 }, 2)
	end
	k:cyl(1.3, 0.07, { 0.05, 1.24, 0 }, { 90, 0, 40 }, "legno_chiaro", "Wood")
	k:cyl(1.3, 0.07, { -0.05, 1.3, 0 }, { 90, 0, -40 }, "legno_chiaro", "Wood")
end

function MUSIC.drumkit(k)
	k:cyl(1.1, 1.8, { 0, 0.95, 0.3 }, { 90, 0, 0 }, 1)
	disc(k, { 0, 0.95, -0.27 }, 1.72, 0.04, "bianco")
	disc(k, { 0, 0.95, -0.3 }, 0.7, 0.03, 1)
	disc(k, { 0, 0.95, -0.22 }, 1.86, 0.08, 2, "Metal")
	for s = -1, 1, 2 do
		local t = k:at({ s * 0.45, 2.15, 0.3 }, { 15, 0, 0 })
		t:cyl(0.55, 0.75, { 0, 0, 0 }, nil, 1)
		t:cyl(0.04, 0.72, { 0, 0.29, 0 }, nil, "bianco")
	end
	k:cyl(0.4, 0.9, { -1.35, 1.55, 0.5 }, nil, 1)
	k:cyl(0.04, 0.88, { -1.35, 1.77, 0.5 }, nil, "bianco")
	k:cyl(1.35, 0.08, { -1.35, 0.68, 0.5 }, nil, 2, "Metal")
	k:cyl(0.9, 1.0, { 1.4, 1.1, 0.7 }, nil, 1)
	k:cyl(0.04, 0.98, { 1.4, 1.57, 0.7 }, nil, "bianco")
	k:cyl(0.7, 0.07, { 1.4, 0.32, 0.4 }, nil, 2, "Metal")
	k:cyl(0.7, 0.07, { 1.4, 0.32, 1.0 }, nil, 2, "Metal")
	k:cyl(2.8, 0.08, { 1.7, 1.4, -0.4 }, nil, 2, "Metal")
	k:cyl(0.04, 1.4, { 1.7, 2.82, -0.4 }, { 10, 0, 10 }, "oro", "Metal")
	k:cyl(2.2, 0.08, { -2.1, 1.1, 0.1 }, nil, 2, "Metal")
	k:cyl(0.04, 0.95, { -2.1, 2.2, 0.1 }, nil, "oro", "Metal")
	k:cyl(0.04, 0.95, { -2.1, 2.28, 0.1 }, nil, "oro", "Metal")
	k:cyl(1.1, 0.12, { 0, 0.55, 1.5 }, nil, 2, "Metal")
	k:cyl(0.25, 0.9, { 0, 1.2, 1.5 }, nil, "nero")
	k:cyl(1.0, 0.06, { -0.2, 2.62, 0.4 }, { 90, 0, 70 }, "legno_chiaro", "Wood")
end

function MUSIC.harp(k)
	k:box({ 1.6, 0.3, 0.8 }, { 0.2, 0.15, 0 }, nil, 1, "Wood")
	k:cyl(4.7, 0.3, { -0.6, 2.65, 0 }, nil, 1, "Wood")
	k:ball(0.45, { -0.6, 5.05, 0 }, 1, "Wood")
	seg(k, { -0.35, 0.3, 0 }, { 1.6, 3.95, 0 }, 0.6, 0.55, 1, "Wood")
	seg(k, { -0.6, 5.0, 0 }, { 0.3, 4.55, 0 }, 0.3, 0.3, 1, "Wood")
	seg(k, { 0.3, 4.55, 0 }, { 1.0, 4.55, 0 }, 0.3, 0.3, 1, "Wood")
	seg(k, { 1.0, 4.55, 0 }, { 1.65, 4.0, 0 }, 0.3, 0.3, 1, "Wood")
	for i = 0, 8 do
		local x = -0.3 + i * 0.2
		local yb = 0.3 + (x + 0.35) * 1.87 + 0.15
		local yt = 4.75 - math.max(0, x - 0.6) * 0.8
		if x < 0.2 then
			yt = 4.85 - (x + 0.3) * 0.5
		end
		k:box({ 0.03, yt - yb, 0.03 }, { x, (yt + yb) / 2, 0 }, nil, 2)
	end
end

function MUSIC.organ(k)
	k:box({ 3.2, 1.4, 1.2 }, { 0, 0.7, -0.3 }, nil, 1, "Wood")
	k:box({ 2.6, 0.12, 0.4 }, { 0, 1.45, -0.75 }, nil, "bianco")
	k:box({ 2.6, 0.12, 0.35 }, { 0, 1.62, -0.5 }, nil, "bianco")
	k:box({ 2.4, 0.04, 0.15 }, { 0, 1.53, -0.82 }, nil, "nero")
	k:box({ 4.4, 2.8, 0.9 }, { 0, 1.4, 0.7 }, nil, 1, "Wood")
	k:box({ 4.6, 0.2, 1.0 }, { 0, 2.9, 0.7 }, nil, 3, "Wood")
	for i = -5, 5 do
		local h = 1.4 + 2.6 * (1 - math.abs(i) / 5.5)
		local x = i * 0.39
		k:cyl(h, 0.34, { x, 3.0 + h / 2, 0.7 }, nil, 2, "Metal")
		k:box({ 0.18, 0.12, 0.05 }, { x, 3.25, 0.52 }, nil, "nero")
	end
	for i = 0, 3 do
		k:cyl(0.08, 0.1, { -1.4 + i * 0.12, 1.85, -0.38 }, { 90, 0, 0 }, 3)
	end
	k:box({ 2.4, 0.15, 0.6 }, { 0, 0.9, -1.4 }, nil, 1, "Wood")
end

function MUSIC.xylophone(k)
	for z = -1, 1, 2 do
		k:box({ 3.5, 0.15, 0.15 }, { 0, 2.2, z * 0.5 }, nil, 1, "Wood")
		for x = -1, 1, 2 do
			k:box({ 0.12, 2.2, 0.12 }, { x * 1.6, 1.1, z * 0.5 }, nil, 1, "Wood")
		end
	end
	k:box({ 3.3, 0.1, 0.1 }, { 0, 0.5, 0.5 }, nil, 1, "Wood")
	k:box({ 3.3, 0.1, 0.1 }, { 0, 0.5, -0.5 }, nil, 1, "Wood")
	local cols = { "rosso", "arancione", "giallo", "verde", "verde_acqua", "azzurro", "blu", "viola" }
	for i = 0, 7 do
		k:box({ 0.34, 0.1, 1.4 - i * 0.08 }, { -1.4 + i * 0.4, 2.33, 0 }, nil, cols[i + 1])
	end
	k:cyl(1.2, 0.05, { 0.2, 2.45, -0.1 }, { 90, 0, 60 }, "legno_chiaro", "Wood")
	k:ball(0.18, { 0.72, 2.45, -0.4 }, 2)
	k:cyl(1.2, 0.05, { -0.3, 2.45, 0.1 }, { 90, 0, -50 }, "legno_chiaro", "Wood")
	k:ball(0.18, { -0.76, 2.45, 0.49 }, 2)
end

local function woofer(k, y, z, d, ring)
	disc(k, { 0, y, z }, d + 0.15, 0.04, ring, "Neon")
	disc(k, { 0, y, z - 0.03 }, d, 0.06, "grigio_scuro")
	disc(k, { 0, y, z - 0.07 }, d * 0.8, 0.06, "nero")
	disc(k, { 0, y, z - 0.11 }, d * 0.3, 0.06, "grigio")
end

function MUSIC.speakerbig(k)
	k:box({ 3.2, 5.0, 2.2 }, { 0, 2.5, 0 }, nil, 1)
	woofer(k, 1.55, -1.1, 2.3, 2)
	woofer(k, 3.45, -1.1, 1.3, 2)
	woofer(k, 4.45, -1.1, 0.6, 2)
	for x = -1, 1, 2 do
		for y = 0, 1 do
			k:box({ 0.3, 0.3, 0.3 }, { x * 1.5, 0.15 + y * 4.7, -1.0 }, nil, "argento", "Metal")
		end
		k:box({ 0.08, 0.2, 0.7 }, { x * 1.62, 3.5, 0 }, nil, "argento", "Metal")
	end
	k:light({ 0, 2.5, -1.8 }, 2, 12, 1)
end

function MUSIC.turntable(k)
	k:box({ 4.2, 2.9, 1.8 }, { 0, 1.45, 0 }, nil, 1)
	k:box({ 4.0, 0.12, 0.04 }, { 0, 2.45, -0.92 }, nil, 2, "Neon")
	k:box({ 4.0, 0.12, 0.04 }, { 0, 0.45, -0.92 }, nil, 2, "Neon")
	k:box({ 1.2, 0.6, 0.04 }, { 0, 1.45, -0.92 }, nil, 2, "Neon")
	for s = -1, 1, 2 do
		local x = s * 1.3
		k:box({ 1.5, 0.22, 1.4 }, { x, 3.01, 0 }, nil, "grigio_scuro")
		k:cyl(0.08, 1.15, { x - 0.1, 3.16, 0 }, nil, "nero")
		k:cyl(0.1, 0.35, { x - 0.1, 3.18, 0 }, nil, 2, "Neon")
		k:cyl(0.12, 0.15, { x + 0.55, 3.2, 0.5 }, nil, "argento", "Metal")
		k:box({ 0.05, 0.05, 0.85 }, { x + 0.45, 3.24, 0.1 }, { 0, -12, 0 }, "argento", "Metal")
	end
	k:box({ 0.9, 0.25, 1.2 }, { 0, 3.02, 0 }, nil, "nero")
	for i = 0, 2 do
		k:cyl(0.1, 0.12, { -0.25 + i * 0.25, 3.18, 0.2 }, nil, 2)
	end
	k:box({ 0.4, 0.06, 0.1 }, { 0, 3.17, -0.35 }, nil, "argento", "Metal")
	k:light({ 0, 2.0, -1.4 }, 2, 10, 1)
end

function R.music(k, p)
	run(MUSIC, "piano", k, p)
end

-- ============================================================ FORZIERI

local CHEST = {}

local function chestBody(k)
	k:box({ 2.2, 1.0, 1.3 }, { 0, 0.5, 0 }, nil, 1, "Wood")
	k:box({ 2.26, 0.12, 1.36 }, { 0, 0.06, 0 }, nil, 2, "Metal")
	for x = -1, 1, 2 do
		k:box({ 0.15, 1.02, 1.34 }, { x * 0.75, 0.5, 0 }, nil, 2, "Metal")
	end
end

function CHEST.chest(k)
	chestBody(k)
	k:cyl(2.2, 1.3, { 0, 1.0, 0 }, { 0, 0, 90 }, 1, "Wood")
	for x = -1, 1, 2 do
		k:cyl(0.15, 1.34, { x * 0.75, 1.0, 0 }, { 0, 0, 90 }, 2, "Metal")
	end
	k:box({ 0.32, 0.38, 0.1 }, { 0, 0.95, -0.68 }, nil, "oro", "Metal")
	k:box({ 0.06, 0.14, 0.04 }, { 0, 0.92, -0.74 }, nil, "nero")
end

local function safe(k, s)
	local function B(size, pos, rot, c, m)
		return k:box({ size[1] * s, size[2] * s, size[3] * s }, { pos[1] * s, pos[2] * s, pos[3] * s }, rot, c, m)
	end
	B({ 1.6, 1.8, 1.5 }, { 0, 1.0, 0 }, nil, 1, "Metal")
	B({ 1.3, 1.5, 0.08 }, { 0, 1.0, -0.78 }, nil, 1, "Metal")
	k:cyl(0.1 * s, 0.5 * s, { 0.2 * s, 1.25 * s, -0.84 * s }, { 90, 0, 0 }, 2, "Metal")
	k:cyl(0.12 * s, 0.14 * s, { 0.2 * s, 1.25 * s, -0.9 * s }, { 90, 0, 0 }, "nero", "Metal")
	for i = 0, 2 do
		B({ 0.5, 0.06, 0.06 }, { 0.2, 0.7, -0.86 }, { 0, 0, i * 60 }, 2, "Metal")
	end
	for y = 0, 1 do
		k:cyl(0.3 * s, 0.1 * s, { -0.68 * s, (0.55 + y * 0.9) * s, -0.8 * s }, nil, 2, "Metal")
	end
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			B({ 0.2, 0.1, 0.2 }, { x * 0.6, 0.05, z * 0.55 }, nil, "nero")
		end
	end
end

function CHEST.safe(k)
	safe(k, 1)
end

function CHEST.mimic(k)
	chestBody(k)
	k:box({ 2.0, 0.08, 1.1 }, { 0, 0.97, 0 }, nil, "rosso_scuro")
	local lid = k:at({ 0, 1.0, 0.65 }, { 60, 0, 0 })
	lid:box({ 2.2, 0.4, 1.3 }, { 0, 0.2, -0.65 }, nil, 1, "Wood")
	lid:box({ 2.0, 0.04, 1.1 }, { 0, -0.01, -0.65 }, nil, "rosso_scuro")
	for x = -1, 1, 2 do
		lid:box({ 0.15, 0.42, 1.34 }, { x * 0.75, 0.2, -0.65 }, nil, 2, "Metal")
		lid:ball(0.3, { x * 0.45, -0.1, -0.35 }, "giallo", "Neon")
	end
	for i = 0, 3 do
		local x = -0.75 + i * 0.5
		tip(k, { x, 1.0, -0.55 }, 0.3, 0.32, 0.1, "bianco")
		tip(lid:at({ x, 0, -1.2 }, { 0, 0, 180 }), { 0, 0, 0 }, 0.26, 0.3, 0.1, "bianco")
	end
	k:box({ 0.5, 0.1, 0.9 }, { 0, 1.05, -0.35 }, { -8, 0, 0 }, "rosa")
	k:ball(0.5, { 0, 0.95, -0.8 }, "rosa")
	k:light({ 0, 1.3, -0.4 }, "giallo", 5, 1)
end

function CHEST.coffin_small(k)
	trap(k, { 0, 0, 0 }, 1.9, 0.8, 1.3, 0.6, 1, "Wood")
	trap(k, { 0, 1.9, 0 }, 0.7, 1.3, 0.9, 0.6, 1, "Wood")
	trap(k, { 0, 0.08, -0.31 }, 1.82, 0.65, 1.12, 0.05, 3, "Wood")
	trap(k, { 0, 1.9, -0.31 }, 0.62, 1.12, 0.76, 0.05, 3, "Wood")
	k:box({ 0.12, 0.9, 0.05 }, { 0, 1.6, -0.36 }, nil, 2, "Metal")
	k:box({ 0.5, 0.12, 0.05 }, { 0, 1.8, -0.36 }, nil, 2, "Metal")
	k:box({ 0.1, 0.12, 0.3 }, { 0.62, 1.3, 0 }, nil, 2, "Metal")
	k:box({ 0.1, 0.12, 0.3 }, { -0.62, 1.3, 0 }, nil, 2, "Metal")
end

function R.chest(k, p)
	run(CHEST, "chest", k, p)
end

-- ============================================================ GIOCATTOLI

local TOY = {}

function TOY.teddy(k)
	k:ball(0.95, { 0, 0.58, 0 }, 1, "Fabric")
	k:ball(0.55, { 0, 0.55, -0.2 }, 2, "Fabric")
	for x = -1, 1, 2 do
		k:ball(0.42, { x * 0.3, 0.2, -0.32 }, 1, "Fabric")
		disc(k, { x * 0.3, 0.2, -0.52 }, 0.26, 0.04, 2, "Fabric")
		k:ball(0.36, { x * 0.5, 0.78, -0.12 }, 1, "Fabric")
		k:ball(0.3, { x * 0.27, 1.62, 0 }, 1, "Fabric")
		k:ball(0.16, { x * 0.27, 1.62, -0.08 }, 2, "Fabric")
		k:ball(0.09, { x * 0.14, 1.42, -0.32 }, "nero")
	end
	k:ball(0.78, { 0, 1.3, 0 }, 1, "Fabric")
	k:ball(0.32, { 0, 1.22, -0.32 }, 2, "Fabric")
	k:ball(0.12, { 0, 1.28, -0.47 }, "nero")
	k:wedge({ 0.06, 0.18, 0.18 }, { -0.1, 0.98, -0.38 }, { 0, 90, 0 }, 3)
	k:wedge({ 0.06, 0.18, 0.18 }, { 0.1, 0.98, -0.38 }, { 0, -90, 0 }, 3)
end

function TOY.duck(k)
	k:ball(1.0, { 0, 0.5, 0 }, 1)
	k:ball(0.8, { 0, 0.55, 0.3 }, 1)
	k:ball(0.3, { 0, 0.85, 0.65 }, 1)
	k:ball(0.68, { 0, 1.2, -0.22 }, 1)
	k:box({ 0.3, 0.08, 0.28 }, { 0, 1.12, -0.62 }, nil, 2)
	k:box({ 0.26, 0.06, 0.22 }, { 0, 1.05, -0.58 }, nil, 2)
	for x = -1, 1, 2 do
		k:ball(0.12, { x * 0.17, 1.3, -0.5 }, "nero")
		k:ball(0.45, { x * 0.4, 0.62, 0.15 }, 1)
	end
end

function TOY.robot_toy(k)
	for x = -1, 1, 2 do
		k:box({ 0.25, 0.5, 0.3 }, { x * 0.2, 0.25, 0 }, nil, 2, "Metal")
		k:box({ 0.18, 0.55, 0.18 }, { x * 0.48, 0.85, 0 }, { 0, 0, x * 10 }, 2, "Metal")
		k:ball(0.12, { x * 0.15, 1.5, -0.27 }, "neon_giallo", "Neon")
	end
	k:box({ 0.75, 0.65, 0.5 }, { 0, 0.85, 0 }, nil, 1)
	k:box({ 0.35, 0.25, 0.04 }, { 0, 0.88, -0.26 }, nil, 3)
	k:box({ 0.6, 0.5, 0.5 }, { 0, 1.45, 0 }, nil, 2, "Metal")
	k:box({ 0.3, 0.06, 0.04 }, { 0, 1.33, -0.26 }, nil, "nero")
	k:cyl(0.25, 0.04, { 0, 1.82, 0 }, nil, "nero")
	k:ball(0.12, { 0, 1.96, 0 }, "rosso", "Neon")
	k:cyl(0.25, 0.06, { 0, 0.9, 0.35 }, { 90, 0, 0 }, "oro", "Metal")
	k:box({ 0.35, 0.18, 0.04 }, { 0, 0.9, 0.48 }, nil, "oro", "Metal")
end

function TOY.doll(k)
	cone(k, { 0, 0, 0 }, 0.85, 0.85, 0.35, 3, 1, "Fabric")
	k:cyl(0.3, 0.32, { 0, 1.0, 0 }, nil, 1, "Fabric")
	k:ball(0.52, { 0, 1.42, 0 }, "pelle")
	k:ball(0.56, { 0, 1.5, 0.06 }, 2)
	k:ball(0.22, { -0.3, 1.38, 0.05 }, 2)
	k:ball(0.22, { 0.3, 1.38, 0.05 }, 2)
	for x = -1, 1, 2 do
		k:cyl(0.5, 0.1, { x * 0.24, 0.9, -0.05 }, { 0, 0, x * 18 }, "pelle")
		k:ball(0.07, { x * 0.1, 1.44, -0.25 }, "nero")
	end
	k:ball(0.12, { 0, 1.32, -0.25 }, "rosa")
	k:box({ 0.3, 0.1, 0.06 }, { 0, 1.72, -0.1 }, nil, 3)
end

function TOY.yoyo(k)
	local c = { 0, 0.5, 0 }
	k:cyl(0.3, 1.0, { 0, 0.5, -0.2 }, { 90, 0, 0 }, 1)
	k:cyl(0.3, 1.0, { 0, 0.5, 0.2 }, { 90, 0, 0 }, 1)
	k:cyl(0.12, 0.3, c, { 90, 0, 0 }, "nero")
	disc(k, { 0, 0.5, -0.36 }, 0.6, 0.03, 2)
	disc(k, { 0, 0.5, -0.38 }, 0.2, 0.03, 1)
	k:box({ 0.03, 1.1, 0.03 }, { 0, 1.05, 0 }, nil, "bianco")
	ring(k, { 0, 1.7, 0 }, { 0, 90, 0 }, 0.1, 0.03, 0.03, 6, "bianco")
end

function TOY.rubik(k)
	local c = { 0, 0.62, 0 }
	k:box({ 1.2, 1.2, 1.2 }, c, nil, "nero")
	local cols = { "bianco", "giallo", "rosso", "arancione", "blu", "verde" }
	local n = 0
	for a = -1, 1 do
		for b = -1, 1 do
			n = n + 1
			k:box({ 0.34, 0.34, 0.04 }, { a * 0.38, 0.62 + b * 0.38, -0.61 }, nil, cols[(n * 5) % 6 + 1])
			k:box({ 0.34, 0.04, 0.34 }, { a * 0.38, 1.23, b * 0.38 }, nil, cols[(n * 7 + 2) % 6 + 1])
			k:box({ 0.04, 0.34, 0.34 }, { 0.61, 0.62 + a * 0.38, b * 0.38 }, nil, cols[(n * 11 + 4) % 6 + 1])
		end
	end
end

function TOY.dice(k)
	k:box({ 1.0, 1.0, 1.0 }, { 0, 0.5, 0 }, nil, 1)
	k:cyl(0.03, 0.24, { 0, 1.0, 0 }, nil, "rosso")
	disc(k, { -0.24, 0.74, -0.5 }, 0.2, 0.03, 2)
	disc(k, { 0.24, 0.26, -0.5 }, 0.2, 0.03, 2)
	for i = -1, 1 do
		k:cyl(0.03, 0.2, { 0.5, 0.5 + i * 0.25, i * 0.25 }, { 0, 0, 90 }, 2)
	end
end

function TOY.top(k)
	local t = k:at({ 0, 0, 0 }, { 0, 0, 8 })
	t:ball(0.12, { 0, 0.06, 0 }, "argento", "Metal")
	cone(t, { 0, 0.05, 0 }, 0.6, 0.15, 1.2, 4, 1)
	t:cyl(0.16, 1.3, { 0, 0.72, 0 }, nil, 2)
	cone(t, { 0, 0.8, 0 }, 0.3, 1.1, 0.4, 3, 1)
	t:cyl(0.06, 1.22, { 0, 0.42, 0 }, nil, 3)
	t:cyl(0.45, 0.12, { 0, 1.3, 0 }, nil, 2)
	t:ball(0.18, { 0, 1.53, 0 }, 3)
end

function TOY.blocks(k)
	k:box({ 1.6, 0.6, 0.8 }, { 0, 0.3, 0 }, nil, 1)
	for i = 0, 1 do
		for z = -1, 1, 2 do
			k:cyl(0.15, 0.25, { 0.2 + i * 0.4, 0.67, z * 0.2 }, nil, 1)
			k:cyl(0.15, 0.25, { -0.6 + i * 0.4, 1.27, z * 0.2 }, nil, 2)
		end
	end
	k:box({ 0.8, 0.6, 0.8 }, { -0.4, 0.9, 0 }, nil, 2)
	k:box({ 0.8, 0.6, 0.4 }, { -0.4, 1.5, 0.2 }, nil, 3)
	k:cyl(0.15, 0.25, { -0.6, 1.87, 0.2 }, nil, 3)
	k:cyl(0.15, 0.25, { -0.2, 1.87, 0.2 }, nil, 3)
	k:box({ 0.6, 0.6, 0.6 }, { 1.2, 0.3, -0.5 }, { 0, 20, 0 }, "legno_chiaro", "Wood")
	k:box({ 0.3, 0.3, 0.04 }, { 1.1, 0.3, -0.79 }, { 0, 20, 0 }, 3)
end

function TOY.kite(k)
	local c = { 0, 1.95, 0 }
	local ks = k:at(c, { 0, 0, 0 })
	local cols = { 1, 2, 3, 2 }
	local pos = { { 0, 0.46 }, { 0.46, 0 }, { 0, -0.46 }, { -0.46, 0 } }
	for i = 1, 4 do
		ks:box({ 0.65, 0.65, 0.04 }, { pos[i][1], pos[i][2], 0 }, { 0, 0, 45 }, cols[i], "Fabric")
	end
	ks:box({ 0.04, 1.84, 0.04 }, { 0, 0, -0.04 }, nil, "legno_scuro", "Wood")
	ks:box({ 1.84, 0.04, 0.04 }, { 0, 0, -0.04 }, nil, "legno_scuro", "Wood")
	local pts = { { 0, 1.03 }, { 0.2, 0.7 }, { -0.1, 0.35 }, { 0.1, 0.02 } }
	for i = 1, 3 do
		seg(k, { pts[i][1], pts[i][2], 0 }, { pts[i + 1][1], pts[i + 1][2], 0 }, 0.03, 0.03, "bianco")
		k:box({ 0.2, 0.1, 0.03 }, { pts[i + 1][1], pts[i + 1][2] + 0.05, 0 }, { 0, 0, 30 }, cols[i])
	end
end

function TOY.balloon(k)
	k:ball(1.15, { 0, 2.2, 0 }, 1, nil, 0.05)
	k:ball(0.8, { 0, 1.85, 0 }, 1, nil, 0.05)
	cone(k, { 0, 1.42, 0 }, 0.12, 0.18, 0.06, 1, 1)
	k:ball(0.25, { -0.22, 2.45, -0.4 }, "bianco", nil, 0.4)
	seg(k, { 0, 1.42, 0 }, { 0.12, 0.7, 0 }, 0.03, 0.03, 2)
	seg(k, { 0.12, 0.7, 0 }, { 0, 0, 0 }, 0.03, 0.03, 2)
end

function TOY.balloon_dog(k)
	saus(k, { 0, 0.95, 0.05 }, { 90, 0, 0 }, 0.55, 0.45, 1)
	for x = -1, 1, 2 do
		saus(k, { x * 0.2, 0.42, -0.25 }, { 0, 0, x * 8 + 180 }, 0.55, 0.3, 1, nil, 1)
		saus(k, { x * 0.2, 0.42, 0.35 }, { 0, 0, x * 8 + 180 }, 0.55, 0.3, 1, nil, 1)
		saus(k, { x * 0.15, 1.85, -0.38 }, { 0, 0, -x * 15 }, 0.2, 0.24, 1, nil, 1)
	end
	saus(k, { 0, 1.35, -0.35 }, nil, 0.35, 0.34, 1, nil, 1)
	saus(k, { 0, 1.65, -0.55 }, { 90, 0, 0 }, 0.35, 0.34, 1)
	saus(k, { 0, 1.2, 0.5 }, { -30, 0, 0 }, 0.3, 0.24, 1, nil, 1)
	k:ball(0.12, { 0, 1.65, -0.92 }, 2)
	k:ball(0.2, { 0.12, 1.08, -0.1 }, "bianco", nil, 0.4)
end

-- scatola a sorpresa: cassetta (1) col coperchio aperto, manovella, molla e il pagliaccio che salta fuori
function TOY.spring_box(k)
	k:box({ 1.2, 1.2, 1.2 }, { 0, 0.6, 0 }, nil, 1, "Wood")
	k:box({ 1.24, 0.12, 1.24 }, { 0, 0.06, 0 }, nil, 2, "Wood")
	k:box({ 1.24, 0.1, 1.24 }, { 0, 1.17, 0 }, nil, 2, "Wood")
	k:box({ 0.5, 0.5, 0.04 }, { 0, 0.62, -0.62 }, { 0, 0, 45 }, 3)
	k:box({ 1.2, 1.2, 0.08 }, { 0, 1.7, 0.86 }, { -20, 0, 0 }, 1, "Wood") -- coperchio aperto
	k:cyl(0.3, 0.1, { 0.75, 0.7, 0 }, { 0, 0, 90 }, "argento", "Metal") -- manovella
	k:box({ 0.06, 0.4, 0.08 }, { 0.92, 0.55, 0 }, nil, "argento", "Metal")
	k:cyl(0.2, 0.12, { 1.0, 0.38, 0 }, { 0, 0, 90 }, 2)
	for i = 0, 4 do
		k:cyl(0.06, 0.42, { (i % 2) * 0.06 - 0.03, 1.28 + i * 0.16, 0 }, nil, "argento", "Metal")
	end
	k:cyl(0.12, 0.8, { 0, 2.04, 0 }, nil, 3, "Fabric") -- gorgiera
	k:ball(0.66, { 0, 2.42, 0 }, "pelle")
	k:ball(0.2, { 0, 2.4, -0.33 }, "rosso")
	k:ball(0.09, { -0.13, 2.55, -0.27 }, "nero")
	k:ball(0.09, { 0.13, 2.55, -0.27 }, "nero")
	k:box({ 0.26, 0.05, 0.05 }, { 0, 2.24, -0.29 }, nil, "rosso")
	cone(k, { 0, 2.66, 0 }, 0.45, 0.5, 0.12, 3, 2, "Fabric")
	k:ball(0.16, { 0, 3.14, 0 }, 3, "Fabric")
end

-- marionetta: croce di legno (2) coi fili, pupazzo appeso coi vestiti (1) e il naso lungo
function TOY.puppet(k)
	local top = 3.0
	k:box({ 1.5, 0.1, 0.12 }, { 0, top, 0 }, nil, 2, "Wood")
	k:box({ 0.12, 0.1, 1.0 }, { 0, top + 0.08, 0 }, nil, 2, "Wood")
	k:box({ 0.08, 0.3, 0.08 }, { 0, top + 0.25, 0 }, nil, 2, "Wood")
	local ends = { { -0.7, top, 0, -0.55, 1.15, 0 }, { 0.7, top, 0, 0.55, 1.15, 0 }, { 0, top + 0.08, -0.45, 0, 1.95, -0.05 }, { 0, top + 0.08, 0.45, -0.18, 0.55, 0.1 }, { -0.35, top, 0, 0.18, 0.55, 0.1 } }
	for i = 1, #ends do
		local e = ends[i]
		local dx, dy, dz = e[4] - e[1], e[5] - e[2], e[6] - e[3]
		local len = math.sqrt(dx * dx + dy * dy + dz * dz)
		k:box({ 0.02, len, 0.02 }, { (e[1] + e[4]) / 2, (e[2] + e[5]) / 2, (e[3] + e[6]) / 2 }, { math.deg(math.atan2(dz, dy)), 0, -math.deg(math.asin(dx / len)) }, "bianco", nil, 0.3)
	end
	k:ball(0.5, { 0, 1.7, 0 }, "pelle", "Wood")
	k:cyl(0.35, 0.08, { 0, 1.68, -0.38 }, { 90, 0, 0 }, "pelle", "Wood") -- naso
	k:ball(0.08, { -0.1, 1.8, -0.22 }, "nero")
	k:ball(0.08, { 0.1, 1.8, -0.22 }, "nero")
	cone(k, { 0, 1.88, 0 }, 0.35, 0.5, 0.1, 2, 3, "Fabric")
	k:box({ 0.55, 0.6, 0.35 }, { 0, 1.15, 0 }, nil, 1, "Fabric")
	k:box({ 0.57, 0.08, 0.37 }, { 0, 0.88, 0 }, nil, 3, "Fabric")
	for sx = -1, 1, 2 do
		k:box({ 0.14, 0.55, 0.14 }, { sx * 0.4, 1.25, 0 }, { 0, 0, sx * 25 }, 1, "Fabric")
		k:ball(0.15, { sx * 0.53, 1.0, 0 }, "pelle", "Wood")
		k:box({ 0.17, 0.6, 0.17 }, { sx * 0.15, 0.55, 0 }, nil, 2, "Wood")
		k:box({ 0.2, 0.12, 0.3 }, { sx * 0.15, 0.2, -0.05 }, nil, "marrone_scuro", "Wood")
	end
end

-- scacchi: basamento tornito comune, poi la testa del pezzo
local function chessBase(k, d)
	k:cyl(0.14, d, { 0, 0.07, 0 }, nil, 1)
	k:cyl(0.1, d * 0.86, { 0, 0.19, 0 }, nil, 1)
	k:cyl(0.06, d * 0.72, { 0, 0.27, 0 }, nil, 1)
end

function TOY.chess_pawn(k)
	chessBase(k, 1.0)
	cone(k, { 0, 0.3, 0 }, 0.6, 0.55, 0.3, 3, 1)
	k:cyl(0.08, 0.55, { 0, 0.94, 0 }, nil, 1)
	k:ball(0.56, { 0, 1.22, 0 }, 1)
end

function TOY.chess_rook(k)
	chessBase(k, 1.1)
	cone(k, { 0, 0.3, 0 }, 1.1, 0.72, 0.6, 2, 1)
	k:cyl(0.1, 0.78, { 0, 1.42, 0 }, nil, 1)
	k:cyl(0.3, 0.9, { 0, 1.62, 0 }, nil, 1)
	for i = 0, 3 do
		k:at({ 0, 1.87, 0 }, { 0, i * 90 + 45, 0 }):box({ 0.3, 0.22, 0.2 }, { 0, 0, -0.35 }, nil, 1)
	end
end

function TOY.chess_bishop(k)
	chessBase(k, 1.0)
	cone(k, { 0, 0.3, 0 }, 1.0, 0.6, 0.3, 3, 1)
	k:cyl(0.1, 0.6, { 0, 1.35, 0 }, nil, 1)
	k:ball(0.62, { 0, 1.7, 0 }, 1)
	cone(k, { 0, 1.85, 0 }, 0.3, 0.44, 0.12, 2, 1)
	k:ball(0.16, { 0, 2.2, 0 }, 1)
	k:box({ 0.04, 0.34, 0.24 }, { 0.1, 1.84, -0.13 }, { 0, 45, -35 }, 2) -- taglio della mitra
end

function TOY.chess_knight(k)
	chessBase(k, 1.1)
	k:cyl(0.25, 0.8, { 0, 0.42, 0 }, nil, 1)
	k:box({ 0.5, 1.1, 0.6 }, { 0, 1.0, 0.08 }, { -12, 0, 0 }, 1) -- collo
	k:box({ 0.46, 0.42, 0.85 }, { 0, 1.5, -0.2 }, { 25, 0, 0 }, 1) -- testa
	k:box({ 0.4, 0.3, 0.3 }, { 0, 1.27, -0.56 }, { 25, 0, 0 }, 1) -- muso
	k:box({ 0.18, 1.05, 0.22 }, { 0, 1.2, 0.42 }, { -15, 0, 0 }, 2) -- criniera
	for sx = -1, 1, 2 do
		k:wedge({ 0.1, 0.3, 0.16 }, { sx * 0.14, 1.88, 0.08 }, nil, 1)
		k:ball(0.1, { sx * 0.23, 1.55, -0.3 }, 2)
	end
end

function TOY.chess_queen(k)
	chessBase(k, 1.1)
	cone(k, { 0, 0.3, 0 }, 1.4, 0.66, 0.3, 4, 1)
	k:cyl(0.1, 0.62, { 0, 1.75, 0 }, nil, 1)
	cone(k, { 0, 1.8, 0 }, 0.35, 0.4, 0.7, 2, 1)
	for i = 0, 7 do
		local a = math.rad(i * 45)
		k:ball(0.16, { math.sin(a) * 0.34, 2.2, math.cos(a) * 0.34 }, 2)
	end
	k:ball(0.4, { 0, 2.2, 0 }, 1)
	k:ball(0.16, { 0, 2.45, 0 }, 2)
end

function TOY.chess_king(k)
	chessBase(k, 1.15)
	cone(k, { 0, 0.3, 0 }, 1.5, 0.7, 0.32, 4, 1)
	k:cyl(0.1, 0.66, { 0, 1.85, 0 }, nil, 1)
	cone(k, { 0, 1.9, 0 }, 0.4, 0.42, 0.72, 2, 1)
	k:cyl(0.08, 0.76, { 0, 2.32, 0 }, nil, 2)
	k:box({ 0.12, 0.5, 0.12 }, { 0, 2.6, 0 }, nil, 2)
	k:box({ 0.36, 0.12, 0.12 }, { 0, 2.65, 0 }, nil, 2)
end

function R.toy(k, p)
	run(TOY, "teddy", k, p)
end

-- ============================================================ OSSA

local BONE = {}

function BONE.bone(k)
	k:cyl(1.0, 0.3, { 0, 0.75, 0 }, nil, 1)
	for x = -1, 1, 2 do
		k:ball(0.42, { x * 0.15, 0.21, 0 }, 1)
		k:ball(0.42, { x * 0.15, 1.29, 0 }, 1)
	end
end

function BONE.skull(k)
	k:ball(1.15, { 0, 0.9, 0.05 }, 1)
	k:box({ 0.82, 0.5, 0.7 }, { 0, 0.5, -0.12 }, nil, 1)
	k:box({ 0.7, 0.2, 0.55 }, { 0, 0.14, -0.18 }, nil, 1)
	for x = -1, 1, 2 do
		k:ball(0.32, { x * 0.22, 0.82, -0.33 }, "nero")
		k:ball(0.25, { x * 0.36, 0.6, -0.36 }, 1)
	end
	tip(k:at({ 0, 0.68, -0.48 }, { 0, 0, 180 }), { 0, 0, 0 }, 0.18, 0.2, 0.05, "nero")
	for i = 0, 5 do
		k:box({ 0.08, 0.13, 0.05 }, { -0.25 + i * 0.1, 0.31, -0.47 }, nil, "bianco")
	end
	k:box({ 0.6, 0.03, 0.05 }, { 0, 0.24, -0.47 }, nil, "nero")
end

function BONE.ribcage(k)
	k:cyl(1.75, 0.16, { 0, 0.88, 0.48 }, nil, 1)
	for i = 0, 2 do
		k:ball(0.22, { 0, 0.3 + i * 0.55, 0.5 }, 1)
	end
	local rs = { 0.42, 0.5, 0.52, 0.46 }
	for i = 1, 4 do
		local s = k:at({ 0, 0.35 + i * 0.3, 0 }, { 75, 0, 0 })
		arc(s, rs[i], 95, -35, 3, 0.08, 0.1, 1)
		arc(s, rs[i], 85, 215, 3, 0.08, 0.1, 1)
	end
	k:box({ 0.14, 0.85, 0.06 }, { 0, 0.95, -0.46 }, nil, 1)
end

function BONE.fossil(k)
	k:box({ 2.0, 1.4, 0.4 }, { 0, 0.7, 0 }, { -6, 0, 0 }, 2, "Slate")
	local f = k:at({ 0, 0.75, -0.24 }, { -6, 0, 0 })
	f:box({ 1.2, 0.07, 0.05 }, { 0, 0, 0 }, nil, 1)
	for i = 0, 5 do
		local h = 0.55 - math.abs(i - 2) * 0.08
		f:box({ 0.05, h, 0.05 }, { -0.35 + i * 0.15, 0, 0 }, nil, 1)
	end
	tip(f:at({ -0.62, 0, 0 }, { 0, 0, 90 }), { 0, 0, 0 }, 0.45, 0.3, 0.05, 1)
	f:ball(0.1, { -0.7, 0.06, -0.02 }, "nero")
	f:box({ 0.06, 0.35, 0.05 }, { 0.68, 0.13, 0 }, { 0, 0, -35 }, 1)
	f:box({ 0.06, 0.35, 0.05 }, { 0.68, -0.13, 0 }, { 0, 0, 35 }, 1)
	k:ball(0.3, { 0.9, 0.1, -0.4 }, 2, "Slate")
end

-- dentatura a ferro di cavallo (gengiva + denti) davanti verso -Z; up = 1 denti verso il basso (arcata di sopra)
local function teethArch(k, y, r, up, gum)
	for i = 0, 6 do
		local a = math.rad(195 + i * 25)
		local th = math.deg(math.atan2(-math.cos(a), -math.sin(a)))
		k:box({ 0.28, 0.14, 0.2 }, { r * math.cos(a), y, r * math.sin(a) }, { 0, th, 0 }, gum)
	end
	for i = 0, 5 do
		local a = math.rad(207 + i * 25.2)
		local th = math.deg(math.atan2(-math.cos(a), -math.sin(a)))
		k:box({ 0.17, 0.16, 0.1 }, { (r - 0.04) * math.cos(a), y - up * 0.14, (r - 0.04) * math.sin(a) }, { 0, th, 0 }, "bianco")
	end
end

-- dentiera a molla che batte i denti: piedini arancioni e chiavetta di carica
function BONE.teeth(k)
	for sx = -1, 1, 2 do
		k:box({ 0.3, 0.16, 0.5 }, { sx * 0.25, 0.08, -0.05 }, nil, "arancione")
	end
	k:box({ 0.8, 0.12, 0.5 }, { 0, 0.2, 0.15 }, nil, 2)
	teethArch(k, 0.33, 0.45, -1, 2)
	teethArch(k:at({ 0, 0.42, 0.35 }, { 28, 0, 0 }):at({ 0, 0, -0.35 }), 0.12, 0.45, 1, 2)
	k:cyl(0.3, 0.08, { 0.55, 0.45, 0.3 }, { 0, 0, 90 }, "grigio", "Metal")
	k:box({ 0.05, 0.3, 0.16 }, { 0.72, 0.45, 0.3 }, nil, "grigio", "Metal")
end

-- canini da vampiro: dentiera con le gengive rosse e due zanne lunghe
function BONE.fangs(k)
	teethArch(k, 0.1, 0.5, -1, 2)
	teethArch(k, 0.85, 0.5, 1, 2)
	for sx = -1, 1, 2 do
		local a = math.rad(270 + sx * 30)
		local f = k:at({ 0.5 * math.cos(a), 0.72, 0.5 * math.sin(a) }, { 0, 0, 180 })
		tip(f, { 0, 0, 0 }, 0.16, 0.42, 0.12, "bianco")
	end
	k:box({ 0.9, 0.12, 0.5 }, { 0, 0.92, 0.2 }, nil, 2)
	k:box({ 0.9, 0.12, 0.5 }, { 0, 0.04, 0.2 }, nil, 2)
	k:box({ 0.12, 0.75, 0.12 }, { 0, 0.48, 0.42 }, nil, 2)
end

function R.bone(k, p)
	run(BONE, "bone", k, p)
end

-- ============================================================ CARTA

local PAPER = {}

function PAPER.plane(k)
	k:wedge({ 0.03, 0.6, 1.8 }, { 0.3, 0.36, 0 }, { 0, 0, -90 }, 1)
	k:wedge({ 0.03, 0.6, 1.8 }, { -0.3, 0.36, 0 }, { 0, 0, 90 }, 1)
	k:wedge({ 0.04, 0.3, 1.8 }, { 0, 0.2, 0 }, { 0, 0, 180 }, 2)
	k:box({ 0.02, 0.02, 1.7 }, { 0.15, 0.38, 0.05 }, { 0, 5, 0 }, 2)
	k:box({ 0.02, 0.02, 1.7 }, { -0.15, 0.38, 0.05 }, { 0, -5, 0 }, 2)
end

function PAPER.boat(k)
	local b = k:at({ 0, 0, 0 }, { 0, 90, 0 })
	trap(b, { 0, 0, 0 }, 0.45, 1.0, 1.8, 0.6, 1)
	tip(b, { 0, 0.45, 0 }, 1.0, 0.8, 0.04, 1)
	tip(b, { 0, 0.45, 0.05 }, 0.8, 0.6, 0.04, 2)
	b:box({ 1.8, 0.04, 0.62 }, { 0, 0.43, 0 }, nil, 2)
end

function PAPER.scroll(k)
	k:box({ 0.9, 0.95, 0.03 }, { 0, 0.63, 0 }, nil, 1)
	k:cyl(1.0, 0.22, { 0, 1.13, 0 }, { 0, 0, 90 }, 1)
	k:cyl(1.0, 0.22, { 0, 0.13, 0 }, { 0, 0, 90 }, 1)
	for x = -1, 1, 2 do
		k:ball(0.16, { x * 0.56, 1.13, 0 }, 3, "Wood")
		k:ball(0.16, { x * 0.56, 0.13, 0 }, 3, "Wood")
	end
	for i = 0, 3 do
		k:box({ 0.7 - (i % 2) * 0.2, 0.05, 0.02 }, { -(i % 2) * 0.1, 0.9 - i * 0.17, -0.02 }, nil, 2)
	end
end

function PAPER.map(k)
	local m = k:at({ 0, 0, 0 }, { -10, 0, 0 })
	m:box({ 1.5, 1.1, 0.03 }, { 0, 0.58, 0 }, nil, 1)
	m:cyl(1.1, 0.12, { -0.75, 0.58, 0 }, nil, 1)
	m:cyl(1.1, 0.12, { 0.75, 0.58, 0 }, nil, 1)
	disc(m, { -0.1, 0.55, -0.02 }, 0.6, 0.02, "verde")
	disc(m, { 0.2, 0.7, -0.02 }, 0.4, 0.02, "verde")
	m:box({ 0.25, 0.05, 0.02 }, { 0.2, 0.68, -0.04 }, { 0, 0, 45 }, 2)
	m:box({ 0.25, 0.05, 0.02 }, { 0.2, 0.68, -0.04 }, { 0, 0, -45 }, 2)
	for i = 0, 3 do
		m:box({ 0.08, 0.03, 0.02 }, { -0.45 + i * 0.14, 0.32 + i * 0.09, -0.04 }, { 0, 0, 30 }, "marrone_scuro")
	end
	m:box({ 0.03, 0.2, 0.02 }, { -0.5, 0.95, -0.03 }, nil, 3)
	m:box({ 0.2, 0.03, 0.02 }, { -0.5, 0.95, -0.03 }, nil, 3)
end

function PAPER.envelope(k)
	k:box({ 1.6, 1.0, 0.06 }, { 0, 0.5, 0 }, nil, 1)
	tip(k:at({ 0, 1.0, -0.05 }, { 0, 0, 180 }), { 0, 0, 0 }, 1.6, 0.55, 0.03, 3)
	seg(k, { -0.78, 0.02, -0.04 }, { -0.25, 0.5, -0.04 }, 0.02, 0.02, "grigio_chiaro")
	seg(k, { 0.78, 0.02, -0.04 }, { 0.25, 0.5, -0.04 }, 0.02, 0.02, "grigio_chiaro")
	disc(k, { 0, 0.45, -0.06 }, 0.26, 0.05, 2)
	disc(k, { 0, 0.45, -0.09 }, 0.14, 0.02, 3)
end

function PAPER.ticket(k)
	k:box({ 1.6, 0.8, 0.04 }, { 0, 0.42, 0 }, nil, 1)
	k:box({ 1.5, 0.04, 0.02 }, { 0, 0.74, -0.03 }, nil, 2)
	k:box({ 1.5, 0.04, 0.02 }, { 0, 0.1, -0.03 }, nil, 2)
	for i = 0, 4 do
		k:box({ 0.03, 0.08, 0.02 }, { 0.42, 0.18 + i * 0.12, -0.03 }, nil, "nero")
	end
	k:box({ 0.6, 0.1, 0.02 }, { -0.25, 0.52, -0.03 }, nil, 3)
	k:box({ 0.45, 0.06, 0.02 }, { -0.25, 0.34, -0.03 }, nil, 3)
	k:box({ 0.18, 0.18, 0.02 }, { 0.62, 0.42, -0.03 }, { 0, 0, 45 }, 2)
	k:box({ 0.18, 0.18, 0.02 }, { 0.62, 0.42, -0.03 }, nil, 2)
end

function PAPER.photo(k)
	local f = k:at({ 0, 0, 0 }, { -12, 0, 0 })
	f:box({ 1.0, 1.2, 0.04 }, { 0, 0.62, 0 }, nil, "bianco")
	f:box({ 0.86, 0.8, 0.02 }, { 0, 0.72, -0.03 }, nil, "azzurro")
	f:box({ 0.86, 0.3, 0.02 }, { 0, 0.47, -0.04 }, nil, "verde")
	disc(f, { 0.25, 0.9, -0.04 }, 0.2, 0.02, "giallo")
	f:box({ 0.3, 0.3, 0.02 }, { -0.15, 0.6, -0.045 }, { 0, 0, 45 }, "verde_scuro")
	f:box({ 0.35, 0.12, 0.02 }, { 0, 1.22, -0.03 }, { 0, 0, 5 }, 1, nil, 0.2)
	k:box({ 0.06, 0.9, 0.06 }, { 0, 0.45, 0.28 }, { 20, 0, 0 }, "bianco")
end

-- tappeto: rettangolo con bordo, medaglione al centro, motivi agli angoli e le frange
function PAPER.rug(k)
	local W, D = 3.0, 4.6
	k:box({ W, 0.06, D }, { 0, 0.03, 0 }, nil, 2, "Fabric")
	k:box({ W - 0.5, 0.07, D - 0.5 }, { 0, 0.035, 0 }, nil, 1, "Fabric")
	k:box({ 1.1, 0.08, 1.1 }, { 0, 0.04, 0 }, { 0, 45, 0 }, 2, "Fabric")
	k:box({ 0.6, 0.09, 0.6 }, { 0, 0.045, 0 }, { 0, 45, 0 }, 3, "Fabric")
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			k:box({ 0.35, 0.08, 0.35 }, { sx * 0.85, 0.04, sz * 1.65 }, { 0, 45, 0 }, 3, "Fabric")
		end
	end
	for sz = -1, 1, 2 do
		for i = 0, 6 do
			k:box({ 0.08, 0.03, 0.3 }, { -1.2 + i * 0.4, 0.015, sz * (D / 2 + 0.12) }, nil, "crema", "Fabric")
		end
	end
end

-- ciak del cinema: lavagnetta (1) con le righe (2), asta a strisce oblique aperta sopra
function PAPER.clapperboard(k)
	local b = k:at({ 0, 0, 0 }, { -6, 0, 0 })
	b:box({ 1.6, 1.15, 0.08 }, { 0, 0.6, 0 }, nil, 1)
	for i = 0, 2 do
		b:box({ 1.45, 0.04, 0.02 }, { 0, 0.85 - i * 0.28, -0.05 }, nil, 2)
	end
	b:box({ 0.04, 0.28, 0.02 }, { 0.1, 0.43, -0.05 }, nil, 2)
	b:box({ 0.5, 0.08, 0.02 }, { -0.45, 0.98, -0.05 }, nil, 2)
	local function striped(kk)
		kk:box({ 1.6, 0.2, 0.1 }, { 0, 0, 0 }, nil, 2)
		for i = 0, 3 do
			kk:box({ 0.16, 0.19, 0.11 }, { -0.6 + i * 0.4, 0, 0 }, { 0, 0, -30 }, 1)
		end
	end
	striped(b:at({ 0, 1.28, 0 }))
	striped(b:at({ -0.8, 1.38, 0 }, { 0, 0, 22 }):at({ 0.8, 0.1, 0 }))
	b:cyl(0.14, 0.12, { -0.78, 1.38, 0 }, { 90, 0, 0 }, "argento", "Metal")
end

-- foglio di carta in piedi: righe scritte (2), margine e titolo (3), angolo piegato
function PAPER.sheet(k)
	local f = k:at({ 0, 0, 0 }, { -8, 0, 0 })
	f:box({ 1.2, 1.25, 0.02 }, { 0, 0.625, 0 }, nil, 1)
	f:box({ 0.9, 0.35, 0.02 }, { -0.15, 1.425, 0 }, nil, 1)
	f:wedge({ 0.02, 0.3, 0.3 }, { 0.45, 1.45, 0 }, { 0, 90, 180 }, 1)
	f:wedge({ 0.02, 0.3, 0.3 }, { 0.45, 1.45, -0.02 }, { 0, -90, 0 }, "grigio_chiaro")
	f:box({ 0.6, 0.06, 0.02 }, { -0.2, 1.42, -0.02 }, nil, 3)
	f:box({ 0.025, 1.4, 0.02 }, { -0.4, 0.78, -0.02 }, nil, 3)
	for i = 0, 6 do
		local w = 0.8
		if i % 3 == 2 then
			w = 0.55
		end
		f:box({ w, 0.035, 0.02 }, { -0.33 + w / 2, 1.2 - i * 0.16, -0.02 }, nil, 2)
	end
end

function R.paper(k, p)
	run(PAPER, "plane", k, p)
end

-- ============================================================ GADGET

local GADGET = {}

function GADGET.remote(k)
	local r = k:at({ 0, 0, 0 }, { -8, 0, 0 })
	r:box({ 0.45, 1.4, 0.15 }, { 0, 0.7, 0 }, nil, 1)
	r:cyl(0.04, 0.12, { 0.12, 1.25, -0.08 }, { 90, 0, 0 }, "rosso")
	r:cyl(0.04, 0.26, { 0, 0.98, -0.08 }, { 90, 0, 0 }, 2)
	for row = 0, 3 do
		for col = -1, 1 do
			r:box({ 0.09, 0.07, 0.03 }, { col * 0.12, 0.7 - row * 0.12, -0.08 }, nil, 2)
		end
	end
	r:box({ 0.2, 0.05, 0.16 }, { 0, 1.4, 0 }, nil, "nero")
	k:box({ 0.6, 0.06, 0.5 }, { 0, 0.03, 0.05 }, nil, 1)
end

function GADGET.controller(k)
	local c = k:at({ 0, 0, 0 }, { -10, 0, 0 })
	c:box({ 1.3, 0.55, 0.35 }, { 0, 0.62, 0 }, nil, 1)
	for x = -1, 1, 2 do
		c:ball(0.55, { x * 0.52, 0.34, 0.02 }, 1)
		c:cyl(0.06, 0.2, { x * 0.18, 0.45, -0.18 }, { 90, 0, 0 }, 2)
	end
	c:box({ 0.24, 0.07, 0.04 }, { 0.42, 0.7, -0.18 }, nil, 2)
	c:box({ 0.07, 0.24, 0.04 }, { 0.42, 0.7, -0.18 }, nil, 2)
	local cols = { "verde", "rosso", "blu", "giallo" }
	local pos = { { -0.42, 0.6 }, { -0.52, 0.7 }, { -0.32, 0.7 }, { -0.42, 0.8 } }
	for i = 1, 4 do
		c:ball(0.08, { pos[i][1], pos[i][2], -0.17 }, cols[i])
	end
	c:box({ 0.1, 0.05, 0.03 }, { 0, 0.72, -0.18 }, nil, 2)
end

function GADGET.battery(k)
	k:cyl(0.04, 0.5, { 0, 0.02, 0 }, nil, "argento", "Metal")
	k:cyl(0.7, 0.5, { 0, 0.39, 0 }, nil, 1)
	k:cyl(0.3, 0.5, { 0, 0.89, 0 }, nil, 2)
	k:cyl(0.1, 0.18, { 0, 1.09, 0 }, nil, "argento", "Metal")
	k:box({ 0.16, 0.04, 0.04 }, { 0, 0.88, -0.25 }, nil, 1)
	k:box({ 0.04, 0.16, 0.04 }, { 0, 0.88, -0.25 }, nil, 1)
	k:box({ 0.16, 0.04, 0.04 }, { 0, 0.25, -0.25 }, nil, 2)
end

function GADGET.bulb(k)
	k:ball(0.9, { 0, 0.9, 0 }, 1, "Glass")
	cone(k, { 0, 0.32, 0 }, 0.3, 0.38, 0.6, 2, 1, "Glass")
	for i = 0, 2 do
		k:cyl(0.08, 0.42 - i * 0.02, { 0, 0.11 + i * 0.09, 0 }, nil, "argento", "Metal")
	end
	k:cyl(0.06, 0.18, { 0, 0.03, 0 }, nil, "nero")
	k:box({ 0.03, 0.4, 0.03 }, { -0.1, 0.72, 0 }, nil, "grigio")
	k:box({ 0.03, 0.4, 0.03 }, { 0.1, 0.72, 0 }, nil, "grigio")
	k:box({ 0.25, 0.04, 0.04 }, { 0, 0.92, 0 }, { 0, 0, 10 }, 2, "Neon")
	k:light({ 0, 0.9, 0 }, 2, 10, 1.5)
end

function GADGET.chip(k)
	k:box({ 1.6, 0.08, 1.2 }, { 0, 0.04, 0 }, nil, 1)
	k:box({ 0.8, 0.2, 0.8 }, { 0, 0.18, 0 }, nil, "nero")
	k:box({ 0.3, 0.05, 0.3 }, { 0, 0.3, 0 }, nil, 2, "Metal")
	for i = -1, 1 do
		k:box({ 0.08, 0.04, 0.2 }, { i * 0.25, 0.1, -0.48 }, nil, 2, "Metal")
		k:box({ 0.08, 0.04, 0.2 }, { i * 0.25, 0.1, 0.48 }, nil, 2, "Metal")
		k:box({ 0.2, 0.04, 0.08 }, { 0.48, 0.1, i * 0.25 }, nil, 2, "Metal")
		k:box({ 0.2, 0.04, 0.08 }, { -0.48, 0.1, i * 0.25 }, nil, 2, "Metal")
	end
	k:box({ 0.04, 0.02, 0.5 }, { 0.65, 0.09, 0 }, nil, 2)
	k:box({ 0.3, 0.02, 0.04 }, { -0.65, 0.09, 0.35 }, nil, 2)
end

function GADGET.usb(k)
	k:box({ 0.45, 0.85, 0.2 }, { 0, 0.5, 0 }, nil, 1)
	k:box({ 0.3, 0.4, 0.12 }, { 0, 1.12, 0 }, nil, "argento", "Metal")
	k:box({ 0.08, 0.08, 0.03 }, { -0.06, 1.18, -0.06 }, nil, "nero")
	k:box({ 0.08, 0.08, 0.03 }, { 0.06, 1.18, -0.06 }, nil, "nero")
	k:box({ 0.08, 0.05, 0.03 }, { 0, 0.75, -0.11 }, nil, 2, "Neon")
	ring(k, { 0, 0.06, 0 }, { 0, 90, 0 }, 0.08, 0.03, 0.03, 6, "argento", "Metal")
end

function GADGET.headphones(k)
	arc(k:at({ 0, 0.72, 0 }), 0.66, 0, 180, 8, 0.12, 0.28, 1)
	arc(k:at({ 0, 0.72, 0 }), 0.58, 20, 160, 6, 0.06, 0.2, 2)
	for x = -1, 1, 2 do
		k:box({ 0.1, 0.25, 0.12 }, { x * 0.66, 0.65, 0 }, nil, 1)
		k:cyl(0.25, 0.62, { x * 0.68, 0.33, 0 }, { 0, 0, 90 }, 1)
		k:cyl(0.1, 0.5, { x * 0.52, 0.33, 0 }, { 0, 0, 90 }, 2)
		k:cyl(0.04, 0.35, { x * 0.81, 0.33, 0 }, { 0, 0, 90 }, 2)
	end
end

function GADGET.camera(k)
	k:box({ 1.2, 0.72, 0.45 }, { 0, 0.38, 0 }, nil, 1)
	k:box({ 1.2, 0.08, 0.47 }, { 0, 0.62, 0 }, nil, 2, "Metal")
	k:box({ 0.4, 0.2, 0.35 }, { 0, 0.82, 0.02 }, nil, 1)
	k:cyl(0.4, 0.55, { 0, 0.38, -0.4 }, { 90, 0, 0 }, "nero")
	k:cyl(0.06, 0.6, { 0, 0.38, -0.55 }, { 90, 0, 0 }, 2, "Metal")
	disc(k, { 0, 0.38, -0.6 }, 0.4, 0.03, "vetro", "Glass")
	k:box({ 0.25, 0.12, 0.04 }, { -0.38, 0.75, -0.2 }, nil, "bianco", "Neon")
	k:cyl(0.06, 0.14, { 0.4, 0.69, 0 }, nil, "rosso")
	k:box({ 0.18, 0.5, 0.1 }, { 0.48, 0.38, -0.26 }, nil, 2)
end

function GADGET.drone(k)
	k:box({ 0.6, 0.25, 0.8 }, { 0, 0.42, 0 }, nil, 1)
	for i = 0, 3 do
		local a = i * 90 + 45
		local s = k:at({ 0, 0.45, 0 }, { 0, a, 0 })
		s:box({ 0.1, 0.08, 0.9 }, { 0, 0, -0.55 }, nil, 1)
		s:cyl(0.15, 0.16, { 0, 0.08, -1.0 }, nil, 2)
		s:cyl(0.02, 0.75, { 0, 0.17, -1.0 }, nil, "grigio_chiaro", nil, 0.6)
		s:box({ 0.7, 0.02, 0.07 }, { 0, 0.18, -1.0 }, { 0, a, 0 }, "nero")
	end
	for x = -1, 1, 2 do
		k:box({ 0.05, 0.25, 0.05 }, { x * 0.22, 0.17, 0 }, nil, "nero")
		k:box({ 0.06, 0.05, 0.8 }, { x * 0.22, 0.03, 0 }, nil, "nero")
		k:box({ 0.06, 0.04, 0.03 }, { x * 0.18, 0.45, -0.41 }, nil, 2, "Neon")
	end
	k:ball(0.2, { 0, 0.27, -0.3 }, "nero")
end

function GADGET.watch_smart(k)
	ring(k, { 0, 0.5, 0.25 }, { 0, 90, 0 }, 0.42, 0.08, 0.32, 10, 1)
	k:box({ 0.5, 0.6, 0.18 }, { 0, 0.5, -0.15 }, nil, 1)
	k:box({ 0.42, 0.5, 0.03 }, { 0, 0.5, -0.25 }, nil, 2, "Neon")
	k:box({ 0.2, 0.05, 0.02 }, { 0, 0.55, -0.27 }, nil, "nero")
	k:box({ 0.05, 0.15, 0.02 }, { 0, 0.5, -0.27 }, nil, "nero")
	k:cyl(0.08, 0.1, { 0.28, 0.58, -0.15 }, { 0, 0, 90 }, "argento", "Metal")
	k:light({ 0, 0.5, -0.4 }, 2, 4, 1)
end

function GADGET.joystick(k)
	k:box({ 1.0, 0.3, 0.8 }, { 0, 0.15, 0 }, nil, 1)
	k:box({ 0.9, 0.06, 0.7 }, { 0, 0.32, 0 }, nil, 2)
	k:cyl(0.06, 0.3, { 0, 0.37, 0.05 }, nil, "nero")
	k:cyl(0.55, 0.09, { 0, 0.62, 0.05 }, { 0, 0, 8 }, "argento", "Metal")
	k:ball(0.34, { -0.04, 0.92, 0.05 }, "rosso")
	k:cyl(0.08, 0.16, { 0.3, 0.38, -0.2 }, nil, "giallo")
	k:cyl(0.08, 0.16, { -0.3, 0.38, -0.2 }, nil, "blu")
end

-- mouse del computer: guscio ovale basso, due tasti con la rotellina, filo che esce davanti
function GADGET.mouse(k)
	local W, L = 0.95, 0.6
	k:box({ W, 0.3, L }, { 0, 0.15, 0.05 }, nil, 1)
	k:cyl(0.3, W, { 0, 0.15, -L / 2 + 0.05 }, nil, 1)
	k:cyl(0.3, W, { 0, 0.15, L / 2 + 0.05 }, nil, 1)
	k:box({ W - 0.2, 0.14, L }, { 0, 0.36, 0.1 }, nil, 1)
	k:cyl(0.14, W - 0.2, { 0, 0.36, -L / 2 + 0.1 }, nil, 1)
	k:cyl(0.14, W - 0.2, { 0, 0.36, L / 2 + 0.1 }, nil, 1)
	k:box({ 0.04, 0.08, 0.5 }, { 0, 0.44, -0.3 }, nil, "nero")
	k:box({ W - 0.24, 0.03, 0.04 }, { 0, 0.43, -0.05 }, nil, "nero")
	k:cyl(0.08, 0.18, { 0, 0.45, -0.35 }, { 0, 0, 90 }, 3)
	-- filo
	local P = { { 0, -0.72 }, { 0.15, -1.1 }, { -0.1, -1.45 }, { 0.2, -1.8 } }
	for i = 1, #P - 1 do
		local a, b = P[i], P[i + 1]
		local dx, dz = b[1] - a[1], b[2] - a[2]
		k:box({ 0.06, 0.06, math.sqrt(dx * dx + dz * dz) + 0.04 }, { (a[1] + b[1]) / 2, 0.06, (a[2] + b[2]) / 2 }, { 0, math.deg(math.atan2(dx, dz)), 0 }, 2)
	end
end

-- tastiera del computer: basetta inclinata con tre file di tasti, la barra spaziatrice e il filo
function GADGET.keyboard(k)
	local t = k:at({ 0, 0, 0 }, { -6, 0, 0 })
	t:box({ 2.8, 0.16, 1.15 }, { 0, 0.12, 0 }, nil, 1)
	for row = 0, 2 do
		for col = 0, 6 do
			local x = 1.14 - col * 0.38 + (row % 2) * 0.06
			local c = 2
			if (row == 0 and col == 0) or (row == 1 and col == 6) then
				c = 3
			end
			t:box({ 0.32, 0.1, 0.24 }, { x, 0.25, 0.36 - row * 0.29 }, nil, c)
		end
	end
	t:box({ 1.3, 0.1, 0.22 }, { 0, 0.25, -0.5 }, nil, 2)
	t:box({ 0.4, 0.1, 0.22 }, { 0.98, 0.25, -0.5 }, nil, 2)
	t:box({ 0.4, 0.1, 0.22 }, { -0.98, 0.25, -0.5 }, nil, 2)
	k:box({ 0.06, 0.06, 0.8 }, { 0.6, 0.06, 0.95 }, nil, 2)
end

function R.gadget(k, p)
	run(GADGET, "remote", k, p)
end

-- ============================================================ PESI

local WEIGHT = {}

function WEIGHT.anvil(k)
	k:box({ 1.4, 0.25, 0.9 }, { 0, 0.125, 0 }, nil, 2, "Metal")
	trap(k, { 0, 0.25, 0 }, 0.5, 1.1, 0.6, 0.6, 1, "Metal")
	k:box({ 1.6, 0.45, 0.8 }, { 0, 0.98, 0 }, nil, 1, "Metal")
	k:box({ 1.6, 0.05, 0.8 }, { 0, 1.225, 0 }, nil, "acciaio", "Metal")
	cone(k:at({ -0.8, 1.02, 0 }, { 0, 0, 90 }), { 0, 0, 0 }, 0.9, 0.42, 0.06, 4, 1, "Metal")
	k:box({ 0.4, 0.3, 0.6 }, { 0.98, 1.05, 0 }, nil, 1, "Metal")
end

function WEIGHT.dumbbell(k)
	k:cyl(1.9, 0.12, { 0, 0.45, 0 }, { 0, 0, 90 }, 1, "Metal")
	for x = -1, 1, 2 do
		k:cyl(0.16, 0.9, { x * 0.62, 0.45, 0 }, { 0, 0, 90 }, 2, "Metal")
		k:cyl(0.16, 0.72, { x * 0.78, 0.45, 0 }, { 0, 0, 90 }, 2, "Metal")
		k:cyl(0.08, 0.25, { x * 0.5, 0.45, 0 }, { 0, 0, 90 }, 1, "Metal")
	end
end

function WEIGHT.kettlebell(k)
	k:cyl(0.1, 0.7, { 0, 0.05, 0 }, nil, 1, "Metal")
	k:ball(1.1, { 0, 0.6, 0 }, 1, "Metal")
	arc(k:at({ 0, 1.12, 0 }), 0.36, 0, 180, 6, 0.15, 0.15, 1, "Metal")
	disc(k, { 0, 0.6, -0.52 }, 0.35, 0.06, 2)
end

function WEIGHT.weight_ton(k)
	trap(k, { 0, 0, 0 }, 1.6, 2.0, 1.3, 1.3, 1, "Metal")
	trap(k:at({ 0, 0, 0 }, { 0, 90, 0 }), { 0, 0, 0 }, 1.6, 2.0, 1.3, 1.3, 1, "Metal")
	k:box({ 1.4, 0.1, 1.4 }, { 0, 1.62, 0 }, nil, 2, "Metal")
	arc(k:at({ 0, 1.67, 0 }), 0.35, 0, 180, 5, 0.15, 0.15, 2, "Metal")
	local t = k:at({ 0, 0.8, -0.83 }, { 12.3, 0, 0 })
	-- dal davanti +X e' a sinistra: "1" a +X, "T" a -X
	t:box({ 0.15, 0.7, 0.05 }, { 0.3, 0, 0 }, nil, "bianco")
	t:box({ 0.55, 0.14, 0.05 }, { -0.25, 0.28, 0 }, nil, "bianco")
	t:box({ 0.15, 0.7, 0.05 }, { -0.25, 0, 0 }, nil, "bianco")
end

function WEIGHT.piano_small(k)
	piano(k:at({ 0, 0.25, 0 }, { 0, 0, 10 }), 0.5)
	k:box({ 0.05, 0.6, 0.05 }, { -0.6, 2.7, 0 }, nil, "bianco", nil, 0.3)
	k:box({ 0.05, 0.8, 0.05 }, { 0.1, 2.8, 0 }, nil, "bianco", nil, 0.3)
	k:box({ 0.05, 0.5, 0.05 }, { 0.8, 2.6, 0 }, nil, "bianco", nil, 0.3)
end

function WEIGHT.safe_fall(k)
	safe(k, 0.9)
	k:cyl(1.2, 0.08, { 0, 2.3, 0 }, nil, "beige", "Fabric")
	k:box({ 0.7, 0.08, 0.08 }, { 0, 1.73, 0 }, nil, "beige", "Fabric")
	k:ball(0.16, { 0, 1.78, 0 }, "beige", "Fabric")
end

-- bilancia a due piatti: base, colonna, giogo con l'ago e due piatti appesi ai fili
function WEIGHT.scale(k)
	k:cyl(0.15, 1.3, { 0, 0.075, 0 }, nil, 2, "Metal")
	k:cyl(0.2, 0.8, { 0, 0.25, 0 }, nil, 2, "Metal")
	k:cyl(2.0, 0.16, { 0, 1.35, 0 }, nil, 1, "Metal")
	k:ball(0.3, { 0, 2.4, 0 }, 1, "Metal")
	k:box({ 2.6, 0.1, 0.1 }, { 0, 2.4, 0 }, nil, 1, "Metal")
	tip(k, { 0, 2.45, -0.08 }, 0.1, 0.55, 0.04, 3, "Metal")
	for sx = -1, 1, 2 do
		local x = sx * 1.25
		k:ball(0.16, { x, 2.4, 0 }, 1, "Metal")
		seg(k, { x, 2.38, 0 }, { x - 0.38, 1.05, 0 }, 0.025, 0.025, "grigio_scuro")
		seg(k, { x, 2.38, 0 }, { x + 0.38, 1.05, 0 }, 0.025, 0.025, "grigio_scuro")
		k:cyl(0.06, 1.0, { x, 1.02, 0 }, nil, 1, "Metal")
		k:cyl(0.1, 0.8, { x, 0.94, 0 }, nil, 1, "Metal")
	end
	k:cyl(0.25, 0.32, { -1.25, 1.18, 0 }, nil, 3, "Metal")
end

function R.weight(k, p)
	run(WEIGHT, "anvil", k, p)
end

-- ============================================================ TOMBE

local GRAVE = {}

-- lapide arrotondata (x, z = posizione, h = altezza della parte dritta), RIP inciso davanti
local function headstone(k, x, z, h, rot)
	local g = k:at({ x, 0, z }, rot)
	g:box({ 1.9, 0.3, 0.75 }, { 0, 0.15, 0 }, nil, 2, "Slate")
	g:box({ 1.5, h, 0.32 }, { 0, 0.3 + h / 2, 0 }, nil, 1, "Slate")
	g:cyl(0.32, 1.5, { 0, 0.3 + h, 0 }, { 90, 0, 0 }, 1, "Slate")
	local y = 0.3 + h * 0.62
	local zf = -0.17
	-- dal davanti +X e' a sinistra: la R sta a +X, la P a -X
	-- R
	g:box({ 0.07, 0.42, 0.04 }, { 0.42, y, zf }, nil, 2)
	g:box({ 0.2, 0.07, 0.04 }, { 0.33, y + 0.18, zf }, nil, 2)
	g:box({ 0.2, 0.07, 0.04 }, { 0.33, y, zf }, nil, 2)
	g:box({ 0.07, 0.2, 0.04 }, { 0.24, y + 0.09, zf }, nil, 2)
	g:box({ 0.07, 0.24, 0.04 }, { 0.29, y - 0.11, zf }, { 0, 0, -25 }, 2)
	-- I
	g:box({ 0.07, 0.42, 0.04 }, { 0, y, zf }, nil, 2)
	-- P
	g:box({ 0.07, 0.42, 0.04 }, { -0.24, y, zf }, nil, 2)
	g:box({ 0.2, 0.07, 0.04 }, { -0.33, y + 0.18, zf }, nil, 2)
	g:box({ 0.2, 0.07, 0.04 }, { -0.33, y, zf }, nil, 2)
	g:box({ 0.07, 0.2, 0.04 }, { -0.42, y + 0.09, zf }, nil, 2)
	return g
end

local function moss(k, list)
	for i = 1, #list do
		k:ball(list[i][4], { list[i][1], list[i][2], list[i][3] }, 3, "Grass")
	end
end

function GRAVE.tombstone(k)
	headstone(k, 0, 0, 1.9, nil)
	moss(k, { { -0.8, 0.25, -0.3, 0.35 }, { 0.75, 0.3, -0.25, 0.3 }, { -0.6, 2.35, -0.12, 0.25 } })
end

function GRAVE.cross(k)
	k:box({ 1.6, 0.3, 1.0 }, { 0, 0.15, 0 }, nil, 2, "Slate")
	k:box({ 1.0, 0.35, 0.65 }, { 0, 0.47, 0 }, nil, 2, "Slate")
	k:box({ 0.42, 2.9, 0.34 }, { 0, 2.1, 0 }, nil, 1, "Slate")
	k:box({ 1.6, 0.42, 0.34 }, { 0, 2.75, 0 }, nil, 1, "Slate")
	k:cyl(0.38, 0.55, { 0, 2.75, 0 }, { 90, 0, 0 }, 2, "Slate")
	moss(k, { { 0.6, 0.35, -0.4, 0.35 }, { -0.15, 0.7, -0.3, 0.22 }, { 0.75, 2.92, -0.1, 0.2 } })
end

function GRAVE.grave(k)
	headstone(k, 0, 1.2, 1.3, nil)
	k:box({ 1.5, 0.35, 2.4 }, { 0, 0.175, -0.35 }, nil, "terra")
	k:cyl(2.3, 1.1, { 0, 0.3, -0.35 }, { 90, 0, 0 }, "terra")
	for sx = -1, 1, 2 do
		k:box({ 0.12, 0.3, 2.7 }, { sx * 0.85, 0.15, -0.35 }, nil, 2, "Slate")
	end
	k:box({ 1.82, 0.3, 0.12 }, { 0, 0.15, -1.75 }, nil, 2, "Slate")
	-- mazzo di fiori sul tumulo
	k:cyl(0.5, 0.06, { 0, 0.95, -0.9 }, { 0, 0, 70 }, "foglia")
	k:ball(0.22, { -0.22, 0.88, -0.9 }, "rosso")
	k:ball(0.2, { -0.2, 0.92, -0.75 }, "giallo")
	k:ball(0.2, { -0.28, 0.82, -1.03 }, "bianco")
	moss(k, { { 0.6, 0.6, -1.2, 0.3 }, { -0.5, 0.58, 0.3, 0.28 } })
end

function GRAVE.broken(k)
	-- lapide storta e spezzata, il pezzo di sopra caduto a terra
	local g = k:at({ 0, 0, 0 }, { -10, 0, 12 })
	g:box({ 1.9, 0.3, 0.75 }, { 0, 0.15, 0 }, nil, 2, "Slate")
	g:box({ 1.5, 1.2, 0.32 }, { 0, 0.9, 0 }, nil, 1, "Slate")
	g:wedge({ 0.32, 0.45, 0.8 }, { -0.35, 1.72, 0 }, { 0, 90, 0 }, 1, "Slate")
	g:wedge({ 0.32, 0.25, 0.7 }, { 0.4, 1.62, 0 }, { 0, -90, 0 }, 1, "Slate")
	g:box({ 0.06, 0.5, 0.04 }, { 0.1, 1.2, -0.17 }, { 0, 0, 30 }, "nero")
	g:box({ 0.06, 0.35, 0.04 }, { 0.2, 0.9, -0.17 }, { 0, 0, -20 }, "nero")
	local f = k:at({ 1.4, 0.16, -0.6 }, { 0, 30, 0 })
	f:box({ 1.1, 0.32, 0.7 }, { 0, 0, 0 }, nil, 1, "Slate")
	f:cyl(0.32, 1.1, { 0, 0, -0.35 }, { 0, 0, 90 }, 1, "Slate")
	k:ball(0.4, { -0.9, 0.12, -0.5 }, "terra")
	k:ball(0.3, { 0.6, 0.1, 0.6 }, "terra")
	moss(k, { { -0.7, 0.3, -0.35, 0.3 }, { 1.7, 0.3, -0.75, 0.25 } })
end

function R.grave(k, p)
	run(GRAVE, "tombstone", k, p)
end

-- ============================================================ SFERE

local ORB = {}

function ORB.orb(k)
	k:ball(1.4, { 0, 0.72, 0 }, 1, "Glass", 0.45)
	k:ball(0.8, { 0, 0.72, 0 }, 2, "Neon")
	k:ball(0.25, { 0.35, 0.95, -0.3 }, 1, "Neon")
	k:ball(0.18, { -0.35, 0.5, -0.3 }, 1, "Neon")
	k:light({ 0, 0.72, 0 }, 1, 12, 2)
	k:sparkles({ 0, 0.8, 0 }, 1)
end

function ORB.crystalball(k)
	k:cyl(0.2, 0.9, { 0, 0.1, 0 }, nil, 3, "Metal")
	k:cyl(0.15, 0.6, { 0, 0.27, 0 }, nil, 3, "Metal")
	for i = 0, 2 do
		local s = k:at({ 0, 0.3, 0 }, { 0, i * 120, 0 })
		s:box({ 0.1, 0.4, 0.1 }, { 0, 0.12, -0.38 }, { 30, 0, 0 }, 3, "Metal")
	end
	k:ball(1.2, { 0, 0.92, 0 }, 1, "Glass", 0.4)
	k:ball(0.6, { 0, 0.9, 0 }, 2, "Neon", 0.35)
	k:ball(0.25, { 0.1, 1.0, -0.1 }, 2, "Neon")
	k:light({ 0, 0.95, 0 }, 2, 10, 1.5)
end

function ORB.planet(k)
	local c = { 0, 0.85, 0 }
	k:ball(1.25, c, 1)
	k:ball(0.5, { -0.3, 1.05, -0.38 }, 2)
	k:ball(0.45, { 0.4, 0.7, -0.33 }, 2)
	k:ball(0.4, { 0.5, 1.15, 0.1 }, 2)
	local r = k:at(c, { 0, 0, 20 }):at({ 0, 0, 0 }, { 80, 0, 0 })
	arc(r, 1.0, 0, 360, 14, 0.3, 0.03, 3, nil, 0.15)
end

function ORB.sun(k)
	local c = { 0, 1.05, 0 }
	k:ball(1.1, c, 2, "Neon")
	k:ball(1.3, c, 1, "Neon", 0.5)
	for i = 0, 7 do
		tip(k:at(c, { 0, 0, i * 45 }), { 0, 0.62, 0 }, 0.3, 0.38, 0.15, 1, "Neon")
	end
	for i = 0, 3 do
		tip(k:at(c, { 0, i * 90 + 45, 90 }), { 0, 0.62, 0 }, 0.3, 0.38, 0.15, 1, "Neon")
	end
	k:light(c, 2, 18, 2.5)
end

function ORB.moon(k)
	local c = { 0, 0.68, 0 }
	k:ball(1.3, c, 1, "Slate")
	local cr = { { -0.25, 0.85, -0.5, 0.35 }, { 0.2, 0.5, -0.55, 0.28 }, { 0.45, 0.95, -0.3, 0.3 }, { 0.6, 0.55, 0.1, 0.25 }, { -0.1, 0.35, -0.5, 0.2 } }
	for i = 1, #cr do
		k:ball(cr[i][4], { cr[i][1], cr[i][2], cr[i][3] }, 2, "Slate")
	end
	k:light(c, 1, 8, 0.8)
end

function ORB.blackhole(k)
	local c = { 0, 0.7, 0 }
	k:ball(0.9, c, "nero")
	k:ball(1.05, c, 1, "Neon", 0.65)
	local r = k:at(c, { 0, 0, 15 }):at({ 0, 0, 0 }, { 75, 0, 0 })
	arc(r, 0.85, 0, 360, 12, 0.3, 0.03, 1, "Neon", 0.1)
	arc(r, 1.25, 0, 360, 14, 0.4, 0.03, 3, "Neon", 0.45)
	k:light(c, 1, 14, 2)
	k:sparkles(c, 3)
end

function ORB.atom(k)
	local c = { 0, 0.9, 0 }
	k:ball(0.35, { 0.08, 0.95, 0 }, 2, "Neon")
	k:ball(0.35, { -0.1, 0.88, 0.05 }, 1, "Neon")
	k:ball(0.32, { 0.02, 0.82, -0.1 }, 2, "Neon")
	for i = 0, 2 do
		local r = k:at(c, { 0, 0, i * 60 }):at({ 0, 0, 0 }, { 90, 0, 0 })
		arc(r, 0.85, 0, 360, 8, 0.04, 0.04, 1, "Neon")
		r:ball(0.16, { 0.85 * math.cos(math.rad(i * 110)), 0.85 * math.sin(math.rad(i * 110)), 0 }, 1, "Neon")
	end
	k:light(c, 1, 10, 1.5)
end

function ORB.eye(k)
	local c = { 0, 0.72, 0 }
	k:ball(1.3, c, "bianco")
	disc(k, { 0, 0.72, -0.59 }, 0.62, 0.1, 1)
	disc(k, { 0, 0.72, -0.65 }, 0.28, 0.04, "nero")
	k:ball(0.1, { -0.1, 0.84, -0.66 }, "bianco", "Neon")
	k:box({ 0.03, 0.35, 0.03 }, { 0.6, 0.8, -0.2 }, { 0, 0, 20 }, "rosso")
	k:box({ 0.03, 0.3, 0.03 }, { 0.55, 0.45, -0.3 }, { 0, 0, -30 }, "rosso")
	k:box({ 0.03, 0.3, 0.03 }, { -0.2, 1.3, -0.3 }, { 0, 0, 70 }, "rosso")
	k:cyl(0.5, 0.25, { 0, 0.7, 0.75 }, { 90, 0, 0 }, "carne")
	k:light({ 0, 0.72, -0.9 }, 1, 6, 1)
end

function ORB.soul(k)
	local L = { { 0, 0.48, 0.9 }, { 0.1, 1.0, 0.7 }, { 0.04, 1.42, 0.5 }, { -0.08, 1.72, 0.32 }, { 0, 1.95, 0.16 } }
	for i = 1, #L do
		k:ball(L[i][3], { L[i][1], L[i][2], 0 }, 1, "Neon", 0.35)
	end
	k:ball(0.3, { 0, 0.5, 0.05 }, 3, "Neon", 0.3)
	k:ball(0.13, { -0.15, 0.62, -0.38 }, 2)
	k:ball(0.13, { 0.15, 0.62, -0.38 }, 2)
	k:light({ 0, 0.8, 0 }, 1, 10, 1.5)
	k:sparkles({ 0, 1.2, 0 }, 1)
end

function ORB.bubble(k)
	k:ball(1.4, { 0, 0.72, 0 }, 1, "Glass", 0.6)
	k:ball(0.25, { -0.3, 1.05, -0.45 }, "bianco", nil, 0.3)
	k:ball(0.12, { -0.12, 1.2, -0.52 }, "bianco", nil, 0.3)
	k:ball(0.35, { 0.85, 0.2, -0.3 }, 2, "Glass", 0.6)
	k:ball(0.2, { -0.8, 1.4, 0.2 }, 2, "Glass", 0.6)
end

-- ---------------------------------------------------------- faccine (palla col viso disegnato davanti)
local FC = { 0, 0.78, 0 } -- centro della faccia
local FR = 0.78 -- raggio

-- sotto-kit appoggiato sulla faccia nel punto (x, y) visto da davanti: il -Z locale esce dalla superficie
local function surf(k, x, y, lift)
	local zz = FR * FR - x * x - y * y
	if zz < 0 then
		zz = 0
	end
	local nx, ny, nz = x / FR, y / FR, -math.sqrt(zz) / FR
	local th = -math.asin(nx)
	local ph = math.asin(math.max(-1, math.min(1, ny / math.cos(th))))
	local r = FR + (lift or 0)
	return k:at({ FC[1] + nx * r, FC[2] + ny * r, FC[3] + nz * r }, { math.deg(ph), math.deg(th), 0 })
end

-- tratto (sopracciglio, bocca...) che segue i punti pts {x, y} sulla faccia
local function stroke(k, pts, th, c)
	for i = 1, #pts - 1 do
		local a, b = pts[i], pts[i + 1]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		local len = math.sqrt(dx * dx + dy * dy)
		surf(k, (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, -0.015):box({ len + th * 0.6, th, 0.08 }, nil, { 0, 0, math.deg(math.atan2(dy, dx)) }, c or "nero")
	end
end

-- punti di un arco: centro (cx, cy), raggi rx/ry, da a0 a a1 gradi in n pezzi
local function arcPts(cx, cy, rx, ry, a0, a1, n)
	local out = {}
	for i = 0, n do
		local a = math.rad(a0 + (a1 - a0) * i / n)
		out[#out + 1] = { cx + rx * math.cos(a), cy + ry * math.sin(a) }
	end
	return out
end

-- dischetto sulla faccia (occhio, guancia, pupilla)
local function spot(k, x, y, d, c, mat, lift)
	surf(k, x, y, lift or -0.02):cyl(0.08, d, nil, { 90, 0, 0 }, c, mat)
end

local function faceBall(k)
	k:ball(FR * 2, FC, 1)
	k:cyl(0.1, 0.7, { 0, 0.05, 0 }, nil, 1)
end

local function dotEyes(k)
	for sx = -1, 1, 2 do
		spot(k, sx * 0.26, 0.17, 0.25, "nero", nil, -0.01)
		spot(k, sx * 0.26 - 0.05, 0.22, 0.08, "bianco", nil, 0.01)
	end
end

local function cheeks(k)
	spot(k, -0.44, -0.08, 0.24, 2, nil, -0.025)
	spot(k, 0.44, -0.08, 0.24, 2, nil, -0.025)
end

-- sorriso contento
function ORB.face(k)
	faceBall(k)
	dotEyes(k)
	cheeks(k)
	stroke(k, arcPts(0, -0.04, 0.38, 0.27, 200, 340, 6), 0.09)
end

-- risata: occhi chiusi a "^", boccone aperta a D con la lingua
function ORB.face_laugh(k)
	faceBall(k)
	for sx = -1, 1, 2 do
		stroke(k, { { sx * 0.25 - 0.12, 0.12 }, { sx * 0.25, 0.24 }, { sx * 0.25 + 0.12, 0.12 } }, 0.06)
	end
	cheeks(k)
	local w = { 0.56, 0.5, 0.4, 0.24 }
	for i = 1, #w do
		surf(k, 0, -0.12 - i * 0.07, -0.02):box({ w[i], 0.08, 0.08 }, nil, nil, "nero")
	end
	surf(k, 0, -0.38, -0.012):box({ 0.24, 0.08, 0.08 }, nil, nil, "rosa")
	surf(k, 0, -0.12, -0.012):box({ 0.5, 0.05, 0.08 }, nil, nil, "bianco")
end

-- triste: sopracciglia all'insu' in mezzo, bocca all'ingiu', lacrima
function ORB.face_sad(k)
	faceBall(k)
	dotEyes(k)
	for sx = -1, 1, 2 do
		stroke(k, { { sx * 0.36, 0.3 }, { sx * 0.13, 0.38 } }, 0.05)
	end
	stroke(k, arcPts(0, -0.42, 0.26, 0.15, 30, 150, 5), 0.07)
	spot(k, 0.27, -0.02, 0.12, "azzurro", "Glass", 0)
	k:ball(0.16, { 0.3, 0.42, -0.68 }, "azzurro", "Glass")
end

-- arrabbiato: sopracciglia a V, bocca storta e denti stretti
function ORB.face_angry(k)
	faceBall(k)
	dotEyes(k)
	for sx = -1, 1, 2 do
		stroke(k, { { sx * 0.4, 0.4 }, { sx * 0.1, 0.27 } }, 0.08)
	end
	surf(k, 0, -0.27, -0.02):box({ 0.4, 0.14, 0.08 }, nil, nil, "nero")
	surf(k, 0, -0.27, -0.01):box({ 0.34, 0.07, 0.08 }, nil, nil, "bianco")
	stroke(k, { { -0.24, -0.33 }, { 0.24, -0.33 } }, 0.04)
	k:smoke({ 0, 1.6, 0 }, 0.4, "grigio")
end

-- a bocca aperta: occhioni tondi, sopracciglia alte, bocca a O
function ORB.face_wow(k)
	faceBall(k)
	for sx = -1, 1, 2 do
		spot(k, sx * 0.25, 0.16, 0.34, "bianco", nil, -0.015)
		spot(k, sx * 0.25, 0.14, 0.14, "nero", nil, 0.005)
		stroke(k, arcPts(sx * 0.25, 0.3, 0.14, 0.1, 30, 150, 3), 0.05)
	end
	spot(k, 0, -0.3, 0.26, "nero", nil, -0.01)
	spot(k, 0, -0.36, 0.2, "nero", nil, -0.01)
end

-- assonnato: occhi chiusi a lineetta, boccuccia, tre Z che volano via
function ORB.face_sleepy(k)
	faceBall(k)
	for sx = -1, 1, 2 do
		stroke(k, arcPts(sx * 0.25, 0.2, 0.13, 0.06, 200, 340, 3), 0.05)
	end
	cheeks(k)
	spot(k, 0.05, -0.3, 0.14, "nero", nil, -0.01)
	local zs = { { 0.75, 1.55, 0.3 }, { 1.0, 1.85, 0.22 }, { 1.2, 2.1, 0.16 } }
	for i = 1, #zs do
		local x, y, z = zs[i][1], zs[i][2], zs[i][3]
		k:box({ z, z * 0.22, 0.06 }, { x, y + z / 2, -0.3 }, nil, 3)
		k:box({ z, z * 0.22, 0.06 }, { x, y - z / 2, -0.3 }, nil, 3)
		k:box({ z * 1.3, z * 0.22, 0.06 }, { x, y, -0.3 }, { 0, 0, -45 }, 3)
	end
end

-- nausea: occhi a X, bocca ondulata con la lingua di fuori
function ORB.face_sick(k)
	faceBall(k)
	for sx = -1, 1, 2 do
		stroke(k, { { sx * 0.25 - 0.09, 0.07 }, { sx * 0.25 + 0.09, 0.25 } }, 0.05)
		stroke(k, { { sx * 0.25 - 0.09, 0.25 }, { sx * 0.25 + 0.09, 0.07 } }, 0.05)
	end
	stroke(k, { { -0.3, -0.24 }, { -0.18, -0.3 }, { -0.06, -0.24 }, { 0.06, -0.3 }, { 0.18, -0.24 }, { 0.3, -0.3 } }, 0.06)
	surf(k, 0.08, -0.36, 0.02):box({ 0.16, 0.2, 0.08 }, { 0, -0.02, 0 }, nil, "rosa")
	k:ball(0.17, { 0.08, 0.34, -0.72 }, "rosa")
end

-- virus: pallina con dodici spuntoni a pomello tutt'intorno
function ORB.virus(k)
	local c = { 0, 0.95, 0 }
	k:ball(1.1, c, 1)
	local D = { { 0, 0 }, { 0, 180 } }
	for i = 0, 4 do
		D[#D + 1] = { i * 72, 63 }
		D[#D + 1] = { i * 72 + 36, 117 }
	end
	for i = 1, #D do
		local s = radial(k, c, D[i][1], D[i][2])
		s:cyl(0.3, 0.09, { 0, 0.66, 0 }, nil, 2)
		s:ball(0.2, { 0, 0.84, 0 }, 3)
	end
	k:ball(0.22, { 0.25, 1.15, -0.45 }, 2)
	k:ball(0.18, { -0.3, 0.75, -0.45 }, 2)
end

-- batterio: capsula sdraiata con peletti tutt'intorno e la coda (flagello) ondulata
function ORB.bacterium(k)
	local y, L, d = 0.56, 1.3, 0.76
	k:cyl(L, d, { 0, y, 0 }, { 0, 0, 90 }, 1)
	k:ball(d, { L / 2, y, 0 }, 1)
	k:ball(d, { -L / 2, y, 0 }, 1)
	k:ball(0.3, { 0.25, y + 0.2, -0.24 }, 2)
	k:ball(0.24, { -0.35, y + 0.12, -0.28 }, 2)
	-- peletti (pili)
	for i = 0, 7 do
		local x = -0.6 + (i % 4) * 0.4
		local a = (i * 135) % 360 + 10
		local s = k:at({ x, y, 0 }, { a, 0, 0 })
		s:cyl(0.22, 0.04, { 0, d / 2 + 0.08, 0 }, nil, 2)
	end
	-- flagello a zig-zag dietro la punta -X
	local P = { { -L / 2 - d / 2 + 0.05, y }, { -1.4, y + 0.25 }, { -1.75, y - 0.05 }, { -2.1, y + 0.25 }, { -2.45, y } }
	for i = 1, #P - 1 do
		seg(k, { P[i][1], P[i][2], 0 }, { P[i + 1][1], P[i + 1][2], 0 }, 0.07, 0.07, 2)
	end
end

function R.orb(k, p)
	run(ORB, "orb", k, p)
end

-- ============================================================ PORTALI

local PORTAL = {}

function PORTAL.ring(k)
	local c = { 0, 3.6, 0 }
	k:box({ 4.0, 0.5, 1.6 }, { 0, 0.25, 0 }, nil, 2, "Slate")
	for x = -1, 1, 2 do
		k:box({ 0.7, 1.4, 1.0 }, { x * 1.5, 1.0, 0 }, { 0, 0, x * -20 }, 2, "Slate")
	end
	ring(k, c, nil, 2.9, 0.5, 0.65, 16, 2, "Metal")
	disc(k, c, 5.4, 0.06, 1, "Neon", 0.45)
	for i = 0, 5 do
		local a = math.rad(i * 60 + 30)
		k:box({ 0.2, 0.3, 0.05 }, { 2.9 * math.cos(a), 3.6 + 2.9 * math.sin(a), -0.34 }, { 0, 0, i * 60 + 30 }, 1, "Neon")
	end
	k:ball(0.6, { 0, 3.6, 0 }, 3, "Neon", 0.3)
	k:light(c, 1, 22, 2)
	k:sparkles(c, 1)
end

function PORTAL.door(k)
	k:box({ 4.6, 0.3, 1.8 }, { 0, 0.15, 0 }, nil, 2, "Slate")
	for x = -1, 1, 2 do
		k:box({ 0.7, 5.6, 0.9 }, { x * 1.85, 3.1, 0 }, nil, 2, "Slate")
		k:box({ 0.15, 3.5, 0.05 }, { x * 1.85, 3.0, -0.47 }, nil, 1, "Neon")
	end
	k:box({ 4.6, 0.7, 1.0 }, { 0, 6.2, 0 }, nil, 2, "Slate")
	arc(k:at({ 0, 6.5, 0 }), 1.5, 0, 180, 6, 0.4, 0.8, 2, "Slate")
	k:box({ 3.0, 5.55, 0.1 }, { 0, 3.1, 0 }, nil, 1, "Neon", 0.3)
	ring(k, { 0, 3.1, -0.1 }, nil, 1.0, 0.12, 0.05, 10, 3, "Neon")
	ring(k, { 0, 3.1, -0.12 }, nil, 0.5, 0.1, 0.05, 6, 3, "Neon")
	k:ball(0.5, { 0, 7.3, -0.3 }, 1, "Neon")
	k:light({ 0, 3, -1 }, 1, 20, 2)
end

function PORTAL.vortex(k)
	local c = { 0, 3.1, 0 }
	local R1 = { { 2.8, 11, 2, 0 }, { 1.95, 8, 1, 0.5 }, { 1.1, 6, 2, 1.0 } }
	for i = 1, 3 do
		local r = k:at({ 0, 3.1, R1[i][4] }, { 0, 0, i * 25 })
		arc(r, R1[i][1], 0, 360, R1[i][2], 0.35, 0.3, R1[i][3], "Neon", 0.15)
	end
	disc(k, { 0, 3.1, 1.3 }, 2.0, 0.1, "nero")
	k:ball(0.6, { 0, 3.1, 1.2 }, 2, "Neon", 0.4)
	disc(k, { 0, 3.1, 0.6 }, 5.0, 0.05, 1, "Neon", 0.6)
	k:light(c, 2, 22, 2)
	k:sparkles(c, 2)
end

function PORTAL.mirror(k)
	k:box({ 2.2, 4.0, 0.08 }, { 0, 2.6, 0 }, nil, 2, "Glass", 0.15)
	disc(k, { 0, 4.6, 0 }, 2.2, 0.08, 2, "Glass", 0.15)
	k:box({ 1.8, 3.6, 0.04 }, { 0, 2.6, -0.06 }, nil, 3, "Neon", 0.7)
	for x = -1, 1, 2 do
		k:box({ 0.25, 4.0, 0.25 }, { x * 1.2, 2.6, 0 }, nil, 1, "Metal")
		k:box({ 0.3, 0.6, 1.0 }, { x * 1.2, 0.3, 0 }, nil, 1, "Metal")
		k:ball(0.3, { x * 1.2, 0.6, 0 }, 1, "Metal")
	end
	k:box({ 2.65, 0.25, 0.25 }, { 0, 0.6, 0 }, nil, 1, "Metal")
	arc(k:at({ 0, 4.6, 0 }), 1.2, 0, 180, 8, 0.25, 0.25, 1, "Metal")
	k:ball(0.4, { 0, 5.9, 0 }, 1, "Metal")
	k:light({ 0, 3, -0.8 }, 3, 10, 1)
end

-- wormhole: imbuto di anelli che si stringono andando indietro, buco nero in fondo e bagliore davanti
function PORTAL.wormhole(k)
	local c = { 0, 3.1, 0 }
	local L = { { 2.8, 14, 1 }, { 2.15, 12, 2 }, { 1.6, 10, 1 }, { 1.1, 8, 2 }, { 0.7, 6, 1 } }
	for i = 1, #L do
		ring(k, { 0, 3.1, -0.3 + (i - 1) * 1.1 }, { 0, 0, i * 17 }, L[i][1], 0.3 - i * 0.03, 0.25, L[i][2], L[i][3], "Neon", 0.1 + i * 0.06)
	end
	disc(k, { 0, 3.1, 4.5 }, 1.0, 0.2, "nero")
	k:ball(0.5, { 0, 3.1, 4.3 }, 3, "Neon", 0.3)
	disc(k, { 0, 3.1, -0.4 }, 5.4, 0.04, 2, "Neon", 0.75)
	k:light(c, 1, 22, 2)
	k:sparkles({ 0, 3.1, 2.0 }, 3)
end

function R.portal(k, p)
	run(PORTAL, "ring", k, p)
end

-- ============================================================ NUVOLE

local CLOUD = {}

local function cloudBalls(k, y, c1, c2, m, t)
	local B = {
		{ 0, 1.3, 0, 2.2 }, { -1.2, 0.95, 0, 1.6 }, { 1.2, 1.0, 0.1, 1.7 }, { -0.5, 2.0, 0, 1.5 }, { 0.6, 1.9, -0.1, 1.6 },
		{ -2.0, 0.75, 0, 1.1 }, { 2.05, 0.75, 0, 1.1 }, { 0, 0.85, -0.6, 1.4 }, { 0, 1.0, 0.7, 1.4 },
	}
	for i = 1, #B do
		local c = c1
		if B[i][2] < 0.9 then
			c = c2
		end
		k:ball(B[i][4], { B[i][1], B[i][2] + y, B[i][3] }, c, m, t)
	end
end

function CLOUD.cloud(k)
	cloudBalls(k, 0, 1, 2)
end

function CLOUD.storm(k)
	cloudBalls(k, 1.6, 1, 1)
	local P = { { 0.25, 2.0 }, { -0.35, 1.15 }, { 0.25, 1.05 }, { -0.2, 0.05 } }
	for i = 1, 3 do
		seg(k, { P[i][1], P[i][2], -0.3 }, { P[i + 1][1], P[i + 1][2], -0.3 }, 0.22, 0.12, 2, "Neon")
	end
	k:light({ 0, 1, -0.5 }, 2, 16, 3)
end

-- nuvolone temporalesco largo e piatto con tre grossi fulmini a zig-zag appesi sotto
function CLOUD.lightning(k)
	local B = {
		{ 0, 3.2, 0, 2.3 }, { -1.5, 3.0, 0.1, 1.9 }, { 1.5, 3.05, -0.1, 2.0 }, { -0.7, 3.9, 0, 1.7 }, { 0.8, 3.85, 0.1, 1.8 },
		{ -2.8, 2.85, 0, 1.4 }, { 2.8, 2.85, 0.1, 1.4 }, { 0, 2.8, -0.8, 1.6 }, { 0, 3.0, 0.8, 1.6 },
	}
	for i = 1, #B do
		k:ball(B[i][4], { B[i][1], B[i][2], B[i][3] }, 1)
	end
	-- fulmini: x, y di attacco, larghezza dei denti, lunghezza
	local L = { { -1.7, 2.5, 0.35, 1.7 }, { 0.15, 2.3, 0.45, 2.3 }, { 1.8, 2.5, 0.35, 1.4 } }
	for j = 1, #L do
		local x, y, w, h = L[j][1], L[j][2], L[j][3], L[j][4]
		local P = { { x + w * 0.4, y }, { x - w * 0.6, y - h * 0.45 }, { x + w * 0.5, y - h * 0.55 }, { x - w * 0.4, y - h } }
		for i = 1, 3 do
			seg(k, { P[i][1], P[i][2], -0.6 }, { P[i + 1][1], P[i + 1][2], -0.6 }, 0.26 - i * 0.04, 0.14, 2, "Neon")
		end
	end
	k:light({ 0, 1.5, -0.8 }, 2, 18, 3)
end

function CLOUD.rain(k)
	cloudBalls(k, 1.6, 1, 1)
	for i = 0, 11 do
		local x = -1.8 + (i % 6) * 0.72 + (math.floor(i / 6)) * 0.3
		local y = 0.3 + ((i * 7) % 5) * 0.28
		local z = -0.3 + math.floor(i / 6) * 0.6
		k:box({ 0.07, 0.3, 0.07 }, { x, y, z }, nil, 2, nil, 0.2)
	end
end

function CLOUD.snow(k)
	cloudBalls(k, 1.6, 1, 1)
	for i = 0, 6 do
		local x = -1.8 + i * 0.6
		local y = 0.25 + ((i * 3) % 4) * 0.35
		local z = -0.4 + (i % 2) * 0.7
		k:box({ 0.3, 0.06, 0.06 }, { x, y, z }, { 0, 0, 45 }, 2, "Neon")
		k:box({ 0.3, 0.06, 0.06 }, { x, y, z }, { 0, 0, -45 }, 2, "Neon")
	end
end

function CLOUD.fog(k)
	local B = { { 0, 0.6, 0, 2.2 }, { -1.8, 0.45, 0.3, 1.8 }, { 1.9, 0.5, -0.2, 1.9 }, { -0.9, 0.5, -1.0, 1.6 }, { 1.0, 0.4, 1.0, 1.7 }, { -3.0, 0.35, -0.3, 1.3 }, { 3.0, 0.35, 0.4, 1.3 }, { 0.2, 0.35, -1.6, 1.2 } }
	for i = 1, #B do
		local c = 1
		if i % 2 == 0 then
			c = 2
		end
		k:ball(B[i][4], { B[i][1], B[i][2], B[i][3] }, c, nil, 0.5)
	end
	k:smoke({ 0, 0.5, 0 }, 3, 1)
end

function CLOUD.smoke(k)
	local B = { { 0, 0.35, 0.7 }, { 0.15, 0.85, 0.85 }, { -0.12, 1.45, 1.05 }, { 0.2, 2.15, 1.3 }, { -0.15, 2.95, 1.55 }, { 0.12, 3.75, 1.8 } }
	for i = 1, #B do
		local c = 1
		if i % 2 == 0 then
			c = 2
		end
		k:ball(B[i][3], { B[i][1], B[i][2], 0 }, c, nil, 0.2)
	end
	k:smoke({ 0, 0.4, 0 }, 2, 1)
end

function R.cloud(k, p)
	run(CLOUD, "cloud", k, p)
end

-- ============================================================ FIAMME

local FLAME = {}

local function flameShape(k, c1, c2, c3, m1)
	local O = { { 0, 0.8, 1.6 }, { 0.05, 1.4, 1.25 }, { -0.02, 1.9, 0.95 }, { 0.06, 2.32, 0.65 }, { 0.12, 2.65, 0.4 } }
	for i = 1, #O do
		k:ball(O[i][3], { O[i][1], O[i][2], 0 }, c1, m1, 0.25)
	end
	tip(k, { 0.14, 2.7, 0 }, 0.3, 0.45, 0.3, c1, m1, 0.25)
	tip(k:at({ 0.6, 0.9, 0 }, { 0, 0, -22 }), { 0, 0, 0 }, 0.5, 1.0, 0.4, c1, m1, 0.25)
	tip(k:at({ -0.6, 0.85, 0 }, { 0, 0, 22 }), { 0, 0, 0 }, 0.45, 0.85, 0.4, c1, m1, 0.25)
	tip(k:at({ 0, 0.9, -0.6 }, { 0, 90, 0 }):at({ 0, 0, 0 }, { 0, 0, -20 }), { 0, 0, 0 }, 0.45, 0.8, 0.4, c1, m1, 0.25)
	k:ball(1.05, { 0, 0.65, -0.12 }, c2, "Neon", 0.1)
	k:ball(0.75, { 0, 1.15, -0.12 }, c2, "Neon", 0.1)
	k:ball(0.45, { 0.03, 1.55, -0.12 }, c2, "Neon", 0.1)
	k:ball(0.55, { 0, 0.5, -0.2 }, c3, "Neon")
	k:light({ 0, 1, 0 }, c2, 14, 2)
end

function FLAME.fire(k)
	flameShape(k, 1, 2, "giallo_chiaro", "Neon")
	k:fire({ 0, 0.8, 0 }, 4)
end

function FLAME.blue(k)
	flameShape(k, "neon_blu", "azzurro", "bianco", "Neon")
	k:fire({ 0, 0.8, 0 }, 4, "neon_blu")
end

function FLAME.green(k)
	flameShape(k, "neon_verde", "lime", "giallo_chiaro", "Neon")
	k:fire({ 0, 0.8, 0 }, 4, "neon_verde")
end

function FLAME.black(k)
	flameShape(k, "ombra", "neon_viola", "magia", nil)
	k:fire({ 0, 0.8, 0 }, 4, "ombra")
	k:smoke({ 0, 2, 0 }, 1.5, "ombra")
end

function FLAME.spark(k)
	local c = { 0, 1.2, 0 }
	k:ball(0.55, c, 2, "Neon")
	k:ball(1.0, c, 1, "Neon", 0.6)
	local D = { { 0, 0 }, { 0, 180 }, { 0, 90 }, { 0, -90 }, { 90, 90 }, { 90, -90 }, { 45, 45 }, { 225, 45 }, { 135, 135 }, { 315, 135 } }
	for i = 1, #D do
		local s = radial(k, c, D[i][1], D[i][2])
		local l = 0.9
		if i > 6 then
			l = 0.55
		end
		tip(s, { 0, 0.2, 0 }, 0.16, l, 0.16, 1, "Neon")
	end
	k:light(c, 1, 14, 2.5)
	k:sparkles(c, 1)
end

function R.flame(k, p)
	run(FLAME, "fire", k, p)
end

-- ============================================================ CRISTALLI

local CRYSTAL = {}

-- un cristallo: prisma a sezione rombica + punta a tetto incrociato
local function crystal(k, pos, yaw, tilt, w, h, c, m, t, full)
	local s = k:at(pos, { 0, yaw, tilt })
	s:box({ w, h, w }, { 0, h / 2, 0 }, { 0, 45, 0 }, c, m, t)
	tip(s:at({ 0, h, 0 }, { 0, 45, 0 }), { 0, 0, 0 }, w, w * 1.1, w, c, m, t)
	if full then
		tip(s:at({ 0, h, 0 }, { 0, -45, 0 }), { 0, 0, 0 }, w, w * 1.1, w, c, m, t)
	end
end

function CRYSTAL.crystal(k)
	k:ball(1.6, { 0, 0.1, 0.1 }, "pietra_scura", "Slate")
	k:ball(1.1, { 0.8, 0.05, -0.2 }, "pietra", "Slate")
	crystal(k, { 0, 0.3, 0 }, 0, 0, 0.6, 1.9, 1, "Glass", 0.2, true)
	crystal(k, { 0.4, 0.3, -0.2 }, 30, -30, 0.45, 1.2, 1, "Glass", 0.2)
	crystal(k, { -0.4, 0.3, 0.1 }, -20, 35, 0.45, 1.3, 1, "Glass", 0.2)
	crystal(k, { 0.1, 0.25, 0.45 }, 90, 35, 0.4, 1.0, 1, "Glass", 0.2)
	crystal(k, { -0.2, 0.2, -0.45 }, -90, 40, 0.35, 0.8, 1, "Glass", 0.2)
	crystal(k, { 0.85, 0.3, -0.3 }, 10, -45, 0.3, 0.6, 1, "Glass", 0.2)
	k:box({ 0.25, 1.3, 0.25 }, { 0, 1.1, 0 }, { 0, 45, 0 }, 2, "Neon")
	k:light({ 0, 1.2, 0 }, 2, 10, 1.5)
end

function CRYSTAL.ice(k)
	k:ball(1.4, { 0, 0.05, 0 }, 2, "Snow")
	k:ball(0.9, { -0.8, 0.05, 0.2 }, 2, "Snow")
	crystal(k, { 0, 0.3, 0 }, 10, 5, 0.9, 1.6, 1, "Ice", 0.15, true)
	crystal(k, { 0.6, 0.2, -0.1 }, 40, -35, 0.7, 1.1, 1, "Ice", 0.15)
	crystal(k, { -0.6, 0.2, -0.2 }, -30, 40, 0.75, 1.0, 1, "Ice", 0.15)
	crystal(k, { 0.2, 0.2, 0.6 }, 100, 40, 0.6, 0.9, 1, "Ice", 0.15)
	k:box({ 0.6, 0.5, 0.6 }, { 0.75, 0.25, -0.75 }, { 0, 20, 0 }, 1, "Ice", 0.2)
	k:box({ 0.45, 0.4, 0.45 }, { -0.6, 0.2, -0.85 }, { 10, -15, 0 }, 1, "Ice", 0.2)
end

function CRYSTAL.amethyst(k)
	k:ball(2.6, { 0, 1.3, 0.35 }, "pietra", "Slate")
	disc(k, { 0, 1.3, -0.62 }, 2.2, 0.2, "viola")
	disc(k, { 0, 1.3, -0.68 }, 1.9, 0.1, "indaco")
	local D = { { -90, 90, 0, 0, 0.32, 0.7 }, { -60, 70, 0.5, 0.35, 0.28, 0.55 }, { -120, 70, -0.5, 0.3, 0.28, 0.55 }, { -60, 115, 0.45, -0.4, 0.28, 0.5 }, { -120, 115, -0.45, -0.45, 0.28, 0.5 }, { -90, 60, 0, 0.6, 0.25, 0.45 }, { -90, 125, 0, -0.6, 0.25, 0.45 }, { -40, 90, 0.75, 0, 0.22, 0.4 }, { -140, 90, -0.75, 0, 0.22, 0.4 } }
	for i = 1, #D do
		crystal(k, { D[i][3], 1.3 + D[i][4], -0.6 }, D[i][1], D[i][2], D[i][5], D[i][6], "viola", "Glass", 0.1)
	end
	k:light({ 0, 1.3, -1.2 }, "magia", 8, 1)
end

function CRYSTAL.salt(k)
	local C = {
		{ 0, 0.45, 0, 0.9, 0, 0 }, { 0.65, 0.3, -0.2, 0.6, 20, 10 }, { -0.6, 0.3, 0.15, 0.6, -15, 5 }, { 0.1, 1.1, 0.05, 0.5, 30, 15 },
		{ -0.3, 0.2, -0.6, 0.4, 40, 0 }, { 0.4, 0.2, 0.6, 0.4, 10, 20 }, { -0.25, 0.85, -0.25, 0.4, 15, 30 }, { 0.5, 0.75, 0.2, 0.35, 45, 10 },
		{ 1.0, 0.15, 0.4, 0.3, 30, 0 }, { -1.0, 0.15, -0.3, 0.3, 10, 0 },
	}
	for i = 1, #C do
		local c = "bianco"
		if i % 3 == 0 then
			c = "rosa_chiaro"
		end
		k:box({ C[i][4], C[i][4], C[i][4] }, { C[i][1], C[i][2], C[i][3] }, { C[i][6], C[i][5], 0 }, c, "Glass", 0.15)
	end
end

function R.crystal_cluster(k, p)
	run(CRYSTAL, "crystal", k, p)
end

-- ============================================================ POZZE

local SLIME = {}

local function puddle(k, c, m, t)
	local D = {
		{ 0, 0, 1.0 }, { 0.6, 0.2, 1.0 }, { -0.6, -0.1, 1.0 }, { 0.1, -0.65, 0.9 }, { -0.2, 0.65, 0.95 },
		{ 0.9, -0.4, 0.7 }, { -0.95, 0.45, 0.6 }, { 0.55, 0.75, 0.6 }, { -0.6, -0.7, 0.6 }, { 1.2, 0.25, 0.5 },
	}
	for i = 1, #D do
		k:cyl(0.12, D[i][3], { D[i][1], 0.06, D[i][2] }, nil, c, m, t)
	end
end

function SLIME.slime(k)
	puddle(k, 1, nil, 0.1)
	k:ball(0.9, { -0.1, -0.05, 0.1 }, 1, nil, 0.1)
	k:ball(0.3, { 0.6, 0.1, -0.3 }, 2, nil, 0.3)
	k:ball(0.22, { -0.6, 0.1, -0.5 }, 2, nil, 0.3)
	k:ball(0.18, { 0.3, 0.42, 0.1 }, 2, nil, 0.3)
end

function SLIME.water(k)
	puddle(k, 1, "Glass", 0.3)
	ring(k, { 0.2, 0.13, -0.1 }, { 90, 0, 0 }, 0.5, 0.04, 0.03, 8, 2, nil, 0.3)
	ring(k, { 0.2, 0.13, -0.1 }, { 90, 0, 0 }, 0.85, 0.04, 0.03, 10, 2, nil, 0.4)
	k:ball(0.15, { 0.2, 0.3, -0.1 }, 1, "Glass", 0.2)
end

function SLIME.oil(k)
	puddle(k, 1, "Glass", 0)
	disc(k:at({ 0, 0, 0 }, { -90, 0, 0 }), { 0.3, 0.2, 0.135 }, 0.6, 0.02, "viola", "Neon", 0.6)
	disc(k:at({ 0, 0, 0 }, { -90, 0, 0 }), { -0.4, -0.3, 0.135 }, 0.5, 0.02, "verde_acqua", "Neon", 0.6)
	disc(k:at({ 0, 0, 0 }, { -90, 0, 0 }), { 0.6, -0.5, 0.135 }, 0.35, 0.02, "rosa", "Neon", 0.6)
	k:cyl(0.7, 0.55, { -1.1, 0.28, 0.7 }, { 0, 30, 90 }, 2, "Metal")
	k:cyl(0.06, 0.57, { -1.1, 0.28, 0.7 }, { 0, 30, 90 }, "rosso", "Metal")
	k:cyl(0.25, 0.12, { -0.75, 0.4, 0.5 }, { 0, 30, 90 }, 2, "Metal")
end

function SLIME.lava(k)
	puddle(k, "lava", "Neon")
	k:ball(0.5, { 0.5, -0.05, 0.3 }, "pietra_scura", "Basalt")
	k:ball(0.4, { -0.7, -0.05, -0.2 }, "pietra_scura", "Basalt")
	k:ball(0.35, { 0.1, -0.05, -0.8 }, "pietra_scura", "Basalt")
	k:ball(0.3, { -0.2, 0.12, 0.5 }, "fiamma", "Neon")
	k:ball(0.22, { 0.8, 0.12, -0.5 }, "fiamma", "Neon")
	k:fire({ 0, 0.2, 0 }, 3)
	k:light({ 0, 0.5, 0 }, "lava", 14, 2)
end

function SLIME.glue(k)
	puddle(k, 1, nil, 0.05)
	local b = k:at({ -0.9, 0.24, 0.5 }, { 0, -30, 80 })
	b:cyl(0.7, 0.45, { 0, 0, 0 }, nil, "bianco")
	cone(b, { 0, 0.35, 0 }, 0.25, 0.38, 0.1, 2, 2)
	b:box({ 0.25, 0.35, 0.02 }, { 0, 0, -0.23 }, nil, 2)
	k:ball(0.5, { -0.2, -0.05, 0.1 }, 1, nil, 0.05)
end

function SLIME.honey(k)
	puddle(k, 1, "Glass", 0.1)
	k:ball(0.7, { 0.1, -0.1, 0 }, 1, "Glass", 0.1)
	local d = k:at({ -0.4, 0.2, 0.2 }, { 0, 30, 80 })
	d:cyl(0.8, 0.1, { 0, 0.2, 0 }, nil, "legno_chiaro", "Wood")
	for i = 0, 2 do
		d:cyl(0.12, 0.38 - i * 0.04, { 0, -0.35 + i * 0.16, 0 }, nil, "legno_chiaro", "Wood")
	end
	d:ball(0.3, { 0, -0.45, 0 }, 1, "Glass", 0.1)
end

function SLIME.acid(k)
	puddle(k, 1, "Neon", 0.2)
	local B = { { 0.4, 0.3, 0.4 }, { -0.5, -0.2, 0.35 }, { 0.1, -0.7, 0.3 }, { -0.3, 0.6, 0.25 }, { 0.9, -0.3, 0.2 } }
	for i = 1, #B do
		k:ball(B[i][3], { B[i][1], 0.1, B[i][2] }, 2, "Neon", 0.3)
	end
	k:smoke({ 0, 0.3, 0 }, 1.5, 1)
	k:light({ 0, 0.5, 0 }, 1, 10, 1.5)
end

function SLIME.ink(k)
	puddle(k, "blu_notte", "Glass", 0)
	local b = k:at({ -0.9, 0.2, 0.4 }, { 0, -20, 80 })
	b:box({ 0.4, 0.4, 0.4 }, { 0, 0, 0 }, nil, "vetro", "Glass")
	b:box({ 0.32, 0.25, 0.32 }, { 0, -0.04, 0 }, nil, "blu_notte")
	b:cyl(0.15, 0.2, { 0, 0.27, 0 }, nil, "vetro", "Glass")
	local q = k:at({ 0.6, 0.1, 0.2 }, { 0, 40, 85 })
	q:box({ 0.04, 1.0, 0.04 }, { 0, 0.2, 0 }, nil, "bianco")
	q:box({ 0.25, 0.6, 0.03 }, { 0.1, 0.4, 0 }, nil, "bianco")
end

function R.slime_puddle(k, p)
	run(SLIME, "slime", k, p)
end

-- ============================================================ TRAPPOLE

local TRAP = {}

function TRAP.beartrap(k)
	k:cyl(0.08, 0.7, { 0, 0.04, 0 }, nil, 2, "Metal")
	k:cyl(0.06, 0.5, { 0, 0.11, 0 }, nil, 2, "Metal")
	local j = k:at({ 0, 0.1, 0 }, { 90, 0, 0 })
	arc(j, 0.8, 5, 175, 4, 0.08, 0.12, 1, "Metal")
	arc(j, 0.8, 185, 355, 4, 0.08, 0.12, 1, "Metal")
	for i = 0, 7 do
		local a = i * 45 + 22.5
		local ra = math.rad(a)
		tip(k:at({ 0.8 * math.cos(ra), 0.16, 0.8 * math.sin(ra) }, { 0, -90 - a, 0 }), { 0, 0, 0 }, 0.26, 0.32, 0.05, 1, "Metal")
	end
	for x = -1, 1, 2 do
		k:box({ 0.7, 0.08, 0.16 }, { x * 1.15, 0.06, 0 }, nil, 2, "Metal")
		k:cyl(0.3, 0.14, { x * 1.4, 0.1, 0 }, { 0, 0, 90 }, 1, "Metal")
	end
end

function TRAP.spikes(k)
	k:box({ 2.0, 0.15, 2.0 }, { 0, 0.075, 0 }, nil, 1, "DiamondPlate")
	for x = -1, 1 do
		for z = -1, 1 do
			cone(k, { x * 0.62, 0.15, z * 0.62 }, 0.55, 0.32, 0.12, 2, 1, "Metal")
			k:cyl(0.25, 0.06, { x * 0.62, 0.82, z * 0.62 }, nil, 2, "Metal")
		end
	end
end

function TRAP.net(k)
	k:cyl(1.0, 0.08, { 0, 0.5, 0 }, nil, 2, "Wood")
	for i = 0, 7 do
		local s = radial(k, { 0, 1.0, 0 }, i * 45, 129.8)
		s:box({ 0.04, 1.56, 0.04 }, { 0, 0.78, 0 }, nil, 1, "Fabric")
	end
	ring(k, { 0, 0.33, 0 }, { 90, 0, 22.5 }, 0.83, 0.04, 0.04, 8, 1, "Fabric")
	ring(k, { 0, 0.66, 0 }, { 90, 0, 22.5 }, 0.43, 0.04, 0.04, 8, 1, "Fabric")
	for i = 0, 3 do
		local a = math.rad(i * 90)
		k:ball(0.18, { 1.2 * math.cos(a), 0.09, 1.2 * math.sin(a) }, "pietra_scura")
	end
end

function TRAP.cage_small(k)
	k:cyl(0.1, 1.1, { 0, 0.05, 0 }, nil, 2, "Metal")
	k:cyl(0.07, 1.0, { 0, 1.1, 0 }, nil, 2, "Metal")
	for i = 0, 9 do
		local a = math.rad(i * 36)
		k:cyl(1.0, 0.04, { 0.46 * math.cos(a), 0.6, 0.46 * math.sin(a) }, nil, 1, "Metal")
	end
	cone(k, { 0, 1.13, 0 }, 0.28, 0.95, 0.25, 3, 2, "Metal")
	ring(k, { 0, 1.52, 0 }, nil, 0.1, 0.04, 0.04, 6, 1, "Metal")
end

function TRAP.mousetrap(k)
	k:box({ 1.4, 0.1, 0.7 }, { 0, 0.05, 0 }, nil, 1, "Wood")
	k:cyl(0.5, 0.12, { 0, 0.16, 0.05 }, { 0, 0, 90 }, 2, "Metal")
	k:box({ 0.04, 0.04, 0.6 }, { -0.35, 0.12, 0.35 }, nil, 2, "Metal")
	k:box({ 0.04, 0.04, 0.6 }, { 0.35, 0.12, 0.35 }, nil, 2, "Metal")
	k:box({ 0.74, 0.04, 0.04 }, { 0, 0.12, 0.64 }, nil, 2, "Metal")
	k:box({ 0.03, 0.03, 0.55 }, { 0.1, 0.13, 0 }, nil, 2, "Metal")
	k:box({ 0.25, 0.03, 0.25 }, { 0, 0.115, -0.22 }, nil, 2, "Metal")
	k:wedge({ 0.4, 0.3, 0.4 }, { 0, 0.28, -0.2 }, { 0, 30, 0 }, "formaggio")
	disc(k:at({ 0, 0.28, -0.2 }, { 0, 30, 0 }), { 0.08, -0.05, -0.08 }, 0.08, 0.05, "senape")
end

function TRAP.banana_peel(k)
	k:cyl(0.3, 0.32, { 0, 0.18, 0 }, nil, "giallo")
	k:cyl(0.15, 0.1, { 0, 0.4, 0 }, nil, "marrone_scuro")
	for i = 0, 3 do
		local s = k:at({ 0, 0.1, 0 }, { 0, i * 90 + 20, 0 })
		s:box({ 0.3, 0.05, 0.75 }, { 0, -0.02, -0.42 }, { 12, 0, 0 }, "giallo")
		s:box({ 0.22, 0.03, 0.6 }, { 0, 0.02, -0.38 }, { 12, 0, 0 }, "crema")
		s:box({ 0.3, 0.06, 0.08 }, { 0, -0.1, -0.8 }, nil, "marrone")
	end
end

function TRAP.marbles(k)
	local M = { { 0, 0, 0.4, 1 }, { 0.5, 0.2, 0.32, "rosso" }, { -0.45, 0.3, 0.3, 2 }, { 0.2, -0.5, 0.35, "giallo" }, { -0.3, -0.4, 0.3, 3 }, { 0.75, -0.3, 0.28, "viola" }, { -0.8, -0.1, 0.32, "arancione" }, { 0.1, 0.6, 0.3, "verde" } }
	for i = 1, #M do
		k:ball(M[i][3], { M[i][1], M[i][3] / 2, M[i][2] }, M[i][4], "Glass", 0.15)
		k:ball(M[i][3] * 0.5, { M[i][1], M[i][3] / 2, M[i][2] }, "bianco", "Neon", 0.5)
	end
	k:ball(0.6, { -0.6, 0.3, 0.6 }, "cuoio", "Fabric")
	k:cyl(0.12, 0.25, { -0.6, 0.62, 0.6 }, nil, "cuoio", "Fabric")
end

function TRAP.caltrops(k)
	local P = { { 0, 0, 0 }, { 0.8, 0.3, 40 }, { -0.7, 0.4, 80 }, { 0.1, -0.7, 20 } }
	for i = 1, #P do
		local c = { P[i][1], 0.14, P[i][2] }
		k:ball(0.12, c, 1, "Metal")
		local D = { { 0, 0 }, { P[i][3], 109.5 }, { P[i][3] + 120, 109.5 }, { P[i][3] + 240, 109.5 } }
		for j = 1, 4 do
			local s = radial(k, c, D[j][1], D[j][2])
			s:cyl(0.42, 0.08, { 0, 0.21, 0 }, nil, 1, "Metal")
		end
	end
end

function TRAP.tripwire(k)
	for x = -1, 1, 2 do
		k:box({ 0.12, 0.7, 0.12 }, { x * 1.2, 0.35, 0 }, nil, 2, "Wood")
	end
	k:box({ 1.2, 0.02, 0.02 }, { -0.6, 0.35, 0 }, nil, "grigio_chiaro", "Metal")
	k:box({ 1.2, 0.02, 0.02 }, { 0.6, 0.35, 0 }, nil, "grigio_chiaro", "Metal")
	k:cyl(0.25, 0.18, { -1.1, 0.48, -0.15 }, nil, "argento", "Metal")
	k:cyl(0.25, 0.18, { -1.3, 0.48, -0.15 }, nil, "argento", "Metal")
	cone(k, { 1.2, 0.45, -0.15 }, 0.2, 0.25, 0.1, 2, "oro", "Metal")
	k:ball(0.06, { 1.2, 0.43, -0.15 }, "oro", "Metal")
end

function TRAP.landmine(k)
	k:cyl(0.25, 1.2, { 0, 0.125, 0 }, nil, 1, "Metal")
	k:cyl(0.06, 1.25, { 0, 0.2, 0 }, nil, 2, "Metal")
	k:cyl(0.06, 0.8, { 0, 0.28, 0 }, nil, 2, "Metal")
	k:cyl(0.1, 0.25, { 0, 0.35, 0 }, nil, "grigio", "Metal")
	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		k:cyl(0.05, 0.08, { 0.48 * math.cos(a), 0.27, 0.48 * math.sin(a) }, nil, "grigio", "Metal")
	end
	k:ball(0.08, { 0.25, 0.32, -0.2 }, "neon_rosso", "Neon")
end

function R.trap_obj(k, p)
	run(TRAP, "beartrap", k, p)
end

-- ============================================================ TECNOLOGIA

local TECH = {}

function TECH.robot_arm(k)
	k:cyl(0.4, 1.4, { 0, 0.2, 0 }, nil, 2, "Metal")
	k:cyl(0.4, 1.0, { 0, 0.6, 0 }, nil, 1)
	local a = k:at({ 0, 0, 0 }, { 0, 90, 0 }) -- x locale = avanti (-Z)
	a:cyl(0.6, 0.6, { 0, 1.0, 0 }, { 90, 0, 0 }, 2, "Metal")
	seg(a, { 0, 1.0, 0 }, { 0.6, 2.4, 0 }, 0.4, 0.4, 1)
	a:cyl(0.5, 0.45, { 0.6, 2.4, 0 }, { 90, 0, 0 }, 2, "Metal")
	seg(a, { 0.6, 2.4, 0 }, { 1.5, 2.1, 0 }, 0.32, 0.32, 1)
	a:cyl(0.4, 0.32, { 1.5, 2.1, 0 }, { 90, 0, 0 }, 2, "Metal")
	a:box({ 0.3, 0.2, 0.4 }, { 1.55, 1.9, 0 }, nil, 2, "Metal")
	a:box({ 0.08, 0.35, 0.08 }, { 1.48, 1.65, -0.14 }, nil, 2, "Metal")
	a:box({ 0.08, 0.35, 0.08 }, { 1.48, 1.65, 0.14 }, nil, 2, "Metal")
	a:box({ 0.1, 0.1, 0.05 }, { 0.3, 1.6, -0.21 }, nil, "neon_verde", "Neon")
	k:box({ 1.0, 0.04, 0.04 }, { 0, 0.42, -0.7 }, nil, "nero")
end

function TECH.satellite(k)
	k:box({ 0.9, 1.1, 0.9 }, { 0, 1.0, 0 }, nil, 2, "Foil")
	for x = -1, 1, 2 do
		k:box({ 0.6, 0.08, 0.08 }, { x * 0.75, 1.0, 0 }, nil, 1, "Metal")
		k:box({ 1.6, 0.9, 0.05 }, { x * 1.85, 1.0, 0 }, nil, "blu_scuro", "Glass", 0.05)
		k:box({ 0.04, 0.92, 0.06 }, { x * 1.85, 1.0, 0 }, nil, 1, "Metal")
		k:box({ 1.62, 0.04, 0.06 }, { x * 1.85, 1.0, 0 }, nil, 1, "Metal")
	end
	local d = k:at({ 0, 1.55, -0.1 }, { -30, 0, 0 })
	cone(d, { 0, 0, 0 }, 0.3, 0.25, 1.0, 3, 1, "Metal")
	d:cyl(0.5, 0.04, { 0, 0.5, 0 }, nil, 1, "Metal")
	d:ball(0.1, { 0, 0.75, 0 }, "neon_rosso", "Neon")
	cone(k:at({ 0, 0.45, 0 }, { 180, 0, 0 }), { 0, 0, 0 }, 0.25, 0.2, 0.35, 2, "grigio_scuro", "Metal")
end

function TECH.antenna(k)
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			local s = radial(k, { sx * 0.7, 0, sz * 0.7 }, math.deg(math.atan2(-sz, sx)), 11)
			s:box({ 0.1, 4.08, 0.1 }, { 0, 2.04, 0 }, nil, 1, "Metal")
		end
	end
	for i = 1, 3 do
		local y = i * 1.0
		local w = 0.7 - 0.55 * y / 4
		k:box({ 2 * w, 0.06, 0.06 }, { 0, y, -w }, nil, 1, "Metal")
		k:box({ 2 * w, 0.06, 0.06 }, { 0, y, w }, nil, 1, "Metal")
		k:box({ 0.06, 0.06, 2 * w }, { w, y, 0 }, nil, 1, "Metal")
		k:box({ 0.06, 0.06, 2 * w }, { -w, y, 0 }, nil, 1, "Metal")
	end
	k:cyl(1.0, 0.08, { 0, 4.5, 0 }, nil, 1, "Metal")
	k:ball(0.22, { 0, 5.05, 0 }, 2, "Neon")
	cone(k:at({ 0, 3.2, -0.3 }, { -90, 0, 0 }), { 0, 0, 0 }, 0.2, 0.2, 0.8, 2, 1, "Metal")
	k:light({ 0, 5.05, 0 }, 2, 10, 2)
end

function TECH.generator(k)
	for x = -1, 1, 2 do
		k:box({ 0.08, 1.3, 0.08 }, { x * 0.85, 0.75, -0.55 }, nil, 2, "Metal")
		k:box({ 0.08, 1.3, 0.08 }, { x * 0.85, 0.75, 0.55 }, nil, 2, "Metal")
		k:cyl(0.15, 0.4, { x * 0.75, 0.2, 0.45 }, { 0, 0, 90 }, "gomma")
	end
	k:box({ 1.78, 0.08, 1.18 }, { 0, 1.4, 0 }, nil, 2, "Metal")
	k:box({ 1.6, 0.8, 1.0 }, { 0, 0.75, 0 }, nil, 1)
	k:box({ 1.1, 0.35, 0.8 }, { 0, 1.25, 0.05 }, nil, 1)
	k:cyl(0.12, 0.22, { 0.3, 1.48, 0.05 }, nil, "nero")
	k:box({ 0.7, 0.45, 0.04 }, { 0.3, 0.75, -0.52 }, nil, "grigio_scuro")
	k:box({ 0.12, 0.12, 0.03 }, { 0.15, 0.8, -0.55 }, nil, "nero")
	k:box({ 0.12, 0.12, 0.03 }, { 0.45, 0.8, -0.55 }, nil, "nero")
	k:box({ 0.08, 0.08, 0.03 }, { 0.3, 0.6, -0.55 }, nil, "neon_verde", "Neon")
	k:cyl(0.6, 0.25, { -0.6, 1.05, 0.62 }, { 0, 0, 90 }, "grigio", "Metal")
	k:smoke({ -0.95, 1.05, 0.62 }, 1, "fumo")
end

function TECH.reactor(k)
	k:cyl(0.4, 2.3, { 0, 0.2, 0 }, nil, 2, "Metal")
	k:cyl(0.08, 2.32, { 0, 0.36, 0 }, nil, "giallo")
	k:cyl(2.0, 1.2, { 0, 1.4, 0 }, nil, "vetro", "Glass", 0.5)
	k:cyl(2.0, 0.7, { 0, 1.4, 0 }, nil, 1, "Neon")
	for i = 0, 2 do
		k:cyl(0.12, 1.4, { 0, 0.8 + i * 0.6, 0 }, nil, 2, "Metal")
	end
	k:cyl(0.4, 1.9, { 0, 2.6, 0 }, nil, 2, "Metal")
	cone(k, { 0, 2.8, 0 }, 0.4, 1.4, 0.5, 2, 2, "Metal")
	for x = -1, 1, 2 do
		k:box({ 0.25, 2.2, 0.25 }, { x * 1.05, 1.5, 0.3 }, nil, "grigio", "Metal")
		k:box({ 0.3, 0.25, 0.25 }, { x * 0.9, 2.55, 0.3 }, nil, "grigio", "Metal")
	end
	k:light({ 0, 1.5, 0 }, 1, 20, 2.5)
end

function TECH.terminal(k)
	k:box({ 0.9, 1.5, 0.7 }, { 0, 0.75, 0.1 }, nil, 1, "Metal")
	k:box({ 1.6, 0.15, 1.0 }, { 0, 1.55, -0.05 }, { -12, 0, 0 }, 1, "Metal")
	k:box({ 1.3, 0.06, 0.5 }, { 0, 1.65, -0.15 }, { -12, 0, 0 }, 2, "Metal")
	k:box({ 0.08, 0.6, 0.12 }, { 0, 1.95, 0.35 }, nil, 1, "Metal")
	local sc = k:at({ 0, 2.6, 0.3 }, { 10, 0, 0 })
	sc:box({ 1.7, 1.15, 0.15 }, { 0, 0, 0 }, nil, 1, "Metal")
	sc:box({ 1.5, 0.95, 0.03 }, { 0, 0, -0.08 }, nil, "ciano", "Neon")
	for i = 0, 3 do
		sc:box({ 1.0 - (i % 2) * 0.4, 0.06, 0.02 }, { -0.15 - (i % 2) * 0.2, 0.3 - i * 0.18, -0.1 }, nil, "blu_scuro")
	end
	k:light({ 0, 2.6, -0.5 }, "ciano", 10, 1.5)
end

function TECH.turret(k)
	for i = 0, 2 do
		local s = radial(k, { 0, 1.0, 0 }, i * 120 + 90, 145)
		s:box({ 0.12, 1.2, 0.12 }, { 0, 0.6, 0 }, nil, 2, "Metal")
	end
	k:cyl(0.3, 0.5, { 0, 1.1, 0 }, nil, "grigio_scuro", "Metal")
	k:box({ 1.0, 0.7, 1.0 }, { 0, 1.6, 0.05 }, nil, 1, "Metal")
	k:box({ 1.02, 0.15, 1.02 }, { 0, 1.4, 0.05 }, nil, 2)
	for x = -1, 1, 2 do
		k:cyl(1.2, 0.15, { x * 0.22, 1.6, -0.9 }, { 90, 0, 0 }, "grigio_scuro", "Metal")
		k:cyl(0.15, 0.22, { x * 0.22, 1.6, -1.45 }, { 90, 0, 0 }, "nero", "Metal")
	end
	disc(k, { 0, 1.82, -0.46 }, 0.2, 0.06, "neon_rosso", "Neon")
	k:box({ 0.3, 0.4, 0.5 }, { 0.65, 1.55, 0.1 }, nil, "oliva", "Metal")
	k:mark("Muzzle", { 0, 1.6, -1.55 })
	k:light({ 0, 1.82, -0.6 }, "neon_rosso", 6, 1)
end

function TECH.tesla(k)
	k:box({ 1.4, 0.4, 1.4 }, { 0, 0.2, 0 }, nil, "grigio_scuro", "Metal")
	cone(k, { 0, 0.4, 0 }, 0.4, 0.8, 0.5, 2, "bianco")
	k:cyl(1.9, 0.5, { 0, 1.75, 0 }, nil, 1, "Metal")
	for i = 0, 5 do
		k:cyl(0.06, 0.56, { 0, 0.95 + i * 0.3, 0 }, nil, 3, "Metal")
	end
	balls(k, { 0, 2.85, 0 }, { 90, 0, 0 }, 0.5, 0.36, 10, "argento", "Metal")
	k:ball(0.45, { 0, 2.95, 0 }, "argento", "Metal")
	local B = { { 0.7, 2.85, 1.2, 2.5, 1.0, 2.6, 1.6, 2.0 }, { -0.7, 2.85, -1.1, 3.3, -1.0, 3.5, -1.6, 3.8 } }
	for i = 1, #B do
		local b = B[i]
		seg(k, { b[1], b[2], -0.1 }, { b[3], b[4], -0.1 }, 0.06, 0.06, 2, "Neon")
		seg(k, { b[3], b[4], -0.1 }, { b[5], b[6], -0.1 }, 0.06, 0.06, 2, "Neon")
		seg(k, { b[5], b[6], -0.1 }, { b[7], b[8], -0.1 }, 0.06, 0.06, 2, "Neon")
	end
	k:light({ 0, 2.9, 0 }, 2, 16, 2)
	k:sparkles({ 0, 2.9, 0 }, 2)
end

function TECH.laser_emitter(k)
	k:box({ 1.0, 0.3, 1.0 }, { 0, 0.15, 0 }, nil, 1, "Metal")
	k:cyl(0.7, 0.3, { 0, 0.65, 0 }, nil, "grigio", "Metal")
	k:box({ 0.6, 0.6, 1.0 }, { 0, 1.2, 0.1 }, nil, 1, "Metal")
	k:cyl(0.4, 0.4, { 0, 1.2, -0.55 }, { 90, 0, 0 }, "grigio_scuro", "Metal")
	disc(k, { 0, 1.2, -0.76 }, 0.3, 0.04, 2, "Neon")
	k:box({ 0.1, 0.1, 3.0 }, { 0, 1.2, -2.28 }, nil, 2, "Neon", 0.3)
	k:box({ 0.62, 0.08, 0.6 }, { 0, 1.52, 0.1 }, nil, 2, "Neon")
	k:light({ 0, 1.2, -1.0 }, 2, 10, 2)
end

function TECH.hologram(k)
	k:cyl(0.3, 1.4, { 0, 0.15, 0 }, nil, "grigio_scuro", "Metal")
	k:cyl(0.06, 0.9, { 0, 0.32, 0 }, nil, 1, "Neon")
	cone(k, { 0, 0.35, 0 }, 2.0, 0.6, 1.8, 3, 1, "Neon", 0.88)
	local t = 0.4
	k:ball(0.4, { 0, 2.0, 0 }, 1, "Neon", t)
	k:box({ 0.6, 0.7, 0.3 }, { 0, 1.45, 0 }, nil, 1, "Neon", t)
	k:box({ 0.15, 0.6, 0.15 }, { 0.42, 1.45, 0 }, { 0, 0, 10 }, 1, "Neon", t)
	k:box({ 0.15, 0.6, 0.15 }, { -0.42, 1.45, 0 }, { 0, 0, -10 }, 1, "Neon", t)
	k:box({ 0.2, 0.65, 0.2 }, { 0.15, 0.8, 0 }, nil, 1, "Neon", t)
	k:box({ 0.2, 0.65, 0.2 }, { -0.15, 0.8, 0 }, nil, 1, "Neon", t)
	k:cyl(0.03, 1.2, { 0, 1.2, 0 }, nil, 2, "Neon", 0.5)
	k:light({ 0, 1.4, 0 }, 1, 10, 1.5)
end

-- nastro trasportatore: telaio con le gambe, rulli alle due teste, nastro di gomma e un pacco sopra
function TECH.conveyor(k)
	local L, W, y = 5.0, 1.4, 1.1
	k:box({ L, 0.12, W }, { 0, y, 0 }, nil, "gomma")
	for sx = -1, 1, 2 do
		k:cyl(W + 0.1, 0.34, { sx * L / 2, y - 0.06, 0 }, { 90, 0, 0 }, 2, "Metal")
		k:cyl(W + 0.3, 0.12, { sx * L / 2, y - 0.06, 0 }, { 90, 0, 0 }, "grigio_scuro", "Metal")
	end
	for sz = -1, 1, 2 do
		k:box({ L, 0.3, 0.1 }, { 0, y + 0.05, sz * (W / 2 + 0.05) }, nil, 2, "Metal")
		k:box({ L - 0.4, 0.05, 0.05 }, { 0, y + 0.22, sz * (W / 2 + 0.05) }, nil, 3, "Metal")
		for sx = -1, 1, 2 do
			k:box({ 0.15, y - 0.1, 0.15 }, { sx * (L / 2 - 0.4), (y - 0.1) / 2, sz * (W / 2 - 0.05) }, nil, 2, "Metal")
		end
	end
	for i = 0, 3 do
		k:box({ 0.08, 0.02, 0.5 }, { -1.6 + i * 1.0, y + 0.07, 0 }, { 0, 45, 0 }, "giallo")
	end
	k:box({ 0.9, 0.7, 0.8 }, { 0.8, y + 0.41, 0 }, nil, "cartone")
	k:box({ 0.92, 0.12, 0.2 }, { 0.8, y + 0.71, 0 }, nil, "beige")
end

-- pendolo di Newton: base, due telai a U, cinque palline appese a V (l'ultima sollevata di lato)
function TECH.newton_cradle(k)
	local top, by, bd = 1.55, 0.55, 0.36
	k:box({ 2.4, 0.16, 1.3 }, { 0, 0.08, 0 }, nil, 2, "Wood")
	for sz = -1, 1, 2 do
		for sx = -1, 1, 2 do
			k:cyl(top - 0.16, 0.07, { sx * 1.0, 0.16 + (top - 0.16) / 2, sz * 0.48 }, nil, 1, "Metal")
		end
		k:cyl(2.07, 0.07, { 0, top, sz * 0.48 }, { 0, 0, 90 }, 1, "Metal")
	end
	local L = top - by
	local a = math.deg(math.atan2(0.48, L - bd / 2))
	local sl = math.sqrt(0.48 * 0.48 + (L - bd / 2) * (L - bd / 2))
	for i = 0, 4 do
		local x = -0.74 + i * bd * 1.03
		local s = k:at({ x, top, 0 })
		if i == 4 then
			s = k:at({ x, top, 0 }, { 0, 0, 38 })
		end
		s:ball(bd, { 0, -L, 0 }, "argento", "Metal")
		for sz = -1, 1, 2 do
			s:box({ 0.015, sl, 0.015 }, { 0, -L + bd / 2 + (L - bd / 2) / 2, sz * 0.24 }, { sz * a, 0, 0 }, "grigio")
		end
	end
end

-- armadio rack dei server: cabinet alto, cassetti orizzontali con file di LED colorati
function TECH.server_rack(k)
	local W, H, D = 1.5, 4.4, 1.5
	k:box({ W, H, D }, { 0, H / 2 + 0.1, 0 }, nil, 1, "Metal")
	k:box({ W + 0.1, 0.12, D + 0.1 }, { 0, H + 0.16, 0 }, nil, 2, "Metal")
	k:box({ W + 0.1, 0.1, D + 0.1 }, { 0, 0.05, 0 }, nil, 2, "Metal")
	local n = 8
	for i = 0, n - 1 do
		local y = 0.5 + i * (H - 0.6) / n
		k:box({ W - 0.2, 0.36, 0.05 }, { 0, y, -D / 2 - 0.02 }, nil, "grigio_scuro", "Metal")
		local c = 3
		if i % 3 == 1 then
			c = "neon_verde"
		end
		k:box({ 0.28, 0.07, 0.03 }, { 0.42, y + 0.06, -D / 2 - 0.05 }, nil, c, "Neon")
		k:box({ 0.07, 0.07, 0.03 }, { -0.5, y - 0.06, -D / 2 - 0.05 }, nil, "neon_rosso", "Neon")
	end
	k:box({ 0.06, 0.6, 0.08 }, { -W / 2 + 0.06, H * 0.55, -D / 2 - 0.06 }, nil, 2, "Metal")
	k:light({ 0, 2.2, -D / 2 - 0.3 }, 3, 6, 0.6)
end

-- metal detector dell'aeroporto: due colonne larghe col traverso, luci in cima e tappetino
function TECH.security_gate(k)
	local H, X = 6.2, 1.7
	for sx = -1, 1, 2 do
		k:box({ 0.5, H, 0.9 }, { sx * X, H / 2, 0 }, nil, 1)
		k:box({ 0.06, H - 1.2, 0.5 }, { sx * (X - 0.27), H / 2, 0 }, nil, 2, "Neon", 0.2)
		k:box({ 0.56, 0.2, 0.96 }, { sx * X, 0.1, 0 }, nil, "grigio_scuro")
	end
	k:box({ 2 * X + 0.5, 0.6, 0.9 }, { 0, H + 0.3, 0 }, nil, 1)
	k:box({ 1.4, 0.34, 0.06 }, { 0, H + 0.3, -0.47 }, nil, "nero")
	k:box({ 0.3, 0.2, 0.04 }, { 0.3, H + 0.3, -0.5 }, nil, "neon_verde", "Neon")
	k:box({ 0.3, 0.2, 0.04 }, { -0.3, H + 0.3, -0.5 }, nil, "neon_rosso", "Neon")
	k:box({ 2 * X - 0.5, 0.04, 1.4 }, { 0, 0.02, 0 }, nil, "grigio_scuro")
	k:box({ 0.6, 1.0, 0.7 }, { X + 0.6, 0.5, -0.6 }, nil, 2)
end

-- macchina del giorno del giudizio: console con conto alla rovescia, bottone rosso e cisterna luminosa
function TECH.doomsday(k)
	k:box({ 3.4, 1.6, 2.0 }, { 0, 0.8, 0.2 }, nil, 1, "Metal")
	k:box({ 3.4, 0.12, 2.0 }, { 0, 1.66, 0.2 }, nil, 2, "Metal")
	-- strisce di pericolo
	for i = 0, 4 do
		k:box({ 0.24, 0.5, 0.04 }, { -1.2 + i * 0.6, 0.35, -0.82 }, { 0, 0, 35 }, "giallo")
	end
	k:box({ 3.4, 0.5, 0.03 }, { 0, 0.35, -0.8 }, nil, "nero")
	-- schermo inclinato col conto alla rovescia "10" (+X = sinistra di chi guarda)
	local sc = k:at({ 0.5, 2.25, 0.5 }, { 20, 0, 0 })
	sc:box({ 1.8, 1.1, 0.2 }, { 0, 0, 0 }, nil, 2, "Metal")
	sc:box({ 1.55, 0.85, 0.04 }, { 0, 0, -0.11 }, nil, "nero")
	local z = -0.17
	sc:box({ 0.08, 0.6, 0.08 }, { 0.45, 0, z }, nil, "neon_rosso", "Neon")
	sc:box({ 0.08, 0.6, 0.08 }, { 0.08, 0, z }, nil, "neon_rosso", "Neon")
	sc:box({ 0.08, 0.6, 0.08 }, { -0.3, 0, z }, nil, "neon_rosso", "Neon")
	sc:box({ 0.38, 0.08, 0.08 }, { -0.11, 0.28, z }, nil, "neon_rosso", "Neon")
	sc:box({ 0.38, 0.08, 0.08 }, { -0.11, -0.28, z }, nil, "neon_rosso", "Neon")
	-- il grande bottone rosso su un piedistallo davanti
	k:cyl(0.12, 1.0, { -0.9, 1.78, -0.35 }, nil, "giallo")
	k:cyl(0.14, 0.75, { -0.9, 1.88, -0.35 }, nil, "nero")
	k:cyl(0.22, 0.6, { -0.9, 2.02, -0.35 }, nil, "rosso", "Neon")
	k:ball(0.6, { -0.9, 2.1, -0.35 }, "rosso", "Neon")
	-- cisterna luminosa e antenne dietro
	k:cyl(1.6, 1.0, { -0.9, 2.5, 0.75 }, nil, 3, "Neon", 0.35)
	k:cyl(0.15, 1.15, { -0.9, 1.78, 0.75 }, nil, 2, "Metal")
	k:cyl(0.15, 1.15, { -0.9, 3.35, 0.75 }, nil, 2, "Metal")
	for sx = -1, 1, 2 do
		k:cyl(1.4, 0.08, { sx * 1.5, 2.4, 0.9 }, nil, 2, "Metal")
		k:ball(0.22, { sx * 1.5, 3.15, 0.9 }, "neon_rosso", "Neon")
	end
	k:light({ -0.9, 2.2, -0.6 }, "rosso", 10, 2)
end

function R.tech(k, p)
	run(TECH, "robot_arm", k, p)
end

-- ============================================================ MEDICINA

local MED = {}

function MED.medkit(k)
	k:box({ 1.4, 0.9, 0.6 }, { 0, 0.45, 0 }, nil, 1)
	k:box({ 0.5, 0.15, 0.04 }, { 0, 0.45, -0.31 }, nil, 2)
	k:box({ 0.15, 0.5, 0.04 }, { 0, 0.45, -0.31 }, nil, 2)
	k:box({ 0.04, 0.15, 0.4 }, { 0.71, 0.45, 0 }, nil, 2)
	k:box({ 0.04, 0.4, 0.15 }, { 0.71, 0.45, 0 }, nil, 2)
	k:box({ 1.42, 0.06, 0.62 }, { 0, 0.62, 0 }, nil, "grigio_chiaro")
	for x = -1, 1, 2 do
		k:box({ 0.08, 0.2, 0.1 }, { x * 0.25, 1.0, 0 }, nil, "grigio_scuro")
		k:box({ 0.12, 0.1, 0.05 }, { x * 0.5, 0.62, -0.32 }, nil, "grigio", "Metal")
	end
	k:box({ 0.58, 0.08, 0.12 }, { 0, 1.12, 0 }, nil, "grigio_scuro")
end

function MED.bandage(k)
	k:cyl(0.7, 0.8, { 0, 0.4, 0 }, { 0, 0, 90 }, 1, "Fabric")
	k:cyl(0.72, 0.3, { 0, 0.4, 0 }, { 0, 0, 90 }, 2)
	k:cyl(0.74, 0.18, { 0, 0.4, 0 }, { 0, 0, 90 }, "nero")
	k:box({ 0.68, 0.02, 0.9 }, { 0, 0.01, -0.5 }, nil, 1, "Fabric")
	k:box({ 0.6, 0.02, 0.4 }, { 0.1, 0.02, -0.8 }, { 0, 15, 0 }, "rosso", nil, 0.4)
end

function MED.pill(k)
	local s = k:at({ 0, 0.35, 0 }, { 0, 0, 60 })
	s:cyl(0.35, 0.4, { 0, 0.175, 0 }, nil, 1)
	s:ball(0.4, { 0, 0.35, 0 }, 1)
	s:cyl(0.35, 0.4, { 0, -0.175, 0 }, nil, 2)
	s:ball(0.4, { 0, -0.35, 0 }, 2)
	k:cyl(0.12, 0.4, { 0.5, 0.06, -0.4 }, nil, 2)
	k:box({ 0.3, 0.03, 0.03 }, { 0.5, 0.13, -0.4 }, nil, "grigio_chiaro")
end

function MED.syringe(k)
	k:cyl(0.06, 0.45, { 0, 0.03, 0 }, nil, "grigio")
	k:cyl(0.45, 0.1, { 0, 0.28, 0 }, nil, "grigio")
	k:box({ 0.7, 0.06, 0.25 }, { 0, 0.52, 0 }, nil, "grigio")
	k:cyl(0.9, 0.36, { 0, 1.0, 0 }, nil, 1, "Glass", 0.5)
	k:cyl(0.06, 0.37, { 0, 0.6, 0 }, nil, "nero")
	k:cyl(0.6, 0.28, { 0, 1.15, 0 }, nil, 2, "Neon", 0.1)
	for i = 0, 2 do
		k:box({ 0.12, 0.02, 0.02 }, { 0, 0.8 + i * 0.2, -0.18 }, nil, "nero")
	end
	cone(k, { 0, 1.45, 0 }, 0.15, 0.3, 0.12, 2, "grigio")
	k:cyl(0.35, 0.03, { 0, 1.77, 0 }, nil, "argento", "Metal")
end

function MED.heart_container(k)
	k:cyl(1.1, 1.0, { 0, 0.6, 0 }, nil, 1, "Glass", 0.55)
	k:cyl(0.15, 1.05, { 0, 1.2, 0 }, nil, 2)
	k:cyl(0.1, 1.05, { 0, 0.05, 0 }, nil, 2)
	local h = k:at({ 0, 0.62, 0 })
	h:ball(0.38, { -0.14, 0.12, 0 }, "rosso", "Neon")
	h:ball(0.38, { 0.14, 0.12, 0 }, "rosso", "Neon")
	h:box({ 0.38, 0.38, 0.3 }, { 0, -0.05, 0 }, { 0, 0, 45 }, "rosso", "Neon")
	k:light({ 0, 0.65, 0 }, "rosso", 8, 1.5)
	k:sparkles({ 0, 0.7, 0 }, "rosa")
end

function MED.potion_red(k)
	k:ball(0.95, { 0, 0.48, 0 }, "vetro", "Glass", 0.5)
	k:ball(0.78, { 0, 0.44, 0 }, "rosso", "Neon", 0.1)
	k:cyl(0.45, 0.28, { 0, 1.05, 0 }, nil, "vetro", "Glass", 0.4)
	k:cyl(0.06, 0.34, { 0, 1.22, 0 }, nil, "vetro", "Glass", 0.3)
	k:cyl(0.2, 0.24, { 0, 1.35, 0 }, nil, "legno_chiaro", "Wood")
	k:ball(0.12, { 0.15, 0.6, -0.2 }, "rosa", "Neon")
	k:light({ 0, 0.5, 0 }, "rosso", 6, 1)
end

function R.medical(k, p)
	run(MED, "medkit", k, p)
end

-- ============================================================ DA SCHIENA (jetpack, ali...)
-- Root = attacco sulla schiena; tutto sta dietro (+Z). sx = +1 lato destro (+X), -1 sinistro.

local BACK = {}

function BACK.jetpack(k)
	k:box({ 1.1, 1.3, 0.15 }, { 0, 0, 0.12 }, nil, 2, "Metal")
	for x = -1, 1, 2 do
		k:cyl(1.4, 0.55, { x * 0.36, 0, 0.5 }, nil, 1, "Metal")
		k:ball(0.55, { x * 0.36, 0.7, 0.5 }, 1, "Metal")
		k:cyl(0.12, 0.57, { x * 0.36, 0.35, 0.5 }, nil, 2, "Metal")
		cone(k:at({ x * 0.36, -0.7, 0.5 }, { 180, 0, 0 }), { 0, 0, 0 }, 0.3, 0.35, 0.5, 2, "grigio_scuro", "Metal")
		tip(k:at({ x * 0.36, -1.0, 0.5 }, { 180, 0, 0 }), { 0, 0, 0 }, 0.4, 0.7, 0.4, "fiamma", "Neon", 0.2)
		tip(k:at({ x * 0.36, -1.0, 0.5 }, { 180, 90, 0 }), { 0, 0, 0 }, 0.4, 0.7, 0.4, "fuoco", "Neon", 0.2)
		k:fire({ x * 0.36, -1.2, 0.5 }, 1.5)
		k:box({ 0.12, 1.4, 0.06 }, { x * 0.35, 0, 0.02 }, nil, "nero", "Fabric")
	end
	k:box({ 0.3, 0.3, 0.1 }, { 0, 0.3, 0.83 }, nil, "neon_verde", "Neon")
	k:light({ 0, -1.2, 0.5 }, "fuoco", 10, 2)
end

local function featherWing(k, sx, arm, feathers, c1, c2, mat)
	local w = k:at({ sx * 0.2, 0.3, 0.3 }, { 0, -sx * 20, 0 })
	local P = { { 0, 0 } }
	for i = 1, #arm do
		P[#P + 1] = { sx * arm[i][1], arm[i][2] }
	end
	for i = 1, #P - 1 do
		seg(w, { P[i][1], P[i][2], 0 }, { P[i + 1][1], P[i + 1][2], 0 }, 0.22, 0.14, c1, mat)
	end
	local last = P[#P]
	local n = feathers
	for i = 0, n - 1 do
		local t = (i + 0.6) / n
		local bx = last[1] * t
		local by = last[2] * t
		local phi = math.rad(5 + i * 60 / n)
		local L = 1.0 + i * 0.9 / n
		seg(w, { bx, by, 0.03 }, { bx + sx * math.sin(phi) * L, by - math.cos(phi) * L, 0.03 }, 0.42, 0.05, c1, mat)
		if i % 2 == 0 then
			seg(w, { bx, by, -0.03 }, { bx + sx * math.sin(phi) * L * 0.55, by - math.cos(phi) * L * 0.55, -0.03 }, 0.4, 0.05, c2, mat)
		end
	end
end

function BACK.wings(k)
	k:box({ 0.5, 0.5, 0.2 }, { 0, 0.3, 0.15 }, nil, 2)
	for sx = -1, 1, 2 do
		featherWing(k, sx, { { 1.0, 0.45 }, { 2.0, 0.5 } }, 6, 1, 2, "Fabric")
	end
end

function BACK.angel_wings(k)
	k:box({ 0.5, 0.5, 0.2 }, { 0, 0.3, 0.15 }, nil, 3)
	for sx = -1, 1, 2 do
		featherWing(k, sx, { { 0.6, 1.2 }, { 1.4, 1.9 }, { 2.2, 1.8 } }, 7, 1, 2, "Fabric")
	end
	k:light({ 0, 1, 0.5 }, 2, 10, 1.5)
	k:sparkles({ 0, 1.2, 0.5 }, 3)
end

function BACK.bat_wings(k)
	k:box({ 0.5, 0.5, 0.2 }, { 0, 0.3, 0.15 }, nil, 2)
	for sx = -1, 1, 2 do
		local w = k:at({ sx * 0.2, 0.3, 0.3 }, { 0, -sx * 20, 0 })
		local S = { 0, 0, 0 }
		local W = { sx * 1.0, 1.1, 0 }
		local F = { { sx * 2.4, 0.7, 0 }, { sx * 2.1, -0.4, 0 }, { sx * 1.2, -1.0, 0 }, { sx * 0.15, -0.7, 0 } }
		seg(w, S, W, 0.12, 0.12, 2)
		for i = 1, 3 do
			seg(w, W, F[i], 0.07, 0.07, 2)
		end
		tip(w, { W[1], W[2] + 0.05, 0 }, 0.12, 0.25, 0.08, "osso")
		tri(w, W, F[1], F[2], 0.03, 1, nil, 0.1)
		tri(w, W, F[2], F[3], 0.03, 1, nil, 0.1)
		tri(w, W, F[3], F[4], 0.03, 1, nil, 0.1)
		tri(w, W, F[4], S, 0.03, 1, nil, 0.1)
	end
end

function BACK.propeller(k)
	k:box({ 0.9, 1.0, 0.5 }, { 0, 0, 0.3 }, nil, 1)
	k:cyl(0.4, 0.5, { 0, 0.6, 0.35 }, nil, 2, "Metal")
	k:cyl(1.7, 0.1, { 0, 1.65, 0.35 }, nil, "grigio", "Metal")
	k:cyl(0.2, 0.25, { 0, 2.5, 0.35 }, nil, 2, "Metal")
	for i = 0, 2 do
		local s = k:at({ 0, 2.58, 0.35 }, { 0, i * 120, 0 })
		s:box({ 1.6, 0.04, 0.25 }, { 0.85, 0, 0 }, { 8, 0, 0 }, 3)
	end
	k:ball(0.15, { 0, 2.7, 0.35 }, 2, "Metal")
	for x = -1, 1, 2 do
		k:box({ 0.12, 1.1, 0.06 }, { x * 0.3, 0, 0.03 }, nil, "nero", "Fabric")
	end
end

function BACK.glider(k)
	k:box({ 0.5, 0.6, 0.25 }, { 0, 0, 0.15 }, nil, 2, "Fabric")
	k:cyl(2.0, 0.08, { 0, 1.1, 0.3 }, nil, "argento", "Metal")
	local w = k:at({ 0, 2.15, 0.3 }, { 90, 0, 0 }) -- piano XY locale = piano orizzontale, y locale = +Z
	tri(w, { 0, -1.6, 0 }, { -3.4, 1.1, 0 }, { 0, 0.7, 0 }, 0.04, 1, "Fabric")
	tri(w, { 0, -1.6, 0 }, { 0, 0.7, 0 }, { 3.4, 1.1, 0 }, 0.04, 1, "Fabric")
	tri(w, { 0, -1.6, -0.02 }, { -1.2, 0.0, -0.02 }, { 1.2, 0.0, -0.02 }, 0.04, 2, "Fabric")
	k:box({ 0.08, 0.08, 2.4 }, { 0, 2.1, 0.0 }, nil, "argento", "Metal")
	k:box({ 4.0, 0.08, 0.08 }, { 0, 2.1, 0.2 }, nil, "argento", "Metal")
	seg(k, { -0.6, 0.6, -0.5 }, { 0, 2.1, -0.5 }, 0.06, 0.06, "argento", "Metal")
	seg(k, { 0.6, 0.6, -0.5 }, { 0, 2.1, -0.5 }, 0.06, 0.06, "argento", "Metal")
	k:box({ 1.25, 0.06, 0.06 }, { 0, 0.6, -0.5 }, nil, "argento", "Metal")
end

function BACK.balloon_pack(k)
	k:box({ 0.7, 0.7, 0.35 }, { 0, 0, 0.2 }, nil, 3, "Fabric")
	local B = { { 0, 3.3, 0.5, 1 }, { -0.9, 2.8, 0.7, 2 }, { 0.9, 2.9, 0.6, "giallo" }, { -0.4, 2.4, 1.0, "verde" }, { 0.5, 2.5, 1.1, "azzurro" } }
	for i = 1, #B do
		local b = B[i]
		k:ball(0.9, { b[1], b[2], b[3] }, b[4], nil, 0.05)
		k:ball(0.6, { b[1], b[2] - 0.3, b[3] }, b[4], nil, 0.05)
		seg(k:at({ 0, 0, b[3] }), { 0, 0.3, 0 }, { b[1], b[2] - 0.62, 0 }, 0.03, 0.03, "bianco")
	end
end

function BACK.parachute(k)
	k:box({ 1.0, 1.2, 0.45 }, { 0, 0, 0.28 }, nil, 1, "Fabric")
	k:box({ 0.6, 0.12, 0.05 }, { 0, 0.3, 0.52 }, nil, 2)
	local D = { 2.6, 2.4, 2.0, 1.4, 0.7 }
	for i = 1, #D do
		local c = 1
		if i % 2 == 0 then
			c = 2
		end
		k:cyl(0.2, D[i], { 0, 2.0 + i * 0.18, 0.4 }, nil, c, "Fabric")
	end
	for x = -1, 1, 2 do
		for z = 0, 1 do
			seg(k:at({ 0, 0, 0.05 + z * 0.7 }), { x * 0.3, 0.5, 0 }, { x * 1.25, 2.1, 0 }, 0.03, 0.03, "bianco")
		end
	end
end

function R.jetpack(k, p)
	run(BACK, "jetpack", k, p)
end

-- ============================================================ GANCI E CORDE

local HOOK = {}

function HOOK.grapple(k)
	balls(k, { 0, 0.09, 0 }, { 90, 0, 0 }, 0.4, 0.22, 6, 2, "Fabric")
	seg(k, { 0.4, 0.12, 0 }, { 0, 0.32, 0 }, 0.06, 0.06, 2, "Fabric")
	ring(k, { 0, 0.35, 0 }, { 0, 90, 0 }, 0.1, 0.04, 0.04, 4, 1, "Metal")
	k:cyl(0.85, 0.14, { 0, 0.85, 0 }, nil, 1, "Metal")
	for i = 0, 3 do
		local s = k:at({ 0, 1.2, 0 }, { 0, i * 90 + 45, 0 })
		seg(s, { 0, 0, 0 }, { 0.35, 0.25, 0 }, 0.09, 0.09, 1, "Metal")
		seg(s, { 0.35, 0.25, 0 }, { 0.38, 0.5, 0 }, 0.08, 0.08, 1, "Metal")
		tip(s, { 0.38, 0.5, 0 }, 0.14, 0.16, 0.08, 1, "Metal")
	end
end

function HOOK.anchor(k)
	k:cyl(1.3, 0.16, { 0, 1.0, 0 }, nil, 1, "Metal")
	ring(k, { 0, 1.78, 0 }, nil, 0.16, 0.06, 0.06, 6, 1, "Metal")
	k:cyl(0.9, 0.12, { 0, 1.45, 0 }, { 0, 0, 90 }, 2, "Wood")
	arc(k:at({ 0, 0.75, 0 }), 0.6, 200, 340, 6, 0.15, 0.15, 1, "Metal")
	tip(k:at({ -0.56, 0.5, 0 }, { 0, 0, 25 }), { 0, 0, 0 }, 0.35, 0.4, 0.12, 1, "Metal")
	tip(k:at({ 0.56, 0.5, 0 }, { 0, 0, -25 }), { 0, 0, 0 }, 0.35, 0.4, 0.12, 1, "Metal")
	k:ball(0.22, { 0, 0.16, 0 }, 1, "Metal")
	balls(k, { 0, 1.2, 0 }, { 90, 0, 0 }, 0.12, 0.08, 6, "beige", "Fabric")
end

function HOOK.rope(k)
	for i = 0, 2 do
		ring(k, { 0, 0.07 + i * 0.13, 0 }, { 90, 0, i * 13 }, 0.55 - i * 0.03, 0.14, 0.14, 9, 1, "Fabric")
	end
	seg(k:at({ 0, 0, -0.5 }), { 0.2, 0.35, 0 }, { 0.5, 0.8, 0 }, 0.12, 0.12, 1, "Fabric")
	k:ball(0.2, { 0.5, 0.82, -0.5 }, 2, "Fabric")
end

function HOOK.chain(k)
	k:ball(0.9, { 0, 0.45, 0 }, 1, "Metal")
	for i = 0, 3 do
		local rot = { 0, 0, 45 }
		if i % 2 == 1 then
			rot = { 0, 90, 45 }
		end
		ring(k, { 0.15 + i * 0.17, 0.98 + i * 0.21, 0 }, rot, 0.14, 0.05, 0.05, 4, 2, "Metal")
	end
	k:cyl(0.18, 0.5, { 0.85, 1.75, 0 }, nil, 2, "Metal")
end

function HOOK.lasso(k)
	ring(k, { 0, 0.78, 0 }, nil, 0.7, 0.08, 0.08, 12, 1, "Fabric")
	k:ball(0.18, { 0, 0.08, 0 }, 1, "Fabric")
	ring(k, { 0.9, 0.05, 0.4 }, { 90, 0, 0 }, 0.35, 0.08, 0.08, 8, 1, "Fabric")
	seg(k:at({ 0, 0, 0.2 }), { 0.08, 0.08, 0 }, { 0.6, 0.06, 0 }, 0.07, 0.07, 1, "Fabric")
end

function R.hook(k, p)
	run(HOOK, "grapple", k, p)
end

-- ============================================================ SPORT

local SPORT = {}

function SPORT.goal(k)
	for x = -1, 1, 2 do
		k:cyl(2.4, 0.16, { x * 3.0, 1.2, 0 }, nil, 1)
		seg(k:at({ x * 3.0, 0, 0 }, { 0, 90, 0 }), { 0, 2.4, 0 }, { -1.5, 0.05, 0 }, 0.08, 0.08, 1)
		k:box({ 0.08, 0.08, 1.5 }, { x * 3.0, 0.04, 0.75 }, nil, 1)
		tri(k:at({ x * 3.0, 0, 0 }, { 0, 90, 0 }), { 0, 2.4, 0 }, { 0, 0, 0 }, { -1.5, 0, 0 }, 0.02, 2, nil, 0.6)
	end
	for i = -1, 1 do
		k:cyl(2.06, 0.16, { i * 2.03, 2.4, 0 }, { 0, 0, 90 }, 1)
		k:box({ 2.0, 0.08, 0.08 }, { i * 2.0, 0.04, 1.5 }, nil, 1)
		k:box({ 2.0, 2.85, 0.02 }, { i * 2.0, 1.22, 0.75 }, { -32, 0, 0 }, 2, nil, 0.6)
		k:box({ 2.0, 0.03, 0.03 }, { i * 2.0, 1.22, 0.75 }, { -32, 0, 0 }, 2)
	end
	for i = 1, 5 do
		k:box({ 0.03, 2.85, 0.03 }, { -3 + i, 1.22, 0.75 }, { -32, 0, 0 }, 2)
	end
end

function SPORT.hoop(k)
	k:box({ 1.0, 0.3, 1.0 }, { 0, 0.15, 1.2 }, nil, "grigio_scuro", "Metal")
	k:cyl(2.5, 0.3, { 0, 1.55, 1.2 }, nil, "grigio_scuro", "Metal")
	k:cyl(2.5, 0.3, { 0, 4.0, 1.2 }, nil, "grigio_scuro", "Metal")
	k:box({ 0.2, 0.2, 1.0 }, { 0, 5.0, 0.75 }, nil, "grigio_scuro", "Metal")
	k:box({ 1.5, 2.0, 0.12 }, { -0.75, 5.2, 0.2 }, nil, 2)
	k:box({ 1.5, 2.0, 0.12 }, { 0.75, 5.2, 0.2 }, nil, 2)
	k:box({ 1.0, 0.06, 0.03 }, { 0, 5.15, 0.13 }, nil, "rosso")
	k:box({ 1.0, 0.06, 0.03 }, { 0, 4.55, 0.13 }, nil, "rosso")
	k:box({ 0.06, 0.66, 0.03 }, { 0.5, 4.85, 0.13 }, nil, "rosso")
	k:box({ 0.06, 0.66, 0.03 }, { -0.5, 4.85, 0.13 }, nil, "rosso")
	k:box({ 0.2, 0.1, 0.3 }, { 0, 4.45, 0.0 }, nil, 1, "Metal")
	local c = { 0, 4.45, -0.6 }
	ring(k, c, { 90, 0, 0 }, 0.45, 0.05, 0.05, 10, 1, "Metal")
	for i = 0, 7 do
		local s = k:at(c, { 0, i * 45, 0 })
		seg(s, { 0.45, 0, 0 }, { 0.28, -0.6, 0 }, 0.03, 0.03, "bianco")
	end
end

function SPORT.net(k)
	for x = -1, 1, 2 do
		k:cyl(3.2, 0.15, { x * 3.1, 1.6, 0 }, nil, 2, "Metal")
		k:cyl(0.1, 0.6, { x * 3.1, 0.05, 0 }, nil, 2, "Metal")
	end
	for i = -1, 1 do
		k:box({ 2.0, 0.2, 0.05 }, { i * 2.0, 3.0, 0 }, nil, 1)
		k:box({ 2.0, 0.08, 0.05 }, { i * 2.0, 1.8, 0 }, nil, 1)
		k:box({ 2.0, 1.15, 0.02 }, { i * 2.0, 2.4, 0 }, nil, 2, nil, 0.6)
		k:box({ 2.0, 0.03, 0.03 }, { i * 2.0, 2.4, 0 }, nil, 2)
	end
	for i = 1, 9 do
		k:box({ 0.03, 1.15, 0.03 }, { -3 + i * 0.6, 2.4, 0 }, nil, 2)
	end
end

function SPORT.skis(k)
	for x = -1, 1, 2 do
		local s = k:at({ x * 0.25, 0, 0 }, { -6, 0, x * 3 })
		s:box({ 0.3, 3.0, 0.06 }, { 0, 1.5, 0 }, nil, 1)
		s:box({ 0.3, 0.4, 0.06 }, { 0, 3.15, 0.08 }, { -30, 0, 0 }, 1)
		s:box({ 0.32, 0.4, 0.15 }, { 0, 1.4, -0.08 }, nil, 2)
		local q = k:at({ x * 0.75, 0, 0.1 }, { -4, 0, x * -4 })
		q:cyl(3.0, 0.06, { 0, 1.5, 0 }, nil, "argento", "Metal")
		q:cyl(0.04, 0.35, { 0, 0.25, 0 }, nil, "nero")
		q:cyl(0.35, 0.12, { 0, 2.9, 0 }, nil, 2)
	end
end

function SPORT.surfboard(k)
	local b = k:at({ 0, 0, 0 }, { -6, 0, 0 })
	b:box({ 1.0, 2.6, 0.12 }, { 0, 1.6, 0 }, nil, 1)
	tip(b, { 0, 2.9, 0 }, 1.0, 0.8, 0.12, 1)
	tip(b:at({ 0, 0.3, 0 }, { 0, 0, 180 }), { 0, 0, 0 }, 1.0, 0.3, 0.12, 1)
	b:box({ 0.15, 2.9, 0.13 }, { 0, 1.75, 0 }, nil, 2)
	b:box({ 0.9, 0.12, 0.13 }, { 0, 2.3, 0 }, nil, 2)
	b:wedge({ 0.05, 0.4, 0.4 }, { 0, 0.6, 0.26 }, { 90, 0, 0 }, 2)
end

function SPORT.trophy(k)
	k:box({ 1.0, 0.3, 1.0 }, { 0, 0.15, 0 }, nil, 2)
	k:box({ 0.75, 0.2, 0.75 }, { 0, 0.4, 0 }, nil, 2)
	k:box({ 0.4, 0.15, 0.03 }, { 0, 0.18, -0.51 }, nil, 1, "Metal")
	k:cyl(0.35, 0.15, { 0, 0.67, 0 }, nil, 1, "Metal")
	k:ball(0.25, { 0, 0.85, 0 }, 1, "Metal")
	cone(k, { 0, 0.9, 0 }, 0.75, 0.4, 1.0, 3, 1, "Metal")
	k:cyl(0.06, 1.05, { 0, 1.66, 0 }, nil, 1, "Metal")
	arc(k:at({ 0.52, 1.3, 0 }), 0.22, -90, 90, 4, 0.08, 0.08, 1, "Metal")
	arc(k:at({ -0.52, 1.3, 0 }), 0.22, 90, 270, 4, 0.08, 0.08, 1, "Metal")
	k:sparkles({ 0, 1.6, 0 }, 1)
end

function SPORT.medal(k)
	disc(k, { 0, 0.45, 0 }, 0.9, 0.1, 1, "Metal")
	disc(k, { 0, 0.45, -0.05 }, 0.65, 0.04, 3, "Metal")
	k:box({ 0.3, 0.3, 0.04 }, { 0, 0.45, -0.08 }, { 0, 0, 0 }, 1, "Metal")
	k:box({ 0.3, 0.3, 0.04 }, { 0, 0.45, -0.08 }, { 0, 0, 45 }, 1, "Metal")
	k:cyl(0.15, 0.1, { 0, 0.92, 0 }, { 0, 0, 90 }, 1, "Metal")
	seg(k, { -0.1, 0.9, 0.02 }, { -0.45, 1.85, 0.02 }, 0.28, 0.03, 2, "Fabric")
	seg(k, { 0.1, 0.9, 0.04 }, { 0.45, 1.85, 0.04 }, 0.28, 0.03, 2, "Fabric")
end

function SPORT.cone_sport(k)
	k:cyl(0.06, 1.1, { 0, 0.03, 0 }, nil, 1)
	cone(k, { 0, 0.06, 0 }, 0.4, 1.0, 0.4, 3, 1)
	k:cyl(0.04, 0.3, { 0, 0.47, 0 }, nil, "nero")
	k:cyl(1.6, 0.08, { 0, 1.2, 0 }, nil, "bianco")
	k:cyl(0.3, 0.09, { 0, 1.6, 0 }, nil, 1)
	k:box({ 0.03, 0.35, 0.45 }, { 0, 1.75, -0.24 }, nil, 2, "Fabric")
end

function SPORT.bowling_pin(k)
	k:cyl(0.2, 0.45, { 0, 0.1, 0 }, nil, 1)
	k:ball(0.72, { 0, 0.5, 0 }, 1)
	cone(k, { 0, 0.6, 0 }, 0.5, 0.5, 0.28, 2, 1)
	k:cyl(0.06, 0.32, { 0, 1.0, 0 }, nil, 2)
	k:cyl(0.06, 0.31, { 0, 1.1, 0 }, nil, 2)
	k:cyl(0.2, 0.28, { 0, 1.2, 0 }, nil, 1)
	k:ball(0.4, { 0, 1.35, 0 }, 1)
end

function SPORT.dartboard(k)
	for i = 0, 2 do
		local s = radial(k, { 0, 2.0, 0.2 }, i * 120 - 90, 160)
		s:box({ 0.1, 2.1, 0.1 }, { 0, 1.05, 0 }, nil, "legno", "Wood")
	end
	local D = { { 1.8, 1 }, { 1.5, 2 }, { 1.35, "crema" }, { 0.95, 3 }, { 0.8, "crema" }, { 0.32, 2 }, { 0.12, 3 } }
	for i = 1, #D do
		disc(k, { 0, 2.0, -0.05 - i * 0.025 }, D[i][1], 0.06, D[i][2])
	end
	for i = 0, 3 do
		k:box({ 1.5, 0.02, 0.02 }, { 0, 2.0, -0.25 }, { 0, 0, i * 45 }, "argento", "Metal")
	end
	local P = { { 0.15, 2.25 }, { -0.3, 1.8 } }
	for i = 1, 2 do
		k:cyl(0.5, 0.05, { P[i][1], P[i][2], -0.5 }, { 90, 0, 0 }, "argento", "Metal")
		k:box({ 0.2, 0.02, 0.15 }, { P[i][1], P[i][2], -0.8 }, nil, "rosso")
		k:box({ 0.02, 0.2, 0.15 }, { P[i][1], P[i][2], -0.8 }, nil, "rosso")
	end
end

function SPORT.whistle(k)
	k:cyl(0.5, 0.45, { 0.05, 0.23, 0 }, { 0, 0, 90 }, 1, "Metal")
	k:box({ 0.4, 0.2, 0.26 }, { -0.38, 0.33, 0 }, nil, 1, "Metal")
	k:box({ 0.15, 0.04, 0.2 }, { -0.1, 0.46, 0 }, nil, "nero")
	ring(k, { 0.35, 0.33, 0 }, nil, 0.08, 0.03, 0.03, 6, 1, "Metal")
	ring(k, { 0.4, 0.95, 0 }, nil, 0.55, 0.05, 0.05, 12, 2, "Fabric")
end

function R.sports(k, p)
	run(SPORT, "goal", k, p)
end

-- ============================================================ ARTE E SCUOLA

local ART = {}

function ART.brush(k)
	cone(k, { 0, 0, 0 }, 1.2, 0.12, 0.2, 2, 1, "Wood")
	k:cyl(0.3, 0.24, { 0, 1.35, 0 }, nil, "argento", "Metal")
	trap(k, { 0, 1.5, 0 }, 0.35, 0.26, 0.36, 0.2, "beige", "Fabric")
	trap(k, { 0, 1.85, 0 }, 0.2, 0.36, 0.18, 0.21, 2)
end

function ART.palette(k)
	disc(k, { 0, 0.9, 0 }, 1.8, 0.08, 1, "Wood")
	disc(k, { 0.45, 0.55, 0 }, 1.0, 0.08, 1, "Wood")
	disc(k, { 0.45, 0.45, 0 }, 0.28, 0.1, "nero")
	local B = { { -0.5, 1.2, 2 }, { -0.1, 1.45, 3 }, { 0.35, 1.35, "giallo" }, { -0.6, 0.75, "verde" }, { -0.3, 0.4, "bianco" }, { 0.6, 1.0, "viola" } }
	for i = 1, #B do
		k:ball(0.22, { B[i][1], B[i][2], -0.06 }, B[i][3])
	end
	k:cyl(1.3, 0.06, { 0.45, 0.6, -0.05 }, { 0, 0, 40 }, "legno_scuro", "Wood")
	k:box({ 0.1, 0.15, 0.08 }, { 0.03, 1.1, -0.05 }, { 0, 0, 40 }, 2)
end

function ART.easel(k)
	for x = -1, 1, 2 do
		seg(k, { x * 0.9, 0, -0.2 }, { x * 0.25, 4.2, -0.2 }, 0.14, 0.14, "legno", "Wood")
	end
	seg(k:at({ 0, 0, 0 }, { 0, 90, 0 }), { -1.2, 0, 0 }, { -0.1, 3.8, 0 }, 0.14, 0.14, "legno", "Wood")
	k:box({ 2.2, 0.12, 0.3 }, { 0, 1.5, -0.35 }, nil, "legno", "Wood")
	local c = k:at({ 0, 2.45, -0.35 }, { -8, 0, 0 })
	c:box({ 2.2, 1.7, 0.08 }, { 0, 0, 0 }, nil, 2, "Fabric")
	c:box({ 2.0, 0.6, 0.02 }, { 0, -0.45, -0.05 }, nil, "verde")
	disc(c, { -0.5, 0.4, -0.05 }, 0.45, 0.02, "giallo")
	c:box({ 0.7, 0.7, 0.02 }, { 0.4, -0.1, -0.055 }, { 0, 0, 45 }, "blu")
	k:box({ 0.5, 0.15, 0.2 }, { 0, 3.35, -0.3 }, nil, "legno", "Wood")
end

function ART.pencil(k)
	k:cyl(0.25, 0.4, { 0, 0.125, 0 }, nil, 2)
	k:cyl(0.18, 0.42, { 0, 0.34, 0 }, nil, "argento", "Metal")
	k:cyl(1.5, 0.4, { 0, 1.18, 0 }, nil, 1)
	for i = 0, 2 do
		k:box({ 0.06, 1.5, 0.41 }, { 0, 1.18, 0 }, { 0, i * 60, 0 }, 1)
	end
	cone(k, { 0, 1.93, 0 }, 0.4, 0.38, 0.12, 3, "legno_chiaro", "Wood")
	cone(k, { 0, 2.3, 0 }, 0.14, 0.12, 0.03, 2, "grigio_scuro")
end

function ART.crayon(k)
	k:cyl(1.4, 0.4, { 0, 0.7, 0 }, nil, 1)
	k:cyl(1.0, 0.42, { 0, 0.6, 0 }, nil, 2, "Fabric")
	k:cyl(0.05, 0.43, { 0, 0.25, 0 }, nil, "nero")
	k:cyl(0.05, 0.43, { 0, 0.95, 0 }, nil, "nero")
	cone(k, { 0, 1.4, 0 }, 0.35, 0.38, 0.12, 3, 1)
end

function ART.eraser(k)
	k:box({ 0.85, 0.75, 0.55 }, { -0.28, 0.375, 0 }, nil, 1)
	k:box({ 0.55, 0.75, 0.55 }, { 0.42, 0.375, 0 }, nil, 2)
	k:wedge({ 0.55, 0.15, 0.2 }, { -0.8, 0.075, 0 }, { 0, 90, 0 }, 1)
end

function ART.paint_bucket(k)
	cone(k, { 0, 0, 0 }, 1.0, 0.9, 1.0, 2, 1, "Metal")
	k:cyl(0.4, 0.98, { 0, 0.5, 0 }, nil, 3)
	k:cyl(0.04, 0.96, { 0, 1.0, 0 }, nil, 2)
	for i = 0, 2 do
		local a = math.rad(i * 40 - 120)
		local L = 0.25 + i * 0.12
		k:box({ 0.12, L, 0.05 }, { 0.5 * math.cos(a), 1.0 - L / 2, 0.5 * math.sin(a) }, { 0, -math.deg(a) - 90, 0 }, 2)
		k:ball(0.13, { 0.5 * math.cos(a), 1.0 - L, 0.5 * math.sin(a) }, 2)
	end
	arc(k:at({ 0, 1.0, 0 }, { -20, 0, 0 }), 0.5, 0, 180, 6, 0.04, 0.04, "grigio", "Metal")
	disc(k:at({ 0.75, 0.5, 0.3 }, { 0, 60, 15 }), { 0, 0, 0 }, 1.0, 0.06, 1, "Metal")
end

function ART.canvas(k)
	local c = k:at({ 0, 0.05, 0 }, { -10, 0, 0 })
	for x = -1, 1, 2 do
		c:box({ 0.15, 2.3, 0.15 }, { x * 0.95, 1.15, 0 }, nil, 1, "Metal")
	end
	c:box({ 2.05, 0.15, 0.15 }, { 0, 2.25, 0 }, nil, 1, "Metal")
	c:box({ 2.05, 0.15, 0.15 }, { 0, 0.05, 0 }, nil, 1, "Metal")
	c:box({ 1.8, 2.1, 0.05 }, { 0, 1.15, 0 }, nil, 2)
	c:box({ 1.8, 0.7, 0.02 }, { 0, 0.45, -0.04 }, nil, "verde")
	c:box({ 0.9, 0.9, 0.02 }, { 0.3, 0.75, -0.035 }, { 0, 0, 45 }, "verde_scuro")
	disc(c, { -0.45, 1.6, -0.04 }, 0.4, 0.02, "giallo")
	k:box({ 0.12, 2.0, 0.12 }, { 0, 0.95, 0.5 }, { 20, 0, 0 }, 3, "Wood")
end

function ART.sculpture(k)
	k:box({ 1.3, 0.2, 1.3 }, { 0, 0.1, 0 }, nil, 1, "Marble")
	k:box({ 1.0, 1.3, 1.0 }, { 0, 0.85, 0 }, nil, 1, "Marble")
	k:box({ 1.3, 0.2, 1.3 }, { 0, 1.6, 0 }, nil, 1, "Marble")
	k:box({ 1.1, 0.4, 0.5 }, { 0, 1.9, 0 }, nil, 2, "Marble")
	k:ball(0.5, { -0.4, 2.05, 0 }, 2, "Marble")
	k:ball(0.5, { 0.4, 2.05, 0 }, 2, "Marble")
	k:cyl(0.3, 0.3, { 0, 2.3, 0 }, nil, 2, "Marble")
	k:ball(0.65, { 0, 2.72, 0 }, 2, "Marble")
	k:ball(0.68, { 0, 2.82, 0.08 }, 2, "Marble")
	k:wedge({ 0.08, 0.15, 0.1 }, { 0, 2.68, -0.36 }, { 0, 180, 0 }, 2, "Marble")
end

function ART.ruler(k)
	k:box({ 0.5, 2.5, 0.06 }, { 0, 1.25, 0 }, nil, 1, nil, 0.2)
	for i = 0, 10 do
		local w = 0.1
		if i % 5 == 0 then
			w = 0.22
		end
		k:box({ w, 0.03, 0.02 }, { 0.25 - w / 2, 0.2 + i * 0.21, -0.04 }, nil, 2)
	end
	k:box({ 0.6, 0.06, 0.3 }, { 0, 0.03, 0 }, nil, 2)
end

function ART.globe(k)
	k:cyl(0.12, 0.9, { 0, 0.06, 0 }, nil, 3, "Wood")
	k:cyl(0.4, 0.12, { 0, 0.3, 0 }, nil, 3, "Wood")
	local g = k:at({ 0, 1.2, 0 }, { 0, 0, -23 })
	g:ball(1.2, { 0, 0, 0 }, 1)
	g:ball(0.5, { -0.2, 0.25, -0.38 }, 2)
	g:ball(0.4, { 0.25, -0.2, -0.42 }, 2)
	g:ball(0.45, { 0.45, 0.2, -0.1 }, 2)
	g:ball(0.3, { 0, 0.5, -0.1 }, "bianco")
	arc(g, 0.7, -100, 100, 7, 0.06, 0.08, "oro", "Metal")
	g:cyl(0.16, 0.05, { 0, 0.72, 0 }, nil, "oro", "Metal")
	k:box({ 0.06, 0.25, 0.06 }, { 0.3, 0.52, 0 }, nil, "oro", "Metal")
end

function ART.calculator(k)
	local c = k:at({ 0, 0, 0 }, { -12, 0, 0 })
	c:box({ 1.0, 1.5, 0.15 }, { 0, 0.75, 0 }, nil, 1)
	c:box({ 0.8, 0.32, 0.03 }, { 0, 1.25, -0.08 }, nil, 2)
	c:box({ 0.5, 0.12, 0.02 }, { -0.1, 1.25, -0.1 }, nil, "grigio_scuro")
	for r = 0, 3 do
		for col = 0, 3 do
			local cc = "grigio_chiaro"
			if col == 0 then
				cc = "arancione"
			end
			c:box({ 0.16, 0.14, 0.04 }, { -0.3 + col * 0.2, 0.88 - r * 0.2, -0.09 }, nil, cc)
		end
	end
	k:box({ 0.3, 0.06, 0.5 }, { 0, 0.03, 0.25 }, nil, 1)
end

-- goniometro: mezzaluna trasparente con le tacche, base dritta e il buchino al centro
function ART.protractor(k)
	local g = k:at({ 0, 0.12, 0 })
	arc(g, 1.05, 0, 180, 10, 0.34, 0.05, 1, nil, 0.25)
	arc(g, 0.45, 0, 180, 6, 0.12, 0.05, 1, nil, 0.25)
	g:box({ 2.42, 0.18, 0.05 }, { 0, 0.03, 0 }, nil, 1, nil, 0.25)
	for sx = -1, 1, 2 do
		g:box({ 0.5, 0.1, 0.05 }, { sx * 0.72, 0.18, 0 }, nil, 1, nil, 0.25)
	end
	for i = 0, 18 do
		local a = i * 10
		local l = 0.1
		if i % 9 == 0 then
			l = 0.25
		elseif i % 3 == 0 then
			l = 0.17
		end
		g:at({ 0, 0, 0 }, { 0, 0, a - 90 }):box({ 0.02, l, 0.02 }, { 0, 1.2 - l / 2, -0.04 }, nil, 2)
	end
	g:cyl(0.04, 0.1, { 0, 0.05, -0.03 }, { 90, 0, 0 }, 2)
	g:box({ 0.02, 0.4, 0.02 }, { 0, 0.25, -0.04 }, nil, 2)
	k:box({ 0.8, 0.1, 0.4 }, { 0, 0.05, 0.05 }, nil, 2)
end

-- lavagna d'aula: cornice di legno (2), ardesia (1) con un conto scritto in gesso, vaschetta coi gessetti e il cancellino
function ART.blackboard(k)
	local y, W, H = 2.45, 4.4, 2.5
	for sx = -1, 1, 2 do
		k:box({ 0.15, 3.8, 0.15 }, { sx * (W / 2 + 0.05), 1.9, 0.12 }, nil, 2, "Wood")
		k:box({ 0.18, 0.1, 1.1 }, { sx * (W / 2 + 0.05), 0.05, 0.12 }, nil, 2, "Wood")
	end
	k:box({ W + 0.2, H + 0.2, 0.12 }, { 0, y, 0.12 }, nil, 2, "Wood")
	k:box({ W, H, 0.06 }, { 0, y, 0.04 }, nil, 1, "Slate")
	k:box({ W + 0.2, 0.08, 0.3 }, { 0, y - H / 2 - 0.06, -0.08 }, nil, 2, "Wood")
	k:box({ 0.45, 0.12, 0.18 }, { 1.4, y - H / 2 + 0.04, -0.1 }, nil, "beige", "Fabric")
	k:box({ 0.45, 0.06, 0.18 }, { 1.4, y - H / 2 + 0.12, -0.1 }, nil, "legno", "Wood")
	k:cyl(0.3, 0.06, { -1.2, y - H / 2 + 0.01, -0.12 }, { 0, 0, 90 }, "bianco")
	k:cyl(0.22, 0.06, { -0.8, y - H / 2 + 0.01, -0.1 }, { 0, 0, 90 }, "giallo_chiaro")
	-- "1+1=2" in gesso (vista da davanti la X cresce verso sinistra: si scrive da +X a -X)
	local z, c = -0.005, "bianco"
	local x0, yc = 1.2, y + 0.25
	k:box({ 0.07, 0.7, 0.02 }, { x0, yc, z }, nil, c)
	k:box({ 0.5, 0.07, 0.02 }, { x0 - 0.55, yc, z }, nil, c)
	k:box({ 0.07, 0.5, 0.02 }, { x0 - 0.55, yc, z }, nil, c)
	k:box({ 0.07, 0.7, 0.02 }, { x0 - 1.1, yc, z }, nil, c)
	k:box({ 0.5, 0.07, 0.02 }, { x0 - 1.65, yc + 0.1, z }, nil, c)
	k:box({ 0.5, 0.07, 0.02 }, { x0 - 1.65, yc - 0.1, z }, nil, c)
	k:box({ 0.4, 0.07, 0.02 }, { x0 - 2.35, yc + 0.32, z }, nil, c)
	k:box({ 0.07, 0.3, 0.02 }, { x0 - 2.52, yc + 0.18, z }, nil, c)
	k:box({ 0.07, 0.48, 0.02 }, { x0 - 2.35, yc - 0.12, z }, { 0, 0, 40 }, c)
	k:box({ 0.45, 0.07, 0.02 }, { x0 - 2.35, yc - 0.32, z }, nil, c)
	k:box({ 3.0, 0.05, 0.02 }, { 0, y - 0.55, z }, { 0, 0, 2 }, c, nil, 0.5)
	k:box({ 2.0, 0.05, 0.02 }, { 0.4, y - 0.8, z }, { 0, 0, -1 }, c, nil, 0.5)
end

function R.art(k, p)
	run(ART, "brush", k, p)
end

return R
