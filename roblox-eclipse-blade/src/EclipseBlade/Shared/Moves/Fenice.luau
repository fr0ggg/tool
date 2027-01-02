--[[
	MOSSA: "Fenice Cremisi"
	Uno spadone di fuoco che cade dal cielo, una spazzata a due mani, lo schianto che
	fa eruttare il terreno, il vortice che solleva il bersaglio e la picchiata della fenice.

	Dati puri: pose, spostamenti, camera, eventi, impact frames. Niente API Roblox.
	Le convenzioni (stage, pose, tempi) sono spiegate in MoveKit.
	Cosa succede a ogni evento sta in Client/EclipseBladeClient/Scenes/Fenice.
]]

local Kit = require(script.Parent.Parent.MoveKit)
local mix = Kit.mix
local A = Kit.poses("A")
local T = Kit.poses("T")

local M = {}

M.Id = "Fenice"
M.Name = "Fenice Cremisi"
M.Button = "FENICE"

-- tavolozza della mossa (stesse chiavi di Config.Palette)
M.Palette = {
	Core = Color3.fromRGB(255, 246, 214), -- cuore bianco-giallo delle fiamme
	Edge = Color3.fromRGB(255, 140, 40), -- arancio
	Hot = Color3.fromRGB(232, 44, 30), -- cremisi
	Dark = Color3.fromRGB(46, 14, 8), -- brace spenta
	Gold = Color3.fromRGB(255, 205, 90),
	Steel = Color3.fromRGB(52, 40, 40),
}

M.Sword = { style = "greatsword" }

---------------------------------------------------------------------
-- BATTUTE
---------------------------------------------------------------------
local B = {
	call = 0.30, -- la mano chiama il cielo
	fall = 0.45, -- lo spadone-meteora entra in scena
	meteor = 0.85, -- si pianta nel terreno
	grab = 1.50, -- le mani sull'elsa: la lama si accende
	heave = 1.62, -- lo strappa dal terreno
	ignite = 2.02, -- spadone al cielo, colonna di fuoco
	run = 2.70, -- rincorsa con la lama che striscia
	sweep = 3.25, -- spazzata orizzontale a due mani
	hop = 3.62, -- balzo con la lama sopra la testa
	smash = 4.15, -- schianto: il terreno erutta
	pop = 4.24, -- le fiamme raggiungono il bersaglio
	whirl = 4.70, -- vortice
	w1 = 4.95,
	w2 = 5.20,
	w3 = 5.45,
	leap = 5.85, -- salto
	wings = 6.45, -- le ali si aprono
	gather = 7.05, -- si raccoglie per la picchiata
	dive = 7.20, -- picchiata
	pierce = 7.30, -- attraversa il bersaglio
	crash = 7.42, -- esplosione a terra
	skidEnd = 7.95,
	rise = 8.40,
	shoulder = 9.00, -- spadone sulla spalla
	dissolve = 9.75,
	release = 10.15,
	finish = 10.50,
}
M.Beats = B
M.Duration = B.finish

---------------------------------------------------------------------
-- PUNTI CHIAVE NELLO STAGE
---------------------------------------------------------------------
M.StartZ = 14
local START = { 0, 0, 14 }
local GRAB = { 0, 0, 13.4 } -- dove sta l'attaccante quando afferra l'elsa
local AIR = { 0, 16.5, -1 } -- dove resta sospeso il bersaglio
local APEX = { 0, 33, 4.5 } -- il punto piu' alto del salto
local CRASH = { 0, 0, -6.5 } -- dove la picchiata tocca terra
M.AirPoint = AIR
M.Apex = APEX
M.CrashPoint = CRASH
M.EndAttacker = { 0, 0, -18 }
M.EndTarget = { 0, 0, -7.2 }

-- lo spadone piantato: posizione dell'elsa e direzione della lama (verso la punta)
-- (l'elsa coincide con la mano destra della posa "grab" quando l'attaccante sta in GRAB)
M.Planted = { hilt = { 0.6, 3.9, 11.4 }, dir = { 0, -0.57, -0.82 }, edge = { 0, 0.82, -0.57 } }
M.Entry = { 0.6, 0, 5.8 } -- dove la lama entra nel terreno
M.SmashPoint = { 0.4, 0, -3.8 } -- dove la punta morde il terreno nello schianto
-- la camera che guarda le ali (serve alla scena per orientarle) e il sole dietro
M.WingCam = { -10, 18, -8 }
M.SunPoint = { 20.5, 64, 30 }

---------------------------------------------------------------------
-- POSE NUOVE (attaccante)
-- G = impugnatura risolta con tools/sim/posecheck.js (aim=direzione della lama)
---------------------------------------------------------------------

-- la mano destra chiama il cielo
A.summon = {
	Ro = { 4, 0, 0 }, W = { 8, 0, 0 }, N = { 22, 0, 0 },
	RS = { 160, 0, 10 }, RE = { 6, 0, 0 }, G = { -90, 0, 0 },
	LS = { -10, 0, -14 }, LE = { 30, 0, 0 },
	RH = { -4, 0, 6 }, LH = { 8, 0, -6 }, LK = { -10, 0, 0 },
	Off = { 0, 0.01, 0 },
}

-- la meteora arriva: si ripara il viso
A.brace = {
	Ro = { 6, 0, 0 }, W = { 10, 14, 0 }, N = { -8, -10, 0 },
	RS = { -28, 0, 22 }, RE = { 30, 0, 0 }, G = { -90, 0, 0 },
	LS = { 96, -30, 0 }, LE = { 100, 0, 0 },
	RH = { -14, 0, 6 }, RK = { -10, 0, 0 }, LH = { 22, 0, -6 }, LK = { -34, 0, 0 },
	Off = { 0, 0.1, 0 },
}

-- due mani sull'elsa dello spadone piantato
A.grab = {
	Ro = { -6, 0, 0 }, W = { -8, 0, 0 }, N = { 6, 0, 0 },
	RS = { 100, 34, 0 }, RE = { 26, 0, 0 }, G = { -25, -145, -30 },
	LS = { 117, -47, 33 }, LE = { 2, 0, 0 },
	RH = { -20, 0, 6 }, RK = { -16, 0, 0 }, LH = { 38, 0, -6 }, LK = { -46, 0, 0 }, LA = { 8, 0, 0 },
	Off = { 0, -0.05, 0 },
}

-- lo strappo: la lama esce dal terreno salendo
A.heave = {
	Ro = { 6, 0, 0 }, W = { 12, 0, 0 }, N = { -6, 0, 0 },
	RS = { 112, 36, 0 }, RE = { 44, 0, 0 }, G = { -31, -138, -16 },
	LS = { 118, -56, 36 }, LE = { 0, 0, 0 },
	RH = { 10, 0, 6 }, RK = { -30, 0, 0 }, LH = { 26, 0, -6 }, LK = { -40, 0, 0 },
	Off = { 0, 0.06, 0 },
}

