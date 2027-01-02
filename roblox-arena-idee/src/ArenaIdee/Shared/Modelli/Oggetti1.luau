--[[
	Ricette dei modelli: OGGETTI (parte 1).
	Convenzione: il Root e' il centro della base (l'oggetto sta sopra y = 0), +Y su, il davanti verso -Z.
	Ogni ricetta: function(k, p) ... end  (k = kit, p.v = variante). Vedi Kit per i metodi di k.
]]

local R = {}

-- variante scelta: se non e' nella lista si usa la prima
local function pick(p, list)
	local v = p.v or ""
	for i = 1, #list do
		if list[i] == v then
			return v
		end
	end
	return list[1]
end

-- anello orizzontale di n blocchi attorno all'asse Y (raggio r, altezza y)
local function ring(k, n, r, y, h, thick, color, mat, off)
	local seg = 2 * math.pi * r / n * 1.08
	for i = 1, n do
		local a = (i - 1) * 360 / n + (off or 0)
		k:at({ 0, y, 0 }, { 0, a, 0 }):box({ seg, h, thick }, { 0, 0, -r }, nil, color, mat)
	end
end

-- anello verticale (nel piano XY, asse Z) di n blocchi attorno a "c"
local function ringZ(k, n, r, c, thick, depth, color, mat, off)
	local seg = 2 * math.pi * r / n * 1.08
	for i = 1, n do
		local a = (i - 1) * 360 / n + (off or 0)
		k:at(c, { 0, 0, a }):box({ seg, thick, depth }, { 0, r, 0 }, nil, color, mat)
	end
end

-- un dischetto appoggiato sulla superficie di una sfera (centro c, raggio r), girato di rx, ry
local function patch(k, c, r, rx, ry, diam, color, mat, lift)
	return k:at(c, { 0, ry, 0 }):at({ 0, 0, 0 }, { rx, 0, 0 }):cyl(0.1, diam, { 0, r + (lift or 0), 0 }, nil, color, mat)
end

-- gemma tagliata: corona (tavola + n cunei) sopra, padiglione (n cunei rovesciati) sotto; la punta in y0
local function cutGem(k, y0, r, crownH, pavH, n, color, mat, tableR)
	local w = 2 * r * math.tan(math.pi / n) * 1.15
	local yr = y0 + pavH -- quota della cintura
	tableR = tableR or r * 0.55
	for i = 1, n do
		local a = (i - 1) * 360 / n
		local s = k:at({ 0, 0, 0 }, { 0, a, 0 })
		-- padiglione: base in alto, parete sull'asse, punta in basso al centro
		s:wedge({ w, pavH, r }, { 0, yr - pavH / 2, r / 2 }, { 180, 0, 0 }, color, mat)
		-- corona: dalla tavola alla cintura
		local d = r - tableR
		s:wedge({ w, crownH, d }, { 0, yr + crownH / 2, -(tableR + d / 2) }, nil, color, mat)
	end
	k:cyl(crownH, tableR * 2, { 0, yr + crownH / 2, 0 }, nil, color, mat)
end

-- ========================================================================= BALL
function R.ball(k, p)
	local v = pick(p, { "soccer", "basket", "tennis", "bowling", "beach", "volley", "rugby", "eight", "disco", "snow", "football" })
	if v == "soccer" then
		local c = { 0, 1, 0 }
		k:ball(2, c, "bianco")
		patch(k, c, 1, 0, 0, 0.62, "nero")
		patch(k, c, 1, 180, 0, 0.62, "nero")
		for i = 1, 5 do
			patch(k, c, 1, 63, i * 72, 0.62, "nero")
			patch(k, c, 1, 117, i * 72 + 36, 0.62, "nero")
		end
	elseif v == "basket" then
		local c = { 0, 1, 0 }
		k:ball(2, c, "arancione")
		k:cyl(0.07, 2.04, c, nil, "nero")
		k:cyl(0.07, 2.04, c, { 90, 0, 0 }, "nero")
		k:cyl(0.07, 2.04, c, { 0, 0, 90 }, "nero")
	elseif v == "tennis" then
		local c = { 0, 0.65, 0 }
		k:ball(1.3, c, "lime", "Fabric")
		k:cyl(0.06, 1.33, c, { 90, 35, 0 }, "bianco")
		k:cyl(0.06, 1.33, c, { 0, 35, 70 }, "bianco")
	elseif v == "bowling" then
		local c = { 0, 0.9, 0 }
		k:ball(1.8, c, 1)
		patch(k, c, 0.9, -45, -14, 0.3, "nero", -0.02)
		patch(k, c, 0.9, -45, 14, 0.3, "nero", -0.02)
		patch(k, c, 0.9, -75, 0, 0.34, "nero", -0.02)
	elseif v == "beach" then
		local c = { 0, 1, 0 }
		k:ball(2, c, "bianco")
		local cols = { 1, 2, 3 }
		for i = 1, 3 do
			k:cyl(0.55, 2.02, c, { 0, i * 60, 90 }, cols[i])
		end
		k:cyl(0.06, 0.5, { 0, 2, 0 }, nil, "bianco")
		k:cyl(0.06, 0.5, { 0, 0.0, 0 }, nil, "bianco")
	elseif v == "volley" then
		local c = { 0, 1, 0 }
		k:ball(2, c, "bianco")
		k:cyl(0.5, 2.02, c, { 0, 0, 90 }, 1)
		k:cyl(0.5, 2.02, c, { 90, 0, 0 }, 3)
		k:cyl(0.04, 1.92, { 0, 1.28, 0 }, nil, "grigio_scuro")
		k:cyl(0.04, 1.92, { 0, 0.72, 0 }, nil, "grigio_scuro")
		k:cyl(0.04, 1.92, { 0.28, 1, 0 }, { 0, 0, 90 }, "grigio_scuro")
		k:cyl(0.04, 1.92, { -0.28, 1, 0 }, { 0, 0, 90 }, "grigio_scuro")
		k:cyl(0.04, 2.04, c, { 90, 0, 0 }, "grigio_scuro")
	elseif v == "rugby" or v == "football" then
		local fb = v == "football"
		local body = 1
		if fb then
			body = "cuoio"
		end
		local h = 0.68
		local list = { { 0, 1.36 }, { 0.4, 1.2 }, { 0.75, 0.92 }, { 1.0, 0.6 } }
		if fb then
			list = { { 0, 1.36 }, { 0.38, 1.16 }, { 0.72, 0.82 }, { 1.0, 0.46 }, { 1.18, 0.22 } }
		end
		for i = 1, #list do
			local z = list[i][1]
			k:ball(list[i][2], { 0, h, z }, body, "Fabric")
			if z > 0 then
				k:ball(list[i][2], { 0, h, -z }, body, "Fabric")
			end
		end
		if fb then
			k:cyl(0.08, 1.0, { 0, h, 0.72 }, { 90, 0, 0 }, "bianco")
			k:cyl(0.08, 1.0, { 0, h, -0.72 }, { 90, 0, 0 }, "bianco")
			k:box({ 0.06, 0.06, 0.7 }, { 0, h + 0.68, 0 }, nil, "bianco")
			for i = -2, 2 do
				k:box({ 0.24, 0.06, 0.06 }, { 0, h + 0.69, i * 0.14 }, nil, "bianco")
			end
		else
			k:cyl(0.16, 1.24, { 0, h, 0.4 }, { 90, 0, 0 }, 2)
			k:cyl(0.16, 1.24, { 0, h, -0.4 }, { 90, 0, 0 }, 2)
		end
	elseif v == "eight" then
		local c = { 0, 0.85, 0 }
		k:ball(1.7, c, "nero")
		patch(k, c, 0.85, -70, 0, 0.8, "bianco", -0.04)
		local s = k:at(c, { -70, 0, 0 })
		s:cyl(0.1, 0.24, { 0, 0.86, 0.12 }, nil, "nero")
		s:cyl(0.1, 0.28, { 0, 0.86, -0.13 }, nil, "nero")
	elseif v == "disco" then
		local c = { 0, 0.9, 0 }
		k:ball(1.7, c, "argento", "Metal")
		for i = 1, 8 do
			local cc = "bianco"
			if i % 2 == 0 then
				cc = "celeste"
			end
			k:at(c, { (i % 3) * 40 - 40, i * 45, 0 }):box({ 0.3, 0.3, 0.3 }, { 0, 0, -0.76 }, nil, cc, "Neon")
		end
		ring(k, 10, 0.86, 0.9, 0.12, 0.08, "grigio_chiaro", "Metal")
		k:cyl(0.2, 0.4, { 0, 1.8, 0 }, nil, "grigio_scuro", "Metal")
		k:cyl(0.5, 0.06, { 0, 2.15, 0 }, nil, "grigio_scuro", "Metal")
		k:sparkles(c, "bianco")
	elseif v == "snow" then
		k:ball(1.5, { 0, 0.75, 0 }, "neve", "Snow")
		k:ball(0.7, { 0.45, 0.95, -0.2 }, "neve", "Snow")
		k:ball(0.6, { -0.4, 1.05, 0.25 }, "neve", "Snow")
		k:ball(0.5, { 0.1, 1.4, -0.1 }, "neve", "Snow")
		k:ball(0.45, { -0.3, 0.5, -0.5 }, "ghiaccio", "Snow")
	end
end

-- ========================================================================== BOX
function R.box(k, p)
	local v = pick(p, { "box", "crate", "gift", "cardboard", "tnt", "present_big", "pallet", "tile" })
	if v == "tile" then
		-- tessera del domino / del mahjong, in piedi: faccia 1 con la riga in mezzo e i puntini 2, dorso 2
		k:box({ 1.1, 2.0, 0.3 }, { 0, 1.0, -0.05 }, nil, 1)
		k:box({ 1.04, 1.94, 0.14 }, { 0, 1.0, 0.16 }, nil, 2)
		k:box({ 1.16, 0.1, 0.34 }, { 0, 0.05, 0 }, nil, 1)
		k:box({ 0.86, 0.05, 0.03 }, { 0, 1.0, -0.21 }, nil, 2)
		k:cyl(0.04, 0.12, { 0, 1.0, -0.22 }, { 90, 0, 0 }, 3, "Metal")
		local dots = { { -0.26, 1.72 }, { 0, 1.46 }, { 0.26, 1.2 }, { -0.26, 0.8 }, { 0.26, 0.8 }, { 0, 0.53 }, { -0.26, 0.26 }, { 0.26, 0.26 } }
		for i = 1, #dots do
			k:cyl(0.04, 0.17, { dots[i][1], dots[i][2], -0.21 }, { 90, 0, 0 }, 2)
		end
	elseif v == "box" then
		k:box({ 2, 1.6, 2 }, { 0, 0.8, 0 }, nil, 1)
		k:box({ 2.12, 0.4, 2.12 }, { 0, 1.8, 0 }, nil, 2)
		k:box({ 0.5, 0.12, 0.1 }, { 0, 1.75, -1.08 }, nil, 3)
		k:box({ 0.6, 0.15, 0.1 }, { 0, 1.0, -1.03 }, nil, 3)
	elseif v == "crate" then
		k:box({ 1.9, 1.9, 1.9 }, { 0, 1, 0 }, nil, "legno_chiaro", "Wood")
		-- spigoli
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				k:box({ 0.24, 2, 0.24 }, { sx * 0.92, 1, sz * 0.92 }, nil, "legno", "Wood")
				k:box({ 2, 0.24, 0.24 }, { 0, 1 + sx * 0.88, sz * 0.92 }, nil, "legno", "Wood")
				k:box({ 0.24, 0.24, 2 }, { sx * 0.92, 1 + sz * 0.88, 0 }, nil, "legno", "Wood")
			end
		end
		k:box({ 0.2, 2.3, 0.1 }, { 0, 1, -0.98 }, { 0, 0, 45 }, "legno", "Wood")
		k:box({ 0.1, 2.3, 0.2 }, { 0.98, 1, 0 }, { 45, 0, 0 }, "legno", "Wood")
	elseif v == "gift" or v == "present_big" then
		local s = 1.6
		if v == "present_big" then
			s = 2.6
		end
		local hb = s * 0.82
		k:box({ s, hb, s }, { 0, hb / 2, 0 }, nil, 1)
		k:box({ s * 1.06, s * 0.2, s * 1.06 }, { 0, hb + s * 0.09, 0 }, nil, 1)
		local t = s * 0.16
		k:box({ t, s * 1.03, s * 1.08 }, { 0, s * 0.5, 0 }, nil, 2)
		k:box({ s * 1.08, s * 1.03, t }, { 0, s * 0.5, 0 }, nil, 2)
		-- fiocco
		local top = s * 1.0
		k:box({ s * 0.4, s * 0.22, s * 0.12 }, { -s * 0.2, top + s * 0.08, 0 }, { 0, 0, 30 }, 2)
		k:box({ s * 0.4, s * 0.22, s * 0.12 }, { s * 0.2, top + s * 0.08, 0 }, { 0, 0, -30 }, 2)
		if v == "present_big" then
			k:box({ s * 0.12, s * 0.22, s * 0.4 }, { 0, top + s * 0.08, -s * 0.2 }, { -30, 0, 0 }, 2)
			k:box({ s * 0.12, s * 0.22, s * 0.4 }, { 0, top + s * 0.08, s * 0.2 }, { 30, 0, 0 }, 2)
			k:box({ s * 0.1, s * 0.3, s * 0.06 }, { s * 0.3, s * 0.6, -s * 0.54 }, { 0, 0, -20 }, 3)
			k:box({ s * 0.3, s * 0.2, s * 0.04 }, { s * 0.3, s * 0.42, -s * 0.55 }, { 0, 0, -10 }, "bianco")
		end
		k:ball(s * 0.16, { 0, top + s * 0.06, 0 }, 3)
	elseif v == "cardboard" then
		local c = "cartone"
		k:box({ 2.2, 1.6, 1.8 }, { 0, 0.8, 0 }, nil, c)
		-- alette aperte
		k:box({ 2.2, 0.06, 0.8 }, { 0, 1.85, -1.15 }, { -50, 0, 0 }, c)
		k:box({ 2.2, 0.06, 0.8 }, { 0, 1.85, 1.15 }, { 50, 0, 0 }, c)
		k:box({ 0.8, 0.06, 1.8 }, { -1.35, 1.85, 0 }, { 0, 0, 50 }, "legno_chiaro")
		k:box({ 0.8, 0.06, 1.8 }, { 1.35, 1.85, 0 }, { 0, 0, -50 }, "legno_chiaro")
		k:box({ 2.22, 0.3, 0.04 }, { 0, 1.45, -0.9 }, nil, "beige")
		k:box({ 0.5, 0.35, 0.04 }, { -0.6, 0.8, -0.91 }, nil, "bianco")
	elseif v == "tnt" then
		for ix = 0, 2 do
			for iz = 0, 1 do
				k:cyl(1.9, 0.62, { (ix - 1) * 0.6, 0.95, (iz - 0.5) * 0.6 }, nil, "rosso")
			end
		end
		k:box({ 1.9, 0.45, 1.3 }, { 0, 1.05, 0 }, nil, "bianco")
		k:box({ 0.06, 0.3, 0.04 }, { -0.4, 1.05, -0.66 }, nil, "nero")
		k:box({ 0.3, 0.06, 0.04 }, { -0.4, 1.17, -0.66 }, nil, "nero")
		k:box({ 0.06, 0.3, 0.04 }, { -0.02, 1.05, -0.66 }, nil, "nero")
		k:box({ 0.06, 0.34, 0.04 }, { 0.075, 1.05, -0.66 }, { 0, 0, 25 }, "nero")
		k:box({ 0.06, 0.3, 0.04 }, { 0.4, 1.05, -0.66 }, nil, "nero")
		k:box({ 0.3, 0.06, 0.04 }, { 0.4, 1.17, -0.66 }, nil, "nero")
		k:box({ 0.06, 0.3, 0.04 }, { 0.17, 1.05, -0.66 }, nil, "nero")
		k:cyl(0.6, 0.06, { 0, 2.15, 0 }, { 0, 0, 20 }, "nero")
		k:sparkles({ -0.1, 2.45, 0 }, "fiamma")
	elseif v == "pallet" then
		-- bancale: assi sotto, nove blocchetti, traversi e assi del piano con le fessure
		for i = -1, 1 do
			k:box({ 2.6, 0.1, 0.4 }, { 0, 0.05, i * 1.0 }, nil, 2, "Wood")
			for j = -1, 1 do
				k:box({ 0.4, 0.3, 0.4 }, { j * 1.1, 0.25, i * 1.0 }, nil, 1, "Wood")
			end
			k:box({ 2.6, 0.1, 0.4 }, { 0, 0.45, i * 1.0 }, nil, 2, "Wood")
		end
		for i = 0, 4 do
			k:box({ 0.42, 0.1, 2.4 }, { -1.08 + i * 0.54, 0.55, 0 }, nil, 1, "Wood")
		end
	end
end

-- piramide a base quadrata (lato 2a, alta h) con la base centrata in pos, fatta di 4 cunei d'angolo
local function pyramid(k, pos, a, h, color, mat)
	for i = 0, 3 do
		local t = math.rad(i * 90)
		local cx = (a / 2) * math.cos(t) + (-a / 2) * math.sin(t)
		local cz = -(a / 2) * math.sin(t) + (-a / 2) * math.cos(t)
		k:cwedge({ a, h, a }, { pos[1] - cx, pos[2] + h / 2, pos[3] - cz }, { 0, i * 90, 0 }, color, mat)
	end
end

-- cilindri impilati (lista di { lunghezza, diametro }) dal basso verso l'alto, a partire da y0
local function stack(k, x, y0, z, list, color, mat)
	local y = y0
	for i = 1, #list do
		k:cyl(list[i][1], list[i][2], { x, y + list[i][1] / 2, z }, nil, color, mat)
		y = y + list[i][1]
	end
	return y
end

-- ======================================================================= BARREL
local function woodBarrel(k, color, hoop)
	local segs = { { 0.6, 1.9 }, { 0.6, 2.1 }, { 0.8, 2.2 }, { 0.6, 2.1 }, { 0.6, 1.9 } }
	local top = stack(k, 0, -1.6, 0, segs, color, "Wood")
	k:cyl(0.05, 1.6, { 0, top + 0.01, 0 }, nil, "legno_scuro", "Wood")
	k:cyl(0.05, 1.6, { 0, -1.61, 0 }, nil, "legno_scuro", "Wood")
	k:cyl(0.14, 1.96, { 0, -1.35, 0 }, nil, hoop, "Metal")
	k:cyl(0.14, 2.18, { 0, -0.55, 0 }, nil, hoop, "Metal")
	k:cyl(0.14, 2.18, { 0, 0.55, 0 }, nil, hoop, "Metal")
	k:cyl(0.14, 1.96, { 0, 1.35, 0 }, nil, hoop, "Metal")
end

local function drum(k, color)
	k:cyl(3.2, 2, { 0, 1.6, 0 }, nil, color, "Metal")
	k:cyl(0.12, 2.06, { 0, 1.07, 0 }, nil, color, "Metal")
	k:cyl(0.12, 2.06, { 0, 2.13, 0 }, nil, color, "Metal")
	k:cyl(0.12, 2.06, { 0, 3.16, 0 }, nil, "grigio_scuro", "Metal")
	k:cyl(0.12, 2.06, { 0, 0.06, 0 }, nil, "grigio_scuro", "Metal")
end

function R.barrel(k, p)
	local v = pick(p, { "barrel", "oil", "toxic", "keg" })
	if v == "barrel" then
		woodBarrel(k:at({ 0, 1.6, 0 }), 1, "grigio_scuro")
	elseif v == "oil" then
		drum(k, 1)
		k:cyl(0.12, 0.3, { 0.5, 3.25, 0.3 }, nil, "grigio_scuro", "Metal")
		k:cyl(0.1, 0.22, { -0.5, 3.24, -0.2 }, nil, "grigio_scuro", "Metal")
		k:box({ 0.9, 0.7, 0.06 }, { 0, 1.6, -1.0 }, nil, "bianco")
		k:ball(0.35, { 0, 1.62, -1.03 }, "nero")
		k:cyl(0.06, 0.8, { 0, 3.21, 0.5 }, nil, "nero", nil, 0.2)
	elseif v == "toxic" then
		drum(k, 1)
		k:box({ 1.0, 1.0, 0.06 }, { 0, 1.6, -1.0 }, { 0, 0, 45 }, "giallo")
		k:ball(0.25, { 0, 1.6, -1.02 }, "nero")
		for i = 0, 2 do
			k:at({ 0, 1.6, 0 }, { 0, i * 120, 0 }):box({ 0.18, 0.32, 0.06 }, { 0, 0.26, -1.03 }, nil, "nero")
		end
		k:cyl(0.12, 1.8, { 0, 3.26, 0 }, nil, "radioattivo", "Neon")
		k:box({ 0.3, 1.1, 0.08 }, { 0.62, 2.7, -0.8 }, { 0, 37, 0 }, "radioattivo", "Neon")
		k:box({ 0.25, 0.7, 0.08 }, { -0.85, 2.9, -0.5 }, { 0, -60, 0 }, "radioattivo", "Neon")
		k:cyl(0.05, 1.4, { 1.0, 0.03, -1.1 }, nil, "radioattivo", "Neon")
		k:smoke({ 0, 3.4, 0 }, 1.5, "radioattivo")
		k:light({ 0, 3.5, 0 }, "radioattivo", 10, 1)
	elseif v == "keg" then
		local b = k:at({ 0, 1.55, 0 }, { 90, 0, 0 })
		woodBarrel(b, 1, "bronzo")
		k:box({ 2.4, 0.5, 0.4 }, { 0, 0.25, 0.9 }, nil, "legno_scuro", "Wood")
		k:box({ 2.4, 0.5, 0.4 }, { 0, 0.25, -0.9 }, nil, "legno_scuro", "Wood")
		k:box({ 0.3, 0.6, 0.4 }, { 1.0, 0.6, 0.9 }, nil, "legno_scuro", "Wood")
		k:box({ 0.3, 0.6, 0.4 }, { -1.0, 0.6, 0.9 }, nil, "legno_scuro", "Wood")
		k:box({ 0.3, 0.6, 0.4 }, { 1.0, 0.6, -0.9 }, nil, "legno_scuro", "Wood")
		k:box({ 0.3, 0.6, 0.4 }, { -1.0, 0.6, -0.9 }, nil, "legno_scuro", "Wood")
		k:cyl(0.4, 0.16, { 0, 1.0, -1.75 }, { 90, 0, 0 }, "bronzo", "Metal")
		k:cyl(0.3, 0.12, { 0, 0.85, -1.92 }, nil, "bronzo", "Metal")
		k:box({ 0.1, 0.35, 0.1 }, { 0, 1.2, -1.9 }, nil, "nero")
	end
end

