--[[
	MOSSA: "Drago Ascendente"
	Un drago di giada si sveglia attorno all'attaccante, attraversa il bersaglio e lo porta
	in cielo: salita a spirale con quattro tagli, stretta tra le spire sopra le nuvole,
	picchiata e schianto. Tutta la mossa e' VERTICALE: una salita e una discesa.

	Dati puri: pose, spostamenti, camera, eventi, impact frames. Niente API Roblox
	(a parte i colori). Le convenzioni (stage, pose, tempi) sono spiegate in MoveKit.
	Il drago vero e proprio (la catena di segmenti) lo costruisce Scenes/Drago: qui ci
	sono solo i numeri del suo percorso (M.Dragon).
]]

local Kit = require(script.Parent.Parent.MoveKit)
local A = Kit.poses("A")
local T = Kit.poses("T")
local mix = Kit.mix

local sin = math.sin
local cos = math.cos
local rad = math.rad
local pi = math.pi

local M = {}

M.Id = "Drago"
M.Name = "Drago Ascendente"
M.Button = "DRAGO"

---------------------------------------------------------------------
-- COLORI: giada e oro, nebbia di montagna
---------------------------------------------------------------------
M.Palette = {
	Core = Color3.fromRGB(226, 255, 240), -- bianco giada
	Edge = Color3.fromRGB(40, 200, 130), -- verde giada
	Hot = Color3.fromRGB(255, 200, 60), -- oro vivo
	Dark = Color3.fromRGB(6, 30, 22), -- verde bosco quasi nero
	Gold = Color3.fromRGB(196, 150, 62), -- oro antico (guardia)
	Steel = Color3.fromRGB(44, 62, 50), -- bronzo verde (lama)
	Scale = Color3.fromRGB(14, 122, 86), -- squame scure del drago
	Mist = Color3.fromRGB(206, 232, 214), -- nebbia
}

-- un dao: lama larga, lunga e molto curva, guardia tonda d'oro
M.Sword = {
	style = "saber",
	bladeLength = 4.4, bladeWidth = 0.96, bladeThick = 0.13, tipLength = 1.3, handleLength = 1.5,
	curve = 20, guard = "disc", guardSize = 1.15, gem = true, rune = true, trailLife = 0.24,
}

---------------------------------------------------------------------
-- BATTUTE
---------------------------------------------------------------------
local B = {
	draw = 0.55, -- il dao esce da un bagliore di giada al fianco
	stance = 1.05, -- guardia: palmo avanti, dao sulla spalla
	wake = 1.35, -- il drago esce da terra e si avvolge attorno all'attaccante
	eyes = 2.35, -- gli occhi si accendono
	rush = 2.55, -- carica bassa
	rise = 2.95, -- taglio ascendente: il drago attraversa il bersaglio
	cuts = { 3.75, 4.45, 5.15, 5.85 }, -- i quattro tagli della salita a spirale
	clouds = 4.86, -- si buca lo strato di nuvole
	apex = 6.45, -- in cima
	squeeze = 7.15, -- le spire stringono
	raise = 7.35, -- dao alzato a due mani
	dive = 7.75, -- picchiata
	crash = 8.35, -- schianto
	burst = 8.75, -- il corpo del drago e' entrato tutto nel terreno: esplode in scaglie
	kneel = 9.10, -- si rialza dal cratere
	form = 9.50, -- forma circolare con il dao
	salute = 10.50, -- saluto
	dissolve = 10.90,
	release = 11.20,
	finish = 11.60,
}
M.Beats = B
M.Duration = B.finish

M.StartZ = 14
local START = { 0, 0, 14 }
local READY = { 0, 0, 13.6 }
local LAND = { 0, 0, 9.6 }
M.EndAttacker = LAND
M.EndTarget = { 0, 0, 0.3 }

