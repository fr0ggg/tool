--[[
	Ricette dei modelli: CREATURE 2  (biped, dragon, dino, blob, golem, monster).
	Convenzione: il Root e' al centro della base (fra i piedi), la creatura sta sopra y = 0,
	+Y e' su, la faccia/il muso guarda verso -Z.
	Arti animabili con k:joint: LegL LegR ArmL ArmR (bipedi), LegFL LegFR LegBL LegBR (quadrupedi),
	WingL WingR, Tail, Head, Jaw.

	BIPEDI: un umanoide parametrico (body) + pezzi di vestito (helper) per ogni variante.
	Tutto e' disegnato a "unita' umane" (un umano e' alto ~5) dentro un kit scalato (wrap):
	giganti e bambini cambiano solo la scala e le proporzioni.
]]

local R = {}

-- kit "scalato": stessi metodi del kit, con misure e posizioni moltiplicate per s
local function wrap(k, s)
	local w = {}
	local function v(t)
		if t == nil then
			return nil
		end
		return { t[1] * s, t[2] * s, t[3] * s }
	end
	function w:box(size, pos, rot, c, m, t)
		return k:box(v(size), v(pos), rot, c, m, t)
	end
	function w:ball(d, pos, c, m, t)
		return k:ball(d * s, v(pos), c, m, t)
	end
	function w:cyl(len, d, pos, rot, c, m, t)
		return k:cyl(len * s, d * s, v(pos), rot, c, m, t)
	end
	function w:wedge(size, pos, rot, c, m, t)
		return k:wedge(v(size), v(pos), rot, c, m, t)
	end
	function w:cwedge(size, pos, rot, c, m, t)
		return k:cwedge(v(size), v(pos), rot, c, m, t)
	end
	function w:at(pos, rot)
		return wrap(k:at(v(pos), rot), s)
	end
	function w:joint(name, pos, rot)
		return wrap(k:joint(name, v(pos), rot), s)
	end
	function w:mark(name, pos, rot)
		return k:mark(name, v(pos), rot)
	end
	function w:light(pos, c, range, b)
		return k:light(v(pos), c, (range or 10) * s, b)
	end
	function w:fire(pos, size, c)
		return k:fire(v(pos), (size or 3) * s, c)
	end
	function w:smoke(pos, size, c)
		return k:smoke(v(pos), (size or 2) * s, c)
	end
	function w:sparkles(pos, c)
		return k:sparkles(v(pos), c)
	end
	return w
end

-- triangolo rettangolo piatto nel piano XY (spessore th lungo Z) fatto con un cuneo.
-- corner = dove sta l'angolo retto: "bl" (basso-sinistra), "br", "tl", "tr"; w = larghezza (X), h = altezza (Y)
local function tri(k, cx, cy, cz, w, h, th, corner, c, m, t)
	local rot = { 0, 90, 0 }
	if corner == "bl" then
		rot = { 0, -90, 0 }
	elseif corner == "tr" then
		rot = { 180, 90, 0 }
	elseif corner == "tl" then
		rot = { 180, -90, 0 }
	end
	return k:wedge({ th, h, w }, { cx, cy, cz }, rot, c, m, t)
end

--=====================================================================================
-- UMANOIDE PARAMETRICO
--=====================================================================================
--[[ opzioni (tutte facoltative):
	sc scala  bw larghezza  leg/tor/arm lunghezza gambe/busto/braccia  hs testa  hwide hdeep
	deep profondita' busto  armW armD  legW  lift (sollevato da terra)
	skin shirt sleeve("long"/"short"/"none") sleeveL sleeveR sleeveC armLC armRC glove pants shoes shoeH shoeW shoeL
	mat smat pmat shoeMat tr   head("box"/"ball"/"none") eyes(false) eyeC eyeMat mouth
	legBands = { {frazione, colore, larghezza, materiale}, ... }  noLegs  torso(false)
	armRotL armRotR armFwd  neckY neckZ
]]
local function body(k0, o)
	o = o or {}
	local s = o.sc or 1
	local k = wrap(k0, s)
	if o.lift then
		k = k:at({ 0, o.lift, 0 })
	end
	local bw = o.bw or 1
	local B = { k = k, o = o }
	B.ll = 2 * (o.leg or 1)
	B.th = 2 * (o.tor or 1)
	B.tw = 2 * bw
	B.td = (1 + (bw - 1) * 0.6) * (o.deep or 1)
	B.aw = (1 + (bw - 1) * 0.7) * (o.armW or 1)
	B.ad = B.aw * (o.armD or 1)
	B.al = 2 * (o.arm or 1)
	B.hs = 1.15 * (o.hs or 1)
	B.hw = B.hs * (o.hwide or 1)
	B.hd = B.hs * (o.hdeep or 1)
	B.lw = B.tw * 0.47 * (o.legW or 1)
	B.hipY = B.ll
	B.sy = B.ll + B.th
	B.ax = B.tw / 2 + B.aw / 2 + 0.02
	B.lx = B.tw / 4
	B.hcy = B.hs / 2 + 0.03
	B.ht = B.hcy + B.hs / 2
	B.hf = -B.hd / 2
	B.skin = o.skin or "pelle"
	B.hand = { 0, -B.al + 0.3, 0 }
	B.handY = (o.lift or 0) + B.sy - 0.05 - B.al + 0.3
	local tr = o.tr
	local shirt = o.shirt or 1
	if o.torso ~= false then
		k:box({ B.tw, B.th, B.td }, { 0, B.hipY + B.th / 2, 0 }, nil, shirt, o.mat, tr)
	end
	-- testa
	local hk = k:joint("Head", { 0, B.sy + (o.neckY or 0), o.neckZ or 0 })
	B.hk = hk
	local ball = o.head == "ball"
	if ball then
		hk:ball(B.hs * 1.12, { 0, B.hcy, 0 }, B.skin, o.smat, tr)
	elseif o.head ~= "none" then
		hk:box({ B.hw, B.hs, B.hd }, { 0, B.hcy, 0 }, nil, B.skin, o.smat, tr)
	end
	if o.eyes ~= false then
		local ex = B.hw * 0.2
		local ey = B.hcy + B.hs * 0.08
		local ez = B.hf - 0.02
		if ball then
			local r = B.hs * 0.56
			ez = -math.sqrt(math.max(0.01, r * r - ex * ex - (ey - B.hcy) * (ey - B.hcy))) - 0.01
		end
		for i = -1, 1, 2 do
			hk:box({ 0.16, 0.24, 0.06 }, { i * ex, ey, ez }, nil, o.eyeC or "nero", o.eyeMat)
		end
	end
	if o.mouth then
		hk:box({ B.hw * 0.35, 0.07, 0.05 }, { 0, B.hcy - B.hs * 0.22, B.hf - 0.02 }, nil, o.mouth)
	end
	hk:mark("Head", { 0, B.hcy, 0 })
	-- braccia
	local sc = o.sleeveC or shirt
	for i = -1, 1, 2 do
		local nm = "ArmL"
		local sl = o.sleeveL or o.sleeve or "long"
		local ac = o.armLC or B.skin
		local rot = o.armRotL
		if i > 0 then
			nm = "ArmR"
			sl = o.sleeveR or o.sleeve or "long"
			ac = o.armRC or B.skin
			rot = o.armRotR
		end
		if o.armFwd then
			rot = { 80, 0, 0 }
		end
		local j = k:joint(nm, { i * B.ax, B.sy - 0.05, 0 })
		local a = j
		if rot then
			a = j:at({ 0, 0, 0 }, rot)
		end
		local hc = o.glove or ac
		local hl = 0.45
		local aw, ad, al = B.aw, B.ad, B.al
		if sl == "none" then
			if hc == ac then
				a:box({ aw, al, ad }, { 0, -al / 2, 0 }, nil, ac, o.smat, tr)
			else
				a:box({ aw, al - hl, ad }, { 0, -(al - hl) / 2, 0 }, nil, ac, o.smat, tr)
				a:box({ aw * 0.94, hl, ad * 0.94 }, { 0, -al + hl / 2, 0 }, nil, hc, nil, tr)
			end
		elseif sl == "short" then
			a:box({ aw + 0.04, 0.75, ad + 0.04 }, { 0, -0.375, 0 }, nil, sc, o.mat, tr)
			if hc == ac then
				a:box({ aw, al - 0.75, ad }, { 0, -0.75 - (al - 0.75) / 2, 0 }, nil, ac, o.smat, tr)
			else
				a:box({ aw, al - 0.75 - hl, ad }, { 0, -0.75 - (al - 0.75 - hl) / 2, 0 }, nil, ac, o.smat, tr)
				a:box({ aw * 0.94, hl, ad * 0.94 }, { 0, -al + hl / 2, 0 }, nil, hc, nil, tr)
			end
		else
			a:box({ aw, al - hl, ad }, { 0, -(al - hl) / 2, 0 }, nil, sc, o.mat, tr)
			if not (i < 0 and o.noHandL) then
				a:box({ aw * 0.94, hl, ad * 0.94 }, { 0, -al + hl / 2, 0 }, nil, hc, nil, tr)
			end
		end
		if i < 0 then
			B.aL = a
		else
			B.aR = a
		end
	end
	-- gambe
	if not o.noLegs then
		local sh = o.shoeH or 0.35
		for i = -1, 1, 2 do
			local nm = "LegL"
			if i > 0 then
				nm = "LegR"
			end
			local j = k:joint(nm, { i * B.lx, B.hipY, 0 })
			local len = B.ll - sh
			if o.legBands then
				local y = 0
				for b = 1, #o.legBands do
					local band = o.legBands[b]
					local h = len * band[1]
					local wf = band[3] or 1
					j:box({ B.lw * wf, h, B.td * 0.92 * wf }, { 0, -y - h / 2, 0 }, nil, band[2], band[4], tr)
					y = y + h
				end
			else
				j:box({ B.lw, len, B.td * 0.92 }, { 0, -len / 2, 0 }, nil, o.pants or 2, o.pmat, tr)
			end
			if sh > 0 then
				local sl = o.shoeL or 0
				j:box({ B.lw + 0.06 + (o.shoeW or 0), sh, B.td * 0.92 + 0.2 + sl }, { 0, -B.ll + sh / 2, -0.1 - sl / 2 }, nil, o.shoes or "nero", o.shoeMat, tr)
			end
			if i < 0 then
				B.lL = j
			else
				B.lR = j
			end
		end
	end
	B.aR:mark("Hand", { 0, -B.al, 0 })
	return B
end

--=====================================================================================
-- PEZZI PER LA TESTA (nel kit della testa: origine al collo, centro testa a y = hcy)
--=====================================================================================
local function hair(B, style, c, m)
	local h = B.hk
	local hw, hd, hs, ht, hcy = B.hw, B.hd, B.hs, B.ht, B.hcy
	c = c or "marrone_scuro"
	if style == "mohawk" then
		h:box({ 0.24, 0.6, hd + 0.15 }, { 0, ht + 0.25, 0.04 }, nil, c, m)
		return
	elseif style == "curl" then
		h:ball(0.32, { 0, ht + 0.1, B.hf + 0.25 }, c, m)
		return
	elseif style == "wild" then
		for i = -1, 1, 2 do
			h:ball(0.65, { i * (hw / 2 + 0.12), hcy + 0.18, 0.12 }, c, m)
		end
		h:ball(0.6, { 0, hcy + 0.2, hd / 2 + 0.1 }, c, m)
		return
	end
	h:box({ hw + 0.08, 0.2, hd + 0.08 }, { 0, ht + 0.05, 0 }, nil, c, m)
	h:box({ hw + 0.08, hs * 0.6, 0.14 }, { 0, ht - hs * 0.3, hd / 2 + 0.05 }, nil, c, m)
	if style == "long" then
		h:box({ hw + 0.14, hs + 0.55, 0.22 }, { 0, hcy - 0.3, hd / 2 + 0.1 }, nil, c, m)
		for i = -1, 1, 2 do
			h:box({ 0.13, hs * 0.95, hd * 0.7 }, { i * (hw / 2 + 0.06), hcy - 0.05, 0.12 }, nil, c, m)
		end
	elseif style == "bun" then
		h:ball(0.6, { 0, ht + 0.15, hd * 0.3 }, c, m)
	elseif style == "spiky" then
		for i = -1, 1 do
			h:wedge({ 0.32, 0.6, 0.55 }, { i * 0.34, ht + 0.32, 0.05 }, { 0, 0, -i * 18 }, c, m)
		end
		h:wedge({ 0.4, 0.4, 0.5 }, { 0, ht + 0.25, B.hf + 0.2 }, nil, c, m)
	elseif style == "fringe" then
		h:box({ hw + 0.08, 0.22, 0.12 }, { 0, ht - 0.12, B.hf - 0.05 }, nil, c, m)
	elseif style == "ponytail" then
		h:cyl(0.9, 0.3, { 0, hcy + 0.05, hd / 2 + 0.3 }, { 30, 0, 0 }, c, m)
	elseif style == "afro" then
		h:ball(hs * 1.55, { 0, ht - 0.1, 0.3 }, c, m)
	elseif style == "slick" then
		h:box({ 0.28, 0.28, 0.06 }, { 0, ht - 0.12, B.hf - 0.03 }, { 0, 0, 45 }, c, m)
	end
end

local function beard(B, c, len, w)
	local h = B.hk
	len = len or 0.5
	local z = math.min(B.hf - 0.08, -B.td / 2 - (B.o.neckZ or 0) - 0.14)
	h:box({ B.hw * (w or 0.95), len, 0.25 }, { 0, B.hcy - 0.12 - len / 2, z }, nil, c)
	h:box({ B.hw + 0.06, 0.5, B.hd * 0.55 }, { 0, B.hcy - 0.2, 0.05 }, nil, c)
end

local function moustache(B, c, w)
	B.hk:box({ B.hw * (w or 0.6), 0.14, 0.12 }, { 0, B.hcy - 0.16, B.hf - 0.07 }, nil, c)
end

local function hatTop(B, c, band)
	local h = B.hk
	h:cyl(0.08, B.hw * 1.75, { 0, B.ht + 0.02, 0 }, nil, c)
	h:cyl(0.95, B.hw * 0.92, { 0, B.ht + 0.5, 0 }, nil, c)
	if band then
		h:cyl(0.18, B.hw * 0.94, { 0, B.ht + 0.15, 0 }, nil, band)
	end
end

local function hatPointy(B, c, brim, height, bend, band, m)
	local h = B.hk:at({ 0, B.ht - 0.08, 0.05 })
	if brim then
		h:cyl(0.08, B.hw * brim, { 0, 0.05, 0 }, nil, c, m)
	end
	if band then
		h:cyl(0.18, B.hw * 1.06, { 0, 0.17, 0 }, nil, band, m)
	end
	local H = height or 1.7
	local n = 4
	local seg = h
	for i = 0, n - 1 do
		local d = B.hw * 1.02 * (1 - i / n) + 0.1
		local L = H / n
		seg:cyl(L + 0.05, d, { 0, L / 2, 0 }, nil, c, m)
		seg = seg:at({ 0, L, 0 }, { bend or 0, 0, 0 })
	end
	return seg
end

local function hatCap(B, c, visor, emblem)
	local h = B.hk
	h:box({ B.hw + 0.1, 0.34, B.hd + 0.1 }, { 0, B.ht - 0.04, 0 }, nil, c)
	h:box({ B.hw * 0.9, 0.07, 0.5 }, { 0, B.ht - 0.18, B.hf - 0.25 }, nil, visor or c)
	if emblem then
		h:cyl(0.04, 0.3, { 0, B.ht - 0.02, B.hf - 0.07 }, { 90, 0, 0 }, emblem)
	end
end

local function hatBrim(B, c, brimD, crownH, crownD, band)
	local h = B.hk
	h:cyl(0.07, brimD, { 0, B.ht - 0.04, 0 }, nil, c)
	h:cyl(crownH, crownD, { 0, B.ht - 0.04 + crownH / 2, 0 }, nil, c)
	if band then
		h:cyl(0.14, crownD + 0.03, { 0, B.ht + 0.07, 0 }, nil, band)
	end
end

-- elmetto tondo (soldato, pompiere, operaio): sfera spostata in su e indietro per lasciare libera la faccia
local function domeHelmet(B, c, m, brim)
	local h = B.hk
	h:ball(B.hw * 1.25, { 0, B.ht - 0.05, 0.1 }, c, m)
	if brim then
		h:cyl(0.07, B.hw * brim, { 0, B.hcy + 0.32, 0.03 }, nil, c, m)
	end
end

-- orecchie a punta (quadrato ruotato di 45 gradi mezzo dentro la testa)
local function pointEars(B, c, size, x, y)
	for i = -1, 1, 2 do
		B.hk:box({ size, size, 0.14 }, { i * (x or B.hw * 0.3), y or B.ht, 0.05 }, { 0, 0, 45 }, c)
	end
end

--=====================================================================================
-- PEZZI PER IL CORPO (nel kit principale)
--=====================================================================================
local function cape(B, c, top, m)
	local k = B.k
	local t = top or (B.sy - 0.05)
	local bot = 0.35
	k:box({ B.tw * 1.02, t - bot, 0.12 }, { 0, (t + bot) / 2, B.td / 2 + 0.2 }, { -5, 0, 0 }, c, m or "Fabric")
	k:box({ B.tw + 0.1, 0.16, B.td + 0.35 }, { 0, B.sy, 0.08 }, nil, c, m or "Fabric")
end

local function robe(B, c, flare, m)
	local k = B.k
	local H = B.hipY + 0.1
	local f = flare or 0.4
	k:box({ B.tw + 0.1, H * 0.55, B.td + 0.15 }, { 0, H - H * 0.275, 0 }, nil, c, m)
	k:box({ B.tw + 0.1 + f, H * 0.47, B.td + 0.15 + f }, { 0, H * 0.235 + 0.02, 0 }, nil, c, m)
end

local function belt(B, c, buckle)
	B.k:box({ B.tw + 0.04, 0.22, B.td + 0.04 }, { 0, B.hipY + 0.11, 0 }, nil, c)
	if buckle then
		B.k:box({ 0.36, 0.28, 0.06 }, { 0, B.hipY + 0.11, -B.td / 2 - 0.04 }, nil, buckle, "Metal")
	end
end

-- striscia verticale davanti al busto (camicia sotto una giacca aperta, gilet...)
local function strip(B, c, w, dz, m)
	B.k:box({ B.tw * w, B.th - 0.02, 0.06 }, { 0, B.hipY + B.th / 2, -B.td / 2 - 0.02 - (dz or 0) }, nil, c, m)
end

-- fascia orizzontale intorno al busto
local function band(B, c, y, h, m)
	B.k:box({ B.tw + 0.05, h or 0.16, B.td + 0.05 }, { 0, y, 0 }, nil, c, m)
end

-- pannelli laterali (camice, gilet aperto): coprono i due lati del busto lasciando una striscia al centro
local function sidePanels(B, c, w, m)
	w = w or 0.34
	for i = -1, 1, 2 do
		B.k:box({ B.tw * w, B.th + 0.02, B.td + 0.06 }, { i * (B.tw / 2 - B.tw * w / 2 + 0.01), B.hipY + B.th / 2, 0 }, nil, c, m)
	end
end

-- falde di un cappotto/camice sotto la cintura, aperte davanti
local function coatTails(B, c, len, m)
	local k = B.k
	local y = B.hipY - len / 2 + 0.05
	k:box({ B.tw + 0.08, len, 0.1 }, { 0, y, B.td / 2 + 0.05 }, nil, c, m)
	for i = -1, 1, 2 do
		k:box({ 0.1, len, B.td + 0.1 }, { i * (B.tw / 2 + 0.05), y, 0 }, nil, c, m)
		k:box({ B.tw * 0.3, len, 0.1 }, { i * (B.tw / 2 - B.tw * 0.15), y, -B.td / 2 - 0.05 }, nil, c, m)
	end
end

-- gonna/tunica corta sopra le gambe
local function skirt(B, c, len, extra, m)
	local e = extra or 0.12
	B.k:box({ B.tw + e, len, B.td + e }, { 0, B.hipY + 0.1 - len / 2, 0 }, nil, c, m)
end

local function pauldrons(B, c, m, big)
	local b = big or 0.25
	B.aL:box({ B.aw + b, 0.42, B.ad + b }, { 0, -0.12, 0 }, nil, c, m)
	B.aR:box({ B.aw + b, 0.42, B.ad + b }, { 0, -0.12, 0 }, nil, c, m)
end

-- fascia diagonale intorno al busto (tracolla): dir = 1 dalla spalla sinistra
local function sash(B, c, w, dir, m)
	B.k:box({ w or 0.3, B.th * 1.3, B.td + 0.08 }, { 0, B.hipY + B.th / 2, 0 }, { 0, 0, 35 * (dir or 1) }, c, m)
end

local function wings(B, kind, c, m, t)
	for i = -1, 1, 2 do
		local nm = "WingL"
		if i > 0 then
			nm = "WingR"
		end
		local j = B.k:joint(nm, { i * 0.35, B.sy - 0.4, B.td / 2 + 0.1 }, { 0, -i * 25, 0 })
		if kind == "feather" then
			j:box({ 2.4, 0.45, 0.16 }, { i * 1.15, 0.55, 0 }, { 0, 0, i * 28 }, c, m, t)
			j:box({ 2.1, 0.6, 0.13 }, { i * 1.05, 0.1, 0.03 }, { 0, 0, i * 18 }, c, m, t)
			j:box({ 1.7, 0.6, 0.11 }, { i * 0.85, -0.38, 0.06 }, { 0, 0, i * 8 }, c, m, t)
			j:box({ 1.2, 0.55, 0.09 }, { i * 0.6, -0.8, 0.08 }, nil, c, m, t)
		elseif kind == "fairy" then
			j:cyl(0.05, 1.9, { i * 0.85, 0.55, 0 }, { 90, 0, 0 }, c, m or "Glass", t)
			j:cyl(0.05, 1.2, { i * 0.6, -0.5, 0.02 }, { 90, 0, 0 }, c, m or "Glass", t)
		else -- pipistrello / drago piccolo
			local f = j:at({ 0, 0, 0 }, { 0, 0, i * 25 })
			f:box({ 2.3, 0.18, 0.18 }, { i * 1.15, 0.5, 0 }, nil, "nero")
			local corner = "tl"
			if i < 0 then
				corner = "tr"
			end
			tri(f, i * 1.15, -0.25, 0, 2.3, 1.5, 0.06, corner, c, m, t)
			tri(f, i * 1.75, -0.45, 0.01, 1.1, 1.9, 0.06, corner, c, m, t)
		end
	end
end

--=====================================================================================
-- OGGETTI IN MANO
-- hand(B, how, left) = kit nella mano: +Y = verso dell'asta/lama, -Z = filo.
--   "up" asta verticale (bastoni, lance)  "fwd" in avanti  "diag" avanti-in-alto  "down" verso terra
--=====================================================================================
local function hand(B, how, left)
	local a = B.aR
	if left then
		a = B.aL
	end
	local r = nil
	if how == "fwd" then
		r = { -90, 0, 0 }
	elseif how == "diag" then
		r = { -50, 0, 0 }
	elseif how == "down" then
		r = { 180, 0, 0 }
	end
	return a:at(B.hand, r)
end

local P = {}

function P.sword(h, blade, guard, grip, len, w)
	len = len or 2.3
	w = w or 0.3
	blade = blade or "acciaio"
	h:box({ 0.2, 0.7, 0.2 }, { 0, 0, 0 }, nil, grip or "cuoio")
	h:box({ w * 2.8, 0.14, 0.26 }, { 0, 0.4, 0 }, nil, guard or "oro", "Metal")
	h:box({ w, len, 0.1 }, { 0, 0.47 + len / 2, 0 }, nil, blade, "Metal")
	local ty = 0.47 + len + 0.2
	h:wedge({ 0.1, 0.4, w / 2 }, { -w / 4, ty, 0 }, { 0, 90, 0 }, blade, "Metal")
	h:wedge({ 0.1, 0.4, w / 2 }, { w / 4, ty, 0 }, { 0, -90, 0 }, blade, "Metal")
end

function P.dagger(h, blade, m)
	P.sword(h, blade, "grigio_scuro", "nero", 0.8, 0.22)
end

function P.katana(h)
	h:box({ 0.16, 0.8, 0.18 }, { 0, 0, 0 }, nil, "nero")
	h:cyl(0.06, 0.42, { 0, 0.43, 0 }, nil, "oro", "Metal")
	h:box({ 0.07, 2.5, 0.17 }, { 0, 1.71, 0 }, nil, "argento", "Metal")
	h:wedge({ 0.07, 0.4, 0.17 }, { 0, 3.16, 0 }, nil, "argento", "Metal")
end

function P.cutlass(h)
	h:box({ 0.16, 0.55, 0.16 }, { 0, 0, 0 }, nil, "nero")
	h:ball(0.42, { 0, 0.32, -0.05 }, "oro", "Metal")
	h:box({ 0.08, 1.7, 0.34 }, { 0, 1.25, -0.08 }, { 6, 0, 0 }, "argento", "Metal")
	h:wedge({ 0.08, 0.45, 0.34 }, { 0, 2.3, -0.2 }, { 6, 0, 0 }, "argento", "Metal")
end

function P.axe(h, size, double, c)
	local s = size or 1
	local L = 2.4 * s
	h:cyl(L, 0.17 * s, { 0, L / 2 - 0.5, 0 }, nil, "legno")
	local y = L - 0.8 * s
	h:box({ 0.16 * s, 0.45 * s, 0.5 * s }, { 0, y, 0 }, nil, "ferro", "Metal")
	h:box({ 0.1 * s, 1.0 * s, 0.5 * s }, { 0, y, -0.45 * s }, nil, c or "acciaio", "Metal")
	if double then
		h:box({ 0.1 * s, 1.0 * s, 0.5 * s }, { 0, y, 0.45 * s }, nil, c or "acciaio", "Metal")
	end
end

function P.club(h, s, spikes, c)
	s = s or 1
	c = c or "legno"
	h:cyl(1.0 * s, 0.26 * s, { 0, 0.2 * s, 0 }, nil, "legno_scuro")
	h:cyl(1.5 * s, 0.52 * s, { 0, 1.3 * s, 0 }, nil, c)
	h:ball(0.62 * s, { 0, 2.05 * s, 0 }, c)
	if spikes then
		for i = 0, 2 do
			h:box({ 0.8 * s, 0.1 * s, 0.1 * s }, { 0, (1.2 + i * 0.35) * s, 0 }, { 0, i * 60, 0 }, "ferro", "Metal")
		end
	end
end

-- asta verticale da below (sotto la mano) ad above (sopra la mano)
function P.pole(h, below, above, d, c, m)
	h:cyl(below + above, d or 0.18, { 0, (above - below) / 2, 0 }, nil, c or "legno", m)
end

function P.staff(h, below, above, orb, wood)
	P.pole(h, below, above, 0.2, wood or "legno")
	if orb then
		for i = -1, 1, 2 do
			h:box({ 0.12, 0.55, 0.12 }, { i * 0.2, above + 0.15, 0 }, { 0, 0, i * 22 }, wood or "legno")
		end
		h:ball(0.5, { 0, above + 0.35, 0 }, orb, "Neon")
		h:light({ 0, above + 0.35, 0 }, orb, 10, 1.5)
	end
end

function P.spear(h, below, above, c, tip)
	P.pole(h, below, above, 0.14, c or "legno")
	h:wedge({ 0.1, 0.65, 0.16 }, { -0.08, above + 0.32, 0 }, { 0, 90, 0 }, tip or "acciaio", "Metal")
	h:wedge({ 0.1, 0.65, 0.16 }, { 0.08, above + 0.32, 0 }, { 0, -90, 0 }, tip or "acciaio", "Metal")
end

function P.trident(h, below, above, c, tines, m)
	P.pole(h, below, above, 0.13, c, m)
	h:box({ 0.85, 0.1, 0.1 }, { 0, above, 0 }, nil, tines or c, m or "Metal")
	for i = -1, 1 do
		h:box({ 0.08, 0.65, 0.08 }, { i * 0.38, above + 0.32, 0 }, nil, tines or c, m or "Metal")
	end
end

function P.wand(h, star)
	h:cyl(1.0, 0.08, { 0, 0.35, 0 }, nil, "legno_scuro")
	if star then
		h:box({ 0.32, 0.32, 0.06 }, { 0, 0.95, 0 }, { 0, 0, 45 }, star, "Neon")
		h:box({ 0.32, 0.32, 0.06 }, { 0, 0.95, 0 }, nil, star, "Neon")
		h:sparkles({ 0, 0.95, 0 }, star)
	end
end

function P.broom(h, below, above)
	P.pole(h, below - 0.7, above, 0.12, "legno")
	h:cyl(0.16, 0.32, { 0, -below + 0.8, 0 }, nil, "rosso_scuro")
	h:box({ 0.55, 0.85, 0.3 }, { 0, -below + 0.42, 0 }, nil, "senape", "Fabric")
end

function P.hammer(h, c, s)
	s = s or 1
	h:cyl(1.5 * s, 0.14 * s, { 0, 0.35 * s, 0 }, nil, "legno")
	h:box({ 0.3 * s, 0.3 * s, 0.8 * s }, { 0, 1.1 * s, -0.05 * s }, nil, c or "ferro", "Metal")
end

function P.plunger(h)
	h:cyl(1.7, 0.12, { 0, 0.45, 0 }, nil, "legno")
	h:cyl(0.25, 0.6, { 0, 1.35, 0 }, nil, "rosso")
	h:ball(0.62, { 0, 1.5, 0 }, "rosso")
end

function P.wrench(h)
	h:box({ 0.14, 1.0, 0.07 }, { 0, 0.25, 0 }, nil, "acciaio", "Metal")
	h:box({ 0.42, 0.22, 0.08 }, { 0, 0.85, 0 }, nil, "acciaio", "Metal")
	for i = -1, 1, 2 do
		h:box({ 0.12, 0.22, 0.08 }, { i * 0.15, 1.05, 0 }, nil, "acciaio", "Metal")
	end
end

function P.cane(h, below)
	h:cyl(below, 0.12, { 0, -below / 2, 0 }, nil, "legno_scuro")
	h:box({ 0.12, 0.12, 0.45 }, { 0, 0.05, -0.18 }, nil, "legno_scuro")
	h:box({ 0.12, 0.25, 0.12 }, { 0, -0.05, -0.38 }, nil, "legno_scuro")
end

function P.flask(h, liquid)
	h:ball(0.55, { 0, 0.18, -0.1 }, "vetro", "Glass")
	h:ball(0.4, { 0, 0.14, -0.1 }, liquid, "Neon")
	h:cyl(0.35, 0.16, { 0, 0.55, -0.1 }, nil, "vetro", "Glass")
	h:light({ 0, 0.15, -0.1 }, liquid, 6, 1)
end

function P.sceptre(h, jewel)
	h:cyl(1.7, 0.12, { 0, 0.35, 0 }, nil, "oro", "Metal")
	h:cyl(0.12, 0.32, { 0, 1.18, 0 }, nil, "oro", "Metal")
	h:ball(0.36, { 0, 1.38, 0 }, jewel or "rosso")
end

function P.bow(h)
	h:box({ 0.12, 0.8, 0.12 }, { 0, 0, 0 }, nil, "legno_scuro")
	h:box({ 0.1, 1.1, 0.1 }, { 0, 0.88, 0.17 }, { 18, 0, 0 }, "legno_scuro")
	h:box({ 0.1, 1.1, 0.1 }, { 0, -0.88, 0.17 }, { -18, 0, 0 }, "legno_scuro")
	h:box({ 0.03, 2.8, 0.03 }, { 0, 0, 0.35 }, nil, "bianco")
end

function P.revolver(h)
	h:box({ 0.14, 0.2, 0.4 }, { 0, 0, -0.05 }, nil, "legno_scuro")
	h:cyl(0.3, 0.26, { 0, 0.1, 0.22 }, nil, "ferro", "Metal")
	h:cyl(0.6, 0.12, { 0, 0.5, 0.25 }, nil, "ferro", "Metal")
end