-- ========================================================================== CAN
function R.can(k, p)
	local v = pick(p, { "soda", "tin", "paint", "spray", "trash" })
	if v == "soda" then
		k:cyl(0.9, 0.62, { 0, 0.5, 0 }, nil, 1, "Metal")
		k:cyl(0.06, 0.5, { 0, 0.03, 0 }, nil, "argento", "Metal")
		k:cyl(0.06, 0.56, { 0, 0.97, 0 }, nil, "argento", "Metal")
		k:cyl(0.3, 0.63, { 0, 0.5, 0 }, nil, 2, "Metal")
		k:box({ 0.12, 0.03, 0.22 }, { 0, 1.01, 0.05 }, nil, "argento", "Metal")
		k:cyl(0.03, 0.1, { 0, 1.01, -0.12 }, nil, "grigio_scuro")
	elseif v == "tin" then
		k:cyl(0.7, 1.0, { 0, 0.35, 0 }, nil, "argento", "Metal")
		k:cyl(0.46, 1.02, { 0, 0.35, 0 }, nil, 1)
		k:cyl(0.05, 1.04, { 0, 0.66, 0 }, nil, "argento", "Metal")
		k:cyl(0.05, 1.04, { 0, 0.04, 0 }, nil, "argento", "Metal")
		k:cyl(0.04, 0.9, { 0, 0.69, 0 }, nil, 3)
		k:cyl(0.04, 0.95, { 0, 0.92, 0.65 }, { -60, 0, 0 }, "argento", "Metal")
		k:box({ 0.2, 0.05, 0.25 }, { 0, 0.7, -0.4 }, nil, "argento", "Metal")
		k:box({ 0.4, 0.25, 0.03 }, { 0, 0.35, -0.52 }, nil, 2)
	elseif v == "paint" then
		k:cyl(0.95, 1.0, { 0, 0.475, 0 }, nil, "argento", "Metal")
		k:cyl(0.55, 1.02, { 0, 0.45, 0 }, nil, 1)
		k:cyl(0.06, 1.04, { 0, 0.92, 0 }, nil, "argento", "Metal")
		k:cyl(0.04, 0.92, { 0, 0.94, 0 }, nil, 3)
		k:box({ 0.12, 0.35, 0.05 }, { 0.2, 0.78, -0.51 }, nil, 3)
		k:ball(0.14, { 0.2, 0.6, -0.51 }, 3)
		-- manico di filo
		k:box({ 0.04, 0.5, 0.04 }, { -0.52, 1.1, 0 }, { 0, 0, -12 }, "grigio_scuro", "Metal")
		k:box({ 0.04, 0.5, 0.04 }, { 0.52, 1.1, 0 }, { 0, 0, 12 }, "grigio_scuro", "Metal")
		k:box({ 0.88, 0.04, 0.04 }, { 0, 1.34, 0 }, nil, "grigio_scuro", "Metal")
		k:cyl(0.3, 0.1, { 0, 1.34, 0 }, { 0, 0, 90 }, "nero")
	elseif v == "spray" then
		k:cyl(0.95, 0.46, { 0, 0.475, 0 }, nil, 1, "Metal")
		k:cyl(0.25, 0.47, { 0, 0.45, 0 }, nil, 3)
		k:ball(0.46, { 0, 0.95, 0 }, 1, "Metal")
		k:cyl(0.12, 0.2, { 0, 1.2, 0 }, nil, "argento", "Metal")
		k:cyl(0.14, 0.14, { 0, 1.32, 0 }, nil, 2)
		k:box({ 0.05, 0.05, 0.06 }, { 0, 1.34, -0.08 }, nil, "nero")
	elseif v == "trash" then
		k:cyl(1.0, 0.9, { 0, 0.5, 0 }, nil, 1, "Metal")
		k:cyl(0.06, 0.94, { 0, 0.3, 0 }, nil, 1, "Metal")
		k:cyl(0.06, 0.94, { 0, 0.7, 0 }, nil, 1, "Metal")
		k:cyl(0.12, 1.0, { 0, 1.04, 0 }, nil, 2, "Metal")
		k:ball(0.94, { 0, 1.1, 0 }, 2, "Metal")
		k:box({ 0.3, 0.06, 0.08 }, { 0, 1.6, 0 }, nil, "grigio_scuro", "Metal")
		k:box({ 0.06, 0.08, 0.08 }, { -0.14, 1.56, 0 }, nil, "grigio_scuro", "Metal")
		k:box({ 0.06, 0.08, 0.08 }, { 0.14, 1.56, 0 }, nil, "grigio_scuro", "Metal")
		k:box({ 0.3, 0.06, 0.25 }, { 0, 0.05, -0.5 }, nil, "nero")
	end
end

-- ======================================================================= BOTTLE
function R.bottle(k, p)
	local v = pick(p, { "bottle", "potion", "milk", "ketchup", "jar", "flask", "beaker", "test_tube" })
	if v == "bottle" then
		k:cyl(0.85, 0.56, { 0, 0.425, 0 }, nil, 1, "Glass")
		k:ball(0.56, { 0, 0.85, 0 }, 1, "Glass")
		k:cyl(0.5, 0.2, { 0, 1.25, 0 }, nil, 1, "Glass")
		k:cyl(0.06, 0.25, { 0, 1.48, 0 }, nil, 1, "Glass")
		k:cyl(0.1, 0.23, { 0, 1.54, 0 }, nil, 2, "Metal")
		k:cyl(0.32, 0.58, { 0, 0.45, 0 }, nil, 3)
		k:cyl(0.5, 0.48, { 0, 0.3, 0 }, nil, 1, "Neon", 0.6)
	elseif v == "potion" then
		k:ball(1.0, { 0, 0.5, 0 }, "vetro", "Glass")
		k:ball(0.84, { 0, 0.47, 0 }, 1, "Neon", 0.25)
		k:cyl(0.45, 0.28, { 0, 1.1, 0 }, nil, "vetro", "Glass")
		k:cyl(0.06, 0.34, { 0, 1.3, 0 }, nil, "vetro", "Glass")
		k:cyl(0.24, 0.24, { 0, 1.42, 0 }, nil, "legno_chiaro", "Wood")
		k:box({ 0.22, 0.28, 0.03 }, { 0.2, 0.55, -0.47 }, { 0, 20, 10 }, "carta")
		k:sparkles({ 0, 0.6, 0 }, 1)
		k:light({ 0, 0.5, 0 }, 1, 6, 1)
	elseif v == "milk" then
		k:box({ 0.7, 0.95, 0.7 }, { 0, 0.475, 0 }, nil, "bianco")
		k:wedge({ 0.7, 0.3, 0.35 }, { 0, 1.1, -0.175 }, nil, "bianco")
		k:wedge({ 0.7, 0.3, 0.35 }, { 0, 1.1, 0.175 }, { 0, 180, 0 }, "bianco")
		k:box({ 0.7, 0.14, 0.05 }, { 0, 1.32, 0 }, nil, "bianco")
		k:box({ 0.72, 0.35, 0.72 }, { 0, 0.5, 0 }, nil, 1)
		k:box({ 0.3, 0.2, 0.02 }, { 0.1, 0.78, -0.36 }, nil, "nero")
		k:cyl(0.1, 0.16, { 0.18, 1.12, -0.18 }, { -45, 0, 0 }, 2)
	elseif v == "ketchup" then
		k:box({ 0.5, 0.9, 0.42 }, { 0, 0.45, 0 }, nil, "pomodoro")
		k:cyl(0.9, 0.42, { -0.25, 0.45, 0 }, nil, "pomodoro")
		k:cyl(0.9, 0.42, { 0.25, 0.45, 0 }, nil, "pomodoro")
		k:box({ 0.5, 0.15, 0.4 }, { 0, 0.97, 0 }, nil, "pomodoro")
		k:cyl(0.25, 0.42, { 0, 1.12, 0 }, nil, "bianco")
		k:cyl(0.12, 0.22, { 0, 1.3, 0 }, nil, "bianco")
		k:cyl(0.12, 0.1, { 0, 1.42, 0 }, nil, "bianco")
		k:box({ 0.6, 0.45, 0.03 }, { 0, 0.5, -0.22 }, nil, "bianco")
		k:ball(0.2, { 0, 0.5, -0.24 }, "rosso")
		k:box({ 0.1, 0.06, 0.03 }, { 0.02, 0.62, -0.25 }, nil, "verde")
	elseif v == "jar" then
		k:cyl(0.95, 1.0, { 0, 0.475, 0 }, nil, "vetro", "Glass")
		k:cyl(0.65, 0.9, { 0, 0.35, 0 }, nil, 1)
		k:cyl(0.12, 0.84, { 0, 1.0, 0 }, nil, "vetro", "Glass")
		k:cyl(0.2, 0.94, { 0, 1.15, 0 }, nil, 2, "Metal")
		k:box({ 0.5, 0.35, 0.04 }, { 0, 0.5, -0.5 }, nil, 3)
	elseif v == "flask" then
		k:box({ 0.8, 0.8, 0.3 }, { 0, 0.42, 0 }, nil, 1, "Metal")
		k:cyl(0.3, 0.8, { 0, 0.82, 0 }, { 90, 0, 0 }, 1, "Metal")
		k:box({ 0.84, 0.4, 0.34 }, { 0, 0.4, 0 }, nil, 2, "Fabric")
		k:cyl(0.14, 0.2, { 0.2, 1.25, 0 }, nil, 1, "Metal")
		k:cyl(0.16, 0.26, { 0.2, 1.38, 0 }, nil, 3, "Metal")
		k:box({ 0.06, 0.2, 0.04 }, { 0.36, 1.32, 0 }, nil, 3, "Metal")
	elseif v == "beaker" then
		-- becher da laboratorio: cilindro di vetro col beccuccio, tacche bianche, liquido colorato con le bollicine
		k:cyl(1.3, 1.0, { 0, 0.65, 0 }, nil, "vetro", "Glass", 0.55)
		k:cyl(0.06, 1.08, { 0, 1.3, 0 }, nil, "vetro", "Glass", 0.3)
		k:wedge({ 0.26, 0.12, 0.2 }, { 0.3, 1.33, -0.47 }, { 0, 135, 0 }, "vetro", "Glass", 0.3)
		k:cyl(0.8, 0.92, { 0, 0.42, 0 }, nil, 1, "Neon", 0.25)
		k:cyl(0.04, 0.94, { 0, 0.04, 0 }, nil, 1)
		for i = 0, 3 do
			k:box({ 0.2 + (i % 2) * 0.12, 0.03, 0.02 }, { 0.12, 0.35 + i * 0.22, -0.5 }, nil, "bianco")
		end
		k:ball(0.14, { -0.15, 0.95, -0.1 }, 2, "Neon")
		k:ball(0.1, { 0.18, 1.08, 0.1 }, 2, "Neon")
		k:ball(0.08, { 0.0, 1.2, -0.15 }, 2, "Neon")
	elseif v == "test_tube" then
		-- portaprovette di legno con tre provette dal fondo tondo piene di liquidi di tre colori
		k:box({ 1.7, 0.12, 0.6 }, { 0, 0.06, 0 }, nil, "legno_chiaro", "Wood")
		k:box({ 1.7, 0.1, 0.6 }, { 0, 0.85, 0 }, nil, "legno_chiaro", "Wood")
		k:box({ 0.1, 0.8, 0.5 }, { 0.8, 0.5, 0 }, nil, "legno_chiaro", "Wood")
		k:box({ 0.1, 0.8, 0.5 }, { -0.8, 0.5, 0 }, nil, "legno_chiaro", "Wood")
		for i = 0, 2 do
			local x = 0.48 - i * 0.48
			local h = 0.5 + ((i + 1) % 3) * 0.18
			k:cyl(1.3, 0.3, { x, 0.95, 0 }, nil, "vetro", "Glass", 0.55)
			k:ball(0.3, { x, 0.3, 0 }, "vetro", "Glass", 0.55)
			k:cyl(h, 0.24, { x, 0.3 + h / 2, 0 }, nil, i + 1, "Neon", 0.15)
			k:ball(0.24, { x, 0.3, 0 }, i + 1, "Neon", 0.15)
			k:cyl(0.04, 0.34, { x, 1.6, 0 }, nil, "vetro", "Glass", 0.3)
		end
	end
end

-- ========================================================================= ROCK
local function crystal(k, pos, rot, w, h, color, mat)
	local s = k:at(pos, rot)
	s:box({ w, h, w }, { 0, h / 2, 0 }, nil, color, mat)
	pyramid(s, { 0, h, 0 }, w / 2, w * 0.9, color, mat)
end

function R.rock(k, p)
	local v = pick(p, { "rock", "pebble", "crystal", "ore", "meteorite", "brick" })
	if v == "rock" then
		k:box({ 1.7, 1.0, 1.4 }, { 0, 0.45, 0 }, { 6, 20, 4 }, 1, "Slate")
		k:box({ 1.2, 1.0, 1.1 }, { 0.25, 0.85, 0.1 }, { 25, 40, 15 }, 1, "Slate")
		k:box({ 0.9, 0.8, 0.9 }, { -0.45, 0.75, -0.15 }, { -15, 10, 30 }, 2, "Slate")
		k:box({ 0.7, 0.5, 0.6 }, { 0.75, 0.25, -0.45 }, { 10, 50, -10 }, 2, "Slate")
	elseif v == "pebble" then
		local sizes = { { 1.4, "pietra" }, { 1.0, "pietra_scura" }, { 0.7, "grigio_chiaro" } }
		local y = 0
		for i = 1, 3 do
			local d = sizes[i][1]
			local hh = d * 0.16
			stack(k, (i - 2) * 0.06, y, 0, { { hh, d * 0.8 }, { hh, d }, { hh, d * 0.8 } }, sizes[i][2], "Pebble")
			y = y + hh * 3
		end
		k:at({ 0.9, 0, -0.4 }):cyl(0.16, 0.5, { 0, 0.08, 0 }, nil, "beige", "Pebble")
	elseif v == "crystal" then
		k:box({ 1.4, 0.4, 1.1 }, { 0, 0.2, 0 }, { 0, 15, 0 }, "pietra_scura", "Slate")
		crystal(k, { 0, 0.2, 0 }, { 0, 45, 0 }, 0.5, 0.9, 1, "Glass")
		crystal(k, { 0.35, 0.2, 0.1 }, { 0, 20, -30 }, 0.35, 0.6, 1, "Glass")
		crystal(k, { -0.35, 0.2, -0.1 }, { 15, 60, 30 }, 0.38, 0.55, 1, "Glass")
		crystal(k, { 0.1, 0.2, 0.35 }, { 30, 10, 0 }, 0.3, 0.45, 1, "Glass")
		k:light({ 0, 0.8, 0 }, 1, 8, 1)
	elseif v == "ore" then
		k:box({ 1.6, 1.0, 1.3 }, { 0, 0.45, 0 }, { 6, 20, 4 }, "pietra_scura", "Slate")
		k:box({ 1.1, 0.9, 1.0 }, { 0.2, 0.85, 0.1 }, { 25, 40, 15 }, "pietra_scura", "Slate")
		k:box({ 0.3, 0.25, 0.3 }, { -0.35, 0.65, -0.62 }, { 30, 20, 10 }, 1, "Neon")
		k:box({ 0.25, 0.22, 0.25 }, { 0.3, 0.35, -0.7 }, { 10, 40, 30 }, 1, "Neon")
		k:box({ 0.3, 0.25, 0.25 }, { 0.7, 0.8, -0.2 }, { 40, 10, 20 }, 1, "Neon")
		k:box({ 0.22, 0.2, 0.22 }, { 0.15, 1.3, -0.25 }, { 10, 30, 45 }, 1, "Neon")
		k:box({ 0.25, 0.2, 0.25 }, { -0.75, 0.3, 0.1 }, { 45, 0, 20 }, 1, "Neon")
	elseif v == "meteorite" then
		k:ball(1.3, { 0, 0.7, 0 }, "pietra_scura", "Basalt")
		k:ball(0.9, { 0.4, 0.9, 0.3 }, "nero", "Basalt")
		k:ball(0.8, { -0.4, 0.55, -0.2 }, "nero", "Basalt")
		k:box({ 0.08, 0.5, 0.06 }, { 0.05, 0.7, -0.64 }, { 0, 0, 25 }, "lava", "Neon")
		k:box({ 0.08, 0.4, 0.06 }, { -0.2, 0.55, -0.66 }, { 0, 0, -40 }, "lava", "Neon")
		k:box({ 0.06, 0.4, 0.08 }, { 0.82, 0.9, 0.2 }, { 30, 0, 0 }, "lava", "Neon")
		k:cyl(0.1, 2.0, { 0, 0.05, 0 }, nil, "terra", "Ground")
		k:fire({ 0, 1.3, 0 }, 2.5, "lava")
		k:smoke({ 0, 1.5, 0 }, 1.5)
	elseif v == "brick" then
		k:box({ 1.0, 0.42, 0.5 }, { -0.53, 0.21, 0 }, nil, "mattone", "Brick")
		k:box({ 1.0, 0.42, 0.5 }, { 0.53, 0.21, 0 }, nil, "mattone", "Brick")
		k:box({ 1.0, 0.42, 0.5 }, { 0, 0.65, 0.02 }, { 0, 6, 0 }, "mattone", "Brick")
		for i = -1, 1 do
			k:cyl(0.04, 0.14, { i * 0.3, 0.86, 0.02 }, nil, "rosso_scuro")
		end
	end
end

-- ========================================================================= BOOK
-- libro in piedi: copertina verso -Z, dorso verso -X
local function bookAt(k, w, h, t, color, mat)
	k:box({ w, h, 0.05 }, { 0, h / 2, -t / 2 + 0.025 }, nil, color, mat)
	k:box({ w, h, 0.05 }, { 0, h / 2, t / 2 - 0.025 }, nil, color, mat)
	k:box({ 0.06, h, t }, { -w / 2 + 0.03, h / 2, 0 }, nil, color, mat)
	k:box({ w - 0.08, h - 0.08, t - 0.08 }, { 0.02, h / 2, 0 }, nil, "carta")
end

function R.book(k, p)
	local v = pick(p, { "book", "spellbook", "notebook", "newspaper", "letter" })
	if v == "book" then
		bookAt(k, 0.9, 1.2, 0.32, 1)
		k:box({ 0.6, 0.14, 0.02 }, { 0.03, 0.88, -0.17 }, nil, 3)
		k:box({ 0.4, 0.05, 0.02 }, { 0.03, 0.72, -0.17 }, nil, 3)
		k:box({ 0.02, 0.06, 0.33 }, { -0.455, 1.0, 0 }, nil, 3)
		k:box({ 0.02, 0.06, 0.33 }, { -0.455, 0.2, 0 }, nil, 3)
	elseif v == "spellbook" then
		bookAt(k, 1.0, 1.3, 0.5, 1, "Fabric")
		for sx = -1, 1, 2 do
			for sy = -1, 1, 2 do
				k:box({ 0.18, 0.18, 0.54 }, { sx * 0.42, 0.65 + sy * 0.57, 0 }, nil, "oro", "Metal")
			end
		end
		k:box({ 0.26, 0.2, 0.58 }, { 0.42, 0.65, 0 }, nil, 2, "Fabric")
		k:box({ 0.1, 0.24, 0.62 }, { 0.5, 0.65, 0 }, nil, "oro", "Metal")
		k:cyl(0.04, 0.55, { 0, 0.66, -0.26 }, { 90, 0, 0 }, "oro", "Metal")
		k:ball(0.3, { 0, 0.66, -0.25 }, 3, "Neon")
		k:sparkles({ 0, 0.7, -0.3 }, 3)
	elseif v == "notebook" then
		local w, h, t = 0.85, 1.15, 0.12
		k:box({ w, h, 0.03 }, { 0, h / 2, -t / 2 }, nil, 1)
		k:box({ w, h, 0.03 }, { 0, h / 2, t / 2 }, nil, 1)
		k:box({ w - 0.04, h - 0.06, t - 0.03 }, { 0, h / 2, 0 }, nil, "carta")
		for i = 1, 8 do
			k:cyl(0.04, 0.22, { -w / 2, 0.1 + i * 0.12, 0 }, nil, "argento", "Metal")
		end
		k:box({ 0.45, 0.25, 0.02 }, { 0.05, 0.85, -0.075 }, nil, "bianco")
		k:box({ 0.35, 0.03, 0.02 }, { 0.05, 0.86, -0.088 }, nil, "grigio_scuro")
	elseif v == "newspaper" then
		local s = k:at({ 0, 0, 0 }, { 10, 0, 0 })
		s:box({ 1.0, 1.3, 0.1 }, { 0, 0.65, 0 }, nil, "carta")
		s:box({ 0.86, 0.16, 0.02 }, { 0, 1.1, -0.06 }, nil, "nero")
		s:box({ 0.4, 0.35, 0.02 }, { -0.21, 0.78, -0.06 }, nil, "grigio")
		for i = 0, 4 do
			s:box({ 0.38, 0.04, 0.02 }, { 0.22, 0.92 - i * 0.08, -0.06 }, nil, "grigio_scuro")
			s:box({ 0.84, 0.04, 0.02 }, { 0, 0.48 - i * 0.08, -0.06 }, nil, "grigio_scuro")
		end
		s:box({ 1.0, 0.02, 0.12 }, { 0, 0.65, -0.01 }, nil, "grigio_chiaro")
	elseif v == "letter" then
		local s = k:at({ 0, 0, 0 }, { 8, 0, 0 })
		s:box({ 1.3, 0.85, 0.06 }, { 0, 0.43, 0 }, nil, "carta")
		s:box({ 0.8, 0.05, 0.02 }, { -0.31, 0.6, -0.04 }, { 0, 0, -34 }, "grigio")
		s:box({ 0.8, 0.05, 0.02 }, { 0.31, 0.6, -0.04 }, { 0, 0, 34 }, "grigio")
		s:cyl(0.05, 0.22, { 0, 0.4, -0.05 }, { 90, 0, 0 }, "rosso_scuro")
		s:box({ 0.2, 0.24, 0.02 }, { -0.5, 0.68, 0.04 }, nil, 1)
		s:box({ 0.5, 0.04, 0.02 }, { 0.2, 0.3, 0.04 }, nil, "grigio")
		s:box({ 0.4, 0.04, 0.02 }, { 0.15, 0.2, 0.04 }, nil, "grigio")
	end
end

