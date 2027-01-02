--[[
	IDEAS (PvP): dal testo del giocatore a una cosa che APPARE NEL MONDO davanti a lui e agisce.

	Niente inventario. Ogni idea, secondo che cos'e', prende una "strada":
	  creature  creature e veicoli: escono da un portale (o cadono dal cielo se grandi) e attaccano
	  weapon    armi: appaiono girando davanti a te e ti volano in mano per Config.WeaponLife secondi
	  power     poteri (buff, scudo, scatto, trasformazione, aura): l'oggetto appare sopra di te e ti entra dentro
	  big       cose grandi (case, edifici, veicoli enormi): cadono dal cielo sul nemico davanti a te
	  object    tutto il resto: un oggetto fermo che usa da solo il suo comportamento sul nemico
	            (il distributore spara, il cannone tira, la trappola aspetta...)
	Una firma (Server/Signatures) puo' cambiare la strada e aggiungere un'azione speciale.

	Costo in Ispirazione (Config.CostByTier...), massimo Config.MaxActive idee attive per giocatore,
	vita Config.IdeaLife. Il testo scritto non si mostra mai a nessuno: solo l'etichetta della voce.

	Combattente (ps) = giocatore vero o bot (Server/Bots usa Ideas.addFighter e Ideas.submit).
]]

local Players = game:GetService("Players")

local Ideas = {}
local G
local Kinds = {}
local records = {} -- tutte le idee attive nel server, dalla piu' vecchia
local joinCounter = 0

