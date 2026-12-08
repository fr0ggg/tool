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
	local v = pick(p, { "box", "crate", "gift", "cardboard", "tnt", "present_big" })
	if v == "box" then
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
	local v = pick(p, { "bottle", "potion", "milk", "ketchup", "jar", "flask" })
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
	local v = pick(p, { "wardrobe", "bookshelf", "fridge", "vending", "arcade", "locker", "oven", "washer", "dishwasher" })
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

return R
