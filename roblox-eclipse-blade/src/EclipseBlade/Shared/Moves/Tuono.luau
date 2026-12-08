--[[
	MOSSA: "Giudizio del Tuono"
	Pura velocita': chi attacca sparisce, colpisce sei volte da sei lati senza che lo si
	veda muoversi, chiude il bersaglio in una gabbia di fulmini e poi, di spalle e con lo
	stocco alzato al cielo, gli fa cadere addosso il fulmine.

	Dati puri: pose, spostamenti, camera, eventi, impact frames.
	Le convenzioni (stage, pose, tempi) sono spiegate in MoveKit.
]]

local Kit = require(script.Parent.Parent.MoveKit)
local A = Kit.poses("A")
local T = Kit.poses("T")
local mix = Kit.mix

local M = {}

M.Id = "Tuono"
M.Name = "Giudizio del Tuono"
M.Button = "TUONO"

-- tavolozza della mossa (stesse chiavi di Config.Palette)
M.Palette = {
	Core = Color3.fromRGB(255, 255, 255), -- cuore dei fulmini
	Edge = Color3.fromRGB(255, 225, 60), -- giallo elettrico
	Hot = Color3.fromRGB(255, 170, 30), -- oro caldo degli accenti
	Dark = Color3.fromRGB(24, 30, 48), -- blu-grigio del temporale
	Gold = Color3.fromRGB(196, 160, 84), -- ottone della guardia
	Steel = Color3.fromRGB(46, 50, 62), -- canna di fucile
}

M.Sword = { style = "rapier" }

---------------------------------------------------------------------
-- BATTUTE
---------------------------------------------------------------------
local B = {
	orb = 0.40, -- il fulmine globulare nella mano sinistra
	grasp = 0.98, -- la destra entra nel globo
	draw = 1.15, -- lo stocco esce dal globo
	salute = 1.66, -- saluto: lama dritta davanti al viso
	rumble = 1.90, -- tuono lontano
	garde = 2.22, -- in guardia
	vanish = 2.40, -- sparisce
	strikes = { 2.72, 2.98, 3.18, 3.34, 3.46, 3.56 }, -- sei colpi, sempre piu' fitti
	cage = 3.75, -- i sei nodi si chiudono in una gabbia
	walk = 4.50, -- ricompare lontano, di spalle, camminando
	stop = 5.40, -- si ferma
	down = 5.55, -- punta a terra
	raise = 6.10, -- punta al cielo
	sigil = 6.20, -- il sigillo si apre sopra al bersaglio
	leader = 6.86, -- la prima scarica sottile
	judge = 7.00, -- il fulmine
	smoke = 7.50,
	flick = 8.42, -- si volta e scrolla la lama
	dissolve = 9.45,
	release = 9.75,
	finish = 10.10,
}
M.Beats = B
M.Duration = B.finish

M.StartZ = 14
local START = { 0, 0, 14 }
local WALK0 = { 0, 0, 15.0 }
local WALK1 = { 0, 0, 16.3 }
local STAND = { 0, 0, 17.5 }
M.EndAttacker = STAND
M.EndTarget = { 0, 0, 0.5 }
M.SkyPoint = { 0, 40, 0 } -- dove si apre il sigillo

-- i sei punti in cui ricompare (un esagono attorno al bersaglio), nell'ordine dei colpi,
-- e l'imbardata con cui ci arriva: sempre di spalle al bersaglio, come se l'avesse attraversato
M.Nodes = {
	{ 0.0, 0, -6.0 },
	{ -5.2, 0, 3.0 },
	{ 5.2, 0, 3.0 },
	{ -5.2, 0, -3.0 },
	{ 5.2, 0, -3.0 },
	{ 0.0, 0, 6.0 },
}
local NODE_YAW = { 0, 120, -120, 60, -60, 180 }
-- gli stessi nodi in ordine d'angolo: serve a disegnare l'esagono e la stella della gabbia
M.CageRing = { 6, 3, 5, 1, 4, 2 }

---------------------------------------------------------------------
-- POSE NUOVE
---------------------------------------------------------------------

-- palmo sinistro in avanti, verso l'alto: ci cresce sopra il globo
A.palm = {
	W = { -4, 10, 0 }, N = { -16, 14, 0 },
	LS = { 62, 0, -4 }, LE = { 48, 0, 0 },
	RS = { -8, 0, 10 }, RE = { 14, 0, 0 }, G = { -30, 0, 0 },
	RH = { 4, 0, 6 }, RK = { -6, 0, 0 }, LH = { -4, 0, -8 }, LK = { -8, 0, 0 },
	Off = { 0, 0.11, 0 },
}

-- la destra entra nel globo
A.grasp = {
	W = { -8, 22, 0 }, N = { -18, 4, 0 },
	LS = { 62, 0, -4 }, LE = { 48, 0, 0 },
	RS = { 58, 52, 0 }, RE = { 62, 0, 0 }, G = { -59, 147, -145 },
	RH = { 10, 0, 8 }, RK = { -16, 0, 0 }, LH = { -8, 0, -10 }, LK = { -10, 0, 0 },
	Off = { 0, 0.10, 0 },
}

