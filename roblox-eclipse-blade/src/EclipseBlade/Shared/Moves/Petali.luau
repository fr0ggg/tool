--[[
	MOSSA: "Danza dei Petali"
	Una danza: l'attaccante gira attorno al bersaglio in piroette continue e taglia una
	volta per giro, quando la lama gli passa attraverso. Il percorso a terra disegna un
	fiore; i petali crescono a ogni giro, diventano una colonna, restano sospesi e alla
	fine sbocciano.
	Dati puri: pose, spostamenti, camera, eventi, impact frames. Niente API Roblox
	(a parte i colori della tavolozza). Le convenzioni sono spiegate in MoveKit.
]]

local Kit = require(script.Parent.Parent.MoveKit)
local mix = Kit.mix
local A = Kit.poses("A")
local T = Kit.poses("T")

local M = {}
M.Id = "Petali"
M.Name = "Danza dei Petali"
M.Button = "PETALI"

-- tavolozza: primavera. E' l'unica mossa che schiarisce il mondo invece di scurirlo.
M.Palette = {
	Core = Color3.fromRGB(255, 250, 244), -- bianco caldo
	Edge = Color3.fromRGB(255, 150, 190), -- rosa ciliegio
	Hot = Color3.fromRGB(235, 60, 120), -- rosa intenso
	Dark = Color3.fromRGB(64, 28, 44), -- prugna
	Gold = Color3.fromRGB(255, 214, 150), -- oro tenue
	Steel = Color3.fromRGB(236, 214, 224), -- argento rosato
	Leaf = Color3.fromRGB(150, 200, 130), -- verde foglia
}
M.Sword = { style = "katana", trailLife = 0.34 }

---------------------------------------------------------------------
-- BATTUTE
---------------------------------------------------------------------
local B = {
	catch = 0.45, -- un petalo arriva tra le dita
	draw = 0.92, -- il petalo si allunga e diventa la katana
	bow = 1.48, -- inchino
	dance = 1.60, -- parte la danza
	cuts = { 2.80, 3.85, 4.55, 5.05, 5.48, 5.88 }, -- un taglio per piroetta
	ring = 3.95, -- i petali diventano un anello
	column = 5.95, -- l'anello sale in una colonna
	settle = 7.05, -- fine della danza, raccolta
	leap = 7.10, -- salto attraverso la colonna
	rise = 7.40, -- il taglio lungo che sale
	land = 7.72, -- posa finale, immobile
	straighten = 8.45, -- si rialza piano
	gather = 8.60, -- i petali sospesi tornano verso il bersaglio
	wrist = 8.95, -- il polso gira
	bloom = 9.05, -- la fioritura
	rain = 9.45, -- pioggia di petali
	dissolve = 10.05, -- la katana torna petali
	release = 10.75,
	finish = 11.10,
}
M.Beats = B
M.Duration = B.finish
M.StartZ = 14

---------------------------------------------------------------------
-- IL PERCORSO DELLA DANZA
-- phi = angolo attorno al bersaglio (0 = lato da cui si parte, +Z), r = distanza,
-- psi = imbardata del corpo. Al momento di ogni taglio il fianco destro (la spada)
-- guarda il bersaglio: psi = phi + 90 (+ giri interi).
---------------------------------------------------------------------
local sin, cos, rad, pi = math.sin, math.cos, math.rad, math.pi

local function onCircle(phi, r, y)
	local a = rad(phi)
	return { r * sin(a), y or 0, r * cos(a) }
end

local CUT = {
	{ t = B.cuts[1], phi = 60, r = 5.8 },
	{ t = B.cuts[2], phi = 220, r = 5.6 },
	{ t = B.cuts[3], phi = 340, r = 5.2 },
	{ t = B.cuts[4], phi = 450, r = 5.0 },
	{ t = B.cuts[5], phi = 560, r = 4.8 },
	{ t = B.cuts[6], phi = 670, r = 4.6 },
}
for i = 1, #CUT do
	CUT[i].psi = CUT[i].phi + 90 + 360 * i
end
-- quanto si allarga il giro tra un taglio e il successivo (i "petali" del fiore a terra)
local BULGE = { 4.2, 3.6, 2.6, 2.0, 1.6 }
local SETTLE = { t = B.settle, phi = 850, r = 8.5, psi = 850 + 360 * 7 } -- fermo, di fronte al bersaglio

local function smooth(u)
	return u * u * (3 - 2 * u)
end

