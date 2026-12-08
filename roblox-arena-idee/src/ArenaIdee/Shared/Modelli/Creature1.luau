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

-- ali piumate (pegaso, grifone...)
local function featherWing(k, side, len, col, col2)
	local j = k
	j:box({ len * 0.55, 0.12, len * 0.5 }, { side * len * 0.27, len * 0.12, 0 }, { 0, 0, side * 25 }, col)
	j:box({ len * 0.55, 0.1, len * 0.42 }, { side * len * 0.7, len * 0.4, len * 0.08 }, { 0, 0, side * 40 }, col)
	j:box({ len * 0.9, 0.08, len * 0.22 }, { side * len * 0.55, len * 0.2, len * 0.32 }, { 0, 0, side * 30 }, col2 or col)
end

local function wingsOn(k, C, len, col, col2)
	local w = lerp(C.F, C.B, 0.25)
	for s = -1, 1, 2 do
		local name = "WingL"
		if s > 0 then
			name = "WingR"
		end
		local j = k:joint(name, add(w, { s * C.H * 0.3, C.H * 0.38, 0 }))
		featherWing(j, s, len, col, col2)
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
	giraffe = { L = 3.0, H = 1.65, leg = 3.4, legB = 3.0, lt = 0.28, foot = "hoof", nl = 4.0, na = 15, nt = 0.5, hs = 0.7, hshape = "box", sa = -25, sl = 0.55, sw = 0.4, sh = 0.38, nose = false, ears = "pointy", es = 0.3, horns = "ossicones", spots = 12, spd = 0.5, nspots = 8, mane = "horse", tail = "thin", tl = 1.3, ta = -70, tt = 0.08, tuft = true, tuftc = 3, seat = true },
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
	cheetah = { L = 2.4, H = 0.82, leg = 1.35, lt = 0.2, nl = 0.45, na = 40, nt = 0.42, hs = 0.6, sl = 0.18, sw = 0.32, sh = 0.22, snout = "ball", nosec = "nero", ears = "round", es = 0.22, spots = 16, spd = 0.2, spc = "nero", chest = true, tail = "ringed", tl = 1.4, ta = -15, tt = 0.1,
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
	mole = { L = 1.1, H = 0.82, leg = 0.16, lt = 0.18, foot = "claw", footc = "rosa", clawc = "rosa", hxF = 0.42, nl = 0, na = 80, hs = 0.58, sl = 0.3, sw = 0.18, sh = 0.16, snout = "cyl", snc = 1, nosec = "rosa", ears = "none", eye = 0.05, tail = "stub", tt = 0.1, tc = "rosa" },
	kangaroo = { L = 1.6, H = 1.2, F = { 0, 2.55, -0.25 }, B = { 0, 1.45, 0.25 }, leg = 0.85, hipF = 2.45, legB = 1.25, hipB = 1.25, lt = 0.18, ltB = 0.32, foot = "long", fz = -0.55, bz = 0.2, hxF = 0.32, hxB = 0.45, nb = { 0, 2.9, -0.4 }, nl = 0.4, na = 10, nt = 0.45, hs = 0.6, hshape = "box", sa = -15, sl = 0.42, sw = 0.3, sh = 0.28, nosec = "nero", nsz = 0.4, ears = "long", es = 0.55, tail = "kanga", T = { 0, 1.2, 0.6 }, tl = 1.5, tt = 0.38, chest = true, seat = true,
		x = function(k, C)
			k:ball(0.55, add(C.F, { 0, -0.25, -0.38 }), 2)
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
		sprawlLeg(j, s, hip, sp, lt, P)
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
	gecko = { L = 0.9, H = 0.38, by = 0.3, lt = 0.1, sp = 0.26, hs = 0.42, sl = 0.12, sw = 0.25, sh = 0.14, eye = 0.15, cute = true, pads = true, tl = 1.0, tt = 0.28, spots = 6, spc = 2 },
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
				for t = -1, 1 do
					local base = { s * 0.28, 0.08 + t * 0.12, 0.06 }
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

return R
