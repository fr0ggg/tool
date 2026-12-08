--[[
	MOSSA: "Lama dell'Eclissi"
	Dati puri: pose, spostamenti, camera, eventi, impact frames. Niente API Roblox.
	Le convenzioni (stage, pose, tempi) sono spiegate in MoveKit.
]]

local Kit = require(script.Parent.Parent.MoveKit)
local A = Kit.poses("A")
local T = Kit.poses("T")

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

-- posizioni chiave nello stage
Choreography.StartZ = 14
local START = { 0, 0, 14 }
local AIR = { 0, 16.8, 0 } -- dove resta sospeso il bersaglio
Choreography.AirPoint = AIR
Choreography.EclipsePoint = { 0, 34, -46 }
Choreography.EndAttacker = { -1.5, 0, -10 }
Choreography.EndTarget = { 0, 0, 1.4 }


---------------------------------------------------------------------
-- TRACCE POSE
---------------------------------------------------------------------
local fl = B.flurry

-- le pose con il loro nome (comodo per provarle una a una)
Choreography.PoseLibrary = { A = A, T = T }
Choreography.Sword = { style = "longsword" }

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
	{ t = 6.41, p = A.landRise, e = "quadIn" },
	{ t = 6.62, p = A.chargeUp, e = "quadOut" },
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
local nearestAngle = Kit.nearestAngle
local faceYaw = Kit.faceYaw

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
	{ t = 6.65, pos = { 0, 1.0, 0.65 }, rot = { 45, 540, 0 }, e = "quadIn" },
	{ t = 6.95, pos = { 0, 0, 0.6 }, rot = { 0, 540, 0 }, e = "quadOut" },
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
Choreography.Events = ev

---------------------------------------------------------------------
-- IMPACT FRAMES - disegnati a mano, un frame alla volta.
--
-- Ogni sequenza e' una lista di frame. Ogni frame dura "n" tick (1 tick = 1/60 s)
-- e descrive ESATTAMENTE cosa si vede in quell'istante (vedi ImpactFrames per i campi).
-- I frame "tavola di manga" (carta + china + tratteggio) durano 3-5 tick e hanno il
-- tratto che trema (boil): sono quelli che si riescono a leggere.
---------------------------------------------------------------------
local Seq = {}

---------------------------------------------------------------------
-- 1) Primo colpo: lo scatto che attraversa il bersaglio
---------------------------------------------------------------------
Seq.dash = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 26, seed = 11, r0 = 0.17, r1 = 1.7, w = 0.030, col = "black" },
		streaks = { { 0, 0, -7, 2.8, 0.055, "black" } },
		cam = { dx = 0, dy = 0, zoom = 1.14, roll = -2 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rays = { n = 14, seed = 12, r0 = 0.34, r1 = 1.7, w = 0.020, col = "white" },
		ink = { { 0.02, 0, -7, 3.3, 0.13, "white", 3 } },
		streaks = { { 0, -0.01, -7, 3.4, 0.02, "edge" } },
		cam = { dx = 0.5, dy = 0.1, zoom = 1.2, roll = -4 },
	},
	{
		-- tavola di manga: carta, china, linee di velocita' (tenuta 4 tick: il tratto trema)
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.3,
		lines = { angle = -7, n = 34, seed = 5, w = 0.007, col = "ink", gap = 0.16, len = 1.7 },
		ink = { { -0.04, 0.005, -7, 3.0, 0.07, "ink", 8 } },
		hatch = { { -0.55, 0.3, 0.55, 0.28, 38, 13, 2, "ink", 0.005 }, { 0.6, -0.3, 0.4, 0.2, 38, 9, 6, "ink", 0.005 } },
		splat = { { 0.26, -0.05, 0.022, "ink", 4 } },
		cam = { dx = -0.3, dy = -0.06, zoom = 1.22, roll = 2 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		streaks = { { -0.03, 0, -7, 3.4, 0.035, "hot" } },
		blobs = { { 0.02, 0, 0.07, "white" }, { 0.3, -0.04, 0.02, "white" }, { -0.26, 0.05, 0.015, "white" } },
		cam = { dx = -0.45, dy = -0.1, zoom = 1.2, roll = 3 },
	},
	{
		n = 3, bg = "white", fig = "black",
		rays = { n = 40, seed = 13, r0 = 0.30, r1 = 1.7, w = 0.014, col = "black" },
		streaks = { { 0.05, 0.01, -7, 2.4, 0.02, "black" } },
		cam = { dx = 0.25, dy = 0.05, zoom = 1.1, roll = -1 },
	},
	{
		n = 2, bg = "tone", flash = { "edge", 0.28 },
		rays = { n = 18, seed = 14, r0 = 0.55, r1 = 1.7, w = 0.012, col = "white" },
		cam = { dx = -0.12, dy = 0, zoom = 1.05, roll = 0 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.12 } },
}