-- stato della danza al tempo t (tra B.dance e B.settle): phi, r, psi
local function dance(t)
	if t <= B.dance then
		return 0, 14, 0
	end
	local c1 = CUT[1]
	if t < c1.t then
		local u = (t - B.dance) / (c1.t - B.dance)
		return c1.phi * u ^ 1.3, 14 + (c1.r - 14) * smooth(u), c1.psi * u ^ 1.5
	end
	for i = 1, #CUT - 1 do
		local a = CUT[i]
		local b = CUT[i + 1]
		if t < b.t then
			local u = (t - a.t) / (b.t - a.t)
			return a.phi + (b.phi - a.phi) * u, a.r + (b.r - a.r) * u + BULGE[i] * sin(pi * u), a.psi + (b.psi - a.psi) * u
		end
	end
	local last = CUT[#CUT]
	if t >= SETTLE.t then
		return SETTLE.phi, SETTLE.r, SETTLE.psi
	end
	local u = (t - last.t) / (SETTLE.t - last.t)
	local out = 1 - (1 - u) * (1 - u)
	return last.phi + (SETTLE.phi - last.phi) * out, last.r + (SETTLE.r - last.r) * smooth(u), last.psi + (SETTLE.psi - last.psi) * out
end

-- il salto: dal punto di raccolta, attraverso la colonna, fino al lato opposto
local LEAP_YAW = SETTLE.psi -- guarda il bersaglio
local P0 = onCircle(SETTLE.phi, SETTLE.r)
local LAND = onCircle(SETTLE.phi + 180, 8.0)
local a0 = rad(SETTLE.phi)
local DIR = { -sin(a0), 0, -cos(a0) } -- direzione del salto (verso il bersaglio e oltre)
local RIGHT = { cos(rad(LEAP_YAW)), 0, -sin(rad(LEAP_YAW)) } -- destra dell'attaccante durante il salto
local SIDE = { DIR[3], 0, -DIR[1] } -- di lato rispetto al salto (da qui guarda la camera)
local PASS = { -RIGHT[1] * 1.9, 3.5, -RIGHT[3] * 1.9 } -- passa accanto al bersaglio: resta alla sua destra
local END_YAW = LEAP_YAW + 360 -- una giravolta in discesa: atterra di spalle al bersaglio

M.LeapDir = DIR
M.Land = LAND
M.EndAttacker = LAND
M.EndAttackerTurn = rad((END_YAW + 64) % 360)
M.EndTarget = { 0.4, 0, -0.6 }

---------------------------------------------------------------------
-- POSE NUOVE
---------------------------------------------------------------------
-- guarda i petali che passano
A.breeze = {
	W = { 2, 10, 0 }, N = { 14, 26, -4 },
	RS = { -4, 0, 10 }, RE = { 14, 0, 0 }, LS = { 8, 0, -12 }, LE = { 20, 0, 0 },
	RH = { 4, 0, 5 }, RK = { -6, 0, 0 }, LH = { -6, 0, -5 }, LK = { -4, 0, 0 },
	G = { -30, 0, 0 },
	Off = { 0, 0.07, 0 },
}

-- prende un petalo tra due dita, all'altezza del viso
A.pluck = {
	W = { 4, -10, 0 }, N = { 4, -14, 0 },
	RS = { 84, -14, 10 }, RE = { 58, 0, 0 }, RW = { -18, 0, 0 },
	LS = { -24, 0, -10 }, LE = { 30, 0, 0 },
	RH = { 6, 0, 5 }, RK = { -4, 0, 0 }, LH = { -10, 0, -6 }, LK = { -10, 0, 0 },
	G = { -60, 18, -33 },
	Off = { 0, 0.1, 0 },
}

-- il petalo si allunga: il braccio si distende in alto, la lama continua la linea
A.draw = {
	W = { 6, -16, 0 }, N = { 18, -8, 0 },
	RS = { 128, -6, 24 }, RE = { 6, 0, 0 },
	LS = { -10, 0, -52 }, LE = { 12, 0, 0 },
	RH = { 10, 0, 6 }, RK = { -8, 0, 0 }, LH = { -16, 0, -8 }, LK = { -14, 0, 0 },
	G = { -67, 81, -102 },
	Off = { 0, 0.08, 0 },
}

-- inchino: mano sinistra al petto, lama tenuta bassa dietro di se', con il filo verso l'alto
-- (filo rovesciato = rispetto; e la presa resta vicina a quella di "draw", cosi' la lama non
-- puo' girare dalla parte sbagliata)
A.bow = {
	Ro = { -8, 0, 0 }, W = { -40, 0, 0 }, N = { -16, 0, 0 },
	RS = { -34, 0, 26 }, RE = { 8, 0, 0 },
	LS = { 46, 34, 0 }, LE = { 112, 0, 0 },
	RH = { 12, 0, 3 }, RK = { -12, 0, 0 }, LH = { -14, 0, -3 }, LK = { -4, 0, 0 },
	G = { -69, -170, 156 },
	Off = { 0, 0.05, 0 },
}

-- a meta' tra la lama alzata e l'inchino: il braccio scende di lato, la lama disegna un arco
-- largo a destra (se scendesse in avanti la punta finirebbe nel terreno)
A.drawDown = mix(A.draw, {
	Ro = { -4, 0, 0 }, W = { -16, -8, 0 }, N = { 0, -4, 0 },
	RS = { 40, 0, 78 }, RE = { 8, 0, 0 },
	LS = { 18, 16, -26 }, LE = { 60, 0, 0 },
	G = { -50, -119, 105 },
	Off = { 0, 0.08, 0 },
})

-- primo passo scivolato: le braccia si aprono, la lama segue dietro
A.glide = {
	W = { -8, -24, 6 }, N = { 8, 18, 0 },
	RS = { 10, -30, 70 }, RE = { 14, 0, 0 }, LS = { 20, 0, -80 }, LE = { 18, 0, 0 },
	RH = { 34, 0, 8 }, RK = { -30, 0, 0 }, LH = { -28, 0, -6 }, LK = { -16, 0, 0 }, LA = { 20, 0, 0 },
	G = { -80, -134, 52 },
	Off = { 0, -0.09, 0 },
}

-- piroetta aperta: braccia larghe, lama distesa a destra, una gamba indietro
A.turnOpen = {
	W = { 10, -14, 0 }, N = { 12, 20, 0 },
	RS = { 6, 0, 88 }, RE = { 6, 0, 0 }, LS = { 6, 0, -88 }, LE = { 10, 0, 0 },
	RH = { -52, 0, 10 }, RK = { -66, 0, 0 }, LH = { 0, 0, -2 }, LK = { 0, 0, 0 }, LA = { -24, 0, 0 },
	G = { -81, -10, -154 },
	Off = { 0, 0.17, 0 },
}

-- piroetta chiusa: braccia raccolte, lama verticale davanti alla spalla, piede al ginocchio
A.turnClose = {
	W = { 4, 20, 0 }, N = { 4, -30, 0 },
	RS = { 58, 38, 0 }, RE = { 108, 0, 0 }, LS = { 44, -40, 0 }, LE = { 100, 0, 0 },
	RH = { 62, 0, 30 }, RK = { -112, 0, 0 }, LH = { 0, 0, -2 }, LK = { 0, 0, 0 }, LA = { -24, 0, 0 },
	G = { -75, -29, 86 },
	Off = { 0, 0.17, 0 },
}

-- taglio alto: braccio tutto a destra, lama che sale appena
A.sweepHigh = {
	W = { 8, -30, -6 }, N = { 6, 30, 0 },
	RS = { 20, -10, 104 }, RE = { 4, 0, 0 }, LS = { -20, 0, -70 }, LE = { 20, 0, 0 },
	RH = { 30, 0, 24 }, RK = { -40, 0, 0 }, LH = { -30, 0, -10 }, LK = { -10, 0, 0 }, LA = { 20, 0, 0 },
	G = { -42, 18, -178 },
	Off = { 0, -0.05, 0 },
}

-- taglio basso: affondo profondo verso destra, lama all'altezza della vita
A.sweepLow = {
	Ro = { -10, 0, 0 }, W = { -14, -34, 0 }, N = { 14, 34, 0 },
	RS = { 0, -20, 84 }, RE = { 4, 0, 0 }, LS = { -30, 0, -60 }, LE = { 30, 0, 0 },
	RH = { 82, 0, 30 }, RK = { -100, 0, 0 }, RA = { 14, 0, 0 }, LH = { -34, 0, -8 }, LK = { -34, 0, 0 }, LA = { 40, 0, 0 },
	G = { -30, -13, 171 },
	Off = { 0, -0.57, 0 },
}

-- raccolta prima del salto: bassa, mano sinistra avanti, lama distesa dietro
A.gatherLow = {
	Ro = { -18, 0, 0 }, W = { -20, -20, 0 }, N = { 30, 16, 0 },
	RS = { -52, 0, 30 }, RE = { 6, 0, 0 }, LS = { 74, -10, -10 }, LE = { 20, 0, 0 },
	RH = { 96, 0, 10 }, RK = { -126, 0, 0 }, RA = { 24, 0, 0 },
	LH = { -4, 0, -10 }, LK = { -96, 0, 0 }, LA = { 50, 0, 0 },
	G = { -71, -155, -20 },
	Off = { 0, -0.66, 0 },
}

-- stacco da terra: corpo disteso, lama ancora bassa
A.leapStart = {
	W = { 6, -10, 0 }, N = { 22, 8, 0 },
	RS = { -20, 0, 50 }, RE = { 6, 0, 0 }, LS = { 120, 0, -20 }, LE = { 10, 0, 0 },
	RH = { 56, 0, 6 }, RK = { -70, 0, 0 }, LH = { -30, 0, -4 }, LK = { -10, 0, 0 },
	G = { -63, 178, 60 },
}

-- il taglio che sale: braccio in alto a destra, spaccata in aria
A.leapRise = {
	W = { 14, -20, 0 }, N = { 20, 10, 0 },
	RS = { 110, 0, 62 }, RE = { 4, 0, 0 }, LS = { -40, 0, -50 }, LE = { 10, 0, 0 },
	RH = { 70, 0, 6 }, RK = { -90, 0, 0 }, LH = { -50, 0, -4 }, LK = { -20, 0, 0 },
	G = { -67, 43, -15 },
}

-- giravolta in discesa: braccia sopra la testa, lama verticale
A.leapTwirl = {
	W = { 0, 30, 0 }, N = { 0, -20, 0 },
	RS = { 170, 0, 10 }, RE = { 30, 0, 0 }, LS = { 160, 0, -10 }, LE = { 40, 0, 0 },
	RH = { 10, 0, 2 }, RK = { -20, 0, 0 }, LH = { 30, 0, -2 }, LK = { -60, 0, 0 },
	G = { -71, 136, 70 },
}

-- posa finale: affondo profondissimo, lama distesa di lato, testa bassa. Immobile.
A.finishLow = {
	Ro = { -22, 0, 0 }, W = { -26, -30, 0 }, N = { -10, 20, 0 },
	RS = { -10, -10, 80 }, RE = { 4, 0, 0 }, LS = { 30, 0, -40 }, LE = { 50, 0, 0 },
	RH = { 104, 0, 14 }, RK = { -132, 0, 0 }, RA = { 30, 0, 0 },
	LH = { -24, 0, -8 }, LK = { -64, 0, 0 }, LA = { 50, 0, 0 },
	G = { -71, -36, -108 },
	Off = { 0, -0.87, 0 },
}

-- si rialza piano: lama verso terra, lontana dal corpo, testa ancora bassa
A.straighten = {
	W = { -4, -10, 0 }, N = { -16, 6, 0 },
	RS = { 10, 0, 40 }, RE = { 10, 0, 0 }, LS = { 0, 0, -8 }, LE = { 10, 0, 0 },
	RH = { 4, 0, 6 }, RK = { -6, 0, 0 }, LH = { -8, 0, -6 }, LK = { -8, 0, 0 },
	G = { -57, -67, -2 },
	Off = { 0, 0.09, 0 },
}

-- il gesto: solo il polso gira, la testa si alza
A.wrist = mix(A.straighten, {
	N = { -4, 12, 0 }, RS = { 40, 10, 10 }, RE = { 90, 0, 0 },
	G = { -39, -9, -91 },
})

-- finale: mezzo giro rilassato, sguardo all'indietro sopra la spalla, un petalo sul palmo
A.lookBack = {
	W = { 2, 26, 0 }, N = { 0, 58, 6 },
	RS = { -6, 0, 10 }, RE = { 16, 0, 0 }, LS = { 30, 0, -24 }, LE = { 70, 0, 0 },
	RH = { 2, 0, 6 }, RK = { -4, 0, 0 }, LH = { -14, 0, -8 }, LK = { -18, 0, 0 }, LA = { 14, 0, 0 },
	G = { 52, -68, 17 },
	Off = { 0, 0.03, 0 },
}

-- bersaglio: fatto girare come un compagno di ballo
T.spinA = {
	W = { 10, -30, 8 }, N = { 10, -26, 0 },
	RS = { 10, 0, 80 }, RE = { 20, 0, 0 }, LS = { 30, 0, -40 }, LE = { 40, 0, 0 },
	RH = { 20, 0, 10 }, RK = { -30, 0, 0 }, LH = { -24, 0, -8 }, LK = { -14, 0, 0 },
}
T.spinB = {
	W = { -8, 34, -8 }, N = { -6, 30, 0 },
	RS = { 40, 0, 36 }, RE = { 50, 0, 0 }, LS = { -10, 0, -86 }, LE = { 14, 0, 0 },
	RH = { -20, 0, 8 }, RK = { -16, 0, 0 }, LH = { 30, 0, -10 }, LK = { -40, 0, 0 },
}
-- senza peso dentro la colonna di petali
T.float = {
	W = { 18, 0, 0 }, N = { 22, 0, 0 },
	RS = { -20, 0, 60 }, RE = { 24, 0, 0 }, LS = { -30, 0, -50 }, LE = { 30, 0, 0 },
	RH = { 10, 0, 10 }, RK = { -30, 0, 0 }, LH = { -16, 0, -8 }, LK = { -46, 0, 0 },
}
T.floatB = {
	W = { 10, 14, 0 }, N = { 14, -10, 0 },
	RS = { -36, 0, 40 }, RE = { 36, 0, 0 }, LS = { -10, 0, -70 }, LE = { 16, 0, 0 },
	RH = { -10, 0, 8 }, RK = { -40, 0, 0 }, LH = { 16, 0, -10 }, LK = { -24, 0, 0 },
}
T.struck = {
	W = { 30, -20, 0 }, N = { 34, 0, 0 },
	RS = { -60, 0, 70 }, RE = { 10, 0, 0 }, LS = { -40, 0, -80 }, LE = { 10, 0, 0 },
	RH = { -30, 0, 14 }, RK = { -30, 0, 0 }, LH = { 20, 0, -12 }, LK = { -60, 0, 0 },
}

M.PoseLibrary = { A = A, T = T }

---------------------------------------------------------------------
-- TRACCE POSE
---------------------------------------------------------------------
local cuts = B.cuts
local function sweepOf(i)
	if i % 2 == 1 then
		return A.sweepHigh
	end
	return A.sweepLow
end

local aPoses = {
	{ t = 0.00, p = A.idle },
	{ t = 0.32, p = A.breeze, e = "sineInOut" },
	{ t = 0.50, p = A.breeze },
	{ t = 0.86, p = A.pluck, e = "quadInOut" },
	{ t = B.draw, p = A.pluck },
	{ t = 1.14, p = A.draw, e = "backOut" },
	{ t = 1.24, p = A.draw },
	{ t = 1.35, p = A.drawDown, e = "quadIn" },
	{ t = B.bow, p = A.bow, e = "quadOut" },
	{ t = B.dance, p = A.bow },
	{ t = 1.86, p = A.glide, e = "quadInOut" },
	{ t = 2.22, p = A.turnClose, e = "sineInOut" },
	{ t = 2.52, p = A.turnOpen, e = "sineInOut" },
	{ t = cuts[1] - 0.10, p = A.sweepHigh, e = "quadOut" },
	{ t = cuts[1], p = A.sweepHigh },
}
for i = 1, #cuts - 1 do
	local t0 = cuts[i]
	local d = cuts[i + 1] - t0
	table.insert(aPoses, { t = t0 + 0.05, p = sweepOf(i) })
	if d > 0.6 then
		-- giro lento: arabesque aperto, poi raccolto, poi il braccio si distende
		table.insert(aPoses, { t = t0 + d * 0.34, p = A.turnOpen, e = "sineInOut" })
		table.insert(aPoses, { t = t0 + d * 0.62, p = A.turnClose, e = "sineInOut" })
		table.insert(aPoses, { t = t0 + d * 0.88, p = sweepOf(i + 1), e = "quadOut" })
	else
		-- giro veloce: si raccoglie e si riapre
		table.insert(aPoses, { t = t0 + d * 0.46, p = A.turnClose, e = "quadInOut" })
		table.insert(aPoses, { t = t0 + d * 0.84, p = sweepOf(i + 1), e = "quadOut" })
	end
	table.insert(aPoses, { t = cuts[i + 1], p = sweepOf(i + 1) })
end
local aTail = {
	{ t = cuts[6] + 0.06, p = A.sweepLow },
	{ t = 6.28, p = A.turnOpen, e = "sineInOut" },
	{ t = 6.72, p = A.glide, e = "sineInOut" },
	{ t = 7.02, p = A.gatherLow, e = "quadInOut" },
	{ t = B.leap, p = A.gatherLow },
	{ t = 7.28, p = A.leapStart, e = "quadOut" },
	{ t = B.rise, p = A.leapRise, e = "quadIn" },
	{ t = 7.48, p = A.leapRise },
	{ t = 7.62, p = A.leapTwirl, e = "quadInOut" },
	{ t = B.land, p = A.finishLow, e = "quadIn" },
	{ t = B.straighten, p = A.finishLow },
	{ t = 8.90, p = A.straighten, e = "sineInOut" },
	{ t = B.wrist, p = A.straighten },
	{ t = 9.03, p = A.wrist, e = "expoOut" },
	{ t = 9.62, p = A.wrist },
	{ t = 10.18, p = A.lookBack, e = "sineInOut" },
	{ t = B.finish, p = A.lookBack },
}
for i = 1, #aTail do
	table.insert(aPoses, aTail[i])
end
M.AttackerPoses = aPoses

M.TargetPoses = {
	{ t = 0.00, p = T.idle },
	{ t = 1.50, p = T.idle },
	{ t = 1.90, p = T.guard, e = "backOut" },
	{ t = cuts[1] - 0.02, p = T.guard },
	{ t = cuts[1], p = T.spinA, e = "linear" },
	{ t = 3.30, p = T.stagger, e = "sineInOut" },
	{ t = cuts[2] - 0.02, p = T.stagger },
	{ t = cuts[2], p = T.spinB, e = "linear" },
	{ t = 4.28, p = T.stagger, e = "sineInOut" },
	{ t = cuts[3] - 0.02, p = T.stagger },
	{ t = cuts[3], p = T.spinA, e = "linear" },
	{ t = cuts[4] - 0.02, p = T.spinA },
	{ t = cuts[4], p = T.spinB, e = "linear" },
	{ t = cuts[5] - 0.02, p = T.spinB },
	{ t = cuts[5], p = T.spinA, e = "linear" },
	{ t = cuts[6] - 0.02, p = T.spinA },
	{ t = cuts[6], p = T.spinB, e = "linear" },
	{ t = 6.35, p = T.float, e = "sineInOut" },
	{ t = 6.90, p = T.floatB, e = "sineInOut" },
	{ t = B.rise - 0.02, p = T.float, e = "sineInOut" },
	{ t = B.rise, p = T.struck, e = "linear" },
	{ t = 7.95, p = T.floatB, e = "sineInOut" },
	{ t = 8.60, p = T.float, e = "sineInOut" },
	{ t = B.bloom - 0.02, p = T.float },
	{ t = B.bloom, p = T.blast, e = "linear" },
	{ t = 9.50, p = T.blast },
	{ t = 10.00, p = T.floatB, e = "sineInOut" },
	{ t = 10.48, p = T.lying, e = "quadIn" },
	{ t = B.finish, p = T.lying },
}

---------------------------------------------------------------------
-- TRACCE RADICE
---------------------------------------------------------------------
local aRoot = {
	{ t = 0.00, pos = { 0, 0, 14 }, rot = { 0, 0, 0 } },
	{ t = B.dance, pos = { 0, 0, 14 }, rot = { 0, 0, 0 } },
}
do
	local STEP = 1 / 30
	local t = B.dance + STEP
	while t < B.settle - 0.001 do
		local phi, r, psi = dance(t)
		table.insert(aRoot, { t = t, pos = onCircle(phi, r), rot = { 0, psi, 0 } })
		t = t + STEP
	end
end
local aRootTail = {
	{ t = B.settle, pos = P0, rot = { 0, LEAP_YAW, 0 } },
	{ t = B.leap, pos = P0, rot = { 0, LEAP_YAW, 0 } },
	{ t = B.rise, pos = PASS, rot = { -14, LEAP_YAW, 16 }, e = "quadOut" },
	{ t = 7.56, pos = { (PASS[1] + LAND[1]) / 2, 3.1, (PASS[3] + LAND[3]) / 2 }, rot = { 0, LEAP_YAW + 190, 0 } },
	{ t = B.land, pos = LAND, rot = { 0, END_YAW, 0 }, e = "quadIn" },
	{ t = 9.62, pos = LAND, rot = { 0, END_YAW, 0 } },
	{ t = 10.18, pos = LAND, rot = { 0, END_YAW + 64, 0 }, e = "sineInOut" },
	{ t = B.finish, pos = LAND, rot = { 0, END_YAW + 64, 0 } },
}
for i = 1, #aRootTail do
	table.insert(aRoot, aRootTail[i])
end
M.AttackerRoot = aRoot

M.TargetRoot = {
	{ t = 0.00, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 1.50, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = cuts[1], pos = { 0, 0, 0 }, rot = { 0, 240, 0 }, e = "sineInOut" }, -- segue con lo sguardo chi gli gira attorno
	{ t = 3.22, pos = { 0.3, 0, -0.2 }, rot = { 0, 410, -5 }, e = "expoOut" },
	{ t = cuts[2], pos = { 0.3, 0, -0.2 }, rot = { 0, 440, 0 }, e = "sineInOut" },
	{ t = 4.22, pos = { -0.2, 0, 0.2 }, rot = { 0, 640, 5 }, e = "expoOut" },
	{ t = cuts[3], pos = { -0.2, 0, 0.2 }, rot = { 0, 660, 0 } },
	{ t = cuts[3] + 0.32, pos = { 0.2, 0, 0.1 }, rot = { 0, 1020, -4 }, e = "quartOut" },
	{ t = cuts[4], pos = { 0.2, 0, 0.1 }, rot = { 0, 1030, 0 } },
	{ t = cuts[4] + 0.30, pos = { -0.1, 0, -0.2 }, rot = { 0, 1390, 4 }, e = "quartOut" },
	{ t = cuts[5], pos = { -0.1, 0, -0.2 }, rot = { 0, 1400, 0 } },
	{ t = cuts[5] + 0.28, pos = { 0.1, 0, 0 }, rot = { 0, 1760, -4 }, e = "quartOut" },
	{ t = cuts[6], pos = { 0.1, 0, 0 }, rot = { 0, 1770, 0 } },
	{ t = 6.20, pos = { 0, 0.5, 0 }, rot = { 6, 2130, 0 }, e = "quartOut" },
	{ t = 6.95, pos = { 0, 3.3, 0 }, rot = { 16, 2230, 0 }, e = "sineInOut" }, -- sale nella colonna, senza peso
	{ t = B.rise, pos = { 0, 3.5, 0 }, rot = { 20, 2290, 0 } },
	{ t = 7.64, pos = { 0, 5.5, 0 }, rot = { 44, 2590, 10 }, e = "expoOut" },
	{ t = B.bloom, pos = { 0, 5.1, 0 }, rot = { 58, 2640, 0 }, e = "sineInOut" }, -- sospeso: il tempo quasi si ferma
	{ t = 9.42, pos = { 0, 7.8, 0 }, rot = { 80, 3000, 0 }, e = "quartOut" },
	{ t = 10.48, pos = M.EndTarget, rot = { 90, 3240, 0 }, e = "sineInOut" }, -- cade piano, come un petalo
	{ t = B.finish, pos = M.EndTarget, rot = { 90, 3240, 0 } },
}

---------------------------------------------------------------------
-- CAMERA: scorre. Lunghe orbite che seguono la danza, pochi stacchi.
---------------------------------------------------------------------
local cam = {
	-- la brezza: totale basso, i petali attraversano l'inquadratura
	{ t = 0.00, pos = { -8.4, 1.4, 6.4 }, follow = "A", lo = { 0, 0.5, 0 }, fov = 50 },
	{ t = 0.44, pos = { -7.6, 1.5, 7.0 }, follow = "A", lo = { 0, 0.7, 0 }, fov = 46, e = "sineInOut" },
	-- dettaglio: il viso e le dita che prendono il petalo
	{ t = 0.45, pos = { -2.4, 5.3, 6.2 }, look = { 1.1, 4.8, 13.7 }, fov = 31, e = "hold" },
	{ t = 0.91, pos = { -2.0, 5.3, 6.6 }, look = { 1.2, 4.8, 13.7 }, fov = 28, e = "sineInOut" },
	-- di profilo: la katana sboccia, poi l'inchino verso l'avversario in fondo
	{ t = 0.92, pos = { -15.5, 2.0, 13.5 }, look = { -1.4, 4.5, 8.5 }, fov = 50, e = "hold" },
	{ t = 1.24, pos = { -15.0, 2.2, 13.3 }, look = { -1.2, 4.0, 8.6 }, fov = 47, e = "quadOut" },
	{ t = B.dance, pos = { -14.6, 3.6, 12.7 }, look = { -0.6, 3.3, 6.5 }, fov = 50, e = "sineInOut" },
}

-- orbita: la camera gira nello stesso verso della danza, piu' lenta, e stringe con la spirale
-- l'angolo della camera e' scelto colpo per colpo: a ogni taglio i due si vedono affiancati
local CAM_ANG = { { B.dance, -49 }, { 2.80, -30 }, { 3.85, -15 }, { 4.55, 35 }, { 5.05, 30 }, { 5.48, 72 }, { B.column, 80 } }
local function camAngle(t)
	for i = 1, #CAM_ANG - 1 do
		local a, b = CAM_ANG[i], CAM_ANG[i + 1]
		if t <= b[1] then
			local u = math.max(0, (t - a[1]) / (b[1] - a[1]))
			u = u * u * (3 - 2 * u)
			return a[2] + (b[2] - a[2]) * u
		end
	end
	return CAM_ANG[#CAM_ANG][2]
end
local function orbitKey(t, ease)
	local phi, r = dance(t)
	local u = (t - B.dance) / (B.column - B.dance)
	local ang = rad(camAngle(t))
	local rc = 19 - 3.5 * u
	local p = onCircle(phi, r)
	return {
		t = t,
		pos = { rc * sin(ang), 5.6 - 1.8 * u, rc * cos(ang) },
		look = { p[1] * 0.3, 3.1, p[3] * 0.3 },
		fov = 54 - 6 * u,
		e = ease,
	}
end
do
	local t = B.dance + 0.2
	while t < 4.60 do
		table.insert(cam, orbitKey(t))
		t = t + 0.2
	end
	table.insert(cam, orbitKey(4.61))
	-- dall'alto: la spirale disegna un fiore a terra
	table.insert(cam, { t = 4.62, pos = { 0, 30, 3.2 }, look = { 0, 0, 0 }, fov = 52, roll = -8, e = "hold" })
	table.insert(cam, { t = 5.02, pos = { 0, 27, 2.8 }, look = { 0, 0, 0 }, fov = 50, roll = 10, e = "sineInOut" })
	-- di nuovo dentro la danza, vicino
	local back = orbitKey(5.03, "hold")
	table.insert(cam, back)
	t = 5.20
	while t < B.column - 0.02 do
		table.insert(cam, orbitKey(t))
		t = t + 0.18
	end
	table.insert(cam, orbitKey(B.column - 0.01))
end

local function along(base, d, s, n, y)
	return { base[1] + DIR[1] * d + SIDE[1] * s, y, base[3] + DIR[3] * d + SIDE[3] * s }
end
local camTail = {
	-- la colonna: dal basso, il bersaglio sale senza peso; lei gli gira dietro
	{ t = B.column, pos = { -6.6, 0.9, -7.6 }, follow = "T", lo = { 0, 0.4, 0 }, fov = 62, e = "hold" },
	{ t = 7.01, pos = { -7.6, 1.3, -8.8 }, follow = "T", lo = { 0, 0.2, 0 }, fov = 56, e = "sineInOut" },
	-- il salto: di lato, tutto l'arco attraverso la colonna
	{ t = 7.02, pos = along({ 0, 0, 0 }, -1.5, 21, 0, 3.4), look = { 0, 4.2, 0 }, fov = 54, e = "hold" },
	{ t = B.rise, pos = along({ 0, 0, 0 }, 0, 19, 0, 3.6), look = { 0, 4.6, 0 }, fov = 50, e = "quadOut" },
	{ t = 7.73, pos = along({ 0, 0, 0 }, 1.5, 18.4, 0, 3.4), look = { 0, 4.4, 0 }, fov = 50 },
	-- la posa immobile: bassa, davanti a lei; dietro, il bersaglio sospeso tra i petali fermi
	{ t = 7.74, pos = along(LAND, 11.5, 4.5, 0, 1.0), look = along(LAND, -2.0, 0, 0, 2.8), fov = 46, e = "hold" },
	{ t = B.straighten, pos = along(LAND, 10.6, 4.1, 0, 1.2), look = along(LAND, -2.0, 0, 0, 2.9), fov = 43, e = "sineInOut" },
	{ t = 8.91, pos = along(LAND, 10.0, 3.6, 0, 1.8), look = along(LAND, -2.0, 0, 0, 3.3), fov = 43, e = "sineInOut" },
	-- dettaglio: il polso gira, la lama scatta in verticale
	{ t = 8.92, pos = along(LAND, 7.0, -4.8, 0, 4.6), look = along(LAND, 1.0, -1.4, 0, 4.7), fov = 31, e = "hold" },
	{ t = 9.04, pos = along(LAND, 6.8, -4.6, 0, 4.6), look = along(LAND, 1.0, -1.4, 0, 4.9), fov = 29 },
	-- la fioritura: lei in primo piano, di spalle all'esplosione
	{ t = B.bloom, pos = along(LAND, 6, -12, 0, 2.2), look = { 0, 7.4, 0 }, fov = 50, e = "hold" },
	{ t = 9.40, pos = along(LAND, 6.5, -14.5, 0, 2.6), look = { 0, 7.6, 0 }, fov = 56, e = "quadOut" },
	-- dall'alto: il fiore
	{ t = 9.41, pos = { 0, 36, 3.4 }, look = { 0, 0, 0 }, fov = 58, roll = 12, e = "hold" },
	{ t = 10.02, pos = { 0, 31, 3.0 }, look = { 0, 0, 0 }, fov = 54, roll = -6, e = "sineInOut" },
	-- finale: lo sguardo all'indietro, il bersaglio sul tappeto di petali
	{ t = 10.03, pos = along(LAND, 8.0, 9.0, 0, 2.2), look = along(LAND, -3.0, 0.4, 0, 2.5), fov = 46, e = "hold" },
	{ t = B.release, pos = along(LAND, 8.8, 9.9, 0, 2.4), look = along(LAND, -3.0, 0.4, 0, 2.5), fov = 43, e = "sineInOut" },
	{ t = B.finish, pos = along(LAND, 8.8, 9.9, 0, 2.4), look = along(LAND, -3.0, 0.4, 0, 2.5), fov = 43 },
}
for i = 1, #camTail do
	table.insert(cam, camTail[i])
end
M.Camera = cam

---------------------------------------------------------------------
-- EVENTI
---------------------------------------------------------------------
local ev = {
	{ t = 0.02, name = "breeze" },
	{ t = B.catch, name = "petalCatch" },
	{ t = B.draw, name = "swordBloom", impact = "draw" },
	{ t = 1.40, name = "bowPetals" },
	{ t = 1.62, name = "trailOn" },
	{ t = 1.66, name = "danceStart" },
	{ t = B.ring, name = "ringStart" },
	{ t = 4.80, name = "ghost", who = "A", color = "Edge", dur = 0.4 },
	{ t = 5.27, name = "ghost", who = "A", color = "Hot", dur = 0.4 },
	{ t = 5.69, name = "ghost", who = "A", color = "Edge", dur = 0.4 },
	{ t = B.column, name = "columnRise" },
	{ t = 6.50, name = "columnPulse" },
	{ t = 7.00, name = "glint", size = 4, color = "Edge", pitch = 2.0 },
	{ t = B.leap, name = "leap" },
	{ t = 7.16, name = "ghost", who = "A", color = "Edge", dur = 0.5 },
	{ t = 7.30, name = "ghost", who = "A", color = "Core", dur = 0.5 },
	{ t = B.rise, name = "riseCut", impact = "rise", hit = 0.25 },
	{ t = 7.54, name = "ghost", who = "A", color = "Hot", dur = 0.5 },
	{ t = B.land, name = "stillness" },
	{ t = 7.86, name = "trailOff" },
	{ t = B.gather, name = "gather" },
	{ t = B.wrist, name = "wristTurn" },
	{ t = B.bloom, name = "bloom", impact = "bloom", hit = 0.35 },
	{ t = B.rain, name = "petalRain" },
	{ t = B.dissolve, name = "swordToPetals" },
	{ t = 10.40, name = "gradeReset", dur = 0.7 },
	{ t = B.release, name = "cameraRelease" },
}
local cutHit = { 0.08, 0.08, 0.06, 0.06, 0.06, 0.06 }
local cutSeq = { "cut1", "cut2", "s3", "s4", "s5", "s6" }
for i = 1, #cuts do
	table.insert(ev, { t = cuts[i], name = "danceCut", index = i, impact = cutSeq[i], hit = cutHit[i] })
end
M.Events = ev

---------------------------------------------------------------------
-- IMPACT FRAMES - sumi-e e acquerello: carta, china, pennellate rosa, cerchi a pennello.
-- Pochissimo nero pieno (al massimo un frame per sequenza), niente crepe.
-- Coordinate dal punto d'impatto in "altezze di schermo", angoli positivi = sale a destra.
---------------------------------------------------------------------
local Seq = {}

-- la katana sboccia dal petalo: una sola pennellata lungo la lama
Seq.draw = {
	focus = "A", boil = 1.4,
	{
		n = 3, bg = "white", tint = "paper", fig = "ink",
		ink = { { 0.02, -0.22, 93, 1.5, 0.045, "edge", 3 } },
		rings = { { 0, -0.05, 0.24, 0.012, "ink", 210, 400 } },
		splat = { { 0.2, -0.3, 0.014, "hot", 2 }, { -0.2, -0.02, 0.012, "edge", 5 } },
		cam = { dx = 0, dy = 0, zoom = 1.08, roll = 2 },
	},
	{ n = 3, bg = "none", flash = { "paper", 0.3 }, cam = { dx = 0, dy = 0, zoom = 1.03, roll = 0 } },
}

-- 1) primo taglio (alto): la prima pennellata su carta
Seq.cut1 = {
	focus = "T", boil = 1.5,
	{
		n = 2, bg = "white", tint = "paper", fig = "ink",
		ink = { { 0, 0, 8, 2.6, 0.06, "ink", 3 } },
		rings = { { 0, 0, 0.30, 0.012, "ink", 200, 340 } },
		cam = { dx = 0.2, dy = 0, zoom = 1.08, roll = 2 },
	},
	{
		n = 4, bg = "white", tint = "paper", fig = "hot",
		ink = { { 0.02, -0.01, 8, 3.0, 0.12, "edge", 5 }, { 0, 0, 8, 3.2, 0.022, "ink", 6 } },
		splat = { { 0.3, -0.12, 0.02, "hot", 4 }, { -0.36, 0.1, 0.016, "edge", 7 }, { 0.12, 0.2, 0.014, "hot", 9 } },
		cam = { dx = -0.25, dy = 0.05, zoom = 1.14, roll = -2 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, 0, 8, 3.4, 0.03, "edge" } },
		cam = { dx = 0.2, dy = -0.05, zoom = 1.12, roll = 3 },
	},
	{
		n = 4, bg = "white", tint = "paper", fig = "ink",
		rings = { { 0, 0, 0.36, 0.02, "ink", 30, 330 } },
		lines = { angle = 8, n = 18, seed = 4, w = 0.005, col = "edge", gap = 0.22, len = 1.2 },
		splat = { { -0.22, -0.16, 0.016, "hot", 3 }, { 0.4, 0.08, 0.012, "edge", 8 } },
		cam = { dx = -0.1, dy = 0.05, zoom = 1.07, roll = -1 },
	},
	{ n = 3, bg = "none", flash = { "paper", 0.34 }, cam = { dx = 0.04, dy = 0, zoom = 1.03, roll = 0 } },
}

-- 2) secondo taglio (basso): due archi che si incrociano
Seq.cut2 = {
	focus = "T", boil = 1.5,
	{
		n = 3, bg = "white", tint = "paper", fig = "hot",
		ink = { { 0, 0.02, -10, 3.0, 0.11, "ink", 12 } },
		splat = { { 0.26, 0.14, 0.018, "edge", 2 }, { -0.3, -0.1, 0.014, "hot", 6 } },
		cam = { dx = -0.25, dy = 0.15, zoom = 1.1, roll = -3 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink",
		rings = { { -0.05, 0, 0.34, 0.018, "edge", 150, 380 }, { 0.06, 0.02, 0.44, 0.012, "ink", -40, 170 } },
		ink = { { 0, 0.02, -10, 3.2, 0.025, "hot", 13 } },
		cam = { dx = 0.2, dy = -0.1, zoom = 1.12, roll = 2 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		streaks = { { 0, 0.02, -10, 3.4, 0.028, "hot" } },
		cam = { dx = -0.1, dy = 0.05, zoom = 1.1, roll = -2 },
	},
	{ n = 3, bg = "none", flash = { "edge", 0.2 }, cam = { dx = 0.04, dy = 0, zoom = 1.03, roll = 0 } },
}

-- 3..6) la spirale: una pennellata a testa, ogni volta con un altro angolo
Seq.s3 = {
	focus = "T", boil = 1.6,
	{ n = 2, bg = "white", tint = "paper", fig = "ink", ink = { { 0, 0, 20, 3.0, 0.10, "hot", 31 } }, cam = { dx = 0.2, dy = 0.1, zoom = 1.08, roll = 3 } },
	{ n = 2, bg = "white", tint = "paper", fig = "hot", rings = { { 0, 0, 0.3, 0.014, "ink", 20, 200 } }, splat = { { 0.2, -0.12, 0.014, "edge", 3 } }, cam = { dx = -0.1, dy = -0.05, zoom = 1.05, roll = -1 } },
}
Seq.s4 = {
	focus = "T", boil = 1.6,
	{ n = 2, bg = "white", tint = "paper", fig = "hot", ink = { { 0, 0, -25, 3.0, 0.10, "ink", 41 } }, cam = { dx = -0.2, dy = 0.1, zoom = 1.08, roll = -3 } },
	{ n = 2, bg = "white", tint = "paper", fig = "ink", rings = { { 0, 0, 0.32, 0.014, "edge", 190, 380 } }, splat = { { -0.24, 0.1, 0.014, "hot", 4 } }, cam = { dx = 0.1, dy = -0.05, zoom = 1.05, roll = 1 } },
}
Seq.s5 = {
	focus = "T", boil = 1.6,
	{ n = 2, bg = "white", tint = "paper", fig = "ink", ink = { { 0, 0, 35, 3.1, 0.11, "edge", 51 }, { 0, 0, 35, 3.2, 0.02, "ink", 52 } }, cam = { dx = 0.2, dy = -0.15, zoom = 1.1, roll = 4 } },
	{ n = 2, bg = "white", tint = "paper", fig = "hot", rings = { { 0, 0, 0.34, 0.014, "ink", 80, 290 } }, splat = { { 0.18, 0.16, 0.016, "edge", 5 }, { -0.2, -0.14, 0.012, "hot", 9 } }, cam = { dx = -0.1, dy = 0.05, zoom = 1.06, roll = -2 } },
}
Seq.s6 = {
	focus = "T", boil = 1.7,
	{ n = 2, bg = "white", tint = "paper", fig = "hot", ink = { { 0, 0, -40, 3.2, 0.12, "ink", 61 } }, cam = { dx = -0.2, dy = -0.15, zoom = 1.1, roll = -4 } },
	{
		-- le quattro pennellate della spirale insieme: un fiore abbozzato
		n = 3, bg = "white", tint = "paper", fig = "ink",
		ink = { { 0, 0, 20, 3.0, 0.035, "hot", 1 }, { 0, 0, -25, 3.0, 0.035, "edge", 2 }, { 0, 0, 35, 3.0, 0.035, "hot", 3 }, { 0, 0, -40, 3.0, 0.035, "edge", 4 } },
		rings = { { 0, 0, 0.4, 0.016, "ink", 40, 350 } },
		cam = { dx = 0.15, dy = 0.1, zoom = 1.12, roll = 3 },
	},
	{ n = 1, bg = "black", fig = "white", out = "edge", rings = { { 0, 0, 0.4, 0.01, "edge" } }, cam = { dx = -0.1, dy = 0, zoom = 1.08, roll = -1 } },
	{ n = 2, bg = "none", flash = { "paper", 0.3 } },
}

-- 7) il taglio lungo attraverso la colonna (sullo schermo sale verso sinistra)
Seq.rise = {
	focus = "T", boil = 1.6,
	{
		n = 2, bg = "white", tint = "paper", fig = "ink",
		lines = { angle = -60, n = 26, seed = 21, w = 0.006, col = "ink", gap = 0.16, len = 1.5 },
		ink = { { 0, 0.1, -60, 2.4, 0.05, "ink", 20 } },
		cam = { dx = 0.2, dy = 0.2, zoom = 1.1, roll = -3 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "hot",
		ink = { { 0, 0, -60, 3.4, 0.16, "white", 21 } },
		streaks = { { 0.03, 0, -60, 3.5, 0.02, "hot" } },
		cam = { dx = -0.3, dy = -0.4, zoom = 1.2, roll = 4 },
	},
	{
		-- la tavola: una pennellata larga, rosa, e il cerchio a pennello attorno
		n = 5, bg = "white", tint = "paper", fig = "hot", boil = 1.8,
		ink = { { 0, 0, -60, 3.3, 0.2, "edge", 22 }, { 0.03, 0, -60, 3.5, 0.035, "ink", 23 } },
		rings = { { 0, 0, 0.42, 0.022, "ink", 100, 385 } },
		splat = { { 0.34, -0.2, 0.022, "hot", 4 }, { -0.3, 0.26, 0.018, "hot", 6 }, { 0.2, 0.3, 0.014, "edge", 8 }, { -0.42, -0.1, 0.012, "edge", 2 } },
		cam = { dx = 0.25, dy = -0.5, zoom = 1.24, roll = -5 },
	},
	{
		n = 2, bg = "white", tint = "paper", fig = "ink",
		rings = { { 0, 0, 0.3, 0.02, "ink", 200, 470 }, { 0, 0, 0.5, 0.01, "edge", 20, 250 } },
		splat = { { 0, 0, 0.05, "ink", 7 } },
		cam = { dx = -0.15, dy = -0.3, zoom = 1.16, roll = 3 },
	},
	{
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		dots = { { 0.5, -0.26, 0.7, 0.5, 20, 0.06, 0.018, "edge" }, { -0.5, 0.28, 0.6, 0.4, 200, 0.06, 0.016, "edge" } },
		rings = { { 0.3, -0.24, 0.12, 0.016, "hot", 10, 200 }, { -0.28, 0.2, 0.1, 0.014, "hot", 180, 380 }, { 0.36, 0.22, 0.08, 0.012, "edge", 90, 290 } },
		lines = { angle = -60, n = 16, seed = 22, w = 0.005, col = "edge", gap = 0.26, len = 1.1 },
		cam = { dx = 0.1, dy = -0.15, zoom = 1.1, roll = -2 },
	},
	{ n = 3, bg = "none", flash = { "edge", 0.3 }, splat = { { 0.1, -0.1, 0.03, "core", 5 } }, cam = { dx = -0.05, dy = -0.05, zoom = 1.05, roll = 1 } },
	{ n = 3, bg = "none", flash = { "paper", 0.2 } },
}

-- 8) la fioritura: dal bocciolo al fiore, con il kanji tenuto a lungo
local function petalStrokes(n, offset, len, w, col, turn, seed)
	local out = {}
	for i = 1, n do
		local a = (i - 1) * (360 / n) + turn
		out[i] = { cos(rad(a)) * offset, -sin(rad(a)) * offset, a, len, w, col, seed + i }
	end
	return out