-- spadone al cielo, due mani
A.raise = {
	Ro = { 4, 0, 0 }, W = { 10, 0, 0 }, N = { 14, 0, 0 },
	RS = { 170, 0, -34 }, RE = { 20, 0, 0 }, G = { -46, -127, -49 },
	LS = { 132, -49, 59 }, LE = { 0, 0, 0 },
	RH = { -6, 0, 8 }, RK = { -6, 0, 0 }, LH = { 6, 0, -8 }, LK = { -10, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- guardia bassa: lama dietro, punta verso terra
A.carry = {
	Ro = { -16, 0, 0 }, W = { -16, -48, 0 }, N = { 22, 44, 0 },
	RS = { 10, 40, 0 }, RE = { 80, 0, 0 }, G = { 44, -136, 32 },
	LS = { 77, -54, 5 }, LE = { 3, 0, 0 },
	LH = { 56, 0, -8 }, LK = { -78, 0, 0 }, LA = { 18, 0, 0 },
	RH = { -20, 0, 8 }, RK = { -42, 0, 0 }, RA = { 24, 0, 0 },
	Off = { 0, -0.22, 0 },
}

-- passaggio: lo spadone scende dal cielo passando sopra la spalla destra (mai davanti: taglierebbe il terreno)
A.lower = {
	Ro = { -6, 0, 0 }, W = { -4, -30, 0 }, N = { 10, 28, 0 },
	RS = { 70, 30, 0 }, RE = { 96, 0, 0 }, G = { -18, -20, 5 },
	LS = { 96, -44, 19 }, LE = { 0, 0, 0 },
	LH = { 30, 0, -8 }, LK = { -40, 0, 0 }, LA = { 8, 0, 0 },
	RH = { -12, 0, 8 }, RK = { -24, 0, 0 }, RA = { 10, 0, 0 },
	Off = { 0, -0.03, 0 },
}

-- rincorsa pesante (due passi che si alternano)
A.runA = mix(A.carry, {
	Ro = { -30, 0, 0 }, W = { -10, -46, 0 }, N = { 30, 40, 0 },
	RH = { 70, 0, 6 }, RK = { -70, 0, 0 }, RA = { 0, 0, 0 },
	LH = { -40, 0, -6 }, LK = { -20, 0, 0 }, LA = { 0, 0, 0 },
	Off = { 0, -0.1, 0 },
	RS = { 10, 40, 0 },
	RE = { 80, 0, 0 },
	G = { 35, -147, 24 },
	LS = { 81, -59, 3 },
	LE = { 4, 0, 0 },
})

A.runB = mix(A.carry, {
	Ro = { -30, 0, 0 }, W = { -10, -52, 0 }, N = { 30, 46, 0 },
	LH = { 70, 0, -6 }, LK = { -70, 0, 0 }, LA = { 0, 0, 0 },
	RH = { -40, 0, 6 }, RK = { -20, 0, 0 }, RA = { 0, 0, 0 },
	Off = { 0, -0.1, 0 },
	RS = { 10, 40, 0 },
	RE = { 80, 0, 0 },
	G = { 32, -143, 30 },
	LS = { 79, -60, 3 },
	LE = { 7, 0, 0 },
})

-- spazzata: caricamento a destra
A.sweepWind = {
	Ro = { -10, 0, 0 }, W = { -6, -58, 0 }, N = { 10, 48, 0 },
	RS = { 64, 0, 8 }, RE = { 70, 0, 0 }, G = { -22, -117, 34 },
	LS = { 99, -76, 7 }, LE = { 0, 0, 0 },
	LH = { 40, 0, -8 }, LK = { -56, 0, 0 }, RH = { -16, 0, 10 }, RK = { -30, 0, 0 },
	Off = { 0, 0, 0 },
}

-- ... a meta': braccia tese, lama dritta davanti
A.sweepMid = {
	Ro = { -8, 0, 0 }, W = { -6, 0, 0 }, N = { 8, 0, 0 },
	RS = { 84, 36, 0 }, RE = { 8, 0, 0 }, G = { -52, -69, -15 },
	LS = { 75, -50, 27 }, LE = { 13, 0, 0 },
	LH = { 44, 0, -8 }, LK = { -60, 0, 0 }, RH = { -22, 0, 10 }, RK = { -22, 0, 0 },
	Off = { 0, -0.04, 0 },
}

-- ... chiusura a sinistra, busto in torsione
A.sweepEnd = {
	Ro = { -10, 0, 0 }, W = { -6, 58, 0 }, N = { 12, -44, 0 },
	RS = { 70, 62, 0 }, RE = { 30, 0, 0 }, G = { -81, -168, 92 },
	LS = { 78, -41, 38 }, LE = { 15, 0, 0 },
	LH = { 30, 0, -8 }, LK = { -50, 0, 0 }, RH = { -30, 0, 10 }, RK = { -36, 0, 0 },
	Off = { 0, 0.06, 0 },
}

-- balzo: lama dietro la testa, schiena inarcata
A.overhead = {
	Ro = { 12, 0, 0 }, W = { 22, 0, 0 }, N = { -10, 0, 0 },
	RS = { 150, 0, -36 }, RE = { 100, 0, 0 }, G = { -48, -151, -171 },
	LS = { 106, -47, 60 }, LE = { 0, 0, 0 },
	RH = { 40, 0, 6 }, RK = { -90, 0, 0 }, LH = { -10, 0, -6 }, LK = { -100, 0, 0 },
}

-- schianto: affondo profondo, la punta morde il terreno
A.smashHit = {
	Ro = { -8, 0, 0 }, W = { -26, 0, 0 }, N = { 20, 0, 0 },
	RS = { 58, 36, 0 }, RE = { 14, 0, 0 }, G = { -35, -40, 43 },
	LS = { 59, -46, 32 }, LE = { 1, 0, 0 },
	LH = { 62, 0, -8 }, LK = { -74, 0, 0 }, LA = { 12, 0, 0 },
	RH = { -34, 0, 8 }, RK = { -34, 0, 0 }, RA = { 30, 0, 0 },
	Off = { 0, -0.33, 0 },
}

-- si raccoglie a sinistra prima del vortice
A.coil = {
	Ro = { -12, 0, 0 }, W = { -20, 46, 0 }, N = { 16, -36, 0 },
	RS = { 50, 70, 0 }, RE = { 50, 0, 0 }, G = { -70, 141, 157 },
	LS = { 79, -48, 31 }, LE = { 4, 0, 0 },
	RH = { 50, 0, 8 }, RK = { -70, 0, 0 }, RA = { 14, 0, 0 },
	LH = { 10, 0, -10 }, LK = { -50, 0, 0 }, LA = { 24, 0, 0 },
	Off = { 0, -0.12, 0 },
}

-- vortice: come un lanciatore di martello, braccia tese e schiena indietro
A.whirlA = {
	Ro = { 10, 0, 0 }, W = { 8, 0, 0 }, N = { -4, 0, 0 },
	RS = { 86, 36, 0 }, RE = { 6, 0, 0 }, G = { -50, -118, 23 },
	LS = { 91, -49, 27 }, LE = { 10, 0, 0 },
	RH = { 30, 0, 16 }, RK = { -50, 0, 0 }, LH = { -10, 0, -16 }, LK = { -30, 0, 0 },
	Off = { 0, 0.12, 0 },
}

A.whirlB = mix(A.whirlA, {
	RH = { -10, 0, 16 }, RK = { -30, 0, 0 }, LH = { 30, 0, -16 }, LK = { -50, 0, 0 },
	RS = { 86, 36, 0 },
	G = { -50, -118, 23 },
	LS = { 91, -49, 27 },
	LE = { 10, 0, 0 },
	Off = { 0, 0.12, 0 },
})

-- accovacciato prima del salto, sguardo in alto
A.squat = {
	Ro = { -14, 0, 0 }, W = { -18, 0, 0 }, N = { 44, 0, 0 },
	RS = { -24, 0, 30 }, RE = { 30, 0, 0 }, G = { -18, -167, 20 },
	LS = { -20, 0, -26 }, LE = { 30, 0, 0 },
	RH = { 80, 0, 8 }, RK = { -110, 0, 0 }, RA = { 30, 0, 0 },
	LH = { 70, 0, -8 }, LK = { -104, 0, 0 }, LA = { 32, 0, 0 },
	Off = { 0, -0.5, 0 },
}

-- salto: corpo teso, lo spadone resta indietro
A.soar = {
	W = { 10, 0, 0 }, N = { 26, 0, 0 },
	RS = { -30, 0, 24 }, RE = { 8, 0, 0 }, G = { -47, -178, 13 },
	LS = { 170, 0, -12 }, LE = { 6, 0, 0 },
	RH = { 20, 0, 4 }, RK = { -50, 0, 0 }, LH = { -10, 0, -4 }, LK = { -10, 0, 0 },
}

-- ali aperte
A.wings = {
	Ro = { 8, 0, 0 }, W = { 18, 0, 0 }, N = { 10, 0, 0 },
	RS = { 10, 0, 112 }, RE = { 6, 0, 0 }, G = { -78, -62, 3 },
	LS = { 10, 0, -112 }, LE = { 6, 0, 0 },
	RH = { -14, 0, 8 }, RK = { -30, 0, 0 }, LH = { 24, 0, -8 }, LK = { -70, 0, 0 },
}

A.wingsB = mix(A.wings, {
	W = { 24, 0, 0 }, N = { 18, 0, 0 },
	RS = { 0, 0, 124 }, LS = { 0, 0, -124 },
	RK = { -40, 0, 0 }, LK = { -80, 0, 0 },
	G = { -82, -41, -23 },
})

-- si raccoglie in aria
A.gather = {
	W = { -26, 0, 0 }, N = { 30, 0, 0 },
	RS = { 150, 0, 20 }, RE = { 80, 0, 0 }, G = { -36, -24, 0 },
	LS = { 30, 0, -40 }, LE = { 60, 0, 0 },
	RH = { 96, 0, 6 }, RK = { -120, 0, 0 }, LH = { 90, 0, -6 }, LK = { -118, 0, 0 },
}

-- picchiata: testa avanti, braccia indietro, lo spadone e' la coda
A.dive = {
	W = { 6, 0, 0 }, N = { 40, 0, 0 },
	RS = { -24, 0, 20 }, RE = { 4, 0, 0 }, G = { -77, 100, 79 },
	LS = { -28, 0, -34 }, LE = { 8, 0, 0 },
	RH = { -8, 0, 4 }, RK = { -6, 0, 0 }, LH = { -2, 0, -4 }, LK = { -22, 0, 0 },
}

-- esce dall'esplosione portando le gambe avanti
A.swoop = {
	W = { -20, 0, 0 }, N = { 30, 0, 0 },
	RS = { -30, 0, 40 }, RE = { 20, 0, 0 }, G = { -42, 149, 38 },
	LS = { 20, 0, -50 }, LE = { 30, 0, 0 },
	RH = { 70, 0, 6 }, RK = { -60, 0, 0 }, LH = { 40, 0, -6 }, LK = { -80, 0, 0 },
}

-- scivolata d'arresto
A.skid = {
	Ro = { -18, 0, 0 }, W = { -20, -20, 0 }, N = { 30, 16, 0 },
	RS = { 10, -10, 70 }, RE = { 14, 0, 0 }, G = { -63, -156, 47 },
	LS = { 36, 0, -30 }, LE = { 40, 0, 0 },
	RH = { 84, 0, 10 }, RK = { -100, 0, 0 }, RA = { 20, 0, 0 },
	LH = { -30, 0, -10 }, LK = { -64, 0, 0 }, LA = { 40, 0, 0 },
	Off = { 0, -0.54, 0 },
}

-- si rialza: la punta dello spadone resta a terra dietro di lui
A.stand = {
	Ro = { -4, 0, 0 }, W = { -4, -10, 0 }, N = { 6, 0, 0 },
	RS = { -6, 0, 26 }, RE = { 10, 0, 0 }, G = { -31, -149, 13 },
	LS = { 0, 0, -12 }, LE = { 16, 0, 0 },
	RH = { 12, 0, 8 }, RK = { -16, 0, 0 }, LH = { -8, 0, -8 }, LK = { -10, 0, 0 },
	Off = { 0, 0.1, 0 },
}

-- finale: spadone sulla spalla, sguardo all'indietro
A.rest = {
	W = { 2, 20, 0 }, N = { 0, 58, 0 },
	RS = { 70, 0, 10 }, RE = { 110, 0, 0 }, G = { -28, 6, 4 },
	LS = { -10, 0, -30 }, LE = { 70, 0, 0 },
	RH = { 2, 0, 10 }, RK = { -4, 0, 0 }, LH = { -6, 0, -10 }, LK = { -10, 0, 0 },
	Off = { 0, 0.11, 0 },
}

-- POSE DI PASSAGGIO: stanno a meta' fra due pose in cui la lama cambia lato, cosi' non taglia il terreno
-- (l'impugnatura G viene interpolata come angoli: senza una tappa intermedia la punta fa giri strani)
A.lowerB = mix(A.carry, {
	G = { 59, -108, 58 },
	LS = { 70, -50, 5 },
	LE = { 0, 0, 0 },
})

A.windB = mix(A.sweepWind, {
	RS = { 36, 20, 4 }, RE = { 76, 0, 0 },
	G = { 14, -101, 71 },
	LS = { 88, -68, -2 },
	LE = { 0, 0, 0 },
})

A.recover = mix(A.coil, {
	Ro = { -12, 0, 0 }, W = { -24, 20, 0 }, N = { 18, -16, 0 },
	G = { -55, -49, 130 },
	LS = { 31, -58, 34 },
	LE = { 58, 0, 0 },
})

A.settle = mix(A.whirlB, {
	Ro = { 0, 0, 0 }, W = { -6, -20, 0 },
	G = { 22, -78, 114 },
	LS = { 73, -36, 9 },
	LE = { 21, 0, 0 },
})

A.hoist = mix(A.rest, {
	RS = { 30, 0, 14 }, RE = { 70, 0, 0 },
	G = { 71, -29, 73 },
})

---------------------------------------------------------------------
-- POSE NUOVE (bersaglio)
---------------------------------------------------------------------

-- la meteora cade li' davanti: braccio sul viso, passo indietro
T.flinch = {
	W = { 14, -16, 0 }, N = { -10, 12, 0 },
	RS = { 100, 30, 0 }, RE = { 96, 0, 0 }, LS = { -20, 0, -30 }, LE = { 30, 0, 0 },
	RH = { -20, 0, 6 }, RK = { -8, 0, 0 }, LH = { 20, 0, -6 }, LK = { -34, 0, 0 },
	Off = { 0, 0.05, 0 },
}

-- preso in pieno dalla spazzata: piegato di lato
T.swept = {
	W = { 10, 36, 26 }, N = { 6, 24, 16 },
	RS = { 40, 0, 100 }, RE = { 20, 0, 0 }, LS = { 60, 30, 0 }, LE = { 50, 0, 0 },
	RH = { 10, 0, 30 }, RK = { -40, 0, 0 }, LH = { -16, 0, -6 }, LK = { -16, 0, 0 },
	Off = { 0, 0.06, 0 },
}

-- sbalzato in aria dalle fiamme: raccolto, gira all'indietro
T.popped = {
	W = { -30, 0, 0 }, N = { -20, 0, 0 },
	RS = { 70, 0, 50 }, RE = { 40, 0, 0 }, LS = { 60, 0, -60 }, LE = { 30, 0, 0 },
	RH = { 80, 0, 10 }, RK = { -96, 0, 0 }, LH = { 50, 0, -10 }, LK = { -70, 0, 0 },
}

-- nel vortice: arti scagliati
T.spinA = {
	W = { 16, 40, 12 }, N = { 20, 20, 0 },
	RS = { -20, 0, 110 }, RE = { 14, 0, 0 }, LS = { 80, 0, -60 }, LE = { 30, 0, 0 },
	RH = { -30, 0, 30 }, RK = { -40, 0, 0 }, LH = { 50, 0, -20 }, LK = { -60, 0, 0 },
}

T.spinB = {
	W = { -14, -40, -12 }, N = { -10, -24, 0 },
	RS = { 90, 0, 50 }, RE = { 40, 0, 0 }, LS = { -30, 0, -110 }, LE = { 10, 0, 0 },
	RH = { 56, 0, 16 }, RK = { -76, 0, 0 }, LH = { -34, 0, -30 }, LK = { -30, 0, 0 },
}

-- sospeso, inerme
T.hang = {
	W = { 26, 0, 0 }, N = { 34, 10, 0 },
	RS = { -30, 0, 50 }, RE = { 30, 0, 0 }, LS = { -40, 0, -64 }, LE = { 16, 0, 0 },
	RH = { -10, 0, 12 }, RK = { -50, 0, 0 }, LH = { 16, 0, -10 }, LK = { -70, 0, 0 },
}

-- trafitto dalla picchiata: piegato in due attorno al punto d'impatto
T.pierced = {
	W = { -50, 0, 0 }, N = { -30, 0, 0 },
	RS = { 96, 0, 24 }, RE = { 10, 0, 0 }, LS = { 96, 0, -24 }, LE = { 10, 0, 0 },
	RH = { 90, 0, 10 }, RK = { -20, 0, 0 }, LH = { 84, 0, -10 }, LK = { -26, 0, 0 },
}

M.PoseLibrary = { A = A, T = T }

---------------------------------------------------------------------
-- TRACCE POSE
---------------------------------------------------------------------
M.AttackerPoses = {
	{ t = 0.00, p = A.idle },
	{ t = B.call, p = A.summon, e = "backOut" },
	{ t = 0.62, p = A.summon },
	{ t = 0.82, p = A.brace, e = "quartOut" },
	{ t = 1.02, p = A.brace },
	{ t = 1.40, p = A.grab, e = "quadInOut" },
	{ t = B.heave, p = A.grab },
	{ t = 1.80, p = A.heave, e = "quadIn" },
	{ t = B.ignite, p = A.raise, e = "quartOut" },
	{ t = 2.36, p = A.raise },
	{ t = 2.52, p = A.lower, e = "quadIn" },
	{ t = 2.60, p = A.lowerB },
	{ t = 2.68, p = A.carry, e = "quadOut" },
	{ t = B.run, p = A.carry },
	{ t = 2.82, p = A.runA, e = "quadOut" },
	{ t = 2.96, p = A.runB, e = "sineInOut" },
	{ t = 3.08, p = A.runA, e = "sineInOut" },
	{ t = 3.125, p = A.windB },
	{ t = 3.17, p = A.sweepWind, e = "quadOut" },
	{ t = B.sweep, p = A.sweepMid, e = "quadIn" },
	{ t = 3.33, p = A.sweepEnd, e = "quadOut" },
	{ t = 3.58, p = A.sweepEnd },
	{ t = 3.92, p = A.overhead, e = "quadInOut" },
	{ t = 4.04, p = A.overhead },
	{ t = B.smash, p = A.smashHit, e = "cubicIn" },
	{ t = 4.44, p = A.smashHit },
	{ t = 4.54, p = A.recover, e = "quadIn" },
	{ t = 4.64, p = A.coil, e = "quadOut" },
	{ t = B.whirl, p = A.coil },
	{ t = 4.80, p = A.whirlA, e = "quadOut" },
	{ t = 4.95, p = A.whirlB, e = "sineInOut" },
	{ t = 5.08, p = A.whirlA, e = "sineInOut" },
	{ t = 5.20, p = A.whirlB, e = "sineInOut" },
	{ t = 5.33, p = A.whirlA, e = "sineInOut" },
	{ t = 5.45, p = A.whirlB, e = "sineInOut" },
	{ t = 5.50, p = A.whirlB },
	{ t = 5.58, p = A.settle },
	{ t = 5.68, p = A.squat, e = "quadOut" },
	{ t = B.leap, p = A.squat },
	{ t = 5.98, p = A.soar, e = "quartOut" },
	{ t = 6.20, p = A.gather, e = "sineInOut" },
	{ t = 6.34, p = A.gather },
	{ t = B.wings, p = A.wings, e = "backOut" },
	{ t = 6.78, p = A.wingsB, e = "sineInOut" },
	{ t = B.gather, p = A.wings, e = "sineInOut" },
	{ t = 7.17, p = A.gather, e = "quadOut" },
	{ t = 7.25, p = A.dive, e = "quadIn" },
	{ t = B.crash, p = A.dive },
	{ t = 7.52, p = A.swoop, e = "quadOut" },
	{ t = 7.66, p = A.skid, e = "quadIn" },
	{ t = B.skidEnd, p = A.skid },
	{ t = B.rise, p = A.stand, e = "sineInOut" },
	{ t = 8.60, p = A.stand },
	{ t = 8.80, p = A.hoist, e = "quadIn" },
	{ t = B.shoulder, p = A.rest, e = "quadOut" },
	{ t = B.finish, p = A.rest },
}

M.TargetPoses = {
	{ t = 0.00, p = T.idle },
	{ t = 0.78, p = T.idle },
	{ t = 0.90, p = T.flinch, e = "quartOut" },
	{ t = 1.40, p = T.flinch },
	{ t = 1.90, p = T.idle, e = "sineInOut" },
	{ t = 2.30, p = T.guard, e = "backOut" },
	{ t = B.sweep - 0.02, p = T.guard },
	{ t = B.sweep, p = T.swept, e = "linear" },
	{ t = 3.50, p = T.swept },
	{ t = 3.90, p = T.stagger, e = "sineInOut" },
	{ t = B.pop - 0.02, p = T.stagger },
	{ t = B.pop, p = T.launched, e = "linear" },
	{ t = 4.46, p = T.popped, e = "quadOut" },
	{ t = 4.72, p = T.knees, e = "quadIn" },
	{ t = B.w1 - 0.02, p = T.knees },
	{ t = B.w1, p = T.spinA, e = "linear" },
	{ t = B.w2 - 0.02, p = T.spinA },
	{ t = B.w2, p = T.spinB, e = "linear" },
	{ t = B.w3 - 0.02, p = T.spinB },
	{ t = B.w3, p = T.spinA, e = "linear" },
	{ t = 5.75, p = T.spinB, e = "sineInOut" },
	{ t = 6.10, p = T.hang, e = "sineInOut" },
	{ t = B.pierce - 0.01, p = T.hang },
	{ t = B.pierce, p = T.pierced, e = "linear" },
	{ t = B.crash, p = T.pierced },
	{ t = 7.56, p = T.blast, e = "quadOut" },
	{ t = 7.78, p = T.lying, e = "quadIn" },
	{ t = B.finish, p = T.lying },
}

---------------------------------------------------------------------
-- TRACCE RADICE  (pos = {x, y, z} stage, rot = {beccheggio, imbardata, rollio} gradi)
---------------------------------------------------------------------
M.AttackerRoot = {
	{ t = 0.00, pos = START, rot = { 0, 0, 0 } },
	{ t = 1.02, pos = START, rot = { 0, 0, 0 } },
	{ t = 1.40, pos = GRAB, rot = { 0, 0, 0 }, e = "quadInOut" },
	{ t = B.heave, pos = GRAB, rot = { 0, 0, 0 } },
	{ t = B.ignite, pos = { 0, 0, 13.7 }, rot = { 0, 0, 0 }, e = "quadOut" },
	{ t = B.run, pos = { 0, 0, 13.6 }, rot = { 0, 0, 0 } },
	{ t = 3.17, pos = { 0, 0, 7.2 }, rot = { 0, 0, 0 }, e = "quadIn" },
	{ t = B.sweep, pos = { 0, 0, 6.5 }, rot = { 0, 0, 0 } },
	{ t = 3.40, pos = { 0, 0, 6.2 }, rot = { 0, 0, 0 }, e = "expoOut" },
	{ t = B.hop, pos = { 0, 0, 6.2 }, rot = { 0, 0, 0 } },
	{ t = 3.94, pos = { 0, 2.6, 6.4 }, rot = { 8, 0, 0 }, e = "quadOut" },
	{ t = B.smash, pos = { 0, 0, 6.6 }, rot = { 0, 0, 0 }, e = "cubicIn" },
	{ t = B.whirl, pos = { 0, 0, 6.6 }, rot = { 0, 0, 0 } },
	{ t = B.w1, pos = { 0, 0, 4.4 }, rot = { 0, 360, 0 }, e = "quadIn" },
	{ t = B.w2, pos = { 0, 0, 2.2 }, rot = { 0, 720, 0 } },
	{ t = B.w3, pos = { 0, 0, 0.2 }, rot = { 0, 1080, 0 } },
	{ t = 5.68, pos = { 0, 0, -0.4 }, rot = { 0, 1080, 0 }, e = "quadOut" },
	{ t = B.leap, pos = { 0, 0, -0.4 }, rot = { 0, 1080, 0 } },
	{ t = 5.97, pos = { 0, 10, 0.3 }, rot = { 14, 1080, 0 }, e = "quadOut" },
	{ t = 6.14, pos = { 0, 21, 2.4 }, rot = { 150, 1080, 0 } },
	{ t = 6.42, pos = APEX, rot = { 340, 1080, 0 }, e = "quadOut" },
	{ t = B.gather, pos = { 0, 33.7, 4.8 }, rot = { 338, 1080, 0 }, e = "sineInOut" },
	{ t = B.dive, pos = { 0, 33.4, 4.7 }, rot = { 290, 1080, 0 }, e = "quadIn" },
	{ t = 7.25, pos = { 0, 27, 2.6 }, rot = { 200, 1080, 0 }, e = "quadIn" },
	{ t = B.pierce, pos = { 0, 18.6, -0.3 }, rot = { 200, 1080, 0 } },
	{ t = B.crash, pos = { 0, 2.4, -5.8 }, rot = { 200, 1080, 0 } },
	{ t = 7.52, pos = { 0, 1.7, -9.6 }, rot = { 290, 1080, 0 } },
	{ t = 7.66, pos = { 0, 0, -13.4 }, rot = { 360, 1080, 0 }, e = "quadIn" },
	{ t = B.skidEnd, pos = M.EndAttacker, rot = { 360, 1080, 0 }, e = "expoOut" },
	{ t = B.finish, pos = M.EndAttacker, rot = { 360, 1080, 0 } },
}

M.TargetRoot = {
	{ t = 0.00, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 0.80, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 1.00, pos = { 0, 0, -0.5 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = B.sweep, pos = { 0, 0, -0.5 }, rot = { 0, 180, 0 } },
	{ t = 3.52, pos = { -1.4, 0, -4.6 }, rot = { 0, 120, -8 }, e = "expoOut" },
	{ t = 3.90, pos = { -1.2, 0, -4.8 }, rot = { 0, 172, 0 }, e = "sineInOut" },
	{ t = B.pop, pos = { -1.2, 0, -4.8 }, rot = { 0, 172, 0 } },
	{ t = 4.46, pos = { -0.5, 7.6, -5.5 }, rot = { 250, 180, 0 }, e = "quadOut" },
	{ t = 4.72, pos = { 0, 0, -5.0 }, rot = { 360, 180, 0 }, e = "quadIn" },
	{ t = B.w1, pos = { 0, 0, -5.0 }, rot = { 360, 180, 0 } },
	{ t = 5.10, pos = { -1.6, 1.9, -4.6 }, rot = { 380, 400, 30 }, e = "expoOut" },
	{ t = B.w2, pos = { -1.4, 1.6, -4.4 }, rot = { 380, 420, 30 } },
	{ t = 5.34, pos = { 0.9, 4.6, -3.6 }, rot = { 400, 720, -30 }, e = "expoOut" },
	{ t = B.w3, pos = { 0.8, 4.4, -3.4 }, rot = { 400, 740, -30 } },
	{ t = 5.98, pos = AIR, rot = { 450, 1440, 0 }, e = "quartOut" },
	{ t = B.pierce, pos = { 0, 16.2, -1 }, rot = { 450, 1480, 0 }, e = "sineInOut" },
	{ t = B.crash, pos = { 0, -2.55, -6.5 }, rot = { 450, 1480, 0 } },
	{ t = 7.56, pos = { 0, 2.8, -6.9 }, rot = { 430, 1480, 0 }, e = "quadOut" },
	{ t = 7.78, pos = M.EndTarget, rot = { 450, 1480, 0 }, e = "quadIn" },
	{ t = B.finish, pos = M.EndTarget, rot = { 450, 1480, 0 } },
}

---------------------------------------------------------------------
-- CAMERA  (pos stage; look = punto fisso  oppure  follow = "A"/"T" + lo = offset)
-- e = "hold" significa stacco netto su quel keyframe.
---------------------------------------------------------------------
M.Camera = {
	-- 1) primo piano: la mano che chiama
	{ t = 0.00, pos = { -5.2, 1.2, 7.4 }, follow = "A", lo = { 0, 1.2, 0 }, fov = 52 },
	{ t = 0.44, pos = { -4.6, 1.1, 8.0 }, follow = "A", lo = { 0, 1.8, 0 }, fov = 48, e = "sineInOut" },
	-- 2) campo largo di lato: la meteora
	{ t = 0.45, pos = { 14, 2.0, 16 }, look = { 0, 7, 10 }, fov = 72, e = "hold" },
	{ t = 0.85, pos = { 13.4, 2.0, 15.4 }, look = { 0, 4.5, 9.5 }, fov = 68, e = "quadIn" },
	{ t = 1.00, pos = { 13.2, 2.1, 15.2 }, look = { 0, 3.5, 9.5 }, fov = 66, e = "quadOut" },
	-- 3) dal basso, con la lama piantata in primo piano
	{ t = 1.02, pos = { 7.8, 0.7, 3.0 }, look = { 0.3, 3.2, 11.0 }, fov = 60, e = "hold" },
	{ t = 1.60, pos = { 7.0, 0.8, 3.8 }, look = { 0.3, 3.5, 11.6 }, fov = 55, e = "sineInOut" },
	-- 4) di lato: lo strappo e la colonna di fuoco
	{ t = 1.62, pos = { -11, 2.6, 10.5 }, look = { 0, 3.6, 11.5 }, fov = 62, e = "hold" },
	{ t = B.ignite, pos = { -12, 2.2, 11 }, look = { 0, 7.5, 12.8 }, fov = 72, e = "quadOut" },
	{ t = 2.35, pos = { -12.4, 2.2, 11.2 }, look = { 0, 7.0, 12.8 }, fov = 68, e = "sineInOut" },
	-- 5) mezzo busto: lo spadone scende in guardia
	{ t = 2.36, pos = { 4.8, 3.2, 3.2 }, follow = "A", lo = { 0.6, 2.2, 0 }, fov = 46, e = "hold" },
	{ t = 2.69, pos = { 4.2, 2.6, 3.8 }, follow = "A", lo = { 0.6, 0.8, 0 }, fov = 41, e = "sineInOut" },
	-- 6) rincorsa e spazzata
	{ t = 2.70, pos = { 9.4, 1.6, 6.5 }, follow = "A", lo = { 0, 0, -1.5 }, fov = 62, e = "hold" },
	{ t = B.sweep, pos = { 8.4, 1.8, 2.4 }, follow = "A", lo = { 0, 0, -2.5 }, fov = 60, e = "quadIn" },
	{ t = 3.33, pos = { 8.2, 1.8, 2.0 }, follow = "A", lo = { 0, 0, -3 }, fov = 62 },
	-- 7) da dietro il bersaglio: l'onda di fuoco viene verso la camera
	{ t = 3.34, pos = { -7, 3, -11 }, look = { -0.5, 2.6, 0 }, fov = 66, e = "hold" },
	{ t = 3.60, pos = { -7.6, 3.2, -12 }, look = { -0.5, 2.6, 0 }, fov = 64, e = "quadOut" },
	-- 8) dal basso e di lato: il balzo con lo spadone dietro la testa
	{ t = 3.62, pos = { -11.5, 0.8, 2.6 }, follow = "A", lo = { 0, 2.8, -3.6 }, fov = 72, e = "hold" },
	{ t = 4.14, pos = { -11.0, 0.8, 2.2 }, follow = "A", lo = { 0, 3.0, -4.0 }, fov = 68, e = "sineInOut" },
	-- 9) di lato: lo schianto e il terreno che erutta
	{ t = 4.15, pos = { -17, 4, -2 }, look = { 0, 2, -3.5 }, fov = 70, e = "hold" },
	{ t = 4.46, pos = { -17.5, 4.4, -2.5 }, look = { 0, 4.4, -5 }, fov = 68, e = "quadOut" },
	{ t = 4.62, pos = { -17.5, 4.4, -2.5 }, look = { 0, 3, -4.5 }, fov = 68, e = "sineInOut" },
	-- 10) dall'alto: il vortice
	{ t = 4.64, pos = { 4, 18, 8 }, look = { 0, 0, 2.5 }, fov = 62, e = "hold" },
	{ t = 5.18, pos = { 3.4, 20, 5 }, look = { 0, 0.5, -1 }, fov = 62 },
	-- 11) rasoterra di lato: il bersaglio viene risucchiato in alto
	{ t = 5.20, pos = { -11, 1.4, 3 }, look = { 0, 3, -2.4 }, fov = 70, e = "hold" },
	{ t = B.w3, pos = { -11.4, 1.4, 3.2 }, look = { 0, 3.6, -2.6 }, fov = 70 },
	{ t = 5.84, pos = { -12.4, 1.3, 3.8 }, look = { 0, 9, -1.5 }, fov = 76, e = "quadOut" },
	-- 12) da terra: il salto
	{ t = 5.85, pos = { 7, 1.0, 7.5 }, follow = "A", lo = { 0, 1, 0 }, fov = 72, e = "hold" },
	{ t = 6.40, pos = { 6.6, 1.2, 8.0 }, follow = "A", lo = { 0, 0, 0 }, fov = 60, e = "quadOut" },
	-- 13) le ali, con il sole dietro (M.WingCam: da sotto e di lato, cosi' il bersaglio resta fuori campo)
	{ t = 6.42, pos = M.WingCam, follow = "A", lo = { 0, 0.6, 0 }, fov = 48, e = "hold" },
	{ t = 7.04, pos = { -9.6, 18.6, -7.6 }, follow = "A", lo = { 0, 0.4, 0 }, fov = 42, e = "sineInOut" },
	-- 14) piu' vicino: si raccoglie
	{ t = 7.05, pos = { 4.0, 29.0, -3.6 }, follow = "A", lo = { 0, 0.3, 0 }, fov = 48, e = "hold" },
	{ t = 7.19, pos = { 3.7, 29.3, -3.2 }, follow = "A", lo = { 0, 0.3, 0 }, fov = 43 },
	-- 15) di lato: la camera scende insieme alla picchiata fino all'esplosione
	{ t = 7.20, pos = { 15, 21, -7 }, follow = "A", lo = { 0, -3, -1 }, fov = 62, e = "hold" },
	{ t = B.pierce, pos = { 15.4, 19.5, -8 }, follow = "A", lo = { 0, -2.5, -0.8 }, fov = 62 },
	{ t = B.crash, pos = { 16.5, 15, -10.5 }, look = { 0, 2.5, -6 }, fov = 62 },
	{ t = 7.94, pos = { 19.5, 11, -13 }, look = { 0, 6, -7 }, fov = 70, e = "quadOut" },
	-- 16) lui davanti, l'esplosione alle spalle
	{ t = 7.96, pos = { -5.0, 1.3, -27.4 }, look = { 0.5, 3.0, -16.5 }, fov = 48, e = "hold" },
	{ t = 8.94, pos = { -4.4, 1.5, -28.0 }, look = { 0.3, 3.6, -16.5 }, fov = 43, e = "sineInOut" },
	-- 17) dall'alto: il cratere e le piume che scendono
	{ t = 8.96, pos = { 11, 10, -30 }, look = { 0, 3, -13 }, fov = 58, e = "hold" },
	{ t = 9.70, pos = { 10, 9, -29.4 }, look = { 0, 3, -13.5 }, fov = 54, e = "sineInOut" },
	-- 18) chiusura
	{ t = 9.72, pos = { -6.4, 2.0, -29.6 }, follow = "A", lo = { 0, 1.4, 0 }, fov = 46, e = "hold" },
	{ t = B.release, pos = { -5.8, 2.3, -30.4 }, follow = "A", lo = { 0, 1.2, 0 }, fov = 41, e = "sineInOut" },
	{ t = B.finish, pos = { -5.8, 2.3, -30.4 }, follow = "A", lo = { 0, 1.2, 0 }, fov = 41 },
}