---------------------------------------------------------------------
-- 2) e 3) Colpi della combo
---------------------------------------------------------------------
Seq.light1 = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		rays = { n = 10, seed = 21, r0 = 0.30, r1 = 1.6, w = 0.018, col = "white" },
		ink = { { 0, 0, 52, 2.7, 0.10, "white", 12 } },
		cam = { dx = 0.3, dy = 0.3, zoom = 1.1, roll = 5 },
	},
	{
		n = 3, bg = "white", fig = "black", boil = 1.2,
		rays = { n = 30, seed = 22, r0 = 0.24, r1 = 1.6, w = 0.016, col = "black" },
		streaks = { { 0.02, -0.02, 52, 3.0, 0.03, "black" } },
		hatch = { { 0.42, 0.3, 0.4, 0.22, -38, 9, 3, "black", 0.005 } },
		cam = { dx = -0.2, dy = -0.2, zoom = 1.12, roll = -3 },
	},
	{
		n = 2, bg = "tone", flash = { "hot", 0.22 },
		streaks = { { 0.03, -0.03, 52, 3.2, 0.012, "white" } },
		cam = { dx = 0.1, dy = 0.1, zoom = 1.04, roll = 1 },
	},
}

Seq.light2 = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 16, seed = 23, r0 = 0.22, r1 = 1.6, w = 0.026, col = "black" },
		ink = { { 0, 0, -58, 2.8, 0.08, "black", 14 } },
		cam = { dx = -0.3, dy = 0.35, zoom = 1.12, roll = -5 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = { { -0.02, 0.02, -58, 3.2, 0.09, "white" }, { -0.02, 0.02, -58, 3.4, 0.02, "edge" } },
		blobs = { { 0, 0, 0.05, "white" } },
		cam = { dx = 0.25, dy = -0.25, zoom = 1.16, roll = 4 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.2,
		lines = { angle = -58, n = 26, seed = 9, w = 0.007, col = "ink", gap = 0.2, len = 1.4 },
		splat = { { -0.12, 0.2, 0.02, "ink", 5 } },
		cam = { dx = -0.1, dy = 0.1, zoom = 1.08, roll = -1 },
	},
	{
		n = 2, bg = "tone", flash = { "edge", 0.2 },
		streaks = { { -0.03, 0.03, -58, 3.2, 0.012, "white" } },
		cam = { dx = 0.05, dy = 0, zoom = 1.03, roll = 0 },
	},
}