end
local function join(a, b)
	local out = {}
	for i = 1, #a do
		out[#out + 1] = a[i]
	end
	for i = 1, #b do
		out[#out + 1] = b[i]
	end
	return out
end

Seq.bloom = {
	focus = "T", boil = 1.6,
	{
		-- il bocciolo
		n = 2, bg = "white", tint = "paper", fig = "ink",
		rings = { { 0, 0, 0.08, 0.02, "ink" } },
		cam = { dx = 0, dy = 0, zoom = 1.06, roll = 0 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink",
		ink = petalStrokes(5, 0.18, 0.3, 0.09, "hot", 18, 10),
		rings = { { 0, 0, 0.08, 0.02, "ink" } },
		cam = { dx = 0.1, dy = -0.1, zoom = 1.12, roll = 2 },
	},
	{
		n = 1, bg = "white", tint = "edge", fig = "white",
		rays = { n = 24, seed = 81, r0 = 0.3, r1 = 1.9, w = 0.012, col = "white" },
		blobs = { { 0, 0, 0.1, "white" } },
		cam = { dx = -0.2, dy = 0.1, zoom = 1.2, roll = -3 },
	},
	{
		-- il fiore aperto
		n = 4, bg = "white", tint = "paper", fig = "hot", boil = 1.8,
		ink = join(petalStrokes(5, 0.36, 0.62, 0.16, "edge", 18, 20), petalStrokes(5, 0.2, 0.3, 0.08, "hot", 54, 30)),
		rings = { { 0, 0, 0.72, 0.018, "ink", 20, 340 } },
		splat = { { 0, 0, 0.04, "gold", 3 } },
		cam = { dx = 0.2, dy = -0.2, zoom = 1.24, roll = 4 },
	},
	{
		-- il kanji: tenuto abbastanza da leggerlo, con il sigillo rosso accanto
		n = 6, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		rings = { { 0.1, 0, 0.4, 0.02, "edge", 240, 460 } },
		ink = { { -0.32, 0.14, 4, 0.7, 0.035, "ink", 41 } },
		splat = { { 0.3, -0.24, 0.02, "hot", 2 }, { 0.4, 0.2, 0.016, "edge", 5 }, { -0.06, -0.34, 0.014, "hot", 8 } },
		rects = { { -0.56, 0.13, 0.1, 0.1, 6, "red", 1 } },
		glyph = { { "桜", -0.32, -0.14, 0.48, 6, "ink" }, { "花", -0.56, 0.13, 0.075, 6, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.15, roll = -2 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		rays = { n = 30, seed = 82, r0 = 0.3, r1 = 1.9, w = 0.014, col = "hot" },
		glyph = { "桜", -0.32, -0.14, 0.5, 6, "edge" },
		cam = { dx = 0.08, dy = -0.08, zoom = 1.2, roll = 3 },
	},
	{
		-- petali ovunque
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.8,
		splat = {
			{ 0.2, -0.2, 0.03, "hot", 1 }, { -0.3, -0.3, 0.024, "edge", 2 }, { 0.44, 0.14, 0.02, "edge", 3 }, { -0.46, 0.1, 0.026, "hot", 4 },
			{ 0.1, 0.32, 0.02, "edge", 5 }, { -0.14, 0.24, 0.016, "hot", 6 }, { 0.6, -0.3, 0.018, "hot", 7 }, { -0.62, -0.1, 0.016, "edge", 8 },
		},
		dots = { { 0.56, 0.3, 0.7, 0.4, 0, 0.06, 0.018, "edge" }, { -0.56, -0.3, 0.7, 0.4, 180, 0.06, 0.018, "edge" } },
		rings = { { 0, 0, 0.5, 0.016, "ink", 200, 500 } },
		glyph = { "桜", -0.32, -0.14, 0.48, 6, "ink" },
		cam = { dx = -0.08, dy = 0.08, zoom = 1.14, roll = -2 },
	},
	{
		n = 4, bg = "white", tint = "paper", fig = "hot", boil = 1.4,
		rings = { { 0, 0, 0.34, 0.014, "edge", 10, 200 }, { 0, 0, 0.6, 0.01, "ink", 160, 400 } },
		splat = { { 0.26, 0.2, 0.02, "edge", 3 }, { -0.34, -0.16, 0.018, "hot", 9 } },
		glyph = { "桜", -0.32, -0.14, 0.46, 6, "hot" },
		cam = { dx = 0.1, dy = -0.1, zoom = 1.1, roll = 1 },
	},
	{ n = 3, bg = "none", flash = { "white", 0.55 }, cam = { dx = -0.05, dy = 0.05, zoom = 1.06, roll = -1 } },
	{ n = 3, bg = "none", flash = { "edge", 0.3 }, cam = { dx = 0, dy = 0, zoom = 1.03, roll = 0 } },
	{ n = 3, bg = "none", flash = { "paper", 0.15 } },
}

M.Impact = Seq

return Kit.finalize(M)