---------------------------------------------------------------------
-- LA SALITA: quota del bersaglio e spirale dell'attaccante
-- (le stesse funzioni generano radice dell'attaccante e camera)
---------------------------------------------------------------------
local CUTS = { B.rise, B.cuts[1], B.cuts[2], B.cuts[3], B.cuts[4] }
local APEX_Y = 50

-- quota dei piedi del bersaglio: a ogni taglio riceve una spinta (quadOut) verso l'alto
local HEIGHT = {
	{ B.rise, 0 }, { B.cuts[1], 13 }, { B.cuts[2], 24 }, { B.cuts[3], 34 }, { B.cuts[4], 43 }, { B.apex, APEX_Y },
}

local function targetY(t)
	if t <= HEIGHT[1][1] then
		return 0
	end
	for i = 2, #HEIGHT do
		if t <= HEIGHT[i][1] then
			local u = (t - HEIGHT[i - 1][1]) / (HEIGHT[i][1] - HEIGHT[i - 1][1])
			local e = 1 - (1 - u) * (1 - u)
			return HEIGHT[i - 1][2] + (HEIGHT[i][2] - HEIGHT[i - 1][2]) * e
		end
	end
	return APEX_Y
end

local function smooth(u)
	if u <= 0 then
		return 0
	end
	if u >= 1 then
		return 1
	end
	return u * u * (3 - 2 * u)
end

local function bump(u)
	if u <= -1 or u >= 1 then
		return 0
	end
	local k = 1 - u * u
	return k * k
end

-- azimut dell'attaccante attorno all'asse del bersaglio (0 = lato +Z, quello di partenza)
local SPIN_START = 3.05
local SPIN_RATE = 150 / 0.7 -- gradi al secondo: 150 gradi tra un taglio e l'altro
local SPIN_END = SPIN_RATE * (B.cuts[4] - SPIN_START) -- 600
local FINAL_YAW = 720 -- in cima torna a guardare il bersaglio da +Z senza giri a vuoto

local function azimuth(t)
	if t <= SPIN_START then
		return 0
	end
	if t <= B.cuts[4] then
		return SPIN_RATE * (t - SPIN_START)
	end
	return SPIN_END + (FINAL_YAW - SPIN_END) * smooth((t - B.cuts[4]) / (B.apex - B.cuts[4]))
end

local ORBIT = 5.5 -- raggio della spirale
local REACH = 3.5 -- di quanto si stringe sul taglio
local APEX_OFFSET = { 0, 8.5, 3.0 } -- dove resta sospeso in cima, rispetto al bersaglio

-- posizione dell'attaccante durante la salita
local function climb(t)
	local i = 1
	while i < #CUTS and t >= CUTS[i + 1] do
		i = i + 1
	end
	local t0 = CUTS[i]
	local t1 = CUTS[i + 1] or (CUTS[#CUTS] + 0.7)
	local p = (t - t0) / (t1 - t0)
	-- sotto il bersaglio prima del taglio, sopra subito dopo
	local dy = -0.5 + 3 * sin(2 * pi * (p - 0.02))
	local r = ORBIT
	for c = 2, #CUTS do
		r = r - REACH * bump((t - CUTS[c]) / 0.16)
	end
	local a = rad(azimuth(t))
	local ty = targetY(t)
	local x, y, z = r * sin(a), ty + dy, r * cos(a)
	-- stacco da terra dopo il primo taglio
	local w = smooth((t - B.rise) / 0.42)
	if w < 1 then
		local gy = ty - 2
		if gy < 0 then
			gy = 0
		end
		x = -0.6 + (x + 0.6) * w
		y = gy + (y - gy) * w
		z = 2.4 + (z - 2.4) * w
	end
	-- arrivo in cima
	local v = smooth((t - (B.apex - 0.5)) / 0.5)
	if v > 0 then
		x = x + (APEX_OFFSET[1] - x) * v
		y = y + (ty + APEX_OFFSET[2] - y) * v
		z = z + (APEX_OFFSET[3] - z) * v
	end
	return x, y, z
end

---------------------------------------------------------------------
-- POSE NUOVE (attaccante)
---------------------------------------------------------------------
-- posizione del cavaliere: mano destra sull'elsa al fianco sinistro, palmo sinistro avanti
A.drHorse = {
	W = { -4, 16, 0 }, N = { 2, -12, 0 },
	RS = { 34, 62, 0 }, RE = { 78, 0, 0 }, G = { 4, 111, 75 },
	LS = { 82, 0, -8 }, LE = { 10, 0, 0 }, LW = { -40, 0, 0 },
	RH = { 40, 0, 36 }, RK = { -74, 0, 0 }, RA = { 30, 0, 0 },
	LH = { 40, 0, -36 }, LK = { -74, 0, 0 }, LA = { 30, 0, 0 },
	Off = { 0, -0.26, 0 },
}

-- estrazione: il dao esce in un arco largo verso destra, il palmo torna al petto
A.drDraw = {
	W = { 2, -24, 0 }, N = { 0, 16, 0 },
	RS = { 38, -24, 92 }, RE = { 6, 0, 0 }, G = { -26, 5, -78 },
	LS = { 40, 0, 12 }, LE = { 112, 0, 0 },
	RH = { 32, 0, 34 }, RK = { -58, 0, 0 }, RA = { 24, 0, 0 },
	LH = { 32, 0, -34 }, LK = { -58, 0, 0 }, LA = { 24, 0, 0 },
	Off = { 0, -0.15, 0 },
}

-- guardia: passo d'arco, dao appoggiato sulla spalla destra, palmo sinistro in avanti
A.drGuard = {
	W = { 2, -20, 0 }, N = { 0, 18, 0 },
	RS = { 58, 0, 22 }, RE = { 128, 0, 0 }, G = { -16, -49, 17 },
	LS = { 86, 16, -4 }, LE = { 6, 0, 0 }, LW = { -46, 0, 0 },
	RH = { -30, 0, 10 }, RK = { -8, 0, 0 }, RA = { 22, 0, 0 },
	LH = { 52, 0, -8 }, LK = { -62, 0, 0 }, LA = { 10, 0, 0 },
	Off = { 0, -0.1, 0 },
}

-- il drago gli gira attorno: braccia aperte, sguardo in alto
A.drCoil = {
	W = { 10, 8, 0 }, N = { 26, 24, 0 },
	RS = { 26, 0, 58 }, RE = { 18, 0, 0 }, G = { -55, -158, 102 },
	LS = { 34, 0, -64 }, LE = { 24, 0, 0 },
	RH = { 6, 0, 16 }, RK = { -12, 0, 0 }, LH = { 6, 0, -16 }, LK = { -12, 0, 0 },
	Off = { 0, 0.13, 0 },
}

-- carica bassa: busto in avanti, dao che striscia dietro a destra
A.drRun = {
	Ro = { -36, 0, 0 }, W = { -12, -26, 0 }, N = { 34, 20, 0 },
	RS = { -48, 0, 30 }, RE = { 10, 0, 0 }, G = { -75, -41, -127 },
	LS = { 64, 0, -10 }, LE = { 72, 0, 0 },
	RH = { 86, 0, 0 }, RK = { -72, 0, 0 }, LH = { -46, 0, 0 }, LK = { -24, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.16, 0 },
}

A.drRunB = mix(A.drRun, {
	RH = { -44, 0, 0 }, RK = { -26, 0, 0 }, RA = { 20, 0, 0 },
	LH = { 86, 0, 0 }, LK = { -74, 0, 0 }, LA = { 0, 0, 0 },
	LS = { 30, 0, -14 }, LE = { 60, 0, 0 },
})

-- caricamento del taglio ascendente: raccolto, busto girato, dao basso dietro
A.drRiseWind = {
	Ro = { -26, 0, 0 }, W = { -30, -42, 0 }, N = { 36, 30, 0 },
	RS = { -52, 0, 34 }, RE = { 26, 0, 0 }, G = { -57, -66, -100 },
	LS = { 44, 0, -14 }, LE = { 64, 0, 0 },
	RH = { 88, 0, 8 }, RK = { -112, 0, 0 }, RA = { 26, 0, 0 },
	LH = { 60, 0, -8 }, LK = { -98, 0, 0 }, LA = { 32, 0, 0 },
	Off = { 0, -0.36, 0 },
}

-- ... e chiusura: tutto disteso verso il cielo, il corpo stacca da terra
A.drRiseCut = {
	Ro = { 8, 0, 0 }, W = { 16, 22, 0 }, N = { 30, -10, 0 },
	RS = { 184, 0, -6 }, RE = { 0, 0, 0 }, G = { -82, 137, -118 },
	LS = { -40, 0, -30 }, LE = { 22, 0, 0 },
	RH = { 32, 0, 4 }, RK = { -72, 0, 0 }, LH = { -20, 0, -4 }, LK = { -18, 0, 0 },
}

-- volo, caricamento di dritto: dao basso a destra, la sinistra punta il bersaglio
A.drFlyA = {
	W = { -10, -32, 0 }, N = { 26, 22, 0 },
	RS = { -42, 0, 42 }, RE = { 12, 0, 0 }, G = { -76, -41, -97 },
	LS = { 150, 0, -20 }, LE = { 10, 0, 0 },
	RH = { 22, 0, 4 }, RK = { -52, 0, 0 }, LH = { -12, 0, -4 }, LK = { -10, 0, 0 },
}

-- volo, taglio di dritto concluso: dao in alto, corpo in torsione
A.drFlyB = {
	W = { 14, 32, 0 }, N = { 26, -22, 0 },
	RS = { 172, 0, 22 }, RE = { 4, 0, 0 }, G = { -42, 77, -49 },
	LS = { -30, 0, -50 }, LE = { 30, 0, 0 },
	RH = { -10, 0, 4 }, RK = { -30, 0, 0 }, LH = { 42, 0, -4 }, LK = { -82, 0, 0 },
}

-- volo, caricamento di rovescio: dao basso a sinistra, davanti al corpo
A.drFlyC = {
	W = { -14, 40, 0 }, N = { 24, -30, 0 },
	RS = { 30, 78, 0 }, RE = { 30, 0, 0 }, G = { -48, -96, 82 },
	LS = { -20, 0, -56 }, LE = { 20, 0, 0 },
	RH = { -14, 0, 4 }, RK = { -12, 0, 0 }, LH = { 30, 0, -4 }, LK = { -60, 0, 0 },
}

-- volo, rovescio concluso: dao in alto a destra, braccio aperto
A.drFlyD = {
	W = { 12, -36, 0 }, N = { 22, 26, 0 },
	RS = { 150, 0, 58 }, RE = { 4, 0, 0 }, G = { -68, 80, -12 },
	LS = { 40, 0, -30 }, LE = { 70, 0, 0 },
	RH = { 44, 0, 4 }, RK = { -84, 0, 0 }, LH = { -14, 0, -4 }, LK = { -26, 0, 0 },
}

-- in cima: sospeso, il dao di lato, la mano sinistra tesa verso il bersaglio comanda il drago
A.drCommand = {
	Ro = { -6, 0, 0 }, W = { -8, 10, 0 }, N = { -14, -8, 0 },
	RS = { 10, 0, 56 }, RE = { 12, 0, 0 }, G = { -55, 138, 106 },
	LS = { 70, 0, -6 }, LE = { 6, 0, 0 }, LW = { -30, 0, 0 },
	RH = { -8, 0, 8 }, RK = { -30, 0, 0 }, LH = { 24, 0, -8 }, LK = { -64, 0, 0 },
}

-- la mano si chiude a pugno e tira: le spire stringono
A.drClench = mix(A.drCommand, {
	W = { -4, 22, 0 }, N = { -16, -18, 0 },
	LS = { 46, 0, -18 }, LE = { 108, 0, 0 }, LW = { 0, 0, 0 },
	RS = { 4, 0, 64 }, G = { -45, 131, 102 },
})

-- dao alzato a due mani, schiena inarcata
A.drApex = {
	Ro = { 10, 0, 0 }, W = { 24, 0, 0 }, N = { -18, 0, 0 },
	RS = { 168, 0, -24 }, RE = { 30, 0, 0 }, G = { -67, -105, 116 },
	LS = { 200, 40, 60 }, LE = { 35, 0, 0 },
	RH = { -18, 0, 6 }, RK = { -74, 0, 0 }, LH = { 8, 0, -6 }, LK = { -94, 0, 0 },
}

-- picchiata: il corpo e' una freccia, il dao teso oltre la testa a due mani
A.drDive = {
	W = { 6, 0, 0 }, N = { 22, 0, 0 },
	RS = { 176, 0, -22 }, RE = { 8, 0, 0 }, G = { -67, -107, 109 },
	LS = { 200, 35, 60 }, LE = { 29, 0, 0 },
	RH = { -8, 0, 3 }, RK = { -10, 0, 0 }, LH = { 6, 0, -3 }, LK = { -28, 0, 0 },
}

-- atterraggio nel cratere: un ginocchio a terra, pugno sinistro a terra, dao teso dietro a destra
A.drLand = {
	Ro = { -14, 0, 0 }, W = { -30, 12, 0 }, N = { -6, -8, 0 },
	RS = { -30, 0, 66 }, RE = { 8, 0, 0 }, G = { -56, 125, 63 },
	LS = { 48, 0, -12 }, LE = { 12, 0, 0 },
	RH = { 96, 0, 8 }, RK = { -100, 0, 0 }, RA = { 14, 0, 0 },
	LH = { 12, 0, -6 }, LK = { -96, 0, 0 }, LA = { -30, 0, 0 },
	Off = { 0, -0.58, 0 },
}

-- si rialza: il dao parte da dietro e passa basso davanti al corpo (lega l'atterraggio alla forma)
A.drSweep = {
	Ro = { -6, 0, 0 }, W = { -16, 14, 0 }, N = { -2, -12, 0 },
	RS = { 44, 24, 28 }, RE = { 14, 0, 0 }, G = { -27, -62, -69 },
	LS = { 56, -10, -6 }, LE = { 50, 0, 0 },
	RH = { 72, 0, 8 }, RK = { -80, 0, 0 }, RA = { 12, 0, 0 },
	LH = { -6, 0, -8 }, LK = { -52, 0, 0 }, LA = { -8, 0, 0 },
	Off = { 0, -0.16, 0 },
}

-- forma, primo tempo: passo d'arco, il dao spazza in orizzontale davanti al corpo
A.drFormA = {
	W = { -6, 40, 0 }, N = { 0, -30, 0 },
	RS = { 72, 62, 0 }, RE = { 18, 0, 0 }, G = { -55, -76, 158 },
	LS = { 62, -24, 0 }, LE = { 84, 0, 0 },
	RH = { 46, 0, 8 }, RK = { -56, 0, 0 }, RA = { 10, 0, 0 },
	LH = { -26, 0, -10 }, LK = { -8, 0, 0 }, LA = { 18, 0, 0 },
	Off = { 0, -0.03, 0 },
}

-- forma, secondo tempo: il dao gira sopra la testa e scende dietro la schiena,
-- peso sulla gamba dietro, palmo sinistro spinto in avanti
A.drFormB = {
	W = { 4, -12, 0 }, N = { 0, 8, 0 },
	RS = { 162, 0, 12 }, RE = { 112, 0, 0 }, G = { -67, 21, 143 },
	LS = { 80, 0, -6 }, LE = { 6, 0, 0 }, LW = { -46, 0, 0 },
	RH = { 30, 0, 6 }, RK = { -32, 0, 0 }, RA = { -20, 0, 0 },
	LH = { 20, 0, -10 }, LK = { -52, 0, 0 }, LA = { 28, 0, 0 },
	Off = { 0, 0.12, 0 },
}

-- saluto: piedi uniti, dao rovesciato dietro il braccio destro, palmo sinistro davanti al petto
A.drSalute = {
	N = { -4, 0, 0 },
	RS = { -8, 0, 6 }, RE = { 4, 0, 0 }, G = { 72, -150, 32 },
	LS = { 52, 0, 14 }, LE = { 112, 0, 0 }, LW = { -30, 0, 0 },
	RH = { 0, 0, 1 }, LH = { 0, 0, -1 },
	Off = { 0, 0.04, 0 },
}

A.drBow = mix(A.drSalute, {
	Ro = { -6, 0, 0 }, W = { -16, 0, 0 }, N = { -18, 0, 0 }, G = { 79, -118, 62 },
	Off = { 0, 0.08, 0 },
})

---------------------------------------------------------------------
-- POSE NUOVE (bersaglio)
---------------------------------------------------------------------
-- arretra davanti al drago: un braccio a coprire il viso
T.drBrace = {
	W = { 8, 14, 0 }, N = { 10, -10, 0 },
	RS = { 96, 30, 0 }, RE = { 96, 0, 0 }, LS = { 30, 0, -30 }, LE = { 40, 0, 0 },
	RH = { -22, 0, 6 }, RK = { -10, 0, 0 }, LH = { 26, 0, -6 }, LK = { -34, 0, 0 },
	Off = { 0, 0.09, 0 },
}

-- stretto tra le spire: braccia lungo i fianchi, gambe unite, testa all'indietro
T.drCrushed = {
	W = { 8, 0, 0 }, N = { 34, 0, 0 },
	RS = { -4, 0, 2 }, RE = { 6, 0, 0 }, LS = { -4, 0, -2 }, LE = { 6, 0, 0 },
	RH = { 4, 0, -2 }, RK = { -8, 0, 0 }, LH = { 4, 0, 2 }, LK = { -8, 0, 0 },
}

T.drCrushedTight = mix(T.drCrushed, {
	W = { 18, 6, 0 }, N = { 44, 10, 6 },
	RS = { -10, 0, 0 }, LS = { -10, 0, 0 }, RK = { -22, 0, 0 }, LK = { -16, 0, 0 },
})

-- cade di schiena: braccia e gambe restano indietro
T.drFall = {
	W = { -22, 0, 0 }, N = { -24, 0, 0 },
	RS = { 104, 0, 28 }, RE = { 18, 0, 0 }, LS = { 96, 0, -32 }, LE = { 26, 0, 0 },
	RH = { 62, 0, 10 }, RK = { -34, 0, 0 }, LH = { 50, 0, -12 }, LK = { -50, 0, 0 },
}

M.PoseLibrary = { A = A, T = T }

---------------------------------------------------------------------
-- TRACCE POSE
---------------------------------------------------------------------
local c = B.cuts

M.AttackerPoses = {
	{ t = 0.00, p = A.idle },
	{ t = 0.40, p = A.drHorse, e = "quartOut" },
	{ t = B.draw, p = A.drHorse },
	{ t = 0.78, p = A.drDraw, e = "quartOut" },
	{ t = 0.90, p = A.drDraw },
	{ t = B.stance, p = A.drGuard, e = "quadInOut" },
	{ t = B.wake + 0.10, p = A.drGuard },
	{ t = 1.80, p = A.drCoil, e = "sineInOut" },
	{ t = 2.30, p = A.drCoil },
	{ t = 2.52, p = A.drCoil },
	{ t = B.rush + 0.06, p = A.drRun, e = "quadOut" },
	{ t = 2.74, p = A.drRunB, e = "sineInOut" },
	{ t = 2.86, p = A.drRiseWind, e = "quadOut" },
	{ t = B.rise, p = A.drRiseCut, e = "quadIn" },
	{ t = 3.14, p = A.drRiseCut },
	-- la spirale: dritto, rovescio, dritto, rovescio
	{ t = c[1] - 0.28, p = A.drFlyA, e = "sineInOut" },
	{ t = c[1] - 0.06, p = A.drFlyA },
	{ t = c[1], p = A.drFlyB, e = "quadIn" },
	{ t = c[1] + 0.14, p = A.drFlyB },
	{ t = c[2] - 0.28, p = A.drFlyC, e = "sineInOut" },
	{ t = c[2] - 0.06, p = A.drFlyC },
	{ t = c[2], p = A.drFlyD, e = "quadIn" },
	{ t = c[2] + 0.14, p = A.drFlyD },
	{ t = c[3] - 0.28, p = A.drFlyA, e = "sineInOut" },
	{ t = c[3] - 0.06, p = A.drFlyA },
	{ t = c[3], p = A.drFlyB, e = "quadIn" },
	{ t = c[3] + 0.14, p = A.drFlyB },
	{ t = c[4] - 0.28, p = A.drFlyC, e = "sineInOut" },
	{ t = c[4] - 0.06, p = A.drFlyC },
	{ t = c[4], p = A.drFlyD, e = "quadIn" },
	{ t = c[4] + 0.16, p = A.drFlyD },
	{ t = B.apex + 0.10, p = A.drCommand, e = "sineInOut" },
	{ t = B.squeeze - 0.05, p = A.drCommand },
	{ t = B.squeeze, p = A.drClench, e = "quadIn" },
	{ t = B.raise - 0.05, p = A.drClench },
	{ t = B.raise + 0.22, p = A.drApex, e = "quartOut" },
	{ t = B.dive, p = A.drApex },
	{ t = B.dive + 0.13, p = A.drDive, e = "quadIn" },
	{ t = B.crash, p = A.drDive },
	{ t = B.crash + 0.16, p = A.tuck, e = "quadOut" },
	{ t = B.crash + 0.36, p = A.drLand, e = "quadIn" },
	{ t = B.kneel, p = A.drLand },
	{ t = B.kneel + 0.22, p = A.drSweep, e = "quadIn" },
	{ t = B.form, p = A.drFormA, e = "quadOut" },
	{ t = B.form + 0.12, p = A.drFormA },
	{ t = 10.00, p = A.drFormB, e = "sineInOut" },
	{ t = 10.16, p = A.drFormB },
	{ t = B.salute, p = A.drSalute, e = "quadInOut" },
	{ t = 10.66, p = A.drSalute },
	{ t = 10.88, p = A.drBow, e = "sineInOut" },
	{ t = 11.10, p = A.drBow },
	{ t = 11.40, p = A.drSalute, e = "sineInOut" },
	{ t = B.finish, p = A.drSalute },
}

M.TargetPoses = {
	{ t = 0.00, p = T.idle },
	{ t = 1.50, p = T.idle },
	{ t = 1.80, p = T.guard, e = "backOut" },
	{ t = 2.34, p = T.guard },
	{ t = 2.52, p = T.drBrace, e = "quadOut" },
	{ t = B.rise - 0.02, p = T.drBrace },
	{ t = B.rise, p = T.launched, e = "linear" },
	{ t = c[1] - 0.02, p = T.launched },
	{ t = c[1], p = T.airA, e = "linear" },
	{ t = c[2] - 0.02, p = T.airA },
	{ t = c[2], p = T.airB, e = "linear" },
	{ t = c[3] - 0.02, p = T.airB },
	{ t = c[3], p = T.airA, e = "linear" },
	{ t = c[4] - 0.02, p = T.airA },
	{ t = c[4], p = T.launched, e = "linear" },
	{ t = B.apex, p = T.launched },
	{ t = B.apex + 0.28, p = T.drCrushed, e = "quadInOut" },
	{ t = B.squeeze - 0.01, p = T.drCrushed },
	{ t = B.squeeze, p = T.drCrushedTight, e = "linear" },
	{ t = B.dive, p = T.drCrushedTight },
	{ t = B.dive + 0.12, p = T.drFall, e = "quadOut" },
	{ t = B.crash - 0.14, p = T.drFall },
	{ t = B.crash, p = T.slammed, e = "quadIn" },
	{ t = B.crash + 0.10, p = T.slammed },
	{ t = B.crash + 0.26, p = T.lying, e = "quadOut" },
	{ t = B.finish, p = T.lying },
}

---------------------------------------------------------------------
-- TRACCE RADICE  (pos = {x, y, z} stage, rot = {beccheggio, imbardata, rollio} gradi)
---------------------------------------------------------------------
local aRoot = {
	{ t = 0.00, pos = START, rot = { 0, 0, 0 } },
	{ t = B.draw, pos = START, rot = { 0, 0, 0 } },
	{ t = B.stance, pos = READY, rot = { 0, 0, 0 }, e = "quadInOut" },
	{ t = B.rush, pos = READY, rot = { 0, 0, 0 } },
	{ t = B.rise, pos = { -0.6, 0, 2.4 }, rot = { 0, 0, 0 }, e = "quadInOut" },
}

-- la salita, campionata fitta (la spirale non si puo' fare con due keyframe)
local STEP = 0.05
local steps = math.floor((B.apex - B.rise) / STEP + 0.5)
for i = 1, steps do
	local t = B.rise + i * STEP
	if i == steps then
		t = B.apex
	end
	local x, y, z = climb(t)
	local turning = smooth((t - SPIN_START) / 0.3) * (1 - smooth((t - (B.apex - 0.5)) / 0.5))
	local pitch = 14 * turning - 22 * smooth((t - (B.apex - 0.5)) / 0.5)
	table.insert(aRoot, { t = t, pos = { x, y, z }, rot = { pitch, azimuth(t), -16 * turning } })
end

local AX, AY, AZ = APEX_OFFSET[1], APEX_Y + APEX_OFFSET[2], APEX_OFFSET[3]
local tail = {
	{ t = B.raise, pos = { AX, AY + 0.3, AZ }, rot = { -22, FINAL_YAW, 0 }, e = "sineInOut" },
	{ t = B.dive, pos = { AX, AY + 1.6, AZ + 0.3 }, rot = { 16, FINAL_YAW, 0 }, e = "quadOut" },
	{ t = B.dive + 0.15, pos = { AX, AY - 2.5, AZ - 0.2 }, rot = { -170, FINAL_YAW, 0 }, e = "quadIn" }, -- si rovescia in avanti
	{ t = B.crash, pos = { 0, 7.2, 2.2 }, rot = { -180, FINAL_YAW, 0 }, e = "quadIn" }, -- a testa in giu' fino a terra
	{ t = B.crash + 0.16, pos = { 0, 6.4, 6.2 }, rot = { -290, FINAL_YAW, 0 }, e = "quadOut" }, -- rimbalzo e mezzo giro all'indietro
	{ t = B.crash + 0.36, pos = LAND, rot = { -360, FINAL_YAW, 0 }, e = "quadIn" },
	{ t = B.finish, pos = LAND, rot = { -360, FINAL_YAW, 0 } },
}
for i = 1, #tail do
	table.insert(aRoot, tail[i])
end
M.AttackerRoot = aRoot

M.TargetRoot = {
	{ t = 0.00, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 2.34, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 2.52, pos = { 0, 0, -0.6 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = B.rise, pos = { 0, 0, -0.6 }, rot = { 0, 180, 0 } },
	{ t = c[1], pos = { 0.3, HEIGHT[2][2], 0.2 }, rot = { 80, 230, 0 }, e = "quadOut" },
	{ t = c[2], pos = { -0.3, HEIGHT[3][2], -0.2 }, rot = { 110, 330, 16 }, e = "quadOut" },
	{ t = c[3], pos = { 0.2, HEIGHT[4][2], 0.3 }, rot = { 70, 440, -16 }, e = "quadOut" },
	{ t = c[4], pos = { -0.2, HEIGHT[5][2], -0.2 }, rot = { 100, 520, 10 }, e = "quadOut" },
	{ t = B.apex, pos = { 0, APEX_Y, 0 }, rot = { 24, 540, 0 }, e = "quadOut" },
	{ t = B.apex + 0.28, pos = { 0, APEX_Y + 0.3, 0 }, rot = { 0, 540, 0 }, e = "sineInOut" },
	{ t = B.squeeze, pos = { 0, APEX_Y + 0.5, 0 }, rot = { 0, 540, 0 } },
	{ t = B.squeeze + 0.06, pos = { 0, APEX_Y + 0.5, 0 }, rot = { -6, 548, -5 }, e = "expoOut" },
	{ t = B.dive, pos = { 0, APEX_Y + 0.5, 0 }, rot = { 10, 540, 0 }, e = "sineInOut" },
	{ t = B.dive + 0.12, pos = { 0, APEX_Y, 0 }, rot = { 90, 540, 0 }, e = "quadOut" },
	{ t = B.crash, pos = { 0, 0, 0 }, rot = { 90, 540, 0 }, e = "quadIn" },
	{ t = B.crash + 0.12, pos = { 0, 1.2, 0.2 }, rot = { 84, 540, 0 }, e = "quadOut" },
	{ t = B.crash + 0.26, pos = { 0, 0, 0.3 }, rot = { 90, 540, 0 }, e = "quadIn" },
	{ t = B.finish, pos = M.EndTarget, rot = { 90, 540, 0 } },
}

---------------------------------------------------------------------
-- IL DRAGO (numeri del percorso: li usa Scenes/Drago)
---------------------------------------------------------------------
M.Dragon = {
	segments = 36, -- anelli del corpo
	spacing = 0.6, -- distanza tra un anello e l'altro (frazione del diametro)
	scale = 0.8, -- grandezza della testa
	passes = CUTS, -- istanti in cui la testa attraversa il bersaglio
	radius = 7.0, -- raggio della spirale attorno al bersaglio
	omega = 430, -- gradi al secondo
	coilFrom = B.apex - 0.2, -- da qui si stringe attorno al bersaglio
	coilRadius = 2.4,
	coilOmega = 640,
	sinkSpeed = 105, -- studs al secondo con cui il corpo entra nel terreno
	apexHeight = APEX_Y,
	cloudsY = 30, -- quota dello strato di nuvole
}

---------------------------------------------------------------------
-- CAMERA  (pos stage; look = punto fisso  oppure  follow = "A"/"T" + lo = offset)
-- e = "hold" significa stacco netto su quel keyframe.
---------------------------------------------------------------------
local cam = {
	-- apertura: di tre quarti, bassa
	{ t = 0.00, pos = { 7.5, 1.5, 4.6 }, follow = "A", lo = { 0, 0.2, 0 }, fov = 50 },
	{ t = 0.54, pos = { 6.6, 1.6, 5.4 }, follow = "A", lo = { 0, 0.2, 0 }, fov = 46, e = "sineInOut" },
	-- dal fianco: il dao esce
	{ t = 0.55, pos = { -7.0, 2.2, 7.4 }, look = { 0.6, 2.8, 13.6 }, fov = 46, e = "hold" },
	{ t = 1.04, pos = { -7.8, 2.6, 6.6 }, look = { 0.4, 3.0, 13.6 }, fov = 50, e = "quadOut" },
	-- guardia vista dal bersaglio, rasoterra
	{ t = 1.05, pos = { 1.6, 0.7, 2.6 }, look = { 0, 3.0, 13.6 }, fov = 52, e = "hold" },
	{ t = 1.34, pos = { 1.3, 0.7, 3.2 }, look = { 0, 3.1, 13.6 }, fov = 48, e = "sineInOut" },
	-- il drago esce e gira: giro largo dall'alto
	{ t = 1.35, pos = { 12.5, 8.5, 24.0 }, look = { 0, 4.0, 13.6 }, fov = 60, e = "hold" },
	{ t = 1.85, pos = { 3.0, 7.6, 29.5 }, look = { 0, 4.4, 13.6 }, fov = 58 },
	{ t = 2.33, pos = { -8.5, 6.6, 26.0 }, look = { 1.0, 5.6, 13.6 }, fov = 56, e = "quadOut" },
	-- primissimo piano sul muso: gli occhi si accendono
	{ t = 2.35, pos = { 12.0, 7.2, 0.4 }, look = { 4.6, 8.2, 14.4 }, fov = 37, e = "hold" },
	{ t = 2.54, pos = { 11.6, 7.2, 1.0 }, look = { 4.6, 8.2, 14.4 }, fov = 31, e = "quadOut" },
	-- la carica vista di lato
	{ t = 2.55, pos = { 19, 2.0, 9.5 }, look = { 0, 3.2, 8.5 }, fov = 62, e = "hold" },
	{ t = B.rise, pos = { 14.5, 1.4, 3.6 }, look = { 0, 3.2, 0.6 }, fov = 60, e = "quadOut" },
	-- rasoterra: li guarda schizzare verso il cielo
	{ t = B.rise + 0.02, pos = { 11.0, 0.7, 8.5 }, follow = "T", lo = { 0, 0, 0 }, fov = 64, e = "hold" },
	{ t = 3.55, pos = { 11.8, 0.7, 9.2 }, follow = "T", lo = { 0, 0, 0 }, fov = 78, e = "quadOut" },
}

-- salita, inseguimento in orbita (sale con loro)
local function orbitShot(t0, t1, a0, a1, dist, dy, fov, lookDy, roll0, roll1)
	local n = math.floor((t1 - t0) / 0.1 + 0.5)
	for i = 0, n do
		local t = t0 + (t1 - t0) * (i / n)
		local a = rad(a0 + (a1 - a0) * (i / n))
		local key = {
			t = t, pos = { dist * sin(a), targetY(t) + dy, dist * cos(a) },
			follow = "T", lo = { 0, lookDy, 0 }, fov = fov,
		}
		if roll0 then
			key.roll = roll0 + (roll1 - roll0) * (i / n)
		end
		if i == 0 then
			key.e = "hold"
		end
		table.insert(cam, key)
	end
end

orbitShot(3.56, 4.55, 70, 150, 18, 1.0, 62, 0)

-- a piombo: giu' lungo la spirale, il terreno che si allontana (l'inquadratura ruota)
do
	local t0, t1 = 4.56, 5.30
	local n = 8
	for i = 0, n do
		local t = t0 + (t1 - t0) * (i / n)
		local key = {
			t = t, pos = { 2.5, targetY(t) + 27, 3.5 }, follow = "T", lo = { 0, -3, 0 },
			fov = 64, roll = -20 + 50 * (i / n),
		}
		if i == 0 then
			key.e = "hold"
		end
		table.insert(cam, key)
	end
end

-- campo lungo di lato: tutta la spirale del drago
orbitShot(5.31, B.apex - 0.01, -50, -84, 31, -5, 56, -4)

local camTail = {
	-- in cima: il bersaglio tra le spire, contro il cielo
	{ t = B.apex, pos = { 12.5, APEX_Y - 1.5, 14.0 }, follow = "T", lo = { 0, 0.5, 0 }, fov = 56, e = "hold" },
	{ t = B.squeeze, pos = { 10.0, APEX_Y - 0.5, 11.5 }, follow = "T", lo = { 0, 0.5, 0 }, fov = 48, e = "sineInOut" },
	{ t = B.raise - 0.06, pos = { 9.6, APEX_Y - 0.3, 11.2 }, follow = "T", lo = { 0, 0.5, 0 }, fov = 52, e = "quadOut" },
	-- dal basso: l'attaccante con il dao alzato contro il cielo, il drago sotto di lui
	{ t = B.raise - 0.05, pos = { -6.5, APEX_Y - 0.5, 19.0 }, follow = "A", lo = { 0, -0.6, 0 }, fov = 56, e = "hold" },
	{ t = B.dive - 0.01, pos = { -5.5, APEX_Y - 1.0, 17.5 }, follow = "A", lo = { 0, -0.2, 0 }, fov = 46, e = "sineInOut" },
}

-- la picchiata: la camera scende con loro, di lato
do
	local t0, t1 = B.dive, B.crash
	local n = 12
	for i = 0, n do
		local t = t0 + (t1 - t0) * (i / n)
		local u = math.max(0, (t - (B.dive + 0.12)) / (B.crash - (B.dive + 0.12)))
		local y = APEX_Y * (1 - u * u)
		local key = {
			t = t, pos = { 14.5, y * 0.84 + 2.0, 12.5 }, follow = "T", lo = { 0, 2.5 * (1 - u), 0 },
			fov = 66, roll = -10 * (1 - i / n),
		}
		if i == 0 then
			key.e = "hold"
		end
		table.insert(camTail, key)
	end
end

local camEnd = {
	{ t = B.crash + 0.16, pos = { 16.5, 3.0, 14.0 }, look = { 0, 4.5, 1.0 }, fov = 66, e = "quadOut" },
	-- dall'alto: il cratere, il drago che entra nel terreno
	{ t = B.crash + 0.18, pos = { 14, 13, 24 }, look = { 0, 3.0, 3.0 }, fov = 60, e = "hold" },
	{ t = B.kneel - 0.01, pos = { 12.5, 11, 23 }, look = { 0, 2.0, 5.0 }, fov = 54, e = "quadOut" },
	-- in ginocchio, tra la polvere
	{ t = B.kneel, pos = { -11.5, 2.0, 3.4 }, follow = "A", lo = { 0, 0.3, 0 }, fov = 46, e = "hold" },
	{ t = B.form - 0.01, pos = { -12.0, 2.4, 4.2 }, follow = "A", lo = { 0, 0.6, 0 }, fov = 42, e = "sineInOut" },
	-- la forma: mezzo giro attorno a lui
	{ t = B.form, pos = { 10.5, 3.4, 15.5 }, follow = "A", lo = { 0, 0.2, 0 }, fov = 50, e = "hold" },
	{ t = 10.00, pos = { 12.0, 3.2, 10.0 }, follow = "A", lo = { 0, 0.2, 0 }, fov = 48 },
	{ t = B.salute - 0.06, pos = { 10.5, 3.0, 4.5 }, follow = "A", lo = { 0, 0.3, 0 }, fov = 46, e = "quadOut" },
	-- saluto: di fronte e dall'alto, il bersaglio a terra nel cratere in primo piano
	{ t = B.salute - 0.05, pos = { 4.6, 6.0, -6.4 }, look = { 0, 2.0, 5.4 }, fov = 44, e = "hold" },
	{ t = B.release, pos = { 3.8, 5.4, -5.2 }, look = { 0, 2.2, 5.8 }, fov = 37, e = "sineInOut" },
	{ t = B.finish, pos = { 3.8, 5.4, -5.2 }, look = { 0, 2.2, 5.8 }, fov = 37 },
}
for i = 1, #camEnd do
	table.insert(camTail, camEnd[i])
end
for i = 1, #camTail do
	table.insert(cam, camTail[i])
end
M.Camera = cam

---------------------------------------------------------------------
-- EVENTI  ("impact" = sequenza di impact frames + hitstop, "hit" = frazione del danno)
---------------------------------------------------------------------
local ev = {
	{ t = 0.02, name = "mist" },
	{ t = 0.42, name = "hipGlow" },
	{ t = B.draw, name = "drawBlade" },
	{ t = 0.58, name = "trailOn" },
	{ t = 0.92, name = "trailOff" },
	{ t = B.stance, name = "stanceStomp" },
	{ t = B.wake, name = "dragonWake" },
	{ t = 1.70, name = "coilRing" },
	{ t = 2.05, name = "coilRing" },
	{ t = B.eyes, name = "dragonEyes", impact = "eyes" },
	{ t = B.rush, name = "rushStart" },
	{ t = 2.62, name = "ghost", who = "A", color = "Edge" },
	{ t = 2.74, name = "ghost", who = "A", color = "Edge" },
	{ t = 2.84, name = "trailOn" },
	{ t = B.rise, name = "cutRise", impact = "rise", hit = 0.14 },
	{ t = B.rise + 0.04, name = "liftOff" },
	{ t = 3.16, name = "trailOff" },
	{ t = B.clouds, name = "cloudBreak" },
	{ t = B.apex - 0.10, name = "apexBloom" },
	{ t = B.apex + 0.12, name = "coilStart" },
	{ t = B.squeeze, name = "squeeze", impact = "coil", hit = 0.14 },
	{ t = B.squeeze + 0.03, name = "squeezeBurst" },
	{ t = B.raise, name = "daoRaise" },
	{ t = B.raise + 0.24, name = "glint", size = 9, color = "Hot", pitch = 1.3 },
	{ t = B.dive - 0.03, name = "trailOn" },
	{ t = B.dive, name = "diveStart" },
	{ t = B.dive + 0.16, name = "ghost", who = "A", color = "Hot" },
	{ t = B.dive + 0.30, name = "ghost", who = "A", color = "Edge" },
	{ t = B.dive + 0.44, name = "ghost", who = "A", color = "Hot" },
	{ t = B.crash, name = "crash", impact = "crash", hit = 0.40 },
	{ t = B.crash + 0.03, name = "crater" },
	{ t = B.crash + 0.15, name = "trailOff" },
	{ t = B.burst, name = "dragonBurst" },
	{ t = B.kneel, name = "kneelDust" },
	{ t = B.form - 0.12, name = "trailOn" },
	{ t = B.form, name = "formSweep" },
	{ t = 9.98, name = "formWrap" },
	{ t = 10.20, name = "trailOff" },
	{ t = B.salute, name = "salute" },
	{ t = B.dissolve, name = "swordDissolve" },
	{ t = B.dissolve + 0.05, name = "gradeReset", dur = 0.6 },
	{ t = B.release, name = "cameraRelease" },
}
for i = 1, 4 do
	table.insert(ev, { t = c[i] - 0.22, name = "ghost", who = "A", color = "Edge" })
	table.insert(ev, { t = c[i] - 0.14, name = "trailOn" })
	table.insert(ev, { t = c[i], name = "spiralCut", index = i, impact = "s" .. i, hit = 0.08 })
	table.insert(ev, { t = c[i] + 0.16, name = "trailOff" })
end
M.Events = ev

---------------------------------------------------------------------
-- IMPACT FRAMES - disegnati a mano, un frame alla volta (campi: vedi ImpactFrames).
-- Stile di questa mossa: inchiostro e oro. Pennellate calligrafiche messe ad arco
-- (le spire del drago), cerchi d'oro, linee di velocita' verticali per salita e picchiata.
---------------------------------------------------------------------

-- pennellate lungo un arco di cerchio: centro (cx, cy), raggio r, da a0 ad a1 gradi.
-- Lo spessore cresce e cala come in un tratto di pennello.
local function arc(list, cx, cy, r, a0, a1, n, w, col, seed)
	for i = 1, n do
		local u = (i - 0.5) / n
		local a = a0 + (a1 - a0) * u
		local len = math.abs(a1 - a0) / n * (pi / 180) * r * 1.45
		table.insert(list, {
			cx + r * cos(rad(a)), cy - r * sin(rad(a)), a + 90, len,
			w * (0.45 + 0.55 * sin(pi * u)), col, seed + i,
		})
	end
	return list
end

local Seq = {}

---------------------------------------------------------------------
-- 0) Gli occhi del drago si accendono (nessun danno: e' un fermo immagine)
---------------------------------------------------------------------
Seq.eyes = {
	focus = "C",
	{
		n = 2, bg = "black", fig = "black", out = "black",
		blobs = { { -0.15, -0.02, 0.030, "hot" }, { 0.15, -0.02, 0.030, "hot" } },
		streaks = { { -0.15, -0.02, 90, 0.10, 0.012, "black" }, { 0.15, -0.02, 90, 0.10, 0.012, "black" } },
		cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 },
	},
	{
		n = 3, bg = "black", fig = "black", out = "edge", boil = 1.3,
		ink = arc(arc({}, -0.15, 0.05, 0.16, 40, 150, 3, 0.035, "edge", 1), 0.15, 0.05, 0.16, 30, 140, 3, 0.035, "edge", 5),
		rings = { { -0.15, -0.02, 0.07, 0.008, "hot" }, { 0.15, -0.02, 0.07, 0.008, "hot" } },
		blobs = { { -0.15, -0.02, 0.046, "hot" }, { 0.15, -0.02, 0.046, "hot" } },
		streaks = { { -0.15, -0.02, 90, 0.13, 0.014, "black" }, { 0.15, -0.02, 90, 0.13, 0.014, "black" } },
		cam = { dx = 0.1, dy = 0, zoom = 1.1, roll = 1 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		rays = { n = 22, seed = 3, r0 = 0.34, r1 = 1.8, w = 0.02, col = "ink" },
		blobs = { { -0.15, -0.02, 0.05, "ink" }, { 0.15, -0.02, 0.05, "ink" }, { -0.15, -0.02, 0.03, "hot" }, { 0.15, -0.02, 0.03, "hot" } },
		hatch = { { -0.6, 0.3, 0.45, 0.24, 30, 10, 2, "ink", 0.005 }, { 0.6, -0.3, 0.45, 0.24, 30, 10, 4, "ink", 0.005 } },
		cam = { dx = -0.1, dy = 0, zoom = 1.14, roll = -1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.25 }, cam = { dx = 0, dy = 0, zoom = 1.05, roll = 0 } },
}

---------------------------------------------------------------------
-- 1) Taglio ascendente: il drago attraversa il bersaglio e lo porta su
---------------------------------------------------------------------
Seq.rise = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 22, seed = 11, r0 = 0.2, r1 = 1.8, w = 0.032, col = "black" },
		streaks = { { 0, 0.1, 82, 3.2, 0.07, "black" } },
		cam = { dx = 0, dy = -0.4, zoom = 1.16, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		ink = { { 0, 0, 82, 3.4, 0.16, "white", 12 } },
		streaks = { { 0.05, 0, 82, 3.4, 0.025, "edge" } },
		cam = { dx = 0.2, dy = 0.5, zoom = 1.22, roll = 5 },
	},
	{
		-- tavola a inchiostro: la spira del drago che sale attorno al bersaglio
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		lines = { angle = 88, n = 32, seed = 13, w = 0.008, col = "ink", gap = 0.2, len = 1.3 },
		ink = arc({}, 0.04, 0.08, 0.40, 215, 20, 7, 0.085, "ink", 20),
		rings = { { 0.04, 0.08, 0.50, 0.010, "hot", 200, 36 } },
		cracks = { n = 5, seed = 4, len = 0.38, w = 0.012, col = "ink", r0 = 0.06 },
		hatch = { { -0.62, 0.36, 0.5, 0.2, 24, 10, 5, "ink", 0.005 }, { 0.62, 0.36, 0.5, 0.2, -24, 10, 7, "ink", 0.005 } },
		cam = { dx = -0.3, dy = 0.8, zoom = 1.2, roll = -4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rays = { n = 16, seed = 14, r0 = 0.4, r1 = 1.8, w = 0.02, col = "edge" },
		blobs = { { 0, -0.08, 0.08, "white" } },
		cam = { dx = 0.2, dy = 0.7, zoom = 1.2, roll = 4 },
	},
	{
		n = 3, bg = "white", fig = "black", boil = 1.1,
		rays = { n = 44, seed = 15, r0 = 0.32, r1 = 1.8, w = 0.012, col = "black" },
		streaks = { { 0, -0.2, 86, 2.6, 0.02, "black" } },
		splat = { { 0.1, 0.22, 0.024, "black", 6 } },
		cam = { dx = 0.1, dy = 0.5, zoom = 1.1, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.3 }, cam = { dx = 0, dy = 0.2, zoom = 1.04, roll = 0 } },
	{ n = 2, bg = "tone", flash = { "white", 0.12 } },
}

---------------------------------------------------------------------
-- 2) I quattro tagli della spirale: brevi, tutti diversi
---------------------------------------------------------------------
Seq.s1 = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", streaks = { { 0, 0, 62, 3.2, 0.055, "black" } }, cam = { dx = 0.3, dy = 0.2, zoom = 1.1, roll = 3 } },
	{
		n = 2, bg = "black", fig = "white",
		ink = { { 0, 0, 62, 3.3, 0.10, "white", 31 } },
		rings = { { 0, 0, 0.30, 0.010, "hot", 20, 165 } },
		cam = { dx = -0.15, dy = 0.3, zoom = 1.08, roll = -1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.2 }, streaks = { { 0, 0, 62, 3.4, 0.012, "white" } }, cam = { dx = 0.05, dy = 0.1, zoom = 1.03, roll = 0 } },
}

Seq.s2 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", ink = { { 0, 0, -48, 3.3, 0.10, "white", 32 } }, cam = { dx = -0.3, dy = 0.2, zoom = 1.1, roll = -4 } },
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.3,
		lines = { angle = 90, n = 22, seed = 32, w = 0.007, col = "ink", gap = 0.22, len = 1.2 },
		ink = arc({}, 0, 0.02, 0.33, 250, 70, 5, 0.07, "ink", 40),
		streaks = { { 0, 0, -48, 3.4, 0.016, "ink" } },
		cam = { dx = 0.15, dy = 0.3, zoom = 1.08, roll = 2 },
	},
	{ n = 1, bg = "black", fig = "white", out = "hot", rays = { n = 14, seed = 33, r0 = 0.3, r1 = 1.5, w = 0.014, col = "hot" }, cam = { dx = -0.1, dy = 0.1, zoom = 1.05, roll = -1 } },
}

