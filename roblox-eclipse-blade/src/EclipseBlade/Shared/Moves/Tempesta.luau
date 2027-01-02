--[[
	MOSSA: "Gemelle Tempesta"
	Due sciabole, una per mano, e il vento. Corpo a corpo senza respiro: sei tagli alternati,
	una croce, la trottola che macina il bersaglio e solleva un ciclone, la forbice in cima
	al ciclone e una X di vento scagliata dall'alto che incide il terreno.

	Dati puri: pose, spostamenti, camera, eventi, impact frames.
	Le convenzioni (stage, pose, tempi) sono spiegate in MoveKit.
	G = sciabola destra, G2 = sciabola sinistra: ogni posa le imposta tutte e due.
]]

local Kit = require(script.Parent.Parent.MoveKit)
local A = Kit.poses("A")
local T = Kit.poses("T")
local mix = Kit.mix

local M = {}

M.Id = "Tempesta"
M.Name = "Gemelle Tempesta"
M.Button = "TEMPESTA"

-- tavolozza della mossa (stesse chiavi di Config.Palette)
M.Palette = {
	Core = Color3.fromRGB(255, 255, 255), -- bianco del vento
	Edge = Color3.fromRGB(40, 225, 190), -- turchese
	Hot = Color3.fromRGB(190, 255, 235), -- menta chiarissima
	Dark = Color3.fromRGB(16, 44, 46), -- verde mare profondo
	Gold = Color3.fromRGB(214, 200, 150), -- ottone pallido
	Steel = Color3.fromRGB(176, 190, 196), -- acciaio chiaro
}

-- due sciabole gemelle: la seconda sta nella mano sinistra
M.Sword = { style = "saber", bladeLength = 4.2, curve = 12, trailLife = 0.26 }
M.Sword2 = { style = "saber", bladeLength = 4.2, curve = 12, trailLife = 0.26 }

---------------------------------------------------------------------
-- BATTUTE
---------------------------------------------------------------------
local B = {
	cross = 0.55, -- avambracci incrociati davanti al petto
	draw = 0.86, -- le braccia si aprono di scatto: compaiono le sciabole
	twirl = 1.20, -- presa rovescia
	guard = 1.38, -- guardia a due lame
	set = 1.58, -- si carica per lo scatto
	go = 1.70, -- scatto
	combo = { 2.14, 2.27, 2.40, 2.53, 2.66, 2.80 }, -- destra, sinistra, destra...
	xWind = 3.04, -- lame sopra le spalle opposte
	xCut = 3.22, -- taglio a croce
	topDrop = 3.46, -- si abbassa, braccia larghe
	topGo = 3.56, -- la trottola parte
	grind = { 3.88, 4.02, 4.16, 4.30, 4.44 }, -- la trottola macina il bersaglio
	cyclone = 4.70, -- il ciclone si alza
	crouch = 5.14,
	jump = 5.30, -- salto nell'occhio del ciclone
	shear = 5.95, -- forbice in cima
	xCharge = 6.12, -- lame incrociate dietro la testa
	xThrow = 6.55, -- scaglia la X di vento
	xPass = 6.67, -- la X prende il bersaglio che cade
	xLand = 6.76, -- la X incide il terreno
	land = 7.40, -- atterraggio
	gust = 7.95, -- l'ultimo soffio
	spin = 8.30, -- le lame fanno un giro nei polsi
	dissolve = 8.90,
	release = 9.30,
	finish = 9.75,
}
M.Beats = B
M.Duration = B.finish

M.StartZ = 14
local START = { 0, 0, 14 }
local EYE = { 0, 0, -3.0 } -- asse del ciclone
local SCAR = { 0, 0, -11 } -- dove la X tocca terra
M.CyclonePoint = EYE
M.ScarPoint = SCAR
M.CycloneHeight = 27
M.EndAttacker = { 0, 0, 0.5 }
M.EndTarget = { 0, 0, -11.5 }

---------------------------------------------------------------------
-- POSE DELL'ATTACCANTE (tutte nuove: due lame)
---------------------------------------------------------------------
-- gambe che tornano spesso
local LEGS_STAND = { RH = { 4, 0, 6 }, RK = { -6, 0, 0 }, LH = { -4, 0, -6 }, LK = { -6, 0, 0 } }
local LEGS_HORSE = {
	RH = { 60, 0, 40 }, RK = { -80, 0, 0 }, RA = { 20, 0, 0 },
	LH = { 60, 0, -40 }, LK = { -80, 0, 0 }, LA = { 20, 0, 0 },
}

-- in piedi nel vento, mani vuote
A.tIdle = mix(LEGS_STAND, {
	W = { -4, 0, 0 }, N = { 6, 0, 0 },
	RS = { -10, 0, 14 }, RE = { 14, 0, 0 }, G = { -14, -175, 14 },
	Off = { 0, 0.14, 0 },
	LS = { -10, 0, -14 }, LE = { 14, 0, 0 }, G2 = { -14, 175, -14 },
})

-- avambracci incrociati a X davanti al petto
A.tCross = {
	Ro = { -6, 0, 0 }, W = { -12, 0, 0 }, N = { 14, 0, 0 },
	RS = { 58, 38, 0 }, RE = { 100, 0, 0 }, G = { -58, 73, -103 },
	LS = { 58, -38, 0 }, LE = { 100, 0, 0 }, G2 = { -58, -73, 103 },
	RH = { 28, 0, 8 }, RK = { -46, 0, 0 }, RA = { 16, 0, 0 },
	LH = { 20, 0, -8 }, LK = { -40, 0, 0 }, LA = { 18, 0, 0 },
	Off = { 0, 0.03, 0 },
}

A.tCrossDeep = mix(A.tCross, {
	Ro = { -10, 0, 0 }, W = { -18, 0, 0 }, N = { 22, 0, 0 },
	RS = { 64, 44, 0 }, LS = { 64, -44, 0 }, G = { -57, 91, -104 }, G2 = { -57, -91, 104 },
	RH = { 36, 0, 8 }, RK = { -58, 0, 0 }, LH = { 28, 0, -8 }, LK = { -52, 0, 0 },
	Off = { 0, 0.01, 0 },
})

-- le braccia scattano ai lati: le lame compaiono
A.tOpen = {
	W = { 10, 0, 0 }, N = { -4, 0, 0 },
	RS = { -14, -10, 68 }, RE = { 6, 0, 0 }, G = { -82, -159, 64 },
	LS = { -14, 10, -68 }, LE = { 6, 0, 0 }, G2 = { -82, 159, -64 },
	RH = { 8, 0, 16 }, RK = { -14, 0, 0 }, LH = { -2, 0, -16 }, LK = { -12, 0, 0 },
	Off = { 0, 0.17, 0 },
}

-- presa rovescia: lame lungo gli avambracci, punte dietro
A.tTwirlA = {
	W = { -8, 0, 0 }, N = { 8, 0, 0 },
	RS = { 50, -10, 20 }, RE = { 80, 0, 0 }, G = { 34, -69, 139 },
	LS = { 50, 10, -20 }, LE = { 80, 0, 0 }, G2 = { 34, 69, -139 },
	RH = { 14, 0, 10 }, RK = { -22, 0, 0 }, LH = { 6, 0, -10 }, LK = { -20, 0, 0 },
	Off = { 0, 0.17, 0 },
}

-- guardia a due lame: sinistra avanti e bassa, destra alta sopra la spalla
A.tGuard = {
	Ro = { -6, 0, 0 }, W = { -6, -18, 0 }, N = { 4, 16, 0 },
	RS = { 120, 0, 40 }, RE = { 70, 0, 0 }, G = { -13, 115, -171 },
	LS = { 60, -10, -10 }, LE = { 30, 0, 0 }, G2 = { -75, 72, -67 },
	RH = { -20, 0, 8 }, RK = { -30, 0, 0 }, RA = { 10, 0, 0 },
	LH = { 30, 0, -6 }, LK = { -40, 0, 0 }, LA = { 10, 0, 0 },
	Off = { 0, 0.01, 0 },
}

-- carica dello scatto: bassissimo, lame dietro come ali
A.tSprintSet = {
	Ro = { -30, 0, 0 }, W = { -14, 0, 0 }, N = { 36, 0, 0 },
	RS = { -60, 0, 24 }, RE = { 10, 0, 0 }, G = { -72, -170, -16 },
	LS = { -60, 0, -24 }, LE = { 10, 0, 0 }, G2 = { -72, 170, 16 },
	RH = { 80, 0, 4 }, RK = { -90, 0, 0 }, RA = { 10, 0, 0 },
	LH = { -20, 0, -4 }, LK = { -50, 0, 0 }, LA = { 30, 0, 0 },
	Off = { 0, -0.24, 0 },
}

A.tSprint = {
	Ro = { -42, 0, 0 }, W = { -10, 0, 0 }, N = { 44, 0, 0 },
	RS = { -70, 0, 30 }, RE = { 6, 0, 0 }, G = { -86, -8, 172 },
	LS = { -70, 0, -30 }, LE = { 6, 0, 0 }, G2 = { -86, 8, -172 },
	RH = { 70, 0, 0 }, RK = { -60, 0, 0 }, LH = { -50, 0, 0 }, LK = { -30, 0, 0 }, LA = { 30, 0, 0 },
	Off = { 0, 0.02, 0 },
}

A.tSprint2 = mix(A.tSprint, {
	RH = { -50, 0, 0 }, RK = { -30, 0, 0 }, RA = { 30, 0, 0 },
	LH = { 70, 0, 0 }, LK = { -60, 0, 0 }, LA = { 0, 0, 0 },
})