-- ======================================================================== CHAIR
function R.chair(k, p)
	local v = pick(p, { "chair", "stool", "throne", "office", "wheelchair", "beach" })
	if v == "chair" then
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				k:box({ 0.2, 1.6, 0.2 }, { sx * 0.8, 0.8, sz * 0.8 }, nil, 1, "Wood")
			end
			k:box({ 0.2, 2.0, 0.2 }, { sx * 0.8, 2.7, 0.8 }, nil, 1, "Wood")
		end
		k:box({ 2, 0.2, 2 }, { 0, 1.7, 0 }, nil, 1, "Wood")
		k:box({ 1.8, 0.2, 1.8 }, { 0, 1.85, 0 }, nil, 2, "Fabric")
		k:box({ 1.9, 0.4, 0.16 }, { 0, 3.5, 0.8 }, nil, 1, "Wood")
		for i = -1, 1 do
			k:box({ 0.18, 1.3, 0.1 }, { i * 0.42, 2.6, 0.8 }, nil, 1, "Wood")
		end
		k:box({ 1.6, 0.12, 0.12 }, { 0, 0.5, 0.8 }, nil, 1, "Wood")
		k:box({ 1.6, 0.12, 0.12 }, { 0, 0.5, -0.8 }, nil, 1, "Wood")
	elseif v == "stool" then
		k:cyl(0.22, 1.4, { 0, 2.55, 0 }, nil, 1, "Wood")
		k:cyl(0.14, 1.3, { 0, 2.72, 0 }, nil, 2, "Fabric")
		for i = 0, 3 do
			k:at({ 0, 0, 0 }, { 0, 45 + i * 90, 0 }):box({ 0.16, 2.5, 0.16 }, { 0, 1.22, -0.6 }, { -10, 0, 0 }, 3, "Metal")
		end
		ring(k, 8, 0.66, 0.9, 0.08, 0.08, 3, "Metal")
	elseif v == "throne" then
		k:box({ 3.6, 0.4, 3.2 }, { 0, 0.2, 0 }, nil, 2, "Fabric")
		k:box({ 2.6, 1.2, 2.2 }, { 0, 1.0, 0.2 }, nil, 1, "Metal")
		k:box({ 2.2, 0.3, 1.9 }, { 0, 1.75, 0.1 }, nil, 2, "Fabric")
		for sx = -1, 1, 2 do
			k:box({ 0.4, 1.0, 2.2 }, { sx * 1.3, 2.0, 0.2 }, nil, 1, "Metal")
			k:ball(0.55, { sx * 1.3, 2.55, -0.9 }, 3, "Metal")
			k:box({ 0.5, 4.2, 0.5 }, { sx * 1.3, 2.9, 1.2 }, nil, 1, "Metal")
			k:ball(0.6, { sx * 1.3, 5.2, 1.2 }, 3, "Metal")
		end
		k:box({ 2.2, 3.6, 0.4 }, { 0, 3.4, 1.25 }, nil, 1, "Metal")
		k:box({ 1.7, 2.8, 0.15 }, { 0, 3.2, 1.0 }, nil, 2, "Fabric")
		k:wedge({ 2.2, 0.9, 0.2 }, { 0, 5.65, 1.35 }, { 0, 180, 0 }, 1, "Metal")
		pyramid(k, { 0, 5.2, 1.25 }, 0.4, 1.2, 1, "Metal")
		k:ball(0.4, { 0, 4.8, 0.95 }, 3, "Neon")
	elseif v == "office" then
		for i = 0, 4 do
			local a = k:at({ 0, 0, 0 }, { 0, i * 72, 0 })
			a:box({ 0.2, 0.16, 1.1 }, { 0, 0.32, -0.55 }, nil, "grigio_scuro", "Metal")
			a:ball(0.28, { 0, 0.14, -1.05 }, "nero")
		end
		k:cyl(1.2, 0.2, { 0, 0.95, 0 }, nil, "argento", "Metal")
		k:box({ 1.9, 0.4, 1.9 }, { 0, 1.7, 0 }, nil, 1, "Fabric")
		k:box({ 0.3, 1.0, 0.2 }, { 0, 2.0, 1.0 }, nil, "grigio_scuro", "Metal")
		k:box({ 1.8, 2.0, 0.35 }, { 0, 2.95, 1.05 }, { -8, 0, 0 }, 1, "Fabric")
		k:box({ 1.4, 0.5, 0.36 }, { 0, 3.9, 1.18 }, { -8, 0, 0 }, 1, "Fabric")
		for sx = -1, 1, 2 do
			k:box({ 0.12, 0.7, 0.12 }, { sx * 1.0, 2.2, 0.1 }, nil, "grigio_scuro", "Metal")
			k:box({ 0.3, 0.12, 1.0 }, { sx * 1.0, 2.55, 0.1 }, nil, "nero")
		end
	elseif v == "wheelchair" then
		for sx = -1, 1, 2 do
			k:cyl(0.14, 2.4, { sx * 1.15, 1.2, 0.3 }, { 0, 0, 90 }, "gomma")
			k:cyl(0.16, 2.0, { sx * 1.15, 1.2, 0.3 }, { 0, 0, 90 }, "argento", "Metal", 0.3)
			k:cyl(0.24, 0.3, { sx * 1.15, 1.2, 0.3 }, { 0, 0, 90 }, "argento", "Metal")
			k:cyl(0.1, 0.5, { sx * 0.8, 0.25, -1.0 }, { 0, 0, 90 }, "gomma")
			k:box({ 0.1, 1.3, 0.1 }, { sx * 0.8, 0.95, -1.0 }, nil, "argento", "Metal")
			k:box({ 0.1, 0.1, 2.0 }, { sx * 0.95, 1.55, 0 }, nil, "argento", "Metal")
			k:box({ 0.1, 1.9, 0.1 }, { sx * 0.95, 2.3, 0.95 }, nil, "argento", "Metal")
			k:cyl(0.4, 0.14, { sx * 0.95, 3.2, 1.15 }, { 90, 0, 0 }, "nero")
			k:box({ 0.6, 0.06, 0.4 }, { sx * 0.4, 0.4, -1.3 }, nil, "grigio_scuro", "Metal")
		end
		k:box({ 1.8, 0.15, 1.8 }, { 0, 1.65, 0 }, nil, 1, "Fabric")
		k:box({ 1.8, 1.4, 0.1 }, { 0, 2.5, 0.95 }, nil, 1, "Fabric")
	elseif v == "beach" then
		-- telaio in legno e tela a righe inclinata all'indietro
		local back = k:at({ 0, 0.55, -0.6 }, { -48, 0, 0 })
		local cols = { 1, "bianco", 1, "bianco", 1 }
		for i = 1, 5 do
			back:box({ 0.36, 0.06, 2.8 }, { (i - 3) * 0.36, 0, 1.4 }, nil, cols[i], "Fabric")
		end
		for sx = -1, 1, 2 do
			back:box({ 0.12, 0.14, 3.0 }, { sx * 0.98, 0.04, 1.4 }, nil, "legno_chiaro", "Wood")
			k:box({ 0.12, 1.3, 0.12 }, { sx * 1.06, 0.6, -0.6 }, { 15, 0, 0 }, "legno_chiaro", "Wood")
			k:box({ 0.12, 2.0, 0.12 }, { sx * 1.12, 0.95, 0.75 }, { -28, 0, 0 }, "legno_chiaro", "Wood")
			k:box({ 0.14, 0.1, 1.6 }, { sx * 1.12, 1.45, 0 }, nil, "legno_chiaro", "Wood")
		end
		k:box({ 2.3, 0.12, 0.12 }, { 0, 0.15, 1.2 }, nil, "legno_chiaro", "Wood")
	end
end

-- ======================================================================== TABLE
function R.table(k, p)
	local v = pick(p, { "table", "desk", "coffee", "picnic", "pool" })
	if v == "table" then
		k:box({ 5, 0.25, 3 }, { 0, 2.75, 0 }, nil, 1, "Wood")
		k:box({ 4.6, 0.3, 2.6 }, { 0, 2.5, 0 }, nil, 2, "Wood")
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				k:box({ 0.3, 2.5, 0.3 }, { sx * 2.15, 1.25, sz * 1.15 }, nil, 2, "Wood")
			end
		end
	elseif v == "desk" then
		k:box({ 5, 0.2, 2.4 }, { 0, 2.7, 0 }, nil, 1, "Wood")
		k:box({ 1.6, 2.6, 2.2 }, { -1.6, 1.3, 0 }, nil, 2, "Wood")
		for i = 0, 2 do
			k:box({ 1.4, 0.7, 0.06 }, { -1.6, 0.5 + i * 0.82, -1.12 }, nil, 1, "Wood")
			k:box({ 0.5, 0.1, 0.1 }, { -1.6, 0.6 + i * 0.82, -1.18 }, nil, "argento", "Metal")
		end
		k:box({ 0.2, 2.6, 2.2 }, { 2.3, 1.3, 0 }, nil, 2, "Wood")
		k:box({ 3.2, 1.2, 0.1 }, { 0.7, 2.0, 1.05 }, nil, 2, "Wood")
		k:box({ 1.3, 0.12, 2.0 }, { 1.4, 2.5, 0 }, nil, 1, "Wood")
		k:cyl(0.5, 0.3, { 1.6, 3.05, 0.6 }, nil, 3)
		k:box({ 0.06, 0.6, 0.06 }, { 1.55, 3.2, 0.6 }, { 0, 0, 10 }, "giallo")
	elseif v == "coffee" then
		k:cyl(0.16, 3.4, { 0, 1.3, 0 }, nil, 1, "Wood")
		k:cyl(0.1, 2.6, { 0, 0.45, 0 }, nil, 2, "Wood")
		for i = 0, 3 do
			k:at({ 0, 0, 0 }, { 0, 45 + i * 90, 0 }):box({ 0.2, 1.25, 0.2 }, { 0, 0.62, -1.25 }, nil, 2, "Wood")
		end
		k:cyl(0.35, 0.35, { 0.6, 1.55, -0.3 }, nil, "bianco")
		k:box({ 0.8, 0.15, 0.6 }, { -0.5, 1.45, 0.3 }, { 0, 20, 0 }, 3)
	elseif v == "picnic" then
		for i = -2, 1 do
			k:box({ 6, 0.15, 0.5 }, { 0, 2.6, (i + 0.5) * 0.56 }, nil, 1, "Wood")
		end
		for sz = -1, 1, 2 do
			k:box({ 6, 0.15, 0.4 }, { 0, 1.5, sz * 1.9 }, nil, 1, "Wood")
			k:box({ 6, 0.15, 0.4 }, { 0, 1.5, sz * 1.48 }, nil, 1, "Wood")
		end
		for sx = -1, 1, 2 do
			k:box({ 0.2, 3.0, 0.25 }, { sx * 2.4, 1.3, -0.75 }, { -30, 0, 0 }, 2, "Wood")
			k:box({ 0.2, 3.0, 0.25 }, { sx * 2.4, 1.3, 0.75 }, { 30, 0, 0 }, 2, "Wood")
			k:box({ 0.2, 0.2, 4.4 }, { sx * 2.4, 1.35, 0 }, nil, 2, "Wood")
			k:box({ 0.2, 0.2, 1.8 }, { sx * 2.4, 2.45, 0 }, nil, 2, "Wood")
		end
	elseif v == "pool" then
		k:box({ 7, 0.7, 3.8 }, { 0, 2.25, 0 }, nil, 2, "Wood")
		k:box({ 6.4, 0.1, 3.2 }, { 0, 2.62, 0 }, nil, "verde", "Fabric")
		k:box({ 7, 0.2, 0.3 }, { 0, 2.7, -1.75 }, nil, 2, "Wood")
		k:box({ 7, 0.2, 0.3 }, { 0, 2.7, 1.75 }, nil, 2, "Wood")
		k:box({ 0.3, 0.2, 3.8 }, { -3.35, 2.7, 0 }, nil, 2, "Wood")
		k:box({ 0.3, 0.2, 3.8 }, { 3.35, 2.7, 0 }, nil, 2, "Wood")
		for ix = -1, 1 do
			for sz = -1, 1, 2 do
				k:cyl(0.06, 0.4, { ix * 3.15, 2.81, sz * 1.55 }, nil, "nero")
			end
		end
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				k:cyl(1.9, 0.5, { sx * 3.0, 0.95, sz * 1.4 }, nil, 2, "Wood")
			end
		end
		k:ball(0.25, { 1.6, 2.8, 0.2 }, "bianco")
		k:ball(0.25, { -1.3, 2.8, 0 }, "rosso")
		k:ball(0.25, { -1.55, 2.8, 0.15 }, "giallo")
		k:ball(0.25, { -1.55, 2.8, -0.15 }, "blu")
		k:ball(0.25, { -1.8, 2.8, 0 }, "nero")
		k:cyl(4.5, 0.08, { 1.0, 2.9, -0.9 }, { 0, 20, 88 }, "legno_chiaro", "Wood")
	end
end

-- ========================================================================== BED
-- fianco dritto da (x1, z1) a (x2, z2) visto dall'alto, spesso t verso l'interno (verso x = 0)
local function sidePanel(k, x1, z1, x2, z2, t, h, y, color, mat)
	local dx, dz = x2 - x1, z2 - z1
	local len = math.sqrt(dx * dx + dz * dz)
	local a = math.atan2(dx, dz)
	local nx, nz = math.cos(a), -math.sin(a)
	if nx * (x1 + x2) > 0 then
		nx, nz = -nx, -nz
	end
	k:box({ t, h, len + 0.1 }, { (x1 + x2) / 2 + nx * t / 2, y, (z1 + z2) / 2 + nz * t / 2 }, { 0, math.deg(a), 0 }, color, mat)
end

function R.bed(k, p)
	local v = pick(p, { "bed", "bunk", "crib", "coffin", "hammock" })
	if v == "bed" then
		k:box({ 3.4, 0.6, 6.4 }, { 0, 0.55, 0 }, nil, 2, "Wood")
		k:box({ 3.2, 0.6, 6.2 }, { 0, 1.15, 0 }, nil, "bianco", "Fabric")
		k:box({ 3.3, 0.2, 4.2 }, { 0, 1.5, -1.0 }, nil, 1, "Fabric")
		k:box({ 3.36, 0.55, 4.2 }, { 0, 1.2, -1.0 }, nil, 1, "Fabric")
		k:box({ 3.3, 0.22, 0.6 }, { 0, 1.55, 1.3 }, nil, "bianco", "Fabric")
		k:box({ 2.6, 0.4, 1.0 }, { 0, 1.62, 2.4 }, nil, "bianco", "Fabric")
		k:box({ 3.6, 2.8, 0.3 }, { 0, 1.4, 3.3 }, nil, 2, "Wood")
		k:box({ 3.6, 1.5, 0.3 }, { 0, 0.75, -3.3 }, nil, 2, "Wood")
		k:box({ 3.8, 0.2, 0.4 }, { 0, 2.85, 3.3 }, nil, 3, "Wood")
	elseif v == "bunk" then
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				k:box({ 0.3, 5.2, 0.3 }, { sx * 1.6, 2.6, sz * 3.1 }, nil, 2, "Wood")
			end
		end
		for i = 0, 1 do
			local y = 0.7 + i * 2.6
			k:box({ 3.2, 0.3, 6.2 }, { 0, y, 0 }, nil, 2, "Wood")
			k:box({ 3.0, 0.45, 6.0 }, { 0, y + 0.35, 0 }, nil, "bianco", "Fabric")
			k:box({ 3.05, 0.15, 4.0 }, { 0, y + 0.62, -1.0 }, nil, 1, "Fabric")
			k:box({ 2.2, 0.3, 0.9 }, { 0, y + 0.7, 2.4 }, nil, "bianco", "Fabric")
		end
		k:box({ 0.15, 0.6, 4.0 }, { 1.6, 4.4, 0.6 }, nil, 2, "Wood")
		k:box({ 0.15, 0.6, 4.0 }, { -1.6, 4.4, 0.6 }, nil, 2, "Wood")
		k:box({ 3.2, 0.6, 0.15 }, { 0, 4.4, 3.1 }, nil, 2, "Wood")
		-- scaletta ai piedi
		for i = 1, 4 do
			k:box({ 1.0, 0.12, 0.12 }, { 0.9, 0.6 + i * 0.85, -3.35 }, nil, 3, "Wood")
		end
		k:box({ 0.12, 4.4, 0.12 }, { 0.35, 2.2, -3.35 }, nil, 3, "Wood")
		k:box({ 0.12, 4.4, 0.12 }, { 1.45, 2.2, -3.35 }, nil, 3, "Wood")
	elseif v == "crib" then
		local w, l = 2.4, 4.0
		k:box({ w, 0.2, l }, { 0, 1.0, 0 }, nil, 1, "Wood")
		k:box({ w - 0.2, 0.35, l - 0.2 }, { 0, 1.25, 0 }, nil, "bianco", "Fabric")
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				k:box({ 0.2, 2.8, 0.2 }, { sx * w / 2, 1.4, sz * l / 2 }, nil, 1, "Wood")
			end
			k:box({ 0.14, 0.14, l }, { sx * w / 2, 2.75, 0 }, nil, 1, "Wood")
			k:box({ w, 0.14, 0.14 }, { 0, 2.75, sx * l / 2 }, nil, 1, "Wood")
			for i = -2, 2 do
				k:cyl(1.6, 0.08, { sx * w / 2, 1.95, i * 0.65 }, nil, 1, "Wood")
			end
			for i = -1, 1 do
				k:cyl(1.6, 0.08, { i * 0.55, 1.95, sx * l / 2 }, nil, 1, "Wood")
			end
		end
		k:box({ 0.1, 1.4, 0.1 }, { 1.2, 3.4, 1.9 }, nil, 3)
		k:box({ 1.0, 0.08, 0.08 }, { 0.75, 4.1, 1.9 }, nil, 3)
		k:ball(0.3, { 0.4, 3.7, 1.9 }, 2)
		k:ball(0.3, { 0.8, 3.75, 1.9 }, "giallo")
	elseif v == "coffin" then
		local y, hh = 0.55, 1.1
		-- vista dall'alto: testa larga 1.5 (z = 3), spalle 2.0 (z = 1.6), piedi 1.2 (z = -3)
		k:box({ 1.5, hh, 1.4 }, { 0, y, 2.3 }, nil, 1, "Wood")
		k:box({ 1.2, hh, 4.6 }, { 0, y, -0.7 }, nil, 1, "Wood")
		for sx = -1, 1, 2 do
			sidePanel(k, sx * 0.75, 3.0, sx * 1.0, 1.6, 0.4, hh, y, 1, "Wood")
			sidePanel(k, sx * 1.0, 1.6, sx * 0.6, -3.0, 0.45, hh, y, 1, "Wood")
		end
		k:box({ 1.3, 0.12, 4.4 }, { 0, hh + 0.06, -0.4 }, nil, 2, "Wood")
		k:box({ 1.3, 0.12, 1.2 }, { 0, hh + 0.06, 2.3 }, nil, 2, "Wood")
		k:box({ 0.24, 0.06, 2.4 }, { 0, hh + 0.15, 0.2 }, nil, 3, "Metal")
		k:box({ 1.1, 0.06, 0.24 }, { 0, hh + 0.15, 0.8 }, nil, 3, "Metal")
	elseif v == "hammock" then
		for sz = -1, 1, 2 do
			k:cyl(3.6, 0.35, { 0, 1.8, sz * 3.4 }, nil, "legno", "Wood")
			k:box({ 1.6, 0.25, 0.4 }, { 0, 0.12, sz * 3.4 }, nil, "legno", "Wood")
			k:box({ 0.06, 0.06, 1.0 }, { 0.5, 2.6, sz * 2.95 }, { sz * 40, 0, 0 }, "beige")
			k:box({ 0.06, 0.06, 1.0 }, { -0.5, 2.6, sz * 2.95 }, { sz * 40, 0, 0 }, "beige")
		end
		local cols = { 1, 3, 1, 3, 1 }
		for i = 1, 5 do
			local x = (i - 3) * 0.32
			k:box({ 0.32, 0.08, 2.0 }, { x, 1.4, 0 }, nil, cols[i], "Fabric")
			k:box({ 0.32, 0.08, 1.7 }, { x, 1.75, 1.65 }, { -25, 0, 0 }, cols[i], "Fabric")
			k:box({ 0.32, 0.08, 1.7 }, { x, 1.75, -1.65 }, { 25, 0, 0 }, cols[i], "Fabric")
		end
		k:box({ 1.6, 0.1, 0.1 }, { 0, 2.15, 2.45 }, nil, "legno_chiaro", "Wood")
		k:box({ 1.6, 0.1, 0.1 }, { 0, 2.15, -2.45 }, nil, "legno_chiaro", "Wood")
	end
end

-- ========================================================================= SOFA
function R.sofa(k, p)
	k:box({ 6, 0.9, 2.6 }, { 0, 0.65, 0 }, nil, 1, "Fabric")
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			k:cyl(0.2, 0.25, { sx * 2.8, 0.1, sz * 1.1 }, nil, "legno_scuro", "Wood")
		end
		k:box({ 0.6, 1.6, 2.6 }, { sx * 3.0, 1.2, 0 }, nil, 1, "Fabric")
		k:box({ 0.7, 0.2, 2.6 }, { sx * 3.0, 2.0, 0 }, nil, 2, "Fabric")
	end
	for i = -1, 1 do
		k:box({ 1.75, 0.45, 2.0 }, { i * 1.8, 1.32, -0.25 }, nil, 1, "Fabric")
		k:box({ 1.75, 1.2, 0.45 }, { i * 1.8, 2.05, 0.75 }, { -8, 0, 0 }, 2, "Fabric")
	end
	k:box({ 6, 1.8, 0.5 }, { 0, 2.0, 1.1 }, nil, 1, "Fabric")
	k:box({ 0.9, 0.9, 0.3 }, { -2.2, 1.9, 0.35 }, { -10, 0, 15 }, 3, "Fabric")
	k:box({ 0.9, 0.9, 0.3 }, { 2.2, 1.9, 0.35 }, { -10, 0, -15 }, 3, "Fabric")
end

