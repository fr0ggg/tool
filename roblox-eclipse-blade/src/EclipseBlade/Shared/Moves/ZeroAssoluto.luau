--[[
	MOSSA: "Zero Assoluto"
	Un duello a terra fatto di immobilita' e precisione: tre affondi, una scivolata
	sul ghiaccio, la prigione di cristallo, il tempo che si ferma, un solo taglio.
	Dati puri: pose, spostamenti, camera, eventi, impact frames.
	Le convenzioni (stage, pose, tempi) sono spiegate in MoveKit.
]]

local Kit = require(script.Parent.Parent.MoveKit)
local A = Kit.poses("A")
local T = Kit.poses("T")
local mix = Kit.mix

local M = {}
M.Id = "ZeroAssoluto"
M.Name = "Zero Assoluto"
M.Button = "ZERO"

---------------------------------------------------------------------
-- COLORI E SPADA
---------------------------------------------------------------------
M.Palette = {
	Core = Color3.fromRGB(255, 255, 255), -- cuore dei tagli, neve
	Edge = Color3.fromRGB(150, 220, 255), -- azzurro ghiaccio
	Hot = Color3.fromRGB(40, 110, 255), -- blu freddo e profondo
	Dark = Color3.fromRGB(8, 18, 46), -- blu notte
	Gold = Color3.fromRGB(206, 220, 232), -- argento brinato (guardia e pomolo)
	Steel = Color3.fromRGB(176, 204, 226), -- acciaio chiaro e azzurrino
	Frost = Color3.fromRGB(226, 242, 255), -- "carta" fredda degli impact frame
	Deep = Color3.fromRGB(10, 26, 62), -- "china" blu degli impact frame
}

-- katana un po' piu' corta, con la lama di ghiaccio semitrasparente
M.Sword = {
	style = "katana", bladeLength = 4.7, bladeMaterial = "Glass", bladeColor = "Edge",
	bladeTransparency = 0.18, rune = true, trailLife = 0.16,
}

---------------------------------------------------------------------
-- BATTUTE
---------------------------------------------------------------------
local B = {
	frost = 0.25, -- la brina si allarga a terra
	condense = 0.85, -- la katana si condensa dalla nebbia
	stance = 1.35, -- guardia: la punta guarda il bersaglio
	t1 = 1.95, -- primo affondo (petto)
	t2 = 2.62, -- secondo affondo (alto)
	t3 = 3.30, -- terzo affondo (basso, profondo)
	slideGo = 3.95, -- parte la scivolata sul ghiaccio
	sweep = 4.15, -- taglio alle gambe passando
	slideEnd = 4.62, -- si ferma girato verso il bersaglio
	raise = 5.05, -- spada in alto, impugnata al contrario
	plant = 5.35, -- la spada entra nel terreno
	prison = 5.70, -- la prigione di cristallo si chiude
	stop = 6.05, -- il tempo si ferma
	walk = 6.45, -- cammina verso il bersaglio
	draw = 7.75, -- un taglio solo, passando
	halt = 8.35, -- si ferma di spalle
	zero = 9.10, -- zero assoluto: tutto va in frantumi
	dust = 9.50, -- polvere di diamante
	dissolve = 10.05, -- la spada torna nebbia
	release = 10.35,
	finish = 10.70,
}
M.Beats = B
M.Duration = B.finish

M.StartZ = 14
local START = { 0, 0, 14 }
local SLIDE_X = 1.7 -- la corsia di ghiaccio
local PRISON = { 0, 0, -2.3 } -- dove il bersaglio resta congelato
M.PrisonPoint = PRISON
M.SlideLane = { x = SLIDE_X, z0 = 8.2, z1 = -6.4, stop = { 0.6, 0, -9.0 } }
M.EndAttacker = { 1.6, 0, 1.6 }
M.EndAttackerTurn = math.pi -- finisce di spalle al bersaglio, guardando verso +Z
M.EndTarget = { 0, 0, -3.7 }

