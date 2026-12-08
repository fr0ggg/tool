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
	raise = 5.18, -- spada in alto, impugnata al contrario
	plant = 5.35, -- la spada entra nel terreno
	prison = 5.70, -- la prigione di cristallo si chiude
	stop = 6.05, -- il tempo si ferma
	walk = 6.50, -- cammina verso il bersaglio
	draw = 8.55, -- un taglio solo, passando
	halt = 9.15, -- si ferma di spalle
	zero = 9.90, -- zero assoluto: tutto va in frantumi
	dust = 10.30, -- polvere di diamante
	dissolve = 10.85, -- la spada torna nebbia
	release = 11.15,
	finish = 11.50,
}
M.Beats = B
M.Duration = B.finish

M.StartZ = 14
local START = { 0, 0, 14 }
local PRISON = { 0, 0, -2.3 } -- dove il bersaglio resta congelato
local LANE_X = 3.2 -- la corsia di ghiaccio della scivolata
local WALK_X = 3.6 -- la linea della camminata (fuori dai cristalli della prigione)
local STOP = { WALK_X, 0, -12.5 } -- dove frena, e dove pianta la spada
local STOP_YAW = Kit.faceYaw(STOP[1], STOP[3], PRISON[1], PRISON[3]) -- li' guarda il bersaglio
M.PrisonPoint = PRISON
M.PlantPoint = { 1.6, 0, -8.4 } -- dove la lama entra nel terreno
M.LaneX = LANE_X
M.EndAttacker = { WALK_X, 0, 1.8 }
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
	Off = { 0, 0.10, 0 },
}

-- la nebbia si raccoglie nel palmo: mano destra avanti, sinistra sopra
A.gather = {
	Ro = { -2, 0, 0 }, W = { -6, 0, 0 }, N = { -18, 0, 0 },
	RS = { 54, 6, 6 }, RE = { 48, 0, 0 }, LS = { 62, -22, 0 }, LE = { 66, 0, 0 },
	RH = { 10, 0, 7 }, RK = { -18, 0, 0 }, LH = { -8, 0, -7 }, LK = { -14, 0, 0 },
	G = { -77, -11, 8 },
	Off = { 0, 0.10, 0 },
}

-- guardia: di fianco, braccio teso, la punta guarda il bersaglio
A.point = {
	Ro = { -4, 0, 0 }, W = { -2, 36, 0 }, N = { 4, -32, 0 },
	RS = { 84, -32, 0 }, RE = { 8, 0, 0 }, LS = { -34, 0, -26 }, LE = { 62, 0, 0 },
	RH = { 40, 0, 6 }, RK = { -44, 0, 0 }, RA = { 4, 0, 0 },
	LH = { -22, 0, -12 }, LK = { -6, 0, 0 }, LA = { 26, 0, 0 },
	G = { -85, -48, 47 },
	Off = { 0, -0.13, 0 },
}

-- carica dell'affondo: elsa tirata indietro accanto al viso, lama orizzontale, la sinistra mira
A.chamber = {
	Ro = { 2, 0, 0 }, W = { 2, -22, 0 }, N = { 0, 20, 0 },
	RS = { 110, -40, 0 }, RE = { 110, 0, 0 }, LS = { 82, -12, 0 }, LE = { 10, 0, 0 },
	RH = { -24, 0, 8 }, RK = { -36, 0, 0 }, RA = { 20, 0, 0 },
	LH = { 36, 0, -6 }, LK = { -42, 0, 0 },
	G = { 21, 110, 142 },
	Off = { 0, -0.14, 0 },
}

-- affondo al petto: gamba destra piegata, sinistra tesa, braccio disteso
A.thrustMid = {
	Ro = { -18, 0, 0 }, W = { -8, 30, 0 }, N = { 22, -26, 0 },
	RS = { 98, -26, 0 }, RE = { 2, 0, 0 }, LS = { -62, 0, -22 }, LE = { 12, 0, 0 },
	RH = { 80, 0, 4 }, RK = { -62, 0, 0 },
	LH = { -24, 0, -4 }, LK = { -4, 0, 0 }, LA = { 28, 0, 0 },
	G = { -74, -19, 16 },
	Off = { 0, -0.36, 0 },
}

-- affondo alto: stavolta avanza la gamba sinistra, la punta sale
A.thrustHigh = {
	Ro = { -10, 0, 0 }, W = { 2, 34, 0 }, N = { 12, -30, 0 },
	RS = { 120, -28, 0 }, RE = { 2, 0, 0 }, LS = { -40, 0, -40 }, LE = { 40, 0, 0 },
	RH = { -32, 0, 4 }, RK = { -4, 0, 0 }, RA = { 28, 0, 0 },
	LH = { 72, 0, -4 }, LK = { -60, 0, 0 }, LA = { 4, 0, 0 },
	G = { -81, -148, 151 },
	Off = { 0, -0.36, 0 },
}

-- affondo basso: l'allungo piu' profondo, il busto quasi a terra
A.thrustLow = {
	Ro = { -36, 0, 0 }, W = { -14, 28, 0 }, N = { 42, -24, 0 },
	RS = { 104, -26, 0 }, RE = { 2, 0, 0 }, LS = { 26, 0, -34 }, LE = { 16, 0, 0 },
	RH = { 111, 0, 4 }, RK = { -80, 0, 0 }, RA = { 10, 0, 0 },
	LH = { -14, 0, -4 }, LK = { -4, 0, 0 }, LA = { 36, 0, 0 },
	G = { -68, -14, 8 },
	Off = { 0, -0.50, 0 },
}

-- rientro: dritto, piedi vicini, elsa al fianco, punta sempre avanti
A.recover = {
	W = { 0, -14, 0 }, N = { 0, 12, 0 },
	RS = { -22, 0, 16 }, RE = { 84, 0, 0 }, LS = { 22, -10, -8 }, LE = { 58, 0, 0 },
	RH = { 14, 0, 5 }, RK = { -22, 0, 0 }, LH = { -8, 0, -5 }, LK = { -16, 0, 0 },
	G = { -56, 12, -25 },
	Off = { 0, 0.10, 0 },
}

-- prima della scivolata: accovacciato, lama distesa dietro a destra
A.slideWind = {
	Ro = { -18, 0, 0 }, W = { -18, -30, 0 }, N = { 30, 24, 0 },
	RS = { -34, 0, 46 }, RE = { 18, 0, 0 }, LS = { 66, 0, -10 }, LE = { 24, 0, 0 },
	RH = { 80, 0, 8 }, RK = { -110, 0, 0 }, RA = { 30, 0, 0 },
	LH = { 62, 0, -8 }, LK = { -100, 0, 0 }, LA = { 32, 0, 0 },
	G = { -63, -143, -11 },
	Off = { 0, -0.44, 0 },
}