-- lo stocco esce: braccio in alto a destra, la punta guarda ancora verso il globo
A.drawOut = {
	W = { 6, -24, 0 }, N = { -4, 20, 0 },
	RS = { 120, 0, 56 }, RE = { 10, 0, 0 }, G = { 53, 99, -125 },
	LS = { 50, 0, -20 }, LE = { 30, 0, 0 },
	RH = { 16, 0, 12 }, RK = { -24, 0, 0 }, LH = { -14, 0, -12 }, LK = { -16, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- saluto: lama verticale davanti al viso, l'altro braccio teso lungo il fianco
A.salute = {
	Ro = { 2, 0, 0 }, W = { 2, 14, 0 }, N = { -4, -14, 0 },
	RS = { 52, 44, 0 }, RE = { 116, 0, 0 }, G = { -80, -18, 76 },
	LS = { -20, 0, -14 }, LE = { 20, 0, 0 },
	RH = { 0, 0, 3 }, LH = { 0, 0, -3 },
	Off = { 0, 0.12, 0 },
}

-- in guardia: di profilo, punta al bersaglio, braccio sinistro alzato dietro
A.enGarde = {
	Ro = { -4, 38, 0 }, W = { 0, 0, 0 }, N = { 4, -34, 0 },
	RS = { 72, -36, 0 }, RE = { 24, 0, 0 }, G = { -86, -39, 36 },
	LS = { -60, 0, -50 }, LE = { 80, 0, 0 },
	RH = { 34, 0, 26 }, RK = { -44, 0, 0 }, RA = { 10, 0, 0 },
	LH = { -18, 0, -22 }, LK = { -30, 0, 0 },
	Off = { 0, -0.2, 0 },
}

-- colpo 1: affondo lunghissimo, braccio e lama su una riga sola
A.lungeEnd = {
	Ro = { -30, 0, 0 }, W = { -6, -12, 0 }, N = { 30, 10, 0 },
	RS = { 126, 0, 6 }, RE = { 0, 0, 0 }, G = { -74, 88, -94 },
	LS = { -66, 0, -16 }, LE = { 8, 0, 0 },
	RH = { 92, 0, 0 }, RK = { -84, 0, 0 }, RA = { 14, 0, 0 },
	LH = { -60, 0, 0 }, LK = { -14, 0, 0 }, LA = { 30, 0, 0 },
	Off = { 0, -0.41, 0 },
}

-- colpo 2: taglio salito in alto a destra
A.slashHigh = {
	Ro = { -8, 0, 0 }, W = { 10, -40, 0 }, N = { -6, 30, 0 },
	RS = { 156, 0, 44 }, RE = { 4, 0, 0 }, G = { -80, 47, 21 },
	LS = { -24, 0, -50 }, LE = { 30, 0, 0 },
	RH = { 46, 0, 14 }, RK = { -64, 0, 0 }, RA = { 12, 0, 0 },
	LH = { -38, 0, -12 }, LK = { -30, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.2, 0 },
}

-- colpo 3: bassissimo, una mano a terra, la lama ha spazzato a sinistra
A.lowSweep = {
	Ro = { -22, 0, 0 }, W = { -30, 44, 0 }, N = { 38, -30, 0 },
	RS = { 44, 74, 0 }, RE = { 8, 0, 0 }, G = { -46, -7, 54 },
	LS = { 44, 0, -20 }, LE = { 12, 0, 0 },
	RH = { 96, 0, 12 }, RK = { -122, 0, 0 }, RA = { 30, 0, 0 },
	LH = { 30, 0, -34 }, LK = { -96, 0, 0 }, LA = { 20, 0, 0 },
	Off = { 0, -0.58, 0 },
}

-- colpo 4: rovescio, braccio tutto a destra, l'altro raccolto al petto
A.backhand = {
	Ro = { -6, 0, 0 }, W = { 2, -58, 0 }, N = { 4, 48, 0 },
	RS = { 22, -30, 100 }, RE = { 4, 0, 0 }, G = { -20, 22, -104 },
	LS = { 64, 38, 0 }, LE = { 96, 0, 0 },
	RH = { 38, 0, 20 }, RK = { -52, 0, 0 }, RA = { 8, 0, 0 },
	LH = { -34, 0, -18 }, LK = { -22, 0, 0 }, LA = { 16, 0, 0 },
	Off = { 0, -0.2, 0 },
}

-- colpo 5: in ginocchio, di spalle, la lama punta all'indietro
A.backStab = {
	Ro = { -8, 0, 0 }, W = { -16, -14, 0 }, N = { -22, 0, 0 },
	RS = { -34, 0, 14 }, RE = { 64, 0, 0 }, G = { 16, -173, 10 },
	LS = { 30, 34, 0 }, LE = { 84, 0, 0 },
	RH = { 96, 0, 8 }, RK = { -100, 0, 0 }, RA = { 14, 0, 0 },
	LH = { 12, 0, -6 }, LK = { -96, 0, 0 }, LA = { -30, 0, 0 },
	Off = { 0, -0.65, 0 },
}

-- colpo 6: in piedi, lama bassa di lato, sguardo oltre la spalla
A.standFlick = {
	W = { 4, -16, 0 }, N = { 0, -58, 0 },
	RS = { -24, 0, 40 }, RE = { 6, 0, 0 }, G = { -53, -129, 10 },
	LS = { 0, 0, -10 }, LE = { 14, 0, 0 },
	RH = { 2, 0, 6 }, RK = { -4, 0, 0 }, LH = { -4, 0, -8 }, LK = { -8, 0, 0 },
	Off = { 0, 0.09, 0 },
}

-- cammina via con calma: la punta dello stocco striscia a terra dietro di lui
A.walkA = {
	W = { 0, 6, 0 }, N = { -4, 0, 0 },
	RS = { -12, 0, 10 }, RE = { 8, 0, 0 }, G = { -19, 176, 10 },
	LS = { 14, 0, -6 }, LE = { 12, 0, 0 },
	RH = { -18, 0, 3 }, RK = { -8, 0, 0 }, LH = { 24, 0, -3 }, LK = { -20, 0, 0 },
	Off = { 0, 0.02, 0 },
}

A.walkB = {
	W = { 0, -6, 0 }, N = { -4, 0, 0 },
	RS = { -6, 0, 10 }, RE = { 8, 0, 0 }, G = { -15, -171, 10 },
	LS = { -12, 0, -6 }, LE = { 12, 0, 0 },
	RH = { 24, 0, 3 }, RK = { -20, 0, 0 }, LH = { -18, 0, -3 }, LK = { -8, 0, 0 },
	Off = { 0, 0.02, 0 },
}

-- passaggio: la lama gira attorno al fianco, orizzontale (se no, andando da "dietro"
-- a "davanti", la punta passerebbe sotto terra)
A.swingRound = {
	W = { 0, -10, 0 }, N = { -6, 0, 0 },
	RS = { 4, 0, 30 }, RE = { 8, 0, 0 }, G = { -33, -90, 11 },
	LS = { 4, 0, -8 }, LE = { 12, 0, 0 },
	RH = { 0, 0, 4 }, RK = { -4, 0, 0 }, LH = { 0, 0, -4 }, LK = { -4, 0, 0 },
	Off = { 0, 0.08, 0 },
}

-- si ferma: braccio in avanti, punta appoggiata a terra
A.pointDown = {
	W = { -4, 0, 0 }, N = { -14, 0, 0 },
	RS = { 30, 0, 10 }, RE = { 6, 0, 0 }, G = { -49, 11, -15 },
	LS = { -10, 0, -8 }, LE = { 10, 0, 0 },
	RH = { 0, 0, 4 }, RK = { -2, 0, 0 }, LH = { 0, 0, -4 }, LK = { -2, 0, 0 },
	Off = { 0, 0.1, 0 },
}

-- punta al cielo, testa bassa: non guarda
A.skyPoint = {
	W = { 4, 0, 0 }, N = { -10, 0, 0 },
	RS = { 178, 0, 4 }, RE = { 0, 0, 0 }, G = { -86, 117, 0 },
	LS = { -8, 0, -16 }, LE = { 8, 0, 0 },
	RH = { 0, 0, 6 }, LH = { 0, 0, -6 },
	Off = { 0, 0.12, 0 },
}

-- ... e regge il colpo: ginocchia appena piegate
A.skyHold = mix(A.skyPoint, {
	W = { 8, 0, 0 }, N = { -16, 0, 0 },
	RS = { 174, 0, 2 }, G = { -87, 135, 0 },
	RH = { 8, 0, 8 }, RK = { -14, 0, 0 }, LH = { -2, 0, -8 }, LK = { -12, 0, 0 },
	Off = { 0, 0.1, 0 },
})

-- meta' giravolta: la lama scende di traverso
A.flickTurn = {
	W = { -4, 30, 0 }, N = { 0, 30, 0 },
	RS = { 70, 30, 0 }, RE = { 30, 0, 0 }, G = { -61, -63, 71 },
	LS = { 0, 0, -20 }, LE = { 20, 0, 0 },
	RH = { 14, 0, 6 }, RK = { -20, 0, 0 }, LH = { -10, 0, -6 }, LK = { -14, 0, 0 },
	Off = { 0, 0.07, 0 },
}

-- fine: lama bassa, aperta verso destra, l'altra mano sul fianco
A.rest = {
	W = { 0, -10, 0 }, N = { -4, 8, 0 },
	RS = { 6, 0, 22 }, RE = { 10, 0, 0 }, G = { -43, -56, 1 },
	LS = { -16, 0, -30 }, LE = { 96, 0, 0 },
	RH = { 2, 0, 8 }, RK = { -4, 0, 0 }, LH = { -6, 0, -8 }, LK = { -10, 0, 0 },
	Off = { 0, 0.1, 0 },
}

-- bersaglio: si guarda attorno
T.look = mix(T.guard, { W = { 4, 30, 0 }, N = { 0, 46, 0 } })
T.look2 = mix(T.guard, { W = { 4, -34, 0 }, N = { 4, -50, 0 }, RS = { 50, 0, 30 }, LS = { 80, 0, -10 } })

-- scossa: rigido a stella / rattrappito
T.shockA = {
	W = { 26, 0, 0 }, N = { 34, 0, 0 },
	RS = { -20, 0, 100 }, RE = { 0, 0, 0 }, LS = { -20, 0, -100 }, LE = { 0, 0, 0 },
	RH = { -14, 0, 22 }, RK = { 0, 0, 0 }, LH = { -14, 0, -22 }, LK = { 0, 0, 0 },
}

T.shockB = {
	W = { -30, 10, 0 }, N = { -24, 0, 0 },
	RS = { 70, 0, 30 }, RE = { 110, 0, 0 }, LS = { 60, 0, -34 }, LE = { 120, 0, 0 },
	RH = { 70, 0, 10 }, RK = { -100, 0, 0 }, LH = { 50, 0, -10 }, LK = { -110, 0, 0 },
}

-- sollevato dalla carica: braccia aperte, testa all'indietro, piedi che penzolano
T.hover = {
	W = { 16, 0, 0 }, N = { 30, 0, 0 },
	RS = { -10, 0, 76 }, RE = { 14, 0, 0 }, LS = { -10, 0, -76 }, LE = { 14, 0, 0 },
	RH = { -6, 0, 8 }, RK = { -22, 0, 0 }, RA = { -30, 0, 0 },
	LH = { 6, 0, -8 }, LK = { -34, 0, 0 }, LA = { -30, 0, 0 },
}

-- a terra, un ultimo sussulto
T.twitch = mix(T.lying, {
	N = { -6, -10, 0 },
	RS = { 30, 0, 60 }, RE = { 50, 0, 0 },
	RH = { 20, 0, 14 }, LH = { 34, 0, -6 }, LK = { -64, 0, 0 },
})

M.PoseLibrary = { A = A, T = T }

---------------------------------------------------------------------
-- TRACCE POSE
---------------------------------------------------------------------
local s = B.strikes

M.AttackerPoses = {
	{ t = 0.00, p = A.idle },
	{ t = 0.30, p = A.idle },
	{ t = 0.62, p = A.palm, e = "quadOut" },
	{ t = 0.84, p = A.palm },
	{ t = B.grasp, p = A.grasp, e = "quadInOut" },
	{ t = 1.12, p = A.grasp },
	{ t = 1.30, p = A.drawOut, e = "quartOut" },
	{ t = 1.42, p = A.drawOut },
	{ t = B.salute, p = A.salute, e = "quadInOut" },
	{ t = 2.02, p = A.salute },
	{ t = B.garde, p = A.enGarde, e = "quartOut" },
	{ t = B.vanish, p = A.enGarde },
	-- i sei colpi: compare gia' nella posa di FINE colpo ("hold" = scatto netto)
	{ t = s[1], p = A.lungeEnd, e = "hold" },
	{ t = s[2], p = A.slashHigh, e = "hold" },
	{ t = s[3], p = A.lowSweep, e = "hold" },
	{ t = s[4], p = A.backhand, e = "hold" },
	{ t = s[5], p = A.backStab, e = "hold" },
	{ t = s[6], p = A.standFlick, e = "hold" },
	{ t = B.walk, p = A.walkA, e = "hold" },
	{ t = 4.95, p = A.walkB, e = "sineInOut" },
	{ t = B.stop, p = A.walkA, e = "sineInOut" },
	{ t = 5.48, p = A.swingRound, e = "quadIn" },
	{ t = B.down + 0.01, p = A.pointDown, e = "quadOut" },
	{ t = 5.88, p = A.pointDown },
	{ t = B.raise, p = A.skyPoint, e = "cubicIn" },
	{ t = 6.60, p = A.skyHold, e = "sineInOut" },
	{ t = 7.70, p = A.skyHold },
	{ t = 8.10, p = A.skyPoint, e = "sineInOut" },
	{ t = 8.22, p = A.skyPoint },
	{ t = 8.36, p = A.flickTurn, e = "quadIn" },
	{ t = 8.52, p = A.rest, e = "expoOut" },
	{ t = 9.60, p = A.rest },
	{ t = 10.05, p = A.idle, e = "sineInOut" },
	{ t = B.finish, p = A.idle },
}

M.TargetPoses = {
	{ t = 0.00, p = T.idle },
	{ t = 1.15, p = T.idle },
	{ t = 1.34, p = T.guard, e = "backOut" },
	{ t = B.vanish + 0.04, p = T.guard },
	{ t = 2.54, p = T.look, e = "quadOut" },
	{ t = 2.60, p = T.look },
	{ t = 2.70, p = T.look2, e = "quadOut" },
	{ t = s[1], p = T.hit1, e = "hold" },
	{ t = s[2] - 0.01, p = T.stagger, e = "quadOut" },
	{ t = s[2], p = T.hit2, e = "hold" },
	{ t = s[3], p = T.airA, e = "hold" },
	{ t = s[4], p = T.hit3, e = "hold" },
	{ t = s[5], p = T.airB, e = "hold" },
	{ t = s[6], p = T.cut, e = "hold" },
	{ t = 3.70, p = T.stagger, e = "quadOut" },
	-- la gabbia si chiude: scosse
	{ t = B.cage, p = T.shockA, e = "hold" },
	{ t = 3.86, p = T.shockB, e = "hold" },
	{ t = 3.96, p = T.shockA, e = "hold" },
	{ t = 4.06, p = T.shockB, e = "hold" },
	{ t = 4.16, p = T.shockA, e = "hold" },
	{ t = 4.26, p = T.shockB, e = "hold" },
	{ t = 4.36, p = T.shockA, e = "hold" },
	{ t = 4.75, p = T.hover, e = "sineInOut" },
	{ t = 4.94, p = T.hover },
	{ t = 4.95, p = T.shockA, e = "hold" },
	{ t = 5.20, p = T.hover, e = "quadOut" },
	{ t = 5.74, p = T.hover },
	{ t = 5.75, p = T.shockB, e = "hold" },
	{ t = 6.05, p = T.hover, e = "quadOut" },
	{ t = B.leader, p = T.hover },
	{ t = B.leader + 0.01, p = T.shockA, e = "hold" },
	{ t = B.judge, p = T.shockA },
	{ t = 7.08, p = T.slammed, e = "linear" },
	{ t = 7.20, p = T.slammed },
	{ t = 7.38, p = T.lying, e = "quadOut" },
	{ t = 7.84, p = T.lying },
	{ t = 7.90, p = T.twitch, e = "quadOut" },
	{ t = 8.05, p = T.lying, e = "quadIn" },
	{ t = 8.14, p = T.lying },
	{ t = 8.20, p = T.twitch, e = "quadOut" },
	{ t = 8.40, p = T.lying, e = "quadIn" },
	{ t = B.finish, p = T.lying },
}

---------------------------------------------------------------------
-- TRACCE RADICE  (pos = {x, y, z} stage, rot = {beccheggio, imbardata, rollio} gradi)
---------------------------------------------------------------------
local aRoot = {
	{ t = 0.00, pos = START, rot = { 0, 0, 0 } },
	{ t = B.vanish, pos = START, rot = { 0, 0, 0 } },
}
for i = 1, 6 do
	local n = M.Nodes[i]
	-- compare di colpo nel nodo e scivola ancora un palmo nella direzione di corsa
	table.insert(aRoot, { t = s[i], pos = n, rot = { 0, NODE_YAW[i], 0 }, e = "hold" })
	table.insert(aRoot, { t = s[i] + 0.07, pos = { n[1] * 1.07, 0, n[3] * 1.07 }, rot = { 0, NODE_YAW[i], 0 }, e = "expoOut" })
end
local aTail = {
	{ t = B.walk, pos = WALK0, rot = { 0, 180, 0 }, e = "hold" },
	{ t = 4.95, pos = WALK1, rot = { 0, 180, 0 } },
	{ t = B.stop, pos = STAND, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = 8.22, pos = STAND, rot = { 0, 180, 0 } },
	{ t = 8.56, pos = STAND, rot = { 0, 360, 0 }, e = "quadInOut" }, -- si volta verso il bersaglio
	{ t = B.finish, pos = STAND, rot = { 0, 360, 0 } },
}
for i = 1, #aTail do
	table.insert(aRoot, aTail[i])
end
M.AttackerRoot = aRoot

M.TargetRoot = {
	{ t = 0.00, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 1.15, pos = { 0, 0, 0 }, rot = { 0, 180, 0 } },
	{ t = 1.34, pos = { 0, 0, -0.5 }, rot = { 0, 180, 0 }, e = "quadOut" },
	{ t = s[1], pos = { 0, 0, -0.5 }, rot = { 0, 180, 0 } },
	-- ogni colpo lo strattona in una direzione diversa
	{ t = s[1] + 0.07, pos = { 0.1, 0, -1.0 }, rot = { -12, 204, 4 }, e = "expoOut" },
	{ t = s[2], pos = { 0.1, 0, -1.0 }, rot = { -12, 204, 4 } },
	{ t = s[2] + 0.07, pos = { -0.4, 0.2, -0.4 }, rot = { 8, 146, -12 }, e = "expoOut" },
	{ t = s[3], pos = { -0.4, 0.2, -0.4 }, rot = { 8, 146, -12 } },
	{ t = s[3] + 0.07, pos = { 0.4, 0.3, -0.3 }, rot = { 0, 236, 14 }, e = "expoOut" },
	{ t = s[4], pos = { 0.4, 0.3, -0.3 }, rot = { 0, 236, 14 } },
	{ t = s[4] + 0.06, pos = { -0.2, 0.3, -0.6 }, rot = { -12, 168, -16 }, e = "expoOut" },
	{ t = s[5], pos = { -0.2, 0.3, -0.6 }, rot = { -12, 168, -16 } },
	{ t = s[5] + 0.06, pos = { 0.3, 0.5, -0.5 }, rot = { 10, 252, 12 }, e = "expoOut" },
	{ t = s[6], pos = { 0.3, 0.5, -0.5 }, rot = { 10, 252, 12 } },
	{ t = s[6] + 0.07, pos = { 0, 0.6, 0 }, rot = { 14, 184, 0 }, e = "expoOut" },
	{ t = 3.70, pos = { 0, 0.3, 0 }, rot = { 0, 180, 0 }, e = "quadIn" },
	{ t = B.cage, pos = { 0, 0.4, 0 }, rot = { 0, 180, 0 } },
	-- la carica lo solleva piano
	{ t = 4.75, pos = { 0, 4.4, 0 }, rot = { -8, 196, 0 }, e = "sineInOut" },
	{ t = 5.40, pos = { 0, 4.8, 0 }, rot = { -10, 214, 3 }, e = "sineInOut" },
	{ t = 6.10, pos = { 0, 4.5, 0 }, rot = { -8, 232, -3 }, e = "sineInOut" },
	{ t = B.leader, pos = { 0, 4.9, 0 }, rot = { -12, 250, 0 }, e = "sineInOut" },
	{ t = B.judge, pos = { 0, 5.0, 0 }, rot = { -16, 252, 0 } },
	-- il fulmine lo schiaccia a terra
	{ t = 7.08, pos = { 0, 0, 0.2 }, rot = { 90, 180, 0 }, e = "quadIn" },
	{ t = 7.22, pos = { 0, 1.2, 0.4 }, rot = { 80, 180, 0 }, e = "quadOut" },
	{ t = 7.38, pos = { 0, 0, 0.5 }, rot = { 90, 180, 0 }, e = "quadIn" },
	{ t = B.finish, pos = M.EndTarget, rot = { 90, 180, 0 } },
}

---------------------------------------------------------------------
-- CAMERA  (pos stage; look = punto fisso  oppure  follow = "A"/"T" + lo = offset)
-- e = "hold" significa stacco netto su quel keyframe.
-- Regia: stacchi secchi, uno per colpo e ognuno da un lato diverso; poi un campo
-- lungo immobile per il fulmine.
---------------------------------------------------------------------
M.Camera = {
	{ t = 0.00, pos = { 5.8, 2.0, 3.2 }, follow = "A", lo = { 0, 0.3, 0 }, fov = 46 },
	{ t = 0.39, pos = { 5.2, 2.3, 4.0 }, follow = "A", lo = { 0, 0.4, 0 }, fov = 43, e = "sineInOut" },
	-- il globo nella mano
	{ t = 0.40, pos = { 1.6, 4.6, 4.6 }, look = { -1.1, 3.9, 13.0 }, fov = 40, e = "hold" },
	{ t = 1.13, pos = { 1.2, 4.5, 5.4 }, look = { -1.1, 3.9, 13.0 }, fov = 34, e = "sineInOut" },
	-- lo stocco esce: di fronte, la lama attraversa tutto lo schermo
	{ t = 1.15, pos = { -2.6, 2.6, 1.4 }, follow = "A", lo = { 0, 1.1, 0 }, fov = 48, e = "hold" },
	{ t = 1.60, pos = { -2.2, 2.5, 2.2 }, follow = "A", lo = { 0, 1.1, 0 }, fov = 45, e = "quadOut" },
	-- saluto: dal basso, di tre quarti
	{ t = 1.62, pos = { 9.0, 1.2, 5.0 }, look = { 0.3, 5.8, 14 }, fov = 62, e = "hold" },
	{ t = 2.08, pos = { 8.4, 1.3, 5.6 }, look = { 0.3, 5.8, 14 }, fov = 59, e = "sineInOut" },
	-- in guardia, da dietro la spalla: sparisce davanti a noi
	{ t = 2.10, pos = { 5.0, 5.6, 25.5 }, look = { 0, 2.4, 4 }, fov = 44, e = "hold" },
	{ t = 2.44, pos = { 4.6, 5.4, 25.0 }, look = { 0, 2.4, 4 }, fov = 41, e = "quadOut" },
	-- il bersaglio, solo, si guarda attorno
	{ t = 2.45, pos = { 8.0, 3.2, 13.0 }, follow = "T", lo = { 0, 0.4, 0 }, fov = 44, e = "hold" },
	{ t = 2.70, pos = { 7.5, 3.2, 12.4 }, follow = "T", lo = { 0, 0.4, 0 }, fov = 41 },
	-- colpo 1: di lato, campo largo
	{ t = 2.71, pos = { 13.5, 2.4, -2.0 }, look = { 0, 2.7, -3.4 }, fov = 52, e = "hold" },
	{ t = 2.97, pos = { 13.5, 2.4, -2.0 }, look = { 0, 2.7, -3.4 }, fov = 50 },
	-- colpo 2: dall'alto, da dietro a sinistra, camera inclinata
	{ t = 2.975, pos = { -13, 9.0, -4.0 }, look = { -2.2, 2.2, 1.2 }, fov = 50, roll = 30, e = "hold" },
	{ t = 3.17, pos = { -13, 9.0, -4.0 }, look = { -2.2, 2.2, 1.2 }, fov = 49, roll = 30 },
	-- colpo 3: raso terra, dall'altro lato
	{ t = 3.175, pos = { -4.7, 0.9, 12.0 }, look = { 2.4, 2.4, 1.4 }, fov = 50, roll = -18, e = "hold" },
	{ t = 3.33, pos = { -4.7, 0.9, 12.0 }, look = { 2.4, 2.4, 1.4 }, fov = 49, roll = -18 },
	-- colpo 4: da dietro al bersaglio
	{ t = 3.335, pos = { -4.5, 3.6, -17 }, look = { -2.4, 2.6, -1.5 }, fov = 48, roll = -26, e = "hold" },
	{ t = 3.45, pos = { -4.5, 3.6, -17 }, look = { -2.4, 2.6, -1.5 }, fov = 47, roll = -26 },
	-- colpo 5: a piombo
	{ t = 3.455, pos = { 3.2, 20, -1.0 }, look = { 2.6, 0, -1.6 }, fov = 50, roll = 60, e = "hold" },
	{ t = 3.55, pos = { 3.2, 20, -1.0 }, look = { 2.6, 0, -1.6 }, fov = 49, roll = 60 },
	-- colpo 6: lui in primo piano, il bersaglio dietro
	{ t = 3.555, pos = { 3.0, 1.6, 17.5 }, look = { 0, 3.0, 4 }, fov = 46, roll = 10, e = "hold" },
	{ t = 3.69, pos = { 3.0, 1.6, 17.5 }, look = { 0, 3.0, 4 }, fov = 44, roll = 10 },
	-- la gabbia: giro largo
	{ t = 3.70, pos = { 12, 5.0, 13 }, follow = "T", lo = { 0, 0.6, 0 }, fov = 58, e = "hold" },
	{ t = 4.48, pos = { -5, 8.5, 16.5 }, follow = "T", lo = { 0, 0.6, 0 }, fov = 54, e = "sineInOut" },
	-- lui cammina via, la gabbia sullo sfondo
	{ t = 4.50, pos = { -6.5, 1.2, 31.0 }, follow = "A", lo = { 0, 0.9, 0 }, fov = 41, e = "hold" },
	{ t = 5.40, pos = { -5.8, 1.4, 32.0 }, follow = "A", lo = { 0, 0.9, 0 }, fov = 39, e = "sineInOut" },
	-- punta a terra ... punta al cielo
	{ t = 5.42, pos = { 8.6, 1.7, 29.4 }, follow = "A", lo = { 0, 0.2, 0 }, fov = 42, e = "hold" },
	{ t = 5.88, pos = { 8.4, 1.5, 29.6 }, follow = "A", lo = { 0, 0.2, 0 }, fov = 40 },
	{ t = 6.10, pos = { 8.2, 1.0, 29.8 }, look = { 0, 6.8, 17.5 }, fov = 57, e = "cubicIn" },
	{ t = 6.19, pos = { 8.2, 1.0, 29.8 }, look = { 0, 7.1, 17.5 }, fov = 55 },
	-- da sotto il bersaglio, verso il sigillo
	{ t = 6.20, pos = { 9.5, 1.0, 12 }, look = { 0, 14.5, 0 }, fov = 78, roll = -8, e = "hold" },
	{ t = 6.58, pos = { 8.5, 1.0, 11 }, look = { 0, 17, 0 }, fov = 75, roll = -4, e = "sineInOut" },
	-- campo lungo, fermo: il giudizio
	{ t = 6.60, pos = { -18, 3.6, 30 }, look = { 0, 10.5, 7 }, fov = 62, e = "hold" },
	{ t = 7.60, pos = { -18, 3.6, 30 }, look = { 0, 10.5, 7 }, fov = 62 },
	-- il bersaglio a terra, fumante
	{ t = 7.62, pos = { 8.6, 8.0, 9.6 }, look = { 0, 0.6, 0.4 }, fov = 42, e = "hold" },
	{ t = 8.22, pos = { 7.8, 8.6, 10.2 }, look = { 0, 0.6, 0.4 }, fov = 39, e = "sineInOut" },
	-- si volta
	{ t = 8.24, pos = { -7.0, 2.8, 31.0 }, follow = "A", lo = { 0, 0.6, 0 }, fov = 44, e = "hold" },
	{ t = 9.40, pos = { -6.2, 3.0, 31.8 }, follow = "A", lo = { 0, 0.6, 0 }, fov = 41, e = "sineInOut" },
	{ t = B.finish, pos = { -6.2, 3.0, 31.8 }, follow = "A", lo = { 0, 0.6, 0 }, fov = 41 },
}

---------------------------------------------------------------------
-- EVENTI  (ordinati per tempo). "impact" = sequenza di impact frames (+ hitstop)
-- I "hit" sommano a 1: sei colpi da 0.06, la gabbia 0.14, il fulmine 0.5.
---------------------------------------------------------------------
local ev = {
	{ t = 0.02, name = "stormStart" },
	{ t = B.orb, name = "orbForm" },
	{ t = B.grasp, name = "orbGrasp" },
	{ t = B.draw, name = "swordDraw", impact = "draw" },
	{ t = 1.17, name = "trailOn" },
	{ t = 1.46, name = "trailOff" },
	{ t = B.salute, name = "salute" },
	{ t = B.rumble, name = "rumble" },
	{ t = 2.24, name = "gardeSpark" },
	{ t = 2.34, name = "glint", size = 5, pitch = 2.1 },
	{ t = B.vanish, name = "vanish" },
}
for i = 1, 6 do
	table.insert(ev, { t = s[i], name = "strike", index = i, impact = "s" .. i, hit = 0.06 })
	table.insert(ev, { t = s[i] + 0.07, name = "vanish" })
end
local ev2 = {
	{ t = 3.70, name = "cageOn" },
	{ t = B.cage, name = "cageShock", impact = "cage", hit = 0.14 },
	{ t = 4.15, name = "cagePulse" },
	{ t = B.walk, name = "appearWalk" },
	{ t = 4.55, name = "cagePulse" },
	{ t = 4.64, name = "tipSparks" },
	{ t = 4.86, name = "tipSparks" },
	{ t = 4.95, name = "cagePulse" },
	{ t = 5.08, name = "tipSparks" },
	{ t = 5.30, name = "tipSparks" },
	{ t = 5.35, name = "cagePulse" },
	{ t = 5.57, name = "pointTap" },
	{ t = 5.62, name = "cloudsGather" },
	{ t = 5.75, name = "cagePulse" },
	{ t = 5.98, name = "trailOn" },
	{ t = B.raise, name = "skyPoint", impact = "raise" },
	{ t = 6.18, name = "trailOff" },
	{ t = B.sigil, name = "skySigil" },
	{ t = 6.55, name = "skyCharge" },
	{ t = B.leader, name = "leader" },
	{ t = B.judge, name = "judgement", impact = "judge", hit = 0.5 },
	{ t = 7.12, name = "afterBolt", k = 1 },
	{ t = 7.26, name = "afterBolt", k = 2 },
	{ t = B.smoke, name = "smoke" },
	{ t = 7.88, name = "twitch" },
	{ t = 8.18, name = "twitch" },
	{ t = 8.37, name = "trailOn" },
	{ t = B.flick, name = "flick" },
	{ t = 8.54, name = "trailOff" },
	{ t = 8.60, name = "gradeReset", dur = 1.2 },
	{ t = 8.90, name = "bladeArcs" },
	{ t = 9.00, name = "cloudsClear" },
	{ t = 9.12, name = "bladeArcs" },
	{ t = 9.32, name = "bladeArcs" },
	{ t = B.dissolve, name = "swordDissolve" },
	{ t = B.release, name = "cameraRelease" },
}
for i = 1, #ev2 do
	table.insert(ev, ev2[i])
end
M.Events = ev

---------------------------------------------------------------------
-- IMPACT FRAMES - disegnati a mano, un frame alla volta (campi: vedi ImpactFrames).
-- Stile "alta tensione": nero pieno con crepe gialle che sembrano fulmini, figure in
-- negativo (bianche o gialle su nero, come una radiografia), stacchi da un tick.
-- I sei colpi sono cortissimi e tutti diversi; gabbia, cielo e giudizio sono tavole lunghe.
---------------------------------------------------------------------
local Seq = {}

-- lo stocco esce dal globo (nessun danno: e' solo il lampo)
Seq.draw = {
	focus = "A",
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = { { 0.05, -0.1, 32, 2.6, 0.05, "white" } },
		cracks = { n = 6, seed = 3, len = 0.4, w = 0.01, col = "edge", r0 = 0.05 },
		cam = { dx = 0.2, dy = 0.1, zoom = 1.1, roll = 3 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.3,
		ink = { { 0.05, -0.1, 32, 2.8, 0.05, "ink", 4 } },
		lines = { angle = 32, n = 22, seed = 2, w = 0.006, col = "ink", gap = 0.22, len = 1.3 },
		splat = { { -0.2, 0.05, 0.02, "ink", 6 } },
		cam = { dx = -0.15, dy = -0.1, zoom = 1.14, roll = -2 },
	},
	{
		n = 2, bg = "black", fig = "edge", out = "white",
		cracks = { n = 9, seed = 5, len = 0.7, w = 0.012, col = "white", r0 = 0.1 },
		cam = { dx = 0.1, dy = 0.05, zoom = 1.08, roll = 1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.25 }, cam = { dx = 0, dy = 0, zoom = 1.03, roll = 0 } },
}

-- colpo 1: affondo, una riga orizzontale
Seq.s1 = {
	focus = "T",
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, 0, 0, 3.6, 0.03, "white" } },
		cam = { dx = 0.4, dy = 0, zoom = 1.12, roll = -1 },
	},
	{
		n = 2, bg = "white", fig = "black",
		streaks = { { 0, 0, 0, 3.6, 0.012, "black" } },
		cracks = { n = 5, seed = 11, len = 0.5, w = 0.012, col = "black", r0 = 0.04 },
		cam = { dx = -0.3, dy = 0.05, zoom = 1.16, roll = 2 },
	},
	{
		n = 2, bg = "black", fig = "edge", out = "white",
		cracks = { n = 7, seed = 12, len = 0.75, w = 0.014, col = "edge", r0 = 0.06 },
		blobs = { { 0, 0, 0.05, "white" } },
		cam = { dx = 0.15, dy = -0.05, zoom = 1.1, roll = -1 },
	},
	{ n = 1, bg = "tone", flash = { "edge", 0.22 } },
}