local WEAPON_KINDS = { melee = true, shoot = true, beam = true, force = true }
local POWER_KINDS = { buff = true, shield = true, move = true, transform = true, aura = true }
-- attacco di una creatura secondo il comportamento della voce (se non e' gia' un'evocazione)
local ATK_BY_KIND = {
	melee = "bite", shoot = "shoot", beam = "shoot", throw = "shoot", bomb = "explode", move = "leap",
	mount = "charge", buff = "heal", aura = "tank", strike = "tank", trap = "bite", build = "tank",
	force = "charge", shield = "tank", transform = "bite", uproot = "tank",
}
-- oggetti fermi: quanto lontano usano il loro comportamento
local CAST_RANGE = { throw = 55, shoot = 55, beam = 50, bomb = 40, strike = 45, trap = 35, aura = 16, force = 30, uproot = 45 }
local HOLD_STYLE = { melee = "blade", shoot = "gun", beam = "gun", force = "gun" }

local function now()
	return G.now()
end

---------------------------------------------------------------------
-- avvio
---------------------------------------------------------------------
function Ideas.init(g, kindsFolder)
	G = g
	for _, m in ipairs(kindsFolder:GetChildren()) do
		if m:IsA("ModuleScript") then
			local ok, k = pcall(require, m)
			if ok and type(k) == "function" then
				local ok2, mod = pcall(k, G)
				if ok2 and type(mod) == "table" then
					Kinds[m.Name] = mod
				else
					G.report("comportamento " .. m.Name, mod)
				end
			else
				G.report("comportamento " .. m.Name, k)
			end
		end
	end
	G.Kinds = Kinds
	G.muzzle = Ideas.muzzle
	G.handPos = Ideas.handPos
	G.consume = function() end
	G.sendState = Ideas.sendState
	G.clearAllIdeas = Ideas.clearAll
	G.Ideas = Ideas

	local R = G.Remotes
	R.Idea.OnServerEvent:Connect(function(player, text)
		if type(text) == "string" then
			Ideas.submit(player, text)
		end
	end)
	R.Use.OnServerEvent:Connect(function(player, _, aimPos)
		Ideas.use(player, aimPos)
	end)
	R.Ulti.OnServerEvent:Connect(function(player, aimPos)
		Ideas.finisher(player, aimPos)
	end)
	R.Aim.OnServerEvent:Connect(function(player, aimPos)
		local ps = G.players[player]
		if ps and typeof(aimPos) == "Vector3" then
			ps.aim = { pos = aimPos }
		end
	end)

	Players.PlayerAdded:Connect(Ideas.playerAdded)
	Players.PlayerRemoving:Connect(Ideas.playerRemoving)
	for _, p in ipairs(Players:GetPlayers()) do
		Ideas.playerAdded(p)
	end
	G.step(Ideas.step, "idee")
end

---------------------------------------------------------------------
-- combattenti
---------------------------------------------------------------------
local function pickColor()
	local palette = G.PlayerColors
	for i = 1, #palette do
		local used = false
		for _, ps in pairs(G.players) do
			if ps.colorIndex == i then
				used = true
			end
		end
		if not used then
			return palette[i], i
		end
	end
	return palette[math.random(1, #palette)], 0
end

function Ideas.addFighter(key, name, isBot)
	joinCounter = joinCounter + 1
	local color, idx = pickColor()
	local ps = {
		player = key,
		name = name,
		isBot = isBot,
		joinOrder = joinCounter,
		color = color,
		colorIndex = idx,
		inspiration = G.Config.InspirationMax,
		active = {},
		repeats = {},
		charge = 0,
		points = 0,
		kos = 0,
		deaths = 0,
		lastPunch = -9,
		lastIdea = -9,
		combo = 0,
	}
	G.players[key] = ps
	return ps
end

function Ideas.playerAdded(player)
	if G.players[player] then
		return
	end
	local ps = Ideas.addFighter(player, player.DisplayName, false)
	player:SetAttribute("Insp", ps.inspiration)
	player:SetAttribute("Charge", 0)
	player:SetAttribute("FighterColor", ps.color)
	if not player:FindFirstChild("leaderstats") then
		local ls = Instance.new("Folder")
		ls.Name = "leaderstats"
		for _, name in ipairs({ "Points", "KOs" }) do
			local v = Instance.new("IntValue")
			v.Name = name
			v.Value = 0
			v.Parent = ls
		end
		ls.Parent = player
	end
	player.CharacterAdded:Connect(function(char)
		Ideas.attachCharacter(ps, char)
	end)
	if player.Character then
		Ideas.attachCharacter(ps, player.Character)
	end
	if G.Config.ChatIdeas then
		player.Chatted:Connect(function(msg)
			Ideas.chat(player, msg)
		end)
	end
	if G.Progress then
		G.Progress.load(ps)
	end
	if G.onFightersChanged then
		G.onFightersChanged()
	end
	G.after(1, function()
		Ideas.sendState(player)
	end)
end

function Ideas.removeFighter(key)
	local ps = G.players[key]
	if not ps then
		return
	end
	for i = #ps.active, 1, -1 do
		Ideas.despawn(ps.active[i])
	end
	Ideas.dropWeapon(ps)
	if ps.unit then
		G.removeUnit(ps.unit)
	end
	local owned = G.npcsOf(key)
	for i = 1, #owned do
		G.dismissNpc(owned[i])
	end
	if G.Progress then
		if G.Progress.release then
			G.Progress.release(ps)
		else
			G.Progress.save(ps)
		end
	end
	G.players[key] = nil
	if G.onFightersChanged then
		G.onFightersChanged()
	end
end

function Ideas.playerRemoving(player)
	Ideas.removeFighter(player)
end

-- un personaggio nuovo (giocatore o bot)
function Ideas.attachCharacter(ps, char)
	if ps.unit then
		G.removeUnit(ps.unit)
	end
	Ideas.dropWeapon(ps)
	local hum = char:WaitForChild("Humanoid", 10)
	local root = char:WaitForChild("HumanoidRootPart", 10)
	if not hum or not root then
		return
	end
	-- Rookie (primi turni): +30% vita
	local hp = G.Config.PlayerHealth * (ps.rookie and 1.3 or 1)
	hum.MaxHealth = hp
	hum.Health = hp
	local u = G.addUnit({
		model = char,
		root = root,
		hum = hum,
		player = ps.player,
		team = G.teamOf(ps.player),
		isPlayer = true,
		isFighter = true,
		radius = 1.8,
	})
	ps.unit = u
	char:SetAttribute("FighterColor", ps.color)
	char:SetAttribute("FighterName", ps.name)
	hum.Died:Connect(function()
		if u.alive then
			G.kill(u, u.lastAttacker)
			G.removeUnit(u)
		end
		Ideas.dropWeapon(ps)
		if ps.ride and ps.ride.stop then
			pcall(ps.ride.stop)
		end
	end)
	if G.Round then
		G.Round.placeFighter(ps)
	end
	Ideas.sendState(ps.player)
end

---------------------------------------------------------------------
-- testo -> idea
---------------------------------------------------------------------
function Ideas.chat(player, msg)
	if type(msg) ~= "string" then
		return
	end
	if string.sub(msg, 1, 1) == "/" then
		if G.Conteggi then
			G.Conteggi.command(player, msg)
		end
		return
	end
	local prefix = G.Config.ChatPrefix or ""
	if prefix ~= "" then
		if string.sub(msg, 1, #prefix) ~= prefix then
			return
		end
		msg = string.sub(msg, #prefix + 1)
	end
	Ideas.submit(player, msg)
end

-- livello della parola (1-3), dalla ricarica indicata nell'archivio e dalla grandezza
function Ideas.tier(item)
	local cd = (item.entry and item.entry.cd) or item.cd or 1
	local t = 1
	if cd >= 6 then
		t = 2
	end
	if cd >= 12 then
		t = 3
	end
	if item.family == "Grandi" and t < 2 then
		t = 2
	end
	if item.size >= 2 and t < 3 then
		t = t + 1
	end
	return t
end

function Ideas.cost(ps, item, r)
	local Costo = require(G.Shared.Costo)
	local c = Costo.compute(r, ps.repeats[item.id] or 0, G.Config, G.Elenco)
	return c
end

local function rainTemplate()
	local list = G.Archivio.Templates
	for i = 1, #list do
		if list[i].u == "rain" then
			return list[i]
		end
	end
	return nil
end

-- punto davanti al giocatore (a terra) e direzione verso cui guarda
function Ideas.frontSpot(u, dist)
	local look = u.root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.05 then
		flat = Vector3.new(0, 0, -1)
	end
	flat = flat.Unit
	local p = u.root.Position + flat * (dist or G.Config.SpawnDistance)
	return G.ground(p), flat
end

-- nemico (combattente) piu' vicino davanti a un punto
function Ideas.enemyInFront(u, from, dir, range)
	local best, bestScore = nil, math.huge
	for i = 1, #G.units do
		local o = G.units[i]
		if o.alive and o.isFighter and o.team ~= u.team and not o.invisible then
			local d = G.pos(o) - from
			local flat = Vector3.new(d.X, 0, d.Z)
			local dist = flat.Magnitude
			if dist < range then
				local dot = dist > 0.1 and flat.Unit:Dot(dir) or 1
				local score = dist * (1.6 - dot)
				if score < bestScore then
					best, bestScore = o, score
				end
			end
		end
	end
	return best
end

function Ideas.submit(key, text)
	local ps = G.players[key]
	if not ps then
		return
	end
	local phase = G.Round and G.Round.phase or "round"
	local tut = G.Tutorial and G.Tutorial.active(ps)
	if phase ~= "round" and not tut then
		if phase == "countdown" then
			G.notify(key, "Wait for FIGHT!", "warn")
		else
			G.notify(key, "Ideas come alive during the round!", "warn")
		end
		return
	end
	local u = ps.unit
	if not u or not u.alive then
		return
	end
	local t = now()
	if t - ps.lastIdea < G.Config.IdeaCooldown then
		return
	end
	text = string.sub(text, 1, G.Config.MaxIdeaLength)
	-- parole leggendarie ("god", "ban hammer", "sun"...): non passano dal parser
	if G.Legends then
		local leg = G.Legends.match(text)
		if leg then
			G.Legends.submit(ps, leg)
			return
		end
	end
	local ok, r = pcall(G.Parser.parse, text)
	if not ok then
		G.report("parser", r)
		return
	end
	if not r.ok then
		return
	end

	-- che cosa diventa
	local legendary = r.ult and not r.template -- "tsunami", "meteor"...: evento leggendario
	local pen = ps.goldenPen
	local item, ult, cost
	if pen and not legendary then
		r.template = rainTemplate()
		r.ult = r.template ~= nil
		r.label = G.Parser.label(r)
		if r.ult then
			ult = G.Stats.ult(r)
		else
			item = G.Stats.fromParse(r)
		end
		cost = 0
	elseif legendary then
		ult = G.Stats.ult(r)
		cost = G.Config.InspirationMax
	else
		if r.template then
			r.template = nil
			r.ult = false
			r.label = G.Parser.label(r)
		end
		item = G.Stats.fromParse(r)
		if not item then
			return
		end
		cost = Ideas.cost(ps, item, r)
	end

	if tut then
		cost = 0 -- tutorial: la prima parola funziona sempre
	end
	if ps.inspiration + 0.01 < cost then
		G.notify(key, "Not enough inspiration (" .. cost .. " needed)", "warn")
		if G.Round then
			G.Round.eventTo(ps, "nocost", { need = cost })
		end
		return
	end
	ps.inspiration = ps.inspiration - cost
	ps.lastIdea = t
	if G.Round then
		G.Round.attacked(ps)
	end
	if pen then
		ps.goldenPen = false
	end
	local label = r.label
	local id = item and item.id or (ult and ult.entry and ult.entry.id) or "?"
	-- parola nuova nel turno: +20% danni; ripetuta: -25% a ogni volta (minimo 50%)
	local before = ps.repeats[id] or 0
	if item and not r.mystery then
		local cfg = G.Config
		local mul = before == 0 and (cfg.NewWordBonus or 1.2) or math.max(cfg.RepeatDamageMin or 0.5, 1 - (cfg.RepeatDamageStep or 0.25) * before)
		item.d = item.d * mul
		item.freshMul = mul
	end
	ps.repeats[id] = before + 1
	if cost >= (ps.bestCost or 0) then
		ps.bestCost = cost
		ps.bestIdea = label
	end
	if G.Progress and item and not r.mystery then
		G.Progress.discover(ps, item.id, (r.entry and r.entry.name) or label)
		if G.Progress.used then
			G.Progress.used(ps, item.id)
		end
	end
	G.stat(key, "Ideas", 1)

	-- il cerchio runico davanti, poi l'entrata
	local spot, dir = Ideas.frontSpot(u)
	local color = (item and item.colors[1]) or (ult and ult.colors and ult.colors[1]) or Color3.new(1, 1, 1)
	G.fx("manifest", { pos = spot, c = color, owner = ps.color, time = G.Config.ManifestTime, model = u.model, big = ult ~= nil })
	if item and G.Progress and G.Progress.rarityOf then
		local okR, rar = pcall(G.Progress.rarityOf, item.id)
		G.fx("summon", { pos = spot, rarity = okR and rar or 1, owner = ps.player, who = ps.name, label = label })
	end
	if G.Round then
		G.Round.event("idea", { who = ps.name, color = ps.color, label = label, big = ult ~= nil or pen })
	end
	if r.mystery then
		G.notify(key, "Mystery idea! Nobody knows what it does...", "item")
	end
	G.after(G.Config.ManifestTime, function()
		if ps.unit ~= u or not u.alive or (G.Round and G.Round.phase ~= "round" and not (G.Tutorial and G.Tutorial.active(ps))) then
			return
		end
		if ult then
			Ideas.legendary(ps, ult, spot, dir, pen)
		else
			Ideas.spawn(ps, item, spot, dir)
		end
	end, "entrata idea")
	if tut then
		pcall(G.Tutorial.onIdea, ps, r)
	end
	-- contatore delle parole piu' scritte (solo giocatori veri): trova i veri oggetti stella
	if G.Conteggi and item and not ps.isBot then
		G.Conteggi.add(item.id)
	end
	Ideas.sendState(key)
end

-- evento leggendario ("tsunami") o Penna d'oro ("pioggia di ...")
function Ideas.legendary(ps, ult, spot, dir, pen)
	local u = ps.unit
	local target = Ideas.enemyInFront(u, u.root.Position, dir, 120)
	local aim = { pos = target and G.pos(target) or (spot + dir * 20) }
	if G.Round then
		G.Round.event("announce", { text = string.upper(ult.label), sub = ps.name .. (pen and " used the Golden Pen!" or " unleashed a legendary idea!"), style = "legend", c = ps.color })
	end
	G.fx("impact", { pos = spot, r = 30, c = ult.colors and ult.colors[1] or ps.color, big = true })
	local ok, err = pcall(G.Ultimates.run, u, ult, aim, ps)
	if not ok then
		G.report("evento " .. tostring(ult.type), err)
	end
end

---------------------------------------------------------------------
-- dove va un'idea
---------------------------------------------------------------------
function Ideas.route(item)
	local k, fam = item.kind, item.family
	local h = item.height * item.size
	if k == "summon" or k == "mount" or fam == "Creature" then
		return "creature"
	end
	if WEAPON_KINDS[k] and fam ~= "Grandi" and h <= 14 then
		return "weapon"
	end
	if POWER_KINDS[k] and fam ~= "Grandi" then
		return "power"
	end
	if fam == "Grandi" or k == "uproot" or h >= 12 then
		return "big"
	end
	return "object"
end

function Ideas.spawn(ps, item, spot, dir)
	local sig = G.Signatures and G.Signatures.get(item)
	local route = (sig and sig.route) or Ideas.route(item)
	if route == "weapon" then
		return Ideas.giveWeapon(ps, item, spot, sig)
	elseif route == "power" then
		return Ideas.power(ps, item, sig)
	end
	local t = now()
	local rec = {
		ps = ps,
		item = item,
		label = item.label,
		units = {},
		born = t,
		life = G.Config.IdeaLife,
		expires = t + G.Config.IdeaLife,
		route = route,
		sig = sig,
		pos = typeof(spot) == "Vector3" and spot or nil,
	}
	Ideas.track(rec)
	if route == "custom" and sig.custom then
		local ok, err = pcall(sig.custom, rec, spot, dir, G)
		if not ok then
			G.report("firma " .. tostring(item.id), err)
		end
	elseif route == "creature" then
		Ideas.spawnCreatures(rec, spot, dir)
	elseif route == "big" then
		Ideas.skyDrop(rec, spot, dir)
	else
		Ideas.spawnObject(rec, spot, dir)
	end
	if sig and sig.onSpawn then
		local ok, err = pcall(sig.onSpawn, rec, G)
		if not ok then
			G.report("firma " .. tostring(item.id), err)
		end
	end
	if G.Combos then
		G.Combos.later(rec)
	end
	if G.Tutorial and G.Tutorial.active(ps) then
		pcall(G.Tutorial.onSpawn, ps, rec)
	end
	Ideas.sendState(ps.player)
	return rec
end

-- contorno e nome del colore del proprietario: si capisce di chi e'
function Ideas.decorate(model, rec)
	if not model then
		return
	end
	local ps = rec.ps
	model:SetAttribute("OwnerColor", ps.color)
	model:SetAttribute("OwnerName", ps.name)
	model:SetAttribute("IdeaLabel", rec.label)
	local hl = Instance.new("Highlight")
	hl.Name = "Owner"
	hl.FillTransparency = 1
	hl.OutlineColor = ps.color
	hl.OutlineTransparency = 0.15
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.Parent = model
	if G.Progress and G.Progress.decorate then
		pcall(G.Progress.decorate, model, rec)
	end
	if G.ModVisual then
		local ok, err = pcall(G.ModVisual.apply, model, rec.item)
		if not ok then
			G.report("aspetto modificatori", err)
		end
	end
end

-- firma: aggiustamenti per ogni unita' (mossa speciale, vita, velocita'...)
local function sigUnit(rec, u)
	local sig = rec.sig
	if sig and sig.onUnit and u then
		local ok, err = pcall(sig.onUnit, u, rec, G)
		if not ok then
			G.report("firma " .. tostring(rec.item.id), err)
		end
	end
end

local function entrance(style, rec, pos, u)
	G.fx("entrance", {
		style = style,
		pos = pos,
		c = rec.item.colors[1],
		owner = rec.ps.color,
		model = u and u.model,
		h = u and u.height or 5,
		label = rec.label,
	})
end

function Ideas.spawnCreatures(rec, spot, dir)
	local item, ps = rec.item, rec.ps
	local p = item.p
	local count = math.clamp(math.floor((p.count or 1) * item.count), 1, 6)
	local atk = p.atk or ATK_BY_KIND[item.kind] or "bite"
	if item.kind == "mount" then
		atk = "charge"
	end
	if atk == "decoy" or atk == "heal" then
		-- in PvP un'idea deve fare qualcosa al nemico
		atk = atk == "heal" and "heal" or "bite"
	end
	local hp = (p.hp or (70 + item.d * 3)) * (item.hpMul or 1)
	if item.kind ~= "summon" then
		hp = hp * (item.size or 1)
	end
	local speed = p.speed or 18
	if item.kind == "mount" then
		speed = math.clamp(speed * 0.35, 14, 34)
	end
	local big = item.height * item.size >= 10
	for i = 1, count do
		local a = (i / count) * math.pi * 2
		local spread = count > 1 and (2.5 + count * 0.7) or 0
		local pos = spot + Vector3.new(math.cos(a) * spread, 0, math.sin(a) * spread)
		local spec = {
			item = item,
			pos = pos,
			team = ps.unit.team,
			owner = ps.player,
			hp = hp,
			speed = speed,
			dmg = item.d,
			atk = atk,
			fx = item.fx,
			proj = p.proj,
			scale = count > 3 and 0.8 or 1,
			facing = dir,
			quiet = true,
			barColor = ps.color,
		}
		if rec.sig and rec.sig.spec then
			for key, v in pairs(rec.sig.spec) do
				spec[key] = v
			end
		end
		local u = G.spawnNpc(spec)
		u.aggro = 150
		u.idea = rec
		rec.units[#rec.units + 1] = u
		Ideas.decorate(u.model, rec)
		sigUnit(rec, u)
		entrance(big and "sky" or "portal", rec, pos, u)
	end
end

local function objectSpec(rec, pos, dir)
	local item, ps = rec.item, rec.ps
	local k = item.kind
	local spec = {
		item = item,
		pos = pos,
		team = ps.unit.team,
		owner = ps.player,
		hp = (100 + item.d * 2) * (item.hpMul or 1) * math.max(1, item.size),
		speed = 0,
		dmg = item.d,
		fx = item.fx,
		facing = dir,
		quiet = true,
		barColor = ps.color,
	}
	if CAST_RANGE[k] then
		spec.atk = "cast"
		spec.still = true
		spec.castCd = math.clamp(item.cd, 1.2, 6)
		spec.castRange = CAST_RANGE[k] * math.max(1, math.sqrt(item.size))
	elseif k == "melee" then
		-- oggetto troppo grande per la mano: salta addosso ai nemici
		spec.atk = "leap"
		spec.speed = 12
	elseif k == "build" then
		spec.atk = "decoy"
		spec.build = true
	else
		spec.atk = ATK_BY_KIND[k] or "bite"
		spec.speed = 10
	end
	if rec.sig and rec.sig.spec then
		for key, v in pairs(rec.sig.spec) do
			spec[key] = v
		end
	end
	return spec
end

function Ideas.spawnObject(rec, spot, dir)
	if rec.item.kind == "build" and Kinds.build and not (rec.sig and rec.sig.spec) then
		-- strutture (muro, torretta, fortino...): le costruisce il loro comportamento, con la loro vita
		local ok, err = pcall(Kinds.build.use, rec.ps.unit, rec.item, { pos = spot }, rec.ps)
		if not ok then
			G.report("struttura " .. tostring(rec.item.id), err)
		end
		G.fx("entrance", { style = "cube", pos = spot, c = rec.item.colors[1], owner = rec.ps.color, h = 6, label = rec.label })
		rec.expires = G.now() + 0.5
		return nil
	end
	local u = G.spawnNpc(objectSpec(rec, spot, dir))
	u.aggro = 150
	u.idea = rec
	rec.units[#rec.units + 1] = u
	Ideas.decorate(u.model, rec)
	sigUnit(rec, u)
	entrance("cube", rec, spot, u)
	return u
end

-- cosa grande: ombra d'avviso, poi cade dal cielo sul nemico davanti
function Ideas.skyDrop(rec, spot, dir)
	local item, ps = rec.item, rec.ps
	local caster = ps.unit
	local target = Ideas.enemyInFront(caster, caster.root.Position, dir, 45)
	local pos = spot
	if target then
		pos = G.ground(G.pos(target))
	else
		pos = G.ground(spot + dir * 6)
	end
	local h = item.height * item.size
	local radius = math.clamp(h * 0.55, 6, 18)
	G.fx("warn", { pos = pos, r = radius, time = 0.9, c = ps.color })
	G.after(0.9, function()
		if not rec.alive then
			return
		end
		local spec = objectSpec(rec, pos, dir)
		if item.kind == "mount" then
			spec.atk = "charge"
			spec.still = nil
			spec.speed = 24
		end
		local u = G.spawnNpc(spec)
		u.aggro = 150
		u.idea = rec
		u.untargetable = true
		u.skyDrop = { h = 70, v = 40 }
		u.hover = 70
		rec.units[#rec.units + 1] = u
		Ideas.decorate(u.model, rec)
		sigUnit(rec, u)
		entrance("sky", rec, pos, u)
		u.onLand = function(me)
			me.untargetable = false
			local dmg = math.max(25, item.d * 1.3)
			G.explode(me, me.pos + Vector3.new(0, 1, 0), radius, dmg, { fx = item.fx, knock = 75 })
			G.fx("impact", { pos = me.pos, r = radius, c = item.colors[1], big = h > 12 })
			G.fx("quake", { pos = me.pos, r = radius * 1.4 })
			if rec.sig and rec.sig.onLand then
				local okL, errL = pcall(rec.sig.onLand, rec, me, G)
				if not okL then
					G.report("mossa firma " .. tostring(rec.item and rec.item.id) .. " (onLand)", errL)
				end
			end
		end
	end, "caduta dal cielo")
end

-- potere: l'oggetto appare sopra di te, gira, e ti entra dentro; poi parte il comportamento
function Ideas.power(ps, item, sig)
	local u = ps.unit
	local kind = Kinds[item.kind]
	if not kind then
		return
	end
	local ok, model = pcall(G.Models.make, item, { height = math.clamp(item.height * item.size, 2, 5) })
	if ok and model then
		local root = model.PrimaryPart
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
			end
		end
		if G.ModVisual then
			pcall(G.ModVisual.apply, model, item)
		end
		G.Models.place(model, u.root.CFrame * CFrame.new(0, 5, 0))
		model.Parent = G.Folders.Effects
		local t0 = now()
		G.step(function()
			if not model.Parent or not u.alive then
				if model.Parent then
					model:Destroy()
				end
				return false
			end
			local k = (now() - t0) / 0.7
			if k >= 1 then
				model:Destroy()
				return false
			end
			local h = 5 - 3.5 * k * k
			if root then
				root.CFrame = CFrame.new(u.root.Position + Vector3.new(0, h, 0)) * CFrame.Angles(0, k * 9, 0)
			end
		end, "potere")
		game:GetService("Debris"):AddItem(model, 2)
	end
	G.fx("entrance", { style = "orb", model = u.model, c = item.colors[1], owner = ps.color, label = item.label })
	u.heldLabel = item.label
	G.after(0.6, function()
		if not u.alive then
			return
		end
		local ok2, err = pcall(kind.use, u, item, ps.aim or { pos = u.root.Position + u.root.CFrame.LookVector * 20 }, ps)
		if not ok2 then
			G.report("potere " .. tostring(item.id), err)
		end
		if sig and sig.onUse then
			local okU, errU = pcall(sig.onUse, ps, item, nil, G)
			if not okU then
				G.report("firma " .. tostring(item.id), errU)
			end
		end
	end, "potere")
	ps.lastPower = { label = item.label, at = now(), item = item }
	if G.Combos then
		G.after(0.8, function()
			if u.alive then
				pcall(G.Combos.check, { ps = ps, item = item, power = true, alive = true })
			end
		end, "combo potere")
	end
	Ideas.sendState(ps.player)
end

---------------------------------------------------------------------
-- idee attive
---------------------------------------------------------------------
function Ideas.track(rec)
	rec.alive = true
	local ps = rec.ps
	ps.active[#ps.active + 1] = rec
	records[#records + 1] = rec
	while #ps.active > G.Config.MaxActive do
		Ideas.despawn(ps.active[1])
	end
	while #records > G.Config.MaxActiveServer do
		Ideas.despawn(records[1])
	end
end

local function removeFrom(list, rec)
	for i = #list, 1, -1 do
		if list[i] == rec then
			table.remove(list, i)
		end
	end
end

function Ideas.despawn(rec)
	if not rec.alive then
		return
	end
	rec.alive = false
	for i = 1, #rec.units do
		local u = rec.units[i]
		if u.alive then
			G.dismissNpc(u)
		end
	end
	if rec.sig and rec.sig.onEnd then
		local okE, errE = pcall(rec.sig.onEnd, rec, G)
		if not okE then
			G.report("mossa firma " .. tostring(rec.item and rec.item.id) .. " (onEnd)", errE)
		end
	end
	removeFrom(rec.ps.active, rec)
	removeFrom(records, rec)
	Ideas.sendState(rec.ps.player)
end

function Ideas.clearAll()
	for i = #records, 1, -1 do
		Ideas.despawn(records[i])
	end
	for _, ps in pairs(G.players) do
		Ideas.dropWeapon(ps)
	end
	-- evocazioni e strutture rimaste (ultimate, trappole)
	local list = G.npcs or {}
	for i = #list, 1, -1 do
		if list[i].alive then
			G.dismissNpc(list[i])
		end
	end
	for _, d in ipairs(G.Folders.Objects:GetChildren()) do
		d:Destroy()
	end
	for _, d in ipairs(G.Folders.Projectiles:GetChildren()) do
		d:Destroy()
	end
end

---------------------------------------------------------------------
-- armi in mano
---------------------------------------------------------------------
local function rightHand(char)
	return char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
end

function Ideas.giveWeapon(ps, item, spot, sig)
	if ps.weapon and ps.weapon.item then
		-- l'arma appena lasciata conta ancora per le combo per qualche secondo
		ps.lastWeapon = { item = ps.weapon.item, at = now() }
	end
	Ideas.dropWeapon(ps)
	local t = now()
	item.ready = 0
	item.usesLeft = (item.p.uses and item.p.uses > 0) and item.p.uses or nil
	ps.weapon = { item = item, expires = t + G.Config.WeaponLife, life = G.Config.WeaponLife, sig = sig }
	if G.Combos then
		local w = ps.weapon
		G.after(0.8, function()
			if ps.weapon == w then
				pcall(G.Combos.check, { ps = ps, item = item, weapon = w, alive = true })
			end
		end, "combo arma")
	end
	if ps.unit and G.Elementi then
		ps.unit.element = G.Elementi.of(item.fx)
	end
	G.fx("entrance", { style = "spin", pos = spot + Vector3.new(0, 3, 0), c = item.colors[1], owner = ps.color, model = ps.unit.model, label = item.label, h = math.min(item.height * item.size, G.Config.HeldMaxHeight) })
	G.after(0.45, function()
		if ps.weapon and ps.weapon.item == item then
			Ideas.equip(ps)
		end
	end)
	Ideas.sendState(ps.player)
end

function Ideas.dropWeapon(ps)
	if ps.held then
		ps.held:Destroy()
		ps.held = nil
	end
	ps.weapon = nil
	if ps.unit then
		ps.unit.element = nil
	end
	local u = ps.unit
	if u and u.model and u.model.Parent then
		u.model:SetAttribute("Hold", "")
		u.model:SetAttribute("HoldKind", "")
	end
end

function Ideas.equip(ps)
	if ps.held then
		ps.held:Destroy()
		ps.held = nil
	end
	local u = ps.unit
	local w = ps.weapon
	if not u or not u.alive or not w then
		return
	end
	local item = w.item
	local char = u.model
	char:SetAttribute("HoldKind", item.kind)
	local style = HOLD_STYLE[item.kind] or "blade"
	local hand = rightHand(char)
	if not hand then
		return
	end
	local h = math.min(item.height * item.size, G.Config.HeldMaxHeight)
	local model = G.Models.make(item, { height = h })
	model.Name = "Held"
	local root = model.PrimaryPart
	root.Anchored = false
	root.Massless = true
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
		end
	end
	if G.ModVisual then
		pcall(G.ModVisual.apply, model, item)
	end
	local weld = Instance.new("Weld")
	weld.Name = "HoldWeld"
	weld.Part0 = hand
	weld.Part1 = root
	local down = CFrame.new(0, -hand.Size.Y / 2, 0)
	if style == "gun" then
		weld.C0 = down * CFrame.Angles(math.rad(180), 0, 0)
	else
		weld.C0 = down * CFrame.Angles(math.rad(-90), 0, 0)
	end
	weld.Parent = root
	model.Parent = char
	ps.held = model
	ps.heldHeight = h
	char:SetAttribute("Hold", style)
end

-- punto da cui partono i colpi (bocca dell'arma, punta, o davanti al petto)
function Ideas.muzzle(u)
	local ps = u.player and G.players[u.player]
	local held = ps and ps.held
	if held and held.PrimaryPart then
		local root = held.PrimaryPart
		local a = root:FindFirstChild("Muzzle") or root:FindFirstChild("Tip")
		if a and a:IsA("Attachment") then
			return a.WorldPosition
		end
		return root.Position + root.CFrame.UpVector * (ps.heldHeight or 2) * 0.8
	end
	return Ideas.handPos(u)
end

function Ideas.handPos(u)
	local root = u.root
	local up = u.isNpc and (u.height or 4) * 0.6 or 0.8
	local fwd = u.isNpc and (u.radius or 1.5) + 0.5 or 1.8
	return root.Position + root.CFrame.LookVector * fwd + root.CFrame.RightVector * (u.isNpc and 0 or 1) + Vector3.new(0, up, 0)
end

---------------------------------------------------------------------
-- usare: arma in mano oppure pugno
---------------------------------------------------------------------
function Ideas.use(key, aimPos)
	local ps = G.players[key]
	if not ps then
		return
	end
	local u = ps.unit
	if not u or not u.alive or G.disabled(u) or u.inScene then
		return
	end
	if typeof(aimPos) == "Vector3" then
		ps.aim = { pos = aimPos }
	end
	local w = ps.weapon
	if w then
		local item = w.item
		local t = now()
		if t < (item.ready or 0) then
			return
		end
		local kind = Kinds[item.kind]
		if not kind then
			return
		end
		item.ready = t + item.cd * ((G.Round and G.Round.finale) and 0.5 or 1)
		if G.Round then
			G.Round.attacked(ps)
		end
		u.heldLabel = item.label
		w.n = (w.n or 0) + 1
		local replaced = false
		if w.sig and G.Signatures and G.Signatures.uses then
			G.Signatures.uses[item.id] = (G.Signatures.uses[item.id] or 0) + 1
		end
		if w.sig and w.sig.replaceUse then
			local okR, res = pcall(w.sig.replaceUse, ps, item, w, G)
			if not okR then
				G.report("firma " .. tostring(item.id), res)
			else
				replaced = res and true or false
			end
		end
		if not replaced then
			local ok, err = pcall(kind.use, u, item, ps.aim, ps)
			if not ok then
				G.report("uso di " .. tostring(item.id) .. " (" .. tostring(item.kind) .. ")", err)
			end
		end
		G.fx("use", { model = u.model, kind = item.kind, style = HOLD_STYLE[item.kind] or "", c = item.colors[1] })
		if w.sig and w.sig.onUse then
			local okU, errU = pcall(w.sig.onUse, ps, item, w, G)
			if not okU then
				G.report("firma " .. tostring(item.id), errU)
			end
		end
		if item.usesLeft then
			item.usesLeft = item.usesLeft - 1
			if item.usesLeft <= 0 then
				Ideas.dropWeapon(ps)
			end
		end
		Ideas.sendState(key)
		return
	end
	Ideas.punch(ps)
end

function Ideas.punch(ps)
	local cfg = G.Config
	local u = ps.unit
	local t = now()
	if t - ps.lastPunch < cfg.PunchCooldown then
		return
	end
	if t - ps.lastPunch > 1.2 then
		ps.combo = 0
	end
	ps.combo = ps.combo + 1
	ps.lastPunch = t
	if G.Round then
		G.Round.attacked(ps)
	end
	local look = u.root.CFrame.LookVector
	if ps.aim and ps.aim.pos then
		local d = ps.aim.pos - u.root.Position
		local flat = Vector3.new(d.X, 0, d.Z)
		if flat.Magnitude > 0.5 then
			look = flat.Unit
		end
	end
	look = Vector3.new(look.X, 0, look.Z)
	if look.Magnitude < 0.05 then
		look = Vector3.new(0, 0, -1)
	end
	look = look.Unit
	local pos = u.root.Position
	local best, bestD = nil, math.huge
	local list = G.targets(u.team, pos, cfg.PunchReach + 2)
	for i = 1, #list do
		local o = list[i].u
		local d = G.pos(o) - pos
		local flat = Vector3.new(d.X, 0, d.Z)
		if flat.Magnitude < 0.5 or flat.Unit:Dot(look) > 0.25 then
			if list[i].d < bestD then
				best, bestD = o, list[i].d
			end
		end
	end
	local final = ps.combo >= 3
	if final then
		ps.combo = 0
	end
	G.fx("punch", { model = u.model, target = best and best.model, hit = best ~= nil, pos = best and G.pos(best) or (pos + look * 3), final = final, c = ps.color })
	if best then
		u.heldLabel = "Punch"
		G.damage(u, best, cfg.PunchDamage * (final and 2 or 1), { dir = look, knock = final and 60 or 22, pos = G.pos(best) + Vector3.new(0, 1, 0) })
	end
end

function Ideas.finisher(key, aimPos)
	local ps = G.players[key]
	if not ps then
		return
	end
	if typeof(aimPos) == "Vector3" then
		ps.aim = { pos = aimPos }
	end
	if G.Finisher then
		G.Finisher.try(ps)
	end
end

---------------------------------------------------------------------
-- ogni frame
---------------------------------------------------------------------
local acc = 0
local stateAcc = 0
function Ideas.step(dt)
	local t = now()
	-- idee che scadono o i cui pezzi sono tutti distrutti
	for i = #records, 1, -1 do
		local rec = records[i]
		if rec and rec.alive then
			-- le idee "custom" (firme che fanno tutto da sole) senza unita' vivono fino a rec.expires
			local any = #rec.units == 0 and ((t - rec.born) < 2 or rec.route == "custom" or rec.keepAlive)
			for k = 1, #rec.units do
				if rec.units[k].alive then
					any = true
				end
			end
			if t >= rec.expires or not any then
				Ideas.despawn(rec)
			end
		end
	end
	acc = acc + dt
	stateAcc = stateAcc + dt
	if acc >= 0.25 then
		local cfg = G.Config
		local inRound = G.Round and G.Round.phase == "round"
		for key, ps in pairs(G.players) do
			if inRound then
				ps.inspiration = math.min(cfg.InspirationMax, (ps.inspiration or 0) + cfg.InspirationRegen * acc * ((G.Round and G.Round.finale) and 2 or 1))
			end
			if ps.weapon and t >= ps.weapon.expires then
				Ideas.dropWeapon(ps)
				Ideas.sendState(key)
			end
			if G.isRealPlayer(key) then
				local insp = math.floor(ps.inspiration)
				if key:GetAttribute("Insp") ~= insp then
					key:SetAttribute("Insp", insp)
				end
				local c = math.floor(ps.charge or 0)
				if key:GetAttribute("Charge") ~= c then
					key:SetAttribute("Charge", c)
				end
			end
		end
		acc = 0
	end
	if stateAcc >= 1 then
		stateAcc = 0
		for key in pairs(G.players) do
			Ideas.sendState(key)
		end
	end
end

---------------------------------------------------------------------
-- stato per il client
---------------------------------------------------------------------
function Ideas.sendState(key)
	if not G.isRealPlayer(key) then
		return
	end
	local ps = G.players[key]
	if not ps then
		return
	end
	local t = now()
	local active = {}
	for i = 1, #ps.active do
		local rec = ps.active[i]
		active[i] = {
			label = rec.label,
			left = math.max(0, rec.expires - t),
			life = rec.life,
			color = rec.item.colors[1],
			route = rec.route,
		}
	end
	local weapon = nil
	if ps.weapon then
		local item = ps.weapon.item
		weapon = {
			label = item.label,
			left = math.max(0, ps.weapon.expires - t),
			life = ps.weapon.life,
			cd = item.cd,
			wait = math.max(0, (item.ready or 0) - t),
			kind = item.kind,
			color = item.colors[1],
			uses = item.usesLeft or 0,
		}
	end
	local st = {
		active = active,
		max = G.Config.MaxActive,
		weapon = weapon,
		insp = ps.inspiration,
		inspMax = G.Config.InspirationMax,
		regen = G.Config.InspirationRegen,
		charge = ps.charge or 0,
		finisherUsed = ps.finisherUsed or false,
		pen = ps.goldenPen or false,
		rep = ps.repeats,
		legends = ps.legendsUsed,
		color = ps.color,
		move = ps.move,
	}
	if G.Progress and G.Progress.stateFields then
		G.Progress.stateFields(ps, st)
	end
	G.Remotes.State:FireClient(key, st)
end

return Ideas