-- COMBO: ogni posa e' la FINE di un taglio; l'altro braccio e' gia' carico per il prossimo
-- 1) destra, orizzontale da destra a sinistra
A.tC1 = {
	Ro = { -10, 0, 0 }, W = { -10, 40, 0 }, N = { 8, -30, 0 },
	RS = { 80, 50, 0 }, RE = { 10, 0, 0 }, G = { -51, -64, -10 },
	LS = { -30, 0, -50 }, LE = { 80, 0, 0 }, G2 = { 20, 157, -41 },
	RH = { 50, 0, 6 }, RK = { -50, 0, 0 }, LH = { -30, 0, -6 }, LK = { -20, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.06, 0 },
}

-- 2) sinistra, orizzontale da sinistra a destra
A.tC2 = {
	Ro = { -10, 0, 0 }, W = { -10, -40, 0 }, N = { 8, 30, 0 },
	LS = { 80, -50, 0 }, LE = { 10, 0, 0 }, G2 = { -51, 64, 10 },
	RS = { -30, 0, 50 }, RE = { 80, 0, 0 }, G = { 20, -157, 41 },
	LH = { 50, 0, -6 }, LK = { -50, 0, 0 }, RH = { -30, 0, 6 }, RK = { -20, 0, 0 }, RA = { 20, 0, 0 },
	Off = { 0, -0.06, 0 },
}

-- 3) destra, dal basso a sinistra verso l'alto a destra
A.tC3 = {
	Ro = { 4, 0, 0 }, W = { 8, -30, 0 }, N = { -6, 24, 0 },
	RS = { 150, 0, 50 }, RE = { 6, 0, 0 }, G = { -51, 119, -88 },
	LS = { 30, -30, -10 }, LE = { 60, 0, 0 }, G2 = { -58, 167, -151 },
	RH = { 16, 0, 8 }, RK = { -20, 0, 0 }, LH = { -16, 0, -8 }, LK = { -22, 0, 0 }, LA = { 14, 0, 0 },
	Off = { 0, 0.06, 0 },
}

-- 4) sinistra, dal basso a destra verso l'alto a sinistra
A.tC4 = {
	Ro = { 4, 0, 0 }, W = { 8, 30, 0 }, N = { -6, -24, 0 },
	LS = { 150, 0, -50 }, LE = { 6, 0, 0 }, G2 = { -51, -119, 88 },
	RS = { 30, 30, 10 }, RE = { 60, 0, 0 }, G = { -58, -167, 151 },
	LH = { 16, 0, -8 }, LK = { -20, 0, 0 }, RH = { -16, 0, 8 }, RK = { -22, 0, 0 }, RA = { 14, 0, 0 },
	Off = { 0, 0.06, 0 },
}

-- 5) destra, fendente dall'alto a destra verso il basso a sinistra
A.tC5 = {
	Ro = { -10, 0, 0 }, W = { -30, 36, 0 }, N = { 26, -26, 0 },
	RS = { 40, 60, 0 }, RE = { 8, 0, 0 }, G = { -5, -48, 47 },
	LS = { -40, 0, -80 }, LE = { 40, 0, 0 }, G2 = { -17, 168, -4 },
	RH = { 56, 0, 8 }, RK = { -70, 0, 0 }, RA = { 14, 0, 0 },
	LH = { 10, 0, -10 }, LK = { -44, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, 0.01, 0 },
}

-- 6) sinistra in presa rovescia: spazzata larga, la destra torna al fianco
A.tC6 = {
	Ro = { -8, 0, 0 }, W = { -6, 34, 0 }, N = { 4, -28, 0 },
	LS = { 70, 10, -70 }, LE = { 30, 0, 0 }, G2 = { -1, -56, 21 },
	RS = { -20, 0, 30 }, RE = { 90, 0, 0 }, G = { -38, -74, 40 },
	RH = { 40, 0, 14 }, RK = { -50, 0, 0 }, LH = { 30, 0, -16 }, LK = { -46, 0, 0 },
	Off = { 0, 0.13, 0 },
}

