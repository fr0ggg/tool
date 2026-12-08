--[[
	COREOGRAFIA - "Eclipse Blade"
	Dati puri: pose, spostamenti, camera, eventi. Niente API Roblox.

	Spazio "stage": l'origine e' il bersaglio a terra. L'attaccante parte a z = +14
	e guarda verso -Z (cioe' verso il bersaglio). y = altezza dei piedi da terra.

	Pose: per ogni giunto {x, y, z} in gradi (rig R15).
	  x+ = alza in avanti / piega indietro il busto     y+ = ruota a sinistra     z+ = apre verso destra
	Giunti: Ro (bacino), W (vita), N (collo), RS/RE/RW (spalla/gomito/polso destro),
	        LS/LE/LW, RH/RK/RA (anca/ginocchio/caviglia destra), LH/LK/LA,
	        G (impugnatura della spada), Off (spostamento {x, y, z} del bacino in studs)

	I tempi sono in "tempo coreografia": gli impact frames fermano il tempo (hitstop)
	e allungano la durata reale.
]]

local Choreography = {}

---------------------------------------------------------------------
-- BATTUTE
---------------------------------------------------------------------
local B = {
	strike = 0.75, -- il fulmine consegna la spada
	stance = 1.35, -- posizione di iai
	dash = 1.95, -- scatto
	hit1 = 2.07, -- taglio passante
	hit2 = 2.50, -- taglio in rotazione
	hit3 = 2.85, -- fendente diagonale
	launch = 3.30, -- montante
	leap = 3.74, -- salto
	flurry = { 3.95, 4.10, 4.25, 4.40, 4.55, 4.70 }, -- raffica in aria
	rise = 4.85, -- lama d'energia
	slam = 5.40, -- schianto
	crash = 5.50, -- impatto a terra
	land = 5.90, -- atterraggio
	charge = 6.15, -- carica finale + eclissi
	peak = 7.25, -- la carica si chiude
	iaiGo = 7.60, -- scatto finale
	iai = 7.63, -- il taglio
	iaiEnd = 7.70,
	flick = 8.38, -- scrollata della lama
	final = 8.70, -- i tagli esplodono
	dissolve = 9.90, -- la spada svanisce
	release = 10.25, -- la camera torna al giocatore
	finish = 10.60,
}
Choreography.Beats = B
Choreography.Duration = B.finish

Choreography.Joints = {
	"Ro", "W", "N", "RS", "RE", "RW", "LS", "LE", "LW", "RH", "RK", "RA", "LH", "LK", "LA", "G", "Off",
}

-- posizioni chiave nello stage
Choreography.StartZ = 14
local START = { 0, 0, 14 }
local AIR = { 0, 16.8, 0 } -- dove resta sospeso il bersaglio
Choreography.AirPoint = AIR
Choreography.EclipsePoint = { 0, 34, -46 }
Choreography.EndAttacker = { -1.5, 0, -10 }
Choreography.EndTarget = { 0, 0, 1.4 }

---------------------------------------------------------------------
-- POSE ATTACCANTE
---------------------------------------------------------------------
local function mix(base, over)
	local out = {}
	for k, v in pairs(base) do
		out[k] = v
	end
	for k, v in pairs(over) do
		out[k] = v
	end
	return out
end

local A = {}

A.idle = {
	RS = { 0, 0, 8 }, RE = { 10, 0, 0 }, LS = { 0, 0, -8 }, LE = { 10, 0, 0 },
	RH = { 0, 0, 4 }, LH = { 0, 0, -4 }, G = { -30, 0, 0 },
}

-- braccio al cielo, sguardo in alto
A.reach = {
	Ro = { 4, 0, 0 }, W = { 10, 0, 0 }, N = { 24, 0, 0 },
	RS = { 176, 0, 6 }, RE = { 4, 0, 0 }, G = { -90, 0, 0 },
	LS = { -22, 0, -28 }, LE = { 22, 0, 0 },
	RH = { -6, 0, 7 }, LH = { 10, 0, -7 }, LK = { -12, 0, 0 },
	Off = { 0, 0.03, 0 },
}

-- il fulmine colpisce: le ginocchia cedono un attimo
A.catch = mix(A.reach, {
	W = { -4, 0, 0 }, N = { 12, 0, 0 }, RS = { 170, 0, 4 }, RE = { 18, 0, 0 },
	RH = { 22, 0, 8 }, RK = { -44, 0, 0 }, RA = { 18, 0, 0 },
	LH = { 26, 0, -8 }, LK = { -50, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.11, 0 },
})

-- la spada scende in un arco davanti al corpo
A.flourish = {
	W = { -6, -18, 0 }, N = { 0, 12, 0 },
	RS = { 78, -10, 12 }, RE = { 12, 0, 0 }, G = { -50, 0, 0 },
	LS = { 8, 0, -22 }, LE = { 30, 0, 0 },
	RH = { 14, 0, 9 }, RK = { -22, 0, 0 }, LH = { -10, 0, -9 }, LK = { -14, 0, 0 },
	Off = { 0, 0.11, 0 },
}

-- iai: accovacciato, spada al fianco sinistro, punta dietro
A.iai = {
	Ro = { -14, 0, 0 }, W = { -22, 42, 0 }, N = { 16, -38, 0 },
	RS = { 42, 62, 0 }, RE = { 58, 0, 0 }, G = { -26, 132, -96 },
	LS = { 12, 0, -10 }, LE = { 74, 0, 0 },
	RH = { 74, 0, 10 }, RK = { -92, 0, 0 }, RA = { 20, 0, 0 },
	LH = { -22, 0, -12 }, LK = { -58, 0, 0 }, LA = { 34, 0, 0 },
	Off = { 0, -0.45, 0 },
}

A.iaiDeep = mix(A.iai, {
	Ro = { -20, 0, 0 }, W = { -26, 50, 0 }, N = { 22, -44, 0 },
	RH = { 82, 0, 10 }, RK = { -104, 0, 0 }, Off = { 0, -0.5, 0 },
	G = { -34, 143, -100 },
})

-- meta' scatto: il braccio parte da sinistra
A.dashWind = {
	Ro = { -34, 0, 0 }, W = { -14, 34, 0 }, N = { 30, -24, 0 },
	RS = { 64, 66, 0 }, RE = { 24, 0, 0 }, G = { -66, 118, -73 },
	LS = { -44, 0, -24 }, LE = { 24, 0, 0 },
	RH = { 84, 0, 0 }, RK = { -64, 0, 0 }, LH = { -48, 0, 0 }, LK = { -18, 0, 0 },
	Off = { 0, -0.24, 0 },
}

-- taglio passante concluso: braccio tutto a destra, busto in torsione
A.dashCut = {
	Ro = { -30, 0, 0 }, W = { -8, -52, 0 }, N = { 22, 34, 0 },
	RS = { 14, -24, 96 }, RE = { 8, 0, 0 }, G = { -62, 0, 0 },
	LS = { -52, 0, -34 }, LE = { 30, 0, 0 },
	RH = { 82, 0, 0 }, RK = { -72, 0, 0 }, RA = { 10, 0, 0 },
	LH = { -52, 0, 0 }, LK = { -22, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.32, 0 },
}

-- giravolta
A.spin = {
	W = { -4, -30, 0 }, N = { 0, -20, 0 },
	RS = { 28, -42, 62 }, RE = { 30, 0, 0 }, G = { -40, 0, 0 },
	LS = { 30, 0, -40 }, LE = { 70, 0, 0 },
	RH = { 24, 0, 0 }, RK = { -34, 0, 0 }, LH = { -8, 0, 0 }, LK = { -44, 0, 0 },
	Off = { 0, -0.03, 0 },
}

-- taglio dal basso verso l'alto: partenza (basso a sinistra)
A.riseStart = {
	Ro = { -10, 0, 0 }, W = { -22, 52, 0 }, N = { 14, -40, 0 },
	RS = { 30, 76, 0 }, RE = { 22, 0, 0 }, G = { -50, 0, 0 },
	LS = { -10, 0, -30 }, LE = { 40, 0, 0 },
	RH = { 50, 0, 8 }, RK = { -70, 0, 0 }, RA = { 14, 0, 0 },
	LH = { -16, 0, -10 }, LK = { -40, 0, 0 }, LA = { 24, 0, 0 },
	Off = { 0, -0.18, 0 },
}

-- ... arrivo (alto a destra)
A.riseEnd = {
	W = { 8, -42, 0 }, N = { -4, 30, 0 },
	RS = { 150, 0, 50 }, RE = { 6, 0, 0 }, G = { -62, 0, 0 },
	LS = { -30, 0, -44 }, LE = { 24, 0, 0 },
	RH = { 16, 0, 10 }, RK = { -20, 0, 0 }, LH = { -20, 0, -12 }, LK = { -26, 0, 0 },
	Off = { 0, 0.02, 0 },
}

-- fendente diagonale: caricamento sopra la spalla destra
A.downStart = {
	W = { 12, -26, 0 }, N = { -8, 20, 0 },
	RS = { 166, 0, 26 }, RE = { 44, 0, 0 }, G = { -18, 0, 0 },
	LS = { 60, 0, -20 }, LE = { 50, 0, 0 },
	RH = { 10, 0, 10 }, RK = { -16, 0, 0 }, LH = { -14, 0, -10 }, LK = { -20, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- ... chiusura (basso a sinistra, corpo raccolto)
A.downEnd = {
	Ro = { -12, 0, 0 }, W = { -36, 46, 0 }, N = { 24, -34, 0 },
	RS = { 36, 66, 0 }, RE = { 10, 0, 0 }, G = { -5, -59, 49 },
	LS = { -30, 0, -30 }, LE = { 30, 0, 0 },
	RH = { 52, 0, 8 }, RK = { -72, 0, 0 }, RA = { 16, 0, 0 },
	LH = { 22, 0, -8 }, LK = { -48, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.05, 0 },
}

-- caricamento del montante: bassissimo, spada dietro
A.upCrouch = {
	Ro = { -24, 0, 0 }, W = { -30, -36, 0 }, N = { 34, 26, 0 },
	RS = { -44, 0, 26 }, RE = { 30, 0, 0 }, G = { -68, -95, -67 },
	LS = { 40, 0, -16 }, LE = { 60, 0, 0 },
	RH = { 86, 0, 8 }, RK = { -112, 0, 0 }, RA = { 26, 0, 0 },
	LH = { 62, 0, -8 }, LK = { -98, 0, 0 }, LA = { 32, 0, 0 },
	Off = { 0, -0.42, 0 },
}

-- montante: tutto disteso verso il cielo
A.uppercut = {
	Ro = { 8, 0, 0 }, W = { 14, 22, 0 }, N = { 22, -10, 0 },
	RS = { 186, 0, 4 }, RE = { 0, 0, 0 }, G = { -82, 0, 0 },
	LS = { -36, 0, -30 }, LE = { 20, 0, 0 },
	RH = { 12, 0, 4 }, RK = { -6, 0, 0 }, LH = { -22, 0, -4 }, LK = { -34, 0, 0 },
	Off = { 0, 0.03, 0 },
}

A.crouch = {
	Ro = { -16, 0, 0 }, W = { -20, 0, 0 }, N = { 30, 0, 0 },
	RS = { -20, 0, 34 }, RE = { 24, 0, 0 }, G = { -44, 179, 19 },
	LS = { -20, 0, -26 }, LE = { 30, 0, 0 },
	RH = { 80, 0, 8 }, RK = { -110, 0, 0 }, RA = { 30, 0, 0 },
	LH = { 70, 0, -8 }, LK = { -104, 0, 0 }, LA = { 32, 0, 0 },
	Off = { 0, -0.5, 0 },
}

-- salto: corpo teso, spada che segue
A.leap = {
	W = { 10, 0, 0 }, N = { 20, 0, 0 },
	RS = { -34, 0, 30 }, RE = { 10, 0, 0 }, G = { -44, 0, 0 },
	LS = { 164, 0, -14 }, LE = { 10, 0, 0 },
	RH = { 34, 0, 4 }, RK = { -66, 0, 0 }, LH = { -12, 0, -4 }, LK = { -12, 0, 0 },
}

-- raffica: due pose che si alternano (la spada spazza da un lato all'altro)
A.airA = {
	Ro = { -16, 0, 0 }, W = { -6, -50, 0 }, N = { 14, 32, 0 },
	RS = { 30, -20, 98 }, RE = { 6, 0, 0 }, G = { -64, 0, 0 },
	LS = { -40, 0, -50 }, LE = { 40, 0, 0 },
	RH = { 60, 0, 6 }, RK = { -96, 0, 0 }, LH = { -30, 0, -6 }, LK = { -40, 0, 0 },
}

A.airB = {
	Ro = { -22, 0, 0 }, W = { -30, 48, 0 }, N = { 26, -34, 0 },
	RS = { 44, 70, 0 }, RE = { 10, 0, 0 }, G = { -56, 0, 0 },
	LS = { -50, 0, -36 }, LE = { 20, 0, 0 },
	RH = { -24, 0, 6 }, RK = { -50, 0, 0 }, LH = { 66, 0, -6 }, LK = { -100, 0, 0 },
}

-- caricamento dello schianto: due mani sopra la testa
A.slamWind = {
	Ro = { 10, 0, 0 }, W = { 22, 0, 0 }, N = { -14, 0, 0 },
	RS = { 172, 0, 8 }, RE = { 36, 0, 0 }, G = { -12, 0, 0 },
	LS = { 172, 0, -8 }, LE = { 36, 0, 0 },
	RH = { -16, 0, 6 }, RK = { -84, 0, 0 }, LH = { 12, 0, -6 }, LK = { -104, 0, 0 },
}

A.slamHit = {
	Ro = { -10, 0, 0 }, W = { -42, 0, 0 }, N = { 22, 0, 0 },
	RS = { 56, 8, 4 }, RE = { 8, 0, 0 }, G = { -52, 0, 0 },
	LS = { 56, -8, -4 }, LE = { 8, 0, 0 },
	RH = { 62, 0, 8 }, RK = { -44, 0, 0 }, LH = { 58, 0, -8 }, LK = { -40, 0, 0 },
}

A.tuck = {
	W = { -30, 0, 0 }, N = { -10, 0, 0 },
	RS = { 20, 0, 44 }, RE = { 40, 0, 0 }, G = { -30, 0, 0 },
	LS = { 20, 0, -40 }, LE = { 60, 0, 0 },
	RH = { 100, 0, 6 }, RK = { -124, 0, 0 }, LH = { 100, 0, -6 }, LK = { -124, 0, 0 },
}

-- atterraggio a tre punti
A.landing = {
	Ro = { -20, 0, 0 }, W = { -34, 14, 0 }, N = { 42, -10, 0 },
	RS = { -24, 0, 72 }, RE = { 10, 0, 0 }, G = { -42, 141, 48 },
	LS = { 50, 0, -18 }, LE = { 14, 0, 0 },
	RH = { 96, 0, 12 }, RK = { -122, 0, 0 }, RA = { 30, 0, 0 },
	LH = { 30, 0, -30 }, LK = { -100, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.58, 0 },
}

-- carica: spada verticale davanti al viso, due mani
A.chargeUp = {
	W = { 0, 0, 0 }, N = { -6, 0, 0 },
	RS = { 72, 24, 0 }, RE = { 96, 0, 0 }, G = { -84, 0, 0 },
	LS = { 72, -24, 0 }, LE = { 96, 0, 0 },
	RH = { 6, 0, 12 }, RK = { -14, 0, 0 }, LH = { -4, 0, -12 }, LK = { -12, 0, 0 },
	Off = { 0, 0.12, 0 },
}

A.chargeHold = mix(A.chargeUp, {
	W = { 4, 0, 0 }, N = { -12, 0, 0 },
	RS = { 78, 24, 0 }, LS = { 78, -24, 0 },
	RH = { 10, 0, 16 }, RK = { -24, 0, 0 }, LH = { -2, 0, -16 }, LK = { -22, 0, 0 },
	Off = { 0, 0.13, 0 },
})

-- fine del taglio iai: affondo lunghissimo
A.iaiCut = {
	Ro = { -34, 0, 0 }, W = { -6, -56, 0 }, N = { 30, 40, 0 },
	RS = { 20, -30, 100 }, RE = { 4, 0, 0 }, G = { -70, 0, 0 },
	LS = { -56, 0, -30 }, LE = { 24, 0, 0 },
	RH = { 92, 0, 0 }, RK = { -84, 0, 0 }, RA = { 14, 0, 0 },
	LH = { -60, 0, 0 }, LK = { -14, 0, 0 }, LA = { 30, 0, 0 },
	Off = { 0, -0.41, 0 },
}

-- si rialza piano
A.riseSlow = {
	Ro = { -8, 0, 0 }, W = { -4, -20, 0 }, N = { 6, 14, 0 },
	RS = { 10, -10, 58 }, RE = { 10, 0, 0 }, G = { -52, 0, 0 },
	LS = { -10, 0, -14 }, LE = { 18, 0, 0 },
	RH = { 30, 0, 8 }, RK = { -36, 0, 0 }, LH = { -20, 0, -8 }, LK = { -12, 0, 0 },
	Off = { 0, 0.04, 0 },
}

-- scrollata: la lama scatta verso terra
A.flick = {
	W = { 2, -8, 0 }, N = { -4, 6, 0 },
	RS = { 4, 0, 34 }, RE = { 4, 0, 0 }, G = { -59, -100, 16 },
	LS = { 0, 0, -10 }, LE = { 12, 0, 0 },
	RH = { 4, 0, 8 }, RK = { -6, 0, 0 }, LH = { -4, 0, -8 }, LK = { -6, 0, 0 },
	Off = { 0, 0.09, 0 },
}

-- il "click": testa bassa, polso che gira
A.click = mix(A.flick, {
	N = { -14, 0, 0 }, RS = { 8, 0, 26 }, RE = { 14, 0, 0 }, G = { -59, -77, 18 },
	Off = { 0, 0.09, 0 },
})

-- finale: spada sulla spalla, sguardo all'indietro
A.shoulder = {
	W = { 2, 24, 0 }, N = { 0, 62, 0 },
	RS = { 62, 0, 14 }, RE = { 128, 0, 0 }, G = { 12, 0, 0 },
	LS = { 0, 0, -12 }, LE = { 16, 0, 0 },
	RH = { 2, 0, 10 }, RK = { -4, 0, 0 }, LH = { -6, 0, -10 }, LK = { -10, 0, 0 },
	Off = { 0, 0.11, 0 },
}

---------------------------------------------------------------------
-- POSE BERSAGLIO
---------------------------------------------------------------------
local T = {}

T.idle = {
	RS = { 0, 0, 8 }, RE = { 10, 0, 0 }, LS = { 0, 0, -8 }, LE = { 10, 0, 0 },
	RH = { 0, 0, 4 }, LH = { 0, 0, -4 },
}

T.guard = {
	W = { 6, 0, 0 }, N = { -6, 0, 0 },
	RS = { 72, 0, 16 }, RE = { 82, 0, 0 }, LS = { 72, 0, -16 }, LE = { 82, 0, 0 },
	RH = { -16, 0, 6 }, RK = { -12, 0, 0 }, LH = { 22, 0, -6 }, LK = { -28, 0, 0 },
	Off = { 0, 0.07, 0 },
}

T.hit1 = {
	W = { 20, -32, 0 }, N = { 16, -22, 10 },
	RS = { 20, 0, 82 }, RE = { 30, 0, 0 }, LS = { -34, 0, -62 }, LE = { 20, 0, 0 },
	RH = { 22, 0, 8 }, RK = { -32, 0, 0 }, LH = { -22, 0, -8 }, LK = { -12, 0, 0 },
	Off = { 0, 0.03, 0 },
}

T.stagger = {
	W = { -16, 20, 0 }, N = { -10, 0, 0 },
	RS = { 20, 0, 14 }, RE = { 22, 0, 0 }, LS = { 30, 0, -20 }, LE = { 32, 0, 0 },
	RH = { 30, 0, 8 }, RK = { -44, 0, 0 }, LH = { 4, 0, -8 }, LK = { -30, 0, 0 },
	Off = { 0, 0.12, 0 },
}

T.hit2 = {
	W = { 24, 14, 0 }, N = { 26, 0, 0 },
	RS = { -52, 0, 42 }, RE = { 30, 0, 0 }, LS = { -52, 0, -42 }, LE = { 30, 0, 0 },
	RH = { -20, 0, 8 }, RK = { -30, 0, 0 }, LH = { 14, 0, -8 }, LK = { -40, 0, 0 },
	Off = { 0, 0.09, 0 },
}

T.hit3 = {
	W = { -42, -20, 0 }, N = { -26, 0, 0 },
	RS = { 36, 0, 10 }, RE = { 24, 0, 0 }, LS = { 36, 0, -10 }, LE = { 24, 0, 0 },
	RH = { 46, 0, 8 }, RK = { -82, 0, 0 }, RA = { 20, 0, 0 }, LH = { 30, 0, -8 }, LK = { -72, 0, 0 }, LA = { 24, 0, 0 },
	Off = { 0, -0.19, 0 },
}

T.launched = {
	W = { 32, 0, 0 }, N = { 30, 0, 0 },
	RS = { -40, 0, 62 }, RE = { 20, 0, 0 }, LS = { -40, 0, -62 }, LE = { 20, 0, 0 },
	RH = { -20, 0, 10 }, RK = { -40, 0, 0 }, LH = { 10, 0, -10 }, LK = { -60, 0, 0 },
}

T.airA = {
	W = { -30, 30, 0 }, N = { -16, 20, 0 },
	RS = { 62, 0, 50 }, RE = { 40, 0, 0 }, LS = { -30, 0, -72 }, LE = { 20, 0, 0 },
	RH = { 52, 0, 8 }, RK = { -72, 0, 0 }, LH = { -20, 0, -8 }, LK = { -30, 0, 0 },
}

T.airB = {
	W = { 26, -36, 0 }, N = { 24, -20, 0 },
	RS = { -50, 0, 72 }, RE = { 20, 0, 0 }, LS = { 72, 0, -40 }, LE = { 50, 0, 0 },
	RH = { -26, 0, 8 }, RK = { -40, 0, 0 }, LH = { 56, 0, -8 }, LK = { -82, 0, 0 },
}

T.slammed = {
	W = { -46, 0, 0 }, N = { -30, 0, 0 },
	RS = { 62, 0, 20 }, RE = { 10, 0, 0 }, LS = { 62, 0, -20 }, LE = { 10, 0, 0 },
	RH = { 72, 0, 8 }, RK = { -20, 0, 0 }, LH = { 72, 0, -8 }, LK = { -20, 0, 0 },
	Off = { 0, -2.53, 0 },
}

T.lying = {
	N = { 8, 14, 0 },
	RS = { 0, 0, 76 }, RE = { 14, 0, 0 }, LS = { 0, 0, -70 }, LE = { 30, 0, 0 },
	RH = { 0, 0, 14 }, RK = { -10, 0, 0 }, LH = { 6, 0, -16 }, LK = { -26, 0, 0 },
	Off = { 0, -2.15, 0 },
}

T.knees = {
	Ro = { -10, 0, 0 }, W = { -34, 0, 0 }, N = { 26, 0, 0 },
	RS = { 30, 0, 10 }, RE = { 22, 0, 0 }, LS = { 52, 0, -14 }, LE = { 40, 0, 0 },
	RH = { 96, 0, 8 }, RK = { -100, 0, 0 }, RA = { 14, 0, 0 },
	LH = { 12, 0, -6 }, LK = { -96, 0, 0 }, LA = { -30, 0, 0 },
	Off = { 0, -0.65, 0 },
}

T.hunched = {
	W = { -22, 10, 0 }, N = { 12, 0, 0 },
	RS = { 20, 26, 0 }, RE = { 72, 0, 0 }, LS = { 6, 0, -10 }, LE = { 16, 0, 0 },
	RH = { 16, 0, 7 }, RK = { -26, 0, 0 }, LH = { -4, 0, -8 }, LK = { -20, 0, 0 },
	Off = { 0, 0.12, 0 },
}

T.cut = {
	W = { 18, 0, 0 }, N = { 28, 0, 0 },
	RS = { -16, 0, 30 }, RE = { 26, 0, 0 }, LS = { -16, 0, -30 }, LE = { 26, 0, 0 },
	RH = { 6, 0, 6 }, RK = { -6, 0, 0 }, LH = { -6, 0, -6 }, LK = { -8, 0, 0 },
	Off = { 0, 0.09, 0 },
}

T.blast = {
	W = { 34, 0, 0 }, N = { 34, 0, 0 },
	RS = { -30, 0, 96 }, RE = { 10, 0, 0 }, LS = { -30, 0, -96 }, LE = { 10, 0, 0 },
	RH = { -26, 0, 26 }, RK = { -36, 0, 0 }, LH = { -10, 0, -26 }, LK = { -52, 0, 0 },
}

---------------------------------------------------------------------
-- TRACCE POSE
---------------------------------------------------------------------
local fl = B.flurry

-- le pose con il loro nome (comodo per provarle una a una)
Choreography.PoseLibrary = { A = A, T = T }

Choreography.AttackerPoses = {
	{ t = 0.00, p = A.idle },
	{ t = 0.42, p = A.reach, e = "backOut" },
	{ t = B.strike, p = A.reach },
	{ t = 0.84, p = A.catch, e = "quartOut" },
	{ t = 1.00, p = A.reach, e = "sineInOut" },
	{ t = 1.18, p = A.flourish, e = "quadInOut" },
	{ t = B.stance, p = A.iai, e = "quartOut" },
	{ t = 1.90, p = A.iaiDeep, e = "sineInOut" },
	{ t = 2.01, p = A.dashWind, e = "quadOut" },
	{ t = B.hit1, p = A.dashCut, e = "quadIn" },
	{ t = 2.20, p = A.dashCut },
	{ t = 2.34, p = A.spin, e = "quadInOut" },
	{ t = 2.45, p = A.riseStart, e = "quadOut" },
	{ t = B.hit2, p = A.riseEnd, e = "quadIn" },
	{ t = 2.62, p = A.riseEnd },
	{ t = 2.76, p = A.downStart, e = "quadOut" },
	{ t = B.hit3, p = A.downEnd, e = "cubicIn" },
	{ t = 2.98, p = A.downEnd },
	{ t = 3.16, p = A.upCrouch, e = "quartOut" },
	{ t = 3.23, p = A.upCrouch },
	{ t = B.launch, p = A.uppercut, e = "quadIn" },
	{ t = 3.46, p = A.uppercut },
	{ t = 3.64, p = A.crouch, e = "quadInOut" },
	{ t = B.leap, p = A.crouch },
	{ t = 3.84, p = A.leap, e = "quartOut" },
	{ t = fl[1] - 0.05, p = A.airB, e = "quadOut" },
	{ t = fl[1], p = A.airA, e = "quadIn" },
	{ t = fl[2] - 0.05, p = A.airA },
	{ t = fl[2], p = A.airB, e = "quadIn" },
	{ t = fl[3] - 0.05, p = A.airB },
	{ t = fl[3], p = A.airA, e = "quadIn" },
	{ t = fl[4] - 0.05, p = A.airA },
	{ t = fl[4], p = A.airB, e = "quadIn" },
	{ t = fl[5] - 0.05, p = A.airB },
	{ t = fl[5], p = A.airA, e = "quadIn" },
	{ t = fl[6] - 0.05, p = A.airA },
	{ t = fl[6], p = A.airB, e = "quadIn" },
	{ t = fl[6] + 0.05, p = A.airB },
	{ t = B.rise + 0.08, p = A.slamWind, e = "quartOut" },
	{ t = 5.27, p = A.slamWind },
	{ t = B.slam, p = A.slamHit, e = "cubicIn" },
	{ t = 5.48, p = A.slamHit },
	{ t = 5.66, p = A.tuck, e = "quadOut" },
	{ t = 5.80, p = A.tuck },
	{ t = B.land, p = A.landing, e = "quadIn" },
	{ t = 6.20, p = A.landing },
	{ t = 6.62, p = A.chargeUp, e = "sineInOut" },
	{ t = 7.05, p = A.chargeHold, e = "sineInOut" },
	{ t = B.peak + 0.12, p = A.iai, e = "quartOut" },
	{ t = B.iaiGo, p = A.iaiDeep, e = "sineInOut" },
	{ t = B.iai, p = A.iaiCut, e = "quadIn" },
	{ t = 7.95, p = A.iaiCut },
	{ t = 8.30, p = A.riseSlow, e = "sineInOut" },
	{ t = B.flick, p = A.riseSlow },
	{ t = B.flick + 0.07, p = A.flick, e = "expoOut" },
	{ t = 8.60, p = A.flick },
	{ t = B.final, p = A.click, e = "quartOut" },
	{ t = 9.05, p = A.click },
	{ t = 9.50, p = A.shoulder, e = "sineInOut" },
	{ t = B.finish, p = A.shoulder },
}

Choreography.TargetPoses = {
	{ t = 0.00, p = T.idle },
	{ t = 0.80, p = T.idle },
	{ t = 1.00, p = T.guard, e = "backOut" },
	{ t = B.hit1 - 0.02, p = T.guard },
	{ t = B.hit1, p = T.hit1, e = "linear" },
	{ t = 2.30, p = T.stagger, e = "quadOut" },
	{ t = B.hit2 - 0.02, p = T.stagger },
	{ t = B.hit2, p = T.hit2, e = "linear" },
	{ t = 2.70, p = T.stagger, e = "quadOut" },
	{ t = B.hit3 - 0.02, p = T.stagger },
	{ t = B.hit3, p = T.hit3, e = "linear" },
	{ t = B.launch - 0.02, p = T.hit3 },
	{ t = B.launch, p = T.launched, e = "linear" },
	{ t = fl[1] - 0.02, p = T.launched },
	{ t = fl[1], p = T.airA, e = "linear" },
	{ t = fl[2] - 0.02, p = T.airA },
	{ t = fl[2], p = T.airB, e = "linear" },
	{ t = fl[3] - 0.02, p = T.airB },
	{ t = fl[3], p = T.airA, e = "linear" },
	{ t = fl[4] - 0.02, p = T.airA },
	{ t = fl[4], p = T.airB, e = "linear" },
	{ t = fl[5] - 0.02, p = T.airB },
	{ t = fl[5], p = T.airA, e = "linear" },
	{ t = fl[6] - 0.02, p = T.airA },
	{ t = fl[6], p = T.airB, e = "linear" },
	{ t = 5.10, p = T.launched, e = "sineInOut" },
	{ t = B.slam - 0.02, p = T.launched },
	{ t = B.slam, p = T.slammed, e = "linear" },
	{ t = B.crash, p = T.slammed },
	{ t = 5.68, p = T.lying, e = "quadOut" },
	{ t = 6.35, p = T.lying },
	{ t = 6.95, p = T.knees, e = "sineInOut" },
	{ t = 7.10, p = T.knees },
	{ t = 7.45, p = T.hunched, e = "sineInOut" },
	{ t = B.iai - 0.01, p = T.hunched },
	{ t = B.iai, p = T.cut, e = "linear" },
	{ t = B.final - 0.01, p = T.cut },
	{ t = B.final, p = T.blast, e = "linear" },
	{ t = 9.45, p = T.blast },
	{ t = 9.95, p = T.lying, e = "quadIn" },
	{ t = B.finish, p = T.lying },
}

---------------------------------------------------------------------
-- TRACCE RADICE  (pos = {x, y, z} stage, rot = {beccheggio, imbardata, rollio} gradi)
---------------------------------------------------------------------
local function nearestAngle(prev, a)
	while a - prev > 180 do
		a = a - 360
	end
	while a - prev < -180 do
		a = a + 360
	end
	return a
end

local function faceYaw(x, z, tx, tz)
	-- imbardata per guardare dal punto (x, z) verso (tx, tz)
	return math.deg(math.atan2(x - tx, z - tz))
end

local aRoot = {
	{ t = 0.00, pos = START, rot = { 0, 0, 0 } },
	{ t = B.dash, pos = START, rot = { 0, 0, 0 } },
	{ t = B.hit1, pos = { -1.6, 0, -0.5 }, rot = { 0, 0, 0 }, e = "quadIn" },
	{ t = 2.20, pos = { -1.6, 0, -5.5 }, rot = { 0, 0, 0 }, e = "expoOut" },
	{ t = 2.46, pos = { -0.5, 0, -2.5 }, rot = { 0, -204, 0 }, e = "quadInOut" },
	{ t = B.hit2, pos = { -0.4, 0, -2.4 }, rot = { 0, -180, 0 } },
	{ t = 2.72, pos = { -0.3, 0, -2.5 }, rot = { 0, -180, 0 } },
	{ t = B.hit3, pos = { 0.2, 0, -2.1 }, rot = { 0, -180, 0 }, e = "quadOut" },
	{ t = 3.16, pos = { 0.1, 0, -2.2 }, rot = { 0, -180, 0 } },
	{ t = B.launch, pos = { 0, 0.4, -1.9 }, rot = { 0, -180, 0 }, e = "quadIn" },
	{ t = 3.44, pos = { 0, 2.4, -1.9 }, rot = { 0, -180, 0 }, e = "quadOut" },
	{ t = 3.64, pos = { 0, 0, -2.0 }, rot = { 0, -180, 0 }, e = "quadIn" },
	{ t = B.leap, pos = { 0, 0, -2.0 }, rot = { 0, -180, 0 } },
}

-- raffica: l'attaccante schizza da un punto all'altro attorno al bersaglio sospeso
local flurryPoints = {
	{ 4.5, 16.5, 1.5 },
	{ -4.2, 18.6, -1.5 },
	{ -2.5, 14.8, 4.0 },
	{ 3.0, 19.2, -3.5 },
	{ -4.5, 16.0, -2.5 },
	{ 0.0, 21.5, 3.6 },
}
Choreography.FlurryPoints = flurryPoints

local yaw = -180
for i = 1, #flurryPoints do
	local p = flurryPoints[i]
	yaw = nearestAngle(yaw, faceYaw(p[1], p[3], AIR[1], AIR[3]))
	local pitch = -18
	if p[2] > AIR[2] + 1 then
		pitch = -34
	elseif p[2] < AIR[2] - 1 then
		pitch = 12
	end
	local roll = 22
	if i % 2 == 0 then
		roll = -22
	end
	table.insert(aRoot, { t = fl[i], pos = p, rot = { pitch, yaw, roll }, e = "quartOut" })
	table.insert(aRoot, { t = fl[i] + 0.06, pos = { p[1] * 1.06, p[2] + 0.1, p[3] * 1.06 }, rot = { pitch, yaw, roll } })
end

local Y0 = nearestAngle(yaw, 0) -- "guarda il bersaglio da +Z", senza giri a vuoto

local tail = {
	{ t = B.rise + 0.02, pos = { 0, 25, 3.5 }, rot = { 6, Y0, 0 }, e = "quartOut" },
	{ t = 5.27, pos = { 0, 26.6, 3.9 }, rot = { 18, Y0, 0 }, e = "sineInOut" },
	{ t = B.slam, pos = { 0, 20.6, 2.6 }, rot = { -384, Y0, 0 }, e = "cubicIn" }, -- capriola in avanti
	{ t = 5.50, pos = { 0, 18.5, 4.2 }, rot = { -372, Y0, 0 }, e = "quadOut" },
	{ t = 5.86, pos = { 0, 0.6, 12.8 }, rot = { 0, Y0, 0 }, e = "quadIn" }, -- salto mortale all'indietro
	{ t = B.land, pos = { 0, 0, 13.2 }, rot = { 0, Y0, 0 } },
	{ t = 6.14, pos = { 0, 0, 14.6 }, rot = { 0, Y0, 0 }, e = "expoOut" },
	{ t = B.iaiGo, pos = { 0, 0, 14.6 }, rot = { 0, Y0, 0 } },
	{ t = B.iai, pos = { -1.5, 0, -1.0 }, rot = { 0, Y0, 0 } },
	{ t = B.iaiEnd, pos = { -1.5, 0, -10 }, rot = { 0, Y0, 0 }, e = "quartOut" },
	{ t = B.finish, pos = Choreography.EndAttacker, rot = { 0, Y0, 0 } },
}
for i = 1, #tail do
	table.insert(aRoot, tail[i])
end
Choreography.AttackerRoot = aRoot

Choreography.TargetRoot = {
	{ t = 0.00, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 0.80, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 1.00, pos = { 0, 0, -0.6 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = B.hit1, pos = { 0, 0, -0.6 }, rot = { 0, 180, 0 } },
	{ t = 2.28, pos = { 0.9, 0, -0.5 }, rot = { 0, 150, -6 }, e = "expoOut" },
	{ t = B.hit2, pos = { 0.9, 0, -0.5 }, rot = { 0, 150, 0 } },
	{ t = 2.60, pos = { 0.7, 0.5, 0.5 }, rot = { 8, 196, 0 }, e = "quadOut" },
	{ t = 2.72, pos = { 0.6, 0, 0.8 }, rot = { 0, 200, 0 }, e = "quadIn" },
	{ t = B.hit3, pos = { 0.6, 0, 0.8 }, rot = { 0, 200, 0 } },
	{ t = 3.02, pos = { 0.3, 0, 1.2 }, rot = { -6, 186, 4 }, e = "expoOut" },
	{ t = B.launch, pos = { 0.2, 0, 1.1 }, rot = { 0, 180, 0 } },
	{ t = 3.86, pos = { 0, 16.2, 0 }, rot = { 96, 240, 0 }, e = "quartOut" },
	{ t = fl[1], pos = { 0, 16.5, 0 }, rot = { 100, 250, 0 } },
	{ t = fl[1] + 0.07, pos = { 0.6, 16.9, 0.3 }, rot = { 60, 300, 20 }, e = "expoOut" },
	{ t = fl[2], pos = { 0.6, 16.9, 0.3 }, rot = { 60, 300, 20 } },
	{ t = fl[2] + 0.07, pos = { -0.4, 17.3, -0.3 }, rot = { 120, 250, -24 }, e = "expoOut" },
	{ t = fl[3], pos = { -0.4, 17.3, -0.3 }, rot = { 120, 250, -24 } },
	{ t = fl[3] + 0.07, pos = { -0.2, 16.6, 0.5 }, rot = { 40, 320, 10 }, e = "expoOut" },
	{ t = fl[4], pos = { -0.2, 16.6, 0.5 }, rot = { 40, 320, 10 } },
	{ t = fl[4] + 0.07, pos = { 0.5, 17.2, -0.4 }, rot = { 130, 380, -16 }, e = "expoOut" },
	{ t = fl[5], pos = { 0.5, 17.2, -0.4 }, rot = { 130, 380, -16 } },
	{ t = fl[5] + 0.07, pos = { -0.5, 16.7, -0.2 }, rot = { 70, 440, 24 }, e = "expoOut" },
	{ t = fl[6], pos = { -0.5, 16.7, -0.2 }, rot = { 70, 440, 24 } },
	{ t = fl[6] + 0.08, pos = { 0, 17.4, 0.3 }, rot = { 110, 500, 0 }, e = "expoOut" },
	{ t = 5.20, pos = { 0, 17.0, 0 }, rot = { 90, 540, 0 }, e = "sineInOut" },
	{ t = B.slam, pos = { 0, 16.6, 0 }, rot = { 90, 540, 0 } },
	{ t = B.crash, pos = { 0, 0, 0 }, rot = { 90, 540, 0 }, e = "quadIn" },
	{ t = 5.60, pos = { 0, 1.3, 0.4 }, rot = { 80, 540, 0 }, e = "quadOut" },
	{ t = 5.72, pos = { 0, 0, 0.7 }, rot = { 90, 540, 0 }, e = "quadIn" },
	{ t = 6.35, pos = { 0, 0, 0.7 }, rot = { 90, 540, 0 } },
	{ t = 6.95, pos = { 0, 0, 0.6 }, rot = { 0, 540, 0 }, e = "sineInOut" },
	{ t = 7.45, pos = { 0, 0, 0.5 }, rot = { 0, 540, 0 } },
	{ t = B.iai, pos = { 0, 0, 0.5 }, rot = { 0, 540, 0 } },
	{ t = B.iai + 0.05, pos = { 0.15, 0, 0.3 }, rot = { 0, 532, -3 }, e = "expoOut" },
	{ t = B.final, pos = { 0.15, 0, 0.3 }, rot = { 0, 532, -3 } },
	{ t = 9.25, pos = { 0, 11, 0.2 }, rot = { 50, 900, 0 }, e = "quartOut" },
	{ t = 9.42, pos = { 0, 11.3, 0.4 }, rot = { 70, 960, 0 } },
	{ t = 9.95, pos = { 0, 0, 1.4 }, rot = { 90, 900, 0 }, e = "quadIn" },
	{ t = B.finish, pos = Choreography.EndTarget, rot = { 90, 900, 0 } },
}

---------------------------------------------------------------------
-- CAMERA  (pos stage; look = punto fisso  oppure  follow = "A"/"T" + lo = offset)
-- e = "hold" significa stacco netto su quel keyframe.
---------------------------------------------------------------------
Choreography.Camera = {
	{ t = 0.00, pos = { 5.6, 1.4, 5.6 }, follow = "A", lo = { 0, -0.8, 0 }, fov = 50 },
	{ t = 0.74, pos = { 4.6, 1.2, 6.8 }, follow = "A", lo = { 0, -0.2, 0 }, fov = 46, e = "sineInOut" },
	{ t = 0.75, pos = { -8, 3.5, 5.5 }, look = { 0, 6, 14 }, fov = 66, e = "hold" },
	{ t = 1.34, pos = { -6.5, 3, 7.5 }, look = { 0, 4, 14 }, fov = 56, e = "quadOut" },
	{ t = 1.35, pos = { -3.4, 1.6, 4.2 }, follow = "A", lo = { 0, 0.5, 0 }, fov = 46, e = "hold" },
	{ t = 1.94, pos = { -3.0, 1.4, 5.4 }, follow = "A", lo = { 0, 0.5, 0 }, fov = 40, e = "quadIn" },
	{ t = 1.95, pos = { 16, 2.4, 6.5 }, look = { 0, 2.6, 6.5 }, fov = 60, e = "hold" },
	{ t = 2.07, pos = { 11, 2.2, 1.5 }, look = { -0.5, 2.8, 0 }, fov = 60, e = "quadOut" },
	{ t = 2.20, pos = { 9.4, 2.6, -3.0 }, look = { -0.6, 2.8, -2.0 }, fov = 58, e = "quadOut" },
	{ t = 2.50, pos = { 8.6, 3.2, -5.2 }, look = { 0.2, 3, -1.4 }, fov = 58, e = "sineInOut" },
	{ t = 2.85, pos = { 8.8, 2.4, -3.6 }, look = { 0.2, 2.8, -1.2 }, fov = 54, e = "sineInOut" },
	{ t = 3.16, pos = { 8.0, 1.5, -3.8 }, look = { 0.1, 2.6, -1 }, fov = 56, e = "sineInOut" },
	{ t = 3.30, pos = { 7.0, 1.0, -4.2 }, look = { 0, 4.6, -0.6 }, fov = 66, e = "quadIn" },
	{ t = 3.80, pos = { 7.4, 1.0, -5.2 }, follow = "T", lo = { 0, 0, 0 }, fov = 78, e = "quadOut" },
	{ t = 3.90, pos = { 9.5, 14.5, 7.5 }, follow = "T", lo = { 0, 0, 0 }, fov = 66, e = "hold" },
	{ t = 4.35, pos = { 1, 16, 11.5 }, follow = "T", lo = { 0, 0, 0 }, fov = 62 },
	{ t = 4.80, pos = { -8.5, 18.5, 7 }, follow = "T", lo = { 0, 0, 0 }, fov = 66 },
	{ t = 4.85, pos = { 1.2, 12.5, -5 }, follow = "A", lo = { 0, 1, 0 }, fov = 84, e = "hold" },
	{ t = 5.25, pos = { 0.8, 13.5, -4 }, follow = "A", lo = { 0, 1, 0 }, fov = 78, e = "sineInOut" },
	{ t = 5.26, pos = { 17, 10, 10 }, look = { 0, 14, 1 }, fov = 70, e = "hold" },
	{ t = 5.40, pos = { 17, 9, 10 }, look = { 0, 13, 0.5 }, fov = 66 },
	{ t = 5.52, pos = { 16, 6, 10 }, look = { 0, 2, 0 }, fov = 70, e = "quadIn" },
	{ t = 5.88, pos = { 14, 5, 11 }, look = { 0, 2.5, 3 }, fov = 72, e = "quadOut" },
	{ t = 5.90, pos = { -6.6, 1.2, 7.0 }, follow = "A", lo = { 0, 0.4, 0 }, fov = 52, e = "hold" },
	{ t = 6.12, pos = { -6.0, 1.3, 8.0 }, follow = "A", lo = { 0, 0.4, 0 }, fov = 48, e = "quadOut" },
	{ t = 6.15, pos = { 3.4, 4.8, 25 }, look = { 0, 7, 0 }, fov = 62, e = "hold" },
	{ t = 6.88, pos = { 2.4, 4.2, 22.5 }, look = { 0, 8, 0 }, fov = 56, e = "sineInOut" },
	{ t = 6.90, pos = { -5.0, 6.0, 8.0 }, follow = "T", lo = { 0, 0.3, 0 }, fov = 46, e = "hold" },
	{ t = 7.24, pos = { -4.2, 5.2, 7.2 }, follow = "T", lo = { 0, 0.4, 0 }, fov = 42 },
	{ t = 7.25, pos = { -7.6, 1.9, 11.4 }, follow = "A", lo = { 0, 0.5, 0 }, fov = 40, e = "hold" },
	{ t = 7.59, pos = { -6.9, 1.7, 11.9 }, follow = "A", lo = { 0, 0.4, 0 }, fov = 34, e = "quadIn" },
	{ t = 7.60, pos = { 19, 5.5, 2 }, look = { 0, 2.4, 1 }, fov = 50, e = "hold" },
	{ t = 7.70, pos = { 19, 5.5, 0 }, look = { -0.5, 2.4, -3 }, fov = 48, e = "quadOut" },
	{ t = 8.30, pos = { 17, 4.8, -3 }, look = { -0.8, 2.6, -4.5 }, fov = 44, e = "sineInOut" },
	{ t = 8.32, pos = { -9.0, 1.6, -16.0 }, look = { -3.2, 2.9, -9.1 }, fov = 42, e = "hold" },
	{ t = 8.70, pos = { -8.6, 1.5, -15.8 }, look = { -3.2, 3.0, -9.1 }, fov = 39, e = "sineInOut" },
	{ t = 8.95, pos = { -8.6, 1.5, -15.8 }, look = { -3.2, 3.3, -9.1 }, fov = 46, e = "quadOut" },
	{ t = 8.96, pos = { 13, 4, 9 }, look = { 0, 8, 0 }, fov = 76, e = "hold" },
	{ t = 9.55, pos = { 17, 6, 12 }, look = { 0, 9, 0 }, fov = 70, e = "quadOut" },
	{ t = 9.56, pos = { -7.5, 1.6, -16.5 }, follow = "A", lo = { 0, 0.6, 0 }, fov = 46, e = "hold" },
	{ t = 10.25, pos = { -6.8, 1.8, -16.9 }, follow = "A", lo = { 0, 0.5, 0 }, fov = 42, e = "sineInOut" },
	{ t = B.finish, pos = { -6.8, 1.8, -16.9 }, follow = "A", lo = { 0, 0.5, 0 }, fov = 42 },
}

---------------------------------------------------------------------
-- EVENTI  (ordinati per tempo). "impact" = sequenza di impact frames (+ hitstop)
---------------------------------------------------------------------
local ev = {
	{ t = 0.02, name = "aura" },
	{ t = B.strike, name = "skyBolt" },
	{ t = 1.05, name = "swordPulse" },
	{ t = 1.40, name = "stanceCharge" },
	{ t = 1.82, name = "glint" },
	{ t = 1.93, name = "trailOn" },
	{ t = 1.96, name = "dashStart" },
	{ t = 1.99, name = "ghost", who = "A" },
	{ t = 2.03, name = "ghost", who = "A" },
	{ t = B.hit1, name = "cutDash", impact = "dash", hit = 0.10 },
	{ t = 2.26, name = "trailOff" },
	{ t = 2.36, name = "trailOn" },
	{ t = B.hit2, name = "cutRise", impact = "light1", hit = 0.06 },
	{ t = 2.64, name = "trailOff" },
	{ t = 2.74, name = "trailOn" },
	{ t = B.hit3, name = "cutDown", impact = "light2", hit = 0.06 },
	{ t = 3.00, name = "trailOff" },
	{ t = 3.18, name = "upCharge" },
	{ t = 3.24, name = "trailOn" },
	{ t = B.launch, name = "cutLaunch", impact = "launch", hit = 0.10 },
	{ t = 3.50, name = "trailOff" },
	{ t = B.leap, name = "jumpBurst" },
	{ t = 3.78, name = "trailOn" },
	{ t = 3.80, name = "ghost", who = "A" },
}
for i = 1, 6 do
	table.insert(ev, { t = fl[i], name = "flurryCut", index = i, impact = "f" .. i, hit = 0.03 })
	table.insert(ev, { t = fl[i] + 0.07, name = "ghost", who = "A" })
end
local ev2 = {
	{ t = 4.80, name = "trailOff" },
	{ t = B.rise, name = "energyBladeOn" },
	{ t = 5.10, name = "energyArcs" },
	{ t = 5.30, name = "ghost", who = "A" },
	{ t = B.slam, name = "cutSlam", impact = "slam", hit = 0.15 },
	{ t = 5.47, name = "energyBladeOff" },
	{ t = B.crash, name = "groundCrash" },
	{ t = B.land, name = "landingDust" },
	{ t = B.charge, name = "eclipseStart" },
	{ t = 6.60, name = "chargeLoop" },
	{ t = 6.95, name = "chargeLoop" },
	{ t = B.peak, name = "chargePeak" },
	{ t = 7.52, name = "glint" },
	{ t = 7.58, name = "trailOn" },
	{ t = B.iaiGo + 0.01, name = "ghost", who = "A" },
	{ t = B.iai, name = "cutIai", impact = "iai", hit = 0.10 },
	{ t = 7.66, name = "ghost", who = "A" },
	{ t = 7.80, name = "trailOff" },
	{ t = 7.82, name = "freezeStart" },
	{ t = B.flick, name = "trailOn" },
	{ t = B.flick + 0.06, name = "flickSpark" },
	{ t = 8.52, name = "trailOff" },
	{ t = B.final, name = "finalBurst", impact = "final", hit = 0.25 },
	{ t = B.final + 0.02, name = "pillar" },
	{ t = 9.45, name = "embers" },
	{ t = B.dissolve, name = "swordDissolve" },
	{ t = B.release, name = "cameraRelease" },
}
for i = 1, #ev2 do
	table.insert(ev, ev2[i])
end
table.sort(ev, function(a, b)
	return a.t < b.t
end)
Choreography.Events = ev

---------------------------------------------------------------------
-- Derivati: hitstop e colpi (servono anche al server per il danno)
---------------------------------------------------------------------

-- lista degli hold {t, d, seq} a partire dalle durate delle sequenze
function Choreography.buildHolds(impactFrameData)
	local holds = {}
	for i = 1, #ev do
		local e = ev[i]
		if e.impact then
			table.insert(holds, { t = e.t, d = impactFrameData.duration(e.impact), seq = e.impact })
		end
	end
	return holds
end

-- lista dei colpi {t, f} : f = frazione del danno totale
function Choreography.buildHits()
	local hits = {}
	for i = 1, #ev do
		local e = ev[i]
		if e.hit then
			table.insert(hits, { t = e.t, f = e.hit })
		end
	end
	return hits
end

return Choreography
