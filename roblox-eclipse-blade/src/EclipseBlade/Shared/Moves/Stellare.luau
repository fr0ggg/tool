--[[
	MOSSA: "Lama Stellare"
	La spada disegna, le stelle colpiscono: una stella scende nella mano, cinque tagli
	appuntano una costellazione attorno al bersaglio, il cielo risponde con una pioggia
	di meteore e la figura collassa in una supernova.

	Dati puri: pose, spostamenti, camera, eventi, impact frames. Niente API Roblox.
	Le convenzioni (stage, pose, tempi) sono spiegate in MoveKit.
]]

local Kit = require(script.Parent.Parent.MoveKit)
local A = Kit.poses("A")
local T = Kit.poses("T")
local mix = Kit.mix

local M = {}
M.Id = "Stellare"
M.Name = "Lama Stellare"
M.Button = "STELLA"

---------------------------------------------------------------------
-- COLORI E SPADA
---------------------------------------------------------------------
M.Palette = {
	Core = Color3.fromRGB(255, 252, 240), -- luce di stella
	Edge = Color3.fromRGB(255, 215, 120), -- oro stellare
	Hot = Color3.fromRGB(170, 210, 255), -- bianco-azzurro del cielo
	Dark = Color3.fromRGB(6, 10, 40), -- blu di mezzanotte
	Gold = Color3.fromRGB(255, 200, 80),
	Steel = Color3.fromRGB(26, 34, 78), -- acciaio blu notte
}

-- lama sottile e dorata, a doppio filo, con la guardia a disco
M.Sword = {
	style = "longsword",
	bladeLength = 5.3, bladeWidth = 0.44, bladeThick = 0.1, tipLength = 1.3, handleLength = 1.3,
	guard = "disc", guardSize = 0.95, edge = "double", rune = true, gem = true,
	bladeColor = "Gold", trailLife = 0.28,
}

---------------------------------------------------------------------
-- BATTUTE
---------------------------------------------------------------------
local B = {
	night = 0.02, -- cala la notte
	descend = 0.30, -- una stella scende dal cielo
	catch = 0.95, -- ...e diventa la lama
	lift = 1.45, -- l'attaccante si solleva da terra
	flick = 2.15, -- un colpetto di polso manda la prima stella
	pop = 2.42, -- la stella colpisce
	draw = { 3.05, 3.45, 3.85, 4.25, 4.65 }, -- i cinque tratti della costellazione
	seal = 4.95, -- la figura si chiude
	rise = 5.30, -- sale piu' in alto
	sky = 6.00, -- la lama indica il cielo
	rain = 6.35, -- pioggia di meteore
	m1 = 6.75, m2 = 7.20, m3 = 7.70, -- le tre meteore grandi
	collapse = 8.35, -- la costellazione si stringe
	silence = 8.80, -- un solo punto di luce
	nova = 9.05, -- supernova
	dust = 9.45, -- polvere di stelle
	land = 10.20, -- atterra piano
	dissolve = 10.45, -- la lama torna scintille
	release = 10.90,
	finish = 11.25,
}
local PIN = 0.10 -- ritardo tra il taglio e la stella che si appunta
M.Beats = B
M.Duration = B.finish

M.StartZ = 14
local START = { 0, 0, 14 }
M.EndAttacker = { 0, 0, 14.5 }
M.EndTarget = { 0, 0, -12 }

-- la costellazione: una stella a cinque punte in piedi, sul piano z = 0, attorno al bersaglio
local CENTER = { 0, 7.6, 0 }
local RADIUS = 6.5
local points = {}
do
	local order = { 90, 234, 18, 162, 306 } -- ogni tratto salta una punta: viene fuori la stella
	for i = 1, #order do
		local a = math.rad(order[i])
		points[i] = { CENTER[1] + RADIUS * math.cos(a), CENTER[2] + RADIUS * math.sin(a), 0 }
	end
end
M.Constellation = { center = CENTER, radius = RADIUS, points = points }
M.SkyPoint = { 0, 58, -10 } -- dove compare la costellazione gigante
M.HoldY = 4.6 -- altezza dei piedi del bersaglio quando e' appeso

-- da dove arrivano le tre meteore grandi (direzione stage, verso il cielo) e quanto ci mettono
M.Meteors = {
	{ from = { 0.6, 1, 0.2 }, fall = 0.22, size = 2.2 },
	{ from = { -0.62, 1, 0.1 }, fall = 0.22, size = 2.6 },
	{ from = { 0.04, 1, -0.24 }, fall = 0.26, size = 3.8 },
}

---------------------------------------------------------------------
-- POSE NUOVE DELL'ATTACCANTE (leggere, da "direttore d'orchestra": mano libera aperta)
---------------------------------------------------------------------
-- gambe quando galleggia: una distesa con la punta in giu', l'altra appena raccolta
local floatLegs = {
	RH = { -8, 0, 4 }, RK = { -8, 0, 0 }, RA = { -32, 0, 0 },
	LH = { 28, 0, -4 }, LK = { -54, 0, 0 }, LA = { -26, 0, 0 },
}
local floatLegsB = {
	RH = { 24, 0, 4 }, RK = { -48, 0, 0 }, RA = { -26, 0, 0 },
	LH = { -10, 0, -4 }, LK = { -10, 0, 0 }, LA = { -32, 0, 0 },
}
local closedLegs = {
	RH = { 2, 0, 3 }, RK = { -6, 0, 0 }, RA = { -34, 0, 0 },
	LH = { 12, 0, -3 }, LK = { -28, 0, 0 }, LA = { -30, 0, 0 },
}

-- guarda il cielo che si scurisce
A.gaze = {
	W = { 6, 0, 0 }, N = { 26, 0, 0 },
	RS = { 10, 0, 22 }, RE = { 14, 0, 0 }, LS = { 10, 0, -22 }, LE = { 14, 0, 0 },
	RH = { 2, 0, 5 }, LH = { -2, 0, -5 }, G = { 8, -163, 30 },
}

-- il palmo destro si alza ad accogliere la stella, la sinistra sul petto
A.palmUp = {
	W = { 8, -6, 0 }, N = { 22, -8, 0 },
	RS = { 128, 0, 14 }, RE = { 28, 0, 0 }, G = { -81, 60, -47 },
	LS = { 40, -30, 0 }, LE = { 110, 0, 0 },
	RH = { 4, 0, 6 }, RK = { -6, 0, 0 }, LH = { -6, 0, -6 }, LK = { -8, 0, 0 },
	Off = { 0, 0.02, 0 },
}

-- la stella e' nella mano: la lama si allunga verso l'alto, la sinistra la accompagna
A.receive = {
	W = { -2, 0, 0 }, N = { 6, 0, 0 },
	RS = { 78, 10, 0 }, RE = { 70, 0, 0 }, G = { -56, 1, 9 },
	LS = { 60, -14, 0 }, LE = { 60, 0, 0 },
	RH = { 14, 0, 6 }, RK = { -22, 0, 0 }, LH = { -4, 0, -6 }, LK = { -14, 0, 0 },
	Off = { 0, 0.05, 0 },
}

-- saluto: lama dritta davanti al viso, braccio sinistro morbido lungo il fianco
A.salute = {
	N = { -6, 0, 0 },
	RS = { 70, 22, 0 }, RE = { 104, 0, 0 }, G = { -84, 0, -68 },
	LS = { -12, 0, -16 }, LE = { 18, 0, 0 },
	RH = { 0, 0, 3 }, LH = { 0, 0, -3 },
}

-- sospeso a mezz'aria: lama bassa al fianco, mano sinistra aperta
A.float = mix(floatLegs, {
	W = { 4, 0, 0 }, N = { 4, 0, 0 },
	RS = { 0, 0, 26 }, RE = { 8, 0, 0 }, G = { -12, -170, 29 },
	LS = { 8, 0, -50 }, LE = { 24, 0, 0 },
})

-- colpetto: la lama parte da sinistra...
A.flickWind = mix(floatLegs, {
	W = { 0, 30, 0 }, N = { 0, -24, 0 },
	RS = { 50, 70, 0 }, RE = { 50, 0, 0 }, G = { -67, -58, 64 },
	LS = { 10, 0, -40 }, LE = { 30, 0, 0 },
})