-- croce: caricamento, lame sopra le spalle opposte
A.tCrossWind = {
	Ro = { 6, 0, 0 }, W = { 14, 0, 0 }, N = { -10, 0, 0 },
	RS = { 130, 60, 0 }, RE = { 100, 0, 0 }, G = { -18, 143, 112 },
	LS = { 130, -60, 0 }, LE = { 100, 0, 0 }, G2 = { -18, -143, -112 },
	RH = { 20, 0, 6 }, RK = { -50, 0, 0 }, LH = { 30, 0, -6 }, LK = { -60, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- croce: le due lame calano e si aprono insieme
A.tCrossCut = {
	Ro = { -16, 0, 0 }, W = { -36, 0, 0 }, N = { 30, 0, 0 },
	RS = { 20, -10, 50 }, RE = { 6, 0, 0 }, G = { -32, -33, -64 },
	LS = { 20, 10, -50 }, LE = { 6, 0, 0 }, G2 = { -32, 33, 64 },
	RH = { 70, 0, 10 }, RK = { -80, 0, 0 }, RA = { 10, 0, 0 },
	LH = { -30, 0, -10 }, LK = { -40, 0, 0 }, LA = { 30, 0, 0 },
	Off = { 0, -0.24, 0 },
}

-- la trottola: a cavallo, braccia larghe, lame orizzontali
A.tTopLow = mix(LEGS_HORSE, {
	Ro = { -8, 0, 0 }, W = { -10, 0, 0 }, N = { 14, 0, 0 },
	RS = { 0, 0, 90 }, RE = { 4, 0, 0 }, G = { -86, -180, 162 },
	LS = { 0, 0, -90 }, LE = { 4, 0, 0 }, G2 = { -86, 180, 18 },
	Off = { 0, -0.35, 0 },
})

-- la trottola oscilla: disco inclinato da una parte...
A.tTopLow2 = mix(A.tTopLow, {
	W = { -10, 0, 8 }, RS = { 0, 0, 106 }, LS = { 0, 0, -74 }, G = { -78, 136, -154 }, G2 = { -81, 83, 113 },
})

-- ...e dall'altra
A.tTopLow3 = mix(A.tTopLow, {
	W = { -10, 0, -8 }, RS = { 0, 0, 74 }, LS = { 0, 0, -106 }, G = { -81, -83, 67 }, G2 = { -78, -136, -26 },
})

-- fine della trottola: una lama al cielo, lo sguardo in alto
A.tTopEnd = {
	W = { 10, 0, 0 }, N = { 24, 0, 0 },
	RS = { 170, 0, 20 }, RE = { 0, 0, 0 }, G = { -79, 90, 0 },
	LS = { -30, 0, -40 }, LE = { 10, 0, 0 }, G2 = { -45, 160, -31 },
	RH = { 6, 0, 12 }, RK = { -8, 0, 0 }, LH = { -8, 0, -12 }, LK = { -10, 0, 0 },
	Off = { 0, 0.18, 0 },
}

-- si raccoglie prima del salto, lame dietro
A.tCrouch2 = {
	Ro = { -16, 0, 0 }, W = { -20, 0, 0 }, N = { 34, 0, 0 },
	RS = { -30, 0, 30 }, RE = { 24, 0, 0 }, G = { -38, 177, 14 },
	LS = { -30, 0, -30 }, LE = { 24, 0, 0 }, G2 = { -38, -177, -14 },
	RH = { 80, 0, 8 }, RK = { -110, 0, 0 }, RA = { 30, 0, 0 },
	LH = { 70, 0, -8 }, LK = { -104, 0, 0 }, LA = { 32, 0, 0 },
	Off = { 0, -0.44, 0 },
}

-- sale nell'occhio del ciclone come una punta di trapano
A.tRise = {
	W = { 6, 0, 0 }, N = { 22, 0, 0 },
	RS = { 176, 0, 6 }, RE = { 4, 0, 0 }, G = { -84, 167, -76 },
	LS = { 176, 0, -6 }, LE = { 4, 0, 0 }, G2 = { -84, -167, 76 },
	RH = { -6, 0, 3 }, RK = { -8, 0, 0 }, RA = { -30, 0, 0 },
	LH = { 8, 0, -3 }, LK = { -20, 0, 0 }, LA = { -30, 0, 0 },
}

-- forbice aperta...
A.tShearOpen = {
	Ro = { -10, 0, 0 }, W = { 6, 0, 0 }, N = { 10, 0, 0 },
	RS = { 10, -20, 90 }, RE = { 6, 0, 0 }, G = { -35, 7, 178 },
	LS = { 10, 20, -90 }, LE = { 6, 0, 0 }, G2 = { -35, -7, -178 },
	RH = { -20, 0, 6 }, RK = { -50, 0, 0 }, LH = { 10, 0, -6 }, LK = { -70, 0, 0 },
}

-- ...e chiusa: le braccia si incrociano davanti
A.tShearClose = {
	Ro = { -14, 0, 0 }, W = { -16, 0, 0 }, N = { 20, 0, 0 },
	RS = { 80, 55, 0 }, RE = { 20, 0, 0 }, G = { -81, 58, -34 },
	LS = { 80, -55, 0 }, LE = { 20, 0, 0 }, G2 = { -81, -58, 34 },
	RH = { 30, 0, 6 }, RK = { -70, 0, 0 }, LH = { -10, 0, -6 }, LK = { -50, 0, 0 },
}

-- in aria: lame incrociate dietro la testa, schiena inarcata
A.tXWind = {
	Ro = { 10, 0, 0 }, W = { 24, 0, 0 }, N = { -14, 0, 0 },
	RS = { 150, 50, 0 }, RE = { 110, 0, 0 }, G = { 4, 143, 79 },
	LS = { 150, -50, 0 }, LE = { 110, 0, 0 }, G2 = { 4, -143, -79 },
	RH = { 40, 0, 6 }, RK = { -110, 0, 0 }, LH = { 60, 0, -6 }, LK = { -120, 0, 0 },
}

-- scaglia la X: le braccia frustano in avanti e in fuori
A.tXThrow = {
	Ro = { -20, 0, 0 }, W = { -40, 0, 0 }, N = { 30, 0, 0 },
	RS = { 50, -20, 40 }, RE = { 4, 0, 0 }, G = { -40, 7, -71 },
	LS = { 50, 20, -40 }, LE = { 4, 0, 0 }, G2 = { -40, -7, 71 },
	RH = { -30, 0, 6 }, RK = { -30, 0, 0 }, LH = { -10, 0, -6 }, LK = { -60, 0, 0 },
}

-- caduta: braccia larghe in alto
A.tFall = {
	W = { -6, 0, 0 }, N = { 30, 0, 0 },
	RS = { 0, 0, 140 }, RE = { 10, 0, 0 }, G = { -67, -156, 73 },
	LS = { 0, 0, -140 }, LE = { 10, 0, 0 }, G2 = { -67, 156, -73 },
	RH = { 30, 0, 8 }, RK = { -50, 0, 0 }, LH = { 10, 0, -8 }, LK = { -30, 0, 0 },
}

-- atterraggio: larghissimo e basso, lame fuori ai lati, testa bassa
A.tLandWide = {
	Ro = { -12, 0, 0 }, W = { -24, 0, 0 }, N = { -10, 0, 0 },
	RS = { 0, 0, 76 }, RE = { 8, 0, 0 }, G = { -86, 123, 110 },
	LS = { 0, 0, -76 }, LE = { 8, 0, 0 }, G2 = { -86, -123, -110 },
	RH = { 64, 0, 44 }, RK = { -92, 0, 0 }, RA = { 26, 0, 0 },
	LH = { 64, 0, -44 }, LK = { -92, 0, 0 }, LA = { 26, 0, 0 },
	Off = { 0, -0.40, 0 },
}

-- si rialza, lame ancora aperte
A.tStandOut = {
	W = { -4, 0, 0 }, N = { 4, 0, 0 },
	RS = { 0, 0, 50 }, RE = { 10, 0, 0 }, G = { -61, -120, 25 },
	LS = { 0, 0, -50 }, LE = { 10, 0, 0 }, G2 = { -61, 120, -25 },
	RH = { 10, 0, 14 }, RK = { -14, 0, 0 }, LH = { 4, 0, -14 }, LK = { -12, 0, 0 },
	Off = { 0, 0.14, 0 },
}

-- giro delle lame nei polsi: avanti, su, e poi a riposo in presa rovescia (il corpo intanto si raddrizza)
A.tSpinA = mix(A.tStandOut, { RS = { 6, 0, 40 }, LS = { 6, 0, -40 }, G = { -27, -9, -38 }, G2 = { -27, 9, 38 } })
A.tSpinB = mix(A.tStandOut, { RS = { 4, 0, 34 }, LS = { 4, 0, -34 }, G = { 41, -81, 13 }, G2 = { 41, 81, -13 } })
A.tSpinC = mix(A.tStandOut, { RS = { 0, 0, 26 }, LS = { 0, 0, -26 }, G = { 44, -134, 38 }, G2 = { 44, 134, -38 } })

-- finale: in piedi, braccia lungo i fianchi, lame in presa rovescia dietro le spalle
A.tEnd = mix(LEGS_STAND, {
	W = { 4, 0, 0 }, N = { -6, 0, 0 },
	RS = { -6, 0, 16 }, RE = { 8, 0, 0 }, G = { 65, -119, 43 },
	LS = { -6, 0, -16 }, LE = { 8, 0, 0 }, G2 = { 65, 119, -43 },
	Off = { 0, 0.14, 0 },
})

---------------------------------------------------------------------
-- POSE DEL BERSAGLIO
---------------------------------------------------------------------
-- si ripara il viso dal vento
T.tBrace = {
	W = { -8, 10, 0 }, N = { -10, 0, 0 },
	RS = { 100, 30, 0 }, RE = { 80, 0, 0 }, LS = { 10, 0, -14 }, LE = { 20, 0, 0 },
	RH = { -14, 0, 6 }, RK = { -10, 0, 0 }, LH = { 20, 0, -6 }, LK = { -24, 0, 0 },
	Off = { 0, 0.15, 0 },
}

-- sbattuto da una parte...
T.tJugL = {
	W = { 10, 30, 14 }, N = { 10, 20, 10 },
	RS = { 40, 0, 60 }, RE = { 30, 0, 0 }, LS = { -20, 0, -80 }, LE = { 30, 0, 0 },
	RH = { 20, 0, 10 }, RK = { -30, 0, 0 }, LH = { -10, 0, -14 }, LK = { -20, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- ...e dall'altra
T.tJugR = {
	W = { 10, -30, -14 }, N = { 10, -20, -10 },
	LS = { 40, 0, -60 }, LE = { 30, 0, 0 }, RS = { -20, 0, 80 }, RE = { 30, 0, 0 },
	LH = { 20, 0, -10 }, LK = { -30, 0, 0 }, RH = { -10, 0, 14 }, RK = { -20, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- la croce: petto indietro, braccia spalancate
T.tXHit = {
	W = { 30, 0, 0 }, N = { 30, 0, 0 },
	RS = { -40, 0, 100 }, RE = { 20, 0, 0 }, LS = { -40, 0, -100 }, LE = { 20, 0, 0 },
	RH = { 30, 0, 10 }, RK = { -50, 0, 0 }, LH = { -20, 0, -10 }, LK = { -30, 0, 0 },
}

-- preso dalla trottola: avvitato
T.tSpun = {
	W = { -10, 50, 10 }, N = { 0, -30, 0 },
	RS = { 60, 0, 70 }, RE = { 40, 0, 0 }, LS = { -50, 0, -60 }, LE = { 50, 0, 0 },
	RH = { 40, 0, 10 }, RK = { -70, 0, 0 }, LH = { -10, 0, -20 }, LK = { -40, 0, 0 },
}

T.tSpun2 = {
	W = { 14, -50, -10 }, N = { 10, 30, 0 },
	LS = { 60, 0, -70 }, LE = { 40, 0, 0 }, RS = { -50, 0, 60 }, RE = { 50, 0, 0 },
	LH = { 40, 0, -10 }, LK = { -70, 0, 0 }, RH = { -10, 0, 20 }, RK = { -40, 0, 0 },
}

-- nel ciclone: bambola di pezza
T.tWhirl = {
	W = { 30, 0, 10 }, N = { 20, 10, 0 },
	RS = { -20, 0, 130 }, RE = { 20, 0, 0 }, LS = { 10, 0, -140 }, LE = { 30, 0, 0 },
	RH = { -30, 0, 20 }, RK = { -40, 0, 0 }, LH = { 20, 0, -30 }, LK = { -70, 0, 0 },
}

T.tWhirl2 = {
	W = { -30, -20, 0 }, N = { -10, -10, 0 },
	RS = { 70, 0, 60 }, RE = { 40, 0, 0 }, LS = { -40, 0, -100 }, LE = { 20, 0, 0 },
	RH = { 60, 0, 10 }, RK = { -90, 0, 0 }, LH = { -20, 0, -20 }, LK = { -20, 0, 0 },
}

-- la forbice: piegato in due attorno al taglio
T.tShear = {
	W = { -50, 0, 0 }, N = { -20, 0, 0 },
	RS = { 60, 0, 30 }, RE = { 30, 0, 0 }, LS = { 60, 0, -30 }, LE = { 30, 0, 0 },
	RH = { 70, 0, 8 }, RK = { -40, 0, 0 }, LH = { 70, 0, -8 }, LK = { -40, 0, 0 },
}

M.PoseLibrary = { A = A, T = T }

---------------------------------------------------------------------
-- TRACCE POSE
---------------------------------------------------------------------
local c = B.combo
local g = B.grind

M.AttackerPoses = {
	{ t = 0.00, p = A.tIdle },
	{ t = 0.40, p = A.tIdle },
	{ t = B.cross, p = A.tCross, e = "quartOut" },
	{ t = 0.80, p = A.tCrossDeep, e = "sineInOut" },
	{ t = 0.90, p = A.tOpen, e = "expoOut" },
	{ t = 1.08, p = A.tOpen },
	{ t = B.twirl, p = A.tTwirlA, e = "quadInOut" },
	{ t = 1.28, p = A.tTwirlA },
	{ t = B.guard, p = A.tGuard, e = "quartOut" },
	{ t = 1.48, p = A.tGuard },
	{ t = B.set, p = A.tSprintSet, e = "quadOut" },
	{ t = 1.68, p = A.tSprintSet },
	{ t = 1.80, p = A.tSprint, e = "quadOut" },
	{ t = 1.92, p = A.tSprint2 },
	{ t = 2.05, p = A.tSprint },
	{ t = c[1], p = A.tC1, e = "quadIn" },
	{ t = c[1] + 0.06, p = A.tC1 },
	{ t = c[2], p = A.tC2, e = "quadIn" },
	{ t = c[2] + 0.06, p = A.tC2 },
	{ t = c[3], p = A.tC3, e = "quadIn" },
	{ t = c[3] + 0.06, p = A.tC3 },
	{ t = c[4], p = A.tC4, e = "quadIn" },
	{ t = c[4] + 0.06, p = A.tC4 },
	{ t = c[5], p = A.tC5, e = "quadIn" },
	{ t = c[5] + 0.06, p = A.tC5 },
	{ t = c[6], p = A.tC6, e = "quadIn" },
	{ t = c[6] + 0.09, p = A.tC6 },
	{ t = B.xWind, p = A.tCrossWind, e = "quartOut" },
	{ t = 3.14, p = A.tCrossWind },
	{ t = B.xCut, p = A.tCrossCut, e = "cubicIn" },
	{ t = 3.38, p = A.tCrossCut },
	{ t = B.topDrop, p = A.tTopLow, e = "quadOut" },
	{ t = B.topGo, p = A.tTopLow },
	{ t = 3.74, p = A.tTopLow2, e = "sineInOut" },
	{ t = 3.92, p = A.tTopLow3, e = "sineInOut" },
	{ t = 4.10, p = A.tTopLow2, e = "sineInOut" },
	{ t = 4.28, p = A.tTopLow3, e = "sineInOut" },
	{ t = 4.46, p = A.tTopLow2, e = "sineInOut" },
	{ t = 4.64, p = A.tTopLow, e = "sineInOut" },
	{ t = 4.74, p = A.tTopEnd, e = "quartOut" },
	{ t = 5.04, p = A.tTopEnd },
	{ t = B.crouch, p = A.tCrouch2, e = "quadInOut" },
	{ t = B.jump - 0.02, p = A.tCrouch2 },
	{ t = 5.40, p = A.tRise, e = "quartOut" },
	{ t = 5.78, p = A.tRise },
	{ t = 5.90, p = A.tShearOpen, e = "quadOut" },
	{ t = B.shear, p = A.tShearClose, e = "quadIn" },
	{ t = 6.08, p = A.tShearClose },
	{ t = 6.32, p = A.tXWind, e = "sineInOut" },
	{ t = 6.50, p = A.tXWind },
	{ t = B.xThrow, p = A.tXThrow, e = "cubicIn" },
	{ t = 6.82, p = A.tXThrow },
	{ t = 7.02, p = A.tFall, e = "quadInOut" },
	{ t = 7.30, p = A.tFall },
	{ t = B.land, p = A.tLandWide, e = "quadIn" },
	{ t = 8.05, p = A.tLandWide },
	{ t = 8.26, p = A.tStandOut, e = "sineInOut" },
	{ t = 8.36, p = A.tSpinA },
	{ t = 8.46, p = A.tSpinB },
	{ t = 8.56, p = A.tSpinC },
	{ t = 8.70, p = A.tEnd, e = "quadOut" },
	{ t = B.finish, p = A.tEnd },
}

local tPoses = {
	{ t = 0.00, p = T.idle },
	{ t = 0.30, p = T.idle },
	{ t = 0.62, p = T.tBrace, e = "quadOut" },
	{ t = 1.52, p = T.tBrace },
	{ t = 1.92, p = T.guard, e = "sineInOut" },
	{ t = c[1] - 0.02, p = T.guard },
	{ t = c[1], p = T.tJugL, e = "linear" },
	{ t = c[2] - 0.02, p = T.tJugL },
	{ t = c[2], p = T.tJugR, e = "linear" },
	{ t = c[3] - 0.02, p = T.tJugR },
	{ t = c[3], p = T.hit2, e = "linear" },
	{ t = c[4] - 0.02, p = T.hit2 },
	{ t = c[4], p = T.tJugR, e = "linear" },
	{ t = c[5] - 0.02, p = T.tJugR },
	{ t = c[5], p = T.hit3, e = "linear" },
	{ t = c[6] - 0.02, p = T.hit3 },
	{ t = c[6], p = T.tJugL, e = "linear" },
	{ t = 3.06, p = T.stagger, e = "quadOut" },
	{ t = B.xCut - 0.02, p = T.stagger },
	{ t = B.xCut, p = T.tXHit, e = "linear" },
	{ t = 3.50, p = T.tXHit },
	{ t = 3.78, p = T.stagger, e = "sineInOut" },
	{ t = g[1] - 0.02, p = T.stagger },
	{ t = g[1], p = T.tSpun, e = "linear" },
	{ t = g[2] - 0.02, p = T.tSpun },
	{ t = g[2], p = T.tSpun2, e = "linear" },
	{ t = g[3] - 0.02, p = T.tSpun2 },
	{ t = g[3], p = T.tSpun, e = "linear" },
	{ t = g[4] - 0.02, p = T.tSpun },
	{ t = g[4], p = T.tSpun2, e = "linear" },
	{ t = g[5] - 0.02, p = T.tSpun2 },
	{ t = g[5], p = T.tSpun, e = "linear" },
	{ t = B.cyclone, p = T.tSpun },
	{ t = 4.82, p = T.tWhirl, e = "quadOut" },
	{ t = 5.08, p = T.tWhirl2, e = "sineInOut" },
	{ t = 5.34, p = T.tWhirl, e = "sineInOut" },
	{ t = 5.60, p = T.tWhirl2, e = "sineInOut" },
	{ t = 5.84, p = T.launched, e = "sineInOut" },
	{ t = B.shear - 0.02, p = T.launched },
	{ t = B.shear, p = T.tShear, e = "linear" },
	{ t = 6.16, p = T.tShear },
	{ t = 6.50, p = T.airB, e = "sineInOut" },
	{ t = B.xPass - 0.02, p = T.airB },
	{ t = B.xPass, p = T.blast, e = "linear" },
	{ t = B.xLand - 0.01, p = T.blast },
	{ t = B.xLand, p = T.slammed, e = "linear" },
	{ t = 6.86, p = T.slammed },
	{ t = 7.00, p = T.lying, e = "quadOut" },
	{ t = B.finish, p = T.lying },
}
M.TargetPoses = tPoses

---------------------------------------------------------------------
-- TRACCE RADICE  (pos = {x, y, z} stage, rot = {beccheggio, imbardata, rollio} gradi)
---------------------------------------------------------------------
-- la trottola: cinque giri completi verso destra (imbardata negativa)
local SPIN = -1800
local FLY = SPIN - 360 -- un giro in piu' salendo nel ciclone

M.AttackerRoot = {
	{ t = 0.00, pos = START, rot = { 0, 0, 0 } },
	{ t = B.go, pos = START, rot = { 0, 0, 0 } },
	{ t = 1.78, pos = { 0, 0, 13.0 }, rot = { 0, 0, 0 }, e = "quadIn" },
	{ t = 2.04, pos = { 0.2, 0, 3.6 }, rot = { 0, 0, 0 } },
	{ t = 2.11, pos = { 0.3, 0, 2.8 }, rot = { 0, 6, 0 }, e = "quadOut" },
	{ t = c[1], pos = { 0.3, 0, 2.7 }, rot = { 0, 10, 0 } },
	{ t = c[2], pos = { -0.3, 0, 2.6 }, rot = { 0, -10, 0 }, e = "quadIn" },
	{ t = c[3], pos = { 0.3, 0, 2.4 }, rot = { 0, 8, 0 }, e = "quadIn" },
	{ t = c[4], pos = { -0.3, 0, 2.3 }, rot = { 0, -8, 0 }, e = "quadIn" },
	{ t = c[5], pos = { 0.2, 0, 2.1 }, rot = { 0, 12, 0 }, e = "quadIn" },
	{ t = c[6], pos = { 0, 0, 2.0 }, rot = { 0, -14, 0 }, e = "quadIn" },
	{ t = c[6] + 0.08, pos = { 0, 0, 2.0 }, rot = { 0, -14, 0 } },
	{ t = B.xWind, pos = { 0, 0.5, 3.2 }, rot = { 6, 0, 0 }, e = "quadOut" },
	{ t = 3.14, pos = { 0, 0.6, 3.3 }, rot = { 8, 0, 0 } },
	{ t = B.xCut, pos = { 0, 0, 1.6 }, rot = { 0, 0, 0 }, e = "quadIn" },
	{ t = 3.40, pos = { 0, 0, 1.5 }, rot = { 0, 0, 0 }, e = "quadOut" },
	{ t = B.topGo, pos = { 0, 0, 1.4 }, rot = { 0, 0, 0 } },
	{ t = 3.86, pos = { 0, 0, -0.6 }, rot = { 0, -270, 5 }, e = "quadIn" },
	{ t = 4.16, pos = { 0.2, 0, -1.7 }, rot = { 0, -810, -5 } },
	{ t = 4.46, pos = { -0.2, 0, -2.7 }, rot = { 0, -1350, 5 } },
	{ t = B.cyclone, pos = EYE, rot = { 0, SPIN, 0 } },
	{ t = B.jump, pos = EYE, rot = { 0, SPIN, 0 } },
	{ t = 5.86, pos = { 0, 18.5, -2.0 }, rot = { 0, FLY, 0 }, e = "quartOut" },
	{ t = B.shear, pos = { 0, 18.6, -2.2 }, rot = { -8, FLY, 0 } },
	{ t = 6.10, pos = { 0, 19.4, -0.6 }, rot = { 8, FLY, 0 }, e = "quadOut" },
	{ t = 6.50, pos = { 0, 21.5, 1.0 }, rot = { 22, FLY, 0 }, e = "sineInOut" },
	{ t = B.xThrow, pos = { 0, 21.2, 0.6 }, rot = { -30, FLY, 0 }, e = "quadIn" },
	{ t = 6.82, pos = { 0, 20.4, 0.9 }, rot = { -40, FLY, 0 }, e = "quadOut" },
	{ t = 7.36, pos = { 0, 0.5, 0.6 }, rot = { -360, FLY, 0 }, e = "quadIn" }, -- capriola in avanti cadendo
	{ t = B.land, pos = M.EndAttacker, rot = { -360, FLY, 0 } },
	{ t = B.finish, pos = M.EndAttacker, rot = { -360, FLY, 0 } },
}

local tRoot = {
	{ t = 0.00, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 1.52, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 1.92, pos = { 0, 0, -0.4 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = c[1], pos = { 0, 0, -0.4 }, rot = { 0, 180, 0 } },
	{ t = c[1] + 0.06, pos = { -0.5, 0.15, -0.5 }, rot = { 0, 205, 8 }, e = "expoOut" },
	{ t = c[2], pos = { -0.5, 0.1, -0.5 }, rot = { 0, 205, 8 } },
	{ t = c[2] + 0.06, pos = { 0.5, 0.15, -0.7 }, rot = { 0, 155, -8 }, e = "expoOut" },
	{ t = c[3], pos = { 0.5, 0.1, -0.7 }, rot = { 0, 155, -8 } },
	{ t = c[3] + 0.06, pos = { 0.2, 0.7, -0.9 }, rot = { -8, 170, 0 }, e = "expoOut" },
	{ t = c[4], pos = { 0.2, 0.7, -0.9 }, rot = { -8, 170, 0 } },
	{ t = c[4] + 0.06, pos = { -0.2, 1.0, -1.0 }, rot = { -10, 195, 6 }, e = "expoOut" },
	{ t = c[5], pos = { -0.2, 0.9, -1.0 }, rot = { -10, 195, 6 } },
	{ t = c[5] + 0.06, pos = { 0, 0, -1.2 }, rot = { 12, 180, 0 }, e = "expoOut" },
	{ t = c[6], pos = { 0, 0, -1.2 }, rot = { 12, 180, 0 } },
	{ t = c[6] + 0.07, pos = { 0.4, 0, -1.4 }, rot = { 0, 150, -6 }, e = "expoOut" },
	{ t = 3.06, pos = { 0.3, 0, -1.4 }, rot = { 0, 176, 0 }, e = "sineInOut" },
	{ t = B.xCut, pos = { 0.3, 0, -1.4 }, rot = { 0, 180, 0 } },
	{ t = 3.50, pos = { 0, 0, -3.2 }, rot = { -12, 180, 0 }, e = "expoOut" },
	{ t = 3.80, pos = { 0, 0, -3.2 }, rot = { 0, 180, 0 }, e = "sineInOut" },
	{ t = g[1], pos = { 0, 0, -3.2 }, rot = { 0, 180, 0 } },
	{ t = g[1] + 0.10, pos = { 0.4, 0.3, -3.6 }, rot = { 6, 270, 8 }, e = "expoOut" },
	{ t = g[2], pos = { 0.4, 0.2, -3.6 }, rot = { 6, 270, 8 } },
	{ t = g[2] + 0.10, pos = { -0.4, 0.3, -4.0 }, rot = { -6, 360, -8 }, e = "expoOut" },
	{ t = g[3], pos = { -0.4, 0.2, -4.0 }, rot = { -6, 360, -8 } },
	{ t = g[3] + 0.10, pos = { 0.3, 0.4, -4.4 }, rot = { 8, 450, 8 }, e = "expoOut" },
	{ t = g[4], pos = { 0.3, 0.3, -4.4 }, rot = { 8, 450, 8 } },
	{ t = g[4] + 0.10, pos = { -0.3, 0.4, -4.7 }, rot = { -8, 540, -8 }, e = "expoOut" },
	{ t = g[5], pos = { -0.3, 0.3, -4.7 }, rot = { -8, 540, -8 } },
	{ t = g[5] + 0.10, pos = { 0, 0.5, -5.0 }, rot = { 10, 630, 0 }, e = "expoOut" },
	{ t = B.cyclone, pos = { 0, 0.5, -5.0 }, rot = { 10, 630, 0 } },
}

-- il ciclone: il bersaglio sale lungo un'elica attorno all'asse (due giri), sempre piu' in alto
local HELIX_T0 = B.cyclone + 0.04
local HELIX_T1 = 5.84
local HELIX_STEPS = 18
local TOP_Y = 18.5
for i = 1, HELIX_STEPS do
	local u = i / HELIX_STEPS
	local theta = u * 4 * math.pi
	local r = 2 + (1.6 - 2) * u + 2.8 * math.sin(math.pi * u)
	local rise = 1 - (1 - u) * (1 - u)
	table.insert(tRoot, {
		t = HELIX_T0 + (HELIX_T1 - HELIX_T0) * u,
		pos = { math.sin(theta) * r, 0.5 + (TOP_Y - 0.5) * rise, EYE[3] - math.cos(theta) * r },
		rot = { 10 + 80 * math.min(u * 3, 1), 630 + 900 * u, 30 * math.sin(theta) },
	})
end

local YT = 630 + 900 -- imbardata del bersaglio in cima
local tTail = {
	{ t = B.shear, pos = { 0, TOP_Y, -4.6 }, rot = { 90, YT, 0 } },
	{ t = 6.05, pos = { 0, 18.9, -5.3 }, rot = { 130, YT + 40, 0 }, e = "expoOut" },
	{ t = B.xPass, pos = { 0, 7.4, -6.0 }, rot = { 250, YT + 120, 20 }, e = "quadIn" }, -- cade
	{ t = B.xLand, pos = SCAR, rot = { 450, YT + 180, 0 } }, -- inchiodato dalla X
	{ t = 6.86, pos = { 0, 1.0, -11.3 }, rot = { 440, YT + 180, 0 }, e = "quadOut" },
	{ t = 6.98, pos = M.EndTarget, rot = { 450, YT + 180, 0 }, e = "quadIn" },
	{ t = B.finish, pos = M.EndTarget, rot = { 450, YT + 180, 0 } },
}
for i = 1, #tTail do
	table.insert(tRoot, tTail[i])
end
M.TargetRoot = tRoot

---------------------------------------------------------------------
-- CAMERA  (pos stage; look = punto fisso  oppure  follow = "A"/"T" + lo = offset)
-- e = "hold" significa stacco netto su quel keyframe.
-- Stile: camera a mano, bassa e vicina, stacchi a frusta durante la combo.
---------------------------------------------------------------------
local cam = {
	-- il vento si alza
	{ t = 0.00, pos = { 7.0, 1.6, 6.5 }, follow = "A", lo = { 0, 0.3, 0 }, fov = 50 },
	{ t = 0.53, pos = { 5.6, 1.8, 6.0 }, follow = "A", lo = { 0, 0.4, 0 }, fov = 44, e = "sineInOut" },
	-- primo piano sugli avambracci incrociati
	{ t = 0.55, pos = { -3.6, 4.6, 5.4 }, follow = "A", lo = { 0, 0.9, 0 }, fov = 38, e = "hold" },
	{ t = 0.84, pos = { -3.2, 4.4, 6.0 }, follow = "A", lo = { 0, 0.9, 0 }, fov = 34, e = "quadIn" },
	-- le lame compaiono: totale di fronte
	{ t = 0.86, pos = { 2.2, 2.2, 3.2 }, look = { 0, 3.0, 14 }, fov = 58, e = "hold" },
	{ t = 1.50, pos = { -3.6, 1.8, 3.2 }, look = { 0, 3.0, 14 }, fov = 50, e = "quadOut" },
	-- da dietro la spalla: il bersaglio in fondo
	{ t = 1.52, pos = { 4.6, 5.4, 27.5 }, look = { 0, 2.4, 0 }, fov = 40, e = "hold" },
	{ t = 1.69, pos = { 4.2, 5.0, 26.5 }, look = { 0, 2.4, 0 }, fov = 37, e = "quadIn" },
	-- lo scatto, di lato
	{ t = 1.70, pos = { 17, 1.6, 9.5 }, look = { 0, 2.4, 9 }, fov = 60, e = "hold" },
	{ t = 2.10, pos = { 14, 1.6, 3.6 }, look = { 0, 2.6, 1.6 }, fov = 54, e = "quadOut" },
	-- combo: tre stacchi a frusta, uno ogni due colpi
	{ t = 2.12, pos = { 11.2, 1.7, 6.4 }, look = { 0, 2.9, 1.1 }, fov = 50, e = "hold" },
	{ t = 2.38, pos = { 10.4, 1.9, 5.6 }, look = { 0, 2.9, 0.9 }, fov = 48 },
	{ t = 2.39, pos = { -9.2, 5.0, -7.2 }, look = { 0, 3.0, 0.9 }, fov = 52, e = "hold" },
	{ t = 2.64, pos = { -8.4, 4.6, -7.4 }, look = { 0, 3.2, 0.8 }, fov = 50 },
	{ t = 2.65, pos = { -9.8, 1.0, 8.2 }, look = { 0, 2.8, 0.4 }, fov = 52, e = "hold" },
	{ t = 2.92, pos = { -9.2, 1.1, 8.8 }, look = { 0, 3.0, 0.6 }, fov = 50 },
	-- la croce: dal basso dietro il bersaglio, poi di lato
	{ t = 2.93, pos = { 10.0, 1.4, -6.0 }, look = { 0, 3.4, 1.5 }, fov = 46, e = "hold" },
	{ t = 3.20, pos = { 9.4, 1.4, -5.4 }, look = { 0, 3.4, 1.5 }, fov = 42, e = "quadIn" },
	{ t = 3.22, pos = { 13, 2.6, 1.6 }, look = { 0, 2.8, -0.2 }, fov = 54, e = "hold" },
	{ t = 3.44, pos = { 12, 2.8, 0.2 }, look = { 0, 2.6, -1.2 }, fov = 50, e = "quadOut" },
}

-- la trottola: la camera le gira attorno in senso contrario
local ORBIT_R = 12.5
local ORBIT = { { 3.46, 60, 2.6, 1.4 }, { 3.70, 105, 3.2, 0.6 }, { 3.94, 150, 4.0, -0.6 }, { 4.18, 200, 4.8, -1.6 }, { 4.42, 250, 5.4, -2.4 }, { 4.68, 295, 6.0, -3.0 } }
for i = 1, #ORBIT do
	local o = ORBIT[i]
	local a = math.rad(o[2])
	local key = { t = o[1], pos = { math.sin(a) * ORBIT_R, o[3], o[4] + math.cos(a) * ORBIT_R }, follow = "A", lo = { 0, -0.4, -1.0 }, fov = 56 }
	if i == 1 then
		key.e = "hold"
	end
	table.insert(cam, key)
end

local cam2 = {
	-- il ciclone si alza: totale
	{ t = 4.70, pos = { 25, 4, 13 }, look = { 0, 12, -3 }, fov = 70, e = "hold" },
	{ t = 5.12, pos = { 27, 6, 15 }, look = { 0, 13, -3 }, fov = 68, e = "quadOut" },
	-- ai piedi del ciclone, guardando in su: l'attaccante sale nell'occhio
	{ t = 5.14, pos = { 9.0, 0.6, 6.0 }, look = { 0, 8, -3 }, fov = 84, e = "hold" },
	{ t = 5.60, pos = { 8.4, 0.6, 5.4 }, look = { 0, 17, -3 }, fov = 80, e = "sineInOut" },
	-- da sopra la bocca del ciclone, guardando giu' nell'occhio: la forbice
	{ t = 5.62, pos = { 2.8, 37, 0.8 }, look = { 0, 20.5, -3.2 }, fov = 60, e = "hold" },
	{ t = 5.94, pos = { 2.4, 35.5, 0.4 }, look = { 0, 20.8, -3.2 }, fov = 54, e = "quadOut" },
	{ t = 6.10, pos = { 2.3, 35.2, 0.3 }, look = { 0, 21, -3.0 }, fov = 55 },
	-- da sotto, oltre il bersaglio che cade: l'attaccante carica la X contro il cielo
	{ t = 6.12, pos = { 7.5, 11, -15 }, look = { 0, 24.2, 0.8 }, fov = 44, e = "hold" },
	{ t = 6.53, pos = { 6.6, 11.6, -14 }, look = { 0, 24.4, 0.8 }, fov = 40, e = "sineInOut" },
	-- il lancio, di lato: si vede tutta la traiettoria
	{ t = 6.55, pos = { 24, 14, -1 }, look = { 0, 14, -5.5 }, fov = 62, e = "hold" },
	{ t = 6.75, pos = { 23, 12, -2 }, look = { 0, 11, -6 }, fov = 58 },
	-- l'istante dell'impatto, da vicino (e' l'inquadratura degli impact frames finali)
	{ t = 6.755, pos = { 13.5, 4.5, -9.5 }, look = { 0, 1.8, -11 }, fov = 52, e = "hold" },
	{ t = 6.785, pos = { 13.3, 4.4, -9.6 }, look = { 0, 1.8, -11 }, fov = 50 },
	-- la X sul terreno, a piombo
	{ t = 6.79, pos = { 0, 38, -8.0 }, look = { 0, 0, -11 }, fov = 58, e = "hold" },
	{ t = 7.25, pos = { 0, 44, -6.0 }, look = { 0, 0, -10.5 }, fov = 54, e = "quadOut" },
	-- atterraggio, raso terra
	{ t = 7.27, pos = { -9.0, 1.0, 8.0 }, follow = "A", lo = { 0, 0.2, 0 }, fov = 48, e = "hold" },
	{ t = 7.90, pos = { -8.0, 1.2, 8.6 }, follow = "A", lo = { 0, 0.1, 0 }, fov = 42, e = "quadOut" },
	-- di spalle, con la X incisa davanti
	{ t = 7.92, pos = { 9.5, 11, 13 }, look = { -0.5, 0.8, -7 }, fov = 50, e = "hold" },
	{ t = 8.90, pos = { 8.6, 10.2, 14 }, look = { -0.5, 1.0, -7 }, fov = 46, e = "sineInOut" },
	{ t = B.release, pos = { 8.4, 10, 14.4 }, look = { -0.5, 1.2, -6.5 }, fov = 46 },
	{ t = B.finish, pos = { 8.4, 10, 14.4 }, look = { -0.5, 1.2, -6.5 }, fov = 46 },
}
for i = 1, #cam2 do
	table.insert(cam, cam2[i])
end
M.Camera = cam

---------------------------------------------------------------------
-- EVENTI  ("impact" = sequenza di impact frames + hitstop, "hit" = frazione del danno)
---------------------------------------------------------------------
local ev = {
	{ t = 0.02, name = "windRise" },
	{ t = 0.05, name = "barsOn" },
	{ t = 0.30, name = "windGust", z = 12, power = 1 },
	{ t = B.cross + 0.04, name = "crossCharge" },
	{ t = B.draw, name = "swordAppear", dur = 0.16, silent = true },
	{ t = B.draw, name = "swordAppear", which = 2, dur = 0.16 },
	{ t = B.draw + 0.01, name = "bladesOut" },
	{ t = 1.10, name = "trailOn" },
	{ t = B.twirl, name = "twirl" },
	{ t = B.guard, name = "twinGlint" },
	{ t = 1.44, name = "trailOff" },
	{ t = B.set, name = "sprintSet" },
	{ t = 1.66, name = "trailOn" },
	{ t = B.go + 0.02, name = "sprintGo" },
	{ t = 1.80, name = "ghost", who = "A" },
	{ t = 1.88, name = "ghost", who = "A", color = "Hot" },
	{ t = 1.96, name = "ghost", who = "A" },
	{ t = 2.04, name = "ghost", who = "A", color = "Hot" },
}
for i = 1, 6 do
	table.insert(ev, { t = c[i], name = "comboCut", index = i, impact = "c" .. i, hit = 0.04 })
end
local ev2 = {
	{ t = 2.90, name = "trailOff" },
	{ t = 2.96, name = "crossWind" },
	{ t = 3.12, name = "trailOn" },
	{ t = B.xCut, name = "crossCut", impact = "cross", hit = 0.10 },
	{ t = 3.40, name = "trailOff" },
	{ t = B.topDrop + 0.02, name = "topStart" },
	{ t = 3.52, name = "trailOn" },
}
for i = 1, #ev2 do
	table.insert(ev, ev2[i])
end
-- un fendente piatto a ogni mezzo giro della trottola
local slashTimes = { 3.66, 3.80, 3.92, 4.02, 4.12, 4.22, 4.32, 4.42, 4.52, 4.62 }
for i = 1, #slashTimes do
	table.insert(ev, { t = slashTimes[i], name = "topSlash", index = i })
end
local grindSeq = { "gA", "gB", "gA", "gB", "gC" }
for i = 1, 5 do
	table.insert(ev, { t = g[i], name = "grindHit", index = i, impact = grindSeq[i], hit = 0.03 })
end
local ev3 = {
	{ t = B.cyclone, name = "cycloneRise", impact = "cyclone" },
	{ t = 4.78, name = "trailOff" },
	{ t = 4.95, name = "cycloneWind" },
	{ t = B.crouch + 0.02, name = "jumpSet" },
	{ t = 5.26, name = "trailOn" },
	{ t = B.jump, name = "eyeJump" },
	{ t = 5.38, name = "ghost", who = "A" },
	{ t = 5.48, name = "ghost", who = "A", color = "Hot" },
	{ t = 5.58, name = "ghost", who = "A" },
	{ t = 5.68, name = "ghost", who = "A", color = "Hot" },
	{ t = B.shear, name = "shearCut", impact = "scissor", hit = 0.15 },
	{ t = 6.10, name = "trailOff" },
	{ t = B.xCharge, name = "xCharge" },
	{ t = 6.40, name = "twinGlint", size = 9 },
	{ t = 6.50, name = "trailOn" },
	{ t = B.xThrow, name = "xThrow", impact = "xthrow" },
	{ t = B.xPass, name = "xPass" },
	{ t = B.xLand, name = "xImpact", impact = "final", hit = 0.36 },
	{ t = 6.84, name = "trailOff" },
	{ t = 7.10, name = "trailOn" },
	{ t = B.land, name = "landing" },
	{ t = 7.50, name = "trailOff" },
	{ t = B.gust, name = "lastGust" },
	{ t = B.spin, name = "trailOn" },
	{ t = B.spin + 0.04, name = "bladeSpin" },
	{ t = 8.72, name = "trailOff" },
	{ t = B.dissolve, name = "swordDissolve" },
	{ t = B.release, name = "cameraRelease" },
}
for i = 1, #ev3 do
	table.insert(ev, ev3[i])
end
M.Events = ev

---------------------------------------------------------------------
-- IMPACT FRAMES - disegnati a mano, un frame alla volta (vedi ImpactFrames per i campi).
-- Lo stile di questa mossa: linee di velocita' in diagonale, coppie di tagli incrociati,
-- archi a spirale per il ciclone, tavole di carta con tratteggi lunghi, accenti turchesi.
---------------------------------------------------------------------
local Seq = {}

---------------------------------------------------------------------
-- 1) La combo: sei colpi, tre tick l'uno, a specchio destra / sinistra
---------------------------------------------------------------------
Seq.c1 = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", streaks = { { 0, 0, 10, 3.2, 0.05, "black" } }, lines = { angle = 10, n = 18, seed = 11, w = 0.006, col = "black", gap = 0.2 }, cam = { dx = -0.3, dy = 0, zoom = 1.1, roll = 3 } },
	{ n = 2, bg = "black", fig = "white", ink = { { 0, 0, 190, 3.2, 0.09, "white", 11 } }, streaks = { { 0, 0.03, 10, 3.4, 0.014, "edge" } }, cam = { dx = 0.2, dy = 0, zoom = 1.06, roll = -1 } },
}

Seq.c2 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", streaks = { { 0, 0, -10, 3.2, 0.06, "white" } }, lines = { angle = -10, n = 18, seed = 12, w = 0.006, col = "white", gap = 0.2 }, cam = { dx = 0.3, dy = 0, zoom = 1.1, roll = -3 } },
	{ n = 2, bg = "white", tint = "paper", fig = "ink", ink = { { 0, 0, -10, 3.2, 0.07, "ink", 12 } }, hatch = { { 0.5, 0.26, 0.6, 0.2, -10, 9, 2, "ink", 0.005 } }, cam = { dx = -0.2, dy = 0, zoom = 1.06, roll = 1 } },
}

Seq.c3 = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", streaks = { { 0, 0, 48, 3.2, 0.05, "black" }, { 0, 0, 10, 3.0, 0.01, "black" } }, cam = { dx = -0.2, dy = 0.3, zoom = 1.12, roll = 5 } },
	{ n = 2, bg = "black", fig = "white", out = "edge", streaks = { { 0, 0, 48, 3.4, 0.03, "edge" } }, rays = { n = 10, seed = 13, r0 = 0.3, r1 = 1.5, w = 0.014, col = "white" }, cam = { dx = 0.15, dy = -0.15, zoom = 1.07, roll = -2 } },
}

Seq.c4 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", ink = { { 0, 0, 132, 3.2, 0.10, "white", 14 } }, streaks = { { 0, 0, -10, 3.0, 0.01, "white" } }, cam = { dx = 0.2, dy = 0.3, zoom = 1.12, roll = -5 } },
	{ n = 2, bg = "white", fig = "black", streaks = { { 0, 0, -48, 3.4, 0.02, "black" }, { 0, 0, 48, 3.4, 0.012, "black" } }, lines = { angle = -48, n = 20, seed = 14, w = 0.006, col = "black", gap = 0.22 }, cam = { dx = -0.15, dy = -0.15, zoom = 1.07, roll = 2 } },
}

Seq.c5 = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", streaks = { { 0, 0, 68, 3.4, 0.06, "black" } }, rays = { n = 12, seed = 15, r0 = 0.26, r1 = 1.5, w = 0.02, col = "black" }, cam = { dx = 0.1, dy = -0.35, zoom = 1.14, roll = 4 } },
	{ n = 2, bg = "black", fig = "white", out = "hot", ink = { { 0, 0, 248, 3.4, 0.08, "white", 15 } }, blobs = { { 0, 0, 0.05, "white" } }, cam = { dx = -0.1, dy = 0.2, zoom = 1.08, roll = -2 } },
}

Seq.c6 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", streaks = { { 0, 0, -4, 3.6, 0.08, "white" } }, cam = { dx = 0.35, dy = 0, zoom = 1.14, roll = -4 } },
	{
		-- i sei tagli insieme, a china: tre da una parte e tre dall'altra
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		ink = { { 0, 0, 10, 3.2, 0.028, "ink", 1 }, { 0, 0, -10, 3.2, 0.028, "ink", 2 }, { 0, 0, 48, 3.2, 0.028, "ink", 3 }, { 0, 0, -48, 3.2, 0.028, "ink", 4 }, { 0, 0, 68, 3.2, 0.028, "ink", 5 }, { 0, 0, -4, 3.4, 0.028, "ink", 6 } },
		cam = { dx = -0.2, dy = 0.1, zoom = 1.1, roll = 2 },
	},
	{ n = 1, bg = "tone", flash = { "edge", 0.2 }, cam = { dx = 0.1, dy = 0, zoom = 1.04, roll = 0 } },
}