-- ====================================================================== CABINET
function R.cabinet(k, p)
	local v = pick(p, { "wardrobe", "bookshelf", "fridge", "vending", "arcade", "locker", "oven", "washer", "dishwasher", "jukebox", "claw", "slot", "atm", "shelf_store" })
	if v == "wardrobe" then
		k:box({ 4, 6.0, 2 }, { 0, 3.3, 0 }, nil, 1, "Wood")
		k:box({ 4.3, 0.3, 2.2 }, { 0, 6.4, 0 }, nil, 2, "Wood")
		k:box({ 4.1, 0.25, 2.1 }, { 0, 0.42, 0 }, nil, 2, "Wood")
		for sx = -1, 1, 2 do
			k:box({ 0.3, 0.3, 0.3 }, { sx * 1.8, 0.15, -0.8 }, nil, 2, "Wood")
			k:box({ 0.3, 0.3, 0.3 }, { sx * 1.8, 0.15, 0.8 }, nil, 2, "Wood")
			k:box({ 1.92, 5.6, 0.06 }, { sx * 0.99, 3.4, -1.02 }, nil, 1, "Wood")
			k:box({ 1.4, 2.2, 0.06 }, { sx * 0.99, 4.6, -1.06 }, nil, 2, "Wood")
			k:box({ 1.4, 2.2, 0.06 }, { sx * 0.99, 2.0, -1.06 }, nil, 2, "Wood")
			k:cyl(0.7, 0.12, { sx * 0.2, 3.4, -1.12 }, nil, 3, "Metal")
		end
	elseif v == "bookshelf" then
		k:box({ 0.2, 6, 1.4 }, { -1.9, 3, 0 }, nil, 1, "Wood")
		k:box({ 0.2, 6, 1.4 }, { 1.9, 3, 0 }, nil, 1, "Wood")
		k:box({ 4, 0.2, 1.4 }, { 0, 5.9, 0 }, nil, 1, "Wood")
		k:box({ 4, 0.3, 1.4 }, { 0, 0.15, 0 }, nil, 1, "Wood")
		k:box({ 3.8, 5.8, 0.1 }, { 0, 3, 0.65 }, nil, 2, "Wood")
		local cols = { "rosso", "blu", "verde", "giallo", "bordeaux", "blu_scuro", 3, "arancione", "viola", "verde_scuro", "marrone", "azzurro" }
		for sh = 0, 3 do
			local y0 = 0.3 + sh * 1.4
			if sh > 0 then
				k:box({ 3.6, 0.12, 1.3 }, { 0, y0 - 0.06, 0 }, nil, 1, "Wood")
			end
			local x = -1.75
			for b = 1, 3 do
				local c = cols[sh * 3 + b]
				local w = 0.35 + ((sh + b) % 3) * 0.2
				local h = 0.85 + ((sh * 2 + b) % 3) * 0.12
				k:box({ w, h, 1.0 }, { x + w / 2, y0 + h / 2, 0 }, nil, c)
				x = x + w + 0.05
			end
			if sh % 2 == 0 then
				k:box({ 0.25, 0.9, 1.0 }, { 1.5, y0 + 0.43, 0 }, { 0, 0, 18 }, cols[(sh + 5) % 12 + 1])
			end
		end
	elseif v == "fridge" then
		k:box({ 3, 6, 2.6 }, { 0, 3.05, 0 }, nil, 1)
		k:box({ 2.9, 1.9, 0.12 }, { 0, 5.05, -1.36 }, nil, 1)
		k:box({ 2.9, 3.85, 0.12 }, { 0, 2.03, -1.36 }, nil, 1)
		k:box({ 3.02, 0.06, 2.62 }, { 0, 4.07, 0 }, nil, "grigio_scuro")
		k:cyl(1.2, 0.14, { 1.1, 4.4, -1.55 }, nil, "argento", "Metal")
		k:cyl(2.2, 0.14, { 1.1, 2.7, -1.55 }, nil, "argento", "Metal")
		k:box({ 0.06, 0.06, 0.2 }, { 1.1, 3.75, -1.47 }, nil, "argento", "Metal")
		k:box({ 0.06, 0.06, 0.2 }, { 1.1, 1.65, -1.47 }, nil, "argento", "Metal")
		k:box({ 0.7, 0.9, 0.06 }, { -0.6, 3.1, -1.43 }, nil, "grigio_scuro")
		k:box({ 0.5, 0.15, 0.04 }, { -0.6, 3.4, -1.47 }, nil, "ciano", "Neon")
		k:box({ 2.6, 0.25, 0.06 }, { 0, 0.15, -1.32 }, nil, "nero")
		k:box({ 0.3, 0.3, 0.04 }, { -0.9, 2.2, -1.43 }, { 0, 0, 12 }, "giallo")
		k:box({ 0.25, 0.25, 0.04 }, { -0.3, 1.8, -1.43 }, { 0, 0, -8 }, "verde")
	elseif v == "vending" then
		k:box({ 3.2, 6.2, 2.4 }, { 0, 3.1, 0 }, nil, 1)
		k:box({ 2.1, 4.4, 0.06 }, { 0.45, 3.6, -1.21 }, nil, "vetro", "Glass")
		k:box({ 2.1, 4.4, 0.1 }, { 0.45, 3.6, -0.6 }, nil, "grigio_scuro")
		local pc = { "rosso", "blu", "giallo", "verde", "arancione", "viola" }
		for r = 0, 3 do
			k:box({ 2.0, 0.06, 0.6 }, { 0.45, 1.75 + r * 1.05, -0.9 }, nil, "argento", "Metal")
			for c = 0, 2 do
				k:box({ 0.45, 0.6, 0.4 }, { -0.25 + c * 0.7, 2.1 + r * 1.05, -0.9 }, nil, pc[(r + c) % 6 + 1])
			end
		end
		k:box({ 0.7, 1.6, 0.06 }, { -1.12, 3.9, -1.22 }, nil, "grigio_scuro")
		for i = 0, 2 do
			k:box({ 0.45, 0.14, 0.06 }, { -1.12, 3.5 + i * 0.25, -1.25 }, nil, "ciano", "Neon")
		end
		k:box({ 0.1, 0.35, 0.06 }, { -1.12, 4.4, -1.26 }, nil, "nero")
		k:box({ 2.1, 0.6, 0.1 }, { 0.45, 0.8, -1.2 }, nil, "nero")
		k:box({ 3.2, 0.6, 0.15 }, { 0, 5.85, -1.2 }, nil, 3, "Neon")
	elseif v == "arcade" then
		k:box({ 2.2, 2.7, 2.0 }, { 0, 1.35, 0.2 }, nil, 1)
		k:box({ 2.2, 3.2, 1.3 }, { 0, 4.3, 0.55 }, nil, 1)
		k:wedge({ 2.2, 0.5, 1.0 }, { 0, 2.95, -0.5 }, { 0, 180, 0 }, 2)
		k:box({ 2.2, 0.3, 1.0 }, { 0, 2.55, -0.5 }, nil, 2)
		k:box({ 1.8, 1.5, 0.1 }, { 0, 4.0, -0.15 }, { -12, 0, 0 }, "azzurro", "Neon")
		k:box({ 2.2, 0.8, 1.7 }, { 0, 6.2, 0.3 }, nil, 1)
		k:box({ 2.0, 0.6, 0.08 }, { 0, 6.2, -0.56 }, nil, 3, "Neon")
		for sx = -1, 1, 2 do
			k:box({ 0.08, 6.5, 2.1 }, { sx * 1.13, 3.3, 0.15 }, nil, 2)
		end
		k:cyl(0.35, 0.08, { -0.5, 3.15, -0.55 }, nil, "nero")
		k:ball(0.2, { -0.5, 3.35, -0.55 }, "rosso")
		local bc = { "rosso", "blu", "giallo", "verde" }
		for i = 1, 4 do
			k:cyl(0.06, 0.16, { 0.05 + i * 0.22, 3.0 + (i % 2) * 0.03, -0.5 }, { -25, 0, 0 }, bc[i])
		end
		k:box({ 0.6, 0.8, 0.06 }, { 0, 1.0, -0.82 }, nil, "grigio_scuro")
		k:box({ 0.1, 0.25, 0.06 }, { 0, 1.1, -0.86 }, nil, "arancione", "Neon")
	elseif v == "claw" then
		-- macchina dei peluche: mobile sotto, vetrina con i peluche, gru con l'artiglio appesa, insegna sopra
		k:box({ 3, 2.4, 3 }, { 0, 1.2, 0 }, nil, 1)
		k:box({ 3, 0.3, 0.7 }, { 0, 2.25, -1.85 }, nil, 2)
		k:cyl(0.4, 0.08, { -0.7, 2.6, -1.9 }, nil, "nero")
		k:ball(0.26, { -0.7, 2.82, -1.9 }, "rosso")
		k:cyl(0.12, 0.3, { 0.2, 2.44, -1.9 }, nil, 3, "Neon")
		k:box({ 0.95, 0.9, 0.06 }, { 0.8, 1.15, -1.52 }, nil, 2)
		k:box({ 0.75, 0.7, 0.06 }, { 0.8, 1.15, -1.54 }, nil, "nero")
		k:box({ 0.5, 0.25, 0.04 }, { -0.7, 1.55, -1.52 }, nil, "grigio_scuro")
		k:box({ 2.8, 3.0, 2.8 }, { 0, 3.9, 0 }, nil, "vetro", "Glass", 0.75)
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				k:box({ 0.2, 3.0, 0.2 }, { sx * 1.4, 3.9, sz * 1.4 }, nil, 2)
			end
		end
		k:box({ 3.0, 0.9, 3.0 }, { 0, 5.85, 0 }, nil, 1)
		k:box({ 2.6, 0.6, 0.06 }, { 0, 5.85, -1.52 }, nil, 3, "Neon")
		local toys = { { -0.8, 2.75, 0.5, "rosa" }, { -0.2, 2.7, 0.8, "azzurro" }, { 0.6, 2.75, 0.4, "giallo" }, { -0.6, 2.7, -0.4, "verde_chiaro" }, { 0.2, 2.75, -0.2, "lilla" }, { -0.1, 3.2, 0.3, "arancione" }, { 0.85, 2.7, -0.6, "rosso" } }
		for i = 1, #toys do
			k:ball(0.75, { toys[i][1], toys[i][2], toys[i][3] }, toys[i][4], "Fabric")
		end
		k:box({ 2.6, 0.12, 0.12 }, { 0, 5.3, 0.2 }, nil, "grigio_scuro", "Metal")
		k:box({ 0.35, 0.22, 0.35 }, { -0.3, 5.2, 0.2 }, nil, "grigio_scuro", "Metal")
		k:cyl(0.95, 0.04, { -0.3, 4.62, 0.2 }, nil, "argento", "Metal")
		k:cyl(0.2, 0.36, { -0.3, 4.1, 0.2 }, nil, "argento", "Metal")
		for i = 0, 2 do
			local c = k:at({ -0.3, 4.0, 0.2 }, { 0, i * 120, 0 })
			c:box({ 0.08, 0.45, 0.08 }, { 0, -0.18, -0.2 }, { -35, 0, 0 }, "argento", "Metal")
			c:box({ 0.08, 0.3, 0.08 }, { 0, -0.48, -0.25 }, { 25, 0, 0 }, "argento", "Metal")
		end
	elseif v == "slot" then
		-- slot machine: mobile con la cima tonda, finestra con tre rulli e i 7, leva col pomello rosso, vassoio delle monete
		k:box({ 2.6, 0.3, 2.0 }, { 0, 0.15, 0 }, nil, 2)
		k:box({ 2.4, 3.0, 1.8 }, { 0, 1.8, 0 }, nil, 1)
		k:cyl(1.8, 2.4, { 0, 3.3, 0 }, { 90, 0, 0 }, 1)
		k:box({ 2.0, 0.55, 0.06 }, { 0, 3.65, -0.92 }, nil, 3, "Neon")
		k:box({ 2.1, 1.15, 0.06 }, { 0, 2.45, -0.91 }, nil, "nero")
		for i = -1, 1 do
			local x = i * 0.64
			k:cyl(0.56, 0.95, { x, 2.45, -0.62 }, { 0, 0, 90 }, "bianco")
			k:box({ 0.32, 0.08, 0.04 }, { x, 2.66, -1.1 }, nil, "rosso")
			k:box({ 0.08, 0.45, 0.04 }, { x + 0.04, 2.42, -1.1 }, { 0, 0, -22 }, "rosso")
		end
		k:box({ 2.4, 0.18, 0.5 }, { 0, 1.65, -1.1 }, nil, 2)
		for i = -1, 1 do
			k:cyl(0.08, 0.26, { i * 0.6, 1.78, -1.1 }, nil, 3, "Neon")
		end
		k:box({ 0.12, 0.3, 0.06 }, { 0.8, 2.0, -0.92 }, nil, "nero")
		k:box({ 1.6, 0.3, 0.55 }, { 0, 0.7, -1.1 }, nil, 3, "Metal")
		k:box({ 1.4, 0.06, 0.4 }, { 0, 0.86, -1.1 }, nil, "nero")
		k:ball(0.22, { -0.3, 0.9, -1.15 }, "oro", "Metal")
		k:box({ 0.3, 0.5, 0.5 }, { 1.35, 2.2, 0 }, nil, 2, "Metal")
		k:cyl(1.5, 0.12, { 1.5, 2.95, 0 }, { 0, 0, -6 }, "argento", "Metal")
		k:ball(0.42, { 1.58, 3.72, 0 }, "rosso")
	elseif v == "atm" then
		-- bancomat: colonnina con insegna, tettuccio sullo schermo, tastierino inclinato, fessura della carta e dei soldi
		k:box({ 2.6, 0.3, 1.8 }, { 0, 0.15, 0 }, nil, 2)
		k:box({ 2.4, 4.4, 1.6 }, { 0, 2.5, 0 }, nil, 1)
		k:box({ 2.4, 0.55, 0.08 }, { 0, 4.35, -0.82 }, nil, 3, "Neon")
		k:box({ 2.0, 0.12, 0.55 }, { 0, 3.78, -1.05 }, nil, 2)
		k:box({ 1.6, 1.1, 0.08 }, { 0, 3.1, -0.83 }, nil, "nero")
		k:box({ 1.4, 0.9, 0.04 }, { 0, 3.1, -0.88 }, nil, "neon_blu", "Neon")
		local kp = k:at({ -0.25, 2.3, -1.05 }, { 25, 0, 0 })
		kp:box({ 1.3, 0.12, 0.6 }, { 0.25, 0, 0 }, nil, 2)
		local cc = { "verde", "giallo", "rosso" }
		for r = 0, 2 do
			for c = 0, 3 do
				local col = "grigio_chiaro"
				if c == 3 then
					col = cc[r + 1]
				end
				kp:box({ 0.18, 0.06, 0.12 }, { -0.15 + c * 0.25, 0.08, -0.17 + r * 0.17 }, nil, col)
			end
		end
		k:box({ 0.5, 0.18, 0.04 }, { 0.75, 2.75, -0.82 }, nil, "neon_verde", "Neon")
		k:box({ 0.4, 0.06, 0.06 }, { 0.75, 2.75, -0.85 }, nil, "nero")
		k:box({ 1.2, 0.14, 0.06 }, { 0, 1.75, -0.83 }, nil, "nero")
		k:box({ 1.4, 0.3, 0.04 }, { 0, 1.75, -0.81 }, nil, 2, "Metal")
		k:box({ 0.3, 0.05, 0.06 }, { 0.75, 2.05, -0.83 }, nil, "nero")
	elseif v == "shelf_store" then
		-- scaffale del supermercato: fondo, quattro ripiani con i prezzi davanti, scatole, lattine e bottiglie
		k:box({ 4.4, 0.4, 1.6 }, { 0, 0.2, 0 }, nil, 2)
		k:box({ 4.4, 4.6, 0.12 }, { 0, 2.5, 0.74 }, nil, 2)
		k:box({ 0.12, 4.6, 1.6 }, { -2.2, 2.5, 0 }, nil, 2)
		k:box({ 0.12, 4.6, 1.6 }, { 2.2, 2.5, 0 }, nil, 2)
		k:box({ 4.5, 0.55, 0.1 }, { 0, 5.05, 0.65 }, nil, 3)
		local ys = { 0.4, 1.5, 2.6, 3.7 }
		for i = 1, #ys do
			if i > 1 then
				k:box({ 4.28, 0.08, 1.4 }, { 0, ys[i] - 0.04, -0.05 }, nil, 1, "Metal")
			end
			k:box({ 4.28, 0.16, 0.04 }, { 0, ys[i] - 0.06, -0.78 }, nil, 3)
		end
		local bc = { "rosso", "giallo", "blu", "verde" }
		for i = 0, 3 do
			k:box({ 0.8, 0.95, 0.6 }, { -1.5 + i * 1.0, 0.4 + 0.475, -0.2 }, nil, bc[i + 1])
			k:box({ 0.7, 0.8, 0.5 }, { -1.5 + i * 1.0, 3.7 + 0.4, -0.2 }, nil, bc[(i + 2) % 4 + 1])
		end
		local cc = { "rosso", "argento", "verde", "arancione", "argento", "blu", "rosso" }
		for i = 0, 6 do
			k:cyl(0.6, 0.45, { -1.65 + i * 0.55, 1.5 + 0.3, -0.25 }, nil, cc[i + 1], "Metal")
		end
		local bt = { "verde_scuro", "azzurro", "giallo", "rosa", "verde_scuro" }
		for i = 0, 4 do
			k:cyl(0.6, 0.4, { -1.6 + i * 0.8, 2.6 + 0.3, -0.25 }, nil, bt[i + 1], "Glass", 0.2)
			k:cyl(0.3, 0.16, { -1.6 + i * 0.8, 2.6 + 0.75, -0.25 }, nil, bt[i + 1], "Glass", 0.2)
		end
	elseif v == "jukebox" then
		-- mobile con la cupola ad arco, tubi al neon, vetrina coi dischi e griglia dell'altoparlante
		k:box({ 2.8, 3.0, 1.5 }, { 0, 1.6, 0 }, nil, 1, "Wood")
		k:box({ 3.0, 0.2, 1.6 }, { 0, 0.1, 0 }, nil, 2, "Metal")
		k:cyl(1.5, 2.8, { 0, 3.1, 0 }, { 90, 0, 0 }, 1, "Wood")
		for i = 0, 6 do
			local a = math.rad(i * 30)
			k:box({ 0.18, 0.5, 0.1 }, { 1.45 * math.cos(a), 3.1 + 1.45 * math.sin(a), -0.76 }, { 0, 0, i * 30 }, 3, "Neon")
		end
		for sx = -1, 1, 2 do
			k:box({ 0.18, 2.9, 0.1 }, { sx * 1.45, 1.65, -0.76 }, nil, 3, "Neon")
		end
		k:cyl(0.1, 2.0, { 0, 3.15, -0.72 }, { 90, 0, 0 }, "vetro", "Glass")
		k:box({ 2.0, 0.08, 0.06 }, { 0, 3.15, -0.78 }, nil, 2, "Metal")
		for i = 0, 2 do
			k:cyl(0.04, 0.5, { -0.55 + i * 0.55, 3.45, -0.79 }, { 90, 0, 0 }, "nero")
		end
		k:box({ 2.2, 0.5, 0.1 }, { 0, 2.55, -0.76 }, { -20, 0, 0 }, "crema")
		for i = 0, 4 do
			k:box({ 0.18, 0.12, 0.06 }, { -0.7 + i * 0.35, 2.58, -0.84 }, { -20, 0, 0 }, 2)
		end
		k:box({ 2.2, 1.6, 0.08 }, { 0, 1.2, -0.76 }, nil, 2, "Metal")
		for i = 0, 5 do
			k:box({ 0.12, 1.4, 0.06 }, { -0.75 + i * 0.3, 1.2, -0.82 }, nil, "grigio_scuro", "Metal")
		end
	elseif v == "locker" then
		k:box({ 3.6, 6, 1.6 }, { 0, 3, 0 }, nil, 1, "Metal")
		for i = -1, 1 do
			local x = i * 1.2
			k:box({ 1.1, 5.7, 0.06 }, { x, 3, -0.82 }, nil, 1, "Metal")
			for j = 0, 2 do
				k:box({ 0.7, 0.07, 0.04 }, { x, 5.3 - j * 0.2, -0.86 }, nil, "nero")
			end
			k:box({ 0.1, 0.5, 0.12 }, { x + 0.38, 3.2, -0.88 }, nil, "argento", "Metal")
			k:box({ 0.3, 0.2, 0.04 }, { x, 4.3, -0.86 }, nil, "bianco")
		end
	elseif v == "oven" then
		k:box({ 3, 3, 2.4 }, { 0, 1.5, 0 }, nil, 1)
		k:box({ 3, 0.1, 2.4 }, { 0, 3.05, 0 }, nil, "nero", "Glass")
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				k:cyl(0.06, 0.8, { sx * 0.7, 3.12, sz * 0.55 }, nil, "grigio_scuro", "Metal")
				k:cyl(0.08, 0.35, { sx * 0.7, 3.13, sz * 0.55 }, nil, "nero", "Metal")
			end
		end
		k:box({ 3, 0.7, 0.25 }, { 0, 3.45, 1.08 }, nil, 1)
		for i = 0, 3 do
			k:cyl(0.12, 0.22, { -1.05 + i * 0.7, 3.45, 0.92 }, { 90, 0, 0 }, "nero")
		end
		k:box({ 2.6, 1.9, 0.08 }, { 0, 1.55, -1.22 }, nil, 2)
		k:box({ 2.0, 1.1, 0.06 }, { 0, 1.5, -1.27 }, nil, "nero", "Glass")
		k:cyl(2.2, 0.12, { 0, 2.6, -1.4 }, { 0, 0, 90 }, "argento", "Metal")
		k:box({ 2.6, 0.35, 0.06 }, { 0, 0.3, -1.22 }, nil, 2)
		k:box({ 1.8, 0.4, 0.04 }, { 0, 1.2, -1.31 }, nil, "arancione", "Neon", 0.5)
	elseif v == "washer" then
		k:box({ 2.6, 2.8, 2.4 }, { 0, 1.4, 0 }, nil, 1)
		k:box({ 2.6, 0.5, 0.08 }, { 0, 2.5, -1.22 }, nil, 2)
		k:cyl(0.12, 0.4, { 0.75, 2.5, -1.28 }, { 90, 0, 0 }, "argento", "Metal")
		k:box({ 0.6, 0.22, 0.04 }, { 0, 2.5, -1.27 }, nil, "verde_acqua", "Neon")
		k:box({ 0.6, 0.25, 0.04 }, { -0.8, 2.5, -1.27 }, nil, "grigio_scuro")
		k:cyl(0.12, 1.7, { 0, 1.2, -1.24 }, { 90, 0, 0 }, "argento", "Metal")
		k:cyl(0.14, 1.25, { 0, 1.2, -1.26 }, { 90, 0, 0 }, "vetro", "Glass")
		k:cyl(0.1, 1.2, { 0, 1.2, -1.15 }, { 90, 0, 0 }, "grigio_scuro", "Metal")
		k:ball(0.5, { -0.15, 1.0, -0.95 }, 3, "Fabric")
		k:box({ 0.12, 0.35, 0.16 }, { -0.85, 1.2, -1.32 }, nil, "argento", "Metal")
	elseif v == "dishwasher" then
		-- sportello aperto: si vedono i cestelli con i piatti
		k:box({ 2.6, 0.2, 2.4 }, { 0, 2.7, 0 }, nil, 1)
		k:box({ 0.15, 2.6, 2.4 }, { -1.22, 1.4, 0 }, nil, 1)
		k:box({ 0.15, 2.6, 2.4 }, { 1.22, 1.4, 0 }, nil, 1)
		k:box({ 2.6, 2.6, 0.15 }, { 0, 1.4, 1.12 }, nil, "grigio_chiaro")
		k:box({ 2.6, 0.3, 2.4 }, { 0, 0.15, 0 }, nil, 1)
		k:box({ 2.6, 0.12, 2.2 }, { 0, 0.36, -2.3 }, nil, 1)
		k:box({ 2.6, 0.3, 0.1 }, { 0, 0.3, -1.25 }, nil, 2)
		k:box({ 2.2, 0.08, 0.12 }, { 0, 0.42, -3.35 }, nil, "argento", "Metal")
		k:box({ 2.6, 0.25, 0.08 }, { 0, 2.65, -1.22 }, nil, 2)
		k:box({ 0.5, 0.1, 0.04 }, { 0.7, 2.65, -1.27 }, nil, "verde_acqua", "Neon")
		k:box({ 2.2, 0.08, 2.0 }, { 0, 0.7, -0.05 }, nil, "argento", "Metal", 0.3)
		k:box({ 2.2, 0.08, 2.0 }, { 0, 1.75, -0.05 }, nil, "argento", "Metal", 0.3)
		for i = 0, 4 do
			k:cyl(0.06, 0.9, { -0.8 + i * 0.4, 1.2, -0.1 }, { 0, 0, 90 }, "bianco")
		end
		for i = 0, 3 do
			k:cyl(0.4, 0.35, { -0.75 + i * 0.5, 2.0, -0.2 }, nil, 3)
		end
	end
end