---------------------------------------------------------------------
-- POSE NUOVE
---------------------------------------------------------------------
-- espira: spalle basse, testa china, mano destra aperta in avanti
A.exhale = {
	Ro = { -4, 0, 0 }, W = { -8, 0, 0 }, N = { -14, 0, 0 },
	RS = { 20, 0, 12 }, RE = { 34, 0, 0 }, LS = { 4, 0, -8 }, LE = { 12, 0, 0 },
	RH = { 8, 0, 6 }, RK = { -14, 0, 0 }, LH = { -4, 0, -6 }, LK = { -10, 0, 0 },
	G = { -30, 0, 0 },
}

-- la nebbia si raccoglie nel palmo: mano destra avanti, sinistra sopra
A.gather = {
	Ro = { -2, 0, 0 }, W = { -6, 0, 0 }, N = { -18, 0, 0 },
	RS = { 54, 6, 6 }, RE = { 48, 0, 0 }, LS = { 62, -22, 0 }, LE = { 66, 0, 0 },
	RH = { 10, 0, 7 }, RK = { -18, 0, 0 }, LH = { -8, 0, -7 }, LK = { -14, 0, 0 },
	G = { -77, -11, 8 },
}

-- guardia: di fianco, braccio teso, la punta guarda il bersaglio
A.point = {
	Ro = { -4, 0, 0 }, W = { -2, 36, 0 }, N = { 4, -32, 0 },
	RS = { 84, -32, 0 }, RE = { 8, 0, 0 }, LS = { -34, 0, -26 }, LE = { 62, 0, 0 },
	RH = { 40, 0, 6 }, RK = { -44, 0, 0 }, RA = { 4, 0, 0 },
	LH = { -22, 0, -12 }, LK = { -6, 0, 0 }, LA = { 26, 0, 0 },
	G = { -85, -48, 47 },
}

-- carica dell'affondo: elsa tirata indietro accanto al viso, lama orizzontale, la sinistra mira
A.chamber = {
	Ro = { 2, 0, 0 }, W = { 2, -22, 0 }, N = { 0, 20, 0 },
	RS = { 110, -40, 0 }, RE = { 110, 0, 0 }, LS = { 82, -12, 0 }, LE = { 10, 0, 0 },
	RH = { -24, 0, 8 }, RK = { -36, 0, 0 }, RA = { 20, 0, 0 },
	LH = { 36, 0, -6 }, LK = { -42, 0, 0 },
	G = { 21, 110, 142 },
}

-- affondo al petto: gamba destra piegata, sinistra tesa, braccio disteso
A.thrustMid = {
	Ro = { -18, 0, 0 }, W = { -8, 30, 0 }, N = { 22, -26, 0 },
	RS = { 98, -26, 0 }, RE = { 2, 0, 0 }, LS = { -62, 0, -22 }, LE = { 12, 0, 0 },
	RH = { 80, 0, 4 }, RK = { -62, 0, 0 },
	LH = { -24, 0, -4 }, LK = { -4, 0, 0 }, LA = { 28, 0, 0 },
	G = { -74, -19, 16 },
}

-- affondo alto: stavolta avanza la gamba sinistra, la punta sale
A.thrustHigh = {
	Ro = { -10, 0, 0 }, W = { 2, 34, 0 }, N = { 12, -30, 0 },
	RS = { 120, -28, 0 }, RE = { 2, 0, 0 }, LS = { -40, 0, -40 }, LE = { 40, 0, 0 },
	RH = { -32, 0, 4 }, RK = { -4, 0, 0 }, RA = { 28, 0, 0 },
	LH = { 72, 0, -4 }, LK = { -60, 0, 0 }, LA = { 4, 0, 0 },
	G = { -81, -148, 151 },
}

-- affondo basso: l'allungo piu' profondo, il busto quasi a terra
A.thrustLow = {
	Ro = { -36, 0, 0 }, W = { -14, 28, 0 }, N = { 42, -24, 0 },
	RS = { 104, -26, 0 }, RE = { 2, 0, 0 }, LS = { 26, 0, -34 }, LE = { 16, 0, 0 },
	RH = { 111, 0, 4 }, RK = { -80, 0, 0 }, RA = { 10, 0, 0 },
	LH = { -14, 0, -4 }, LK = { -4, 0, 0 }, LA = { 36, 0, 0 },
	G = { -68, -14, 8 },
}

