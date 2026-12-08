--[[
	MOSSA: "Mietitore d'Ombre"
	Dati puri: pose, spostamenti, camera, eventi, impact frames. Niente API Roblox.
	Le convenzioni (stage, pose, tempi) sono spiegate in MoveKit.

	Idea: orrore lento. La luce si spegne, l'ombra dell'attaccante diventa una pozza nera,
	lui ci affonda dentro, la pozza striscia fin dietro al bersaglio e lo colpisce alle spalle.
	Poi quattro cloni d'ombra colpiscono dai quattro punti cardinali, delle spine nere
	sollevano il bersaglio e nel buio arriva la falciata in due tempi.
]]

local Kit = require(script.Parent.Parent.MoveKit)
local mix = Kit.mix
local A = Kit.poses("A")
local T = Kit.poses("T")

local M = {}

M.Id = "Ombra"
M.Name = "Mietitore d'Ombre"
M.Button = "OMBRA"

---------------------------------------------------------------------
-- COLORI E SPADA
---------------------------------------------------------------------
M.Palette = {
	Core = Color3.fromRGB(236, 228, 214), -- bianco osso
	Edge = Color3.fromRGB(225, 25, 45), -- rosso cremisi
	Hot = Color3.fromRGB(130, 0, 20), -- rosso sangue scuro
	Dark = Color3.fromRGB(14, 10, 18), -- quasi nero, appena viola
	Gold = Color3.fromRGB(58, 54, 62), -- ferro brunito
	Steel = Color3.fromRGB(10, 9, 12), -- lama nera
}

-- una lunga lama nera e curva, da mietitore
M.Sword = {
	style = "saber",
	bladeLength = 5.5, bladeWidth = 0.56, bladeThick = 0.1, tipLength = 1.3, handleLength = 2.0,
	curve = 24, guard = "none", gem = false, rune = false,
	bladeColor = "Dark", bladeMaterial = "SmoothPlastic", trailLife = 0.26,
}

---------------------------------------------------------------------
-- BATTUTE
---------------------------------------------------------------------
local B = {
	pool = 0.35, -- l'ombra si allarga in una pozza
	kneel = 0.95, -- si china sulla pozza
	grab = 1.25, -- afferra l'elsa
	pull = 1.72, -- la lama esce dalla pozza
	veil = 2.02, -- lama davanti agli occhi
	sink = 2.30, -- affonda nella pozza
	slide = 2.85, -- la pozza striscia verso il bersaglio
	arrive = 3.50, -- si ferma alle sue spalle
	emerge = 3.62, -- riemerge
	eyes = 3.98, -- gli occhi rossi
	reap1 = 4.40, -- prima falciata, alle spalle
	retreat = 4.58,
	clones = 4.90, -- quattro cloni salgono dalle pozze
	c = { 5.50, 5.80, 6.10, 6.40 }, -- nord, est, sud, ovest
	spikes = 6.90, -- le spine sollevano il bersaglio
	dark = 7.50, -- buio completo
	walk = 7.70, -- esce dal buio camminando
	reapA = 9.05, -- la falciata: primo tempo (la riga rossa)
	land = 9.24,
	reapB = 9.80, -- secondo tempo: lo strappo
	fall = 9.95, -- le spine crollano
	rest = 10.45,
	dissolve = 10.75,
	release = 11.25,
	finish = 11.65,
}
M.Beats = B
M.Duration = B.finish

M.StartZ = 14
local START = { 0, 0, 14 }
local BEHIND = { 0.4, 0, -3.4 } -- dove riemerge, alle spalle del bersaglio
local WATCH = { -5.5, 0, -6.5 } -- da dove dirige i cloni
local CENTER = { 0, 0, 1.4 } -- dove resta il bersaglio durante cloni e spine
local LIFT = 3.0 -- quanto lo sollevano le spine
M.Center = CENTER
M.Lift = LIFT
M.EndAttacker = { -2.2, 0, -4.5 }
M.EndTarget = { 0, 0, 1.6 }

-- i quattro cloni: dove salgono (stage), verso dove guardano, quando salgono e quando colpiscono
local CLONE_DIST = 5.2
M.Clones = {
	{ x = CENTER[1], z = CENTER[3] - CLONE_DIST, yaw = 180, rise = B.clones, strike = B.c[1] },
	{ x = CENTER[1] + CLONE_DIST, z = CENTER[3], yaw = 90, rise = B.clones + 0.09, strike = B.c[2] },
	{ x = CENTER[1], z = CENTER[3] + CLONE_DIST, yaw = 0, rise = B.clones + 0.18, strike = B.c[3] },
	{ x = CENTER[1] - CLONE_DIST, z = CENTER[3], yaw = 270, rise = B.clones + 0.27, strike = B.c[4] },
}
M.CloneReach = 2.1 -- a che distanza dal bersaglio si ferma il clone quando colpisce

---------------------------------------------------------------------
-- POSE DELL'ATTACCANTE
---------------------------------------------------------------------
-- in piedi (come A.idle, ma con l'impugnatura gia' girata verso il basso)
A.stand = mix(A.idle, { G = { -87, 61, 119 } })

-- testa china, spalle molli: l'ombra fa tutto da sola
A.bow = {
	W = { -8, 0, 0 }, N = { -28, 0, 0 },
	RS = { 4, 0, 6 }, RE = { 8, 0, 0 }, LS = { 4, 0, -6 }, LE = { 8, 0, 0 },
	RH = { 0, 0, 3 }, LH = { 0, 0, -3 }, G = { -83, 1, 178 },
	Off = { 0, 0.05, 0 },
}

-- in ginocchio sulla pozza, la mano destra ci entra dentro
A.reachDown = {
	Ro = { -18, 0, 0 }, W = { -30, -8, 0 }, N = { -6, 0, 0 },
	RS = { 58, 0, 6 }, RE = { 14, 0, 0 }, G = { -77, 160, 27 },
	LS = { 20, 0, -14 }, LE = { 60, 0, 0 },
	RH = { 96, 0, 10 }, RK = { -120, 0, 0 }, RA = { 26, 0, 0 },
	LH = { 20, 0, -10 }, LK = { -104, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.55, 0 },
}

-- in piedi, braccio al cielo: la lama esce dalla pozza con la punta in giu'
A.pullUp = {
	W = { 6, 0, 0 }, N = { -12, 0, 0 },
	RS = { 172, 0, 6 }, RE = { 6, 0, 0 }, G = { 84, -80, 101 },
	LS = { -8, 0, -14 }, LE = { 16, 0, 0 },
	RH = { 2, 0, 5 }, RK = { -4, 0, 0 }, LH = { -4, 0, -5 }, LK = { -6, 0, 0 },
	Off = { 0, 0.1, 0 },
}

-- lama orizzontale davanti agli occhi, la sinistra sul dorso
A.veil = {
	W = { 0, 0, 0 }, N = { -6, 0, 0 },
	RS = { 76, 22, 10 }, RE = { 64, 0, 0 }, G = { -10, 98, -141 },
	LS = { 78, -26, -4 }, LE = { 72, 0, 0 },
	RH = { 0, 0, 4 }, LH = { 0, 0, -4 },
	Off = { 0, 0.05, 0 },
}

-- affonda: braccia strette al petto, lama dritta contro il corpo
A.sink = {
	W = { -6, 0, 0 }, N = { -32, 0, 0 },
	RS = { 44, 40, 0 }, RE = { 112, 0, 0 }, G = { -66, 0, 40 },
	LS = { 44, -40, 0 }, LE = { 112, 0, 0 },
	RH = { 0, 0, 2 }, LH = { 0, 0, -2 },
	Off = { 0, 0.05, 0 },
}