-- ======================================================================= SCREEN
function R.screen(k, p)
	local v = pick(p, { "tv", "computer", "laptop", "phone", "tablet", "console", "window" })
	if v == "tv" then
		k:box({ 4.2, 2.5, 0.16 }, { 0, 1.8, 0 }, nil, "nero")
		k:box({ 3.95, 2.25, 0.04 }, { 0, 1.8, -0.1 }, nil, "azzurro", "Neon")
		k:box({ 1.2, 0.5, 0.04 }, { 0.9, 1.0, -0.13 }, nil, "verde_chiaro", "Neon")
		k:box({ 0.3, 0.55, 0.2 }, { 0, 0.32, 0.05 }, nil, "grigio_scuro")
		k:box({ 1.8, 0.1, 0.8 }, { 0, 0.05, 0 }, nil, "grigio_scuro")
		k:box({ 0.12, 0.06, 0.04 }, { 1.85, 0.6, -0.09 }, nil, "rosso", "Neon")
	elseif v == "computer" then
		k:box({ 2.6, 1.6, 0.12 }, { 0, 1.55, 0 }, nil, "grigio_scuro")
		k:box({ 2.4, 1.4, 0.04 }, { 0, 1.55, -0.07 }, nil, "blu", "Neon")
		k:box({ 1.2, 0.8, 0.02 }, { -0.3, 1.65, -0.09 }, nil, "bianco", "Neon")
		k:box({ 2.4, 0.12, 0.02 }, { 0, 0.91, -0.09 }, nil, "grigio_chiaro")
		k:box({ 0.2, 0.7, 0.15 }, { 0, 0.4, 0.1 }, nil, "grigio_scuro")
		k:box({ 1.0, 0.08, 0.6 }, { 0, 0.04, 0.1 }, nil, "grigio_scuro")
		k:box({ 2.0, 0.08, 0.6 }, { 0, 0.04, -0.85 }, nil, "grigio")
		k:box({ 1.85, 0.04, 0.45 }, { 0, 0.09, -0.85 }, nil, "grigio_scuro")
		k:box({ 0.2, 0.08, 0.3 }, { 1.35, 0.04, -0.85 }, nil, "grigio")
		k:box({ 0.8, 1.9, 1.8 }, { 2.0, 0.95, 0.2 }, nil, 1)
		k:box({ 0.06, 0.15, 0.15 }, { 2.0, 1.6, -0.71 }, nil, "verde", "Neon")
		k:box({ 0.5, 0.06, 0.04 }, { 2.0, 1.3, -0.71 }, nil, "nero")
	elseif v == "laptop" then
		k:box({ 1.8, 0.1, 1.2 }, { 0, 0.05, 0 }, nil, 1, "Metal")
		k:box({ 1.6, 0.03, 0.55 }, { 0, 0.11, 0.15 }, nil, "nero")
		k:box({ 0.5, 0.02, 0.3 }, { 0, 0.105, -0.35 }, nil, "grigio_scuro")
		local lid = k:at({ 0, 0.1, 0.58 }, { 15, 0, 0 })
		lid:box({ 1.8, 1.15, 0.06 }, { 0, 0.575, 0 }, nil, 1, "Metal")
		lid:box({ 1.65, 1.0, 0.02 }, { 0, 0.6, -0.04 }, nil, "azzurro", "Neon")
		lid:box({ 0.6, 0.35, 0.02 }, { 0.3, 0.7, -0.05 }, nil, "bianco", "Neon")
	elseif v == "phone" then
		k:box({ 0.8, 0.12, 0.5 }, { 0, 0.06, 0 }, nil, "grigio_scuro")
		local ph = k:at({ 0, 0.1, 0.05 }, { 12, 0, 0 })
		ph:box({ 0.66, 1.3, 0.08 }, { 0, 0.65, 0 }, nil, 1)
		ph:box({ 0.6, 1.16, 0.02 }, { 0, 0.66, -0.05 }, nil, "blu_notte", "Neon")
		local ic = { "rosso", "verde", "giallo", "azzurro", "fucsia", "arancione" }
		for i = 0, 5 do
			ph:box({ 0.12, 0.12, 0.02 }, { -0.16 + (i % 3) * 0.16, 1.0 - math.floor(i / 3) * 0.2, -0.06 }, nil, ic[i + 1], "Neon")
		end
		ph:cyl(0.02, 0.06, { 0, 1.22, -0.05 }, { 90, 0, 0 }, "nero")
		ph:box({ 0.15, 0.15, 0.03 }, { -0.18, 1.1, 0.05 }, nil, "nero")
	elseif v == "tablet" then
		local tb = k:at({ 0, 0, 0 }, { 14, 0, 0 })
		tb:box({ 1.9, 1.3, 0.07 }, { 0, 0.67, 0 }, nil, 1)
		tb:box({ 1.7, 1.12, 0.02 }, { 0, 0.67, -0.045 }, nil, "azzurro", "Neon")
		tb:box({ 0.7, 0.45, 0.02 }, { -0.35, 0.8, -0.055 }, nil, "bianco", "Neon")
		tb:box({ 0.6, 0.3, 0.02 }, { 0.45, 0.45, -0.055 }, nil, "giallo", "Neon")
		tb:cyl(0.02, 0.06, { 0.9, 0.67, -0.045 }, { 90, 0, 0 }, "nero")
		k:box({ 1.0, 0.9, 0.05 }, { 0, 0.42, 0.42 }, { -30, 0, 0 }, 2)
	elseif v == "console" then
		k:box({ 0.5, 1.6, 1.3 }, { 0, 0.85, 0.2 }, nil, "nero")
		k:box({ 0.12, 1.75, 1.4 }, { -0.31, 0.88, 0.2 }, nil, 1)
		k:box({ 0.12, 1.75, 1.4 }, { 0.31, 0.88, 0.2 }, nil, 1)
		k:box({ 0.06, 1.5, 0.04 }, { 0, 0.85, -0.46 }, nil, "neon_blu", "Neon")
		k:box({ 0.9, 0.06, 0.6 }, { 0, 0.03, 0.2 }, nil, "grigio_scuro")
		-- controller davanti
		local c = k:at({ 0.2, 0.12, -1.0 }, { 0, -15, 0 })
		c:box({ 0.7, 0.16, 0.35 }, { 0, 0, 0 }, nil, 1)
		c:ball(0.32, { -0.35, -0.02, 0.08 }, 1)
		c:ball(0.32, { 0.35, -0.02, 0.08 }, 1)
		c:cyl(0.08, 0.12, { -0.15, 0.1, 0.05 }, nil, "nero")
		c:cyl(0.08, 0.12, { 0.15, 0.1, 0.05 }, nil, "nero")
		c:box({ 0.12, 0.04, 0.12 }, { -0.32, 0.09, -0.05 }, nil, "grigio_scuro")
		c:ball(0.08, { 0.32, 0.09, -0.08 }, "rosso")
	elseif v == "window" then
		-- finestra pop-up che fluttua: pannello con la barra del titolo, i tre tastini (X rossa a destra), righe di testo, tasto OK
		local w = k:at({ 0, 1.45, 0 })
		w:box({ 2.6, 1.8, 0.1 }, { 0, 0, 0 }, nil, 1)
		w:box({ 2.6, 0.34, 0.14 }, { 0, 1.07, 0 }, nil, 2)
		-- +X e' la sinistra di chi guarda: i tastini stanno verso -X
		w:box({ 0.26, 0.22, 0.04 }, { -1.1, 1.07, -0.09 }, nil, "rosso")
		w:box({ 0.2, 0.04, 0.03 }, { -1.1, 1.07, -0.12 }, { 0, 0, 45 }, "bianco")
		w:box({ 0.2, 0.04, 0.03 }, { -1.1, 1.07, -0.12 }, { 0, 0, -45 }, "bianco")
		w:box({ 0.22, 0.18, 0.04 }, { -0.8, 1.07, -0.09 }, nil, "grigio_chiaro")
		w:box({ 0.22, 0.04, 0.04 }, { -0.52, 1.0, -0.09 }, nil, "grigio_chiaro")
		w:box({ 0.8, 0.06, 0.03 }, { 0.75, 1.07, -0.09 }, nil, "bianco")
		-- icona di avviso e righe di testo
		w:cyl(0.04, 0.5, { 0.85, 0.25, -0.06 }, { 90, 0, 0 }, "giallo")
		w:box({ 0.07, 0.22, 0.03 }, { 0.85, 0.3, -0.09 }, nil, "nero")
		w:box({ 0.07, 0.07, 0.03 }, { 0.85, 0.12, -0.09 }, nil, "nero")
		w:box({ 1.3, 0.08, 0.03 }, { -0.1, 0.42, -0.06 }, nil, "grigio")
		w:box({ 1.0, 0.08, 0.03 }, { 0.05, 0.22, -0.06 }, nil, "grigio")
		w:box({ 1.2, 0.08, 0.03 }, { -0.05, 0.02, -0.06 }, nil, "grigio")
		-- tasto OK
		w:box({ 0.7, 0.3, 0.06 }, { -0.75, -0.6, -0.07 }, nil, 2)
		w:box({ 0.4, 0.05, 0.03 }, { -0.75, -0.6, -0.11 }, nil, "bianco")
		w:box({ 2.66, 1.86, 0.06 }, { 0.06, -0.06, 0.06 }, nil, "nero", nil, 0.6)
	end
end

-- ======================================================================= TOILET
function R.toilet(k, p)
	local v = pick(p, { "toilet", "bathtub", "sink", "shower" })
	local w = "bianco"
	if v == "toilet" then
		k:cyl(0.9, 0.8, { 0, 0.45, -0.1 }, nil, w)
		k:cyl(0.5, 1.4, { 0, 1.1, -0.3 }, nil, w)
		k:cyl(0.12, 1.5, { 0, 1.41, -0.3 }, nil, 1)
		k:cyl(0.05, 1.1, { 0, 1.48, -0.3 }, nil, "acqua", nil, 0.2)
		k:box({ 1.4, 1.3, 0.1 }, { 0, 2.05, 0.45 }, { -6, 0, 0 }, 1)
		k:box({ 1.6, 1.3, 0.6 }, { 0, 2.0, 0.85 }, nil, w)
		k:box({ 1.7, 0.12, 0.7 }, { 0, 2.7, 0.85 }, nil, w)
		k:cyl(0.06, 0.3, { 0, 2.78, 0.85 }, nil, "argento", "Metal")
		k:box({ 0.8, 0.6, 0.6 }, { 0, 1.0, 0.45 }, nil, w)
	elseif v == "bathtub" then
		k:box({ 5, 0.3, 2.6 }, { 0, 0.55, 0 }, nil, w)
		k:box({ 5, 1.4, 0.25 }, { 0, 1.2, -1.18 }, nil, w)
		k:box({ 5, 1.4, 0.25 }, { 0, 1.2, 1.18 }, nil, w)
		k:box({ 0.25, 1.4, 2.6 }, { -2.38, 1.2, 0 }, nil, w)
		k:box({ 0.25, 1.4, 2.6 }, { 2.38, 1.2, 0 }, nil, w)
		k:box({ 5.2, 0.12, 0.35 }, { 0, 1.95, -1.18 }, nil, 1)
		k:box({ 5.2, 0.12, 0.35 }, { 0, 1.95, 1.18 }, nil, 1)
		k:box({ 4.5, 0.9, 2.1 }, { 0, 1.15, 0 }, nil, "acqua", nil, 0.35)
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				k:ball(0.45, { sx * 2.1, 0.22, sz * 1.0 }, "oro", "Metal")
			end
		end
		k:cyl(0.8, 0.15, { 2.35, 2.3, 0 }, nil, "argento", "Metal")
		k:box({ 0.6, 0.12, 0.12 }, { 2.1, 2.65, 0 }, nil, "argento", "Metal")
		k:ball(0.5, { -1.0, 1.65, -0.3 }, "bianco")
		k:ball(0.4, { -0.6, 1.65, 0.2 }, "bianco")
		k:ball(0.35, { 0.8, 1.65, 0.4 }, "giallo")
	elseif v == "sink" then
		k:cyl(1.9, 0.55, { 0, 0.95, 0.1 }, nil, w)
		k:cyl(0.2, 0.9, { 0, 0.1, 0.1 }, nil, w)
		k:box({ 2.2, 0.45, 1.5 }, { 0, 2.1, 0 }, nil, w)
		k:cyl(0.06, 1.3, { 0, 2.33, -0.1 }, nil, "grigio_chiaro")
		k:cyl(0.05, 0.15, { 0, 2.36, -0.1 }, nil, "grigio_scuro")
		k:cyl(0.5, 0.14, { 0, 2.55, 0.6 }, nil, "argento", "Metal")
		k:box({ 0.12, 0.12, 0.45 }, { 0, 2.78, 0.42 }, nil, "argento", "Metal")
		k:cyl(0.15, 0.18, { -0.4, 2.4, 0.6 }, nil, "rosso")
		k:cyl(0.15, 0.18, { 0.4, 2.4, 0.6 }, nil, "azzurro")
		k:box({ 2.0, 1.6, 0.1 }, { 0, 3.6, 0.8 }, nil, "vetro", "Glass")
		k:box({ 2.2, 1.8, 0.06 }, { 0, 3.6, 0.86 }, nil, 1)
	elseif v == "shower" then
		k:box({ 3, 0.25, 3 }, { 0, 0.12, 0 }, nil, w)
		k:cyl(0.05, 0.3, { 0, 0.26, 0 }, nil, "grigio_scuro")
		k:box({ 3, 6, 0.15 }, { 0, 3.1, 1.45 }, nil, 1)
		k:box({ 0.15, 6, 3 }, { -1.45, 3.1, 0 }, nil, 1)
		k:box({ 0.06, 5.5, 2.9 }, { 1.45, 2.95, 0 }, nil, "vetro", "Glass")
		k:box({ 1.5, 5.5, 0.06 }, { 0.72, 2.95, -1.45 }, nil, "vetro", "Glass")
		k:box({ 0.1, 0.8, 0.1 }, { 0.15, 3.0, -1.52 }, nil, "argento", "Metal")
		k:cyl(4.6, 0.12, { 0, 3.0, 1.3 }, nil, "argento", "Metal")
		k:box({ 0.12, 0.12, 0.9 }, { 0, 5.3, 0.9 }, nil, "argento", "Metal")
		k:cyl(0.12, 0.7, { 0, 5.2, 0.45 }, nil, "argento", "Metal")
		for i = 0, 3 do
			k:box({ 0.04, 3.2, 0.04 }, { -0.2 + (i % 2) * 0.35, 3.4, 0.3 + math.floor(i / 2) * 0.25 }, nil, "acqua", "Neon", 0.5)
		end
		k:cyl(0.12, 0.3, { -0.8, 2.5, 1.3 }, { 90, 0, 0 }, "argento", "Metal")
	end
end

-- ========================================================================= LAMP
function R.lamp(k, p)
	local v = pick(p, { "floor", "desk", "lava", "disco", "chandelier" })
	if v == "floor" then
		k:cyl(0.15, 1.3, { 0, 0.075, 0 }, nil, 2, "Metal")
		k:cyl(4.0, 0.12, { 0, 2.1, 0 }, nil, 2, "Metal")
		stack(k, 0, 3.8, 0, { { 0.4, 1.8 }, { 0.4, 1.55 }, { 0.4, 1.3 } }, 1, "Fabric")
		k:ball(0.5, { 0, 3.95, 0 }, "luce", "Neon")
		k:light({ 0, 4.0, 0 }, "luce", 14, 1.5)
	elseif v == "desk" then
		k:cyl(0.16, 1.1, { 0, 0.08, 0.3 }, nil, 1, "Metal")
		k:ball(0.25, { 0, 0.2, 0.3 }, 2, "Metal")
		k:box({ 0.12, 1.4, 0.12 }, { 0, 0.85, 0.5 }, { 18, 0, 0 }, 1, "Metal")
		k:ball(0.22, { 0, 1.52, 0.72 }, 2, "Metal")
		k:box({ 0.12, 1.2, 0.12 }, { 0, 1.78, 0.25 }, { -60, 0, 0 }, 1, "Metal")
		local h = k:at({ 0, 1.95, -0.3 }, { 35, 0, 0 })
		h:cyl(0.35, 0.4, { 0, 0.05, 0 }, nil, 1, "Metal")
		h:cyl(0.3, 0.65, { 0, -0.25, 0 }, nil, 1, "Metal")
		h:cyl(0.06, 0.55, { 0, -0.41, 0 }, nil, "luce", "Neon")
		k:light({ 0, 1.4, -0.5 }, "luce", 10, 1.5)
	elseif v == "lava" then
		stack(k, 0, 0, 0, { { 0.3, 0.9 }, { 0.3, 0.7 } }, 2, "Metal")
		stack(k, 0, 0.6, 0, { { 0.25, 0.55 }, { 0.5, 0.65 }, { 0.4, 0.55 }, { 0.3, 0.45 } }, "vetro", "Glass")
		k:cyl(1.4, 0.4, { 0, 1.3, 0 }, nil, 1, "Neon", 0.6)
		k:ball(0.35, { 0.02, 0.85, 0 }, 3, "Neon")
		k:ball(0.25, { -0.05, 1.35, 0.03 }, 3, "Neon")
		k:ball(0.2, { 0.05, 1.75, 0 }, 3, "Neon")
		stack(k, 0, 2.05, 0, { { 0.15, 0.5 }, { 0.15, 0.35 } }, 2, "Metal")
		k:light({ 0, 1.3, 0 }, 3, 8, 1)
	elseif v == "disco" then
		for i = 0, 2 do
			k:at({ 0, 0, 0 }, { 0, i * 120, 0 }):box({ 0.1, 1.8, 0.1 }, { 0, 0.8, -0.45 }, { -30, 0, 0 }, "grigio_scuro", "Metal")
		end
		k:cyl(2.6, 0.12, { 0, 2.6, 0 }, nil, "grigio_scuro", "Metal")
		k:box({ 1.8, 0.1, 0.1 }, { 0, 3.9, 0 }, nil, "grigio_scuro", "Metal")
		k:box({ 1.6, 0.8, 0.8 }, { 0, 4.25, 0 }, nil, "nero")
		local lc = { "neon_rosso", "neon_verde", "neon_blu", "neon_giallo" }
		for i = 1, 4 do
			k:cyl(0.06, 0.32, { -0.6 + (i - 1) * 0.4, 4.25, -0.42 }, { 90, 0, 0 }, lc[i], "Neon")
		end
		k:ball(0.35, { 0, 4.8, 0 }, 1, "Neon")
		k:light({ 0, 4.2, -1 }, "neon_rosa", 16, 2)
		k:sparkles({ 0, 4.3, -0.5 }, "neon_viola")
	elseif v == "chandelier" then
		k:cyl(1.6, 0.1, { 0, 3.8, 0 }, nil, "grigio_scuro", "Metal")
		k:cyl(0.12, 0.8, { 0, 4.65, 0 }, nil, 1, "Metal")
		k:ball(0.8, { 0, 2.6, 0 }, 1, "Metal")
		k:cyl(0.8, 0.3, { 0, 2.0, 0 }, nil, 1, "Metal")
		k:ball(0.4, { 0, 1.5, 0 }, "vetro", "Glass")
		for i = 0, 5 do
			local a = k:at({ 0, 0, 0 }, { 0, i * 60, 0 })
			a:box({ 0.1, 0.1, 1.5 }, { 0, 2.5, -0.85 }, nil, 1, "Metal")
			a:cyl(0.12, 0.3, { 0, 2.6, -1.55 }, nil, 1, "Metal")
			a:cyl(0.45, 0.14, { 0, 2.9, -1.55 }, nil, "crema")
			a:ball(0.14, { 0, 3.2, -1.55 }, "fiamma", "Neon")
		end
		k:light({ 0, 2.8, 0 }, "fiamma", 16, 1.5)
	end
end

-- ========================================================================= DOOR
function R.door(k, p)
	local v = pick(p, { "door", "gate", "portal_door" })
	if v == "door" then
		k:box({ 0.35, 7.3, 0.6 }, { -2.18, 3.65, 0 }, nil, 2, "Wood")
		k:box({ 0.35, 7.3, 0.6 }, { 2.18, 3.65, 0 }, nil, 2, "Wood")
		k:box({ 4.7, 0.35, 0.6 }, { 0, 7.3, 0 }, nil, 2, "Wood")
		k:box({ 4, 7, 0.25 }, { 0, 3.55, 0 }, nil, 1, "Wood")
		for sx = -1, 1, 2 do
			k:box({ 1.4, 2.6, 0.06 }, { sx * 0.95, 5.0, -0.15 }, nil, 2, "Wood")
			k:box({ 1.4, 2.6, 0.06 }, { sx * 0.95, 1.8, -0.15 }, nil, 2, "Wood")
		end
		k:ball(0.35, { -1.55, 3.4, -0.3 }, 3, "Metal")
		k:box({ 0.3, 0.6, 0.06 }, { -1.55, 3.3, -0.15 }, nil, 3, "Metal")
		k:box({ 4.6, 0.1, 1.0 }, { 0, 0.05, 0 }, nil, "pietra")
	elseif v == "gate" then
		for sx = -1, 1, 2 do
			k:box({ 0.9, 6.2, 0.9 }, { sx * 3.05, 3.1, 0 }, nil, "pietra", "Brick")
			k:box({ 1.1, 0.3, 1.1 }, { sx * 3.05, 6.35, 0 }, nil, "pietra_scura")
			k:ball(0.7, { sx * 3.05, 6.75, 0 }, "pietra_scura")
			k:box({ 2.5, 0.15, 0.12 }, { sx * 1.3, 0.8, 0 }, nil, 1, "Metal")
			k:box({ 2.5, 0.15, 0.12 }, { sx * 1.3, 4.6, 0 }, nil, 1, "Metal")
			k:box({ 0.15, 5.4, 0.15 }, { sx * 2.5, 2.9, 0 }, nil, 1, "Metal")
			for i = 0, 3 do
				local x = sx * (0.12 + i * 0.6)
				local h = 5.0 + i * 0.2 * (1 - i / 4)
				h = 5.6 - math.abs(i - 1.5) * 0.1 - i * 0.12
				k:cyl(h, 0.1, { x, h / 2 + 0.2, 0 }, nil, 1, "Metal")
				k:ball(0.22, { x, h + 0.25, 0 }, 3, "Metal")
			end
		end
		k:box({ 0.2, 0.3, 0.2 }, { 0, 2.9, -0.1 }, nil, 3, "Metal")
	elseif v == "portal_door" then
		for sx = -1, 1, 2 do
			k:box({ 0.9, 5.2, 0.9 }, { sx * 2.2, 2.6, 0 }, nil, "pietra_scura", "Slate")
			k:box({ 1.2, 0.4, 1.2 }, { sx * 2.2, 0.2, 0 }, nil, "pietra", "Slate")
			for i = 0, 2 do
				k:box({ 0.3, 0.3, 0.05 }, { sx * 2.2, 1.6 + i * 1.2, -0.47 }, { 0, 0, 45 }, 3, "Neon")
			end
		end
		for i = 0, 4 do
			local a = -72 + i * 36
			k:at({ 0, 5.2, 0 }, { 0, 0, a }):box({ 1.45, 0.9, 0.9 }, { 0, 2.2, 0 }, nil, "pietra_scura", "Slate")
		end
		k:box({ 3.5, 5.2, 0.2 }, { 0, 2.6, 0 }, nil, 1, "Neon", 0.25)
		k:cyl(0.2, 3.5, { 0, 5.2, 0 }, { 90, 0, 0 }, 1, "Neon", 0.25)
		ringZ(k, 8, 1.0, { 0, 3.6, -0.12 }, 0.14, 0.05, 3, "Neon")
		k:ball(0.5, { 0, 3.6, -0.1 }, 3, "Neon")
		k:sparkles({ 0, 3.6, -0.3 }, 3)
		k:light({ 0, 3.6, -1 }, 1, 16, 2)
	end
end