---------------------------------------------------------------------
-- 4) Montante che lancia in aria
---------------------------------------------------------------------
Seq.launch = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 22, seed = 31, r0 = 0.20, r1 = 1.8, w = 0.034, col = "black" },
		streaks = { { 0, 0.1, 88, 3.2, 0.08, "black" } },
		cam = { dx = 0, dy = -0.4, zoom = 1.18, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		ink = { { 0, 0, 88, 3.4, 0.17, "white", 21 } },
		streaks = { { 0.04, 0, 88, 3.4, 0.03, "edge" } },
		cam = { dx = 0.2, dy = 0.6, zoom = 1.25, roll = 6 },
	},
	{
		-- il terreno si spacca: crepe a china che partono dai piedi
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.4,
		lines = { angle = 88, n = 30, seed = 7, w = 0.008, col = "ink", gap = 0.14, len = 1.3 },
		cracks = { n = 6, seed = 3, len = 0.5, w = 0.014, col = "ink", r0 = 0.05 },
		hatch = { { -0.5, 0.36, 0.5, 0.2, 20, 10, 5, "ink", 0.005 }, { 0.5, 0.36, 0.5, 0.2, -20, 10, 7, "ink", 0.005 } },
		cam = { dx = -0.3, dy = 0.9, zoom = 1.2, roll = -5 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rays = { n = 16, seed = 32, r0 = 0.40, r1 = 1.8, w = 0.020, col = "edge" },
		blobs = { { 0, -0.1, 0.09, "white" } },
		cam = { dx = 0.2, dy = 0.7, zoom = 1.2, roll = 4 },
	},
	{
		n = 3, bg = "white", fig = "black",
		rays = { n = 44, seed = 33, r0 = 0.32, r1 = 1.8, w = 0.012, col = "black" },
		streaks = { { 0, -0.2, 88, 2.6, 0.02, "black" } },
		cam = { dx = 0.1, dy = 0.5, zoom = 1.1, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.3 }, cam = { dx = 0, dy = 0.2, zoom = 1.04, roll = 0 } },
}

---------------------------------------------------------------------
-- 5) Raffica in aria: sei tagli, due/tre frame l'uno, tutti diversi
---------------------------------------------------------------------
Seq.f1 = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", streaks = { { 0, 0, 25, 3.2, 0.05, "black" } }, cam = { dx = 0.3, dy = 0.1, zoom = 1.1, roll = 3 } },
	{ n = 2, bg = "black", fig = "white", streaks = { { 0, 0, 25, 3.4, 0.02, "white" } }, rays = { n = 8, seed = 41, r0 = 0.3, r1 = 1.5, w = 0.014, col = "white" }, cam = { dx = -0.15, dy = -0.05, zoom = 1.06, roll = -1 } },
}

Seq.f2 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", ink = { { 0, 0, -40, 3.2, 0.09, "white", 42 } }, cam = { dx = -0.3, dy = 0.2, zoom = 1.1, roll = -4 } },
	{ n = 2, bg = "white", fig = "black", streaks = { { 0, 0, -40, 3.4, 0.02, "black" } }, rays = { n = 12, seed = 42, r0 = 0.28, r1 = 1.5, w = 0.016, col = "black" }, cam = { dx = 0.15, dy = -0.1, zoom = 1.06, roll = 2 } },
}

Seq.f3 = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", streaks = { { 0, 0, 70, 3.2, 0.05, "black" }, { 0, 0, 25, 3.0, 0.012, "black" } }, cam = { dx = 0.1, dy = 0.35, zoom = 1.12, roll = 5 } },
	{ n = 2, bg = "black", fig = "white", out = "hot", streaks = { { 0, 0, 70, 3.4, 0.025, "hot" } }, blobs = { { 0, 0, 0.05, "white" } }, cam = { dx = -0.1, dy = -0.15, zoom = 1.07, roll = -2 } },
}

Seq.f4 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", ink = { { 0, 0, -12, 3.4, 0.10, "white", 44 } }, streaks = { { 0, 0, -40, 3.0, 0.012, "white" } }, cam = { dx = -0.35, dy = 0, zoom = 1.12, roll = -3 } },
	{ n = 2, bg = "white", tint = "paper", fig = "ink", streaks = { { 0, 0, -12, 3.4, 0.02, "ink" } }, lines = { angle = -12, n = 22, seed = 44, w = 0.007, col = "ink", gap = 0.2 }, cam = { dx = 0.2, dy = 0.05, zoom = 1.07, roll = 1 } },
}