-- riemerge ingobbito, la testa storta, la lama bassa dietro di se'
A.riseShadow = {
	Ro = { -16, 0, 0 }, W = { -26, 0, 0 }, N = { 26, 0, 12 },
	RS = { -22, 0, 22 }, RE = { 20, 0, 0 }, G = { -56, 176, 13 },
	LS = { 34, 0, -22 }, LE = { 56, 0, 0 },
	RH = { 52, 0, 8 }, RK = { -72, 0, 0 }, RA = { 16, 0, 0 },
	LH = { 30, 0, -8 }, LK = { -62, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.07, 0 },
}

-- falciata: caricamento a destra, due mani
A.reapWind = {
	Ro = { -6, 0, 0 }, W = { 4, -52, 0 }, N = { 0, 42, 0 },
	RS = { 112, -44, 30 }, RE = { 72, 0, 0 }, G = { -20, 176, 100 },
	LS = { 96, 50, 0 }, LE = { 60, 0, 0 },
	RH = { 30, 0, 10 }, RK = { -44, 0, 0 }, LH = { -14, 0, -10 }, LK = { -28, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- falciata: chiusura a sinistra, affondo largo
A.reapCut = {
	Ro = { -14, 0, 0 }, W = { -12, 56, 0 }, N = { 10, -40, 0 },
	RS = { 72, 62, 0 }, RE = { 10, 0, 0 }, G = { -40, -66, -6 },
	LS = { 40, 30, 0 }, LE = { 70, 0, 0 },
	RH = { 62, 0, 10 }, RK = { -72, 0, 0 }, RA = { 10, 0, 0 },
	LH = { -32, 0, -10 }, LK = { -18, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.18, 0 },
}

-- dirige i cloni: la sinistra tesa verso il bersaglio, la lama bassa
A.conduct = {
	W = { 2, 14, 0 }, N = { -6, -10, 0 },
	RS = { -12, 0, 14 }, RE = { 10, 0, 0 }, G = { -10, 173, 14 },
	LS = { 92, -8, -6 }, LE = { 8, 0, 0 },
	RH = { 4, 0, 8 }, RK = { -6, 0, 0 }, LH = { -8, 0, -8 }, LK = { -10, 0, 0 },
	Off = { 0, 0.15, 0 },
}

-- ... e la mano che taglia l'aria verso il basso
A.conductB = mix(A.conduct, {
	W = { -4, 26, 0 }, N = { -10, -18, 0 },
	LS = { 36, -34, -30 }, LE = { 26, 0, 0 }, G = { -13, 159, 15 },
})

-- si abbassa, la mano aperta verso terra
A.command = {
	Ro = { -10, 0, 0 }, W = { -22, 10, 0 }, N = { 14, -8, 0 },
	RS = { -16, 0, 16 }, RE = { 14, 0, 0 }, G = { -39, 172, 13 },
	LS = { 28, 0, -24 }, LE = { 34, 0, 0 },
	RH = { 56, 0, 8 }, RK = { -84, 0, 0 }, RA = { 20, 0, 0 },
	LH = { 40, 0, -8 }, LK = { -78, 0, 0 }, LA = { 24, 0, 0 },
	Off = { 0, -0.17, 0 },
}

-- ... e il pugno al cielo: le spine obbediscono
A.commandUp = {
	W = { 8, 6, 0 }, N = { 12, -4, 0 },
	RS = { -18, 0, 16 }, RE = { 10, 0, 0 }, G = { -12, 180, 16 },
	LS = { 172, 0, -10 }, LE = { 24, 0, 0 },
	RH = { 4, 0, 8 }, RK = { -4, 0, 0 }, LH = { -6, 0, -8 }, LK = { -8, 0, 0 },
	Off = { 0, 0.15, 0 },
}

-- cammina piano, testa china, la lama bassa al fianco
A.walk1 = {
	W = { -6, -6, 0 }, N = { -18, 4, 0 },
	RS = { -14, 0, 10 }, RE = { 12, 0, 0 }, G = { -21, -170, 8 },
	LS = { 12, 0, -8 }, LE = { 14, 0, 0 },
	RH = { 28, 0, 4 }, RK = { -12, 0, 0 }, LH = { -18, 0, -4 }, LK = { -26, 0, 0 },
	Off = { 0, 0.05, 0 },
}

A.walk2 = {
	W = { -6, 6, 0 }, N = { -18, -4, 0 },
	RS = { -6, 0, 10 }, RE = { 12, 0, 0 }, G = { -12, 179, 10 },
	LS = { -10, 0, -8 }, LE = { 14, 0, 0 },
	RH = { -18, 0, 4 }, RK = { -26, 0, 0 }, LH = { 28, 0, -4 }, LK = { -12, 0, 0 },
	Off = { 0, 0.05, 0 },
}

-- l'ultima carica: bassissimo, la lama tutta dietro
A.reapWind2 = {
	Ro = { -18, 0, 0 }, W = { -24, 48, 0 }, N = { 20, -42, 0 },
	RS = { 44, 62, 0 }, RE = { 56, 0, 0 }, G = { -48, 122, 2 },
	LS = { 30, 30, 0 }, LE = { 70, 0, 0 },
	RH = { 78, 0, 10 }, RK = { -100, 0, 0 }, RA = { 22, 0, 0 },
	LH = { -26, 0, -12 }, LK = { -56, 0, 0 }, LA = { 32, 0, 0 },
	Off = { 0, -0.42, 0 },
}

-- il passaggio in volo: la lama attraversa il bersaglio
A.reapPass = {
	Ro = { -30, 0, 0 }, W = { -6, -54, 0 }, N = { 24, 38, 0 },
	RS = { 22, -30, 98 }, RE = { 6, 0, 0 }, G = { 4, 6, -42 },
	LS = { -48, 0, -34 }, LE = { 30, 0, 0 },
	RH = { 50, 0, 6 }, RK = { -88, 0, 0 }, LH = { -44, 0, -6 }, LK = { -30, 0, 0 },
}

-- atterrato di spalle, la lama ferma tesa di lato: la riga resta sospesa
A.reapLand = {
	Ro = { -12, 0, 0 }, W = { -16, -34, 0 }, N = { -8, 26, 0 },
	RS = { 12, -28, 94 }, RE = { 6, 0, 0 }, G = { -59, 20, -36 },
	LS = { 14, 0, -26 }, LE = { 44, 0, 0 },
	RH = { 84, 0, 10 }, RK = { -112, 0, 0 }, RA = { 24, 0, 0 },
	LH = { 36, 0, -12 }, LK = { -100, 0, 0 }, LA = { 26, 0, 0 },
	Off = { 0, -0.38, 0 },
}

-- lo strappo: la lama torna indietro di colpo
A.hook = {
	Ro = { -8, 0, 0 }, W = { -8, 30, 0 }, N = { -16, -20, 0 },
	RS = { 44, 58, 0 }, RE = { 74, 0, 0 }, G = { 23, -56, 28 },
	LS = { 6, 0, -22 }, LE = { 34, 0, 0 },
	RH = { 62, 0, 10 }, RK = { -86, 0, 0 }, RA = { 18, 0, 0 },
	LH = { 22, 0, -12 }, LK = { -72, 0, 0 }, LA = { 22, 0, 0 },
	Off = { 0, -0.13, 0 },
}

-- finale: in piedi, di spalle, non si volta
A.back = {
	W = { -4, 0, 0 }, N = { -22, 0, 0 },
	RS = { -4, 0, 12 }, RE = { 8, 0, 0 }, G = { -17, -6, -12 },
	LS = { 0, 0, -8 }, LE = { 10, 0, 0 },
	RH = { 2, 0, 6 }, RK = { -4, 0, 0 }, LH = { -4, 0, -6 }, LK = { -6, 0, 0 },
	Off = { 0, 0.13, 0 },
}

---------------------------------------------------------------------
-- POSE DEL BERSAGLIO
---------------------------------------------------------------------
T.lookL = {
	W = { 0, 22, 0 }, N = { 0, 52, 0 },
	RS = { 30, 0, 14 }, RE = { 52, 0, 0 }, LS = { 30, 0, -14 }, LE = { 52, 0, 0 },
	RH = { 0, 0, 6 }, LH = { 0, 0, -6 },
	Off = { 0, 0.07, 0 },
}

T.lookR = {
	W = { 0, -22, 0 }, N = { 0, -52, 0 },
	RS = { 34, 0, 14 }, RE = { 56, 0, 0 }, LS = { 26, 0, -14 }, LE = { 48, 0, 0 },
	RH = { 0, 0, 6 }, LH = { 0, 0, -6 },
	Off = { 0, 0.07, 0 },
}

-- indietreggia, guardia bassa
T.wary = {
	W = { 8, 0, 0 }, N = { -12, 0, 0 },
	RS = { 50, 0, 20 }, RE = { 70, 0, 0 }, LS = { 50, 0, -20 }, LE = { 70, 0, 0 },
	RH = { -14, 0, 6 }, RK = { -10, 0, 0 }, LH = { 18, 0, -6 }, LK = { -30, 0, 0 },
	Off = { 0, 0.15, 0 },
}

-- guarda la pozza che gli passa sotto i piedi
T.lookDown = {
	W = { -14, 0, 0 }, N = { -36, 0, 0 },
	RS = { 10, 0, 32 }, RE = { 20, 0, 0 }, LS = { 10, 0, -32 }, LE = { 20, 0, 0 },
	RH = { 0, 0, 10 }, RK = { -6, 0, 0 }, LH = { 0, 0, -10 }, LK = { -6, 0, 0 },
	Off = { 0, 0.13, 0 },
}

-- sente qualcosa alle spalle: rigido
T.freeze = {
	W = { 4, 0, 0 }, N = { 8, 14, 0 },
	RS = { 6, 0, 18 }, RE = { 34, 0, 0 }, LS = { 6, 0, -18 }, LE = { 34, 0, 0 },
	RH = { 0, 0, 6 }, LH = { 0, 0, -6 },
	Off = { 0, 0.07, 0 },
}

-- colpito alla schiena: si inarca
T.arch = {
	W = { 28, 0, 0 }, N = { 32, 0, 0 },
	RS = { -44, 0, 40 }, RE = { 20, 0, 0 }, LS = { -44, 0, -40 }, LE = { 20, 0, 0 },
	RH = { -12, 0, 8 }, RK = { -30, 0, 0 }, LH = { 22, 0, -8 }, LK = { -42, 0, 0 },
	Off = { 0, 0.12, 0 },
}

-- sulle spine: inarcato all'indietro, braccia e gambe a penzoloni
T.impaled = {
	W = { 30, 0, 0 }, N = { 40, 0, 0 },
	RS = { -34, 0, 30 }, RE = { 10, 0, 0 }, LS = { -30, 0, -34 }, LE = { 14, 0, 0 },
	RH = { -30, 0, 8 }, RK = { -50, 0, 0 }, LH = { -18, 0, -8 }, LK = { -62, 0, 0 },
}

-- il sussulto quando la riga rossa lo attraversa
T.jolt = {
	W = { 12, -22, 0 }, N = { -14, 18, 0 },
	RS = { -60, 0, 62 }, RE = { 30, 0, 0 }, LS = { -20, 0, -84 }, LE = { 10, 0, 0 },
	RH = { 24, 0, 10 }, RK = { -60, 0, 0 }, LH = { -40, 0, -10 }, LK = { -20, 0, 0 },
}

M.PoseLibrary = { A = A, T = T }

---------------------------------------------------------------------
-- TRACCE POSE
---------------------------------------------------------------------
local c = B.c

M.AttackerPoses = {
	{ t = 0.00, p = A.stand },
	{ t = 0.45, p = A.bow, e = "sineInOut" },
	{ t = 0.88, p = A.bow },
	{ t = 1.20, p = A.reachDown, e = "quadInOut" },
	{ t = B.grab + 0.08, p = A.reachDown },
	{ t = B.pull, p = A.pullUp, e = "quadInOut" },
	{ t = 1.82, p = A.pullUp },
	{ t = B.veil, p = A.veil, e = "quartOut" },
	{ t = B.sink, p = A.veil },
	{ t = 2.56, p = A.sink, e = "sineInOut" },
	{ t = 3.60, p = A.sink },
	{ t = 3.61, p = A.riseShadow, e = "hold" },
	{ t = 4.12, p = A.riseShadow },
	{ t = 4.33, p = A.reapWind, e = "quartOut" },
	{ t = B.reap1, p = A.reapCut, e = "quadIn" },
	{ t = B.retreat, p = A.reapCut },
	{ t = 4.72, p = A.riseShadow, e = "quadInOut" },
	{ t = 4.90, p = A.conduct, e = "quadOut" },
	{ t = c[1] - 0.12, p = A.conduct },
	{ t = c[1], p = A.conductB, e = "expoOut" },
	{ t = c[2] - 0.12, p = A.conductB },
	{ t = c[2], p = A.conduct, e = "expoOut" },
	{ t = c[3] - 0.12, p = A.conduct },
	{ t = c[3], p = A.conductB, e = "expoOut" },
	{ t = c[4] - 0.12, p = A.conductB },
	{ t = c[4], p = A.conduct, e = "expoOut" },
	{ t = 6.56, p = A.conduct },
	{ t = 6.80, p = A.command, e = "quadInOut" },
	{ t = B.spikes, p = A.commandUp, e = "quadIn" },
	{ t = B.walk - 0.01, p = A.commandUp },
	{ t = B.walk, p = A.walk1, e = "hold" },
	{ t = 7.96, p = A.walk2, e = "sineInOut" },
	{ t = 8.22, p = A.walk1, e = "sineInOut" },
	{ t = 8.48, p = A.walk2, e = "sineInOut" },
	{ t = 8.70, p = A.walk1, e = "sineInOut" },
	{ t = 8.86, p = A.reapWind2, e = "quartOut" },
	{ t = 8.98, p = A.reapWind2 },
	{ t = B.reapA, p = A.reapPass, e = "quadIn" },
	{ t = 9.12, p = A.reapPass },
	{ t = B.land, p = A.reapLand, e = "quadOut" },
	{ t = B.reapB - 0.02, p = A.reapLand },
	{ t = B.reapB + 0.05, p = A.hook, e = "expoOut" },
	{ t = B.fall + 0.05, p = A.hook },
	{ t = B.rest + 0.15, p = A.back, e = "sineInOut" },
	{ t = B.finish, p = A.back },
}

M.TargetPoses = {
	{ t = 0.00, p = T.idle },
	{ t = 2.88, p = T.idle },
	{ t = 3.04, p = T.lookL, e = "quadOut" },
	{ t = 3.20, p = T.lookL },
	{ t = 3.33, p = T.lookR, e = "quadInOut" },
	{ t = 3.46, p = T.wary, e = "quadOut" },
	{ t = 3.66, p = T.lookDown, e = "quadInOut" },
	{ t = 3.92, p = T.freeze, e = "quadOut" },
	{ t = B.reap1 - 0.01, p = T.freeze },
	{ t = B.reap1, p = T.arch, e = "linear" },
	{ t = 4.62, p = T.arch },
	{ t = 4.88, p = T.stagger, e = "quadInOut" },
	{ t = 5.20, p = T.guard, e = "quadInOut" },
	{ t = c[1] - 0.01, p = T.guard },
	{ t = c[1], p = T.hit1, e = "linear" },
	{ t = c[2] - 0.01, p = T.stagger, e = "quadOut" },
	{ t = c[2], p = T.hit2, e = "linear" },
	{ t = c[3] - 0.01, p = T.stagger, e = "quadOut" },
	{ t = c[3], p = T.hit3, e = "linear" },
	{ t = c[4] - 0.01, p = T.hit3 },
	{ t = c[4], p = T.arch, e = "linear" },
	{ t = 6.52, p = T.arch },
	{ t = 6.74, p = T.knees, e = "quadIn" },
	{ t = B.spikes - 0.01, p = T.knees },
	{ t = B.spikes + 0.04, p = T.impaled, e = "linear" },
	{ t = B.reapA - 0.01, p = T.impaled },
	{ t = B.reapA, p = T.jolt, e = "linear" },
	{ t = 9.45, p = T.impaled, e = "sineInOut" },
	{ t = B.reapB - 0.01, p = T.impaled },
	{ t = B.reapB, p = T.blast, e = "linear" },
	{ t = B.fall + 0.03, p = T.blast },
	{ t = 10.36, p = T.lying, e = "quadIn" },
	{ t = B.finish, p = T.lying },
}

---------------------------------------------------------------------
-- TRACCE RADICE  (pos = {x, y, z} stage, rot = {beccheggio, imbardata, rollio} gradi)
---------------------------------------------------------------------
local DEEP = -7.2 -- quanto affonda nella pozza

M.AttackerRoot = {
	{ t = 0.00, pos = START, rot = { 0, 0, 0 } },
	{ t = B.sink, pos = START, rot = { 0, 0, 0 } },
	{ t = 2.80, pos = { 0, DEEP, 14 }, rot = { 0, 0, 0 }, e = "quadIn" },
	{ t = 3.61, pos = { BEHIND[1], DEEP, BEHIND[3] }, rot = { 0, 180, 0 }, e = "hold" },
	{ t = 3.94, pos = BEHIND, rot = { 0, 180, 0 }, e = "quartOut" },
	{ t = 4.12, pos = BEHIND, rot = { 0, 180, 0 } },
	{ t = 4.33, pos = { 0.5, 0, -3.8 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = B.reap1, pos = { 0.3, 0, -2.9 }, rot = { 0, 180, 0 }, e = "quadIn" },
	{ t = B.retreat, pos = { 0.3, 0, -2.8 }, rot = { 0, 180, 0 } },
	{ t = 4.88, pos = WATCH, rot = { 0, 205, 0 }, e = "quartOut" },
	{ t = B.walk - 0.01, pos = WATCH, rot = { 0, 205, 0 } },
	{ t = B.walk, pos = { 4.6, 0, 11.0 }, rot = { 0, 18, 0 }, e = "hold" },
	{ t = 8.70, pos = { 2.5, 0, 4.7 }, rot = { 0, 18, 0 } },
	{ t = 8.98, pos = { 2.5, 0, 4.7 }, rot = { 0, 27, 0 }, e = "quadOut" },
	{ t = B.reapA, pos = { 1.0, LIFT + 0.2, 2.2 }, rot = { -8, 27, 0 }, e = "quadIn" },
	{ t = B.land, pos = M.EndAttacker, rot = { 0, 8, 0 }, e = "quadOut" },
	{ t = B.fall + 0.05, pos = M.EndAttacker, rot = { 0, 8, 0 } },
	{ t = B.rest + 0.15, pos = M.EndAttacker, rot = { 0, 0, 0 }, e = "sineInOut" },
	{ t = B.finish, pos = M.EndAttacker, rot = { 0, 0, 0 } },
}

local CX, CZ = CENTER[1], CENTER[3]

M.TargetRoot = {
	{ t = 0.00, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 2.88, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 3.06, pos = { 0, 0, 0 }, rot = { 0, 196, 0 }, e = "quadOut" },
	{ t = 3.20, pos = { 0, 0, 0 }, rot = { 0, 196, 0 } },
	{ t = 3.34, pos = { 0, 0, -0.2 }, rot = { 0, 166, 0 }, e = "quadInOut" },
	{ t = 3.50, pos = { 0, 0, -0.9 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = B.reap1, pos = { 0, 0, -0.9 }, rot = { 0, 180, 0 } },
	{ t = 4.62, pos = { 0.1, 0, 1.1 }, rot = { -14, 180, 0 }, e = "expoOut" },
	{ t = 4.90, pos = { CX, 0, CZ }, rot = { 0, 360, 0 }, e = "quadInOut" },
	{ t = c[1], pos = { CX, 0, CZ }, rot = { 0, 360, 0 } },
	{ t = c[1] + 0.10, pos = { CX, 0, CZ + 0.5 }, rot = { 0, 450, 6 }, e = "expoOut" },
	{ t = c[2], pos = { CX, 0, CZ + 0.5 }, rot = { 0, 450, 0 } },
	{ t = c[2] + 0.10, pos = { CX - 0.5, 0, CZ + 0.3 }, rot = { 0, 540, -8 }, e = "expoOut" },
	{ t = c[3], pos = { CX - 0.5, 0, CZ + 0.3 }, rot = { 0, 540, 0 } },
	{ t = c[3] + 0.10, pos = { CX - 0.3, 0, CZ - 0.3 }, rot = { 0, 630, 6 }, e = "expoOut" },
	{ t = c[4], pos = { CX - 0.3, 0, CZ - 0.3 }, rot = { 0, 630, 0 } },
	{ t = c[4] + 0.10, pos = { CX + 0.2, 0, CZ - 0.1 }, rot = { 0, 720, -6 }, e = "expoOut" },
	{ t = 6.74, pos = { CX, 0, CZ }, rot = { 0, 720, 0 }, e = "quadInOut" },
	{ t = B.spikes, pos = { CX, 0, CZ }, rot = { 0, 720, 0 } },
	{ t = B.spikes + 0.09, pos = { CX, LIFT, CZ }, rot = { 52, 720, 0 }, e = "quartOut" },
	{ t = B.reapA, pos = { CX, LIFT, CZ }, rot = { 52, 720, 0 } },
	{ t = B.reapA + 0.06, pos = { CX, LIFT + 0.15, CZ }, rot = { 58, 708, 8 }, e = "expoOut" },
	{ t = 9.45, pos = { CX, LIFT, CZ }, rot = { 52, 720, 0 }, e = "sineInOut" },
	{ t = B.reapB, pos = { CX, LIFT, CZ }, rot = { 52, 720, 0 } },
	{ t = B.reapB + 0.07, pos = { CX, LIFT + 0.5, CZ + 0.1 }, rot = { 68, 704, 0 }, e = "expoOut" },
	{ t = B.fall + 0.03, pos = { CX, LIFT + 0.5, CZ + 0.1 }, rot = { 68, 704, 0 } },
	{ t = 10.36, pos = { 0, 0, 1.6 }, rot = { 90, 720, 0 }, e = "quadIn" },
	{ t = 10.45, pos = { 0, 0.45, 1.6 }, rot = { 86, 720, 0 }, e = "quadOut" },
	{ t = 10.55, pos = M.EndTarget, rot = { 90, 720, 0 }, e = "quadIn" },
	{ t = B.finish, pos = M.EndTarget, rot = { 90, 720, 0 } },
}

---------------------------------------------------------------------
-- CAMERA  (pos stage; look = punto fisso  oppure  follow = "A"/"T" + lo = offset)
-- Stile: carrellate lente, inquadrature storte e basse, stacchi secchi sui colpi.
---------------------------------------------------------------------
M.Camera = {
	-- 1. la luce se ne va: totale basso, lui piccolo e fuori centro
	{ t = 0.00, pos = { 7.5, 0.9, 25.5 }, look = { -1.6, 3.4, 12 }, fov = 46, roll = -4 },
	{ t = 0.94, pos = { 6.6, 0.8, 24.0 }, look = { -1.6, 3.2, 12 }, fov = 43, roll = -5, e = "sineInOut" },
	-- 2. dall'alto: la pozza si allarga sotto di lui
	{ t = 0.95, pos = { 0.8, 16.5, 16.4 }, look = { 0, 0, 14 }, fov = 50, roll = 12, e = "hold" },
	{ t = 1.28, pos = { 1.2, 15.5, 17.0 }, look = { 0, 0.6, 14 }, fov = 48, roll = 8, e = "sineInOut" },
	-- 2b. di lato, basso: la lama esce dalla pozza
	{ t = 1.30, pos = { -11.5, 1.0, 18.5 }, look = { 0.2, 2.8, 14 }, fov = 42, roll = -5, e = "hold" },
	{ t = 1.80, pos = { -10.6, 1.1, 18.0 }, look = { 0.2, 3.1, 14 }, fov = 39, roll = -4, e = "sineInOut" },
	-- 3. mezzo busto: la lama davanti agli occhi
	{ t = 1.82, pos = { -1.8, 4.6, 2.0 }, look = { 0.2, 4.5, 14 }, fov = 35, roll = 3, e = "hold" },
	{ t = 2.28, pos = { -1.5, 4.6, 2.8 }, look = { 0.2, 4.5, 14 }, fov = 32, roll = 3, e = "sineInOut" },
	-- 4. raso terra: affonda
	{ t = 2.30, pos = { 11.5, 0.6, 18.5 }, look = { 0, 1.9, 14 }, fov = 42, roll = 5, e = "hold" },
	{ t = 2.76, pos = { 11.0, 0.55, 18.0 }, look = { 0, 0.9, 14 }, fov = 39, roll = 6, e = "sineInOut" },
	-- 5. dall'alto, alle spalle del bersaglio: la pozza arriva strisciando
	{ t = 2.78, pos = { 7.5, 9.0, -13.0 }, look = { 0, 1.0, 4.0 }, fov = 46, roll = -4, e = "hold" },
	{ t = 3.58, pos = { 6.8, 8.2, -12.2 }, look = { 0.2, 0.8, -1.6 }, fov = 44, roll = -5, e = "sineInOut" },
	-- 6. davanti al bersaglio: sopra la sua spalla qualcosa sale
	{ t = 3.60, pos = { 12.0, 2.6, 6.5 }, look = { 0.2, 3.3, -2.0 }, fov = 42, roll = 3, e = "hold" },
	{ t = 4.31, pos = { 11.4, 2.7, 5.9 }, look = { 0.2, 3.5, -2.0 }, fov = 38, roll = 4, e = "sineInOut" },
	-- 7. di lato: la prima falciata
	{ t = 4.33, pos = { 13.5, 2.0, -1.6 }, look = { 0, 2.9, -1.4 }, fov = 46, e = "hold" },
	{ t = 4.60, pos = { 13.5, 2.2, -0.8 }, look = { 0, 2.8, -0.4 }, fov = 46, e = "quadOut" },
	{ t = 4.88, pos = { 13.8, 2.6, 0.2 }, look = { 0, 2.6, 0.6 }, fov = 48, e = "sineInOut" },
	-- 8. dall'alto: le quattro pozze, i cloni salgono
	{ t = 4.90, pos = { 0.4, 30.0, 2.2 }, look = { -0.6, 0, -0.9 }, fov = 64, roll = -8, e = "hold" },
	{ t = 5.42, pos = { 0.8, 28.0, 2.4 }, look = { -0.6, 0.5, -0.7 }, fov = 61, roll = -3, e = "sineInOut" },
	-- 9. un colpo, uno stacco (sempre dalle diagonali, fra un clone e l'altro)
	{ t = 5.44, pos = { 10.0, 1.4, -8.5 }, look = { 0, 2.8, 0.8 }, fov = 48, roll = 5, e = "hold" },
	{ t = 5.72, pos = { 9.6, 1.4, -8.1 }, look = { 0, 2.8, 0.8 }, fov = 48, roll = 5 },
	{ t = 5.74, pos = { 8.5, 6.5, 11.5 }, look = { 0, 2.4, 1.4 }, fov = 48, roll = -6, e = "hold" },
	{ t = 6.02, pos = { 8.2, 6.3, 11.1 }, look = { 0, 2.4, 1.4 }, fov = 48, roll = -6 },
	{ t = 6.04, pos = { -10.5, 1.0, 10.5 }, look = { 0, 3.0, 1.4 }, fov = 48, roll = 5, e = "hold" },
	{ t = 6.32, pos = { -10.1, 1.0, 10.2 }, look = { 0, 3.0, 1.4 }, fov = 48, roll = 5 },
	{ t = 6.34, pos = { 12.8, 1.0, -3.4 }, look = { 0, 3.0, 1.2 }, fov = 50, roll = -5, e = "hold" },
	{ t = 6.58, pos = { 12.4, 1.0, -3.2 }, look = { 0, 3.0, 1.2 }, fov = 50, roll = -5 },
	-- 10. lui: la mano si chiude
	{ t = 6.60, pos = { -13.5, 1.6, 6.5 }, follow = "A", lo = { 0.6, 0, 0.6 }, fov = 40, roll = 3, e = "hold" },
	{ t = 6.88, pos = { -13.0, 1.5, 6.0 }, follow = "A", lo = { 0.6, 0.2, 0.6 }, fov = 37, roll = 3, e = "sineInOut" },
	-- 11. le spine: basso e largo
	{ t = 6.90, pos = { 9.5, 0.8, 9.8 }, look = { 0, 4.0, 1.4 }, fov = 54, roll = -6, e = "hold" },
	{ t = 7.48, pos = { 8.8, 0.7, 9.0 }, look = { 0, 4.6, 1.4 }, fov = 50, roll = -7, e = "quartOut" },
	-- 12. buio: le spine in controluce, lui esce camminando verso di noi
	{ t = 7.50, pos = { 4.5, 1.0, -9.0 }, look = { 2.1, 3.6, 4.8 }, fov = 46, roll = 4, e = "hold" },
	{ t = 8.72, pos = { 4.3, 1.2, -8.0 }, look = { 2.0, 3.4, 4.8 }, fov = 42, roll = 5, e = "sineInOut" },
	-- 13. la carica
	{ t = 8.74, pos = { 12.5, 1.5, 0.5 }, follow = "A", lo = { 0, 0.2, 0 }, fov = 44, roll = -4, e = "hold" },
	{ t = 8.97, pos = { 12.1, 1.5, 0.8 }, follow = "A", lo = { 0, 0.2, 0 }, fov = 41, roll = -4, e = "quadIn" },
	-- 14. la riga rossa: di fianco, tutta la corsa
	{ t = 8.99, pos = { 13.4, 3.8, -6.4 }, look = { 0.2, 4.3, 0.4 }, fov = 46, e = "hold" },
	{ t = 9.24, pos = { 13.2, 3.7, -6.3 }, look = { -0.2, 4.1, -0.2 }, fov = 45, e = "quadOut" },
	{ t = 9.78, pos = { 12.6, 3.5, -6.0 }, look = { -0.2, 4.0, -0.4 }, fov = 42, e = "sineInOut" },
	-- 15. lui di fronte in primo piano, alle sue spalle le spine crollano
	{ t = 9.80, pos = { 4.5, 1.6, -13.5 }, look = { -0.95, 3.4, -2.8 }, fov = 46, roll = 4, e = "hold" },
	{ t = 10.60, pos = { 5.0, 1.8, -14.8 }, look = { -0.95, 3.0, -2.8 }, fov = 44, roll = 3, e = "quadOut" },
	-- 16. raso terra: la pozza rientra, torna la luce
	{ t = 10.62, pos = { -13.5, 0.8, 0.5 }, look = { -1.4, 2.6, -2.6 }, fov = 42, roll = -3, e = "hold" },
	{ t = B.release, pos = { -12.8, 1.0, 0.1 }, look = { -1.4, 2.9, -2.6 }, fov = 40, roll = -2, e = "sineInOut" },
	{ t = B.finish, pos = { -12.8, 1.0, 0.1 }, look = { -1.4, 2.9, -2.6 }, fov = 40 },
}

---------------------------------------------------------------------
-- EVENTI  (ordinati per tempo). "impact" = sequenza di impact frames (+ hitstop)
---------------------------------------------------------------------
local ev = {
	{ t = 0.02, name = "drain" },
	{ t = B.pool, name = "pool", key = "a", at = { 0, 14 }, r = 4.6, dur = 0.75 },
	{ t = B.grab, name = "grab" },
	{ t = 1.32, name = "swordRise" },
	{ t = B.veil + 0.06, name = "eyes" },
	{ t = B.sink, name = "sinkStart" },
	{ t = 2.56, name = "fadeA", to = 0, dur = 0.2 },
	{ t = B.slide, name = "poolMove", key = "a", to = { BEHIND[1], BEHIND[3] }, dur = B.arrive - B.slide, r = 1.3, stretch = 3.2 },
	{ t = B.arrive, name = "poolTo", key = "a", r = 2.7, dur = 0.14 },
	{ t = B.emerge, name = "emerge" },
	{ t = B.emerge, name = "fadeA", to = 1, dur = 0.14 },
	{ t = B.eyes, name = "eyesCut", impact = "eyes" },
	{ t = 4.30, name = "snap", slot = "wind", at = { 0.5, -3.8 }, yaw = 180 },
	{ t = B.reap1, name = "reapOne", impact = "reap1", hit = 0.12 },
	{ t = 4.46, name = "snap", slot = "cut", at = { 0.3, -2.85 }, yaw = 180 },
	{ t = B.retreat, name = "poolMove", key = "a", to = { WATCH[1], WATCH[3] }, dur = 0.3, r = 1.2, stretch = 2.4 },
	{ t = 4.62, name = "ghost", who = "A", color = "Dark", dur = 0.4 },
	{ t = 4.74, name = "ghost", who = "A", color = "Dark", dur = 0.4 },
	{ t = 4.88, name = "poolTo", key = "a", r = 2.4, dur = 0.2 },
	{ t = B.clones, name = "clonesRise" },
}
for i = 1, 4 do
	table.insert(ev, { t = c[i], name = "cloneHit", index = i, impact = "c" .. i, hit = 0.08 })
end
local ev2 = {
	{ t = 6.80, name = "commandLow" },
	{ t = B.spikes, name = "spikesUp", impact = "spikes", hit = 0.16 },
	{ t = B.dark, name = "darkness" },
	{ t = 7.56, name = "fadeA", to = 0, dur = 0.22 },
	{ t = 7.60, name = "poolTo", key = "a", r = 0, dur = 0.3 },
	{ t = 7.58, name = "pool", key = "w", at = { 4.6, 11.0 }, r = 2.6, dur = 0.3 },
	{ t = B.walk + 0.02, name = "fadeA", to = 1, dur = 0.5 },
	{ t = B.walk + 0.12, name = "eyesWalk" },
	{ t = 8.30, name = "poolTo", key = "w", r = 0, dur = 0.5 },
	{ t = 8.80, name = "glint", color = "Edge", size = 5, pitch = 0.8 },
	{ t = 8.99, name = "ghost", who = "A", color = "Hot", dur = 0.5 },
	{ t = 9.02, name = "ghost", who = "A", color = "Hot", dur = 0.5 },
	{ t = B.reapA, name = "reapLine", impact = "reapA", hit = 0.20 },
	{ t = 9.10, name = "ghost", who = "A", color = "Hot", dur = 0.5 },
	{ t = 9.16, name = "ghost", who = "A", color = "Dark", dur = 0.5 },
	{ t = B.land, name = "landPool" },
	{ t = B.reapB, name = "reapBurst", impact = "reapB", hit = 0.20 },
	{ t = B.fall, name = "spikesCrumble" },
	{ t = 10.36, name = "bodyDrop" },
	{ t = 10.50, name = "gradeReset", dur = 1.3 },
	{ t = 10.66, name = "poolTo", key = "end", r = 0, dur = 0.7 },
	{ t = B.dissolve, name = "swordDissolve" },
	{ t = B.release, name = "cameraRelease" },
}
for i = 1, #ev2 do
	table.insert(ev, ev2[i])
end
M.Events = ev

---------------------------------------------------------------------
-- IMPACT FRAMES - disegnati a mano, un frame alla volta (vedi ImpactFrames per i campi).
--
-- Stile di questa mossa: NERO. Il mondo e le figure sono quasi sempre neri, con il solo
-- contorno cremisi; i tratti sono rossi e sottili, il bianco compare una volta sola per
-- sequenza. Al posto dei frame bianchi ci sono frame "rosso pieno" (bg = "white" tinto
-- di cremisi). La tavola di carta e china e' l'unico frame chiaro di ogni sequenza lunga.
---------------------------------------------------------------------
local Seq = {}

-- 0) Gli occhi nel buio (non e' un colpo: e' la pausa prima della falciata)
Seq.eyes = {
	focus = "C", boil = 1.1,
	{
		n = 2, bg = "black", fig = "black", out = "black",
		streaks = { { -0.15, 0, -10, 0.2, 0.006, "edge" }, { 0.15, 0, 10, 0.2, 0.006, "edge" } },
		cam = { dx = 0, dy = 0, zoom = 1.06, roll = 0 },
	},
	{
		n = 5, bg = "black", fig = "black", out = "black",
		rects = { { 0, -0.36, 4, 0.5, 2, "hot", 0.5 }, { 0, 0.36, 4, 0.5, 2, "hot", 0.5 } },
		streaks = { { -0.15, 0, -10, 0.26, 0.034, "edge" }, { 0.15, 0, 10, 0.26, 0.034, "edge" } },
		blobs = { { -0.14, 0, 0.007, "white" }, { 0.14, 0, 0.007, "white" } },
		lines = { angle = 0, n = 14, seed = 3, w = 0.004, col = "hot", gap = 0.1, len = 1.2 },
		cam = { dx = 0, dy = 0, zoom = 1.12, roll = 1 },
	},
	{
		n = 2, bg = "black", fig = "black", out = "edge",
		streaks = { { -0.15, 0, -10, 0.3, 0.012, "edge" }, { 0.15, 0, 10, 0.3, 0.012, "edge" } },
		cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 },
	},
}

-- 1) Prima falciata, alle spalle: orizzontale, da destra a sinistra
Seq.reap1 = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "black", out = "edge",
		streaks = { { 0, -0.02, 6, 3.6, 0.008, "edge" } },
		cam = { dx = 0, dy = 0, zoom = 1.12, roll = 2 },
	},
	{
		n = 2, bg = "black", fig = "black", out = "white",
		ink = { { 0.02, -0.02, 6, 3.4, 0.13, "red", 31 } },
		cam = { dx = -0.5, dy = 0.05, zoom = 1.2, roll = 4 },
	},
	{
		-- l'unico frame chiaro: carta, china, e uno schizzo rosso
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		lines = { angle = 6, n = 30, seed = 4, w = 0.007, col = "ink", gap = 0.16, len = 1.7 },
		ink = { { -0.04, -0.02, 6, 3.2, 0.06, "ink", 33 } },
		hatch = { { 0.58, 0.3, 0.5, 0.26, -34, 12, 2, "ink", 0.005 }, { -0.6, -0.3, 0.42, 0.2, -34, 9, 5, "ink", 0.005 } },
		splat = { { 0.12, -0.03, 0.035, "red", 6 } },
		cam = { dx = 0.35, dy = -0.05, zoom = 1.22, roll = -3 },
	},
	{
		n = 1, bg = "white", tint = "edge", fig = "black",
		streaks = { { 0, -0.02, 6, 3.6, 0.03, "black" } },
		cam = { dx = 0.4, dy = 0.1, zoom = 1.2, roll = -4 },
	},
	{
		n = 3, bg = "black", fig = "black", out = "edge", boil = 1.2,
		rects = { { 0, -0.52, 4, 0.5, 3, "hot", 1 }, { 0, 0.52, 4, 0.5, 3, "hot", 1 } },
		streaks = { { 0, -0.05, 6, 3.6, 0.01, "edge" }, { 0, 0.0, 5, 3.0, 0.006, "edge" }, { 0, 0.05, 7, 2.6, 0.006, "edge" } },
		splat = { { 0.2, 0.02, 0.03, "red", 9 }, { -0.14, -0.06, 0.018, "red", 12 } },
		cam = { dx = -0.2, dy = 0, zoom = 1.12, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "dark", 0.55 }, cam = { dx = 0.1, dy = 0, zoom = 1.05, roll = -1 } },
	{ n = 2, bg = "tone", flash = { "edge", 0.14 } },
}