-- ======================================================================== CLOCK
local function clockFace(k, c, d, ticks)
	k:cyl(0.04, d, { c[1], c[2], c[3] }, { 90, 0, 0 }, "bianco")
	for i = 0, ticks - 1 do
		local big = (i % (ticks / 4)) == 0
		local l = d * 0.08
		if big then
			l = d * 0.14
		end
		k:at(c, { 0, 0, i * 360 / ticks }):box({ d * 0.035, l, 0.04 }, { 0, d * 0.42 - l / 2, -0.03 }, nil, "nero")
	end
	k:at(c, { 0, 0, -60 }):box({ d * 0.05, d * 0.26, 0.03 }, { 0, d * 0.12, -0.06 }, nil, "nero")
	k:at(c, { 0, 0, 30 }):box({ d * 0.035, d * 0.38, 0.03 }, { 0, d * 0.18, -0.08 }, nil, "nero")
	k:cyl(0.06, d * 0.08, { c[1], c[2], c[3] - 0.1 }, { 90, 0, 0 }, "rosso")
end

function R.clock(k, p)
	local v = pick(p, { "clock", "alarm", "grandfather", "hourglass", "watch", "metronome" })
	if v == "clock" then
		k:cyl(0.3, 1.9, { 0, 1.15, 0 }, { 90, 0, 0 }, 1)
		clockFace(k, { 0, 1.15, -0.16 }, 1.65, 12)
		k:box({ 0.9, 0.2, 0.6 }, { 0, 0.1, 0 }, nil, 2)
	elseif v == "alarm" then
		k:cyl(0.5, 1.3, { 0, 0.95, 0 }, { 90, 0, 0 }, 1, "Metal")
		clockFace(k, { 0, 0.95, -0.26 }, 1.1, 4)
		for sx = -1, 1, 2 do
			k:ball(0.5, { sx * 0.42, 1.65, 0 }, 3, "Metal")
			k:cyl(0.1, 0.5, { sx * 0.42, 1.55, 0 }, { 0, 0, -sx * 35 }, 3, "Metal")
			k:box({ 0.1, 0.4, 0.1 }, { sx * 0.45, 0.2, 0 }, { 0, 0, sx * 20 }, 2, "Metal")
		end
		k:box({ 0.06, 0.4, 0.06 }, { 0, 1.75, 0 }, nil, 2, "Metal")
		k:ball(0.14, { 0, 1.95, 0 }, 2, "Metal")
	elseif v == "grandfather" then
		k:box({ 1.6, 0.9, 0.9 }, { 0, 0.45, 0 }, nil, 1, "Wood")
		k:box({ 1.2, 1.9, 0.7 }, { 0, 1.85, 0 }, nil, 1, "Wood")
		k:box({ 0.7, 1.5, 0.04 }, { 0, 1.85, -0.36 }, nil, "vetro", "Glass")
		k:box({ 0.06, 1.1, 0.04 }, { 0, 2.0, -0.3 }, nil, "oro", "Metal")
		k:cyl(0.06, 0.4, { 0, 1.4, -0.3 }, { 90, 0, 0 }, "oro", "Metal")
		k:box({ 1.6, 1.3, 0.9 }, { 0, 3.45, 0 }, nil, 1, "Wood")
		clockFace(k, { 0, 3.45, -0.47 }, 1.1, 12)
		k:wedge({ 1.7, 0.6, 0.85 }, { 0.425, 4.4, 0 }, { 0, -90, 0 }, 2, "Wood")
		k:wedge({ 1.7, 0.6, 0.85 }, { -0.425, 4.4, 0 }, { 0, 90, 0 }, 2, "Wood")
		k:box({ 1.8, 0.15, 1.0 }, { 0, 4.12, 0 }, nil, 2, "Wood")
	elseif v == "hourglass" then
		k:cyl(0.15, 1.3, { 0, 0.075, 0 }, nil, 1, "Wood")
		k:cyl(0.15, 1.3, { 0, 1.95, 0 }, nil, 1, "Wood")
		for i = 0, 2 do
			k:at({ 0, 0, 0 }, { 0, i * 120 + 30, 0 }):cyl(1.75, 0.1, { 0, 1.0, -0.55 }, nil, 1, "Wood")
		end
		k:ball(0.9, { 0, 0.58, 0 }, "vetro", "Glass")
		k:ball(0.9, { 0, 1.42, 0 }, "vetro", "Glass")
		k:cyl(0.3, 0.2, { 0, 1.0, 0 }, nil, "vetro", "Glass")
		k:cyl(0.3, 0.7, { 0, 0.32, 0 }, nil, "sabbia", "Sand")
		k:ball(0.4, { 0, 0.45, 0 }, "sabbia", "Sand")
		k:ball(0.45, { 0, 1.3, 0 }, "sabbia", "Sand")
		k:cyl(0.6, 0.04, { 0, 0.9, 0 }, nil, "sabbia")
	elseif v == "watch" then
		local c = { 0, 0.68, 0 }
		for i = 0, 11 do
			k:at(c, { i * 30, 0, 0 }):box({ 0.42, 0.34, 0.08 }, { 0, 0, -0.6 }, nil, 2, "Fabric")
		end
		k:cyl(0.2, 0.85, { 0, 0.68, -0.68 }, { 90, 0, 0 }, 1, "Metal")
		k:cyl(0.04, 0.7, { 0, 0.68, -0.79 }, { 90, 0, 0 }, "bianco")
		k:at(c, { 0, 0, 30 }):box({ 0.04, 0.3, 0.02 }, { 0, 0.13, -0.82 }, nil, "nero")
		k:at(c, { 0, 0, -70 }):box({ 0.05, 0.2, 0.02 }, { 0, 0.09, -0.82 }, nil, "nero")
		k:cyl(0.12, 0.1, { 0.46, 0.68, -0.68 }, { 0, 0, 90 }, 1, "Metal")
	elseif v == "metronome" then
		-- piramide tronca di legno, asta col pesino inclinata, scala graduata davanti
		k:box({ 1.3, 0.18, 0.95 }, { 0, 0.09, 0 }, nil, 2, "Wood")
		k:box({ 0.45, 1.7, 0.8 }, { 0, 1.03, 0 }, nil, 1, "Wood")
		for sx = -1, 1, 2 do
			k:wedge({ 0.8, 1.7, 0.3 }, { sx * 0.375, 1.03, 0 }, { 0, -sx * 90, 0 }, 1, "Wood")
		end
		k:box({ 0.52, 0.12, 0.85 }, { 0, 1.93, 0 }, nil, 2, "Wood")
		k:box({ 0.28, 1.3, 0.04 }, { 0, 1.1, -0.42 }, nil, 3, "Metal")
		for i = 0, 5 do
			k:box({ 0.16, 0.03, 0.03 }, { 0, 0.6 + i * 0.2, -0.45 }, nil, "nero")
		end
		local rod = k:at({ 0, 0.42, -0.5 }, { 0, 0, -18 })
		rod:box({ 0.05, 1.75, 0.05 }, { 0, 0.88, 0 }, nil, "argento", "Metal")
		rod:box({ 0.22, 0.24, 0.12 }, { 0, 1.25, 0 }, nil, "oro", "Metal")
		k:box({ 0.5, 0.25, 0.06 }, { 0, 0.33, -0.44 }, nil, 2, "Wood")
	end
end

-- ========================================================================= BELL
function R.bell(k, p)
	local v = pick(p, { "bell", "cowbell", "gong" })
	if v == "bell" then
		for sx = -1, 1, 2 do
			k:box({ 0.3, 3.0, 0.3 }, { sx * 1.3, 1.5, 0 }, nil, "legno_scuro", "Wood")
			k:box({ 0.5, 0.2, 1.0 }, { sx * 1.3, 0.1, 0 }, nil, "legno_scuro", "Wood")
		end
		k:box({ 3.0, 0.3, 0.4 }, { 0, 3.0, 0 }, nil, "legno_scuro", "Wood")
		local top = stack(k, 0, 0.55, 0, { { 0.15, 1.9 }, { 0.2, 1.65 }, { 0.3, 1.42 }, { 0.5, 1.28 }, { 0.3, 1.18 } }, 1, "Metal")
		k:ball(1.18, { 0, top - 0.05, 0 }, 1, "Metal")
		k:cyl(0.2, 0.3, { 0, top + 0.6, 0 }, nil, 1, "Metal")
		k:cyl(0.12, 1.92, { 0, 0.82, 0 }, nil, 3, "Metal")
		k:cyl(0.35, 0.08, { 0, 0.4, 0 }, nil, "grigio_scuro", "Metal")
		k:ball(0.35, { 0, 0.25, 0 }, "grigio_scuro", "Metal")
	elseif v == "cowbell" then
		k:box({ 1.0, 0.5, 0.7 }, { 0, 0.55, 0 }, nil, 1, "Metal")
		k:box({ 0.85, 0.45, 0.6 }, { 0, 1.0, 0 }, nil, 1, "Metal")
		k:box({ 0.7, 0.3, 0.5 }, { 0, 1.35, 0 }, nil, 1, "Metal")
		k:box({ 1.06, 0.1, 0.76 }, { 0, 0.35, 0 }, nil, 3, "Metal")
		k:box({ 0.4, 0.4, 0.1 }, { 0, 1.7, 0 }, nil, "grigio_scuro", "Metal")
		k:box({ 0.25, 0.9, 0.1 }, { -0.2, 2.1, 0 }, { 0, 0, -28 }, "cuoio", "Fabric")
		k:box({ 0.25, 0.9, 0.1 }, { 0.2, 2.1, 0 }, { 0, 0, 28 }, "cuoio", "Fabric")
		k:cyl(0.12, 0.3, { 0, 2.55, 0 }, { 90, 0, 0 }, "grigio_scuro", "Metal")
		k:box({ 0.12, 0.3, 0.12 }, { 0, 0.2, 0 }, nil, "grigio_scuro", "Metal")
		k:ball(0.25, { 0, 0.13, 0 }, "grigio_scuro", "Metal")
	elseif v == "gong" then
		for sx = -1, 1, 2 do
			k:box({ 0.25, 3.4, 0.25 }, { sx * 1.7, 1.7, 0 }, nil, "rosso_scuro", "Wood")
			k:box({ 0.4, 0.2, 1.2 }, { sx * 1.7, 0.1, 0 }, nil, "rosso_scuro", "Wood")
			k:box({ 0.04, 0.5, 0.04 }, { sx * 0.6, 3.05, 0 }, nil, "nero")
		end
		k:box({ 4.0, 0.3, 0.35 }, { 0, 3.4, 0 }, nil, "rosso_scuro", "Wood")
		k:cyl(0.1, 2.6, { 0, 1.75, 0 }, { 90, 0, 0 }, 1, "Metal")
		k:cyl(0.14, 2.7, { 0, 1.75, 0.02 }, { 90, 0, 0 }, 2, "Metal")
		k:cyl(0.2, 0.7, { 0, 1.75, -0.06 }, { 90, 0, 0 }, 3, "Metal")
		k:box({ 0.08, 1.4, 0.08 }, { 1.3, 0.65, -0.6 }, { 0, 0, -18 }, "legno", "Wood")
		k:ball(0.4, { 1.1, 1.3, -0.6 }, "rosso", "Fabric")
	end
end

-- ========================================================================== KEY
function R.key(k, p)
	local v = pick(p, { "key", "lock", "padlock" })
	if v == "key" then
		ringZ(k, 10, 0.32, { 0, 1.25, 0 }, 0.12, 0.1, 1, "Metal")
		k:box({ 0.14, 0.95, 0.1 }, { 0, 0.5, 0 }, nil, 1, "Metal")
		k:cyl(0.08, 0.2, { 0, 0.88, 0 }, nil, 1, "Metal")
		k:box({ 0.3, 0.12, 0.1 }, { 0.2, 0.08, 0 }, nil, 1, "Metal")
		k:box({ 0.22, 0.1, 0.1 }, { 0.16, 0.3, 0 }, nil, 1, "Metal")
		k:box({ 0.12, 0.08, 0.1 }, { 0.12, 0.45, 0 }, nil, 1, "Metal")
		k:ball(0.14, { 0, 1.25, 0 }, 3, "Metal")
	elseif v == "lock" then
		k:box({ 1.0, 1.4, 0.35 }, { 0, 0.7, 0 }, nil, 1, "Metal")
		k:box({ 0.7, 1.1, 0.05 }, { 0, 0.72, -0.19 }, nil, 3, "Metal")
		k:cyl(0.06, 0.2, { 0, 0.62, -0.22 }, { 90, 0, 0 }, "nero")
		k:box({ 0.08, 0.2, 0.06 }, { 0, 0.5, -0.22 }, nil, "nero")
		k:cyl(0.25, 0.18, { 0, 1.0, -0.3 }, { 90, 0, 0 }, 3, "Metal")
		k:box({ 0.6, 0.12, 0.12 }, { -0.25, 1.0, -0.42 }, nil, 3, "Metal")
		k:box({ 0.35, 0.2, 0.2 }, { 0.6, 0.95, 0 }, nil, "argento", "Metal")
		k:box({ 0.35, 0.12, 0.12 }, { 0.6, 0.55, 0 }, nil, "argento", "Metal")
	elseif v == "padlock" then
		k:box({ 1.0, 0.8, 0.35 }, { 0, 0.42, 0 }, nil, 1, "Metal")
		k:box({ 1.04, 0.12, 0.38 }, { 0, 0.55, 0 }, nil, 3, "Metal")
		k:cyl(0.06, 0.16, { 0, 0.32, -0.19 }, { 90, 0, 0 }, "nero")
		k:box({ 0.06, 0.16, 0.05 }, { 0, 0.2, -0.19 }, nil, "nero")
		k:cyl(0.45, 0.14, { -0.3, 1.02, 0 }, nil, "argento", "Metal")
		k:cyl(0.45, 0.14, { 0.3, 1.02, 0 }, nil, "argento", "Metal")
		for i = 0, 4 do
			k:at({ 0, 1.24, 0 }, { 0, 0, -90 + i * 45 }):box({ 0.26, 0.14, 0.14 }, { 0, 0.3, 0 }, nil, "argento", "Metal")
		end
	end
end

-- ======================================================================== CROWN
-- punta triangolare (due cunei) appoggiata in y, nel piano tangente a distanza r, all'angolo a
local function spike(k, a, r, y, w, h, color, mat)
	local s = k:at({ 0, 0, 0 }, { 0, a, 0 })
	s:wedge({ 0.08, h, w / 2 }, { -w / 4, y + h / 2, -r }, { 0, 90, 0 }, color, mat)
	s:wedge({ 0.08, h, w / 2 }, { w / 4, y + h / 2, -r }, { 0, -90, 0 }, color, mat)
end

-- corno curvo fatto di cilindri sempre piu' piccoli (side = 1 destra, -1 sinistra)
local function horn(k, base, side, len, d, color, mat)
	local s = k:at(base, { 0, 0, -side * 50 })
	for i = 1, 4 do
		local l = len / 4
		s:cyl(l + 0.05, d, { 0, l / 2, 0 }, nil, color, mat)
		s = s:at({ 0, l, 0 }, { 0, 0, side * 28 })
		d = d * 0.75
	end
	s:ball(d, { 0, 0, 0 }, color, mat)
end

local function crownOn(k, y, r, color)
	ring(k, 8, r, y + 0.18, 0.36, 0.1, color, "Metal")
	for i = 0, 4 do
		spike(k, i * 72, r, y + 0.36, 0.42, 0.45, color, "Metal")
		k:at({ 0, 0, 0 }, { 0, i * 72, 0 }):ball(0.14, { 0, y + 0.86, -r }, color, "Metal")
	end
	local gc = { "rosso", "verde", "blu" }
	for i = -1, 1 do
		k:at({ 0, 0, 0 }, { 0, i * 36, 0 }):ball(0.16, { 0, y + 0.18, -r - 0.04 }, gc[i + 2], "Neon")
	end
end

function R.crown(k, p)
	local v = pick(p, { "crown", "tiara", "halo", "horns" })
	if v == "crown" then
		crownOn(k, 0, 0.62, 1)
		k:ball(0.95, { 0, 0.3, 0 }, 2, "Fabric")
		k:cyl(0.1, 0.25, { 0, 0.82, 0 }, nil, 1, "Metal")
	elseif v == "tiara" then
		for i = -2, 2 do
			k:at({ 0, 0, 0 }, { 0, i * 25, 0 }):box({ 0.3, 0.12, 0.06 }, { 0, 0.1, -0.6 }, nil, 1, "Metal")
		end
		k:at({ 0, 0, 0 }, { 0, -62, 0 }):box({ 0.35, 0.1, 0.05 }, { 0, 0.06, -0.6 }, nil, 1, "Metal")
		k:at({ 0, 0, 0 }, { 0, 62, 0 }):box({ 0.35, 0.1, 0.05 }, { 0, 0.06, -0.6 }, nil, 1, "Metal")
		spike(k, 0, 0.6, 0.16, 0.36, 0.55, 1, "Metal")
		spike(k, 25, 0.6, 0.16, 0.26, 0.32, 1, "Metal")
		spike(k, -25, 0.6, 0.16, 0.26, 0.32, 1, "Metal")
		spike(k, 48, 0.6, 0.14, 0.2, 0.18, 1, "Metal")
		spike(k, -48, 0.6, 0.14, 0.2, 0.18, 1, "Metal")
		k:ball(0.2, { 0, 0.42, -0.64 }, 3, "Neon")
		k:at({ 0, 0, 0 }, { 0, 25, 0 }):ball(0.1, { 0, 0.32, -0.64 }, 3, "Neon")
		k:at({ 0, 0, 0 }, { 0, -25, 0 }):ball(0.1, { 0, 0.32, -0.64 }, 3, "Neon")
		k:ball(0.12, { 0, 0.8, -0.6 }, "bianco")
		k:sparkles({ 0, 0.5, -0.6 }, 3)
	elseif v == "halo" then
		ring(k:at({ 0, 0.75, 0 }, { 18, 0, 0 }), 14, 0.62, 0, 0.1, 0.14, 1, "Neon")
		k:light({ 0, 0.75, 0 }, 1, 8, 1.5)
		k:sparkles({ 0, 0.75, 0 }, 1)
	elseif v == "horns" then
		ring(k, 10, 0.6, 0.1, 0.2, 0.08, 2, "Fabric")
		horn(k, { 0.45, 0.15, 0 }, 1, 1.0, 0.3, 1)
		horn(k, { -0.45, 0.15, 0 }, -1, 1.0, 0.3, 1)
	end
end