-- rientro: dritto, piedi vicini, elsa al fianco, punta sempre avanti
A.recover = {
	W = { 0, -14, 0 }, N = { 0, 12, 0 },
	RS = { -22, 0, 16 }, RE = { 84, 0, 0 }, LS = { 22, -10, -8 }, LE = { 58, 0, 0 },
	RH = { 14, 0, 5 }, RK = { -22, 0, 0 }, LH = { -8, 0, -5 }, LK = { -16, 0, 0 },
	G = { -56, 12, -25 },
}

-- prima della scivolata: accovacciato, lama distesa dietro a destra
A.slideWind = {
	Ro = { -18, 0, 0 }, W = { -18, -30, 0 }, N = { 30, 24, 0 },
	RS = { -34, 0, 46 }, RE = { 18, 0, 0 }, LS = { 66, 0, -10 }, LE = { 24, 0, 0 },
	RH = { 80, 0, 8 }, RK = { -110, 0, 0 }, RA = { 30, 0, 0 },
	LH = { 62, 0, -8 }, LK = { -100, 0, 0 }, LA = { 32, 0, 0 },
	G = { -63, -143, -11 },
}

-- scivolata: gamba sinistra tesa in avanti, ginocchio destro sul ghiaccio, la lama spazza a sinistra
A.slideCut = {
	Ro = { 14, 0, 0 }, W = { -16, 48, 0 }, N = { 4, -34, 0 },
	RS = { 66, 78, 0 }, RE = { 6, 0, 0 }, LS = { -30, 0, -40 }, LE = { 30, 0, 0 },
	RH = { 26, 0, 10 }, RK = { -124, 0, 0 },
	LH = { 52, 0, -6 }, LK = { -16, 0, 0 }, LA = { -10, 0, 0 },
	G = { -43, -65, 146 },
}

-- ... a meta': la lama passa davanti (cosi' il taglio va da destra a sinistra, non da dietro)
A.slideMid = mix(A.slideCut, {
	W = { -16, 20, 0 }, RS = { 72, 22, 0 }, RE = { 10, 0, 0 }, G = { -43, -88, 168 },
})

-- frenata: girato, basso, mano sinistra a terra, lama larga a destra
A.slideStop = {
	Ro = { -18, 0, 0 }, W = { -30, 12, 0 }, N = { 40, -8, 0 },
	RS = { -10, 0, 78 }, RE = { 10, 0, 0 }, LS = { 54, 0, -16 }, LE = { 12, 0, 0 },
	RH = { 94, 0, 12 }, RK = { -120, 0, 0 }, RA = { 30, 0, 0 },
	LH = { 26, 0, -32 }, LK = { -96, 0, 0 }, LA = { 20, 0, 0 },
	G = { -48, 148, 59 },
}

-- ... mentre gira: la lama resta indietro, trascinata
A.slideTurn = mix(A.slideStop, {
	RS = { 20, 40, 40 }, RE = { 30, 0, 0 }, G = { 14, 106, -12 },
})

-- spada alta sopra la testa, impugnata al contrario: la punta guarda il terreno davanti
A.raise = {
	Ro = { 4, 0, 0 }, W = { 10, 0, 0 }, N = { -10, 0, 0 },
	RS = { 150, 0, -24 }, RE = { 30, 0, 0 }, LS = { 150, -33, 48 }, LE = { 6, 0, 0 },
	RH = { 4, 0, 8 }, RK = { -6, 0, 0 }, LH = { -4, 0, -8 }, LK = { -6, 0, 0 },
	G = { 61, 149, 133 },
}

-- ... per arrivarci la lama sale dritta e poi si rovescia in avanti
A.lift = mix(A.raise, { G = { -57, -64, 77 } })
A.flip = mix(A.raise, { G = { 10, -171, 159 } })

-- la pianta: in ginocchio, due mani sull'elsa, la lama dentro al terreno
A.plant = {
	Ro = { -12, 0, 0 }, W = { -22, 0, 0 }, N = { 30, 0, 0 },
	RS = { 70, 34, 0 }, RE = { 50, 0, 0 }, LS = { 88, -51, 30 }, LE = { 28, 0, 0 },
	RH = { 100, 0, 8 }, RK = { -90, 0, 0 }, RA = { 4, 0, 0 },
	LH = { 7, 0, -6 }, LK = { -92, 0, 0 }, LA = { -34, 0, 0 },
	G = { -31, -142, 146 },
}