-- 2) I quattro cloni: quattro colpi corti, quattro disegni diversi
Seq.c1 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "black", out = "edge", ink = { { 0, 0, 68, 3.0, 0.1, "red", 41 } }, cam = { dx = 0.2, dy = 0.4, zoom = 1.14, roll = 6 } },
	{ n = 2, bg = "white", tint = "edge", fig = "black", streaks = { { 0, 0, 68, 3.4, 0.02, "black" } }, lines = { angle = 68, n = 18, seed = 41, w = 0.008, col = "black", gap = 0.2 }, cam = { dx = -0.15, dy = -0.3, zoom = 1.1, roll = -3 } },
	{ n = 2, bg = "black", fig = "black", out = "edge", streaks = { { 0, 0, 68, 3.4, 0.008, "edge" } }, cam = { dx = 0.05, dy = 0.1, zoom = 1.05, roll = 1 } },
}

Seq.c2 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "edge", out = "white", streaks = { { 0, 0, -18, 3.4, 0.05, "white" } }, cam = { dx = -0.4, dy = 0.1, zoom = 1.14, roll = -5 } },
	{ n = 2, bg = "black", fig = "black", out = "edge", rects = { { 0, 0, 4, 0.2, -18, "edge", 1 } }, streaks = { { 0, 0, -18, 3.6, 0.03, "black" } }, splat = { { 0.16, 0.06, 0.03, "red", 42 } }, cam = { dx = 0.25, dy = -0.05, zoom = 1.1, roll = 3 } },
	{ n = 2, bg = "black", fig = "black", out = "hot", streaks = { { 0, 0, -18, 3.6, 0.006, "edge" } }, cam = { dx = -0.05, dy = 0, zoom = 1.04, roll = -1 } },
}