-- scivolata: gamba sinistra tesa in avanti, ginocchio destro sul ghiaccio, la lama spazza a sinistra
A.slideCut = {
	Ro = { 14, 0, 0 }, W = { -16, 48, 0 }, N = { 4, -34, 0 },
	RS = { 66, 78, 0 }, RE = { 6, 0, 0 }, LS = { -30, 0, -40 }, LE = { 30, 0, 0 },
	RH = { 26, 0, 10 }, RK = { -124, 0, 0 },
	LH = { 52, 0, -6 }, LK = { -16, 0, 0 }, LA = { -10, 0, 0 },
	G = { -43, -65, 146 },
	Off = { 0, -0.57, 0 },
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
	Off = { 0, -0.55, 0 },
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
	Off = { 0, 0.06, 0 },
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
	Off = { 0, -0.64, 0 },
}

-- si rialza sfilando la lama dal ghiaccio
A.pull = {
	Ro = { -4, 0, 0 }, W = { -6, 8, 0 }, N = { 10, -6, 0 },
	RS = { 96, 10, 8 }, RE = { 44, 0, 0 }, LS = { 20, 0, -12 }, LE = { 30, 0, 0 },
	RH = { 30, 0, 8 }, RK = { -40, 0, 0 }, LH = { -10, 0, -8 }, LK = { -30, 0, 0 },
	G = { -13, -171, 173 },
	Off = { 0, 0.02, 0 },
}

-- guardia bassa: in piedi, una mano, la punta sfiora quasi il terreno
A.low = {
	W = { 0, 6, 0 }, N = { -2, -6, 0 },
	RS = { 16, -6, 12 }, RE = { 16, 0, 0 }, LS = { -4, 0, -8 }, LE = { 12, 0, 0 },
	RH = { 4, 0, 5 }, RK = { -6, 0, 0 }, LH = { -4, 0, -5 }, LK = { -6, 0, 0 },
	G = { -51, -12, -5 },
	Off = { 0, 0.07, 0 },
}

-- camminata lenta: passo destro
A.walkR = mix(A.low, {
	W = { 0, 12, 0 }, N = { -2, -10, 0 },
	LS = { 14, 0, -8 }, LE = { 16, 0, 0 },
	RH = { 30, 0, 4 }, RK = { -14, 0, 0 }, RA = { -8, 0, 0 },
	LH = { -22, 0, -4 }, LK = { -24, 0, 0 }, LA = { 18, 0, 0 },
	G = { -52, -21, 0 },
	Off = { 0, -0.08, 0 },
})

-- camminata lenta: passo sinistro
A.walkL = mix(A.low, {
	W = { 0, -4, 0 }, N = { -2, 4, 0 },
	LS = { -16, 0, -8 }, LE = { 10, 0, 0 },
	RH = { -22, 0, 4 }, RK = { -24, 0, 0 }, RA = { 18, 0, 0 },
	LH = { 30, 0, -4 }, LK = { -14, 0, 0 }, LA = { -8, 0, 0 },
	G = { -50, 3, -14 },
	Off = { 0, -0.08, 0 },
})

-- ... tra un passo e l'altro: la gamba destra passa avanti piegata
A.passR = mix(A.low, {
	W = { 0, 9, 0 }, N = { -2, -8, 0 },
	LS = { 4, 0, -8 }, LE = { 14, 0, 0 },
	RH = { 24, 0, 4 }, RK = { -52, 0, 0 }, RA = { 10, 0, 0 },
	LH = { -2, 0, -4 }, LK = { -4, 0, 0 }, LA = { 0, 0, 0 },
	Off = { 0, 0.04, 0 },
})

-- ... e la sinistra
A.passL = mix(A.low, {
	W = { 0, 1, 0 }, N = { -2, -2, 0 },
	LS = { -2, 0, -8 }, LE = { 12, 0, 0 },
	LH = { 24, 0, -4 }, LK = { -52, 0, 0 }, LA = { 10, 0, 0 },
	RH = { -2, 0, 4 }, RK = { -4, 0, 0 }, RA = { 0, 0, 0 },
	Off = { 0, 0.04, 0 },
})

-- il taglio si prepara camminando: lama al fianco sinistro, punta indietro
A.drawWind = {
	Ro = { -4, 0, 0 }, W = { -6, 40, 0 }, N = { 4, -52, 0 },
	RS = { 40, 70, 0 }, RE = { 50, 0, 0 }, LS = { 8, 0, -12 }, LE = { 60, 0, 0 },
	RH = { -20, 0, 4 }, RK = { -26, 0, 0 }, RA = { 16, 0, 0 },
	LH = { 32, 0, -4 }, LK = { -20, 0, 0 },
	G = { -69, 114, -13 },
	Off = { 0, -0.04, 0 },
}

-- ... a meta': la lama e' gia' uscita e passa davanti
A.drawMid = mix(A.drawWind, {
	W = { -6, 10, 0 }, N = { 4, -20, 0 }, RS = { 60, 40, 0 }, RE = { 30, 0, 0 }, G = { -72, -61, 157 },
})

-- il taglio: il braccio spazza tutto a destra, il passo continua
A.drawCut = {
	Ro = { -6, 0, 0 }, W = { -2, -20, 0 }, N = { 2, 12, 0 },
	RS = { 20, -10, 66 }, RE = { 4, 0, 0 }, LS = { -20, 0, -20 }, LE = { 30, 0, 0 },
	RH = { -22, 0, 4 }, RK = { -28, 0, 0 }, RA = { 18, 0, 0 },
	LH = { 34, 0, -4 }, LK = { -22, 0, 0 },
	G = { -68, -81, 96 },
	Off = { 0, -0.05, 0 },
}

-- fermo di spalle, il braccio ancora largo
A.halt = {
	W = { 0, -10, 0 }, N = { -4, 8, 0 },
	RS = { 14, -20, 74 }, RE = { 6, 0, 0 }, LS = { -2, 0, -8 }, LE = { 12, 0, 0 },
	RH = { 6, 0, 6 }, RK = { -8, 0, 0 }, LH = { -6, 0, -6 }, LK = { -8, 0, 0 },
	G = { -46, 10, -76 },
	Off = { 0, 0.09, 0 },
}

-- la lama scende piano lungo il fianco
A.lower = {
	N = { -8, 0, 0 },
	RS = { 4, 0, 26 }, RE = { 6, 0, 0 }, LS = { 0, 0, -8 }, LE = { 10, 0, 0 },
	RH = { 2, 0, 6 }, RK = { -4, 0, 0 }, LH = { -2, 0, -6 }, LK = { -4, 0, 0 },
	G = { -40, -22, -21 },
	Off = { 0, 0.06, 0 },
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
	Off = { 0, 0.06, 0 },
}