function P.rifle(h)
	h:box({ 0.14, 1.5, 0.24 }, { 0, 0.35, 0.18 }, nil, "grigio_scuro")
	h:cyl(0.9, 0.09, { 0, 1.5, 0.22 }, nil, "nero")
	h:box({ 0.14, 0.6, 0.3 }, { 0, -0.65, 0.1 }, nil, "legno")
	h:box({ 0.1, 0.18, 0.4 }, { 0, 0.55, -0.1 }, nil, "nero")
end

function P.book(h, c)
	h:box({ 0.2, 0.8, 0.6 }, { 0, 0.2, -0.15 }, nil, c or "rosso_scuro")
	h:box({ 0.16, 0.74, 0.6 }, { 0, 0.2, -0.18 }, nil, "carta")
end

-- scudi sul davanti dell'avambraccio sinistro
local function shieldFrame(B)
	return B.aL:at({ -0.05, -B.al + 0.85, -B.ad / 2 - 0.1 })
end

function P.shieldKite(B, c, c3)
	local s = shieldFrame(B)
	s:box({ 1.2, 1.2, 0.12 }, { 0, 0.2, 0 }, nil, c, "Metal")
	s:box({ 0.85, 0.85, 0.12 }, { 0, -0.4, 0 }, { 0, 0, 45 }, c, "Metal")
	s:box({ 0.16, 1.5, 0.04 }, { 0, 0.05, -0.08 }, nil, c3)
	s:box({ 0.9, 0.16, 0.04 }, { 0, 0.35, -0.08 }, nil, c3)
end

function P.shieldRound(B, c, rim, boss, d)
	local s = shieldFrame(B)
	d = d or 1.7
	s:cyl(0.12, d, { 0, 0.1, 0 }, { 90, 0, 0 }, c, "Wood")
	s:cyl(0.08, d + 0.12, { 0, 0.1, 0.04 }, { 90, 0, 0 }, rim or "ferro", "Metal")
	s:ball(0.42, { 0, 0.1, -0.08 }, boss or "ferro", "Metal")
end

function P.shieldRect(B, c, c2)
	local s = shieldFrame(B)
	s:box({ 1.2, 1.9, 0.14 }, { 0, 0.1, 0 }, nil, c)
	s:box({ 0.2, 1.9, 0.04 }, { 0, 0.1, -0.08 }, nil, c2 or "oro")
	s:ball(0.45, { 0, 0.1, -0.1 }, c2 or "oro", "Metal")
end

--=====================================================================================
-- BIPED: una funzione per variante
--=====================================================================================
local V = {}

V.human = function(k)
	local B = body(k, { shirt = 1, sleeve = "short", pants = 2, shoes = "marrone_scuro", mouth = "marrone_scuro" })
	hair(B, "short", "marrone_scuro")
end

V.knight = function(k)
	local B = body(k, { shirt = "acciaio", mat = "Metal", sleeveC = "acciaio", glove = "ferro", pants = "acciaio", pmat = "Metal", shoes = "ferro", shoeMat = "Metal", eyes = false })
	local H, K = B.hk, B.k
	H:box({ B.hw + 0.16, B.hs + 0.14, B.hd + 0.16 }, { 0, B.hcy + 0.02, 0 }, nil, "acciaio", "Metal")
	H:box({ B.hw * 0.8, 0.09, 0.05 }, { 0, B.hcy + 0.12, B.hf - 0.1 }, nil, "nero")
	H:box({ 0.07, 0.45, 0.05 }, { 0, B.hcy - 0.14, B.hf - 0.1 }, nil, "nero")
	H:box({ 0.2, 0.55, 0.9 }, { 0, B.ht + 0.32, 0.1 }, nil, 1, "Fabric")
	K:box({ B.tw * 0.62, B.th + 0.7, 0.06 }, { 0, B.hipY + B.th / 2 - 0.35, -B.td / 2 - 0.04 }, nil, 1, "Fabric")
	K:box({ 0.18, 1.1, 0.03 }, { 0, B.hipY + 1.0, -B.td / 2 - 0.08 }, nil, 3)
	K:box({ 0.7, 0.18, 0.03 }, { 0, B.hipY + 1.25, -B.td / 2 - 0.08 }, nil, 3)
	belt(B, "cuoio", "oro")
	pauldrons(B, "acciaio", "Metal")
	P.sword(hand(B, "diag"))
	P.shieldKite(B, 1, 3)
end

V.ninja = function(k)
	local B = body(k, { skin = "nero", shirt = "nero", sleeveC = "nero", glove = "nero", pants = "nero", shoes = "nero", eyes = false, shoeH = 0.3 })
	local H, K = B.hk, B.k
	H:box({ B.hw * 0.86, 0.28, 0.04 }, { 0, B.hcy + 0.1, B.hf - 0.02 }, nil, "pelle")
	for i = -1, 1, 2 do
		H:box({ 0.15, 0.16, 0.04 }, { i * 0.21, B.hcy + 0.1, B.hf - 0.05 }, nil, "nero")
	end
	H:box({ B.hw + 0.06, 0.14, B.hd + 0.06 }, { 0, B.hcy + 0.34, 0 }, nil, 1)
	H:box({ 0.12, 0.65, 0.06 }, { 0.12, B.hcy + 0.05, B.hd / 2 + 0.06 }, { 0, 0, 22 }, 1)
	H:box({ 0.12, 0.55, 0.06 }, { -0.1, B.hcy + 0.08, B.hd / 2 + 0.06 }, { 0, 0, -15 }, 1)
	belt(B, 1)
	local back = K:at({ 0, B.hipY + B.th / 2 + 0.1, B.td / 2 + 0.12 }, { 0, 0, 40 })
	back:box({ 0.14, 2.4, 0.22 }, { 0, 0.2, 0 }, nil, "grigio_scuro")
	back:box({ 0.12, 0.7, 0.15 }, { 0, 1.75, 0 }, nil, 1)
	back:cyl(0.06, 0.42, { 0, 1.38, 0 }, nil, "oro")
	local h = hand(B, "fwd")
	h:box({ 0.5, 0.5, 0.05 }, { 0, 0.3, 0.1 }, { 0, 0, 45 }, "argento", "Metal")
	h:box({ 0.5, 0.5, 0.05 }, { 0, 0.3, 0.1 }, nil, "argento", "Metal")
	for i = -1, 1, 2 do
		local l = B.lL
		if i > 0 then
			l = B.lR
		end
		l:box({ B.lw + 0.05, 0.5, B.td * 0.92 + 0.05 }, { 0, -1.35, 0 }, nil, "grigio_scuro")
	end
end

V.samurai = function(k)
	local B = body(k, { shirt = 1, mat = "Metal", sleeveC = "nero", glove = "nero", pants = "nero", legW = 1.08, shoes = "marrone_scuro", shoeH = 0.25 })
	local H, K = B.hk, B.k
	H:box({ B.hw + 0.2, 0.42, B.hd + 0.2 }, { 0, B.ht + 0.05, 0 }, nil, 1, "Metal")
	H:box({ B.hw + 0.6, 0.16, B.hd + 0.5 }, { 0, B.ht - 0.18, 0.15 }, nil, 1, "Metal")
	H:box({ B.hw + 0.85, 0.15, B.hd + 0.6 }, { 0, B.ht - 0.42, 0.28 }, nil, 1, "Metal")
	for i = -1, 1, 2 do
		H:box({ 0.08, 0.75, 0.05 }, { i * 0.24, B.ht + 0.5, B.hf - 0.14 }, { 0, 0, -i * 25 }, "oro", "Metal")
	end
	H:box({ B.hw * 0.85, 0.42, 0.06 }, { 0, B.hcy - 0.22, B.hf - 0.04 }, nil, "rosso_scuro")
	band(B, 3, B.hipY + 0.55, 0.08)
	band(B, 3, B.hipY + 1.1, 0.08)
	for i = -1, 1, 2 do
		K:box({ B.tw * 0.48, 0.85, 0.1 }, { i * B.tw * 0.25, B.hipY - 0.35, -B.td / 2 - 0.07 }, nil, 1, "Metal")
		K:box({ 0.1, 0.85, B.td * 0.9 }, { i * (B.tw / 2 + 0.07), B.hipY - 0.35, 0 }, nil, 1, "Metal")
	end
	for i = -1, 1, 2 do
		local a = B.aL
		if i > 0 then
			a = B.aR
		end
		a:box({ 0.12, 1.0, B.ad + 0.3 }, { i * (B.aw / 2 + 0.09), -0.5, 0 }, { 0, 0, i * 8 }, 1, "Metal")
	end
	belt(B, 3)
	P.katana(hand(B, "diag"))
end

V.pirate = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, pants = 2, shoes = "nero", shoeH = 0.65, noHandL = true, mouth = false })
	local H, K = B.hk, B.k
	strip(B, "bianco", 0.36)
	band(B, "rosso", B.hipY + 0.15, 0.3)
	K:box({ 0.4, 0.32, 0.06 }, { 0, B.hipY + 0.15, -B.td / 2 - 0.06 }, nil, "oro", "Metal")
	coatTails(B, 1, 0.9)
	-- uncino
	local a = B.aL
	a:cyl(0.35, 0.12, { 0, -B.al - 0.15, 0 }, nil, "argento", "Metal")
	a:box({ 0.1, 0.1, 0.38 }, { 0, -B.al - 0.38, -0.14 }, nil, "argento", "Metal")
	a:box({ 0.1, 0.28, 0.1 }, { 0, -B.al - 0.28, -0.3 }, nil, "argento", "Metal")
	-- tricorno
	local hat = H:at({ 0, B.ht + 0.02, 0 })
	hat:cyl(0.45, B.hw * 0.95, { 0, 0.2, 0 }, nil, "nero")
	for a2 = 0, 2 do
		local f = hat:at({ 0, 0, 0 }, { 0, a2 * 120, 0 })
		f:box({ 1.95, 0.45, 0.1 }, { 0, 0.15, 0.56 }, { 20, 0, 0 }, "nero")
	end
	hat:box({ 0.24, 0.22, 0.04 }, { 0, 0.3, B.hf - 0.03 }, nil, "bianco")
	-- benda sull'occhio sinistro
	H:box({ 0.32, 0.3, 0.05 }, { -B.hw * 0.2, B.hcy + 0.09, B.hf - 0.04 }, nil, "nero")
	H:box({ B.hw + 0.04, 0.06, B.hd + 0.04 }, { 0, B.hcy + 0.2, 0 }, { 0, 0, -18 }, "nero")
	beard(B, "nero", 0.45)
	moustache(B, "nero", 0.7)
	hair(B, "long", "nero")
	P.cutlass(hand(B, "diag"))
end

V.wizard = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, pants = 1, shoes = "marrone_scuro" })
	local H = B.hk
	robe(B, 1, 0.45)
	belt(B, 2)
	for i = -1, 1, 2 do
		local a = B.aL
		if i > 0 then
			a = B.aR
		end
		a:box({ B.aw + 0.3, 0.55, B.ad + 0.3 }, { 0, -B.al + 0.68, 0 }, nil, 1)
	end
	hatPointy(B, 1, 1.9, 1.9, 7, 2)
	H:box({ 0.26, 0.26, 0.05 }, { 0, B.ht + 0.35, -0.6 }, { 0, 0, 45 }, "giallo", "Neon")
	beard(B, "bianco", 1.5, 0.85)
	moustache(B, "bianco", 0.7)
	P.staff(hand(B, "up"), B.handY - 0.1, 3.2, 3)
end

V.witch = function(k)
	local B = body(k, { skin = "verde_chiaro", shirt = "nero", sleeveC = "nero", pants = "nero", shoes = "nero", mouth = "nero" })
	local H = B.hk
	robe(B, "nero", 0.5)
	belt(B, 1)
	hair(B, "long", "arancione")
	H:box({ 0.15, 0.15, 0.45 }, { 0, B.hcy - 0.05, B.hf - 0.2 }, { 15, 0, 0 }, "verde_chiaro")
	H:ball(0.1, { 0.08, B.hcy - 0.12, B.hf - 0.3 }, "verde")
	hatPointy(B, "nero", 2.4, 2.0, 16, 1)
	P.broom(hand(B, "up"), B.handY, 2.6)
end

V.robot = function(k)
	local B = body(k, { skin = 1, smat = "Metal", shirt = 1, mat = "Metal", sleeveC = 1, glove = "grigio_scuro", pants = 1, pmat = "Metal", shoes = "grigio_scuro", hwide = 1.15, eyes = false })
	local H, K = B.hk, B.k
	H:box({ B.hw * 0.75, 0.2, 0.05 }, { 0, B.hcy + 0.1, B.hf - 0.02 }, nil, 2, "Neon")
	H:box({ B.hw * 0.5, 0.14, 0.04 }, { 0, B.hcy - 0.25, B.hf - 0.02 }, nil, "grigio_scuro")
	H:cyl(0.5, 0.07, { 0, B.ht + 0.25, 0 }, nil, "grigio_scuro")
	H:ball(0.22, { 0, B.ht + 0.55, 0 }, 2, "Neon")
	for i = -1, 1, 2 do
		H:cyl(0.14, 0.38, { i * (B.hw / 2 + 0.06), B.hcy, 0 }, { 0, 0, 90 }, "grigio_scuro", "Metal")
	end
	K:box({ 0.95, 0.7, 0.06 }, { 0, B.hipY + 1.25, -B.td / 2 - 0.03 }, nil, "grigio_scuro")
	K:box({ 0.15, 0.15, 0.05 }, { -0.25, B.hipY + 1.25, -B.td / 2 - 0.07 }, nil, 2, "Neon")
	K:box({ 0.15, 0.15, 0.05 }, { 0, B.hipY + 1.25, -B.td / 2 - 0.07 }, nil, "rosso", "Neon")
	K:box({ 0.15, 0.15, 0.05 }, { 0.25, B.hipY + 1.25, -B.td / 2 - 0.07 }, nil, "giallo", "Neon")
	band(B, "grigio_scuro", B.hipY + 0.1, 0.2)
	B.aL:box({ B.aw + 0.06, 0.16, B.ad + 0.06 }, { 0, -1.0, 0 }, nil, "grigio_scuro")
	B.aR:box({ B.aw + 0.06, 0.16, B.ad + 0.06 }, { 0, -1.0, 0 }, nil, "grigio_scuro")
	B.lL:box({ B.lw + 0.06, 0.16, B.td + 0.02 }, { 0, -0.9, 0 }, nil, "grigio_scuro")
	B.lR:box({ B.lw + 0.06, 0.16, B.td + 0.02 }, { 0, -0.9, 0 }, nil, "grigio_scuro")
end

V.zombie = function(k)
	local zs = "#87af73"
	local B = body(k, { skin = zs, shirt = 1, sleeve = "short", legBands = { { 0.7, 2 }, { 0.3, zs } }, shoes = "marrone_scuro", armFwd = true, eyeC = "rosso_scuro" })
	local H, K = B.hk, B.k
	H:box({ 0.45, 0.16, 0.05 }, { 0, B.hcy - 0.27, B.hf - 0.02 }, nil, "nero")
	H:box({ 0.6, 0.18, 0.7 }, { -0.22, B.ht + 0.04, 0.1 }, nil, "marrone_scuro")
	H:ball(0.42, { 0.25, B.ht, -0.05 }, "rosa")
	H:box({ 0.05, 0.4, 0.04 }, { 0.38, B.hcy - 0.05, B.hf - 0.02 }, { 0, 0, 30 }, "nero")
	K:box({ 0.42, 0.36, 0.04 }, { 0.45, B.hipY + 0.6, -B.td / 2 - 0.01 }, nil, zs)
	K:box({ 0.3, 0.3, 0.04 }, { -0.5, B.hipY + 1.3, -B.td / 2 - 0.01 }, nil, zs)
	K:box({ 0.3, 0.4, 0.05 }, { -0.6, B.hipY - 0.12, -B.td / 2 - 0.02 }, { 0, 0, 15 }, 1)
	K:box({ 0.25, 0.32, 0.05 }, { 0.3, B.hipY - 0.1, -B.td / 2 - 0.02 }, { 0, 0, -20 }, 1)
end

V.skeleton = function(k)
	local K = wrap(k, 1)
	local bone = "osso"
	K:box({ 1.3, 0.35, 0.55 }, { 0, 2.05, 0 }, nil, bone)
	K:cyl(1.9, 0.22, { 0, 3.0, 0.15 }, nil, bone)
	local ws = { 1.3, 1.55, 1.6, 1.5 }
	for i = 1, 4 do
		K:box({ ws[i], 0.15, 0.8 }, { 0, 2.6 + i * 0.32, 0 }, nil, bone)
	end
	K:box({ 2.1, 0.16, 0.3 }, { 0, 4.0, 0 }, nil, bone)
	local H = K:joint("Head", { 0, 4.05, 0 })
	H:cyl(0.3, 0.2, { 0, 0.1, 0 }, nil, bone)
	H:box({ 1.0, 0.85, 1.0 }, { 0, 0.72, 0 }, nil, bone)
	H:box({ 0.75, 0.3, 0.8 }, { 0, 0.22, -0.05 }, nil, bone)
	for i = -1, 1, 2 do
		H:box({ 0.28, 0.28, 0.05 }, { i * 0.22, 0.78, -0.51 }, nil, "nero")
	end
	H:box({ 0.13, 0.13, 0.05 }, { 0, 0.52, -0.51 }, { 0, 0, 45 }, "nero")
	H:box({ 0.5, 0.05, 0.04 }, { 0, 0.25, -0.46 }, nil, "nero")
	H:mark("Head", { 0, 0.7, 0 })
	for i = -1, 1, 2 do
		local nm = "ArmL"
		if i > 0 then
			nm = "ArmR"
		end
		local a = K:joint(nm, { i * 1.05, 3.95, 0 })
		a:cyl(0.95, 0.18, { 0, -0.5, 0 }, nil, bone)
		a:cyl(0.95, 0.15, { 0, -1.45, 0 }, nil, bone)
		a:box({ 0.25, 0.35, 0.2 }, { 0, -2.05, 0 }, nil, bone)
		if i > 0 then
			a:mark("Hand", { 0, -2.1, 0 })
			P.sword(a:at({ 0, -1.95, 0 }, { -50, 0, 0 }), "ferro", "ferro", "cuoio", 1.9)
		end
		nm = "LegL"
		if i > 0 then
			nm = "LegR"
		end
		local l = K:joint(nm, { i * 0.42, 2.0, 0 })
		l:cyl(0.95, 0.22, { 0, -0.5, 0 }, nil, bone)
		l:ball(0.28, { 0, -0.98, 0 }, bone)
		l:cyl(0.95, 0.19, { 0, -1.45, 0 }, nil, bone)
		l:box({ 0.32, 0.15, 0.62 }, { 0, -1.92, -0.12 }, nil, bone)
	end
end

V.mummy = function(k)
	local c, st = "beige", "carta"
	local B = body(k, { skin = c, smat = "Fabric", shirt = c, mat = "Fabric", sleeveC = c, glove = c, pants = c, pmat = "Fabric", shoes = c, shoeMat = "Fabric", eyes = false, armFwd = true })
	local H, K = B.hk, B.k
	H:box({ B.hw * 0.9, 0.2, 0.04 }, { 0, B.hcy + 0.1, B.hf - 0.01 }, nil, "marrone_scuro")
	H:box({ 0.2, 0.12, 0.04 }, { 0.22, B.hcy + 0.1, B.hf - 0.04 }, nil, "neon_giallo", "Neon")
	H:box({ B.hw + 0.04, 0.1, B.hd + 0.04 }, { 0, B.hcy + 0.32, 0 }, { 0, 0, 8 }, st, "Fabric")
	H:box({ B.hw + 0.04, 0.1, B.hd + 0.04 }, { 0, B.hcy - 0.18, 0 }, { 0, 0, -6 }, st, "Fabric")
	local ys = { 0.35, 0.9, 1.45 }
	for i = 1, 3 do
		K:box({ B.tw + 0.04, 0.12, B.td + 0.04 }, { 0, B.hipY + ys[i], 0 }, { 0, 0, (i % 2) * 10 - 5 }, st, "Fabric")
	end
	local limbs = { B.aL, B.aR }
	for i = 1, 2 do
		limbs[i]:box({ B.aw + 0.04, 0.1, B.ad + 0.04 }, { 0, -0.6, 0 }, { 0, 0, 10 }, st, "Fabric")
		limbs[i]:box({ B.aw + 0.04, 0.1, B.ad + 0.04 }, { 0, -1.3, 0 }, { 0, 0, -8 }, st, "Fabric")
	end
	local legs = { B.lL, B.lR }
	for i = 1, 2 do
		legs[i]:box({ B.lw + 0.04, 0.1, B.td + 0.02 }, { 0, -0.6, 0 }, { 0, 0, 8 }, st, "Fabric")
		legs[i]:box({ B.lw + 0.04, 0.1, B.td + 0.02 }, { 0, -1.2, 0 }, { 0, 0, -8 }, st, "Fabric")
	end
	B.aR:box({ 0.18, 0.9, 0.04 }, { 0.2, -1.6, -B.ad / 2 - 0.03 }, { 0, 0, 12 }, st, "Fabric")
end

V.vampire = function(k)
	local pale = "#e1e1ea"
	local B = body(k, { skin = pale, shirt = "nero", sleeveC = "nero", pants = "nero", shoes = "nero", eyeC = "rosso", eyeMat = "Neon" })
	local H, K = B.hk, B.k
	strip(B, "rosso_scuro", 0.5)
	strip(B, "bianco", 0.22, 0.02)
	K:ball(0.28, { 0, B.sy - 0.35, -B.td / 2 - 0.12 }, "rosso")
	cape(B, "nero")
	for i = -1, 1, 2 do
		K:box({ 0.9, 1.1, 0.08 }, { i * 0.6, B.sy + 0.45, 0.62 }, { 15, i * 35, 0 }, "rosso_scuro")
	end
	hair(B, "slick", "nero")
	for i = -1, 1, 2 do
		H:box({ 0.06, 0.14, 0.04 }, { i * 0.1, B.hcy - 0.33, B.hf - 0.03 }, nil, "bianco")
	end
	H:box({ B.hw * 0.4, 0.07, 0.04 }, { 0, B.hcy - 0.25, B.hf - 0.02 }, nil, "rosso_scuro")
end

V.alien = function(k)
	local s = "grigio_chiaro"
	local B = body(k, { skin = s, head = "ball", hs = 1.3, bw = 0.8, armW = 0.75, shirt = "argento", mat = "Metal", sleeveC = "argento", pants = "argento", pmat = "Metal", shoes = "grigio_scuro", eyes = false })
	local H = B.hk
	for i = -1, 1, 2 do
		H:box({ 0.5, 0.27, 0.2 }, { i * 0.28, B.hcy, -0.82 }, { 0, -i * 18, i * 22 }, "nero")
	end
	H:box({ 0.55, 0.38, 0.5 }, { 0, B.hcy - 0.62, -0.28 }, nil, s)
	H:box({ 0.2, 0.04, 0.04 }, { 0, B.hcy - 0.55, -0.54 }, nil, "grigio_scuro")
	belt(B, 1, 1)
	B.k:box({ 0.5, 0.5, 0.05 }, { 0, B.hipY + 1.3, -B.td / 2 - 0.02 }, { 0, 0, 45 }, 1)
	local h = hand(B, "fwd")
	h:box({ 0.15, 0.6, 0.25 }, { 0, 0.3, 0.18 }, nil, "argento", "Metal")
	h:ball(0.28, { 0, 0.65, 0.18 }, "neon_verde", "Neon")
	h:box({ 0.12, 0.15, 0.32 }, { 0, 0, 0 }, nil, "grigio_scuro")
end

V.astronaut = function(k)
	local B = body(k, { shirt = "bianco", mat = "Fabric", sleeveC = "bianco", glove = "grigio_chiaro", pants = "bianco", pmat = "Fabric", shoes = "grigio", shoeH = 0.55, head = "none", eyes = false, bw = 1.1 })
	local H, K = B.hk, B.k
	H:ball(1.75, { 0, 0.72, 0 }, "bianco")
	H:ball(1.35, { 0, 0.76, -0.32 }, "oro", "Metal")
	K:cyl(0.22, 1.35, { 0, B.sy + 0.04, 0 }, nil, "grigio_chiaro")
	K:box({ 1.7, 1.9, 0.75 }, { 0, B.hipY + 1.0, B.td / 2 + 0.37 }, nil, "bianco")
	K:box({ 0.95, 0.55, 0.26 }, { 0, B.hipY + 1.2, -B.td / 2 - 0.12 }, nil, "grigio_chiaro")
	K:box({ 0.18, 0.18, 0.05 }, { -0.22, B.hipY + 1.22, -B.td / 2 - 0.27 }, nil, "rosso")
	K:box({ 0.18, 0.18, 0.05 }, { 0.22, B.hipY + 1.22, -B.td / 2 - 0.27 }, nil, "blu")
	belt(B, "grigio")
	B.aL:box({ 0.04, 0.32, 0.5 }, { -B.aw / 2 - 0.02, -0.45, 0 }, nil, 1)
end

V.chef = function(k)
	local B = body(k, { shirt = "bianco", sleeveC = "bianco", pants = "grigio_scuro", shoes = "nero" })
	local H, K = B.hk, B.k
	for r = 0, 1 do
		for i = -1, 1, 2 do
			K:ball(0.13, { i * 0.3, B.hipY + 0.55 + r * 0.5, -B.td / 2 - 0.03 }, "nero")
		end
	end
	K:box({ 1.0, 0.2, B.td + 0.06 }, { 0, B.sy - 0.1, 0 }, nil, "rosso")
	K:box({ 0.35, 0.35, 0.06 }, { 0, B.sy - 0.3, -B.td / 2 - 0.05 }, { 0, 0, 45 }, "rosso")
	H:cyl(0.3, B.hw * 1.0, { 0, B.ht + 0.08, 0 }, nil, "bianco")
	H:cyl(0.9, B.hw * 0.95, { 0, B.ht + 0.6, 0 }, nil, "bianco")
	H:ball(1.4, { 0, B.ht + 1.2, 0 }, "bianco")
	moustache(B, "nero", 0.7)
	hair(B, "fringe", "marrone_scuro")
	local h = hand(B, "diag")
	h:cyl(0.9, 0.12, { 0, 0.3, 0 }, nil, "nero")
	h:cyl(0.5, 0.06, { 0, 0.95, 0 }, nil, "argento", "Metal")
	h:box({ 0.5, 0.55, 0.05 }, { 0, 1.4, 0 }, nil, "argento", "Metal")
end

V.clown = function(k)
	local B = body(k, { skin = "bianco", shirt = 1, sleeveC = 1, glove = "bianco", pants = 2, shoes = "rosso", shoeL = 0.7, shoeW = 0.15, shoeH = 0.4 })
	local H, K = B.hk, B.k
	H:ball(0.34, { 0, B.hcy - 0.05, B.hf - 0.1 }, "rosso")
	H:box({ 0.55, 0.12, 0.04 }, { 0, B.hcy - 0.3, B.hf - 0.02 }, nil, "rosso")
	for i = -1, 1, 2 do
		H:box({ 0.1, 0.22, 0.04 }, { i * 0.3, B.hcy - 0.22, B.hf - 0.02 }, { 0, 0, i * 30 }, "rosso")
		H:ball(0.8, { i * (B.hw / 2 + 0.15), B.hcy + 0.25, 0.1 }, "arancione")
	end
	H:cyl(0.5, 0.45, { 0.15, B.ht + 0.22, 0 }, { 0, 0, -10 }, 3)
	K:cyl(0.2, 2.2, { 0, B.sy, 0 }, nil, "bianco")
	for i = 0, 2 do
		K:ball(0.28, { 0, B.hipY + 0.4 + i * 0.5, -B.td / 2 - 0.05 }, 3)
	end
	B.lL:ball(0.32, { 0, -0.6, -B.td * 0.46 }, 3)
	B.lR:ball(0.32, { 0, -1.1, -B.td * 0.46 }, 3)
end

V.cowboy = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, pants = "blu_scuro", shoes = "cuoio", shoeH = 0.7, mouth = false })
	local H, K = B.hk, B.k
	for i = -1, 1, 2 do
		K:box({ B.tw * 0.32, B.th, 0.06 }, { i * (B.tw / 2 - B.tw * 0.16), B.hipY + B.th / 2, -B.td / 2 - 0.03 }, nil, "marrone")
	end
	K:box({ B.tw + 0.04, B.th, 0.06 }, { 0, B.hipY + B.th / 2, B.td / 2 + 0.03 }, nil, "marrone")
	K:box({ 1.1, 0.2, B.td + 0.06 }, { 0, B.sy - 0.1, 0 }, nil, "rosso")
	K:box({ 0.4, 0.4, 0.06 }, { 0, B.sy - 0.3, -B.td / 2 - 0.05 }, { 0, 0, 45 }, "rosso")
	belt(B, "marrone_scuro", "oro")
	K:box({ 0.3, 0.6, 0.15 }, { 0.75, B.hipY - 0.2, -B.td / 2 - 0.08 }, nil, "cuoio")
	K:cyl(0.12, 0.8, { -1.08, B.hipY - 0.1, 0 }, { 0, 0, 90 }, "senape")
	H:cyl(0.07, 2.3, { 0, B.ht + 0.02, 0 }, nil, "marrone")
	for i = -1, 1, 2 do
		H:box({ 0.5, 0.07, 1.6 }, { i * 1.0, B.ht + 0.14, 0 }, { 0, 0, i * 30 }, "marrone")
	end
	H:box({ B.hw * 0.85, 0.6, B.hd * 0.9 }, { 0, B.ht + 0.32, 0 }, nil, "marrone")
	H:box({ 0.14, 0.1, B.hd * 0.6 }, { 0, B.ht + 0.62, 0 }, nil, "marrone_scuro")
	H:box({ B.hw * 0.87, 0.12, B.hd * 0.92 }, { 0, B.ht + 0.1, 0 }, nil, "marrone_scuro")
	moustache(B, "marrone_scuro", 0.65)
	P.revolver(hand(B, "fwd"))
end

V.police = function(k)
	local B = body(k, { shirt = "blu_scuro", sleeveC = "blu_scuro", pants = "blu_notte", shoes = "nero", mouth = "marrone_scuro" })
	local H, K = B.hk, B.k
	K:box({ 0.2, 1.0, 0.04 }, { 0, B.sy - 0.6, -B.td / 2 - 0.02 }, nil, "nero")
	K:box({ 0.26, 0.32, 0.05 }, { -0.5, B.hipY + 1.45, -B.td / 2 - 0.03 }, nil, "oro", "Metal")
	belt(B, "nero", "argento")
	K:box({ 0.3, 0.5, 0.3 }, { 0.85, B.hipY - 0.1, -0.1 }, nil, "nero")
	H:box({ B.hw + 0.06, 0.3, B.hd + 0.06 }, { 0, B.ht - 0.05, 0 }, nil, "nero")
	H:cyl(0.22, B.hw * 1.5, { 0, B.ht + 0.2, -0.05 }, nil, "blu_scuro")
	H:box({ B.hw * 0.9, 0.06, 0.45 }, { 0, B.ht - 0.18, B.hf - 0.2 }, nil, "nero")
	H:box({ 0.24, 0.24, 0.04 }, { 0, B.ht + 0.02, B.hf - 0.06 }, nil, "oro", "Metal")
	hair(B, "short", "marrone_scuro")
	local h = hand(B, "fwd")
	h:cyl(1.3, 0.15, { 0, 0.45, 0 }, nil, "nero")
end