-- ...e si apre a destra: la mano sinistra accompagna la stella verso il bersaglio
A.flickEnd = mix(floatLegs, {
	W = { 0, -16, 0 }, N = { 0, 12, 0 },
	RS = { 80, 0, 30 }, RE = { 6, 0, 0 }, G = { -65, 57, -64 },
	LS = { 84, -8, 0 }, LE = { 10, 0, 0 },
})

-- I CINQUE TRATTI: ogni posa e' la fine di un tratto, come scrivere nell'aria
-- 1) in alto a destra
A.drawA = mix(floatLegsB, {
	W = { 6, -20, 0 }, N = { 10, 14, 0 },
	RS = { 150, 0, 30 }, RE = { 10, 0, 0 }, G = { -64, 125, -110 },
	LS = { 0, 0, -36 }, LE = { 20, 0, 0 },
})
-- 2) in basso a sinistra, di traverso
A.drawB = mix(floatLegs, {
	W = { -10, 34, 0 }, N = { 8, -26, 0 },
	RS = { 40, 68, 0 }, RE = { 20, 0, 0 }, G = { -51, -81, 69 },
	LS = { -20, 0, -44 }, LE = { 30, 0, 0 },
})
-- 3) stoccata dritta: la punta indica il bersaglio
A.drawC = mix(floatLegsB, {
	W = { -4, 30, 0 }, N = { 4, -26, 0 },
	RS = { 88, 26, 0 }, RE = { 2, 0, 0 }, G = { -33, -79, 82 },
	LS = { -30, 0, -50 }, LE = { 10, 0, 0 },
})
-- 4) sventagliata piatta verso destra
A.drawD = mix(floatLegs, {
	W = { 0, -30, 0 }, N = { 0, 22, 0 },
	RS = { 50, -20, 70 }, RE = { 4, 0, 0 }, G = { -43, 39, -74 },
	LS = { 30, 0, -30 }, LE = { 70, 0, 0 },
})
-- 5) in alto a sinistra, sopra la testa
A.drawE = mix(floatLegsB, {
	W = { 6, 20, 0 }, N = { 14, -10, 0 },
	RS = { 160, 30, 0 }, RE = { 12, 0, 0 }, G = { -61, 165, 176 },
	LS = { 0, 0, -30 }, LE = { 16, 0, 0 },
})

-- sigillo: lama di traverso davanti al petto, due dita della sinistra sul piatto
A.seal = mix(closedLegs, {
	N = { -8, 0, 0 },
	RS = { 64, 40, 0 }, RE = { 74, 0, 0 }, G = { -30, 118, -144 },
	LS = { 70, -10, 0 }, LE = { 80, 0, 0 },
})

-- la lama indica il cielo, il braccio libero aperto
A.skyPoint = mix(closedLegs, {
	W = { 10, 0, 0 }, N = { 28, 0, 0 },
	RS = { 178, 0, 4 }, RE = { 2, 0, 0 }, G = { -79, 158, 0 },
	LS = { 10, 0, -70 }, LE = { 10, 0, 0 },
})
A.skyHold = mix(A.skyPoint, {
	W = { 12, 4, 0 }, RS = { 174, 0, 8 }, LS = { 16, 0, -76 }, G = { -81, 147, -52 },
})

-- comanda le meteore: giu' a sinistra, giu' a destra, giu' a due mani
A.cmdL = mix(floatLegs, {
	W = { -12, 26, 0 }, N = { -14, -12, 0 },
	RS = { 60, 40, 0 }, RE = { 10, 0, 0 }, G = { -60, -92, 84 },
	LS = { -10, 0, -60 }, LE = { 16, 0, 0 },
})
A.cmdR = mix(floatLegsB, {
	W = { -12, -26, 0 }, N = { -14, 12, 0 },
	RS = { 50, -20, 50 }, RE = { 8, 0, 0 }, G = { -29, 70, -82 },
	LS = { 60, 0, -30 }, LE = { 50, 0, 0 },
})
A.cmdDown = {
	W = { -24, 0, 0 }, N = { -10, 0, 0 },
	RS = { 64, 14, 0 }, RE = { 30, 0, 0 }, G = { -58, -155, 153 },
	LS = { 64, -14, 0 }, LE = { 30, 0, 0 },
	RH = { 30, 0, 4 }, RK = { -50, 0, 0 }, RA = { -20, 0, 0 },
	LH = { 40, 0, -4 }, LK = { -70, 0, 0 }, LA = { -20, 0, 0 },
}

-- raccoglie: la mano sinistra aperta verso il bersaglio, lama abbassata
A.gather = mix(closedLegs, {
	W = { -4, -12, 0 }, N = { -6, 0, 0 },
	RS = { -6, 0, 24 }, RE = { 10, 0, 0 }, G = { -78, 105, 147 },
	LS = { 86, 0, -4 }, LE = { 4, 0, 0 },
})
-- stringe il pugno al petto, testa china
A.clench = mix(closedLegs, {
	W = { -8, 0, 0 }, N = { -20, 0, 0 },
	RS = { -6, 0, 24 }, RE = { 10, 0, 0 }, G = { -77, 97, 142 },
	LS = { 50, -24, 0 }, LE = { 124, 0, 0 },
})
-- il gesto finale del direttore: la lama taglia l'aria verso destra
A.cutoff = mix(closedLegs, {
	W = { -4, -20, 0 }, N = { -22, 0, 0 },
	RS = { 10, -10, 92 }, RE = { 2, 0, 0 }, G = { -62, -1, -85 },
	LS = { 50, -24, 0 }, LE = { 124, 0, 0 },
})
-- scende piano
A.descend = mix(closedLegs, {
	N = { -10, 0, 0 },
	RS = { 2, 0, 14 }, RE = { 6, 0, 0 }, G = { -13, -169, 16 },
	LS = { 40, -28, 0 }, LE = { 110, 0, 0 },
})
A.landSoft = {
	W = { -8, 0, 0 }, N = { -4, 0, 0 },
	RS = { 2, 0, 16 }, RE = { 10, 0, 0 }, G = { -15, -171, 17 },
	LS = { 40, -28, 0 }, LE = { 110, 0, 0 },
	RH = { 22, 0, 4 }, RK = { -40, 0, 0 }, RA = { 18, 0, 0 },
	LH = { 14, 0, -4 }, LK = { -34, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.15, 0 },
}
-- finale: guarda le scintille salire dal palmo
A.rest = {
	W = { 4, 8, 0 }, N = { 24, 10, 0 },
	RS = { 4, 0, 12 }, RE = { 8, 0, 0 }, G = { 0, -171, 15 },
	LS = { 46, 0, -18 }, LE = { 50, 0, 0 },
	RH = { 0, 0, 4 }, LH = { 0, 0, -4 },
}

