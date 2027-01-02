--[[
	MOSSA: "Mille Lame"
	Chi attacca non tocca quasi mai il bersaglio: DIRIGE. Ogni gesto della spada (la bacchetta)
	o della mano libera comanda lame evocate che escono da cerchi magici.
	Dati puri: pose, spostamenti, camera, eventi, impact frames. Le convenzioni stanno in MoveKit.
]]

local Kit = require(script.Parent.Parent.MoveKit)
local A = Kit.poses("A")
local T = Kit.poses("T")
local mix = Kit.mix

local M = {}
M.Id = "MilleLame"
M.Name = "Mille Lame"
M.Button = "MILLE LAME"

---------------------------------------------------------------------
-- COLORI E SPADA: argento e ciano, metallo a specchio
---------------------------------------------------------------------
M.Palette = {
	Core = Color3.fromRGB(255, 255, 255),
	Edge = Color3.fromRGB(80, 230, 255), -- ciano delle lame evocate
	Hot = Color3.fromRGB(210, 225, 240), -- bianco argento
	Dark = Color3.fromRGB(16, 24, 38), -- ardesia blu-nera
	Gold = Color3.fromRGB(206, 214, 226), -- argento lucido (guardia)
	Steel = Color3.fromRGB(186, 198, 214), -- acciaio chiaro (lama)
}

-- la "bacchetta": una lama d'argento sottile, senza gemma, con la runa ciano
M.Sword = {
	style = "longsword",
	bladeLength = 4.5, bladeWidth = 0.44, bladeThick = 0.1, tipLength = 1.0, handleLength = 1.35,
	guard = "bar", guardSize = 1.05, edge = "double", gem = false, rune = true,
}

---------------------------------------------------------------------
-- BATTUTE
---------------------------------------------------------------------
local B = {
	offer = 0.25, -- la mano libera si tende
	sigil = 0.32, -- si apre il cerchio accanto a chi attacca
	grab = 0.52, -- la mano entra nel cerchio e prende l'elsa
	drawn = 0.95, -- saluto: la lama e' fuori
	arc = 1.25, -- sette cerchi ad arco alle spalle
	wind = 1.85, -- la bacchetta si alza
	volley = { 2.05, 2.12, 2.19, 2.26, 2.33, 2.40, 2.50 }, -- le sette lame arrivano
	flight = 0.10,
	armUp = 2.85, -- il braccio sale al cielo
	sky = 3.00, -- corona di cerchi sopra il bersaglio
	chop = 3.26, -- il braccio cala
	rain = 3.28, -- parte la prima lama della gabbia
	rainStep = 0.04,
	rainFall = 0.07,
	cage = 3.80, -- la gabbia e' chiusa
	palm = 4.10, -- palmo in su
	ring = 4.20, -- sedici lame in cerchio
	fist = 5.47, -- la mano si chiude
	thrust = 5.50, -- le lame scattano
	pierce = 5.55, -- tutte dentro insieme
	scatter = 5.66, -- escono dall'altra parte
	raise = 6.25, -- la spada vera sale sopra la testa
	skySigil = 6.30,
	emerge = 6.40, -- la lama gigante esce piano dal cielo
	snap = 7.36, -- l'ultima battuta del direttore
	fall = 7.38,
	judge = 7.45, -- la lama gigante si pianta
	dissolve = 8.50, -- si scioglie in mille schegge
	fade = 9.00, -- la gabbia si spegne lama per lama
	bow = 9.60, -- inchino
	sheath = 9.95, -- la lama torna nel cerchio
	gone = 10.18,
	release = 10.45,
	finish = 10.80,
}
M.Beats = B
M.Duration = B.finish

M.StartZ = 14
local START = { 0, 0, 14 }
local PODIUM = { 0, 0, 13.2 } -- il "podio": chi attacca resta qui
local CAGE = { 0, 0, -3 } -- dove finisce il bersaglio dopo la prima raffica
M.EndAttacker = PODIUM
M.EndTarget = { 0, 0, -1.2 }

-- dati che servono alla scena
M.Podium = PODIUM
M.DrawSigil = { 3.25, 4.3, 14 } -- il cerchio da cui esce la spada (a destra di chi attacca)
M.SheathSigil = { 3.25, 4.3, 13.2 }
M.Arc = { center = { 0, 4.2, 16.4 }, radius = 7.4, step = 24, count = 7 } -- cerchi alle spalle
M.VolleyOrder = { 1, 7, 2, 6, 3, 5, 4 } -- dall'esterno al centro: l'ultima e' quella in cima
M.Cage = { center = CAGE, radius = 4.2, count = 12, sky = 15, order = { 2, 8, 11, 5, 3, 9, 12, 6, 1, 7, 4, 10 } }
M.Ring = { count = 16, y = 3.0, r0 = 7.6, r1 = 5.4 }
M.Giant = { x = 0, z = -3.9, sky = 42, length = 46, width = 7.6, thick = 1.1, hang = 20, buried = -4 }

-- dove sta il bersaglio (z) dopo ognuno dei sette colpi
local PUSH = { -0.6, -0.95, -1.3, -1.7, -2.05, -2.4, -3.0 }
M.VolleyZ = { -0.3, PUSH[1], PUSH[2], PUSH[3], PUSH[4], PUSH[5], PUSH[6] } -- dove mira ogni lama

