--[[
	MoveKit: i mattoni comuni a tutte le mosse. Dati puri, niente API Roblox.

	SPAZIO "STAGE": l'origine e' il bersaglio a terra. L'attaccante parte a z = +StartZ
	e guarda verso -Z (cioe' verso il bersaglio). y = altezza dei piedi da terra.
	Visto dall'attaccante: +X e' alla sua destra.

	POSE: per ogni giunto {x, y, z} in gradi (rig R15).
	  x+ = alza in avanti / piega indietro il busto     y+ = ruota a sinistra     z+ = apre verso destra
	Giunti: Ro (bacino), W (vita), N (collo), RS/RE/RW (spalla/gomito/polso destro),
	        LS/LE/LW, RH/RK/RA (anca/ginocchio/caviglia destra), LH/LK/LA,
	        G (impugnatura della spada, mano destra), G2 (seconda spada, mano sinistra),
	        Off (spostamento {x, y, z} del bacino in studs)
	La lama corre lungo -Z dell'impugnatura, il filo guarda verso -Y.

	TEMPI: sono in "tempo coreografia": gli impact frames fermano il tempo (hitstop)
	e allungano la durata reale.
]]

local Timeline = require(script.Parent.Timeline)

local MoveKit = {}

MoveKit.Joints = {
	"Ro", "W", "N", "RS", "RE", "RW", "LS", "LE", "LW", "RH", "RK", "RA", "LH", "LK", "LA", "G", "G2", "Off",
}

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
MoveKit.mix = mix

-- l'angolo equivalente ad "a" piu' vicino a "prev" (evita giri a vuoto)
function MoveKit.nearestAngle(prev, a)
	while a - prev > 180 do
		a = a - 360
	end
	while a - prev < -180 do
		a = a + 360
	end
	return a
end

-- imbardata per guardare dal punto (x, z) verso (tx, tz)
function MoveKit.faceYaw(x, z, tx, tz)
	return math.deg(math.atan2(x - tx, z - tz))
end

---------------------------------------------------------------------
-- LIBRERIA DI POSE (condivisa: ogni mossa puo' aggiungere le sue)
---------------------------------------------------------------------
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
	RS = { 36, 66, 0 }, RE = { 10, 0, 0 }, G = { 11, -48, 46 },
	LS = { -30, 0, -30 }, LE = { 30, 0, 0 },
	RH = { 52, 0, 8 }, RK = { -72, 0, 0 }, RA = { 16, 0, 0 },
	LH = { 22, 0, -8 }, LK = { -48, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.05, 0 },
}

-- caricamento del montante: bassissimo, spada dietro
A.upCrouch = {
	Ro = { -24, 0, 0 }, W = { -30, -36, 0 }, N = { 34, 26, 0 },
	RS = { -44, 0, 26 }, RE = { 30, 0, 0 }, G = { -59, 131, 55 },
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

-- si rialza dall'atterraggio portando la spada davanti a se'
A.landRise = {
	Ro = { -10, 0, 0 }, W = { -17, 7, 0 }, N = { 18, -5, 0 },
	RS = { 24, 12, 36 }, RE = { 53, 0, 0 }, G = { 38, -78, 1 },
	LS = { 61, -12, -9 }, LE = { 55, 0, 0 },
	RH = { 51, 0, 12 }, RK = { -68, 0, 0 }, RA = { 15, 0, 0 },
	LH = { 13, 0, -21 }, LK = { -56, 0, 0 }, LA = { 10, 0, 0 },
	Off = { 0, -0.23, 0 },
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
	RS = { 4, 0, 34 }, RE = { 4, 0, 0 }, G = { -54, -96, 10 },
	LS = { 0, 0, -10 }, LE = { 12, 0, 0 },
	RH = { 4, 0, 8 }, RK = { -6, 0, 0 }, LH = { -4, 0, -8 }, LK = { -6, 0, 0 },
	Off = { 0, 0.09, 0 },
}

-- il "click": testa bassa, polso che gira
A.click = mix(A.flick, {
	N = { -14, 0, 0 }, RS = { 8, 0, 26 }, RE = { 14, 0, 0 }, G = { -51, -73, 13 },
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

MoveKit.A = A
MoveKit.T = T

-- copia della libreria ("A" attaccante, "T" bersaglio) da estendere dentro una mossa
function MoveKit.poses(which)
	local base = A
	if which == "T" then
		base = T
	end
	local out = {}
	for k, v in pairs(base) do
		out[k] = v
	end
	return out
end

---------------------------------------------------------------------
-- IMPACT FRAMES: durata e frame corrente di una sequenza
-- (una sequenza e' una lista di frame, ognuno dura "n" tick da 1/60 s)
---------------------------------------------------------------------
MoveKit.TickRate = 60

function MoveKit.seqDuration(seq)
	if not seq then
		return 0
	end
	local ticks = 0
	for i = 1, #seq do
		ticks = ticks + (seq[i].n or 1)
	end
	return ticks / MoveKit.TickRate
end

function MoveKit.frameAt(seq, elapsed)
	if not seq then
		return nil, 0
	end
	local tick = elapsed * MoveKit.TickRate
	local acc = 0
	for i = 1, #seq do
		acc = acc + (seq[i].n or 1)
		if tick < acc then
			return seq[i], i
		end
	end
	return nil, 0
end

---------------------------------------------------------------------
-- CHIUSURA DI UNA MOSSA: ordina gli eventi e calcola hitstop, colpi e durata reale
---------------------------------------------------------------------
local function stableSortByTime(list)
	for i = 2, #list do
		local item = list[i]
		local j = i - 1
		while j >= 1 and list[j].t > item.t do
			list[j + 1] = list[j]
			j = j - 1
		end
		list[j + 1] = item
	end
end

local function checkTrack(move, name)
	local keys = move[name]
	if type(keys) ~= "table" or #keys == 0 then
		error("mossa " .. tostring(move.Id) .. ": manca la traccia " .. name)
	end
	for i = 2, #keys do
		if keys[i].t < keys[i - 1].t then
			error("mossa " .. tostring(move.Id) .. ": traccia " .. name .. " non in ordine di tempo al keyframe " .. i .. " (t=" .. tostring(keys[i].t) .. ")")
		end
	end
end

function MoveKit.finalize(move)
	if type(move.Id) ~= "string" then
		error("mossa senza Id")
	end
	move.Name = move.Name or move.Id
	move.Button = move.Button or string.upper(move.Id)
	move.StartZ = move.StartZ or 14
	move.EndAttacker = move.EndAttacker or { 0, 0, move.StartZ }
	move.EndTarget = move.EndTarget or { 0, 0, 0 }
	move.Impact = move.Impact or {}
	move.Events = move.Events or {}
	move.Beats = move.Beats or {}
	move.Duration = move.Duration or move.Beats.finish
	if type(move.Duration) ~= "number" then
		error("mossa " .. move.Id .. ": manca Duration (o Beats.finish)")
	end
	move.Beats.finish = move.Beats.finish or move.Duration
	-- "release": da quando la camera torna dietro al giocatore
	move.Beats.release = move.Beats.release or (move.Duration - 0.35)

	checkTrack(move, "AttackerPoses")
	checkTrack(move, "TargetPoses")
	checkTrack(move, "AttackerRoot")
	checkTrack(move, "TargetRoot")
	checkTrack(move, "Camera")

	local ev = move.Events
	stableSortByTime(ev)

	-- hitstop: { t = tempo coreografia, d = durata reale, seq = nome della sequenza }
	local holds = {}
	-- colpi: { t, f } con f = frazione del danno totale
	local hits = {}
	for i = 1, #ev do
		local e = ev[i]
		if e.impact then
			local seq = move.Impact[e.impact]
			if not seq then
				error("mossa " .. move.Id .. ": l'evento '" .. tostring(e.name) .. "' usa la sequenza '" .. tostring(e.impact) .. "' che non esiste")
			end
			table.insert(holds, { t = e.t, d = MoveKit.seqDuration(seq), seq = e.impact })
		end
		if e.hit then
			table.insert(hits, { t = e.t, f = e.hit })
		end
	end
	move.Holds = holds
	move.Hits = hits
	move.RealDuration = Timeline.toReal(holds, move.Duration)
	return move
end

return MoveKit