Seq.c3 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "black", out = "edge", ink = { { 0, 0, -62, 3.0, 0.1, "red", 43 } }, cam = { dx = -0.2, dy = -0.4, zoom = 1.14, roll = -6 } },
	{ n = 2, bg = "black", fig = "black", out = "white", cracks = { n = 6, seed = 43, len = 0.55, w = 0.012, col = "edge", r0 = 0.04 }, streaks = { { 0, 0, -62, 3.4, 0.014, "edge" } }, cam = { dx = 0.2, dy = 0.3, zoom = 1.1, roll = 4 } },
	{ n = 2, bg = "white", tint = "hot", fig = "black", streaks = { { 0, 0, -62, 3.4, 0.01, "black" } }, cam = { dx = -0.05, dy = -0.1, zoom = 1.05, roll = -1 } },
}

Seq.c4 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "edge", out = "white", streaks = { { 0, 0, 14, 3.4, 0.05, "white" } }, cam = { dx = 0.4, dy = 0.1, zoom = 1.16, roll = 5 } },
	{
		-- i quattro tagli insieme, a china: l'unico frame chiaro della raffica
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		ink = { { 0, 0, 68, 3.2, 0.03, "ink", 1 }, { 0, 0, -18, 3.2, 0.03, "ink", 2 }, { 0, 0, -62, 3.2, 0.03, "ink", 3 }, { 0, 0, 14, 3.4, 0.05, "red", 4 } },
		splat = { { -0.14, 0.04, 0.03, "red", 44 } },
		cam = { dx = -0.25, dy = -0.05, zoom = 1.12, roll = -3 },
	},
	{ n = 2, bg = "black", fig = "black", out = "edge", rings = { { 0, 0, 0.24, 0.01, "edge", 200, 340 }, { 0, 0, 0.3, 0.005, "hot", 20, 160 } }, splat = { { 0.1, 0.05, 0.03, "red", 45 } }, cam = { dx = 0.1, dy = 0, zoom = 1.06, roll = 1 } },
	{ n = 2, bg = "tone", flash = { "dark", 0.5 } },
}