V.soldier = function(k)
	local B = body(k, { shirt = "oliva", mat = "Fabric", sleeveC = "oliva", pants = "oliva", pmat = "Fabric", shoes = "nero", shoeH = 0.6 })
	local H, K = B.hk, B.k
	K:box({ 0.55, 0.4, 0.04 }, { 0.4, B.hipY + 0.95, -B.td / 2 - 0.01 }, nil, "verde_scuro")
	K:box({ 0.5, 0.35, 0.04 }, { -0.45, B.hipY + 1.5, -B.td / 2 - 0.01 }, nil, "marrone")
	B.lL:box({ 0.4, 0.45, 0.04 }, { 0, -0.6, -B.td * 0.46 - 0.01 }, nil, "verde_scuro")
	for i = -1, 1, 2 do
		K:box({ 0.42, 0.38, 0.2 }, { i * 0.45, B.hipY + 0.45, -B.td / 2 - 0.1 }, nil, "verde_scuro")
	end
	belt(B, "verde_scuro", "ferro")
	domeHelmet(B, "verde_scuro", nil, 1.45)
	K:box({ 1.4, 1.5, 0.6 }, { 0, B.hipY + 1.1, B.td / 2 + 0.3 }, nil, "verde_scuro")
	K:cyl(1.4, 0.38, { 0, B.hipY + 1.98, B.td / 2 + 0.3 }, { 0, 0, 90 }, "oliva")
	P.rifle(hand(B, "fwd"))
end

local function crown(B, c, h, jewel, points)
	local H = B.hk
	H:cyl(h, B.hw * 1.0, { 0, B.ht + h / 2 - 0.05, 0 }, nil, c, "Metal")
	local n = points or 4
	for a = 0, n - 1 do
		local f = H:at({ 0, B.ht + h - 0.05, 0 }, { 0, a * 360 / n, 0 })
		f:box({ 0.16, 0.42, 0.08 }, { 0, 0.15, -B.hw * 0.47 }, nil, c, "Metal")
		f:ball(0.15, { 0, 0.4, -B.hw * 0.47 }, c, "Metal")
	end
	H:ball(0.18, { 0, B.ht + h / 2 - 0.05, B.hf - 0.04 }, jewel or "rosso")
end

V.king = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, pants = 1, shoes = "nero", mouth = false })
	local K = B.k
	robe(B, 1, 0.3)
	belt(B, "oro", "oro")
	cape(B, "rosso")
	K:box({ B.tw + 0.3, 0.38, B.td + 0.45 }, { 0, B.sy - 0.05, 0.05 }, nil, "bianco", "Fabric")
	for i = -1, 1, 2 do
		K:box({ 0.1, 0.16, 0.04 }, { i * 0.55, B.sy - 0.05, -B.td / 2 - 0.25 }, nil, "nero")
	end
	crown(B, "oro", 0.35)
	beard(B, "marrone", 0.7)
	moustache(B, "marrone", 0.7)
	hair(B, "short", "marrone")
	P.sceptre(hand(B, "up"))
end

V.queen = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, pants = 1, shoes = 1, mouth = "rosso" })
	local K = B.k
	local hy = B.hipY
	K:box({ B.tw + 0.15, 0.6, B.td + 0.2 }, { 0, hy - 0.2, 0 }, nil, 1)
	K:box({ B.tw + 0.5, 0.7, B.td + 0.55 }, { 0, hy - 0.85, 0 }, nil, 1)
	K:box({ B.tw + 0.9, 0.82, B.td + 0.95 }, { 0, 0.41, 0 }, nil, 1)
	K:box({ B.tw + 0.95, 0.12, B.td + 1.0 }, { 0, 0.07, 0 }, nil, 3)
	belt(B, "oro")
	B.aL:ball(1.15, { 0, -0.3, 0 }, 1)
	B.aR:ball(1.15, { 0, -0.3, 0 }, 1)
	K:ball(0.22, { 0, B.sy - 0.4, -B.td / 2 - 0.06 }, "azzurro")
	hair(B, "long", "giallo")
	crown(B, "oro", 0.2, "azzurro", 5)
	P.sceptre(hand(B, "up"), "azzurro")
end

V.viking = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, pants = 2, shoes = "pelo_grigio", shoeMat = "Fabric", shoeH = 0.6, bw = 1.15, mouth = false })
	local H, K = B.hk, B.k
	K:box({ B.tw + 0.25, 0.45, B.td + 0.4 }, { 0, B.sy - 0.05, 0.05 }, nil, "pelo_grigio", "Fabric")
	belt(B, "cuoio", "ferro")
	H:ball(B.hw * 1.25, { 0, B.ht - 0.05, 0.08 }, "ferro", "Metal")
	H:box({ B.hw + 0.1, 0.14, B.hd + 0.1 }, { 0, B.ht - 0.15, 0 }, nil, "bronzo", "Metal")
	H:box({ 0.12, 0.45, 0.06 }, { 0, B.hcy + 0.2, B.hf - 0.06 }, nil, "ferro", "Metal")
	for i = -1, 1, 2 do
		local f = H:at({ i * (B.hw / 2 + 0.05), B.ht - 0.05, 0 }, { 0, 0, -i * 60 })
		f:cyl(0.55, 0.24, { 0, 0.25, 0 }, nil, "osso")
		local f2 = f:at({ 0, 0.5, 0 }, { 0, 0, i * 50 })
		f2:cyl(0.5, 0.15, { 0, 0.22, 0 }, nil, "osso")
	end
	beard(B, "arancione", 1.0)
	moustache(B, "arancione", 0.75)
	hair(B, "long", "arancione")
	P.shieldRound(B, "legno", "ferro", "ferro")
	P.axe(hand(B, "diag"))
end

V.caveman = function(k)
	local B = body(k, { shirt = "pelle", sleeve = "none", pants = "pelle", shoes = "pelle", shoeH = 0.2, bw = 1.15, mouth = false })
	local H, K = B.hk, B.k
	local fur = "pelo_arancio"
	K:box({ B.tw + 0.06, B.th * 0.62, B.td + 0.06 }, { 0, B.hipY + B.th * 0.31, 0 }, nil, fur, "Fabric")
	K:box({ 0.5, 1.3, B.td + 0.08 }, { -0.35, B.sy - 0.5, 0 }, { 0, 0, 25 }, fur, "Fabric")
	skirt(B, fur, 0.8, 0.16, "Fabric")
	K:box({ 0.3, 0.22, 0.04 }, { 0.5, B.hipY + 0.4, -B.td / 2 - 0.04 }, nil, "marrone_scuro")
	K:box({ 0.25, 0.2, 0.04 }, { -0.5, B.hipY - 0.3, -B.td / 2 - 0.1 }, nil, "marrone_scuro")
	K:box({ 0.22, 0.2, 0.04 }, { 0.2, B.hipY + 0.95, -B.td / 2 - 0.04 }, nil, "marrone_scuro")
	hair(B, "long", "marrone_scuro")
	H:box({ B.hw + 0.2, 0.3, B.hd + 0.2 }, { 0, B.ht + 0.12, 0.05 }, { 0, 0, 6 }, "marrone_scuro")
	beard(B, "marrone_scuro", 0.6)
	H:box({ B.hw * 0.75, 0.1, 0.06 }, { 0, B.hcy + 0.28, B.hf - 0.03 }, nil, "marrone_scuro")
	P.club(hand(B, "diag"), 1.0)
end

V.doctor = function(k)
	local B = body(k, { shirt = "verde_acqua", sleeveC = "bianco", pants = "verde_acqua", shoes = "bianco", mouth = "marrone_scuro" })
	local H, K = B.hk, B.k
	sidePanels(B, "bianco", 0.34)
	coatTails(B, "bianco", 1.0)
	K:box({ 0.9, 0.08, B.td + 0.08 }, { 0, B.sy - 0.02, 0 }, nil, "nero")
	for i = -1, 1, 2 do
		K:box({ 0.07, 0.85, 0.06 }, { i * 0.28, B.sy - 0.45, -B.td / 2 - 0.07 }, { 0, 0, i * 10 }, "nero")
	end
	K:cyl(0.06, 0.3, { 0.2, B.hipY + 1.05, -B.td / 2 - 0.1 }, { 90, 0, 0 }, "argento", "Metal")
	H:box({ B.hw + 0.04, 0.08, B.hd + 0.04 }, { 0, B.ht - 0.15, 0 }, nil, "nero")
	H:cyl(0.05, 0.42, { 0.18, B.ht - 0.15, B.hf - 0.06 }, { 90, 0, 0 }, "argento", "Metal")
	hair(B, "short", "marrone_scuro")
	local h = hand(B, "up", true)
	h:box({ 0.08, 0.85, 0.65 }, { 0, 0.3, -0.2 }, nil, "legno_chiaro")
	h:box({ 0.05, 0.7, 0.55 }, { -0.05, 0.27, -0.2 }, nil, "bianco")
end

V.firefighter = function(k)
	local c = "senape"
	local B = body(k, { shirt = c, mat = "Fabric", sleeveC = c, glove = "nero", pants = c, pmat = "Fabric", shoes = "nero", shoeH = 0.6, bw = 1.1 })
	local H, K = B.hk, B.k
	local st = "giallo_chiaro"
	band(B, st, B.hipY + 0.35, 0.14)
	band(B, st, B.hipY + 1.25, 0.14)
	B.aL:box({ B.aw + 0.04, 0.14, B.ad + 0.04 }, { 0, -1.2, 0 }, nil, st)
	B.aR:box({ B.aw + 0.04, 0.14, B.ad + 0.04 }, { 0, -1.2, 0 }, nil, st)
	B.lL:box({ B.lw + 0.04, 0.14, B.td + 0.02 }, { 0, -1.0, 0 }, nil, st)
	B.lR:box({ B.lw + 0.04, 0.14, B.td + 0.02 }, { 0, -1.0, 0 }, nil, st)
	H:ball(B.hw * 1.3, { 0, B.ht - 0.05, 0.12 }, "rosso")
	H:box({ B.hw + 0.5, 0.08, B.hd + 0.9 }, { 0, B.hcy + 0.3, 0.3 }, nil, "rosso")
	H:box({ 0.48, 0.5, 0.06 }, { 0, B.ht + 0.12, -0.64 }, { -15, 0, 0 }, "oro", "Metal")
	H:box({ 0.14, 0.15, 1.3 }, { 0, B.ht + 0.68, 0.12 }, nil, "rosso")
	K:cyl(1.5, 0.55, { 0, B.hipY + 1.1, B.td / 2 + 0.32 }, nil, "argento", "Metal")
	belt(B, "nero")
	local h = hand(B, "fwd")
	h:cyl(0.6, 0.24, { 0, 0.25, 0 }, nil, "oro", "Metal")
	h:cyl(0.25, 0.15, { 0, 0.65, 0 }, nil, "nero")
	h:cyl(1.4, 0.26, { 0, -0.15, -0.75 }, { 90, 0, 0 }, "rosso_scuro")
	h:cyl(1.2, 0.26, { 0, -0.7, -1.45 }, nil, "rosso_scuro")
end

local function overalls(B, c, button)
	local K = B.k
	band(B, c, B.hipY + 0.15, 0.3)
	K:box({ B.tw * 0.6, B.th * 0.5, 0.08 }, { 0, B.hipY + B.th * 0.25, -B.td / 2 - 0.04 }, nil, c)
	for i = -1, 1, 2 do
		K:box({ 0.18, B.th * 0.55, 0.06 }, { i * 0.45, B.hipY + B.th * 0.75, -B.td / 2 - 0.03 }, nil, c)
		K:box({ 0.18, B.th * 0.55, 0.06 }, { i * 0.45, B.hipY + B.th * 0.75, B.td / 2 + 0.03 }, nil, c)
		K:box({ 0.12, 0.12, 0.04 }, { i * 0.45, B.hipY + B.th * 0.5, -B.td / 2 - 0.1 }, nil, button, "Metal")
	end
end

V.farmer = function(k)
	local B = body(k, { shirt = "rosso", sleeveC = "rosso", pants = "blu", shoes = "marrone_scuro", shoeH = 0.5, mouth = "marrone_scuro" })
	local H = B.hk
	B.k:box({ 0.1, B.th - 0.1, B.td + 0.03 }, { -0.75, B.hipY + B.th / 2, 0 }, nil, "rosso_scuro")
	B.k:box({ 0.1, B.th - 0.1, B.td + 0.03 }, { 0.75, B.hipY + B.th / 2, 0 }, nil, "rosso_scuro")
	B.aL:box({ B.aw + 0.03, 0.1, B.ad + 0.03 }, { 0, -0.7, 0 }, nil, "rosso_scuro")
	B.aR:box({ B.aw + 0.03, 0.1, B.ad + 0.03 }, { 0, -0.7, 0 }, nil, "rosso_scuro")
	overalls(B, "blu", "oro")
	hatBrim(B, "sabbia", 2.4, 0.45, 1.1, "rosso")
	H:box({ 0.04, 0.04, 0.55 }, { 0.15, B.hcy - 0.25, B.hf - 0.22 }, { 0, -25, -10 }, "giallo")
	hair(B, "short", "marrone")
	P.trident(hand(B, "up"), B.handY - 0.1, 2.6, "legno", "ferro")
end

V.scientist = function(k)
	local B = body(k, { shirt = "celeste", sleeveC = "bianco", pants = "grigio_scuro", shoes = "nero", mouth = "marrone_scuro" })
	local H, K = B.hk, B.k
	sidePanels(B, "bianco", 0.34)
	coatTails(B, "bianco", 1.1)
	K:box({ 0.18, 0.9, 0.04 }, { 0, B.sy - 0.55, -B.td / 2 - 0.02 }, nil, "rosso")
	hair(B, "wild", "bianco")
	H:box({ B.hw + 0.06, 0.12, B.hd + 0.06 }, { 0, B.hcy + 0.4, 0 }, nil, "nero")
	for i = -1, 1, 2 do
		H:cyl(0.14, 0.32, { i * 0.22, B.hcy + 0.4, B.hf - 0.08 }, { 90, 0, 0 }, "ciano", "Glass")
	end
	moustache(B, "bianco", 0.7)
	P.flask(hand(B, "up"), "neon_verde")
	P.flask(hand(B, "up", true), "neon_rosa")
end

V.superhero = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, glove = 2, pants = 1, shoes = 2, shoeH = 0.8, bw = 1.18, eyes = false, mouth = "marrone_scuro" })
	local H, K = B.hk, B.k
	H:box({ B.hw + 0.04, 0.3, B.hd + 0.04 }, { 0, B.hcy + 0.1, 0 }, nil, 2)
	for i = -1, 1, 2 do
		H:box({ 0.22, 0.12, 0.04 }, { i * 0.22, B.hcy + 0.1, -B.hd / 2 - 0.04 }, nil, "bianco")
	end
	hair(B, "short", "nero")
	cape(B, 2)
	K:box({ 0.75, 0.75, 0.05 }, { 0, B.hipY + 1.35, -B.td / 2 - 0.03 }, { 0, 0, 45 }, 3)
	K:box({ 0.4, 0.4, 0.05 }, { 0, B.hipY + 1.35, -B.td / 2 - 0.06 }, { 0, 0, 45 }, 1)
	belt(B, 3, "oro")
	K:box({ B.tw + 0.06, 0.45, B.td + 0.06 }, { 0, B.hipY - 0.12, 0 }, nil, 2)
end

V.villain = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, glove = "nero", pants = 1, shoes = "nero", shoeH = 0.6, bw = 1.1, eyes = false })
	local H, K = B.hk, B.k
	H:box({ B.hw + 0.16, B.hs + 0.12, B.hd + 0.16 }, { 0, B.hcy + 0.05, 0.06 }, nil, 2, "Fabric")
	local fz = 0.06 - (B.hd + 0.16) / 2
	H:box({ B.hw * 0.9, B.hs * 0.85, 0.08 }, { 0, B.hcy - 0.02, fz - 0.03 }, nil, "acciaio", "Metal")
	for i = -1, 1, 2 do
		H:box({ 0.24, 0.09, 0.04 }, { i * 0.22, B.hcy + 0.1, fz - 0.08 }, { 0, 0, -i * 14 }, "neon_rosso", "Neon")
	end
	H:box({ 0.4, 0.06, 0.04 }, { 0, B.hcy - 0.25, fz - 0.08 }, nil, "nero")
	cape(B, 2)
	pauldrons(B, "acciaio", "Metal", 0.2)
	B.aL:wedge({ 0.2, 0.5, 0.45 }, { 0, 0.3, 0 }, nil, "acciaio", "Metal")
	B.aR:wedge({ 0.2, 0.5, 0.45 }, { 0, 0.3, 0 }, nil, "acciaio", "Metal")
	belt(B, "nero", "osso")
	local h = hand(B, "up")
	h:ball(0.6, { 0, 0.3, -0.1 }, "neon_viola", "Neon")
	h:light({ 0, 0.3, -0.1 }, "neon_viola", 8, 1.5)
end

V.elf = function(k)
	local B = body(k, { shirt = "verde", sleeveC = "verde", pants = "marrone", shoes = "marrone_scuro", shoeH = 0.75, bw = 0.9, leg = 1.08, mouth = "marrone_scuro" })
	local H, K = B.hk, B.k
	for i = -1, 1, 2 do
		H:box({ 0.55, 0.16, 0.12 }, { i * (B.hw / 2 + 0.3), B.hcy + 0.2, -0.05 }, { 0, 0, i * 35 }, B.skin)
	end
	hair(B, "long", "giallo_chiaro")
	skirt(B, "verde", 0.65)
	belt(B, "marrone", "oro")
	cape(B, "verde_scuro")
	K:cyl(1.4, 0.42, { 0.3, B.sy - 0.6, B.td / 2 + 0.35 }, { 0, 0, -25 }, "cuoio")
	for i = -1, 1 do
		K:box({ 0.08, 0.3, 0.12 }, { 0.62 + i * 0.1, B.sy + 0.15 + i * 0.03, B.td / 2 + 0.35 }, { 0, 0, -25 }, "bianco")
	end
	P.bow(hand(B, "up", true):at({ 0, 0, 0 }, { 0, 90, 0 }))
end

V.dwarf = function(k)
	local B = body(k, { sc = 0.95, leg = 0.62, tor = 0.85, bw = 1.35, hs = 1.05, arm = 0.8, shirt = 1, sleeveC = "ferro", pants = 2, shoes = "marrone_scuro", shoeH = 0.4, mouth = false })
	local H = B.hk
	beard(B, "rame", 1.4, 1.0)
	moustache(B, "rame", 0.9)
	H:ball(B.hw * 1.25, { 0, B.ht - 0.05, 0.08 }, "acciaio", "Metal")
	H:box({ B.hw + 0.1, 0.14, B.hd + 0.1 }, { 0, B.ht - 0.15, 0 }, nil, "bronzo", "Metal")
	H:box({ 0.12, 0.45, 0.06 }, { 0, B.hcy + 0.2, B.hf - 0.06 }, nil, "acciaio", "Metal")
	H:box({ 0.15, 0.3, 1.2 }, { 0, B.ht + 0.55, 0.08 }, nil, "bronzo", "Metal")
	B.k:box({ B.tw + 0.06, 0.4, B.td + 0.06 }, { 0, B.hipY + 0.2, 0 }, nil, "cuoio")
	B.k:box({ 0.5, 0.45, 0.06 }, { 0, B.hipY + 0.2, -B.td / 2 - 0.05 }, nil, "oro", "Metal")
	local h = hand(B, "diag")
	h:cyl(1.8, 0.16, { 0, 0.5, 0 }, nil, "legno")
	h:box({ 0.55, 0.55, 1.0 }, { 0, 1.45, 0 }, nil, "ferro", "Metal")
end

V.goblin = function(k)
	local gs = "#78a03c"
	local B = body(k, { sc = 0.68, hs = 1.4, bw = 0.85, arm = 1.1, leg = 0.85, skin = gs, shirt = "cuoio", sleeve = "none", pants = gs, shoes = gs, shoeH = 0.2, eyeC = "giallo", eyeMat = "Neon" })
	local H, K = B.hk, B.k
	K:box({ B.tw * 0.6, 0.7, B.td + 0.06 }, { 0, B.hipY - 0.2, 0 }, nil, "cuoio")
	K:box({ 0.35, 0.3, 0.05 }, { -0.4, B.hipY - 0.05, -B.td / 2 - 0.03 }, { 0, 0, 20 }, "cuoio")
	for i = -1, 1, 2 do
		H:box({ 0.9, 0.14, 0.32 }, { i * (B.hw / 2 + 0.42), B.hcy + 0.15, 0.05 }, { 0, 0, i * 18 }, gs)
	end
	H:box({ 0.2, 0.2, 0.45 }, { 0, B.hcy - 0.08, B.hf - 0.2 }, { -15, 0, 0 }, gs)
	H:box({ 0.6, 0.1, 0.04 }, { 0, B.hcy - 0.38, B.hf - 0.02 }, nil, "bianco")
	P.dagger(hand(B, "diag"))
end

V.orc = function(k)
	local os = "#5f874b"
	local B = body(k, { sc = 1.2, bw = 1.35, skin = os, shirt = "cuoio", sleeve = "none", pants = "marrone_scuro", shoes = "nero", shoeH = 0.5, hs = 0.95, eyeC = "rosso" })
	local H, K = B.hk, B.k
	for i = -1, 1, 2 do
		H:wedge({ 0.1, 0.32, 0.12 }, { i * 0.25, B.hcy - 0.18, B.hf - 0.07 }, nil, "osso")
	end
	H:box({ B.hw + 0.04, 0.14, 0.2 }, { 0, B.hcy + 0.26, B.hf - 0.05 }, nil, "#4b6e3c")
	H:cyl(0.45, 0.32, { 0, B.ht + 0.2, 0.15 }, nil, "nero")
	H:cyl(0.8, 0.2, { 0, B.ht + 0.1, 0.55 }, { 60, 0, 0 }, "nero")
	B.aL:box({ B.aw + 0.3, 0.45, B.ad + 0.3 }, { 0, -0.12, 0 }, nil, "ferro", "Metal")
	B.aL:wedge({ 0.15, 0.45, 0.35 }, { -0.2, 0.3, 0 }, nil, "osso")
	B.aL:wedge({ 0.15, 0.45, 0.35 }, { 0.2, 0.3, 0 }, nil, "osso")
	sash(B, "marrone_scuro", 0.3)
	belt(B, "marrone_scuro", "ferro")
	P.axe(hand(B, "diag"), 1.35, true)
end

V.troll = function(k)
	local ts = "#788c96"
	local B = body(k, { sc = 1.4, bw = 1.25, skin = ts, shirt = ts, sleeve = "none", pants = "marrone", shoes = ts, shoeH = 0.3, shoeL = 0.3, arm = 1.35, leg = 0.8, hs = 0.85, neckZ = -0.35, neckY = -0.15, eyeC = "giallo" })
	local H, K = B.hk, B.k
	H:box({ 0.22, 0.22, 0.65 }, { 0, B.hcy - 0.05, B.hf - 0.3 }, { -20, 0, 0 }, ts)
	H:ball(0.3, { 0, B.hcy - 0.2, B.hf - 0.6 }, ts)
	for i = -1, 1, 2 do
		H:box({ 0.12, 0.5, 0.35 }, { i * (B.hw / 2 + 0.06), B.hcy, 0 }, { 0, 0, -i * 25 }, ts)
		H:box({ 0.07, 0.12, 0.04 }, { i * 0.12, B.hcy - 0.32, B.hf - 0.02 }, nil, "bianco")
	end
	H:wedge({ 0.35, 0.55, 0.6 }, { 0, B.ht + 0.22, 0 }, nil, "marrone_scuro")
	skirt(B, "marrone", 0.8, 0.12, "Fabric")
	K:ball(1.7, { 0, B.hipY + 0.75, -0.22 }, ts)
	local h = hand(B, "diag")
	h:cyl(3.0, 0.45, { 0, 1.1, 0 }, { 0, 0, 5 }, "corteccia", "Wood")
	h:cyl(0.8, 0.2, { 0.35, 1.6, 0 }, { 0, 0, -40 }, "corteccia", "Wood")
	h:ball(0.6, { 0.6, 1.95, 0 }, "foglia")
end

V.ogre = function(k)
	local gs = "#a5aa5f"
	local B = body(k, { sc = 1.5, bw = 1.5, deep = 1.3, skin = gs, shirt = gs, sleeve = "none", legBands = { { 0.45, "cuoio", 1.03 }, { 0.55, gs } }, shoes = gs, shoeH = 0.3, hs = 0.85, leg = 0.75, mouth = "nero" })
	local H, K = B.hk, B.k
	K:ball(2.1, { 0, B.hipY + 0.8, -0.35 }, gs)
	for i = -1, 1, 2 do
		K:box({ B.tw * 0.25, B.th, B.td + 0.06 }, { i * (B.tw / 2 - B.tw * 0.125 + 0.02), B.hipY + B.th / 2, 0 }, nil, "marrone")
		H:cyl(0.45, 0.24, { i * (B.hw / 2 + 0.2), B.hcy + 0.05, 0 }, { 0, 0, 90 }, gs)
		H:wedge({ 0.08, 0.18, 0.08 }, { i * 0.2, B.hcy - 0.2, B.hf - 0.05 }, nil, "bianco")
	end
	band(B, "senape", B.hipY + 0.05, 0.2)
	H:wedge({ 0.2, 0.3, 0.3 }, { 0, B.ht + 0.12, 0 }, nil, "marrone_scuro")
	local h = hand(B, "diag")
	h:cyl(2.2, 0.32, { 0, 0.8, 0 }, nil, "osso")
	for i = -1, 1, 2 do
		h:ball(0.5, { i * 0.18, 1.95, 0 }, "osso")
		h:ball(0.45, { i * 0.15, -0.3, 0 }, "osso")
	end
end

V.giant = function(k)
	local B = body(k, { sc = 1.6, shirt = 1, sleeve = "short", mat = "Fabric", pants = 2, shoes = "cuoio", shoeH = 0.3, mouth = false })
	local K = B.k
	skirt(B, 1, 0.75, 0.12, "Fabric")
	band(B, "senape", B.hipY + 0.12, 0.18)
	sash(B, "cuoio", 0.25)
	K:box({ 1.1, 1.2, 0.7 }, { -0.3, B.hipY + 1.0, B.td / 2 + 0.35 }, { 0, 0, 10 }, "cartone", "Fabric")
	hair(B, "long", "marrone")
	beard(B, "marrone", 0.8)
	moustache(B, "marrone", 0.7)
	P.club(hand(B, "diag"), 1.1)
end

V.titan = function(k)
	local B = body(k, { sc = 1.55, bw = 1.25, skin = "bronzo", smat = "Metal", shirt = "bronzo", mat = "Metal", sleeve = "none", legBands = { { 0.5, "bronzo", 1, "Metal" }, { 0.5, "oro", 1.05, "Metal" } }, shoes = "oro", shoeMat = "Metal", eyes = false })
	local H, K = B.hk, B.k
	K:box({ B.tw + 0.08, B.th * 0.8, B.td + 0.08 }, { 0, B.hipY + B.th * 0.58, 0 }, nil, "oro", "Metal")
	K:box({ 0.08, 0.7, 0.04 }, { 0, B.hipY + 1.2, -B.td / 2 - 0.06 }, nil, "rame")
	for x = -1, 1, 2 do
		for j = 0, 1 do
			K:box({ B.tw * 0.24, 0.75, 0.08 }, { x * (0.22 + j * B.tw * 0.25), B.hipY - 0.3, -B.td / 2 - 0.05 }, nil, 1, "Fabric")
		end
	end
	H:box({ B.hw + 0.14, B.hs + 0.12, B.hd + 0.14 }, { 0, B.hcy + 0.02, 0 }, nil, "oro", "Metal")
	local fz = -(B.hd + 0.14) / 2 - 0.02
	H:box({ B.hw * 0.8, 0.13, 0.05 }, { 0, B.hcy + 0.1, fz }, nil, "fiamma", "Neon")
	H:box({ 0.14, 0.45, 0.05 }, { 0, B.hcy - 0.15, fz }, nil, "nero")
	H:box({ 0.24, 0.6, 1.5 }, { 0, B.ht + 0.35, 0.05 }, nil, 1, "Fabric")
	H:light({ 0, B.hcy, -0.8 }, "fiamma", 12, 2)
	P.spear(hand(B, "up"), B.handY - 0.1, 3.5, "bronzo", "oro")
	P.shieldRound(B, "oro", "bronzo", "oro", 1.9)
end

V.angel = function(k)
	local B = body(k, { shirt = "bianco", sleeveC = "bianco", pants = "bianco", shoes = "oro", lift = 0.3, mouth = "rosa" })
	local H = B.hk
	robe(B, "bianco", 0.3)
	belt(B, "oro")
	hair(B, "short", "giallo_chiaro")
	H:ball(0.3, { 0.25, B.ht + 0.08, -0.2 }, "giallo_chiaro")
	H:ball(0.3, { -0.25, B.ht + 0.08, -0.15 }, "giallo_chiaro")
	for a = 0, 5 do
		local f = H:at({ 0, B.ht + 0.45, 0.1 }, { 0, a * 60, 0 })
		f:box({ 0.5, 0.07, 0.07 }, { 0, 0, -0.42 }, nil, "oro", "Neon")
	end
	wings(B, "feather", "bianco")
	B.k:light({ 0, B.sy, 0 }, "sacro", 10, 1)
end

V.demon = function(k)
	local ds = "rosso"
	local B = body(k, { skin = ds, shirt = ds, sleeve = "none", pants = "nero", shoes = "nero", shoeH = 0.4, bw = 1.15, eyeC = "giallo", eyeMat = "Neon" })
	local H = B.hk
	for i = -1, 1, 2 do
		local f = H:at({ i * 0.35, B.ht - 0.05, -0.1 }, { 0, 0, -i * 25 })
		f:cyl(0.45, 0.24, { 0, 0.2, 0 }, nil, "nero")
		local f2 = f:at({ 0, 0.42, 0 }, { 0, 0, i * 45 })
		f2:cyl(0.4, 0.14, { 0, 0.18, 0 }, nil, "nero")
	end
	H:box({ 0.25, 0.32, 0.12 }, { 0, B.hcy - 0.42, B.hf - 0.06 }, nil, "nero")
	hair(B, "slick", "nero")
	wings(B, "bat", "rosso_scuro")
	local t = B.k:joint("Tail", { 0, B.hipY + 0.1, B.td / 2 })
	t:cyl(1.3, 0.14, { 0, -0.35, 0.55 }, { -60, 0, 0 }, ds)
	t:cyl(0.9, 0.12, { 0, -0.75, 1.4 }, { -100, 0, 0 }, ds)
	t:box({ 0.35, 0.35, 0.08 }, { 0, -0.65, 1.95 }, { 0, 0, 45 }, "nero")
	P.trident(hand(B, "up"), B.handY - 0.1, 2.8, "nero", "nero")
end

V.ghost_body = function(k)
	local gc, tr = "bianco", 0.3
	local B = body(k, { noLegs = true, lift = 0.4, head = "ball", skin = gc, shirt = gc, sleeveC = gc, glove = gc, tr = tr, armFwd = true, eyes = false })
	local H, K = B.hk, B.k
	for i = -1, 1, 2 do
		H:box({ 0.26, 0.4, 0.08 }, { i * 0.24, B.hcy + 0.05, -0.64 }, nil, "nero")
	end
	H:box({ 0.26, 0.3, 0.08 }, { 0, B.hcy - 0.3, -0.6 }, nil, "nero")
	K:box({ B.tw * 0.9, 0.7, B.td * 0.9 }, { 0, B.hipY - 0.35, 0 }, nil, gc, nil, tr)
	local t = K:joint("Tail", { 0, B.hipY - 0.7, 0 })
	t:box({ B.tw * 0.65, 0.6, B.td * 0.7 }, { 0.1, -0.3, 0.1 }, { 0, 0, -6 }, gc, nil, tr)
	t:box({ B.tw * 0.4, 0.5, B.td * 0.5 }, { 0.25, -0.8, 0.2 }, { 0, 0, -12 }, gc, nil, tr)
	t:wedge({ B.tw * 0.25, 0.45, B.td * 0.4 }, { 0.35, -1.25, 0.25 }, { 180, 0, 0 }, gc, nil, tr)
	K:light({ 0, B.sy, 0 }, "celeste", 8, 1)
end