-- ========================================================================== HAT
function R.hat(k, p)
	local v = pick(p, { "top", "cowboy", "wizard", "cap", "helmet", "chef", "pirate", "party", "beanie", "viking", "crown_hat", "diving", "space", "graduation", "helmet_brain" })
	if v == "graduation" then
		-- tocco da laureato: calotta, tavola quadrata piatta sopra (girata a rombo), bottone e nappina che pende (2)
		k:cyl(0.55, 1.25, { 0, 0.275, 0 }, nil, 1, "Fabric")
		k:cyl(0.1, 1.3, { 0, 0.05, 0 }, nil, 1, "Fabric")
		k:box({ 1.9, 0.08, 1.9 }, { 0, 0.6, 0 }, { 0, 45, 0 }, 1, "Fabric")
		k:cyl(0.06, 0.22, { 0, 0.67, 0 }, nil, 2, "Fabric")
		k:box({ 1.22, 0.04, 0.05 }, { 0.62, 0.66, 0 }, nil, 2, "Fabric")
		k:box({ 0.05, 0.28, 0.05 }, { 1.22, 0.51, 0 }, nil, 2, "Fabric")
		k:cyl(0.06, 0.12, { 1.22, 0.36, 0 }, nil, 2, "Metal")
		k:cyl(0.32, 0.17, { 1.22, 0.17, 0 }, nil, 2, "Fabric")
	elseif v == "top" then
		k:cyl(0.08, 2.0, { 0, 0.04, 0 }, nil, 1)
		k:cyl(1.5, 1.3, { 0, 0.83, 0 }, nil, 1)
		k:cyl(0.3, 1.33, { 0, 0.3, 0 }, nil, 2, "Fabric")
	elseif v == "cowboy" then
		k:cyl(0.08, 1.8, { 0, 0.15, 0 }, nil, 1, "Fabric")
		k:box({ 0.6, 0.07, 1.6 }, { 1.05, 0.28, 0 }, { 0, 0, 28 }, 1, "Fabric")
		k:box({ 0.6, 0.07, 1.6 }, { -1.05, 0.28, 0 }, { 0, 0, -28 }, 1, "Fabric")
		k:box({ 1.5, 0.07, 0.5 }, { 0, 0.12, -1.0 }, { 8, 0, 0 }, 1, "Fabric")
		k:box({ 1.5, 0.07, 0.5 }, { 0, 0.12, 1.0 }, { -8, 0, 0 }, 1, "Fabric")
		k:cyl(0.75, 1.2, { 0, 0.55, 0 }, nil, 1, "Fabric")
		k:cyl(0.2, 1.23, { 0, 0.3, 0 }, nil, 2, "Fabric")
		k:wedge({ 1.2, 0.3, 0.6 }, { 0, 1.07, -0.3 }, nil, 1, "Fabric")
		k:wedge({ 1.2, 0.3, 0.6 }, { 0, 1.07, 0.3 }, { 0, 180, 0 }, 1, "Fabric")
		k:box({ 0.15, 0.15, 0.05 }, { 0, 0.3, -0.62 }, nil, 3, "Metal")
	elseif v == "wizard" then
		k:cyl(0.08, 1.4, { 0, 0.04, 0 }, nil, 1, "Fabric")
		ring(k, 8, 0.85, 0.04, 0.08, 0.6, 1, "Fabric", 22.5)
		local top = stack(k, 0, 0.08, 0, { { 0.35, 1.3 }, { 0.35, 1.1 }, { 0.35, 0.9 }, { 0.3, 0.7 }, { 0.3, 0.5 } }, 1, "Fabric")
		local tip = k:at({ 0, top - 0.05, 0 }, { 0, 0, -35 })
		tip:cyl(0.3, 0.36, { 0, 0.15, 0 }, nil, 1, "Fabric")
		tip:cyl(0.25, 0.22, { 0, 0.42, 0 }, nil, 1, "Fabric")
		tip:ball(0.2, { 0, 0.58, 0 }, 3, "Neon")
		k:cyl(0.12, 1.33, { 0, 0.2, 0 }, nil, 2, "Fabric")
		k:box({ 0.2, 0.2, 0.05 }, { 0.2, 0.9, -0.52 }, { -15, 0, 45 }, 3, "Neon")
		k:box({ 0.14, 0.14, 0.05 }, { -0.25, 1.3, -0.4 }, { -15, 0, 45 }, 3, "Neon")
		k:box({ 0.12, 0.12, 0.05 }, { 0.42, 0.5, -0.45 }, { -10, -30, 45 }, 3, "Neon")
	elseif v == "cap" then
		stack(k, 0, 0, 0, { { 0.3, 1.3 }, { 0.15, 1.18 }, { 0.12, 0.98 }, { 0.08, 0.66 } }, 1, "Fabric")
		k:cyl(0.06, 0.12, { 0, 0.68, 0 }, nil, 1, "Fabric")
		k:box({ 1.15, 0.06, 0.75 }, { 0, 0.08, -0.95 }, { -6, 0, 0 }, 2, "Fabric")
		k:box({ 0.3, 0.2, 0.04 }, { 0, 0.32, -0.66 }, nil, 3)
		k:box({ 0.5, 0.08, 0.06 }, { 0, 0.1, 0.65 }, nil, 2)
	elseif v == "helmet" then
		k:ball(1.6, { 0, 0.82, 0 }, 1)
		k:cyl(0.16, 1.35, { 0, 0.08, 0 }, nil, "nero")
		k:box({ 1.1, 0.45, 0.25 }, { 0, 0.92, -0.68 }, nil, "nero", "Glass")
		k:box({ 1.0, 0.4, 0.3 }, { 0, 0.4, -0.62 }, nil, 1)
		k:cyl(0.24, 1.63, { 0, 0.82, 0 }, { 0, 90, 90 }, 3)
		k:box({ 0.5, 0.06, 0.05 }, { 0, 0.4, -0.78 }, nil, "grigio_scuro")
	elseif v == "chef" then
		k:cyl(0.45, 1.25, { 0, 0.225, 0 }, nil, "bianco", "Fabric")
		for i = 0, 4 do
			k:at({ 0, 0, 0 }, { 0, i * 72, 0 }):ball(0.75, { 0, 0.75, -0.4 }, "bianco", "Fabric")
		end
		k:ball(0.95, { 0, 0.95, 0 }, "bianco", "Fabric")
		k:cyl(0.08, 1.27, { 0, 0.4, 0 }, nil, 3)
	elseif v == "pirate" then
		stack(k, 0, 0, 0, { { 0.45, 1.25 }, { 0.15, 1.05 }, { 0.1, 0.7 } }, 1, "Fabric")
		for i = 0, 2 do
			local s = k:at({ 0, 0, 0 }, { 0, 60 + i * 120, 0 })
			s:box({ 1.9, 0.6, 0.08 }, { 0, 0.4, -0.62 }, { -18, 0, 0 }, 1, "Fabric")
			s:box({ 1.9, 0.07, 0.1 }, { 0, 0.69, -0.72 }, { -18, 0, 0 }, 3, "Metal")
		end
		k:ball(0.3, { 0, 0.55, -0.62 }, "bianco")
		k:box({ 0.45, 0.07, 0.04 }, { 0, 0.38, -0.66 }, { 0, 0, 35 }, "bianco")
		k:box({ 0.45, 0.07, 0.04 }, { 0, 0.38, -0.66 }, { 0, 0, -35 }, "bianco")
	elseif v == "party" then
		local cols = { 1, 2, 1, 2, 1 }
		local list = { { 0.28, 1.0 }, { 0.28, 0.8 }, { 0.28, 0.62 }, { 0.28, 0.44 }, { 0.28, 0.26 } }
		local y = 0
		for i = 1, 5 do
			k:cyl(list[i][1], list[i][2], { 0, y + list[i][1] / 2, 0 }, nil, cols[i])
			y = y + list[i][1]
		end
		k:ball(0.4, { 0, y + 0.12, 0 }, 3, "Fabric")
		k:ball(0.12, { 0.3, 0.45, -0.3 }, 3)
		k:ball(0.1, { -0.25, 0.75, -0.2 }, 3)
	elseif v == "beanie" then
		k:cyl(0.32, 1.36, { 0, 0.16, 0 }, nil, 2, "Fabric")
		stack(k, 0, 0.32, 0, { { 0.25, 1.28 }, { 0.2, 1.14 }, { 0.15, 0.94 }, { 0.1, 0.64 } }, 1, "Fabric")
		k:ball(0.5, { 0, 1.15, 0 }, 3, "Fabric")
		k:box({ 0.3, 0.2, 0.04 }, { 0, 0.16, -0.69 }, nil, 3, "Fabric")
	elseif v == "viking" then
		stack(k, 0, 0, 0, { { 0.35, 1.4 }, { 0.22, 1.24 }, { 0.15, 1.0 }, { 0.1, 0.66 } }, 1, "Metal")
		k:cyl(0.2, 1.44, { 0, 0.12, 0 }, nil, 2, "Metal")
		k:box({ 0.2, 1.0, 0.12 }, { 0, 0.48, -0.68 }, nil, 2, "Metal")
		k:box({ 0.12, 0.82, 1.4 }, { 0, 0.5, 0 }, nil, 2, "Metal")
		horn(k, { 0.62, 0.45, 0 }, 1, 1.1, 0.32, "osso")
		horn(k, { -0.62, 0.45, 0 }, -1, 1.1, 0.32, "osso")
	elseif v == "crown_hat" then
		crownOn(k, 0.12, 0.66, 3)
		k:cyl(0.22, 1.5, { 0, 0.11, 0 }, nil, "bianco", "Fabric")
		k:ball(1.2, { 0, 0.55, 0 }, 1, "Fabric")
		k:cyl(0.14, 0.2, { 0, 1.18, 0 }, nil, 3, "Metal")
		k:ball(0.22, { 0, 1.3, 0 }, 3, "Metal")
	elseif v == "diving" then
		-- scafandro d'ottone: palla con tre oblo' tondi, collare con i bulloni, valvola in cima
		k:cyl(0.3, 2.0, { 0, 0.15, 0 }, nil, 1, "Metal")
		k:cyl(0.12, 1.5, { 0, 0.36, 0 }, nil, 2, "Metal")
		k:ball(1.7, { 0, 1.2, 0 }, 1, "Metal")
		for i = 0, 7 do
			local a = math.rad(i * 45 + 22.5)
			k:ball(0.16, { math.sin(a) * 0.95, 0.3, -math.cos(a) * 0.95 }, 3, "Metal")
		end
		k:cyl(0.2, 0.95, { 0, 1.15, -0.75 }, { 90, 0, 0 }, 2, "Metal")
		k:cyl(0.06, 0.72, { 0, 1.15, -0.86 }, { 90, 0, 0 }, "vetro", "Glass")
		k:box({ 0.06, 0.72, 0.04 }, { 0, 1.15, -0.88 }, nil, 2, "Metal")
		k:box({ 0.72, 0.06, 0.04 }, { 0, 1.15, -0.88 }, nil, 2, "Metal")
		for sx = -1, 1, 2 do
			k:cyl(0.2, 0.6, { sx * 0.78, 1.2, -0.05 }, { 0, 0, 90 }, 2, "Metal")
			k:cyl(0.06, 0.44, { sx * 0.89, 1.2, -0.05 }, { 0, 0, 90 }, "vetro", "Glass")
		end
		k:cyl(0.3, 0.3, { 0, 2.1, 0.1 }, nil, 2, "Metal")
		k:cyl(0.35, 0.18, { 0.1, 1.85, 0.75 }, { 0, 0, -60 }, 2, "Metal")
	elseif v == "helmet_brain" then
		-- casco leggipensieri: fascia di metallo con le lucine, cupola di vetro col cervello dentro, due antenne
		k:cyl(0.34, 1.6, { 0, 0.17, 0 }, nil, 1, "Metal")
		for i = 0, 3 do
			local a = math.rad(-45 + i * 30)
			k:box({ 0.16, 0.12, 0.06 }, { math.sin(a) * 0.8, 0.18, -math.cos(a) * 0.8 }, { 0, -math.deg(a), 0 }, 2, "Neon")
		end
		k:ball(1.04, { 0, 0.62, 0 }, "rosa")
		k:ball(0.72, { 0.24, 0.8, -0.05 }, "rosa")
		k:ball(0.72, { -0.24, 0.8, -0.05 }, "rosa")
		k:box({ 0.04, 0.4, 0.9 }, { 0, 1.0, 0 }, nil, "fucsia")
		k:ball(1.55, { 0, 0.62, 0 }, "vetro", "Glass", 0.6)
		for sx = -1, 1, 2 do
			local s = k:at({ sx * 0.62, 0.95, 0 }, { 0, 0, -sx * 28 })
			s:cyl(0.9, 0.06, { 0, 0.45, 0 }, nil, 1, "Metal")
			s:ball(0.2, { 0, 0.95, 0 }, 2, "Neon")
			k:cyl(0.16, 0.24, { sx * 0.8, 0.2, 0 }, { 0, 0, 90 }, 1, "Metal")
		end
		k:light({ 0, 1.2, 0 }, 2, 8, 1)
	elseif v == "space" then
		-- casco da astronauta: bianco e tondo, grande visiera dorata, anello del collo, lucine ai lati
		k:cyl(0.35, 1.7, { 0, 0.18, 0 }, nil, 3, "Metal")
		k:cyl(0.1, 1.8, { 0, 0.4, 0 }, nil, "grigio_scuro", "Metal")
		k:ball(1.9, { 0, 1.3, 0.04 }, 1)
		k:ball(1.55, { 0, 1.32, -0.3 }, "oro", "Metal")
		k:cyl(0.12, 1.15, { 0, 1.32, -0.6 }, { 90, 0, 0 }, 1)
		k:ball(1.38, { 0, 1.34, -0.38 }, "blu_notte", "Glass", 0.1)
		for sx = -1, 1, 2 do
			k:box({ 0.2, 0.42, 0.42 }, { sx * 0.92, 1.25, 0.05 }, nil, 1)
			k:box({ 0.06, 0.16, 0.2 }, { sx * 1.03, 1.3, -0.05 }, nil, "luce", "Neon")
		end
		k:box({ 0.5, 0.35, 0.3 }, { 0, 0.55, 0.85 }, nil, 3)
		k:cyl(0.5, 0.06, { 0.55, 2.3, 0.2 }, nil, "grigio_scuro", "Metal")
		k:ball(0.12, { 0.55, 2.56, 0.2 }, "rosso", "Neon")
	end
end

-- ========================================================================= SHOE
-- scarpa base: punta verso -Z
local function shoeBody(k, upper, sole, soleH)
	k:box({ 0.78, soleH, 0.93 }, { 0, soleH / 2, 0.46 }, nil, sole)
	k:box({ 0.78, soleH, 0.93 }, { 0, soleH / 2, -0.46 }, nil, sole)
	k:cyl(soleH, 0.78, { 0, soleH / 2, -0.85 }, nil, sole)
	k:box({ 0.72, 0.5, 1.0 }, { 0, soleH + 0.25, 0.4 }, nil, upper)
	k:box({ 0.72, 0.28, 0.75 }, { 0, soleH + 0.14, -0.45 }, nil, upper)
	k:cyl(0.28, 0.72, { 0, soleH + 0.14, -0.82 }, nil, upper)
	k:wedge({ 0.72, 0.22, 0.5 }, { 0, soleH + 0.39, -0.35 }, nil, upper)
	k:box({ 0.5, 0.04, 0.55 }, { 0, soleH + 0.5, 0.5 }, nil, "nero")
end

function R.shoe(k, p)
	local v = pick(p, { "shoe", "boot", "sneaker", "heel", "skate", "flipper" })
	if v == "shoe" then
		shoeBody(k, 1, "nero", 0.1)
		k:box({ 0.7, 0.18, 0.4 }, { 0, 0.09, 0.7 }, nil, "nero")
		for i = 0, 2 do
			k:box({ 0.4, 0.04, 0.05 }, { 0, 0.5 + i * 0.04, -0.4 + i * 0.13 }, { -24, 0, 0 }, 2)
		end
	elseif v == "boot" then
		shoeBody(k, 1, "nero", 0.15)
		k:box({ 0.74, 1.1, 0.85 }, { 0, 0.85, 0.42 }, nil, 1)
		k:box({ 0.8, 0.22, 0.9 }, { 0, 1.42, 0.42 }, nil, 2)
		k:box({ 0.7, 0.2, 0.4 }, { 0, 0.1, 0.7 }, nil, "nero")
		k:box({ 0.06, 0.12, 0.3 }, { 0.38, 0.9, 0.2 }, nil, 3, "Metal")
		k:box({ 0.76, 0.08, 0.86 }, { 0, 0.9, 0.42 }, nil, 2)
	elseif v == "sneaker" then
		shoeBody(k, 1, "bianco", 0.25)
		k:cyl(0.12, 0.74, { 0, 0.31, -0.82 }, nil, "bianco")
		k:box({ 0.5, 0.35, 0.12 }, { 0, 0.85, 0.05 }, { -20, 0, 0 }, 2)
		for sx = -1, 1, 2 do
			k:box({ 0.04, 0.12, 0.7 }, { sx * 0.37, 0.55, 0.15 }, { 30, 0, 0 }, 3)
			k:box({ 0.04, 0.12, 0.5 }, { sx * 0.37, 0.48, 0.3 }, { 30, 0, 0 }, 3)
		end
		for i = 0, 2 do
			k:box({ 0.45, 0.05, 0.06 }, { 0, 0.66 + i * 0.05, -0.4 + i * 0.14 }, { -24, 0, 0 }, "bianco")
		end
		k:box({ 0.3, 0.3, 0.1 }, { 0, 0.85, 0.92 }, nil, 3)
	elseif v == "heel" then
		k:box({ 0.5, 0.08, 0.7 }, { 0, 0.04, -0.55 }, nil, 2)
		k:box({ 0.5, 0.08, 1.15 }, { 0, 0.48, 0.25 }, { -38, 0, 0 }, 2)
		k:box({ 0.54, 0.1, 0.12 }, { 0, 0.55, 0.15 }, { -38, 0, 0 }, 1)
		k:box({ 0.52, 0.28, 0.55 }, { 0, 0.18, -0.55 }, nil, 1)
		k:wedge({ 0.52, 0.28, 0.35 }, { 0, 0.14, -1.0 }, { 0, 180, 0 }, 1)
		k:box({ 0.52, 0.32, 0.14 }, { 0, 0.98, 0.72 }, { -10, 0, 0 }, 1)
		k:box({ 0.06, 0.2, 0.7 }, { 0.26, 0.82, 0.4 }, { 30, 0, 0 }, 1)
		k:box({ 0.06, 0.2, 0.7 }, { -0.26, 0.82, 0.4 }, { 30, 0, 0 }, 1)
		k:cyl(0.82, 0.1, { 0, 0.41, 0.72 }, nil, 1)
		k:ball(0.12, { 0, 0.32, -0.83 }, 3)
	elseif v == "skate" then
		shoeBody(k:at({ 0, 0.42, 0 }), 1, "grigio_scuro", 0.1)
		k:box({ 0.74, 0.9, 0.85 }, { 0, 1.35, 0.42 }, nil, 1)
		k:box({ 0.8, 0.15, 0.9 }, { 0, 1.85, 0.42 }, nil, 2)
		k:box({ 0.4, 0.15, 1.6 }, { 0, 0.35, 0 }, nil, "argento", "Metal")
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				k:cyl(0.16, 0.42, { sx * 0.3, 0.21, sz * 0.6 }, { 0, 0, 90 }, 3)
			end
		end
		k:cyl(0.25, 0.28, { 0, 0.3, -1.05 }, nil, "gomma")
		for i = 0, 2 do
			k:box({ 0.6, 0.05, 0.06 }, { 0, 1.1 + i * 0.25, -0.02 }, nil, "bianco")
		end
	elseif v == "flipper" then
		k:box({ 0.8, 0.4, 0.9 }, { 0, 0.2, 0.6 }, nil, 1)
		k:box({ 0.6, 0.05, 0.4 }, { 0, 0.41, 0.75 }, nil, "nero")
		k:box({ 0.84, 0.3, 0.2 }, { 0, 0.32, 1.02 }, nil, 2)
		k:box({ 0.9, 0.06, 0.6 }, { 0, 0.05, -0.1 }, nil, 1, nil, 0.1)
		k:box({ 1.2, 0.06, 0.8 }, { 0, 0.04, -0.75 }, nil, 1, nil, 0.1)
		k:box({ 1.45, 0.06, 0.7 }, { 0, 0.03, -1.45 }, nil, 1, nil, 0.1)
		k:box({ 0.1, 0.12, 2.0 }, { 0.5, 0.08, -0.85 }, { 0, 8, 0 }, 2)
		k:box({ 0.1, 0.12, 2.0 }, { -0.5, 0.08, -0.85 }, { 0, -8, 0 }, 2)
	end
end

-- ====================================================================== CLOTHES
local function stand(k, h)
	k:cyl(0.12, 1.3, { 0, 0.06, 0 }, nil, "grigio_scuro", "Metal")
	k:cyl(h, 0.12, { 0, h / 2, 0 }, nil, "grigio_scuro", "Metal")
end

local function head(k, y)
	stand(k, y)
	k:cyl(0.4, 0.45, { 0, y, 0 }, nil, "grigio_chiaro")
	k:ball(1.2, { 0, y + 0.65, 0 }, "grigio_chiaro")
end

function R.clothes(k, p)
	local v = pick(p, { "shirt", "cape", "armor", "jacket", "dress", "scarf", "belt", "glasses", "mask", "toga", "boots_hero" })
	if v == "shirt" then
		stand(k, 2.0)
		k:box({ 1.8, 1.7, 0.8 }, { 0, 1.95, 0 }, nil, 1, "Fabric")
		k:box({ 0.6, 0.6, 0.72 }, { 1.12, 2.5, 0 }, { 0, 0, -35 }, 1, "Fabric")
		k:box({ 0.6, 0.6, 0.72 }, { -1.12, 2.5, 0 }, { 0, 0, 35 }, 1, "Fabric")
		k:box({ 0.62, 0.12, 0.74 }, { 1.27, 2.27, 0 }, { 0, 0, -35 }, 2, "Fabric")
		k:box({ 0.62, 0.12, 0.74 }, { -1.27, 2.27, 0 }, { 0, 0, 35 }, 2, "Fabric")
		k:cyl(0.06, 0.65, { 0, 2.8, 0 }, nil, 2, "Fabric")
		k:box({ 0.6, 0.6, 0.04 }, { 0, 2.0, -0.41 }, { 0, 0, 45 }, 3)
		k:box({ 1.82, 0.12, 0.82 }, { 0, 1.15, 0 }, nil, 2, "Fabric")
	elseif v == "cape" then
		stand(k, 2.9)
		k:box({ 1.5, 0.22, 0.7 }, { 0, 2.8, 0 }, nil, 1, "Fabric")
		k:box({ 1.5, 0.55, 0.08 }, { 0, 3.05, 0.4 }, { 15, 0, 0 }, 2, "Fabric")
		k:box({ 1.9, 2.5, 0.08 }, { 0, 1.6, 0.5 }, { 6, 0, 0 }, 1, "Fabric")
		k:box({ 1.8, 2.4, 0.04 }, { 0, 1.62, 0.44 }, { 6, 0, 0 }, 2, "Fabric")
		k:box({ 0.08, 2.4, 0.7 }, { 1.0, 1.65, 0.15 }, { 6, 25, -6 }, 1, "Fabric")
		k:box({ 0.08, 2.4, 0.7 }, { -1.0, 1.65, 0.15 }, { 6, -25, 6 }, 1, "Fabric")
		k:ball(0.22, { 0.35, 2.75, -0.36 }, 3, "Metal")
		k:ball(0.22, { -0.35, 2.75, -0.36 }, 3, "Metal")
		k:box({ 0.6, 0.05, 0.04 }, { 0, 2.75, -0.38 }, nil, 3, "Metal")
	elseif v == "armor" then
		stand(k, 1.5)
		k:box({ 1.6, 1.1, 0.8 }, { 0, 2.25, 0 }, nil, 1, "Metal")
		k:box({ 0.75, 1.0, 0.75 }, { 0, 2.25, -0.15 }, { 0, 45, 0 }, 1, "Metal")
		k:box({ 1.5, 0.25, 0.76 }, { 0, 1.6, 0 }, nil, 1, "Metal")
		k:box({ 1.4, 0.25, 0.72 }, { 0, 1.38, 0 }, nil, 1, "Metal")
		k:box({ 1.5, 0.15, 0.8 }, { 0, 1.2, 0 }, nil, 2, "Fabric")
		k:ball(0.15, { 0, 1.2, -0.42 }, 3, "Metal")
		for sx = -1, 1, 2 do
			k:ball(0.85, { sx * 0.95, 2.7, 0 }, 1, "Metal")
			k:cyl(0.12, 0.95, { sx * 0.95, 2.45, 0 }, nil, 2, "Metal")
			k:box({ 0.6, 0.6, 0.08 }, { sx * 0.4, 0.88, -0.32 }, { 0, 0, sx * 6 }, 1, "Metal")
		end
		k:cyl(0.3, 0.7, { 0, 2.9, 0 }, nil, 2, "Metal")
	elseif v == "jacket" then
		stand(k, 1.2)
		k:box({ 1.8, 1.9, 0.85 }, { 0, 2.0, 0 }, nil, 1, "Fabric")
		k:box({ 0.5, 1.6, 0.05 }, { 0, 2.2, -0.44 }, nil, "bianco", "Fabric")
		k:box({ 0.25, 0.9, 0.06 }, { 0.32, 2.45, -0.45 }, { 0, 0, -18 }, 2, "Fabric")
		k:box({ 0.25, 0.9, 0.06 }, { -0.32, 2.45, -0.45 }, { 0, 0, 18 }, 2, "Fabric")
		k:box({ 1.2, 0.4, 0.4 }, { 0, 2.95, 0.25 }, nil, 2, "Fabric")
		for sx = -1, 1, 2 do
			k:box({ 0.5, 1.8, 0.55 }, { sx * 1.12, 1.95, 0 }, { 0, 0, sx * 6 }, 1, "Fabric")
			k:box({ 0.52, 0.2, 0.57 }, { sx * 1.2, 1.12, 0 }, { 0, 0, sx * 6 }, 2, "Fabric")
			k:box({ 0.45, 0.06, 0.04 }, { sx * 0.55, 1.5, -0.44 }, nil, 2, "Fabric")
			k:ball(0.1, { sx * 0.32, 1.6, -0.45 }, 3, "Metal")
		end
		k:ball(0.1, { 0.32, 1.9, -0.45 }, 3, "Metal")
		k:ball(0.1, { -0.32, 1.9, -0.45 }, 3, "Metal")
	elseif v == "dress" then
		stand(k, 2.0)
		k:box({ 1.2, 0.9, 0.7 }, { 0, 2.45, 0 }, nil, 1, "Fabric")
		k:box({ 0.12, 0.45, 0.1 }, { 0.4, 3.1, 0 }, nil, 1, "Fabric")
		k:box({ 0.12, 0.45, 0.1 }, { -0.4, 3.1, 0 }, nil, 1, "Fabric")
		k:cyl(0.16, 1.15, { 0, 1.98, 0 }, nil, 3, "Fabric")
		stack(k, 0, 0.3, 0, { { 0.4, 2.3 }, { 0.4, 2.0 }, { 0.4, 1.65 }, { 0.5, 1.25 } }, 1, "Fabric")
		k:cyl(0.12, 2.32, { 0, 0.36, 0 }, nil, 2, "Fabric")
		k:ball(0.3, { 0, 2.0, -0.58 }, 3, "Fabric")
	elseif v == "scarf" then
		stand(k, 1.8)
		k:box({ 1.5, 0.7, 0.7 }, { 0, 2.1, 0 }, nil, "grigio_chiaro")
		k:cyl(0.5, 0.45, { 0, 2.7, 0 }, nil, "grigio_chiaro")
		k:ball(0.9, { 0, 3.3, 0 }, "grigio_chiaro")
		ring(k, 8, 0.32, 2.62, 0.32, 0.18, 1, "Fabric")
		k:box({ 0.35, 1.3, 0.12 }, { 0.18, 1.95, -0.45 }, { 0, 0, -6 }, 1, "Fabric")
		k:box({ 0.35, 1.0, 0.12 }, { -0.22, 2.05, -0.5 }, { 0, 0, 10 }, 1, "Fabric")
		k:box({ 0.37, 0.12, 0.14 }, { 0.15, 1.6, -0.45 }, { 0, 0, -6 }, 2, "Fabric")
		k:box({ 0.37, 0.12, 0.14 }, { -0.19, 1.75, -0.5 }, { 0, 0, 10 }, 2, "Fabric")
		k:box({ 0.35, 0.12, 0.13 }, { 0.12, 1.32, -0.45 }, { 0, 0, -6 }, 2, "Fabric")
		k:box({ 0.35, 0.12, 0.13 }, { -0.15, 1.58, -0.5 }, { 0, 0, 10 }, 2, "Fabric")
	elseif v == "belt" then
		stand(k, 1.0)
		k:cyl(1.0, 1.4, { 0, 1.5, 0 }, nil, "grigio_chiaro")
		ring(k, 12, 0.72, 1.5, 0.25, 0.08, 1, "Fabric")
		k:box({ 0.45, 0.4, 0.06 }, { 0, 1.5, -0.78 }, nil, 3, "Metal")
		k:box({ 0.3, 0.26, 0.04 }, { 0, 1.5, -0.8 }, nil, 1, "Fabric")
		k:box({ 0.04, 0.4, 0.04 }, { 0, 1.5, -0.83 }, nil, 3, "Metal")
		k:box({ 0.4, 0.24, 0.06 }, { -0.35, 1.38, -0.8 }, { 0, 0, 20 }, 1, "Fabric")
	elseif v == "glasses" then
		head(k, 2.0)
		for sx = -1, 1, 2 do
			k:cyl(0.06, 0.48, { sx * 0.28, 2.75, -0.6 }, { 90, 0, 0 }, 1, "Metal")
			k:cyl(0.04, 0.38, { sx * 0.28, 2.75, -0.63 }, { 90, 0, 0 }, "nero", "Glass")
			k:box({ 0.05, 0.06, 0.65 }, { sx * 0.52, 2.78, -0.3 }, nil, 1, "Metal")
		end
		k:box({ 0.12, 0.05, 0.05 }, { 0, 2.8, -0.6 }, nil, 1, "Metal")
	elseif v == "mask" then
		head(k, 2.0)
		k:cyl(0.14, 1.0, { 0, 2.62, -0.52 }, { 90, 0, 0 }, 1)
		k:cyl(0.06, 0.24, { 0.2, 2.75, -0.6 }, { 90, 0, 0 }, "nero")
		k:cyl(0.06, 0.24, { -0.2, 2.75, -0.6 }, { 90, 0, 0 }, "nero")
		k:box({ 0.3, 0.06, 0.04 }, { 0, 2.35, -0.6 }, nil, "nero")
		k:box({ 0.1, 0.25, 0.04 }, { 0.3, 2.5, -0.6 }, { 0, 0, 20 }, 3)
		k:box({ 0.1, 0.25, 0.04 }, { -0.3, 2.5, -0.6 }, { 0, 0, -20 }, 3)
		ring(k, 10, 0.6, 2.75, 0.1, 0.06, 2)
	elseif v == "toga" then
		-- veste lunga fino a terra, drappo di traverso con la fascia, spilla sulla spalla, corona d'alloro
		head(k, 2.95)
		stack(k, 0, 0.2, 0, { { 0.7, 1.55 }, { 0.7, 1.42 }, { 0.7, 1.3 }, { 0.45, 1.2 } }, 1, "Fabric")
		k:box({ 1.75, 0.38, 0.9 }, { 0, 2.62, 0 }, nil, 1, "Fabric")
		k:box({ 0.5, 2.7, 0.1 }, { 0.05, 1.75, -0.7 }, { 0, 0, -28 }, 1, "Fabric")
		k:box({ 0.12, 2.7, 0.12 }, { -0.2, 1.75, -0.74 }, { 0, 0, -28 }, 2, "Fabric")
		k:box({ 0.32, 2.4, 0.75 }, { -0.85, 1.5, 0 }, { 0, 0, 3 }, 1, "Fabric")
		k:box({ 0.34, 0.12, 0.77 }, { -0.79, 0.35, 0 }, { 0, 0, 3 }, 2, "Fabric")
		k:cyl(0.12, 1.57, { 0, 0.26, 0 }, nil, 2, "Fabric")
		k:ball(0.24, { -0.55, 2.72, -0.45 }, 3, "Metal")
		for i = 0, 9 do
			local a = i * 32 + 36
			k:at({ 0, 3.75, 0 }, { 0, a, 0 }):box({ 0.12, 0.2, 0.3 }, { 0, 0, -0.58 }, { 30, 0, 0 }, 3, "Metal")
		end
	elseif v == "boots_hero" then
		-- paio di stivali da supereroe alti al ginocchio: risvolto a punta davanti, suola, stemmino a rombo
		for sx = -1, 1, 2 do
			local b = k:at({ sx * 0.55, 0, 0 }, { 0, sx * -6, 0 })
			b:box({ 0.82, 0.16, 1.45 }, { 0, 0.08, -0.25 }, nil, 2)
			b:box({ 0.76, 0.46, 0.95 }, { 0, 0.39, -0.3 }, nil, 1)
			b:cyl(0.46, 0.76, { 0, 0.39, -0.78 }, nil, 1)
			b:box({ 0.8, 1.7, 0.85 }, { 0, 1.15, 0.22 }, nil, 1)
			b:box({ 0.94, 0.3, 0.98 }, { 0, 2.05, 0.22 }, nil, 2)
			b:wedge({ 0.94, 0.4, 0.45 }, { 0, 2.4, -0.04 }, { 0, 180, 0 }, 2)
			b:box({ 0.26, 0.26, 0.04 }, { 0, 1.35, -0.22 }, { 0, 0, 45 }, 3, "Neon")
		end
	end