---------------------------------------------------------------------
-- EVENTI. "impact" = sequenza di impact frames (+ hitstop), "hit" = frazione del danno
---------------------------------------------------------------------
M.Events = {
	{ t = 0.02, name = "embersRise" },
	{ t = B.call, name = "skyCall" },
	{ t = B.fall, name = "meteorFall" },
	{ t = B.meteor, name = "meteorLand", impact = "meteor" },
	{ t = B.grab, name = "grabHilt" },
	{ t = 1.60, name = "trailOn" },
	{ t = B.heave, name = "groundRip" },
	{ t = B.ignite, name = "ignite", impact = "ignite" },
	{ t = 2.10, name = "trailOff" },
	{ t = 2.42, name = "heatUp" },
	{ t = 2.60, name = "glint", size = 7, pitch = 1.2 },
	{ t = B.run, name = "runStart" },
	{ t = 2.74, name = "ghost", who = "A", color = "Hot" },
	{ t = 2.84, name = "dragSparks" },
	{ t = 2.94, name = "dragSparks" },
	{ t = 3.04, name = "dragSparks" },
	{ t = 3.10, name = "trailOn" },
	{ t = 3.12, name = "dragSparks" },
	{ t = 3.19, name = "ghost", who = "A" },
	{ t = B.sweep, name = "fireSweep", impact = "sweep", hit = 0.15 },
	{ t = 3.42, name = "trailOff" },
	{ t = B.hop, name = "hopUp" },
	{ t = 3.74, name = "trailOn" },
	{ t = 3.96, name = "overheadCharge" },
	{ t = 4.08, name = "ghost", who = "A", color = "Hot" },
	{ t = B.smash, name = "smashDown", impact = "smash", hit = 0.20 },
	{ t = B.pop, name = "eruptHit" },
	{ t = 4.36, name = "trailOff" },
	{ t = 4.60, name = "coilCharge" },
	{ t = 4.68, name = "trailOn" },
	{ t = B.whirl, name = "whirlStart" },
	{ t = 4.84, name = "ghost", who = "A" },
	{ t = B.w1, name = "whirlHit", index = 1, impact = "w1", hit = 0.05 },
	{ t = 5.08, name = "ghost", who = "A", color = "Hot" },
	{ t = B.w2, name = "whirlHit", index = 2, impact = "w2", hit = 0.05 },
	{ t = 5.33, name = "ghost", who = "A" },
	{ t = B.w3, name = "whirlHit", index = 3, impact = "w3", hit = 0.08 },
	{ t = 5.56, name = "trailOff" },
	{ t = 5.70, name = "squatCharge" },
	{ t = B.leap, name = "leapBurst" },
	{ t = 5.87, name = "trailOn" },
	{ t = 5.90, name = "ghost", who = "A", color = "Hot" },
	{ t = 5.97, name = "ghost", who = "A" },
	{ t = 6.06, name = "ghost", who = "A", color = "Gold" },
	{ t = 6.30, name = "trailOff" },
	{ t = 6.42, name = "sunRise" },
	{ t = B.wings, name = "wingsOpen", impact = "wings" },
	{ t = 6.76, name = "wingsPulse" },
	{ t = B.gather, name = "diveCharge" },
	{ t = 7.18, name = "trailOn" },
	{ t = B.dive, name = "diveGo" },
	{ t = 7.22, name = "ghost", who = "A", color = "Gold", dur = 0.5 },
	{ t = 7.25, name = "ghost", who = "A", dur = 0.5 },
	{ t = 7.28, name = "ghost", who = "A", color = "Hot", dur = 0.5 },
	{ t = B.pierce, name = "pierce", impact = "pierce", hit = 0.14 },
	{ t = 7.31, name = "diveThrough" },
	{ t = 7.34, name = "ghost", who = "A", dur = 0.5 },
	{ t = 7.38, name = "ghost", who = "A", color = "Hot", dur = 0.5 },
	{ t = B.crash, name = "crash", impact = "crash", hit = 0.33 },
	{ t = 7.46, name = "wingScorch" },
	{ t = 7.56, name = "trailOff" },
	{ t = 7.62, name = "skidDust" },
	{ t = 7.72, name = "skidDust" },
	{ t = 7.84, name = "skidDust" },
	{ t = 8.10, name = "feathersFall" },
	{ t = 9.02, name = "shoulderSet" },
	{ t = 9.55, name = "fireOut" },
	{ t = B.dissolve, name = "swordDissolve" },
	{ t = B.release, name = "cameraRelease" },
}