---------------------------------------------------------------------
-- 2) La croce
---------------------------------------------------------------------
Seq.cross = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 20, seed = 21, r0 = 0.2, r1 = 1.7, w = 0.03, col = "black" },
		streaks = { { 0, 0, 42, 3.0, 0.03, "black" }, { 0, 0, -42, 3.0, 0.03, "black" } },
		cam = { dx = 0, dy = 0.2, zoom = 1.16, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		ink = { { 0, 0, 222, 3.4, 0.13, "white", 22 }, { 0, 0, -42, 3.4, 0.13, "white", 23 } },
		streaks = { { 0, 0, 42, 3.6, 0.016, "edge" }, { 0, 0, -42, 3.6, 0.016, "edge" } },
		cam = { dx = 0.3, dy = -0.3, zoom = 1.24, roll = 4 },
	},
	{
		-- tavola di manga: la X a china, linee di velocita' su una diagonale, tratteggio sull'altra
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		lines = { angle = 42, n = 28, seed = 24, w = 0.007, col = "ink", gap = 0.2, len = 1.6 },
		ink = { { 0, 0, 222, 3.2, 0.06, "ink", 25 }, { 0, 0, -42, 3.2, 0.06, "ink", 26 } },
		hatch = { { -0.56, -0.3, 0.7, 0.24, -42, 12, 3, "ink", 0.005 }, { 0.56, 0.3, 0.7, 0.24, -42, 12, 5, "ink", 0.005 } },
		splat = { { 0.05, 0.02, 0.03, "ink", 3 } },
		cam = { dx = -0.3, dy = 0.2, zoom = 1.2, roll = -3 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, 0, 42, 3.6, 0.04, "edge" }, { 0, 0, -42, 3.6, 0.04, "edge" } },
		blobs = { { 0, 0, 0.07, "white" } },
		cam = { dx = 0.3, dy = 0.1, zoom = 1.2, roll = 3 },
	},
	{
		n = 3, bg = "white", fig = "black", boil = 1.2,
		rays = { n = 40, seed = 27, r0 = 0.3, r1 = 1.7, w = 0.013, col = "black" },
		streaks = { { 0, 0, 42, 3.4, 0.014, "black" }, { 0, 0, -42, 3.4, 0.014, "black" } },
		cam = { dx = -0.15, dy = -0.1, zoom = 1.1, roll = -1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.26 }, streaks = { { 0, 0, 42, 3.4, 0.008, "white" }, { 0, 0, -42, 3.4, 0.008, "white" } }, cam = { dx = 0.05, dy = 0, zoom = 1.05, roll = 0 } },
	{ n = 2, bg = "tone", flash = { "white", 0.1 } },
}