V.scarecrow = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, glove = "senape", skin = "cartone", smat = "Fabric", pants = "blu", shoes = "cuoio", armRotL = { 0, 0, -90 }, armRotR = { 0, 0, 90 }, eyes = false })
	local H, K = B.hk, B.k
	for i = -1, 1, 2 do
		H:cyl(0.05, 0.24, { i * 0.22, B.hcy + 0.12, B.hf - 0.03 }, { 90, 0, 0 }, "nero")
	end
	H:box({ 0.55, 0.05, 0.04 }, { 0, B.hcy - 0.22, B.hf - 0.02 }, nil, "nero")
	for x = -1, 1 do
		H:box({ 0.04, 0.16, 0.04 }, { x * 0.18, B.hcy - 0.22, B.hf - 0.03 }, nil, "nero")
	end
	H:box({ 0.16, 0.16, 0.05 }, { 0, B.hcy - 0.05, B.hf - 0.03 }, { 0, 0, 45 }, "arancione")
	hatPointy(B, "marrone", 2.1, 0.9, 25)
	K:box({ 0.7, 0.3, 0.7 }, { 0, B.sy + 0.05, 0 }, { 0, 45, 0 }, "senape")
	K:box({ 0.42, 0.42, 0.04 }, { 0.45, B.hipY + 0.5, -B.td / 2 - 0.02 }, nil, 2)
	B.lL:box({ 0.36, 0.36, 0.04 }, { 0, -0.9, -B.td * 0.46 - 0.02 }, nil, "marrone")
	B.aL:box({ 0.55, 0.4, 0.55 }, { 0, -B.al - 0.1, 0 }, { 0, 45, 0 }, "senape")
	B.aR:box({ 0.55, 0.4, 0.55 }, { 0, -B.al - 0.1, 0 }, { 0, 45, 0 }, "senape")
	K:cyl(B.sy + 0.9, 0.25, { 0, (B.sy + 0.9) / 2, B.td / 2 + 0.2 }, nil, "legno", "Wood")
	K:box({ 6.6, 0.22, 0.22 }, { 0, B.sy - 0.05, B.td / 2 + 0.15 }, nil, "legno", "Wood")
end

V.snowman = function(k)
	local K = wrap(k, 1)
	K:ball(2.5, { 0, 1.2, 0 }, "neve")
	K:ball(1.9, { 0, 3.0, 0 }, "neve")
	K:ball(0.2, { 0, 2.75, -0.9 }, "nero")
	K:ball(0.2, { 0, 3.2, -0.92 }, "nero")
	K:ball(0.22, { 0, 1.6, -1.18 }, "nero")
	K:cyl(0.3, 1.45, { 0, 3.85, 0 }, nil, "rosso", "Fabric")
	K:box({ 0.32, 0.85, 0.12 }, { 0.35, 3.45, -0.68 }, { 10, 0, 0 }, "rosso", "Fabric")
	local H = K:joint("Head", { 0, 3.85, 0 })
	H:ball(1.4, { 0, 0.6, 0 }, "neve")
	for i = -1, 1, 2 do
		H:ball(0.17, { i * 0.22, 0.78, -0.6 }, "nero")
		H:ball(0.11, { i * 0.2, 0.32, -0.6 }, "nero")
	end
	H:ball(0.11, { 0, 0.27, -0.63 }, "nero")
	H:cyl(0.55, 0.16, { 0, 0.6, -0.9 }, { 90, 0, 0 }, "arancione")
	H:cyl(0.08, 1.5, { 0, 1.22, 0 }, nil, "nero")
	H:cyl(0.9, 0.95, { 0, 1.7, 0 }, nil, "nero")
	H:cyl(0.18, 0.97, { 0, 1.38, 0 }, nil, "rosso")
	H:mark("Head", { 0, 0.6, 0 })
	for i = -1, 1, 2 do
		local nm = "ArmL"
		if i > 0 then
			nm = "ArmR"
		end
		local j = K:joint(nm, { i * 0.85, 3.3, 0 })
		local a = j:at({ 0, 0, 0 }, { 0, 0, i * 120 })
		a:cyl(1.6, 0.1, { 0, -0.8, 0 }, nil, "legno_scuro")
		a:cyl(0.45, 0.07, { i * 0.12, -1.3, 0 }, { 0, 0, i * 35 }, "legno_scuro")
		if i > 0 then
			a:mark("Hand", { 0, -1.6, 0 })
		end
	end
end

V.gingerbread = function(k)
	local gb = "#b96e32"
	local B = body(k, { skin = gb, shirt = gb, sleeve = "none", pants = gb, shoes = gb, shoeH = 0, deep = 0.55, armD = 0.55, head = "none", eyes = false })
	local H, K = B.hk, B.k
	H:cyl(0.55, 1.55, { 0, 0.72, 0 }, { 90, 0, 0 }, gb)
	for i = -1, 1, 2 do
		H:ball(0.2, { i * 0.25, 0.88, -0.28 }, "bianco")
		H:box({ 0.2, 0.07, 0.05 }, { i * 0.22, 0.48, -0.28 }, { 0, 0, -i * 25 }, "bianco")
	end
	H:box({ 0.22, 0.07, 0.05 }, { 0, 0.41, -0.28 }, nil, "bianco")
	local cols = { 1, 2, 3 }
	for i = 0, 2 do
		K:ball(0.3, { 0, B.hipY + 0.45 + i * 0.5, -B.td / 2 - 0.05 }, cols[i + 1])
	end
	local a = { B.aL, B.aR }
	local l = { B.lL, B.lR }
	for i = 1, 2 do
		a[i]:box({ B.aw + 0.04, 0.09, B.ad + 0.04 }, { 0, -B.al + 0.4, 0 }, nil, "bianco")
		l[i]:box({ B.lw + 0.04, 0.09, B.td * 0.92 + 0.04 }, { 0, -B.ll + 0.35, 0 }, nil, "bianco")
	end
end

V.teddy_big = function(k)
	local B = body(k, { sc = 1.1, bw = 1.3, skin = 1, smat = "Fabric", shirt = 1, mat = "Fabric", sleeve = "none", armLC = 1, armRC = 1, glove = 2, pants = 1, pmat = "Fabric", shoes = 2, shoeMat = "Fabric", shoeH = 0.25, head = "ball", hs = 1.35, leg = 0.75, arm = 0.85 })
	local H, K = B.hk, B.k
	local r = B.hs * 0.56
	for i = -1, 1, 2 do
		H:ball(0.6, { i * 0.62, B.hcy + 0.65, 0.05 }, 1, "Fabric")
		H:cyl(0.06, 0.34, { i * 0.62, B.hcy + 0.65, -0.26 }, { 90, 0, 0 }, 2)
	end
	H:ball(0.7, { 0, B.hcy - 0.25, -r + 0.1 }, 2, "Fabric")
	H:ball(0.26, { 0, B.hcy - 0.12, -r - 0.24 }, "nero")
	K:cyl(0.06, B.tw * 0.62, { 0, B.hipY + 0.85, -B.td / 2 - 0.02 }, { 90, 0, 0 }, 2, "Fabric")
	for i = -1, 1, 2 do
		K:box({ 0.32, 0.32, 0.1 }, { i * 0.2, B.sy - 0.12, -B.td / 2 - 0.1 }, { 0, 0, 45 }, "rosso")
	end
	K:ball(0.18, { 0, B.sy - 0.12, -B.td / 2 - 0.14 }, "rosso_scuro")
end

V.mime = function(k)
	local B = body(k, { skin = "bianco", shirt = "bianco", sleeveC = "bianco", glove = "bianco", pants = "nero", shoes = "nero", mouth = "rosso", armRotR = { 95, 0, 0 }, armRotL = { 0, 0, -140 } })
	local H, K = B.hk, B.k
	for i = 0, 2 do
		band(B, "nero", B.hipY + 0.35 + i * 0.55, 0.18)
	end
	B.aL:box({ B.aw + 0.04, 0.16, B.ad + 0.04 }, { 0, -0.5, 0 }, nil, "nero")
	B.aR:box({ B.aw + 0.04, 0.16, B.ad + 0.04 }, { 0, -0.5, 0 }, nil, "nero")
	K:box({ 0.9, 0.2, B.td + 0.06 }, { 0, B.sy - 0.1, 0 }, nil, "rosso")
	K:box({ 0.2, 0.6, 0.06 }, { 0.25, B.sy - 0.4, -B.td / 2 - 0.05 }, { 0, 0, -10 }, "rosso")
	H:cyl(0.15, B.hw * 1.25, { 0.12, B.ht + 0.06, 0 }, { 0, 0, -10 }, "nero")
	H:cyl(0.12, 0.08, { 0.12, B.ht + 0.18, 0 }, nil, "nero")
	for i = -1, 1, 2 do
		H:box({ 0.22, 0.05, 0.04 }, { i * 0.22, B.hcy + 0.3, B.hf - 0.02 }, { 0, 0, -i * 15 }, "nero")
	end
	H:box({ 0.05, 0.18, 0.04 }, { 0.22, B.hcy - 0.12, B.hf - 0.02 }, nil, "nero")
end

V.football_player = function(k)
	local B = body(k, { shirt = 1, sleeve = "short", sleeveC = 1, legBands = { { 0.32, 2, 1.06 }, { 0.18, "pelle" }, { 0.5, 1 } }, shoes = "nero", shoeH = 0.3, mouth = "marrone_scuro" })
	local K = B.k
	for x = -1, 1 do
		K:box({ 0.22, B.th - 0.02, B.td + 0.03 }, { x * 0.55, B.hipY + B.th / 2, 0 }, nil, 2)
	end
	K:box({ 0.7, 0.1, B.td + 0.05 }, { 0, B.sy - 0.04, 0 }, nil, 3)
	K:box({ 0.4, 0.6, 0.04 }, { 0, B.hipY + 1.1, B.td / 2 + 0.03 }, nil, "bianco")
	hair(B, "short", "nero")
	K:ball(0.9, { 0.55, 0.45, -1.0 }, "bianco")
	K:box({ 0.6, 0.6, 0.6 }, { 0.55, 0.45, -1.0 }, { 45, 45, 0 }, "nero")
end

V.boxer = function(k)
	local B = body(k, { shirt = "pelle", sleeve = "none", pants = "pelle", shoes = "nero", shoeH = 0.7, bw = 1.15, mouth = "marrone_scuro", armRotL = { 45, 0, 0 }, armRotR = { 45, 0, 0 } })
	local K = B.k
	K:box({ B.tw + 0.14, 0.95, B.td + 0.14 }, { 0, B.hipY - 0.28, 0 }, nil, 1, "Fabric")
	K:box({ B.tw + 0.18, 0.2, B.td + 0.18 }, { 0, B.hipY + 0.12, 0 }, nil, "bianco")
	for i = 1, 2 do
		local a = B.aL
		if i == 2 then
			a = B.aR
		end
		a:ball(1.0, { 0, -B.al + 0.05, -0.05 }, "rosso")
		a:cyl(0.3, B.aw * 0.72, { 0, -B.al + 0.55, 0 }, nil, "bianco")
	end
	K:box({ 0.06, 0.6, 0.04 }, { 0, B.hipY + 1.3, -B.td / 2 - 0.02 }, nil, "#d2a078")
	hair(B, "short", "nero")
end

V.wrestler = function(k)
	local B = body(k, { shirt = "pelle", sleeve = "none", pants = 1, shoes = 2, shoeH = 0.8, bw = 1.32, eyes = false })
	local H, K = B.hk, B.k
	H:box({ B.hw + 0.04, B.hs + 0.04, B.hd + 0.04 }, { 0, B.hcy, 0 }, nil, 1)
	local z = -(B.hd + 0.04) / 2
	for i = -1, 1, 2 do
		H:box({ 0.4, 0.32, 0.04 }, { i * 0.25, B.hcy + 0.12, z - 0.02 }, { 0, 0, -i * 20 }, 3)
		H:box({ 0.2, 0.12, 0.04 }, { i * 0.25, B.hcy + 0.1, z - 0.04 }, nil, "bianco")
	end
	H:box({ 0.35, 0.18, 0.04 }, { 0, B.hcy - 0.27, z - 0.02 }, nil, "pelle")
	H:box({ 0.18, 0.12, B.hd + 0.1 }, { 0, B.ht + 0.02, 0 }, nil, 3)
	K:box({ B.tw + 0.06, 0.42, B.td + 0.06 }, { 0, B.hipY + 0.2, 0 }, nil, "nero")
	K:box({ 0.85, 0.6, 0.08 }, { 0, B.hipY + 0.2, -B.td / 2 - 0.06 }, nil, "oro", "Metal")
	K:ball(0.22, { 0, B.hipY + 0.2, -B.td / 2 - 0.12 }, "rosso")
	B.aL:box({ B.aw + 0.06, 0.3, B.ad + 0.06 }, { 0, -B.al + 0.6, 0 }, nil, 2)
	B.aR:box({ B.aw + 0.06, 0.3, B.ad + 0.06 }, { 0, -B.al + 0.6, 0 }, nil, 2)
end

V.dancer = function(k)
	local B = body(k, { sc = 0.95, bw = 0.82, shirt = 1, sleeve = "none", pants = "rosa_chiaro", shoes = "rosa", shoeH = 0.25, leg = 1.1, hs = 0.95, mouth = "rosa", armRotL = { 0, 0, -150 }, armRotR = { 0, 0, 70 } })
	local K = B.k
	K:cyl(0.22, 2.7, { 0, B.hipY - 0.02, 0 }, nil, 1, "Fabric")
	K:cyl(0.18, 2.3, { 0, B.hipY + 0.15, 0 }, nil, "rosa_chiaro", "Fabric")
	hair(B, "bun", "marrone_scuro")
	B.hk:box({ 0.5, 0.1, 0.05 }, { 0, B.ht + 0.02, B.hf - 0.05 }, nil, "argento", "Metal")
end

V.rockstar = function(k)
	local B = body(k, { shirt = "nero", sleeveC = "nero", pants = "nero", shoes = "nero", shoeH = 0.5, eyes = false, mouth = "marrone_scuro", armRotR = { 30, 0, 0 } })
	local H, K = B.hk, B.k
	strip(B, 1, 0.38)
	hair(B, "spiky", 2)
	H:box({ B.hw * 0.88, 0.2, 0.05 }, { 0, B.hcy + 0.1, B.hf - 0.04 }, nil, "nero")
	local g = K:at({ 0.25, B.hipY + 0.35, -B.td / 2 - 0.3 }, { 0, 0, 55 })
	g:cyl(0.25, 1.3, { 0, 0, 0 }, { 90, 0, 0 }, 1)
	g:cyl(0.25, 1.0, { 0, 0.6, 0 }, { 90, 0, 0 }, 1)
	g:box({ 0.2, 1.8, 0.1 }, { 0, 1.6, 0 }, nil, "legno_scuro")
	g:box({ 0.32, 0.45, 0.1 }, { 0, 2.65, 0 }, nil, "nero")
	g:box({ 0.45, 0.45, 0.04 }, { 0.15, -0.05, -0.14 }, nil, "bianco")
	sash(B, "nero", 0.15, -1)
end

V.grandma = function(k)
	local B = body(k, { sc = 0.92, shirt = 1, sleeveC = 1, pants = 2, shoes = "marrone_scuro", hs = 1.0, neckZ = -0.12, mouth = "rosa" })
	local H, K = B.hk, B.k
	robe(B, 2, 0.2)
	hair(B, "bun", "grigio_chiaro")
	for i = -1, 1, 2 do
		H:box({ 0.3, 0.25, 0.03 }, { i * 0.23, B.hcy + 0.1, B.hf - 0.05 }, nil, "vetro", "Glass")
	end
	H:box({ B.hw * 0.85, 0.05, 0.04 }, { 0, B.hcy + 0.23, B.hf - 0.06 }, nil, "nero")
	K:box({ B.tw + 0.1, 0.5, B.td + 0.2 }, { 0, B.sy - 0.2, 0 }, nil, 3, "Fabric")
	K:box({ 0.6, 0.6, 0.06 }, { 0, B.sy - 0.45, -B.td / 2 - 0.1 }, { 0, 0, 45 }, 3, "Fabric")
	for i = 0, 1 do
		K:ball(0.12, { 0, B.hipY + 0.4 + i * 0.4, -B.td / 2 - 0.03 }, "bianco")
	end
	P.cane(hand(B, "up", true), B.handY)
	local h = hand(B, "up")
	h:box({ 0.3, 0.45, 0.6 }, { 0, -0.2, 0 }, nil, "rosso_scuro")
	h:box({ 0.08, 0.35, 0.08 }, { 0, 0.15, 0 }, nil, "rosso_scuro")
end

V.baby = function(k)
	local B = body(k, { sc = 0.55, hs = 1.6, leg = 0.6, tor = 0.8, bw = 1.05, arm = 0.75, shirt = "pelle", sleeve = "none", pants = "pelle", shoes = "pelle", shoeH = 0.2, mouth = false })
	local H, K = B.hk, B.k
	K:box({ B.tw + 0.16, 0.8, B.td + 0.16 }, { 0, B.hipY - 0.1, 0 }, nil, "bianco", "Fabric")
	K:box({ B.tw * 0.55, 0.55, 0.05 }, { 0, B.sy - 0.35, -B.td / 2 - 0.03 }, nil, 1)
	H:cyl(0.06, 0.42, { 0, B.hcy - 0.35, B.hf - 0.04 }, { 90, 0, 0 }, 1)
	H:ball(0.16, { 0, B.hcy - 0.35, B.hf - 0.1 }, 2)
	hair(B, "curl", "marrone")
	local h = hand(B, "up")
	h:cyl(0.6, 0.12, { 0, 0.2, 0 }, nil, 2)
	h:ball(0.45, { 0, 0.65, 0 }, 3)
end

V.teacher = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, legBands = { { 0.5, 1, 1.05 }, { 0.5, "pelle" } }, shoes = "nero", hs = 1.0, mouth = "rosa" })
	local H, K = B.hk, B.k
	strip(B, "bianco", 0.34)
	skirt(B, 1, 1.2, 0.1)
	hair(B, "bun", "marrone")
	for i = -1, 1, 2 do
		H:box({ 0.3, 0.22, 0.03 }, { i * 0.23, B.hcy + 0.1, B.hf - 0.05 }, nil, "vetro", "Glass")
	end
	H:box({ B.hw * 0.9, 0.07, 0.04 }, { 0, B.hcy + 0.22, B.hf - 0.06 }, nil, "nero")
	P.book(hand(B, "up", true), "blu")
	local h = hand(B, "diag")
	h:cyl(2.0, 0.07, { 0, 0.8, 0 }, nil, "legno_chiaro")
	h:ball(0.12, { 0, 1.8, 0 }, "rosso")
	K:box({ 0.22, 0.22, 0.05 }, { -0.5, B.hipY + 1.45, -B.td / 2 - 0.03 }, nil, "rosso")
end

V.mailman = function(k)
	local B = body(k, { shirt = "celeste", sleeve = "short", legBands = { { 0.45, "blu_scuro", 1.04 }, { 0.3, "pelle" }, { 0.25, "bianco" } }, shoes = "nero", mouth = "marrone_scuro" })
	local K = B.k
	hatCap(B, "blu_scuro", "blu_scuro")
	hair(B, "fringe", "marrone")
	belt(B, "blu_scuro")
	sash(B, "cuoio", 0.15)
	K:box({ 0.95, 0.85, 0.42 }, { 0.6, B.hipY - 0.05, -B.td / 2 - 0.3 }, nil, "cuoio")
	K:box({ 0.6, 0.3, 0.05 }, { 0.55, B.hipY + 0.45, -B.td / 2 - 0.3 }, { 0, 0, 10 }, "bianco")
	K:box({ 0.5, 0.3, 0.05 }, { 0.7, B.hipY + 0.42, -B.td / 2 - 0.4 }, { 0, 0, -8 }, "giallo_chiaro")
	K:box({ 0.95, 0.22, 0.44 }, { 0.6, B.hipY + 0.28, -B.td / 2 - 0.3 }, nil, "marrone_scuro")
	hand(B, "up", true):box({ 0.06, 0.45, 0.65 }, { 0, 0.25, -0.15 }, nil, "bianco")
end

V.plumber = function(k)
	local B = body(k, { shirt = "rosso", sleeveC = "rosso", glove = "bianco", pants = "blu", shoes = "marrone_scuro", shoeH = 0.45, mouth = false })
	local H = B.hk
	overalls(B, "blu", "giallo")
	hatCap(B, "rosso", "rosso", "bianco")
	moustache(B, "marrone_scuro", 0.85)
	H:ball(0.32, { 0, B.hcy - 0.02, B.hf - 0.1 }, "pelle")
	hair(B, "short", "marrone_scuro")
	P.plunger(hand(B, "diag"))
	P.wrench(hand(B, "up", true))
end

V.builder = function(k)
	local B = body(k, { shirt = 1, sleeve = "short", pants = "blu_scuro", shoes = "cuoio", shoeH = 0.55, mouth = "marrone_scuro" })
	local H, K = B.hk, B.k
	K:box({ B.tw + 0.06, B.th * 0.85, B.td + 0.06 }, { 0, B.hipY + B.th * 0.5 + 0.12, 0 }, nil, "arancione")
	band(B, "argento", B.hipY + 0.6, 0.13)
	band(B, "argento", B.hipY + 1.2, 0.13)
	domeHelmet(B, "giallo", nil, 1.6)
	H:box({ 0.16, 0.12, 1.2 }, { 0, B.ht + 0.65, 0.1 }, nil, "giallo")
	belt(B, "cuoio", "ferro")
	K:box({ 0.42, 0.45, 0.26 }, { -0.6, B.hipY - 0.1, -B.td / 2 - 0.13 }, nil, "cuoio")
	P.hammer(hand(B, "diag"))
end

V.gladiator = function(k)
	local B = body(k, { shirt = "pelle", sleeve = "none", pants = "pelle", shoes = "bronzo", shoeH = 0.85, shoeMat = "Metal", bw = 1.15, eyes = false })
	local H, K = B.hk, B.k
	H:box({ B.hw + 0.14, B.hs + 0.12, B.hd + 0.14 }, { 0, B.hcy + 0.02, 0 }, nil, "acciaio", "Metal")
	H:cyl(0.07, B.hw * 1.8, { 0, B.hcy + 0.28, 0.05 }, nil, "acciaio", "Metal")
	local fz = -(B.hd + 0.14) / 2 - 0.02
	H:box({ B.hw * 0.75, B.hs * 0.55, 0.04 }, { 0, B.hcy - 0.05, fz }, nil, "grigio_scuro")
	for i = -1, 1, 2 do
		H:box({ 0.18, 0.14, 0.04 }, { i * 0.2, B.hcy + 0.1, fz - 0.02 }, nil, "nero")
	end
	H:box({ 0.2, 0.5, B.hd + 0.45 }, { 0, B.ht + 0.3, 0.05 }, nil, 1, "Fabric")
	sash(B, "cuoio", 0.22, 1)
	sash(B, "cuoio", 0.22, -1)
	K:box({ B.tw + 0.06, 0.35, B.td + 0.06 }, { 0, B.hipY + 0.15, 0 }, nil, "cuoio")
	for x = -1, 1, 2 do
		for j = 0, 1 do
			K:box({ B.tw * 0.22, 0.75, 0.07 }, { x * (0.24 + j * B.tw * 0.24), B.hipY - 0.3, -B.td / 2 - 0.05 }, nil, "cuoio")
		end
	end
	for i = 0, 2 do
		B.aR:box({ B.aw + 0.08, 0.32, B.ad + 0.08 }, { 0, -0.25 - i * 0.45, 0 }, nil, "acciaio", "Metal")
	end
	P.sword(hand(B, "diag"), "acciaio", "bronzo", "cuoio", 1.5, 0.32)
	P.shieldRect(B, 1, "oro")
end

V.cyborg = function(k)
	local B = body(k, { shirt = "nero", sleeveC = "nero", pants = "grigio_scuro", shoes = "nero", shoeH = 0.5, mouth = "marrone_scuro" })
	local H, K = B.hk, B.k
	B.aR:box({ B.aw + 0.06, B.al + 0.02, B.ad + 0.06 }, { 0, -B.al / 2, 0 }, nil, "acciaio", "Metal")
	B.aR:box({ 0.06, B.al * 0.7, 0.06 }, { B.aw / 2 + 0.05, -B.al / 2, -0.2 }, nil, "neon_rosso", "Neon")
	B.aR:ball(B.aw * 1.1, { 0, -0.2, 0 }, "grigio_scuro", "Metal")
	H:box({ B.hw * 0.52, B.hs + 0.04, B.hd + 0.04 }, { B.hw * 0.25, B.hcy, 0 }, nil, "acciaio", "Metal")
	H:ball(0.24, { B.hw * 0.2, B.hcy + 0.1, -(B.hd + 0.04) / 2 - 0.03 }, "neon_rosso", "Neon")
	H:light({ B.hw * 0.2, B.hcy + 0.1, -0.7 }, "neon_rosso", 6, 1)
	H:box({ B.hw * 0.52, 0.2, B.hd + 0.08 }, { -B.hw * 0.24, B.ht + 0.04, 0 }, nil, "nero")
	K:box({ B.tw * 0.5, B.th * 0.6, B.td + 0.06 }, { B.tw * 0.25, B.hipY + B.th * 0.65, 0 }, nil, "acciaio", "Metal")
	K:cyl(0.06, 0.36, { 0.45, B.hipY + 1.3, -B.td / 2 - 0.06 }, { 90, 0, 0 }, "neon_rosso", "Neon")
	B.lR:box({ B.lw + 0.06, 0.8, B.td * 0.92 + 0.06 }, { 0, -0.9, 0 }, nil, "acciaio", "Metal")
end

V.android = function(k)
	local B = body(k, { skin = "bianco", shirt = "bianco", sleeveC = "bianco", glove = "grigio_chiaro", pants = "bianco", shoes = "grigio_chiaro", eyes = false, bw = 0.95 })
	local H, K = B.hk, B.k
	H:box({ B.hw * 0.9, 0.3, 0.05 }, { 0, B.hcy + 0.1, B.hf - 0.02 }, nil, "nero")
	for i = -1, 1, 2 do
		H:box({ 0.2, 0.08, 0.04 }, { i * 0.22, B.hcy + 0.1, B.hf - 0.05 }, nil, "ciano", "Neon")
		H:cyl(0.1, 0.45, { i * (B.hw / 2 + 0.04), B.hcy, 0 }, { 0, 0, 90 }, "grigio_chiaro")
		K:box({ 0.06, 1.0, 0.04 }, { i * 0.35, B.hipY + 1.2, -B.td / 2 - 0.02 }, nil, "ciano", "Neon")
	end
	K:box({ 0.76, 0.06, 0.04 }, { 0, B.hipY + 0.7, -B.td / 2 - 0.02 }, nil, "ciano", "Neon")
	K:cyl(0.05, 0.3, { 0, B.hipY + 1.45, -B.td / 2 - 0.03 }, { 90, 0, 0 }, "ciano", "Neon")
	band(B, "grigio_scuro", B.hipY + 0.1, 0.18)
	B.aL:box({ B.aw + 0.03, 0.14, B.ad + 0.03 }, { 0, -1.0, 0 }, nil, "grigio_scuro")
	B.aR:box({ B.aw + 0.03, 0.14, B.ad + 0.03 }, { 0, -1.0, 0 }, nil, "grigio_scuro")
	B.lL:box({ B.lw + 0.03, 0.14, B.td }, { 0, -0.9, 0 }, nil, "grigio_scuro")
	B.lR:box({ B.lw + 0.03, 0.14, B.td }, { 0, -0.9, 0 }, nil, "grigio_scuro")
end

V.ninja_shadow = function(k)
	local c = "ombra"
	local B = body(k, { skin = c, shirt = c, sleeveC = c, glove = c, pants = c, shoes = c, shoeH = 0.3, tr = 0.25, eyes = false })
	local H, K = B.hk, B.k
	H:box({ B.hw + 0.14, B.hs + 0.14, B.hd + 0.14 }, { 0, B.hcy + 0.04, 0.03 }, nil, "nero", nil, 0.1)
	H:wedge({ B.hw * 0.8, 0.5, 0.6 }, { 0, B.ht + 0.15, 0.35 }, nil, "nero", nil, 0.1)
	local fz = 0.03 - (B.hd + 0.14) / 2 - 0.02
	for i = -1, 1, 2 do
		H:box({ 0.26, 0.08, 0.04 }, { i * 0.22, B.hcy + 0.08, fz }, { 0, 0, -i * 15 }, "neon_viola", "Neon")
	end
	K:box({ 0.95, 0.25, B.td + 0.1 }, { 0, B.sy - 0.1, 0 }, nil, "viola", "Fabric")
	K:box({ 0.25, 1.6, 0.06 }, { 0.25, B.sy - 0.75, B.td / 2 + 0.45 }, { -35, 0, 10 }, "viola", "Fabric")
	K:box({ 0.22, 1.3, 0.06 }, { -0.1, B.sy - 0.65, B.td / 2 + 0.38 }, { -30, 0, -8 }, "viola", "Fabric")
	belt(B, "viola")
	P.dagger(hand(B, "diag"), "neon_viola")
	P.dagger(hand(B, "diag", true), "neon_viola")
	K:smoke({ 0, 0.3, 0 }, 3, c)
	K:light({ 0, B.sy, -1 }, "neon_viola", 8, 1)
end

V.monk = function(k)
	local B = body(k, { shirt = "arancione", sleeveL = "long", sleeveR = "none", sleeveC = "arancione", pants = "arancione", shoes = "marrone", shoeH = 0.25, mouth = "marrone_scuro" })
	local K = B.k
	robe(B, "arancione", 0.25)
	sash(B, "rosso_scuro", 0.45)
	local pos = { { -0.4, 0.15 }, { -0.28, 0.5 }, { 0, 0.68 }, { 0.28, 0.5 }, { 0.4, 0.15 } }
	for i = 1, 5 do
		K:ball(0.2, { pos[i][1], B.sy - pos[i][2], -B.td / 2 - 0.12 }, "marrone_scuro")
	end
	P.pole(hand(B, "up"), B.handY - 0.1, 3.2, 0.18, "legno")
end

V.pharaoh = function(k)
	local s = "pelle_scura"
	local B = body(k, { skin = s, shirt = s, sleeve = "none", pants = s, shoes = "oro", shoeH = 0.2 })
	local H, K = B.hk, B.k
	skirt(B, "bianco", 0.95, 0.1, "Fabric")
	belt(B, "oro")
	K:box({ 0.5, 0.8, 0.06 }, { 0, B.hipY - 0.35, -B.td / 2 - 0.1 }, nil, "oro")
	K:cyl(0.12, 2.0, { 0, B.sy - 0.1, 0 }, nil, "oro", "Metal")
	K:cyl(0.14, 1.55, { 0, B.sy - 0.06, 0 }, nil, "blu")
	H:box({ B.hw + 0.16, 0.38, B.hd + 0.16 }, { 0, B.ht - 0.05, 0.02 }, nil, "oro")
	H:box({ B.hw + 0.16, 0.1, B.hd + 0.18 }, { 0, B.ht - 0.12, 0.02 }, nil, "blu")
	H:box({ B.hw + 0.2, B.hs + 0.6, 0.22 }, { 0, B.hcy - 0.15, B.hd / 2 + 0.1 }, nil, "oro")
	for i = -1, 1, 2 do
		H:box({ 0.3, 1.2, 0.26 }, { i * (B.hw / 2 + 0.13), B.hcy - 0.45, -0.1 }, nil, "oro")
		H:box({ 0.32, 0.12, 0.28 }, { i * (B.hw / 2 + 0.13), B.hcy - 0.55, -0.1 }, nil, "blu")
	end
	H:box({ 0.1, 0.28, 0.08 }, { 0, B.ht + 0.05, B.hf - 0.12 }, nil, "oro")
	H:box({ 0.16, 0.5, 0.14 }, { 0, B.hcy - B.hs / 2 - 0.15, B.hf + 0.1 }, nil, "blu")
	B.aL:cyl(0.2, B.aw + 0.1, { 0, -B.al + 0.6, 0 }, nil, "oro", "Metal")
	B.aR:cyl(0.2, B.aw + 0.1, { 0, -B.al + 0.6, 0 }, nil, "oro", "Metal")
	local h = hand(B, "up")
	h:cyl(1.8, 0.12, { 0, 0.3, 0 }, nil, "oro", "Metal")
	h:box({ 0.12, 0.12, 0.45 }, { 0, 1.22, -0.17 }, nil, "blu")
	h:box({ 0.12, 0.3, 0.12 }, { 0, 1.1, -0.38 }, nil, "blu")