---------------------------------------------------------------------
-- IMPACT FRAMES - disegnati a mano, un frame alla volta.
--
-- Ogni sequenza e' una lista di frame. Ogni frame dura "n" tick (1 tick = 1/60 s)
-- e descrive ESATTAMENTE cosa si vede in quell'istante (vedi ImpactFrames per i campi).
-- I frame "tavola di manga" (carta + china + tratteggio) durano 3-6 tick e hanno il
-- tratto che trema (boil): sono quelli che si riescono a leggere.
-- Colori del fuoco: "edge" (arancio), "hot" (cremisi), "gold", "red".
---------------------------------------------------------------------
local Seq = {}

---------------------------------------------------------------------
-- 1) La meteora si pianta nel terreno (camera di lato: cade verso destra)
---------------------------------------------------------------------
Seq.meteor = {
	focus = "A",
	{
		n = 2, bg = "white", fig = "black",
		lines = { angle = -37, n = 26, seed = 3, w = 0.009, col = "black", gap = 0.08, len = 1.5 },
		streaks = { { -0.1, -0.15, -37, 2.6, 0.06, "black" } },
		cam = { dx = 0.2, dy = 0.3, zoom = 1.1, roll = -3 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		ink = { { -0.16, -0.19, -37, 2.2, 0.12, "ink", 4 } },
		lines = { angle = -37, n = 22, seed = 8, w = 0.006, col = "ink", gap = 0.2, len = 1.2 },
		splat = { { 0.27, 0.14, 0.035, "red", 6 } },
		hatch = { { 0.62, 0.3, 0.5, 0.2, 10, 10, 2, "ink", 0.005 } },
		cam = { dx = -0.3, dy = -0.3, zoom = 1.16, roll = 3 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = { { -0.14, -0.18, -37, 2.8, 0.09, "edge" }, { -0.14, -0.18, -37, 2.8, 0.025, "white" } },
		blobs = { { 0.27, 0.14, 0.07, "white" } },
		cam = { dx = 0.35, dy = 0.4, zoom = 1.2, roll = -4 },
	},
	{
		n = 2, bg = "white", fig = "black", boil = 1.2,
		rings = { { 0.27, 0.16, 0.16, 0.014, "black", 8, 172 }, { 0.27, 0.16, 0.3, 0.008, "black", 14, 166 } },
		streaks = { { 0.27, 0.02, 90, 0.5, 0.03, "black" }, { 0.12, 0.08, 150, 0.4, 0.02, "black" }, { 0.42, 0.08, 30, 0.4, 0.02, "black" } },
		cam = { dx = -0.15, dy = 0.5, zoom = 1.12, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "gold", 0.3 }, cam = { dx = 0, dy = 0.2, zoom = 1.05, roll = 0 } },
}

---------------------------------------------------------------------
-- 2) Lo spadone al cielo: la colonna di fuoco
---------------------------------------------------------------------
Seq.ignite = {
	focus = "A",
	{
		n = 2, bg = "black", fig = "white",
		ink = { { 0, -0.3, 90, 3.2, 0.2, "white", 11 } },
		streaks = { { 0.07, -0.3, 90, 3.2, 0.02, "gold" }, { -0.07, -0.3, 90, 3.2, 0.02, "gold" } },
		cam = { dx = 0, dy = -0.5, zoom = 1.14, roll = 0 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		lines = { angle = 90, n = 34, seed = 12, w = 0.008, col = "ink", gap = 0.1, len = 1.4 },
		ink = { { 0, -0.5, 90, 2.6, 0.05, "hot", 13 } },
		hatch = { { -0.52, 0.2, 0.3, 0.5, 70, 12, 3, "ink", 0.005 }, { 0.52, 0.2, 0.3, 0.5, -70, 12, 5, "ink", 0.005 } },
		cam = { dx = 0.2, dy = 0.5, zoom = 1.2, roll = 3 },
	},
	{
		n = 1, bg = "white", fig = "black",
		rays = { n = 30, seed = 14, r0 = 0.26, r1 = 1.8, w = 0.02, col = "black" },
		cam = { dx = -0.2, dy = 0.2, zoom = 1.12, roll = -2 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.32 }, cam = { dx = 0, dy = 0.1, zoom = 1.05, roll = 0 } },
}

---------------------------------------------------------------------
-- 3) La spazzata a due mani: un taglio orizzontale che attraversa tutto lo schermo
---------------------------------------------------------------------
Seq.sweep = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 24, seed = 21, r0 = 0.18, r1 = 1.8, w = 0.034, col = "black" },
		streaks = { { 0, 0, -3, 3.2, 0.06, "black" } },
		cam = { dx = 0.3, dy = 0, zoom = 1.14, roll = -2 },
	},
	{
		n = 2, bg = "black", fig = "white",
		ink = { { -0.05, 0, -3, 3.6, 0.17, "white", 22 } },
		streaks = { { 0, 0.05, -3, 3.8, 0.02, "edge" }, { 0, -0.05, -3, 3.8, 0.02, "edge" } },
		cam = { dx = -0.5, dy = 0.05, zoom = 1.22, roll = 3 },
	},
	{
		-- tavola di manga: la lama enorme passa, la china schizza
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		lines = { angle = -3, n = 36, seed = 23, w = 0.008, col = "ink", gap = 0.14, len = 1.7 },
		ink = { { 0.04, 0.005, -3, 3.2, 0.08, "ink", 24 } },
		hatch = { { -0.6, 0.3, 0.5, 0.26, 32, 13, 2, "ink", 0.005 }, { 0.6, -0.3, 0.44, 0.22, 32, 10, 7, "ink", 0.005 } },
		splat = { { 0.2, -0.05, 0.03, "red", 5 }, { -0.16, 0.06, 0.018, "ink", 9 } },
		cam = { dx = 0.35, dy = -0.05, zoom = 1.24, roll = -3 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		streaks = { { 0, 0, -3, 3.8, 0.05, "hot" }, { 0, 0, -3, 3.8, 0.014, "white" } },
		blobs = { { 0.03, 0, 0.08, "white" }, { 0.34, -0.05, 0.02, "white" }, { -0.3, 0.05, 0.016, "white" } },
		cam = { dx = -0.4, dy = 0.1, zoom = 1.2, roll = 4 },
	},
	{
		n = 3, bg = "white", fig = "black", boil = 1.2,
		rays = { n = 44, seed = 25, r0 = 0.3, r1 = 1.8, w = 0.012, col = "black" },
		streaks = { { 0.05, 0.01, -3, 2.6, 0.02, "black" } },
		dots = { { 0.6, 0.32, 0.6, 0.3, 0, 0.05, 0.015, "black" } },
		cam = { dx = 0.2, dy = 0.05, zoom = 1.1, roll = -1 },
	},
	{
		n = 2, bg = "tone", flash = { "edge", 0.3 },
		rays = { n = 18, seed = 26, r0 = 0.55, r1 = 1.8, w = 0.012, col = "white" },
		cam = { dx = -0.1, dy = 0, zoom = 1.05, roll = 0 },
	},
	{ n = 3, bg = "tone", flash = { "gold", 0.14 } },
}