-- BERSAGLIO ---------------------------------------------------------
-- trafitto al petto: il corpo si chiude attorno al colpo, le braccia volano avanti
T.pierceMid = {
	Ro = { 8, 0, 0 }, W = { -30, 0, 0 }, N = { -18, 0, 0 },
	RS = { 72, 0, 24 }, RE = { 20, 0, 0 }, LS = { 72, 0, -24 }, LE = { 20, 0, 0 },
	RH = { 22, 0, 6 }, RK = { -32, 0, 0 }, LH = { -24, 0, -6 }, LK = { -10, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- trafitto alla spalla: il busto ruota via
T.pierceHigh = {
	W = { 16, -42, 0 }, N = { 20, -18, 8 },
	RS = { -52, 0, 58 }, RE = { 30, 0, 0 }, LS = { 44, 0, -30 }, LE = { 52, 0, 0 },
	RH = { -18, 0, 8 }, RK = { -24, 0, 0 }, LH = { 20, 0, -8 }, LK = { -36, 0, 0 },
	Off = { 0, 0.06, 0 },
}

-- trafitto al ventre: piegato in due
T.pierceLow = {
	Ro = { -6, 0, 0 }, W = { -52, 0, 0 }, N = { -30, 0, 0 },
	RS = { 50, 40, 0 }, RE = { 92, 0, 0 }, LS = { 50, -40, 0 }, LE = { 92, 0, 0 },
	RH = { 42, 0, 8 }, RK = { -72, 0, 0 }, RA = { 20, 0, 0 },
	LH = { 30, 0, -8 }, LK = { -62, 0, 0 }, LA = { 22, 0, 0 },
	Off = { 0, -0.12, 0 },
}

-- le gambe cedono: un ginocchio a terra
T.legCut = {
	Ro = { -8, 0, 0 }, W = { -26, 14, 0 }, N = { 16, 0, 0 },
	RS = { 40, 0, 30 }, RE = { 30, 0, 0 }, LS = { 60, 0, -30 }, LE = { 20, 0, 0 },
	RH = { 90, 0, 8 }, RK = { -98, 0, 0 }, RA = { 12, 0, 0 },
	LH = { 10, 0, -6 }, LK = { -94, 0, 0 }, LA = { -30, 0, 0 },
	Off = { 0, -0.66, 0 },
}

-- congelato: mezzo rialzato, si volta a guardare indietro, un braccio teso
T.frozen = {
	Ro = { -4, 0, 0 }, W = { -10, 52, 0 }, N = { 6, 44, 0 },
	RS = { 104, 34, 0 }, RE = { 84, 0, 0 }, LS = { 34, 0, -26 }, LE = { 44, 0, 0 },
	RH = { 70, 0, 8 }, RK = { -84, 0, 0 }, RA = { 8, 0, 0 },
	LH = { 4, 0, -8 }, LK = { -70, 0, 0 }, LA = { -24, 0, 0 },
	Off = { 0, -0.34, 0 },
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
	{ t = 1.72, p = A.point },
	{ t = 1.86, p = A.chamber, e = "quadOut" },
	-- tre affondi: scatto secco, poi fermo
	{ t = B.t1, p = A.thrustMid, e = "quadIn" },
	{ t = 2.28, p = A.thrustMid },
	{ t = 2.46, p = A.chamber, e = "quadInOut" },
	{ t = 2.54, p = A.chamber },
	{ t = B.t2, p = A.thrustHigh, e = "quadIn" },
	{ t = 2.94, p = A.thrustHigh },
	{ t = 3.12, p = A.recover, e = "quadInOut" },
	{ t = 3.22, p = A.recover },
	{ t = B.t3, p = A.thrustLow, e = "quadIn" },
	{ t = 3.66, p = A.thrustLow },
	-- scivolata sul ghiaccio
	{ t = 3.90, p = A.slideWind, e = "quadInOut" },
	{ t = B.slideGo, p = A.slideWind },
	{ t = 4.08, p = A.slideMid, e = "quadIn" },
	{ t = B.sweep, p = A.slideCut, e = "linear" },
	{ t = 4.30, p = A.slideCut },
	{ t = 4.46, p = A.slideTurn, e = "sineInOut" },
	{ t = B.slideEnd, p = A.slideStop, e = "quadOut" },
	{ t = 4.84, p = A.slideStop },
	-- la spada sale, si rovescia e viene piantata
	{ t = 5.00, p = A.lift, e = "sineInOut" },
	{ t = 5.10, p = A.flip, e = "linear" },
	{ t = B.raise, p = A.raise, e = "quadOut" },
	{ t = 5.27, p = A.raise },
	{ t = B.plant, p = A.plant, e = "cubicIn" },
	{ t = 6.12, p = A.plant },
	{ t = 6.36, p = A.pull, e = "sineInOut" },
	-- il tempo e' fermo: cammina
	{ t = B.walk, p = A.low, e = "sineInOut" },
	{ t = 6.60, p = A.passL, e = "linear" },
	{ t = 6.70, p = A.walkL, e = "linear" },
	{ t = 6.90, p = A.passR, e = "linear" },
	{ t = 7.10, p = A.walkR, e = "linear" },
	{ t = 7.30, p = A.passL, e = "linear" },
	{ t = 7.50, p = A.walkL, e = "linear" },
	{ t = 7.70, p = A.passR, e = "linear" },
	{ t = 7.90, p = A.walkR, e = "linear" },
	{ t = 8.10, p = A.passL, e = "linear" },
	{ t = 8.30, p = A.drawWind, e = "sineInOut" },
	{ t = 8.46, p = A.drawWind },
	-- un taglio solo
	{ t = 8.51, p = A.drawMid, e = "quadIn" },
	{ t = B.draw, p = A.drawCut, e = "linear" },
	{ t = 8.82, p = A.drawCut },
	{ t = B.halt, p = A.halt, e = "sineInOut" },
	{ t = 9.28, p = A.halt },
	{ t = 9.74, p = A.lower, e = "sineInOut" },
	{ t = B.zero - 0.06, p = A.lower },
	{ t = B.zero, p = A.turnEdge, e = "quartOut" },
	{ t = 10.40, p = A.turnEdge },
	{ t = 10.90, p = A.snowRest, e = "sineInOut" },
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
	{ t = 5.20, p = T.legCut },
	-- prova a rialzarsi e a voltarsi: il ghiaccio lo ferma a meta'
	{ t = B.prison - 0.06, p = T.frozen, e = "sineInOut" },
	-- resta congelato per tutti gli impact frame: salta via solo quando il ghiaccio esplode
	{ t = B.zero + 0.01, p = T.frozen },
	{ t = B.zero + 0.03, p = T.blast, e = "linear" },
	{ t = 10.16, p = T.blast },
	{ t = 10.42, p = T.lying, e = "quadIn" },
	{ t = B.finish, p = T.lying },
}

---------------------------------------------------------------------
-- TRACCE RADICE  (pos = {x, y, z} stage, rot = {beccheggio, imbardata, rollio} gradi)
---------------------------------------------------------------------
M.AttackerRoot = {
	{ t = 0.00, pos = START, rot = { 0, 0, 0 } },
	{ t = 1.86, pos = START, rot = { 0, 0, 0 } },
	{ t = B.t1, pos = { 0.3, 0, 7.6 }, rot = { 0, 0, 0 }, e = "quadIn" },
	{ t = 2.28, pos = { 0.3, 0, 7.5 }, rot = { 0, 0, 0 } },
	{ t = 2.46, pos = { -0.9, 0, 9.4 }, rot = { 0, -4, 0 }, e = "quadOut" },
	{ t = 2.54, pos = { -0.9, 0, 9.4 }, rot = { 0, -4, 0 } },
	{ t = B.t2, pos = { -0.5, 0, 6.6 }, rot = { 0, -4, 0 }, e = "quadIn" },
	{ t = 2.94, pos = { -0.5, 0, 6.5 }, rot = { 0, -4, 0 } },
	{ t = 3.12, pos = { 0.8, 0, 8.8 }, rot = { 0, 4, 0 }, e = "quadOut" },
	{ t = 3.22, pos = { 0.8, 0, 8.8 }, rot = { 0, 4, 0 } },
	{ t = B.t3, pos = { 0.6, 0, 6.4 }, rot = { 0, 4, 0 }, e = "quadIn" },
	{ t = 3.66, pos = { 0.6, 0, 6.3 }, rot = { 0, 4, 0 } },
	-- un passo di lato fino alla corsia, poi la scivolata a tutta velocita'
	{ t = 3.90, pos = { LANE_X, 0, 8.2 }, rot = { 0, 0, 0 }, e = "quadOut" },
	{ t = B.slideGo, pos = { LANE_X, 0, 8.2 }, rot = { 0, 0, 0 } },
	{ t = B.sweep, pos = { LANE_X, 0, -2.0 }, rot = { 0, 0, 0 } },
	{ t = 4.30, pos = { LANE_X + 0.1, 0, -8.6 }, rot = { 0, 25, 0 } },
	{ t = B.slideEnd, pos = STOP, rot = { 0, STOP_YAW, 0 }, e = "quartOut" },
	{ t = 6.12, pos = STOP, rot = { 0, STOP_YAW, 0 } },
	{ t = 6.55, pos = STOP, rot = { 0, 180, 0 }, e = "sineInOut" },
	-- la camminata: dritta, a velocita' costante
	{ t = 8.30, pos = { WALK_X, 0, -6.2 }, rot = { 0, 180, 0 } },
	{ t = 8.46, pos = { WALK_X, 0, -5.9 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = B.draw, pos = { WALK_X, 0, -4.2 }, rot = { 0, 180, 0 }, e = "quadIn" },
	{ t = 8.82, pos = { WALK_X, 0, 1.2 }, rot = { 0, 180, 0 }, e = "quartOut" },
	{ t = B.halt, pos = M.EndAttacker, rot = { 0, 180, 0 }, e = "sineInOut" },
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
	{ t = 3.50, pos = PRISON, rot = { 0, 180, 0 }, e = "expoOut" },
	{ t = B.zero + 0.02, pos = PRISON, rot = { 0, 180, 0 } },
	{ t = 10.14, pos = { 0, 1.5, -3.1 }, rot = { 38, 180, 0 }, e = "quadOut" },
	{ t = 10.42, pos = M.EndTarget, rot = { 90, 180, 0 }, e = "quadIn" },
	{ t = B.finish, pos = M.EndTarget, rot = { 90, 180, 0 } },
}

---------------------------------------------------------------------
-- CAMERA  (pos stage; look = punto fisso  oppure  follow = "A"/"T" + lo = offset)
-- e = "hold" significa stacco netto su quel keyframe.
-- Calma, simmetrica, ottiche lunghe: i movimenti sono lente carrellate.
---------------------------------------------------------------------
M.Camera = {
	-- frontale sull'attaccante: la brina si allarga ai suoi piedi
	{ t = 0.00, pos = { 0, 3.8, 4.4 }, look = { 0, 2.6, 14 }, fov = 56 },
	{ t = 0.84, pos = { 0, 3.5, 5.0 }, look = { 0, 2.7, 14 }, fov = 54, e = "sineInOut" },
	-- di profilo: la lama si condensa dall'elsa alla punta
	{ t = 0.85, pos = { 15, 3.0, 10.4 }, look = { 0.8, 3.4, 10.8 }, fov = 44, e = "hold" },
	{ t = 1.34, pos = { 14.4, 3.0, 10.2 }, look = { 0.8, 3.4, 10.6 }, fov = 42, e = "sineInOut" },
	-- profilo largo e simmetrico: la guardia
	{ t = 1.35, pos = { 22, 3.0, 6.8 }, look = { 0, 2.8, 6.8 }, fov = 36, e = "hold" },
	{ t = 1.93, pos = { 21, 3.0, 6.8 }, look = { 0, 2.8, 6.8 }, fov = 35, e = "sineInOut" },
	-- primo affondo: di profilo, piu' vicino
	{ t = 1.94, pos = { 13.5, 2.5, 3.8 }, look = { 0, 2.7, 3.4 }, fov = 40, e = "hold" },
	{ t = 2.45, pos = { 13.0, 2.5, 3.6 }, look = { 0, 2.7, 3.4 }, fov = 39, e = "sineInOut" },
	-- secondo affondo: da dietro la spalla del bersaglio, la punta viene verso di noi
	{ t = 2.46, pos = { -4.2, 4.9, -10.8 }, look = { -0.6, 3.3, 5 }, fov = 40, e = "hold" },
	{ t = 3.11, pos = { -4.0, 4.8, -10.4 }, look = { -0.6, 3.3, 5 }, fov = 38, e = "sineInOut" },
	-- terzo affondo: dal basso, dall'altro lato
	{ t = 3.12, pos = { -13.5, 0.9, 2.8 }, look = { 0, 2.3, 2.4 }, fov = 44, e = "hold" },
	{ t = 3.66, pos = { -13.0, 0.9, 2.6 }, look = { 0, 2.2, 2.2 }, fov = 42, e = "sineInOut" },
	-- dall'alto: la corsia di ghiaccio
	{ t = 3.67, pos = { 13, 13, 16 }, look = { 2.4, 0.5, 3.0 }, fov = 50, e = "hold" },
	{ t = 4.12, pos = { 12.5, 12.5, 15 }, look = { 2.2, 0.5, 1.5 }, fov = 48, e = "sineInOut" },
	-- raso terra, di fronte al bersaglio: il taglio alle gambe
	{ t = 4.13, pos = { -3.6, 0.7, 8.0 }, look = { 1.2, 1.5, -2.3 }, fov = 46, e = "hold" },
	{ t = 4.30, pos = { -3.8, 0.7, 8.2 }, look = { 1.3, 1.4, -2.6 }, fov = 46 },
	-- dietro l'attaccante che frena e si volta
	{ t = 4.31, pos = { 14, 2.8, -17 }, look = { 1.0, 2.0, -7 }, fov = 42, e = "hold" },
	{ t = 5.04, pos = { 13.5, 2.7, -16.6 }, look = { 1.2, 2.2, -7.5 }, fov = 40, e = "sineInOut" },
	-- di fianco: la spada scende nel terreno
	{ t = 5.05, pos = { -10.4, 1.4, -14.8 }, look = { 2.9, 3.6, -10.4 }, fov = 46, e = "hold" },
	{ t = 5.34, pos = { -10.0, 1.3, -14.6 }, look = { 2.9, 3.0, -10.2 }, fov = 44, e = "sineInOut" },
	-- largo: l'onda di cristalli corre fino al bersaglio
	{ t = 5.36, pos = { -16, 5.8, -9.0 }, look = { 1.2, 1.8, -7.2 }, fov = 42, e = "hold" },
	{ t = 5.69, pos = { -14.5, 5.0, -7.0 }, look = { 0.6, 2.2, -4.8 }, fov = 40, e = "sineInOut" },
	-- tre quarti: la prigione chiusa
	{ t = 5.71, pos = { -7.5, 2.6, 9.5 }, look = { 0, 3.6, -2.3 }, fov = 44, e = "hold" },
	{ t = 6.04, pos = { -7.2, 2.6, 9.0 }, look = { 0, 3.6, -2.3 }, fov = 43, e = "sineInOut" },
	-- il tempo si ferma: frontale, simmetrica, una carrellata lentissima
	{ t = 6.05, pos = { 0, 3.2, 14.0 }, look = { 0, 3.4, -2.3 }, fov = 38, e = "hold" },
	{ t = 7.08, pos = { 0, 3.1, 11.5 }, look = { 0, 3.4, -2.3 }, fov = 36, e = "sineInOut" },
	-- la camminata: ottica lunga, la camera lo accompagna
	{ t = 7.09, pos = { 26, 2.4, -9.6 }, follow = "A", lo = { 0, 0.2, 1.0 }, fov = 32, e = "hold" },
	{ t = 8.29, pos = { 26, 2.4, -5.4 }, follow = "A", lo = { 0, 0.2, 1.0 }, fov = 32 },
	-- il taglio: di tre quarti, lui a destra, la prigione a sinistra
	{ t = 8.30, pos = { 7.6, 1.6, 12.5 }, look = { 1.6, 2.9, -3.2 }, fov = 40, e = "hold" },
	{ t = 8.54, pos = { 7.5, 1.6, 12.3 }, look = { 1.6, 2.9, -3.2 }, fov = 40 },
	{ t = 9.14, pos = { 8.2, 1.7, 15.5 }, look = { 2.2, 2.9, -1.0 }, fov = 40, e = "sineInOut" },
	-- di spalle al bersaglio: lui in primo piano a destra, la prigione dietro a sinistra
	{ t = 9.15, pos = { -8.0, 2.6, 16.5 }, look = { 1.5, 3.0, 0 }, fov = 36, e = "hold" },
	{ t = 9.90, pos = { -7.6, 2.6, 15.6 }, look = { 1.5, 3.0, 0 }, fov = 36, e = "sineInOut" },
	-- zero assoluto: largo, tutto va in frantumi
	{ t = 9.91, pos = { -11, 4.6, 13 }, look = { 0.8, 3.0, -1.5 }, fov = 50, e = "hold" },
	{ t = 10.29, pos = { -12, 4.9, 14 }, look = { 0.8, 2.6, -1.5 }, fov = 52, e = "quartOut" },
	-- polvere di diamante: lui guarda la neve, il bersaglio e' a terra dietro
	{ t = 10.30, pos = { 0.8, 2.0, 19.5 }, look = { 2.0, 2.6, 0 }, fov = 38, e = "hold" },
	{ t = 11.14, pos = { 1.0, 2.0, 18.3 }, look = { 2.0, 2.6, 0 }, fov = 37, e = "sineInOut" },
	{ t = B.finish, pos = { 1.0, 2.0, 18.3 }, look = { 2.0, 2.6, 0 }, fov = 37 },
}

---------------------------------------------------------------------
-- EVENTI  (i nomi sono le funzioni di Scenes/ZeroAssoluto, o quelle comuni del Director)
-- Dopo ogni colpo con gli impact frame c'e' un evento 0.02 s piu' tardi: parte
-- quando l'hitstop e' finito, cosi' gli effetti nel mondo si vedono tutti.
---------------------------------------------------------------------
M.Events = {
	{ t = 0.02, name = "coldOpen" },
	{ t = B.frost, name = "frostRing" },
	{ t = 0.60, name = "mistGather" },
	{ t = B.condense, name = "condense", impact = "condense" },
	{ t = B.stance, name = "stanceSet" },
	{ t = 1.70, name = "glint", size = 5, color = "Edge", pitch = 2.1 },

	{ t = 1.88, name = "trailOn" },
	{ t = B.t1, name = "thrust", index = 1, impact = "pierce1", hit = 0.08 },
	{ t = B.t1 + 0.02, name = "iceBloom", index = 1 },
	{ t = 2.20, name = "trailOff" },
	{ t = 2.55, name = "trailOn" },
	{ t = B.t2, name = "thrust", index = 2, impact = "pierce2", hit = 0.08 },
	{ t = B.t2 + 0.02, name = "iceBloom", index = 2 },
	{ t = 2.86, name = "trailOff" },
	{ t = 3.23, name = "trailOn" },
	{ t = B.t3, name = "thrust", index = 3, impact = "pierce3", hit = 0.12 },
	{ t = B.t3 + 0.02, name = "iceBloom", index = 3 },
	{ t = 3.56, name = "trailOff" },

	{ t = 3.72, name = "slideCharge" },
	{ t = B.slideGo, name = "slideStart" },
	{ t = 3.97, name = "ghost", who = "A", color = "Edge", dur = 0.14 },
	{ t = 4.05, name = "trailOn" },
	{ t = B.sweep, name = "sweepCut", impact = "sweep", hit = 0.12 },
	{ t = B.sweep + 0.02, name = "footIce" },
	{ t = 4.28, name = "trailOff" },
	{ t = B.slideEnd, name = "slideStop" },

	{ t = 5.02, name = "plantRaise" },
	{ t = 5.28, name = "trailOn" },
	{ t = B.plant, name = "plantHit" },
	{ t = 5.42, name = "trailOff" },
	{ t = B.prison, name = "prisonClose", impact = "prison", hit = 0.15 },
	{ t = B.prison + 0.02, name = "prisonSeal" },

	{ t = B.stop, name = "timeStop" },
	{ t = 6.24, name = "pullFree" },
	{ t = 6.70, name = "step" },
	{ t = 7.10, name = "step" },
	{ t = 7.50, name = "step" },
	{ t = 7.90, name = "step" },
	{ t = 8.30, name = "step" },
	{ t = 8.38, name = "glint", size = 4, color = "Core", pitch = 2.4 },
	{ t = 8.47, name = "trailOn" },
	{ t = 8.50, name = "ghost", who = "A", color = "Core", dur = 0.45 },
	{ t = B.draw, name = "drawCut", impact = "draw", hit = 0.15 },
	{ t = B.draw + 0.02, name = "drawLine" },
	{ t = 8.63, name = "ghost", who = "A", color = "Edge", dur = 0.45 },
	{ t = 8.76, name = "trailOff" },
	{ t = B.halt, name = "step", halt = true },
	{ t = 9.34, name = "lowerBlade" },

	{ t = B.zero, name = "absoluteZero", impact = "zero", hit = 0.30 },
	{ t = B.zero + 0.02, name = "shatter" },
	{ t = B.zero + 0.16, name = "domeWave" },
	{ t = B.dust, name = "diamondDust" },
	{ t = B.dissolve, name = "swordMelt" },
	{ t = B.release, name = "cameraRelease" },
	{ t = B.release + 0.02, name = "frostFade" },
}

---------------------------------------------------------------------
-- IMPACT FRAMES - disegnati a mano, un frame alla volta (1 tick = 1/60 s).
-- Stile di questa mossa: freddo e geometrico. Carta "brina" e china blu notte,
-- cerchi concentrici, linee dritte nella direzione dell'affondo, crepe cristalline.
-- I frame "congelati" (boil 0.4) sono fermi quasi del tutto: e' il tempo che si ferma.
---------------------------------------------------------------------
local Seq = {}

-- 0) la lama si condensa (nessun colpo: e' un battito di ciglia)
Seq.condense = {
	focus = "A",
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		streaks = { { 0.40, -0.10, 17, 0.6, 0.010, "edge" } },
		rings = { { 0.13, -0.02, 0.09, 0.006, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.05, roll = 0 },
	},
	{
		n = 3, bg = "white", tint = "frost", fig = "deep", boil = 0.8,
		lines = { angle = 90, n = 18, seed = 3, w = 0.004, col = "deep", gap = 0.34, len = 1.0 },
		ink = { { 0.40, -0.10, 17, 0.6, 0.016, "deep", 4 } },
		rings = { { 0.13, -0.02, 0.15, 0.005, "deep" }, { 0.13, -0.02, 0.28, 0.003, "hot" } },
		dots = { { -0.5, 0.3, 0.6, 0.3, 0, 0.05, 0.012, "hot" } },
		cam = { dx = 0, dy = -0.1, zoom = 1.1, roll = 0 },
	},
	{ n = 1, bg = "tone", flash = { "edge", 0.3 } },
}

-- 1) primo affondo, visto di profilo: una riga orizzontale che passa da parte a parte
Seq.pierce1 = {
	focus = "T",
	{
		n = 1, bg = "white", fig = "black",
		streaks = { { -0.5, -0.02, 0, 3.2, 0.016, "black" } },
		cam = { dx = 0, dy = 0, zoom = 1.08, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, -0.02, 0, 3.8, 0.012, "edge" }, { 0, -0.02, 0, 3.8, 0.004, "white" } },
		rings = { { 0, -0.02, 0.10, 0.008, "white" }, { 0, -0.02, 0.19, 0.004, "edge" } },
		cam = { dx = 0.2, dy = 0, zoom = 1.14, roll = 0 },
	},
	{
		-- tavola: carta fredda, china blu, linee di velocita' orizzontali (4 tick)
		n = 4, bg = "white", tint = "frost", fig = "deep", boil = 0.9,
		lines = { angle = 0, n = 30, seed = 7, w = 0.005, col = "deep", gap = 0.2, len = 1.5 },
		ink = { { -0.3, -0.02, 0, 2.6, 0.03, "deep", 5 } },
		rings = { { 0, -0.02, 0.14, 0.006, "deep" }, { 0, -0.02, 0.26, 0.004, "deep", -50, 50 }, { 0, -0.02, 0.26, 0.004, "deep", 130, 230 } },
		hatch = { { 0.5, 0.3, 0.5, 0.24, 20, 11, 2, "deep", 0.004 } },
		dots = { { 0.25, -0.02, 0.5, 0.3, 0, 0.045, 0.012, "hot" } },
		cam = { dx = -0.2, dy = 0, zoom = 1.18, roll = 1 },
	},
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0.3, -0.02, 0, 1.8, 0.006, "white" } },
		rings = { { 0, -0.02, 0.16, 0.010, "edge" }, { 0, -0.02, 0.30, 0.005, "edge" }, { 0, -0.02, 0.46, 0.003, "white" } },
		cam = { dx = 0.1, dy = 0, zoom = 1.1, roll = 0 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.25 } },
}