end

-- testa pelosa (yeti, bigfoot): pelo sopra, dietro e ai lati, faccia libera
local function furHead(B, c)
	local H = B.hk
	H:box({ B.hw + 0.2, 0.35, B.hd + 0.2 }, { 0, B.ht + 0.05, 0.02 }, nil, c, "Fabric")
	H:box({ B.hw + 0.2, B.hs + 0.2, 0.25 }, { 0, B.hcy, B.hd / 2 + 0.05 }, nil, c, "Fabric")
	for i = -1, 1, 2 do
		H:box({ 0.14, B.hs + 0.1, B.hd * 0.85 }, { i * (B.hw / 2 + 0.05), B.hcy - 0.02, 0.05 }, nil, c, "Fabric")
	end
end

V.yeti = function(k)
	local face, fur = "#96b9d7", "bianco"
	local B = body(k, { sc = 1.5, bw = 1.4, skin = face, shirt = fur, mat = "Fabric", sleeve = "none", armLC = fur, armRC = fur, glove = face, pants = fur, pmat = "Fabric", shoes = face, shoeH = 0.35, shoeL = 0.35, arm = 1.25, leg = 0.85, hs = 1.0 })
	local H, K = B.hk, B.k
	furHead(B, fur)
	for i = -1, 1, 2 do
		H:cyl(0.4, 0.17, { i * (B.hw / 2 + 0.05), B.ht + 0.22, 0 }, { 0, 0, -i * 30 }, "osso")
		H:wedge({ 0.08, 0.14, 0.06 }, { i * 0.16, B.hcy - 0.28, B.hf - 0.04 }, nil, "bianco")
	end
	H:box({ 0.5, 0.12, 0.04 }, { 0, B.hcy - 0.3, B.hf - 0.02 }, nil, "nero")
	for i = -1, 1, 2 do
		K:wedge({ 0.6, 0.35, 0.6 }, { i * (B.tw / 2 - 0.2), B.sy + 0.1, 0 }, nil, fur, "Fabric")
	end
end

V.bigfoot = function(k)
	local fur = "marrone"
	local B = body(k, { sc = 1.5, bw = 1.35, skin = "pelle_scura", shirt = fur, mat = "Fabric", sleeve = "none", armLC = fur, armRC = fur, glove = "marrone_scuro", pants = fur, pmat = "Fabric", shoes = "marrone_scuro", shoeH = 0.35, shoeL = 0.45, shoeW = 0.15, arm = 1.3, leg = 0.85, hs = 1.0, neckZ = -0.3, neckY = -0.1 })
	local H = B.hk
	furHead(B, fur)
	H:wedge({ 0.5, 0.4, 0.7 }, { 0, B.ht + 0.35, 0.1 }, nil, fur, "Fabric")
	H:box({ B.hw + 0.04, 0.16, 0.2 }, { 0, B.hcy + 0.25, B.hf - 0.06 }, nil, "marrone_scuro")
	H:box({ 0.6, 0.38, 0.25 }, { 0, B.hcy - 0.22, B.hf - 0.1 }, nil, "pelle_scura")
	H:box({ 0.3, 0.06, 0.04 }, { 0, B.hcy - 0.3, B.hf - 0.23 }, nil, "nero")
	B.k:box({ B.tw * 0.5, B.th * 0.5, 0.05 }, { 0, B.hipY + B.th * 0.65, -B.td / 2 - 0.02 }, nil, "marrone_scuro", "Fabric")
end

V.werewolf = function(k)
	local wf = "pelo_grigio"
	local B = body(k, { sc = 1.15, bw = 1.25, skin = wf, smat = "Fabric", shirt = wf, mat = "Fabric", sleeve = "none", legBands = { { 0.55, "blu_scuro", 1.03 }, { 0.45, wf } }, shoes = wf, shoeL = 0.3, shoeH = 0.3, neckZ = -0.25, eyeC = "neon_giallo", eyeMat = "Neon", arm = 1.15 })
	local H, K = B.hk, B.k
	H:box({ 0.55, 0.45, 0.7 }, { 0, B.hcy - 0.18, B.hf - 0.3 }, nil, wf, "Fabric")
	H:box({ 0.26, 0.18, 0.12 }, { 0, B.hcy - 0.02, B.hf - 0.66 }, nil, "nero")
	H:box({ 0.5, 0.06, 0.04 }, { 0, B.hcy - 0.35, B.hf - 0.64 }, nil, "bianco")
	pointEars(B, wf, 0.38, 0.32, B.ht + 0.02)
	K:box({ B.tw * 0.5, B.th * 0.6, 0.05 }, { 0, B.hipY + 1.1, -B.td / 2 - 0.02 }, nil, "pelo_chiaro", "Fabric")
	K:box({ 0.3, 0.3, 0.05 }, { 0.5, B.hipY - 0.15, -B.td / 2 - 0.05 }, { 0, 0, 30 }, "blu_scuro")
	local t = K:joint("Tail", { 0, B.hipY + 0.1, B.td / 2 })
	t:cyl(1.4, 0.42, { 0, -0.45, 0.6 }, { -53, 0, 0 }, wf, "Fabric")
	for i = 1, 2 do
		local a = B.aL
		if i == 2 then
			a = B.aR
		end
		a:box({ B.aw * 0.8, 0.22, 0.1 }, { 0, -B.al - 0.08, -B.ad / 2 + 0.06 }, nil, "bianco")
	end
end

V.minotaur = function(k)
	local mf = "marrone"
	local B = body(k, { sc = 1.35, bw = 1.4, skin = mf, smat = "Fabric", shirt = mf, mat = "Fabric", sleeve = "none", legBands = { { 0.4, "cuoio", 1.04 }, { 0.6, mf } }, shoes = "nero", shoeH = 0.4, hwide = 1.2, eyeC = "rosso" })
	local H, K = B.hk, B.k
	H:box({ 0.8, 0.5, 0.4 }, { 0, B.hcy - 0.25, B.hf - 0.18 }, nil, "beige")
	for i = -1, 1, 2 do
		H:box({ 0.1, 0.1, 0.04 }, { i * 0.18, B.hcy - 0.25, B.hf - 0.39 }, nil, "nero")
		local f = H:at({ i * (B.hw / 2), B.ht - 0.15, 0 }, { 0, 0, -i * 85 })
		f:cyl(0.65, 0.26, { 0, 0.3, 0 }, nil, "osso")
		local f2 = f:at({ 0, 0.62, 0 }, { 0, 0, i * 80 })
		f2:cyl(0.55, 0.18, { 0, 0.25, 0 }, nil, "osso")
		H:box({ 0.35, 0.15, 0.2 }, { i * (B.hw / 2 + 0.15), B.hcy + 0.12, 0.05 }, { 0, 0, -i * 20 }, mf)
	end
	H:cyl(0.06, 0.32, { 0, B.hcy - 0.48, B.hf - 0.4 }, { 90, 0, 0 }, "oro", "Metal")
	sash(B, "cuoio", 0.3)
	belt(B, "cuoio", "bronzo")
	local h = hand(B, "up")
	P.pole(h, 1.2, 1.8, 0.16, "legno_scuro")
	for i = -1, 1, 2 do
		h:box({ 0.12, 1.1, 0.7 }, { 0, 1.35, i * 0.45 }, nil, "acciaio", "Metal")
	end
end

V.cyclops = function(k)
	local cs = "#cda578"
	local B = body(k, { sc = 1.4, bw = 1.3, skin = cs, shirt = cs, sleeve = "none", legBands = { { 0.4, "pelo_marrone", 1.04, "Fabric" }, { 0.6, cs } }, shoes = cs, shoeH = 0.25, eyes = false, hs = 1.1, mouth = "nero" })
	local H, K = B.hk, B.k
	H:ball(0.66, { 0, B.hcy + 0.1, B.hf - 0.1 }, "bianco")
	H:ball(0.34, { 0, B.hcy + 0.1, B.hf - 0.34 }, "verde_acqua")
	H:ball(0.16, { 0, B.hcy + 0.1, B.hf - 0.48 }, "nero")
	H:box({ 0.85, 0.14, 0.2 }, { 0, B.hcy + 0.47, B.hf - 0.08 }, nil, "marrone_scuro")
	H:cyl(0.4, 0.16, { 0, B.ht + 0.15, -0.15 }, nil, "osso")
	for i = -1, 1, 2 do
		H:box({ 0.07, 0.12, 0.04 }, { i * 0.12, B.hcy - 0.33, B.hf - 0.03 }, nil, "bianco")
	end
	K:box({ 0.5, 1.4, B.td + 0.08 }, { 0.35, B.sy - 0.5, 0 }, { 0, 0, -25 }, "pelo_marrone", "Fabric")
	P.club(hand(B, "diag"), 1.0, true)
end

V.medusa = function(k)
	local ms = "#96c38c"
	local B = body(k, { skin = ms, shirt = 1, sleeve = "none", pants = 1, shoes = "oro", eyeC = "lime", eyeMat = "Neon", mouth = "verde_scuro" })
	local H = B.hk
	robe(B, 1, 0.3)
	belt(B, "oro")
	B.k:box({ 0.35, 1.3, B.td + 0.08 }, { -0.4, B.sy - 0.55, 0 }, { 0, 0, 25 }, "oro")
	for a = 0, 7 do
		if a ~= 4 then
			local f = H:at({ 0, B.ht - 0.12, 0.05 }, { 0, a * 45, 0 })
			local t = f:at({ 0, 0, 0.42 }, { 50, 0, 0 })
			t:cyl(0.75, 0.17, { 0, 0.35, 0 }, nil, "verde")
			t:ball(0.24, { 0, 0.75, -0.04 }, "verde_scuro")
		end
	end
	B.aL:cyl(0.2, B.aw + 0.1, { 0, -0.6, 0 }, nil, "oro", "Metal")
end

V.genie = function(k)
	local gs = "azzurro"
	local B = body(k, { noLegs = true, skin = gs, shirt = gs, sleeve = "none", bw = 1.25, mouth = "blu_scuro" })
	local H, K = B.hk, B.k
	for i = -1, 1, 2 do
		K:box({ B.tw * 0.28, B.th, B.td + 0.06 }, { i * (B.tw / 2 - B.tw * 0.14 + 0.02), B.hipY + B.th / 2, 0 }, nil, 1)
	end
	K:box({ B.tw + 0.08, 0.35, B.td + 0.1 }, { 0, B.hipY + 0.1, 0 }, nil, 2, "Fabric")
	local t = K:joint("Tail", { 0, B.hipY, 0 })
	t:cyl(0.6, 1.7, { 0, -0.3, 0 }, nil, gs, nil, 0.1)
	t:cyl(0.55, 1.15, { 0.15, -0.85, 0.1 }, nil, gs, nil, 0.2)
	t:cyl(0.5, 0.7, { 0.3, -1.35, 0.15 }, nil, gs, nil, 0.3)
	t:cyl(0.4, 0.38, { 0.4, -1.75, 0.15 }, nil, gs, nil, 0.4)
	K:ball(0.85, { -0.25, 0.32, 0.15 }, "oro", "Metal")
	K:cyl(0.7, 0.16, { 0.3, 0.42, 0.15 }, { 0, 0, 65 }, "oro", "Metal")
	K:ball(0.3, { -0.25, 0.75, 0.15 }, "oro", "Metal")
	K:box({ 0.1, 0.4, 0.1 }, { -0.75, 0.4, 0.15 }, nil, "oro", "Metal")
	H:ball(0.32, { 0, B.ht + 0.1, 0.1 }, "nero")
	H:cyl(0.9, 0.2, { 0, B.ht + 0.25, 0.55 }, { 72, 0, 0 }, "nero")
	H:box({ 0.25, 0.3, 0.12 }, { 0, B.hcy - 0.42, B.hf - 0.06 }, nil, "nero")
	B.aL:cyl(0.25, B.aw + 0.12, { 0, -B.al + 0.55, 0 }, nil, "oro", "Metal")
	B.aR:cyl(0.25, B.aw + 0.12, { 0, -B.al + 0.55, 0 }, nil, "oro", "Metal")
	K:sparkles({ 0, 0.8, 0 }, "oro")
end

V.fairy = function(k)
	local B = body(k, { sc = 0.55, lift = 0.8, bw = 0.85, shirt = 1, sleeve = "none", pants = "pelle", shoes = 2, shoeH = 0.3, hs = 1.05, mouth = "rosa" })
	local K = B.k
	K:box({ B.tw + 0.3, 0.7, B.td + 0.45 }, { 0, B.hipY - 0.15, 0 }, { 0, 45, 0 }, 1)
	K:box({ B.tw + 0.3, 0.6, B.td + 0.45 }, { 0, B.hipY - 0.1, 0 }, nil, 2)
	hair(B, "bun", "giallo")
	wings(B, "fairy", "celeste")
	P.wand(hand(B, "up"), "giallo")
	K:sparkles({ 0, B.sy, 0 }, "giallo_chiaro")
end

V.mermaid = function(k)
	local B = body(k, { noLegs = true, shirt = "pelle", sleeve = "none", bw = 0.9, hs = 1.0, mouth = "rosa" })
	local K = B.k
	for i = -1, 1, 2 do
		K:ball(0.55, { i * 0.4, B.hipY + 1.35, -B.td / 2 - 0.05 }, "viola")
	end
	hair(B, "long", "rosso")
	K:box({ B.tw, 0.8, B.td }, { 0, B.hipY - 0.4, 0 }, nil, 1)
	K:box({ B.tw + 0.04, 0.12, B.td + 0.04 }, { 0, B.hipY - 0.05, 0 }, nil, 2)
	local t = K:joint("Tail", { 0, B.hipY - 0.8, 0 })
	t:box({ 1.4, 0.8, 0.8 }, { 0, -0.4, 0.05 }, nil, 1)
	t:box({ 1.0, 0.5, 1.2 }, { 0, -0.95, 0.5 }, nil, 1)
	t:box({ 0.7, 0.4, 0.9 }, { 0, -1.0, 1.4 }, nil, 1)
	for i = -1, 1, 2 do
		t:box({ 0.9, 0.1, 0.7 }, { i * 0.38, -0.85, 2.05 }, { -30, i * 30, 0 }, 2)
	end
end

V.centaur = function(k)
	local B = body(k, { noLegs = true, lift = 0.7, bw = 0.8, shirt = "pelle", sleeve = "none", mouth = "marrone_scuro" })
	local K = wrap(k, 1)
	local horse = 1
	K:box({ 1.5, 1.3, 3.0 }, { 0, 2.35, 1.2 }, nil, horse)
	local legs = { { "LegFL", -0.48, 0.0 }, { "LegFR", 0.48, 0.0 }, { "LegBL", -0.48, 2.4 }, { "LegBR", 0.48, 2.4 } }
	for i = 1, 4 do
		local j = K:joint(legs[i][1], { legs[i][2], 1.9, legs[i][3] })
		j:box({ 0.4, 1.65, 0.45 }, { 0, -0.83, 0 }, nil, horse)
		j:box({ 0.45, 0.3, 0.5 }, { 0, -1.75, -0.03 }, nil, "nero")
	end
	local t = K:joint("Tail", { 0, 2.8, 2.7 })
	t:box({ 0.3, 1.5, 0.3 }, { 0, -0.65, 0.3 }, { -25, 0, 0 }, "marrone_scuro")
	band(B, 2, B.hipY + 0.15, 0.3)
	sash(B, "cuoio", 0.2)
	hair(B, "long", "marrone_scuro")
	B.k:cyl(1.4, 0.4, { 0.3, B.sy - 0.6, B.td / 2 + 0.3 }, { 0, 0, -25 }, "cuoio")
	P.bow(hand(B, "up", true):at({ 0, 0, 0 }, { 0, 90, 0 }))
end

local function apeFace(B, fur, face, muzzle)
	local H = B.hk
	H:box({ B.hw + 0.12, 0.3, B.hd + 0.12 }, { 0, B.ht + 0.02, 0.04 }, nil, fur, "Fabric")
	H:box({ B.hw + 0.12, B.hs, 0.2 }, { 0, B.hcy, B.hd / 2 + 0.04 }, nil, fur, "Fabric")
	H:box({ B.hw + 0.04, 0.16, 0.2 }, { 0, B.hcy + 0.27, B.hf - 0.05 }, nil, face)
	H:box({ 0.7, 0.42, 0.3 }, { 0, B.hcy - 0.24, B.hf - 0.12 }, nil, muzzle)
	H:box({ 0.3, 0.06, 0.04 }, { 0, B.hcy - 0.32, B.hf - 0.28 }, nil, "nero")
end

V.ape = function(k)
	local fur, face = "pelo_arancio", "#6e5041"
	local B = body(k, { sc = 1.05, bw = 1.3, skin = face, shirt = fur, mat = "Fabric", sleeve = "none", armLC = fur, armRC = fur, glove = face, pants = fur, pmat = "Fabric", shoes = face, shoeH = 0.25, arm = 1.45, leg = 0.65, hs = 1.0, neckZ = -0.25, neckY = -0.15 })
	local H = B.hk
	apeFace(B, fur, face, "#8c6e5a")
	for i = -1, 1, 2 do
		H:box({ 0.35, 0.85, 0.2 }, { i * (B.hw / 2 + 0.15), B.hcy - 0.05, B.hf + 0.12 }, nil, face)
	end
	beard(B, fur, 0.45)
	B.aL:box({ B.aw + 0.22, B.al * 0.55, B.ad + 0.22 }, { 0, -B.al * 0.32, 0.03 }, nil, fur, "Fabric")
	B.aR:box({ B.aw + 0.22, B.al * 0.55, B.ad + 0.22 }, { 0, -B.al * 0.32, 0.03 }, nil, fur, "Fabric")
end

V.gorilla = function(k)
	local fur, face = "pelo_nero", "grigio_scuro"
	local B = body(k, { sc = 1.25, bw = 1.55, deep = 1.2, skin = face, shirt = fur, mat = "Fabric", sleeve = "none", armLC = fur, armRC = fur, armW = 1.15, glove = face, pants = fur, pmat = "Fabric", shoes = face, shoeH = 0.25, arm = 1.5, leg = 0.6, hs = 0.95, neckZ = -0.35, neckY = -0.2, eyeC = "marrone" })
	local H, K = B.hk, B.k
	apeFace(B, fur, face, face)
	H:wedge({ B.hw * 0.6, 0.4, 0.6 }, { 0, B.ht + 0.3, 0.1 }, nil, fur, "Fabric")
	K:box({ B.tw * 0.8, B.th * 0.8, 0.06 }, { 0, B.hipY + B.th * 0.55, B.td / 2 + 0.03 }, nil, "pelo_grigio", "Fabric")
	K:box({ B.tw * 0.6, B.th * 0.45, 0.05 }, { 0, B.hipY + B.th * 0.7, -B.td / 2 - 0.02 }, nil, face)
end

V.monkey = function(k)
	local fur, face = "marrone", "pesca"
	local B = body(k, { sc = 0.62, bw = 0.95, skin = fur, smat = "Fabric", shirt = fur, mat = "Fabric", sleeve = "none", armLC = fur, armRC = fur, glove = face, pants = fur, pmat = "Fabric", shoes = face, shoeH = 0.25, arm = 1.2, leg = 0.85, hs = 1.25, eyes = false })
	local H, K = B.hk, B.k
	H:box({ B.hw * 0.78, B.hs * 0.72, 0.06 }, { 0, B.hcy - 0.05, B.hf - 0.02 }, nil, face)
	for i = -1, 1, 2 do
		H:box({ 0.17, 0.24, 0.05 }, { i * 0.22, B.hcy + 0.12, B.hf - 0.06 }, nil, "nero")
		H:cyl(0.1, 0.65, { i * (B.hw / 2 + 0.08), B.hcy + 0.05, 0 }, { 0, 0, 90 }, fur)
		H:cyl(0.1, 0.42, { i * (B.hw / 2 + 0.12), B.hcy + 0.05, 0 }, { 0, 0, 90 }, face)
	end
	H:box({ 0.55, 0.32, 0.22 }, { 0, B.hcy - 0.3, B.hf - 0.11 }, nil, face)
	H:box({ 0.28, 0.05, 0.04 }, { 0, B.hcy - 0.35, B.hf - 0.23 }, nil, "marrone_scuro")
	K:box({ B.tw * 0.55, B.th * 0.6, 0.05 }, { 0, B.hipY + B.th * 0.45, -B.td / 2 - 0.02 }, nil, face)
	local t = K:joint("Tail", { 0, B.hipY + 0.2, B.td / 2 })
	t:cyl(1.2, 0.18, { 0, 0.3, 0.52 }, { 60, 0, 0 }, fur)
	t:cyl(1.0, 0.16, { 0, 1.2, 1.04 }, nil, fur)
	t:cyl(0.5, 0.14, { 0, 1.72, 0.85 }, { 90, 0, 0 }, fur)
	local h = hand(B, "up")
	h:cyl(0.75, 0.2, { 0, 0.3, -0.05 }, { 20, 0, 0 }, "giallo")
	h:cyl(0.1, 0.1, { 0, 0.68, -0.18 }, { 20, 0, 0 }, "marrone_scuro")
end

V.penguin_big = function(k)
	local K = wrap(k, 1)
	K:ball(2.8, { 0, 2.0, 0 }, "nero")
	K:ball(2.2, { 0, 3.2, 0.05 }, "nero")
	K:ball(2.4, { 0, 2.2, -0.32 }, "bianco")
	K:ball(1.6, { 0, 3.35, -0.42 }, "bianco")
	local H = K:joint("Head", { 0, 4.0, 0 })
	H:ball(1.5, { 0, 0.55, 0 }, "nero")
	for i = -1, 1, 2 do
		H:ball(0.55, { i * 0.3, 0.55, -0.48 }, "bianco")
		H:ball(0.18, { i * 0.3, 0.68, -0.72 }, "nero")
		H:ball(0.45, { i * 0.55, 0.05, -0.25 }, "arancione")
	end
	H:box({ 0.26, 0.2, 0.55 }, { 0, 0.42, -0.85 }, { -10, 0, 0 }, "arancione")
	H:mark("Head", { 0, 0.55, 0 })
	for i = -1, 1, 2 do
		local nm = "ArmL"
		if i > 0 then
			nm = "ArmR"
		end
		local a = K:joint(nm, { i * 1.25, 3.4, 0 })
		a:box({ 0.25, 1.9, 0.75 }, { i * 0.2, -0.9, 0 }, { 0, 0, i * 15 }, "nero")
		if i > 0 then
			a:mark("Hand", { 0.4, -1.8, 0 })
		end
		nm = "LegL"
		if i > 0 then
			nm = "LegR"
		end
		local l = K:joint(nm, { i * 0.55, 0.6, -0.2 })
		l:cyl(0.5, 0.3, { 0, -0.25, 0 }, nil, "arancione")
		l:box({ 0.65, 0.2, 0.95 }, { 0, -0.5, -0.3 }, nil, "arancione")
	end
end

V.frogman = function(k)
	local fs = "verde"
	local B = body(k, { skin = fs, shirt = fs, sleeve = "none", pants = fs, shoes = fs, shoeH = 0.2, shoeW = 0.3, shoeL = 0.5, hwide = 1.35, hs = 0.95, eyes = false, bw = 1.05 })
	local H, K = B.hk, B.k
	K:box({ B.tw * 0.65, B.th * 0.75, 0.05 }, { 0, B.hipY + B.th * 0.42, -B.td / 2 - 0.02 }, nil, "giallo_chiaro")
	for i = -1, 1, 2 do
		H:ball(0.58, { i * 0.4, B.ht + 0.05, B.hf + 0.15 }, fs)
		H:ball(0.44, { i * 0.4, B.ht + 0.08, B.hf + 0.02 }, "bianco")
		H:ball(0.18, { i * 0.4, B.ht + 0.1, B.hf - 0.18 }, "nero")
	end
	H:box({ B.hw * 0.9, 0.06, 0.04 }, { 0, B.hcy - 0.15, B.hf - 0.02 }, nil, "verde_scuro")
	K:box({ 0.35, 0.3, 0.04 }, { 0.5, B.hipY + 1.5, B.td / 2 + 0.02 }, nil, "verde_scuro")
	K:box({ 0.3, 0.25, 0.04 }, { -0.4, B.hipY + 0.8, B.td / 2 + 0.02 }, nil, "verde_scuro")
end

V.lizardman = function(k)
	local ls = "squame"
	local B = body(k, { skin = ls, shirt = ls, sleeve = "none", legBands = { { 0.35, "cuoio", 1.04 }, { 0.65, ls } }, shoes = ls, shoeH = 0.25, shoeL = 0.3, eyeC = "giallo", eyeMat = "Neon", neckZ = -0.1, bw = 1.05 })
	local H, K = B.hk, B.k
	H:box({ 0.7, 0.45, 0.75 }, { 0, B.hcy - 0.15, B.hf - 0.35 }, nil, ls)
	H:box({ 0.66, 0.06, 0.62 }, { 0, B.hcy - 0.36, B.hf - 0.36 }, nil, "bianco")
	for i = 0, 3 do
		H:wedge({ 0.12, 0.38, 0.4 }, { 0, B.ht + 0.15, -0.35 + i * 0.3 }, nil, "arancione")
	end
	K:wedge({ 0.12, 0.4, 0.45 }, { 0, B.sy - 0.3, B.td / 2 + 0.15 }, { -90, 0, 0 }, "arancione")
	K:box({ B.tw * 0.5, B.th * 0.85, 0.05 }, { 0, B.hipY + B.th * 0.45, -B.td / 2 - 0.02 }, nil, "giallo_chiaro")
	local t = K:joint("Tail", { 0, B.hipY + 0.1, B.td / 2 - 0.1 })
	t:box({ 0.6, 0.6, 1.4 }, { 0, -0.35, 0.7 }, { 20, 0, 0 }, ls)
	t:box({ 0.4, 0.4, 1.3 }, { 0, -0.85, 1.85 }, { 12, 0, 0 }, ls)
	t:box({ 0.22, 0.22, 1.0 }, { 0, -1.15, 2.9 }, { 5, 0, 0 }, ls)
	P.spear(hand(B, "up"), B.handY - 0.1, 3.0, "legno", "pietra")
end

V.shark_man = function(k)
	local ss = "#697d96"
	local B = body(k, { skin = ss, shirt = ss, sleeve = "none", legBands = { { 0.45, 1, 1.05 }, { 0.55, ss } }, shoes = ss, shoeH = 0.2, bw = 1.3, hs = 1.05, eyes = false, hdeep = 1.2 })
	local H, K = B.hk, B.k
	K:box({ B.tw * 0.6, B.th * 0.85, 0.05 }, { 0, B.hipY + B.th * 0.45, -B.td / 2 - 0.02 }, nil, "bianco")
	H:box({ B.hw * 0.9, B.hs * 0.5, 0.45 }, { 0, B.hcy + 0.14, B.hf - 0.2 }, nil, ss)
	H:box({ B.hw * 0.82, 0.32, 0.05 }, { 0, B.hcy - 0.27, B.hf - 0.02 }, nil, "rosso_scuro")
	H:box({ B.hw * 0.82, 0.08, 0.06 }, { 0, B.hcy - 0.15, B.hf - 0.05 }, nil, "bianco")
	H:box({ B.hw * 0.82, 0.08, 0.06 }, { 0, B.hcy - 0.39, B.hf - 0.05 }, nil, "bianco")
	for i = -1, 1, 2 do
		H:box({ 0.05, 0.15, 0.15 }, { i * (B.hw / 2 + 0.02), B.hcy + 0.15, B.hf + 0.2 }, nil, "nero")
		H:box({ 0.04, 0.32, 0.05 }, { i * (B.hw / 2 + 0.01), B.hcy - 0.1, 0.1 }, nil, "grigio_scuro")
	end
	H:wedge({ 0.16, 0.8, 0.8 }, { 0, B.ht + 0.38, 0.15 }, nil, ss)
	local t = K:joint("Tail", { 0, B.hipY, B.td / 2 })
	t:box({ 0.4, 0.4, 0.8 }, { 0, -0.2, 0.4 }, nil, ss)
	t:box({ 0.12, 0.9, 0.35 }, { 0, 0.2, 0.85 }, { -30, 0, 0 }, ss)
	t:box({ 0.12, 0.7, 0.35 }, { 0, -0.55, 0.85 }, { 30, 0, 0 }, ss)
end

-- Babbo Natale: cappotto rosso bordato di bianco, pancione, cintura, barbone, berretto col pompon, sacco
V.santa = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, glove = 3, pants = 1, shoes = 3, shoeH = 0.6, bw = 1.35, deep = 1.35, mouth = false })
	local H, K = B.hk, B.k
	-- pancione
	K:box({ B.tw * 0.92, B.th * 0.62, 0.4 }, { 0, B.hipY + B.th * 0.3, -B.td / 2 - 0.18 }, nil, 1)
	skirt(B, 1, 0.75, 0.3)
	K:box({ B.tw + 0.36, 0.22, B.td + 0.36 }, { 0, B.hipY - 0.62, 0 }, nil, 2, "Fabric")
	K:box({ 0.34, B.th * 0.62 + 0.75, 0.08 }, { 0, B.hipY + B.th * 0.31 - 0.37, -B.td / 2 - 0.4 }, nil, 2, "Fabric")
	K:box({ 0.34, B.th * 0.4, 0.08 }, { 0, B.hipY + B.th * 0.8, -B.td / 2 - 0.03 }, nil, 2, "Fabric")
	K:box({ B.tw + 0.06, 0.3, B.td + 0.5 }, { 0, B.hipY + 0.2, -0.2 }, nil, 3)
	K:box({ 0.45, 0.4, 0.08 }, { 0, B.hipY + 0.2, -B.td / 2 - 0.47 }, nil, "oro", "Metal")
	for i = -1, 1, 2 do
		local a = B.aL
		local l = B.lL
		if i > 0 then
			a = B.aR
			l = B.lR
		end
		a:box({ B.aw + 0.12, 0.28, B.ad + 0.12 }, { 0, -B.al + 0.55, 0 }, nil, 2, "Fabric")
		l:box({ B.lw + 0.14, 0.22, B.td * 0.92 + 0.14 }, { 0, -B.ll + 0.65, 0 }, nil, 2, "Fabric")
	end
	-- faccia: naso tondo, guance rosse, barbone e baffi bianchi
	H:ball(0.28, { 0, B.hcy - 0.05, B.hf - 0.06 }, "rosa")
	H:box({ B.hw * 1.06, 0.6, 0.45 }, { 0, B.hcy - 0.33, B.hf + 0.06 }, nil, 2)
	H:box({ B.hw * 1.0, 0.9, 0.45 }, { 0, B.hcy - 1.0, -0.95 }, { -8, 0, 0 }, 2)
	moustache(B, 2, 0.85)
	H:box({ B.hw + 0.1, 0.4, B.hd * 0.7 }, { 0, B.hcy + 0.2, 0.15 }, nil, 2)
	-- berretto piegato col pompon
	H:cyl(0.32, B.hw * 1.12, { 0, B.ht + 0.04, 0.02 }, nil, 2, "Fabric")
	local tip = hatPointy(B, 1, nil, 1.4, 22, nil, "Fabric")
	tip:ball(0.45, { 0, 0.05, 0 }, 2, "Fabric")
	-- sacco dei regali sulla schiena
	K:ball(2.0, { 0.25, B.hipY + 1.5, B.td / 2 + 0.85 }, "cuoio", "Fabric")
	K:cyl(0.35, 0.55, { 0.35, B.hipY + 2.55, B.td / 2 + 0.85 }, nil, "cuoio", "Fabric")
	K:box({ 0.5, 0.5, 0.5 }, { 0.15, B.hipY + 2.85, B.td / 2 + 0.85 }, { 0, 30, 0 }, "verde", nil)
end