Seq.s3 = {
	focus = "T",
	{
		n = 1, bg = "white", fig = "black",
		streaks = { { 0, 0, 76, 3.3, 0.06, "black" }, { 0, 0, 62, 3.0, 0.012, "black" }, { 0, 0, -48, 3.0, 0.012, "black" } },
		cam = { dx = 0.1, dy = 0.35, zoom = 1.12, roll = 5 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		ink = { { 0, 0, 76, 3.4, 0.09, "edge", 34 } },
		rings = { { 0, 0, 0.26, 0.010, "hot", 190, 350 }, { 0, 0, 0.40, 0.008, "hot", 10, 170 } },
		cam = { dx = -0.1, dy = 0.3, zoom = 1.08, roll = -2 },
	},
	{ n = 2, bg = "white", fig = "black", rays = { n = 30, seed = 35, r0 = 0.28, r1 = 1.6, w = 0.014, col = "black" }, cam = { dx = 0.1, dy = 0.1, zoom = 1.05, roll = 1 } },
}

Seq.s4 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", ink = { { 0, 0, -66, 3.5, 0.12, "white", 36 } }, cam = { dx = 0, dy = 0.4, zoom = 1.14, roll = -6 } },
	{
		-- i quattro tagli insieme, con le due spire che li legano
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		ink = arc(arc({
			{ 0, 0, 62, 3.4, 0.028, "ink", 1 }, { 0, 0, -48, 3.4, 0.028, "ink", 2 },
			{ 0, 0, 76, 3.4, 0.028, "ink", 3 }, { 0, 0, -66, 3.4, 0.028, "ink", 4 },
		}, 0, 0, 0.30, 100, 290, 5, 0.05, "ink", 50), 0, 0, 0.46, 280, 470, 6, 0.05, "ink", 60),
		splat = { { 0.16, -0.12, 0.022, "ink", 3 } },
		cam = { dx = 0.2, dy = 0.3, zoom = 1.12, roll = 3 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "hot",
		rays = { n = 26, seed = 37, r0 = 0.3, r1 = 1.6, w = 0.014, col = "hot" },
		blobs = { { 0, 0, 0.08, "white" } },
		cam = { dx = -0.1, dy = 0.15, zoom = 1.08, roll = -1 },
	},
	{ n = 1, bg = "tone", flash = { "white", 0.2 } },
}

---------------------------------------------------------------------
-- 3) Le spire stringono: cerchi d'oro che si chiudono sul bersaglio
---------------------------------------------------------------------
Seq.coil = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		rings = { { 0, 0, 0.46, 0.014, "hot" }, { 0, 0, 0.60, 0.006, "edge" } },
		cam = { dx = 0, dy = 0, zoom = 1.06, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rings = { { 0, 0, 0.35, 0.020, "hot" }, { 0, 0, 0.50, 0.008, "edge" } },
		rays = { n = 12, seed = 41, r0 = 0.52, r1 = 1.7, w = 0.016, col = "white" },
		cam = { dx = 0.1, dy = 0, zoom = 1.12, roll = 2 },
	},
	{
		-- tavola a inchiostro: tre spire attraverso la figura
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		rays = { n = 28, seed = 42, r0 = 0.46, r1 = 1.8, w = 0.012, col = "ink" },
		ink = {
			{ 0.01, -0.13, -9, 0.74, 0.070, "ink", 43 }, { -0.01, 0.0, 7, 0.80, 0.080, "ink", 44 }, { 0.01, 0.13, -6, 0.72, 0.066, "ink", 45 },
		},
		rings = { { 0, 0, 0.42, 0.008, "hot", 150, 390 } },
		hatch = { { -0.56, 0.02, 0.3, 0.5, 64, 12, 3, "ink", 0.005 }, { 0.56, 0.02, 0.3, 0.5, -64, 12, 6, "ink", 0.005 } },
		cam = { dx = -0.15, dy = 0.05, zoom = 1.2, roll = -3 },
	},
	{
		n = 1, bg = "white", fig = "black",
		rays = { n = 16, seed = 46, r0 = 0.3, r1 = 1.8, w = 0.04, col = "black" },
		rings = { { 0, 0, 0.24, 0.02, "black" } },
		cam = { dx = 0.25, dy = -0.1, zoom = 1.26, roll = 4 },
	},
	{
		n = 3, bg = "black", fig = "white", out = "hot", boil = 1.2,
		rings = { { 0, 0, 0.20, 0.030, "hot" }, { 0, 0, 0.29, 0.010, "white" } },
		cracks = { n = 7, seed = 47, len = 0.5, w = 0.012, col = "white", r0 = 0.22 },
		cam = { dx = -0.2, dy = 0.1, zoom = 1.3, roll = -4 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.2,
		rays = { n = 50, seed = 48, r0 = 0.3, r1 = 1.8, w = 0.009, col = "ink" },
		splat = { { 0.02, 0.0, 0.07, "ink", 49 } },
		dots = { { 0.6, 0.3, 0.6, 0.36, 0, 0.05, 0.015, "ink" }, { -0.6, -0.3, 0.6, 0.36, 180, 0.05, 0.015, "ink" } },
		cam = { dx = 0.1, dy = 0, zoom = 1.14, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "hot", 0.3 }, cam = { dx = 0, dy = 0, zoom = 1.05, roll = 0 } },
}