end

-- ========================================================================= HAIR
-- pezzo di pelo da a a b nel piano XY (z = a[3]): cilindro con la pallina in fondo
local function tuft(k, a, b, d, color, mat)
	local dx, dy = b[1] - a[1], b[2] - a[2]
	local len = math.sqrt(dx * dx + dy * dy)
	k:cyl(len, d, { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, a[3] or 0 }, { 0, 0, math.deg(math.atan2(dy, dx)) - 90 }, color, mat)
	k:ball(d, { b[1], b[2], a[3] or 0 }, color, mat)
end

-- baffoni a manubrio larghi 2.4: due ciuffi al centro, braccia che si assottigliano e si arricciano in su
local function moustache(k, y, z, color, s)
	s = s or 1
	for sx = -1, 1, 2 do
		local pts = { { 0.18, 0.08 }, { 0.5, -0.02 }, { 0.82, 0.0 }, { 1.05, 0.14 }, { 1.12, 0.36 }, { 0.98, 0.46 } }
		local ds = { 0.5, 0.42, 0.32, 0.24, 0.18, 0.14 }
		k:ball(0.52 * s, { sx * 0.18 * s, y + 0.08 * s, z }, color, "Fabric")
		for i = 1, #pts - 1 do
			tuft(k, { sx * pts[i][1] * s, y + pts[i][2] * s, z }, { sx * pts[i + 1][1] * s, y + pts[i + 1][2] * s }, ds[i + 1] * s, color, "Fabric")
		end
	end
end

function R.hair(k, p)
	local v = pick(p, { "moustache", "beard", "curl", "wig" })
	if v == "beard" then
		-- barba finta: basette ai lati, batuffoli che scendono a punta sul mento, bocca e baffi (2), elastico
		for sx = -1, 1, 2 do
			k:ball(0.5, { sx * 0.85, 1.95, 0.05 }, 1, "Fabric")
			k:ball(0.56, { sx * 0.85, 1.6, 0 }, 1, "Fabric")
			k:box({ 0.06, 0.06, 0.9 }, { sx * 0.9, 2.05, 0.5 }, nil, "nero")
		end
		local rows = { { 1.25, 5, 0.62 }, { 0.9, 4, 0.6 }, { 0.58, 3, 0.56 }, { 0.32, 2, 0.48 }, { 0.2, 1, 0.4 } }
		for r = 1, #rows do
			local y, n, d = rows[r][1], rows[r][2], rows[r][3]
			for i = 1, n do
				local x = (i - (n + 1) / 2) * 0.4
				k:ball(d, { x, y, ((i + r) % 2) * 0.06 }, 1, "Fabric")
			end
		end
		k:ball(1.3, { 0, 1.75, 0.3 }, "pelle") -- viso dietro la barba
		k:ball(0.3, { 0, 1.72, -0.36 }, "pelle")
		k:ball(0.12, { -0.24, 2.0, -0.24 }, "nero")
		k:ball(0.12, { 0.24, 2.0, -0.24 }, "nero")
		k:box({ 0.45, 0.12, 0.05 }, { 0, 1.36, -0.32 }, nil, "nero")
		moustache(k, 1.47, -0.22, 2, 0.55)
	elseif v == "curl" then
		-- ricciolo a spirale (come una molla schiacciata in piedi): gambo e spirale che si stringe
		k:cyl(0.12, 0.6, { 0, 0.06, 0 }, nil, 2, "Fabric")
		local prev = { 0, 0.1, 0 }
		local n = 16
		for i = 0, n do
			local t = i / n
			local a = math.rad(-90 + t * 600)
			local r = 0.62 * (1 - t * 0.8)
			local pt = { r * math.cos(a) + 0.05, 0.78 + r * math.sin(a) }
			if i > 0 then
				tuft(k, prev, pt, 0.28 * (1 - t * 0.45), 1, "Fabric")
			end
			prev = { pt[1], pt[2], 0 }
		end
	elseif v == "wig" then
		-- parrucca riccia (afro) sulla testa del manichino
		head(k, 0.7)
		k:ball(1.9, { 0, 1.95, 0.35 }, 1, "Fabric")
		for i = 0, 9 do
			if i < 4 or i > 6 then
				local a = math.rad(i * 36)
				k:ball(0.75, { math.sin(a) * 0.85, 1.35 + (i % 2) * 0.25, math.cos(a) * 0.85 + 0.15 }, 1, "Fabric")
			end
		end
		for i = 0, 4 do
			local a = math.rad(i * 72 + 20)
			k:ball(0.7, { math.sin(a) * 0.55, 2.6, math.cos(a) * 0.55 + 0.35 }, 2, "Fabric")
		end
	else
		-- baffoni a manubrio
		moustache(k, 0.24, 0, 1)
	end
end

-- ========================================================================= COIN
local function dollar(k, x, y, z, s, color)
	k:box({ 0.06 * s, 0.9 * s, 0.04 }, { x, y, z }, nil, color)
	for i = -1, 1 do
		k:box({ 0.4 * s, 0.08 * s, 0.04 }, { x, y + i * 0.3 * s, z - 0.01 }, nil, color)
	end
	k:box({ 0.08 * s, 0.3 * s, 0.04 }, { x + 0.16 * s, y + 0.15 * s, z - 0.01 }, nil, color)
	k:box({ 0.08 * s, 0.3 * s, 0.04 }, { x - 0.16 * s, y - 0.15 * s, z - 0.01 }, nil, color)
end

function R.coin(k, p)
	local v = pick(p, { "coin", "bag", "bill", "card", "diamond", "chest_small" })
	if v == "coin" then
		k:cyl(0.15, 1.0, { 0, 0.5, 0 }, { 90, 0, 0 }, 1, "Metal")
		k:cyl(0.18, 0.78, { 0, 0.5, 0 }, { 90, 0, 0 }, 2, "Metal")
		k:box({ 0.28, 0.28, 0.2 }, { 0, 0.5, 0 }, { 0, 0, 45 }, 1, "Metal")
		for i = 0, 2 do
			k:cyl(0.1, 0.8, { 0.85, 0.05 + i * 0.1, 0.2 }, nil, 1, "Metal")
		end
		k:sparkles({ 0, 0.6, 0 }, "giallo_chiaro")
	elseif v == "bag" then
		k:ball(1.3, { 0, 0.6, 0 }, 1, "Fabric")
		k:ball(0.95, { 0, 1.0, 0 }, 1, "Fabric")
		k:cyl(0.3, 0.42, { 0, 1.45, 0 }, nil, 1, "Fabric")
		k:cyl(0.1, 0.5, { 0, 1.42, 0 }, nil, 2, "Fabric")
		k:cyl(0.15, 0.7, { 0, 1.65, 0 }, nil, 1, "Fabric")
		k:ball(0.25, { 0.15, 1.75, 0.1 }, 1, "Fabric")
		dollar(k, 0, 0.65, -0.64, 0.7, 3)
		k:cyl(0.06, 0.4, { 0.6, 0.03, -0.4 }, nil, "oro", "Metal")
		k:cyl(0.06, 0.4, { 0.65, 0.09, -0.35 }, nil, "oro", "Metal")
	elseif v == "bill" then
		k:box({ 1.6, 0.4, 0.75 }, { 0, 0.2, 0 }, nil, 1)
		k:box({ 0.3, 0.42, 0.77 }, { 0, 0.2, 0 }, nil, "bianco")
		k:cyl(0.02, 0.3, { -0.5, 0.41, 0 }, nil, 2)
		k:cyl(0.02, 0.3, { 0.5, 0.41, 0 }, nil, 2)
		local b = k:at({ 0, 0.42, -0.1 }, { -30, 0, 0 })
		b:box({ 1.6, 0.75, 0.02 }, { 0, 0.3, -0.05 }, nil, 1)
		b:cyl(0.02, 0.36, { 0, 0.3, -0.07 }, { 90, 0, 0 }, 2)
		b:box({ 1.4, 0.6, 0.02 }, { 0, 0.3, -0.06 }, nil, 2, nil, 0.7)
	elseif v == "card" then
		k:box({ 0.9, 0.12, 0.5 }, { 0, 0.06, 0 }, nil, "grigio_scuro")
		local c = k:at({ 0, 0.1, 0 }, { 10, 0, 0 })
		c:box({ 1.4, 0.9, 0.05 }, { 0, 0.45, 0 }, nil, 1)
		c:box({ 0.24, 0.18, 0.02 }, { -0.4, 0.5, -0.035 }, nil, "oro", "Metal")
		for i = 0, 3 do
			c:box({ 0.22, 0.06, 0.02 }, { -0.45 + i * 0.3, 0.26, -0.035 }, nil, "bianco")
		end
		c:cyl(0.02, 0.22, { 0.4, 0.13 + 0.0, -0.035 }, { 90, 0, 0 }, "rosso")
		c:cyl(0.02, 0.22, { 0.52, 0.13, -0.038 }, { 90, 0, 0 }, "giallo")
		c:box({ 1.4, 0.16, 0.02 }, { 0, 0.68, 0.035 }, nil, "nero")
		c:box({ 0.5, 0.06, 0.02 }, { -0.3, 0.75, -0.035 }, nil, 2)
	elseif v == "diamond" then
		k:box({ 1.4, 0.3, 1.4 }, { 0, 0.15, 0 }, nil, 2, "Fabric")
		for sx = -1, 1, 2 do
			for sz = -1, 1, 2 do
				k:ball(0.15, { sx * 0.68, 0.3, sz * 0.68 }, 3, "Fabric")
			end
		end
		cutGem(k, 0.15, 0.55, 0.3, 0.55, 8, 1, "Glass")
		k:sparkles({ 0, 0.9, 0 }, "bianco")
	elseif v == "chest_small" then
		k:box({ 1.4, 0.7, 0.9 }, { 0, 0.35, 0 }, nil, "legno", "Wood")
		k:cyl(1.4, 0.9, { 0, 0.7, 0 }, { 0, 0, 90 }, "legno", "Wood")
		for i = -1, 1, 2 do
			k:box({ 0.12, 0.72, 0.94 }, { i * 0.5, 0.36, 0 }, nil, 1, "Metal")
			k:cyl(0.12, 0.94, { i * 0.5, 0.7, 0 }, { 0, 0, 90 }, 1, "Metal")
		end
		k:box({ 1.44, 0.1, 0.94 }, { 0, 0.7, 0 }, nil, 1, "Metal")
		k:box({ 0.25, 0.3, 0.06 }, { 0, 0.62, -0.47 }, nil, 1, "Metal")
		k:box({ 0.06, 0.1, 0.04 }, { 0, 0.58, -0.51 }, nil, "nero")
	end
end

-- ========================================================================== GEM
function R.gem(k, p)
	local v = pick(p, { "gem", "ruby", "emerald", "sapphire", "amethyst", "pearl", "shell", "conch", "spiral" })
	if v == "gem" then
		cutGem(k, 0, 0.5, 0.25, 0.5, 8, 1, "Glass")
		k:sparkles({ 0, 0.6, 0 }, 1)
	elseif v == "ruby" then
		-- cuore
		local c = "rosso"
		k:ball(0.6, { 0.22, 0.78, 0 }, c, "Glass")
		k:ball(0.6, { -0.22, 0.78, 0 }, c, "Glass")
		k:box({ 0.62, 0.62, 0.42 }, { 0, 0.47, 0 }, { 0, 0, 45 }, c, "Glass")
		k:ball(0.2, { 0.2, 0.85, -0.22 }, "bianco", "Neon", 0.4)
		k:sparkles({ 0, 0.7, 0 }, c)
	elseif v == "emerald" then
		-- taglio a gradini, rettangolare
		local c = "verde"
		k:box({ 0.5, 0.12, 0.3 }, { 0, 0.06, 0 }, nil, c, "Glass")
		k:box({ 0.75, 0.15, 0.45 }, { 0, 0.19, 0 }, nil, c, "Glass")
		k:box({ 1.0, 0.18, 0.62 }, { 0, 0.35, 0 }, nil, c, "Glass")
		k:box({ 0.85, 0.12, 0.52 }, { 0, 0.5, 0 }, nil, c, "Glass")
		k:box({ 0.65, 0.1, 0.38 }, { 0, 0.6, 0 }, nil, c, "Glass")
		k:sparkles({ 0, 0.5, 0 }, c)
	elseif v == "sapphire" then
		-- goccia
		local c = "blu"
		k:ball(0.75, { 0, 0.38, 0 }, c, "Glass")
		stack(k, 0, 0.55, 0, { { 0.18, 0.62 }, { 0.18, 0.46 }, { 0.16, 0.3 }, { 0.14, 0.15 } }, c, "Glass")
		k:sparkles({ 0, 0.6, 0 }, c)
	elseif v == "amethyst" then
		local c = "viola"
		k:box({ 1.0, 0.3, 0.8 }, { 0, 0.15, 0 }, { 0, 20, 0 }, "pietra", "Slate")
		crystal(k, { 0, 0.2, 0 }, { 0, 45, 0 }, 0.3, 0.45, c, "Glass")
		crystal(k, { 0.25, 0.2, 0.05 }, { 0, 10, -30 }, 0.22, 0.35, c, "Glass")
		crystal(k, { -0.25, 0.2, -0.05 }, { 10, 60, 32 }, 0.24, 0.3, c, "Glass")
		crystal(k, { 0.05, 0.2, -0.25 }, { -30, 30, 0 }, 0.2, 0.28, c, "Glass")
	elseif v == "pearl" then
		k:cyl(0.16, 1.3, { 0, 0.08, 0 }, nil, "conchiglia")
		k:cyl(0.08, 1.1, { 0, 0.18, 0 }, nil, "rosa_chiaro")
		local lid = k:at({ 0, 0.16, 0.6 }, { 70, 0, 0 })
		lid:cyl(0.12, 1.3, { 0, 0, -0.62 }, nil, "conchiglia")
		lid:box({ 0.1, 0.06, 1.1 }, { 0, -0.08, -0.6 }, nil, "rosa_chiaro")
		lid:box({ 0.08, 0.06, 1.0 }, { 0.3, -0.08, -0.6 }, { 0, 15, 0 }, "rosa_chiaro")
		lid:box({ 0.08, 0.06, 1.0 }, { -0.3, -0.08, -0.6 }, { 0, -15, 0 }, "rosa_chiaro")
		k:ball(0.5, { 0, 0.45, -0.05 }, "bianco")
		k:sparkles({ 0, 0.5, 0 }, "bianco")
	elseif v == "shell" then
		-- capasanta: ventaglio di costole dalla cerniera in basso, con le due orecchiette
		local f = k:at({ 0, 0.1, 0 }, { -15, 0, 0 })
		for i = -3, 3 do
			local c = 1
			if i % 2 ~= 0 then
				c = 2
			end
			f:at({ 0, 0, 0 }, { 0, 0, i * 19 }):box({ 0.24 + (3 - math.abs(i)) * 0.015, 0.95, 0.1 + (3 - math.abs(i)) * 0.02 }, { 0, 0.5, 0 }, nil, c)
		end
		f:box({ 0.5, 0.18, 0.1 }, { 0, 0.04, 0 }, nil, 1)
		f:wedge({ 0.08, 0.2, 0.2 }, { 0.3, 0.1, 0 }, { 0, -90, 0 }, 1)
		f:wedge({ 0.08, 0.2, 0.2 }, { -0.3, 0.1, 0 }, { 0, 90, 0 }, 1)
		k:box({ 0.5, 0.1, 0.4 }, { 0, 0.05, 0.12 }, nil, 2)
	elseif v == "conch" then
		-- conchiglia tritone sdraiata: spira a punta verso +X con i bitorzoli, canale verso -X, labbro rosa davanti
		local c = k:at({ 0, 0.55, 0 }, { 0, 0, -90 })
		c:ball(1.1, { 0, 0, 0 }, 1)
		c:ball(0.85, { 0, -0.35, 0.02 }, 1)
		local y = 0.35
		local list = { { 0.18, 0.72 }, { 0.16, 0.52 }, { 0.14, 0.34 }, { 0.12, 0.16 } }
		for i = 1, #list do
			c:cyl(list[i][1], list[i][2], { 0, y + list[i][1] / 2, 0 }, nil, 1)
			y = y + list[i][1]
		end
		for i = 0, 4 do
			local a = math.rad(i * 72 + 40)
			c:ball(0.22, { math.sin(a) * 0.45, 0.3, math.cos(a) * 0.45 }, 1)
		end
		c:cyl(0.3, 0.4, { 0, -0.75, 0.02 }, nil, 1)
		c:cyl(0.22, 0.22, { 0, -0.98, 0.04 }, nil, 1)
		c:ball(0.8, { 0.08, -0.3, -0.22 }, 2)
		c:ball(0.5, { 0.08, -0.3, -0.4 }, "rosa_chiaro")
		c:ball(0.62, { -0.18, -0.3, -0.18 }, 1)
	elseif v == "spiral" then
		-- spirale piatta (nautilo, ammonite) in piedi, con le strisce e la bocca davanti
		local n = 18
		for i = 0, n - 1 do
			local t = i * 0.45
			local r = 0.06 * math.exp(0.25 * t)
			local d = 0.05 + r * 0.5
			local c = 1
			if i % 3 == 1 then
				c = 2
			end
			k:ball(d, { r * math.cos(t), 0.62 + r * math.sin(t), 0 }, c)
		end
		local tE = n * 0.45
		local rE = 0.06 * math.exp(0.25 * tE)
		k:cyl(0.1, 0.36, { rE * math.cos(tE) * 0.97, 0.62 + rE * math.sin(tE) * 0.97, -0.02 }, { 0, 0, math.deg(tE) }, 2)
		k:cyl(0.1, 0.14, { 0, 0.62, 0 }, { 90, 0, 0 }, 2)
	end
end

return R