-- 2) secondo affondo, visto da dietro il bersaglio: la punta viene verso la camera
Seq.pierce2 = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		rays = { n = 18, seed = 31, r0 = 0.12, r1 = 1.6, w = 0.012, col = "white" },
		rings = { { 0, -0.1, 0.07, 0.010, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.1, roll = 0 },
	},
	{
		n = 4, bg = "white", tint = "frost", fig = "deep", boil = 0.9,
		rays = { n = 44, seed = 32, r0 = 0.30, r1 = 1.8, w = 0.006, col = "deep" },
		rings = { { 0, -0.1, 0.12, 0.007, "deep" }, { 0, -0.1, 0.22, 0.005, "deep" }, { 0, -0.1, 0.36, 0.003, "hot" } },
		hatch = { { -0.6, 0.3, 0.45, 0.24, 60, 10, 4, "deep", 0.004 } },
		cam = { dx = 0, dy = -0.1, zoom = 1.2, roll = -2 },
	},
	{
		n = 1, bg = "black", fig = "white",
		rings = { { 0, -0.1, 0.30, 0.012, "edge" } },
		blobs = { { 0, -0.1, 0.05, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.14, roll = 1 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.2 } },
}

-- 3) terzo affondo, il piu' profondo: dal basso, la riga scende verso sinistra (lunga)
Seq.pierce3 = {
	focus = "T",
	{
		n = 1, bg = "white", fig = "black",
		streaks = { { 0.5, -0.07, 8, 3.0, 0.02, "black" } },
		cam = { dx = 0, dy = 0, zoom = 1.08, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "hot",
		streaks = { { 0, 0, 8, 3.8, 0.012, "edge" }, { 0, 0, 8, 3.8, 0.004, "white" } },
		rings = { { 0, 0, 0.12, 0.008, "white" } },
		cam = { dx = -0.3, dy = 0, zoom = 1.16, roll = 2 },
	},
	{
		-- tavola di manga tenuta 5 tick
		n = 5, bg = "white", tint = "frost", fig = "deep", boil = 1.0,
		lines = { angle = 8, n = 36, seed = 9, w = 0.005, col = "deep", gap = 0.18, len = 1.6 },
		ink = { { 0.25, -0.035, 8, 2.8, 0.035, "deep", 11 } },
		rings = { { 0, 0, 0.15, 0.006, "deep" }, { -0.02, 0, 0.28, 0.004, "deep", 100, 260 } },
		hatch = { { -0.55, 0.32, 0.5, 0.24, -30, 12, 4, "deep", 0.004 }, { 0.62, -0.34, 0.4, 0.2, -30, 9, 6, "deep", 0.004 } },
		dots = { { -0.3, 0, 0.6, 0.34, 180, 0.05, 0.013, "hot" } },
		cam = { dx = 0.25, dy = 0.05, zoom = 1.22, roll = -2 },
	},
	{
		-- il gelo si spacca attorno alla ferita
		n = 3, bg = "black", fig = "white", out = "edge", boil = 0.6,
		cracks = { n = 7, seed = 14, len = 0.45, w = 0.008, col = "edge", r0 = 0.08 },
		streaks = { { 0, 0, 8, 3.8, 0.006, "white" } },
		cam = { dx = 0.1, dy = 0, zoom = 1.26, roll = -1 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rings = { { 0, 0, 0.20, 0.010, "black" }, { 0, 0, 0.34, 0.005, "black" }, { 0, 0, 0.50, 0.003, "black" } },
		cam = { dx = -0.1, dy = 0, zoom = 1.12, roll = 1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.3 } },
	{ n = 2, bg = "tone", flash = { "white", 0.12 } },
}

-- 4) il taglio in scivolata: una riga bassa, all'altezza delle ginocchia
Seq.sweep = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, 0.16, -2, 3.8, 0.014, "white" } },
		cam = { dx = 0, dy = 0.1, zoom = 1.1, roll = 0 },
	},
	{
		n = 1, bg = "white", fig = "black", out = "hot",
		streaks = { { 0, 0.16, -2, 3.8, 0.03, "black" } },
		cam = { dx = 0.2, dy = 0.1, zoom = 1.14, roll = -1 },
	},
	{
		n = 4, bg = "white", tint = "frost", fig = "deep", boil = 1.0,
		lines = { angle = -2, n = 28, seed = 21, w = 0.005, col = "deep", gap = 0.22, len = 1.4 },
		ink = { { 0, 0.16, -2, 3.2, 0.04, "deep", 21 } },
		rects = { { 0, 0.42, 3.8, 0.16, -2, "deep", 1 } },
		dots = { { 0, 0.28, 1.6, 0.12, 0, 0.04, 0.011, "hot" } },
		hatch = { { 0.55, -0.3, 0.5, 0.24, 40, 11, 3, "deep", 0.004 } },
		cam = { dx = -0.3, dy = 0.1, zoom = 1.2, roll = -3 },
	},
	{
		-- i primi cristalli attorno ai piedi
		n = 3, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, 0.16, -2, 3.8, 0.006, "edge" } },
		rects = {
			{ 0.05, 0.20, 0.16, 0.020, 70, "edge", 1 }, { -0.06, 0.21, 0.13, 0.018, 105, "white", 1 },
			{ 0.12, 0.22, 0.10, 0.015, 50, "edge", 1 }, { -0.13, 0.22, 0.09, 0.014, 125, "edge", 1 },
		},
		cam = { dx = 0.1, dy = 0.1, zoom = 1.14, roll = 1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.22 } },
}