Seq.f5 = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", streaks = { { 0, 0, 48, 3.4, 0.06, "black" }, { 0, 0, 70, 3.0, 0.012, "black" }, { 0, 0, -12, 3.0, 0.012, "black" } }, cam = { dx = 0.3, dy = -0.25, zoom = 1.14, roll = 4 } },
	{ n = 2, bg = "black", fig = "white", out = "edge", streaks = { { 0, 0, 48, 3.4, 0.03, "edge" } }, rays = { n = 14, seed = 45, r0 = 0.3, r1 = 1.5, w = 0.014, col = "white" }, cam = { dx = -0.15, dy = 0.1, zoom = 1.08, roll = -2 } },
}

Seq.f6 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", ink = { { 0, 0, -75, 3.6, 0.12, "white", 46 } }, cam = { dx = 0, dy = -0.4, zoom = 1.16, roll = -6 } },
	{
		-- tutti e sei i tagli insieme, a china su carta
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		ink = { { 0, 0, -75, 3.4, 0.03, "ink", 1 }, { 0, 0, 25, 3.4, 0.03, "ink", 2 }, { 0, 0, -40, 3.4, 0.03, "ink", 3 }, { 0, 0, 70, 3.4, 0.03, "ink", 4 }, { 0, 0, -12, 3.4, 0.03, "ink", 5 }, { 0, 0, 48, 3.4, 0.03, "ink", 6 } },
		cam = { dx = 0.2, dy = 0.2, zoom = 1.12, roll = 3 },
	},
	{ n = 2, bg = "black", fig = "white", out = "hot", rays = { n = 28, seed = 46, r0 = 0.3, r1 = 1.6, w = 0.014, col = "hot" }, blobs = { { 0, 0, 0.08, "white" } }, cam = { dx = -0.1, dy = -0.1, zoom = 1.08, roll = -1 } },
}

---------------------------------------------------------------------
-- 6) Schianto dall'alto con la lama d'energia
---------------------------------------------------------------------
Seq.slam = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 20, seed = 51, r0 = 0.20, r1 = 1.9, w = 0.040, col = "black" },
		streaks = { { 0, 0, 90, 3.6, 0.09, "black" } },
		cam = { dx = 0, dy = 0.3, zoom = 1.2, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		ink = { { 0, 0, 90, 3.8, 0.22, "white", 51 } },
		streaks = { { -0.13, 0, 90, 3.8, 0.02, "edge" }, { 0.13, 0, 90, 3.8, 0.02, "edge" } },
		cam = { dx = 0.1, dy = -0.8, zoom = 1.28, roll = 2 },
	},
	{
		-- tavola a china: la lama enorme che cala, tratteggio ai lati
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.5,
		lines = { angle = 90, n = 40, seed = 52, w = 0.009, col = "ink", gap = 0.12, len = 1.5 },
		ink = { { 0, -0.1, 90, 3.6, 0.10, "ink", 53 } },
		hatch = { { -0.62, 0, 0.36, 0.7, 62, 16, 4, "ink", 0.005 }, { 0.62, 0, 0.36, 0.7, -62, 16, 9, "ink", 0.005 } },
		cam = { dx = -0.3, dy = 0.5, zoom = 1.24, roll = -4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		rays = { n = 24, seed = 52, r0 = 0.30, r1 = 1.9, w = 0.022, col = "hot" },
		blobs = { { 0, 0, 0.12, "white" } },
		cam = { dx = 0.3, dy = 0.6, zoom = 1.2, roll = 4 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 60, seed = 53, r0 = 0.28, r1 = 1.9, w = 0.010, col = "black" },
		cam = { dx = 0.3, dy = 0.6, zoom = 1.18, roll = 4 },
	},
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, 0, 90, 3.8, 0.03, "white" }, { 0, 0.3, 4, 2.6, 0.02, "white" }, { 0.1, 0.34, -9, 1.6, 0.012, "white" } },
		cam = { dx = -0.15, dy = -0.3, zoom = 1.14, roll = -2 },
	},
	{
		n = 3, bg = "white", fig = "black", boil = 1.2,
		rays = { n = 36, seed = 54, r0 = 0.40, r1 = 1.9, w = 0.016, col = "black" },
		cracks = { n = 8, seed = 6, len = 0.7, w = 0.016, col = "black", r0 = 0.06 },
		cam = { dx = 0.1, dy = 0.2, zoom = 1.1, roll = 1 },
	},
	{
		n = 2, bg = "tone", flash = { "edge", 0.35 },
		rays = { n = 20, seed = 55, r0 = 0.60, r1 = 1.9, w = 0.012, col = "white" },
		cam = { dx = -0.05, dy = -0.1, zoom = 1.05, roll = 0 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.15 } },
}

