--[[
	WAVES: ondate di nemici sempre piu' forti, con un boss ogni Config.BossEvery ondate.
	I nemici vengono presi dall'archivio (mostri, zombie, scheletri, animali feroci...).
	Attributi di Workspace per l'interfaccia: Wave (numero), WaveLeft (nemici rimasti), WaveState.
]]

local Players = game:GetService("Players")

local Waves = {}
local G

-- nemici preferiti (id dell'archivio); se mancano si usano gli evocabili adatti
local PREFERRED = {
	"zombie", "scheletro", "goblin", "orco", "mummia", "vampiro", "lupo", "ragno", "slime", "fantasma",
	"pipistrello", "troll", "lupo_mannaro", "minotauro", "golem", "demone", "strega", "pirata", "robot",
	"alieno", "dinosauro", "squalo", "orso", "scorpione", "serpente", "ciclope", "gargoyle", "yeti",
}
local BOSSES = { "drago", "titano", "kraken", "idra", "golem", "ciclope", "re_scheletro", "t_rex", "robot_gigante", "yeti" }
local ENEMY_ATK = { bite = true, charge = true, shoot = true, explode = true, leap = true, tank = true, swarm = true, fly = true, grab = true }

local pool, bossPool = {}, {}

local function buildPools()
	local seen = {}
	for i = 1, #PREFERRED do
		local e = G.Archivio.ById[PREFERRED[i]]
		if e and e.k == "summon" then
			pool[#pool + 1] = e
			seen[e.id] = true
		end
	end
	if #pool < 12 then
		for _, e in ipairs(G.Archivio.Items) do
			if e.k == "summon" and not seen[e.id] and ENEMY_ATK[e.p.atk or "bite"] and (e.cat == "Fantasy" or e.cat == "Animali" or e.cat == "Horror e feste") then
				pool[#pool + 1] = e
				seen[e.id] = true
				if #pool >= 40 then
					break
				end
			end
		end
	end
	for i = 1, #BOSSES do
		local e = G.Archivio.ById[BOSSES[i]]
		if e and e.k == "summon" then
			bossPool[#bossPool + 1] = e
		end
	end
	if #bossPool == 0 and #pool > 0 then
		bossPool[1] = pool[1]
	end
end

local state = { wave = 0, toSpawn = 0, spawnCd = 0, phase = "wait", timer = 0 }

local function alivePlayers()
	local n = 0
	for _, ps in pairs(G.players) do
		if ps.unit and ps.unit.alive then
			n = n + 1
		end
	end
	return n
end

local function enemiesAlive()
	local n = 0
	for i = 1, #G.units do
		local u = G.units[i]
		if u.alive and u.team == "enemies" and u.isNpc then
			n = n + 1
		end
	end
	return n
end

-- dove nasce un nemico: a 45-75 passi da un giocatore a caso (dentro l'arena), cosi' arriva presto
local function edgePoint()
	local c = G.Config.ArenaCenter
	local half = G.Config.ArenaSize * 0.45
	local around = c
	local list = {}
	for p, ps in pairs(G.players) do
		if ps.unit and ps.unit.alive then
			list[#list + 1] = G.pos(ps.unit)
		end
	end
	if #list > 0 then
		around = list[math.random(1, #list)]
	end
	local a = math.random() * math.pi * 2
	local r = 45 + math.random() * 30
	local p = around + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
	local x = math.clamp(p.X, c.X - half, c.X + half)
	local z = math.clamp(p.Z, c.Z - half, c.Z + half)
	return G.ground(Vector3.new(x, c.Y, z))
end

function Waves.spawnEnemy(boss)
	local list = boss and bossPool or pool
	if #list == 0 then
		return nil
	end
	local e = list[math.random(1, #list)]
	local wave = math.max(1, state.wave)
	local item = G.Stats.make(e, {}, 0)
	local players = math.max(1, #Players:GetPlayers())
	local growth = 1 + G.Config.EnemyHealthGrowth * (wave - 1)
	local baseHp = math.clamp((e.p.hp or 120) * 0.6, 40, 400)
	local hp = baseHp * growth * (1 + 0.35 * (players - 1))
	local dmg = math.clamp((e.d or 10) * 0.55, 4, 25) * (1 + 0.06 * (wave - 1))
	local atk = e.p.atk or "bite"
	if not ENEMY_ATK[atk] then
		atk = "bite"
	end
	local scale = 1
	if boss then
		hp = hp * 14
		dmg = dmg * 2.4
		scale = math.clamp(22 / math.max(1, item.height), 2.2, 6)
		if atk == "swarm" or atk == "explode" then
			atk = "tank"
		end
	elseif atk == "swarm" then
		scale = 0.8
	end
	local pos = edgePoint()
	local u = G.spawnNpc({
		item = item,
		pos = pos,
		team = "enemies",
		hp = hp,
		speed = math.clamp((e.p.speed or 16) * 0.8, 12, 24),
		dmg = dmg,
		atk = atk,
		proj = e.p.proj,
		fx = item.fx,
		scale = scale,
		boss = boss,
		drop = boss,
		facing = G.flatDir(pos, G.Config.ArenaCenter),
	})
	return u
end

function Waves.startWave()
	state.wave = state.wave + 1
	local w = state.wave
	state.toSpawn = G.Config.WaveBaseCount + G.Config.WaveGrowth * (w - 1)
	state.boss = (w % G.Config.BossEvery) == 0
	state.phase = "fight"
	state.spawnCd = 0
	workspace:SetAttribute("Wave", w)
	workspace:SetAttribute("WaveState", "fight")
	local msg = "Ondata " .. w
	if state.boss then
		msg = msg .. ": arriva un BOSS!"
	end
	G.notifyAll(msg, "wave")
	G.fx("wave", { n = w, boss = state.boss })
end

function Waves.step(dt)
	if not G.Config.Waves then
		return false
	end
	if alivePlayers() == 0 then
		workspace:SetAttribute("WaveState", "wait")
		return
	end
	if state.phase == "wait" then
		state.timer = state.timer + dt
		if state.timer >= (state.wave == 0 and G.Config.WaveFirstDelay or G.Config.WaveBreak) then
			state.timer = 0
			Waves.startWave()
		end
		return
	end
	-- combattimento
	local alive = enemiesAlive()
	state.spawnCd = state.spawnCd - dt
	if state.toSpawn > 0 and state.spawnCd <= 0 and alive < G.Config.WaveMaxAlive then
		state.spawnCd = 0.7
		state.toSpawn = state.toSpawn - 1
		Waves.spawnEnemy(false)
		if state.boss and state.toSpawn == 0 then
			Waves.spawnEnemy(true)
		end
	end
	local left = alive + state.toSpawn
	if workspace:GetAttribute("WaveLeft") ~= left then
		workspace:SetAttribute("WaveLeft", left)
	end
	if state.toSpawn <= 0 and alive == 0 then
		state.phase = "wait"
		state.timer = 0
		workspace:SetAttribute("WaveState", "break")
		G.notifyAll("Ondata " .. state.wave .. " superata!", "wave")
		-- premio: carica dell'ultimate a tutti
		for p, _ in pairs(G.players) do
			G.charge(p, 25)
		end
	end
end

function Waves.init(g)
	G = g
	G.Waves = Waves
	buildPools()
	workspace:SetAttribute("Wave", 0)
	workspace:SetAttribute("WaveLeft", 0)
	workspace:SetAttribute("WaveState", "wait")
	if G.Config.Waves then
		G.step(Waves.step, "ondate")
	end
end

Waves.state = state
return Waves