---------------------------------------------------------------------
-- POSE NUOVE DEL BERSAGLIO
---------------------------------------------------------------------
-- tirato su per il petto: braccia e gambe restano indietro
T.lift = {
	W = { 22, 0, 0 }, N = { 24, 0, 0 },
	RS = { -30, 0, 30 }, RE = { 10, 0, 0 }, LS = { -30, 0, -30 }, LE = { 10, 0, 0 },
	RH = { -14, 0, 6 }, RK = { -24, 0, 0 }, RA = { -20, 0, 0 },
	LH = { -8, 0, -6 }, LK = { -34, 0, 0 }, LA = { -20, 0, 0 },
}
-- un braccio dopo l'altro viene aperto dai fili di luce
T.liftB = mix(T.lift, { RS = { -6, 0, 84 }, RE = { 4, 0, 0 }, W = { 16, -8, 0 } })
T.liftC = mix(T.liftB, { LS = { -6, 0, -84 }, LE = { 4, 0, 0 }, W = { 14, 0, 0 }, N = { 16, 0, 0 } })
-- appeso nella costellazione: braccia aperte, testa china
T.held = {
	W = { -4, 0, 0 }, N = { -28, 0, 0 },
	RS = { 0, 0, 88 }, RE = { 4, 0, 0 }, LS = { 0, 0, -88 }, LE = { 4, 0, 0 },
	RH = { 2, 0, 2 }, RK = { -6, 0, 0 }, RA = { -24, 0, 0 },
	LH = { 6, 0, -2 }, LK = { -14, 0, 0 }, LA = { -24, 0, 0 },
}
T.heldUp = mix(T.held, {
	W = { 16, 0, 0 }, N = { 30, 0, 0 }, RS = { -10, 0, 96 }, LS = { -10, 0, -96 },
	RK = { -20, 0, 0 }, LK = { -30, 0, 0 },
})
T.joltL = mix(T.held, {
	W = { 10, -20, 0 }, N = { 10, 20, 12 }, RS = { -20, 0, 100 }, LS = { 20, 0, -70 },
	RH = { 30, 0, 4 }, RK = { -50, 0, 0 }, LH = { -16, 0, -4 }, LK = { -20, 0, 0 },
})
T.joltR = mix(T.held, {
	W = { 10, 20, 0 }, N = { 10, -20, -12 }, RS = { 20, 0, 70 }, LS = { -20, 0, -100 },
	RH = { -16, 0, 4 }, RK = { -20, 0, 0 }, LH = { 30, 0, -4 }, LK = { -50, 0, 0 },
})
T.joltDown = mix(T.held, {
	W = { -26, 0, 0 }, N = { -34, 0, 0 }, RS = { 30, 0, 80 }, LS = { 30, 0, -80 },
	RH = { 40, 0, 4 }, RK = { -60, 0, 0 }, LH = { 30, 0, -4 }, LK = { -70, 0, 0 },
})
-- la figura che si stringe lo schiaccia
T.curl = {
	W = { -30, 0, 0 }, N = { -30, 0, 0 },
	RS = { 50, 30, 0 }, RE = { 110, 0, 0 }, LS = { 50, -30, 0 }, LE = { 110, 0, 0 },
	RH = { 70, 0, 4 }, RK = { -100, 0, 0 }, LH = { 70, 0, -4 }, LK = { -100, 0, 0 },
}

M.PoseLibrary = { A = A, T = T }

---------------------------------------------------------------------
-- TRACCE POSE
---------------------------------------------------------------------
local d = B.draw
local drawPoses = { A.drawA, A.drawB, A.drawC, A.drawD, A.drawE }

local aPoses = {
	{ t = 0.00, p = mix(A.idle, { G = A.gaze.G }) },
	{ t = 0.26, p = A.gaze, e = "sineInOut" },
	{ t = 0.62, p = A.palmUp, e = "sineInOut" },
	{ t = B.catch, p = A.palmUp },
	{ t = 1.14, p = A.receive, e = "quadOut" },
	{ t = 1.30, p = A.receive },
	{ t = B.lift, p = A.salute, e = "sineInOut" },
	{ t = 1.66, p = A.salute },
	{ t = 2.07, p = A.flickWind, e = "sineInOut" },
	{ t = B.flick, p = A.flickEnd, e = "quadIn" },
	{ t = 2.50, p = A.flickEnd },
	{ t = 2.90, p = A.float, e = "sineInOut" },
	{ t = d[1] - 0.09, p = A.float },
}
for i = 1, 5 do
	-- tratto rapido, poi la posa resta mentre l'attaccante scivola verso il prossimo punto
	table.insert(aPoses, { t = d[i], p = drawPoses[i], e = "quadIn" })
	if i < 5 then
		table.insert(aPoses, { t = d[i + 1] - 0.10, p = drawPoses[i] })
	end
end
local aTail = {
	{ t = B.seal - 0.12, p = A.drawE },
	{ t = B.seal, p = A.seal, e = "quadIn" },
	{ t = B.rise, p = A.seal },
	{ t = 5.72, p = A.float, e = "sineInOut" },
	{ t = B.sky - 0.02, p = A.skyPoint, e = "quartOut" },
	{ t = 6.40, p = A.skyHold, e = "sineInOut" },
	{ t = B.m1 - 0.22, p = A.skyPoint, e = "sineInOut" },
	{ t = B.m1, p = A.cmdL, e = "quadIn" },
	{ t = B.m1 + 0.12, p = A.cmdL },
	{ t = B.m2 - 0.20, p = A.skyHold, e = "quadOut" },
	{ t = B.m2, p = A.cmdR, e = "quadIn" },
	{ t = B.m2 + 0.12, p = A.cmdR },
	{ t = B.m3 - 0.22, p = A.skyPoint, e = "quadOut" },
	{ t = B.m3, p = A.cmdDown, e = "quadIn" },
	{ t = 7.95, p = A.cmdDown },
	{ t = B.collapse, p = A.gather, e = "sineInOut" },
	{ t = 8.62, p = A.gather },
	{ t = B.silence, p = A.clench, e = "quadIn" },
	{ t = B.nova - 0.01, p = A.clench },
	{ t = B.nova + 0.07, p = A.cutoff, e = "expoOut" },
	{ t = 9.50, p = A.cutoff },
	{ t = 9.85, p = A.descend, e = "sineInOut" },
	{ t = B.land - 0.06, p = A.descend },
	{ t = B.land + 0.12, p = A.landSoft, e = "quadOut" },
	{ t = B.dissolve + 0.25, p = A.rest, e = "sineInOut" },
	{ t = B.finish, p = A.rest },
}
for i = 1, #aTail do
	table.insert(aPoses, aTail[i])
end
M.AttackerPoses = aPoses

local tPoses = {
	{ t = 0.00, p = T.idle },
	{ t = 1.30, p = T.idle },
	{ t = 1.80, p = T.guard, e = "sineInOut" },
	{ t = B.pop - 0.02, p = T.guard },
	{ t = B.pop, p = T.hit2, e = "linear" },
	{ t = 2.75, p = T.stagger, e = "quadOut" },
	{ t = d[1] + PIN - 0.02, p = T.stagger },
	{ t = d[1] + PIN, p = T.lift, e = "linear" },
	{ t = d[2] + PIN - 0.02, p = T.lift },
	{ t = d[2] + PIN + 0.04, p = T.liftB, e = "quadOut" },
	{ t = d[3] + PIN - 0.02, p = T.liftB },
	{ t = d[3] + PIN + 0.04, p = T.liftC, e = "quadOut" },
	{ t = d[4] + PIN - 0.02, p = T.liftC },
	{ t = d[4] + PIN + 0.04, p = T.heldUp, e = "quadOut" },
	{ t = d[5] + PIN - 0.02, p = T.heldUp },
	{ t = d[5] + PIN + 0.08, p = T.held, e = "quadOut" },
	{ t = B.seal - 0.01, p = T.held },
	{ t = B.seal, p = T.heldUp, e = "linear" },
	{ t = 5.20, p = T.heldUp },
	{ t = 5.70, p = T.held, e = "sineInOut" },
	{ t = B.m1 - 0.01, p = T.held },
	{ t = B.m1, p = T.joltL, e = "linear" },
	{ t = 7.02, p = T.held, e = "quadOut" },
	{ t = B.m2 - 0.01, p = T.held },
	{ t = B.m2, p = T.joltR, e = "linear" },
	{ t = 7.48, p = T.held, e = "quadOut" },
	{ t = B.m3 - 0.01, p = T.held },
	{ t = B.m3, p = T.joltDown, e = "linear" },
	{ t = 8.05, p = T.held, e = "quadOut" },
	{ t = B.collapse, p = T.held },
	{ t = B.silence, p = T.curl, e = "quadIn" },
	{ t = B.nova - 0.01, p = T.curl },
	{ t = B.nova, p = T.blast, e = "linear" },
	{ t = 9.55, p = T.blast },
	{ t = 9.95, p = T.lying, e = "quadIn" },
	{ t = B.finish, p = T.lying },
}
M.TargetPoses = tPoses

---------------------------------------------------------------------
-- TRACCE RADICE  (pos = {x, y, z} stage, rot = {beccheggio, imbardata, rollio} gradi)
---------------------------------------------------------------------
local faceYaw = Kit.faceYaw