---------------------------------------------------------------------
-- 7) Il taglio "iai": una riga sola nel buio
---------------------------------------------------------------------
Seq.iai = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, 0, -2, 4.2, 0.012, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.05, roll = 0 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.2,
		lines = { angle = -2, n = 30, seed = 61, w = 0.006, col = "ink", gap = 0.1, len = 1.8 },
		ink = { { 0, 0, -2, 4.0, 0.06, "ink", 62 } },
		cam = { dx = 0.4, dy = 0, zoom = 1.1, roll = -1 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, 0, -2, 4.2, 0.10, "edge" }, { 0, 0, -2, 4.2, 0.03, "white" } },
		blobs = { { 0, 0, 0.06, "white" } },
		cam = { dx = -0.3, dy = 0.05, zoom = 1.12, roll = 2 },
	},
	{
		-- due bande nere stringono l'inquadratura sugli occhi: resta solo la riga
		n = 3, bg = "white", fig = "black",
		rects = { { 0, -0.5, 4, 0.62, -2, "black", 1 }, { 0, 0.5, 4, 0.62, -2, "black", 1 } },
		streaks = { { 0, 0, -2, 4.4, 0.02, "black" } },
		cam = { dx = 0.1, dy = 0, zoom = 1.3, roll = -1 },
	},
	{
		-- tutto nero, resta solo la riga: il silenzio prima del botto
		n = 5, bg = "black", fig = "black", out = "black", boil = 0.5,
		streaks = { { 0, 0, -2, 4.4, 0.016, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.08, roll = 0 },
	},
	{
		n = 3, bg = "tone", flash = { "dark", 0.4 },
		streaks = { { 0, 0, -2, 4.4, 0.008, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.03, roll = 0 },
	},
}

---------------------------------------------------------------------
-- 8) Colpo finale: i tagli ritardati esplodono tutti insieme
---------------------------------------------------------------------
Seq.final = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		ink = { { 0, 0, 35, 3.6, 0.08, "white", 71 } },
		cam = { dx = 0.2, dy = 0, zoom = 1.06, roll = 2 },
	},
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, 0, 35, 3.6, 0.03, "white" } },
		ink = { { 0, 0, -35, 3.6, 0.08, "white", 72 } },
		cam = { dx = -0.2, dy = 0.1, zoom = 1.1, roll = -2 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, 0, 35, 3.6, 0.02, "white" }, { 0, 0, -35, 3.6, 0.03, "white" }, { 0, 0, -10, 3.8, 0.06, "edge" } },
		ink = { { 0, 0, 80, 3.6, 0.08, "white", 73 } },
		cam = { dx = 0.15, dy = -0.15, zoom = 1.14, roll = 3 },
	},
	{
		-- tavola a china: tutti i tagli insieme, tenuta 4 tick
		n = 4, bg = "white", tint = "paper", fig = "ink", boil = 1.6,
		ink = { { 0, 0, 35, 3.6, 0.035, "ink", 1 }, { 0, 0, -35, 3.6, 0.035, "ink", 2 }, { 0, 0, 80, 3.6, 0.035, "ink", 3 }, { 0, 0, -10, 3.8, 0.035, "ink", 4 } },
		hatch = { { -0.6, -0.3, 0.5, 0.26, 35, 12, 3, "ink", 0.005 }, { 0.6, 0.3, 0.5, 0.26, 35, 12, 5, "ink", 0.005 } },
		splat = { { 0.14, 0.1, 0.03, "ink", 2 }, { -0.2, -0.12, 0.02, "ink", 9 } },
		cam = { dx = -0.3, dy = 0.2, zoom = 1.18, roll = -4 },
	},
	{
		-- il kanji: tenuto abbastanza da leggerlo, con il tratto che trema
		n = 5, bg = "white", fig = "black", boil = 1.4,
		rays = { n = 18, seed = 72, r0 = 0.22, r1 = 1.9, w = 0.040, col = "black" },
		rects = { { 0.34, -0.2, 0.5, 0.5, -8, "red", 1 } },
		glyph = { "斬", 0.34, -0.2, 0.42, -8, "white" },
		cam = { dx = 0.3, dy = -0.1, zoom = 1.22, roll = 4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		streaks = { { 0, 0, 35, 3.8, 0.11, "white" }, { 0, 0, -35, 3.8, 0.11, "white" } },
		glyph = { "斬", 0.33, -0.19, 0.46, -8, "hot" },
		cam = { dx = -0.4, dy = 0.3, zoom = 1.26, roll = -5 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rays = { n = 50, seed = 73, r0 = 0.24, r1 = 2.0, w = 0.010, col = "white" },
		rings = { { 0, 0, 0.32, 0.014, "white" }, { 0, 0, 0.46, 0.006, "edge" } },
		blobs = { { 0, 0, 0.2, "white" } },
		cam = { dx = 0.2, dy = -0.3, zoom = 1.3, roll = 3 },
	},
	{
		-- il frame piu' pesante di tutta la mossa
		n = 3, bg = "white", fig = "black", boil = 1.5,
		rays = { n = 24, seed = 74, r0 = 0.30, r1 = 2.0, w = 0.055, col = "black" },
		splat = { { 0, 0, 0.2, "black", 74 }, { 0.36, -0.2, 0.04, "black", 5 }, { -0.3, 0.24, 0.05, "black", 8 } },
		cracks = { n = 9, seed = 8, len = 0.8, w = 0.018, col = "black", r0 = 0.2 },
		cam = { dx = -0.5, dy = 0.4, zoom = 1.34, roll = -6 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rays = { n = 40, seed = 75, r0 = 0.34, r1 = 2.0, w = 0.018, col = "edge" },
		cam = { dx = 0.4, dy = -0.2, zoom = 1.26, roll = 5 },
	},
	{
		n = 3, bg = "white", tint = "paper", fig = "ink", boil = 1.2,
		rays = { n = 64, seed = 76, r0 = 0.50, r1 = 2.0, w = 0.009, col = "ink" },
		dots = { { 0.55, 0.3, 0.7, 0.4, 0, 0.05, 0.016, "ink" }, { -0.55, -0.3, 0.7, 0.4, 180, 0.05, 0.016, "ink" } },
		streaks = { { 0, 0.34, 3, 2.8, 0.018, "ink" }, { -0.2, 0.38, -6, 1.4, 0.01, "ink" } },
		cam = { dx = -0.2, dy = 0.2, zoom = 1.18, roll = -3 },
	},
	{
		n = 2, bg = "black", fig = "white", flash = { "hot", 0.2 },
		rays = { n = 22, seed = 77, r0 = 0.5, r1 = 2.0, w = 0.02, col = "white" },
		cam = { dx = 0.1, dy = -0.1, zoom = 1.12, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.6 }, cam = { dx = -0.05, dy = 0.05, zoom = 1.08, roll = -1 } },
	{ n = 2, bg = "tone", flash = { "edge", 0.4 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
	{ n = 3, bg = "tone", flash = { "white", 0.2 } },
}


Choreography.Impact = Seq
Choreography.Id = "Eclipse"
Choreography.Name = "Lama dell'Eclissi"
Choreography.Button = "ECLISSE"

return Kit.finalize(Choreography)