-- palombaro: scafandro di tela, elmo tondo d'ottone con gli oblo', corsaletto, scarponi di piombo, tubo dell'aria
V.diver = function(k)
	local B = body(k, { shirt = 1, mat = "Fabric", sleeveC = 1, glove = "marrone_scuro", pants = 1, pmat = "Fabric", shoes = "grigio_scuro", shoeMat = "Metal", shoeH = 0.7, shoeW = 0.2, shoeL = 0.25, head = "none", eyes = false, bw = 1.2 })
	local H, K = B.hk, B.k
	local hy = 0.75
	H:ball(1.9, { 0, hy, 0 }, 2, "Metal")
	-- oblo' davanti e ai lati
	H:cyl(0.12, 0.95, { 0, hy, -0.9 }, { 90, 0, 0 }, 2, "Metal")
	H:cyl(0.14, 0.7, { 0, hy, -0.92 }, { 90, 0, 0 }, "vetro", "Glass", 0.25)
	for i = -1, 1, 2 do
		H:box({ 0.05, 0.75, 0.06 }, { i * 0.18, hy, -0.99 }, nil, 2, "Metal")
		H:cyl(0.1, 0.55, { i * 0.9, hy + 0.05, -0.1 }, { 0, 0, 90 }, 2, "Metal")
		H:cyl(0.12, 0.38, { i * 0.92, hy + 0.05, -0.1 }, { 0, 0, 90 }, "vetro", "Glass", 0.25)
	end
	H:cyl(0.25, 0.4, { 0, hy + 0.95, 0 }, nil, 2, "Metal")
	H:cyl(0.3, 0.26, { 0, hy + 0.3, 0.95 }, { 90, 0, 0 }, 2, "Metal")
	-- corsaletto con i bulloni e i pesi sul petto
	K:box({ B.tw + 0.5, 0.42, B.td + 0.5 }, { 0, B.sy - 0.05, 0 }, nil, 2, "Metal")
	for i = -1, 1, 2 do
		K:ball(0.16, { i * 0.75, B.sy + 0.14, -B.td / 2 - 0.2 }, 3, "Metal")
		K:box({ 0.55, 0.5, 0.2 }, { i * 0.42, B.hipY + 1.15, -B.td / 2 - 0.08 }, nil, "grigio_scuro", "Metal")
	end
	belt(B, "cuoio", 3)
	-- tubo dell'aria dietro l'elmo
	local top = B.sy + hy + 0.3
	local bot = B.hipY - 0.8
	K:ball(0.3, { 0, top, 1.2 }, "grigio_scuro")
	K:cyl(top - bot, 0.22, { 0, (top + bot) / 2, 1.25 }, { -4, 0, 0 }, "grigio_scuro")
	K:ball(0.26, { 0, bot, 1.33 }, "grigio_scuro")
end

-- arbitro: maglia a righe verticali bianche e nere, fischietto in bocca, cartellino alzato
V.referee = function(k)
	local B = body(k, { shirt = "bianco", sleeve = "short", sleeveC = "nero", pants = "nero", shoes = "nero", armRotR = { 0, 0, 160 }, mouth = false })
	local H, K = B.hk, B.k
	for i = -3, 3, 2 do
		K:box({ 0.26, B.th, B.td + 0.04 }, { i * 0.26, B.hipY + B.th / 2, 0 }, nil, "nero")
	end
	K:box({ 0.7, 0.18, B.td + 0.06 }, { 0, B.sy - 0.09, 0 }, nil, "nero")
	hair(B, "short", "marrone_scuro")
	H:box({ 0.14, 0.12, 0.32 }, { 0, B.hcy - 0.22, B.hf - 0.14 }, nil, "argento", "Metal")
	H:box({ 0.06, 0.06, 0.06 }, { 0, B.hcy - 0.22, B.hf - 0.32 }, nil, "nero")
	local h = hand(B, "down")
	h:box({ 0.55, 0.75, 0.05 }, { 0, 0.55, 0 }, nil, "giallo")
end

-- ladro: maglia a righe orizzontali, mascherina nera sugli occhi, berretto e sacco del bottino in spalla
V.thief = function(k)
	local B = body(k, { shirt = "bianco", sleeveC = "bianco", glove = "nero", pants = "nero", shoes = "nero", eyes = false, mouth = "marrone_scuro" })
	local H, K = B.hk, B.k
	for i = 0, 3 do
		band(B, "nero", B.hipY + 0.25 + i * 0.5, 0.22)
		B.aL:box({ B.aw + 0.03, 0.18, B.ad + 0.03 }, { 0, -0.3 - i * 0.4, 0 }, nil, "nero")
		B.aR:box({ B.aw + 0.03, 0.18, B.ad + 0.03 }, { 0, -0.3 - i * 0.4, 0 }, nil, "nero")
	end
	H:box({ B.hw + 0.06, 0.3, B.hd + 0.06 }, { 0, B.hcy + 0.1, 0 }, nil, "nero")
	for i = -1, 1, 2 do
		H:box({ 0.22, 0.14, 0.04 }, { i * 0.24, B.hcy + 0.1, B.hf - 0.05 }, nil, "bianco")
		H:box({ 0.1, 0.12, 0.04 }, { i * 0.24, B.hcy + 0.1, B.hf - 0.07 }, nil, "nero")
	end
	H:box({ B.hw + 0.1, 0.4, B.hd + 0.1 }, { 0, B.ht + 0.1, 0 }, nil, "grigio_scuro", "Fabric")
	H:ball(0.3, { 0, B.ht + 0.35, 0 }, "grigio_scuro", "Fabric")
	-- sacco in spalla
	K:ball(1.6, { 0.55, B.sy + 0.3, B.td / 2 + 0.75 }, "beige", "Fabric")
	K:cyl(0.35, 0.4, { 0.75, B.sy + 0.15, -0.05 }, { 70, 0, 0 }, "beige", "Fabric")
	K:box({ 0.5, 0.5, 0.05 }, { 0.55, B.sy + 0.4, B.td / 2 - 0.06 }, nil, "verde_scuro")
	K:box({ 0.08, 0.6, 0.06 }, { 0.55, B.sy + 0.4, B.td / 2 - 0.09 }, nil, "verde_scuro")
end

-- turista: camicia a fiori, bermuda, cappello di paglia, occhiali da sole, macchina fotografica al collo, cartina
V.tourist = function(k)
	local B = body(k, { shirt = 1, sleeve = "short", legBands = { { 0.45, 2, 1.05 }, { 0.55, "pelle" } }, shoes = "marrone", shoeH = 0.25, bw = 1.12, mouth = "marrone_scuro" })
	local H, K = B.hk, B.k
	local fl = { { -0.55, 0.5 }, { 0.45, 0.8 }, { -0.2, 1.3 }, { 0.6, 1.55 }, { -0.65, 1.7 }, { 0.15, 0.3 } }
	for i = 1, #fl do
		K:box({ 0.28, 0.28, 0.04 }, { fl[i][1], B.hipY + fl[i][2], -B.td / 2 - 0.02 }, { 0, 0, 45 }, 3)
		K:box({ 0.1, 0.1, 0.05 }, { fl[i][1], B.hipY + fl[i][2], -B.td / 2 - 0.04 }, nil, "giallo")
	end
	for i = -1, 1, 2 do
		K:box({ 0.28, 0.28, 0.04 }, { i * 0.4, B.hipY + 1.0, B.td / 2 + 0.02 }, { 0, 0, 45 }, 3)
	end
	hatBrim(B, "sabbia", 2.3, 0.4, 1.1, "rosso")
	H:box({ B.hw * 0.9, 0.18, 0.05 }, { 0, B.hcy + 0.1, B.hf - 0.04 }, nil, "nero", "Glass")
	-- macchina fotografica
	K:box({ 0.06, 0.8, 0.04 }, { -0.35, B.sy - 0.4, -B.td / 2 - 0.03 }, { 0, 0, -25 }, "nero")
	K:box({ 0.06, 0.8, 0.04 }, { 0.35, B.sy - 0.4, -B.td / 2 - 0.03 }, { 0, 0, 25 }, "nero")
	K:box({ 0.6, 0.42, 0.3 }, { 0, B.sy - 0.85, -B.td / 2 - 0.17 }, nil, "nero")
	K:cyl(0.2, 0.28, { 0, B.sy - 0.85, -B.td / 2 - 0.4 }, { 90, 0, 0 }, "grigio", "Glass")
	local h = hand(B, "up", true)
	h:box({ 0.06, 0.8, 1.0 }, { 0, 0.3, -0.25 }, { 0, 0, 10 }, "carta")
	h:box({ 0.07, 0.15, 0.6 }, { 0, 0.4, -0.25 }, { 0, 0, 10 }, "azzurro")
end

-- testa di zucca: spaventapasseri scuro con una zucca intagliata che brilla al posto della testa
V.pumpkin = function(k)
	local B = body(k, { shirt = 2, mat = "Fabric", sleeveC = 2, glove = "senape", pants = 2, pmat = "Fabric", shoes = "cuoio", head = "none", eyes = false, armRotL = { 0, 0, -60 }, armRotR = { 0, 0, 60 } })
	local H, K = B.hk, B.k
	local hy = 0.75
	H:ball(1.7, { 0, hy, 0 }, 1)
	for i = -1, 1, 2 do
		H:ball(1.35, { i * 0.42, hy - 0.02, 0.05 }, 1)
		H:box({ 0.34, 0.34, 0.1 }, { i * 0.3, hy + 0.2, -0.76 }, { 0, 0, 45 }, 3, "Neon")
	end
	H:box({ 0.2, 0.2, 0.1 }, { 0, hy - 0.02, -0.83 }, { 0, 0, 45 }, 3, "Neon")
	H:box({ 0.7, 0.18, 0.12 }, { 0, hy - 0.32, -0.74 }, nil, 3, "Neon")
	H:box({ 0.12, 0.1, 0.14 }, { -0.15, hy - 0.26, -0.75 }, nil, 1)
	H:box({ 0.12, 0.1, 0.14 }, { 0.15, hy - 0.38, -0.75 }, nil, 1)
	H:cyl(0.4, 0.18, { 0.05, hy + 0.95, 0 }, { 0, 0, -15 }, "marrone_scuro")
	H:box({ 0.5, 0.06, 0.3 }, { 0.3, hy + 0.85, 0.1 }, { 0, 30, -20 }, "verde_scuro")
	H:light({ 0, hy, -0.4 }, 3, 10, 1.5)
	-- vestiti a brandelli, paglia e mantello
	cape(B, 2)
	K:box({ 0.7, 0.3, 0.7 }, { 0, B.sy + 0.05, 0 }, { 0, 45, 0 }, "senape")
	B.aL:box({ 0.55, 0.4, 0.55 }, { 0, -B.al - 0.1, 0 }, { 0, 45, 0 }, "senape")
	B.aR:box({ 0.55, 0.4, 0.55 }, { 0, -B.al - 0.1, 0 }, { 0, 45, 0 }, "senape")
	for i = -1, 1 do
		K:box({ 0.32, 0.45, 0.06 }, { i * 0.6, B.hipY - 0.1, -B.td / 2 - 0.02 }, { 0, 0, i * 15 }, 2, "Fabric")
	end
	belt(B, "cuoio")
	B.lL:box({ 0.36, 0.36, 0.04 }, { 0, -0.9, -B.td * 0.46 - 0.02 }, nil, "arancione")
end

-- buttafuori: spallone in completo nero, testa rasata, occhiali scuri, auricolare
V.bouncer = function(k)
	local B = body(k, { shirt = "nero", sleeveC = "nero", pants = "nero", shoes = "nero", bw = 1.35, armW = 1.15, tor = 1.05, hs = 0.95, eyes = false, mouth = "marrone_scuro" })
	local H, K = B.hk, B.k
	strip(B, "bianco", 0.3)
	K:box({ 0.18, B.th * 0.8, 0.05 }, { 0, B.sy - B.th * 0.4 - 0.05, -B.td / 2 - 0.06 }, nil, "nero")
	K:box({ 0.3, 0.2, 0.05 }, { 0, B.sy - 0.1, -B.td / 2 - 0.06 }, { 0, 0, 45 }, "nero")
	for i = -1, 1, 2 do
		K:box({ B.tw * 0.18, 0.7, 0.05 }, { i * 0.42, B.sy - 0.35, -B.td / 2 - 0.06 }, { 0, 0, i * 25 }, "grigio_scuro")
	end
	H:box({ B.hw * 0.92, 0.22, 0.06 }, { 0, B.hcy + 0.1, B.hf - 0.04 }, nil, "nero", "Glass")
	H:box({ B.hw + 0.02, 0.06, 0.06 }, { 0, B.hcy + 0.16, 0 }, nil, "nero")
	H:box({ 0.1, 0.16, 0.12 }, { B.hw / 2 + 0.04, B.hcy, 0.05 }, nil, "nero")
	K:box({ 0.04, 0.6, 0.04 }, { B.hw / 2 + 0.02, B.sy + 0.1, 0.1 }, { -15, 0, 0 }, "grigio_chiaro")
	K:box({ 0.5, 0.18, 0.05 }, { -0.55, B.sy - 0.45, -B.td / 2 - 0.08 }, nil, "giallo")
end

-- giornalista: giacca, cravatta, microfono teso davanti col cubo della rete, taccuino
V.reporter = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, pants = 1, shoes = "nero", mouth = "marrone_scuro" })
	local H, K = B.hk, B.k
	strip(B, "bianco", 0.3)
	K:box({ 0.16, B.th * 0.75, 0.05 }, { 0, B.sy - B.th * 0.38 - 0.05, -B.td / 2 - 0.06 }, nil, 3)
	K:box({ 0.06, 0.6, 0.04 }, { -0.3, B.sy - 0.45, -B.td / 2 - 0.05 }, nil, "rosso")
	K:box({ 0.3, 0.4, 0.05 }, { -0.3, B.sy - 0.9, -B.td / 2 - 0.06 }, nil, "bianco")
	hair(B, "slick", "marrone_scuro")
	local h = hand(B, "fwd")
	h:cyl(0.7, 0.14, { 0, 0.3, 0 }, nil, "nero")
	h:box({ 0.34, 0.3, 0.34 }, { 0, 0.55, 0 }, nil, 3)
	h:ball(0.34, { 0, 0.82, 0 }, "grigio_scuro", "Metal")
	local n = hand(B, "up", true)
	n:box({ 0.08, 0.6, 0.45 }, { 0, 0.2, -0.15 }, nil, "carta")
end

-- sindaco: completo scuro, fascia tricolore a tracolla, cilindro e medaglia d'oro
V.mayor = function(k)
	local B = body(k, { shirt = 1, sleeveC = 1, pants = 1, shoes = "nero", bw = 1.1, mouth = "marrone_scuro" })
	local H, K = B.hk, B.k
	strip(B, "bianco", 0.26)
	local cs = { "verde", "bianco", "rosso" }
	for j = -1, 1 do
		K:box({ 0.17, B.th * 1.3, B.td + 0.08 + (1 - math.abs(j)) * 0.02 }, { j * 0.17, B.hipY + B.th / 2, 0 }, { 0, 0, 35 }, cs[j + 2], "Fabric")
	end
	K:cyl(0.06, 0.4, { 0.3, B.hipY + 0.45, -B.td / 2 - 0.08 }, { 90, 0, 0 }, "oro", "Metal")
	hatTop(B, "nero", 2)
	moustache(B, "grigio", 0.7)
	hair(B, "short", "grigio")
	local h = hand(B, "up", true)
	h:box({ 0.06, 0.75, 0.55 }, { 0, 0.3, -0.2 }, nil, "carta")
end

function R.biped(k, p)
	local f = V[p.v] or V.human
	f(k)
end

--=====================================================================================
-- AIUTI GEOMETRICI
--=====================================================================================
local function atan2(y, x)
	if x > 0 then
		return math.atan(y / x)
	elseif x < 0 then
		if y >= 0 then
			return math.atan(y / x) + math.pi
		end
		return math.atan(y / x) - math.pi
	elseif y > 0 then
		return math.pi / 2
	elseif y < 0 then
		return -math.pi / 2
	end
	return 0
end

-- cilindro da p1 a p2 (diametro d); ball = sfera sul giunto in p2
local function link(K, p1, p2, d, c, m, t, ball)
	local dx, dy, dz = p2[1] - p1[1], p2[2] - p1[2], p2[3] - p1[3]
	local L = math.sqrt(dx * dx + dy * dy + dz * dz)
	if L < 0.001 then
		return
	end
	local az = math.deg(math.asin(math.max(-1, math.min(1, -dx / L))))
	local ax = math.deg(atan2(dz, dy))
	K:cyl(L, d, { (p1[1] + p2[1]) / 2, (p1[2] + p2[2]) / 2, (p1[3] + p2[3]) / 2 }, { ax, 0, az }, c, m, t)
	if ball then
		K:ball(d, p2, c, m, t)
	end
end

-- catena di cilindri lungo una lista di punti, diametro da d1 a d2
local function path(K, pts, d1, d2, c, m, t)
	local n = #pts - 1
	for i = 1, n do
		local d = d1 + (d2 - d1) * (i - 1) / math.max(1, n - 1)
		link(K, pts[i], pts[i + 1], d, c, m, t, i < n)
	end
end

local function add(a, b)
	return { a[1] + b[1], a[2] + b[2], a[3] + b[3] }
end

-- gamba a due pezzi + piede (anca nel punto del joint, il piede tocca y = 0)
local function leg2(K, name, pos, hY, w, c, m, foot, claws)
	local j = K:joint(name, pos)
	j:box({ w, hY * 0.55, w * 1.15 }, { 0, -hY * 0.22, 0.05 }, nil, c, m)
	j:box({ w * 0.75, hY * 0.55, w * 0.8 }, { 0, -hY * 0.68, 0.12 }, nil, c, m)
	j:box({ w * 1.05, 0.32, w * 1.3 }, { 0, -hY + 0.16, -0.12 }, nil, foot or c, m)
	if claws then
		for i = -1, 1, 2 do
			j:wedge({ w * 0.22, 0.2, 0.3 }, { i * w * 0.3, -hY + 0.1, -0.12 - w * 0.65 - 0.12 }, nil, claws)
		end
	end
	return j
end

--=====================================================================================
-- DRAGON
--=====================================================================================
local function dragonHead(h, o, main)
	local c, c2, m = o.c, o.c2, o.mat
	if o.bone then
		h:box({ 1.1, 0.9, 1.3 }, { 0, 0.3, -0.4 }, nil, "osso")
		h:box({ 0.75, 0.45, 1.3 }, { 0, 0.15, -1.6 }, nil, "osso")
		for i = -1, 1, 2 do
			h:box({ 0.3, 0.3, 0.3 }, { i * 0.42, 0.45, -0.75 }, nil, "nero")
		end
	else
		h:box({ 1.3, 1.0, 1.5 }, { 0, 0.3, -0.45 }, nil, c, m)
		h:box({ 1.0, 0.6, 1.4 }, { 0, 0.2, -1.6 }, nil, c, m)
	end
	local ex = 0.66
	if o.bone then
		ex = 0.45
	end
	for i = -1, 1, 2 do
		h:box({ 0.12, 0.18, 0.32 }, { i * ex, 0.5, -0.8 }, nil, o.eye or "giallo", "Neon")
		if main or not o.simple then
			h:cyl(1.3, 0.24, { i * 0.42, 0.95, 0.45 }, { 55, 0, -i * 12 }, o.horn or "osso", o.hornMat)
		end
	end
	if main or not o.simple then
		h:box({ 0.9, 0.1, 0.08 }, { 0, -0.12, -2.2 }, nil, "bianco")
	end
	local jaw = h
	if main then
		jaw = h:joint("Jaw", { 0, -0.1, -0.3 })
	else
		jaw = h:at({ 0, -0.1, -0.3 })
	end
	local jc = c2
	if o.bone then
		jc = "osso"
	end
	jaw:box({ 0.95, 0.3, 1.9 }, { 0, -0.12, -1.0 }, nil, jc, m)
	if main or not o.simple then
		jaw:box({ 0.85, 0.1, 0.08 }, { 0, 0.07, -1.9 }, nil, "bianco")
	end
	if main then
		h:mark("Head", { 0, 0.3, -0.8 })
		if o.breath then
			h:smoke({ 0, 0, -2.4 }, 1.5, o.breath)
		end
	end
end

local function dragonLeg(K, name, pos, hY, s, o)
	local j = K:joint(name, pos)
	if o.bone then
		j:cyl(hY * 0.55, 0.3 * s, { 0, -hY * 0.25, 0.1 }, nil, "osso")
		j:ball(0.38 * s, { 0, -hY * 0.5, 0.15 }, "osso")
		j:cyl(hY * 0.5, 0.25 * s, { 0, -hY * 0.72, 0.2 }, nil, "osso")
	else
		j:box({ 0.85 * s, 0.55 * hY, 1.1 * s }, { 0, -0.2 * hY, 0.1 }, nil, o.c, o.mat)
		j:box({ 0.6 * s, 0.5 * hY, 0.6 * s }, { 0, -0.62 * hY, 0.25 }, nil, o.c, o.mat)
	end
	local fc = o.c
	if o.bone then
		fc = "osso"
	end
	j:box({ 0.8 * s, 0.35, 1.0 * s }, { 0, -hY + 0.175, -0.2 }, nil, fc, o.mat)
	j:wedge({ 0.5 * s, 0.22, 0.32 }, { 0, -hY + 0.11, -0.7 * s - 0.2 }, nil, "osso")
end

local function dragonWings(bf, o, pos, size)
	for i = -1, 1, 2 do
		local nm = "WingL"
		if i > 0 then
			nm = "WingR"
		end
		local j = bf:joint(nm, { i * pos[1], pos[2], pos[3] }, { 0, -i * 15, 0 })
		local f = j:at({ 0, 0, 0 }, { 0, 0, i * 25 })
		local L, H = 5 * size, 3.6 * size
		local bc = o.c
		if o.bone then
			bc = "osso"
		end
		f:box({ L, 0.26 * size, 0.26 * size }, { i * L / 2, 0.1, 0 }, nil, bc, o.mat)
		local corner = "tl"
		if i < 0 then
			corner = "tr"
		end
		tri(f, i * L / 2, -H / 2, 0.05, L, H, 0.08, corner, o.wingC, o.wingMat, o.wingT)
		tri(f, i * L * 0.7, -H * 0.62, 0.06, L * 0.6, H * 1.25, 0.08, corner, o.wingC, o.wingMat, o.wingT)
		f:box({ 0.12 * size, H * 1.3, 0.12 * size }, { i * L * 0.7, -H * 0.55, 0 }, { 0, 0, i * 25 }, bc, o.mat)
		if o.wingClaw then
			f:wedge({ 0.15, 0.4, 0.4 }, { i * L, 0.35, 0 }, nil, "osso")
		end
	end
end

local function dragonTail(bf, o, pos, n, w)
	local t = bf:joint("Tail", pos)
	local f = t:at({ 0, 0, 0 }, { 15, 0, 0 })
	for i = 1, n do
		if o.bone then
			f:box({ 0.4 * w, 0.4 * w, 1.3 }, { 0, 0, 0.7 }, nil, "osso")
		else
			f:box({ w, w * 0.8, 1.5 }, { 0, 0, 0.75 }, nil, o.c, o.mat)
			f:wedge({ 0.14, 0.45 * w + 0.1, 0.55 }, { 0, w * 0.4 + 0.2, 0.75 }, nil, o.spike, o.spikeMat)
		end
		f = f:at({ 0, 0, 1.4 }, { 11, 0, 0 })
		w = w * 0.78
	end
	if o.stinger then
		f:wedge({ 0.2, 0.3, 0.9 }, { 0, 0, 0.45 }, { 0, 180, 0 }, "osso")
	elseif not o.bone then
		f:box({ 0.85, 0.12, 0.85 }, { 0, 0, 0.45 }, { 0, 45, 0 }, o.spike, o.spikeMat)
	end
end

local function dragon(k, o)
	local K = wrap(k, o.s or 1)
	local hY = o.hY or 2.6
	local bf = K:at({ 0, hY + 0.7 + (o.lift or 0), 0.3 }, { o.tilt or 0, 0, 0 })
	local c, c2, m = o.c, o.c2, o.mat
	if o.bone then
		bf:box({ 0.4, 0.4, 5.0 }, { 0, 0.9, -0.2 }, nil, "osso")
		for i = 0, 3 do
			for sd = -1, 1, 2 do
				bf:box({ 0.16, 1.7, 0.16 }, { sd * 0.75, 0.05, -1.6 + i * 0.8 }, { 0, 0, sd * 10 }, "osso")
			end
		end
		bf:box({ 0.3, 0.2, 3.2 }, { 0, -0.78, -0.4 }, nil, "osso")
		bf:box({ 1.7, 0.5, 0.9 }, { 0, 0.6, 1.7 }, nil, "osso")
		bf:box({ 2.0, 0.3, 0.4 }, { 0, 0.7, -1.9 }, nil, "osso")
	else
		bf:box({ 2.4, 2.2, 4.0 }, { 0, 0, 0 }, nil, c, m)
		bf:box({ 2.1, 1.9, 1.4 }, { 0, 0.3, -2.2 }, nil, c, m)
		bf:box({ 2.0, 0.35, 4.6 }, { 0, -1.1, -0.5 }, nil, c2, m)
		for i = 0, 3 do
			bf:wedge({ 0.18, 0.55 * (o.spikeS or 1), 0.7 * (o.spikeS or 1) }, { 0, 1.3 + 0.27 * ((o.spikeS or 1) - 1), -2.2 + i * 1.25 }, nil, o.spike, o.spikeMat)
		end
		if o.belly then
			bf:ball(2.3, { 0, -0.5, -0.6 }, c2, m)
		end
	end
	-- colli e teste
	local necks = o.necks or { { 0, 0 } }
	local nl = o.neckLen or 1
	local nd = 1.15
	if o.bone then
		nd = 0.4
	end
	for i = 1, #necks do
		local x0, yaw = necks[i][1], necks[i][2]
		local hgt = necks[i][3] or 1
		local a = math.rad(yaw)
		local function pt(y, z)
			return { x0 + z * math.sin(a), y, z * math.cos(a) - 2.3 }
		end
		local p0 = { x0, 0.5, -2.3 }
		local p1 = pt(0.5 + 1.1 * nl * hgt, -0.6 * nl)
		local p2 = pt(0.5 + 2.1 * nl * hgt, -0.95 * nl)
		local main = i == 1
		if main or not o.simple then
			path(bf, { p0, p1, p2 }, nd, nd * 0.85, o.bone and "osso" or c, m)
		else
			link(bf, p0, p1, nd * 0.85, c, m)
			link(bf, p1, p2, nd * 0.8, c, m, nil, true)
		end
		local hk = nil
		if main then
			hk = bf:joint("Head", add(p2, { 0, 0.1, -0.05 }), { -(o.tilt or 0), yaw, 0 })
		else
			hk = bf:at(add(p2, { 0, 0.1, -0.05 }), { -(o.tilt or 0), yaw, 0 })
		end
		if o.headS then
			hk = wrap(hk, o.headS)
		end
		dragonHead(hk, o, main)
	end
	-- zampe
	if (o.legs or 4) == 4 then
		dragonLeg(K, "LegFL", { -1.15, hY, -1.3 }, hY, 1, o)
		dragonLeg(K, "LegFR", { 1.15, hY, -1.3 }, hY, 1, o)
	end
	local bs = o.backLeg or 1
	dragonLeg(K, "LegBL", { -1.25, hY, 1.7 - (o.tilt or 0) * 0.04 }, hY, bs, o)
	dragonLeg(K, "LegBR", { 1.25, hY, 1.7 - (o.tilt or 0) * 0.04 }, hY, bs, o)
	if o.wings then
		dragonWings(bf, o, { 1.0, 1.1, -1.3 }, o.wings)
	end
	dragonTail(bf, o, { 0, 0, 2.0 }, o.tailN or 4, o.tailW or 1.3)
	if o.bone then
		bf:light({ 0, 2.5, -3.5 }, o.eye, 10, 1.5)
	end
end

local function serpentDragon(k)
	local K = wrap(k, 1)
	local pts = {
		{ 0, 4.2, -2.6 },
		{ 0.25, 3.0, -2.2 },
		{ 0.45, 1.7, -1.4 },
		{ 0.3, 1.15, -0.2 },
		{ -0.15, 1.6, 0.9 },
		{ -0.45, 2.3, 2.0 },
		{ -0.4, 1.6, 3.2 },
		{ -0.1, 0.8, 4.2 },
		{ 0.3, 0.5, 5.2 },
		{ 0.6, 0.45, 6.1 },
	}
	path(K, pts, 1.15, 0.4, 1)
	for i = 2, 8 do
		K:wedge({ 0.12, 0.45, 0.5 }, add(pts[i], { 0, 0.55 - i * 0.04, 0.1 }), nil, 2)
	end
	K:box({ 0.5, 0.5, 0.5 }, add(pts[10], { 0, 0, 0.3 }), { 0, 45, 0 }, 2, "Fabric")
	local legsAt = { { "LegFL", 3, -1 }, { "LegFR", 3, 1 }, { "LegBL", 6, -1 }, { "LegBR", 6, 1 } }
	for i = 1, 4 do
		local p = pts[legsAt[i][2]]
		local sd = legsAt[i][3]
		local j = K:joint(legsAt[i][1], { p[1] + sd * 0.45, p[2], p[3] })
		j:box({ 0.28, p[2] - 0.15, 0.3 }, { sd * 0.1, -(p[2] - 0.15) / 2, 0 }, nil, 1)
		j:box({ 0.4, 0.15, 0.55 }, { sd * 0.1, -p[2] + 0.075, -0.12 }, nil, 3)
	end
	local H = K:joint("Head", { 0, 4.3, -2.7 })
	H:box({ 1.15, 0.95, 1.2 }, { 0, 0.25, -0.3 }, nil, 1)
	H:box({ 0.85, 0.5, 1.4 }, { 0, 0.15, -1.5 }, nil, 1)
	H:box({ 0.95, 0.3, 0.2 }, { 0, 0.42, -0.95 }, nil, 2)
	for i = -1, 1, 2 do
		H:box({ 0.12, 0.16, 0.3 }, { i * 0.58, 0.45, -0.6 }, nil, "giallo", "Neon")
		H:cyl(1.6, 0.07, { i * 0.5, -0.35, -1.6 }, { 35, 0, i * 25 }, 3)
		local f = H:at({ i * 0.35, 0.7, 0.0 }, { 50, 0, -i * 15 })
		f:cyl(1.1, 0.14, { 0, 0.5, 0 }, nil, "oro")
		f:cyl(0.5, 0.1, { -i * 0.15, 0.6, -0.15 }, { -40, 0, 0 }, "oro")
		H:box({ 0.12, 0.9, 1.0 }, { i * 0.45, 0.1, 0.35 }, { 0, 0, i * 20 }, 2, "Fabric")
	end
	local j = H:joint("Jaw", { 0, -0.15, -0.3 })
	j:box({ 0.8, 0.25, 1.4 }, { 0, -0.1, -0.85 }, nil, 2)
	j:box({ 0.7, 0.1, 0.08 }, { 0, 0.07, -1.5 }, nil, "bianco")
	H:mark("Head", { 0, 0.25, -0.6 })
	local t = K:joint("Tail", pts[9])
	t:box({ 0.12, 0.6, 0.6 }, { 0, 0.3, 0.6 }, nil, 2, "Fabric")
end