-- dove sta l'attaccante a ogni tratto: un arco davanti al bersaglio, da destra a sinistra
local drawSpots = {
	{ 5.5, 2.0, 9.0 },
	{ 3.0, 2.9, 10.2 },
	{ 0.0, 2.2, 10.8 },
	{ -3.0, 3.1, 10.2 },
	{ -5.5, 2.5, 9.0 },
}
M.DrawSpots = drawSpots

local aRoot = {
	{ t = 0.00, pos = START, rot = { 0, 0, 0 } },
	{ t = B.lift, pos = START, rot = { 0, 0, 0 } },
	{ t = 1.98, pos = { 0, 1.3, 14 }, rot = { 0, 0, 0 }, e = "sineInOut" },
	{ t = B.flick, pos = { 0, 1.4, 13.8 }, rot = { 0, 0, 0 } },
	{ t = 2.55, pos = { 0, 1.55, 13.6 }, rot = { 0, 0, 0 }, e = "sineInOut" },
}
for i = 1, 5 do
	local s = drawSpots[i]
	local yaw = faceYaw(s[1], s[3], 0, 0)
	local roll = 5
	if i % 2 == 0 then
		roll = -5
	end
	table.insert(aRoot, { t = d[i], pos = s, rot = { -4, yaw, roll }, e = "sineInOut" })
end
local aRootTail = {
	{ t = B.seal, pos = { -5.9, 2.7, 9.3 }, rot = { 0, faceYaw(-5.9, 9.3, 0, 0), 0 }, e = "quadOut" },
	{ t = B.rise, pos = { -5.9, 2.8, 9.4 }, rot = { 0, faceYaw(-5.9, 9.4, 0, 0), 0 } },
	{ t = 5.92, pos = { 0, 7.0, 15.5 }, rot = { 0, 0, 0 }, e = "sineInOut" },
	{ t = 7.00, pos = { 0, 7.5, 15.5 }, rot = { 0, 0, 0 }, e = "sineInOut" },
	{ t = 8.10, pos = { 0, 7.1, 15.4 }, rot = { 0, 0, 0 }, e = "sineInOut" },
	{ t = B.silence, pos = { 0, 6.9, 15.0 }, rot = { 0, 0, 0 }, e = "sineInOut" },
	{ t = 9.50, pos = { 0, 6.9, 15.0 }, rot = { 0, 0, 0 } },
	{ t = B.land, pos = { 0, 0, 14.5 }, rot = { 0, 0, 0 }, e = "sineInOut" },
	{ t = B.finish, pos = M.EndAttacker, rot = { 0, 0, 0 } },
}
for i = 1, #aRootTail do
	table.insert(aRoot, aRootTail[i])
end
M.AttackerRoot = aRoot

-- il bersaglio sale a scatti, un gradino per ogni stella appuntata
local HY = M.HoldY
local steps = { 1.1, 2.1, 3.1, 3.9, HY }
local tRoot = {
	{ t = 0.00, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = B.pop, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 2.70, pos = { 0.2, 0, -0.9 }, rot = { 0, 172, 3 }, e = "expoOut" },
	{ t = d[1] + PIN, pos = { 0.2, 0, -0.9 }, rot = { 0, 172, 0 } },
}
do
	local sway = { { 0.3, -0.4, 6 }, { -0.25, -0.2, -6 }, { 0.2, -0.1, 5 }, { -0.1, 0, -4 }, { 0, 0, 0 } }
	for i = 1, 5 do
		local s = sway[i]
		table.insert(tRoot, { t = d[i] + PIN + 0.16, pos = { s[1], steps[i], s[2] }, rot = { 0, 180, s[3] }, e = "expoOut" })
		if i < 5 then
			table.insert(tRoot, { t = d[i + 1] + PIN, pos = { s[1], steps[i] - 0.12, s[2] }, rot = { 0, 180, s[3] * 0.5 }, e = "sineInOut" })
		end
	end
end
local tRootTail = {
	{ t = B.seal, pos = { 0, HY, 0 }, rot = { 0, 180, 0 } },
	{ t = B.seal + 0.08, pos = { 0, HY + 0.3, 0 }, rot = { 0, 180, 0 }, e = "expoOut" },
	{ t = 5.80, pos = { 0, HY, 0 }, rot = { 0, 180, 0 }, e = "sineInOut" },
	{ t = B.m1, pos = { 0, HY, 0 }, rot = { 0, 180, 0 } },
	{ t = B.m1 + 0.08, pos = { -0.55, HY - 0.35, -0.2 }, rot = { 0, 180, 12 }, e = "expoOut" },
	{ t = 7.05, pos = { 0, HY, 0 }, rot = { 0, 180, 0 }, e = "sineInOut" },
	{ t = B.m2, pos = { 0, HY, 0 }, rot = { 0, 180, 0 } },
	{ t = B.m2 + 0.08, pos = { 0.55, HY - 0.35, -0.1 }, rot = { 0, 180, -12 }, e = "expoOut" },
	{ t = 7.50, pos = { 0, HY, 0 }, rot = { 0, 180, 0 }, e = "sineInOut" },
	{ t = B.m3, pos = { 0, HY, 0 }, rot = { 0, 180, 0 } },
	{ t = B.m3 + 0.08, pos = { 0, HY - 0.8, 0.25 }, rot = { -10, 180, 0 }, e = "expoOut" },
	{ t = 8.10, pos = { 0, HY, 0 }, rot = { 0, 180, 0 }, e = "sineInOut" },
	{ t = B.nova, pos = { 0, HY, 0 }, rot = { 0, 180, 0 } },
	{ t = 9.50, pos = { 0, 10.5, -7 }, rot = { 60, 400, 0 }, e = "quartOut" },
	{ t = 9.95, pos = { 0, 0, -12 }, rot = { 90, 540, 0 }, e = "quadIn" },
	{ t = B.finish, pos = M.EndTarget, rot = { 90, 540, 0 } },
}
for i = 1, #tRootTail do
	table.insert(tRoot, tRootTail[i])
end
M.TargetRoot = tRoot