-- si rialza sfilando la lama dal ghiaccio
A.pull = {
	Ro = { -4, 0, 0 }, W = { -6, 8, 0 }, N = { 10, -6, 0 },
	RS = { 96, 10, 8 }, RE = { 44, 0, 0 }, LS = { 20, 0, -12 }, LE = { 30, 0, 0 },
	RH = { 30, 0, 8 }, RK = { -40, 0, 0 }, LH = { -10, 0, -8 }, LK = { -30, 0, 0 },
	G = { -13, -171, 173 },
}

-- guardia bassa: in piedi, una mano, la punta sfiora quasi il terreno
A.low = {
	W = { 0, 6, 0 }, N = { -2, -6, 0 },
	RS = { 16, -6, 12 }, RE = { 16, 0, 0 }, LS = { -4, 0, -8 }, LE = { 12, 0, 0 },
	RH = { 4, 0, 5 }, RK = { -6, 0, 0 }, LH = { -4, 0, -5 }, LK = { -6, 0, 0 },
	G = { -51, -12, -5 },
}

-- camminata lenta: passo destro
A.walkR = mix(A.low, {
	W = { 0, 12, 0 }, N = { -2, -10, 0 },
	LS = { 14, 0, -8 }, LE = { 16, 0, 0 },
	RH = { 30, 0, 4 }, RK = { -14, 0, 0 }, RA = { -8, 0, 0 },
	LH = { -22, 0, -4 }, LK = { -24, 0, 0 }, LA = { 18, 0, 0 },
	G = { -52, -21, 0 },
})

-- camminata lenta: passo sinistro
A.walkL = mix(A.low, {
	W = { 0, -4, 0 }, N = { -2, 4, 0 },
	LS = { -16, 0, -8 }, LE = { 10, 0, 0 },
	RH = { -22, 0, 4 }, RK = { -24, 0, 0 }, RA = { 18, 0, 0 },
	LH = { 30, 0, -4 }, LK = { -14, 0, 0 }, LA = { -8, 0, 0 },
	G = { -50, 3, -14 },
})

-- il taglio si prepara camminando: lama al fianco sinistro, punta indietro
A.drawWind = {
	Ro = { -4, 0, 0 }, W = { -6, 40, 0 }, N = { 4, -52, 0 },
	RS = { 40, 70, 0 }, RE = { 50, 0, 0 }, LS = { 8, 0, -12 }, LE = { 60, 0, 0 },
	RH = { -20, 0, 4 }, RK = { -26, 0, 0 }, RA = { 16, 0, 0 },
	LH = { 32, 0, -4 }, LK = { -20, 0, 0 },
	G = { -69, 114, -13 },
}

-- ... a meta': la lama e' gia' uscita e passa davanti
A.drawMid = mix(A.drawWind, {
	W = { -6, 10, 0 }, N = { 4, -20, 0 }, RS = { 60, 40, 0 }, RE = { 30, 0, 0 }, G = { -72, -61, 157 },
})

-- il taglio: il braccio spazza tutto a destra, il passo continua
A.drawCut = {
	Ro = { -6, 0, 0 }, W = { -2, -20, 0 }, N = { 2, 12, 0 },
	RS = { 20, -10, 66 }, RE = { 4, 0, 0 }, LS = { -20, 0, -20 }, LE = { 30, 0, 0 },
	RH = { 34, 0, 4 }, RK = { -22, 0, 0 }, RA = { -6, 0, 0 },
	LH = { -26, 0, -4 }, LK = { -22, 0, 0 }, LA = { 18, 0, 0 },
	G = { -82, -68, 82 },
}

-- ancora un passo con il braccio largo
A.walkOut = mix(A.walkL, {
	RS = { 14, -20, 74 }, RE = { 6, 0, 0 }, G = { -67, -10, -61 },
})

-- fermo di spalle, il braccio ancora largo
A.halt = {
	W = { 0, -10, 0 }, N = { -4, 8, 0 },
	RS = { 14, -20, 74 }, RE = { 6, 0, 0 }, LS = { -2, 0, -8 }, LE = { 12, 0, 0 },
	RH = { 6, 0, 6 }, RK = { -8, 0, 0 }, LH = { -6, 0, -6 }, LK = { -8, 0, 0 },
	G = { -46, 10, -76 },
}