-- 3) Le spine: tutto sale dal basso
Seq.spikes = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "black", out = "edge",
		streaks = { { -0.2, 0.2, 86, 1.6, 0.01, "edge" }, { -0.07, 0.1, 92, 2.2, 0.01, "edge" }, { 0.05, 0.15, 88, 1.9, 0.01, "edge" }, { 0.18, 0.2, 95, 1.5, 0.01, "edge" } },
		cam = { dx = 0, dy = -0.3, zoom = 1.14, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		ink = { { -0.12, 0.05, 84, 2.6, 0.1, "red", 51 }, { 0.02, 0, 91, 3.2, 0.13, "red", 52 }, { 0.15, 0.08, 97, 2.4, 0.09, "red", 53 } },
		cam = { dx = 0.1, dy = 0.7, zoom = 1.24, roll = 4 },
	},
	{
		-- tavola: le spine a china che lo trapassano, il terreno crepato
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		lines = { angle = 90, n = 30, seed = 54, w = 0.008, col = "ink", gap = 0.2, len = 1.4 },
		ink = { { -0.16, 0.12, 80, 2.0, 0.06, "ink", 55 }, { 0.0, 0.05, 90, 2.6, 0.08, "ink", 56 }, { 0.14, 0.1, 99, 2.1, 0.06, "ink", 57 }, { -0.32, 0.3, 72, 1.2, 0.04, "ink", 58 }, { 0.3, 0.3, 108, 1.2, 0.04, "ink", 59 } },
		hatch = { { -0.55, 0.36, 0.5, 0.2, 14, 10, 5, "ink", 0.005 }, { 0.55, 0.36, 0.5, 0.2, -14, 10, 7, "ink", 0.005 } },
		splat = { { 0.03, -0.04, 0.04, "red", 5 }, { -0.1, 0.1, 0.02, "red", 8 } },
		cam = { dx = -0.3, dy = 0.9, zoom = 1.2, roll = -5 },
	},
	{
		n = 1, bg = "white", tint = "edge", fig = "black",
		rays = { n = 14, seed = 51, r0 = 0.3, r1 = 1.8, w = 0.03, col = "black" },
		cam = { dx = 0.2, dy = 0.6, zoom = 1.2, roll = 4 },
	},
	{
		n = 3, bg = "black", fig = "black", out = "edge", boil = 1.3,
		splat = { { 0, -0.03, 0.07, "red", 52 }, { 0.2, 0.1, 0.025, "red", 3 } },
		dots = { { 0.5, 0.28, 0.6, 0.36, 0, 0.05, 0.015, "hot" }, { -0.5, -0.28, 0.6, 0.36, 180, 0.05, 0.015, "hot" } },
		streaks = { { 0.0, 0.1, 90, 3.0, 0.008, "edge" } },
		cam = { dx = -0.15, dy = 0.3, zoom = 1.14, roll = -2 },
	},
	{
		n = 3, bg = "black", fig = "black", out = "edge",
		rects = { { -0.95, 0, 0.7, 3, 4, "hot", 1 }, { 0.95, 0, 0.7, 3, 4, "hot", 1 } },
		streaks = { { -0.1, 0.1, 88, 3.0, 0.006, "edge" }, { 0.1, 0.1, 93, 3.0, 0.006, "edge" } },
		cam = { dx = 0.1, dy = 0.2, zoom = 1.08, roll = 1 },
	},
	{ n = 2, bg = "tone", flash = { "dark", 0.55 }, cam = { dx = 0, dy = 0.1, zoom = 1.04, roll = 0 } },
	{ n = 2, bg = "tone", flash = { "edge", 0.12 } },
}