-- 5) la prigione di cristallo si chiude (lunga): sbarre che convergono, poi tutto fermo
Seq.prison = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		lines = { angle = 90, n = 22, seed = 41, w = 0.006, col = "black", gap = 0.24, len = 1.2 },
		cam = { dx = 0, dy = 0, zoom = 1.06, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		rects = { { -0.22, -0.05, 0.9, 0.05, 76, "edge", 1 }, { 0.22, -0.05, 0.9, 0.05, 104, "edge", 1 } },
		cam = { dx = 0, dy = -0.1, zoom = 1.12, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		rects = {
			{ -0.13, -0.06, 1.0, 0.07, 82, "edge", 1 }, { 0.13, -0.06, 1.0, 0.07, 98, "edge", 1 },
			{ -0.27, 0.0, 0.7, 0.05, 70, "hot", 1 }, { 0.27, 0.0, 0.7, 0.05, 110, "hot", 1 },
			{ 0, -0.14, 1.1, 0.04, 90, "white", 1 },
		},
		cam = { dx = 0, dy = -0.15, zoom = 1.18, roll = -1 },
	},
	{
		-- tavola: i cristalli a china, tratteggio verticale (4 tick)
		n = 4, bg = "white", tint = "frost", fig = "deep", boil = 1.0,
		rects = {
			{ -0.12, -0.05, 1.0, 0.085, 82, "deep", 1 }, { 0.13, -0.06, 1.05, 0.09, 98, "deep", 1 },
			{ -0.27, 0.03, 0.72, 0.06, 68, "deep", 1 }, { 0.28, 0.02, 0.75, 0.06, 112, "deep", 1 },
		},
		hatch = { { -0.62, -0.1, 0.5, 0.5, 90, 12, 5, "deep", 0.004 }, { 0.64, 0.0, 0.45, 0.5, 90, 10, 8, "deep", 0.004 } },
		lines = { angle = 90, n = 20, seed = 43, w = 0.004, col = "deep", gap = 0.44, len = 0.9 },
		dots = { { 0, 0.34, 1.4, 0.16, 90, 0.045, 0.012, "hot" } },
		cam = { dx = 0.15, dy = -0.2, zoom = 1.24, roll = 2 },
	},
	{
		-- CONGELATO: 5 tick quasi immobili, solo i contorni
		n = 5, bg = "black", fig = "hot", out = "white", boil = 0.4,
		rects = {
			{ -0.12, -0.05, 1.0, 0.012, 82, "white", 1 }, { 0.13, -0.06, 1.05, 0.012, 98, "white", 1 },
			{ -0.27, 0.03, 0.72, 0.010, 68, "edge", 1 }, { 0.28, 0.02, 0.75, 0.010, 112, "edge", 1 },
		},
		rings = { { 0, 0, 0.36, 0.004, "edge" }, { 0, 0, 0.52, 0.003, "hot" } },
		cam = { dx = 0, dy = -0.1, zoom = 1.28, roll = 0 },
	},
	{
		n = 2, bg = "white", fig = "black",
		cracks = { n = 8, seed = 44, len = 0.5, w = 0.008, col = "black", r0 = 0.14 },
		cam = { dx = -0.1, dy = 0, zoom = 1.2, roll = -1 },
	},
	{ n = 3, bg = "tone", flash = { "edge", 0.3 } },
}