-- la lama scende piano lungo il fianco
A.lower = {
	N = { -8, 0, 0 },
	RS = { 4, 0, 26 }, RE = { 6, 0, 0 }, LS = { 0, 0, -8 }, LE = { 10, 0, 0 },
	RH = { 2, 0, 6 }, RK = { -4, 0, 0 }, LH = { -2, 0, -6 }, LK = { -4, 0, 0 },
	G = { -40, -22, -21 },
}

-- il "click": testa china, il polso gira il filo
A.turnEdge = mix(A.lower, {
	N = { -18, 0, 0 }, RS = { 6, 0, 20 }, RE = { 12, 0, 0 },
	G = { -44, -28, 80 },
})

-- fine: sguardo alla neve, mano sinistra aperta
A.snowRest = {
	W = { 4, 0, 0 }, N = { 22, 14, 0 },
	RS = { 2, 0, 14 }, RE = { 8, 0, 0 }, LS = { 46, -8, -22 }, LE = { 62, 0, 0 },
	RH = { 2, 0, 6 }, RK = { -4, 0, 0 }, LH = { -2, 0, -6 }, LK = { -4, 0, 0 },
	G = { -34, -14, -11 },
}

-- BERSAGLIO ---------------------------------------------------------
-- trafitto al petto: il corpo si chiude attorno al colpo, le braccia volano avanti
T.pierceMid = {
	Ro = { 8, 0, 0 }, W = { -30, 0, 0 }, N = { -18, 0, 0 },
	RS = { 72, 0, 24 }, RE = { 20, 0, 0 }, LS = { 72, 0, -24 }, LE = { 20, 0, 0 },
	RH = { 22, 0, 6 }, RK = { -32, 0, 0 }, LH = { -24, 0, -6 }, LK = { -10, 0, 0 },
}

-- trafitto alla spalla: il busto ruota via
T.pierceHigh = {
	W = { 16, -42, 0 }, N = { 20, -18, 8 },
	RS = { -52, 0, 58 }, RE = { 30, 0, 0 }, LS = { 44, 0, -30 }, LE = { 52, 0, 0 },
	RH = { -18, 0, 8 }, RK = { -24, 0, 0 }, LH = { 20, 0, -8 }, LK = { -36, 0, 0 },
}

-- trafitto al ventre: piegato in due
T.pierceLow = {
	Ro = { -6, 0, 0 }, W = { -52, 0, 0 }, N = { -30, 0, 0 },
	RS = { 50, 40, 0 }, RE = { 92, 0, 0 }, LS = { 50, -40, 0 }, LE = { 92, 0, 0 },
	RH = { 42, 0, 8 }, RK = { -72, 0, 0 }, RA = { 20, 0, 0 },
	LH = { 30, 0, -8 }, LK = { -62, 0, 0 }, LA = { 22, 0, 0 },
}

-- le gambe cedono: un ginocchio a terra
T.legCut = {
	Ro = { -8, 0, 0 }, W = { -26, 14, 0 }, N = { 16, 0, 0 },
	RS = { 40, 0, 30 }, RE = { 30, 0, 0 }, LS = { 60, 0, -30 }, LE = { 20, 0, 0 },
	RH = { 90, 0, 8 }, RK = { -98, 0, 0 }, RA = { 12, 0, 0 },
	LH = { 10, 0, -6 }, LK = { -94, 0, 0 }, LA = { -30, 0, 0 },
}

-- congelato: mezzo rialzato, si volta a guardare indietro, un braccio teso
T.frozen = {
	Ro = { -4, 0, 0 }, W = { -10, 52, 0 }, N = { 6, 44, 0 },
	RS = { 104, 34, 0 }, RE = { 84, 0, 0 }, LS = { -34, 0, -74 }, LE = { 14, 0, 0 },
	RH = { 70, 0, 8 }, RK = { -84, 0, 0 }, RA = { 8, 0, 0 },
	LH = { 4, 0, -8 }, LK = { -70, 0, 0 }, LA = { -24, 0, 0 },
}

M.PoseLibrary = { A = A, T = T }