---------------------------------------------------------------------
-- 3) La trottola che macina: archi che girano, due tick l'uno
---------------------------------------------------------------------
Seq.gA = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", rings = { { 0, 0, 0.24, 0.02, "white", 10, 200 }, { 0, 0, 0.4, 0.008, "edge", 150, 300 } }, streaks = { { 0, 0, 0, 3.2, 0.03, "white" } }, cam = { dx = 0.25, dy = 0, zoom = 1.08, roll = 3 } },
	{ n = 1, bg = "white", fig = "black", rings = { { 0, 0, 0.3, 0.016, "black", 190, 380 } }, lines = { angle = 0, n = 16, seed = 31, w = 0.006, col = "black", gap = 0.24 }, cam = { dx = -0.15, dy = 0, zoom = 1.05, roll = -1 } },
}

Seq.gB = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", rings = { { 0, 0, 0.24, 0.02, "black", 100, 290 }, { 0, 0, 0.42, 0.008, "black", 250, 400 } }, streaks = { { 0, 0, 6, 3.2, 0.03, "black" } }, cam = { dx = -0.25, dy = 0, zoom = 1.08, roll = -3 } },
	{ n = 1, bg = "black", fig = "white", out = "edge", rings = { { 0, 0, 0.32, 0.016, "edge", 280, 470 } }, streaks = { { 0, 0, -6, 3.4, 0.012, "white" } }, cam = { dx = 0.15, dy = 0, zoom = 1.05, roll = 1 } },
}