---------------------------------------------------------------------
-- POSE NUOVE: chi attacca (portamento da direttore d'orchestra)
---------------------------------------------------------------------
local BACK_L = { LS = { -36, 130, 0 }, LE = { 98, 0, 0 } } -- mano sinistra dietro la schiena

-- la mano libera si tende verso il bersaglio
A.mlOffer = {
	W = { 2, -8, 0 }, N = { 0, 6, 0 },
	RS = { -8, 0, 10 }, RE = { 14, 0, 0 }, G = { -30, 0, 0 },
	LS = { 84, 10, -6 }, LE = { 8, 0, 0 }, LW = { -24, 0, 0 },
	RH = { 2, 0, 5 }, LH = { -4, 0, -5 },
	Off = { 0, 0.09, 0 },
}

-- il braccio destro entra nel cerchio, a destra
A.mlReach = mix(BACK_L, {
	W = { 0, -16, 0 }, N = { 0, -42, 0 },
	RS = { 0, 0, 90 }, RE = { 0, 0, 0 }, G = { -74, 0, -90 },
	RH = { 2, 0, 8 }, RK = { -4, 0, 0 }, LH = { -2, 0, -6 }, LK = { -4, 0, 0 },
	Off = { 0, 0.12, 0 },
})

-- tira l'elsa davanti al petto: la lama esce dal cerchio
A.mlDraw = mix(BACK_L, {
	W = { 2, 18, 0 }, N = { 0, -30, 0 },
	RS = { 74, 46, 0 }, RE = { 74, 0, 0 }, G = { 18, -33, 165 },
	RH = { 4, 0, 8 }, RK = { -8, 0, 0 }, LH = { -4, 0, -6 }, LK = { -6, 0, 0 },
	Off = { 0, 0.14, 0 },
})

-- saluto: lama verticale davanti al viso
A.mlSalute = mix(BACK_L, {
	W = { 3, 0, 0 }, N = { -4, 0, 0 },
	RS = { 58, 22, 0 }, RE = { 112, 0, 0 }, G = { -83, -9, 31 },
	RH = { 0, 0, 4 }, LH = { 0, 0, -4 },
	Off = { 0, 0.06, 0 },
})

-- pronto: bacchetta alta a destra, mano libera aperta in avanti
A.mlReady = {
	W = { 5, -6, 0 }, N = { -6, 4, 0 },
	RS = { 104, -12, 38 }, RE = { 52, 0, 0 }, G = { -73, 115, -118 },
	LS = { 66, -18, -8 }, LE = { 44, 0, 0 }, LW = { -20, 0, 0 },
	RH = { 14, 0, 6 }, RK = { -14, 0, 0 }, LH = { -10, 0, -6 }, LK = { -6, 0, 0 },
	Off = { 0, 0.15, 0 },
}

-- la bacchetta si carica dietro la spalla, la sinistra indica il bersaglio
A.mlWind = {
	W = { 6, -30, 0 }, N = { 0, 26, 0 },
	RS = { 150, 0, 40 }, RE = { 100, 0, 0 }, G = { -39, -158, -84 },
	LS = { 88, 6, 0 }, LE = { 4, 0, 0 },
	RH = { -14, 0, 6 }, RK = { -18, 0, 0 }, LH = { 24, 0, -6 }, LK = { -20, 0, 0 },
	Off = { 0, 0.13, 0 },
}

-- "attacco!": affondo da schermidore, la lama indica il bersaglio
A.mlPointA = {
	Ro = { -10, 0, 0 }, W = { -6, 26, 0 }, N = { 10, -22, 0 },
	RS = { 96, 8, 0 }, RE = { 2, 0, 0 }, G = { -55, -72, 77 },
	LS = { -50, 0, -30 }, LE = { 20, 0, 0 },
	RH = { 56, 0, 4 }, RK = { -62, 0, 0 }, RA = { 8, 0, 0 },
	LH = { -36, 0, -4 }, LK = { -8, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.17, 0 },
}

-- la battuta: il polso scatta in su tra una lama e l'altra
A.mlPointB = mix(A.mlPointA, {
	W = { -4, 20, 0 },
	RS = { 104, 8, 0 }, RE = { 26, 0, 0 }, G = { -65, -103, 119 },
})

-- il braccio spazza verso il cielo
A.mlSweepUp = {
	W = { 10, 14, 0 }, N = { 18, -8, 0 },
	RS = { 168, 20, -10 }, RE = { 8, 0, 0 }, G = { -85, -132, 32 },
	LS = { -10, 0, -50 }, LE = { 10, 0, 0 },
	RH = { 4, 0, 6 }, RK = { -4, 0, 0 }, LH = { -8, 0, -6 }, LK = { -10, 0, 0 },
	Off = { 0, 0.16, 0 },
}

-- ... e cala di colpo: "giu'!"
A.mlChop = {
	Ro = { -14, 0, 0 }, W = { -22, 10, 0 }, N = { 16, -6, 0 },
	RS = { 42, 10, 0 }, RE = { 6, 0, 0 }, G = { -18, -20, 12 },
	LS = { -30, 0, -40 }, LE = { 30, 0, 0 },
	RH = { 40, 0, 6 }, RK = { -60, 0, 0 }, RA = { 16, 0, 0 },
	LH = { 20, 0, -6 }, LK = { -50, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.01, 0 },
}

-- lama a riposo lungo la spalla, il palmo sinistro comincia a salire
A.mlCarry = {
	W = { 2, 6, 0 }, N = { -2, -4, 0 },
	RS = { -6, 0, 12 }, RE = { 8, 0, 0 }, G = { 74, -107, 82 },
	LS = { 50, -10, -20 }, LE = { 60, 0, 0 }, LW = { 30, 0, 0 },
	RH = { 2, 0, 6 }, LH = { -2, 0, -6 },
	Off = { 0, 0.09, 0 },
}

-- palmo in su: le lame si alzano con la mano
A.mlPalm = mix(A.mlCarry, {
	W = { 6, 8, 0 }, N = { -8, -6, 0 },
	LS = { 80, -14, -24 }, LE = { 38, 0, 0 }, LW = { 36, 0, 0 }, G = { 75, -93, 97 },
})

-- la mano aperta al massimo, un attimo prima di chiudersi
A.mlOpen = mix(A.mlCarry, {
	Off = { 0, 0.13, 0 },
	W = { 8, 10, 0 }, N = { -10, -8, 0 },
	LS = { 98, -10, -14 }, LE = { 6, 0, 0 }, LW = { 20, 0, 0 }, G = { 75, -86, 106 },
	RH = { 8, 0, 6 }, RK = { -8, 0, 0 }, LH = { -6, 0, -6 }, LK = { -4, 0, 0 },
})

-- il pugno si chiude e strappa verso il petto, la lama scatta di lato
A.mlClench = {
	Ro = { -6, 0, 0 }, W = { -10, -24, 0 }, N = { 10, 18, 0 },
	RS = { 10, -10, 60 }, RE = { 6, 0, 0 }, G = { -30, -9, -65 },
	LS = { 44, -30, 0 }, LE = { 128, 0, 0 },
	RH = { 30, 0, 6 }, RK = { -46, 0, 0 }, RA = { 14, 0, 0 },
	LH = { 26, 0, -6 }, LK = { -44, 0, 0 }, LA = { 16, 0, 0 },
	Off = { 0, 0.01, 0 },
}

-- la bacchetta dritta al cielo, il braccio sinistro largo
A.mlRaise = {
	W = { 10, 6, 0 }, N = { 4, -4, 0 },
	RS = { 176, 0, 6 }, RE = { 4, 0, 0 }, G = { -80, 141, -135 },
	LS = { -14, 0, -52 }, LE = { 12, 0, 0 },
	RH = { 4, 0, 6 }, RK = { -4, 0, 0 }, LH = { -6, 0, -6 }, LK = { -8, 0, 0 },
	Off = { 0, 0.15, 0 },
}

-- un respiro: tutto si inarca indietro
A.mlRaiseHold = mix(A.mlRaise, {
	W = { 18, 0, 0 }, N = { 2, 0, 0 },
	RS = { 190, 0, 6 }, RE = { 10, 0, 0 }, G = { -69, 164, -164 },
	LS = { -24, 0, -62 }, LE = { 8, 0, 0 },
	RH = { 10, 0, 6 }, RK = { -12, 0, 0 }, LH = { -10, 0, -6 }, LK = { -6, 0, 0 },
})

-- l'ultima battuta: giu', di colpo, fino a terra
A.mlFinal = {
	Ro = { -12, 0, 0 }, W = { -40, 0, 0 }, N = { 20, 0, 0 },
	RS = { 50, 14, 0 }, RE = { 6, 0, 0 }, G = { -11, -10, 12 },
	LS = { -64, 0, -34 }, LE = { 22, 0, 0 },
	RH = { 64, 0, 8 }, RK = { -84, 0, 0 }, RA = { 20, 0, 0 },
	LH = { 50, 0, -8 }, LK = { -80, 0, 0 }, LA = { 28, 0, 0 },
	Off = { 0, -0.22, 0 },
}

-- in piedi, composto: lama alla spalla, sinistra dietro la schiena
A.mlStand = mix(BACK_L, {
	W = { 2, 0, 0 }, N = { -2, 0, 0 },
	RS = { -6, 0, 12 }, RE = { 8, 0, 0 }, G = { 73, -105, 78 },
	RH = { 0, 0, 5 }, LH = { 0, 0, -5 },
	Off = { 0, 0.06, 0 },
})

-- inchino: la mano sinistra sul petto
A.mlBow = {
	Ro = { -14, 0, 0 }, W = { -30, 0, 0 }, N = { -26, 0, 0 },
	RS = { -6, 0, 12 }, RE = { 8, 0, 0 }, G = { 31, -157, -26 },
	LS = { 40, -36, 0 }, LE = { 112, 0, 0 },
	RH = { 6, 0, 5 }, LH = { 6, 0, -5 },
	Off = { 0, 0.11, 0 },
}

-- la lama torna nel cerchio, a destra
A.mlSheath = mix(BACK_L, {
	W = { 0, -14, 0 }, N = { 0, -36, 0 },
	RS = { 0, 0, 88 }, RE = { 4, 0, 0 }, G = { -80, -11, -79 },
	RH = { 2, 0, 8 }, RK = { -4, 0, 0 }, LH = { -2, 0, -6 }, LK = { -4, 0, 0 },
	Off = { 0, 0.12, 0 },
})

-- fine: mani dietro la schiena, sguardo al bersaglio
A.mlEnd = mix(BACK_L, {
	W = { 2, 0, 0 }, N = { -2, 0, 0 },
	RS = { -36, -130, 0 }, RE = { 98, 0, 0 }, G = { -30, 0, 0 },
	RH = { 0, 0, 5 }, LH = { 0, 0, -5 },
	Off = { 0, 0.06, 0 },
})

---------------------------------------------------------------------
-- POSE NUOVE: bersaglio
---------------------------------------------------------------------
-- braccia incrociate davanti, piegato contro la raffica
T.mlBrace = {
	W = { -14, 0, 0 }, N = { -10, 0, 0 },
	RS = { 86, 34, 0 }, RE = { 96, 0, 0 }, LS = { 86, -34, 0 }, LE = { 96, 0, 0 },
	RH = { -20, 0, 6 }, RK = { -14, 0, 0 }, LH = { 30, 0, -6 }, LK = { -34, 0, 0 },
	Off = { 0, 0.1, 0 },
}

T.mlFlinchA = {
	W = { 18, -14, 0 }, N = { 14, -10, 6 },
	RS = { 40, 0, 60 }, RE = { 50, 0, 0 }, LS = { 70, 0, -30 }, LE = { 80, 0, 0 },
	RH = { -26, 0, 8 }, RK = { -20, 0, 0 }, LH = { 8, 0, -6 }, LK = { -26, 0, 0 },
	Off = { 0, 0.16, 0 },
}

T.mlFlinchB = {
	W = { 14, 16, 0 }, N = { 10, 12, -6 },
	RS = { 70, 0, 30 }, RE = { 80, 0, 0 }, LS = { 40, 0, -60 }, LE = { 50, 0, 0 },
	RH = { 6, 0, 8 }, RK = { -26, 0, 0 }, LH = { -26, 0, -6 }, LK = { -20, 0, 0 },
	Off = { 0, 0.17, 0 },
}

-- in trappola: si guarda attorno, mezza guardia
T.mlTrapL = {
	W = { -6, 40, 0 }, N = { 0, 44, 0 },
	RS = { 50, 20, 0 }, RE = { 70, 0, 0 }, LS = { 20, 0, -40 }, LE = { 40, 0, 0 },
	RH = { 18, 0, 8 }, RK = { -30, 0, 0 }, LH = { 14, 0, -8 }, LK = { -28, 0, 0 },
	Off = { 0, 0.14, 0 },
}

T.mlTrapR = {
	W = { -6, -40, 0 }, N = { 0, -44, 0 },
	RS = { 20, 0, 40 }, RE = { 40, 0, 0 }, LS = { 50, -20, 0 }, LE = { 70, 0, 0 },
	RH = { 14, 0, 8 }, RK = { -28, 0, 0 }, LH = { 18, 0, -8 }, LK = { -30, 0, 0 },
	Off = { 0, 0.14, 0 },
}

-- trafitto da sedici lame: inarcato, in punta di piedi
T.mlPierced = {
	W = { 22, 0, 0 }, N = { 30, 0, 0 },
	RS = { -20, 0, 80 }, RE = { 20, 0, 0 }, LS = { -20, 0, -80 }, LE = { 20, 0, 0 },
	RH = { -8, 0, 10 }, RK = { -10, 0, 0 }, RA = { -30, 0, 0 },
	LH = { -12, 0, -10 }, LK = { -14, 0, 0 }, LA = { -30, 0, 0 },
	Off = { 0, 0.3, 0 },
}

-- le lame escono: barcolla, si avvita
T.mlReel = {
	W = { -20, 30, 0 }, N = { -10, 20, 0 },
	RS = { 30, 0, 70 }, RE = { 40, 0, 0 }, LS = { -40, 0, -50 }, LE = { 30, 0, 0 },
	RH = { 40, 0, 8 }, RK = { -70, 0, 0 }, LH = { -10, 0, -8 }, LK = { -40, 0, 0 },
	Off = { 0, 0.03, 0 },
}

-- in ginocchio, guarda il cielo, un braccio a farsi scudo
T.mlLookUp = mix(T.knees, {
	W = { 8, 0, 0 }, N = { 36, 0, 0 },
	RS = { 150, 0, 20 }, RE = { 60, 0, 0 }, LS = { 10, 0, -20 }, LE = { 30, 0, 0 },
})

-- scaraventato via dall'impatto
T.mlThrown = {
	W = { 30, 0, 0 }, N = { 30, 0, 0 },
	RS = { -30, 0, 90 }, RE = { 10, 0, 0 }, LS = { -30, 0, -90 }, LE = { 10, 0, 0 },
	RH = { -30, 0, 20 }, RK = { -30, 0, 0 }, LH = { 10, 0, -20 }, LK = { -60, 0, 0 },
}

M.PoseLibrary = { A = A, T = T }

---------------------------------------------------------------------
-- TRACCE POSE
---------------------------------------------------------------------
local V = B.volley

local aPoses = {
	{ t = 0.00, p = A.idle },
	{ t = B.offer, p = A.mlOffer, e = "sineInOut" },
	{ t = 0.36, p = A.mlOffer },
	{ t = B.grab, p = A.mlReach, e = "quadInOut" },
	{ t = 0.60, p = A.mlReach },
	{ t = 0.80, p = A.mlDraw, e = "quadInOut" },
	{ t = B.drawn, p = A.mlSalute, e = "quartOut" },
	{ t = 1.18, p = A.mlSalute },
	{ t = 1.42, p = A.mlReady, e = "sineInOut" },
	{ t = 1.72, p = A.mlReady },
	{ t = B.wind, p = A.mlWind, e = "quadOut" },
	{ t = 1.90, p = A.mlWind },
	{ t = V[1] - B.flight, p = A.mlPointA, e = "quadIn" }, -- parte la prima lama
}
-- una battuta di polso per ogni lama che parte
for i = 2, #V - 1 do
	local pose = A.mlPointA
	if i % 2 == 0 then
		pose = A.mlPointB
	end
	aPoses[#aPoses + 1] = { t = V[i] - B.flight, p = pose, e = "quartOut" }
end
local aTail = {
	{ t = V[7] - 0.16, p = A.mlPointB },
	{ t = V[7] - 0.11, p = A.mlPointA, e = "quartOut" }, -- l'ultima, la piu' forte
	{ t = 2.64, p = A.mlPointA },
	{ t = B.armUp + 0.10, p = A.mlSweepUp, e = "quadInOut" },
	{ t = 3.20, p = A.mlSweepUp },
	{ t = B.chop + 0.04, p = A.mlChop, e = "cubicIn" },
	{ t = 3.84, p = A.mlChop },
	{ t = B.palm, p = A.mlCarry, e = "sineInOut" },
	{ t = 4.60, p = A.mlPalm, e = "sineInOut" },
	{ t = 5.38, p = A.mlOpen, e = "sineInOut" },
	{ t = B.fist - 0.01, p = A.mlOpen },
	{ t = B.pierce - 0.01, p = A.mlClench, e = "quartOut" },
	{ t = 5.95, p = A.mlClench },
	{ t = B.raise + 0.10, p = A.mlRaise, e = "quadInOut" },
	{ t = 7.26, p = A.mlRaiseHold, e = "sineInOut" },
	{ t = B.snap, p = A.mlRaiseHold },
	{ t = B.judge - 0.01, p = A.mlFinal, e = "cubicIn" },
	{ t = 8.05, p = A.mlFinal },
	{ t = 8.55, p = A.mlStand, e = "sineInOut" },
	{ t = 9.30, p = A.mlStand },
	{ t = B.bow + 0.08, p = A.mlBow, e = "sineInOut" },
	{ t = 9.90, p = A.mlBow },
	{ t = B.gone - 0.04, p = A.mlSheath, e = "quadInOut" },
	{ t = B.gone + 0.12, p = A.mlSheath },
	{ t = B.finish - 0.12, p = A.mlEnd, e = "sineInOut" },
	{ t = B.finish, p = A.mlEnd },
}
for i = 1, #aTail do
	aPoses[#aPoses + 1] = aTail[i]
end
M.AttackerPoses = aPoses

local tPoses = {
	{ t = 0.00, p = T.idle },
	{ t = 1.20, p = T.idle },
	{ t = 1.50, p = T.guard, e = "backOut" },
	{ t = 1.78, p = T.guard },
	{ t = 1.96, p = T.mlBrace, e = "quadOut" },
	{ t = V[1] - 0.01, p = T.mlBrace },
}
for i = 1, #V - 1 do
	local pose = T.mlFlinchA
	if i % 2 == 0 then
		pose = T.mlFlinchB
	end
	tPoses[#tPoses + 1] = { t = V[i], p = pose, e = "linear" }
	tPoses[#tPoses + 1] = { t = V[i + 1] - 0.01, p = pose }
end
local tTail = {
	{ t = V[7], p = T.hit2, e = "linear" },
	{ t = 2.66, p = T.stagger, e = "quadOut" },
	{ t = 2.92, p = T.knees, e = "sineInOut" },
	{ t = 3.02, p = T.knees },
	{ t = 3.22, p = T.mlLookUp, e = "quadOut" },
	{ t = 3.34, p = T.mlLookUp },
	{ t = 3.50, p = T.mlTrapL, e = "quartOut" },
	{ t = 3.60, p = T.mlTrapL },
	{ t = 3.76, p = T.mlTrapR, e = "quadInOut" },
	{ t = 4.20, p = T.mlTrapR },
	{ t = 4.55, p = T.mlTrapL, e = "sineInOut" },
	{ t = 4.78, p = T.mlTrapL },
	{ t = 5.05, p = T.mlTrapR, e = "sineInOut" },
	{ t = 5.22, p = T.mlTrapR },
	{ t = 5.44, p = T.mlBrace, e = "quadOut" },
	{ t = B.pierce - 0.01, p = T.mlBrace },
	{ t = B.pierce, p = T.mlPierced, e = "linear" },
	{ t = B.scatter - 0.01, p = T.mlPierced },
	{ t = B.scatter, p = T.mlReel, e = "linear" },
	{ t = 5.98, p = T.mlReel },
	{ t = 6.22, p = T.knees, e = "quadIn" },
	{ t = 6.60, p = T.knees },
	{ t = 6.95, p = T.mlLookUp, e = "sineInOut" },
	{ t = B.judge - 0.01, p = T.mlLookUp },
	{ t = B.judge, p = T.mlThrown, e = "linear" },
	{ t = 7.62, p = T.mlThrown },
	{ t = 7.84, p = T.lying, e = "quadIn" },
	{ t = B.finish, p = T.lying },
}
for i = 1, #tTail do
	tPoses[#tPoses + 1] = tTail[i]
end
M.TargetPoses = tPoses

---------------------------------------------------------------------
-- TRACCE RADICE
---------------------------------------------------------------------
M.AttackerRoot = {
	{ t = 0.00, pos = START, rot = { 0, 0, 0 } },
	{ t = B.drawn, pos = START, rot = { 0, 0, 0 } },
	{ t = 1.40, pos = PODIUM, rot = { 0, 0, 0 }, e = "sineInOut" }, -- un passo avanti, sul podio
	{ t = B.finish, pos = PODIUM, rot = { 0, 0, 0 } },
}

local tRoot = {
	{ t = 0.00, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 1.20, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 1.50, pos = { 0, 0, -0.3 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = V[1], pos = { 0, 0, -0.3 }, rot = { 0, 180, 0 } },
}
for i = 1, #V do
	local side = 0.12
	local lean = -5
	if i % 2 == 0 then
		side = -0.12
	end
	if i == #V then
		side = 0
		lean = -10
	end
	local settle = 0.05
	if i == #V then
		settle = 0.14
	end
	tRoot[#tRoot + 1] = { t = V[i] + settle, pos = { side, 0, PUSH[i] }, rot = { lean, 180 + side * 60, 0 }, e = "expoOut" }
	if i < #V then
		tRoot[#tRoot + 1] = { t = V[i + 1], pos = { side, 0, PUSH[i] }, rot = { lean, 180 + side * 60, 0 } }
	end
end
local tRootTail = {
	{ t = 2.92, pos = CAGE, rot = { 0, 180, 0 }, e = "sineInOut" },
	{ t = 3.34, pos = CAGE, rot = { 0, 180, 0 } },
	{ t = 3.50, pos = CAGE, rot = { 0, 200, 0 }, e = "quadOut" },
	{ t = 3.76, pos = CAGE, rot = { 0, 160, 0 }, e = "quadInOut" },
	{ t = 4.20, pos = CAGE, rot = { 0, 165, 0 } },
	{ t = 4.55, pos = { 0.2, 0, -3.1 }, rot = { 0, 215, 0 }, e = "sineInOut" },
	{ t = 5.05, pos = { -0.2, 0, -2.9 }, rot = { 0, 140, 0 }, e = "sineInOut" },
	{ t = 5.44, pos = CAGE, rot = { 0, 180, 0 }, e = "sineInOut" },
	{ t = B.pierce - 0.01, pos = CAGE, rot = { 0, 180, 0 } },
	{ t = B.pierce, pos = { 0, 0.35, -3 }, rot = { -6, 180, 0 } },
	{ t = B.scatter, pos = { 0, 0.35, -3 }, rot = { -6, 180, 0 } },
	{ t = 5.98, pos = { 0, 0.5, -3 }, rot = { 4, 540, 6 }, e = "quadOut" }, -- un giro su se stesso
	{ t = 6.22, pos = CAGE, rot = { 0, 540, 0 }, e = "quadIn" },
	{ t = B.judge - 0.01, pos = CAGE, rot = { 0, 540, 0 } },
	{ t = B.judge, pos = { 0, 0.3, -2.7 }, rot = { 10, 540, 0 } },
	{ t = 7.60, pos = { 0, 2.3, -1.8 }, rot = { 55, 540, 0 }, e = "quadOut" },
	{ t = 7.80, pos = { 0, 0, -1.3 }, rot = { 90, 540, 0 }, e = "quadIn" },
	{ t = 7.88, pos = { 0, 0.35, -1.25 }, rot = { 86, 540, 0 }, e = "quadOut" },
	{ t = 7.96, pos = M.EndTarget, rot = { 90, 540, 0 }, e = "quadIn" },
	{ t = B.finish, pos = M.EndTarget, rot = { 90, 540, 0 } },
}
for i = 1, #tRootTail do
	tRoot[#tRoot + 1] = tRootTail[i]
end
M.TargetRoot = tRoot

---------------------------------------------------------------------
-- CAMERA: architettonica e simmetrica. e = "hold" = stacco netto.
---------------------------------------------------------------------
local cam = {
	-- frontale, simmetrica: la mano si tende
	{ t = 0.00, pos = { 0, 3.6, 2.5 }, look = { 0, 3.3, 14 }, fov = 42 },
	{ t = 0.48, pos = { 0, 3.5, 3.6 }, look = { 0, 3.3, 14 }, fov = 40, e = "sineInOut" },
	-- il cerchio a sinistra, chi attacca a destra, il braccio in mezzo
	{ t = 0.50, pos = { 6.5, 4.2, 6.0 }, look = { 1.7, 3.9, 14 }, fov = 42, e = "hold" },
	{ t = 0.98, pos = { 6.0, 4.0, 5.4 }, look = { 1.3, 4.0, 13.8 }, fov = 44, e = "sineInOut" },
	-- dal basso, simmetrica: l'arco di cerchi si accende alle spalle
	{ t = 1.00, pos = { 0, 1.0, 1.6 }, look = { 0, 5.6, 13.6 }, fov = 56, e = "hold" },
	{ t = 1.68, pos = { 0, 1.1, 0.6 }, look = { 0, 6.2, 13.6 }, fov = 58, e = "sineInOut" },
	-- lungo la linea di tiro, attraverso i cerchi: il bersaglio in fondo
	{ t = 1.70, pos = { -3.6, 9.5, 27.0 }, look = { -0.4, 2, 2 }, fov = 48, e = "hold" },
	{ t = 2.02, pos = { -3.4, 9.0, 26.0 }, look = { -0.4, 2, 2 }, fov = 46, e = "quadIn" },
	-- profilo del bersaglio sotto la raffica
	{ t = 2.03, pos = { 10.5, 3.0, -2.4 }, look = { 0, 3.1, -2.8 }, fov = 42, e = "hold" },
	{ t = 2.50, pos = { 10.5, 2.8, -3.4 }, look = { 0, 3.0, -3.6 }, fov = 42 },
	{ t = 2.74, pos = { 10.0, 2.6, -3.8 }, look = { 0, 2.7, -3.8 }, fov = 40, e = "quadOut" },
	-- il braccio sale: dal basso
	{ t = 2.75, pos = { -7.5, 1.0, 3.5 }, follow = "A", lo = { 0, 2.0, 0 }, fov = 50, e = "hold" },
	{ t = 2.99, pos = { -7.2, 1.0, 3.9 }, follow = "A", lo = { 0, 2.8, 0 }, fov = 52, e = "sineInOut" },
	-- a piombo attraverso la corona di cerchi
	{ t = 3.00, pos = { 0, 42, 0.6 }, look = { 0, 0, -3 }, fov = 44, e = "hold" },
	{ t = 3.24, pos = { 0, 39, 0.6 }, look = { 0, 0, -3 }, fov = 42 },
	-- rasoterra da dietro la gabbia: le lame si piantano, il direttore in fondo
	{ t = 3.25, pos = { 7.5, 1.1, -13.5 }, look = { 0, 3.4, -3 }, fov = 55, e = "hold" },
	{ t = 3.80, pos = { 8.0, 1.2, -14.2 }, look = { 0, 3.4, -3 }, fov = 53, e = "sineInOut" },
	{ t = 4.04, pos = { 8.3, 1.3, -14.6 }, look = { 0, 3.4, -3 }, fov = 52 },
	-- il palmo
	{ t = 4.05, pos = { -7.5, 3.6, 4.2 }, follow = "A", lo = { -0.3, 0.6, 0 }, fov = 42, e = "hold" },
	{ t = 4.28, pos = { -7.1, 3.7, 4.6 }, follow = "A", lo = { -0.3, 0.7, 0 }, fov = 40, e = "sineInOut" },
}
-- giro lento attorno al cerchio di lame
do
	local a0, a1 = 62, 298
	local steps = 7
	for i = 0, steps do
		local x = i / steps
		local ang = math.rad(a0 + (a1 - a0) * x)
		local r = 20 - 3.5 * x
		local key = {
			t = 4.30 + (5.44 - 4.30) * x,
			pos = { math.sin(ang) * r, 10 - 4.5 * x, -3 + math.cos(ang) * r },
			look = { 0, 2.6, -3 },
			fov = 50 - 6 * x,
		}
		if i == 0 then
			key.e = "hold"
		end
		cam[#cam + 1] = key
	end
end
local camTail = {
	-- il pugno
	{ t = 5.45, pos = { -6.5, 4.2, 6.5 }, follow = "A", lo = { -0.4, 1.2, -0.6 }, fov = 34, e = "hold" },
	{ t = 5.54, pos = { -6.4, 4.2, 6.6 }, follow = "A", lo = { -0.4, 1.2, -0.6 }, fov = 32 },
	-- a piombo: sedici lame convergono
	{ t = 5.55, pos = { 0, 25, -0.6 }, look = { 0, 2.5, -3 }, fov = 46, e = "hold" },
	{ t = 5.88, pos = { 0, 29, -0.6 }, look = { 0, 2.5, -3 }, fov = 52, e = "quadOut" },
	-- di lato, basso: cade in ginocchio dentro la gabbia
	{ t = 5.90, pos = { -13, 1.6, 5.0 }, look = { 0, 2.8, -3 }, fov = 48, e = "hold" },
	{ t = 6.22, pos = { -12.2, 1.5, 4.6 }, look = { 0, 2.4, -3 }, fov = 45, e = "sineInOut" },
	-- alle spalle del direttore, da terra: il cielo si apre
	{ t = 6.25, pos = { 4.5, 0.8, 30.0 }, look = { 0, 16, 2 }, fov = 70, e = "hold" },
	{ t = 6.58, pos = { 4.8, 0.8, 31.0 }, look = { 0, 18, 1 }, fov = 72, e = "sineInOut" },
	-- campo lunghissimo di lato: la lama gigante scende, la gabbia sotto, il direttore a sinistra
	{ t = 6.60, pos = { -27, 2.0, 17 }, look = { 0, 16, -3.9 }, fov = 76, e = "hold" },
	{ t = 7.29, pos = { -25, 1.8, 16 }, look = { 0, 14, -3.9 }, fov = 76, e = "sineInOut" },
	-- l'ultima battuta
	{ t = 7.30, pos = { -1.6, 1.4, 3.6 }, follow = "A", lo = { 0, 2.2, 0 }, fov = 50, e = "hold" },
	{ t = 7.39, pos = { -1.6, 1.3, 3.4 }, follow = "A", lo = { 0, 1.4, 0 }, fov = 46 },
	-- campo lungo in diagonale: la lama si pianta
	{ t = 7.40, pos = { 14, 5, 34 }, look = { 0, 17, -3.9 }, fov = 66, e = "hold" },
	{ t = 7.46, pos = { 14, 4.5, 34 }, look = { 0, 14, -3.9 }, fov = 66 },
	{ t = 8.45, pos = { 15.5, 5.5, 37 }, look = { 0, 16, -3.9 }, fov = 62, e = "quadOut" },
	-- spalle del direttore in primo piano, la lama si scioglie
	{ t = 8.50, pos = { -5.5, 1.3, 23.5 }, look = { 0, 15, -3.9 }, fov = 62, e = "hold" },
	{ t = 9.18, pos = { -5.0, 1.5, 23.0 }, look = { 0, 19, -3.9 }, fov = 58, e = "sineInOut" },
	-- la gabbia si spegne, dall'alto del cratere
	{ t = 9.20, pos = { 10, 12, 10 }, look = { 0, 0.5, -2.4 }, fov = 46, e = "hold" },
	{ t = 9.53, pos = { 9.4, 11.4, 10.4 }, look = { 0, 0.5, -2.4 }, fov = 44 },
	-- inchino
	{ t = 9.55, pos = { 3.4, 3.0, 5.6 }, look = { 0, 3.0, 13.2 }, fov = 48, e = "hold" },
	{ t = 9.93, pos = { 3.0, 3.0, 5.2 }, look = { 0, 2.9, 13.2 }, fov = 46, e = "sineInOut" },
	-- la lama rientra
	{ t = 9.95, pos = { 6.5, 4.2, 5.2 }, look = { 1.7, 3.9, 13.2 }, fov = 42, e = "hold" },
	{ t = B.release, pos = { 6.0, 4.0, 4.8 }, look = { 1.2, 3.7, 13.2 }, fov = 44, e = "sineInOut" },
	{ t = B.finish, pos = { 6.0, 4.0, 4.8 }, look = { 1.2, 3.7, 13.2 }, fov = 44 },
}
for i = 1, #camTail do
	cam[#cam + 1] = camTail[i]
end
M.Camera = cam

---------------------------------------------------------------------
-- EVENTI
---------------------------------------------------------------------
local ev = {
	{ t = 0.02, name = "intro" },
	{ t = B.sigil, name = "drawSigil" },
	{ t = B.grab, name = "swordAppear", dur = 0.3, pitch = 1.3 },
	{ t = B.grab + 0.02, name = "drawOut" },
	{ t = B.drawn, name = "saluteGlint" },
	{ t = B.arc, name = "arcOpen" },
	{ t = 1.84, name = "trailOn" },
	{ t = 1.90, name = "glint", size = 4, pitch = 2.0 },
	{ t = 1.94, name = "trailOff" },
}
local hitShare = { 0.03, 0.03, 0.03, 0.03, 0.03, 0.03, 0.05 }
local hitSeq = { [1] = "v1", [4] = "v4", [7] = "vEnd" }
for i = 1, #V do
	local flight = B.flight
	if i == #V then
		flight = 0.13
	end
	ev[#ev + 1] = { t = V[i] - flight, name = "volleyFire", index = i, hitT = V[i], tz = M.VolleyZ[i] }
	ev[#ev + 1] = { t = V[i], name = "volleyHit", index = i, impact = hitSeq[i], hit = hitShare[i], big = (i == #V) }
end
local ev2 = {
	{ t = 2.56, name = "ghost", who = "T", color = "Hot", dur = 0.3 },
	{ t = 2.78, name = "trailOn" },
	{ t = B.armUp, name = "armUp" },
	{ t = B.sky, name = "skyRing" },
	{ t = 3.02, name = "trailOff" },
	{ t = 3.20, name = "trailOn" },
	{ t = B.chop, name = "rainFall" },
	{ t = B.rain + B.rainFall, name = "shake", amount = 0.35, impact = "rain1" },
	{ t = 3.40, name = "trailOff" },
	{ t = B.cage, name = "cageLock", impact = "cage" },
	{ t = B.palm, name = "palm" },
	{ t = B.ring, name = "ringForm", thrustT = B.thrust, pierceT = B.pierce },
	{ t = 4.60, name = "ringTick", index = 1 },
	{ t = 4.90, name = "ringTick", index = 2 },
	{ t = 5.14, name = "ringTick", index = 3 },
	{ t = 5.32, name = "ringTick", index = 4 },
	{ t = B.fist, name = "fist" },
	{ t = 5.49, name = "trailOn" },
	{ t = B.pierce, name = "pierce", impact = "pierce", hit = 0.30 },
	{ t = 5.62, name = "trailOff" },
	{ t = B.scatter, name = "scatter", impact = "burst", hit = 0.07 },
	{ t = 5.70, name = "ghost", who = "T", color = "Edge", dur = 0.35 },
	{ t = 6.18, name = "trailOn" },
	{ t = B.raise, name = "raiseCall" },
	{ t = B.skySigil, name = "skySigil" },
	{ t = 6.38, name = "trailOff" },
	{ t = B.emerge, name = "giantEmerge", snapT = B.snap },
	{ t = 6.90, name = "giantHum" },
	{ t = 7.20, name = "giantHum" },
	{ t = B.snap - 0.02, name = "trailOn" },
	{ t = B.snap, name = "glint", size = 5, pitch = 0.9 },
	{ t = B.fall, name = "giantFall", hitT = B.judge },
	{ t = B.judge, name = "judgement", impact = "judgement", hit = 0.40 },
	{ t = 7.52, name = "trailOff" },
	{ t = 7.62, name = "aftershock" },
	{ t = B.dissolve, name = "giantDissolve" },
	{ t = 8.55, name = "gradeReset", dur = 1.2 },
	{ t = B.fade, name = "cageFade" },
	{ t = B.bow, name = "bowChime" },
	{ t = B.sheath, name = "sheathSigil" },
	{ t = B.gone, name = "sheathe" },
	{ t = B.release, name = "cameraRelease" },
}
for i = 1, #ev2 do
	ev[#ev + 1] = ev2[i]
end
M.Events = ev

---------------------------------------------------------------------
-- IMPACT FRAMES - stile "metallo": lame dritte come righe tirate col righello,
-- lastre d'argento a spigolo vivo, cerchi netti, tratteggio dritto. Accenti ciano.
-- (campi dei frame: vedi ImpactFrames)
---------------------------------------------------------------------
local Seq = {}

-- una lama che arriva lungo "angle" e si ferma nel punto d'impatto (gap = quanto si ferma prima)
local function incoming(angle, len, w, col, gap)
	local ar = math.rad(angle)
	local c = (gap or 0) + len / 2
	return { -math.cos(ar) * c, math.sin(ar) * c, angle, len, w, col }
end

-- n lame a raggiera, ognuna lunga "len" con il centro a distanza r
local function radial(n, r, len, w, col, phase)
	local out = {}
	for i = 1, n do
		local a = (i - 1) * (360 / n) + (phase or 0)
		local ar = math.rad(a)
		out[i] = { math.cos(ar) * r, -math.sin(ar) * r, a, len, w, col }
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

---------------------------------------------------------------------
-- 1) Prima lama della raffica (di profilo: arriva da sinistra, dall'alto)
---------------------------------------------------------------------
Seq.v1 = {
	focus = "T",
	{
		n = 1, bg = "black", fig = "white",
		streaks = { incoming(-17, 1.9, 0.05, "white"), incoming(-17, 2.0, 0.012, "edge", 0.02) },
		cam = { dx = 0.25, dy = 0.05, zoom = 1.08, roll = -2 },
	},
	{
		n = 3, bg = "white", fig = "black",
		streaks = { incoming(-17, 2.0, 0.018, "black") },
		rects = { { -0.5, -0.16, 1.2, 0.05, -17, "hot", 0.9 } },
		rays = { n = 9, seed = 81, r0 = 0.3, r1 = 1.5, w = 0.012, col = "black" },
		cam = { dx = -0.12, dy = -0.03, zoom = 1.05, roll = 1 },
	},
}

---------------------------------------------------------------------
-- 2) Quarta lama: le prime tre sono ancora li', parallele
---------------------------------------------------------------------
Seq.v4 = {
	focus = "T",
	{
		n = 1, bg = "white", fig = "black",
		streaks = { incoming(-11, 2.0, 0.045, "black"), incoming(-24, 1.5, 0.010, "black", 0.1), incoming(-19, 1.6, 0.010, "black", 0.14), incoming(-14, 1.4, 0.010, "black", 0.18) },
		cam = { dx = 0.3, dy = -0.05, zoom = 1.1, roll = 2 },
	},
	{
		n = 3, bg = "black", fig = "white", out = "edge",
		streaks = { incoming(-11, 2.1, 0.02, "edge"), incoming(-24, 1.5, 0.008, "white", 0.1), incoming(-19, 1.6, 0.008, "white", 0.14), incoming(-14, 1.4, 0.008, "white", 0.18) },
		rings = { { -0.02, 0, 0.14, 0.008, "white", 100, 260 } },
		cam = { dx = -0.15, dy = 0.04, zoom = 1.06, roll = -1 },
	},
}

---------------------------------------------------------------------
-- 3) Settima lama, quella in cima all'arco: chiude la raffica
---------------------------------------------------------------------
Seq.vEnd = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		streaks = {
			incoming(-8, 1.7, 0.012, "black", 0.06), incoming(-12, 1.8, 0.012, "black", 0.05), incoming(-15, 1.6, 0.012, "black", 0.08),
			incoming(-21, 1.8, 0.012, "black", 0.06), incoming(-25, 1.6, 0.012, "black", 0.07), incoming(-29, 1.7, 0.012, "black", 0.05),
			incoming(-18, 2.2, 0.06, "black"),
		},
		rays = { n = 14, seed = 82, r0 = 0.24, r1 = 1.7, w = 0.02, col = "black" },
		cam = { dx = 0.2, dy = 0, zoom = 1.12, roll = -2 },
	},
	{
		n = 2, bg = "black", fig = "white",
		streaks = { incoming(-18, 2.4, 0.11, "white"), incoming(-18, 2.5, 0.016, "edge", -0.3), { 0.5, 0.16, -18, 1.2, 0.012, "edge" } },
		rects = { { 0, 0.42, 3.8, 0.1, -18, "hot", 1 }, { 0, -0.44, 3.8, 0.04, -18, "hot", 1 } },
		cam = { dx = 0.5, dy = 0.12, zoom = 1.2, roll = -4 },
	},
	{
		-- tavola a china: sette lame conficcate, linee di velocita', tratteggio dritto
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.2,
		lines = { angle = -18, n = 30, seed = 83, w = 0.007, col = "ink", gap = 0.2, len = 1.6 },
		streaks = {
			incoming(-8, 0.9, 0.014, "ink"), incoming(-12, 1.0, 0.014, "ink"), incoming(-15, 0.8, 0.014, "ink"),
			incoming(-21, 1.0, 0.014, "ink"), incoming(-25, 0.9, 0.014, "ink"), incoming(-29, 0.8, 0.014, "ink"),
			incoming(-18, 1.3, 0.03, "ink"),
		},
		hatch = { { 0.52, 0.3, 0.5, 0.26, -18, 12, 4, "ink", 0.005 }, { -0.6, -0.34, 0.4, 0.2, -18, 9, 7, "ink", 0.005 } },
		splat = { { 0.16, 0.06, 0.018, "ink", 3 } },
		cam = { dx = -0.3, dy = -0.06, zoom = 1.22, roll = 2 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rings = { { 0, 0, 0.2, 0.012, "white" }, { 0, 0, 0.3, 0.006, "edge", 110, 250 }, { 0, 0, 0.36, 0.004, "edge", -60, 70 } },
		blobs = { { 0, 0, 0.05, "white" }, { 0.22, 0.08, 0.014, "white" } },
		streaks = { incoming(-18, 2.6, 0.03, "edge") },
		cam = { dx = -0.4, dy = -0.1, zoom = 1.18, roll = 3 },
	},
	{
		n = 3, bg = "white", fig = "black",
		rays = { n = 38, seed = 84, r0 = 0.3, r1 = 1.7, w = 0.012, col = "black" },
		streaks = { incoming(-18, 2.2, 0.016, "black") },
		cam = { dx = 0.2, dy = 0.04, zoom = 1.1, roll = -1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.25 }, cam = { dx = -0.1, dy = 0, zoom = 1.05, roll = 0 } },
	{ n = 2, bg = "tone", flash = { "white", 0.1 } },
}

---------------------------------------------------------------------
-- 4) La prima lama della gabbia si pianta
---------------------------------------------------------------------
Seq.rain1 = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { -0.3, -0.5, 90, 2.4, 0.045, "white" }, { -0.3, -0.5, 90, 2.6, 0.01, "edge" } },
		cam = { dx = 0, dy = -0.3, zoom = 1.08, roll = 0 },
	},
	{
		n = 2, bg = "white", fig = "black",
		lines = { angle = 90, n = 22, seed = 85, w = 0.006, col = "black", gap = 0.24, len = 1.2 },
		streaks = { { -0.3, -0.4, 90, 2.2, 0.016, "black" }, { -0.3, 0.26, 0, 0.5, 0.012, "black" } },
		cam = { dx = 0, dy = 0.25, zoom = 1.1, roll = 1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.18 } },
}

---------------------------------------------------------------------
-- 5) La gabbia si chiude: sbarre
---------------------------------------------------------------------
local function bars(col, w, len)
	local out = {}
	local xs = { -0.78, -0.56, -0.34, -0.16, 0.16, 0.34, 0.56, 0.78 }
	for i = 1, #xs do
		out[i] = { xs[i], -0.1 + (i % 2) * 0.04, 90 + xs[i] * 6, len, w, col }
	end
	return out
end

Seq.cage = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		streaks = bars("black", 0.034, 2.4),
		cam = { dx = 0, dy = 0.2, zoom = 1.1, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		streaks = bars("white", 0.018, 2.6),
		rings = { { 0, 0.34, 0.62, 0.012, "edge", 200, 340 }, { 0, 0.34, 0.74, 0.005, "edge", 210, 330 } },
		cam = { dx = 0.15, dy = -0.2, zoom = 1.16, roll = 2 },
	},
	{
		-- tavola a china: l'inquadratura si stringe in una cella
		n = 5, bg = "white", tint = "paper", fig = "ink", boil = 1.3,
		rects = { { 0, -0.56, 4, 0.34, 0, "ink", 1 }, { 0, 0.56, 4, 0.34, 0, "ink", 1 } },
		streaks = bars("ink", 0.022, 1.2),
		hatch = { { -0.47, -0.2, 0.34, 0.14, 0, 8, 2, "ink", 0.005 }, { 0.47, 0.18, 0.34, 0.14, 0, 8, 5, "ink", 0.005 }, { 0, 0.3, 0.26, 0.1, 0, 6, 8, "ink", 0.005 } },
		dots = { { 0.62, -0.26, 0.4, 0.2, 180, 0.04, 0.012, "ink" } },
		cam = { dx = -0.1, dy = 0.05, zoom = 1.24, roll = -1 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = bars("edge", 0.01, 2.6),
		blobs = { { -0.34, 0.3, 0.02, "white" }, { 0.16, 0.34, 0.02, "white" }, { 0.56, 0.3, 0.02, "white" }, { -0.78, 0.32, 0.016, "white" } },
		cam = { dx = 0.2, dy = 0.1, zoom = 1.18, roll = 1 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 30, seed = 86, r0 = 0.34, r1 = 1.7, w = 0.01, col = "black" },
		streaks = bars("black", 0.008, 2.4),
		cam = { dx = -0.1, dy = -0.05, zoom = 1.1, roll = 0 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.2 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
}

---------------------------------------------------------------------
-- 6) Sedici lame nello stesso istante (dall'alto: una raggiera perfetta)
---------------------------------------------------------------------
Seq.pierce = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		streaks = radial(16, 0.62, 0.8, 0.03, "black", 6),
		cam = { dx = 0, dy = 0, zoom = 1.1, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		streaks = radial(16, 0.47, 0.9, 0.05, "white", 6),
		rings = { { 0, 0, 0.1, 0.012, "white" } },
		cam = { dx = 0.1, dy = 0.1, zoom = 1.22, roll = 4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = radial(16, 0.5, 1.0, 0.012, "edge", 6),
		blobs = { { 0, 0, 0.09, "white" } },
		cam = { dx = -0.1, dy = -0.1, zoom = 1.3, roll = -3 },
	},
	{
		-- tavola a china: la rosa di lame, tenuta 5 tick
		n = 5, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		streaks = join(radial(16, 0.42, 0.74, 0.02, "ink", 6), radial(16, 0.92, 0.1, 0.05, "ink", 6)),
		rings = { { 0, 0, 0.84, 0.007, "ink" }, { 0, 0, 0.9, 0.004, "ink", 20, 160 }, { 0, 0, 0.9, 0.004, "ink", 200, 340 } },
		hatch = { { 0.6, -0.34, 0.3, 0.16, 45, 8, 3, "ink", 0.005 }, { -0.6, 0.34, 0.3, 0.16, 45, 8, 6, "ink", 0.005 } },
		splat = { { 0, 0, 0.05, "ink", 4 } },
		cam = { dx = 0, dy = 0, zoom = 1.26, roll = 2 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rays = { n = 16, seed = 87, r0 = 0.1, r1 = 1.8, w = 0.045, col = "white" },
		rings = { { 0, 0, 0.3, 0.014, "white" }, { 0, 0, 0.44, 0.006, "edge" } },
		cam = { dx = 0.15, dy = -0.1, zoom = 1.32, roll = -4 },
	},
	{
		-- due lastre d'argento si incrociano, il terreno si crepa
		n = 4, bg = "white", fig = "black", boil = 1.5,
		rects = { { 0, 0, 3.8, 0.09, 31, "hot", 1 }, { 0, 0, 3.8, 0.09, -31, "hot", 1 } },
		streaks = radial(16, 0.5, 0.9, 0.01, "black", 6),
		cracks = { n = 8, seed = 5, len = 0.6, w = 0.014, col = "black", r0 = 0.08 },
		cam = { dx = -0.2, dy = 0.15, zoom = 1.24, roll = 3 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		rays = { n = 40, seed = 88, r0 = 0.3, r1 = 1.8, w = 0.014, col = "edge" },
		cam = { dx = 0.2, dy = -0.1, zoom = 1.2, roll = -2 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.2,
		rings = { { 0, 0, 0.26, 0.012, "ink" }, { 0, 0, 0.44, 0.008, "ink" }, { 0, 0, 0.66, 0.005, "ink" } },
		dots = { { 0.66, 0.3, 0.5, 0.3, 0, 0.045, 0.014, "ink" }, { -0.66, -0.3, 0.5, 0.3, 180, 0.045, 0.014, "ink" } },
		streaks = radial(8, 0.9, 0.5, 0.008, "ink", 28),
		cam = { dx = -0.1, dy = 0.05, zoom = 1.14, roll = 1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.3 }, cam = { dx = 0.05, dy = 0, zoom = 1.08, roll = 0 } },
	{ n = 2, bg = "tone", flash = { "white", 0.15 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
	{ n = 2, bg = "tone", flash = { "white", 0.06 } },
}

---------------------------------------------------------------------
-- 7) Le lame escono dall'altra parte e si disperdono
---------------------------------------------------------------------
Seq.burst = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		streaks = radial(16, 0.95, 0.9, 0.022, "black", 17),
		splat = { { 0, 0, 0.07, "black", 9 } },
		cam = { dx = 0, dy = 0, zoom = 1.2, roll = -3 },
	},
	{
		n = 3, bg = "black", fig = "white",
		rays = { n = 24, seed = 89, r0 = 0.2, r1 = 1.8, w = 0.016, col = "white" },
		rings = { { 0, 0, 0.3, 0.02, "white" }, { 0, 0, 0.52, 0.008, "edge" } },
		cam = { dx = 0.1, dy = 0.1, zoom = 1.12, roll = 2 },
	},
	{
		n = 1, bg = "white", fig = "black",
		rays = { n = 48, seed = 90, r0 = 0.4, r1 = 1.8, w = 0.008, col = "black" },
		cam = { dx = -0.1, dy = -0.05, zoom = 1.06, roll = -1 },
	},
	{ n = 2, bg = "tone", flash = { "hot", 0.2 } },
}

---------------------------------------------------------------------
-- 8) La lama gigante si pianta: una lastra verticale che taglia lo schermo
---------------------------------------------------------------------
Seq.judgement = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rects = { { 0.02, -0.7, 2.6, 0.17, 90, "black", 1 } },
		rays = { n = 14, seed = 91, r0 = 0.26, r1 = 1.9, w = 0.03, col = "black" },
		cam = { dx = 0, dy = 0.4, zoom = 1.14, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rects = { { 0.02, -0.7, 2.6, 0.22, 90, "white", 1 } },
		streaks = { { -0.14, -0.7, 90, 2.8, 0.014, "edge" }, { 0.18, -0.7, 90, 2.8, 0.014, "edge" }, { 0, 0.07, 0, 3.4, 0.02, "white" } },
		cam = { dx = 0.1, dy = -0.7, zoom = 1.26, roll = 2 },
	},
	{
		-- tavola a china: la lastra, le righe di caduta, il terreno che cede
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		lines = { angle = 90, n = 40, seed = 92, w = 0.008, col = "ink", gap = 0.2, len = 1.5 },
		rects = { { 0.02, -0.7, 2.6, 0.18, 90, "ink", 1 } },
		hatch = { { -0.56, -0.1, 0.4, 0.5, 0, 16, 3, "ink", 0.005 }, { 0.6, -0.1, 0.4, 0.5, 0, 16, 8, "ink", 0.005 } },
		cracks = { n = 7, seed = 4, len = 0.5, w = 0.014, col = "ink", r0 = 0.06 },
		cam = { dx = -0.3, dy = 0.5, zoom = 1.22, roll = -3 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rings = { { 0, 0.05, 0.34, 0.014, "white", 180, 360 }, { 0, 0.05, 0.5, 0.007, "edge", 190, 350 }, { 0, 0.05, 0.7, 0.004, "edge", 200, 340 } },
		rects = { { 0.02, -0.7, 2.6, 0.06, 90, "edge", 1 } },
		blobs = { { 0, 0.04, 0.1, "white" } },
		cam = { dx = 0.3, dy = 0.6, zoom = 1.2, roll = 4 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 60, seed = 93, r0 = 0.3, r1 = 1.9, w = 0.01, col = "black" },
		rects = { { 0.02, -0.7, 2.6, 0.03, 90, "black", 1 } },
		cam = { dx = 0.2, dy = 0.5, zoom = 1.16, roll = 3 },
	},
	{
		-- il kanji: "spada", tenuto abbastanza da leggerlo
		n = 5, bg = "white", fig = "black", boil = 1.4,
		rays = { n = 16, seed = 94, r0 = 0.24, r1 = 1.9, w = 0.04, col = "black" },
		rects = { { 0.02, -0.7, 2.6, 0.12, 90, "black", 1 }, { -0.42, -0.28, 0.52, 0.52, 6, "ink", 1 }, { -0.42, -0.28, 0.58, 0.58, 6, "edge", 0.35 } },
		glyph = { "剣", -0.42, -0.28, 0.44, 6, "white" },
		cam = { dx = -0.2, dy = -0.1, zoom = 1.2, roll = -3 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		rects = { { 0.02, -0.7, 2.6, 0.3, 90, "edge", 1 }, { 0.02, -0.7, 2.6, 0.1, 90, "white", 1 } },
		glyph = { "剣", -0.41, -0.27, 0.48, 6, "edge" },
		cam = { dx = 0.4, dy = 0.3, zoom = 1.26, roll = 5 },
	},
	{
		n = 3, bg = "white", fig = "black", boil = 1.5,
		cracks = { n = 10, seed = 7, len = 0.9, w = 0.02, col = "black", r0 = 0.1 },
		splat = { { 0, 0.05, 0.12, "black", 12 } },
		streaks = { { 0, 0.1, 2, 3.2, 0.02, "black" }, { -0.3, 0.14, -4, 1.4, 0.01, "black" } },
		rects = { { 0.02, -0.7, 2.6, 0.14, 90, "black", 1 } },
		cam = { dx = -0.5, dy = 0.4, zoom = 1.32, roll = -6 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rays = { n = 30, seed = 95, r0 = 0.3, r1 = 2.0, w = 0.016, col = "white" },
		rings = { { 0, 0.05, 0.3, 0.016, "white" }, { 0, 0.05, 0.5, 0.008, "edge" }, { 0, 0.05, 0.74, 0.004, "white" } },
		cam = { dx = 0.3, dy = -0.2, zoom = 1.24, roll = 4 },
	},
	{
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.2,
		rays = { n = 64, seed = 96, r0 = 0.5, r1 = 2.0, w = 0.008, col = "ink" },
		dots = { { 0.6, 0.26, 0.6, 0.34, 0, 0.05, 0.016, "ink" }, { -0.6, -0.3, 0.6, 0.34, 180, 0.05, 0.016, "ink" } },
		rects = { { 0.02, -0.7, 2.6, 0.1, 90, "ink", 1 }, { 0, 0.22, 3.6, 0.012, 0, "ink", 1 }, { 0, 0.27, 2.2, 0.006, 0, "ink", 1 } },
		hatch = { { 0.36, -0.3, 0.3, 0.3, 0, 10, 2, "ink", 0.005 } },
		cam = { dx = -0.2, dy = 0.2, zoom = 1.16, roll = -2 },
	},
	{
		n = 2, bg = "black", fig = "white", flash = { "edge", 0.2 },
		rays = { n = 22, seed = 97, r0 = 0.5, r1 = 2.0, w = 0.02, col = "white" },
		cam = { dx = 0.1, dy = -0.1, zoom = 1.1, roll = 1 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.6 }, cam = { dx = -0.05, dy = 0.05, zoom = 1.07, roll = -1 } },
	{ n = 2, bg = "tone", flash = { "edge", 0.4 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
	{ n = 4, bg = "tone", flash = { "white", 0.2 } },
}

M.Impact = Seq

return Kit.finalize(M)