---------------------------------------------------------------------
-- TRACCE POSE
---------------------------------------------------------------------
M.AttackerPoses = {
	{ t = 0.00, p = A.idle },
	{ t = 0.50, p = A.exhale, e = "sineInOut" },
	{ t = B.condense, p = A.gather, e = "sineInOut" },
	{ t = 1.08, p = A.gather },
	{ t = B.stance, p = A.point, e = "quartOut" },
	{ t = 1.70, p = A.point },
	{ t = 1.85, p = A.chamber, e = "quadOut" },
	{ t = B.t1, p = A.thrustMid, e = "quadIn" },
	{ t = 2.26, p = A.thrustMid },
	{ t = 2.46, p = A.chamber, e = "quadInOut" },
	{ t = 2.54, p = A.chamber },
	{ t = B.t2, p = A.thrustHigh, e = "quadIn" },
	{ t = 2.92, p = A.thrustHigh },
	{ t = 3.12, p = A.recover, e = "quadInOut" },
	{ t = 3.21, p = A.recover },
	{ t = B.t3, p = A.thrustLow, e = "quadIn" },
	{ t = 3.66, p = A.thrustLow },
	{ t = 3.90, p = A.slideWind, e = "quadInOut" },
	{ t = B.slideGo, p = A.slideWind },
	{ t = B.sweep, p = A.slideCut, e = "quadIn" },
	{ t = 4.30, p = A.slideCut },
	{ t = B.slideEnd, p = A.slideStop, e = "quadOut" },
	{ t = 4.82, p = A.slideStop },
	{ t = B.raise + 0.12, p = A.raise, e = "sineInOut" },
	{ t = 5.27, p = A.raise },
	{ t = B.plant, p = A.plant, e = "cubicIn" },
	{ t = 6.10, p = A.plant },
	{ t = 6.32, p = A.pull, e = "sineInOut" },
	{ t = B.walk, p = A.low, e = "sineInOut" },
	{ t = 6.64, p = A.walkR, e = "sineInOut" },
	{ t = 7.02, p = A.walkL, e = "sineInOut" },
	{ t = 7.40, p = A.walkR, e = "sineInOut" },
	{ t = 7.66, p = A.drawWind, e = "sineInOut" },
	{ t = B.draw, p = A.drawCut, e = "quadIn" },
	{ t = 7.92, p = A.drawCut },
	{ t = 8.14, p = A.walkL, e = "sineInOut" },
	{ t = B.halt, p = A.halt, e = "sineInOut" },
	{ t = 8.45, p = A.halt },
	{ t = 8.95, p = A.lower, e = "sineInOut" },
	{ t = B.zero - 0.05, p = A.lower },
	{ t = B.zero, p = A.turnEdge, e = "quartOut" },
	{ t = 9.55, p = A.turnEdge },
	{ t = 10.05, p = A.snowRest, e = "sineInOut" },
	{ t = B.finish, p = A.snowRest },
}

M.TargetPoses = {
	{ t = 0.00, p = T.idle },
	{ t = 0.95, p = T.idle },
	{ t = 1.25, p = T.guard, e = "backOut" },
	{ t = B.t1 - 0.02, p = T.guard },
	{ t = B.t1, p = T.pierceMid, e = "linear" },
	{ t = 2.30, p = T.pierceMid },
	{ t = 2.52, p = T.stagger, e = "quadOut" },
	{ t = B.t2 - 0.02, p = T.stagger },
	{ t = B.t2, p = T.pierceHigh, e = "linear" },
	{ t = 2.95, p = T.pierceHigh },
	{ t = 3.18, p = T.stagger, e = "quadOut" },
	{ t = B.t3 - 0.02, p = T.stagger },
	{ t = B.t3, p = T.pierceLow, e = "linear" },
	{ t = B.sweep - 0.02, p = T.pierceLow },
	{ t = B.sweep + 0.10, p = T.legCut, e = "quadIn" },
	{ t = 4.90, p = T.legCut },
	{ t = B.prison - 0.04, p = T.frozen, e = "sineInOut" },
	{ t = B.zero - 0.01, p = T.frozen },
	{ t = B.zero, p = T.blast, e = "linear" },
	{ t = 9.42, p = T.blast },
	{ t = 9.80, p = T.lying, e = "quadIn" },
	{ t = B.finish, p = T.lying },
}