---------------------------------------------------------------------
-- 4) Lo schianto: picchiata, kanji del drago, terreno che esplode
---------------------------------------------------------------------
Seq.crash = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		lines = { angle = 90, n = 40, seed = 51, w = 0.010, col = "black", gap = 0.1, len = 1.5 },
		streaks = { { 0, -0.34, 90, 2.4, 0.10, "black" } },
		cam = { dx = 0, dy = -0.6, zoom = 1.15, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		ink = { { 0, -0.24, 90, 3.0, 0.24, "white", 52 } },
		streaks = { { -0.17, -0.2, 90, 3.4, 0.02, "edge" }, { 0.17, -0.2, 90, 3.4, 0.02, "edge" } },
		cam = { dx = 0.1, dy = 0.8, zoom = 1.25, roll = 2 },
	},
	{
		-- tavola a inchiostro: il corpo del drago scende a spirale dentro al terreno
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		lines = { angle = 90, n = 36, seed = 53, w = 0.009, col = "ink", gap = 0.3, len = 1.4 },
		ink = arc(arc({}, 0.0, -0.34, 0.26, 110, 300, 6, 0.09, "ink", 54), 0.0, -0.06, 0.17, 290, 480, 5, 0.075, "ink", 64),
		rings = { { 0, -0.34, 0.34, 0.008, "hot", 100, 310 } },
		cracks = { n = 8, seed = 55, len = 0.55, w = 0.014, col = "ink", r0 = 0.05 },
		hatch = { { -0.66, 0.2, 0.4, 0.5, 70, 14, 4, "ink", 0.005 }, { 0.66, 0.2, 0.4, 0.5, -70, 14, 9, "ink", 0.005 } },
		cam = { dx = -0.3, dy = 0.5, zoom = 1.24, roll = -4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rays = { n = 24, seed = 56, r0 = 0.3, r1 = 1.9, w = 0.022, col = "edge" },
		blobs = { { 0, 0, 0.12, "white" } },
		cam = { dx = 0.3, dy = 0.6, zoom = 1.2, roll = 4 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 60, seed = 57, r0 = 0.28, r1 = 1.9, w = 0.010, col = "black" },
		cracks = { n = 9, seed = 58, len = 0.8, w = 0.018, col = "black", r0 = 0.08 },
		cam = { dx = 0.3, dy = 0.6, zoom = 1.18, roll = 4 },
	},
	{
		-- il kanji: tenuto 6 tick, sigillo di giada con cornice d'oro
		n = 6, focus = "C", bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		lines = { angle = 90, n = 26, seed = 59, w = 0.008, col = "ink", gap = 0.46, len = 1.2 },
		rects = { { 0.40, -0.06, 0.62, 0.62, 5, "edge", 1 } },
		rings = { { 0.40, -0.06, 0.40, 0.012, "hot" }, { 0.40, -0.06, 0.45, 0.005, "ink" } },
		ink = arc({}, -0.36, 0.1, 0.3, 60, 250, 6, 0.08, "ink", 70),
		splat = { { -0.5, -0.24, 0.03, "ink", 5 } },
		glyph = { "龍", 0.40, -0.06, 0.54, 5, "paper" },
		cam = { dx = 0.3, dy = -0.1, zoom = 1.22, roll = 4 },
	},
	{
		n = 1, focus = "C", bg = "black", fig = "white", out = "hot",
		streaks = { { 0, 0.36, 0, 3.6, 0.02, "hot" } },
		glyph = { "龍", 0.39, -0.05, 0.60, 5, "hot" },
		cam = { dx = -0.4, dy = 0.3, zoom = 1.26, roll = -5 },
	},
	{
		n = 3, bg = "black", fig = "white",
		rays = { n = 50, seed = 60, r0 = 0.24, r1 = 2.0, w = 0.010, col = "white" },
		rings = { { 0, 0, 0.30, 0.014, "white" }, { 0, 0, 0.44, 0.006, "edge" }, { 0, 0, 0.56, 0.004, "hot" } },
		blobs = { { 0, 0, 0.18, "white" } },
		cam = { dx = 0.2, dy = -0.3, zoom = 1.3, roll = 3 },
	},
	{
		-- il frame piu' pesante della mossa
		n = 3, bg = "white", fig = "black", boil = 1.5,
		rays = { n = 22, seed = 61, r0 = 0.3, r1 = 2.0, w = 0.052, col = "black" },
		splat = { { 0, 0, 0.18, "black", 62 }, { 0.34, -0.2, 0.04, "black", 5 }, { -0.3, 0.22, 0.05, "black", 8 } },
		cracks = { n = 9, seed = 63, len = 0.8, w = 0.018, col = "black", r0 = 0.2 },
		cam = { dx = -0.5, dy = 0.4, zoom = 1.34, roll = -6 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rays = { n = 40, seed = 64, r0 = 0.34, r1 = 2.0, w = 0.018, col = "edge" },
		cam = { dx = 0.4, dy = -0.2, zoom = 1.26, roll = 5 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.2,
		rays = { n = 64, seed = 65, r0 = 0.5, r1 = 2.0, w = 0.009, col = "ink" },
		dots = { { 0.56, 0.3, 0.7, 0.4, 0, 0.05, 0.016, "ink" }, { -0.56, -0.3, 0.7, 0.4, 180, 0.05, 0.016, "ink" } },
		streaks = { { 0, 0.3, 2, 2.8, 0.018, "ink" }, { -0.2, 0.34, -5, 1.4, 0.01, "ink" } },
		cam = { dx = -0.2, dy = 0.2, zoom = 1.18, roll = -3 },
	},
	{
		n = 2, bg = "black", fig = "white", flash = { "hot", 0.2 },
		rays = { n = 22, seed = 66, r0 = 0.5, r1 = 2.0, w = 0.02, col = "white" },
		cam = { dx = 0.1, dy = -0.1, zoom = 1.12, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.55 }, cam = { dx = -0.05, dy = 0.05, zoom = 1.08, roll = -1 } },
	{ n = 2, bg = "tone", flash = { "edge", 0.35 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
	{ n = 2, bg = "tone", flash = { "white", 0.18 } },
}

M.Impact = Seq

return Kit.finalize(M)
