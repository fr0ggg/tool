--[[
	MOSSA: "Fenditura del Vuoto"
	La spada taglia lo SPAZIO: ogni fendente lascia uno squarcio nero sospeso in aria.
	Chi attacca non corre mai: entra in uno squarcio e esce da un altro.
	Tutto in bianco e nero, con un solo colore (il blu oltremare del filo della lama).

	Dati puri: pose, spostamenti, camera, eventi, impact frames.
	Le convenzioni (stage, pose, tempi) sono spiegate in MoveKit.
]]

local Kit = require(script.Parent.Parent.MoveKit)
local A = Kit.poses("A")
local T = Kit.poses("T")
local mix = Kit.mix

local M = {}

M.Id = "Vuoto"
M.Name = "Fenditura del Vuoto"
M.Button = "VUOTO"

---------------------------------------------------------------------
-- COLORI: bianco, nero e un solo accento
---------------------------------------------------------------------
M.Palette = {
	Core = Color3.fromRGB(255, 255, 255),
	Edge = Color3.fromRGB(50, 70, 255), -- l'unico colore della mossa
	Hot = Color3.fromRGB(255, 255, 255),
	Dark = Color3.fromRGB(0, 0, 0),
	Gold = Color3.fromRGB(198, 198, 204),
	Steel = Color3.fromRGB(8, 8, 10),
}

-- lama di vetro nero
M.Sword = {
	style = "crystal",
	bladeColor = "Dark", bladeTransparency = 0.08, bladeLength = 4.6, bladeWidth = 0.56, bladeThick = 0.12,
	tipLength = 1.3, guard = "bar", guardSize = 1.1, handleLength = 1.6, gem = false, trailLife = 0.16,
}

---------------------------------------------------------------------
-- BATTUTE
---------------------------------------------------------------------
local B = {
	drain = 0.05, -- il colore se ne va
	draw = 0.55, -- due dita tracciano una riga in aria
	rift0 = 0.95, -- la riga si apre
	reach = 1.25, -- la mano entra nello squarcio
	pull = 1.42, -- la spada esce
	ready = 1.85,
	cut1 = 2.35, -- taglio a distanza (diagonale)
	cut2 = 3.00, -- taglio a distanza (orizzontale)
	door1 = 3.24, -- una porta davanti a se'
	gone1 = 3.84,
	out2 = 3.92, -- esce alle spalle del bersaglio
	back = 4.32, -- affondo da dietro
	gone2 = 4.82,
	out3 = 4.90, -- cade da una botola in cielo
	above = 5.16, -- fendente in caduta
	gone3 = 5.84,
	home = 5.92, -- torna da dove era partito
	pull2 = 6.30, -- gli squarci tirano
	drag = 6.55,
	merge = 6.95, -- si fondono in un buco nero
	hole = 7.45,
	lineStart = 7.95, -- UNA riga orizzontale, lenta
	lineEnd = 8.75,
	split = 9.15, -- il mondo si divide lungo la riga
	rest = 9.70,
	stow = 10.20, -- la lama torna nel vuoto
	zip = 10.85,
	release = 11.05,
	finish = 11.50,
}
M.Beats = B
M.Duration = B.finish

M.StartZ = 14
local START = { 0, 0, 14 }
local HOME = { 0, 0, 13.8 }
local HOLE = { 0, 6.8, -5.5 } -- centro del buco nero
M.HolePoint = HOLE
M.HoleRadius = 4.6
M.LineY = 4.8 -- altezza della riga finale
M.EndAttacker = HOME
M.EndTarget = { 0.2, 0, 0.6 }

---------------------------------------------------------------------
-- SQUARCI  (pos nello stage; up = asse lungo; normal = verso cui guarda la lastra)
-- bill = true: lo squarcio ruota attorno al suo asse per farsi vedere dalla camera
---------------------------------------------------------------------
M.Rifts = {
	r0 = { pos = { 1.0, 4.0, 12.1 }, up = { 0, 1, 0 }, normal = { 0, 0, 1 }, len = 3.4, wid = 0.9 },
	a1 = { pos = { 0.1, 3.7, 11.6 }, up = { 0.57, 0.82, 0 }, normal = { 0, 0, 1 }, len = 5.2, wid = 0.6 },
	t1 = { pos = { 0, 3.1, 0.1 }, up = { 0.57, 0.82, 0 }, normal = { 0, 0, 1 }, len = 5.8, wid = 0.55, bill = true },
	a2 = { pos = { 0, 4.1, 11.7 }, up = { 1, 0, 0 }, normal = { 0, 0, 1 }, len = 5.0, wid = 0.5 },
	t2 = { pos = { -0.5, 3.7, -0.6 }, up = { 1, 0, 0 }, normal = { 0, 0, 1 }, len = 5.4, wid = 0.5, bill = true },
	d1 = { pos = { 0, 3.3, 11.6 }, up = { 0, 1, 0 }, normal = { 0, 0, 1 }, len = 6.6, wid = 2.4, door = true },
	d2 = { pos = { 0, 3.3, -5.0 }, up = { 0, 1, 0 }, normal = { 0, 0, 1 }, len = 6.6, wid = 2.4, door = true },
	d3 = { pos = { -2.7, 9.3, 0.8 }, up = { 0, 0, 1 }, normal = { 0.42, -0.91, 0 }, len = 4.0, wid = 2.6, door = true },
	-- una buca nel pavimento
	d4 = { pos = { 3.7, 0.12, 1.9 }, up = { 1, 0, 0 }, normal = { 0, 1, 0 }, len = 4.8, wid = 2.8, door = true },
	d5 = { pos = { 0, 3.3, 15.5 }, up = { 0, 1, 0 }, normal = { 0, 0, 1 }, len = 6.6, wid = 2.4, door = true },
	-- lasciati dall'affondo e dal fendente in caduta
	p1 = { pos = { 0.3, 3.5, -0.3 }, up = { 0, 1, 0 }, normal = { 0, 0, 1 }, len = 2.6, wid = 0.35, bill = true },
	f1 = { pos = { -0.5, 3.4, 0.8 }, up = { 0.1, 1, 0 }, normal = { 0, 0, 1 }, len = 6.4, wid = 0.5, bill = true },
	s1 = { pos = { 3.5, 3.8, 13.8 }, up = { 0, 1, 0 }, normal = { 1, 0, 0 }, len = 3.8, wid = 2.4 },
}
-- quelli che restano attorno al bersaglio e alla fine si fondono
M.MergeRifts = { "t1", "t2", "d2", "d3", "d4", "f1" }