---------------------------------------------------------------------
-- TRACCE RADICE  (pos = {x, y, z} stage, rot = {beccheggio, imbardata, rollio} gradi)
---------------------------------------------------------------------
M.AttackerRoot = {
	{ t = 0.00, pos = START, rot = { 0, 0, 0 } },
	{ t = 1.84, pos = START, rot = { 0, 0, 0 } },
	{ t = B.t1, pos = { 0.3, 0, 7.6 }, rot = { 0, 0, 0 }, e = "quadIn" },
	{ t = 2.26, pos = { 0.3, 0, 7.5 }, rot = { 0, 0, 0 } },
	{ t = 2.46, pos = { -0.9, 0, 9.4 }, rot = { 0, -4, 0 }, e = "quadOut" },
	{ t = 2.54, pos = { -0.9, 0, 9.4 }, rot = { 0, -4, 0 } },
	{ t = B.t2, pos = { -0.5, 0, 6.6 }, rot = { 0, -4, 0 }, e = "quadIn" },
	{ t = 2.92, pos = { -0.5, 0, 6.5 }, rot = { 0, -4, 0 } },
	{ t = 3.12, pos = { 0.8, 0, 8.8 }, rot = { 0, 4, 0 }, e = "quadOut" },
	{ t = 3.21, pos = { 0.8, 0, 8.8 }, rot = { 0, 4, 0 } },
	{ t = B.t3, pos = { 0.6, 0, 6.4 }, rot = { 0, 4, 0 }, e = "quadIn" },
	{ t = 3.66, pos = { 0.6, 0, 6.3 }, rot = { 0, 4, 0 } },
	{ t = 3.90, pos = { SLIDE_X, 0, 8.2 }, rot = { 0, 0, 0 }, e = "quadOut" },
	{ t = B.slideGo, pos = { SLIDE_X, 0, 8.2 }, rot = { 0, 0, 0 } },
	{ t = B.sweep, pos = { SLIDE_X, 0, -2.0 }, rot = { 0, 0, 0 }, e = "quadIn" },
	{ t = 4.30, pos = { SLIDE_X, 0, -6.4 }, rot = { 0, 30, 0 } },
	{ t = B.slideEnd, pos = { 0.6, 0, -9.0 }, rot = { 0, 180, 0 }, e = "quartOut" },
	{ t = B.walk, pos = { 0.6, 0, -9.0 }, rot = { 0, 180, 0 } },
	{ t = 7.40, pos = { 1.6, 0, -4.2 }, rot = { 0, 180, 0 } },
	{ t = B.draw, pos = { 1.6, 0, -2.3 }, rot = { 0, 180, 0 } },
	{ t = 8.14, pos = { 1.6, 0, 0.4 }, rot = { 0, 180, 0 } },
	{ t = B.halt, pos = { 1.6, 0, 1.6 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = B.finish, pos = M.EndAttacker, rot = { 0, 180, 0 } },
}

M.TargetRoot = {
	{ t = 0.00, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 0.95, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 1.25, pos = { 0, 0, -0.5 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = B.t1, pos = { 0, 0, -0.5 }, rot = { 0, 180, 0 } },
	{ t = 2.12, pos = { 0, 0, -1.0 }, rot = { 0, 180, 0 }, e = "expoOut" },
	{ t = B.t2, pos = { 0, 0, -1.0 }, rot = { 0, 180, 0 } },
	{ t = 2.80, pos = { 0.25, 0, -1.6 }, rot = { 0, 168, -4 }, e = "expoOut" },
	{ t = B.t3, pos = { 0.25, 0, -1.6 }, rot = { 0, 172, 0 } },
	{ t = 3.50, pos = { 0, 0, -2.3 }, rot = { 0, 180, 0 }, e = "expoOut" },
	{ t = B.finish, pos = PRISON, rot = { 0, 180, 0 } },
}

---------------------------------------------------------------------
-- CAMERA (provvisoria)
---------------------------------------------------------------------
M.Camera = {
	{ t = 0.00, pos = { 20, 4, 4 }, look = { 0, 2.6, 3 }, fov = 50 },
	{ t = B.finish, pos = { 20, 4, 4 }, look = { 0, 2.6, 3 }, fov = 50 },
}

M.Events = {
	{ t = B.condense, name = "swordAppear" },
}
M.Impact = {}

return Kit.finalize(M)