-- 4) La falciata, primo tempo: nel buio completo una riga rossa attraversa lo schermo
Seq.reapA = {
	focus = "T",
	{
		n = 3, bg = "black", fig = "black", out = "black", boil = 0.4,
		streaks = { { 0.5, 0, 0, 1.0, 0.005, "edge" } },
		cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "black", out = "black",
		streaks = { { 0, 0, 0, 4.6, 0.009, "edge" } },
		cam = { dx = 0.2, dy = 0, zoom = 1.08, roll = 0 },
	},
	{
		n = 3, bg = "black", fig = "black", out = "edge",
		ink = { { 0, 0, 0, 4.4, 0.15, "red", 61 } },
		blobs = { { 0.05, -0.01, 0.012, "white" }, { -0.22, 0.02, 0.006, "white" } },
		cam = { dx = -0.5, dy = 0, zoom = 1.18, roll = -2 },
	},
	{
		-- tavola: l'unico frame chiaro
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		lines = { angle = 0, n = 38, seed = 62, w = 0.007, col = "ink", gap = 0.12, len = 1.8 },
		ink = { { 0, 0, 0, 4.2, 0.07, "ink", 63 }, { 0.1, 0.012, 0, 3.0, 0.02, "red", 64 } },
		hatch = { { -0.62, -0.32, 0.5, 0.24, 30, 12, 3, "ink", 0.005 }, { 0.62, 0.32, 0.5, 0.24, 30, 12, 6, "ink", 0.005 } },
		cam = { dx = 0.4, dy = 0.03, zoom = 1.24, roll = 3 },
	},
	{
		n = 1, bg = "black", fig = "edge", out = "white",
		streaks = { { 0, 0, 0, 4.6, 0.03, "white" } },
		cam = { dx = -0.3, dy = 0, zoom = 1.2, roll = -2 },
	},
	{
		-- silenzio: tutto nero, resta la riga e una goccia
		n = 6, bg = "black", fig = "black", out = "black", boil = 0.5,
		streaks = { { 0, 0, 0, 4.6, 0.012, "edge" } },
		splat = { { 0.04, 0.05, 0.014, "red", 65 } },
		cam = { dx = 0, dy = 0, zoom = 1.1, roll = 0 },
	},
	{
		n = 3, bg = "tone", flash = { "dark", 0.7 },
		streaks = { { 0, 0, 0, 4.6, 0.007, "edge" } },
		cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 },
	},
}