-- 6) il taglio solo (lungo): una riga sottilissima, e 6 tick in cui non si muove niente
Seq.draw = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, -0.03, -3, 4.0, 0.004, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.08, roll = 0 },
	},
	{
		-- CONGELATO: la riga e basta
		n = 6, bg = "black", fig = "hot", figA = "white", out = "edge", boil = 0.4,
		streaks = { { 0, -0.03, -3, 4.0, 0.007, "white" } },
		rings = { { 0, -0.03, 0.30, 0.003, "edge", 150, 210 }, { 0, -0.03, 0.30, 0.003, "edge", -30, 30 } },
		cam = { dx = 0, dy = 0, zoom = 1.16, roll = -1 },
	},
	{
		n = 4, bg = "white", tint = "frost", fig = "deep", boil = 0.9,
		ink = { { 0, -0.03, -3, 3.6, 0.022, "deep", 51 } },
		lines = { angle = -3, n = 26, seed = 52, w = 0.004, col = "deep", gap = 0.26, len = 1.5 },
		hatch = { { -0.6, 0.3, 0.5, 0.22, -35, 11, 3, "deep", 0.004 }, { 0.6, -0.32, 0.5, 0.22, -35, 11, 7, "deep", 0.004 } },
		cam = { dx = 0.3, dy = 0, zoom = 1.22, roll = 2 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		streaks = { { 0, -0.03, -3, 4.2, 0.03, "white" } },
		cam = { dx = -0.2, dy = 0, zoom = 1.18, roll = -2 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.2 } },
}