---------------------------------------------------------------------
-- 4) Lo schianto: un colpo verticale, poi il terreno erutta in fila verso destra
---------------------------------------------------------------------
Seq.smash = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 20, seed = 31, r0 = 0.22, r1 = 1.9, w = 0.04, col = "black" },
		streaks = { { -0.08, -0.1, 90, 3.4, 0.08, "black" } },
		cam = { dx = 0, dy = 0.4, zoom = 1.16, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		ink = { { -0.08, -0.14, 90, 3.6, 0.2, "white", 32 } },
		streaks = { { -0.2, -0.14, 90, 3.6, 0.02, "edge" }, { 0.04, -0.14, 90, 3.6, 0.02, "edge" } },
		cam = { dx = 0.1, dy = -0.7, zoom = 1.24, roll = 2 },
	},
	{
		-- la lama e' a terra: crepe a china e tratteggio
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		lines = { angle = 90, n = 34, seed = 33, w = 0.008, col = "ink", gap = 0.16, len = 1.4 },
		cracks = { n = 7, seed = 4, len = 0.55, w = 0.014, col = "ink", r0 = 0.06 },
		ink = { { 0.34, 0.13, 0, 2.0, 0.045, "ink", 34 } },
		hatch = { { -0.6, 0.34, 0.5, 0.2, 18, 10, 5, "ink", 0.005 }, { 0.62, -0.32, 0.4, 0.24, -24, 10, 8, "ink", 0.005 } },
		cam = { dx = -0.3, dy = 0.6, zoom = 1.22, roll = -4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		rays = { n = 22, seed = 35, r0 = 0.3, r1 = 1.9, w = 0.022, col = "hot" },
		blobs = { { -0.06, 0.1, 0.1, "white" } },
		cam = { dx = 0.3, dy = 0.5, zoom = 1.2, roll = 4 },
	},
	{
		-- le colonne di fuoco, a china: una fila che corre verso destra
		n = 3, bg = "white", fig = "black", boil = 1.3,
		rects = { { 0, 0.62, 4, 0.9, 0, "black", 1 } },
		ink = {
			{ 0.02, -0.25, 90, 1.5, 0.09, "black", 36 }, { 0.2, -0.16, 90, 1.3, 0.08, "black", 37 },
			{ 0.38, -0.08, 90, 1.1, 0.07, "black", 38 }, { 0.56, 0, 90, 0.9, 0.06, "black", 39 },
			{ 0.74, 0.06, 90, 0.7, 0.05, "black", 40 },
		},
		cam = { dx = -0.2, dy = -0.3, zoom = 1.14, roll = -2 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "gold",
		ink = {
			{ 0.02, -0.25, 90, 1.5, 0.09, "edge", 36 }, { 0.2, -0.16, 90, 1.3, 0.08, "gold", 37 },
			{ 0.38, -0.08, 90, 1.1, 0.07, "edge", 38 }, { 0.56, 0, 90, 0.9, 0.06, "hot", 39 },
			{ 0.74, 0.06, 90, 0.7, 0.05, "hot", 40 },
		},
		cam = { dx = 0.25, dy = -0.4, zoom = 1.16, roll = 3 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 60, seed = 41, r0 = 0.3, r1 = 1.9, w = 0.01, col = "black" },
		cam = { dx = 0.1, dy = 0.2, zoom = 1.1, roll = 1 },
	},
	{
		n = 3, bg = "tone", flash = { "edge", 0.35 },
		rays = { n = 20, seed = 42, r0 = 0.6, r1 = 1.9, w = 0.012, col = "white" },
		cam = { dx = -0.05, dy = -0.1, zoom = 1.05, roll = 0 },
	},
}

---------------------------------------------------------------------
-- 5) Il vortice: tre colpi, archi che girano
---------------------------------------------------------------------
Seq.w1 = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", streaks = { { 0, 0, 18, 3.2, 0.07, "black" } }, cam = { dx = 0.3, dy = 0.1, zoom = 1.1, roll = 4 } },
	{
		n = 3, bg = "black", fig = "white", boil = 1.2,
		ink = { { 0, 0, 18, 3.2, 0.1, "white", 51 } },
		rings = { { -0.36, 0.12, 0.52, 0.02, "edge", -30, 70 }, { -0.36, 0.12, 0.66, 0.008, "white", -20, 50 } },
		cam = { dx = -0.2, dy = -0.05, zoom = 1.08, roll = -2 },
	},
}