Seq.gC = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", rings = { { 0, 0, 0.2, 0.022, "white", 0, 180 }, { 0, 0, 0.34, 0.014, "white", 120, 300 }, { 0, 0, 0.5, 0.008, "edge", 240, 420 } }, cam = { dx = 0.2, dy = 0.1, zoom = 1.1, roll = 4 } },
	{
		n = 2, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		rings = { { 0, 0, 0.22, 0.016, "ink", 60, 250 }, { 0, 0, 0.38, 0.012, "ink", 200, 390 }, { 0, 0, 0.56, 0.008, "ink", 330, 510 } },
		lines = { angle = 0, n = 22, seed = 33, w = 0.006, col = "ink", gap = 0.3 },
		cam = { dx = -0.2, dy = -0.05, zoom = 1.08, roll = -2 },
	},
	{ n = 1, bg = "tone", flash = { "edge", 0.2 } },
}

---------------------------------------------------------------------
-- 4) Il ciclone si alza: la spirale cresce e ruota di frame in frame
---------------------------------------------------------------------
Seq.cyclone = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rings = { { 0, 0, 0.14, 0.022, "black", 0, 220 }, { 0, 0, 0.27, 0.014, "black", 90, 300 } },
		lines = { angle = 90, n = 20, seed = 41, w = 0.008, col = "black", gap = 0.3, len = 1.2 },
		cam = { dx = 0, dy = 0.4, zoom = 1.14, roll = 4 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rings = { { 0, 0, 0.2, 0.022, "white", 70, 290 }, { 0, 0, 0.34, 0.016, "white", 160, 370 }, { 0, 0, 0.5, 0.01, "edge", 250, 460 } },
		streaks = { { 0, 0.1, 90, 3.2, 0.04, "white" } },
		cam = { dx = 0.2, dy = 0.7, zoom = 1.2, roll = -5 },
	},
	{
		-- tavola a china: quattro archi di spirale e il vento che sale
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		rings = { { 0, 0, 0.18, 0.02, "ink", 140, 360 }, { 0, 0, 0.32, 0.016, "ink", 230, 450 }, { 0, 0, 0.47, 0.012, "ink", 320, 540 }, { 0, 0, 0.64, 0.008, "ink", 50, 270 } },
		lines = { angle = 84, n = 26, seed = 43, w = 0.007, col = "ink", gap = 0.34, len = 1.3 },
		hatch = { { -0.62, 0.32, 0.6, 0.22, 60, 11, 4, "ink", 0.005 }, { 0.62, -0.32, 0.6, 0.22, 60, 11, 6, "ink", 0.005 } },
		cam = { dx = -0.2, dy = 0.9, zoom = 1.18, roll = 5 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.3 }, rings = { { 0, 0, 0.4, 0.008, "white", 200, 420 }, { 0, 0, 0.6, 0.006, "white", 20, 240 } }, cam = { dx = 0, dy = 0.4, zoom = 1.06, roll = 0 } },
}