---------------------------------------------------------------------
-- CAMERA: gru lente, inquadrature larghe, tanto cielo
-- (pos stage; look = punto fisso  oppure  follow = "A"/"T" + lo = offset; e = "hold" = stacco)
---------------------------------------------------------------------
M.Camera = {
	-- 1. da dietro, bassa, verso il cielo che si scurisce
	{ t = 0.00, pos = { 6.5, 1.0, 25.0 }, look = { 0, 5.0, 8 }, fov = 56 },
	{ t = 0.90, pos = { 5.8, 1.4, 26.0 }, look = { 0.3, 6.4, 8 }, fov = 54, e = "sineInOut" },
	-- 2. la stella nella mano
	{ t = 0.95, pos = { -7.5, 4.4, 4.6 }, follow = "A", lo = { 0.3, 1.5, 0 }, fov = 46, e = "hold" },
	{ t = 1.44, pos = { -8.0, 4.0, 4.2 }, follow = "A", lo = { 0.2, 1.4, 0 }, fov = 42, e = "sineInOut" },
	-- 3. di lato, larga: si stacca da terra
	{ t = 1.45, pos = { 15, 1.6, 9.5 }, look = { 0, 3.4, 7.5 }, fov = 56, e = "hold" },
	{ t = 2.12, pos = { 15.5, 2.6, 10.5 }, look = { 0, 3.8, 7.5 }, fov = 54, e = "sineInOut" },
	-- 4. sopra la spalla: la prima stella parte
	{ t = 2.13, pos = { 5.6, 5.8, 25.5 }, look = { 0, 3.0, 2 }, fov = 40, e = "hold" },
	{ t = 2.41, pos = { 5.3, 5.6, 24.7 }, look = { 0, 3.0, 2 }, fov = 38, e = "sineInOut" },
	-- 5. sul bersaglio
	{ t = 2.42, pos = { -7.0, 2.2, 8.0 }, follow = "T", lo = { 0, 0, 0 }, fov = 46, e = "hold" },
	{ t = 2.96, pos = { -7.6, 2.6, 8.8 }, follow = "T", lo = { 0, 0.4, 0 }, fov = 48, e = "sineInOut" },
	-- 6. gru frontale bassa: la costellazione nasce contro il cielo, l'attaccante scivola sotto
	{ t = 2.98, pos = { -4.0, 3.2, 25.0 }, look = { 0, 7.2, 0 }, fov = 58, e = "hold" },
	{ t = 3.84, pos = { -8.5, 4.6, 24.0 }, look = { 0, 7.4, 0 }, fov = 58, e = "sineInOut" },
	-- 7. dal basso, di fianco: le linee d'oro contro il cielo
	{ t = 3.85, pos = { -18, 1.2, 12.5 }, look = { 0, 7.4, 2.5 }, fov = 60, e = "hold" },
	{ t = 4.62, pos = { -17, 1.3, 15.0 }, look = { 0, 7.6, 2.5 }, fov = 58, e = "sineInOut" },
	-- 8. frontale: la figura si chiude
	{ t = 4.63, pos = { 1.5, 8.2, 21.5 }, look = { 0, 7.6, 0 }, fov = 58, e = "hold" },
	{ t = B.seal, pos = { 0.6, 7.9, 19.5 }, look = { 0, 7.6, 0 }, fov = 56, e = "sineInOut" },
	{ t = 5.28, pos = { 0, 7.7, 18.0 }, look = { 0, 7.6, 0 }, fov = 54, e = "sineInOut" },
	-- 9. segue l'attaccante che sale
	{ t = 5.30, pos = { 7.5, 2.4, 20.5 }, follow = "A", lo = { 0, 0.6, 0 }, fov = 52, e = "hold" },
	{ t = 5.96, pos = { 6.0, 4.6, 22.5 }, follow = "A", lo = { 0, 1.2, 0 }, fov = 50, e = "sineInOut" },
	-- 10. dal basso verso il cielo: la costellazione gigante
	{ t = 5.98, pos = { 1.4, 2.0, 24.0 }, look = { 0, 24, 4 }, fov = 76, e = "hold" },
	{ t = 6.33, pos = { 1.8, 1.8, 25.0 }, look = { 0, 25, 3 }, fov = 78, e = "sineInOut" },
	-- 11. bassa e larga: la pioggia di meteore
	{ t = 6.35, pos = { -22, 1.2, 16 }, look = { 0, 8.0, 5 }, fov = 66, e = "hold" },
	{ t = 6.98, pos = { -23, 1.4, 18 }, look = { 0, 8.0, 5 }, fov = 66, e = "sineInOut" },
	-- 12. gru alta di tre quarti
	{ t = 7.00, pos = { 18, 17, 24 }, look = { 0, 6.0, 5 }, fov = 58, e = "hold" },
	{ t = 7.56, pos = { 16, 19, 25.5 }, look = { 0, 6.0, 5 }, fov = 58, e = "sineInOut" },
	-- 13. controcampo da dietro il bersaglio: l'ultima meteora viene dritta giu'
	{ t = 7.58, pos = { -9.0, 1.5, -14.0 }, look = { 0, 9.0, 6 }, fov = 60, e = "hold" },
	{ t = 8.18, pos = { -9.8, 1.8, -15.5 }, look = { 0, 8.8, 6 }, fov = 60, e = "sineInOut" },
	-- 14. sopra la spalla: la mano aperta, la figura comincia a stringersi
	{ t = 8.20, pos = { 14.0, 11.0, 32.0 }, look = { 0, 8.0, 3 }, fov = 38, e = "hold" },
	{ t = 8.58, pos = { 13.2, 10.8, 30.5 }, look = { 0, 8.0, 3 }, fov = 36, e = "sineInOut" },
	-- 15. sul bersaglio: resta un punto solo, la camera si avvicina piano
	{ t = 8.60, pos = { 3.4, 8.0, 13.0 }, look = { 0, 7.6, 0.5 }, fov = 46, e = "hold" },
	{ t = B.nova, pos = { 2.4, 7.8, 10.0 }, look = { 0, 7.6, 0.5 }, fov = 40, e = "sineInOut" },
	{ t = B.nova + 0.02, pos = { 2.4, 7.8, 10.0 }, look = { 0, 7.6, 0.5 }, fov = 40 },
	-- 16. larga: la supernova
	{ t = B.nova + 0.03, pos = { 17, 5.5, 19 }, look = { 0, 7.5, 0 }, fov = 72, e = "hold" },
	{ t = 9.62, pos = { 21, 7.5, 23 }, look = { 0, 7.0, -2 }, fov = 68, e = "quadOut" },
	-- 17. il bersaglio cade tra la polvere di stelle
	{ t = 9.64, pos = { -12, 1.2, -19 }, follow = "T", lo = { 0, 0.6, 0 }, fov = 52, e = "hold" },
	{ t = 10.02, pos = { -12.6, 1.5, -20 }, follow = "T", lo = { 0, 1.2, 0 }, fov = 50, e = "sineInOut" },
	-- 18. l'attaccante tocca terra
	{ t = 10.04, pos = { -12.5, 1.2, 10.5 }, follow = "A", lo = { 0, -0.2, 0 }, fov = 50, e = "hold" },
	{ t = B.release, pos = { -11.8, 1.5, 11.5 }, follow = "A", lo = { 0, 0.2, 0 }, fov = 47, e = "sineInOut" },
	{ t = B.finish, pos = { -11.8, 1.5, 11.5 }, follow = "A", lo = { 0, 0.2, 0 }, fov = 47 },
}

---------------------------------------------------------------------
-- EVENTI  ("impact" = sequenza di impact frames + hitstop, "hit" = frazione del danno)
---------------------------------------------------------------------
local ev = {
	{ t = B.night, name = "nightFall" },
	{ t = B.descend, name = "starDescend", dur = B.catch - B.descend },
	{ t = B.catch, name = "starCatch" },
	{ t = B.lift, name = "liftOff" },
	{ t = 1.96, name = "glint", size = 5, pitch = 2.3 },
	{ t = 2.08, name = "trailOn" },
	{ t = B.flick, name = "flickStar", dur = B.pop - B.flick },
	{ t = 2.30, name = "trailOff" },
	{ t = B.pop, name = "starPop", impact = "pop", hit = 0.06 },
	{ t = B.pop + 0.02, name = "popBloom" },
}
for i = 1, 5 do
	table.insert(ev, { t = d[i] - 0.08, name = "trailOn" })
	table.insert(ev, { t = d[i], name = "drawCut", index = i, dur = PIN })
	table.insert(ev, { t = d[i] + PIN, name = "pinStar", index = i, hit = 0.03 })
	table.insert(ev, { t = d[i] + 0.18, name = "trailOff" })
end
local ev2 = {
	{ t = B.seal, name = "sealFigure", impact = "seal", hit = 0.10 },
	{ t = B.seal + 0.02, name = "sealBloom" },
	{ t = B.rise, name = "riseHigh" },
	{ t = 5.86, name = "trailOn" },
	{ t = B.sky, name = "skyCall", impact = "sky" },
	{ t = B.sky + 0.02, name = "skyBloom" },
	{ t = 6.12, name = "trailOff" },
	{ t = B.rain, name = "rainStart" },
	{ t = B.m1 - M.Meteors[1].fall, name = "meteorFall", index = 1 },
	{ t = B.m1 - 0.06, name = "trailOn" },
	{ t = B.m1, name = "meteorHit", index = 1, impact = "meteor1", hit = 0.10 },
	{ t = B.m1 + 0.02, name = "meteorBurst", index = 1 },
	{ t = B.m1 + 0.12, name = "trailOff" },
	{ t = B.m2 - M.Meteors[2].fall, name = "meteorFall", index = 2 },
	{ t = B.m2 - 0.06, name = "trailOn" },
	{ t = B.m2, name = "meteorHit", index = 2, impact = "meteor2", hit = 0.10 },
	{ t = B.m2 + 0.02, name = "meteorBurst", index = 2 },
	{ t = B.m2 + 0.12, name = "trailOff" },
	{ t = B.m3 - M.Meteors[3].fall, name = "meteorFall", index = 3 },
	{ t = B.m3 - 0.06, name = "trailOn" },
	{ t = B.m3, name = "meteorHit", index = 3, impact = "meteor3", hit = 0.14 },
	{ t = B.m3 + 0.02, name = "meteorBurst", index = 3 },
	{ t = B.m3 + 0.12, name = "trailOff" },
	{ t = B.collapse, name = "collapse", dur = B.silence - B.collapse },
	{ t = B.silence, name = "silence", impact = "silence" },
	{ t = B.nova, name = "nova", impact = "nova", hit = 0.35 },
	{ t = B.nova + 0.04, name = "novaWave" },
	{ t = B.dust, name = "stardust" },
	{ t = B.land, name = "softLanding" },
	{ t = B.dissolve, name = "starDissolve" },
	{ t = B.dissolve + 0.12, name = "dawn" },
	{ t = B.release, name = "cameraRelease" },
}
for i = 1, #ev2 do
	table.insert(ev, ev2[i])
