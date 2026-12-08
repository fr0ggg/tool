--[[
	Ricette dei modelli: CREATURE 1 (animali).
	  quad     quadrupedi (costruttore parametrico + tabella per variante)
	  reptile  rettili e anfibi
	  bird     uccelli (e pipistrello, grifone)
	  fish     pesci e cetacei
	  sea      creature marine
	  snake    serpenti e corpi a segmenti
	  bug      insetti e ragni
	Convenzione: Root al centro della base tra le zampe, la creatura sta sopra y = 0, +Y su,
	il muso verso -Z. Le zampe sono nei joint (LegFL LegFR LegBL LegBR / LegL LegR), ali WingL WingR,
	coda Tail: i pezzi dentro un joint pendono verso -Y dal punto di attacco.
	Colori: 1 = pelo/pelle, 2 = secondario (pancia, macchie, criniera), 3 = dettagli (naso, zoccoli, becco).
]]

local R = {}

local sin, cos, rad, deg, sqrt, abs = math.sin, math.cos, math.rad, math.deg, math.sqrt, math.abs

-- ===================================================================== utilita'

local function add(a, b)
	return { a[1] + b[1], a[2] + b[2], a[3] + b[3] }
end

local function lerp(a, b, t)
	return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t }
end

-- rotazione {rx, 0, rz} che porta l'asse Y lungo la direzione (dx, dy, dz) normalizzata
local function rotTo(dx, dy, dz)
	local s = -dx
	if s > 1 then
		s = 1
	elseif s < -1 then
		s = -1
	end
	return { deg(math.atan2(dz, dy)), 0, deg(math.asin(s)) }
end

-- cilindro dal punto a al punto b
local function seg(k, a, b, d, c, m, tr)
	local dx, dy, dz = b[1] - a[1], b[2] - a[2], b[3] - a[3]
	local len = sqrt(dx * dx + dy * dy + dz * dz)
	if len < 0.001 then
		return nil
	end
	return k:cyl(len, d, { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2 }, rotTo(dx / len, dy / len, dz / len), c, m, tr)
end