-- colpo 2: taglio che sale
Seq.s2 = {
	focus = "T",
	{
		n = 1, bg = "white", fig = "black",
		ink = { { 0, 0, -46, 3.0, 0.07, "black", 21 } },
		cam = { dx = -0.3, dy = 0.3, zoom = 1.14, roll = 4 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, 0, -46, 3.4, 0.02, "edge" } },
		cracks = { n = 6, seed = 22, len = 0.6, w = 0.012, col = "edge", r0 = 0.05 },
		cam = { dx = 0.25, dy = -0.2, zoom = 1.1, roll = -3 },
	},
	{ n = 1, bg = "tone", flash = { "white", 0.2 } },
}

-- colpo 3: spazzata bassa
Seq.s3 = {
	focus = "T",
	{
		n = 1, bg = "black", fig = "white",
		streaks = { { 0, 0.12, 8, 3.6, 0.06, "white" }, { 0, 0.16, 8, 3.2, 0.012, "edge" } },
		cam = { dx = 0.35, dy = 0.2, zoom = 1.14, roll = -4 },
	},
	{
		n = 1, bg = "white", fig = "black",
		rays = { n = 14, seed = 31, r0 = 0.28, r1 = 1.6, w = 0.018, col = "black" },
		cam = { dx = -0.25, dy = -0.1, zoom = 1.1, roll = 2 },
	},
	{
		n = 2, bg = "black", fig = "edge", out = "white",
		cracks = { n = 6, seed = 32, len = 0.65, w = 0.013, col = "white", r0 = 0.05 },
		cam = { dx = 0.1, dy = 0.05, zoom = 1.06, roll = -1 },
	},
}