-- 5) Secondo tempo: lo strappo. La riga si apre, il kanji, il buio si richiude
Seq.reapB = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "black", out = "edge",
		streaks = { { 0, 0, 0, 4.6, 0.014, "edge" } },
		cam = { dx = 0, dy = 0, zoom = 1.06, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		ink = { { 0, -0.035, 4, 4.2, 0.1, "red", 71 }, { 0, 0.035, -4, 4.2, 0.1, "red", 72 } },
		cam = { dx = 0.3, dy = -0.1, zoom = 1.14, roll = 3 },
	},
	{
		n = 1, bg = "white", fig = "black",
		rays = { n = 22, seed = 73, r0 = 0.24, r1 = 1.9, w = 0.03, col = "black" },
		cam = { dx = -0.4, dy = 0.2, zoom = 1.22, roll = -4 },
	},
	{
		-- tavola a china: crepe, schizzi, tratteggio
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.6,
		cracks = { n = 9, seed = 74, len = 0.75, w = 0.016, col = "ink", r0 = 0.08 },
		ink = { { 0, 0, 4, 4.0, 0.05, "ink", 75 }, { 0, 0, -4, 4.0, 0.03, "ink", 76 } },
		splat = { { 0, 0, 0.1, "red", 77 }, { 0.3, -0.16, 0.035, "red", 4 }, { -0.26, 0.2, 0.04, "red", 9 } },
		hatch = { { -0.6, 0.32, 0.5, 0.24, -30, 12, 3, "ink", 0.005 }, { 0.6, -0.32, 0.5, 0.24, -30, 12, 8, "ink", 0.005 } },
		cam = { dx = 0.3, dy = -0.2, zoom = 1.26, roll = 5 },
	},
	{
		-- il kanji: cremisi sul nero, tenuto 6 tick con il tratto che trema
		n = 6, bg = "black", fig = "black", out = "edge", boil = 1.4,
		rects = { { 0.4, -0.04, 0.62, 3, -6, "hot", 0.55 } },
		ink = { { 0.4, 0.3, -6, 0.8, 0.03, "red", 78 } },
		rings = { { 0, 0, 0.26, 0.008, "edge", 110, 250 } },
		streaks = { { 0, 0, 0, 4.6, 0.006, "white" } },
		glyph = { "影", 0.4, 0.1, 0.56, -6, "edge" },
		cam = { dx = -0.2, dy = 0.1, zoom = 1.2, roll = -3 },
	},
	{
		n = 1, bg = "black", fig = "edge", out = "white",
		glyph = { "影", 0.39, 0.105, 0.6, -6, "white" },
		cam = { dx = 0.4, dy = -0.2, zoom = 1.26, roll = 5 },
	},
	{
		n = 3, bg = "white", tint = "edge", fig = "black", boil = 1.4,
		rays = { n = 26, seed = 79, r0 = 0.3, r1 = 2.0, w = 0.045, col = "black" },
		splat = { { 0, 0, 0.16, "black", 80 }, { 0.34, -0.2, 0.04, "black", 5 }, { -0.3, 0.22, 0.05, "black", 8 } },
		cam = { dx = -0.5, dy = 0.3, zoom = 1.32, roll = -6 },
	},
	{
		n = 3, bg = "black", fig = "black", out = "edge",
		rays = { n = 40, seed = 81, r0 = 0.3, r1 = 2.0, w = 0.012, col = "hot" },
		dots = { { 0.55, 0.3, 0.7, 0.4, 0, 0.05, 0.016, "edge" }, { -0.55, -0.3, 0.7, 0.4, 180, 0.05, 0.016, "edge" } },
		splat = { { 0.05, 0.02, 0.06, "red", 82 } },
		cam = { dx = 0.3, dy = -0.2, zoom = 1.22, roll = 4 },
	},
	{
		-- il buio si richiude: due lastre di sangue scuro stringono l'inquadratura
		n = 3, bg = "black", fig = "black", out = "edge",
		rects = { { 0, -0.5, 4, 0.6, -3, "hot", 1 }, { 0, 0.5, 4, 0.6, -3, "hot", 1 } },
		streaks = { { 0, 0, -3, 4.6, 0.008, "edge" } },
		cam = { dx = -0.15, dy = 0.1, zoom = 1.14, roll = -2 },
	},
	{ n = 2, bg = "black", fig = "black", out = "black", streaks = { { 0, 0, -3, 4.6, 0.004, "edge" } }, cam = { dx = 0.05, dy = 0, zoom = 1.08, roll = 1 } },
	{ n = 2, bg = "tone", flash = { "dark", 0.7 }, cam = { dx = 0, dy = 0, zoom = 1.05, roll = 0 } },
	{ n = 2, bg = "tone", flash = { "edge", 0.2 } },
	{ n = 3, bg = "tone", flash = { "dark", 0.3 } },
}

M.Impact = Seq

return Kit.finalize(M)