-- blocco dal punto a al punto b (sx = spessore in X locale, sz = in Z locale)
local function segBox(k, a, b, sx, sz, c, m, tr)
	local dx, dy, dz = b[1] - a[1], b[2] - a[2], b[3] - a[3]
	local len = sqrt(dx * dx + dy * dy + dz * dz)
	if len < 0.001 then
		return nil
	end
	return k:box({ sx, len, sz }, { (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, (a[3] + b[3]) / 2 }, rotTo(dx / len, dy / len, dz / len), c, m, tr)
end

-- capsula: cilindro con due sfere alle estremita'
local function capsule(k, a, b, d, c, m)
	seg(k, a, b, d, c, m)
	k:ball(d, a, c, m)
	k:ball(d, b, c, m)
end

-- catena di cilindri attraverso una lista di punti, diametro da d1 a d2
local function chain(k, pts, d1, d2, c, m, joints)
	local n = #pts - 1
	for i = 1, n do
		local t = 0
		if n > 1 then
			t = (i - 1) / (n - 1)
		end
		local d = d1 + (d2 - d1) * t
		seg(k, pts[i], pts[i + 1], d, c, m)
		if joints and i < n then
			k:ball(d, pts[i + 1], c, m)
		end
	end
end

-- due occhi (con riflesso bianco se cute)
local function eyes(k, x, y, z, d, cute, col, mat)
	for s = -1, 1, 2 do
		k:ball(d, { s * x, y, z }, col or "nero", mat)
		if cute then
			k:ball(d * 0.4, { s * x - s * d * 0.1, y + d * 0.22, z - d * 0.36 }, "bianco")
		end
	end
end

local function pick(list, v)
	local p = list[v]
	if p then
		return p
	end
	return list[list[1]]
end

-- ===================================================================== QUADRUPEDI

local QD = {
	L = 2.2, H = 1, leg = 1, lt = 0.3, foot = "paw", nl = 0.45, na = 40, nt = 0.55,
	hs = 0.85, sa = 0, sl = 0.45, sw = 0.4, sh = 0.32, ears = "pointy", es = 0.35,
	tail = "thin", tl = 0.9, ta = 30, tt = 0.15,
}

local function drawHead(hk, P, idx)
	local hs = P.hs
	local hcol = P.hcol or 1
	local box = P.hshape == "box"
	if box then
		hk:box({ hs * 0.8, hs * 0.85, hs }, { 0, 0, 0 }, nil, hcol)
	else
		hk:ball(hs, { 0, 0, 0 }, hcol)
	end
	-- muso
	local sl, sw, sh = P.sl, P.sw, P.sh
	local sy = -hs * (P.sny or 0.15)
	local front = -hs * 0.3
	if sl > 0 then
		local sc = P.snc or hcol
		if P.snout == "cyl" then
			hk:cyl(sl + hs * 0.2, sw, { 0, sy, front - sl / 2 + hs * 0.1 }, { 90, 0, 0 }, sc)
		elseif P.snout == "ball" then
			hk:ball(sw, { 0, sy, front - sl + sw * 0.3 }, sc)
		else
			hk:box({ sw, sh, sl + hs * 0.2 }, { 0, sy, front - sl / 2 + hs * 0.1 }, nil, sc)
		end
		if P.nose ~= false then
			local nd = math.min(sw, sh) * (P.nsz or 0.5)
			if P.snout == "cyl" then
				hk:cyl(0.06, sw * 0.8, { 0, sy, front - sl - 0.02 }, { 90, 0, 0 }, P.nosec or 3)
			else
				hk:ball(nd, { 0, sy + sh * 0.32, front - sl }, P.nosec or 3)
			end
		end
	end
	-- occhi
	local ed = P.eye or hs * 0.17
	if box then
		eyes(hk, hs * 0.4, hs * 0.18, -hs * 0.22, ed, P.cute, P.eyec, P.eyem)
	else
		eyes(hk, hs * 0.26, hs * (P.eyey or 0.16), -hs * 0.41, ed, P.cute, P.eyec, P.eyem)
	end
	-- orecchie
	local es = P.es
	local ec = P.ec or hcol
	local et = P.ears
	local ew = hs * 0.4
	if box then
		ew = hs * 0.33
	end
	for s = -1, 1, 2 do
		if et == "pointy" then
			hk:wedge({ es * 0.28, es, es * 0.7 }, { s * ew * 0.8, hs * 0.38 + es * 0.42, hs * 0.05 }, { 0, 0, -s * 12 }, ec)
		elseif et == "round" then
			hk:cyl(es * 0.3, es, { s * hs * 0.36, hs * 0.36, hs * 0.05 }, { 90, 0, 0 }, ec)
		elseif et == "long" then
			hk:box({ es * 0.28, es, es * 0.12 }, { s * hs * 0.17, hs * 0.38 + es * 0.48, hs * 0.08 }, { -12, 0, -s * 8 }, ec)
			hk:box({ es * 0.16, es * 0.8, 0.03 }, { s * hs * 0.17, hs * 0.38 + es * 0.48, hs * 0.08 - es * 0.07 }, { -12, 0, -s * 8 }, P.eic or 2)
		elseif et == "floppy" then
			hk:box({ es * 0.18, es, es * 0.55 }, { s * hs * 0.5, hs * 0.05, hs * 0.05 }, { 0, 0, s * 12 }, P.ec or 2)
		elseif et == "side" then
			hk:box({ es, es * 0.16, es * 0.45 }, { s * (hs * 0.4 + es * 0.4), hs * 0.25, hs * 0.1 }, { 0, 0, -s * 25 }, ec)
		elseif et == "big" then
			hk:cyl(0.14, es, { s * hs * 0.55, -hs * 0.05, hs * 0.3 }, { 0, -s * 25, 90 }, ec)
		elseif et == "banana" then
			hk:box({ es * 0.22, es, es * 0.22 }, { s * hs * 0.22, hs * 0.38 + es * 0.45, hs * 0.1 }, { 10, 0, -s * 10 }, ec)
		end
	end
	-- corna
	local hc = P.hornc or "osso"
	local ho = P.horns
	for s = -1, 1, 2 do
		if ho == "cow" then
			chain(hk, { { s * hs * 0.25, hs * 0.38, hs * 0.05 }, { s * hs * 0.6, hs * 0.5, 0 }, { s * hs * 0.7, hs * 0.8, -hs * 0.1 } }, 0.14, 0.09, hc)
		elseif ho == "bull" then
			chain(hk, { { s * hs * 0.25, hs * 0.35, hs * 0.05 }, { s * hs * 0.75, hs * 0.45, 0 }, { s * hs * 0.9, hs * 0.75, -hs * 0.3 } }, 0.22, 0.12, hc)
		elseif ho == "goat" then
			chain(hk, { { s * hs * 0.15, hs * 0.4, -hs * 0.05 }, { s * hs * 0.22, hs * 0.85, hs * 0.25 }, { s * hs * 0.3, hs * 0.8, hs * 0.65 } }, 0.13, 0.07, hc)
		elseif ho == "antlers" then
			local b0 = { s * hs * 0.2, hs * 0.4, hs * 0.05 }
			local b1 = { s * hs * 0.55, hs * 1.2, hs * 0.2 }
			local b2 = { s * hs * 0.75, hs * 2.0, hs * 0.05 }
			chain(hk, { b0, b1, b2 }, 0.1, 0.07, hc)
			seg(hk, b1, { s * hs * 0.45, hs * 1.6, -hs * 0.4 }, 0.07, hc)
			seg(hk, lerp(b1, b2, 0.6), { s * hs * 1.1, hs * 2.1, hs * 0.35 }, 0.06, hc)
			seg(hk, lerp(b0, b1, 0.5), { s * hs * 0.25, hs * 1.0, -hs * 0.45 }, 0.06, hc)
		elseif ho == "moose" then
			seg(hk, { s * hs * 0.25, hs * 0.38, hs * 0.1 }, { s * hs * 0.8, hs * 0.55, hs * 0.1 }, 0.16, hc)
			hk:box({ hs * 1.1, 0.12, hs * 0.85 }, { s * hs * 1.25, hs * 0.85, hs * 0.1 }, { 0, 0, -s * 30 }, hc)
			for t = 0, 2 do
				seg(hk, { s * hs * (1.0 + t * 0.25), hs * (0.95 + t * 0.15), hs * (-0.25 + t * 0.2) }, { s * hs * (1.1 + t * 0.3), hs * (1.5 + t * 0.15), hs * (-0.35 + t * 0.25) }, 0.08, hc)
			end
		end
	end
	if ho == "rhino" then
		chain(hk, { { 0, sy + sh * 0.4, front - sl * 0.75 }, { 0, sy + sh * 0.4 + hs * 0.45, front - sl * 0.95 }, { 0, sy + sh * 0.4 + hs * 0.85, front - sl * 0.85 } }, 0.5, 0.14, hc)
		hk:ball(0.14, { 0, sy + sh * 0.4 + hs * 0.85, front - sl * 0.85 }, hc)
		chain(hk, { { 0, sy + sh * 0.45, front - sl * 0.2 }, { 0, sy + sh * 0.45 + hs * 0.35, front - sl * 0.2 } }, 0.25, 0.1, hc)
	elseif ho == "unicorn" then
		chain(hk, { { 0, hs * 0.35, -hs * 0.2 }, { 0, hs * 0.9, -hs * 0.65 }, { 0, hs * 1.5, -hs * 1.1 } }, 0.2, 0.07, P.hornc or 3, "Neon")
	elseif ho == "ossicones" then
		for s = -1, 1, 2 do
			hk:cyl(hs * 0.45, 0.08, { s * hs * 0.15, hs * 0.6, hs * 0.15 }, nil, 1)
			hk:ball(0.13, { s * hs * 0.15, hs * 0.83, hs * 0.15 }, 3)
		end
	end
	-- criniera da leone
	if P.mane == "lion" then
		hk:ball(hs * 1.7, { 0, 0, hs * 0.38 }, 2)
	end
	if P.hx then
		P.hx(hk, P, idx)
	end
end

local function drawLeg(j, len, P, back)
	local lt = P.lt
	local lc = P.legc or P.bc or 1
	local fc = P.footc or 3
	local foot = P.foot
	if back and P.ltB then
		lt = P.ltB
	end
	if P.thigh ~= false then
		local td = lt * 1.5
		if back then
			td = lt * 1.8
		end
		j:ball(td, { 0, -lt * 0.35, 0 }, P.thc or P.bc or 1)
	end
	if foot == "hoof" then
		j:cyl(len - lt * 0.4, lt, { 0, -(len - lt * 0.4) / 2, 0 }, nil, lc)
		j:cyl(lt * 0.4, lt * 1.12, { 0, -len + lt * 0.2, 0 }, nil, P.footc or 3)
	elseif foot == "pad" then
		j:cyl(len, lt, { 0, -len / 2, 0 }, nil, lc)
		j:cyl(lt * 0.25, lt * 1.06, { 0, -len + lt * 0.125, 0 }, nil, P.footc or lc)
	elseif foot == "long" then
		j:cyl(len, lt, { 0, -len / 2, 0 }, nil, lc)
		j:box({ lt * 1.1, lt * 0.45, lt * 3.2 }, { 0, -len + lt * 0.22, -lt * 1.1 }, nil, P.footc or lc)
	elseif foot == "claw" then
		j:cyl(len, lt, { 0, -len / 2, 0 }, nil, lc)
		j:box({ lt * 1.2, lt * 0.45, lt * 1.3 }, { 0, -len + lt * 0.22, -lt * 0.15 }, nil, P.footc or lc)
		for s = -1, 1 do
			j:box({ lt * 0.18, lt * 0.18, lt * 0.6 }, { s * lt * 0.38, -len + lt * 0.09, -lt * 1.0 }, nil, P.clawc or "osso")
		end
	else
		j:cyl(len, lt, { 0, -len / 2, 0 }, nil, lc)
		j:box({ lt * 1.15, lt * 0.45, lt * 1.45 }, { 0, -len + lt * 0.225, -lt * 0.22 }, nil, P.footc or lc)
	end
end

local function quad(k, V)
	local P = {}
	for n, v in pairs(QD) do
		P[n] = v
	end
	for n, v in pairs(V) do
		P[n] = v
	end
	local L, H = P.L, P.H
	local bc = P.bc or 1
	local legF = P.leg
	local legB = P.legB or legF
	local hipF = P.hipF or legF
	local hipB = P.hipB or legB
	local F = P.F or { 0, hipF + H * 0.25, -(L - H) / 2 }
	local B = P.B or { 0, hipB + H * 0.25, (L - H) / 2 }
	-- corpo
	capsule(k, F, B, H, bc, P.mat)
	if P.belly then
		seg(k, lerp(F, B, 0.12), lerp(B, F, 0.12), H * 0.84, 2)
	end
	if P.chest then
		k:ball(H * 0.72, add(F, { 0, -H * 0.08, -H * 0.2 }), P.chestc or 2)
	end
	-- zampe
	local hx = P.hx0 or H * 0.3
	local fzl = P.fz or F[3]
	local bzl = P.bz or B[3]
	local names = { "LegFL", "LegFR", "LegBL", "LegBR" }
	for i = 1, 4 do
		local s = -1
		if i % 2 == 0 then
			s = 1
		end
		local back = i > 2
		local z, y, len = fzl, hipF, legF
		local x = hx
		if back then
			z, y, len = bzl, hipB, legB
			if P.hxB then
				x = P.hxB
			end
		elseif P.hxF then
			x = P.hxF
		end
		local j = k:joint(names[i], { s * x, y, z })
		drawLeg(j, len, P, back)
	end
	-- collo e testa
	local na = rad(P.na)
	local nb = P.nb or add(F, { 0, H * 0.22, -H * 0.2 })
	local nl = P.nl
	local dir = { 0, cos(na), -sin(na) }
	local ne = add(nb, { 0, dir[2] * nl, dir[3] * nl })
	local hs = P.hs
	local heads = P.heads or 1
	local hcList = {}
	for h = 1, heads do
		local off = 0
		local yaw = 0
		if heads > 1 then
			off = (h - (heads + 1) / 2) * H * 0.5
			yaw = -off * 30
		end
		local nbh = add(nb, { off * 0.5, 0, 0 })
		local neh = add(ne, { off * 1.4, 0, 0 })
		local hc = P.hc or add(neh, { 0, dir[2] * hs * 0.3, dir[3] * hs * 0.3 })
		if nl > 0.05 then
			seg(k, nbh, neh, P.nt, bc, P.mat)
			if heads > 1 then
				k:ball(P.nt, neh, bc)
			end
		end
		local hk = k:at(hc, { P.sa, yaw, 0 })
		drawHead(hk, P, h)
		hcList[h] = hc
	end
	k:mark("Head", hcList[1])
	-- criniera lungo il collo (cavallo, zebra)
	if P.mane == "horse" or P.mane == "zebra" then
		local back = { 0, sin(na), cos(na) }
		local mt = P.nt * 0.45
		if P.mane == "zebra" then
			mt = P.nt * 0.7
		end
		local a = add(nb, { 0, back[2] * P.nt * 0.45, back[3] * P.nt * 0.45 })
		local b = add(ne, { 0, back[2] * P.nt * 0.45 + dir[2] * hs * 0.25, back[3] * P.nt * 0.45 + dir[3] * hs * 0.25 })
		segBox(k, a, b, 0.14, mt, P.manec or 2)
	end
	-- strisce (anelli sul corpo) e macchie
	local axis = { B[1] - F[1], B[2] - F[2], B[3] - F[3] }
	local al = sqrt(axis[1] * axis[1] + axis[2] * axis[2] + axis[3] * axis[3])
	if al < 0.01 then
		axis = { 0, 0, 1 }
		al = 1
	end
	local ax = { axis[1] / al * 0.05, axis[2] / al * 0.05, axis[3] / al * 0.05 }
	if P.stripes then
		local n = P.stripes
		for i = 1, n do
			local t = -0.2 + 1.4 * (i - 0.5) / n
			local c = lerp(F, B, t)
			local d = H * 1.02
			if t < 0 or t > 1 then
				d = H * 0.85
			end
			seg(k, add(c, { -ax[1], -ax[2], -ax[3] }), add(c, ax), d, P.stc or "nero")
		end
		if P.nstripes and nl > 0.05 then
			for i = 1, P.nstripes do
				local c = lerp(nb, ne, (i - 0.3) / P.nstripes)
				seg(k, add(c, { 0, -dir[2] * 0.05, -dir[3] * 0.05 }), add(c, { 0, dir[2] * 0.05, dir[3] * 0.05 }), P.nt * 1.04, P.stc or "nero")
			end
		end
	end
	if P.spots then
		local ang = { 70, -65, 115, -120, 30, -25, 150, -150, 90, -90, 50, -45 }
		local n = P.spots
		local sd = P.spd or H * 0.32
		for i = 1, n do
			local t = ((i * 0.618) % 1) * 1.2 - 0.1
			local c = lerp(F, B, t)
			local a = rad(ang[(i - 1) % #ang + 1])
			local r = H * 0.5 - sd * 0.32
			k:ball(sd, add(c, { sin(a) * r, cos(a) * r, 0 }), P.spc or 2)
		end
		if P.nspots and nl > 0.05 then
			for i = 1, P.nspots do
				local c = lerp(nb, ne, (i - 0.5) / P.nspots)
				local s = 1
				if i % 2 == 0 then
					s = -1
				end
				k:ball(P.nt * 0.4, add(c, { s * P.nt * 0.38, 0, 0 }), P.spc or 2)
			end
		end
	end
	-- coda
	local T = P.T or add(B, { 0, H * 0.15, H * 0.42 })
	local tl, tt, tc = P.tl, P.tt, P.tc or bc
	local tail = P.tail
	if tail ~= "none" then
		local j = k:joint("Tail", T)
		local ta = rad(P.ta)
		local d = { 0, sin(ta), cos(ta) }
		local tip = { 0, d[2] * tl, d[3] * tl }
		if tail == "thin" then
			seg(j, { 0, 0, 0 }, tip, tt, tc)
			if P.tuft then
				j:ball(tt * 2.6, tip, P.tuftc or 2)
			end
		elseif tail == "bushy" then
			capsule(j, { 0, d[2] * tt * 0.4, d[3] * tt * 0.4 }, tip, tt, tc)
			if P.tip then
				j:ball(tt * 1.02, tip, P.tip)
			end
		elseif tail == "horse" then
			seg(j, { 0, 0, 0 }, { 0, -0.1, tt }, tt * 0.8, tc)
			capsule(j, { 0, -0.15, tt * 0.9 }, { 0, -tl, tl * 0.3 }, tt, tc)
		elseif tail == "curly" then
			j:ball(tt, { 0, tt * 0.2, tt * 0.3 }, tc)
			j:ball(tt * 0.7, { 0, tt * 0.55, tt * 0.55 }, tc)
		elseif tail == "pom" then
			j:ball(tt, { 0, 0, tt * 0.2 }, tc)
		elseif tail == "squirrel" then
			capsule(j, { 0, tt * 0.2, tt * 0.2 }, { 0, tl * 0.55, tl * 0.45 }, tt, tc)
			capsule(j, { 0, tl * 0.55, tl * 0.45 }, { 0, tl * 1.0, tl * 0.2 }, tt * 0.95, tc)
		elseif tail == "skunk" then
			capsule(j, { 0, tt * 0.3, tt * 0.3 }, { 0, tl, tl * 0.25 }, tt, tc)
			segBox(j, { 0, tt * 0.3, tt * 0.3 - tt * 0.45 }, { 0, tl, tl * 0.25 - tt * 0.45 }, tt * 0.3, tt * 0.2, P.tsc or 2)
		elseif tail == "ringed" then
			capsule(j, { 0, 0, 0 }, tip, tt, tc)
			for i = 1, 3 do
				local c = lerp({ 0, 0, 0 }, tip, i / 3.6)
				seg(j, add(c, { 0, d[2] * -0.05, d[3] * -0.05 }), add(c, { 0, d[2] * 0.05, d[3] * 0.05 }), tt * 1.06, P.tsc or "nero")
			end
			j:ball(tt * 1.03, tip, P.tsc or "nero")
		elseif tail == "kanga" then
			local e = { 0, -T[2] + tt * 0.3, tl }
			seg(j, { 0, 0, 0 }, e, tt, tc)
			k:ball(tt * 0.6, add(T, e), tc)
		elseif tail == "stub" then
			j:ball(tt, { 0, 0, tt * 0.2 }, tc)
		end
	end
	-- sella
	if P.seat then
		local top = lerp(F, B, 0.45)
		k:mark("Seat", add(top, { 0, H * 0.5 + (P.seatY or 0), 0 }))
	end
	if P.x then
		P.x(k, { F = F, B = B, H = H, L = L, nb = nb, ne = ne, hc = hcList[1], hs = hs, T = T, P = P })
	end
end

-- ala aperta piumata (pegaso, grifone, aquila...): si allarga verso X (lato s), alzata di "raise" gradi
local function featherWing(k, s, wl, col, col2, raise)
	local w = k:at({ 0, 0, 0 }, { 0, 0, s * (raise or 20) })
	w:box({ wl * 0.5, 0.12, wl * 0.36 }, { s * wl * 0.25, 0, wl * 0.08 }, nil, col)
	w:box({ wl * 0.42, 0.1, wl * 0.3 }, { s * wl * 0.68, 0, wl * 0.06 }, { 0, s * 8, 0 }, col)
	for i = 0, 2 do
		w:box({ wl * 0.32, 0.07, wl * 0.09 }, { s * (wl * 0.82 + i * wl * 0.04), 0, wl * (0.16 - i * 0.1) }, { 0, s * (10 - i * 12), 0 }, col2 or col)
	end
	w:box({ wl * 0.75, 0.08, wl * 0.14 }, { s * wl * 0.4, -0.02, wl * 0.3 }, nil, col2 or col)
end

local function wingsOn(k, C, len, col, col2, raise)
	local w = lerp(C.F, C.B, 0.25)
	for s = -1, 1, 2 do
		local name = "WingL"
		if s > 0 then
			name = "WingR"
		end
		local j = k:joint(name, add(w, { s * C.H * 0.3, C.H * 0.38, 0 }))
		featherWing(j, s, len, col, col2, raise or 30)
	end
end

local Q = {
	"dog",
	dog = { L = 2.0, H = 0.9, leg = 0.95, lt = 0.27, nl = 0.45, na = 35, nt = 0.48, hs = 0.8, sl = 0.42, sw = 0.36, sh = 0.3, ears = "floppy", es = 0.42, tail = "thin", tl = 0.75, ta = 50, tt = 0.14, chest = true, cute = true, nosec = "nero", seat = true },
	cat = { L = 1.5, H = 0.62, leg = 0.62, lt = 0.17, nl = 0.25, na = 30, nt = 0.36, hs = 0.64, sl = 0.12, sw = 0.3, sh = 0.2, snout = "ball", ears = "pointy", es = 0.3, tail = "thin", tl = 0.95, ta = 60, tt = 0.1, cute = true, nosec = "rosa", eyec = "verde_scuro",
		hx = function(hk, P)
			for s = -1, 1, 2 do
				hk:box({ 0.35, 0.02, 0.02 }, { s * 0.25, -0.12, -0.33 }, { 0, s * 10, s * 8 }, "bianco")
			end
		end },
	wolf = { L = 2.5, H = 1.0, leg = 1.15, lt = 0.3, nl = 0.45, na = 45, nt = 0.6, hs = 0.85, sl = 0.6, sw = 0.36, sh = 0.3, ears = "pointy", es = 0.4, tail = "bushy", tl = 1.1, ta = -25, tt = 0.3, chest = true, nosec = "nero", eyec = "giallo", seat = true },
	fox = { L = 1.8, H = 0.7, leg = 0.7, lt = 0.2, nl = 0.3, na = 40, nt = 0.4, hs = 0.66, sl = 0.48, sw = 0.24, sh = 0.2, ears = "pointy", es = 0.42, tail = "bushy", tl = 1.15, ta = 5, tt = 0.38, tip = "bianco", chest = true, footc = "nero", nosec = "nero", cute = true },
	horse = { L = 3.6, H = 1.5, leg = 2.6, lt = 0.4, foot = "hoof", nl = 1.4, na = 32, nt = 0.75, hs = 0.85, hshape = "box", sa = -45, sl = 0.95, sw = 0.55, sh = 0.55, ears = "pointy", es = 0.35, mane = "horse", tail = "horse", tl = 1.7, tt = 0.38, tc = 2, nosec = "nero", nsz = 0.25, seat = true },
	cow = { L = 3.4, H = 1.8, leg = 1.7, lt = 0.45, foot = "hoof", nl = 0.5, na = 70, nt = 0.95, hs = 1.0, hshape = "box", sa = -20, sl = 0.5, sw = 0.75, sh = 0.6, snc = "rosa_chiaro", nose = false, ears = "side", es = 0.4, horns = "cow", spots = 7, spd = 0.75, tail = "thin", tl = 1.4, ta = -75, tt = 0.1, tuft = true, seat = true,
		x = function(k, C)
			k:ball(0.6, add(lerp(C.F, C.B, 0.75), { 0, -C.H * 0.42, 0 }), "rosa_chiaro")
		end },
	pig = { L = 1.9, H = 1.1, leg = 0.5, lt = 0.28, foot = "hoof", nl = 0, na = 80, hs = 0.9, sl = 0.18, sw = 0.45, sh = 0.4, snout = "cyl", snc = 1, ears = "pointy", es = 0.32, tail = "curly", tt = 0.18, cute = true, footc = 3 },
	sheep = { L = 1.9, H = 1.3, leg = 0.85, lt = 0.2, foot = "hoof", legc = 2, footc = "nero", nl = 0.55, na = 62, nt = 0.45, hs = 0.62, hshape = "box", hcol = 2, sa = -20, sl = 0.3, sw = 0.42, sh = 0.4, nose = false, ears = "side", es = 0.35, tail = "pom", tt = 0.4, mat = "Fabric",
		x = function(k, C)
			local pos = { { 0.35, 0.4, -0.5 }, { -0.35, 0.4, -0.5 }, { 0.4, 0.35, 0.3 }, { -0.4, 0.35, 0.3 }, { 0, 0.55, -0.1 }, { 0, 0.5, 0.45 } }
			local mid = lerp(C.F, C.B, 0.5)
			for i = 1, #pos do
				k:ball(0.75, add(mid, pos[i]), 1, "Fabric")
			end
		end },
	goat = { L = 2.0, H = 0.95, leg = 1.1, lt = 0.2, foot = "hoof", nl = 0.55, na = 35, nt = 0.42, hs = 0.66, hshape = "box", sa = -30, sl = 0.42, sw = 0.34, sh = 0.32, nose = false, ears = "side", es = 0.35, horns = "goat", tail = "stub", tt = 0.22,
		hx = function(hk, P)
			hk:box({ 0.14, 0.42, 0.16 }, { 0, -0.42, -0.42 }, { -20, 0, 0 }, 2)
		end },
	lion = { L = 2.8, H = 1.25, leg = 1.3, lt = 0.38, nl = 0.4, na = 45, nt = 0.8, hs = 1.0, sl = 0.38, sw = 0.5, sh = 0.36, snc = 2, nosec = "marrone_scuro", ears = "round", es = 0.32, ec = 2, mane = "lion", tail = "thin", tl = 1.3, ta = -30, tt = 0.12, tuft = true, seat = true,
		x = function(k, C)
			k:ball(C.H * 0.95, add(C.F, { 0, C.H * 0.15, -C.H * 0.25 }), 2)
		end },
	tiger = { L = 3.0, H = 1.15, leg = 1.15, lt = 0.36, nl = 0.3, na = 50, nt = 0.75, hs = 0.95, sl = 0.32, sw = 0.5, sh = 0.34, snc = "bianco", nosec = "rosa", ears = "round", es = 0.28, stripes = 7, chest = true, chestc = "bianco", tail = "ringed", tl = 1.3, ta = 10, tt = 0.14, seat = true,
		hx = function(hk, P)
			for s = -1, 1, 2 do
				hk:box({ 0.06, 0.3, 0.06 }, { s * 0.22, 0.42, -0.25 }, { -30, 0, s * 15 }, "nero")
			end
			hk:box({ 0.06, 0.25, 0.06 }, { 0, 0.47, -0.2 }, { -40, 0, 0 }, "nero")
		end },
	bear = { L = 2.8, H = 1.6, leg = 1.15, lt = 0.55, nl = 0.3, na = 60, nt = 1.0, hs = 1.1, sl = 0.42, sw = 0.5, sh = 0.4, snc = 2, nosec = "nero", ears = "round", es = 0.36, tail = "stub", tt = 0.35, seat = true,
		x = function(k, C)
			k:ball(C.H * 0.8, add(C.F, { 0, C.H * 0.32, C.H * 0.15 }), 1)
		end },
	panda = { L = 2.3, H = 1.5, leg = 0.85, lt = 0.55, legc = "nero", footc = "nero", thc = "nero", nl = 0.2, na = 60, nt = 0.9, hs = 1.15, sl = 0.28, sw = 0.45, sh = 0.36, nosec = "nero", ears = "round", es = 0.42, ec = "nero", tail = "stub", tt = 0.3, cute = true, eye = 0.15, seat = true,
		hx = function(hk, P)
			for s = -1, 1, 2 do
				hk:ball(0.34, { s * 0.27, 0.15, -0.36 }, "nero")
			end
		end,
		x = function(k, C)
			seg(k, add(C.F, { 0, 0, -0.1 }), add(C.F, { 0, 0, 0.35 }), C.H * 1.04, "nero")
		end },
	polar = { L = 3.3, H = 1.75, leg = 1.4, lt = 0.58, nl = 0.75, na = 60, nt = 1.0, hs = 0.95, sl = 0.55, sw = 0.48, sh = 0.4, nosec = "nero", ears = "round", es = 0.28, tail = "stub", tt = 0.35, seat = true },
	elephant = { L = 4.6, H = 3.2, leg = 3.0, lt = 0.95, foot = "pad", footc = "osso", nl = 0, na = 55, hs = 2.0, sl = 0, ears = "big", es = 2.3, tail = "thin", tl = 1.5, ta = -70, tt = 0.14, tuft = true, tuftc = 1, seat = true,
		hx = function(hk, P)
			chain(hk, { { 0, -0.2, -0.85 }, { 0, -0.75, -1.25 }, { 0, -1.6, -1.35 }, { 0, -2.4, -1.15 }, { 0, -2.8, -1.4 } }, 0.65, 0.32, 1, nil, true)
			for s = -1, 1, 2 do
				chain(hk, { { s * 0.45, -0.6, -0.75 }, { s * 0.5, -1.1, -1.3 }, { s * 0.45, -1.15, -1.75 } }, 0.22, 0.14, "osso")
			end
		end },
	giraffe = { L = 3.0, H = 1.65, leg = 3.4, legB = 3.0, lt = 0.28, foot = "hoof", nl = 4.0, na = 15, nt = 0.5, hs = 0.7, hshape = "box", sa = -25, sl = 0.55, sw = 0.4, sh = 0.38, nose = false, ears = "pointy", es = 0.3, horns = "ossicones", spots = 9, spd = 0.55, nspots = 5, mane = "horse", tail = "thin", tl = 1.3, ta = -70, tt = 0.08, tuft = true, tuftc = 3, seat = true },
	deer = { L = 2.4, H = 1.1, leg = 1.8, lt = 0.2, foot = "hoof", nl = 0.85, na = 28, nt = 0.45, hs = 0.6, hshape = "box", sa = -30, sl = 0.45, sw = 0.3, sh = 0.28, nosec = "nero", nsz = 0.4, ears = "pointy", es = 0.38, horns = "antlers", hornc = 3, tail = "pom", tt = 0.28, tc = "bianco", chest = true, seat = true },
	rabbit = { L = 0.95, H = 0.8, leg = 0.28, legB = 0.24, lt = 0.16, foot = "long", nl = 0, na = 40, hs = 0.6, sl = 0.08, sw = 0.28, sh = 0.2, snout = "ball", snc = 2, nosec = "rosa", ears = "long", es = 0.7, eic = "rosa", tail = "pom", tt = 0.32, tc = "bianco", cute = true },
	mouse = { L = 0.85, H = 0.55, leg = 0.24, lt = 0.1, nl = 0, na = 70, hs = 0.52, sl = 0.22, sw = 0.22, sh = 0.18, snout = "ball", nosec = "rosa", ears = "round", es = 0.42, tail = "thin", tl = 1.0, ta = 10, tt = 0.06, tc = "rosa", cute = true },
	rat = { L = 1.2, H = 0.6, leg = 0.26, lt = 0.11, nl = 0.1, na = 70, nt = 0.4, hs = 0.5, sl = 0.36, sw = 0.22, sh = 0.18, nosec = "rosa", ears = "round", es = 0.28, tail = "thin", tl = 1.4, ta = 0, tt = 0.07, tc = "rosa", eyec = "rosso_scuro" },
	rhino = { L = 3.6, H = 1.9, leg = 1.3, lt = 0.6, foot = "pad", footc = 1, nl = 0.25, na = 70, nt = 1.1, hs = 1.15, hshape = "box", sa = -25, sl = 0.85, sw = 0.75, sh = 0.62, nose = false, ears = "pointy", es = 0.4, horns = "rhino", tail = "thin", tl = 0.7, ta = -60, tt = 0.1, tuft = true, tuftc = 1, seat = true,
		x = function(k, C)
			k:box({ C.H * 1.02, 0.3, 0.3 }, add(C.F, { 0, C.H * 0.1, C.H * 0.35 }), nil, 1)
		end },
	hippo = { L = 3.4, H = 2.0, leg = 0.8, lt = 0.65, foot = "pad", footc = 1, nl = 0.1, na = 80, nt = 1.2, hs = 1.4, hshape = "box", sa = 0, sl = 0.8, sw = 1.15, sh = 0.85, sny = 0.2, nose = false, ears = "round", es = 0.25, tail = "stub", tt = 0.25, seat = true, snc = 1,
		hx = function(hk, P)
			for s = -1, 1, 2 do
				hk:ball(0.18, { s * 0.25, 0.18, -1.25 }, "nero")
				hk:box({ 0.14, 0.24, 0.14 }, { s * 0.4, -0.55, -1.15 }, nil, "bianco")
			end
		end },
	zebra = { L = 3.2, H = 1.35, leg = 2.2, lt = 0.34, foot = "hoof", footc = "nero", nl = 1.2, na = 32, nt = 0.65, hs = 0.75, hshape = "box", sa = -45, sl = 0.85, sw = 0.48, sh = 0.48, snc = "nero", nose = false, ears = "pointy", es = 0.4, mane = "zebra", manec = "nero", stripes = 8, nstripes = 4, tail = "thin", tl = 1.3, ta = -70, tt = 0.1, tuft = true, tuftc = "nero", seat = true },
	camel = { L = 3.4, H = 1.5, leg = 2.6, lt = 0.32, foot = "pad", nl = 0, hc = { 0, 4.25, -2.95 }, na = 55, nt = 0.5, hs = 0.75, hshape = "box", sa = -10, sl = 0.6, sw = 0.42, sh = 0.4, nose = false, ears = "round", es = 0.22, tail = "thin", tl = 1.0, ta = -70, tt = 0.1, tuft = true, seat = true, seatY = 0.1,
		x = function(k, C)
			k:ball(C.H * 0.85, add(lerp(C.F, C.B, 0.2), { 0, C.H * 0.42, 0 }), 1)
			k:ball(C.H * 0.85, add(lerp(C.F, C.B, 0.8), { 0, C.H * 0.42, 0 }), 1)
			chain(k, { C.nb, add(C.nb, { 0, -0.2, -0.9 }), add(C.nb, { 0, 0.5, -1.55 }), add(C.hc, { 0, -0.2, 0.2 }) }, 0.6, 0.42, 1, nil, true)
		end },
	donkey = { L = 2.8, H = 1.3, leg = 1.8, lt = 0.32, foot = "hoof", nl = 0.85, na = 40, nt = 0.6, hs = 0.8, hshape = "box", sa = -40, sl = 0.75, sw = 0.48, sh = 0.48, snc = 2, nose = false, ears = "long", es = 0.75, eic = 2, mane = "horse", manec = 3, tail = "thin", tl = 1.1, ta = -70, tt = 0.1, tuft = true, tuftc = 3, chest = true, seat = true },
	boar = { L = 2.2, H = 1.2, leg = 0.65, lt = 0.24, foot = "hoof", footc = "nero", nl = 0, na = 75, hs = 0.85, sl = 0.5, sw = 0.36, sh = 0.34, snout = "cyl", ears = "pointy", es = 0.3, tail = "thin", tl = 0.4, ta = -50, tt = 0.07, nosec = "nero",
		hx = function(hk, P)
			for s = -1, 1, 2 do
				chain(hk, { { s * 0.17, -0.25, -0.65 }, { s * 0.24, -0.08, -0.82 }, { s * 0.22, 0.12, -0.8 } }, 0.08, 0.05, "osso")
			end
		end,
		x = function(k, C)
			segBox(k, add(C.F, { 0, C.H * 0.48, -0.2 }), add(C.B, { 0, C.H * 0.45, -0.2 }), 0.18, 0.3, "pelo_nero")
		end },
	hyena = { L = 2.2, H = 1.0, leg = 1.15, legB = 0.75, lt = 0.28, nl = 0.45, na = 55, nt = 0.6, hs = 0.82, sl = 0.42, sw = 0.38, sh = 0.32, snc = 3, nosec = "nero", ears = "round", es = 0.38, spots = 10, spd = 0.28, spc = "marrone_scuro", mane = "zebra", manec = "marrone_scuro", tail = "bushy", tl = 0.6, ta = -45, tt = 0.2, tc = "marrone_scuro" },
	cheetah = { L = 2.4, H = 0.82, leg = 1.35, lt = 0.2, nl = 0.45, na = 40, nt = 0.42, hs = 0.6, sl = 0.18, sw = 0.32, sh = 0.22, snout = "ball", nosec = "nero", ears = "round", es = 0.22, spots = 11, spd = 0.22, spc = "nero", chest = true, tail = "ringed", tl = 1.4, ta = -15, tt = 0.1,
		hx = function(hk, P)
			for s = -1, 1, 2 do
				hk:box({ 0.04, 0.2, 0.04 }, { s * 0.13, -0.05, -0.3 }, { 15, 0, 0 }, "nero")
			end
		end },
	leopard = { L = 2.5, H = 0.95, leg = 1.0, lt = 0.26, nl = 0.35, na = 45, nt = 0.5, hs = 0.75, sl = 0.24, sw = 0.38, sh = 0.26, snc = 2, nosec = "rosa", ears = "round", es = 0.25, spots = 12, spd = 0.3, spc = "nero", chest = true, tail = "thin", tl = 1.5, ta = 15, tt = 0.12 },
	raccoon = { L = 1.3, H = 0.78, leg = 0.45, lt = 0.16, footc = "nero", nl = 0, na = 60, hs = 0.62, sl = 0.24, sw = 0.2, sh = 0.18, snc = 2, nosec = "nero", ears = "pointy", es = 0.24, tail = "ringed", tl = 0.85, ta = 15, tt = 0.24, cute = true,
		hx = function(hk, P)
			hk:box({ 0.62, 0.16, 0.2 }, { 0, 0.08, -0.22 }, nil, "nero")
			hk:box({ 0.3, 0.1, 0.1 }, { 0, 0.22, -0.27 }, nil, 2)
		end },
	skunk = { L = 1.25, H = 0.72, leg = 0.35, lt = 0.15, nl = 0, na = 65, hs = 0.52, sl = 0.22, sw = 0.2, sh = 0.18, nosec = "rosa", ears = "round", es = 0.2, tail = "skunk", tl = 1.0, tt = 0.42, cute = true,
		hx = function(hk, P)
			hk:box({ 0.08, 0.06, 0.36 }, { 0, 0.2, -0.12 }, { 30, 0, 0 }, 2)
		end,
		x = function(k, C)
			segBox(k, add(C.F, { 0, C.H * 0.47, 0 }), add(C.B, { 0, C.H * 0.47, 0 }), 0.18, 0.12, 2)
		end },
	squirrel = { L = 0.75, H = 0.55, leg = 0.32, legB = 0.24, lt = 0.11, foot = "long", F = { 0, 0.62, -0.12 }, B = { 0, 0.42, 0.12 }, nl = 0, na = 50, hs = 0.46, sl = 0.12, sw = 0.22, sh = 0.16, snout = "ball", nosec = "nero", ears = "pointy", es = 0.2, tail = "squirrel", tl = 1.0, tt = 0.34, chest = true, cute = true },
	hedgehog = { L = 1.0, H = 0.75, leg = 0.18, lt = 0.13, nl = 0, na = 85, hs = 0.48, hcol = 2, sl = 0.3, sw = 0.18, sh = 0.16, nosec = "nero", ears = "round", es = 0.14, ec = 2, tail = "none", cute = true, legc = 2,
		x = function(k, C)
			local m = lerp(C.F, C.B, 0.5)
			k:ball(C.H * 1.35, add(m, { 0, C.H * 0.12, 0.05 }), 1)
			local dirs = { { 0, 1, 0 }, { 0.6, 0.75, 0 }, { -0.6, 0.75, 0 }, { 0, 0.7, 0.7 }, { 0.5, 0.5, 0.6 }, { -0.5, 0.5, 0.6 }, { 0.85, 0.2, 0.3 }, { -0.85, 0.2, 0.3 }, { 0, 0.75, -0.5 } }
			for i = 1, #dirs do
				local d = dirs[i]
				local c = add(m, { 0, C.H * 0.12, 0.05 })
				local r = C.H * 0.6
				seg(k, add(c, { d[1] * r, d[2] * r, d[3] * r }), add(c, { d[1] * (r + 0.28), d[2] * (r + 0.28), d[3] * (r + 0.28) }), 0.07, 3)
			end
		end },
	sloth = { L = 1.6, H = 1.0, leg = 1.0, legB = 0.8, lt = 0.18, ltB = 0.2, foot = "claw", clawc = "osso", nl = 0.15, na = 60, nt = 0.5, hs = 0.72, sl = 0, ears = "none", tail = "none", cute = true, eye = 0.1,
		hx = function(hk, P)
			hk:cyl(0.06, 0.55, { 0, -0.02, -0.31 }, { 90, 0, 0 }, 2)
			for s = -1, 1, 2 do
				hk:box({ 0.2, 0.08, 0.06 }, { s * 0.15, 0.1, -0.38 }, { 0, 0, s * 20 }, "marrone_scuro")
			end
			hk:ball(0.1, { 0, -0.05, -0.4 }, "nero")
		end },
	koala = { L = 1.1, H = 0.95, leg = 0.45, lt = 0.25, nl = 0, na = 55, hs = 0.85, sl = 0, ears = "none", tail = "none", cute = true, eye = 0.12, eyey = 0.18,
		hx = function(hk, P)
			hk:box({ 0.2, 0.28, 0.14 }, { 0, -0.04, -0.42 }, nil, "nero")
			for s = -1, 1, 2 do
				hk:ball(0.5, { s * 0.4, 0.3, 0.05 }, 1)
				hk:ball(0.3, { s * 0.42, 0.3, -0.08 }, 2)
			end
		end },
	llama = { L = 2.6, H = 1.4, leg = 2.0, lt = 0.3, foot = "pad", footc = 3, nl = 1.8, na = 10, nt = 0.55, hs = 0.7, hshape = "box", sa = -15, sl = 0.4, sw = 0.38, sh = 0.36, nose = false, ears = "banana", es = 0.45, tail = "stub", tt = 0.4, mat = "Fabric", seat = true,
		x = function(k, C)
			k:ball(C.H * 0.8, add(C.F, { 0, C.H * 0.15, -C.H * 0.2 }), 1, "Fabric")
		end },
	moose = { L = 3.4, H = 1.8, leg = 2.6, legB = 2.4, lt = 0.38, foot = "hoof", nl = 0.7, na = 55, nt = 0.9, hs = 0.9, hshape = "box", sa = -45, sl = 1.0, sw = 0.62, sh = 0.58, nose = false, ears = "pointy", es = 0.35, horns = "moose", hornc = 3, tail = "stub", tt = 0.25, seat = true,
		hx = function(hk, P)
			hk:box({ 0.12, 0.5, 0.25 }, { 0, -0.7, 0.0 }, nil, 1)
		end,
		x = function(k, C)
			k:ball(C.H * 0.85, add(C.F, { 0, C.H * 0.4, C.H * 0.1 }), 1)
		end },
	bull = { L = 3.4, H = 2.0, leg = 1.6, lt = 0.5, foot = "hoof", nl = 0.4, na = 75, nt = 1.1, hs = 1.05, hshape = "box", sa = -25, sl = 0.5, sw = 0.8, sh = 0.62, snc = 2, nose = false, ears = "side", es = 0.35, horns = "bull", tail = "thin", tl = 1.4, ta = -70, tt = 0.1, tuft = true, seat = true,
		hx = function(hk, P)
			hk:cyl(0.06, 0.3, { 0, -0.42, -0.98 }, nil, "oro", "Metal")
		end,
		x = function(k, C)
			k:ball(C.H * 1.0, add(C.F, { 0, C.H * 0.35, 0.1 }), 1)
		end },
	unicorn = { L = 3.5, H = 1.45, leg = 2.5, lt = 0.38, foot = "hoof", footc = "oro", nl = 1.4, na = 30, nt = 0.72, hs = 0.85, hshape = "box", sa = -40, sl = 0.9, sw = 0.52, sh = 0.52, nose = false, ears = "pointy", es = 0.35, horns = "unicorn", hornc = "oro", mane = "horse", tail = "horse", tl = 1.7, tt = 0.42, tc = 2, cute = true, seat = true },
	pegasus = { L = 3.5, H = 1.45, leg = 2.5, lt = 0.38, foot = "hoof", nl = 1.4, na = 30, nt = 0.72, hs = 0.85, hshape = "box", sa = -40, sl = 0.9, sw = 0.52, sh = 0.52, nose = false, ears = "pointy", es = 0.35, mane = "horse", tail = "horse", tl = 1.7, tt = 0.4, tc = 2, seat = true,
		x = function(k, C)
			wingsOn(k, C, 3.0, 1, 2)
		end },
	cerberus = { L = 3.2, H = 1.5, leg = 1.6, lt = 0.45, nl = 0.7, na = 40, nt = 0.6, hs = 0.85, heads = 3, sl = 0.55, sw = 0.38, sh = 0.32, nosec = "nero", ears = "pointy", es = 0.4, eyec = "neon_rosso", eyem = "Neon", tail = "thin", tl = 1.3, ta = 10, tt = 0.16, seat = true,
		x = function(k, C)
			k:ball(C.H * 1.0, add(C.F, { 0, C.H * 0.15, -0.1 }), 1)
		end },
	werewolf_quad = { L = 3.0, H = 1.4, leg = 1.6, legB = 1.3, lt = 0.42, foot = "claw", nl = 0.5, na = 50, nt = 0.75, hs = 1.0, sl = 0.65, sw = 0.42, sh = 0.36, sa = 5, nosec = "nero", ears = "pointy", es = 0.5, eyec = "giallo", eyem = "Neon", tail = "bushy", tl = 1.2, ta = -30, tt = 0.35, seat = true,
		hx = function(hk, P)
			for s = -1, 1, 2 do
				hk:wedge({ 0.06, 0.14, 0.08 }, { s * 0.12, -0.38, -0.85 }, { 180, 0, 0 }, "bianco")
			end
		end,
		x = function(k, C)
			for i = 0, 4 do
				local c = lerp(C.F, C.B, i / 4)
				k:wedge({ 0.12, 0.45, 0.4 }, add(c, { 0, C.H * 0.55, 0 }), nil, 2)
			end
		end },
	hamster = { L = 1.0, H = 1.0, leg = 0.14, lt = 0.14, nl = 0, na = 60, hs = 0.72, sl = 0.08, sw = 0.24, sh = 0.18, snout = "ball", snc = 2, nosec = "rosa", ears = "round", es = 0.26, tail = "none", cute = true, belly = true,
		hx = function(hk, P)
			for s = -1, 1, 2 do
				hk:ball(0.34, { s * 0.25, -0.15, -0.18 }, 2)
			end
		end },
	capybara = { L = 2.0, H = 1.15, leg = 0.6, lt = 0.28, nl = 0.1, na = 70, nt = 0.8, hs = 0.8, hshape = "box", sa = -10, sl = 0.55, sw = 0.55, sh = 0.55, nose = false, ears = "round", es = 0.2, tail = "none", eye = 0.11 },
	otter = { L = 1.8, H = 0.55, leg = 0.26, lt = 0.15, footc = 3, nl = 0.4, na = 50, nt = 0.42, hs = 0.5, sl = 0.14, sw = 0.3, sh = 0.2, snout = "ball", snc = 2, nosec = "nero", ears = "round", es = 0.14, chest = true, tail = "bushy", tl = 0.9, ta = -8, tt = 0.24, cute = true },
	badger = { L = 1.5, H = 0.8, leg = 0.3, lt = 0.2, foot = "claw", nl = 0, na = 75, hs = 0.6, hcol = 2, sl = 0.35, sw = 0.24, sh = 0.2, nosec = "nero", ears = "round", es = 0.16, tail = "stub", tt = 0.2, legc = "nero",
		hx = function(hk, P)
			for s = -1, 1, 2 do
				hk:box({ 0.09, 0.08, 0.45 }, { s * 0.1, 0.18, -0.22 }, { -25, 0, 0 }, "nero")
			end
		end },
	mole = { L = 1.25, H = 1.05, leg = 0.16, lt = 0.18, foot = "claw", footc = "rosa", clawc = "rosa", hxF = 0.42, nl = 0, na = 80, hs = 0.58, sl = 0.3, sw = 0.18, sh = 0.16, snout = "cyl", snc = 1, nosec = "rosa", ears = "none", eye = 0.05, tail = "stub", tt = 0.1, tc = "rosa" },
	kangaroo = { L = 1.6, H = 1.2, F = { 0, 2.55, -0.25 }, B = { 0, 1.45, 0.25 }, leg = 0.85, hipF = 2.45, legB = 1.25, hipB = 1.25, lt = 0.18, ltB = 0.32, foot = "long", fz = -0.55, bz = 0.2, hxF = 0.32, hxB = 0.45, nb = { 0, 2.9, -0.4 }, nl = 0.4, na = 10, nt = 0.45, hs = 0.6, hshape = "box", sa = -15, sl = 0.42, sw = 0.3, sh = 0.28, nosec = "nero", nsz = 0.4, ears = "long", es = 0.55, tail = "kanga", T = { 0, 1.2, 0.6 }, tl = 1.5, tt = 0.38, chest = true, seat = true,
		x = function(k, C)
			k:ball(0.55, add(C.F, { 0, -0.25, -0.38 }), 2)
		end },
	-- lamassu: toro alato di pietra con la testa umana barbuta e la tiara cilindrica
	lamassu = { L = 3.4, H = 1.8, leg = 2.0, lt = 0.5, foot = "hoof", footc = 2, nl = 0.55, na = 15, nt = 1.0, hs = 1.05, hshape = "box", sa = 0, sl = 0, ears = "none", eye = 0.05, eyec = 1, tail = "thin", tl = 1.4, ta = -70, tt = 0.12, tuft = true, tuftc = 2, seat = true,
		hx = function(hk, P)
			hk:box({ 0.2, 0.3, 0.16 }, { 0, -0.05, -0.56 }, nil, 1)
			for s = -1, 1, 2 do
				hk:box({ 0.2, 0.09, 0.05 }, { s * 0.2, 0.15, -0.54 }, nil, "nero")
				hk:box({ 0.12, 0.35, 0.25 }, { s * 0.45, 0.0, -0.05 }, nil, 1)
			end
			-- barba a riccioli e capelli dietro
			hk:box({ 0.86, 1.15, 0.4 }, { 0, -0.85, -0.38 }, nil, 2)
			for i = 0, 2 do
				hk:box({ 0.9, 0.07, 0.42 }, { 0, -0.55 - i * 0.32, -0.39 }, nil, 3)
			end
			hk:box({ 0.95, 0.9, 0.35 }, { 0, -0.25, 0.42 }, nil, 2)
			-- tiara con le corna
			hk:cyl(0.9, 0.95, { 0, 0.88, 0 }, nil, 2)
			hk:cyl(0.1, 1.0, { 0, 0.62, 0 }, nil, 3)
			hk:cyl(0.1, 1.0, { 0, 0.92, 0 }, nil, 3)
			hk:cyl(0.14, 1.08, { 0, 1.32, 0 }, nil, 3)
		end,
		x = function(k, C)
			wingsOn(k, C, 3.0, 1, 2, 58)
		end },
	-- sfinge: corpo di leone, testa umana col copricapo a strisce (nemes)
	sphinx = { L = 2.8, H = 1.25, leg = 1.3, lt = 0.38, nl = 0.45, na = 20, nt = 0.8, hs = 0.95, hshape = "box", sl = 0, ears = "none", eye = 0.05, eyec = 1, tail = "thin", tl = 1.3, ta = -30, tt = 0.12, tuft = true, chest = true, chestc = 1, seat = true,
		hx = function(hk, P)
			hk:box({ 0.17, 0.26, 0.14 }, { 0, -0.05, -0.52 }, nil, 1)
			hk:box({ 0.3, 0.06, 0.05 }, { 0, -0.24, -0.49 }, nil, "marrone_scuro")
			for s = -1, 1, 2 do
				hk:box({ 0.18, 0.08, 0.05 }, { s * 0.18, 0.13, -0.49 }, nil, "nero")
				hk:box({ 0.2, 1.1, 0.5 }, { s * 0.48, -0.3, 0.05 }, nil, 2)
				hk:box({ 0.22, 0.08, 0.52 }, { s * 0.48, -0.1, 0.05 }, nil, 3)
				hk:box({ 0.22, 0.08, 0.52 }, { s * 0.48, -0.45, 0.05 }, nil, 3)
			end
			hk:box({ 1.0, 0.32, 1.05 }, { 0, 0.42, 0.05 }, nil, 2)
			hk:box({ 1.02, 0.08, 1.07 }, { 0, 0.3, 0.05 }, nil, 3)
			hk:box({ 0.8, 1.0, 0.25 }, { 0, -0.25, 0.55 }, nil, 2)
			hk:box({ 0.12, 0.25, 0.1 }, { 0, 0.5, -0.55 }, nil, 3)
			hk:box({ 0.16, 0.45, 0.14 }, { 0, -0.62, -0.42 }, nil, 3)
		end },
	-- bisonte: gobba enorme e pelo folto davanti, testa bassa con barbetta, corna corte
	bison = { L = 3.4, H = 1.9, leg = 1.4, lt = 0.5, foot = "hoof", footc = "nero", nl = 0.2, na = 80, nt = 1.1, hs = 1.0, hshape = "box", sa = -35, sl = 0.4, sw = 0.75, sh = 0.6, snc = 1, nose = false, ears = "side", es = 0.3, horns = "cow", hornc = "nero", tail = "thin", tl = 1.0, ta = -70, tt = 0.1, tuft = true, seat = true,
		hx = function(hk, P)
			hk:box({ 0.5, 0.6, 0.4 }, { 0, -0.7, -0.3 }, nil, 2, "Fabric")
			hk:ball(0.95, { 0, 0.3, 0.05 }, 2, "Fabric")
		end,
		x = function(k, C)
			k:ball(C.H * 1.12, add(C.F, { 0, C.H * 0.38, 0.35 }), 2, "Fabric")
			k:ball(C.H * 1.0, add(C.F, { 0, -0.05, -0.1 }), 2, "Fabric")
		end },
	-- formichiere: muso lunghissimo a tubo, artigli, coda enorme a bandiera, fascia scura sulla spalla
	anteater = { L = 2.6, H = 1.0, leg = 0.9, lt = 0.28, foot = "claw", clawc = "osso", nl = 0.35, na = 60, nt = 0.6, hs = 0.55, sa = -25, sl = 1.3, sw = 0.22, snout = "cyl", snc = 1, nosec = "nero", ears = "round", es = 0.16, tail = "bushy", tl = 1.6, ta = 15, tt = 0.75,
		x = function(k, C)
			segBox(k, add(C.F, { 0, C.H * 0.35, -0.15 }), add(C.F, { 0, -C.H * 0.1, 0.45 }), C.H * 1.04, 0.28, 2)
		end },
	-- castoro: dentoni, coda piatta a paletta
	beaver = { L = 1.6, H = 0.95, leg = 0.35, lt = 0.24, nl = 0, na = 70, hs = 0.72, sl = 0.25, sw = 0.42, sh = 0.3, snc = 1, nosec = "nero", ears = "round", es = 0.18, tail = "none", cute = true,
		hx = function(hk, P)
			hk:box({ 0.16, 0.2, 0.05 }, { 0, -0.34, -0.44 }, nil, "bianco")
		end,
		x = function(k, C)
			k:box({ 0.75, 0.14, 1.2 }, add(C.B, { 0, -C.H * 0.38, C.H * 0.5 + 0.55 }), { -8, 0, 0 }, 2)
		end },
	-- armadillo: guscio a fasce, muso a punta, orecchie lunghe, coda a punta
	armadillo = { L = 1.5, H = 0.85, leg = 0.3, lt = 0.16, foot = "claw", nl = 0.1, na = 60, nt = 0.4, hs = 0.45, sa = -15, sl = 0.42, sw = 0.22, sh = 0.2, nosec = "rosa", ears = "long", es = 0.24, eic = 1, tail = "thin", tl = 0.9, ta = -40, tt = 0.15, stripes = 7, stc = 2,
		x = function(k, C)
			k:ball(C.H * 0.95, add(C.F, { 0, C.H * 0.08, -0.05 }), 2)
			k:ball(C.H * 0.95, add(C.B, { 0, C.H * 0.08, 0.05 }), 2)
		end },
	-- montone / stambecco: corna grosse arrotolate ai lati della testa
	ram = { L = 2.3, H = 1.15, leg = 1.2, lt = 0.24, foot = "hoof", nl = 0.5, na = 45, nt = 0.55, hs = 0.72, hshape = "box", sa = -30, sl = 0.42, sw = 0.4, sh = 0.36, nose = false, ears = "side", es = 0.28, tail = "stub", tt = 0.24, chest = true, chestc = 1, seat = true,
		hx = function(hk, P)
			for s = -1, 1, 2 do
				chain(hk, { { s * 0.2, 0.3, 0.05 }, { s * 0.42, 0.45, 0.28 }, { s * 0.55, 0.15, 0.42 }, { s * 0.55, -0.18, 0.22 }, { s * 0.48, -0.22, -0.05 }, { s * 0.44, -0.02, -0.1 } }, 0.26, 0.1, 2, nil, true)
			end
		end },
	-- manticora: leone con la criniera, ali da pipistrello e coda da scorpione
	manticore = { L = 2.8, H = 1.25, leg = 1.3, lt = 0.38, nl = 0.4, na = 45, nt = 0.8, hs = 1.0, sl = 0.38, sw = 0.5, sh = 0.36, snc = 2, nosec = "marrone_scuro", ears = "round", es = 0.32, ec = 2, mane = "lion", tail = "none", eyec = "rosso", seat = true,
		hx = function(hk, P)
			for s = -1, 1, 2 do
				hk:wedge({ 0.06, 0.16, 0.08 }, { s * 0.13, -0.42, -0.62 }, { 180, 0, 0 }, "bianco")
			end
		end,
		x = function(k, C)
			k:ball(C.H * 0.95, add(C.F, { 0, C.H * 0.15, -C.H * 0.25 }), 2)
			local j = k:joint("Tail", C.T)
			local pts = { { 0, 0, 0 }, { 0, 0.5, 0.5 }, { 0, 1.3, 0.75 }, { 0, 2.0, 0.5 }, { 0, 2.3, -0.1 } }
			chain(j, pts, 0.32, 0.18, 1, nil, true)
			j:ball(0.42, { 0, 2.25, -0.25 }, 3)
			j:wedge({ 0.1, 0.4, 0.25 }, { 0, 2.0, -0.45 }, { 180, 0, 0 }, 3, "Neon")
			local w = lerp(C.F, C.B, 0.3)
			for s = -1, 1, 2 do
				local name = "WingL"
				if s > 0 then
					name = "WingR"
				end
				local wj = k:joint(name, add(w, { s * C.H * 0.3, C.H * 0.4, 0 }))
				local f = wj:at({ 0, 0, 0 }, { 0, 0, s * 35 })
				f:box({ 2.2, 0.14, 0.14 }, { s * 1.1, 0, 0 }, nil, 1)
				f:box({ 2.0, 0.05, 1.1 }, { s * 1.0, -0.02, 0.6 }, { 0, -s * 6, 0 }, 2)
				f:wedge({ 0.1, 0.3, 0.2 }, { s * 2.2, 0.15, 0 }, nil, "osso")
			end
		end },	-- suricato: in piedi sulle zampe dietro, di vedetta, con le macchie scure attorno agli occhi e la coda a terra
	meerkat = { L = 0.5, H = 0.55, F = { 0, 1.3, -0.05 }, B = { 0, 0.6, 0.05 }, leg = 0.42, hipF = 1.28, legB = 0.45, hipB = 0.45, lt = 0.11, ltB = 0.16, foot = "long", fz = -0.2, bz = 0.05, hxF = 0.2, hxB = 0.17, nb = { 0, 1.5, -0.1 }, nl = 0.08, na = 10, nt = 0.32, hs = 0.42, sl = 0.24, sw = 0.16, sh = 0.13, nosec = "nero", ears = "round", es = 0.12, ec = 3, tail = "kanga", T = { 0, 0.45, 0.25 }, tl = 0.75, tt = 0.1, tc = 1, chest = true, cute = true, eye = 0.09,
		hx = function(hk, P)
			for s = -1, 1, 2 do
				hk:ball(0.17, { s * 0.12, 0.06, -0.1 }, "marrone_scuro")
			end
		end },
}

function R.quad(k, p)
	quad(k, pick(Q, p.v))
end


-- ===================================================================== RETTILI E ANFIBI

-- zampa "a gomito in fuori" (lucertole, coccodrilli): dentro il joint, il piede tocca y = -hip
local function sprawlLeg(j, s, hip, sp, lt, P)
	local lc = P.legc or P.bc or 1
	local knee = { s * sp, hip * 0.2, 0 }
	seg(j, { 0, 0, 0 }, knee, lt, lc)
	j:ball(lt * 1.15, knee, lc)
	local fx = s * sp * 1.2
	seg(j, knee, { fx, -hip + lt * 0.3, -lt * 0.2 }, lt * 0.85, lc)
	if P.pads then
		for t = -1, 1 do
			j:ball(lt * 0.75, { fx + t * lt * 0.65, -hip + lt * 0.37, -lt * 0.9 + abs(t) * lt * 0.35 }, P.padc or lc)
		end
	else
		j:box({ lt * 1.7, lt * 0.35, lt * 1.9 }, { fx, -hip + lt * 0.175, -lt * 0.6 }, nil, lc)
	end
end

local function reptile(k, P)
	local L, H = P.L, P.H
	local by = P.by or (H * 0.5 + 0.12)
	local F = { 0, by, -(L - H) / 2 }
	local B = { 0, by, (L - H) / 2 }
	local bc = P.bc or 1
	capsule(k, F, B, H, bc)
	if P.belly then
		seg(k, add(lerp(F, B, 0.1), { 0, -H * 0.12, 0 }), add(lerp(B, F, 0.1), { 0, -H * 0.12, 0 }), H * 0.82, 2)
	end
	-- zampe
	local hip = by - H * 0.1
	local sp = P.sp or H * 0.45
	local lt = P.lt or H * 0.22
	local names = { "LegFL", "LegFR", "LegBL", "LegBR" }
	for i = 1, 4 do
		local s = -1
		if i % 2 == 0 then
			s = 1
		end
		local z = F[3]
		if i > 2 then
			z = B[3]
		end
		local j = k:joint(names[i], { s * H * 0.32, hip, z })
		if P.flippers then
			-- pinna piatta, spinta all'indietro e verso il basso (rettili marini)
			local fl = P.flippers
			if i > 2 then
				fl = fl * 0.8
			end
			local f = j:at({ 0, 0, 0 }, { 0, -s * 35, -s * 18 })
			f:box({ fl, H * 0.12, fl * 0.6 }, { s * fl * 0.5, 0, 0 }, nil, P.bc or 1)
			f:box({ fl * 0.5, H * 0.1, fl * 0.4 }, { s * fl * 1.15, 0, fl * 0.08 }, nil, P.fc or 2)
		else
			sprawlLeg(j, s, hip, sp, lt, P)
		end
	end
	-- testa
	local hs = P.hs
	local hc = P.hc or add(F, { 0, H * 0.06, -H * 0.4 - hs * 0.3 })
	local hk = k:at(hc, { P.sa or 0, 0, 0 })
	if P.hshape == "box" then
		hk:box({ hs * 0.9, hs * 0.7, hs }, { 0, 0, 0 }, nil, bc)
	else
		hk:ball(hs, { 0, 0, 0 }, bc)
	end
	local sl = P.sl or 0
	if sl > 0 then
		hk:box({ P.sw, P.sh, sl + hs * 0.2 }, { 0, -hs * 0.12, -hs * 0.3 - sl / 2 + hs * 0.1 }, nil, P.snc or bc)
		if P.teeth then
			for s = -1, 1, 2 do
				for t = 1, 3 do
					hk:wedge({ 0.05, 0.1, 0.07 }, { s * (P.sw / 2 - 0.02), -hs * 0.12 - P.sh / 2 - 0.04, -hs * 0.3 - sl * t / 3.5 }, { 180, 0, 0 }, "bianco")
				end
			end
		end
	end
	local ed = P.eye or hs * 0.2
	if P.eyetop then
		for s = -1, 1, 2 do
			hk:ball(hs * 0.32, { s * hs * 0.25, hs * 0.3, -hs * 0.1 }, bc)
			hk:ball(ed, { s * hs * 0.3, hs * 0.36, -hs * 0.2 }, P.eyec or "nero")
		end
	else
		eyes(hk, hs * 0.3, hs * 0.12, -hs * 0.36, ed, P.cute, P.eyec)
	end
	k:mark("Head", hc)
	-- coda
	local T = add(B, { 0, 0, H * 0.4 })
	local tl, tt = P.tl, P.tt
	if tl and tl > 0 then
		local j = k:joint("Tail", T)
		local pts = {}
		local n = P.tn or 4
		for i = 0, n do
			local t = i / n
			local y = -(by - 0.06 - tt * 0.4 * (1 - t)) * (1 - (1 - t) * (1 - t))
			pts[#pts + 1] = { sin(t * 3.4) * (P.tw or 0.15) * t, y, t * tl }
		end
		if P.curl then
			pts = {}
			local r = P.curl
			pts[1] = { 0, 0, 0 }
			pts[2] = { 0, -0.05, tl * 0.4 }
			for i = 0, 5 do
				local a = rad(i * 60)
				local rr = r * (1 - i * 0.12)
				pts[#pts + 1] = { 0, -rr + cos(a) * rr - 0.05, tl * 0.4 + sin(a) * rr }
			end
		end
		chain(j, pts, tt, P.tip or 0.06, P.tc or bc, nil, true)
		if P.tailx then
			P.tailx(j, pts)
		end
	end
	-- cresta sul dorso
	if P.ridge then
		for i = 0, P.ridge - 1 do
			local c = lerp(F, B, i / math.max(1, P.ridge - 1))
			local rh = P.rh or 0.2
			k:wedge({ 0.06, rh, rh * 0.9 }, add(c, { 0, H * 0.48 + rh * 0.4, 0 }), nil, P.rc or 2)
		end
	end
	if P.spots then
		local ang = { 60, -60, 100, -100, 25, -25, 140, -140 }
		for i = 1, P.spots do
			local c = lerp(F, B, ((i * 0.618) % 1))
			local a = rad(ang[(i - 1) % #ang + 1])
			k:ball(H * 0.3, add(c, { sin(a) * H * 0.42, cos(a) * H * 0.42, 0 }), P.spc or 2)
		end
	end
	if P.hx then
		P.hx(hk, P)
	end
	if P.x then
		P.x(k, { F = F, B = B, H = H, T = T, hc = hc, by = by })
	end
end

local function turtle(k, P)
	local D = P.D
	local bc = P.bc or 1
	if P.sea then
		-- guscio basso a gradini (tartaruga marina)
		k:cyl(0.3, D * 1.05, { 0, 0.4, 0 }, nil, 2)
		k:cyl(0.3, D, { 0, 0.65, 0 }, nil, 1)
		k:cyl(0.25, D * 0.75, { 0, 0.9, 0 }, nil, 1)
		k:cyl(0.15, D * 0.45, { 0, 1.08, 0 }, nil, 1)
		for i = 0, 4 do
			local a = rad(i * 72)
			k:cyl(0.06, D * 0.2, { sin(a) * D * 0.28, 0.82, cos(a) * D * 0.28 }, nil, 2)
		end
	else
		k:ball(D, { 0, D * 0.5 - 0.05, 0 }, 1)
		k:cyl(0.28, D * 1.04, { 0, D * 0.25, 0 }, nil, 2)
		k:cyl(0.25, D * 0.86, { 0, D * 0.1, 0 }, nil, 2)
		k:cyl(0.12, D * 0.34, { 0, D * 0.96, 0 }, nil, 2)
		for i = 0, 5 do
			local a = rad(i * 60 + 30)
			k:ball(D * 0.24, { sin(a) * D * 0.3, D * 0.45 + D * 0.32, cos(a) * D * 0.3 }, 2)
		end
	end
	-- zampe
	local names = { "LegFL", "LegFR", "LegBL", "LegBR" }
	for i = 1, 4 do
		local s = -1
		if i % 2 == 0 then
			s = 1
		end
		local z = -D * 0.32
		if i > 2 then
			z = D * 0.32
		end
		local hip = 0.45
		if P.sea then
			hip = 0.4
		end
		local j = k:joint(names[i], { s * D * 0.38, hip, z })
		if P.sea then
			local fl = D * 0.5
			if i > 2 then
				fl = D * 0.3
			end
			j:box({ fl, 0.1, fl * 0.42 }, { s * fl * 0.5, -0.2, 0 }, { 0, s * 25, -s * 18 }, bc)
		else
			j:cyl(hip, D * 0.2, { s * 0.08, -hip / 2, 0 }, nil, bc)
			j:cyl(0.1, D * 0.22, { s * 0.08, -hip + 0.05, 0 }, nil, P.footc or 3)
		end
	end
	-- testa e coda
	local hc = { 0, D * 0.35, -D * 0.62 }
	if P.sea then
		hc = { 0, 0.6, -D * 0.62 }
	end
	seg(k, { 0, hc[2] - 0.1, -D * 0.35 }, hc, D * 0.2, bc)
	local hs = D * 0.28
	local hk = k:at(hc, { 0, 0, 0 })
	hk:ball(hs, { 0, 0, -hs * 0.2 }, bc)
	eyes(hk, hs * 0.3, hs * 0.15, -hs * 0.55, hs * 0.18, P.cute)
	hk:box({ hs * 0.6, 0.03, 0.05 }, { 0, -hs * 0.15, -hs * 0.66 }, nil, "nero")
	k:mark("Head", hc)
	local j = k:joint("Tail", { 0, 0.4, D * 0.5 })
	seg(j, { 0, 0, 0 }, { 0, -0.15, D * 0.18 }, D * 0.1, bc)
	if P.seat then
		k:mark("Seat", { 0, D * 1.0, 0 })
	end
end

local function frog(k, P)
	local s0 = P.size
	local bc = P.bc or 1
	local F = { 0, s0 * 0.72, -s0 * 0.2 }
	local B = { 0, s0 * 0.48, s0 * 0.28 }
	capsule(k, F, B, s0 * 0.78, bc)
	k:ball(s0 * 0.66, add(F, { 0, -s0 * 0.12, -s0 * 0.12 }), 2)
	-- testa larga
	local hc = add(F, { 0, s0 * 0.08, -s0 * 0.32 })
	local hk = k:at(hc, { 0, 0, 0 })
	hk:box({ s0 * 0.85, s0 * 0.42, s0 * 0.6 }, { 0, 0, -0.02 }, nil, bc)
	hk:box({ s0 * 0.86, 0.03, s0 * 0.3 }, { 0, -s0 * 0.08, -s0 * 0.16 }, nil, "nero")
	for s = -1, 1, 2 do
		hk:ball(s0 * 0.3, { s * s0 * 0.27, s0 * 0.22, -s0 * 0.08 }, bc)
		hk:ball(s0 * 0.2, { s * s0 * 0.3, s0 * 0.27, -s0 * 0.17 }, P.eyec or "oro")
		hk:ball(s0 * 0.1, { s * s0 * 0.32, s0 * 0.29, -s0 * 0.25 }, "nero")
	end
	k:mark("Head", hc)
	-- zampe davanti
	for s = -1, 1, 2 do
		local name = "LegFL"
		if s > 0 then
			name = "LegFR"
		end
		local hip = s0 * 0.5
		local j = k:joint(name, { s * s0 * 0.3, hip, -s0 * 0.35 })
		seg(j, { 0, 0, 0 }, { s * s0 * 0.12, -hip + 0.04, -s0 * 0.05 }, s0 * 0.12, bc)
		j:box({ s0 * 0.3, 0.06, s0 * 0.25 }, { s * s0 * 0.14, -hip + 0.03, -s0 * 0.12 }, nil, bc)
	end
	-- zampe dietro piegate
	for s = -1, 1, 2 do
		local name = "LegBL"
		if s > 0 then
			name = "LegBR"
		end
		local hip = s0 * 0.42
		local j = k:joint(name, { s * s0 * 0.3, hip, s0 * 0.3 })
		local knee = { s * s0 * 0.42, -hip * 0.4, -s0 * 0.3 }
		local ankle = { s * s0 * 0.48, -hip + 0.08, s0 * 0.15 }
		seg(j, { 0, 0, 0 }, knee, s0 * 0.26, bc)
		j:ball(s0 * 0.26, knee, bc)
		seg(j, knee, ankle, s0 * 0.16, bc)
		j:box({ s0 * 0.38, 0.07, s0 * 0.5 }, { s * s0 * 0.52, -hip + 0.035, -s0 * 0.05 }, nil, bc)
	end
	if P.warts then
		local w = { { 0.25, 0.85, -0.1 }, { -0.25, 0.82, 0.0 }, { 0.12, 0.8, 0.3 }, { -0.15, 0.75, 0.35 }, { 0.32, 0.6, 0.25 }, { -0.33, 0.62, 0.2 }, { 0, 0.92, 0.1 } }
		for i = 1, #w do
			k:ball(s0 * 0.14, { w[i][1] * s0, w[i][2] * s0, w[i][3] * s0 }, 2)
		end
	end
end

local RP = {
	"crocodile",
	crocodile = { L = 4.2, H = 0.95, by = 0.6, lt = 0.28, sp = 0.55, hs = 0.7, hshape = "box", sl = 1.6, sw = 0.5, sh = 0.3, teeth = true, eyetop = true, eyec = "giallo", tl = 3.2, tt = 0.8, tn = 3, ridge = 4, rh = 0.16, rc = 1 },
	-- mosasauro: lucertola marina col muso da coccodrillo, pinne al posto delle zampe e la coda a pinna
	mosasaur = { L = 4.6, H = 1.05, by = 0.8, hs = 0.8, hshape = "box", sl = 1.7, sw = 0.55, sh = 0.34, teeth = true, eyec = "giallo", tl = 3.4, tt = 0.85, tn = 4, tip = 0.12, belly = true, flippers = 1.3, fc = 3, ridge = 5, rh = 0.14, rc = 1,
		hx = function(hk, P)
			hk:box({ P.sw * 0.95, 0.16, P.sl * 0.9 }, { 0, -P.hs * 0.12 - P.sh / 2 - 0.1, -P.hs * 0.3 - P.sl / 2 + 0.05 }, nil, 2)
		end,
		tailx = function(j, pts)
			local e = pts[#pts]
			j:box({ 0.08, 1.1, 0.42 }, add(e, { 0, 0.42, 0.25 }), { 35, 0, 0 }, 1)
			j:box({ 0.08, 0.8, 0.38 }, add(e, { 0, 0.05, 0.45 }), { 100, 0, 0 }, 1)
		end },
	lizard = { L = 1.2, H = 0.42, by = 0.32, lt = 0.11, sp = 0.3, hs = 0.38, sl = 0.24, sw = 0.22, sh = 0.15, tl = 1.6, tt = 0.3, tw = 0.35, belly = true, eye = 0.08 },
	turtle = { turtle = true, sea = true, D = 2.2, cute = true, seat = true },
	tortoise = { turtle = true, D = 1.8, cute = true, seat = true },
	frog = { frog = true, size = 1.2 },
	toad = { frog = true, size = 1.35, warts = true, eyec = "ocra" },
	chameleon = { L = 1.3, H = 0.62, by = 0.75, lt = 0.1, sp = 0.18, hs = 0.5, sl = 0.15, sw = 0.25, sh = 0.2, tl = 0.9, tt = 0.25, curl = 0.35, tip = 0.08,
		hx = function(hk, P)
			hk:wedge({ 0.18, 0.35, 0.45 }, { 0, 0.3, 0.1 }, nil, 1)
			for s = -1, 1, 2 do
				hk:ball(0.24, { s * 0.2, 0.08, -0.1 }, 2)
			end
		end,
		x = function(k, C)
			for i = 0, 3 do
				k:wedge({ 0.05, 0.12, 0.1 }, add(lerp(C.F, C.B, i / 3), { 0, C.H * 0.52, 0 }), nil, 2)
			end
		end },
	komodo = { L = 3.2, H = 1.05, by = 0.75, lt = 0.32, sp = 0.55, hs = 0.75, hshape = "box", sl = 0.6, sw = 0.5, sh = 0.38, tl = 3.0, tt = 0.75, belly = true, eye = 0.12,
		hx = function(hk, P)
			seg(hk, { 0, -0.2, -0.95 }, { 0, -0.22, -1.3 }, 0.05, "giallo")
			for s = -1, 1, 2 do
				seg(hk, { 0, -0.22, -1.3 }, { s * 0.08, -0.22, -1.45 }, 0.04, "giallo")
			end
		end },
	gecko = { L = 0.9, H = 0.38, by = 0.3, lt = 0.1, sp = 0.26, hs = 0.42, sl = 0.12, sw = 0.25, sh = 0.14, eye = 0.15, cute = true, pads = true, tl = 1.0, tt = 0.28, spots = 3, spc = 2 },
	iguana = { L = 1.6, H = 0.55, by = 0.42, lt = 0.14, sp = 0.35, hs = 0.45, hshape = "box", sl = 0.22, sw = 0.3, sh = 0.22, tl = 2.4, tt = 0.4, tw = 0.25, ridge = 9, rh = 0.24, rc = 1, eye = 0.09,
		hx = function(hk, P)
			hk:wedge({ 0.05, 0.3, 0.35 }, { 0, -0.35, -0.15 }, { 180, 0, 0 }, 2)
		end,
		tailx = function(j, pts)
			for i = 2, 4 do
				local a, b = pts[i], pts[i + 1]
				local c = lerp(a, b, 0.5)
				seg(j, lerp(a, c, 0.85), lerp(b, c, 0.85), 0.42 - i * 0.07, 2)
			end
		end },
	salamander = { L = 1.4, H = 0.4, by = 0.3, lt = 0.12, sp = 0.3, hs = 0.42, sl = 0.1, sw = 0.34, sh = 0.15, tl = 1.2, tt = 0.32, tw = 0.3, spots = 8, spc = 2, eye = 0.09 },
	axolotl = { L = 1.3, H = 0.5, by = 0.38, lt = 0.12, sp = 0.3, hs = 0.62, eye = 0.08, cute = true, tl = 1.1, tt = 0.36, tw = 0.1,
		hx = function(hk, P)
			hk:box({ 0.3, 0.025, 0.04 }, { 0, -0.12, -0.3 }, nil, "nero")
			for s = -1, 1, 2 do
				for t = -1, 1, 2 do
					local base = { s * 0.28, 0.08 + t * 0.08, 0.06 }
					local tip = { s * 0.6, 0.15 + t * 0.28, 0.25 }
					seg(hk, base, tip, 0.07, 2)
					hk:ball(0.12, tip, 2)
				end
			end
		end,
		tailx = function(j, pts)
			segBox(j, add(pts[1], { 0, 0.12, 0 }), add(pts[#pts], { 0, 0.08, 0 }), 0.04, 0.2, 2, nil, 0.25)
		end },
}

function R.reptile(k, p)
	local P = pick(RP, p.v)
	if P.turtle then
		turtle(k, P)
	elseif P.frog then
		frog(k, P)
	else
		reptile(k, P)
	end
end

-- ===================================================================== UCCELLI

local function birdLeg(j, len, P, bent)
	local lc = P.legc or 3
	local lt = P.lt or 0.08
	if P.thigh then
		j:ball(P.thigh, { 0, -P.thigh * 0.15, 0 }, P.thc or P.bc or 1)
	end
	local foot = { 0, -len, 0 }
	if bent then
		local knee = { 0, -len * 0.5, -len * 0.08 }
		seg(j, { 0, 0, 0 }, knee, lt, lc)
		j:ball(lt * 1.5, knee, lc)
		foot = { 0, -len * 0.32, len * 0.32 }
		seg(j, knee, foot, lt, lc)
		j:box({ lt * 1.2, lt * 2.5, lt }, add(foot, { 0, -lt, 0 }), nil, lc)
		return
	end
	j:cyl(len, lt, { 0, -len / 2, 0 }, nil, lc)
	local tl = P.toe or lt * 4
	if P.web then
		j:wedge({ tl * 1.1, lt * 0.6, tl * 1.1 }, { 0, -len + lt * 0.3, -tl * 0.45 }, { 0, 180, 0 }, lc)
	else
		for t = -1, 1 do
			j:box({ lt * 0.8, lt * 0.6, tl }, { t * tl * 0.3, -len + lt * 0.3, -tl * 0.42 }, { 0, -t * 28, 0 }, lc)
		end
		j:box({ lt * 0.8, lt * 0.6, tl * 0.55 }, { 0, -len + lt * 0.3, tl * 0.25 }, nil, lc)
	end
end

local function drawBeak(hk, P, hs)
	local bt = P.beak or "cone"
	local bk = P.bk or hs * 0.4
	local bd = P.bd or hs * 0.25
	local c = P.beakc or 3
	local y0 = -hs * 0.05
	local z0 = -hs * 0.38
	if bt == "cone" then
		chain(hk, { { 0, y0, z0 }, { 0, y0 - bk * 0.08, z0 - bk * 0.6 }, { 0, y0 - bk * 0.18, z0 - bk } }, bd, bd * 0.45, c)
	elseif bt == "hook" then
		chain(hk, { { 0, y0 + bd * 0.1, z0 }, { 0, y0, z0 - bk * 0.7 }, { 0, y0 - bk * 0.45, z0 - bk * 0.95 } }, bd, bd * 0.5, c)
	elseif bt == "flat" then
		hk:box({ bd * 1.4, bd * 0.35, bk }, { 0, y0 - bd * 0.1, z0 - bk / 2 + 0.05 }, nil, c)
		hk:box({ bd * 1.3, bd * 0.3, bk * 0.9 }, { 0, y0 - bd * 0.4, z0 - bk / 2 + 0.05 }, nil, c)
	elseif bt == "big" then
		chain(hk, { { 0, y0, z0 + 0.05 }, { 0, y0 - bk * 0.05, z0 - bk * 0.55 }, { 0, y0 - bk * 0.2, z0 - bk } }, bd, bd * 0.5, c)
		hk:ball(bd * 0.5, { 0, y0 - bk * 0.2, z0 - bk }, P.beakc2 or "nero")
	elseif bt == "needle" then
		seg(hk, { 0, y0, z0 }, { 0, y0 - bk * 0.1, z0 - bk }, bd, c)
	elseif bt == "bent" then
		chain(hk, { { 0, y0, z0 }, { 0, y0 - bk * 0.1, z0 - bk * 0.5 }, { 0, y0 - bk * 0.6, z0 - bk * 0.75 } }, bd, bd * 0.6, c)
		hk:ball(bd * 0.6, { 0, y0 - bk * 0.6, z0 - bk * 0.75 }, "nero")
	end
end

local function birdWingFolded(j, s, P, bs)
	local wl = P.wl or bs * 0.9
	local ww = P.ww or bs * 0.55
	local a = (P.bp or 20) + (P.wa or 12)
	local w = j:at({ 0, 0, 0 }, { a, 0, 0 })
	w:box({ 0.08, ww, wl }, { s * 0.03, -ww * 0.25, wl * 0.4 }, nil, P.wc or P.bc or 1)
	w:box({ 0.07, ww * 0.55, wl * 0.6 }, { s * 0.05, -ww * 0.35, wl * 0.75 }, nil, P.wc2 or P.wc or P.bc or 1)
end

local function batWing(j, s, wl, c, c2)
	seg(j, { 0, 0, 0 }, { s * wl * 0.45, wl * 0.25, -0.1 }, 0.08, c)
	seg(j, { s * wl * 0.45, wl * 0.25, -0.1 }, { s * wl, wl * 0.35, 0.05 }, 0.06, c)
	seg(j, { s * wl * 0.45, wl * 0.25, -0.1 }, { s * wl * 0.85, -wl * 0.1, 0.1 }, 0.05, c)
	j:box({ wl * 0.5, wl * 0.45, 0.04 }, { s * wl * 0.28, wl * 0.05, 0 }, { 0, 0, s * 15 }, c2)
	j:box({ wl * 0.45, wl * 0.45, 0.04 }, { s * wl * 0.72, wl * 0.12, 0.03 }, { 0, 0, -s * 10 }, c2)
end

local function birdTail(j, P, bs)
	local tt = P.tail or "short"
	local tl = P.tl or bs * 0.6
	local tc = P.tc or P.bc or 1
	local ta = P.ta or 0
	if tt == "short" then
		local t = j:at({ 0, 0, 0 }, { -ta, 0, 0 })
		t:box({ P.tw or bs * 0.45, 0.07, tl }, { 0, 0, tl / 2 }, nil, tc)
	elseif tt == "fan" or tt == "turkey" then
		local n = P.fn or 7
		local t = j:at({ 0, 0, 0 }, { 20, 0, 0 })
		for i = 1, n do
			local a = -75 + 150 * (i - 1) / (n - 1)
			local ar = rad(a)
			t:box({ tl * 0.3, tl, 0.05 }, { sin(ar) * tl * 0.5, cos(ar) * tl * 0.5, 0 }, { 0, 0, -a }, tc)
			if tt == "fan" then
				t:ball(tl * 0.16, { sin(ar) * tl * 0.88, cos(ar) * tl * 0.88, 0.03 }, P.eyespot or 3)
			else
				t:box({ tl * 0.31, tl * 0.12, 0.06 }, { sin(ar) * tl * 0.85, cos(ar) * tl * 0.85, 0 }, { 0, 0, -a }, 2)
			end
		end
	elseif tt == "long" then
		for i = -1, 1 do
			local t = j:at({ 0, 0, 0 }, { -ta, i * 8, 0 })
			t:box({ bs * 0.16, 0.06, tl * (1 - abs(i) * 0.2) }, { i * bs * 0.1, 0, tl * (1 - abs(i) * 0.2) / 2 }, nil, P.tc or tc, P.tmat)
		end
	elseif tt == "up" then
		for i = -1, 1 do
			local t = j:at({ 0, 0, 0 }, { 0, 0, i * 18 })
			t:box({ 0.08, tl, tl * 0.35 }, { 0, cos(rad(30)) * tl * 0.5, sin(rad(30)) * tl * 0.5 }, { 30, 0, 0 }, tc)
		end
	elseif tt == "fork" then
		for s = -1, 1, 2 do
			local t = j:at({ 0, 0, 0 }, { -ta, s * 14, 0 })
			t:box({ bs * 0.14, 0.05, tl }, { 0, 0, tl / 2 }, nil, tc)
		end
	end
end

local function bird(k, P)
	local bs = P.bs
	local bl = P.bl or 0
	local bpd = P.bp or 20
	local bp = rad(bpd)
	local leg = P.leg
	local bc = P.bc or 1
	local C = { 0, leg + bs * 0.32, 0 }
	local d = { 0, sin(bp) * bl / 2, -cos(bp) * bl / 2 }
	local F = add(C, d)
	local Bk = { C[1] - d[1], C[2] - d[2], C[3] - d[3] }
	if bl < 0.01 then
		k:ball(bs, C, bc)
	else
		capsule(k, F, Bk, bs, bc)
	end
	if P.belly then
		local bb = P.bellys or bs * 0.85
		k:ball(bb, add(lerp(F, C, 0.5), { 0, -bs * 0.08, -(bs - bb) * 0.5 - bs * 0.04 }), P.bellyc or 2)
		if P.bellylong then
			capsule(k, add(F, { 0, 0, -bs * 0.2 }), add(Bk, { 0, 0, -bs * 0.2 }), bs * 0.8, P.bellyc or 2)
		end
	end
	-- zampe
	for s = -1, 1, 2 do
		local name = "LegL"
		if s > 0 then
			name = "LegR"
		end
		local j = k:joint(name, { s * (P.lx or bs * 0.2), leg, C[3] + (P.lz or 0) })
		birdLeg(j, leg, P, P.oneleg and s > 0)
	end
	-- collo e testa
	local na = rad(P.na or 20)
	local nb = add(F, { 0, bs * 0.25, -bs * 0.12 })
	local hs = P.hs
	local hc
	if P.neckPts then
		local pts = { nb }
		for i = 1, #P.neckPts do
			pts[#pts + 1] = add(nb, P.neckPts[i])
		end
		chain(k, pts, P.nt, P.nt * 0.8, P.nc or bc, nil, true)
		hc = add(pts[#pts], P.hoff or { 0, hs * 0.2, -hs * 0.15 })
	else
		local nl = P.nl or 0
		local dir = { 0, cos(na), -sin(na) }
		local ne = add(nb, { 0, dir[2] * nl, dir[3] * nl })
		if nl > 0.05 then
			seg(k, nb, ne, P.nt, P.nc or bc)
		end
		hc = add(ne, { 0, dir[2] * hs * 0.25, dir[3] * hs * 0.25 })
		if P.hc then
			hc = add(C, P.hc)
		end
	end
	local hk = k:at(hc, { P.sa or 0, 0, 0 })
	hk:ball(hs, { 0, 0, 0 }, P.hcol or bc)
	drawBeak(hk, P, hs)
	if P.owl then
		hk:cyl(0.08, hs * 0.9, { 0, 0.02, -hs * 0.3 }, { 90, 0, 0 }, 2)
		for s = -1, 1, 2 do
			hk:cyl(0.06, hs * 0.36, { s * hs * 0.21, hs * 0.08, -hs * 0.36 }, { 90, 0, 0 }, P.eyec or "giallo")
			hk:cyl(0.06, hs * 0.2, { s * hs * 0.21, hs * 0.08, -hs * 0.4 }, { 90, 0, 0 }, "nero")
			hk:ball(hs * 0.06, { s * hs * 0.18, hs * 0.13, -hs * 0.43 }, "bianco")
			hk:wedge({ 0.08, hs * 0.35, hs * 0.25 }, { s * hs * 0.32, hs * 0.5, -hs * 0.05 }, { 0, 0, -s * 15 }, P.hcol or bc)
		end
	else
		eyes(hk, hs * 0.33, hs * 0.12, -hs * 0.32, P.eye or hs * 0.16, P.cute, P.eyec, P.eyem)
	end
	k:mark("Head", hc)
	-- ali
	for s = -1, 1, 2 do
		local name = "WingL"
		if s > 0 then
			name = "WingR"
		end
		local wp = add(lerp(F, C, 0.4), { s * (P.wx or bs * 0.44), bs * 0.18, 0 })
		if P.spread then
			wp = add(lerp(F, C, 0.5), { s * bs * 0.35, bs * 0.25, 0 })
		end
		local j = k:joint(name, wp)
		if P.spread then
			featherWing(j, s, P.wl, P.wc or bc, P.wc2 or 2, P.raise)
		elseif P.membrane then
			batWing(j, s, P.wl, bc, P.wc or 2)
		else
			birdWingFolded(j, s, P, bs)
		end
	end
	-- coda
	if P.tail ~= "none" then
		local j = k:joint("Tail", add(Bk, { 0, -sin(bp) * bs * 0.3, cos(bp) * bs * 0.35 }))
		birdTail(j, P, bs)
	end
	if P.seat then
		k:mark("Seat", add(C, { 0, bs * 0.5, 0 }))
	end
	if P.hx then
		P.hx(hk, P)
	end
	if P.x then
		P.x(k, { F = F, B = Bk, C = C, bs = bs, hc = hc, nb = nb })
	end
end

local BP = {
	"bird",
	bird = { bs = 0.9, bl = 0.25, bp = 20, leg = 0.45, lt = 0.06, hs = 0.6, bk = 0.22, bd = 0.14, wl = 0.75, tl = 0.6, ta = 15, belly = true, cute = true },
	eagle = { bs = 1.3, bl = 0.7, bp = 30, leg = 0.75, lt = 0.13, thigh = 0.5, hs = 0.72, hcol = 2, beak = "hook", bk = 0.42, bd = 0.24, eyec = "giallo", spread = true, raise = 35, wl = 2.6, wc2 = 2, tail = "short", tl = 0.9, tw = 0.7, tc = 2, ta = -10, seat = true, nl = 0.3, na = 30, nt = 0.55,
		hx = function(hk, P)
			hk:box({ 0.5, 0.08, 0.18 }, { 0, 0.22, -0.3 }, { 10, 0, 0 }, 1)
		end },
	owl = { bs = 1.2, bl = 0.25, bp = 75, leg = 0.3, lt = 0.08, thigh = 0.42, hs = 1.0, hc = { 0, 0.85, -0.05 }, owl = true, beak = "hook", bk = 0.14, bd = 0.12, wl = 0.85, ww = 0.55, wa = 0, belly = true, tail = "short", tl = 0.5, ta = -60, eyec = "arancione" },
	penguin = { bs = 1.1, bl = 0.9, bp = 85, leg = 0.2, lt = 0.12, web = true, toe = 0.4, lx = 0.25, hs = 0.78, hc = { 0, 1.0, -0.05 }, bk = 0.3, bd = 0.17, belly = true, bellylong = true, wl = 0.95, ww = 0.32, wa = 8, wx = 0.6, wc2 = 1, tail = "short", tl = 0.3, ta = -40, cute = true },
	chicken = { bs = 1.1, bl = 0.35, bp = 15, leg = 0.55, lt = 0.08, legc = "giallo", nl = 0.3, na = 15, nt = 0.5, hs = 0.6, beakc = "giallo", bk = 0.22, bd = 0.16, wl = 0.8, tail = "up", tl = 0.8, cute = true,
		hx = function(hk, P)
			for i = -1, 1 do
				hk:ball(0.16, { 0, 0.3 + (1 - abs(i)) * 0.06, i * 0.12 }, "rosso")
			end
			hk:ball(0.15, { 0, -0.27, -0.25 }, "rosso")
		end },
	duck = { bs = 1.0, bl = 0.65, bp = 5, leg = 0.32, lt = 0.08, web = true, toe = 0.3, legc = 2, nl = 0.4, na = 5, nt = 0.42, hs = 0.6, beak = "flat", beakc = 2, bk = 0.4, bd = 0.24, wl = 0.9, wc2 = 1, tail = "short", tl = 0.4, ta = 35, cute = true },
	parrot = { bs = 0.9, bl = 0.5, bp = 65, leg = 0.35, lt = 0.07, legc = "grigio_scuro", hs = 0.62, beak = "hook", beakc = "osso", bk = 0.32, bd = 0.26, wl = 0.9, wc = 2, wc2 = 3, tail = "long", tl = 1.5, ta = -70, tc = 1, cute = true,
		hx = function(hk, P)
			for s = -1, 1, 2 do
				hk:ball(0.2, { s * 0.2, 0.05, -0.2 }, "bianco")
			end
		end },
	flamingo = { bs = 1.0, bl = 0.55, bp = 8, leg = 2.4, lt = 0.07, legc = 1, oneleg = true, lx = 0.12, hs = 0.38, nt = 0.18,
		neckPts = { { 0, 0.5, -0.25 }, { 0, 1.0, 0.0 }, { 0, 1.45, 0.05 }, { 0, 1.8, -0.15 } }, hoff = { 0, 0.05, -0.15 },
		beak = "bent", beakc = "rosa_chiaro", bk = 0.45, bd = 0.13, wl = 0.9, wc2 = 2, tail = "short", tl = 0.4, ta = -10 },
	crow = { bs = 0.95, bl = 0.45, bp = 22, leg = 0.45, lt = 0.07, legc = "nero", hs = 0.6, beakc = "grigio_scuro", bk = 0.38, bd = 0.17, wl = 1.0, wc2 = 1, tail = "short", tl = 0.75, ta = 5 },
	pigeon = { bs = 1.0, bl = 0.3, bp = 15, leg = 0.35, lt = 0.07, legc = "rosa", nl = 0.25, na = 25, nt = 0.5, hs = 0.5, beakc = "grigio_scuro", bk = 0.2, bd = 0.11, wl = 0.9, wc2 = 1, tail = "short", tl = 0.6, ta = 0,
		x = function(k, C)
			seg(k, add(C.nb, { 0, 0.1, -0.02 }), add(C.nb, { 0, 0.22, -0.06 }), 0.52, 2)
			for s = -1, 1, 2 do
				k:box({ 0.03, 0.06, 0.4 }, add(C.C, { s * 0.47, 0.15, 0.2 }), { 20, 0, 0 }, "grigio_scuro")
			end
		end },
	swan = { bs = 1.2, bl = 0.9, bp = 0, leg = 0.3, lt = 0.09, web = true, toe = 0.35, legc = "nero", hs = 0.42, nt = 0.25,
		neckPts = { { 0, 0.55, -0.1 }, { 0, 1.15, -0.05 }, { 0, 1.6, -0.25 }, { 0, 1.75, -0.55 } }, hoff = { 0, 0.05, -0.15 },
		beakc = 2, bk = 0.38, bd = 0.15, wl = 1.4, ww = 0.7, wa = -15, wc2 = 1, tail = "short", tl = 0.4, ta = 30,
		hx = function(hk, P)
			hk:ball(0.12, { 0, 0.02, -0.2 }, "nero")
		end },
	peacock = { bs = 1.0, bl = 0.6, bp = 20, leg = 0.75, lt = 0.08, legc = "grigio", nl = 0.6, na = 10, nt = 0.3, hs = 0.45, bk = 0.16, bd = 0.1, beakc = "grigio", wl = 0.9, wc = 1, tail = "fan", fn = 7, tl = 2.6, tc = 2, eyespot = 3,
		hx = function(hk, P)
			seg(hk, { 0, 0.15, 0 }, { 0, 0.45, 0.08 }, 0.03, 1)
			for i = -1, 1 do
				hk:ball(0.1, { i * 0.1, 0.48, 0.08 }, 1)
			end
		end },
	ostrich = { bs = 1.9, bl = 0.6, bp = 10, leg = 2.6, lt = 0.17, legc = 2, thigh = 0.55, thc = 2, toe = 0.6, nl = 2.0, na = 8, nt = 0.24, nc = 2, hs = 0.45, hcol = 2, beak = "flat", beakc = 2, bk = 0.25, bd = 0.2, wl = 1.4, ww = 0.9, wc2 = "bianco", tail = "up", tl = 0.8, tc = "bianco", seat = true, mat = "Fabric" },
	toucan = { bs = 0.95, bl = 0.4, bp = 45, leg = 0.35, lt = 0.07, legc = "azzurro", hs = 0.6, beak = "big", beakc = 2, bk = 0.95, bd = 0.36, wl = 0.9, wc2 = 1, tail = "short", tl = 0.7, ta = -40,
		x = function(k, C)
			k:ball(0.5, add(C.F, { 0, 0.15, -0.35 }), 3)
		end },
	hummingbird = { bs = 0.5, bl = 0.35, bp = 35, leg = 0.45, lt = 0.04, legc = "nero", hs = 0.36, beak = "needle", beakc = "nero", bk = 0.65, bd = 0.04, spread = true, raise = 40, wl = 0.9, wc = 2, wc2 = 2, tail = "fork", tl = 0.4, ta = -20, cute = true,
		x = function(k, C)
			k:ball(0.32, add(C.F, { 0, 0.02, -0.12 }), "rosso")
		end },
	seagull = { bs = 1.0, bl = 0.6, bp = 10, leg = 0.5, lt = 0.07, web = true, toe = 0.3, legc = 3, nl = 0.2, na = 20, nt = 0.45, hs = 0.55, beakc = 3, bk = 0.36, bd = 0.14, wl = 1.3, wc = 2, wc2 = "nero", tail = "short", tl = 0.5, ta = 5,
		hx = function(hk, P)
			hk:ball(0.06, { 0, -0.1, -0.46 }, "rosso")
		end },
	turkey = { bs = 1.5, bl = 0.3, bp = 20, leg = 0.65, lt = 0.1, legc = "rosa", nl = 0.45, na = 20, nt = 0.2, nc = "celeste", hs = 0.42, hcol = "celeste", bk = 0.15, bd = 0.1, beakc = "osso", wl = 1.1, wc2 = 2, tail = "turkey", fn = 7, tl = 1.8, tc = 1,
		hx = function(hk, P)
			chain(hk, { { 0, 0.12, -0.2 }, { 0, -0.05, -0.32 }, { 0, -0.3, -0.3 } }, 0.09, 0.07, "rosso")
			hk:ball(0.16, { 0, -0.25, -0.12 }, "rosso")
		end },
	phoenix = { bs = 1.2, bl = 0.7, bp = 30, leg = 0.8, lt = 0.1, legc = "oro", nl = 0.5, na = 25, nt = 0.45, hs = 0.6, beak = "hook", beakc = "oro", bk = 0.32, bd = 0.2, eyec = "giallo", eyem = "Neon", spread = true, raise = 40, wl = 2.6, wc = 2, wc2 = 3, tail = "long", tl = 2.6, ta = 15, tc = 2, tmat = "Neon", seat = true,
		hx = function(hk, P)
			for i = 0, 2 do
				seg(hk, { 0, 0.2, 0.05 }, { 0, 0.5 + i * 0.05, 0.25 + i * 0.25 }, 0.06, 2, "Neon")
			end
		end,
		x = function(k, C)
			k:fire(C.C, 4, "fuoco")
			k:light(C.C, "fiamma", 14, 2)
		end },
	bat = { bs = 0.7, bl = 0.2, bp = 30, leg = 0.4, lt = 0.05, legc = 2, hs = 0.52, beak = "none", membrane = true, wl = 1.6, wc = 2, tail = "none", cute = true, eyec = "rosso", eyem = "Neon",
		hx = function(hk, P)
			for s = -1, 1, 2 do
				hk:wedge({ 0.06, 0.38, 0.22 }, { s * 0.17, 0.33, 0.0 }, { 0, 0, -s * 12 }, 1)
				hk:wedge({ 0.04, 0.08, 0.05 }, { s * 0.06, -0.22, -0.22 }, { 180, 0, 0 }, "bianco")
			end
			hk:ball(0.16, { 0, -0.05, -0.24 }, 1)
		end },	-- pellicano: becco lunghissimo con la sacca sotto
	pelican = { bs = 1.3, bl = 0.75, bp = 12, leg = 0.5, lt = 0.1, web = true, toe = 0.4, legc = 3, nl = 0.55, na = 10, nt = 0.42, hs = 0.55, beak = "flat", beakc = 3, bk = 1.35, bd = 0.2, wl = 1.4, ww = 0.75, wc2 = "nero", tail = "short", tl = 0.5, ta = 5,
		hx = function(hk, P)
			hk:box({ 0.24, 0.32, 1.0 }, { 0, -0.24, -0.8 }, { -6, 0, 0 }, "pesca")
			hk:ball(0.34, { 0, -0.28, -0.42 }, "pesca")
			hk:box({ 0.12, 0.1, 0.12 }, { 0, -0.05, -1.5 }, { 30, 0, 0 }, "arancione")
		end },
	-- dodo: grassoccio, zampe corte, becco grosso a uncino, alette minuscole, ciuffo di coda
	dodo = { bs = 1.55, bl = 0.35, bp = 25, leg = 0.4, lt = 0.15, legc = "giallo", toe = 0.5, nl = 0.35, na = 25, nt = 0.6, hs = 0.7, beak = "hook", beakc = 3, bk = 0.7, bd = 0.38, wl = 0.55, ww = 0.4, belly = true, tail = "up", tl = 0.55, tc = "bianco", cute = true,
		hx = function(hk, P)
			hk:ball(0.2, { 0, -0.32, -0.88 }, "nero")
		end },
	-- oca: piu' grossa della papera, collo lungo e dritto, becco arancione col pomello, sopracciglia arrabbiate e becco aperto
	goose = { bs = 1.3, bl = 0.8, bp = 12, leg = 0.45, lt = 0.1, web = true, toe = 0.38, legc = 2, hs = 0.52, nt = 0.32,
		neckPts = { { 0, 0.45, -0.12 }, { 0, 0.95, -0.1 }, { 0, 1.3, -0.2 } }, hoff = { 0, 0.1, -0.12 },
		beak = "cone", beakc = 2, bk = 0.42, bd = 0.22, wl = 1.25, ww = 0.7, wc2 = "grigio_chiaro", tail = "up", tl = 0.45, tc = 1,
		hx = function(hk, P)
			hk:ball(0.18, { 0, 0.08, -0.26 }, 2)
			seg(hk, { 0, -0.14, -0.2 }, { 0, -0.3, -0.52 }, 0.12, 2)
			hk:ball(0.1, { 0, -0.15, -0.36 }, "rosa")
			for s = -1, 1, 2 do
				hk:box({ 0.2, 0.05, 0.05 }, { s * 0.17, 0.2, -0.24 }, { 0, 0, s * 25 }, "nero")
			end
		end },
	-- cicogna: bianca con le punte delle ali nere, zampe lunghe e becco lungo dritto rossi
	stork = { bs = 1.05, bl = 0.6, bp = 10, leg = 1.9, lt = 0.08, legc = 3, lx = 0.15, hs = 0.42, nt = 0.24,
		neckPts = { { 0, 0.4, -0.15 }, { 0, 0.8, -0.2 }, { 0, 1.0, -0.35 } }, hoff = { 0, 0.05, -0.12 },
		beak = "cone", beakc = 3, bk = 0.95, bd = 0.15, wl = 1.3, ww = 0.7, wc2 = 2, tail = "short", tl = 0.45, ta = -5 },
	-- avvoltoio: corpo scuro ingobbito, collo e testa calvi e rosa, collare di piume chiare, becco a uncino
	vulture = { bs = 1.45, bl = 0.55, bp = 40, leg = 0.65, lt = 0.13, thigh = 0.5, legc = "grigio", hs = 0.45, hcol = 2, nl = 0.7, na = 60, nt = 0.2, nc = 2,
		beak = "hook", beakc = "osso", bk = 0.36, bd = 0.2, eyec = "nero", wl = 1.7, ww = 1.0, wa = -10, wc2 = "nero", tail = "short", tl = 0.7, ta = -20,
		x = function(k, C)
			k:ball(0.95, add(C.nb, { 0, 0.05, 0.08 }), "beige", "Fabric")
			k:ball(0.7, add(C.nb, { 0, 0.3, -0.05 }), "beige", "Fabric")
		end },
}

function R.bird(k, p)
	local v = p.v
	if v == "griffin" then
		quad(k, { L = 3.0, H = 1.4, leg = 1.6, lt = 0.42, footc = 3, nl = 0.6, na = 40, nt = 0.75, hs = 0.85, hcol = 2, sl = 0, ears = "none",
			tail = "thin", tl = 1.4, ta = -30, tt = 0.12, tuft = true, tuftc = 3, seat = true,
			hx = function(hk, P)
				drawBeak(hk, { beak = "hook", bk = 0.45, bd = 0.28, beakc = "oro" }, 0.85)
				for s = -1, 1, 2 do
					hk:wedge({ 0.06, 0.3, 0.25 }, { s * 0.25, 0.42, 0.2 }, { 0, 0, -s * 15 }, 2)
				end
			end,
			x = function(k2, C)
				k2:ball(C.H * 1.05, add(C.F, { 0, C.H * 0.12, -0.1 }), 2)
				wingsOn(k2, C, 2.8, 2, 3)
			end })
		return
	end
	bird(k, pick(BP, v))
end

-- ===================================================================== CORPI A SEGMENTI (serpenti, anguille, vermi)

-- punti di una curva a S sul terreno, dalla testa (-Z) alla coda (+Z); ogni punto = { x, y, z, diametro }
local function wigglePts(P)
	local n = P.n or 8
	local len, d = P.len, P.d
	local pts = {}
	for i = 0, n do
		local t = i / n
		local dd = d * (1 - t * (P.taper or 0.65))
		if P.fat then
			dd = d * (1 - abs(t - 0.35) * 1.1)
			if dd < d * 0.25 then
				dd = d * 0.25
			end
		end
		local x = sin(t * math.pi * 2 * (P.waves or 1) + (P.phase or 0.6)) * (P.amp or len * 0.1)
		pts[i + 1] = { x, dd * 0.5 + (P.lift or 0), -len * 0.5 + len * t, dd }
	end
	return pts
end

-- disegna il corpo: la prima meta' fissa, la seconda nel joint Tail. Ritorna i punti.
local function segBody(k, pts, P)
	local n = #pts
	local half = math.floor(n / 2)
	local bc = P.bc or 1
	local function col(i)
		if P.alt and i % 2 == 0 then
			return P.alt
		end
		return bc
	end
	local function draw(kk, i, o)
		local a, b = pts[i], pts[i + 1]
		local pa = { a[1] - o[1], a[2] - o[2], a[3] - o[3] }
		local pb = { b[1] - o[1], b[2] - o[2], b[3] - o[3] }
		if P.beads then
			kk:ball(b[4] * 1.1, pb, col(i))
		else
			seg(kk, pa, pb, (a[4] + b[4]) / 2, col(i), P.mat)
			kk:ball(b[4], pb, col(i), P.mat)
		end
		if P.segx then
			P.segx(kk, pa, pb, b[4], i, o)
		end
	end
	for i = 1, half - 1 do
		draw(k, i, { 0, 0, 0 })
	end
	local o = pts[half]
	local j = k:joint("Tail", { o[1], o[2], o[3] })
	for i = half, n - 1 do
		draw(j, i, o)
	end
	return pts
end

-- ===================================================================== PESCI

local function fishTail(j, P, H)
	local tt = P.tail or "fork"
	local fl = P.fl or H * 0.9
	local c = P.tc or P.finc or P.bc or 1
	local tr = P.ftr
	if tt == "fork" or tt == "crescent" then
		local up, dn = fl, fl
		if tt == "crescent" then
			up = fl * 1.15
			dn = fl * 0.7
		end
		local a = rad(P.fa or 45)
		j:box({ 0.08, up, fl * 0.32 }, { 0, cos(a) * up * 0.5, sin(a) * up * 0.5 }, { P.fa or 45, 0, 0 }, c, nil, tr)
		j:box({ 0.08, dn, fl * 0.32 }, { 0, -cos(a) * dn * 0.5, sin(a) * dn * 0.5 }, { -(P.fa or 45), 0, 0 }, c, nil, tr)
	elseif tt == "fluke" then
		for s = -1, 1, 2 do
			j:box({ fl, 0.14, fl * 0.38 }, { s * fl * 0.42, 0, fl * 0.22 }, { 0, -s * 30, 0 }, c)
		end
	elseif tt == "round" then
		j:cyl(0.08, fl, { 0, 0, fl * 0.4 }, { 0, 0, 90 }, c, nil, tr)
	elseif tt == "double" then
		for s = -1, 1, 2 do
			local t = j:at({ 0, 0, 0 }, { 0, s * 22, 0 })
			t:box({ 0.06, fl, fl * 0.9 }, { 0, 0, fl * 0.45 }, { -10, 0, 0 }, c, nil, 0.2)
		end
	end
end

local function fish(k, P)
	local L, H = P.L, P.H
	local bc = P.bc or 1
	local finc = P.finc or bc
	local cy = P.cy or (H * 0.5 + (P.lift or H * 0.18))
	local zF = -L * 0.5 + H * 0.5
	local zM = L * (P.mid or 0.05)
	local zT = L * 0.5
	local F, M, T = { 0, cy, zF }, { 0, cy, zM }, { 0, cy + (P.ty or 0), zT }
	local Q = lerp(M, T, 0.5)
	k:ball(H, F, bc)
	seg(k, F, M, H, bc)
	-- coda affusolata: tratti sempre piu' stretti con una sfera a ogni giunto
	local steps = { 1, 0.8, 0.6, 0.42 }
	for i = 1, 3 do
		local a = lerp(M, T, (i - 1) / 3)
		local b = lerp(M, T, i / 3)
		k:ball(H * steps[i], a, bc)
		seg(k, a, b, H * steps[i + 1], bc)
	end
	if P.belly then
		local o = { 0, -H * 0.18, -H * 0.04 }
		k:ball(H * 0.78, add(F, o), P.bellyc or 2)
		seg(k, add(F, o), add(M, o), H * 0.78, P.bellyc or 2)
	end
	-- occhi e bocca
	eyes(k, H * 0.34, cy + H * (P.eyey or 0.12), zF - H * 0.33, P.eye or H * 0.14, P.cute, P.eyec)
	if P.mouth ~= false then
		k:box({ H * 0.42, 0.04, H * 0.2 }, { 0, cy - H * 0.14, zF - H * 0.42 }, nil, "nero")
	end
	-- pinne
	if P.dh then
		local dz = P.dz or zM - H * 0.2
		if P.dbox then
			k:box({ 0.08, P.dh, P.dl }, { 0, cy + H * 0.42 + P.dh / 2, dz }, { -12, 0, 0 }, finc, nil, P.ftr)
		else
			k:wedge({ 0.1, P.dh, P.dl }, { 0, cy + H * 0.42 + P.dh / 2, dz }, nil, finc)
		end
	end
	if P.ps then
		local ps = P.ps
		for s = -1, 1, 2 do
			k:box({ ps, 0.07, ps * 0.5 }, { s * (H * 0.42 + ps * 0.35), cy - H * 0.22 - ps * 0.12, zF + H * 0.45 }, { 0, -s * 30, -s * (P.pa or 25) }, finc, nil, P.ftr)
		end
	end
	if P.anal then
		k:wedge({ 0.08, P.anal, P.anal * 1.2 }, { 0, cy - H * 0.36 - P.anal / 2, lerp(M, T, 0.35)[3] }, { 0, 0, 180 }, finc)
	end
	local j = k:joint("Tail", T)
	fishTail(j, P, H)
	k:mark("Head", F)
	if P.seat then
		k:mark("Seat", { 0, cy + H * 0.5, zF * 0.2 })
	end
	if P.x then
		P.x(k, { F = F, M = M, T = T, Q = Q, cy = cy, H = H, L = L, zF = zF })
	end
end

local function rings(k, C, list, d, col)
	for i = 1, #list do
		local z = list[i]
		k:cyl(0.14, d, { 0, C.cy, z }, { 90, 0, 0 }, col)
	end
end

local FP = {
	"fish",
	fish = { L = 2.2, H = 0.9, belly = true, dh = 0.35, dl = 0.5, dbox = true, ps = 0.4, anal = 0.2, tail = "fork", fl = 0.8, cute = true },
	goldfish = { L = 1.7, H = 1.05, mid = -0.05, dh = 0.45, dl = 0.45, dbox = true, ps = 0.35, tail = "double", fl = 1.2, eye = 0.24, cute = true, finc = 2, tc = 1, ftr = 0.2 },
	shark = { L = 5.5, H = 1.35, belly = true, dh = 1.1, dl = 1.0, ps = 1.2, pa = 30, anal = 0.3, tail = "crescent", fl = 1.6, eye = 0.14, mouth = false, seat = true,
		x = function(k, C)
			seg(k, C.F, add(C.F, { 0, 0.12, -0.75 }), 0.9, 1)
			k:ball(0.9, add(C.F, { 0, 0.12, -0.75 }), 1)
			for i = 0, 2 do
				k:box({ 0.02, 0.4, 0.05 }, { C.H * 0.47, C.cy, C.zF + 0.5 + i * 0.16 }, nil, "grigio_scuro")
				k:box({ 0.02, 0.4, 0.05 }, { -C.H * 0.47, C.cy, C.zF + 0.5 + i * 0.16 }, nil, "grigio_scuro")
			end
			k:box({ 0.6, 0.05, 0.3 }, { 0, C.cy - C.H * 0.3, C.zF - 0.3 }, nil, "nero")
			for i = -1, 1, 2 do
				k:wedge({ 0.05, 0.12, 0.08 }, { i * 0.2, C.cy - C.H * 0.3 - 0.06, C.zF - 0.42 }, { 180, 0, 0 }, "bianco")
			end
		end },
	whale = { L = 12, H = 3.6, belly = true, dh = 0.5, dl = 1.2, ps = 2.4, pa = 30, tail = "fluke", fl = 3.0, eye = 0.3, seat = true,
		x = function(k, C)
			k:box({ 2.6, 0.08, 1.2 }, { 0, C.cy - C.H * 0.18, C.zF - C.H * 0.38 }, { 15, 0, 0 }, "nero")
			k:cyl(0.12, 0.35, { 0, C.cy + C.H * 0.5, C.zF + 0.6 }, nil, "nero")
			for i = -2, 2 do
				k:box({ 0.06, 0.06, 3.0 }, { i * 0.4, C.cy - C.H * 0.49, C.zF + 1.3 }, nil, 2)
			end
		end },
	dolphin = { L = 3.6, H = 1.0, belly = true, dh = 0.6, dl = 0.6, ps = 0.6, tail = "fluke", fl = 1.0, cute = true, seat = true, mouth = false,
		x = function(k, C)
			seg(k, { 0, C.cy - 0.12, C.zF - 0.3 }, { 0, C.cy - 0.18, C.zF - 0.85 }, 0.32, 1)
			k:ball(0.32, { 0, C.cy - 0.18, C.zF - 0.85 }, 1)
		end },
	orca = { L = 5.2, H = 1.6, belly = true, bellyc = "bianco", eyey = 0.18, dh = 1.4, dl = 0.7, ps = 1.0, tail = "fluke", fl = 1.5, mouth = false, seat = true,
		x = function(k, C)
			for s = -1, 1, 2 do
				k:ball(0.7, { s * C.H * 0.36, C.cy + 0.2, C.zF + 0.4 }, "bianco")
			end
			k:ball(0.9, { 0, C.cy + C.H * 0.3, C.zF + 2.2 }, "grigio")
		end },
	piranha = { L = 1.4, H = 1.0, mid = -0.08, belly = true, dh = 0.35, dl = 0.4, ps = 0.3, anal = 0.25, tail = "fork", fl = 0.65, mouth = false, eyec = "rosso",
		x = function(k, C)
			k:box({ 0.5, 0.2, 0.3 }, { 0, C.cy - 0.32, C.zF - 0.38 }, { -15, 0, 0 }, 1)
			for i = -1, 1 do
				k:wedge({ 0.06, 0.1, 0.06 }, { i * 0.13, C.cy - 0.17, C.zF - 0.5 }, nil, "bianco")
			end
		end },
	swordfish = { L = 3.6, H = 0.85, belly = true, dh = 1.0, dl = 0.9, ps = 0.6, tail = "crescent", fl = 1.2, mouth = false,
		x = function(k, C)
			seg(k, { 0, C.cy, C.zF - 0.3 }, { 0, C.cy + 0.05, C.zF - 2.2 }, 0.1, 3)
		end },
	pufferfish = { L = 1.5, H = 1.4, mid = -0.45, dh = 0.2, dl = 0.25, dbox = true, ps = 0.3, tail = "round", fl = 0.55, eye = 0.28, cute = true, mouth = false,
		x = function(k, C)
			local c = { 0, C.cy, C.zF }
			local dirs = { { 0, 1, 0 }, { 0.7, 0.7, 0 }, { -0.7, 0.7, 0 }, { 1, 0, 0.2 }, { -1, 0, 0.2 }, { 0.6, -0.6, 0.3 }, { -0.6, -0.6, 0.3 }, { 0, 0.6, 0.8 }, { 0, -0.6, 0.8 }, { 0.7, 0.3, 0.6 }, { -0.7, 0.3, 0.6 } }
			for i = 1, #dirs do
				local d = dirs[i]
				local l = sqrt(d[1] * d[1] + d[2] * d[2] + d[3] * d[3])
				seg(k, add(c, { d[1] / l * 0.62, d[2] / l * 0.62, d[3] / l * 0.62 }), add(c, { d[1] / l * 0.9, d[2] / l * 0.9, d[3] / l * 0.9 }), 0.06, 2)
			end
			k:cyl(0.08, 0.18, { 0, C.cy - 0.1, C.zF - 0.7 }, { 90, 0, 0 }, "rosa")
		end },
	clownfish = { L = 1.7, H = 0.8, dh = 0.3, dl = 0.55, dbox = true, ps = 0.3, tail = "round", fl = 0.6, cute = true, mouth = false,
		x = function(k, C)
			rings(k, C, { C.zF + 0.1, C.M[3] + 0.05 }, C.H * 1.03, 2)
			k:cyl(0.12, C.H * 0.45, { 0, C.cy, C.T[3] - 0.15 }, { 90, 0, 0 }, 2)
		end },
	salmon = { L = 2.6, H = 0.8, belly = true, dh = 0.35, dl = 0.45, ps = 0.35, anal = 0.2, tail = "fork", fl = 0.8,
		x = function(k, C)
			for i = 0, 5 do
				k:ball(0.1, { 0.35 * ((i % 2) * 2 - 1) * 0.9, C.cy + 0.22, C.zF + 0.3 + i * 0.25 }, "nero")
			end
			k:wedge({ 0.06, 0.12, 0.14 }, { 0, C.cy + C.H * 0.25, C.T[3] - 0.45 }, nil, 1)
		end },
	tuna = { L = 3.0, H = 1.05, belly = true, dh = 0.4, dl = 0.5, ps = 0.6, pa = 15, anal = 0.3, tail = "crescent", fl = 1.0, fa = 55,
		x = function(k, C)
			for i = 0, 3 do
				local z = C.Q[3] + i * 0.2
				k:box({ 0.04, 0.1, 0.1 }, { 0, C.cy + 0.22 - i * 0.03, z }, nil, "giallo")
				k:box({ 0.04, 0.1, 0.1 }, { 0, C.cy - 0.22 + i * 0.03, z }, nil, "giallo")
			end
		end },
	narwhal = { L = 5.0, H = 1.4, belly = true, dh = 0.2, dl = 0.8, ps = 0.7, tail = "fluke", fl = 1.4, mouth = false, seat = true,
		x = function(k, C)
			chain(k, { { -0.1, C.cy + 0.1, C.zF - 0.55 }, { -0.12, C.cy + 0.25, C.zF - 1.8 }, { -0.14, C.cy + 0.4, C.zF - 3.0 } }, 0.2, 0.06, 2)
			for i = 0, 5 do
				local s = (i % 2) * 2 - 1
				k:ball(0.25, { s * 0.6, C.cy + 0.25, C.zF + 0.5 + i * 0.5 }, "grigio_scuro")
			end
		end },	-- squalo martello: la testa larga a T con gli occhi in punta
	hammerhead = { L = 5.5, H = 1.3, belly = true, dh = 1.3, dl = 1.0, ps = 1.2, pa = 30, anal = 0.3, tail = "crescent", fl = 1.6, eye = 0.02, mouth = false, seat = true,
		x = function(k, C)
			local hp = add(C.F, { 0, 0.05, -0.85 })
			seg(k, C.F, hp, 0.75, 1)
			k:box({ 2.7, 0.3, 0.75 }, hp, nil, 1)
			k:box({ 2.4, 0.06, 0.6 }, add(hp, { 0, -0.15, 0.02 }), nil, 2)
			for s = -1, 1, 2 do
				k:ball(0.42, add(hp, { s * 1.35, 0, 0 }), 1)
				k:ball(0.2, add(hp, { s * 1.5, 0.06, -0.08 }), "nero")
				for i = 0, 2 do
					k:box({ 0.02, 0.4, 0.05 }, { s * C.H * 0.47, C.cy, C.zF + 0.5 + i * 0.16 }, nil, "grigio_scuro")
				end
			end
			k:box({ 0.6, 0.05, 0.25 }, { 0, C.cy - C.H * 0.33, C.zF - 0.35 }, nil, "nero")
		end },
	-- pesce lanterna degli abissi: testone scuro, bocca enorme piena di denti, esca luminosa sulla fronte
	anglerfish = { L = 2.2, H = 1.7, mid = -0.25, dh = 0.3, dl = 0.4, dbox = true, ps = 0.35, tail = "fork", fl = 0.7, eye = 0.14, eyey = 0.22, mouth = false,
		x = function(k, C)
			local m = add(C.F, { 0, -C.H * 0.12, -C.H * 0.4 })
			k:box({ C.H * 0.8, C.H * 0.3, 0.3 }, m, nil, "nero")
			k:box({ C.H * 0.88, 0.2, 0.55 }, add(m, { 0, -C.H * 0.19, -0.05 }), { -12, 0, 0 }, 1)
			for i = -2, 2 do
				k:wedge({ 0.06, 0.24, 0.08 }, add(m, { i * 0.27, C.H * 0.08, -0.17 }), { 180, 0, 0 }, "bianco")
				k:wedge({ 0.06, 0.24, 0.08 }, add(m, { i * 0.27 + 0.13, -C.H * 0.09, -0.2 }), nil, "bianco")
			end
			local lure = add(C.F, { 0, C.H * 0.75, -C.H * 0.85 })
			chain(k, { add(C.F, { 0, C.H * 0.42, -0.1 }), add(C.F, { 0, C.H * 0.95, -0.45 }), lure }, 0.08, 0.05, 1, nil, true)
			k:ball(0.34, lure, 3, "Neon")
			k:light(lure, 3, 10, 1.5)
		end },
	-- pesce volante: pesce snello con le pinne pettorali lunghissime aperte come ali
	flying_fish = { L = 2.0, H = 0.62, belly = true, dh = 0.25, dl = 0.35, dbox = true, tail = "fork", fl = 0.75, fa = 40, cute = true,
		x = function(k, C)
			for s = -1, 1, 2 do
				local w = k:at({ s * C.H * 0.42, C.cy + 0.08, C.zF + 0.4 }, { 0, 0, -s * 8 })
				w:box({ 1.7, 0.05, 0.75 }, { s * 0.8, 0, 0.35 }, { 0, -s * 22, 0 }, 2, nil, 0.2)
				for i = 0, 2 do
					w:box({ 1.6, 0.08, 0.06 }, { s * 0.75, 0.02, 0.12 + i * 0.25 }, { 0, -s * 22, 0 }, 1)
				end
				k:box({ 0.55, 0.04, 0.35 }, { s * 0.42, C.cy - 0.18, C.M[3] + 0.45 }, { 0, -s * 25, 0 }, 2, nil, 0.2)
			end
		end },
	-- pesce sega: squalo piatto con la sega dentata davanti
	sawfish = { L = 4.4, H = 0.9, belly = true, dh = 0.8, dl = 0.8, ps = 1.0, pa = 15, tail = "crescent", fl = 1.1, mouth = false,
		x = function(k, C)
			local a = add(C.F, { 0, -0.05, -0.35 })
			local L2 = 2.3
			k:box({ 0.5, 0.09, L2 }, add(a, { 0, 0, -L2 / 2 }), nil, 3)
			for s = -1, 1, 2 do
				for i = 0, 6 do
					k:box({ 0.2, 0.06, 0.07 }, add(a, { s * 0.32, 0, -0.3 - i * 0.31 }), nil, "bianco")
				end
				k:box({ 0.7, 0.07, 0.35 }, { s * 0.55, C.cy - 0.25, C.zF + 0.2 }, { 0, -s * 25, 0 }, 1)
			end
		end },
}

-- pesce luna (mola): un grande disco piatto con le pinne altissime sopra e sotto e la "coda" a frangia
local function sunfish(k)
	local cy = 1.95
	k:cyl(0.75, 2.1, { 0, cy, 0.15 }, { 0, 0, 90 }, 1)
	k:cyl(0.6, 2.4, { 0, cy, 0.1 }, { 0, 0, 90 }, 1)
	k:cyl(0.79, 1.3, { 0, cy - 0.35, 0.05 }, { 0, 0, 90 }, 2)
	k:box({ 0.14, 1.2, 0.7 }, { 0, cy + 1.45, 0.75 }, { -15, 0, 0 }, 1)
	k:box({ 0.14, 1.2, 0.7 }, { 0, cy - 1.45, 0.75 }, { 15, 0, 0 }, 1)
	for s = -1, 1, 2 do
		k:ball(0.34, { s * 0.36, cy + 0.3, -0.75 }, "bianco")
		k:ball(0.18, { s * 0.46, cy + 0.3, -0.8 }, "nero")
		k:box({ 0.08, 0.45, 0.25 }, { s * 0.42, cy - 0.05, -0.2 }, { 0, s * 20, 0 }, 1)
	end
	k:cyl(0.15, 0.32, { 0, cy - 0.15, -1.1 }, { 90, 0, 0 }, "nero")
	local j = k:joint("Tail", { 0, cy, 1.2 })
	j:box({ 0.12, 2.0, 0.35 }, { 0, 0, 0.12 }, nil, 1)
	for i = -1, 1 do
		j:ball(0.42, { 0, i * 0.7, 0.32 }, 1)
	end
	k:mark("Head", { 0, cy, -0.8 })
end

-- sogliola (pesce piatto): un ovale schiacciato sdraiato sul fondo, frangia di pinna tutto intorno, tutti e due gli occhi sopra
local function flatfish(k)
	local cy = 0.2
	k:cyl(0.32, 1.7, { 0, cy, -0.35 }, nil, 1)
	k:cyl(0.32, 1.7, { 0, cy, 0.3 }, nil, 1)
	k:cyl(0.08, 2.05, { 0, cy - 0.06, -0.35 }, nil, 2)
	k:cyl(0.08, 2.05, { 0, cy - 0.06, 0.3 }, nil, 2)
	local spots = { { 0.4, -0.1 }, { -0.35, 0.25 }, { 0.15, 0.55 }, { -0.2, -0.45 }, { 0.5, 0.45 } }
	for i = 1, #spots do
		k:cyl(0.04, 0.3, { spots[i][1], cy + 0.17, spots[i][2] }, nil, 2)
	end
	-- occhi sporgenti tutti e due sul lato di sopra, un po' storti
	local E = { { 0.28, -0.85 }, { -0.05, -0.68 } }
	for i = 1, 2 do
		k:ball(0.28, { E[i][1], cy + 0.24, E[i][2] }, "bianco")
		k:ball(0.15, { E[i][1], cy + 0.33, E[i][2] - 0.04 }, "nero")
	end
	k:box({ 0.32, 0.06, 0.08 }, { 0.12, cy, -1.2 }, { 0, 25, 0 }, "nero")
	local j = k:joint("Tail", { 0, cy, 1.1 })
	j:box({ 0.9, 0.06, 0.6 }, { 0, 0, 0.3 }, nil, 2)
	j:box({ 0.4, 0.2, 0.3 }, { 0, 0, 0.0 }, nil, 1)
	k:mark("Head", { 0, cy, -0.8 })
end

local function manta(k)
	local cy = 0.5
	k:ball(1.0, { 0, cy, 0 }, 1)
	seg(k, { 0, cy, -0.2 }, { 0, cy, 0.8 }, 0.9, 1)
	for s = -1, 1, 2 do
		local name = "WingL"
		if s > 0 then
			name = "WingR"
		end
		local j = k:joint(name, { s * 0.4, cy, 0.1 })
		j:box({ 2.4, 0.18, 1.5 }, { s * 1.0, 0, 0.1 }, { 0, -s * 30, 0 }, 1)
		j:box({ 1.4, 0.12, 0.9 }, { s * 2.1, 0.05, 0.45 }, { 0, -s * 50, -s * 6 }, 1)
		j:box({ 2.2, 0.06, 1.3 }, { s * 1.0, -0.1, 0.1 }, { 0, -s * 30, 0 }, 2)
		k:box({ 0.18, 0.2, 0.7 }, { s * 0.35, cy - 0.05, -0.75 }, { 0, s * 12, 0 }, 1)
		k:ball(0.14, { s * 0.42, cy + 0.12, -0.45 }, "nero")
	end
	local j = k:joint("Tail", { 0, cy, 1.1 })
	seg(j, { 0, 0, 0 }, { 0, 0.1, 2.2 }, 0.08, 1)
	j:wedge({ 0.06, 0.25, 0.3 }, { 0, 0.15, 0.2 }, nil, 1)
	k:box({ 0.6, 0.04, 0.06 }, { 0, cy - 0.2, -0.5 }, nil, "nero")
	k:mark("Head", { 0, cy, -0.5 })
	k:mark("Seat", { 0, cy + 0.5, 0.1 })
end

local function seahorse(k)
	local pts = { { 0, 0.2, 0.3 }, { 0, 0.12, 0.05 }, { 0, 0.25, -0.12 }, { 0, 0.45, 0.0 }, { 0, 0.6, 0.25 }, { 0, 0.95, 0.3 } }
	local j = k:joint("Tail", { 0, 0.95, 0.3 })
	local rel = {}
	for i = #pts, 1, -1 do
		rel[#rel + 1] = { pts[i][1], pts[i][2] - 0.95, pts[i][3] - 0.3 }
	end
	chain(j, rel, 0.3, 0.1, 1, nil, true)
	seg(k, { 0, 0.95, 0.3 }, { 0, 1.5, 0.15 }, 0.45, 1)
	k:ball(0.55, { 0, 1.25, 0.1 }, 1)
	k:ball(0.45, { 0, 1.15, -0.02 }, 2)
	k:ball(0.42, { 0, 1.6, 0.12 }, 1)
	local hc = { 0, 1.85, 0.0 }
	k:ball(0.42, hc, 1)
	seg(k, hc, { 0, 1.72, -0.5 }, 0.16, 1)
	k:cyl(0.06, 0.18, { 0, 1.72, -0.52 }, { 90, 0, 0 }, "nero")
	eyes(k, 0.17, 1.9, -0.1, 0.12, true)
	for i = 0, 2 do
		k:wedge({ 0.04, 0.16, 0.1 }, { 0, 2.08, 0.08 + i * 0.08 - 0.08 }, nil, 2)
	end
	k:box({ 0.04, 0.35, 0.25 }, { 0, 1.3, 0.42 }, { -10, 0, 0 }, 2, nil, 0.2)
	for i = 0, 3 do
		k:cyl(0.08, 0.5 - i * 0.04, { 0, 1.1 + i * 0.18, 0.15 - i * 0.02 }, nil, 2)
	end
	k:mark("Head", hc)
end

local function eel(k)
	local pts = wigglePts({ n = 8, len = 4.2, d = 0.45, amp = 0.35, waves = 1, taper = 0.6, lift = 0.05 })
	segBody(k, pts, { bc = 1,
		segx = function(kk, a, b, d, i)
			if i > 1 then
				segBox(kk, add(a, { 0, d * 0.45, 0 }), add(b, { 0, d * 0.45, 0 }), 0.04, 0.18, 2)
			end
		end })
	local h = pts[1]
	local hk = k:at({ h[1], h[2] + 0.02, h[3] - 0.2 }, { 0, 0, 0 })
	hk:ball(0.5, { 0, 0, 0 }, 1)
	hk:box({ 0.34, 0.2, 0.4 }, { 0, -0.05, -0.25 }, nil, 1)
	hk:box({ 0.3, 0.03, 0.3 }, { 0, -0.1, -0.3 }, nil, "nero")
	eyes(hk, 0.15, 0.1, -0.28, 0.09, false, "giallo")
	k:mark("Head", { h[1], h[2], h[3] - 0.2 })
end

function R.fish(k, p)
	local v = p.v
	if v == "manta" then
		manta(k)
	elseif v == "seahorse" then
		seahorse(k)
	elseif v == "eel" then
		eel(k)
	elseif v == "sunfish" then
		sunfish(k)
	elseif v == "flatfish" then
		flatfish(k)
	else
		fish(k, pick(FP, v))
	end
end

-- ===================================================================== CREATURE MARINE

local LEG4 = { "LegFL", "LegFR", "LegBL", "LegBR" }

-- polpo / kraken: sc = scala, raised = quanti tentacoli alzati
local function octopus(k, sc, raised, P)
	local bc = 1
	local h = 1.0 * sc
	k:ball(1.3 * sc, { 0, h + 0.2 * sc, 0.1 * sc }, bc)
	k:ball(1.15 * sc, { 0, h + 0.75 * sc, 0.45 * sc }, bc)
	k:ball(0.9 * sc, { 0, h + 1.2 * sc, 0.75 * sc }, bc)
	for s = -1, 1, 2 do
		k:ball(0.42 * sc, { s * 0.38 * sc, h + 0.25 * sc, -0.4 * sc }, "bianco")
		k:box({ 0.22 * sc, 0.08 * sc, 0.1 * sc }, { s * 0.42 * sc, h + 0.25 * sc, -0.6 * sc }, nil, P.eyec or "nero", P.eyem)
	end
	k:mark("Head", { 0, h + 0.3 * sc, -0.3 * sc })
	-- 8 tentacoli: due per ogni joint (il motore li muove come zampe)
	for q = 1, 4 do
		local sx = -1
		if q % 2 == 0 then
			sx = 1
		end
		local sz = -1
		if q > 2 then
			sz = 1
		end
		local jp = { sx * 0.3 * sc, h * 0.75, sz * 0.25 * sc }
		local j = k:joint(LEG4[q], jp)
		for t = 0, 1 do
			local ang = rad(sx * (25 + t * 45))
			if sz > 0 then
				ang = rad(sx * (115 + t * 45))
			end
			local dx, dz = sin(ang), -cos(ang)
			local up = (q + t) <= raised + 1 and raised > 0 and t == 0
			local pts
			if up then
				pts = { { 0, 0, 0 }, { dx * 1.0 * sc, -0.4 * sc, dz * 1.0 * sc }, { dx * 1.6 * sc, 1.2 * sc, dz * 1.6 * sc }, { dx * 1.3 * sc, 2.6 * sc, dz * 1.3 * sc }, { dx * 0.8 * sc, 3.0 * sc, dz * 0.8 * sc } }
			else
				pts = { { 0, 0, 0 }, { dx * 0.7 * sc, -h + 0.16 * sc, dz * 0.7 * sc }, { dx * 1.5 * sc, -h + 0.1 * sc, dz * 1.5 * sc }, { dx * 2.0 * sc, -h + 0.35 * sc, dz * 2.0 * sc } }
			end
			chain(j, pts, 0.34 * sc, 0.1 * sc, bc, nil, up)
		end
	end
end

local function claw(j, s, len, size, c)
	-- braccio in avanti e pinza aperta, dal joint verso -Z
	local e = { s * len * 0.35, -len * 0.1, -len * 0.55 }
	local w = { s * len * 0.4, 0, -len }
	seg(j, { 0, 0, 0 }, e, size * 0.3, c)
	j:ball(size * 0.35, e, c)
	seg(j, e, w, size * 0.32, c)
	j:ball(size * 0.7, w, c)
	local pk = j:at(add(w, { 0, 0, -size * 0.2 }), { 0, 0, 0 })
	pk:box({ size * 0.3, size * 0.22, size * 0.9 }, { 0, size * 0.18, -size * 0.45 }, { 18, 0, 0 }, c)
	pk:box({ size * 0.26, size * 0.2, size * 0.75 }, { 0, -size * 0.15, -size * 0.38 }, { -15, 0, 0 }, c)
end

local function crabLegs(k, hip, span, zs, lt, c, per)
	for q = 1, 4 do
		local s = -1
		if q % 2 == 0 then
			s = 1
		end
		local zz = zs[1]
		if q > 2 then
			zz = zs[2]
		end
		local j = k:joint(LEG4[q], { s * span * 0.4, hip, zz })
		for t = 0, (per or 2) - 1 do
			local dz = (t - 0.5) * 0.35 * span
			if per == 1 then
				dz = 0
			end
			local knee = { s * span * 0.45, hip * 0.35, dz * 1.3 }
			local foot = { s * span * 0.75, -hip, dz * 1.6 }
			seg(j, { 0, 0, dz * 0.5 }, knee, lt, c)
			seg(j, knee, foot, lt * 0.8, c)
		end
	end
end

local SEA = {}

function SEA.octopus(k)
	octopus(k, 1, 0, {})
end

function SEA.kraken(k)
	octopus(k, 2.3, 3, { eyec = "giallo", eyem = "Neon" })
end

function SEA.squid(k)
	chain(k, { { 0, 1.05, 0.1 }, { 0, 1.9, 0.25 }, { 0, 2.8, 0.4 } }, 0.85, 0.35, 1, nil, true)
	k:ball(0.35, { 0, 2.8, 0.4 }, 1)
	for s = -1, 1, 2 do
		k:wedge({ 0.5, 0.06, 0.6 }, { s * 0.32, 2.55, 0.37 }, { 0, 0, s * -10 }, 1)
	end
	k:ball(0.8, { 0, 0.9, 0 }, 1)
	for s = -1, 1, 2 do
		k:ball(0.34, { s * 0.3, 0.95, -0.2 }, "bianco")
		k:ball(0.18, { s * 0.35, 0.95, -0.33 }, "nero")
	end
	k:mark("Head", { 0, 0.95, -0.2 })
	for q = 1, 4 do
		local s = -1
		if q % 2 == 0 then
			s = 1
		end
		local sz = -1
		if q > 2 then
			sz = 1
		end
		local j = k:joint(LEG4[q], { s * 0.15, 0.65, sz * 0.15 })
		for t = 0, 1 do
			local ang = rad(s * (20 + t * 50 + (sz > 0 and 90 or 0)))
			local dx, dz = sin(ang), -cos(ang)
			chain(j, { { 0, 0, 0 }, { dx * 0.35, -0.4, dz * 0.35 }, { dx * 0.6, -0.6, dz * 0.6 } }, 0.16, 0.08, 2)
		end
	end
	for s = -1, 1, 2 do
		chain(k, { { s * 0.1, 0.6, -0.2 }, { s * 0.4, 0.15, -0.9 }, { s * 0.5, 0.15, -1.6 } }, 0.08, 0.06, 2)
		k:box({ 0.2, 0.12, 0.4 }, { s * 0.52, 0.12, -1.75 }, nil, 2)
	end
end

function SEA.crab(k)
	k:cyl(0.5, 1.6, { 0, 0.8, 0 }, nil, 1)
	k:ball(1.2, { 0, 0.85, 0.05 }, 1)
	k:cyl(0.08, 1.62, { 0, 0.6, 0 }, nil, 2)
	for s = -1, 1, 2 do
		seg(k, { s * 0.22, 1.1, -0.45 }, { s * 0.28, 1.45, -0.55 }, 0.08, 1)
		k:ball(0.2, { s * 0.28, 1.5, -0.55 }, "nero")
		local name = "ArmL"
		if s > 0 then
			name = "ArmR"
		end
		local j = k:joint(name, { s * 0.6, 0.85, -0.5 })
		claw(j, s, 0.9, 0.55, 1)
	end
	k:box({ 0.3, 0.04, 0.05 }, { 0, 0.85, -0.66 }, nil, "nero")
	crabLegs(k, 0.62, 1.45, { -0.15, 0.3 }, 0.13, 1)
	k:mark("Head", { 0, 1.0, -0.6 })
end

function SEA.lobster(k)
	capsule(k, { 0, 0.6, -0.5 }, { 0, 0.62, 0.3 }, 0.7, 1)
	k:ball(0.45, { 0, 0.62, -0.9 }, 1)
	for s = -1, 1, 2 do
		k:ball(0.14, { s * 0.18, 0.78, -1.05 }, "nero")
		chain(k, { { s * 0.08, 0.7, -1.1 }, { s * 0.35, 1.4, -1.5 }, { s * 0.7, 1.3, 0.2 } }, 0.05, 0.03, 2)
		local name = "ArmL"
		if s > 0 then
			name = "ArmR"
		end
		local j = k:joint(name, { s * 0.3, 0.6, -0.75 })
		claw(j, s, 1.1, 0.6, 1)
	end
	local j = k:joint("Tail", { 0, 0.6, 0.6 })
	for i = 0, 3 do
		j:cyl(0.32, 0.62 - i * 0.08, { 0, -i * 0.05, i * 0.3 }, { 90, 0, 0 }, 1)
	end
	for i = -1, 1 do
		local t = j:at({ 0, -0.2, 1.15 }, { 0, i * 30, 0 })
		t:box({ 0.28, 0.06, 0.45 }, { 0, 0, 0.2 }, nil, 2)
	end
	crabLegs(k, 0.5, 1.2, { -0.3, 0.15 }, 0.08, 1, 1)
	k:mark("Head", { 0, 0.7, -0.9 })
end

function SEA.jellyfish(k)
	local y = 2.3
	k:ball(1.7, { 0, y, 0 }, 1, nil, 0.3)
	k:cyl(0.3, 1.75, { 0, y - 0.5, 0 }, nil, 1, nil, 0.3)
	k:ball(0.8, { 0, y + 0.1, 0 }, 2, "Neon")
	for i = 0, 7 do
		local a = rad(i * 45)
		local x, z = sin(a) * 0.75, cos(a) * 0.75
		chain(k, { { x, y - 0.6, z }, { x * 1.1 + 0.1, y - 1.4, z * 1.1 }, { x * 0.9 - 0.1, 0.1, z * 0.9 } }, 0.06, 0.04, 1, nil, false)
	end
	for i = 0, 3 do
		local a = rad(i * 90 + 45)
		k:box({ 0.18, 1.5, 0.06 }, { sin(a) * 0.2, y - 1.3, cos(a) * 0.2 }, { 0, i * 90 + 45, 0 }, 2, nil, 0.2)
	end
	eyes(k, 0.3, y - 0.05, -0.8, 0.16, true)
	k:light({ 0, y, 0 }, 2, 10, 1)
	k:mark("Head", { 0, y, 0 })
end

function SEA.starfish(k)
	-- stella in piedi (come un personaggio): due punte fanno da gambe
	local c = { 0, 1.3, 0 }
	k:cyl(0.45, 1.0, c, { 90, 0, 0 }, 1)
	local function arm(kk, ang, o)
		local a = rad(ang)
		local dx, dy = sin(a), cos(a)
		kk:box({ 0.55, 0.85, 0.42 }, { o[1] + dx * 0.55, o[2] + dy * 0.55, o[3] }, { 0, 0, -ang }, 1)
		kk:box({ 0.34, 0.6, 0.36 }, { o[1] + dx * 1.1, o[2] + dy * 1.1, o[3] }, { 0, 0, -ang }, 1)
		kk:ball(0.12, { o[1] + dx * 0.8, o[2] + dy * 0.8, o[3] - 0.2 }, 2)
	end
	arm(k, 0, c)
	local ja = k:joint("ArmL", { -0.3, 1.4, 0 })
	arm(ja, -72, { 0.3, -0.1, 0 })
	local jb = k:joint("ArmR", { 0.3, 1.4, 0 })
	arm(jb, 72, { -0.3, -0.1, 0 })
	local jl = k:joint("LegL", { -0.2, 1.1, 0 })
	arm(jl, -150, { 0.2, 0.2, 0 })
	local jr = k:joint("LegR", { 0.2, 1.1, 0 })
	arm(jr, 150, { -0.2, 0.2, 0 })
	eyes(k, 0.16, 1.55, -0.24, 0.16, true)
	k:box({ 0.3, 0.05, 0.05 }, { 0, 1.25, -0.24 }, nil, "nero")
	k:mark("Head", { 0, 1.5, -0.2 })
end

function SEA.shrimp(k)
	local pts = {}
	for i = 0, 6 do
		local a = rad(-20 + i * 30)
		pts[#pts + 1] = { 0, 0.75 + cos(a) * 0.55, -0.3 + sin(a) * 0.75, 0.62 - i * 0.07 }
	end
	segBody(k, pts, { bc = 1, alt = 2 })
	local h = pts[1]
	k:ball(0.6, h, 1)
	k:wedge({ 0.08, 0.15, 0.5 }, { 0, h[2] + 0.25, h[3] - 0.15 }, { 0, 180, 0 }, 1)
	for s = -1, 1, 2 do
		k:ball(0.14, { s * 0.2, h[2] + 0.15, h[3] - 0.2 }, "nero")
		chain(k, { { s * 0.1, h[2] + 0.1, h[3] - 0.25 }, { s * 0.3, h[2] + 0.9, h[3] - 0.9 }, { s * 0.5, h[2] + 0.4, h[3] - 1.6 } }, 0.04, 0.025, 2)
	end
	local t = pts[#pts]
	for i = -1, 1 do
		k:box({ 0.22, 0.05, 0.38 }, { i * 0.15, t[2] - 0.1, t[3] - 0.15 }, { 0, i * 25, 0 }, 2)
	end
	crabLegs(k, 0.45, 0.9, { -0.4, 0.0 }, 0.05, 2, 1)
	k:mark("Head", h)
end

function SEA.snail(k)
	k:cyl(0.7, 1.5, { 0, 1.0, 0.25 }, { 0, 0, 90 }, 2)
	k:cyl(0.76, 1.0, { 0, 1.08, 0.3 }, { 0, 0, 90 }, 3)
	k:cyl(0.82, 0.55, { 0, 1.14, 0.36 }, { 0, 0, 90 }, 2)
	k:cyl(0.86, 0.2, { 0, 1.18, 0.4 }, { 0, 0, 90 }, 3)
	capsule(k, { 0, 0.22, -0.7 }, { 0, 0.22, 0.2 }, 0.44, 1)
	local j = k:joint("Tail", { 0, 0.2, 0.3 })
	seg(j, { 0, 0, 0 }, { 0, -0.05, 0.8 }, 0.32, 1)
	j:ball(0.3, { 0, -0.05, 0.8 }, 1)
	seg(k, { 0, 0.22, -0.7 }, { 0, 0.65, -0.95 }, 0.4, 1)
	k:ball(0.42, { 0, 0.7, -0.98 }, 1)
	for s = -1, 1, 2 do
		seg(k, { s * 0.1, 0.85, -1.0 }, { s * 0.25, 1.35, -1.1 }, 0.07, 1)
		k:ball(0.15, { s * 0.25, 1.38, -1.1 }, "nero")
	end
	k:box({ 0.18, 0.03, 0.04 }, { 0, 0.62, -1.19 }, nil, "nero")
	k:mark("Head", { 0, 0.7, -1.0 })
end

local function pinniped(k, sc, walrus)
	local bc = 1
	capsule(k, { 0, 0.62 * sc, -0.5 * sc }, { 0, 0.42 * sc, 0.6 * sc }, 0.95 * sc, bc)
	local j0 = k:joint("Tail", { 0, 0.35 * sc, 1.0 * sc })
	seg(j0, { 0, 0, 0 }, { 0, -0.05 * sc, 0.5 * sc }, 0.5 * sc, bc)
	for s = -1, 1, 2 do
		j0:box({ 0.45 * sc, 0.06 * sc, 0.55 * sc }, { s * 0.2 * sc, -0.25 * sc, 0.75 * sc }, { 0, -s * 25, 0 }, 2)
	end
	seg(k, { 0, 0.75 * sc, -0.6 * sc }, { 0, 1.25 * sc, -0.85 * sc }, 0.65 * sc, bc)
	local hc = { 0, 1.35 * sc, -0.95 * sc }
	k:ball(0.68 * sc, hc, bc)
	k:ball(0.4 * sc, add(hc, { 0, -0.1 * sc, -0.3 * sc }), 2)
	k:ball(0.12 * sc, add(hc, { 0, 0.02 * sc, -0.5 * sc }), "nero")
	eyes(k, 0.18 * sc, hc[2] + 0.12 * sc, hc[3] - 0.27 * sc, 0.13 * sc, not walrus)
	for s = -1, 1, 2 do
		local name = "LegFL"
		if s > 0 then
			name = "LegFR"
		end
		local j = k:joint(name, { s * 0.38 * sc, 0.45 * sc, -0.55 * sc })
		j:box({ 0.2 * sc, 0.5 * sc, 0.3 * sc }, { s * 0.12 * sc, -0.2 * sc, 0 }, { 0, 0, s * 20 }, bc)
		j:box({ 0.35 * sc, 0.05 * sc, 0.4 * sc }, { s * 0.22 * sc, -0.43 * sc, -0.12 * sc }, nil, 2)
		for t = 0, 1 do
			k:box({ 0.4 * sc, 0.015 * sc, 0.015 * sc }, add(hc, { s * 0.3 * sc, -0.1 * sc - t * 0.06 * sc, -0.42 * sc }), { 0, 0, s * (t * 20 - 10) }, "bianco")
		end
		if walrus then
			k:ball(0.32 * sc, add(hc, { s * 0.14 * sc, -0.15 * sc, -0.3 * sc }), 2)
			chain(k, { add(hc, { s * 0.1 * sc, -0.25 * sc, -0.35 * sc }), add(hc, { s * 0.13 * sc, -0.7 * sc, -0.4 * sc }), add(hc, { s * 0.12 * sc, -1.0 * sc, -0.3 * sc }) }, 0.12 * sc, 0.07 * sc, "osso")
		end
	end
	k:mark("Head", hc)
	k:mark("Seat", { 0, 1.0 * sc, 0.2 * sc })
end

function SEA.seal(k)
	pinniped(k, 1.1, false)
end

function SEA.walrus(k)
	pinniped(k, 1.6, true)
end

function SEA.clam(k)
	k:cyl(0.35, 1.8, { 0, 0.2, 0 }, nil, 1)
	k:ball(0.9, { 0, 0.42, 0.05 }, "rosa_chiaro")
	k:ball(0.45, { 0, 0.62, -0.25 }, "bianco", "Glass")
	eyes(k, 0.2, 0.6, -0.3, 0.13, true)
	local j = k:joint("Jaw", { 0, 0.4, 0.85 })
	local t = j:at({ 0, 0, 0 }, { 40, 0, 0 })
	t:cyl(0.3, 1.8, { 0, 0.1, -0.85 }, nil, 1)
	for i = -2, 2 do
		t:box({ 0.08, 0.06, 1.6 }, { 0, 0.27, -0.85 }, { 0, i * 30, 0 }, 2)
	end
	k:mark("Head", { 0, 0.6, -0.3 })
end

-- nautilo: conchiglia a spirale con le strisce tigrate, cappuccio e tanti tentacoli davanti
function SEA.nautilus(k)
	local cy = 1.2
	k:cyl(0.7, 2.3, { 0, cy, 0.25 }, { 0, 0, 90 }, 1)
	k:cyl(1.1, 2.1, { 0, cy, 0.25 }, { 0, 0, 90 }, 1)
	k:cyl(1.35, 1.7, { 0, cy, 0.25 }, { 0, 0, 90 }, 1)
	k:cyl(1.48, 1.1, { 0, cy, 0.25 }, { 0, 0, 90 }, 1)
	-- strisce che girano sul dorso della conchiglia
	for i = 0, 5 do
		local a = rad(-20 + i * 36)
		local r = 1.15
		k:box({ 0.74, 0.07, 0.36 }, { 0, cy + sin(a) * r, 0.25 + cos(a) * r }, { 90 - deg(a), 0, 0 }, 2)
	end
	-- ombelico della spirale sui due lati
	for s = -1, 1, 2 do
		k:cyl(0.06, 0.8, { s * 0.73, cy + 0.05, 0.3 }, { 0, 0, 90 }, 2)
		k:cyl(0.08, 0.4, { s * 0.76, cy + 0.1, 0.35 }, { 0, 0, 90 }, 3)
	end
	-- cappuccio, occhi e corpo che esce dall'apertura
	k:ball(1.05, { 0, cy + 0.15, -0.75 }, 3)
	k:ball(0.95, { 0, cy - 0.4, -0.8 }, 3)
	for s = -1, 1, 2 do
		k:ball(0.3, { s * 0.42, cy - 0.1, -0.95 }, "nero")
	end
	k:mark("Head", { 0, cy, -0.9 })
	-- tentacoli (quattro per lato, nei joint delle zampe davanti: il motore li muove)
	for s = -1, 1, 2 do
		local name = "LegFL"
		if s > 0 then
			name = "LegFR"
		end
		local j = k:joint(name, { s * 0.15, cy - 0.55, -1.0 })
		for t = 0, 3 do
			local dx = s * (0.05 + t * 0.2)
			chain(j, { { 0, 0, 0 }, { dx * 0.6, -0.25, -0.5 }, { dx, -cy + 0.55, -0.9 }, { dx * 1.2, -cy + 0.75, -1.35 } }, 0.13, 0.06, 3)
		end
	end
end

-- paguro: granchio nascosto in una conchiglia a spirale, una chela grande e una piccola
function SEA.hermit(k)
	k:ball(1.5, { 0, 1.0, 0.45 }, 2)
	k:ball(1.1, { 0.12, 1.65, 0.75 }, 2)
	k:ball(0.75, { 0.18, 2.1, 0.92 }, 2)
	k:ball(0.45, { 0.2, 2.42, 1.0 }, 2)
	k:ball(0.22, { 0.2, 2.62, 1.02 }, 3)
	k:cyl(0.12, 1.5, { 0, 1.0, 0.45 }, { 90, 0, 0 }, 3)
	k:cyl(0.12, 1.12, { 0.12, 1.65, 0.75 }, { 90, 0, 0 }, 3)
	k:cyl(0.1, 1.2, { 0, 0.95, -0.32 }, { 90, 0, 0 }, "nero")
	k:ball(0.85, { 0, 0.8, -0.45 }, 1)
	for s = -1, 1, 2 do
		seg(k, { s * 0.18, 1.05, -0.7 }, { s * 0.26, 1.5, -0.8 }, 0.08, 1)
		k:ball(0.2, { s * 0.26, 1.55, -0.8 }, "nero")
		local name = "ArmL"
		if s > 0 then
			name = "ArmR"
		end
		local j = k:joint(name, { s * 0.4, 0.75, -0.7 })
		if s > 0 then
			claw(j, s, 0.9, 0.7, 1)
		else
			claw(j, s, 0.6, 0.38, 1)
		end
	end
	crabLegs(k, 0.6, 1.4, { -0.45, -0.1 }, 0.12, 1, 1)
	k:mark("Head", { 0, 1.0, -0.8 })
end

-- lamantino: corpo grosso a sigaro, muso largo coi baffi, pinnette davanti e coda a paletta tonda
function SEA.manatee(k)
	capsule(k, { 0, 0.8, -0.6 }, { 0, 0.72, 1.0 }, 1.55, 1)
	k:ball(1.15, { 0, 0.85, -1.55 }, 1)
	k:ball(0.85, { 0, 0.68, -1.95 }, 2)
	for s = -1, 1, 2 do
		k:ball(0.12, { s * 0.15, 0.85, -2.33 }, "nero")
		k:ball(0.13, { s * 0.38, 1.05, -1.95 }, "nero")
		for t = 0, 1 do
			k:box({ 0.35, 0.02, 0.02 }, { s * 0.42, 0.6 - t * 0.08, -2.15 }, { 0, s * 20, s * (t * 20 - 10) }, "bianco")
		end
		local name = "LegFL"
		if s > 0 then
			name = "LegFR"
		end
		local j = k:joint(name, { s * 0.65, 0.55, -0.9 })
		j:box({ 0.2, 0.6, 0.4 }, { s * 0.12, -0.25, -0.05 }, { 0, 0, s * 25 }, 1)
	end
	local j = k:joint("Tail", { 0, 0.62, 1.7 })
	j:cyl(0.16, 1.7, { 0, -0.05, 0.8 }, nil, 1)
	k:mark("Head", { 0, 0.85, -1.6 })
	k:mark("Seat", { 0, 1.55, 0.2 })
end

-- riccio di mare: palla scura coperta di aculei lunghi in tutte le direzioni
function SEA.urchin(k)
	local c = { 0, 0.85, 0 }
	k:ball(1.6, c, 1)
	for j = 0, 2 do
		local lat = rad(-12 + j * 32)
		for i = 0, 7 do
			local lon = rad(i * 45 + j * 22.5)
			local d = { cos(lat) * sin(lon), sin(lat), cos(lat) * cos(lon) }
			seg(k, add(c, { d[1] * 0.6, d[2] * 0.6, d[3] * 0.6 }), add(c, { d[1] * 1.55, d[2] * 1.55, d[3] * 1.55 }), 0.08, 2)
		end
	end
	for i = 0, 3 do
		local lon = rad(i * 90)
		local d = { 0.45 * sin(lon), 0.9, 0.45 * cos(lon) }
		seg(k, add(c, { d[1] * 0.6, d[2] * 0.6, d[3] * 0.6 }), add(c, { d[1] * 1.6, d[2] * 1.6, d[3] * 1.6 }), 0.08, 2)
	end
	seg(k, c, add(c, { 0, 1.6, 0 }), 0.08, 2)
	k:mark("Head", add(c, { 0, 0, -0.8 }))
end

function R.sea(k, p)
	local list = { "octopus", "squid", "crab", "lobster", "jellyfish", "starfish", "shrimp", "snail", "kraken", "seal", "walrus", "clam" }
	local f = SEA[p.v]
	if not f then
		f = SEA[list[1]]
	end
	f(k)
end

-- ===================================================================== SERPENTI E VERMI

local function snakeHead(k, h, d, P, dir)
	local hd = d * (P.hsz or 1.35)
	local hk = k:at({ h[1], h[2] + (P.hy or 0), h[3] }, { P.hp or 0, 0, 0 })
	hk:ball(hd, { 0, 0, 0 }, P.hcol or P.bc or 1)
	hk:box({ hd * 0.75, hd * 0.5, hd * 0.6 }, { 0, -hd * 0.1, -hd * 0.42 }, nil, P.hcol or P.bc or 1)
	eyes(hk, hd * 0.3, hd * 0.18, -hd * 0.38, P.eye or hd * 0.2, P.cute, P.eyec, P.eyem)
	if P.tongue then
		seg(hk, { 0, -hd * 0.15, -hd * 0.7 }, { 0, -hd * 0.15, -hd * 1.0 }, 0.04, "rosso")
		for s2 = -1, 1, 2 do
			seg(hk, { 0, -hd * 0.15, -hd * 1.0 }, { s2 * 0.06, -hd * 0.15, -hd * 1.15 }, 0.035, "rosso")
		end
	end
	k:mark("Head", h)
	return hk, hd
end

local SN = {}

function SN.snake(k)
	local pts = wigglePts({ n = 8, len = 4.2, d = 0.42, amp = 0.45, waves = 1, taper = 0.75 })
	pts[1][2] = 0.4
	pts[2][2] = 0.28
	segBody(k, pts, { bc = 1, alt = nil })
	for i = 2, 7, 2 do
		local q = pts[i]
		k:box({ q[4] * 0.6, 0.04, q[4] * 0.5 }, { q[1], q[2] + q[4] * 0.49, q[3] + 0.2 }, nil, 2)
	end
	snakeHead(k, add(pts[1], { 0, 0, -0.15 }), 0.42, { tongue = true, eyec = "giallo" })
end

function SN.cobra(k)
	local pts = { { 0, 1.75, -0.7, 0.36 }, { 0, 1.35, -0.6, 0.38 }, { 0, 0.9, -0.48, 0.4 }, { 0, 0.45, -0.3, 0.42 }, { 0, 0.22, 0.05, 0.42 }, { 0.55, 0.2, 0.35, 0.4 }, { 0.35, 0.2, 0.9, 0.35 }, { -0.4, 0.18, 0.85, 0.3 }, { -0.65, 0.16, 0.25, 0.24 }, { -0.35, 0.12, -0.15, 0.16 } }
	segBody(k, pts, { bc = 1 })
	k:cyl(0.1, 1.25, { 0, 1.4, -0.52 }, { 80, 0, 0 }, 1)
	k:cyl(0.11, 0.7, { 0, 1.38, -0.58 }, { 80, 0, 0 }, 2)
	k:cyl(0.12, 0.35, { 0, 1.38, -0.6 }, { 80, 0, 0 }, 1)
	snakeHead(k, { 0, 1.8, -0.82 }, 0.36, { tongue = true, eyec = "nero", hp = -10 })
end

function SN.python(k)
	local pts = wigglePts({ n = 8, len = 5.2, d = 0.65, amp = 0.6, waves = 1, taper = 0.7 })
	segBody(k, pts, { bc = 1 })
	for i = 1, 8 do
		local q = pts[i]
		k:ball(q[4] * 0.55, { q[1], q[2] + q[4] * 0.3, q[3] }, 2)
	end
	snakeHead(k, add(pts[1], { 0, 0.02, -0.2 }), 0.65, { tongue = true, eyec = "oro", hsz = 1.15 })
end

function SN.worm(k)
	local pts = wigglePts({ n = 9, len = 2.4, d = 0.42, amp = 0.25, waves = 1, taper = 0.25 })
	segBody(k, pts, { bc = 1, beads = true })
	local q = pts[4]
	k:cyl(0.22, q[4] * 1.25, { q[1], q[2], q[3] }, { 90, 0, 0 }, 2)
	local h = pts[1]
	k:ball(0.5, h, 1)
	eyes(k, 0.12, h[2] + 0.1, h[3] - 0.22, 0.1, true)
	k:box({ 0.14, 0.03, 0.04 }, { 0, h[2] - 0.05, h[3] - 0.25 }, nil, "nero")
	k:mark("Head", h)
end

function SN.centipede(k)
	local pts = wigglePts({ n = 9, len = 3.4, d = 0.4, amp = 0.25, waves = 1, taper = 0.3, lift = 0.15 })
	segBody(k, pts, { bc = 1, alt = 2, beads = true,
		segx = function(kk, a, b, d, i, o)
			for s2 = -1, 1, 2 do
				segBox(kk, b, { b[1] + s2 * 0.42, -o[2], b[3] - 0.05 }, 0.05, 0.05, 2)
			end
		end })
	local h = pts[1]
	k:ball(0.48, h, 1)
	eyes(k, 0.15, h[2] + 0.1, h[3] - 0.18, 0.1, false)
	for s2 = -1, 1, 2 do
		chain(k, { { s2 * 0.1, h[2] + 0.15, h[3] - 0.15 }, { s2 * 0.3, h[2] + 0.5, h[3] - 0.5 }, { s2 * 0.45, h[2] + 0.55, h[3] - 0.85 } }, 0.04, 0.03, 2)
		k:wedge({ 0.05, 0.08, 0.2 }, { s2 * 0.12, h[2] - 0.12, h[3] - 0.25 }, { 0, 180, 0 }, 3)
	end
	k:mark("Head", h)
end

function SN.caterpillar(k)
	local pts = wigglePts({ n = 7, len = 2.8, d = 0.55, amp = 0.2, waves = 0.8, taper = 0.25, lift = 0.08 })
	segBody(k, pts, { bc = 1, alt = 2, beads = true,
		segx = function(kk, a, b, d, i, o)
			kk:cyl(0.12, 0.12, { b[1], -o[2] + 0.06, b[3] }, nil, 3)
		end })
	local h = add(pts[1], { 0, 0.15, -0.1 })
	k:ball(0.7, h, 1)
	eyes(k, 0.16, h[2] + 0.08, h[3] - 0.3, 0.14, true)
	k:box({ 0.18, 0.03, 0.04 }, { 0, h[2] - 0.12, h[3] - 0.34 }, nil, "nero")
	for s2 = -1, 1, 2 do
		seg(k, { s2 * 0.12, h[2] + 0.3, h[3] - 0.05 }, { s2 * 0.22, h[2] + 0.65, h[3] - 0.15 }, 0.04, "nero")
		k:ball(0.1, { s2 * 0.22, h[2] + 0.66, h[3] - 0.15 }, 3)
	end
	k:mark("Head", h)
end

function SN.eel_land(k)
	local pts = wigglePts({ n = 8, len = 4.4, d = 0.55, amp = 0.55, waves = 1.2, taper = 0.7 })
	segBody(k, pts, { bc = 1,
		segx = function(kk, a, b, d, i)
			kk:wedge({ 0.04, 0.25, 0.4 }, { b[1], b[2] + d * 0.55, b[3] }, nil, 2)
		end })
	local hk, hd = snakeHead(k, add(pts[1], { 0, 0.05, -0.2 }), 0.55, { eyec = "giallo", eyem = "Neon", hsz = 1.2 })
	for s2 = -1, 1, 2 do
		hk:box({ 0.04, 0.25, 0.3 }, { s2 * hd * 0.5, 0, hd * 0.25 }, { 0, s2 * 20, 0 }, 2)
	end
	hk:box({ hd * 0.7, 0.03, hd * 0.4 }, { 0, -hd * 0.2, -hd * 0.5 }, nil, "nero")
end

function SN.hydra_neck(k)
	local pts = { { 0, 4.6, -0.9, 0.55 }, { 0, 4.3, -0.4, 0.6 }, { 0, 3.5, -0.1, 0.7 }, { 0, 2.6, -0.5, 0.8 }, { 0, 1.7, -0.6, 0.9 }, { 0, 0.9, -0.2, 1.0 }, { 0, 0.3, 0.2, 1.1 } }
	segBody(k, pts, { bc = 1,
		segx = function(kk, a, b, d, i)
			kk:wedge({ 0.08, 0.3, 0.3 }, add(b, { 0, 0, d * 0.5 }), { -60, 0, 0 }, 2)
		end })
	k:cyl(0.3, 1.8, { 0, 0.15, 0.2 }, nil, 1)
	local hc = { 0, 4.75, -1.2 }
	local hk = k:at(hc, { -10, 0, 0 })
	hk:box({ 0.8, 0.6, 0.9 }, { 0, 0, 0 }, nil, 1)
	hk:box({ 0.6, 0.3, 0.8 }, { 0, 0.05, -0.75 }, nil, 1)
	hk:box({ 0.55, 0.18, 0.75 }, { 0, -0.25, -0.65 }, { -12, 0, 0 }, 1)
	for s2 = -1, 1, 2 do
		hk:ball(0.18, { s2 * 0.3, 0.2, -0.35 }, "giallo", "Neon")
		chain(hk, { { s2 * 0.25, 0.3, 0.2 }, { s2 * 0.45, 0.6, 0.6 }, { s2 * 0.5, 0.7, 1.0 } }, 0.16, 0.06, 2)
		for t = 0, 1 do
			hk:wedge({ 0.06, 0.14, 0.08 }, { s2 * 0.24, -0.12, -0.75 - t * 0.3 }, { 180, 0, 0 }, "bianco")
		end
	end
	k:mark("Head", hc)
end

function R.snake(k, p)
	local f = SN[p.v]
	if not f then
		f = SN.snake
	end
	f(k)
end

-- ===================================================================== INSETTI E RAGNI

local function bugLeg(j, s, y, span, dz, lt, c, hi)
	local knee = { s * span * 0.45, (hi or 0.2), dz * 0.6 }
	local foot = { s * span, -y, dz }
	seg(j, { 0, 0, 0 }, knee, lt, c)
	seg(j, knee, foot, lt * 0.8, c)
end

local function bug(k, P)
	local y = P.y
	local hs, ts = P.hs, P.ts
	local bc = P.bc or 1
	local lc = P.legc or "nero"
	local T = { 0, y, 0 }
	local Hc = { 0, y + (P.hy or 0.05), -ts * 0.45 - hs * 0.4 }
	k:ball(ts, T, P.tc or bc)
	-- addome
	local ad, al = P.ad, P.al
	local A1 = { 0, y + (P.ay or 0.05), ts * 0.4 + ad * 0.45 + (P.waist or 0) }
	local A2 = add(A1, { 0, P.atilt or 0.1, math.max(0, al - ad) })
	if P.waist then
		seg(k, { 0, y, ts * 0.4 }, A1, 0.08, P.tc or bc)
	end
	if al > ad then
		capsule(k, A1, A2, ad, P.ac or bc, P.amat)
	else
		k:ball(ad, A1, P.ac or bc, P.amat)
	end
	if P.stripes then
		for i = 1, P.stripes do
			local c = lerp(A1, A2, (i - 0.5) / P.stripes)
			if al <= ad then
				c = add(A1, { 0, 0, (i - (P.stripes + 1) / 2) * ad * 0.25 })
			end
			k:cyl(0.12, ad * 1.02, c, { 90 - (P.atilt or 0.1) * 20, 0, 0 }, P.stc or "nero")
		end
	end
	if P.sting then
		seg(k, add(A2, { 0, 0, ad * 0.45 }), add(A2, { 0, -0.05, ad * 0.45 + P.sting }), 0.07, "nero")
	end
	if P.glow then
		k:ball(ad * 0.85, add(A2, { 0, -0.05, ad * 0.15 }), P.glow, "Neon")
		k:light(A2, P.glow, 12, 2)
	end
	-- testa
	local hk = k:at(Hc, { 0, 0, 0 })
	hk:ball(hs, { 0, 0, 0 }, P.hcol or bc)
	local ed = P.eye or hs * 0.3
	if P.bigeyes then
		for s = -1, 1, 2 do
			hk:ball(ed, { s * hs * 0.36, hs * 0.1, -hs * 0.18 }, P.eyec or "rosso_scuro")
		end
	else
		eyes(hk, hs * 0.3, hs * 0.12, -hs * 0.37, ed, P.cute, P.eyec)
	end
	local an = P.ant or "thin"
	for s = -1, 1, 2 do
		local b0 = { s * hs * 0.15, hs * 0.4, -hs * 0.25 }
		local al2 = P.antl or 0.7
		if an == "thin" or an == "club" then
			chain(hk, { b0, { s * al2 * 0.35, hs * 0.4 + al2 * 0.6, -hs * 0.3 - al2 * 0.35 }, { s * al2 * 0.55, hs * 0.4 + al2 * 0.75, -hs * 0.3 - al2 * 0.75 } }, 0.04, 0.03, P.antc or lc)
			if an == "club" then
				hk:ball(0.1, { s * al2 * 0.55, hs * 0.4 + al2 * 0.75, -hs * 0.3 - al2 * 0.75 }, P.antc or lc)
			end
		elseif an == "elbow" then
			chain(hk, { b0, { s * 0.15, hs * 0.4 + al2 * 0.5, -hs * 0.3 }, { s * 0.25, hs * 0.4 + al2 * 0.45, -hs * 0.3 - al2 * 0.5 } }, 0.04, 0.035, P.antc or lc)
		elseif an == "feather" then
			hk:box({ 0.06, al2, al2 * 0.35 }, { s * 0.2, hs * 0.4 + al2 * 0.4, -hs * 0.3 }, { -30, 0, -s * 25 }, P.antc or 2)
		end
	end
	if P.mand then
		for s = -1, 1, 2 do
			hk:wedge({ 0.06, 0.08, 0.22 }, { s * hs * 0.18, -hs * 0.3, -hs * 0.5 }, { 0, 180 + s * 20, 0 }, P.mandc or lc)
		end
	end
	if P.prob then
		seg(hk, { 0, -hs * 0.1, -hs * 0.45 }, { 0, -hs * 0.1 - P.prob * 0.5, -hs * 0.45 - P.prob * 0.85 }, 0.04, lc)
	end
	k:mark("Head", Hc)
	-- zampe: 6 (3 per lato) o 8 (4 per lato), divise nei joint LegF* (davanti) e LegB* (dietro)
	local nl = P.legs or 6
	local span = P.span or 1.1
	local lt = P.lt or 0.07
	for q = 1, 4 do
		local s = -1
		if q % 2 == 0 then
			s = 1
		end
		local front = q <= 2
		local jz = -ts * 0.15
		if not front then
			jz = ts * 0.15
		end
		local j = k:joint(LEG4[q], { s * ts * 0.35, y - ts * 0.1, jz })
		local yy = y - ts * 0.1
		if nl == 8 then
			local d1, d2 = -0.55 * span, -0.2 * span
			if not front then
				d1, d2 = 0.2 * span, 0.6 * span
			end
			bugLeg(j, s, yy, span, d1, lt, lc, P.knee)
			bugLeg(j, s, yy, span, d2, lt, lc, P.knee)
		elseif front then
			if not P.noFront then
				bugLeg(j, s, yy, span * 0.85, -0.5 * span, lt, lc, P.knee)
			end
		else
			bugLeg(j, s, yy, span, 0.0, lt, lc, P.knee)
			if P.jump then
				local knee = { s * span * 0.3, y * 0.9, span * 0.3 }
				seg(j, { 0, 0, 0 }, knee, lt * 2.2, lc)
				seg(j, knee, { s * span * 0.4, -yy, span * 0.9 }, lt, lc)
			else
				bugLeg(j, s, yy, span, 0.6 * span, lt, lc, P.knee)
			end
		end
	end
	-- ali
	local wt = P.wings
	if wt and wt ~= "none" then
		for s = -1, 1, 2 do
			local name = "WingL"
			if s > 0 then
				name = "WingR"
			end
			local j = k:joint(name, { s * ts * 0.25, y + ts * 0.4, ts * 0.05 })
			local wl = P.wl or 1.0
			if wt == "clear" then
				local w = j:at({ 0, 0, 0 }, { 0, -s * (P.wsweep or 35), s * 15 })
				w:box({ wl, 0.03, wl * 0.38 }, { s * wl * 0.5, 0, 0 }, nil, "vetro", "Glass", 0.45)
				if P.wings4 then
					local w2 = j:at({ 0, -0.02, 0.15 }, { 0, -s * ((P.wsweep or 35) + 20), s * 10 })
					w2:box({ wl * 0.85, 0.03, wl * 0.3 }, { s * wl * 0.45, 0, 0 }, nil, "vetro", "Glass", 0.45)
				end
			elseif wt == "butterfly" or wt == "moth" then
				local up = 55
				if wt == "moth" then
					up = 12
				end
				local w = j:at({ 0, 0, 0 }, { 0, 0, s * up })
				w:box({ wl, 0.04, wl * 0.85 }, { s * wl * 0.5, 0, -wl * 0.25 }, { 0, s * 10, 0 }, P.wc or 1)
				w:box({ wl * 0.75, 0.04, wl * 0.7 }, { s * wl * 0.4, -0.02, wl * 0.45 }, { 0, -s * 15, 0 }, P.wc2 or P.wc or 1)
				w:ball(wl * 0.3, { s * wl * 0.6, 0, -wl * 0.3 }, P.spotc or 3)
				w:box({ wl * 0.2, 0.05, wl * 0.2 }, { s * wl * 0.9, 0, -wl * 0.55 }, nil, "nero")
			elseif wt == "elytra" then
				local w = j:at({ 0, 0, 0 }, { 0, 0, 0 })
				w:box({ 0.05, 0.05, 0.05 }, { 0, 0, 0 }, nil, bc, nil, 1)
			end
		end
	end
	if P.shell then
		-- guscio (coccinella, scarabeo): mezza sfera sopra l'addome con la riga in mezzo
		local c = lerp(A1, A2, 0.5)
		k:ball(P.shell, add(c, { 0, 0.06, -0.05 }), P.shc or bc, P.shmat)
		k:box({ 0.04, P.shell * 0.52, P.shell * 0.98 }, add(c, { 0, 0.08, -0.05 }), nil, "nero")
		if P.dots then
			local dd = { { 0.25, 0.3, -0.2 }, { -0.25, 0.3, -0.2 }, { 0.3, 0.15, 0.2 }, { -0.3, 0.15, 0.2 }, { 0.12, 0.38, 0.12 }, { -0.12, 0.38, 0.12 } }
			for i = 1, #dd do
				k:ball(P.shell * 0.2, add(c, { dd[i][1] * P.shell, 0.06 + dd[i][2] * P.shell, -0.05 + dd[i][3] * P.shell }), "nero")
			end
		end
	end
	if P.x then
		P.x(k, { T = T, A1 = A1, A2 = A2, Hc = Hc, hk = hk, y = y, ts = ts, hs = hs, ad = ad })
	end
end

local BG = {
	"bee",
	bee = { y = 0.75, hs = 0.5, ts = 0.6, ad = 0.8, al = 1.0, stripes = 3, sting = 0.25, wings = "clear", wl = 0.9, ant = "elbow", antl = 0.45, cute = true, span = 0.9, mat = "Fabric", tc = 1, ac = 1, legc = "nero" },
	ant = { y = 0.5, hs = 0.5, ts = 0.42, ad = 0.65, al = 0.8, waist = 0.15, ant = "elbow", antl = 0.6, mand = true, span = 1.0, legc = 1, cute = true },
	beetle = { y = 0.5, hs = 0.4, ts = 0.55, ad = 0.9, al = 1.2, ay = 0.05, shell = 1.2, shmat = "Metal", ant = "club", antl = 0.4, span = 1.1, legc = "nero",
		x = function(k, C)
			chain(C.hk, { { 0, 0.1, -0.15 }, { 0, 0.3, -0.45 }, { 0, 0.6, -0.5 } }, 0.14, 0.06, 1)
		end },
	butterfly = { y = 0.9, hs = 0.3, ts = 0.32, ad = 0.22, al = 0.9, atilt = -0.1, wings = "butterfly", wl = 1.3, wc = 1, wc2 = 1, spotc = 3, ant = "club", antl = 0.55, span = 0.6, lt = 0.04, tc = "nero", ac = "nero", hcol = "nero", eye = 0.1 },
	ladybug = { y = 0.4, hs = 0.38, ts = 0.42, ad = 0.8, al = 0.9, hcol = "nero", tc = "nero", shell = 1.15, dots = true, ant = "club", antl = 0.3, span = 0.9, cute = true, legc = "nero" },
	fly = { y = 0.6, hs = 0.5, ts = 0.6, ad = 0.7, al = 0.8, bigeyes = true, eye = 0.32, eyec = 2, wings = "clear", wl = 0.8, wsweep = 50, ant = "none", prob = 0.15, span = 0.85, legc = "nero" },
	mosquito = { y = 1.0, hs = 0.3, ts = 0.38, ad = 0.25, al = 1.0, atilt = -0.15, wings = "clear", wl = 0.8, wsweep = 60, ant = "thin", antl = 0.35, prob = 0.6, span = 1.2, lt = 0.04, knee = 0.6, eyec = 2 },
	dragonfly = { y = 0.6, hs = 0.42, ts = 0.42, ad = 0.16, al = 2.2, atilt = 0, bigeyes = true, eye = 0.3, eyec = 2, wings = "clear", wings4 = true, wl = 1.5, wsweep = 0, ant = "none", span = 0.7, lt = 0.05 },
	spider = { y = 0.65, hs = 0.38, ts = 0.55, ad = 0.95, al = 0.95, ay = 0.15, legs = 8, span = 1.3, knee = 0.6, lt = 0.08, ant = "none", eyec = 2, mand = true, legc = 1 },
	scorpion = { y = 0.35, hs = 0.38, ts = 0.55, ad = 0.6, al = 1.0, atilt = 0, legs = 8, span = 0.9, knee = 0.25, lt = 0.08, ant = "none", legc = 1,
		x = function(k, C)
			local b = add(C.A2, { 0, 0, C.ad * 0.4 })
			local j = k:joint("Tail", b)
			local pts = { { 0, 0, 0 }, { 0, 0.35, 0.3 }, { 0, 0.8, 0.35 }, { 0, 1.15, 0.15 }, { 0, 1.2, -0.2 } }
			chain(j, pts, 0.22, 0.14, 1)
			j:ball(0.22, { 0, 1.15, -0.25 }, 2)
			j:wedge({ 0.06, 0.18, 0.12 }, { 0, 1.0, -0.35 }, { 180, 0, 0 }, "nero")
			for s = -1, 1, 2 do
				local name = "ArmL"
				if s > 0 then
					name = "ArmR"
				end
				local ja = k:joint(name, { s * 0.2, C.y, C.Hc[3] })
				claw(ja, s, 0.8, 0.4, 1)
			end
		end },
	grasshopper = { y = 0.55, hs = 0.45, ts = 0.45, ad = 0.45, al = 1.4, atilt = 0.05, hy = 0.1, ant = "thin", antl = 0.9, span = 0.8, jump = true, lt = 0.06, legc = 1, wings = "elytra",
		x = function(k, C)
			for s = -1, 1, 2 do
				k:box({ 0.06, 0.25, 1.3 }, add(C.A1, { s * 0.18, 0.15, 0.4 }), { 5, 0, 0 }, 2)
			end
		end },
	firefly = { y = 0.6, hs = 0.38, ts = 0.42, ad = 0.55, al = 0.75, hcol = "rosso", glow = 2, wings = "clear", wl = 0.7, ant = "thin", antl = 0.4, span = 0.8, cute = true, legc = "nero" },
	moth = { y = 0.6, hs = 0.38, ts = 0.5, ad = 0.45, al = 0.9, wings = "moth", wl = 1.3, wc = 1, wc2 = 2, spotc = 2, ant = "feather", antl = 0.4, span = 0.8, mat = "Fabric", legc = 2 },
	cockroach = { y = 0.35, hs = 0.35, ts = 0.55, ad = 0.9, al = 1.5, atilt = 0, ay = 0, shell = 1.0, ant = "thin", antl = 1.4, span = 1.1, knee = 0.25, legc = 2 },
	mantis = { y = 0.9, hs = 0.45, ts = 0.32, ad = 0.45, al = 1.5, atilt = -0.25, hy = 0.6, noFront = true, ant = "thin", antl = 0.5, span = 0.9, knee = 0.5, lt = 0.06, legc = 1, bigeyes = true, eye = 0.2, eyec = 2,
		x = function(k, C)
			seg(k, C.T, add(C.T, { 0, 0.55, -0.25 }), 0.2, 1)
			for s = -1, 1, 2 do
				local name = "ArmL"
				if s > 0 then
					name = "ArmR"
				end
				local j = k:joint(name, { s * 0.12, C.y + 0.45, -0.25 })
				local e = { s * 0.08, 0.15, -0.5 }
				seg(j, { 0, 0, 0 }, e, 0.12, 1)
				seg(j, e, { s * 0.1, -0.35, -0.42 }, 0.09, 1)
				j:wedge({ 0.06, 0.1, 0.25 }, { s * 0.1, -0.15, -0.5 }, nil, 2)
			end
		end },
	tarantula = { y = 0.8, hs = 0.5, ts = 0.75, ad = 1.2, al = 1.2, ay = 0.12, legs = 8, span = 1.7, knee = 0.7, lt = 0.16, ant = "none", eyec = 2, mand = true, mat = "Fabric", legc = 1, amat = "Fabric" },
	-- insetto alieno: cranio lungo all'indietro, nero lucido, tubi sul dorso, coda a segmenti con la lama
	xeno = { y = 0.6, hs = 0.42, ts = 0.5, ad = 0.6, al = 1.1, atilt = 0.2, hy = 0.2, ant = "none", span = 0.85, knee = 0.45, lt = 0.06, legc = 1, amat = "Metal", eye = 0.09, eyec = 2, mand = true, mandc = 3,
		x = function(k, C)
			capsule(C.hk, { 0, 0.08, 0.05 }, { 0, 0.5, 0.95 }, 0.38, 1, "Metal")
			C.hk:box({ 0.24, 0.16, 0.36 }, { 0, -0.12, -0.3 }, nil, 1, "Metal")
			C.hk:box({ 0.2, 0.05, 0.05 }, { 0, -0.19, -0.47 }, nil, "bianco")
			for s = -1, 1, 2 do
				seg(k, add(C.T, { s * 0.12, 0.18, 0.05 }), add(C.T, { s * 0.22, 0.62, 0.35 }), 0.08, 1, "Metal")
			end
			local j = k:joint("Tail", add(C.A2, { 0, 0, C.ad * 0.4 }))
			local pts = { { 0, 0, 0 }, { 0, 0.18, 0.45 }, { 0, 0.5, 0.85 }, { 0, 0.88, 1.0 }, { 0, 1.18, 0.85 } }
			chain(j, pts, 0.16, 0.07, 1, "Metal", true)
			j:box({ 0.04, 0.3, 0.3 }, { 0, 1.32, 0.72 }, { 45, 0, 0 }, 2, "Neon")
		end },
	wasp = { y = 0.75, hs = 0.42, ts = 0.5, ad = 0.55, al = 1.1, waist = 0.18, atilt = -0.05, stripes = 3, sting = 0.25, wings = "clear", wl = 0.95, ant = "elbow", antl = 0.5, span = 0.9, legc = 1, mand = true, eyec = "nero" },
	-- cervo volante: scarabeo con le mandibole enormi a corna di cervo
	stag_beetle = { y = 0.5, hs = 0.5, ts = 0.6, ad = 0.95, al = 1.3, ay = 0.05, shell = 1.3, shmat = "Metal", ant = "elbow", antl = 0.35, span = 1.2, legc = "nero",
		x = function(k, C)
			for s = -1, 1, 2 do
				chain(C.hk, { { s * 0.16, 0.0, -0.3 }, { s * 0.45, 0.15, -0.8 }, { s * 0.35, 0.32, -1.25 }, { s * 0.08, 0.36, -1.4 } }, 0.17, 0.08, 2, "Metal", true)
				seg(C.hk, { s * 0.42, 0.18, -0.8 }, { s * 0.2, 0.2, -0.9 }, 0.08, 2, "Metal")
			end
		end },
	-- tardigrado (orsetto d'acqua): corpo cicciotto a rotoli, otto zampette tozze, bocca a tubo
	tardigrade = { y = 0.65, hs = 0.62, ts = 0.85, ad = 1.0, al = 1.5, atilt = 0, ay = 0, legs = 8, span = 0.65, knee = -0.1, lt = 0.26, ant = "none", eye = 0.09, legc = 1, cute = true,
		x = function(k, C)
			for i = 0, 2 do
				local p = lerp(C.T, C.A2, i / 2)
				k:cyl(0.14, 1.05, p, { 90, 0, 0 }, 2)
			end
			C.hk:cyl(0.22, 0.3, { 0, -0.08, -0.32 }, { 90, 0, 0 }, 2)
			C.hk:cyl(0.24, 0.14, { 0, -0.08, -0.33 }, { 90, 0, 0 }, "nero")
		end },
}

function R.bug(k, p)
	bug(k, pick(BG, p.v))
end

return R