-- quanto si vede chi attacca (0 = e' dentro uno squarcio) e la spada, nel tempo della coreografia
M.FadeKeys = {
	{ 0, 1 }, { 3.66, 1 }, { 3.82, 0 }, { B.out2, 0 }, { 4.06, 1 },
	{ 4.66, 1 }, { 4.80, 0 }, { B.out3, 0 }, { 4.98, 1 },
	{ 5.70, 1 }, { 5.83, 0 }, { B.home, 0 }, { 6.06, 1 },
}
M.SwordKeys = { { 0, 0 }, { B.pull - 0.02, 0 }, { 1.62, 1 }, { 10.42, 1 }, { 10.60, 0 } }

---------------------------------------------------------------------
-- POSE
---------------------------------------------------------------------
-- due dita in alto: sta per tracciare la riga
A.fingerUp = {
	W = { 4, 6, 0 }, N = { 10, -6, 0 },
	RS = { 128, 14, 0 }, RE = { 8, 0, 0 }, G = { -30, 0, 0 },
	LS = { -6, 0, -8 }, LE = { 14, 0, 0 },
	RH = { 4, 0, 5 }, RK = { -4, 0, 0 }, LH = { -4, 0, -5 }, LK = { -4, 0, 0 },
	Off = { 0, 0.06, 0 },
}

-- ... e la mano scende dritta
A.fingerDown = {
	W = { -4, 6, 0 }, N = { -6, -6, 0 },
	RS = { 62, 14, 0 }, RE = { 6, 0, 0 }, G = { -30, 0, 0 },
	LS = { -6, 0, -8 }, LE = { 14, 0, 0 },
	RH = { 4, 0, 5 }, RK = { -4, 0, 0 }, LH = { -4, 0, -5 }, LK = { -4, 0, 0 },
	Off = { 0, 0.06, 0 },
}

-- il braccio entra nello squarcio
A.reachIn = {
	Ro = { -4, 0, 0 }, W = { -8, 20, 0 }, N = { 6, -14, 0 },
	RS = { 94, 4, 0 }, RE = { 2, 0, 0 }, G = { -32, 99, -141 },
	LS = { -24, 0, -14 }, LE = { 22, 0, 0 },
	RH = { 26, 0, 5 }, RK = { -22, 0, 0 }, LH = { -16, 0, -5 }, LK = { -8, 0, 0 },
	Off = { 0, 0.05, 0 },
}

-- tira fuori la spada: gomito indietro, lama in avanti
A.pullOut = {
	W = { 4, -24, 0 }, N = { -2, 18, 0 },
	RS = { 34, -24, 22 }, RE = { 96, 0, 0 }, G = { -32, 99, -141 },
	LS = { 40, 0, -12 }, LE = { 30, 0, 0 },
	RH = { -10, 0, 6 }, RK = { -8, 0, 0 }, LH = { 14, 0, -6 }, LK = { -14, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- pronto: spada abbandonata lungo il fianco
A.easy = {
	W = { 2, -6, 0 }, N = { -4, 4, 0 },
	RS = { 6, 0, 12 }, RE = { 10, 0, 0 }, G = { -35, -1, -12 },
	LS = { 0, 0, -8 }, LE = { 12, 0, 0 },
	RH = { 2, 0, 6 }, RK = { -4, 0, 0 }, LH = { -4, 0, -6 }, LK = { -4, 0, 0 },
	Off = { 0, 0.07, 0 },
}

-- taglio a distanza 1: caricamento sopra la spalla destra, senza fretta
A.farWind1 = {
	W = { 6, -20, 0 }, N = { -4, 16, 0 },
	RS = { 150, 0, 34 }, RE = { 58, 0, 0 }, G = { -73, -152, 57 },
	LS = { 4, 0, -10 }, LE = { 16, 0, 0 },
	RH = { 2, 0, 7 }, RK = { -6, 0, 0 }, LH = { -6, 0, -7 }, LK = { -6, 0, 0 },
	Off = { 0, 0.1, 0 },
}

-- ... e chiusura in basso a sinistra
A.farCut1 = {
	W = { -8, 30, 0 }, N = { 6, -24, 0 },
	RS = { 42, 58, 0 }, RE = { 10, 0, 0 }, G = { -43, -64, 66 },
	LS = { -14, 0, -16 }, LE = { 18, 0, 0 },
	RH = { 12, 0, 7 }, RK = { -14, 0, 0 }, LH = { -8, 0, -7 }, LK = { -8, 0, 0 },
	Off = { 0, 0.1, 0 },
}

-- taglio a distanza 2: braccio raccolto a sinistra
A.farWind2 = {
	W = { 0, 34, 0 }, N = { 0, -28, 0 },
	RS = { 84, 70, 0 }, RE = { 46, 0, 0 }, G = { -55, 150, -52 },
	LS = { -10, 0, -12 }, LE = { 16, 0, 0 },
	RH = { 8, 0, 7 }, RK = { -10, 0, 0 }, LH = { -6, 0, -7 }, LK = { -6, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- ... rovescio disteso a destra
A.farCut2 = {
	W = { 2, -32, 0 }, N = { -2, 26, 0 },
	RS = { 84, -30, 10 }, RE = { 6, 0, 0 }, G = { -87, 68, 23 },
	LS = { -18, 0, -20 }, LE = { 20, 0, 0 },
	RH = { 6, 0, 8 }, RK = { -8, 0, 0 }, LH = { -8, 0, -8 }, LK = { -10, 0, 0 },
	Off = { 0, 0.11, 0 },
}

-- a meta' del rovescio: lama dritta davanti (cosi' la spazzata passa da li')
A.farMid2 = {
	W = { 0, 0, 0 }, N = { 0, 0, 0 },
	RS = { 88, 30, 0 }, RE = { 30, 0, 0 }, G = { -52, -126, -136 },
	LS = { -14, 0, -16 }, LE = { 18, 0, 0 },
	RH = { 6, 0, 8 }, RK = { -8, 0, 0 }, LH = { -8, 0, -8 }, LK = { -10, 0, 0 },
	Off = { 0, 0.11, 0 },
}

-- la lama si alza un attimo prima del colpetto che apre la porta
A.doorWind = {
	W = { 4, 4, 0 }, N = { -4, -4, 0 },
	RS = { 112, 6, 4 }, RE = { 30, 0, 0 }, G = { -83, -154, 160 },
	LS = { -8, 0, -10 }, LE = { 14, 0, 0 },
	RH = { 4, 0, 6 }, RK = { -6, 0, 0 }, LH = { -4, 0, -6 }, LK = { -4, 0, 0 },
	Off = { 0, 0.07, 0 },
}

-- colpetto verticale che apre una porta
A.doorCut = {
	W = { -6, 8, 0 }, N = { 4, -6, 0 },
	RS = { 58, 6, 4 }, RE = { 14, 0, 0 }, G = { -81, -85, 79 },
	LS = { -8, 0, -10 }, LE = { 14, 0, 0 },
	RH = { 6, 0, 6 }, RK = { -8, 0, 0 }, LH = { -6, 0, -6 }, LK = { -6, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- camminata: due pose che si alternano, spada bassa che segue
A.walkA = {
	W = { -3, 8, 0 }, N = { 2, -6, 0 },
	RS = { -12, 0, 10 }, RE = { 14, 0, 0 }, G = { -19, -20, -10 },
	LS = { 16, 0, -8 }, LE = { 18, 0, 0 },
	RH = { 28, 0, 4 }, RK = { -14, 0, 0 }, LH = { -22, 0, -4 }, LK = { -26, 0, 0 },
	Off = { 0, -0.01, 0 },
}

A.walkB = {
	W = { -3, -8, 0 }, N = { 2, 6, 0 },
	RS = { 10, 0, 10 }, RE = { 16, 0, 0 }, G = { -40, 0, -10 },
	LS = { -14, 0, -8 }, LE = { 14, 0, 0 },
	RH = { -22, 0, 4 }, RK = { -26, 0, 0 }, LH = { 28, 0, -4 }, LK = { -14, 0, 0 },
	Off = { 0, -0.01, 0 },
}

-- affondo: caricamento (pugno al fianco, lama puntata)
A.thrustWind = {
	Ro = { -6, 0, 0 }, W = { -4, -30, 0 }, N = { 6, 24, 0 },
	RS = { -24, -10, 18 }, RE = { 98, 0, 0 }, G = { -45, 41, -54 },
	LS = { 70, 0, -8 }, LE = { 20, 0, 0 },
	RH = { -14, 0, 6 }, RK = { -22, 0, 0 }, LH = { 30, 0, -6 }, LK = { -34, 0, 0 },
	Off = { 0, -0.02, 0 },
}

-- affondo: tutto il braccio dentro al colpo
A.thrust = {
	Ro = { -14, 0, 0 }, W = { -8, 30, 0 }, N = { 18, -22, 0 },
	RS = { 100, 4, 0 }, RE = { 0, 0, 0 }, G = { -54, -66, 72 },
	LS = { -40, 0, -24 }, LE = { 24, 0, 0 },
	RH = { 56, 0, 4 }, RK = { -58, 0, 0 }, RA = { 6, 0, 0 },
	LH = { -34, 0, -4 }, LK = { -6, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.17, 0 },
}

-- ritira la lama e arretra
A.withdraw = {
	W = { 2, -16, 0 }, N = { -2, 14, 0 },
	RS = { 30, -10, 16 }, RE = { 62, 0, 0 }, G = { -50, 112, -121 },
	LS = { 6, 0, -12 }, LE = { 20, 0, 0 },
	RH = { -16, 0, 5 }, RK = { -10, 0, 0 }, LH = { 12, 0, -5 }, LK = { -18, 0, 0 },
	Off = { 0, 0.06, 0 },
}

-- in caduta dalla botola: spada alta, ginocchia raccolte
A.fallWind = {
	Ro = { -24, 0, 0 }, W = { 10, -14, 0 }, N = { 26, 10, 0 },
	RS = { 172, 0, 14 }, RE = { 40, 0, 0 }, G = { -65, -17, 178 },
	LS = { 120, 0, -30 }, LE = { 30, 0, 0 },
	RH = { 64, 0, 6 }, RK = { -96, 0, 0 }, LH = { 30, 0, -6 }, LK = { -70, 0, 0 },
}

-- atterrato: fendente chiuso davanti ai piedi
A.fallCut = {
	Ro = { -18, 0, 0 }, W = { -30, 12, 0 }, N = { 34, -8, 0 },
	RS = { 54, 12, 0 }, RE = { 6, 0, 0 }, G = { -14, -21, 17 },
	LS = { -30, 0, -30 }, LE = { 30, 0, 0 },
	RH = { 92, 0, 10 }, RK = { -116, 0, 0 }, RA = { 26, 0, 0 },
	LH = { 24, 0, -14 }, LK = { -96, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.57, 0 },
}

-- comando: la mano sinistra si apre verso gli squarci
A.command = {
	W = { 2, -12, 0 }, N = { -8, 10, 0 },
	RS = { 4, 0, 14 }, RE = { 10, 0, 0 }, G = { -31, 6, -16 },
	LS = { 96, 0, -6 }, LE = { 4, 0, 0 }, LW = { -30, 0, 0 },
	RH = { -6, 0, 7 }, RK = { -6, 0, 0 }, LH = { 10, 0, -7 }, LK = { -12, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- ... e si chiude a pugno, tirando
A.clench = {
	W = { 6, -18, 0 }, N = { -12, 14, 0 },
	RS = { 2, 0, 16 }, RE = { 12, 0, 0 }, G = { -33, 14, -21 },
	LS = { 58, 0, -26 }, LE = { 112, 0, 0 },
	RH = { -8, 0, 7 }, RK = { -8, 0, 0 }, LH = { 12, 0, -7 }, LK = { -14, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- la riga: lama orizzontale all'altezza degli occhi, tutta a sinistra
A.lineStart = {
	W = { 0, 30, 0 }, N = { 0, -26, 0 },
	RS = { 100, 74, 0 }, RE = { 30, 0, 0 }, G = { -46, -149, -113 },
	LS = { -8, 0, -10 }, LE = { 14, 0, 0 },
	RH = { 4, 0, 9 }, RK = { -6, 0, 0 }, LH = { -4, 0, -9 }, LK = { -6, 0, 0 },
	Off = { 0, 0.09, 0 },
}

-- ... a meta': lama dritta davanti
A.lineMid = {
	W = { 0, 0, 0 }, N = { 0, 0, 0 },
	RS = { 100, 10, 0 }, RE = { 14, 0, 0 }, G = { -64, -157, -111 },
	LS = { -8, 0, -10 }, LE = { 14, 0, 0 },
	RH = { 4, 0, 9 }, RK = { -6, 0, 0 }, LH = { -4, 0, -9 }, LK = { -6, 0, 0 },
	Off = { 0, 0.09, 0 },
}

-- ... fine: braccio disteso a destra
A.lineEnd = {
	W = { 0, -30, 0 }, N = { 0, 26, 0 },
	RS = { 96, -26, 6 }, RE = { 4, 0, 0 }, G = { -67, -114, -154 },
	LS = { -8, 0, -10 }, LE = { 14, 0, 0 },
	RH = { 4, 0, 9 }, RK = { -6, 0, 0 }, LH = { -4, 0, -9 }, LK = { -6, 0, 0 },
	Off = { 0, 0.09, 0 },
}

-- rimette la lama nel vuoto: prima la porta all'altezza del petto...
A.stowWind = {
	W = { 0, -14, 0 }, N = { -6, -30, 0 },
	RS = { 56, 34, 0 }, RE = { 100, 0, 0 }, G = { 5, -70, 171 },
	LS = { 0, 0, -10 }, LE = { 14, 0, 0 },
	RH = { 2, 0, 7 }, RK = { -4, 0, 0 }, LH = { -4, 0, -7 }, LK = { -4, 0, 0 },
	Off = { 0, 0.07, 0 },
}

-- ... poi la spinge dentro
A.stow = {
	W = { 0, -8, 0 }, N = { -8, -40, 0 },
	RS = { 80, -60, 0 }, RE = { 6, 0, 0 }, G = { -68, -83, 82 },
	LS = { 0, 0, -10 }, LE = { 14, 0, 0 },
	RH = { 2, 0, 7 }, RK = { -4, 0, 0 }, LH = { -4, 0, -7 }, LK = { -4, 0, 0 },
	Off = { 0, 0.07, 0 },
}

-- fine: mani vuote, sguardo basso
A.empty = {
	W = { -2, 0, 0 }, N = { -14, 0, 0 },
	RS = { 0, 0, 8 }, RE = { 14, 0, 0 }, G = { -40, 0, 0 },
	LS = { 0, 0, -8 }, LE = { 14, 0, 0 },
	RH = { 0, 0, 5 }, RK = { -2, 0, 0 }, LH = { 0, 0, -5 }, LK = { -2, 0, 0 },
	Off = { 0, 0.02, 0 },
}

-- BERSAGLIO ---------------------------------------------------------
-- colpito da un taglio arrivato dal nulla (diagonale)
T.reelA = {
	W = { 14, -34, 0 }, N = { 18, -20, 8 },
	RS = { -20, 0, 74 }, RE = { 30, 0, 0 }, LS = { 40, 0, -40 }, LE = { 50, 0, 0 },
	RH = { 24, 0, 8 }, RK = { -34, 0, 0 }, LH = { -20, 0, -8 }, LK = { -14, 0, 0 },
	Off = { 0, 0.05, 0 },
}

-- ... e da uno orizzontale al petto
T.reelB = {
	W = { 26, 16, 0 }, N = { 26, 10, 0 },
	RS = { -46, 0, 50 }, RE = { 24, 0, 0 }, LS = { -40, 0, -56 }, LE = { 30, 0, 0 },
	RH = { -24, 0, 8 }, RK = { -26, 0, 0 }, LH = { 16, 0, -8 }, LK = { -42, 0, 0 },
	Off = { 0, 0.06, 0 },
}

-- si guarda attorno: dov'e' finito?
T.search = {
	W = { -8, -24, 0 }, N = { 0, -44, 0 },
	RS = { 60, 0, 20 }, RE = { 78, 0, 0 }, LS = { 40, 0, -24 }, LE = { 60, 0, 0 },
	RH = { 14, 0, 8 }, RK = { -22, 0, 0 }, LH = { -8, 0, -8 }, LK = { -18, 0, 0 },
	Off = { 0, 0.1, 0 },
}

-- trafitto da dietro: petto in fuori, testa indietro
T.pierced = {
	W = { 30, 0, 0 }, N = { 34, 0, 0 },
	RS = { -50, 0, 40 }, RE = { 34, 0, 0 }, LS = { -50, 0, -40 }, LE = { 34, 0, 0 },
	RH = { -10, 0, 8 }, RK = { -30, 0, 0 }, LH = { 20, 0, -8 }, LK = { -44, 0, 0 },
	Off = { 0, 0.07, 0 },
}

-- si volta di scatto, una mano sulla ferita
T.turnLook = {
	W = { -18, 30, 0 }, N = { 4, 40, 0 },
	RS = { 50, 30, 0 }, RE = { 96, 0, 0 }, LS = { -20, 0, -40 }, LE = { 30, 0, 0 },
	RH = { 22, 0, 8 }, RK = { -38, 0, 0 }, LH = { -10, 0, -8 }, LK = { -24, 0, 0 },
	Off = { 0, 0.1, 0 },
}

-- trascinato: punta i piedi e si butta indietro
T.dragA = {
	W = { 22, 0, 0 }, N = { 20, 0, 0 },
	RS = { 96, 0, 20 }, RE = { 20, 0, 0 }, LS = { 84, 0, -26 }, LE = { 30, 0, 0 },
	RH = { 50, 0, 8 }, RK = { -30, 0, 0 }, LH = { 30, 0, -8 }, LK = { -50, 0, 0 },
	Off = { 0, 0, 0 },
}

-- ... strattonato di lato
T.dragB = {
	W = { -14, 34, 10 }, N = { 10, -30, 0 },
	RS = { 30, 0, 96 }, RE = { 10, 0, 0 }, LS = { 60, 0, -30 }, LE = { 70, 0, 0 },
	RH = { 30, 0, 22 }, RK = { -50, 0, 0 }, LH = { -16, 0, -8 }, LK = { -30, 0, 0 },
	Off = { 0, 0, 0 },
}

-- risucchiato: braccia e testa verso il buco nero, gambe che penzolano
T.stretched = {
	W = { 14, 0, 0 }, N = { 34, 0, 0 },
	RS = { 172, 0, 12 }, RE = { 4, 0, 0 }, LS = { 168, 0, -14 }, LE = { 6, 0, 0 },
	RH = { -12, 0, 6 }, RK = { -8, 0, 0 }, LH = { 6, 0, -6 }, LK = { -18, 0, 0 },
	RA = { -40, 0, 0 }, LA = { -40, 0, 0 },
}

-- ... e schiacciato: tutto si raccoglie verso il centro
T.crushed = {
	W = { -30, 0, 0 }, N = { -20, 0, 0 },
	RS = { 150, 0, -10 }, RE = { 70, 0, 0 }, LS = { 150, 0, 10 }, LE = { 70, 0, 0 },
	RH = { 70, 0, 6 }, RK = { -110, 0, 0 }, LH = { 80, 0, -6 }, LK = { -120, 0, 0 },
}

M.PoseLibrary = { A = A, T = T }

---------------------------------------------------------------------
-- TRACCE POSE
---------------------------------------------------------------------
M.AttackerPoses = {
	{ t = 0.00, p = A.idle },
	{ t = 0.30, p = A.idle },
	{ t = B.draw, p = A.fingerUp, e = "backOut" },
	{ t = 0.62, p = A.fingerUp },
	{ t = B.rift0, p = A.fingerDown, e = "sineInOut" },
	{ t = 1.06, p = A.fingerDown },
	{ t = B.reach, p = A.reachIn, e = "quadOut" },
	{ t = 1.38, p = A.reachIn },
	{ t = 1.62, p = A.pullOut, e = "backOut" },
	{ t = 1.70, p = A.pullOut },
	{ t = B.ready, p = A.easy, e = "sineInOut" },
	{ t = 2.08, p = A.easy },
	{ t = 2.22, p = A.farWind1, e = "quadOut" },
	{ t = 2.27, p = A.farWind1 },
	{ t = B.cut1, p = A.farCut1, e = "quadIn" },
	{ t = 2.62, p = A.farCut1 },
	{ t = 2.84, p = A.farWind2, e = "sineInOut" },
	{ t = 2.90, p = A.farWind2 },
	{ t = 2.955, p = A.farMid2, e = "quadIn" },
	{ t = B.cut2, p = A.farCut2 },
	{ t = 3.10, p = A.farCut2 },
	{ t = 3.18, p = A.doorWind, e = "quadOut" },
	{ t = B.door1, p = A.doorCut, e = "quadIn" },
	{ t = 3.36, p = A.doorCut },
	{ t = 3.50, p = A.walkA, e = "sineInOut" },
	{ t = 3.67, p = A.walkB, e = "sineInOut" },
	{ t = B.gone1, p = A.walkA, e = "sineInOut" },
	{ t = B.out2, p = A.walkB },
	{ t = 4.08, p = A.walkA, e = "sineInOut" },
	{ t = 4.20, p = A.thrustWind, e = "quadOut" },
	{ t = 4.26, p = A.thrustWind },
	{ t = B.back, p = A.thrust, e = "quadIn" },
	{ t = 4.46, p = A.thrust },
	{ t = 4.60, p = A.withdraw, e = "quadInOut" },
	{ t = 4.72, p = A.walkB, e = "sineInOut" },
	{ t = B.gone2, p = A.walkA, e = "sineInOut" },
	{ t = 4.86, p = A.fallWind },
	{ t = 5.08, p = A.fallWind },
	{ t = B.above, p = A.fallCut, e = "cubicIn" },
	{ t = 5.36, p = A.fallCut },
	{ t = 5.48, p = A.walkA, e = "quadOut" },
	{ t = 5.60, p = A.walkB, e = "sineInOut" },
	{ t = 5.72, p = A.walkA, e = "sineInOut" },
	{ t = B.gone3, p = A.walkB, e = "sineInOut" },
	{ t = B.home, p = A.walkA },
	{ t = 6.06, p = A.walkB, e = "sineInOut" },
	{ t = 6.20, p = A.easy, e = "sineInOut" },
	{ t = B.pull2, p = A.command, e = "backOut" },
	{ t = 6.50, p = A.command },
	{ t = B.drag, p = A.clench, e = "quadIn" },
	{ t = 7.00, p = A.clench },
	{ t = 7.40, p = A.easy, e = "sineInOut" },
	{ t = 7.62, p = A.easy },
	{ t = 7.90, p = A.lineStart, e = "sineInOut" },
	{ t = B.lineStart, p = A.lineStart },
	{ t = 8.35, p = A.lineMid },
	{ t = B.lineEnd, p = A.lineEnd },
	{ t = 9.30, p = A.lineEnd },
	{ t = B.rest, p = A.easy, e = "sineInOut" },
	{ t = 10.10, p = A.easy },
	{ t = 10.30, p = A.stowWind, e = "sineInOut" },
	{ t = 10.36, p = A.stowWind },
	{ t = 10.62, p = A.stow, e = "quadOut" },
	{ t = 10.88, p = A.stow },
	{ t = 11.20, p = A.empty, e = "sineInOut" },
	{ t = B.finish, p = A.empty },
}

M.TargetPoses = {
	{ t = 0.00, p = T.idle },
	{ t = 1.60, p = T.idle },
	{ t = 1.90, p = T.guard, e = "backOut" },
	{ t = B.cut1 - 0.02, p = T.guard },
	{ t = B.cut1, p = T.reelA },
	{ t = 2.70, p = T.stagger, e = "quadOut" },
	{ t = B.cut2 - 0.02, p = T.stagger },
	{ t = B.cut2, p = T.reelB },
	{ t = 3.30, p = T.stagger, e = "quadOut" },
	{ t = 3.62, p = T.search, e = "sineInOut" },
	{ t = B.back - 0.02, p = T.search },
	{ t = B.back, p = T.pierced },
	{ t = 4.60, p = T.pierced },
	{ t = 4.88, p = T.turnLook, e = "quadOut" },
	{ t = B.above - 0.02, p = T.turnLook },
	{ t = B.above, p = T.hit3 },
	{ t = 5.42, p = T.knees, e = "quadOut" },
	{ t = 6.28, p = T.knees },
	{ t = 6.42, p = T.dragA, e = "quadOut" },
	{ t = B.drag - 0.02, p = T.dragA },
	{ t = B.drag, p = T.dragB },
	{ t = 6.82, p = T.dragA, e = "sineInOut" },
	{ t = 7.22, p = T.stretched, e = "sineInOut" },
	{ t = B.hole - 0.02, p = T.stretched },
	{ t = B.hole, p = T.crushed },
	{ t = 7.80, p = T.stretched, e = "sineInOut" },
	{ t = B.split - 0.02, p = T.stretched },
	{ t = B.split, p = T.blast },
	{ t = 9.42, p = T.airA, e = "sineInOut" },
	{ t = 9.74, p = T.lying, e = "quadIn" },
	{ t = B.finish, p = T.lying },
}

---------------------------------------------------------------------
-- TRACCE RADICE  (pos = {x, y, z} stage, rot = {beccheggio, imbardata, rollio} gradi)
-- I salti "hold" sono i passaggi dentro agli squarci: in quel momento il corpo non si vede.
---------------------------------------------------------------------
M.AttackerRoot = {
	{ t = 0.00, pos = START, rot = { 0, 0, 0 } },
	{ t = 3.36, pos = START, rot = { 0, 0, 0 } },
	{ t = B.gone1, pos = { 0, 0, 11.2 }, rot = { 0, 0, 0 } },
	-- dietro al bersaglio
	{ t = 3.86, pos = { 0, 0, -5.5 }, rot = { 0, 180, 0 }, e = "hold" },
	{ t = B.out2, pos = { 0, 0, -5.5 }, rot = { 0, 180, 0 } },
	{ t = 4.14, pos = { 0, 0, -3.6 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = 4.26, pos = { 0, 0, -3.6 }, rot = { 0, 180, 0 } },
	{ t = B.back, pos = { 0, 0, -3.1 }, rot = { 0, 180, 0 }, e = "quadIn" },
	{ t = 4.46, pos = { 0, 0, -3.1 }, rot = { 0, 180, 0 } },
	{ t = 4.60, pos = { 0, 0, -3.5 }, rot = { 0, 180, 0 }, e = "quadInOut" },
	{ t = B.gone2, pos = { 0, 0, -5.1 }, rot = { 0, 180, 0 } },
	-- dalla botola in cielo
	{ t = 4.86, pos = { -2.5, 6.6, 0.8 }, rot = { -30, -90, 0 }, e = "hold" },
	{ t = B.out3, pos = { -2.5, 6.6, 0.8 }, rot = { -30, -90, 0 } },
	{ t = B.above, pos = { -1.4, 0, 0.9 }, rot = { 0, -90, 0 }, e = "quadIn" },
	{ t = 5.40, pos = { -1.4, 0, 0.9 }, rot = { 0, -90, 0 } },
	{ t = 5.50, pos = { -0.6, 0, 1.5 }, rot = { 0, -120, 0 }, e = "quadIn" },
	{ t = 5.64, pos = { 1.3, 0, 2.5 }, rot = { 0, -100, 0 } },
	{ t = B.gone3, pos = { 3.8, 0, 1.9 }, rot = { 0, -78, 0 } },
	-- di nuovo al punto di partenza
	{ t = 5.88, pos = { 0, 0, 16.0 }, rot = { 0, 0, 0 }, e = "hold" },
	{ t = B.home, pos = { 0, 0, 16.0 }, rot = { 0, 0, 0 } },
	{ t = 6.20, pos = HOME, rot = { 0, 0, 0 }, e = "quadOut" },
	{ t = B.finish, pos = HOME, rot = { 0, 0, 0 } },
}

M.TargetRoot = {
	{ t = 0.00, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 1.60, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 1.90, pos = { 0, 0, -0.4 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = B.cut1, pos = { 0, 0, -0.4 }, rot = { 0, 180, 0 } },
	{ t = 2.62, pos = { -0.5, 0, -1.0 }, rot = { 0, 168, -5 }, e = "expoOut" },
	{ t = B.cut2, pos = { -0.5, 0, -1.0 }, rot = { 0, 168, 0 } },
	{ t = 3.28, pos = { 0.3, 0, -1.6 }, rot = { 0, 196, 4 }, e = "expoOut" },
	{ t = 3.62, pos = { 0.3, 0, -1.6 }, rot = { 0, 172, 0 }, e = "sineInOut" },
	{ t = B.back, pos = { 0.3, 0, -1.6 }, rot = { 0, 172, 0 } },
	{ t = 4.58, pos = { 0.3, 0, 0.4 }, rot = { -8, 180, 0 }, e = "expoOut" },
	{ t = 4.90, pos = { 0.3, 0, 0.6 }, rot = { 0, 330, 0 }, e = "quadOut" },
	{ t = B.above, pos = { 0.3, 0, 0.6 }, rot = { 0, 330, 0 } },
	{ t = 5.38, pos = { 0.5, 0, 0.5 }, rot = { 0, 350, 0 }, e = "expoOut" },
	{ t = 6.30, pos = { 0.5, 0, 0.5 }, rot = { 0, 350, 0 } },
	{ t = 6.52, pos = { 0.2, 0, -1.3 }, rot = { 0, 360, 0 }, e = "quadIn" },
	{ t = B.drag, pos = { 0.2, 0, -1.3 }, rot = { 0, 360, 0 } },
	{ t = 6.82, pos = { 1.6, 0.1, 0.6 }, rot = { 0, 420, 8 }, e = "quadOut" },
	{ t = B.merge, pos = { 0.9, 0.2, 0.3 }, rot = { 0, 450, 0 }, e = "sineInOut" },
	{ t = 7.30, pos = { 0, 2.0, 0 }, rot = { 10, 540, 0 }, e = "sineInOut" },
	{ t = B.hole, pos = { 0, 2.0, 0 }, rot = { 10, 550, 0 } },
	{ t = B.split, pos = { 0, 2.0, 0 }, rot = { 10, 640, 0 } },
	{ t = 9.38, pos = { 0.2, 3.2, 0.7 }, rot = { 60, 700, 0 }, e = "quadOut" },
	{ t = 9.74, pos = M.EndTarget, rot = { 90, 720, 0 }, e = "quadIn" },
	{ t = B.finish, pos = M.EndTarget, rot = { 90, 720, 0 } },
}

---------------------------------------------------------------------
-- CAMERA: inquadrature ferme, geometriche, con molto vuoto attorno.
-- Quasi solo stacchi (e = "hold"); l'unico movimento e' la carrellata sul buco nero.
---------------------------------------------------------------------
M.Camera = {
	{ t = 0.00, pos = { 24, 3.4, 7 }, look = { 0, 3.4, 7 }, fov = 44 }, -- profilo: i due, e il vuoto in mezzo
	{ t = 0.50, pos = { 4.8, 4.5, 4.0 }, look = { 0.7, 3.7, 13.4 }, fov = 44, e = "hold" }, -- le due dita
	{ t = 1.20, pos = { 6.5, 5.0, 21.5 }, look = { 0.6, 3.6, 12 }, fov = 40, e = "hold" }, -- la mano entra
	{ t = 1.85, pos = { -3.6, 1.0, 4.6 }, look = { 0, 3.6, 14 }, fov = 42, e = "hold" }, -- dal basso, spada in mano
	{ t = 2.12, pos = { -4.5, 6.2, 25 }, look = { 0.2, 3.3, 4 }, fov = 36, e = "hold" }, -- da dietro la spalla: e' lontanissimo
	{ t = 2.30, pos = { 4.0, 3.6, 11.0 }, look = { -0.2, 3.1, -0.4 }, fov = 44, e = "hold" }, -- eppure il taglio arriva
	{ t = 2.72, pos = { 0, 3.9, 1.5 }, look = { 0, 3.9, 14 }, fov = 42, e = "hold" }, -- frontale, simmetrica
	{ t = 2.96, pos = { -4.4, 4.0, 10.0 }, look = { 0, 3.4, -1 }, fov = 44, e = "hold" },
	{ t = 3.20, pos = { 10.5, 3.8, 24.5 }, look = { 0, 3.2, 11.5 }, fov = 40, e = "hold" }, -- la porta
	{ t = 3.88, pos = { 9.5, 3.9, 3.0 }, look = { 0, 3.3, -3.2 }, fov = 46, e = "hold" }, -- scavalco di campo: e' dietro
	{ t = 4.60, pos = { 4.6, 4.4, 9.5 }, look = { 0.2, 3.6, -2.5 }, fov = 48, e = "hold" }, -- il bersaglio si volta: nessuno
	{ t = 4.86, pos = { 6.5, 0.8, 9.5 }, look = { -1.0, 4.8, 0.8 }, fov = 56, e = "hold" }, -- dal basso: la botola
	{ t = 5.36, pos = { 0.8, 19, 5.5 }, look = { 0.8, 0, 1.0 }, fov = 38, e = "hold" }, -- a piombo
	{ t = 5.88, pos = { 2.6, 3.0, 1.6 }, look = { 0, 3.4, 15 }, fov = 44, e = "hold" }, -- riappare a casa
	{ t = 6.26, pos = { -13, 4.4, 12.8 }, look = { 0, 4.2, 12.4 }, fov = 40, e = "hold" }, -- la mano
	{ t = 6.48, pos = { 12, 7, 12 }, look = { 0, 4.2, 0 }, fov = 54, e = "hold" }, -- tutti gli squarci
	{ t = B.merge, pos = { 0, 4.2, 11.6 }, look = { 0, 5.8, 0 }, fov = 46, e = "hold" }, -- carrellata + zoom contrario
	{ t = 7.86, pos = { 0, 4.8, 6.6 }, look = { 0, 6.0, 0 }, fov = 73, e = "sineInOut" },
	{ t = 7.88, pos = { 0, 4.6, 2.0 }, look = { 0, 4.5, 13.8 }, fov = 46, e = "hold" }, -- la lama in orizzontale
	{ t = 8.32, pos = { 0, 10, 30 }, look = { 0, 4.6, 0 }, fov = 44, e = "hold" }, -- il quadro intero
	{ t = 9.08, pos = { 5.5, 4.2, 9.5 }, look = { 0, 4.9, 0 }, fov = 40, e = "hold" }, -- e la riga lo attraversa
	{ t = 9.22, pos = { 15, 1.4, 6 }, look = { 0, 3.8, 0 }, fov = 58, e = "hold" }, -- i cocci
	{ t = 9.74, pos = { -7, 4.6, 6.5 }, look = { 2.4, 3.7, 13.8 }, fov = 40, e = "hold" }, -- la lama torna nel vuoto
	{ t = 10.95, pos = { -10, 8, 26 }, look = { 0, 2.5, 8 }, fov = 48, e = "hold" },
	{ t = B.finish, pos = { -10, 8, 26 }, look = { 0, 2.5, 8 }, fov = 48 },
}

---------------------------------------------------------------------
-- EVENTI
---------------------------------------------------------------------
M.Events = {
	{ t = B.drain, name = "barsOn", amount = 0.12, dur = 0.4 },
	{ t = B.draw + 0.05, name = "fingerLine" },
	{ t = B.rift0, name = "riftOpen", id = "r0", dur = 0.2, blue = true },
	{ t = B.pull, name = "swordPull" },
	{ t = B.pull + 0.08, name = "drain" },
	{ t = 1.74, name = "riftClose", id = "r0" },
	-- tagli a distanza
	{ t = 2.24, name = "trailOn" },
	{ t = B.cut1, name = "remoteCut", near = "a1", far = "t1", impact = "far1", hit = 0.08 },
	{ t = 2.46, name = "trailOff" },
	{ t = 2.78, name = "riftClose", id = "a1" },
	{ t = 2.91, name = "trailOn" },
	{ t = B.cut2, name = "remoteCut", near = "a2", far = "t2", impact = "far2", hit = 0.08 },
	{ t = 3.10, name = "trailOff" },
	-- le porte
	{ t = B.door1, name = "riftOpen", id = "d1", dur = 0.14 },
	{ t = 3.56, name = "riftClose", id = "a2" },
	{ t = 3.86, name = "riftOpen", id = "d2", dur = 0.1 },
	{ t = 3.90, name = "riftClose", id = "d1" },
	{ t = 4.22, name = "trailOn" },
	{ t = B.back, name = "visitThrust", impact = "back1", hit = 0.12 },
	{ t = 4.44, name = "trailOff" },
	{ t = 4.84, name = "riftOpen", id = "d3", dur = 0.08 },
	{ t = 4.96, name = "trailOn" },
	{ t = B.above, name = "visitFall", impact = "above", hit = 0.12 },
	{ t = 5.28, name = "trailOff" },
	{ t = 5.38, name = "riftOpen", id = "d4", dur = 0.14 },
	{ t = 5.86, name = "riftOpen", id = "d5", dur = 0.1 },
	{ t = 6.24, name = "riftClose", id = "d5" },
	-- il risucchio
	{ t = B.pull2, name = "pullStart" },
	{ t = B.drag, name = "dragHit", impact = "drag", hit = 0.10 },
	{ t = B.merge, name = "merge" },
	{ t = B.hole, name = "holeCrush", impact = "hole", hit = 0.15 },
	-- la riga
	{ t = B.lineStart, name = "worldLine" },
	{ t = B.split, name = "split", impact = "split", hit = 0.35 },
	{ t = B.split + 0.02, name = "shatter" },
	{ t = 9.62, name = "floatUp" },
	{ t = 9.72, name = "colorBack" },
	{ t = B.stow, name = "riftOpen", id = "s1", dur = 0.16, blue = true },
	{ t = B.zip, name = "riftClose", id = "s1", glint = true },
	{ t = B.release, name = "cameraRelease" },
	{ t = B.finish - 0.04, name = "endScene" },
}

---------------------------------------------------------------------
-- IMPACT FRAMES - stile "negativo fotografico".
-- Niente carta, niente pennello: solo bianco e nero puri che si invertono, lo schermo
-- tagliato in due meta' (una positiva, una negativa) lungo la linea del taglio,
-- righe sottili e precise, e il blu oltremare ("edge") solo come filo.
-- (i campi di un frame sono spiegati in cima a ImpactFrames)
---------------------------------------------------------------------

-- meta' schermo piena: una lastra dalla linea di taglio (angolo in gradi) in giu' (side = 1)
-- o in su (side = -1); gap = quanto resta staccata dalla linea
local function half(angle, side, col, gap)
	local a = math.rad(angle)
	local d = (1.3 + (gap or 0)) * side
	return { math.sin(a) * d, math.cos(a) * d, 5, 2.6, angle, col, 1 }
end

-- cocci di vetro: n schegge (rettangoli ruotati) sparse tra r0 e r1 dal punto d'impatto
local function shardList(seed, n, r0, r1, col, size)
	local out = {}
	local state = seed
	local function rnd()
		state = (state * 16807) % 2147483647
		return state / 2147483647
	end
	for i = 1, n do
		local ang = ((i - 1) + rnd() * 0.8) * (2 * math.pi / n)
		local r = r0 + (r1 - r0) * rnd()
		local w = size * (0.5 + rnd())
		out[i] = { math.cos(ang) * r, math.sin(ang) * r * 0.75, w, w * (0.18 + rnd() * 0.3), rnd() * 180, col, 1 }
	end
	return out
end

local Seq = {}

---------------------------------------------------------------------
-- 1) Primo taglio a distanza (diagonale): lo schermo si divide in positivo e negativo
---------------------------------------------------------------------
Seq.far1 = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		streaks = { { 0, 0, 55, 3.8, 0.008, "black" } },
		cam = { dx = 0, dy = 0, zoom = 1.06, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, 0, 55, 3.8, 0.045, "white" }, { 0.02, 0.014, 55, 3.8, 0.006, "edge" } },
		cam = { dx = 0.25, dy = -0.1, zoom = 1.12, roll = 2 },
	},
	{
		-- meta' positiva, meta' negativa: la figura e' tagliata dalla linea
		n = 4, bg = "white", fig = "black", boil = 1.2,
		rects = { half(55, 1, "black", 0.01) },
		hatch = { { -0.52, -0.26, 0.5, 0.3, 55, 12, 3, "black", 0.004 }, { 0.56, 0.3, 0.5, 0.3, 55, 12, 5, "white", 0.004 } },
		streaks = { { 0.008, 0.006, 55, 4.2, 0.005, "white" } },
		cam = { dx = -0.2, dy = 0.1, zoom = 1.16, roll = -2 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rects = { half(55, -1, "white", 0.03) },
		hatch = { { -0.5, -0.3, 0.5, 0.3, 55, 10, 7, "black", 0.004 } },
		streaks = { { 0, 0, 55, 4.2, 0.005, "edge" } },
		cam = { dx = 0.2, dy = -0.1, zoom = 1.14, roll = 2 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 34, seed = 3, r0 = 0.3, r1 = 1.8, w = 0.007, col = "black" },
		streaks = { { 0, 0, 55, 4.0, 0.006, "black" } },
		cam = { dx = -0.08, dy = 0.04, zoom = 1.07, roll = -1 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.15 } },
}

---------------------------------------------------------------------
-- 2) Secondo taglio a distanza (orizzontale): sopra positivo, sotto negativo
---------------------------------------------------------------------
Seq.far2 = {
	focus = "T",
	{
		n = 1, bg = "black", fig = "white",
		streaks = { { 0, -0.06, -3, 3.8, 0.035, "white" } },
		cam = { dx = -0.2, dy = 0, zoom = 1.08, roll = -1 },
	},
	{
		n = 3, bg = "white", fig = "black", boil = 1.0,
		rects = { { 0.068, 1.238, 5, 2.6, -3, "black", 1 } },
		lines = { angle = -3, n = 26, seed = 4, w = 0.004, col = "black", gap = 0.06, len = 1.2 },
		streaks = { { 0, -0.06, -3, 4.2, 0.004, "edge" } },
		cam = { dx = 0.28, dy = 0, zoom = 1.14, roll = 1 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rects = { { -0.068, -1.38, 5, 2.6, -3, "white", 1 } },
		streaks = { { 0, -0.06, -3, 4.2, 0.005, "white" } },
		cam = { dx = -0.28, dy = 0, zoom = 1.14, roll = -1 },
	},
	{
		n = 1, bg = "white", fig = "black",
		streaks = { { 0, -0.06, -3, 4.2, 0.006, "black" } },
		blobs = { { 0.3, -0.07, 0.012, "black" }, { -0.36, -0.05, 0.008, "black" } },
		cam = { dx = 0.1, dy = 0, zoom = 1.06, roll = 0 },
	},
	{ n = 2, bg = "tone", flash = { "dark", 0.25 } },
}

---------------------------------------------------------------------
-- 3) Affondo alle spalle: tre righe parallele, precise come un disegno tecnico
---------------------------------------------------------------------
Seq.back1 = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		streaks = { { 0, 0, -6, 3.8, 0.008, "black" }, { 0, -0.035, -6, 3.0, 0.003, "black" }, { 0, 0.035, -6, 3.0, 0.003, "black" } },
		cam = { dx = 0, dy = 0, zoom = 1.1, roll = 0 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rings = { { 0, 0, 0.15, 0.008, "white" }, { 0, 0, 0.25, 0.004, "white", 20, 160 }, { 0, 0, 0.25, 0.004, "white", 200, 340 } },
		streaks = { { 0, 0, -6, 4.2, 0.03, "white" } },
		cam = { dx = -0.35, dy = 0.03, zoom = 1.18, roll = -1 },
	},
	{
		-- tavola: bianco puro e tratteggio nero (niente carta)
		n = 4, bg = "white", fig = "black", boil = 1.3,
		lines = { angle = -6, n = 30, seed = 7, w = 0.005, col = "black", gap = 0.14, len = 1.5 },
		hatch = { { -0.56, 0.32, 0.5, 0.24, -40, 12, 2, "black", 0.004 }, { 0.56, -0.32, 0.46, 0.22, -40, 10, 6, "black", 0.004 } },
		streaks = { { 0, 0, -6, 4.2, 0.012, "black" } },
		cam = { dx = 0.3, dy = -0.03, zoom = 1.2, roll = 1 },
	},
	{
		-- la porta da cui e' uscito: una fessura bianca nel nero
		n = 2, bg = "black", fig = "white",
		rects = { { 0.5, 0, 2.6, 0.03, 88, "white", 1 }, { 0.53, 0, 2.6, 0.004, 88, "edge", 1 } },
		streaks = { { 0, 0, -6, 4.2, 0.005, "white" } },
		cam = { dx = -0.1, dy = 0, zoom = 1.1, roll = 0 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.12 } },
}

---------------------------------------------------------------------
-- 4) Fendente in caduta dalla botola
---------------------------------------------------------------------
Seq.above = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, -0.1, 84, 3.8, 0.045, "white" } },
		cam = { dx = 0, dy = -0.2, zoom = 1.1, roll = 0 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rects = { half(84, -1, "black", 0.012) },
		streaks = { { 0, 0, 84, 4.2, 0.005, "edge" } },
		cam = { dx = 0.1, dy = 0.25, zoom = 1.18, roll = 2 },
	},
	{
		n = 4, bg = "white", fig = "black", boil = 1.4,
		lines = { angle = 84, n = 36, seed = 9, w = 0.005, col = "black", gap = 0.12, len = 1.4 },
		cracks = { n = 7, seed = 5, len = 0.42, w = 0.009, col = "black", r0 = 0.04 },
		hatch = { { -0.5, 0.38, 0.5, 0.18, 10, 10, 4, "black", 0.004 }, { 0.5, 0.38, 0.5, 0.18, -10, 10, 8, "black", 0.004 } },
		cam = { dx = -0.15, dy = 0.3, zoom = 1.2, roll = -3 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rings = { { 0, 0.1, 0.22, 0.006, "white" } },
		blobs = { { 0, 0, 0.045, "white" } },
		cam = { dx = 0.12, dy = 0.22, zoom = 1.16, roll = 2 },
	},
	{
		n = 3, bg = "white", fig = "black",
		rays = { n = 50, seed = 6, r0 = 0.3, r1 = 1.8, w = 0.006, col = "black" },
		cam = { dx = -0.06, dy = 0.12, zoom = 1.08, roll = -1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.16 } },
}

---------------------------------------------------------------------
-- 5) Lo strattone: righe di disturbo, come un nastro che salta
---------------------------------------------------------------------
Seq.drag = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		lines = { angle = 0, n = 44, seed = 2, w = 0.003, col = "white", gap = 0.02, len = 1.8 },
		cam = { dx = 0.35, dy = 0, zoom = 1.06, roll = 0 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rects = { { 0.1, -0.22, 4, 0.05, 0, "black", 1 }, { -0.2, 0.08, 4, 0.016, 0, "black", 1 }, { 0.3, 0.3, 4, 0.09, 0, "black", 1 } },
		lines = { angle = 0, n = 30, seed = 5, w = 0.003, col = "black", gap = 0.02, len = 1.6 },
		cam = { dx = -0.35, dy = 0, zoom = 1.06, roll = 0 },
	},
	{ n = 2, bg = "tone", flash = { "dark", 0.3 } },
}

---------------------------------------------------------------------
-- 6) Il buco nero schiaccia: solo cerchi
---------------------------------------------------------------------
Seq.hole = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 44, seed = 11, r0 = 0.36, r1 = 1.9, w = 0.007, col = "black" },
		rings = { { 0, -0.16, 0.2, 0.016, "black" } },
		cam = { dx = 0, dy = 0, zoom = 1.0, roll = 0 },
	},
	{
		n = 3, bg = "black", fig = "white", boil = 1.0,
		rings = {
			{ 0, -0.16, 0.24, 0.010, "white" }, { 0, -0.16, 0.36, 0.005, "white", 30, 210 },
			{ 0, -0.16, 0.50, 0.004, "edge", 200, 330 }, { 0, -0.16, 0.66, 0.003, "white", -40, 80 },
		},
		cam = { dx = 0.1, dy = -0.1, zoom = 1.03, roll = 3 },
	},
	{
		-- tavola: cerchi a penna e retino, bianco puro
		n = 4, bg = "white", fig = "black", boil = 1.5,
		rings = {
			{ 0, -0.16, 0.22, 0.014, "black" }, { 0, -0.16, 0.33, 0.008, "black", 100, 330 },
			{ 0, -0.16, 0.47, 0.005, "black", -60, 150 }, { 0, -0.16, 0.62, 0.003, "black", 160, 400 },
		},
		dots = { { -0.66, 0.22, 0.5, 0.5, 180, 0.05, 0.014, "black" }, { 0.66, -0.22, 0.5, 0.5, 0, 0.05, 0.014, "black" } },
		hatch = { { 0, 0.42, 1.2, 0.12, 0, 8, 12, "black", 0.004 } },
		cam = { dx = -0.1, dy = 0.1, zoom = 1.06, roll = -4 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rays = { n = 70, seed = 12, r0 = 0.27, r1 = 1.9, w = 0.005, col = "white" },
		blobs = { { 0.34, -0.3, 0.012, "white" }, { -0.4, 0.16, 0.009, "white" }, { 0.2, 0.36, 0.007, "white" } },
		cam = { dx = 0.06, dy = -0.06, zoom = 1.08, roll = 5 },
	},
	{
		n = 4, bg = "white", fig = "black", boil = 1.4,
		cracks = { n = 9, seed = 13, len = 0.55, w = 0.010, col = "black", r0 = 0.23 },
		rings = { { 0, -0.16, 0.2, 0.02, "black" }, { 0, -0.16, 0.78, 0.003, "black", 20, 140 } },
		cam = { dx = -0.06, dy = 0.06, zoom = 1.1, roll = -6 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		rings = { { 0, -0.16, 0.3, 0.006, "edge" }, { 0, -0.16, 0.18, 0.01, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.06, roll = 3 },
	},
	{ n = 3, bg = "tone", flash = { "dark", 0.45 } },
}

---------------------------------------------------------------------
-- 7) La riga: il mondo si apre in due, in mezzo c'e' il vuoto (e il kanji 虚)
---------------------------------------------------------------------
Seq.split = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, 0, 0, 4.4, 0.008, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 },
	},
	{
		-- le due meta' scorrono una a destra, una a sinistra: la fessura comincia ad aprirsi
		n = 3, bg = "white", fig = "black", boil = 1.2,
		rects = { { 0, 0, 5, 0.024, 0, "black", 1 } },
		hatch = { { -0.6, -0.2, 0.5, 0.2, 0, 9, 3, "black", 0.004 }, { 0.6, 0.2, 0.5, 0.2, 0, 9, 5, "black", 0.004 } },
		cam = { dx = 0.3, dy = 0, zoom = 1.08, roll = 0.6 },
	},
	{
		n = 3, bg = "white", fig = "black", boil = 1.2,
		rects = { { 0, 0, 5, 0.08, 0, "black", 1 } },
		hatch = { { -0.4, -0.22, 0.5, 0.2, 0, 9, 3, "black", 0.004 }, { 0.4, 0.22, 0.5, 0.2, 0, 9, 5, "black", 0.004 } },
		streaks = { { 0, -0.04, 0, 5, 0.004, "edge" }, { 0, 0.04, 0, 5, 0.004, "edge" } },
		cam = { dx = -0.3, dy = 0, zoom = 1.1, roll = -0.6 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rects = { { 0, 0, 5, 0.17, 0, "white", 1 } },
		lines = { angle = 0, n = 30, seed = 21, w = 0.003, col = "white", gap = 0.12, len = 1.4 },
		cam = { dx = 0.2, dy = 0, zoom = 1.14, roll = 0.4 },
	},
	{
		-- il vuoto in mezzo al mondo: tenuto abbastanza da leggerlo
		n = 6, bg = "white", fig = "black", boil = 1.3,
		rects = { { 0, 0, 5, 0.36, 0, "black", 1 } },
		hatch = { { -0.62, -0.32, 0.5, 0.16, 0, 8, 3, "black", 0.004 }, { 0.62, 0.32, 0.5, 0.16, 0, 8, 5, "black", 0.004 } },
		streaks = { { 0, -0.186, 0, 5, 0.004, "edge" }, { 0, 0.186, 0, 5, 0.004, "edge" } },
		glyph = { "虚", 0.62, 0, 0.32, 0, "white" },
		cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rects = { { 0, 0, 5, 0.36, 0, "white", 1 } },
		glyph = { "虚", 0.62, 0, 0.33, 0, "black" },
		cam = { dx = 0, dy = 0, zoom = 1.06, roll = 0 },
	},
	{
		-- lo spazio si incrina come un vetro
		n = 3, bg = "white", fig = "black", boil = 1.5,
		cracks = { n = 11, seed = 31, len = 0.8, w = 0.012, col = "black", r0 = 0.05 },
		rings = { { 0, 0, 0.12, 0.01, "black" } },
		cam = { dx = 0.2, dy = 0.15, zoom = 1.12, roll = 2 },
	},
	{
		n = 3, bg = "black", fig = "white",
		rects = shardList(7, 14, 0.14, 0.62, "white", 0.2),
		rays = { n = 24, seed = 32, r0 = 0.5, r1 = 1.9, w = 0.004, col = "white" },
		cam = { dx = -0.25, dy = -0.15, zoom = 1.16, roll = -3 },
	},
	{
		n = 3, bg = "white", fig = "black", boil = 1.2,
		rects = shardList(11, 18, 0.3, 0.95, "black", 0.16),
		rays = { n = 60, seed = 33, r0 = 0.6, r1 = 1.9, w = 0.005, col = "black" },
		cam = { dx = 0.15, dy = 0.1, zoom = 1.1, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.5 }, cam = { dx = -0.05, dy = 0, zoom = 1.08, roll = -1 } },
	{ n = 3, bg = "tone", flash = { "white", 0.2 } },
}

M.Impact = Seq

return Kit.finalize(M)