Seq.w2 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", ink = { { 0, 0, -24, 3.2, 0.11, "white", 52 } }, cam = { dx = -0.3, dy = 0.15, zoom = 1.12, roll = -5 } },
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		rings = { { 0.3, 0.16, 0.5, 0.024, "ink", 110, 220 }, { 0.3, 0.16, 0.7, 0.01, "ink", 120, 200 }, { 0.3, 0.16, 0.34, 0.012, "hot", 100, 230 } },
		streaks = { { 0, 0, -24, 3.2, 0.02, "ink" } },
		splat = { { -0.1, -0.08, 0.02, "ink", 7 } },
		cam = { dx = 0.2, dy = -0.1, zoom = 1.08, roll = 2 },
	},
}

Seq.w3 = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 16, seed = 53, r0 = 0.24, r1 = 1.7, w = 0.03, col = "black" },
		streaks = { { 0, 0, 74, 3.2, 0.07, "black" } },
		cam = { dx = 0.1, dy = 0.4, zoom = 1.14, roll = 5 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		ink = { { 0, -0.05, 74, 3.4, 0.14, "white", 54 } },
		rings = { { 0, 0.2, 0.3, 0.02, "edge", 200, 340 }, { 0, 0.05, 0.42, 0.012, "gold", 190, 350 }, { 0, -0.12, 0.54, 0.008, "white", 200, 340 } },
		cam = { dx = -0.15, dy = 0.7, zoom = 1.2, roll = -4 },
	},
	{
		-- risucchiato verso l'alto: spirale a china
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.6,
		lines = { angle = 82, n = 28, seed = 55, w = 0.008, col = "ink", gap = 0.18, len = 1.3 },
		rings = { { 0, 0.26, 0.26, 0.02, "ink", 190, 350 }, { 0, 0.1, 0.38, 0.014, "ink", 200, 340 }, { 0, -0.1, 0.5, 0.01, "ink", 205, 335 } },
		hatch = { { -0.55, 0.34, 0.4, 0.2, 60, 9, 3, "ink", 0.005 } },
		cam = { dx = 0.1, dy = 0.9, zoom = 1.16, roll = 3 },
	},
}

