--[[
	CORE: il "contesto" G che tutti i moduli del server si passano.

	Unita' (chiunque si possa colpire): giocatori, alleati evocati, nemici, strutture.
	  u.model   il Model             u.root   la parte che ne da' la posizione
	  u.team    squadra ("players", "p<id>" in PvP, "enemies")
	  u.player  il Player se e' un giocatore     u.owner  il Player che l'ha creata (alleati, strutture)
	  u.hp/u.maxHp  vita (per i giocatori e' quella dell'Humanoid)
	  u.radius  quanto e' "grossa" per i colpi
	  u.status  stati attivi: nome -> { t = fine, p = forza, src = unita' }
	  u.buffs   potenziamenti: { stat, amt, t }
	  u.shield  scudo attivo (vedi Kinds/shield)
	Il resto sono funzioni: G.damage, G.heal, G.knock, G.explode, G.status, G.targets...
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local G = {}
local zoneStepProxy -- impostato in fondo al file

G.units = {}
G.unitByModel = {}
G.players = {} -- Player -> stato del giocatore (slot, ultimate, carica...)
G.steps = {}
G.uidCounter = 0

function G.init(shared, remotes, config)
	G.Shared = shared
	G.Remotes = remotes
	G.Config = config
	G.Tipi = require(shared.Tipi)
	G.Colori = require(shared.Colori)
	G.Archivio = require(shared.Archivio)
	G.Parser = require(shared.Parser)
	G.Kit = require(shared.Modelli.Kit)
	G.Elenco = require(shared.Modelli.Elenco)
	G.Elementi = require(shared.Elementi)
	G.Archivio.load()

	local world = workspace:FindFirstChild("ArenaIdee")
	if not world then
		world = Instance.new("Folder")
		world.Name = "ArenaIdee"
		world.Parent = workspace
	end
	G.World = world
	G.Folders = {}
	local names = { "Npcs", "Objects", "Effects", "Projectiles" }
	for i = 1, #names do
		local f = world:FindFirstChild(names[i])
		if not f then
			f = Instance.new("Folder")
			f.Name = names[i]
			f.Parent = world
		end
		G.Folders[names[i]] = f
	end

	G.step(zoneStepProxy, "zone")
	RunService.Heartbeat:Connect(G.tick)
end

function G.now()
	return os.clock()
end

function G.uid()
	G.uidCounter = G.uidCounter + 1
	return G.uidCounter
end

-- avvisa nel registro senza fermare il gioco
function G.report(where, err)
	warn("[ArenaIdee] errore in " .. tostring(where) .. ": " .. tostring(err))
end

---------------------------------------------------------------------
-- ciclo per fotogramma: G.step(fn) -> fn(dt) viene chiamata a ogni Heartbeat finche' non ritorna false
---------------------------------------------------------------------
function G.step(fn, name)
	G.steps[#G.steps + 1] = { fn = fn, name = name or "step" }
end

function G.tick(dt)
	dt = math.min(dt, 0.1)
	if G.unitsDirty then
		G.unitsDirty = false
		local alive = {}
		for i = 1, #G.units do
			if G.units[i].alive then
				alive[#alive + 1] = G.units[i]
			end
		end
		G.units = alive
	end
	local list = G.steps
	local keep = {}
	G.steps = keep
	for i = 1, #list do
		local s = list[i]
		local ok, res = pcall(s.fn, dt)
		if not ok then
			G.report(s.name, res)
		elseif res ~= false then
			keep[#keep + 1] = s
		end
	end
	-- quelli aggiunti durante il giro sono finiti in G.steps (= keep): niente da fare
	G.tickUnits(dt)
end

-- dopo t secondi (protetto)
function G.after(t, fn, name)
	task.delay(t, function()
		local ok, err = pcall(fn)
		if not ok then
			G.report(name or "after", err)
		end
	end)
end

---------------------------------------------------------------------
-- unita'
---------------------------------------------------------------------
function G.addUnit(u)
	u.id = G.uid()
	u.status = u.status or {}
	u.buffs = u.buffs or {}
	u.alive = true
	u.radius = u.radius or 2
	u.vel = u.vel or Vector3.new()
	u.mods = { speed = 1, power = 1, armor = 0, jump = 1 }
	G.units[#G.units + 1] = u
	G.unitByModel[u.model] = u
	return u
end

function G.removeUnit(u)
	u.alive = false
	if G.unitByModel[u.model] == u then
		G.unitByModel[u.model] = nil
	end
	-- tolto dall'elenco solo al prossimo frame: chi sta scorrendo G.units non trova buchi
	G.unitsDirty = true
	if u.shield and u.shield.part then
		u.shield.part:Destroy()
	end
end

function G.unitOf(inst)
	local m = inst
	while m and m ~= workspace do
		local u = G.unitByModel[m]
		if u then
			return u
		end
		m = m.Parent
	end
	return nil
end

function G.pos(u)
	if u.root and u.root.Parent then
		return u.root.Position
	end
	return Vector3.new(0, -1000, 0)
end

-- squadra di un giocatore
function G.teamOf(player)
	if G.Config.PvP then
		return "p" .. tostring(player.UserId)
	end
	return "players"
end

function G.isEnemy(a, b)
	if a == b then
		return false
	end
	return a.team ~= b.team
end

-- unita' nemiche di "team" entro "radius" da pos, piu' vicine per prime: { {u=, d=}, ... }
function G.targets(team, pos, radius, opts)
	local out = {}
	for i = 1, #G.units do
		local u = G.units[i]
		if u.alive and u.team ~= team and not (opts and opts.noBuild and u.isBuild) and not u.untargetable then
			local d = (G.pos(u) - pos).Magnitude - u.radius
			if d <= radius then
				out[#out + 1] = { u = u, d = d }
			end
		end
	end
	table.sort(out, function(a, b)
		return a.d < b.d
	end)
	return out
end

function G.allies(team, pos, radius)
	local out = {}
	for i = 1, #G.units do
		local u = G.units[i]
		if u.alive and u.team == team then
			local d = (G.pos(u) - pos).Magnitude - u.radius
			if d <= radius then
				out[#out + 1] = { u = u, d = d }
			end
		end
	end
	return out
end

function G.nearestEnemy(team, pos, radius)
	local list = G.targets(team, pos, radius or 1000)
	for i = 1, #list do
		if not list[i].u.invisible then
			return list[i].u, list[i].d
		end
	end
	return nil
end

---------------------------------------------------------------------
-- vita
---------------------------------------------------------------------
function G.getHp(u)
	if u.hum then
		return u.hum.Health, u.hum.MaxHealth
	end
	return u.hp or 0, u.maxHp or 1
end

local function setHp(u, v)
	if u.hum then
		u.hum.Health = math.max(0, math.min(u.hum.MaxHealth, v))
	else
		u.hp = math.max(0, math.min(u.maxHp or 1, v))
		if u.onHp then
			u.onHp(u)
		end
	end
end

function G.heal(u, amount, src)
	if not u or not u.alive or amount <= 0 then
		return
	end
	local hp = G.getHp(u)
	setHp(u, hp + amount)
	G.fx("heal", { pos = G.pos(u), amt = math.floor(amount + 0.5) })
end

-- carica della mossa finale (per il giocatore che possiede l'unita')
function G.charge(player, amount)
	local ps = player and G.players[player]
	if not ps or not amount or amount <= 0 then
		return
	end
	ps.charge = math.min(100, (ps.charge or 0) + amount)
end

-- vero se "player" e' un giocatore vero (un bot e' una tabella)
function G.isRealPlayer(player)
	return typeof(player) == "Instance" and player:IsA("Player")
end

function G.ownerOf(u)
	if not u then
		return nil
	end
	return u.player or u.owner
end

function G.kill(u, killer)
	if not u.alive then
		return
	end
	u.alive = false
	if u.onDeath then
		local ok, err = pcall(u.onDeath, u, killer)
		if not ok then
			G.report("onDeath", err)
		end
	end
	if G.onKill then
		local ok, err = pcall(G.onKill, u, killer)
		if not ok then
			G.report("onKill", err)
		end
	end
end

-- classifica di Roblox (leaderstats): aggiunge "amt" alla voce "name" del giocatore
function G.stat(player, name, amt)
	if not G.isRealPlayer(player) then
		return
	end
	local ls = player:FindFirstChild("leaderstats")
	local v = ls and ls:FindFirstChild(name)
	if v then
		v.Value = v.Value + amt
	end
end

---------------------------------------------------------------------
-- effetti (fx): parole -> insieme
---------------------------------------------------------------------
function G.fxSet(str)
	local set = {}
	if type(str) == "string" then
		for w in string.gmatch(str, "[^,%s]+") do
			set[w] = true
		end
	elseif type(str) == "table" then
		for k, v in pairs(str) do
			if v then
				set[k] = true
			end
		end
	end
	return set
end

-- colore tipico di un effetto (per scintille, numeri, esplosioni)
local FX_COLORS = {
	fire = Color3.fromRGB(255, 120, 30),
	ice = Color3.fromRGB(150, 220, 255),
	shock = Color3.fromRGB(255, 240, 90),
	poison = Color3.fromRGB(120, 255, 60),
	explode = Color3.fromRGB(255, 160, 60),
	holy = Color3.fromRGB(255, 245, 190),
	dark = Color3.fromRGB(120, 40, 170),
	water = Color3.fromRGB(60, 150, 255),
	wind = Color3.fromRGB(210, 240, 255),
	earth = Color3.fromRGB(140, 105, 70),
	drain = Color3.fromRGB(200, 20, 40),
	gold = Color3.fromRGB(255, 205, 50),
	love = Color3.fromRGB(255, 110, 180),
	sound = Color3.fromRGB(200, 170, 255),
	gravity = Color3.fromRGB(90, 60, 200),
	confuse = Color3.fromRGB(230, 120, 255),
	heal = Color3.fromRGB(90, 255, 120),
}
G.FxColors = FX_COLORS

function G.fxColor(fx, fallback)
	if fx then
		for name, c in pairs(FX_COLORS) do
			if fx[name] then
				return c
			end
		end
	end
	return fallback or Color3.fromRGB(255, 255, 255)
end

---------------------------------------------------------------------
-- stati
---------------------------------------------------------------------
-- nomi: burn, poison, freeze, stun, slow, sticky, confuse, charm, blind, shrink, lift, glue
local HARD_CC = { stun = true, freeze = true, sleep = true, grab = true, charm = true, glue = true }

function G.status(u, name, time, power, src)
	if not u or not u.alive or u.isBuild then
		return
	end
	if u.immune and u.immune[name] then
		return
	end
	local now = G.now()
	-- giocatori: niente blocchi a catena (dura meta' e poi un attimo di immunita')
	if u.isPlayer and HARD_CC[name] and src ~= u then
		if u.ccImmune and now < u.ccImmune then
			return
		end
		time = time * 0.5
		u.ccImmune = now + time + 2
	end
	local s = u.status[name]
	if s and s.t > now + time then
		return
	end
	u.status[name] = { t = now + time, p = power or 1, src = src }
	if name == "burn" and u.status.freeze then
		u.status.freeze = nil
	end
	G.fx("status", { model = u.model, name = name, time = time })
end

function G.has(u, name)
	local s = u.status[name]
	return s ~= nil and s.t > G.now()
end

function G.clearStatus(u, name)
	u.status[name] = nil
	G.fx("status", { model = u.model, name = name, time = 0 })
end

-- non puo' muoversi
function G.stuck(u)
	return G.has(u, "stun") or G.has(u, "freeze") or G.has(u, "glue") or G.has(u, "lift") or G.has(u, "sleep") or G.has(u, "grab") or (u.frozenTime and u.frozenTime > G.now())
end

-- non puo' attaccare
function G.disabled(u)
	return G.has(u, "stun") or G.has(u, "freeze") or G.has(u, "charm") or G.has(u, "sleep") or G.has(u, "grab") or (u.frozenTime and u.frozenTime > G.now())
end

---------------------------------------------------------------------
-- spinta
---------------------------------------------------------------------
function G.knock(u, vel)
	if not u or not u.alive or u.isBuild or u.anchoredKnock then
		return
	end
	if u.mods and u.mods.armor >= 0.75 then
		vel = vel * 0.3
	end
	vel = vel * G.Config.KnockScale
	if u.player and G.isRealPlayer(u.player) then
		G.Remotes.Motion:FireClient(u.player, "knock", vel)
	elseif u.player and u.root then
		-- bot: spinta fisica sul suo personaggio
		u.root.AssemblyLinearVelocity = vel
	else
		u.vel = vel
		u.airborne = true
	end
end

-- movimento speciale del personaggio (lo esegue il client; per un bot lo fa il server)
function G.motion(u, kind, a, b)
	if not u or not u.player then
		return
	end
	if G.isRealPlayer(u.player) then
		G.Remotes.Motion:FireClient(u.player, kind, a, b)
	elseif u.root and typeof(a) == "Vector3" then
		u.root.AssemblyLinearVelocity = a
	end
end

-- direzione orizzontale da a verso b
function G.flatDir(a, b)
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	if d.Magnitude < 0.01 then
		return Vector3.new(0, 0, -1)
	end
	return d.Unit
end

---------------------------------------------------------------------
-- danno
---------------------------------------------------------------------
--[[ info:
	fx     insieme di effetti   dir   direzione del colpo (per la spinta)
	knock  forza della spinta    pos   punto dell'impatto (per gli effetti)
	noChain / noExplode  per non far rimbalzare effetti all'infinito
]]
function G.damage(src, target, amount, info)
	if not target or not target.alive then
		return 0
	end
	info = info or {}
	if src and not G.isEnemy(src, target) and not info.self then
		return 0
	end
	if target.invulnerable then
		return 0
	end
	-- schivata (firma del gatto): il primo colpo va a vuoto
	if target.dodge and target.dodge > 0 and src then
		target.dodge = target.dodge - 1
		G.fx("super", { pos = G.pos(target) + Vector3.new(0, 3, 0), text = "8 LIVES!", c = Color3.fromRGB(255, 200, 120) })
		G.fx("poof", { pos = G.pos(target), r = 3 })
		return 0
	end
	local fx = info.fx or {}
	local now = G.now()
	if src and src.mods then
		amount = amount * src.mods.power
	end
	if fx.holy and target.team == "enemies" then
		amount = amount * 1.5
	end
	if target.mods then
		amount = amount * (1 - math.min(0.9, target.mods.armor))
	end
	-- contromossa elementale: acqua > fuoco > ghiaccio > elettrico > acqua (x1.5, scritta SUPER!)
	local superHit = nil
	if src and G.Elementi then
		local atkEl = G.Elementi.of(fx)
		local defEl = target.element or (target.item and G.Elementi.of(target.item.fx))
		if G.Elementi.mult(atkEl, defEl) > 1 then
			amount = amount * G.Elementi.BONUS
			superHit = atkEl
		end
	end
	-- parata (firma dello scudo): il primo colpo nella finestra torna indietro al 70%
	if target.parryUntil and now < target.parryUntil and src and src ~= target and not info.reflected then
		target.parryUntil = nil
		G.fx("super", { pos = G.pos(target) + Vector3.new(0, 3, 0), text = "PARRY!", c = Color3.fromRGB(150, 220, 255) })
		G.fx("shieldhit", { model = target.model, pos = info.pos or G.pos(target) })
		if src.alive then
			G.damage(target, src, amount * 0.7, { fx = {}, reflected = true, noChain = true, noExplode = true })
		end
		return 0
	end
	-- scudo
	local sh = target.shield
	if sh and sh.t > now and sh.hp > 0 then
		local blocked = true
		if sh.mode == "front" and info.dir then
			local look = target.root.CFrame.LookVector
			blocked = look:Dot(-info.dir) > 0.2
		end
		if blocked then
			local absorbed = math.min(sh.hp, amount)
			sh.hp = sh.hp - absorbed
			amount = amount - absorbed
			G.fx("shieldhit", { model = target.model, pos = info.pos or G.pos(target) })
			if sh.mode == "reflect" and src and src.alive then
				G.damage(target, src, absorbed * 0.6, { fx = {}, noChain = true, noExplode = true })
			end
			if sh.hp <= 0 and sh.onBreak then
				sh.onBreak()
			end
			if amount <= 0 then
				return 0
			end
		end
	end

	-- chi vola prende il doppio dai raggi
	if info.beam and (target.flying or target.animStyle == "fly") then
		amount = amount * 2
	end
	if target.sleepBonus and G.has(target, "sleep") then
		amount = amount * target.sleepBonus
	end
	amount = math.max(1, math.floor(amount + 0.5))
	if target.status.sleep and not fx.sleep and (target.sleepSince or 0) < now - 0.3 then
		G.clearStatus(target, "sleep")
	end
	local hp = G.getHp(target)
	setHp(target, hp - amount)
	target.lastHit = now
	target.hitAt = now
	target.lastAttacker = src
	-- agganci delle mosse firma: chi ascolta i colpi presi da questa unita' (S.onHurt)
	local hooks = target.hurtHooks
	if hooks then
		for i = #hooks, 1, -1 do
			local h = hooks[i]
			if h.dead or (h.untilT and now > h.untilT) then
				table.remove(hooks, i)
			else
				local ok, err = pcall(h.fn, amount, src, info)
				if not ok then
					table.remove(hooks, i)
					G.report("aggancio colpi presi", err)
				end
			end
		end
	end

	local pos = info.pos or G.pos(target)
	if G.Config.DamageNumbers then
		G.fx("hit", { pos = pos + Vector3.new(0, 2, 0), amt = amount, c = G.fxColor(fx, nil) })
	end
	if superHit and (not target.superAt or now - target.superAt > 0.6) then
		target.superAt = now
		G.fx("super", { pos = pos + Vector3.new(0, 3.5, 0), c = G.Elementi.COLOR[superHit], el = superHit })
	end

	-- carica della mossa finale (solo colpendo combattenti) e registro per gli assist
	local owner = G.ownerOf(src)
	if owner and target.isFighter then
		G.charge(owner, amount * (G.Config.FinisherChargePerDamage or 0))
		target.damagers = target.damagers or {}
		target.killedBy = (src.item and src.item.label) or src.heldLabel or nil
		if owner ~= target.player then
			target.damagers[owner] = now
		end
		local ops = G.players[owner]
		if ops then
			ops.damageDone = (ops.damageDone or 0) + amount
		end
	end

	G.applyFx(src, target, amount, fx, info)
	if src and src.alive and src.mods and (src.mods.lifesteal or 0) > 0 then
		G.heal(src, amount * src.mods.lifesteal, src)
	end
	if src and src.alive and target.mods and (target.mods.reflect or 0) > 0 and not info.reflected then
		G.damage(target, src, amount * target.mods.reflect, { fx = {}, reflected = true, noChain = true, noExplode = true })
	end

	-- spinta
	local knock = info.knock or 0
	if fx.knock then
		knock = knock + 45
	end
	if knock > 0 then
		local dir = info.dir
		if not dir and src then
			dir = G.flatDir(G.pos(src), G.pos(target))
		end
		dir = dir or Vector3.new(0, 0, -1)
		G.knock(target, Vector3.new(dir.X, 0, dir.Z) * knock + Vector3.new(0, knock * 0.45, 0))
	end

	local nhp = G.getHp(target)
	if nhp <= 0 then
		G.kill(target, src)
	end
	return amount
end

-- effetti secondari di un colpo
function G.applyFx(src, target, amount, fx, info)
	if fx.fire then
		G.status(target, "burn", 3, math.max(2, amount * 0.12), src)
		if target.status.freeze then
			G.clearStatus(target, "freeze")
		end
	end
	if fx.ice then
		G.status(target, "freeze", 1.4, 1, src)
	end
	if fx.poison then
		G.status(target, "poison", 5, math.max(1.5, amount * 0.08), src)
	end
	if fx.slow then
		G.status(target, "slow", 3, 0.5, src)
	end
	if fx.stun then
		G.status(target, "stun", 1.1, 1, src)
	end
	if fx.sticky then
		G.status(target, "sticky", 3, 0.6, src)
	end
	if fx.confuse then
		G.status(target, "confuse", 3, 1, src)
	end
	if fx.love then
		G.status(target, "charm", 2.5, 1, src)
	end
	if fx.dark then
		G.status(target, "blind", 3, 1, src)
	end
	if fx.shrink then
		G.status(target, "shrink", 4, 0.6, src)
	end
	if fx.sound then
		G.status(target, "stun", 0.5, 1, src)
	end
	if fx.sleep then
		G.status(target, "sleep", 4, 1, src)
		target.sleepSince = G.now()
	end
	if fx.water and target.status.burn then
		G.clearStatus(target, "burn")
	end
	if fx.water then
		info.knock = (info.knock or 0) + 20
	end
	if fx.wind then
		G.knock(target, Vector3.new(0, 55, 0))
	end
	if fx.gravity then
		G.status(target, "stun", 0.8, 1, src)
		G.knock(target, Vector3.new(0, -60, 0))
	end
	if fx.bounce then
		G.knock(target, Vector3.new(0, 70, 0))
	end
	if src and src.alive and (fx.drain or fx.heal) then
		G.heal(src, amount * (fx.drain and 0.5 or 0.25), src)
	end
	if fx.gold then
		G.fx("coins", { pos = G.pos(target) })
		local owner = G.ownerOf(src)
		if owner then
			G.charge(owner, 2)
		end
	end
	if fx.shock and not info.noChain then
		local others = G.targets(src and src.team or "none", G.pos(target), 14)
		local jumps = 0
		for i = 1, #others do
			local o = others[i].u
			if o ~= target and jumps < 2 then
				jumps = jumps + 1
				G.fx("bolt", { from = G.pos(target), to = G.pos(o) })
				G.damage(src, o, amount * 0.5, { fx = { stun = true }, noChain = true, noExplode = true })
			end
		end
		G.status(target, "stun", 0.35, 1, src)
	end
	if fx.earth and not info.noChain then
		local others = G.targets(src and src.team or "none", G.pos(target), 7)
		for i = 1, #others do
			local o = others[i].u
			if o ~= target then
				G.damage(src, o, amount * 0.3, { fx = {}, noChain = true, noExplode = true, knock = 25 })
			end
		end
		G.fx("quake", { pos = G.pos(target), r = 7 })
	end
	if fx.explode and not info.noExplode then
		G.explode(src, info.pos or G.pos(target), 8, amount * 0.5, { fx = {}, noExplode = true, skip = target })
	end
end

-- esplosione: danno che cala con la distanza e spinta verso l'esterno
function G.explode(src, pos, radius, dmg, opts)
	opts = opts or {}
	local fx = opts.fx or {}
	G.fx("boom", { pos = pos, r = radius, c = G.fxColor(fx, Color3.fromRGB(255, 150, 50)) })
	local team = src and src.team or "none"
	local list = G.targets(team, pos, radius)
	for i = 1, #list do
		local t = list[i]
		if t.u ~= opts.skip then
			local f = 1 - 0.5 * math.clamp(t.d / radius, 0, 1)
			local dir = G.flatDir(pos, G.pos(t.u))
			G.damage(src, t.u, dmg * f, { fx = fx, dir = dir, knock = (opts.knock or 55) * f, pos = G.pos(t.u), noExplode = true, noChain = opts.noChain })
		end
	end
end

---------------------------------------------------------------------
-- effetti visivi: li disegnano i client
---------------------------------------------------------------------
function G.fx(name, data)
	G.Remotes.Fx:FireAllClients(name, data)
end

-- messaggio a un giocatore (solo testi del gioco: mai quello che ha scritto un altro)
function G.notify(player, text, kind)
	if player and G.isRealPlayer(player) then
		G.Remotes.Notify:FireClient(player, text, kind or "info")
	end
end

function G.notifyAll(text, kind)
	G.Remotes.Notify:FireAllClients(text, kind or "info")
end

---------------------------------------------------------------------
-- stati e potenziamenti nel tempo
---------------------------------------------------------------------
-- potenziamento: stat = speed / jump / power / armor / regen / invis / fly / giant / tiny
function G.buff(u, stat, amt, time)
	if not u or not u.alive then
		return
	end
	local now = G.now()
	for i = #u.buffs, 1, -1 do
		if u.buffs[i].stat == stat then
			table.remove(u.buffs, i)
		end
	end
	u.buffs[#u.buffs + 1] = { stat = stat, amt = amt, t = now + time }
	G.fx("buff", { model = u.model, stat = stat, time = time })
end

local function recompute(u, now)
	local speed, power, armor, jump = 1, 1, 0, 1
	local regen, reflect, lifesteal, lowgrav = 0, 0, 0, false
	local invisible, flying = false, false
	for i = #u.buffs, 1, -1 do
		local b = u.buffs[i]
		if b.t <= now then
			table.remove(u.buffs, i)
			if b.onEnd then
				pcall(b.onEnd)
			end
		else
			if b.stat == "speed" then
				speed = speed * b.amt
			elseif b.stat == "power" then
				power = power * b.amt
			elseif b.stat == "armor" then
				armor = armor + b.amt
			elseif b.stat == "jump" then
				jump = jump * b.amt
			elseif b.stat == "regen" then
				regen = regen + b.amt
			elseif b.stat == "reflect" then
				reflect = reflect + b.amt
			elseif b.stat == "lifesteal" then
				lifesteal = lifesteal + b.amt
			elseif b.stat == "gravity" then
				lowgrav = true
			elseif b.stat == "invis" then
				invisible = true
			elseif b.stat == "fly" then
				flying = true
			end
		end
	end
	if G.has(u, "slow") then
		speed = speed * (u.status.slow.p or 0.5)
	end
	if G.has(u, "sticky") then
		speed = speed * 0.7
		jump = 0
	end
	if G.has(u, "shrink") then
		power = power * 0.6
	end
	if G.stuck(u) then
		speed = 0
		jump = 0
	end
	u.mods.speed = speed
	u.mods.power = power
	u.mods.armor = armor
	u.mods.jump = jump
	u.mods.regen = regen
	u.mods.reflect = reflect
	u.mods.lifesteal = lifesteal
	u.lowGravity = lowgrav
	u.invisible = invisible
	u.flying = flying
end

local accum = 0
function G.tickUnits(dt)
	accum = accum + dt
	local now = G.now()
	local second = accum >= 0.5
	if second then
		accum = 0
	end
	for i = #G.units, 1, -1 do
		local u = G.units[i]
		if u and u.alive then
			recompute(u, now)
			if second then
				-- danni nel tempo (ogni mezzo secondo)
				local burn = u.status.burn
				if burn and burn.t > now then
					G.damage(burn.src, u, burn.p * 0.5, { fx = {}, noChain = true, noExplode = true, self = burn.src == nil })
				end
				local poison = u.status.poison
				if u.alive and poison and poison.t > now then
					G.damage(poison.src, u, poison.p * 0.5, { fx = {}, noChain = true, noExplode = true, self = poison.src == nil })
				end
				if u.alive and u.mods.regen > 0 then
					G.heal(u, u.mods.regen * 0.5, u)
				end
			end
			if u.player and u.hum then
				G.applyPlayerMods(u)
			end
		end
	end
end

-- velocita' e salto del personaggio di un giocatore
function G.applyPlayerMods(u)
	local hum = u.hum
	local ws = 16 * u.mods.speed * (u.formSpeed or 1)
	if math.abs(hum.WalkSpeed - ws) > 0.05 then
		hum.WalkSpeed = ws
	end
	local jp = 50 * u.mods.jump
	hum.UseJumpPower = true
	if math.abs(hum.JumpPower - jp) > 0.05 then
		hum.JumpPower = jp
	end
	local invis = u.invisible and true or false
	if u.model:GetAttribute("Invisible") ~= invis then
		u.model:SetAttribute("Invisible", invis)
	end
	local lg = u.lowGravity and true or false
	if u.model:GetAttribute("LowGravity") ~= lg then
		u.model:SetAttribute("LowGravity", lg)
	end
	local fly = u.flying and true or false
	if u.model:GetAttribute("Flying") ~= fly then
		u.model:SetAttribute("Flying", fly)
	end
end

---------------------------------------------------------------------
-- utilita' di geometria
---------------------------------------------------------------------
-- distanza di un punto da un segmento
function G.segDist(p, a, b)
	local ab = b - a
	local len2 = ab:Dot(ab)
	if len2 < 1e-6 then
		return (p - a).Magnitude, 0
	end
	local t = math.clamp((p - a):Dot(ab) / len2, 0, 1)
	return (p - (a + ab * t)).Magnitude, t
end

-- distanza minima tra due segmenti [p1,q1] e [p2,q2]
local function segSeg(p1, q1, p2, q2)
	local d1 = q1 - p1
	local d2 = q2 - p2
	local r = p1 - p2
	local a = d1:Dot(d1)
	local e = d2:Dot(d2)
	local f = d2:Dot(r)
	local s, t
	if a < 1e-6 and e < 1e-6 then
		return r.Magnitude
	end
	if a < 1e-6 then
		s = 0
		t = math.clamp(f / e, 0, 1)
	else
		local c = d1:Dot(r)
		if e < 1e-6 then
			t = 0
			s = math.clamp(-c / a, 0, 1)
		else
			local b = d1:Dot(d2)
			local denom = a * e - b * b
			if denom > 1e-6 then
				s = math.clamp((b * f - c * e) / denom, 0, 1)
			else
				s = 0
			end
			t = (b * s + f) / e
			if t < 0 then
				t = 0
				s = math.clamp(-c / a, 0, 1)
			elseif t > 1 then
				t = 1
				s = math.clamp((b - c) / a, 0, 1)
			end
		end
	end
	return ((p1 + d1 * s) - (p2 + d2 * t)).Magnitude
end

-- distanza tra un segmento (raggio, proiettile, linea) e il corpo di un'unita' (dai piedi alla testa):
-- cosi' un colpo mirato al busto di una creatura alta la prende anche se G.pos e' ai suoi piedi
function G.hitDist(u, a, b)
	local base, top
	if u.isPlayer then
		local p = G.pos(u)
		base = p - Vector3.new(0, 2.5, 0)
		top = p + Vector3.new(0, 1.5, 0)
	else
		local p = G.pos(u) + Vector3.new(0, u.hover or 0, 0)
		local h = math.max((u.height or 4) - (u.radius or 1), 0.5)
		base = p + Vector3.new(0, math.min(u.radius or 1, h), 0)
		top = p + Vector3.new(0, h, 0)
	end
	return segSeg(a, b, base, top)
end

-- punto del terreno sotto (o vicino a) pos
local groundParams = nil
function G.ground(pos)
	if not groundParams then
		groundParams = RaycastParams.new()
		groundParams.FilterType = Enum.RaycastFilterType.Exclude
	end
	groundParams.FilterDescendantsInstances = G.ignoreList()
	local hit = workspace:Raycast(pos + Vector3.new(0, 30, 0), Vector3.new(0, -200, 0), groundParams)
	if hit then
		return hit.Position
	end
	return Vector3.new(pos.X, G.floorY or 0, pos.Z)
end

-- cosa i raggi devono ignorare: personaggi, alleati, effetti, proiettili
local ignoreCache, ignoreTime = nil, -1
function G.ignoreList()
	local now = G.now()
	if ignoreCache and now - ignoreTime < 0.25 then
		return ignoreCache
	end
	local list = { G.World }
	local ps = Players:GetPlayers()
	for i = 1, #ps do
		if ps[i].Character then
			list[#list + 1] = ps[i].Character
		end
	end
	ignoreCache = list
	ignoreTime = now
	return list
end

-- dove il giocatore mira (limitato a una distanza massima e appoggiato a terra)
function G.aimPoint(u, aim, maxDist)
	local p = G.pos(u)
	local target = aim and aim.pos or (p + u.root.CFrame.LookVector * 20)
	local d = target - p
	local flat = Vector3.new(d.X, 0, d.Z)
	if flat.Magnitude > maxDist then
		target = p + flat.Unit * maxDist + Vector3.new(0, d.Y, 0)
	end
	return G.ground(target)
end

-- direzione di mira (dal punto "from")
function G.aimDir(u, aim, from)
	from = from or G.pos(u)
	local target = aim and aim.pos
	if not target then
		return u.root.CFrame.LookVector
	end
	local d = target - from
	if d.Magnitude < 0.5 then
		return u.root.CFrame.LookVector
	end
	return d.Unit
end


-- trascina un'unita' di "delta" studs (forze continue: calamite, vortici, risucchi)
function G.pull(u, delta)
	if not u or not u.alive or u.isBuild or u.anchoredKnock then
		return
	end
	-- un vettore "rotto" (NaN, da una direzione nulla) non deve spostare niente
	if delta.X ~= delta.X or delta.Y ~= delta.Y or delta.Z ~= delta.Z then
		return
	end
	if u.player then
		u.pullAcc = (u.pullAcc or Vector3.new()) + delta
		local now = G.now()
		if (u.pullSent or 0) + 0.2 <= now then
			local dt = now - (u.pullSent or (now - 0.2))
			u.pullSent = now
			G.motion(u, "push", u.pullAcc / math.clamp(dt, 0.1, 0.5))
			u.pullAcc = Vector3.new()
		end
	elseif u.isNpc then
		u.pos = G.ground(u.pos + Vector3.new(delta.X, 0, delta.Z))
		if delta.Y > 0.05 and not u.airborne then
			u.vel = Vector3.new(0, delta.Y * 30, 0)
			u.airborne = true
		end
	end
end

-- direzione con un po' di dispersione (gradi)
function G.spread(dir, deg)
	if not deg or deg <= 0 then
		return dir
	end
	local r = math.rad(deg)
	local cf = CFrame.lookAt(Vector3.new(), dir) * CFrame.Angles((math.random() - 0.5) * r, (math.random() - 0.5) * r, 0)
	return cf.LookVector
end

-- velocita' per arrivare in "t" secondi a "to" con gravita' g
function G.arcVel(from, to, t, g)
	local d = to - from
	return Vector3.new(d.X / t, d.Y / t + 0.5 * g * t, d.Z / t)
end

---------------------------------------------------------------------
-- ZONE: aree che fanno qualcosa ogni tot secondi (aure, scie, nuvole, pozze)
--   G.zone({ owner, pos, r, time, every, dmg, heal, fx, follow (unita'), visual (Part), onTick(z), onEnd(z) })
---------------------------------------------------------------------
local zones = {}
function G.zone(z)
	z.t = 0
	z.every = z.every or 0.5
	z.acc = z.every
	z.fx = z.fx or {}
	zones[#zones + 1] = z
	if z.visual then
		z.visual.Parent = G.Folders.Effects
		if z.visual:GetAttribute("Disc") then
			z.rot = CFrame.Angles(0, 0, math.rad(90))
		end
	end
	return z
end

function G.endZone(z)
	if z.dead then
		return
	end
	z.dead = true
	if z.onEnd then
		pcall(z.onEnd, z)
	end
	if z.visual then
		z.visual:Destroy()
	end
end

local function zoneStep(dt)
	local keep = {}
	for i = 1, #zones do
		local z = zones[i]
		if not z.dead then
			z.t = z.t + dt
			if z.follow then
				if z.follow.alive then
					z.pos = G.pos(z.follow) - Vector3.new(0, z.follow.isPlayer and 2.5 or 0, 0)
				else
					G.endZone(z)
				end
			end
			if not z.dead and z.visual then
				z.visual.CFrame = CFrame.new(z.pos + (z.offset or Vector3.new())) * (z.rot or CFrame.new())
			end
			z.acc = z.acc + dt
			if not z.dead and z.acc >= z.every then
				z.acc = 0
				if z.onTick then
					local ok, err = pcall(z.onTick, z)
					if not ok then
						G.report("zona", err)
					end
				else
					local team = z.owner and z.owner.team or "none"
					if z.heal then
						local list = G.allies(team, z.pos, z.r)
						for k = 1, #list do
							G.heal(list[k].u, z.heal, z.owner)
						end
					end
					if z.dmg and z.dmg > 0 then
						local list = G.targets(team, z.pos, z.r)
						for k = 1, #list do
							G.damage(z.owner, list[k].u, z.dmg, { fx = z.fx, pos = G.pos(list[k].u), noChain = true, knock = z.knock })
						end
					end
				end
			end
			if z.t >= z.time then
				G.endZone(z)
			end
		end
		if not z.dead then
			keep[#keep + 1] = z
		end
	end
	zones = keep
end

-- una sfera/disco trasparente per mostrare una zona
function G.zonePart(r, color, shape, transp)
	local p = Instance.new("Part")
	p.Name = "Zone"
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.ForceField
	p.Color = color or Color3.fromRGB(255, 255, 255)
	p.Transparency = transp or 0.2
	if shape == "disc" then
		p.Shape = Enum.PartType.Cylinder
		p.Size = Vector3.new(0.4, r * 2, r * 2)
		p:SetAttribute("Disc", true)
	else
		p.Shape = Enum.PartType.Ball
		p.Size = Vector3.new(r * 2, r * 2, r * 2)
	end
	return p
end

zoneStepProxy = zoneStep

return G