function R.dragon(k, p)
	local v = p.v
	if v == "serpent_dragon" then
		serpentDragon(k)
	elseif v == "wyvern" then
		dragon(k, { c = 1, c2 = 2, spike = 3, horn = "osso", legs = 2, hY = 3.0, backLeg = 1.35, tilt = 22, lift = 0.4, wings = 1.15, wingC = 2, wingClaw = true, stinger = true, tailN = 4, tailW = 1.1 })
	elseif v == "ice_dragon" then
		dragon(k, { c = "ghiaccio", c2 = "bianco", spike = "celeste", spikeMat = "Glass", spikeS = 1.7, horn = "celeste", hornMat = "Glass", eye = "ciano", wings = 1.0, wingC = "celeste", wingMat = "Glass", breath = "bianco" })
	elseif v == "hydra" then
		dragon(k, { s = 1.05, c = 1, c2 = 2, spike = 3, horn = 3, eye = "giallo", necks = { { 0, 0, 1.25 }, { -0.6, 35, 1.0 }, { 0.6, -35, 1.0 }, { -0.9, 65, 0.75 }, { 0.9, -65, 0.75 } }, neckLen = 1.15, tailN = 4, simple = true })
	elseif v == "baby_dragon" then
		dragon(k, { s = 0.5, c = 1, c2 = 2, spike = 2, horn = "crema", headS = 1.6, neckLen = 0.45, wings = 0.55, wingC = 2, tailN = 3, belly = true })
	elseif v == "bone_dragon" then
		dragon(k, { bone = true, c = "osso", c2 = "osso", eye = "neon_verde", horn = "grigio_scuro", wings = 1.1, wingC = "grigio_scuro", wingT = 0.45, tailN = 5, tailW = 1.2 })
	else
		dragon(k, { c = 1, c2 = 2, spike = 2, horn = "osso", wings = 1.1, wingC = 2, tailN = 4 })
	end
end

--=====================================================================================
-- DINO
--=====================================================================================
local function dinoTail(K, pos, n, w, h, len, droop, c, m, extra)
	local t = K:joint("Tail", pos)
	local f = t
	for i = 1, n do
		f:box({ w, h, len }, { 0, 0, len / 2 }, nil, c, m)
		if extra then
			extra(f, i, w, h, len)
		end
		f = f:at({ 0, 0, len * 0.92 }, { droop, 0, 0 })
		w = w * 0.75
		h = h * 0.75
	end
	return f
end

local function teethRow(h, w, y, z, len)
	h:box({ w, 0.12, len or 0.08 }, { 0, y, z }, nil, "bianco")
end

-- dinosauro bipede (trex, raptor, spino)
local function theropod(k, o)
	local K = wrap(k, o.s or 1)
	local c, c2 = o.c, o.c2
	local hY = o.hY or 3.6
	local bf = K:at({ 0, hY + 0.8, 0.3 }, { -8, 0, 0 })
	bf:box({ 2.3 * o.bw, 2.5, 4.4 }, { 0, 0, 0 }, nil, c)
	bf:box({ 1.9 * o.bw, 0.4, 3.6 }, { 0, -1.2, -0.3 }, nil, c2)
	bf:box({ 1.6 * o.bw, 1.9, 1.6 }, { 0, 0.6, -2.4 }, nil, c)
	if o.sail then
		bf:box({ 0.16, 2.6, 2.2 }, { 0, 2.5, 0 }, nil, 2)
		tri(bf:at({ 0, 0, 0 }, { 0, 90, 0 }), 1.6, 2.5, 0, 1.0, 2.6, 0.16, "br", 2)
		tri(bf:at({ 0, 0, 0 }, { 0, 90, 0 }), -1.6, 2.5, 0, 1.0, 2.6, 0.16, "bl", 2)
		for i = -1, 1 do
			bf:box({ 0.18, 2.4, 0.1 }, { 0, 2.4, i * 0.7 }, nil, 3)
		end
	end
	if o.feathers then
		for i = 0, 2 do
			bf:wedge({ 0.2, 0.5, 0.6 }, { 0, 1.4, -1.5 + i * 0.8 }, nil, o.feathers)
		end
	end
	-- testa
	local H = bf:joint("Head", { 0, 1.2, -3.2 }, { 8, 0, 0 })
	local hs = o.head or 1
	local L = o.snout or 1
	H:box({ 1.6 * hs, 1.5 * hs, 1.6 * hs }, { 0, 0.3 * hs, -0.6 * hs }, nil, c)
	H:box({ 1.3 * hs, 0.9 * hs, 1.5 * hs * L }, { 0, 0.3 * hs, -(1.3 + 0.75 * L) * hs }, nil, c)
	for i = -1, 1, 2 do
		H:box({ 0.1, 0.2 * hs, 0.3 * hs }, { i * 0.81 * hs, 0.65 * hs, -0.8 * hs }, nil, o.eye or "giallo", "Neon")
		H:box({ 0.12, 0.1, 0.05 }, { i * 0.3 * hs, 0.7 * hs, -(1.32 + 1.5 * L) * hs }, nil, "nero")
	end
	if not o.herb then
		teethRow(H, 1.2 * hs, -0.18 * hs, -(1.3 + 0.75 * L) * hs, 1.45 * hs * L)
	end
	local J = H:joint("Jaw", { 0, -0.3 * hs, -0.4 * hs })
	J:box({ 1.3 * hs, 0.45 * hs, (1.4 + 1.5 * L) * hs }, { 0, -0.15 * hs, -(0.7 + 0.75 * L) * hs }, nil, c2)
	if not o.herb then
		teethRow(J, 1.15 * hs, 0.12 * hs, -(0.7 + 0.75 * L) * hs, (1.3 + 1.4 * L) * hs)
	end
	H:mark("Head", { 0, 0.4 * hs, -1.0 * hs })
	if o.crest then
		H:wedge({ 0.15, 0.5 * hs, 1.0 * hs }, { 0, 1.2 * hs, -0.8 * hs }, nil, o.crest)
	end
	if o.tube then
		-- cresta a tubo che parte dalla fronte e va all'indietro (parasaurolofo)
		H:cyl(3.2 * hs, 0.45 * hs, { 0, 1.75 * hs, 0.45 * hs }, { 58, 0, 0 }, o.tube)
		H:ball(0.45 * hs, { 0, 2.6 * hs, 1.8 * hs }, o.tube)
	end
	if o.dome then
		-- cupola ossea (pachicefalosauro) con la corona di bitorzoli
		H:ball(1.75 * hs, { 0, 1.05 * hs, -0.55 * hs }, o.dome)
		for i = -2, 2 do
			local a = math.rad(i * 40)
			H:ball(0.32 * hs, { math.sin(a) * 0.85 * hs, 0.75 * hs, -0.55 * hs + math.cos(a) * 0.85 * hs }, 3)
		end
		for i = -1, 1, 2 do
			H:ball(0.28 * hs, { i * 0.45 * hs, 0.55 * hs, -1.75 * hs }, 3)
		end
	end
	-- braccia
	for i = -1, 1, 2 do
		local nm = "ArmL"
		if i > 0 then
			nm = "ArmR"
		end
		local a = bf:joint(nm, { i * 0.85 * o.bw, -0.2, -2.6 }, { 40, 0, 0 })
		local al = o.arm or 0.8
		a:box({ 0.3, al, 0.32 }, { 0, -al / 2, 0 }, nil, c)
		a:wedge({ 0.1, 0.25, 0.3 }, { 0, -al - 0.05, -0.1 }, { 90, 0, 0 }, "osso")
	end
	-- gambe
	local w = o.legW or 1.0
	for i = -1, 1, 2 do
		local nm = "LegL"
		if i > 0 then
			nm = "LegR"
		end
		local j = K:joint(nm, { i * 0.95 * o.bw, hY, 0.6 })
		j:box({ w * 1.1, hY * 0.5, w * 1.5 }, { 0, -hY * 0.18, 0.1 }, nil, c)
		j:box({ w * 0.6, hY * 0.6, w * 0.6 }, { 0, -hY * 0.62, 0.35 }, { -12, 0, 0 }, c)
		j:box({ w * 0.9, 0.3, w * 1.4 }, { 0, -hY + 0.15, -0.2 }, nil, c)
		for x = -1, 1 do
			j:wedge({ 0.14, 0.2, 0.3 }, { x * 0.28 * w, -hY + 0.1, -0.2 - w * 0.7 - 0.13 }, nil, "osso")
		end
		if o.sickle then
			j:wedge({ 0.12, 0.45, 0.25 }, { 0, -hY + 0.45, -0.3 - w * 0.5 }, nil, "osso")
		end
	end
	dinoTail(bf, { 0, 0.1, 2.0 }, o.tailN or 4, 1.8 * o.bw, 1.8, 1.7, 5, c)
end

-- quadrupede generico (corpo, 4 zampe, collo con link, testa con joint, coda)
local function quadDino(K, o)
	local c, c2, m = o.c, o.c2, o.mat
	local hY = o.hY
	local by = hY + o.bh * 0.35
	K:box({ o.bwid, o.bh, o.blen }, { 0, by, 0 }, nil, c, m)
	if c2 then
		K:box({ o.bwid * 0.85, 0.3, o.blen * 0.85 }, { 0, by - o.bh / 2, 0 }, nil, c2, m)
	end
	local fz, bz = -o.blen / 2 + o.lw * 0.8, o.blen / 2 - o.lw * 0.8
	local fh = o.frontH or hY
	local legs = { { "LegFL", -1, fz, fh }, { "LegFR", 1, fz, fh }, { "LegBL", -1, bz, hY }, { "LegBR", 1, bz, hY } }
	for i = 1, 4 do
		local L = legs[i]
		local j = K:joint(L[1], { L[2] * (o.bwid / 2 - o.lw * 0.45), L[4], L[3] })
		j:box({ o.lw, L[4] * 0.6, o.lw }, { 0, -L[4] * 0.28, 0 }, nil, c, m)
		j:box({ o.lw * 0.85, L[4] * 0.5, o.lw * 0.85 }, { 0, -L[4] * 0.72, 0 }, nil, c, m)
		j:box({ o.lw * 1.05, 0.25, o.lw * 1.1 }, { 0, -L[4] + 0.125, -0.05 }, nil, o.foot or c, m)
	end
	return by
end

local function headJoint(K, pos, rot)
	local H = K:joint("Head", pos, rot)
	H:mark("Head", { 0, 0, -0.5 })
	return H
end

local function trex(k)
	theropod(k, { s = 1.15, c = 1, c2 = 2, bw = 1, head = 1.25, snout = 1, arm = 0.7 })
end

local function raptor(k)
	theropod(k, { s = 0.62, c = 1, c2 = 2, bw = 0.7, head = 0.75, snout = 1.2, arm = 1.5, legW = 0.75, hY = 3.4, sickle = true, feathers = 3, crest = 3, tailN = 5 })
end

-- parasaurolofo: erbivoro a becco d'anatra con la lunga cresta a tubo
local function parasaur(k)
	theropod(k, { s = 0.9, c = 1, c2 = 2, bw = 0.95, head = 0.8, snout = 1.25, arm = 1.6, legW = 1.0, tube = 3, tailN = 5, herb = true, eye = "nero" })
end

local function spino(k)
	theropod(k, { s = 1.05, c = 1, c2 = 2, bw = 0.9, head = 0.85, snout = 2.0, arm = 1.3, sail = true })
end

local function brachio(k)
	local K = wrap(k, 1)
	local by = quadDino(K, { c = 1, c2 = 2, hY = 3.2, frontH = 3.9, bwid = 2.6, bh = 2.6, blen = 4.8, lw = 0.9 })
	local p0 = { 0, by + 0.6, -2.0 }
	local pts = { p0, { 0, by + 2.2, -2.9 }, { 0, by + 3.9, -3.4 }, { 0, by + 5.4, -3.6 } }
	path(K, pts, 1.2, 0.75, 1)
	local H = headJoint(K, add(pts[4], { 0, 0.15, -0.2 }))
	H:box({ 0.8, 0.75, 1.3 }, { 0, 0.1, -0.4 }, nil, 1)
	H:box({ 0.6, 0.45, 0.4 }, { 0, 0.55, -0.1 }, nil, 1)
	for i = -1, 1, 2 do
		H:box({ 0.08, 0.15, 0.2 }, { i * 0.4, 0.25, -0.45 }, nil, "nero")
	end
	H:box({ 0.55, 0.06, 0.06 }, { 0, -0.12, -1.05 }, nil, "nero")
	dinoTail(K, { 0, by, 2.3 }, 4, 1.4, 1.2, 1.6, 7, 1)
end

local function triceratops(k)
	local K = wrap(k, 1)
	local by = quadDino(K, { c = 1, c2 = 2, hY = 1.9, bwid = 2.8, bh = 2.3, blen = 4.6, lw = 0.95 })
	local H = headJoint(K, { 0, by + 0.1, -2.5 })
	H:box({ 1.6, 1.3, 1.8 }, { 0, 0, -0.7 }, nil, 1)
	H:box({ 1.1, 0.8, 0.9 }, { 0, -0.2, -1.9 }, nil, 1)
	H:wedge({ 0.8, 0.6, 0.6 }, { 0, -0.35, -2.55 }, { 0, 180, 0 }, 3)
	H:box({ 3.0, 2.4, 0.25 }, { 0, 0.8, 0.15 }, { -20, 0, 0 }, 2)
	for i = -1, 1, 2 do
		H:cyl(1.6, 0.28, { i * 0.45, 1.0, -1.3 }, { -60, 0, 0 }, "osso")
		H:box({ 0.1, 0.18, 0.26 }, { i * 0.81, 0.25, -0.9 }, nil, "nero")
		for j = -1, 1 do
			H:wedge({ 0.35, 0.35, 0.2 }, { i * 1.3 + j * 0.0, 1.0 + j * 0.65, 0.3 + j * 0.2 }, { -20, 0, 0 }, 3)
		end
	end
	H:cyl(0.7, 0.24, { 0, 0.4, -2.1 }, { -30, 0, 0 }, "osso")
	dinoTail(K, { 0, by, 2.2 }, 3, 1.3, 1.0, 1.5, 9, 1)
end

local function stego(k)
	local K = wrap(k, 1)
	local by = quadDino(K, { c = 1, c2 = 2, hY = 2.2, frontH = 1.6, bwid = 2.4, bh = 2.4, blen = 4.6, lw = 0.85 })
	for i = 0, 4 do
		local hh = 1.2 + (2 - math.abs(i - 2)) * 0.35
		for sd = -1, 1, 2 do
			K:box({ 0.14, hh, hh }, { sd * 0.35, by + 1.15 + hh * 0.2, -1.8 + i * 0.9 + sd * 0.2 }, { 45, 0, sd * 8 }, 3)
		end
	end
	local p0 = { 0, by - 0.1, -2.3 }
	local p1 = { 0, by - 0.5, -3.1 }
	path(K, { p0, p1 }, 0.8, 0.8, 1)
	local H = headJoint(K, add(p1, { 0, -0.1, -0.2 }))
	H:box({ 0.7, 0.6, 1.2 }, { 0, 0, -0.4 }, nil, 1)
	for i = -1, 1, 2 do
		H:box({ 0.08, 0.13, 0.18 }, { i * 0.36, 0.12, -0.35 }, nil, "nero")
	end
	local tip = dinoTail(K, { 0, by + 0.2, 2.2 }, 3, 1.2, 1.1, 1.5, 6, 1)
	for i = -1, 1, 2 do
		tip:cyl(1.1, 0.16, { i * 0.4, 0.35, 0.3 }, { 0, 0, -i * 50 }, "osso")
		tip:cyl(1.0, 0.14, { i * 0.4, 0.3, 0.9 }, { -30, 0, -i * 50 }, "osso")
	end
end

local function ptero(k)
	local K = wrap(k, 1)
	local c = 1
	K:box({ 0.9, 0.9, 2.0 }, { 0, 3.2, 0 }, { -15, 0, 0 }, c)
	local H = headJoint(K, { 0, 3.9, -1.0 })
	H:box({ 0.6, 0.6, 0.8 }, { 0, 0.1, -0.2 }, nil, c)
	H:box({ 0.3, 0.3, 1.8 }, { 0, -0.05, -1.35 }, nil, 3)
	H:wedge({ 0.12, 0.6, 1.4 }, { 0, 0.55, 0.6 }, nil, 2)
	for i = -1, 1, 2 do
		H:box({ 0.08, 0.12, 0.16 }, { i * 0.31, 0.2, -0.3 }, nil, "nero")
	end
	for i = -1, 1, 2 do
		local nm = "WingL"
		if i > 0 then
			nm = "WingR"
		end
		local j = K:joint(nm, { i * 0.4, 3.5, -0.4 }, { 0, -i * 10, 0 })
		local f = j:at({ 0, 0, 0 }, { 0, 0, i * 15 })
		f:box({ 4.2, 0.16, 0.16 }, { i * 2.1, 0, 0 }, nil, c)
		local corner = "tl"
		if i < 0 then
			corner = "tr"
		end
		tri(f, i * 2.1, -0.6, 0.05, 4.2, 1.2, 0.06, corner, 2)
		tri(f, i * 1.0, -0.9, 0.04, 2.0, 1.8, 0.06, "t" .. (i > 0 and "r" or "l"), 2)
		f:wedge({ 0.08, 0.25, 0.25 }, { i * 1.5, 0.15, -0.1 }, nil, "osso")
	end
	for i = -1, 1, 2 do
		local nm = "LegL"
		if i > 0 then
			nm = "LegR"
		end
		local l = K:joint(nm, { i * 0.3, 2.8, 0.6 })
		l:box({ 0.2, 2.7, 0.2 }, { 0, -1.35, 0 }, nil, c)
		l:box({ 0.35, 0.12, 0.5 }, { 0, -2.75, -0.1 }, nil, "osso")
	end
	local t = K:joint("Tail", { 0, 3.0, 1.0 })
	t:box({ 0.12, 0.12, 1.0 }, { 0, -0.15, 0.5 }, { 15, 0, 0 }, c)
end

local function ankylo(k)
	local K = wrap(k, 1)
	local by = quadDino(K, { c = 1, c2 = 2, hY = 1.3, bwid = 3.0, bh = 1.6, blen = 4.6, lw = 0.85 })
	K:box({ 3.2, 0.4, 4.3 }, { 0, by + 0.9, 0 }, nil, 3)
	for x = -1, 1 do
		for z = -1, 1 do
			K:cyl(0.3, 0.45, { x * 0.95, by + 1.2, z * 1.3 }, nil, 3)
		end
	end
	for sd = -1, 1, 2 do
		for z = -1, 1 do
			K:wedge({ 0.6, 0.25, 0.5 }, { sd * 1.75, by + 0.6, z * 1.3 }, { 0, -sd * 90, 0 }, "osso")
		end
	end
	local H = headJoint(K, { 0, by + 0.1, -2.4 })
	H:box({ 1.3, 0.9, 1.2 }, { 0, 0, -0.5 }, nil, 1)
	H:box({ 1.4, 0.3, 1.0 }, { 0, 0.5, -0.45 }, nil, 3)
	for i = -1, 1, 2 do
		H:box({ 0.08, 0.14, 0.18 }, { i * 0.66, 0.1, -0.6 }, nil, "nero")
		H:wedge({ 0.15, 0.35, 0.35 }, { i * 0.7, 0.55, 0 }, nil, "osso")
	end
	local tip = dinoTail(K, { 0, by + 0.1, 2.2 }, 3, 1.0, 0.8, 1.4, 3, 1)
	tip:box({ 1.1, 0.7, 0.9 }, { 0, 0, 0.3 }, nil, 3)
	tip:ball(0.8, { -0.45, 0, 0.3 }, 3)
	tip:ball(0.8, { 0.45, 0, 0.3 }, 3)
end

local function mammoth(k)
	local K = wrap(k, 1)
	local fur, mat = 1, "Fabric"
	local by = quadDino(K, { c = fur, mat = mat, hY = 2.6, bwid = 3.0, bh = 3.0, blen = 4.4, lw = 1.1, foot = "grigio_scuro" })
	K:box({ 3.1, 1.0, 1.6 }, { 0, by + 1.4, -1.2 }, nil, fur, mat)
	local H = headJoint(K, { 0, by + 0.8, -2.4 })
	H:box({ 1.9, 2.0, 1.4 }, { 0, 0, -0.5 }, nil, fur, mat)
	H:ball(1.5, { 0, 0.95, -0.35 }, fur, mat)
	for i = -1, 1, 2 do
		H:box({ 0.15, 1.2, 1.0 }, { i * 1.05, 0.05, -0.05 }, nil, fur, mat)
		H:box({ 0.08, 0.15, 0.2 }, { i * 0.96, 0.35, -0.95 }, nil, "nero")
		local f = H:at({ i * 0.55, -0.6, -1.15 }, { 0, 0, 0 })
		path(f, { { 0, 0, 0 }, { i * 0.3, -1.1, -0.5 }, { i * 0.45, -1.6, -1.4 }, { i * 0.2, -1.3, -2.2 } }, 0.32, 0.18, "osso")
	end
	path(H, { { 0, -0.3, -1.25 }, { 0, -1.3, -1.45 }, { 0, -2.2, -1.35 }, { 0, -2.75, -0.95 } }, 0.6, 0.35, fur, mat)
	dinoTail(K, { 0, by + 0.6, 2.2 }, 2, 0.4, 0.4, 0.8, 30, fur, mat)
end

local function sabertooth(k)
	local K = wrap(k, 1)
	local c = "pelo_arancio"
	local by = quadDino(K, { c = c, c2 = "pelo_chiaro", hY = 1.9, frontH = 2.1, bwid = 1.6, bh = 1.5, blen = 3.6, lw = 0.6 })
	local H = headJoint(K, { 0, by + 0.6, -2.1 })
	H:box({ 1.1, 1.0, 1.1 }, { 0, 0, -0.3 }, nil, c)
	H:box({ 0.8, 0.5, 0.55 }, { 0, -0.2, -1.05 }, nil, "pelo_chiaro")
	H:box({ 0.25, 0.15, 0.1 }, { 0, 0.05, -1.35 }, nil, "nero")
	for i = -1, 1, 2 do
		H:box({ 0.28, 0.12, 0.08 }, { i * 0.28, 0.2, -0.86 }, nil, "giallo", "Neon")
		H:wedge({ 0.12, 0.85, 0.15 }, { i * 0.22, -0.75, -1.2 }, { 180, 0, 0 }, "bianco")
		H:box({ 0.3, 0.3, 0.12 }, { i * 0.4, 0.55, -0.1 }, { 0, 0, 45 }, c)
	end
	local J = H:joint("Jaw", { 0, -0.4, -0.5 })
	J:box({ 0.7, 0.25, 0.7 }, { 0, -0.1, -0.35 }, nil, "pelo_chiaro")
	for i = 0, 2 do
		K:box({ 0.08, 0.6, 1.6 }, { 0, by + 0.5, -1.0 + i * 0.9 }, nil, "marrone_scuro")
	end
	dinoTail(K, { 0, by + 0.4, 1.8 }, 2, 0.35, 0.35, 0.8, 25, c)
end

local function pachy(k)
	theropod(k, { s = 0.72, c = 1, c2 = 2, bw = 0.85, head = 0.95, snout = 0.45, arm = 0.7, legW = 0.85, hY = 3.4, dome = 2, tailN = 4 })
end

-- plesiosauro: corpo largo e piatto, quattro pinne, collo lunghissimo, testa piccola
local function plesio(k)
	local K = wrap(k, 1)
	local by = 1.35
	K:box({ 2.6, 1.5, 4.2 }, { 0, by, 0 }, nil, 1)
	K:box({ 2.2, 0.35, 3.6 }, { 0, by - 0.8, 0 }, nil, 2)
	K:box({ 1.9, 0.45, 3.0 }, { 0, by + 0.9, 0.1 }, nil, 1)
	local fl = { { "LegFL", -1, -1.2, 2.6 }, { "LegFR", 1, -1.2, 2.6 }, { "LegBL", -1, 1.4, 2.0 }, { "LegBR", 1, 1.4, 2.0 } }
	for i = 1, 4 do
		local F = fl[i]
		local sd = F[2]
		local j = K:joint(F[1], { sd * 1.2, by - 0.3, F[3] })
		local f = j:at({ 0, 0, 0 }, { 0, -sd * 25, -sd * 22 })
		f:box({ F[4], 0.2, 0.85 }, { sd * F[4] / 2, 0, 0 }, nil, 1)
		f:box({ F[4] * 0.45, 0.16, 0.5 }, { sd * F[4] * 1.1, 0, 0.12 }, nil, 3)
	end
	local pts = { { 0, by + 0.3, -1.9 }, { 0, by + 1.3, -3.0 }, { 0, by + 2.7, -3.6 }, { 0, by + 4.0, -3.6 }, { 0, by + 5.0, -4.0 } }
	path(K, pts, 1.0, 0.5, 1)
	local H = headJoint(K, add(pts[5], { 0, 0.1, -0.25 }), { 10, 0, 0 })
	H:box({ 0.7, 0.6, 1.0 }, { 0, 0.05, -0.3 }, nil, 1)
	H:box({ 0.5, 0.32, 0.8 }, { 0, -0.05, -1.1 }, nil, 1)
	H:box({ 0.46, 0.06, 0.75 }, { 0, -0.24, -1.05 }, nil, "bianco")
	for i = -1, 1, 2 do
		H:box({ 0.08, 0.14, 0.18 }, { i * 0.36, 0.2, -0.45 }, nil, "nero")
	end
	dinoTail(K, { 0, by, 2.0 }, 3, 1.3, 0.9, 1.2, 6, 1)
	K:mark("Seat", { 0, by + 1.15, 0.3 })
end

function R.dino(k, p)
	local v = p.v
	if v == "pachy" then
		pachy(k)
	elseif v == "plesio" then
		plesio(k)
	elseif v == "raptor" then
		raptor(k)
	elseif v == "brachio" then
		brachio(k)
	elseif v == "triceratops" then
		triceratops(k)
	elseif v == "stego" then
		stego(k)
	elseif v == "ptero" then
		ptero(k)
	elseif v == "ankylo" then
		ankylo(k)
	elseif v == "spino" then
		spino(k)
	elseif v == "parasaur" then
		parasaur(k)
	elseif v == "mammoth" then
		mammoth(k)
	elseif v == "sabertooth" then
		sabertooth(k)
	else
		trex(k)
	end
end

