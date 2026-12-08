--[[
	BEHAVIORS: il comportamento unico di OGNI voce (una riga di dati in Shared/Comportamenti/*).

	Il motore ha:
	  - MOTION: movimenti procedurali per qualsiasi modello ancorato (anche quelli veri della Toolbox
	    in ServerStorage.ArenaIdeeModelli/<id>): si muove il pivot, il modello non viene ricostruito
	  - ACT: azioni componibili (proiettili, aree, scie, salti, cariche, raggi, colpi dal cielo,
	    vortici, cure, scudi, evocazioni, distributore che sputa oggetti...)
	  - un "adattatore" che trasforma la riga di dati in una firma (stesso formato di Server/Signatures),
	    cosi' le strade gia' esistenti (creatura, oggetto, cosa grande, arma, potere, struttura) la usano.

	Riga di dati (tutti i campi facoltativi):
	  mv   movimento (vedi MOTION)              t   nome della mossa (inglese, max 16 lettere)
	  a    azioni, a turno: { {"proj", d=6, n=3, ...}, {"nova", r=8, ...} }
	  p    passive: { {"trail", z="fire"} } (partono appena l'idea c'e')
	  e    ogni quanti secondi la mossa speciale  rg  entro quale distanza
	  c    colore degli effetti ("ff7a1e")        s   suono (chiave di Shared/Suoni) ; sp intonazione
	  g    etichette per le combo ("fire,wood")   w   per le armi: ogni quanti colpi parte l'azione
	Parametri comuni delle azioni: d danno, r raggio, n quanti, fx effetto ("fire"), sp velocita',
	  look aspetto del proiettile, t durata, z tipo di zona (fire/ice/poison/slip/glue/heal/coin/shock/water)

	Aggancio minimo: Signatures.get cade su Behaviors quando la parola non ha una firma fatta a mano,
	e Npc.offset aggiunge il movimento della voce (u.motion). Nessun file esistente cambia struttura.
]]

local Behaviors = {}
local G
local DATA = {}
Behaviors.DATA = DATA
Behaviors.count = 0
Behaviors.stats = {} -- danni per voce (test)
Behaviors.fired = {} -- azioni partite per voce (test)
Behaviors.acts = {} -- azioni usate (test)

local CAP = 70
local GRAV = 110
local V3 = Vector3.new
local UP = V3(0, 1, 0)

local function now()
	return G.now()
end

local function flat(v)
	local f = V3(v.X, 0, v.Z)
	if f.Magnitude < 0.01 then
		return V3(0, 0, -1)
	end
	return f.Unit
end

local function hex(s, def)
	if typeof(s) == "Color3" then
		return s
	end
	if type(s) ~= "string" or #s < 6 then
		return def or Color3.fromRGB(255, 255, 255)
	end
	local r = tonumber(string.sub(s, 1, 2), 16)
	local g = tonumber(string.sub(s, 3, 4), 16)
	local b = tonumber(string.sub(s, 5, 6), 16)
	if not (r and g and b) then
		return def or Color3.fromRGB(255, 255, 255)
	end
	return Color3.fromRGB(r, g, b)
end
Behaviors.hex = hex

local function fxset(s)
	if not s then
		return {}
	end
	return G.fxSet(s)
end

---------------------------------------------------------------------
-- dati
---------------------------------------------------------------------
local loaded = false
function Behaviors.load()
	if loaded then
		return
	end
	loaded = true
	local folder = G.Shared and G.Shared:FindFirstChild("Comportamenti")
	if not folder then
		return
	end
	for _, m in ipairs(folder:GetChildren()) do
		if m:IsA("ModuleScript") then
			local ok, t = pcall(require, m)
			if ok and type(t) == "table" then
				for id, e in pairs(t) do
					if type(e) == "table" then
						if not DATA[id] then
							Behaviors.count = Behaviors.count + 1
						end
						DATA[id] = e
					end
				end
			elseif not ok then
				G.report("comportamenti " .. m.Name, t)
			end
		end
	end
end

function Behaviors.entry(item)
	if not item then
		return nil
	end
	return DATA[item.id]
end

-- etichette per le combo: quelle della voce + elemento + comportamento + categoria
function Behaviors.tags(item)
	local out = {}
	if not item then
		return out
	end
	local e = DATA[item.id]
	if e and type(e.g) == "string" then
		for w in string.gmatch(e.g, "[^,%s]+") do
			out[w] = true
		end
	end
	if item.fx then
		for k, v in pairs(item.fx) do
			if v then
				out[k] = true
			end
		end
	end
	if item.kind then
		out["k:" .. item.kind] = true
	end
	if item.cat then
		out["cat:" .. string.lower(item.cat)] = true
	end
	if item.model then
		out["m:" .. item.model] = true
	end
	if item.mods then
		for _, m in pairs(item.mods) do
			if type(m) == "table" and m.id then
				out["mod:" .. m.id] = true
			end
		end
	end
	out[item.id] = true
	return out
end

---------------------------------------------------------------------
-- MOTION: movimenti procedurali (CFrame da aggiungere al pivot)
---------------------------------------------------------------------
local MOTION = {}
Behaviors.MOTION = MOTION
local sin, cos, abs, rad = math.sin, math.cos, math.abs, math.rad
local function A(p, y, r)
	return CFrame.Angles(p or 0, y or 0, r or 0)
end

-- ogni funzione: (u, t, h, mv, k) -> CFrame ; mv 0..1 quanto si muove, k = fase propria
MOTION.bob = function(u, t, h)
	return CFrame.new(0, sin(t * 2.4 + u.seed) * 0.06 * h, 0)
end
MOTION.hop = function(u, t, h, mv)
	local s = abs(sin(t * 5 + u.seed))
	local y = s * (0.35 * mv + 0.08) * h
	return CFrame.new(0, y, 0) * A(-rad(14) * cos(t * 5 + u.seed) * mv, 0, 0)
end
MOTION.bounce = function(u, t, h)
	local s = abs(sin(t * 4 + u.seed))
	return CFrame.new(0, s * 0.3 * h, 0) * A(0, 0, sin(t * 8) * rad(5))
end
MOTION.spin = function(u, t, h)
	return CFrame.new(0, sin(t * 3) * 0.05 * h, 0) * A(0, t * 6, 0)
end
MOTION.twirl = function(u, t, h)
	return CFrame.new(0, 0.1 * h + sin(t * 2) * 0.06 * h, 0) * A(0, t * 3, sin(t * 2) * rad(10))
end
MOTION.wobble = function(u, t, h)
	return A(sin(t * 7 + u.seed) * rad(7), 0, cos(t * 6 + u.seed) * rad(9))
end
MOTION.pulse = function(u, t, h)
	local s = sin(t * 6 + u.seed)
	return CFrame.new(0, (s > 0 and s * s or 0) * 0.12 * h, 0) * A(0, 0, s * rad(3))
end
MOTION.sway = function(u, t, h)
	return A(sin(t * 1.3 + u.seed) * rad(4), 0, sin(t * 1.7 + u.seed) * rad(7))
end
MOTION.waddle = function(u, t, h, mv)
	return CFrame.new(0, abs(sin(t * 7)) * 0.05 * h, 0) * A(0, sin(t * 7) * rad(8) * mv, sin(t * 7) * rad(14) * (0.3 + mv))
end
MOTION.scuttle = function(u, t, h, mv)
	return CFrame.new(sin(t * 18) * 0.04 * h * mv, abs(sin(t * 18)) * 0.03 * h, 0) * A(0, sin(t * 9) * rad(10) * mv, 0)
end
MOTION.gallop = function(u, t, h, mv)
	local s = sin(t * 9 + u.seed)
	return CFrame.new(0, abs(s) * 0.12 * h * mv, 0) * A(s * rad(9) * mv, 0, 0)
end
MOTION.stomp = function(u, t, h, mv)
	local s = sin(t * 3.2 + u.seed)
	return CFrame.new(0, math.max(0, s) * 0.06 * h * (0.4 + mv), 0) * A(0, 0, s * rad(5))
end
MOTION.slither = function(u, t, h, mv)
	return CFrame.new(sin(t * 5) * 0.08 * h, 0, 0) * A(0, sin(t * 5 + 1) * rad(22) * (0.3 + mv), 0)
end
MOTION.flap = function(u, t, h)
	return CFrame.new(0, sin(t * 10) * 0.08 * h + sin(t * 1.5) * 0.15 * h, 0) * A(sin(t * 10) * rad(4), 0, sin(t * 1.5) * rad(8))
end
MOTION.hover = function(u, t, h)
	return CFrame.new(0, sin(t * 1.8 + u.seed) * 0.12 * h, 0) * A(sin(t * 1.1) * rad(4), 0, cos(t * 1.3) * rad(4))
end
MOTION.drift = function(u, t, h)
	return CFrame.new(sin(t * 0.7) * 0.15 * h, sin(t * 1.4) * 0.1 * h, 0) * A(0, sin(t * 0.5) * rad(25), 0)
end
MOTION.float = function(u, t, h)
	return CFrame.new(0, sin(t * 1.5 + u.seed) * 0.12 * h, 0) * A(0, t * 0.8, 0)
end
MOTION.tilt = function(u, t, h)
	return A(sin(t * 2) * rad(6), 0, 0)
end
MOTION.jitter = function(u, t, h)
	local k = math.floor(t * 20)
	return CFrame.new(((k * 7) % 5 - 2) * 0.012 * h, ((k * 3) % 3) * 0.01 * h, 0) * A(0, ((k * 11) % 7 - 3) * rad(1.5), 0)
end
MOTION.march = function(u, t, h, mv)
	local s = sin(t * 8)
	return CFrame.new(0, abs(s) * 0.07 * h * mv, 0) * A(0, 0, s * rad(4) * mv)
end
MOTION.pounce = function(u, t, h, mv)
	local cyc = (t + u.seed) % 2.2
	local y = 0
	if cyc > 1.7 then
		local k = (cyc - 1.7) / 0.5
		y = sin(k * math.pi) * 0.4 * h
	end
	return CFrame.new(0, y, 0) * A(cyc < 1.7 and rad(6) or -rad(12), 0, 0)
end
MOTION.shake = function(u, t, h)
	return CFrame.new(sin(t * 40) * 0.015 * h, 0, 0) * A(0, 0, sin(t * 33) * rad(2))
end
MOTION.roll = function(u, t, h, mv)
	return CFrame.new(0, sin(t * 26) * 0.02 * h * mv, 0) * A(-(t * 4 * mv) % (math.pi * 2) * 0, 0, sin(t * 2) * rad(2))
end
MOTION.tumble = function(u, t, h)
	return CFrame.new(0, 0.5 * h, 0) * A(t * 5, 0, 0) * CFrame.new(0, -0.5 * h, 0)
end
MOTION.flip = function(u, t, h)
	local cyc = (t + u.seed) % 3
	local a = cyc > 2.4 and (cyc - 2.4) / 0.6 * math.pi * 2 or 0
	return CFrame.new(0, sin(math.min(1, (cyc > 2.4 and (cyc - 2.4) / 0.6 or 0)) * math.pi) * 0.5 * h, 0) * CFrame.new(0, 0.5 * h, 0) * A(-a, 0, 0) * CFrame.new(0, -0.5 * h, 0)
end
MOTION.glide = function(u, t, h)
	return CFrame.new(0, sin(t * 0.9) * 0.2 * h, 0) * A(-rad(8), 0, sin(t * 0.9) * rad(14))
end
MOTION.swim = function(u, t, h)
	return CFrame.new(0, sin(t * 2) * 0.1 * h, 0) * A(0, sin(t * 6) * rad(14), sin(t * 3) * rad(6))
end
MOTION.crawl = function(u, t, h, mv)
	return CFrame.new(0, abs(sin(t * 4)) * 0.03 * h, 0) * A(sin(t * 4) * rad(3) * mv, sin(t * 2) * rad(6), 0)
end
MOTION.rock = function(u, t, h)
	return CFrame.new(0, 0, 0) * A(sin(t * 2.2 + u.seed) * rad(12), 0, 0)
end
MOTION.orbit = function(u, t, h)
	return CFrame.new(cos(t * 1.6) * 0.2 * h, 0.15 * h + sin(t * 3.2) * 0.05 * h, sin(t * 1.6) * 0.2 * h) * A(0, -t * 1.6, 0)
end
MOTION.sink = function(u, t, h)
	local cyc = (t + u.seed) % 4
	local k = cyc < 1 and cyc or (cyc < 3 and 1 or 4 - cyc)
	return CFrame.new(0, -k * 0.25 * h, 0)
end
MOTION.peck = function(u, t, h)
	local cyc = (t * 2 + u.seed) % 1.4
	return A(cyc < 0.2 and rad(25) * sin(cyc / 0.2 * math.pi) or 0, 0, 0)
end
MOTION.strut = function(u, t, h, mv)
	return CFrame.new(0, abs(sin(t * 6)) * 0.05 * h, 0) * A(0, sin(t * 3) * rad(12), sin(t * 6) * rad(5) * (0.3 + mv))
end
MOTION.vibrate = function(u, t, h)
	return CFrame.new(sin(t * 60) * 0.01 * h, sin(t * 47) * 0.01 * h, 0)
end
MOTION.levitate = function(u, t, h)
	return CFrame.new(0, 0.2 * h + sin(t * 2) * 0.08 * h, 0) * A(0, sin(t * 0.6) * rad(30), 0)
end
MOTION.dance = function(u, t, h)
	return CFrame.new(sin(t * 4) * 0.06 * h, abs(sin(t * 8)) * 0.08 * h, 0) * A(0, sin(t * 2) * rad(40), sin(t * 4) * rad(10))
end
MOTION.creep = function(u, t, h, mv)
	return CFrame.new(0, -0.05 * h, 0) * A(rad(10), sin(t * 1.5) * rad(8), 0)
end
MOTION.zigzag = function(u, t, h)
	local k = ((t * 1.5) % 2 < 1) and 1 or -1
	return CFrame.new(k * 0.12 * h, 0, 0) * A(0, k * rad(20), 0)
end
MOTION.boil = function(u, t, h)
	return CFrame.new(0, abs(sin(t * 11)) * 0.04 * h + abs(sin(t * 7)) * 0.03 * h, 0) * A(sin(t * 13) * rad(3), 0, sin(t * 9) * rad(3))
end

-- movimenti che diventano "attivi" per un attimo durante una mossa (u.moveAnim)
local ACTIVE = {
	spin = function(u, k, h)
		return A(0, k * math.pi * 6, 0)
	end,
	leap = function(u, k, h)
		return A(-rad(25) * sin(k * math.pi), 0, 0)
	end,
	windup = function(u, k, h)
		return CFrame.new(0, -0.1 * h * sin(k * math.pi), 0) * A(rad(15) * sin(k * math.pi), 0, 0)
	end,
	shake = function(u, k, h)
		return CFrame.new(sin(k * 90) * 0.06 * h * (1 - k), 0, 0)
	end,
	grow = function(u, k, h)
		return CFrame.new(0, sin(k * math.pi) * 0.2 * h, 0)
	end,
	flipk = function(u, k, h)
		return CFrame.new(0, 0.5 * h, 0) * A(-k * math.pi * 2, 0, 0) * CFrame.new(0, -0.5 * h, 0)
	end,
	-- schiacciata: si abbassa di colpo e torna su con un rimbalzo
	squash = function(u, k, h)
		local s = k < 0.3 and (k / 0.3) or math.max(0, 1 - (k - 0.3) / 0.7)
		return CFrame.new(0, -0.12 * h * s + sin(k * math.pi * 3) * 0.03 * h * (1 - k), 0) * A(rad(6) * s, 0, 0)
	end,
	-- rinculo: indietro e su, poi torna (chi spara)
	recoil = function(u, k, h)
		local s = k < 0.15 and (k / 0.15) or math.max(0, 1 - (k - 0.15) / 0.85)
		return CFrame.new(0, 0.03 * h * s, 0.18 * h * s) * A(rad(14) * s, 0, 0)
	end,
	-- carica in avanti
	lunge = function(u, k, h)
		local s = k < 0.35 and (-0.4 * k / 0.35) or (k < 0.55 and ((k - 0.35) / 0.2) or math.max(0, 1 - (k - 0.55) / 0.45))
		return CFrame.new(0, 0, -0.3 * h * s) * A(-rad(12) * s, 0, 0)
	end,
	-- si impenna e ricade (ruggito, soffio, raggio)
	rear = function(u, k, h)
		local up = sin(math.min(1, k / 0.6) * math.pi)
		local hit = k > 0.6 and sin((k - 0.6) / 0.4 * math.pi) or 0
		return CFrame.new(0, 0.1 * h * up, 0) * A(rad(28) * up - rad(8) * hit, 0, 0)
	end,
	-- sale e sbatte giu' (onde d'urto)
	slam = function(u, k, h)
		local y = k < 0.55 and sin(k / 0.55 * math.pi * 0.5) or math.max(0, 1 - (k - 0.55) / 0.12)
		local shake = k > 0.67 and sin(k * 70) * 0.03 * h * (1 - k) or 0
		return CFrame.new(shake, 0.45 * h * y, 0) * A(-rad(10) * y, 0, 0)
	end,
	twist = function(u, k, h)
		return A(0, sin(k * math.pi * 2) * rad(50) * (1 - k), sin(k * math.pi * 4) * rad(8))
	end,
	nod = function(u, k, h)
		return A(rad(18) * sin(k * math.pi * 2) * (1 - k), 0, 0)
	end,
	wiggle = function(u, k, h)
		return A(0, sin(k * 40) * rad(12) * (1 - k), sin(k * 33) * rad(10) * (1 - k))
	end,
	tremble = function(u, k, h)
		return CFrame.new(sin(k * 120) * 0.04 * h, abs(sin(k * 90)) * 0.03 * h, cos(k * 110) * 0.04 * h)
	end,
	puff = function(u, k, h)
		local s = sin(k * math.pi)
		return CFrame.new(0, 0.18 * h * s, 0) * A(0, k * math.pi * 2, sin(k * 20) * rad(5) * s)
	end,
	bow = function(u, k, h)
		return CFrame.new(0, -0.05 * h * sin(k * math.pi), 0) * A(-rad(30) * sin(k * math.pi), 0, 0)
	end,
	hopk = function(u, k, h)
		return CFrame.new(0, abs(sin(k * math.pi * 2)) * 0.3 * h * (1 - k * 0.5), 0)
	end,
	roll = function(u, k, h)
		return CFrame.new(0, 0.5 * h, 0) * A(0, 0, k * math.pi * 2) * CFrame.new(0, -0.5 * h, 0)
	end,
	dive = function(u, k, h)
		local s = sin(k * math.pi)
		return CFrame.new(0, -0.15 * h * s, -0.2 * h * s) * A(-rad(40) * s, 0, 0)
	end,
}
Behaviors.ACTIVE = ACTIVE

-- animazione del corpo e categoria per le parti (client) di ogni azione, se la voce non ne sceglie una (an=)
local DEF_AN = {
	proj = "recoil", ring = "twist", lob = "nod", nova = "slam", leap = "leap", dash = "lunge", beam = "rear",
	strike = "rear", geyser = "slam", pull = "rear", push = "lunge", breath = "rear", spin = "spin", orbit = "twist",
	spew = "shake", summon = "grow", heal = "puff", shield = "squash", buff = "puff", hex = "wiggle", blink = "tremble",
	wave = "slam", mine = "bow", drop = "bow", roar = "rear", vortex = "spin", chain = "tremble", drain = "wiggle",
	rage = "tremble", vanish = "twist", bounce = "hopk", meteor = "rear", rain = "puff", zone = "squash",
	spray = "recoil", boomerang = "twist", lift = "rear", aura = "puff", mimic = "wiggle", drop_on = "slam",
}
local AN_DUR = { spin = 0.6, leap = 0.6, slam = 0.7, rear = 0.7, lunge = 0.45, recoil = 0.3, puff = 0.7, grow = 0.6,
	squash = 0.45, twist = 0.55, nod = 0.4, wiggle = 0.5, tremble = 0.5, bow = 0.6, hopk = 0.5, roll = 0.6, dive = 0.5,
	windup = 0.5, shake = 0.5, flipk = 0.6 }
-- per le parti del modello (Client/Anim2): attacco, magia, urlo, colpo a terra, difesa
local ACT_CAT = {
	proj = "attack", ring = "cast", lob = "attack", nova = "slam", leap = "slam", dash = "attack", beam = "roar",
	strike = "cast", geyser = "slam", pull = "attack", push = "attack", breath = "roar", spin = "spin", orbit = "cast",
	spew = "roar", summon = "cast", heal = "guard", shield = "guard", buff = "cast", hex = "cast", blink = "cast",
	wave = "slam", mine = "guard", drop = "guard", roar = "roar", vortex = "spin", chain = "cast", drain = "cast",
	rage = "roar", vanish = "cast", bounce = "slam", meteor = "cast", rain = "cast", zone = "cast", spray = "attack",
	boomerang = "attack", lift = "cast", aura = "guard", mimic = "cast", drop_on = "slam", show = "cast",
}
Behaviors.DEF_AN = DEF_AN

function Behaviors.motionCF(u, t)
	local h = math.max(1, u.height or 4)
	u.seed = u.seed or 0
	local mv = math.clamp((u.lastSpeed or 0) / 14, 0, 1)
	local cf = CFrame.new()
	local f = MOTION[u.motion]
	if f then
		local ok, res = pcall(f, u, t, h, mv)
		if ok and typeof(res) == "CFrame" then
			cf = res
		end
	end
	local ma = u.moveAnim
	if ma then
		local k = (t - ma.t0) / ma.dur
		if k >= 1 then
			u.moveAnim = nil
		else
			local af = ACTIVE[ma.kind]
			if af then
				cf = cf * af(u, math.max(0, k), h)
			end
		end
	end
	return cf
end

local function anim(u, kind, dur)
	if u and u.isNpc then
		u.moveAnim = { kind = kind, t0 = now(), dur = dur or 0.5 }
	end
end

---------------------------------------------------------------------
-- aiutanti per le azioni
---------------------------------------------------------------------
local function deal(S, o, dmg, info)
	if not o or not o.alive or dmg <= 0 then
		return 0
	end
	local bag = S.bag
	bag.bhDone = bag.bhDone or 0
	local left = CAP - bag.bhDone
	if left <= 0 then
		return 0
	end
	dmg = math.min(dmg, left)
	info = info or {}
	info.pos = info.pos or G.pos(o)
	local done = G.damage(S.src, o, dmg, info) or 0
	bag.bhDone = bag.bhDone + (done > 0 and done or dmg)
	Behaviors.stats[S.id] = (Behaviors.stats[S.id] or 0) + done
	return done
end

local function warn(pos, r, time, c)
	G.fx("warn", { pos = pos, r = r, time = time, c = c or Color3.fromRGB(255, 70, 50) })
end

local function sfx(S, key, pitch, pos)
	G.fx("sfx", { key = key or S.snd, pos = pos or S.from, p = pitch or S.pitch })
end

local function team(S)
	return S.src.team
end

local function enemiesNear(S, pos, r)
	local out = {}
	local list = G.targets(team(S), pos, r)
	for i = 1, #list do
		out[#out + 1] = list[i].u
	end
	return out
end

local function inCone(S, from, dir, range, dot)
	local out = {}
	local list = G.targets(team(S), from, range)
	for i = 1, #list do
		local o = list[i].u
		local d = flat(G.pos(o) - from)
		if d:Dot(dir) >= (dot or 0.5) then
			out[#out + 1] = o
		end
	end
	return out
end

local function proj(S, from, vel, o)
	local visual, orient = G.projVisual(o.look or "ball", o.c or S.c, o.size or 1)
	return G.launch({
		owner = S.src,
		pos = from,
		vel = vel,
		gravity = o.gravity or 0,
		radius = o.radius or 1.2,
		life = o.life or 2.5,
		visual = visual,
		orient = orient,
		dmg = 0,
		fx = {},
		bounce = o.bounce,
		back = o.back,
		pierce = o.pierce,
		spin = o.spin,
		onHit = o.onHit or (o.onLand and function()
			return true
		end) or nil,
		onLand = o.onLand,
		onEnd = o.onEnd,
	})
end

local function hitProj(S, a, from, dir, speed, opts)
	opts = opts or {}
	local fx = fxset(a.fx)
	local hit = {}
	return proj(S, from, dir * speed, {
		look = a.look or opts.look or "ball",
		c = S.c,
		size = a.size or opts.size or 1,
		radius = a.pr or 1.3,
		life = a.life or 2.2,
		pierce = a.pierce,
		bounce = a.bounce,
		back = a.back,
		spin = a.spin and 4 or nil,
		gravity = opts.gravity,
		onHit = function(p, o)
			if hit[o] then
				return true
			end
			hit[o] = true
			deal(S, o, a.d or 6, { fx = fx, dir = dir, knock = a.kb or 12 })
			if a.boom then
				G.fx("boom", { pos = G.pos(o), r = a.boom, c = S.c })
				for _, e in ipairs(enemiesNear(S, G.pos(o), a.boom)) do
					if e ~= o then
						deal(S, e, (a.d or 6) * 0.5, { fx = fx, knock = 25 })
					end
				end
			end
			return a.pierce and true or false
		end,
		onLand = opts.onLand,
	})
end

-- zona a terra (pozza, fiamme, ghiaccio...) che resta "t" secondi
local ZONE = {
	fire = { c = Color3.fromRGB(255, 110, 30), fx = "fire", dmg = 3 },
	ice = { c = Color3.fromRGB(160, 225, 255), fx = "ice", dmg = 1, st = "slow" },
	poison = { c = Color3.fromRGB(120, 230, 60), fx = "poison", dmg = 2 },
	slip = { c = Color3.fromRGB(255, 230, 90), st = "slow", knock = 18 },
	glue = { c = Color3.fromRGB(250, 220, 120), st = "glue" },
	mud = { c = Color3.fromRGB(110, 80, 50), st = "slow" },
	heal = { c = Color3.fromRGB(90, 255, 120), heal = 3 },
	coin = { c = Color3.fromRGB(255, 205, 50), coin = true },
	shock = { c = Color3.fromRGB(255, 240, 90), fx = "shock", dmg = 2 },
	water = { c = Color3.fromRGB(70, 160, 255), fx = "water", st = "slow" },
	dark = { c = Color3.fromRGB(90, 30, 140), fx = "dark", dmg = 2 },
	holy = { c = Color3.fromRGB(255, 245, 190), heal = 2, dmg = 2, fx = "holy" },
	sleep = { c = Color3.fromRGB(180, 160, 255), st = "sleep" },
	love = { c = Color3.fromRGB(255, 120, 190), st = "charm" },
	confuse = { c = Color3.fromRGB(230, 120, 255), st = "confuse" },
	sticky = { c = Color3.fromRGB(240, 170, 60), st = "glue" },
	wind = { c = Color3.fromRGB(220, 245, 255), lift = true },
	sound = { c = Color3.fromRGB(200, 170, 255), fx = "sound", dmg = 1 },
	lava = { c = Color3.fromRGB(255, 80, 20), fx = "fire", dmg = 5 },
	gravity = { c = Color3.fromRGB(90, 60, 200), pull = true },
}
Behaviors.ZONE = ZONE

local function zoneAt(S, pos, r, time, zname, scale)
	local Z = ZONE[zname] or ZONE.fire
	local vis = G.zonePart(r, Z.c, "disc", 0.45)
	vis.Material = Enum.Material.Neon
	local stTimes = {}
	local z = {
		owner = S.src,
		pos = G.ground(pos) + V3(0, 0.15, 0),
		r = r,
		time = time,
		every = 0.5,
		visual = vis,
	}
	z.onTick = function(zz)
		if Z.heal then
			for _, e in ipairs(G.allies(team(S), zz.pos, r)) do
				G.heal(e.u, Z.heal * (scale or 1), S.src)
			end
		end
		for _, o in ipairs(enemiesNear(S, zz.pos, r)) do
			if Z.dmg then
				deal(S, o, Z.dmg * (scale or 1), { fx = Z.fx and fxset(Z.fx) or {}, noChain = true })
			end
			if Z.st and (stTimes[o] or 0) < now() then
				stTimes[o] = now() + 2
				G.status(o, Z.st, Z.st == "sleep" and 1.5 or 1, 1, S.src)
			end
			if Z.knock and (stTimes[o] or 0) < now() + 1.9 then
				G.knock(o, flat(G.pos(o) - zz.pos) * Z.knock + V3(0, 10, 0))
			end
			if Z.lift then
				G.pull(o, V3(0, 0.6, 0))
			end
			if Z.pull then
				G.pull(o, flat(zz.pos - G.pos(o)) * 1.2)
			end
		end
		if Z.coin and math.random() < 0.3 then
			G.fx("coins", { pos = zz.pos })
		end
	end
	G.zone(z)
	return z
end

local function ownerUnit(S)
	return S.owner or S.src
end

local function aimTarget(S, range)
	if S.t and S.t.alive then
		return S.t
	end
	local best = inCone(S, S.from, S.dir, range or 40, 0.3)[1]
	return best
end

---------------------------------------------------------------------
-- ACT: le azioni
---------------------------------------------------------------------
local ACT = {}
Behaviors.ACT = ACT

-- proiettili verso il bersaglio: n, spr (gradi), look, sp, arc, bounce, pierce, back, boom
ACT.proj = function(S, a)
	local n = a.n or 1
	local spr = a.spr or (n > 1 and 24 or 0)
	local base = flat(S.at - S.from)
	for i = 1, n do
		local ang = n > 1 and rad(-spr / 2 + spr * (i - 1) / (n - 1)) or 0
		local d = CFrame.Angles(0, ang, 0):VectorToWorldSpace(base)
		if a.arc then
			local to = S.from + d * math.min(45, (S.at - S.from).Magnitude)
			to = V3(to.X, S.at.Y, to.Z)
			local vel = G.arcVel(S.from, to, 0.7, GRAV)
			local fx = fxset(a.fx)
			proj(S, S.from, vel, {
				look = a.look or "ball",
				c = S.c,
				size = a.size or 1,
				gravity = GRAV,
				bounce = a.bounce,
				radius = 1.4,
				life = 3,
				onHit = function(p, o)
					deal(S, o, a.d or 6, { fx = fx, knock = a.kb or 15 })
					return false
				end,
			})
		else
			local delay = (a.burst and (i - 1) * 0.12) or 0
			if delay > 0 then
				local from, dd = S.from, d
				G.after(delay, function()
					hitProj(S, a, from, dd, a.sp or 90)
				end, "raffica")
			else
				hitProj(S, a, S.from, d, a.sp or 90)
			end
		end
	end
	G.fx("muzzle", { pos = S.from + base * 2, c = S.c })
	sfx(S, a.s or "shoot")
end

-- ventaglio a 360 gradi
ACT.ring = function(S, a)
	local n = a.n or 8
	local off = math.random() * math.pi
	for i = 1, n do
		local ang = off + (i / n) * math.pi * 2
		hitProj(S, a, S.from, V3(cos(ang), 0, sin(ang)), a.sp or 60)
	end
	G.fx("pulse", { pos = S.from, r = 6, c = S.c })
	anim(S.me, "spin", 0.5)
	sfx(S, a.s or "spin")
end

-- lancio ad arco che esplode dove cade (bombe, torte, uova, rocce)
ACT.lob = function(S, a)
	local n = a.n or 1
	for i = 1, n do
		local to = S.at + (n > 1 and V3(math.random(-6, 6), 0, math.random(-6, 6)) or V3())
		local fx = fxset(a.fx)
		local r = a.r or 6
		proj(S, S.from + UP * 1.5, G.arcVel(S.from + UP * 1.5, to, a.t or 0.8, GRAV), {
			look = a.look or "ball",
			c = S.c,
			size = a.size or 1.2,
			gravity = GRAV,
			life = 4,
			spin = 3,
			onLand = function(p, pos)
				G.fx("boom", { pos = pos, r = r, c = S.c })
				for _, o in ipairs(enemiesNear(S, pos, r)) do
					deal(S, o, a.d or 10, { fx = fx, knock = a.kb or 35, dir = flat(G.pos(o) - pos) })
				end
				if a.z then
					zoneAt(S, pos, r * 0.8, a.zt or 4, a.z)
				end
			end,
		})
	end
	sfx(S, a.s or "swing")
end

-- onda attorno a se' dopo un avviso
ACT.nova = function(S, a)
	local r = a.r or 8
	local pos = S.me and G.pos(S.me) or S.from
	warn(G.ground(pos), r, a.w or 0.5, S.c)
	anim(S.me, "windup", a.w or 0.5)
	G.after(a.w or 0.5, function()
		local p2 = S.me and S.me.alive and G.pos(S.me) or pos
		G.fx("nova", { pos = p2, r = r, c = S.c })
		G.fx("impact", { pos = p2, r = r, c = S.c, big = r > 12 })
		local fx = fxset(a.fx)
		for _, o in ipairs(enemiesNear(S, p2, r)) do
			deal(S, o, a.d or 10, { fx = fx, knock = a.kb or 45, dir = flat(G.pos(o) - p2) })
			if a.st then
				G.status(o, a.st, a.stt or 1.5, 1, S.src)
			end
		end
		sfx(S, a.s or "explosion", nil, p2)
	end, "nova")
end

-- salto addosso al bersaglio: atterra con un'onda (rana, gatto, rospo...)
ACT.leap = function(S, a)
	local me = S.me
	local to = G.ground(S.at)
	local r = a.r or 6
	warn(to, r, 0.6, S.c)
	if me and me.isNpc and not me.airborne then
		local from = me.pos
		local tt = 0.6
		me.vel = G.arcVel(from, to, tt, GRAV)
		me.airborne = true
		anim(me, a.flip and "flipk" or "leap", tt)
	end
	G.after(0.6, function()
		local pos = (me and me.alive and me.pos) or to
		G.fx("quake", { pos = pos, r = r })
		G.fx("impact", { pos = pos, r = r, c = S.c })
		local fx = fxset(a.fx)
		for _, o in ipairs(enemiesNear(S, pos, r)) do
			deal(S, o, a.d or 10, { fx = fx, knock = a.kb or 40, dir = flat(G.pos(o) - pos) })
		end
		if a.z then
			zoneAt(S, pos, r * 0.7, a.zt or 4, a.z)
		end
		sfx(S, a.s or "land", nil, pos)
	end, "salto")
end

-- carica in linea retta (tori, macchine, rinoceronti)
ACT.dash = function(S, a)
	local me = S.me
	if not me or not me.isNpc then
		return ACT.beam(S, { d = a.d, fx = a.fx, rg = a.dist or 30, w = 0.3, look = "dash" })
	end
	local dir = flat(S.at - me.pos)
	warn(me.pos + dir * 10, 4, 0.4, S.c)
	anim(me, "windup", 0.4)
	G.after(0.4, function()
		if not me.alive then
			return
		end
		local t0 = now()
		local dur = a.t or 0.6
		local spd = a.sp or 60
		local hit = {}
		local fx = fxset(a.fx)
		G.fx("dash", { model = me.model, pos = me.pos, dir = dir, c = S.c })
		sfx(S, a.s or "dash", nil, me.pos)
		G.step(function(dt)
			if not me.alive or now() - t0 > dur then
				return false
			end
			me.pos = G.ground(me.pos + dir * spd * (dt or 0.05))
			me.facing = dir
			if a.z and math.random() < 0.35 then
				zoneAt(S, me.pos, 2.5, a.zt or 3, a.z)
			end
			for _, o in ipairs(enemiesNear(S, me.pos, (me.radius or 2) + 2)) do
				if not hit[o] then
					hit[o] = true
					deal(S, o, a.d or 12, { fx = fx, dir = dir, knock = a.kb or 60 })
				end
			end
		end, "carica")
	end, "carica")
end

-- raggio in linea dopo un avviso
ACT.beam = function(S, a)
	local rg = a.rg or 35
	local from = S.from
	local dir = flat(S.at - from)
	local to = from + dir * rg
	G.fx("line", { from = from, to = to, c = S.c, w = 0.25 })
	anim(S.me, "windup", a.w or 0.5)
	G.after(a.w or 0.5, function()
		local f2 = (S.me and S.me.alive) and (G.pos(S.me) + UP * (S.me.height or 4) * 0.5) or from
		local t2 = f2 + dir * rg
		G.fx("line", { from = f2, to = t2, c = S.c, w = a.wd or 1.2 })
		G.fx("beamhit", { pos = t2, c = S.c })
		local fx = fxset(a.fx)
		local list = G.targets(team(S), (f2 + t2) / 2, rg / 2 + 4)
		for i = 1, #list do
			local o = list[i].u
			if G.segDist(G.pos(o), f2, t2) <= (a.wd or 1.2) + (o.radius or 1.5) then
				deal(S, o, a.d or 12, { fx = fx, dir = dir, knock = a.kb or 25 })
			end
		end
		sfx(S, a.s or "laser", nil, f2)
	end, "raggio")
end

-- colpo dall'alto sul bersaglio (fulmini, meteore, incudini)
ACT.strike = function(S, a)
	local n = a.n or 1
	for i = 1, n do
		local pos = G.ground(S.at + (n > 1 and V3(math.random(-8, 8), 0, math.random(-8, 8)) or V3()))
		local r = a.r or 5
		local delay = (a.w or 0.7) + (i - 1) * (a.gap or 0.25)
		warn(pos, r, delay, S.c)
		G.after(delay, function()
			G.fx("bolt", { from = pos + V3(0, 60, 0), to = pos, c = S.c })
			G.fx("impact", { pos = pos, r = r, c = S.c, big = r >= 10 })
			local fx = fxset(a.fx)
			for _, o in ipairs(enemiesNear(S, pos, r)) do
				deal(S, o, a.d or 12, { fx = fx, knock = a.kb or 30, dir = flat(G.pos(o) - pos) })
				if a.st then
					G.status(o, a.st, a.stt or 1, 1, S.src)
				end
			end
			if a.z then
				zoneAt(S, pos, r * 0.8, a.zt or 4, a.z)
			end
			sfx(S, a.s or "thunder", nil, pos)
		end, "colpo dall'alto")
	end
end

-- dal terreno sotto il bersaglio (geyser, radici, spuntoni)
ACT.geyser = function(S, a)
	local pos = G.ground(S.at)
	local r = a.r or 5
	warn(pos, r, a.w or 0.8, S.c)
	G.after(a.w or 0.8, function()
		G.fx(a.look == "spikes" and "spikes" or "geyser", { pos = pos, r = r, c = S.c })
		local fx = fxset(a.fx)
		for _, o in ipairs(enemiesNear(S, pos, r)) do
			deal(S, o, a.d or 12, { fx = fx, pos = pos })
			G.knock(o, V3(0, a.up or 60, 0))
			if a.st then
				G.status(o, a.st, a.stt or 1, 1, S.src)
			end
		end
		sfx(S, a.s or "splash", nil, pos)
	end, "geyser")
end

-- tira a se' (lingua, frusta, calamita, uncino)
ACT.pull = function(S, a)
	local t = aimTarget(S, a.rg or 18)
	local from = S.from
	local to = t and G.pos(t) or (from + S.dir * (a.rg or 18))
	G.fx("line", { from = from, to = to, c = S.c, w = a.wd or 0.4 })
	sfx(S, a.s or "swing")
	if t and (to - from).Magnitude <= (a.rg or 18) + 4 then
		G.knock(t, flat(from - to) * (a.pw or 55) + V3(0, 14, 0))
		deal(S, t, a.d or 6, { fx = fxset(a.fx) })
		if a.st then
			G.status(t, a.st, a.stt or 1, 1, S.src)
		end
	end
end

-- respinge a cono (vento, ruggito, ventilatore, starnuto)
ACT.push = function(S, a)
	local rg = a.rg or 16
	G.fx("cone", { from = S.from, dir = S.dir, range = rg, c = S.c })
	anim(S.me, "shake", 0.4)
	local fx = fxset(a.fx)
	for _, o in ipairs(inCone(S, S.from, S.dir, rg, 0.45)) do
		deal(S, o, a.d or 4, { fx = fx, dir = S.dir })
		G.knock(o, S.dir * (a.pw or 70) + V3(0, 20, 0))
		if a.st then
			G.status(o, a.st, a.stt or 1.2, 1, S.src)
		end
	end
	sfx(S, a.s or "dash")
end

-- soffio a cono che ferisce (fuoco del drago, gelo, gas)
ACT.breath = function(S, a)
	local rg = a.rg or 16
	local from, dir = S.from, S.dir
	warn(from + dir * rg * 0.5, rg * 0.4, 0.5, S.c)
	anim(S.me, "windup", 0.5)
	G.after(0.5, function()
		G.fx("cone", { from = from, dir = dir, range = rg, c = S.c })
		local fx = fxset(a.fx)
		for _, o in ipairs(inCone(S, from, dir, rg, 0.55)) do
			deal(S, o, a.d or 8, { fx = fx, dir = dir, knock = a.kb or 10 })
		end
		if a.z then
			zoneAt(S, from + dir * rg * 0.6, rg * 0.3, a.zt or 3, a.z)
		end
		sfx(S, a.s or "fire", nil, from)
	end, "soffio")
end

-- rotea: colpi attorno per un po'
ACT.spin = function(S, a)
	local r = a.r or 6
	local dur = a.t or 1.2
	anim(S.me, "spin", dur)
	local fx = fxset(a.fx)
	local ticks = math.max(1, math.floor(dur / 0.3))
	for i = 0, ticks - 1 do
		G.after(i * 0.3, function()
			local pos = S.me and S.me.alive and G.pos(S.me) or (S.owner and S.owner.alive and G.pos(S.owner)) or S.from
			G.fx("swing", { model = S.me and S.me.model or (S.owner and S.owner.model), c = S.c })
			for _, o in ipairs(enemiesNear(S, pos, r)) do
				deal(S, o, (a.d or 9) / ticks * 1.5, { fx = fx, knock = 15, dir = flat(G.pos(o) - pos) })
			end
		end, "rotea")
	end
	sfx(S, a.s or "spin")
end

-- cose che girano attorno (lame, api, pianeti, note)
ACT.orbit = function(S, a)
	local n = a.n or 3
	local r = a.r or 5
	local dur = a.t or 4
	local who = S.me or S.owner or S.src
	local parts = {}
	for i = 1, n do
		local vis = G.projVisual(a.look or "star", S.c, a.size or 1)
		if typeof(vis) == "Instance" then
			vis.Parent = G.Folders.Effects
			parts[#parts + 1] = vis
		end
	end
	local t0 = now()
	local cool = {}
	local fx = fxset(a.fx)
	G.step(function()
		local el = now() - t0
		if el > dur or not who.alive then
			for _, p in ipairs(parts) do
				if p.Parent then
					p:Destroy()
				end
			end
			return false
		end
		local c = G.pos(who) + UP * 2
		for i, p in ipairs(parts) do
			local ang = el * 4 + (i / n) * math.pi * 2
			local pos = c + V3(cos(ang) * r, sin(el * 3 + i) * 0.5, sin(ang) * r)
			if p:IsA("BasePart") then
				p.CFrame = CFrame.new(pos)
			end
			for _, o in ipairs(enemiesNear(S, pos, 2)) do
				if (cool[o] or 0) < now() then
					cool[o] = now() + 0.5
					deal(S, o, a.d or 4, { fx = fx, knock = 15, dir = flat(G.pos(o) - c) })
				end
			end
		end
	end, "orbita")
	sfx(S, a.s or "orb")
end

-- sputa fuori oggetti a caso (distributore, pinata, cassa, cannone di coriandoli)
local SPEW_LOOKS = { "ball", "coin", "card", "star", "seed", "bubble" }
ACT.spew = function(S, a)
	local n = a.n or 4
	anim(S.me, "shake", 0.5)
	for i = 1, n do
		G.after((i - 1) * 0.15, function()
			local to = S.at + V3(math.random(-7, 7), 0, math.random(-7, 7))
			local look = a.look or SPEW_LOOKS[math.random(1, #SPEW_LOOKS)]
			local fx = fxset(a.fx)
			proj(S, S.from + UP * 1.5, G.arcVel(S.from + UP * 1.5, to, 0.75, GRAV), {
				look = look,
				c = Color3.fromHSV(math.random(), 0.7, 1),
				size = a.size or 0.8,
				gravity = GRAV,
				bounce = 2,
				spin = 4,
				radius = 1.3,
				life = 3,
				onHit = function(p, o)
					deal(S, o, a.d or 5, { fx = fx, knock = 18 })
					return false
				end,
			})
			if a.heal and math.random() < 0.3 then
				G.heal(ownerUnit(S), a.heal, S.src)
			end
		end, "sputa")
	end
	G.fx("cast", { model = S.me and S.me.model, c = S.c, kind = "shoot" })
	sfx(S, a.s or "can")
end

-- evoca piccoli aiutanti (cuccioli, pulcini, api, minion) per poco
ACT.summon = function(S, a)
	local who = S.me or S.src
	if not S.item then
		return
	end
	local n = math.min(a.n or 2, 3)
	S.bag.bhMinions = S.bag.bhMinions or 0
	if S.bag.bhMinions >= 4 then
		return ACT.proj(S, { d = a.d or 5, look = a.look or "ball", n = 2 })
	end
	for i = 1, n do
		local ang = (i / n) * math.pi * 2
		local pos = G.pos(who) + V3(cos(ang) * 3, 0, sin(ang) * 3)
		local ok, m = pcall(G.spawnNpc, {
			item = S.item,
			pos = pos,
			team = S.src.team,
			owner = S.src.owner or (S.ps and S.ps.player),
			hp = a.hp or 25,
			speed = a.sp or 20,
			dmg = a.d or 4,
			atk = a.atk or "bite",
			life = a.t or 7,
			scale = a.scale or 0.4,
			quiet = true,
		})
		if ok and m then
			S.bag.bhMinions = S.bag.bhMinions + 1
			m.aggro = 120
			m.motion = a.mv or S.e.mv
			m.seed = math.random() * 6
			local bag = S.bag
			m.onGone = function()
				bag.bhMinions = math.max(0, (bag.bhMinions or 1) - 1)
			end
			G.fx("poof", { pos = pos, r = 2, c = S.c })
		end
	end
	sfx(S, a.s or "portal")
end

-- cura il padrone e gli alleati vicini
ACT.heal = function(S, a)
	local who = ownerUnit(S)
	local pos = G.pos(who)
	local amt = a.amt or 12
	G.heal(who, amt, S.src)
	for _, e in ipairs(G.allies(team(S), pos, a.r or 10)) do
		if e.u ~= who then
			G.heal(e.u, amt * 0.5, S.src)
		end
	end
	G.fx("heal", { model = who.model, pos = pos, c = S.c })
	if S.me then
		G.fx("line", { from = S.from, to = pos, c = Color3.fromRGB(90, 255, 120), w = 0.3 })
	end
	sfx(S, a.s or "heal", nil, pos)
end

-- protegge il padrone (meno danni per un po')
ACT.shield = function(S, a)
	local who = ownerUnit(S)
	G.buff(who, "armor", a.amt or 1.6, a.t or 4)
	G.fx("shieldhit", { model = who.model, pos = G.pos(who), c = S.c })
	sfx(S, a.s or "shield", nil, G.pos(who))
end

-- potenzia il padrone (speed, power, jump, regen...)
ACT.buff = function(S, a)
	local who = ownerUnit(S)
	G.buff(who, a.stat or "speed", a.amt or 1.3, a.t or 5)
	G.fx("aura", { model = who.model, c = S.c, time = a.t or 5 })
	sfx(S, a.s or "unlock", nil, G.pos(who))
end

-- stato diretto sul bersaglio con un filo di luce (ipnosi, maledizione, sonno)
ACT.hex = function(S, a)
	local t = aimTarget(S, a.rg or 30)
	if not t then
		return
	end
	G.fx("line", { from = S.from, to = G.pos(t), c = S.c, w = 0.2 })
	G.status(t, a.st or "slow", a.stt or 2, 1, S.src)
	deal(S, t, a.d or 3, { fx = fxset(a.fx) })
	sfx(S, a.s or "zap", nil, G.pos(t))
end

-- sparisce e riappare dietro al bersaglio, colpo
ACT.blink = function(S, a)
	local me = S.me
	local t = aimTarget(S, a.rg or 30)
	if not t then
		return
	end
	local tp = G.pos(t)
	local behind = tp - flat(tp - S.from) * 3.5
	G.fx("blink", { pos = S.from, c = S.c })
	if me and me.isNpc then
		me.pos = G.ground(behind)
		me.facing = flat(tp - behind)
	end
	G.after(0.25, function()
		G.fx("blink", { pos = behind, c = S.c })
		deal(S, t, a.d or 10, { fx = fxset(a.fx), knock = a.kb or 30, dir = flat(tp - behind) })
		sfx(S, a.s or "slash", nil, tp)
	end, "lampo")
end

-- crepa che avanza nel terreno (onda sismica, ondata, fila di spuntoni)
ACT.wave = function(S, a)
	local n = a.n or 5
	local dir = flat(S.at - S.from)
	local base = G.ground(S.from)
	local hit = {}
	local fx = fxset(a.fx)
	for i = 1, n do
		G.after(0.12 * i, function()
			local pos = base + dir * (i * (a.step or 4))
			G.fx(a.look == "spikes" and "spikes" or "quake", { pos = pos, r = a.r or 3.5, c = S.c })
			for _, o in ipairs(enemiesNear(S, pos, a.r or 3.5)) do
				if not hit[o] then
					hit[o] = true
					deal(S, o, a.d or 10, { fx = fx, knock = a.kb or 35, dir = dir })
				end
			end
		end, "onda")
	end
	anim(S.me, "windup", 0.3)
	sfx(S, a.s or "quake")
end

-- lascia trappole attorno (mine, bucce, chiodi, bolle)
ACT.mine = function(S, a)
	local n = a.n or 3
	local base = S.me and G.pos(S.me) or S.at
	for i = 1, n do
		local ang = (i / n) * math.pi * 2 + math.random()
		local pos = G.ground(base + V3(cos(ang) * (a.r or 6), 0, sin(ang) * (a.r or 6)))
		local part = G.zonePart(a.size or 1, S.c, "disc", 0.1)
		part.Material = Enum.Material.Neon
		part.CFrame = CFrame.new(pos + V3(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90))
		part.Parent = G.Folders.Effects
		local t0 = now()
		local fx = fxset(a.fx)
		G.step(function()
			if not part.Parent or now() - t0 > (a.t or 10) then
				if part.Parent then
					part:Destroy()
				end
				return false
			end
			local e = G.targets(team(S), pos, 2.6)[1]
			if e then
				part:Destroy()
				G.fx("boom", { pos = pos, r = 4, c = S.c })
				deal(S, e.u, a.d or 10, { fx = fx, knock = a.kb or 35, dir = flat(G.pos(e.u) - pos) })
				if a.st then
					G.status(e.u, a.st, a.stt or 1, 1, S.src)
				end
				return false
			end
		end, "trappola")
	end
	G.fx("poof", { pos = base, r = 3, c = S.c })
	sfx(S, a.s or "clank", nil, base)
end

-- lascia cose da raccogliere (cibo che cura, monete che caricano)
ACT.drop = function(S, a)
	local n = a.n or 2
	local base = S.me and G.pos(S.me) or G.pos(ownerUnit(S))
	for i = 1, n do
		local ang = math.random() * math.pi * 2
		local pos = G.ground(base + V3(cos(ang) * 4, 0, sin(ang) * 4))
		local p = G.zonePart(0.6, S.c, "ball", 0)
		p.Material = Enum.Material.Neon
		p.CFrame = CFrame.new(pos + V3(0, 0.8, 0))
		p.Parent = G.Folders.Effects
		local t0 = now()
		G.step(function()
			if not p.Parent or now() - t0 > (a.t or 10) then
				if p.Parent then
					p:Destroy()
				end
				return false
			end
			for _, e in ipairs(G.allies(team(S), pos, 3)) do
				if e.u.isFighter or e.u.isPlayer then
					p:Destroy()
					G.heal(e.u, a.amt or 10, S.src)
					G.fx("heal", { model = e.u.model, pos = pos, c = S.c })
					if a.coin and e.u.player then
						G.charge(e.u.player, 4)
					end
					return false
				end
			end
		end, "raccogli")
	end
	sfx(S, a.s or "coin", nil, base)
end

-- urlo: stordisce chi e' vicino
ACT.roar = function(S, a)
	local r = a.r or 10
	local pos = S.me and G.pos(S.me) or S.from
	G.fx("pulse", { pos = pos, r = r, c = S.c })
	anim(S.me, "shake", 0.6)
	for _, o in ipairs(enemiesNear(S, pos, r)) do
		G.status(o, a.st or "stun", a.stt or 0.8, 1, S.src)
		deal(S, o, a.d or 3, { fx = fxset(a.fx or "sound") })
	end
	sfx(S, a.s or "bigExplosion", 0.6, pos)
end

-- vortice che risucchia verso un punto
ACT.vortex = function(S, a)
	local pos = G.ground(S.at)
	local r = a.r or 10
	local dur = a.t or 2.5
	warn(pos, r, 0.4, S.c)
	local vis = G.zonePart(r, S.c, "disc", 0.6)
	local z = { owner = S.src, pos = pos + V3(0, 0.2, 0), r = r, time = dur, every = 0.1, visual = vis }
	local fx = fxset(a.fx)
	local acc = 0
	z.onTick = function(zz)
		acc = acc + 0.1
		for _, o in ipairs(enemiesNear(S, zz.pos, r)) do
			local d = zz.pos - G.pos(o)
			local tang = V3(-d.Z, 0, d.X)
			if tang.Magnitude > 0.01 then
				tang = tang.Unit
			end
			G.pull(o, flat(d) * (a.pw or 1.4) + tang * 0.5 + (a.lift and V3(0, 0.3, 0) or V3()))
			if acc >= 0.5 then
				deal(S, o, a.d or 3, { fx = fx, noChain = true })
			end
		end
		if acc >= 0.5 then
			acc = 0
		end
	end
	G.zone(z)
	sfx(S, a.s or "portal", nil, pos)
end

-- scossa che salta da un nemico all'altro
ACT.chain = function(S, a)
	local t = aimTarget(S, a.rg or 30)
	if not t then
		return
	end
	local from = S.from
	local done = {}
	local fx = fxset(a.fx or "shock")
	for i = 1, a.n or 3 do
		if not t then
			break
		end
		done[t] = true
		local tp = G.pos(t)
		G.fx("bolt", { from = from, to = tp, c = S.c })
		deal(S, t, (a.d or 8) * (1 - (i - 1) * 0.2), { fx = fx })
		from = tp
		local nxt = nil
		for _, o in ipairs(enemiesNear(S, tp, 14)) do
			if not done[o] then
				nxt = o
				break
			end
		end
		t = nxt
	end
	sfx(S, a.s or "zap")
end

-- ruba vita: filo rosso, il padrone si cura
ACT.drain = function(S, a)
	local t = aimTarget(S, a.rg or 20)
	if not t then
		return
	end
	local tp = G.pos(t)
	G.fx("line", { from = tp, to = S.from, c = S.c, w = 0.35 })
	local done = deal(S, t, a.d or 8, { fx = fxset(a.fx) })
	G.heal(ownerUnit(S), math.max(2, done * (a.k or 0.6)), S.src)
	sfx(S, a.s or "zap", 0.7, tp)
end

-- si arrabbia: piu' veloce e forte per un po'
ACT.rage = function(S, a)
	local me = S.me
	if not me then
		return ACT.buff(S, { stat = "power", amt = a.amt or 1.3, t = a.t or 5 })
	end
	local sp0, d0 = me.speed, me.dmg
	me.speed = me.speed * (a.amt or 1.5)
	me.dmg = me.dmg * (a.amt or 1.5)
	G.fx("aura", { model = me.model, c = S.c, time = a.t or 4 })
	anim(me, "shake", 0.6)
	G.after(a.t or 4, function()
		if me.alive then
			me.speed, me.dmg = sp0, d0
		end
	end, "rabbia")
	sfx(S, a.s or "bigExplosion", 1.3)
end

-- diventa intoccabile per un attimo (nascondersi, scavare, sparire)
ACT.vanish = function(S, a)
	local me = S.me
	if not me then
		return ACT.buff(S, { stat = "invis", amt = 1, t = a.t or 2 })
	end
	me.untargetable = true
	G.fx("blink", { pos = G.pos(me), c = S.c })
	anim(me, "grow", 0.4)
	G.after(a.t or 1.5, function()
		if me.alive then
			me.untargetable = false
			G.fx("blink", { pos = G.pos(me), c = S.c })
			if a.d then
				for _, o in ipairs(enemiesNear(S, G.pos(me), a.r or 6)) do
					deal(S, o, a.d, { fx = fxset(a.fx), knock = 35, dir = flat(G.pos(o) - G.pos(me)) })
				end
				G.fx("impact", { pos = G.pos(me), r = a.r or 6, c = S.c })
			end
		end
	end, "sparisce")
	sfx(S, a.s or "poof")
end

-- rimbalza su piu' nemici di fila
ACT.bounce = function(S, a)
	local me = S.me
	if not me or not me.isNpc then
		return ACT.lob(S, { d = a.d, n = 3, r = 4, fx = a.fx })
	end
	local hops = a.n or 3
	local fx = fxset(a.fx)
	for i = 1, hops do
		G.after((i - 1) * 0.55, function()
			if not me.alive then
				return
			end
			local t = G.nearestEnemy(me.team, me.pos, 25)
			local to = t and G.ground(G.pos(t)) or (me.pos + V3(math.random(-6, 6), 0, math.random(-6, 6)))
			me.vel = G.arcVel(me.pos, to, 0.45, GRAV)
			me.airborne = true
			anim(me, "leap", 0.45)
			G.after(0.45, function()
				local pos = me.alive and me.pos or to
				G.fx("quake", { pos = pos, r = 4 })
				for _, o in ipairs(enemiesNear(S, pos, 4)) do
					deal(S, o, a.d or 6, { fx = fx, knock = 25, dir = flat(G.pos(o) - pos) })
				end
				sfx(S, a.s or "land", 1 + i * 0.1, pos)
			end, "rimbalzo")
		end, "rimbalzi")
	end
end

-- grande meteora: avviso lungo, poi botto enorme
ACT.meteor = function(S, a)
	local pos = G.ground(S.at)
	local r = a.r or 12
	warn(pos, r, 1.4, S.c)
	G.after(1.4, function()
		G.fx("bolt", { from = pos + V3(20, 80, 0), to = pos, c = S.c })
		G.fx("crater", { pos = pos, r = r, c = S.c })
		G.fx("impact", { pos = pos, r = r, c = S.c, big = true })
		local fx = fxset(a.fx)
		for _, o in ipairs(enemiesNear(S, pos, r)) do
			deal(S, o, a.d or 18, { fx = fx, knock = a.kb or 80, dir = flat(G.pos(o) - pos) })
		end
		if a.z then
			zoneAt(S, pos, r * 0.6, a.zt or 5, a.z)
		end
		sfx(S, a.s or "bigExplosion", nil, pos)
	end, "meteora")
end

-- pioggia su una zona per un po'
ACT.rain = function(S, a)
	local center = G.ground(S.at)
	local r = a.r or 9
	local n = a.n or 6
	warn(center, r, 0.6, S.c)
	local fx = fxset(a.fx)
	for i = 1, n do
		G.after(0.6 + i * 0.25, function()
			local pos = center + V3(math.random(-r, r), 0, math.random(-r, r))
			proj(S, pos + V3(0, 40, 0), V3(0, -90, 0), {
				look = a.look or "water",
				c = S.c,
				size = a.size or 0.8,
				radius = 2,
				life = 1.2,
				onHit = function(p, o)
					deal(S, o, a.d or 4, { fx = fx, knock = 8 })
					return false
				end,
			})
		end, "pioggia")
	end
	sfx(S, a.s or "splash", 1.2, center)
end

-- zona a terra sul bersaglio (pozza, macchia, nuvola)
ACT.zone = function(S, a)
	local pos = a.self and (S.me and G.pos(S.me) or S.from) or S.at
	zoneAt(S, pos, a.r or 6, a.t or 4, a.z or "fire")
	G.fx("poof", { pos = pos, r = a.r or 6, c = S.c })
	sfx(S, a.s or "splash", 0.8, pos)
end

-- getto continuo (idrante, lanciafiamme, aspirapolvere al contrario)
ACT.spray = function(S, a)
	local n = a.n or 6
	local fx = fxset(a.fx)
	for i = 1, n do
		G.after((i - 1) * 0.1, function()
			local from = (S.me and S.me.alive) and (G.pos(S.me) + UP * (S.me.height or 4) * 0.5) or S.from
			local dir = G.spread(flat(S.at - from), 12)
			local hit = false
			proj(S, from, dir * (a.sp or 70), {
				look = a.look or "water",
				c = S.c,
				size = a.size or 0.9,
				radius = 1.4,
				life = 0.5,
				onHit = function(p, o)
					if not hit then
						hit = true
						deal(S, o, (a.d or 12) / n, { fx = fx, dir = dir, knock = a.kb or 12 })
					end
					return false
				end,
			})
		end, "getto")
	end
	sfx(S, a.s or "splash")
end

-- boomerang (torna indietro e colpisce due volte)
ACT.boomerang = function(S, a)
	local b = {}
	for k, v in pairs(a) do
		b[k] = v
	end
	b.back = true
	b.pierce = true
	b.spin = true
	b.look = a.look or "card"
	return ACT.proj(S, b)
end

-- trascina il bersaglio in alto e lo lascia cadere
ACT.lift = function(S, a)
	local t = aimTarget(S, a.rg or 25)
	if not t then
		return
	end
	local tp = G.pos(t)
	G.fx("line", { from = S.from, to = tp, c = S.c, w = 0.3 })
	G.status(t, "lift", a.t or 1.2, 1, S.src)
	G.knock(t, V3(0, a.up or 55, 0))
	G.after(a.t or 1.2, function()
		if t.alive then
			deal(S, t, a.d or 8, { fx = fxset(a.fx), pos = G.pos(t) })
			G.fx("quake", { pos = G.ground(G.pos(t)), r = 5 })
		end
	end, "solleva")
	sfx(S, a.s or "zap", 0.8, tp)
end

-- aura attaccata (zona che segue l'unita' per un po')
ACT.aura = function(S, a)
	local who = S.me or ownerUnit(S)
	local Z = ZONE[a.z or "fire"] or ZONE.fire
	local vis = G.zonePart(a.r or 6, Z.c, "disc", 0.7)
	local z = { owner = S.src, pos = G.pos(who), r = a.r or 6, time = a.t or 4, every = 0.5, visual = vis, follow = who }
	local fx = Z.fx and fxset(Z.fx) or {}
	z.onTick = function(zz)
		if Z.heal then
			for _, e in ipairs(G.allies(team(S), zz.pos, zz.r)) do
				G.heal(e.u, Z.heal, S.src)
			end
		end
		for _, o in ipairs(enemiesNear(S, zz.pos, zz.r)) do
			if Z.dmg then
				deal(S, o, Z.dmg, { fx = fx, noChain = true })
			end
			if Z.st then
				G.status(o, Z.st, 0.8, 1, S.src)
			end
			if Z.pull then
				G.pull(o, flat(zz.pos - G.pos(o)) * 1)
			end
		end
	end
	G.zone(z)
	sfx(S, a.s or "orb")
end

-- copia del bersaglio confusa (specchio, camaleonte, mimo): confonde e ferisce piano
ACT.mimic = function(S, a)
	local t = aimTarget(S, a.rg or 25)
	if not t then
		return
	end
	G.fx("blink", { pos = G.pos(t), c = S.c })
	G.status(t, "confuse", a.stt or 1.5, 1, S.src)
	deal(S, t, a.d or 5, { fx = fxset(a.fx) })
	sfx(S, a.s or "orb", 1.4, G.pos(t))
end

-- chiama una cosa dal cielo che resta (incudine, gabbia, pianoforte): stordisce
ACT.drop_on = function(S, a)
	local t = aimTarget(S, a.rg or 35)
	local pos = G.ground(t and G.pos(t) or S.at)
	warn(pos, a.r or 4, 0.8, S.c)
	G.after(0.8, function()
		local p = G.zonePart(a.r or 4, S.c, "ball", 0)
		p.Material = Enum.Material.Metal
		p.Size = V3(a.r or 4, a.r or 4, a.r or 4)
		p.Shape = Enum.PartType.Block
		p.CFrame = CFrame.new(pos + V3(0, (a.r or 4) / 2, 0))
		p.Parent = G.Folders.Effects
		game:GetService("Debris"):AddItem(p, 1.2)
		G.fx("impact", { pos = pos, r = (a.r or 4) + 2, c = S.c })
		for _, o in ipairs(enemiesNear(S, pos, (a.r or 4) + 1)) do
			deal(S, o, a.d or 14, { fx = fxset(a.fx), knock = 20 })
			G.status(o, a.st or "stun", a.stt or 1, 1, S.src)
		end
		sfx(S, a.s or "clank", 0.7, pos)
	end, "cade sopra")
end

---------------------------------------------------------------------
-- passive: partono quando l'unita' appare
---------------------------------------------------------------------
local PASSIVE = {}
Behaviors.PASSIVE = PASSIVE

-- scia a terra mentre si muove (rana di fuoco, lumaca, macchina di ghiaccio)
PASSIVE.trail = function(S, a)
	local me = S.me
	if not me then
		return
	end
	local last = nil
	local t0 = now()
	G.step(function()
		if not me.alive or now() - t0 > (a.life or 30) then
			return false
		end
		local p = me.pos
		if not last or (p - last).Magnitude > (a.gap or 3) then
			last = p
			zoneAt(S, p, a.r or 2.2, a.t or 3, a.z or "fire", 0.6)
		end
	end, "scia")
end

-- aura sempre attiva attorno
PASSIVE.aura = function(S, a)
	local me = S.me
	if not me then
		return
	end
	local b = {}
	for k, v in pairs(a) do
		b[k] = v
	end
	b.t = a.t or 30
	ACT.aura(S, b)
end

-- schiva il primo colpo
PASSIVE.dodge = function(S, a)
	if S.me then
		S.me.dodge = (S.me.dodge or 0) + (a.n or 1)
	end
end

-- piu' robusto / piu' veloce
PASSIVE.tough = function(S, a)
	if S.me then
		S.me.maxHp = S.me.maxHp * (a.k or 1.3)
		S.me.hp = S.me.maxHp
	end
end
PASSIVE.fast = function(S, a)
	if S.me then
		S.me.speed = math.max(S.me.speed, 10) * (a.k or 1.3)
	end
end

-- quando muore fa qualcosa (esplode, lascia una pozza, si divide)
PASSIVE.death = function(S, a)
	local me = S.me
	if not me then
		return
	end
	local prev = me.onGone
	me.onGone = function(u)
		if prev then
			pcall(prev, u)
		end
		local S2 = {}
		for k, v in pairs(S) do
			S2[k] = v
		end
		S2.from = u.pos + UP
		S2.at = u.pos
		S2.me = nil
		local act = ACT[a.act or "nova"]
		if act then
			pcall(act, S2, a)
		end
	end
end

-- EVENTO DI SCENA (solo effetti, nessun danno): lo fa il client (Fx3 "bhfx").
--   k   glyphs | screen | label | tint | glitch | props | bolt | spot | ring | confetti | holo | smoke | sparkle | beamto
--   tx  testo (i "_" diventano spazi): simboli per glyphs ("01", "$", "ZZZ"), righe per screen, scritta per label
--   c, c2 colori (esadecimale) ; n quanti ; r raggio ; dur durata ; mode (glyphs: rain burst rise orbit swirl;
--   props: cube ball cyl wedge) ; size grandezza ; on = me | target | enemies (su ognuno, max 6) | area ; rg raggio per enemies
ACT.show = function(S, a)
	local spots = {}
	local on = a.on or "me"
	if on == "enemies" then
		for _, o in ipairs(enemiesNear(S, S.from, tonumber(a.rg) or 18)) do
			spots[#spots + 1] = { pos = G.pos(o), model = o.model, h = o.height }
			if #spots >= 6 then
				break
			end
		end
		if #spots == 0 then
			return
		end
	elseif on == "target" or on == "area" then
		spots[1] = { pos = S.at, model = on == "target" and S.t and S.t.model or nil, h = S.t and S.t.height }
	else
		local me = S.me or S.src
		spots[1] = { pos = me and G.pos(me) or S.from, model = me and me.model, h = me and me.height }
	end
	local c = hex(a.c, S.c)
	local c2 = a.c2 and hex(a.c2, c) or nil
	for _, sp in ipairs(spots) do
		G.fx("bhfx", {
			k = a.k or "glyphs",
			tx = a.tx and tostring(a.tx) or nil,
			c = c,
			c2 = c2,
			n = tonumber(a.n),
			r = tonumber(a.r),
			dur = tonumber(a.dur),
			mode = a.mode,
			size = tonumber(a.size),
			pos = sp.pos,
			from = S.from,
			model = sp.model,
			h = sp.h or 4,
		})
	end
	if type(a.s) == "string" then
		sfx(S, a.s, tonumber(a.sp2))
	end
end

-- evento d'entrata: un'azione (di solito show) quando la cosa appare
PASSIVE.intro = function(S, a)
	local act = ACT[a.act or "show"]
	if act then
		G.after(0.4, function()
			if not S.me or S.me.alive ~= false then
				pcall(act, S, a)
			end
		end, "intro comportamento")
	end
end

---------------------------------------------------------------------
-- esecuzione
---------------------------------------------------------------------
local function ctxUnit(e, item, u, rec, t)
	local tp = t and G.pos(t) or (u.pos + (u.facing or V3(0, 0, -1)) * 15)
	local from = G.pos(u) + UP * math.clamp((u.height or 4) * 0.5, 1, 8)
	local ps = rec and rec.ps
	return {
		id = item.id,
		e = e,
		item = item,
		src = u,
		me = u,
		t = t,
		at = tp,
		from = from,
		dir = flat(tp - from),
		c = hex(e.c, item.colors and item.colors[1]),
		bag = rec or u,
		owner = ps and ps.unit,
		ps = ps,
		snd = e.s,
		pitch = e.sp,
	}
end

local function ctxPlayer(e, item, ps, bag)
	local u = ps.unit
	local root = u.root
	local from = root.Position + UP
	local aim = ps.aim and typeof(ps.aim.pos) == "Vector3" and ps.aim.pos or (from + root.CFrame.LookVector * 30)
	local dir = flat(aim - from)
	local S = {
		id = item.id,
		e = e,
		item = item,
		src = u,
		me = nil,
		from = from,
		dir = dir,
		c = hex(e.c, item.colors and item.colors[1]),
		bag = bag or ps,
		owner = u,
		ps = ps,
		snd = e.s,
		pitch = e.sp,
	}
	local best = inCone(S, from, dir, 40, 0.5)[1]
	S.t = best
	S.at = best and G.pos(best) or aim
	return S
end

local function runAct(S, a)
	local name = a[1]
	local f = ACT[name]
	if not f then
		return false
	end
	Behaviors.fired[S.id] = (Behaviors.fired[S.id] or 0) + 1
	Behaviors.acts[name] = (Behaviors.acts[name] or 0) + 1
	local me = S.me
	local an = a.an or DEF_AN[name]
	local function go()
		if me and me.isNpc and an and ACTIVE[an] then
			anim(me, an, tonumber(a.ad) or AN_DUR[an] or 0.5)
		end
		if me and me.model and me.model.Parent and not me.isPlayer then
			me.model:SetAttribute("Act", ACT_CAT[name] or "cast")
			me.model:SetAttribute("ActT", now())
		end
		if type(a.cs) == "string" then
			sfx(S, a.cs, tonumber(a.cp))
		end
		local ok, err = pcall(f, S, a)
		if not ok then
			G.report("comportamento " .. tostring(S.id) .. " " .. tostring(name), err)
			return false
		end
		return true
	end
	-- carica (wu = secondi): si prepara, ronza, poi colpisce
	local wu = tonumber(a.wu)
	if wu and wu > 0 then
		wu = math.min(wu, 1.5)
		if me and me.isNpc then
			anim(me, "windup", wu)
		end
		G.fx("sfx", { key = a.ws or "hover", pos = S.from, p = 0.6 })
		G.fx("warn", { pos = G.ground(S.at or S.from), r = tonumber(a.r) or 5, time = wu, c = S.c })
		G.after(wu, function()
			if not me or me.alive ~= false then
				go()
			end
		end, "carica comportamento")
		return true
	end
	return go()
end
Behaviors.run = runAct

local function title(S, pos)
	local t = S.e.t
	if type(t) == "string" and t ~= "" then
		G.fx("super", { pos = pos + UP * 3, text = string.sub(t, 1, 16), c = S.c })
	end
end

local function runPassives(S)
	local p = S.e.p
	if type(p) ~= "table" then
		return
	end
	for _, a in ipairs(p) do
		local f = PASSIVE[a[1]]
		if f then
			local ok, err = pcall(f, S, a)
			if not ok then
				G.report("passiva " .. tostring(S.id), err)
			end
		end
	end
end

local HOVER = { fly = 6, flap = 6, hover = 3, glide = 7, float = 2, levitate = 2, drift = 3, orbit = 2, swim = 2 }

-- voce: un suono suo ogni tanto (abbaia, ronza, cigola...), con un cenno del corpo
local function startVoice(e, u)
	if type(e.vo) ~= "string" or e.vo == "" or u.bhVoice then
		return
	end
	u.bhVoice = true
	local function speak()
		if not u.alive then
			return
		end
		G.fx("sfx", { key = e.vo, pos = G.pos(u), p = (tonumber(e.vp) or 1) * (0.93 + math.random() * 0.14) })
		if u.isNpc and not u.moveAnim then
			anim(u, "nod", 0.4)
		end
		G.after(5 + math.random() * 4, speak, "voce comportamento")
	end
	G.after(0.6 + math.random() * 0.6, speak, "voce comportamento")
end

-- unita' (creatura, oggetto, cosa caduta): movimento + mossa speciale a turno
local function setupUnit(e, item, u, rec)
	if e.mv then
		u.motion = e.mv
		u.seed = u.seed or math.random() * 6
		if HOVER[e.mv] and (u.hover or 0) < HOVER[e.mv] and not u.skyDrop then
			u.hover = HOVER[e.mv]
		end
	end
	local acts = e.a
	local S0 = ctxUnit(e, item, u, rec, nil)
	runPassives(S0)
	startVoice(e, u)
	if type(acts) ~= "table" or #acts == 0 then
		return
	end
	local idx = 0
	local shown = false
	local prev = u.special
	u.special = {
		every = e.e or 3.5,
		range = e.rg or 30,
		next = now() + (e.first or 1.2),
		fn = function(me, t, d)
			if prev and prev.fn and math.random() < 0.3 then
				return prev.fn(me, t, d, G)
			end
			idx = idx % #acts + 1
			local S = ctxUnit(e, item, me, rec, t)
			local ok = runAct(S, acts[idx])
			-- uno "show" (solo scena) porta con se' l'azione dopo
			local guard = 0
			while acts[idx][1] == "show" and #acts > 1 and guard < #acts do
				guard = guard + 1
				idx = idx % #acts + 1
				ok = runAct(ctxUnit(e, item, me, rec, t), acts[idx]) or ok
			end
			if ok and not shown then
				shown = true
				title(S, G.pos(me) + UP * (me.height or 4))
			end
			return ok
		end,
	}
end

-- arma in mano: ogni "w" colpi parte un'azione (a turno)
local function weaponUse(e, item, ps, w)
	local acts = e.a
	if type(acts) ~= "table" or #acts == 0 then
		return
	end
	local nth = e.w or 3
	local n = (w and w.n) or 1
	if n % nth ~= 0 then
		return
	end
	-- passi: ogni "show" va insieme alla prossima azione vera (quelli in fondo con la prima)
	local steps = e.wSteps
	if not steps then
		steps = {}
		local pend = {}
		for _, a in ipairs(acts) do
			if a[1] == "show" then
				table.insert(pend, a)
			else
				table.insert(pend, a)
				table.insert(steps, pend)
				pend = {}
			end
		end
		if #steps == 0 then
			steps = { pend }
		elseif #pend > 0 then
			for i = #pend, 1, -1 do
				table.insert(steps[1], 1, pend[i])
			end
		end
		e.wSteps = steps
	end
	local step = steps[(math.floor(n / nth) - 1) % #steps + 1]
	local S = ctxPlayer(e, item, ps, w)
	local ok = false
	for _, a in ipairs(step) do
		ok = runAct(S, a) or ok
	end
	if ok and n == nth then
		title(S, S.from + UP * 2)
	end
end

-- potere (entra nel giocatore): parte tutto una volta
local function powerUse(e, item, ps)
	local acts = e.a
	if type(acts) ~= "table" then
		return
	end
	local S = ctxPlayer(e, item, ps, ps.lastPowerBag or {})
	ps.lastPowerBag = {}
	S.bag = ps.lastPowerBag
	for i, a in ipairs(acts) do
		G.after((i - 1) * 0.6, function()
			if ps.unit and ps.unit.alive then
				local S2 = ctxPlayer(e, item, ps, S.bag)
				runAct(S2, a)
			end
		end, "potere comportamento")
	end
	title(S, S.from + UP * 2)
end

-- struttura (muro, torretta...) o idea senza unita': emettitore fermo nel punto per un po'
local function anchorUse(e, item, rec, spot)
	local acts = e.a
	if type(acts) ~= "table" or #acts == 0 then
		return
	end
	local ps = rec.ps
	if not ps or not ps.unit then
		return
	end
	local src = ps.unit
	local pos = G.ground(spot)
	local life = e.life or 12
	local t0 = now()
	local nextAt = t0 + 1.2
	local idx = 0
	local bag = {}
	G.step(function()
		local tn = now()
		if tn - t0 > life or not src.alive then
			return false
		end
		if tn >= nextAt then
			nextAt = tn + (e.e or 3.5)
			local t = G.nearestEnemy(src.team, pos, e.rg or 30)
			if t then
				idx = idx % #acts + 1
				local tp = G.pos(t)
				local S = {
					id = item.id,
					e = e,
					item = item,
					src = src,
					me = nil,
					t = t,
					at = tp,
					from = pos + UP * 3,
					dir = flat(tp - pos),
					c = hex(e.c, item.colors and item.colors[1]),
					bag = bag,
					owner = src,
					ps = ps,
					snd = e.s,
					pitch = e.sp,
				}
				runAct(S, acts[idx])
			end
		end
	end, "struttura comportamento")
end

---------------------------------------------------------------------
-- adattatore: riga di dati -> firma
---------------------------------------------------------------------
local cache = {}

function Behaviors.sigFor(item)
	if not item or item.mystery then
		return nil
	end
	local e = DATA[item.id]
	if not e then
		return nil
	end
	local c = cache[item.id]
	if c then
		return c
	end
	local sig = {
		behavior = e,
		onUnit = function(u, rec)
			setupUnit(e, item, u, rec)
		end,
		onUse = function(ps, it, w)
			if w then
				weaponUse(e, it or item, ps, w)
			else
				powerUse(e, it or item, ps)
			end
		end,
		onSpawn = function(rec)
			if rec.route ~= "big" and #rec.units == 0 then
				anchorUse(e, rec.item, rec, Behaviors.lastSpot or (rec.ps.unit and G.pos(rec.ps.unit)) or V3())
			end
			if e.s then
				local u = rec.units[1]
				G.fx("sfx", { key = e.s, p = e.sp, pos = u and G.pos(u) or (rec.ps.unit and G.pos(rec.ps.unit)) })
			end
		end,
		onLand = function(rec, me)
			local acts = e.a
			if type(acts) == "table" and acts[1] then
				local t = G.nearestEnemy(me.team, me.pos, 30)
				runAct(ctxUnit(e, rec.item, me, rec, t), acts[1])
			end
		end,
	}
	if e.mv and item.kind ~= "build" then
		sig.spec = { animStyle = "bh" }
	end
	cache[item.id] = sig
	return sig
end

-- firma fatta a mano: resta la sua, si aggiunge solo il movimento e le passive della voce
local merged = {}
function Behaviors.merge(sig, item)
	local e = DATA[item.id]
	if not e then
		return sig
	end
	-- cache per id (piu' voci possono condividere la stessa tabella di firma)
	local m = merged[item.id]
	if m and m.bhBase == sig then
		return m
	end
	m = {}
	for k, v in pairs(sig) do
		m[k] = v
	end
	local orig = sig.onUnit
	m.onUnit = function(u, rec, g)
		if orig then
			orig(u, rec, g)
		end
		if e.mv then
			u.motion = e.mv
			u.seed = u.seed or math.random() * 6
		end
		runPassives(ctxUnit(e, item, u, rec, nil))
		startVoice(e, u)
	end
	m.behavior = e
	m.bhBase = sig
	merged[item.id] = m
	return m
end

---------------------------------------------------------------------
-- aggancio
---------------------------------------------------------------------
function Behaviors.init(g)
	G = g
	Behaviors.load()
	local server = script.Parent
	-- 1) movimento: Npc.offset + movimento della voce
	local okN, Npc = pcall(require, server:FindFirstChild("Npc"))
	if okN and type(Npc) == "table" and Npc.offset and not Npc.bhPatched then
		Npc.bhPatched = true
		local orig = Npc.offset
		Npc.offset = function(u, t)
			local cf = orig(u, t)
			if u.motion then
				cf = cf * Behaviors.motionCF(u, t)
			end
			return cf
		end
	end
	-- 2) firme: quella fatta a mano se c'e', se no quella dei dati
	local S = G.Signatures
	if S and S.get and not S.bhPatched then
		S.bhPatched = true
		local orig = S.get
		S.get = function(item)
			local s = orig(item)
			if s then
				return Behaviors.merge(s, item)
			end
			return Behaviors.sigFor(item)
		end
	end
	-- 3) il punto dove appare l'idea (serve alle strutture)
	local okI, Ideas = pcall(require, server:FindFirstChild("Ideas"))
	if okI and type(Ideas) == "table" and Ideas.spawn and not Ideas.bhPatched then
		Ideas.bhPatched = true
		local origSpawn = Ideas.spawn
		Ideas.spawn = function(ps, item, spot, dir)
			Behaviors.lastSpot = spot
			return origSpawn(ps, item, spot, dir)
		end
	end
end

return Behaviors
