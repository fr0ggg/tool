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

function R.tire(k, p)
	run(TIRE, "tire", k, p)
end

return R