---------------------------------------------------------------------
-- 6) Le ali: un manifesto. Niente colpo, solo la figura contro il sole
---------------------------------------------------------------------
Seq.wings = {
	focus = "A",
	{
		n = 2, bg = "black", fig = "white",
		rings = { { 0, 0, 0.34, 0.02, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.06, roll = 0 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 20, seed = 61, r0 = 0.4, r1 = 1.9, w = 0.03, col = "black" },
		ink = { { 0.5, -0.16, 26, 1.3, 0.2, "black", 62 }, { -0.5, -0.16, -26, 1.3, 0.2, "black", 63 } },
		cam = { dx = 0, dy = -0.3, zoom = 1.14, roll = 2 },
	},
	{
		-- il manifesto, tenuto 5 tick: sole rosso, ali a pennellate
		n = 5, bg = "white", tint = "paper", fig = "ink", boil = 1.6,
		rings = { { 0, -0.02, 0.3, 0.035, "red" }, { 0, -0.02, 0.36, 0.008, "ink", 20, 160 } },
		ink = {
			{ 0.5, -0.08, 12, 1.2, 0.1, "ink", 64 }, { 0.5, -0.24, 30, 1.3, 0.12, "ink", 65 }, { 0.4, -0.4, 50, 1.1, 0.1, "ink", 66 },
			{ -0.5, -0.08, -12, 1.2, 0.1, "ink", 67 }, { -0.5, -0.24, -30, 1.3, 0.12, "ink", 68 }, { -0.4, -0.4, -50, 1.1, 0.1, "ink", 69 },
		},
		hatch = { { 0, 0.42, 0.9, 0.14, 0, 9, 4, "ink", 0.005 } },
		splat = { { 0.26, 0.24, 0.018, "red", 3 }, { -0.3, 0.2, 0.014, "red", 8 } },
		cam = { dx = 0, dy = 0.1, zoom = 1.2, roll = -2 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "gold",
		rings = { { 0, -0.02, 0.3, 0.02, "gold" } },
		streaks = {
			{ 0.5, -0.24, 30, 1.5, 0.08, "gold" }, { -0.5, -0.24, -30, 1.5, 0.08, "gold" },
			{ 0.5, -0.08, 12, 1.3, 0.04, "edge" }, { -0.5, -0.08, -12, 1.3, 0.04, "edge" },
		},
		cam = { dx = 0, dy = -0.2, zoom = 1.16, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "gold", 0.3 }, cam = { dx = 0, dy = 0, zoom = 1.06, roll = 0 } },
}

---------------------------------------------------------------------
-- 7) La picchiata attraversa il bersaglio (camera di lato: scende verso destra)
---------------------------------------------------------------------
Seq.pierce = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 18, seed = 71, r0 = 0.2, r1 = 1.8, w = 0.03, col = "black" },
		streaks = { { 0, 0, -72, 3.6, 0.07, "black" } },
		cam = { dx = 0.2, dy = 0.3, zoom = 1.3, roll = -3 },
	},
	{
		n = 2, bg = "black", fig = "white",
		ink = { { -0.03, -0.1, -72, 3.6, 0.19, "white", 72 } },
		streaks = { { 0.03, 0.1, -72, 3.8, 0.03, "hot" } },
		cam = { dx = -0.3, dy = -0.5, zoom = 1.5, roll = 4 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		lines = { angle = -72, n = 34, seed = 73, w = 0.008, col = "ink", gap = 0.12, len = 1.5 },
		ink = { { 0, 0, -72, 3.2, 0.07, "ink", 74 } },
		splat = { { 0.08, 0.16, 0.03, "red", 4 } },
		hatch = { { -0.5, 0.3, 0.44, 0.24, -72, 11, 6, "ink", 0.005 } },
		cam = { dx = 0.25, dy = 0.5, zoom = 1.6, roll = -4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rays = { n = 26, seed = 75, r0 = 0.3, r1 = 1.8, w = 0.02, col = "edge" },
		blobs = { { 0, 0, 0.08, "white" } },
		cam = { dx = -0.2, dy = 0.7, zoom = 1.4, roll = 3 },
	},
	{ n = 2, bg = "tone", flash = { "hot", 0.3 }, cam = { dx = 0, dy = 0.3, zoom = 1.15, roll = 0 } },
}

---------------------------------------------------------------------
-- 8) L'esplosione a terra: la sequenza piu' lunga, con il kanji del fuoco
---------------------------------------------------------------------
Seq.crash = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		ink = { { -0.12, -0.36, -72, 2.4, 0.16, "white", 81 } },
		blobs = { { 0, 0, 0.09, "white" } },
		cam = { dx = 0.1, dy = 0.5, zoom = 1.3, roll = -3 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 22, seed = 82, r0 = 0.2, r1 = 1.9, w = 0.04, col = "black" },
		rings = { { 0, 0.04, 0.2, 0.02, "black", 6, 174 } },
		cam = { dx = -0.3, dy = 0.8, zoom = 1.4, roll = 4 },
	},
	{
		-- tavola a china: il terreno si apre
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.6,
		cracks = { n = 9, seed = 5, len = 0.7, w = 0.016, col = "ink", r0 = 0.06 },
		ink = { { 0.3, -0.12, 22, 1.4, 0.06, "ink", 83 }, { 0, -0.36, 90, 1.4, 0.07, "ink", 84 }, { -0.3, -0.12, 158, 1.4, 0.06, "ink", 85 } },
		hatch = { { -0.62, 0.3, 0.5, 0.24, 24, 12, 3, "ink", 0.005 }, { 0.62, 0.3, 0.5, 0.24, -24, 12, 6, "ink", 0.005 } },
		splat = { { 0.18, -0.26, 0.026, "red", 2 } },
		cam = { dx = 0.3, dy = 0.6, zoom = 1.46, roll = -5 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		rays = { n = 30, seed = 86, r0 = 0.3, r1 = 1.9, w = 0.022, col = "hot" },
		blobs = { { 0, 0, 0.14, "white" } },
		cam = { dx = -0.4, dy = 0.3, zoom = 1.4, roll = 5 },
	},
	{
		-- la cupola dell'esplosione che cresce
		n = 3, bg = "white", fig = "black", boil = 1.3,
		rings = { { 0, 0.08, 0.3, 0.03, "black", 4, 176 }, { 0, 0.08, 0.46, 0.016, "black", 8, 172 }, { 0, 0.08, 0.62, 0.008, "black", 14, 166 } },
		streaks = { { 0, 0.09, 0, 3.6, 0.022, "black" } },
		cam = { dx = 0.2, dy = 0.4, zoom = 1.3, roll = -2 },
	},
	{
		-- il kanji: tenuto 6 tick, con il tratto che trema
		n = 6, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		rays = { n = 16, seed = 87, r0 = 0.3, r1 = 1.9, w = 0.036, col = "ink" },
		rects = { { -0.44, -0.24, 0.56, 0.56, 6, "red", 1 } },
		glyph = { "炎", -0.44, -0.24, 0.46, 6, "white" },
		splat = { { 0.3, -0.3, 0.03, "red", 4 } },
		cam = { dx = -0.2, dy = 0.5, zoom = 1.36, roll = 3 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "gold",
		streaks = { { 0, 0, 24, 3.8, 0.1, "white" }, { 0, 0, -24, 3.8, 0.1, "white" } },
		glyph = { "炎", -0.44, -0.24, 0.52, 6, "gold" },
		cam = { dx = 0.35, dy = 0.3, zoom = 1.42, roll = -5 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rays = { n = 50, seed = 88, r0 = 0.24, r1 = 2.0, w = 0.01, col = "white" },
		rings = { { 0, 0, 0.34, 0.014, "white" }, { 0, 0, 0.5, 0.006, "edge" } },
		blobs = { { 0, 0, 0.2, "white" } },
		cam = { dx = -0.2, dy = 0.6, zoom = 1.46, roll = 3 },
	},
	{
		-- il frame piu' pesante di tutta la mossa
		n = 3, bg = "white", fig = "black", boil = 1.5,
		rays = { n = 24, seed = 89, r0 = 0.3, r1 = 2.0, w = 0.055, col = "black" },
		splat = { { 0, 0, 0.2, "black", 9 }, { 0.38, -0.2, 0.04, "black", 5 }, { -0.32, -0.26, 0.05, "black", 8 } },
		cracks = { n = 9, seed = 8, len = 0.85, w = 0.018, col = "black", r0 = 0.2 },
		cam = { dx = 0.5, dy = 0.3, zoom = 1.5, roll = -6 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rays = { n = 40, seed = 90, r0 = 0.34, r1 = 2.0, w = 0.018, col = "edge" },
		cam = { dx = -0.4, dy = 0.5, zoom = 1.4, roll = 5 },
	},
	{
		-- le ali della fenice impresse nel terreno
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.2,
		rays = { n = 64, seed = 91, r0 = 0.5, r1 = 2.0, w = 0.009, col = "ink" },
		ink = { { 0.5, -0.1, 16, 1.4, 0.1, "hot", 92 }, { -0.5, -0.1, -16, 1.4, 0.1, "hot", 93 } },
		dots = { { 0.6, 0.32, 0.6, 0.3, 0, 0.05, 0.016, "ink" }, { -0.6, 0.32, 0.6, 0.3, 180, 0.05, 0.016, "ink" } },
		cam = { dx = 0.2, dy = 0.3, zoom = 1.28, roll = -3 },
	},
	{
		n = 2, bg = "black", fig = "white", flash = { "hot", 0.2 },
		rays = { n = 22, seed = 94, r0 = 0.5, r1 = 2.0, w = 0.02, col = "white" },
		cam = { dx = -0.1, dy = 0.2, zoom = 1.18, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.6 }, cam = { dx = 0.05, dy = 0.1, zoom = 1.1, roll = -1 } },
	{ n = 2, bg = "tone", flash = { "edge", 0.4 }, cam = { dx = 0, dy = 0, zoom = 1.05, roll = 0 } },
	{ n = 2, bg = "tone", flash = { "gold", 0.2 } },
}

M.Impact = Seq

return Kit.finalize(M)