---------------------------------------------------------------------
-- 5) La forbice in cima al ciclone: due lame che si chiudono, il ciclone si apre in due
---------------------------------------------------------------------
Seq.scissor = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 18, seed = 51, r0 = 0.22, r1 = 1.7, w = 0.028, col = "black" },
		streaks = { { -0.9, 0.03, 4, 1.7, 0.05, "black" }, { 0.9, -0.03, 4, 1.7, 0.05, "black" } },
		cam = { dx = 0, dy = 0, zoom = 1.16, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		ink = { { -0.5, 0.03, 8, 1.8, 0.13, "white", 52 }, { 0.5, -0.03, 188, 1.8, 0.13, "white", 53 } },
		streaks = { { 0, 0, 4, 3.8, 0.012, "edge" } },
		cam = { dx = -0.4, dy = 0, zoom = 1.24, roll = -3 },
	},
	{
		-- tavola a china: le due lame come una forbice chiusa
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		lines = { angle = 0, n = 34, seed = 54, w = 0.007, col = "ink", gap = 0.16, len = 1.8 },
		ink = { { 0, 0, 13, 3.4, 0.05, "ink", 55 }, { 0, 0, 167, 3.4, 0.05, "ink", 56 } },
		hatch = { { 0, -0.4, 1.2, 0.16, 13, 10, 2, "ink", 0.005 }, { 0, 0.4, 1.2, 0.16, -13, 10, 8, "ink", 0.005 } },
		splat = { { 0.03, 0, 0.026, "ink", 5 } },
		cam = { dx = 0.4, dy = 0, zoom = 1.22, roll = 3 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, 0, 13, 3.8, 0.04, "edge" }, { 0, 0, -13, 3.8, 0.04, "edge" } },
		blobs = { { 0, 0, 0.08, "white" } },
		cam = { dx = -0.3, dy = 0.1, zoom = 1.2, roll = -2 },
	},
	{
		-- il ciclone tagliato: due meta' di cerchio che si staccano
		n = 3, bg = "white", fig = "black", boil = 1.2,
		rays = { n = 30, seed = 57, r0 = 0.5, r1 = 1.7, w = 0.012, col = "black" },
		rings = { { -0.12, 0, 0.4, 0.022, "black", 95, 265 }, { 0.12, 0, 0.4, 0.022, "black", -85, 85 } },
		streaks = { { 0, 0, 90, 1.1, 0.012, "black" } },
		cam = { dx = 0.2, dy = 0, zoom = 1.12, roll = 1 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rings = { { -0.34, 0, 0.44, 0.014, "white", 95, 265 }, { 0.34, 0, 0.44, 0.014, "white", -85, 85 } },
		streaks = { { 0, 0, 0, 3.8, 0.014, "white" } },
		cam = { dx = -0.1, dy = 0, zoom = 1.08, roll = -1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.3 }, rings = { { -0.6, 0, 0.48, 0.008, "white", 95, 265 }, { 0.6, 0, 0.48, 0.008, "white", -85, 85 } }, cam = { dx = 0.05, dy = 0, zoom = 1.04, roll = 0 } },
	{ n = 2, bg = "tone", flash = { "white", 0.12 } },
}