--=====================================================================================
-- BLOB (forme morbide, Glass un po' trasparente, occhi)
--=====================================================================================
local function cuteEyes(K, x, y, z, size, shine)
	size = size or 1
	for i = -1, 1, 2 do
		K:box({ 0.2 * size, 0.32 * size, 0.08 }, { i * x, y, z }, nil, "nero")
		if shine ~= false then
			K:box({ 0.08 * size, 0.08 * size, 0.04 }, { i * x - 0.04 * size, y + 0.08 * size, z - 0.05 }, nil, "bianco")
		end
	end
end

function R.blob(k, p)
	local v = p.v
	local K = wrap(k, 1)
	if v == "ghost" then
		local tr = 0.15
		K:ball(1.9, { 0, 1.95, 0 }, 1, nil, tr)
		K:cyl(1.0, 1.9, { 0, 1.2, 0 }, nil, 1, nil, tr)
		for a = 0, 5 do
			local ang = math.rad(a * 60)
			K:ball(0.6, { math.sin(ang) * 0.7, 0.62, math.cos(ang) * 0.7 }, 1, nil, tr)
		end
		for i = -1, 1, 2 do
			K:box({ 0.25, 0.4, 0.08 }, { i * 0.3, 2.05, -0.9 }, nil, "nero")
			K:ball(0.45, { i * 1.0, 1.4, -0.1 }, 1, nil, tr)
		end
		K:box({ 0.3, 0.3, 0.08 }, { 0, 1.6, -0.92 }, nil, "nero")
		K:light({ 0, 1.8, 0 }, 2, 8, 1)
	elseif v == "jelly" then
		K:cyl(0.08, 3.0, { 0, 0.04, 0 }, nil, "bianco")
		K:cyl(0.8, 2.4, { 0, 0.48, 0 }, nil, 1, "Glass")
		K:cyl(0.6, 2.0, { 0, 1.18, 0 }, nil, 1, "Glass")
		K:cyl(0.5, 1.5, { 0, 1.73, 0 }, nil, 1, "Glass")
		K:cyl(0.1, 1.55, { 0, 1.53, 0 }, nil, 2, "Glass")
		K:ball(0.45, { 0, 2.2, 0 }, "rosso")
		K:cyl(0.4, 0.05, { 0.05, 2.55, 0 }, { 0, 0, -20 }, "verde_scuro")
		cuteEyes(K, 0.3, 1.25, -1.02)
		K:box({ 0.35, 0.08, 0.06 }, { 0, 0.85, -1.22 }, nil, "nero")
	elseif v == "blob" then
		K:ball(2.2, { 0, 1.0, 0 }, 1)
		K:ball(1.4, { 0.8, 0.65, 0.3 }, 1)
		K:ball(1.3, { -0.85, 0.6, 0.2 }, 1)
		K:ball(1.1, { 0.3, 1.9, 0.2 }, 1)
		for i = -1, 1, 2 do
			K:cyl(0.6, 0.12, { i * 0.35, 2.25, -0.45 }, { -20, 0, i * 15 }, 1)
			K:ball(0.45, { i * 0.43, 2.6, -0.55 }, "bianco")
			K:ball(0.2, { i * 0.43, 2.62, -0.76 }, "nero")
		end
		K:box({ 0.9, 0.18, 0.1 }, { 0, 0.85, -1.05 }, nil, "nero")
		K:box({ 0.15, 0.15, 0.06 }, { 0.2, 0.75, -1.1 }, nil, "bianco")
	elseif v == "spirit" then
		local tr = 0.35
		K:ball(1.3, { 0, 2.9, 0 }, 1, "Neon", tr)
		K:cyl(0.7, 1.3, { 0, 2.1, 0 }, nil, 1, nil, tr)
		K:cyl(0.6, 0.95, { 0.1, 1.5, 0.1 }, nil, 1, nil, tr)
		K:cyl(0.5, 0.6, { 0.25, 1.0, 0.2 }, nil, 1, nil, tr)
		K:cyl(0.4, 0.3, { 0.35, 0.6, 0.25 }, nil, 1, nil, tr)
		for i = -1, 1, 2 do
			K:box({ 0.18, 0.28, 0.06 }, { i * 0.25, 3.0, -0.62 }, nil, "bianco", "Neon")
			K:cyl(0.9, 0.22, { i * 0.75, 2.2, -0.1 }, { 0, 0, i * 50 }, 1, nil, tr)
		end
		K:ball(0.6, { 0, 2.9, 0 }, "bianco", "Neon")
		K:light({ 0, 2.6, 0 }, 1, 12, 2)
		K:sparkles({ 0, 2.5, 0 }, 2)
	elseif v == "wisp" then
		K:ball(0.9, { 0, 1.6, 0 }, 1, "Glass")
		K:ball(0.5, { 0, 1.6, 0 }, "bianco", "Neon")
		K:ball(0.55, { 0, 2.1, 0.05 }, 1, "Neon", 0.4)
		K:ball(0.3, { 0.05, 2.45, 0.08 }, 1, "Neon", 0.5)
		K:cyl(0.4, 0.3, { 0.1, 1.0, 0.1 }, { 0, 0, 15 }, 1, nil, 0.5)
		K:cyl(0.3, 0.15, { 0.2, 0.7, 0.15 }, { 0, 0, 25 }, 1, nil, 0.6)
		for i = -1, 1, 2 do
			K:box({ 0.1, 0.16, 0.04 }, { i * 0.13, 1.65, -0.46 }, nil, "nero")
		end
		K:fire({ 0, 2.0, 0 }, 2, 1)
		K:light({ 0, 1.6, 0 }, 1, 12, 2)
	elseif v == "cloud_creature" then
		local pos = { { 0, 1.9, 0, 1.6 }, { -0.9, 1.6, 0.1, 1.2 }, { 0.9, 1.6, 0.1, 1.2 }, { -0.5, 2.4, 0.2, 1.1 }, { 0.55, 2.35, 0.15, 1.15 }, { 0, 1.5, 0.3, 1.3 } }
		for i = 1, #pos do
			K:ball(pos[i][4], { pos[i][1], pos[i][2], pos[i][3] }, "bianco")
		end
		cuteEyes(K, 0.3, 2.0, -0.8)
		for i = -1, 1, 2 do
			K:box({ 0.25, 0.12, 0.04 }, { i * 0.55, 1.75, -0.74 }, nil, "rosa")
		end
		K:box({ 0.3, 0.07, 0.04 }, { 0, 1.7, -0.82 }, nil, "nero")
		for i = -1, 1 do
			K:ball(0.18, { i * 0.5, 0.7 - math.abs(i) * 0.15, 0 }, "azzurro", "Glass")
		end
	elseif v == "bubble_creature" then
		K:ball(2.4, { 0, 1.5, 0 }, 1, "Glass", 0.55)
		K:ball(0.4, { -0.5, 2.2, -0.85 }, "bianco", "Neon", 0.2)
		K:ball(1.0, { 0, 1.2, 0 }, 2)
		for i = -1, 1, 2 do
			K:box({ 0.12, 0.2, 0.06 }, { i * 0.17, 1.3, -0.5 }, nil, "nero")
		end
		K:box({ 0.2, 0.05, 0.04 }, { 0, 1.08, -0.5 }, nil, "nero")
		K:ball(0.5, { 1.3, 2.4, 0.2 }, 1, "Glass", 0.5)
		K:ball(0.35, { -1.25, 0.8, 0.1 }, 1, "Glass", 0.5)
		K:ball(0.25, { 1.0, 0.5, -0.3 }, 1, "Glass", 0.5)
	elseif v == "pudding" then
		K:cyl(0.08, 3.0, { 0, 0.04, 0 }, nil, "bianco")
		K:cyl(1.0, 2.3, { 0, 0.58, 0 }, nil, "crema_gelato")
		K:cyl(0.6, 2.0, { 0, 1.35, 0 }, nil, "crema_gelato")
		K:cyl(0.25, 2.05, { 0, 1.75, 0 }, nil, "caramello")
		for a = 0, 4 do
			local ang = math.rad(a * 72 + 20)
			K:box({ 0.2, 0.5, 0.12 }, { math.sin(ang) * 1.0, 1.45, math.cos(ang) * 1.0 }, { 0, a * 72 + 20, 0 }, "caramello")
		end
		K:ball(0.4, { 0, 2.0, 0 }, "fragola")
		cuteEyes(K, 0.32, 1.2, -1.05)
		K:box({ 0.3, 0.08, 0.05 }, { 0, 0.85, -1.17 }, nil, "nero")
	elseif v == "goo" then
		K:cyl(0.3, 3.4, { 0, 0.15, 0 }, nil, 1, "Glass")
		K:ball(1.8, { 0, 0.6, 0.1 }, 1, "Glass")
		K:ball(1.0, { 0.9, 0.35, -0.6 }, 1, "Glass")
		K:ball(0.8, { -1.0, 0.3, 0.5 }, 1, "Glass")
		for i = -1, 1, 2 do
			K:cyl(1.1, 0.14, { i * 0.35, 1.6, -0.3 }, { -15, 0, i * 12 }, 1)
			K:ball(0.45, { i * 0.47, 2.15, -0.45 }, "bianco")
			K:ball(0.2, { i * 0.47, 2.17, -0.66 }, "nero")
		end
		K:box({ 0.7, 0.14, 0.08 }, { 0, 0.75, -0.82 }, nil, "nero")
		K:ball(0.2, { 1.4, 0.1, -1.0 }, 1, "Glass")
		K:ball(0.15, { -1.5, 0.08, -0.6 }, 1, "Glass")
	else -- slime
		K:cyl(0.5, 2.6, { 0, 0.25, 0 }, nil, 1, "Glass")
		K:ball(2.5, { 0, 1.05, 0 }, 1, "Glass")
		K:ball(1.3, { 0.15, 0.95, 0.15 }, 2, "Glass")
		cuteEyes(K, 0.35, 1.45, -1.18)
		K:box({ 0.4, 0.08, 0.06 }, { 0, 1.05, -1.25 }, nil, "nero")
		for i = -1, 1, 2 do
			K:ball(0.4, { i * 1.2, 0.18, -0.5 }, 1, "Glass")
		end
	end
	K:mark("Head", { 0, 1.5, 0 })
end

--=====================================================================================
-- GOLEM
--=====================================================================================
local GOLEM = {
	stone = { c = "pietra", c2 = "pietra_scura", mat = "Slate", eye = "ciano" },
	lava = { c = "pietra_scura", c2 = "nero", mat = "Basalt", eye = "fiamma", crack = "lava" },
	ice = { c = "ghiaccio", c2 = "celeste", mat = "Glass", eye = "ciano" },
	wood = { c = "corteccia", c2 = "legno_scuro", mat = "Wood", eye = "lime" },
	crystal = { c = "pietra_scura", c2 = "grigio_scuro", mat = "Slate", eye = "magia" },
	mud = { c = "terra", c2 = "marrone_scuro", mat = "Ground", eye = "giallo" },
	gold = { c = "oro", c2 = "bronzo", mat = "Metal", eye = "rosso" },
	trash = { c = "grigio", c2 = "grigio_scuro", mat = "DiamondPlate", eye = "neon_verde" },
	sand = { c = "sabbia", c2 = "ocra", mat = "Sand", eye = "turchese" },
}

function R.golem(k, p)
	local v = p.v
	local g = GOLEM[v]
	if not g then
		v = "stone"
		g = GOLEM.stone
	end
	local c, c2, m = g.c, g.c2, g.mat
	local B = body(k, { sc = 1.8, bw = 1.3, tor = 1.3, deep = 1.1, hs = 0.75, arm = 1.5, armW = 1.0, leg = 0.85, legW = 1.05, neckY = -0.25,
		skin = c, smat = m, shirt = c, mat = m, sleeve = "none", armLC = c, armRC = c, glove = c2, pants = c, pmat = m, shoes = c2, shoeMat = m, shoeH = 0.4, eyes = false })
	local H, K = B.hk, B.k
	for i = -1, 1, 2 do
		H:box({ 0.24, 0.14, 0.06 }, { i * 0.22, B.hcy + 0.05, B.hf - 0.02 }, nil, g.eye, "Neon")
	end
	H:box({ B.hw + 0.06, 0.2, 0.24 }, { 0, B.hcy + 0.25, B.hf - 0.04 }, nil, c2, m)
	H:light({ 0, B.hcy, -0.8 }, g.eye, 8, 1)
	-- pugni grossi e spalle
	local arms = { B.aL, B.aR }
	for i = 1, 2 do
		arms[i]:box({ B.aw + 0.35, 0.8, B.ad + 0.35 }, { 0, -B.al + 0.35, 0 }, nil, c2, m)
	end
	if v == "stone" then
		for i = 1, 2 do
			arms[i]:box({ B.aw + 0.3, 0.6, B.ad + 0.3 }, { 0, -0.1, 0 }, { 0, 15, 0 }, c2, m)
			arms[i]:box({ 0.6, 0.15, 0.6 }, { 0, 0.25, 0 }, nil, "foglia", "Grass")
		end
		K:box({ 1.0, 0.18, 1.2 }, { -0.6, B.sy + 0.03, 0.1 }, nil, "foglia", "Grass")
		K:box({ 0.5, 0.5, 0.05 }, { 0, B.hipY + 1.2, -B.td / 2 - 0.02 }, { 0, 0, 45 }, "ciano", "Neon")
		K:box({ 0.8, 0.6, 0.1 }, { 0.8, B.hipY + 0.5, -B.td / 2 - 0.03 }, { 0, 0, 20 }, c2, m)
	elseif v == "lava" then
		local cr = g.crack
		K:box({ 0.12, 1.6, 0.06 }, { -0.3, B.hipY + 1.0, -B.td / 2 - 0.02 }, { 0, 0, 25 }, cr, "Neon")
		K:box({ 0.12, 1.2, 0.06 }, { 0.5, B.hipY + 0.8, -B.td / 2 - 0.02 }, { 0, 0, -30 }, cr, "Neon")
		K:box({ 1.2, 0.12, 0.06 }, { 0.2, B.hipY + 1.5, -B.td / 2 - 0.02 }, { 0, 0, -10 }, cr, "Neon")
		for i = 1, 2 do
			arms[i]:box({ 0.12, 1.4, 0.06 }, { 0, -1.0, -B.ad / 2 - 0.02 }, { 0, 0, 20 }, cr, "Neon")
		end
		B.lL:box({ 0.1, 0.9, 0.06 }, { 0, -0.6, -B.td * 0.46 - 0.02 }, { 0, 0, 15 }, cr, "Neon")
		B.lR:box({ 0.1, 0.9, 0.06 }, { 0, -0.6, -B.td * 0.46 - 0.02 }, { 0, 0, -15 }, cr, "Neon")
		H:box({ 0.5, 0.1, 0.05 }, { 0, B.hcy - 0.18, B.hf - 0.02 }, nil, cr, "Neon")
		K:fire({ -B.tw / 2 + 0.3, B.sy + 0.2, 0 }, 3, "lava")
		K:fire({ B.tw / 2 - 0.3, B.sy + 0.2, 0 }, 3, "lava")
		K:light({ 0, B.hipY + 1, -1.5 }, "lava", 14, 2)
	elseif v == "ice" then
		for i = -1, 1, 2 do
			K:box({ 0.9, 0.3, B.td + 0.1 }, { i * (B.tw / 2 - 0.4), B.sy + 0.1, 0 }, nil, "neve", "Snow")
			K:wedge({ 0.4, 1.3, 0.6 }, { i * 0.6, B.sy + 0.5, B.td / 2 - 0.1 }, { 0, 0, i * 15 }, "celeste", "Glass")
		end
		K:wedge({ 0.5, 1.6, 0.7 }, { 0, B.sy + 0.4, B.td / 2 + 0.1 }, nil, "celeste", "Glass")
		for i = 1, 2 do
			arms[i]:wedge({ 0.3, 0.9, 0.5 }, { 0, 0.3, 0 }, nil, "celeste", "Glass")
		end
		K:ball(1.0, { 0, B.hipY + 1.0, 0 }, "bianco", "Neon")
		K:smoke({ 0, B.sy, 0 }, 2, "bianco")
	elseif v == "wood" then
		for i = -1, 1, 2 do
			local f = K:at({ i * (B.tw / 2 - 0.3), B.sy, 0.1 }, { 0, 0, -i * 25 })
			f:cyl(1.6, 0.3, { 0, 0.8, 0 }, nil, "corteccia", "Wood")
			f:ball(1.2, { 0, 1.7, 0 }, "foglia", "Grass")
			f:cyl(0.8, 0.18, { i * 0.3, 1.0, 0 }, { 0, 0, -i * 40 }, "corteccia", "Wood")
		end
		H:ball(0.9, { 0.15, B.ht + 0.3, 0.1 }, "foglia", "Grass")
		K:box({ 0.08, 1.8, 0.06 }, { -0.35, B.hipY + 1.0, -B.td / 2 - 0.02 }, nil, "legno_scuro")
		K:box({ 0.08, 1.6, 0.06 }, { 0.4, B.hipY + 0.9, -B.td / 2 - 0.02 }, nil, "legno_scuro")
		K:box({ 0.7, 0.4, 0.1 }, { 0.6, B.hipY + 1.6, -B.td / 2 - 0.03 }, nil, "foglia", "Grass")
	elseif v == "crystal" then
		local cc = { "magia", "lilla", "viola" }
		local pos = { { -0.9, 0.2, 0.5, -25, 1.8 }, { -0.4, 0.3, 0.3, -8, 2.4 }, { 0.3, 0.25, 0.4, 10, 2.0 }, { 0.9, 0.2, 0.5, 28, 1.6 } }
		for i = 1, #pos do
			local q = pos[i]
			K:box({ 0.45, q[5], 0.45 }, { q[1], B.sy + q[5] * 0.35, q[3] }, { 0, 45, q[4] }, cc[(i % 3) + 1], "Neon", 0.15)
		end
		for i = 1, 2 do
			arms[i]:box({ 0.35, 1.1, 0.35 }, { 0, 0.3, 0 }, { 0, 45, 15 }, "lilla", "Glass")
		end
		K:box({ 0.6, 0.6, 0.3 }, { 0, B.hipY + 1.2, -B.td / 2 - 0.05 }, { 0, 0, 45 }, "magia", "Neon")
		K:light({ 0, B.sy + 1, 0 }, "magia", 14, 2)
	elseif v == "mud" then
		for i = -1, 1, 2 do
			K:ball(1.3, { i * (B.tw / 2 - 0.4), B.sy - 0.1, 0 }, c, m)
			K:box({ 0.25, 0.7, 0.2 }, { i * 0.6, B.hipY + 0.1, -B.td / 2 - 0.05 }, nil, c, m)
		end
		K:ball(1.8, { 0, B.hipY + 0.6, -0.4 }, c, m)
		K:cyl(0.12, 3.6, { 0, 0.06, 0 }, nil, c2, m)
		H:wedge({ 0.4, 0.4, 0.4 }, { 0.2, B.ht + 0.15, 0 }, nil, "erba", "Grass")
		H:box({ 0.5, 0.15, 0.05 }, { 0, B.hcy - 0.2, B.hf - 0.02 }, nil, "nero")
	elseif v == "gold" then
		band(B, "bronzo", B.hipY + 0.2, 0.25, "Metal")
		band(B, "bronzo", B.sy - 0.3, 0.2, "Metal")
		K:ball(0.55, { 0, B.hipY + 1.2, -B.td / 2 - 0.1 }, "rosso", "Glass")
		for i = 1, 2 do
			arms[i]:ball(0.35, { 0, -B.al + 0.35, -B.ad / 2 - 0.2 }, "azzurro", "Glass")
			arms[i]:box({ B.aw + 0.3, 0.5, B.ad + 0.3 }, { 0, -0.1, 0 }, nil, c2, m)
		end
		crown(B, "oro", 0.3, "verde")
		K:sparkles({ 0, B.sy, 0 }, "oro")
	elseif v == "sand" then
		-- golem che si sgretola: rivoli di sabbia che colano, pezzi che si staccano, mucchi ai piedi
		for i = 1, 2 do
			arms[i]:cyl(0.9, 0.16, { 0, -B.al - 0.45, 0.05 }, nil, c, m, 0.25)
			arms[i]:cyl(0.6, 0.1, { 0.15, -B.al - 0.3, -0.15 }, nil, c2, m, 0.3)
		end
		K:cyl(0.3, 4.2, { 0, 0.15, 0 }, nil, c, m)
		K:ball(1.4, { 1.1, 0.05, -0.6 }, c, m)
		K:ball(1.1, { -1.2, 0.05, -0.3 }, c, m)
		K:ball(0.9, { 0.2, 0.0, -1.3 }, c2, m)
		-- rivolo dal fianco e buchi sgretolati nel busto
		K:cyl(B.hipY + 0.4, 0.14, { B.tw / 2 - 0.15, (B.hipY + 0.4) / 2, -B.td / 2 + 0.1 }, nil, c, m, 0.3)
		K:box({ 0.5, 0.45, 0.08 }, { -0.45, B.hipY + 1.35, -B.td / 2 - 0.01 }, { 0, 0, 20 }, c2, m)
		K:box({ 0.35, 0.3, 0.08 }, { 0.5, B.hipY + 0.55, -B.td / 2 - 0.01 }, { 0, 0, -15 }, c2, m)
		-- increspature come le dune
		for i = 0, 2 do
			K:box({ B.tw * 0.8, 0.08, 0.06 }, { 0.1, B.hipY + 0.9 + i * 0.3, -B.td / 2 - 0.03 }, { 0, 0, 8 - i * 6 }, c2, m)
		end
		-- pezzi che cadono a mezz'aria
		K:box({ 0.4, 0.35, 0.4 }, { B.tw / 2 + 0.35, B.sy - 0.6, -0.3 }, { 25, 40, 15 }, c, m)
		K:box({ 0.28, 0.25, 0.28 }, { B.tw / 2 + 0.55, B.hipY + 0.4, -0.1 }, { 10, 20, 35 }, c, m)
		K:box({ 0.3, 0.3, 0.3 }, { -B.tw / 2 - 0.5, B.hipY + 0.9, 0.2 }, { 40, 10, 20 }, c2, m)
		H:wedge({ 0.7, 0.35, 0.6 }, { -0.15, B.ht + 0.12, 0.05 }, nil, c, m)
		H:box({ 0.5, 0.1, 0.05 }, { 0, B.hcy - 0.2, B.hf - 0.02 }, nil, "marrone_scuro")
		K:smoke({ 0, 0.3, 0 }, 2, "sabbia")
	else -- trash
		B.aL:cyl(0.5, 1.6, { 0, -0.2, 0 }, { 0, 0, 90 }, "gomma")
		K:cyl(0.9, 0.55, { 0.75, B.sy + 0.4, 0 }, nil, "rosso", "Metal")
		K:cyl(0.15, 0.56, { 0.75, B.sy + 0.88, 0 }, nil, "argento", "Metal")
		K:box({ 0.9, 0.8, 0.7 }, { -0.4, B.hipY + 1.1, -B.td / 2 - 0.2 }, { 0, 0, 12 }, "cartone")
		K:cyl(0.9, 0.35, { 0.6, B.hipY + 0.5, -B.td / 2 - 0.2 }, { 0, 0, -30 }, "verde", "Glass")
		K:box({ 0.5, 0.15, 0.5 }, { -0.7, B.sy + 0.05, 0.2 }, { 0, 30, 0 }, "giallo")
		H:cyl(0.12, B.hw * 1.7, { 0, B.ht + 0.08, 0 }, nil, "grigio_scuro", "Metal")
		H:cyl(0.2, 0.25, { 0, B.ht + 0.24, 0 }, nil, "grigio_scuro", "Metal")
		B.aR:box({ 0.15, 0.9, 0.5 }, { B.aw / 2 + 0.1, -1.0, 0 }, { 0, 0, 10 }, "giallo")
		B.lL:cyl(0.6, 0.45, { 0, -0.7, -B.td * 0.46 - 0.15 }, nil, "argento", "Metal")
		K:box({ 0.4, 0.4, 0.06 }, { 0.5, B.hipY + 1.6, -B.td / 2 - 0.04 }, { 0, 0, 30 }, "blu")
	end
end

--=====================================================================================
-- MONSTER
--=====================================================================================
local function eyeball(K, pos, d, iris, veins)
	K:ball(d, pos, "bianco")
	K:ball(d * 0.45, add(pos, { 0, 0, -d * 0.36 }), iris)
	K:ball(d * 0.22, add(pos, { 0, 0, -d * 0.45 }), "nero")
	if veins then
		local r = d / 2
		for i = 0, veins - 1 do
			local f = K:at(pos, { 0, 0, i * 360 / veins + 20 }):at({ 0, 0, 0 }, { 42, 0, 0 })
			f:box({ 0.06 * d, 0.32 * d, 0.06 * d }, { 0, 0, -r + 0.02 }, nil, "rosso")
		end
	end
end

function R.monster(k, p)
	local v = p.v
	local K = wrap(k, 1)
	if v == "tentacle" then
		K:ball(2.6, { 0, 1.5, 0 }, 1)
		eyeball(K, { -0.45, 2.0, -1.0 }, 0.7, "giallo")
		eyeball(K, { 0.45, 2.1, -1.0 }, 0.6, "giallo")
		K:box({ 0.9, 0.15, 0.1 }, { 0, 1.3, -1.25 }, nil, "nero")
		for a = 0, 4 do
			local ang = math.rad(a * 72 + 36)
			local sx, sz = math.sin(ang), math.cos(ang)
			local base = { sx * 1.0, 0.6, sz * 1.0 }
			local sw = 0.6
			if a % 2 == 0 then
				sw = -0.6
			end
			local pts = { base, { sx * 1.9, 0.35, sz * 1.9 }, { sx * 2.5 + sz * sw, 1.5, sz * 2.5 - sx * sw }, { sx * 2.2 - sz * sw, 2.9, sz * 2.2 + sx * sw } }
			path(K, pts, 0.55, 0.22, 2)
		end
		K:mark("Head", { 0, 2.0, 0 })
	elseif v == "plant_monster" then
		for a = 0, 4 do
			local f = K:at({ 0, 0.15, 0 }, { 0, a * 72, 0 })
			f:box({ 0.7, 0.1, 2.0 }, { 0, 0.15, -1.0 }, { -15, 0, 0 }, "foglia", "Grass")
		end
		path(K, { { 0, 0.2, 0 }, { 0.3, 1.4, 0.2 }, { -0.1, 2.6, 0.1 }, { 0, 3.4, -0.2 } }, 0.45, 0.35, "verde_scuro")
		for i = -1, 1, 2 do
			local nm = "ArmL"
			if i > 0 then
				nm = "ArmR"
			end
			local a = K:joint(nm, { i * 0.2, 1.8, 0.1 })
			path(a, { { 0, 0, 0 }, { i * 0.8, 0.3, 0 }, { i * 1.4, -0.2, -0.2 } }, 0.18, 0.14, "verde_scuro")
			a:box({ 0.5, 0.08, 0.8 }, { i * 1.55, -0.25, -0.45 }, { 0, i * 20, 0 }, "foglia", "Grass")
		end
		local H = K:joint("Head", { 0, 3.5, -0.2 })
		H:box({ 1.8, 0.7, 1.8 }, { 0, 0.55, -0.6 }, { -15, 0, 0 }, 1)
		H:box({ 1.6, 0.1, 1.6 }, { 0, 0.15, -0.65 }, { -15, 0, 0 }, "rosso_scuro")
		for x = -2, 2 do
			H:wedge({ 0.18, 0.3, 0.12 }, { x * 0.33, -0.05, -1.4 }, { 180, 0, 0 }, "bianco")
		end
		for i = -1, 1, 2 do
			H:ball(0.3, { i * 0.4, 1.0, -1.1 }, "giallo", "Neon")
		end
		local J = H:joint("Jaw", { 0, 0, 0.1 })
		J:box({ 1.8, 0.5, 1.8 }, { 0, -0.35, -0.7 }, { 10, 0, 0 }, 1)
		J:box({ 1.6, 0.1, 1.6 }, { 0, -0.05, -0.75 }, { 10, 0, 0 }, "rosso_scuro")
		for x = -2, 2 do
			J:wedge({ 0.18, 0.3, 0.12 }, { x * 0.33, 0.1, -1.55 }, nil, "bianco")
		end
		H:mark("Head", { 0, 0.3, -0.6 })
	elseif v == "mimic_box" then
		local wood, band2 = "legno", "oro"
		K:box({ 2.6, 1.4, 1.7 }, { 0, 0.9, 0 }, nil, wood, "Wood")
		for i = -1, 1, 2 do
			K:box({ 0.2, 1.42, 1.72 }, { i * 0.9, 0.9, 0 }, nil, band2, "Metal")
			local nm = "LegFL"
			if i > 0 then
				nm = "LegFR"
			end
			local l = K:joint(nm, { i * 1.0, 0.25, -0.5 })
			l:box({ 0.3, 0.3, 0.4 }, { 0, -0.1, -0.15 }, nil, "rosso_scuro")
			nm = "LegBL"
			if i > 0 then
				nm = "LegBR"
			end
			l = K:joint(nm, { i * 1.0, 0.25, 0.5 })
			l:box({ 0.3, 0.3, 0.4 }, { 0, -0.1, 0.1 }, nil, "rosso_scuro")
		end
		K:box({ 2.4, 0.15, 1.5 }, { 0, 1.55, 0 }, nil, "nero")
		for x = -4, 4 do
			K:wedge({ 0.2, 0.3, 0.12 }, { x * 0.27, 1.75, -0.78 }, nil, "bianco")
		end
		K:box({ 0.6, 0.15, 1.2 }, { 0, 1.62, -0.6 }, { -20, 0, 0 }, "rosa")
		local J = K:joint("Jaw", { 0, 1.6, 0.85 }, { -50, 0, 0 })
		J:box({ 2.6, 0.7, 1.7 }, { 0, 0.35, -0.85 }, nil, wood, "Wood")
		J:box({ 2.62, 0.72, 0.2 }, { 0, 0.35, -0.85 }, nil, band2, "Metal")
		J:box({ 2.4, 0.1, 1.5 }, { 0, 0.0, -0.85 }, nil, "nero")
		for x = -4, 4 do
			J:wedge({ 0.2, 0.3, 0.12 }, { x * 0.27, -0.12, -1.6 }, { 180, 0, 0 }, "bianco")
		end
		for i = -1, 1, 2 do
			J:ball(0.3, { i * 0.5, -0.1, -1.0 }, "giallo", "Neon")
		end
		K:box({ 0.3, 0.4, 0.1 }, { 0, 1.2, -0.88 }, nil, band2, "Metal")
		K:ball(0.3, { 0.8, 1.7, -0.3 }, "oro", "Metal")
		K:mark("Head", { 0, 1.6, -0.5 })
	elseif v == "blob_eye" then
		K:cyl(0.4, 2.8, { 0, 0.2, 0 }, nil, 1, "Glass")
		K:ball(2.6, { 0, 1.2, 0 }, 1, "Glass")
		eyeball(K, { 0, 1.5, -0.9 }, 1.3, 2, 6)
		K:box({ 0.7, 0.12, 0.08 }, { 0, 0.65, -1.15 }, nil, "nero")
		K:mark("Head", { 0, 1.5, 0 })
	elseif v == "hand_monster" then
		local sk = 1
		K:box({ 2.0, 0.6, 2.0 }, { 0, 1.7, 0.2 }, nil, sk)
		K:box({ 1.4, 0.55, 1.0 }, { 0, 1.6, 1.6 }, nil, sk)
		eyeball(K, { 0, 2.1, 0.2 }, 0.8, "rosso", 4)
		local fx = { -0.75, -0.25, 0.25, 0.75 }
		local names = { "LegFL", "LegBL", "LegBR", "LegFR" }
		for i = 1, 4 do
			local j = K:joint(names[i], { fx[i], 1.7, -0.7 })
			path(j, { { 0, 0, 0 }, { 0, 0.4, -0.7 }, { 0, -0.4, -1.3 }, { 0, -1.55, -1.5 } }, 0.42, 0.34, sk)
			j:box({ 0.3, 0.12, 0.25 }, { 0, -1.5, -1.66 }, nil, "osso")
		end
		local t = K:joint("ArmR", { 1.0, 1.6, 0.6 })
		path(t, { { 0, 0, 0 }, { 0.8, 0.1, -0.3 }, { 1.2, -0.7, -0.6 }, { 1.3, -1.5, -0.5 } }, 0.45, 0.36, sk)
		K:mark("Head", { 0, 2.1, 0 })
	elseif v == "chomper" then
		K:box({ 0.3, 1.2, 0.3 }, { 1.4, 0.6, 1.2 }, nil, "legno")
		for i = 0, 3 do
			K:cyl(0.12, 0.4, { 1.25 - i * 0.3, 0.3 + i * 0.25, 1.05 - i * 0.28 }, { 90, i * 45, 0 }, "grigio_scuro", "Metal")
		end
		local H = K:joint("Head", { 0, 1.6, -0.2 })
		H:ball(3.0, { 0, 0, 0 }, "nero")
		for i = -1, 1, 2 do
			H:ball(0.7, { i * 0.5, 0.75, -1.15 }, "bianco")
			H:ball(0.25, { i * 0.5, 0.75, -1.5 }, "nero")
		end
		H:box({ 2.0, 0.6, 0.6 }, { 0, -0.35, -1.25 }, nil, "rosso_scuro")
		for x = -3, 3 do
			H:wedge({ 0.25, 0.35, 0.12 }, { x * 0.28, -0.15, -1.52 }, { 180, 0, 0 }, "bianco")
			H:wedge({ 0.25, 0.35, 0.12 }, { x * 0.28, -0.55, -1.5 }, nil, "bianco")
		end
		H:mark("Head", { 0, 0, 0 })
	elseif v == "shadow" then
		local B = body(k, { sc = 1.3, noLegs = true, lift = 0.3, bw = 0.85, arm = 1.45, armW = 0.7, skin = "ombra", shirt = "ombra", sleeve = "none", tr = 0.3, eyes = false })
		local H2 = B.hk
		for i = -1, 1, 2 do
			H2:box({ 0.25, 0.12, 0.05 }, { i * 0.22, B.hcy + 0.1, B.hf - 0.02 }, { 0, 0, -i * 12 }, "bianco", "Neon")
			H2:wedge({ 0.15, 0.55, 0.3 }, { i * 0.35, B.ht + 0.2, 0 }, nil, "ombra", nil, 0.2)
		end
		H2:box({ 0.6, 0.1, 0.05 }, { 0, B.hcy - 0.25, B.hf - 0.02 }, nil, "bianco", "Neon")
		B.k:box({ B.tw * 0.9, 1.0, B.td * 0.9 }, { 0, B.hipY - 0.5, 0 }, nil, "ombra", nil, 0.35)
		B.k:box({ B.tw * 0.6, 0.8, B.td * 0.6 }, { 0.1, B.hipY - 1.3, 0.1 }, { 0, 0, -8 }, "ombra", nil, 0.5)
		for i = 1, 2 do
			local a = B.aL
			if i == 2 then
				a = B.aR
			end
			for f = -1, 1 do
				a:box({ 0.08, 0.6, 0.08 }, { f * 0.2, -B.al - 0.25, -0.1 }, { 15, 0, f * 8 }, "nero")
			end
		end
		B.k:smoke({ 0, 0.3, 0 }, 3, "ombra")
	elseif v == "cthulhu" then
		local cs = "verde_scuro"
		local B = body(k, { sc = 1.3, bw = 1.3, skin = cs, shirt = cs, sleeve = "none", pants = cs, shoes = cs, shoeL = 0.3, shoeH = 0.3, hs = 1.25, hwide = 1.1, eyeC = "giallo", eyeMat = "Neon" })
		local H2 = B.hk
		H2:box({ B.hw + 0.1, 0.6, B.hd + 0.3 }, { 0, B.ht + 0.15, 0.1 }, nil, cs)
		for i = -2, 2 do
			local x = i * 0.22
			path(H2, { { x, B.hcy - 0.2, B.hf - 0.05 }, { x * 1.2, B.hcy - 0.8, B.hf - 0.2 }, { x * 1.3 + 0.1, B.hcy - 1.4, B.hf - 0.05 } }, 0.2, 0.12, "verde")
		end
		wings(B, "bat", "verde_scuro")
		for i = 1, 2 do
			local a = B.aL
			if i == 2 then
				a = B.aR
			end
			for f = -1, 1 do
				a:wedge({ 0.1, 0.3, 0.12 }, { f * 0.25, -B.al - 0.1, -0.3 }, { 180, 0, 0 }, "osso")
			end
		end
		B.k:box({ B.tw * 0.6, B.th * 0.6, 0.05 }, { 0, B.hipY + B.th * 0.5, -B.td / 2 - 0.02 }, nil, "verde")
	elseif v == "beholder" then
		K:ball(3.2, { 0, 2.6, 0 }, 1)
		eyeball(K, { 0, 3.0, -1.2 }, 1.2, 2, 5)
		K:box({ 1.8, 0.5, 0.4 }, { 0, 1.8, -1.35 }, nil, "rosso_scuro")
		for x = -2, 2 do
			K:wedge({ 0.28, 0.3, 0.12 }, { x * 0.33, 1.95, -1.55 }, { 180, 0, 0 }, "bianco")
			K:wedge({ 0.28, 0.3, 0.12 }, { x * 0.33, 1.65, -1.55 }, nil, "bianco")
		end
		for a = 0, 5 do
			local ang = math.rad(a * 60)
			local sx, sz = math.sin(ang), math.cos(ang)
			local b = { sx * 0.9, 3.9, sz * 0.9 + 0.2 }
			local tip = { sx * 1.6, 5.0 + (a % 2) * 0.4, sz * 1.5 + 0.2 }
			link(K, b, tip, 0.16, 1)
			K:ball(0.38, tip, "bianco")
			K:ball(0.18, add(tip, { 0, 0, -0.15 }), "nero")
		end
		K:mark("Head", { 0, 2.6, 0 })
	else -- eyeball
		eyeball(K, { 0, 2.8, 0 }, 2.6, 1, 8)
		local t = K:joint("Tail", { 0, 2.6, 1.2 })
		path(t, { { 0, 0, 0 }, { 0.2, -0.6, 0.8 }, { -0.2, -1.3, 1.3 }, { 0.1, -1.9, 1.5 } }, 0.5, 0.25, "carne")
		K:mark("Head", { 0, 2.8, 0 })
	end
end

return R