-- 7) ZERO ASSOLUTO (la piu' lunga): il fermo, le crepe che crescono, il kanji, lo schianto
Seq.zero = {
	focus = "T",
	{
		-- CONGELATO: sei tick di silenzio, la riga del taglio sulla prigione
		n = 6, bg = "black", fig = "hot", figA = "deep", out = "edge", boil = 0.4,
		streaks = { { 0, -0.03, -3, 1.3, 0.004, "white" } },
		rings = { { 0, 0, 0.34, 0.003, "edge" } },
		cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		cracks = { n = 5, seed = 61, len = 0.22, w = 0.005, col = "white", r0 = 0.03 },
		cam = { dx = 0, dy = 0, zoom = 1.08, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		cracks = { n = 9, seed = 61, len = 0.5, w = 0.007, col = "white", r0 = 0.03 },
		rings = { { 0, 0, 0.2, 0.006, "edge" } },
		cam = { dx = 0.1, dy = 0, zoom = 1.12, roll = 1 },
	},
	{
		-- tavola di brina: le crepe a china attraversano tutto (4 tick)
		n = 4, bg = "white", tint = "frost", fig = "deep", boil = 1.1,
		cracks = { n = 13, seed = 62, len = 0.9, w = 0.008, col = "deep", r0 = 0.05 },
		hatch = { { -0.62, -0.3, 0.5, 0.26, 35, 12, 2, "deep", 0.004 }, { 0.6, 0.32, 0.5, 0.26, 35, 12, 5, "deep", 0.004 } },
		dots = { { -0.5, 0.3, 0.7, 0.36, 180, 0.05, 0.014, "hot" } },
		rings = { { 0, 0, 0.42, 0.004, "deep" } },
		cam = { dx = -0.2, dy = 0.1, zoom = 1.18, roll = -2 },
	},
	{
		-- il kanji del ghiaccio: timbro blu, tenuto 5 tick
		n = 5, bg = "white", fig = "black", boil = 1.2,
		rays = { n = 20, seed = 63, r0 = 0.2, r1 = 1.9, w = 0.03, col = "black" },
		rects = { { -0.32, -0.02, 0.36, 0.36, 6, "hot", 1 } },
		glyph = { "氷", -0.32, -0.02, 0.30, 6, "white" },
		cam = { dx = 0.2, dy = -0.1, zoom = 1.2, roll = 3 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rings = { { 0, 0, 0.25, 0.02, "white" } },
		glyph = { "氷", -0.31, -0.01, 0.34, 6, "edge" },
		cam = { dx = -0.3, dy = 0.2, zoom = 1.24, roll = -4 },
	},
	{
		-- lo schianto: il frame piu' pesante, schegge dappertutto
		n = 3, bg = "white", fig = "black", boil = 1.4,
		cracks = { n = 11, seed = 64, len = 1.1, w = 0.016, col = "black", r0 = 0.1 },
		rects = {
			{ 0.30, -0.30, 0.22, 0.030, 40, "black", 1 }, { -0.35, -0.28, 0.18, 0.025, 130, "black", 1 },
			{ 0.42, 0.10, 0.20, 0.030, -20, "black", 1 }, { -0.30, 0.22, 0.24, 0.030, -50, "black", 1 },
			{ 0.12, -0.42, 0.16, 0.020, 80, "black", 1 }, { -0.55, 0.0, 0.20, 0.025, 10, "black", 1 },
			{ 0.60, -0.12, 0.14, 0.020, 60, "black", 1 }, { 0.20, 0.36, 0.18, 0.025, -70, "black", 1 },
		},
		cam = { dx = -0.4, dy = 0.3, zoom = 1.3, roll = -4 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "hot",
		rays = { n = 46, seed = 65, r0 = 0.26, r1 = 2.0, w = 0.010, col = "edge" },
		rings = { { 0, 0, 0.30, 0.014, "white" }, { 0, 0, 0.48, 0.006, "edge" } },
		cam = { dx = 0.3, dy = -0.2, zoom = 1.22, roll = 3 },
	},
	{
		n = 3, bg = "white", tint = "frost", fig = "deep", boil = 1.1,
		rays = { n = 60, seed = 66, r0 = 0.5, r1 = 2.0, w = 0.007, col = "deep" },
		rects = {
			{ 0.46, -0.40, 0.14, 0.018, 35, "deep", 1 }, { -0.50, -0.36, 0.12, 0.016, 140, "deep", 1 },
			{ 0.62, 0.20, 0.12, 0.018, -25, "deep", 1 }, { -0.46, 0.34, 0.14, 0.018, -55, "deep", 1 },
			{ -0.70, 0.05, 0.10, 0.014, 15, "hot", 1 }, { 0.30, 0.46, 0.10, 0.014, -75, "hot", 1 },
		},
		rings = { { 0, 0, 0.60, 0.005, "deep" }, { 0, 0, 0.80, 0.003, "hot" } },
		cam = { dx = -0.15, dy = 0.1, zoom = 1.14, roll = -2 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.55 }, cam = { dx = 0.05, dy = 0, zoom = 1.08, roll = 1 } },
	{ n = 2, bg = "tone", flash = { "edge", 0.35 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
	{ n = 3, bg = "tone", flash = { "white", 0.15 } },
}

M.Impact = Seq

return Kit.finalize(M)