-- colpo 4: rovescio
Seq.s4 = {
	focus = "T",
	{
		n = 1, bg = "white", fig = "black",
		streaks = { { 0, 0, 24, 3.4, 0.05, "black" } },
		hatch = { { 0.5, 0.28, 0.4, 0.2, 24, 8, 41, "black", 0.005 } },
		cam = { dx = -0.35, dy = -0.15, zoom = 1.16, roll = -5 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		streaks = { { 0, 0, 24, 3.6, 0.025, "hot" } },
		blobs = { { 0, 0, 0.06, "white" } },
		cam = { dx = 0.3, dy = 0.1, zoom = 1.12, roll = 3 },
	},
	{
		n = 2, bg = "black", fig = "edge", out = "white",
		cracks = { n = 8, seed = 42, len = 0.7, w = 0.012, col = "edge", r0 = 0.06 },
		cam = { dx = -0.1, dy = 0, zoom = 1.06, roll = -1 },
	},
}

-- colpo 5: stoccata all'indietro, vista a piombo
Seq.s5 = {
	focus = "T",
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rings = { { 0, 0, 0.2, 0.012, "edge" }, { 0, 0, 0.34, 0.005, "white" } },
		streaks = { { 0, 0, -78, 3.2, 0.03, "white" } },
		cam = { dx = 0, dy = -0.3, zoom = 1.18, roll = 6 },
	},
	{
		n = 2, bg = "white", fig = "black",
		streaks = { { 0, 0, -78, 3.4, 0.012, "black" } },
		cracks = { n = 7, seed = 51, len = 0.6, w = 0.012, col = "black", r0 = 0.05 },
		cam = { dx = 0.2, dy = 0.2, zoom = 1.1, roll = -3 },
	},
	{ n = 1, bg = "black", fig = "edge", out = "white", blobs = { { 0, 0, 0.07, "white" } } },
}