end
M.Events = ev

---------------------------------------------------------------------
-- IMPACT FRAMES - disegnati a mano, un frame alla volta (vedi ImpactFrames per i campi).
--
-- Stile "celeste": poco bianco/nero a strobo, tanto oro sul nero. Il cielo di notte e'
-- bg = "white" + tint = "dark" (un fondo piatto blu mezzanotte), pieno di puntini-stella;
-- orbite sottili (rings), stelle a quattro e otto punte fatte di tagli incrociati,
-- le linee della costellazione, e ogni tanto una tavola a china su carta.
---------------------------------------------------------------------

-- piccolo generatore pseudo-casuale (dati puri: niente Random qui)
local function lcg(seed)
	local s = seed % 2147483647
	if s <= 0 then
		s = s + 2147483646
	end
	return function()
		s = (s * 16807) % 2147483647
		return s / 2147483647
	end
end

local function join(...)
	local out = {}
	local lists = { ... }
	for i = 1, #lists do
		local l = lists[i]
		for j = 1, #l do
			out[#out + 1] = l[j]
		end
	end
	return out
end

-- cielo stellato: n puntini sparsi (blobs), lasciando libero il centro
local function sky(seed, n, col, col2)
	local r = lcg(seed)
	local out = {}
	for i = 1, n do
		local x = (r() * 2 - 1) * 0.92
		local y = (r() * 2 - 1) * 0.52
		local size = 0.0025 + r() * r() * 0.007
		local c = col
		if col2 and i % 4 == 0 then
			c = col2
		end
		if x * x + y * y > 0.03 then
			out[#out + 1] = { x, y, size, c }
		end
	end
	return out
end

-- stella a quattro punte (due tagli lunghi in croce) + quattro raggi corti di traverso
local function star4(x, y, size, w, col, rot, diag)
	rot = rot or 0
	local out = {
		{ x, y, 90 + rot, size, w, col },
		{ x, y, rot, size * 0.8, w, col },
	}
	if diag ~= false then
		out[#out + 1] = { x, y, 45 + rot, size * (diag or 0.36), w * 0.5, col }
		out[#out + 1] = { x, y, -45 + rot, size * (diag or 0.36), w * 0.5, col }
	end
	return out
end

-- segmento da (x0, y0) a (x1, y1) come taglio (y verso il basso, angolo positivo = sale a destra)
local function seg(x0, y0, x1, y1, w, col, stretch)
	local dx = x1 - x0
	local dy = y1 - y0
	local len = math.sqrt(dx * dx + dy * dy) * (stretch or 1.12)
	return { (x0 + x1) / 2, (y0 + y1) / 2, math.deg(math.atan2(-dy, dx)), len, w, col }
end

-- le cinque punte della costellazione sullo schermo (raggio r attorno al bersaglio)
local function vertices(r)
	local order = { 90, 234, 18, 162, 306 }
	local out = {}
	for i = 1, 5 do
		local a = math.rad(order[i])
		out[i] = { r * math.cos(a), -r * math.sin(a) }
	end
	return out
end

-- le linee della stella: count = quante (5 = chiusa); kind "ink" aggiunge il seme della pennellata
local function penta(r, w, col, count, kind)
	local v = vertices(r)
	local out = {}
	for i = 1, (count or 5) do
		local a = v[i]
		local b = v[(i % 5) + 1]
		local s = seg(a[1], a[2], b[1], b[2], w, col, 1.04)
		if kind == "ink" then
			s[7] = 30 + i * 7
		end
		out[#out + 1] = s
	end
	return out
end

-- una stellina su ogni punta
local function vertexStars(r, size, w, col)
	local v = vertices(r)
	local out = {}
	for i = 1, 5 do
		local s = star4(v[i][1], v[i][2], size, w, col, 0, false)
		out[#out + 1] = s[1]
		out[#out + 1] = s[2]
	end
	return out
end

local function vertexBlobs(r, size, col)
	local v = vertices(r)
	local out = {}
	for i = 1, 5 do
		out[i] = { v[i][1], v[i][2], size, col }
	end
	return out
end

local Seq = {}

---------------------------------------------------------------------
-- 1) La prima stella: un "pop" piccolo e pulito
---------------------------------------------------------------------
Seq.pop = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		streaks = star4(0, 0, 1.3, 0.03, "white", 0),
		blobs = sky(11, 26, "white"),
		cam = { dx = 0, dy = 0, zoom = 1.08, roll = 0 },
	},
	{
		n = 3, bg = "white", tint = "dark", fig = "edge", out = "white", boil = 1.0,
		rings = { { 0, 0, 0.17, 0.008, "edge" }, { 0, 0, 0.27, 0.004, "white", 20, 160 }, { 0, 0, 0.27, 0.004, "white", 200, 340 } },
		streaks = star4(0, 0, 0.9, 0.014, "edge", 45, false),
		blobs = sky(12, 40, "white", "edge"),
		cam = { dx = 0.12, dy = -0.05, zoom = 1.12, roll = 2 },
	},
	{
		n = 1, bg = "black", fig = "edge", out = "white",
		rays = { n = 12, seed = 13, r0 = 0.24, r1 = 1.6, w = 0.008, col = "edge" },
		cam = { dx = -0.1, dy = 0.04, zoom = 1.08, roll = -1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.2 }, cam = { dx = 0, dy = 0, zoom = 1.03, roll = 0 } },
}

---------------------------------------------------------------------
-- 2) La costellazione si chiude: la stella a cinque punte attorno al bersaglio
---------------------------------------------------------------------
local PR = 0.36 -- raggio della figura a schermo nell'inquadratura frontale
Seq.seal = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		streaks = penta(PR, 0.012, "white"),
		blobs = join(vertexBlobs(PR, 0.016, "white"), sky(21, 30, "white")),
		cam = { dx = 0, dy = 0, zoom = 1.06, roll = 0 },
	},
	{
		n = 2, bg = "white", tint = "dark", fig = "edge", out = "white",
		streaks = join(penta(PR, 0.03, "edge"), vertexStars(PR, 0.2, 0.008, "white")),
		rings = { { 0, 0, 0.43, 0.006, "edge" } },
		blobs = sky(22, 46, "white", "hot"),
		cam = { dx = 0.1, dy = 0.06, zoom = 1.1, roll = 1.5 },
	},
	{
		-- tavola a china: la figura tracciata a pennello, tratteggio e retino negli angoli
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		ink = penta(PR + 0.01, 0.024, "ink", 5, "ink"),
		rings = { { 0, 0, 0.45, 0.005, "ink", 10, 80 }, { 0, 0, 0.45, 0.005, "ink", 100, 170 }, { 0, 0, 0.45, 0.005, "ink", 190, 350 } },
		hatch = { { -0.66, 0.34, 0.4, 0.24, 36, 12, 3, "ink", 0.004 }, { 0.66, -0.34, 0.4, 0.24, 36, 12, 5, "ink", 0.004 } },
		dots = { { 0.62, 0.32, 0.5, 0.3, 0, 0.04, 0.012, "ink" } },
		blobs = vertexBlobs(PR + 0.01, 0.02, "ink"),
		cam = { dx = -0.12, dy = -0.05, zoom = 1.14, roll = -2 },
	},
	{
		n = 1, bg = "black", fig = "edge", out = "white",
		streaks = vertexStars(PR, 0.42, 0.012, "edge"),
		blobs = { { 0, 0, 0.05, "white" } },
		cam = { dx = 0.14, dy = 0.04, zoom = 1.16, roll = 2 },
	},
	{
		n = 3, bg = "white", tint = "dark", fig = "white", out = "edge", boil = 1.0,
		rays = { n = 40, seed = 23, r0 = 0.46, r1 = 1.9, w = 0.006, col = "edge" },
		streaks = penta(PR, 0.01, "white"),
		rings = { { 0, 0, 0.44, 0.008, "edge" }, { 0, 0, 0.5, 0.003, "white" } },
		blobs = vertexBlobs(PR, 0.018, "white"),
		cam = { dx = -0.06, dy = 0, zoom = 1.12, roll = -1 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.2,
		rays = { n = 60, seed = 24, r0 = 0.5, r1 = 1.9, w = 0.006, col = "ink" },
		ink = penta(PR, 0.012, "ink", 5, "ink"),
		dots = { { -0.62, -0.32, 0.5, 0.3, 180, 0.04, 0.012, "ink" } },
		cam = { dx = 0.05, dy = 0.03, zoom = 1.08, roll = 1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.3 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
	{ n = 1, bg = "tone", flash = { "white", 0.12 } },
}

---------------------------------------------------------------------
-- 3) La lama indica il cielo (vista dal basso): orbite sopra la testa
---------------------------------------------------------------------
Seq.sky = {
	focus = "A",
	{
		n = 2, bg = "black", figA = "white", fig = "white",
		streaks = { { 0, -0.7, 90, 2.6, 0.02, "white" } },
		blobs = sky(31, 40, "white"),
		cam = { dx = 0, dy = 0.2, zoom = 1.06, roll = 0 },
	},
	{
		n = 3, bg = "white", tint = "dark", figA = "edge", fig = "edge", out = "white", boil = 1.2,
		rings = { { 0, -0.95, 0.6, 0.008, "edge", 205, 335 }, { 0, -0.95, 0.74, 0.004, "white", 215, 325 }, { 0, -0.95, 0.46, 0.004, "hot", 200, 340 } },
		streaks = join({ { 0, -0.7, 90, 2.6, 0.012, "edge" } }, star4(0, -0.42, 0.5, 0.01, "white", 0, false)),
		blobs = sky(32, 56, "white", "edge"),
		cam = { dx = 0.05, dy = 0.4, zoom = 1.1, roll = 1 },
	},
	{
		n = 3, bg = "white", tint = "paper", figA = "ink", fig = "ink", boil = 1.3,
		lines = { angle = 90, n = 26, seed = 33, w = 0.006, col = "ink", gap = 0.2, len = 1.5 },
		ink = { { 0, -0.62, 90, 2.2, 0.03, "ink", 34 } },
		hatch = { { -0.6, 0.3, 0.36, 0.3, 70, 10, 4, "ink", 0.004 }, { 0.6, 0.3, 0.36, 0.3, -70, 10, 6, "ink", 0.004 } },
		cam = { dx = -0.05, dy = 0.5, zoom = 1.12, roll = -1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.25 }, cam = { dx = 0, dy = 0.15, zoom = 1.04, roll = 0 } },
}

---------------------------------------------------------------------
-- 4) Prima meteora: in diagonale, dall'alto a destra
---------------------------------------------------------------------
Seq.meteor1 = {
	focus = "T",
	{
		n = 2, bg = "white", tint = "dark", fig = "white",
		ink = { { 0.1, -0.08, 52, 3.2, 0.13, "edge", 41 } },
		streaks = { { 0.1, -0.08, 52, 3.4, 0.02, "white" } },
		blobs = sky(41, 36, "white"),
		cam = { dx = -0.2, dy = 0.2, zoom = 1.1, roll = 3 },
	},
	{
		n = 1, bg = "black", fig = "edge", out = "white",
		streaks = { { 0, 0, 52, 3.4, 0.05, "white" } },
		blobs = { { 0, 0, 0.07, "white" }, { -0.2, 0.22, 0.02, "white" }, { -0.3, 0.4, 0.012, "white" } },
		cam = { dx = 0.3, dy = -0.3, zoom = 1.16, roll = -3 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		lines = { angle = 52, n = 30, seed = 42, w = 0.007, col = "ink", gap = 0.16, len = 1.6 },
		ink = { { 0.04, -0.03, 52, 3.0, 0.06, "ink", 43 } },
		splat = { { -0.06, 0.07, 0.03, "ink", 4 } },
		hatch = { { -0.6, 0.34, 0.4, 0.2, -38, 10, 2, "ink", 0.004 } },
		cam = { dx = -0.25, dy = 0.25, zoom = 1.18, roll = 4 },
	},
	{
		n = 1, bg = "black", fig = "white",
		rays = { n = 20, seed = 44, r0 = 0.3, r1 = 1.8, w = 0.012, col = "edge" },
		cam = { dx = 0.15, dy = -0.1, zoom = 1.1, roll = -2 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.25 }, cam = { dx = 0, dy = 0.05, zoom = 1.04, roll = 0 } },
}

---------------------------------------------------------------------
-- 5) Seconda meteora (vista dall'alto): dall'altra parte, con l'onda d'urto
---------------------------------------------------------------------
Seq.meteor2 = {
	focus = "T",
	{
		n = 1, bg = "black", fig = "white",
		streaks = { { -0.05, -0.04, -38, 3.4, 0.09, "white" }, { -0.05, -0.12, -38, 3.0, 0.012, "edge" }, { -0.05, 0.04, -38, 3.0, 0.012, "edge" } },
		cam = { dx = 0.25, dy = 0.2, zoom = 1.1, roll = -3 },
	},
	{
		n = 3, bg = "white", tint = "dark", fig = "edge", out = "white", boil = 1.2,
		rings = { { 0, 0, 0.15, 0.012, "edge" }, { 0, 0, 0.26, 0.006, "white" }, { 0, 0, 0.4, 0.003, "hot", 100, 260 } },
		streaks = star4(0, 0, 1.7, 0.02, "white", -38),
		blobs = sky(51, 40, "white", "hot"),
		cam = { dx = -0.3, dy = -0.25, zoom = 1.18, roll = 4 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		ink = { { -0.02, -0.02, -38, 2.8, 0.035, "ink", 52 } },
		hatch = { { -0.5, -0.3, 0.6, 0.22, -38, 14, 3, "ink", 0.004 }, { 0.5, 0.3, 0.6, 0.22, -38, 14, 8, "ink", 0.004 } },
		dots = { { -0.6, -0.36, 0.5, 0.26, 142, 0.04, 0.012, "ink" } },
		cam = { dx = 0.2, dy = 0.15, zoom = 1.12, roll = -2 },
	},
	{ n = 2, bg = "tone", flash = { "hot", 0.22 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
}

---------------------------------------------------------------------
-- 6) Terza meteora: la piu' grande, dritta dall'alto
---------------------------------------------------------------------
Seq.meteor3 = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		ink = { { 0, -0.05, 86, 3.8, 0.22, "white", 61 } },
		streaks = { { -0.14, 0, 86, 3.8, 0.014, "edge" }, { 0.14, 0, 86, 3.8, 0.014, "edge" } },
		cam = { dx = 0, dy = -0.6, zoom = 1.2, roll = 1 },
	},
	{
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		lines = { angle = 88, n = 38, seed = 62, w = 0.008, col = "ink", gap = 0.12, len = 1.5 },
		ink = { { 0, -0.12, 86, 3.4, 0.09, "ink", 63 } },
		hatch = { { -0.62, 0.05, 0.34, 0.66, 64, 15, 4, "ink", 0.004 }, { 0.62, 0.05, 0.34, 0.66, -64, 15, 9, "ink", 0.004 } },
		splat = { { 0.05, 0.1, 0.03, "ink", 6 } },
		cam = { dx = -0.2, dy = 0.5, zoom = 1.24, roll = -3 },
	},
	{
		n = 1, bg = "white", tint = "dark", fig = "white", out = "edge",
		streaks = join(star4(0, 0, 2.6, 0.03, "edge", 0, 0.6), star4(0, 0, 1.2, 0.012, "white", 22, false)),
		blobs = { { 0, 0, 0.09, "white" } },
		cam = { dx = 0.25, dy = 0.4, zoom = 1.2, roll = 3 },
	},
	{
		n = 3, bg = "white", fig = "black", boil = 1.2,
		rays = { n = 44, seed = 64, r0 = 0.3, r1 = 1.9, w = 0.01, col = "black" },
		rings = { { 0, 0, 0.3, 0.012, "black", 200, 340 }, { 0, 0, 0.44, 0.006, "black", 20, 160 } },
		cam = { dx = 0.1, dy = 0.3, zoom = 1.12, roll = 1 },
	},
	{
		n = 2, bg = "black", fig = "edge", out = "white",
		rays = { n = 24, seed = 65, r0 = 0.4, r1 = 1.9, w = 0.02, col = "edge" },
		blobs = sky(61, 30, "white"),
		cam = { dx = -0.08, dy = -0.15, zoom = 1.08, roll = -1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.3 }, cam = { dx = 0, dy = 0.1, zoom = 1.04, roll = 0 } },
}

---------------------------------------------------------------------
-- 7) Il silenzio: tutto nero, resta un punto di luce solo
---------------------------------------------------------------------
Seq.silence = {
	focus = "T",
	{
		n = 5, bg = "black", fig = "black", out = "black", figA = "black", boil = 0.4,
		streaks = star4(0, 0, 0.26, 0.004, "white", 0, false),
		blobs = { { 0, 0, 0.012, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 },
	},
	{
		n = 3, bg = "black", fig = "black", out = "black", figA = "black", boil = 0.6,
		streaks = star4(0, 0, 0.62, 0.006, "white", 0, false),
		rings = { { 0, 0, 0.08, 0.004, "edge" } },
		blobs = { { 0, 0, 0.02, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.1, roll = 0 },
	},
}

---------------------------------------------------------------------
-- 8) Supernova: la stella esplode. Il kanji 星 resta a schermo dentro la sua orbita.
---------------------------------------------------------------------
local function novaInk()
	local out = {}
	local angles = { 90, 0, 45, -45, 68, -22, 22, -68 }
	for i = 1, #angles do
		local len = 3.4
		local w = 0.05
		if i > 2 then
			len = 2.0
			w = 0.03
		end
		if i > 4 then
			len = 1.3
			w = 0.016
		end
		out[i] = { 0, 0, angles[i], len, w, "ink", 80 + i }
	end
	return out
end

Seq.nova = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		streaks = star4(0, 0, 2.8, 0.05, "white", 0, 0.3),
		cam = { dx = 0, dy = 0, zoom = 1.1, roll = 0 },
	},
	{
		n = 2, bg = "white", tint = "dark", fig = "edge", out = "white",
		streaks = join(star4(0, 0, 3.2, 0.04, "edge", 0, 0.6), star4(0, 0, 1.4, 0.014, "white", 22, false)),
		rings = { { 0, 0, 0.2, 0.01, "edge" }, { 0, 0, 0.34, 0.005, "white" } },
		blobs = sky(71, 50, "white", "hot"),
		cam = { dx = 0.15, dy = -0.1, zoom = 1.16, roll = 3 },
	},
	{
		-- tavola a china: otto pennellate a raggiera
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.6,
		ink = novaInk(),
		hatch = { { -0.64, -0.34, 0.44, 0.24, -30, 12, 3, "ink", 0.004 }, { 0.64, 0.34, 0.44, 0.24, -30, 12, 5, "ink", 0.004 } },
		dots = { { 0.6, -0.34, 0.5, 0.28, 0, 0.04, 0.013, "ink" }, { -0.6, 0.34, 0.5, 0.28, 180, 0.04, 0.013, "ink" } },
		splat = { { 0.02, 0.01, 0.04, "ink", 7 } },
		cam = { dx = -0.2, dy = 0.15, zoom = 1.22, roll = -4 },
	},
	{
		n = 1, bg = "black", fig = "hot", out = "white",
		rays = { n = 50, seed = 72, r0 = 0.26, r1 = 2.0, w = 0.008, col = "white" },
		cam = { dx = 0.3, dy = -0.2, zoom = 1.26, roll = 4 },
	},
	{
		-- il kanji: oro sul nero, chiuso nella sua orbita come un sigillo. Tenuto 5 tick.
		n = 5, bg = "black", fig = "white", boil = 1.3,
		rings = { { 0.4, -0.15, 0.27, 0.008, "edge" }, { 0.4, -0.15, 0.31, 0.003, "white", 30, 150 }, { 0.4, -0.15, 0.31, 0.003, "white", 210, 330 }, { 0, 0, 0.62, 0.003, "hot", 150, 250 } },
		streaks = star4(0, 0, 1.6, 0.012, "edge", 0, false),
		blobs = join(sky(73, 44, "white", "edge"), { { 0.4 + 0.27, -0.15, 0.012, "white" }, { 0.4 - 0.19, -0.15 - 0.19, 0.008, "edge" } }),
		glyph = { "星", 0.4, -0.15, 0.4, 6, "edge" },
		cam = { dx = -0.1, dy = 0.05, zoom = 1.2, roll = -2 },
	},
	{
		n = 1, bg = "white", fig = "black",
		rays = { n = 20, seed = 74, r0 = 0.24, r1 = 2.0, w = 0.045, col = "black" },
		glyph = { "星", 0.4, -0.15, 0.44, 6, "black" },
		cam = { dx = 0.35, dy = -0.25, zoom = 1.3, roll = 5 },
	},
	{
		n = 3, bg = "black", fig = "white", boil = 1.0,
		rings = { { 0, 0, 0.3, 0.016, "white" }, { 0, 0, 0.46, 0.008, "edge" }, { 0, 0, 0.64, 0.004, "hot" } },
		streaks = star4(0, 0, 3.4, 0.03, "white", 0, 0.5),
		blobs = { { 0, 0, 0.2, "white" } },
		cam = { dx = -0.3, dy = 0.3, zoom = 1.3, roll = -5 },
	},
	{
		-- la figura va in pezzi: crepe a china e raggi fitti
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.3,
		rays = { n = 64, seed = 75, r0 = 0.5, r1 = 2.0, w = 0.007, col = "ink" },
		cracks = { n = 9, seed = 8, len = 0.7, w = 0.014, col = "ink", r0 = 0.2 },
		dots = { { 0.6, 0.34, 0.5, 0.28, 0, 0.04, 0.013, "ink" } },
		cam = { dx = 0.25, dy = -0.2, zoom = 1.24, roll = 4 },
	},
	{
		n = 2, bg = "white", tint = "dark", fig = "white", out = "edge",
		streaks = join(star4(0, 0, 3.6, 0.012, "edge", 0, 0.7), star4(0, 0, 2.2, 0.006, "white", 22, 0.7)),
		blobs = sky(76, 70, "white", "edge"),
		cam = { dx = -0.15, dy = 0.1, zoom = 1.18, roll = -2 },
	},
	{
		n = 1, bg = "black", fig = "edge", out = "white",
		rays = { n = 40, seed = 77, r0 = 0.34, r1 = 2.0, w = 0.016, col = "edge" },
		cam = { dx = 0.2, dy = -0.1, zoom = 1.16, roll = 2 },
	},
	{
		n = 2, bg = "black", fig = "white", flash = { "edge", 0.25 },
		rays = { n = 22, seed = 78, r0 = 0.5, r1 = 2.0, w = 0.018, col = "white" },
		cam = { dx = -0.1, dy = 0.08, zoom = 1.12, roll = -1 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.6 }, cam = { dx = 0.05, dy = -0.05, zoom = 1.08, roll = 1 } },
	{ n = 2, bg = "tone", flash = { "edge", 0.4 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
	{ n = 4, bg = "tone", flash = { "white", 0.2 } },
}

M.Impact = Seq

return Kit.finalize(M)