---------------------------------------------------------------------
-- 6) La X di vento parte (fuoco sull'attaccante)
---------------------------------------------------------------------
Seq.xthrow = {
	focus = "A",
	{
		n = 2, bg = "black", fig = "white",
		ink = { { 0, 0, 230, 3.2, 0.14, "white", 61 }, { 0, 0, -50, 3.2, 0.14, "white", 62 } },
		cam = { dx = 0, dy = 0.3, zoom = 1.16, roll = -4 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		lines = { angle = -64, n = 30, seed = 63, w = 0.008, col = "ink", gap = 0.24, len = 1.5 },
		ink = { { 0, 0, 230, 3.0, 0.055, "ink", 64 }, { 0, 0, -50, 3.0, 0.055, "ink", 65 } },
		cam = { dx = 0.3, dy = -0.3, zoom = 1.2, roll = 4 },
	},
	{
		n = 1, bg = "white", fig = "black",
		rays = { n = 24, seed = 66, r0 = 0.3, r1 = 1.7, w = 0.018, col = "black" },
		streaks = { { 0, 0, 50, 3.4, 0.02, "black" }, { 0, 0, -50, 3.4, 0.02, "black" } },
		cam = { dx = -0.2, dy = 0.2, zoom = 1.12, roll = -2 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.3 }, cam = { dx = 0, dy = 0, zoom = 1.05, roll = 0 } },
}

---------------------------------------------------------------------
-- 7) Colpo finale: la X incide il terreno
---------------------------------------------------------------------
Seq.final = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 22, seed = 71, r0 = 0.2, r1 = 1.9, w = 0.036, col = "black" },
		streaks = { { 0, 0, 28, 3.4, 0.04, "black" }, { 0, 0, -28, 3.4, 0.04, "black" } },
		cam = { dx = 0, dy = 0.4, zoom = 1.18, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		ink = { { 0, 0, 208, 3.8, 0.16, "white", 72 }, { 0, 0, -28, 3.8, 0.16, "white", 73 } },
		streaks = { { 0, 0, 28, 3.8, 0.02, "edge" }, { 0, 0, -28, 3.8, 0.02, "edge" } },
		cam = { dx = 0.3, dy = -0.5, zoom = 1.26, roll = 4 },
	},
	{
		-- tavola a china: la X, le crepe, il tratteggio lungo che segue le quattro braccia
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.6,
		ink = { { 0, 0, 208, 3.6, 0.07, "ink", 74 }, { 0, 0, -28, 3.6, 0.07, "ink", 75 } },
		cracks = { n = 8, seed = 7, len = 0.5, w = 0.012, col = "ink", r0 = 0.06 },
		hatch = { { 0, -0.36, 1.0, 0.2, 0, 12, 3, "ink", 0.005 }, { 0, 0.36, 1.0, 0.2, 0, 12, 5, "ink", 0.005 }, { -0.7, 0, 0.26, 0.5, 90, 9, 7, "ink", 0.005 }, { 0.7, 0, 0.26, 0.5, 90, 9, 9, "ink", 0.005 } },
		splat = { { 0.1, 0.06, 0.03, "ink", 2 }, { -0.16, -0.08, 0.02, "ink", 9 } },
		cam = { dx = -0.3, dy = 0.3, zoom = 1.2, roll = -4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		streaks = { { 0, 0, 28, 3.8, 0.05, "edge" }, { 0, 0, -28, 3.8, 0.05, "hot" } },
		blobs = { { 0, 0, 0.1, "white" } },
		cam = { dx = 0.4, dy = 0.2, zoom = 1.24, roll = 5 },
	},
	{
		-- il kanji: una lastra turchese con il segno in nero, tenuta abbastanza da leggerla
		n = 5, bg = "white", fig = "black", boil = 1.4,
		rays = { n = 16, seed = 76, r0 = 0.22, r1 = 1.9, w = 0.04, col = "black" },
		rects = { { 0.37, -0.11, 0.5, 0.5, 7, "black", 1 }, { 0.36, -0.12, 0.44, 0.44, 7, "edge", 1 } },
		glyph = { "嵐", 0.36, -0.12, 0.39, 7, "black" },
		cam = { dx = 0.3, dy = -0.1, zoom = 1.22, roll = 4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, 0, 28, 3.8, 0.11, "white" }, { 0, 0, -28, 3.8, 0.11, "white" } },
		glyph = { "嵐", 0.35, -0.11, 0.43, 7, "edge" },
		cam = { dx = -0.4, dy = 0.3, zoom = 1.26, roll = -5 },
	},
	{
		-- la spirale del vento che si sfoga
		n = 2, bg = "black", fig = "white",
		rays = { n = 46, seed = 77, r0 = 0.3, r1 = 2.0, w = 0.01, col = "white" },
		rings = { { 0, 0, 0.2, 0.02, "white", 0, 200 }, { 0, 0, 0.34, 0.014, "edge", 110, 310 }, { 0, 0, 0.5, 0.012, "white", 220, 420 }, { 0, 0, 0.68, 0.008, "edge", 330, 530 } },
		cam = { dx = 0.2, dy = -0.3, zoom = 1.3, roll = 3 },
	},
	{
		-- il frame piu' pesante della mossa
		n = 3, bg = "white", fig = "black", boil = 1.5,
		rays = { n = 22, seed = 78, r0 = 0.3, r1 = 2.0, w = 0.055, col = "black" },
		splat = { { 0, 0, 0.17, "black", 78 }, { 0.36, -0.2, 0.04, "black", 5 }, { -0.3, 0.24, 0.05, "black", 8 } },
		streaks = { { 0, 0, 28, 3.8, 0.03, "black" }, { 0, 0, -28, 3.8, 0.03, "black" } },
		cam = { dx = -0.5, dy = 0.4, zoom = 1.34, roll = -6 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rays = { n = 40, seed = 79, r0 = 0.34, r1 = 2.0, w = 0.018, col = "edge" },
		cam = { dx = 0.4, dy = -0.2, zoom = 1.26, roll = 5 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.2,
		lines = { angle = 28, n = 30, seed = 80, w = 0.006, col = "ink", gap = 0.3, len = 1.7 },
		dots = { { 0.6, 0.3, 0.7, 0.36, 0, 0.05, 0.016, "ink" }, { -0.6, -0.3, 0.7, 0.36, 180, 0.05, 0.016, "ink" } },
		streaks = { { 0, 0, 28, 3.8, 0.014, "ink" }, { 0, 0, -28, 3.8, 0.014, "ink" } },
		cam = { dx = -0.2, dy = 0.2, zoom = 1.18, roll = -3 },
	},
	{
		n = 2, bg = "black", fig = "white", flash = { "edge", 0.2 },
		rays = { n = 22, seed = 81, r0 = 0.5, r1 = 2.0, w = 0.02, col = "white" },
		cam = { dx = 0.1, dy = -0.1, zoom = 1.12, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.6 }, cam = { dx = -0.05, dy = 0.05, zoom = 1.08, roll = -1 } },
	{ n = 2, bg = "tone", flash = { "edge", 0.4 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
	{ n = 3, bg = "tone", flash = { "white", 0.2 } },
}

M.Impact = Seq

return Kit.finalize(M)