-- colpo 6: l'ultimo, tutti e sei i tagli insieme
Seq.s6 = {
	focus = "T",
	{
		n = 1, bg = "white", fig = "black",
		streaks = { { 0, 0, 62, 3.4, 0.05, "black" } },
		cam = { dx = 0.3, dy = -0.3, zoom = 1.16, roll = 5 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		ink = { { 0, 0, 0, 3.4, 0.022, "ink", 1 }, { 0, 0, -46, 3.4, 0.022, "ink", 2 }, { 0, 0.02, 8, 3.4, 0.022, "ink", 3 }, { 0, 0, 24, 3.4, 0.022, "ink", 4 }, { 0, 0, -78, 3.4, 0.022, "ink", 5 }, { 0, 0, 62, 3.4, 0.022, "ink", 6 } },
		cam = { dx = -0.2, dy = 0.2, zoom = 1.12, roll = -3 },
	},
	{
		n = 2, bg = "black", fig = "edge", out = "white",
		cracks = { n = 10, seed = 62, len = 0.8, w = 0.014, col = "edge", r0 = 0.06 },
		blobs = { { 0, 0, 0.08, "white" } },
		cam = { dx = 0.1, dy = -0.1, zoom = 1.08, roll = 1 },
	},
	{ n = 1, bg = "tone", flash = { "edge", 0.3 } },
}

-- la gabbia si chiude
Seq.cage = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		rings = { { 0, 0, 0.34, 0.012, "edge" } },
		cracks = { n = 6, seed = 71, len = 0.34, w = 0.012, col = "edge", r0 = 0.04 },
		cam = { dx = 0, dy = 0, zoom = 1.1, roll = 0 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rings = { { 0, 0, 0.34, 0.014, "black" } },
		streaks = { { 0, -0.17, 0, 0.62, 0.012, "black" }, { 0, 0.17, 0, 0.62, 0.012, "black" }, { -0.15, -0.085, 60, 0.62, 0.012, "black" }, { 0.15, 0.085, 60, 0.62, 0.012, "black" }, { 0.15, -0.085, -60, 0.62, 0.012, "black" }, { -0.15, 0.085, -60, 0.62, 0.012, "black" } },
		cam = { dx = 0.2, dy = 0.1, zoom = 1.16, roll = 3 },
	},
	{
		-- tavola a china: la stella a sei punte attorno alla figura
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		rings = { { 0, 0, 0.36, 0.01, "ink" }, { 0, 0, 0.4, 0.004, "ink", 20, 250 } },
		ink = { { 0, -0.17, 0, 0.7, 0.02, "ink", 1 }, { 0, 0.17, 0, 0.7, 0.02, "ink", 2 }, { -0.15, -0.085, 60, 0.7, 0.02, "ink", 3 }, { 0.15, 0.085, 60, 0.7, 0.02, "ink", 4 }, { 0.15, -0.085, -60, 0.7, 0.02, "ink", 5 }, { -0.15, 0.085, -60, 0.7, 0.02, "ink", 6 } },
		hatch = { { -0.62, 0.3, 0.4, 0.26, 50, 11, 72, "ink", 0.005 }, { 0.62, -0.3, 0.4, 0.26, 50, 11, 73, "ink", 0.005 } },
		splat = { { 0.3, 0.26, 0.02, "ink", 7 } },
		cam = { dx = -0.2, dy = -0.1, zoom = 1.2, roll = -3 },
	},
	{
		n = 1, bg = "black", fig = "edge", out = "white",
		cracks = { n = 9, seed = 74, len = 0.9, w = 0.016, col = "white", r0 = 0.08 },
		cam = { dx = 0.3, dy = 0.1, zoom = 1.22, roll = 4 },
	},
	{
		n = 3, bg = "white", fig = "black", boil = 1.2,
		rays = { n = 40, seed = 75, r0 = 0.36, r1 = 1.8, w = 0.012, col = "black" },
		dots = { { 0.6, 0.32, 0.6, 0.36, 0, 0.05, 0.015, "black" }, { -0.6, -0.32, 0.6, 0.36, 180, 0.05, 0.015, "black" } },
		cam = { dx = -0.15, dy = 0.1, zoom = 1.14, roll = -2 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "hot",
		cracks = { n = 12, seed = 76, len = 0.6, w = 0.012, col = "edge", r0 = 0.1 },
		cam = { dx = 0.1, dy = -0.05, zoom = 1.08, roll = 1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.3 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
}

-- lo stocco al cielo (nessun danno: e' la chiamata)
Seq.raise = {
	focus = "A",
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, -0.5, 90, 2.6, 0.02, "white" } },
		cam = { dx = 0, dy = 0.3, zoom = 1.1, roll = 0 },
	},
	{
		-- tavola a china: una riga dritta verso il cielo
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.3,
		lines = { angle = 90, n = 30, seed = 81, w = 0.007, col = "ink", gap = 0.16, len = 1.4 },
		ink = { { 0, -0.6, 90, 2.2, 0.03, "ink", 82 } },
		hatch = { { -0.6, 0.3, 0.36, 0.5, 70, 12, 83, "ink", 0.005 }, { 0.6, 0.3, 0.36, 0.5, -70, 12, 84, "ink", 0.005 } },
		cam = { dx = 0.1, dy = 0.6, zoom = 1.16, roll = 2 },
	},
	{
		n = 1, bg = "white", fig = "black",
		rays = { n = 26, seed = 85, r0 = 0.3, r1 = 1.8, w = 0.016, col = "black" },
		cam = { dx = -0.1, dy = 0.4, zoom = 1.12, roll = -2 },
	},
	{
		n = 3, bg = "black", fig = "edge", out = "white", boil = 1.2,
		streaks = { { 0, -0.5, 90, 2.8, 0.035, "edge" }, { 0, -0.5, 90, 2.8, 0.01, "white" } },
		cracks = { n = 7, seed = 86, len = 0.5, w = 0.01, col = "edge", r0 = 0.12 },
		cam = { dx = 0, dy = 0.5, zoom = 1.14, roll = 1 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.25 }, cam = { dx = 0, dy = 0.2, zoom = 1.06, roll = 0 } },
	{ n = 2, bg = "tone", flash = { "white", 0.1 } },
}

-- il giudizio
Seq.judge = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		streaks = { { 0, -0.3, 90, 3.6, 0.1, "black" } },
		cam = { dx = 0, dy = 0.4, zoom = 1.16, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		ink = { { 0, -0.3, 90, 3.8, 0.24, "white", 91 } },
		streaks = { { -0.16, -0.3, 90, 3.8, 0.02, "edge" }, { 0.16, -0.3, 90, 3.8, 0.02, "edge" } },
		cam = { dx = 0.15, dy = -0.6, zoom = 1.24, roll = 2 },
	},
	{
		-- tavola a china: la colonna che cade, il terreno che si spacca
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.6,
		lines = { angle = 90, n = 40, seed = 92, w = 0.009, col = "ink", gap = 0.14, len = 1.6 },
		ink = { { 0, -0.34, 90, 3.4, 0.12, "ink", 93 } },
		cracks = { n = 7, seed = 94, len = 0.55, w = 0.014, col = "ink", r0 = 0.06 },
		hatch = { { -0.64, 0.05, 0.36, 0.7, 64, 16, 95, "ink", 0.005 }, { 0.64, 0.05, 0.36, 0.7, -64, 16, 96, "ink", 0.005 } },
		cam = { dx = -0.25, dy = 0.5, zoom = 1.22, roll = -3 },
	},
	{
		n = 1, bg = "black", fig = "edge", out = "white",
		cracks = { n = 10, seed = 97, len = 1.0, w = 0.02, col = "white", r0 = 0.08 },
		cam = { dx = 0.3, dy = 0.3, zoom = 1.26, roll = 4 },
	},
	{
		n = 1, bg = "white", fig = "black",
		cracks = { n = 10, seed = 98, len = 1.0, w = 0.02, col = "black", r0 = 0.08 },
		cam = { dx = -0.3, dy = -0.2, zoom = 1.24, roll = -4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		cracks = { n = 12, seed = 99, len = 1.1, w = 0.018, col = "edge", r0 = 0.08 },
		cam = { dx = 0.2, dy = 0.4, zoom = 1.28, roll = 3 },
	},
	{
		-- il kanji: targa gialla, segno nero, tenuto abbastanza da leggerlo
		n = 5, bg = "white", fig = "black", boil = 1.4,
		rays = { n = 16, seed = 100, r0 = 0.24, r1 = 1.9, w = 0.04, col = "black" },
		rects = { { 0.36, -0.16, 0.5, 0.5, 6, "black", 1 }, { 0.36, -0.16, 0.45, 0.45, 6, "edge", 1 } },
		glyph = { "雷", 0.36, -0.16, 0.38, 6, "black" },
		cam = { dx = 0.3, dy = -0.1, zoom = 1.22, roll = 4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		streaks = { { 0, -0.3, 90, 3.8, 0.14, "white" } },
		glyph = { "雷", 0.35, -0.15, 0.44, 6, "edge" },
		cam = { dx = -0.4, dy = 0.3, zoom = 1.26, roll = -5 },
	},
	{
		-- il frame piu' pesante: la macchia e le crepe
		n = 3, bg = "white", fig = "black", boil = 1.5,
		rays = { n = 22, seed = 101, r0 = 0.3, r1 = 2.0, w = 0.05, col = "black" },
		splat = { { 0, 0.02, 0.18, "black", 102 }, { 0.34, -0.2, 0.04, "black", 3 }, { -0.3, 0.2, 0.05, "black", 4 } },
		cracks = { n = 9, seed = 103, len = 0.9, w = 0.02, col = "black", r0 = 0.18 },
		cam = { dx = -0.5, dy = 0.4, zoom = 1.34, roll = -6 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rays = { n = 50, seed = 104, r0 = 0.26, r1 = 2.0, w = 0.01, col = "white" },
		rings = { { 0, 0, 0.3, 0.014, "white" }, { 0, 0, 0.46, 0.006, "edge" } },
		blobs = { { 0, 0, 0.2, "white" } },
		cam = { dx = 0.3, dy = -0.3, zoom = 1.3, roll = 4 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.2,
		rays = { n = 60, seed = 105, r0 = 0.5, r1 = 2.0, w = 0.009, col = "ink" },
		dots = { { 0.56, 0.3, 0.7, 0.4, 0, 0.05, 0.016, "ink" }, { -0.56, -0.3, 0.7, 0.4, 180, 0.05, 0.016, "ink" } },
		streaks = { { 0, 0.3, 2, 2.8, 0.018, "ink" }, { 0.2, 0.34, -5, 1.4, 0.01, "ink" } },
		cam = { dx = -0.2, dy = 0.2, zoom = 1.18, roll = -3 },
	},
	{
		n = 2, bg = "black", fig = "white", flash = { "edge", 0.25 },
		cracks = { n = 8, seed = 106, len = 0.8, w = 0.012, col = "edge", r0 = 0.3 },
		cam = { dx = 0.1, dy = -0.1, zoom = 1.12, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.7 }, cam = { dx = -0.05, dy = 0.05, zoom = 1.08, roll = -1 } },
	{ n = 2, bg = "tone", flash = { "edge", 0.4 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
	{ n = 3, bg = "tone", flash = { "white", 0.2 } },
}

M.Impact = Seq

return Kit.finalize(M)
