--[[
	COMBO: motore. I dati sono in Shared/Combos.luau.

	Quando un'idea entra in campo (creatura, oggetto, cosa grande, arma in mano) si guardano le
	altre idee vicine di TUTTI i giocatori; la prima combo della lista che combacia fa la sua scena.
	La scena e' di chi ha creato l'idea nuova (danni ai suoi nemici, cure e potenziamenti per lui).
	Ogni coppia di idee fa una combo sola; ogni giocatore al massimo una combo ogni COOLDOWN secondi.
	Ogni scena ha un avviso visibile (popup + anello) e i danni sono contenuti (tetto per bersaglio).
]]

local Combos = {}
local G

local COOLDOWN = 3
local DELAY = 1.2 -- dopo l'entrata in scena (le cose grandi cadono dal cielo)
local RADIUS = 18
local TARGET_CAP = 40 -- danni massimi di una combo su un singolo bersaglio

local LIST = {}
local done = {} -- "uidA|uidB" -> true
Combos.count = {} -- id della combo -> volte (per i test)
Combos.LIST = LIST

local function now()
	return G.now()
end

---------------------------------------------------------------------
-- etichette di un'idea
---------------------------------------------------------------------
local MAT = {
	legno = "wood", legno_chiaro = "wood", legno_scuro = "wood", corteccia = "wood", cartone = "paper", carta = "paper",
	ferro = "metal", acciaio = "metal", argento = "metal", rame = "metal", bronzo = "metal", ruggine = "metal", cromo = "metal", ottone = "metal",
	oro = "gold", vetro = "glass", ghiaccio = "ice", neve = "ice",
	pietra = "stone", pietra_scura = "stone", mattone = "stone", cemento = "stone", marmo = "stone", roccia = "stone",
	foglia = "plant", erba = "plant", stoffa = "cloth", lana = "cloth", cotone = "cloth",
}
local FLAMMABLE = { wood = true, paper = true, plant = true, cloth = true }

local function tagsOf(item)
	if item.comboTags then
		return item.comboTags
	end
	local t = {}
	t["id:" .. tostring(item.id)] = true
	t["k:" .. tostring(item.kind)] = true
	t["m:" .. tostring(item.model)] = true
	t["fam:" .. tostring(item.family)] = true
	t["cat:" .. tostring(item.cat)] = true
	for k in pairs(item.fx or {}) do
		t["fx:" .. k] = true
	end
	for i = 1, #(item.mods or {}) do
		t["mod:" .. tostring(item.mods[i])] = true
	end
	local c = item.entry and item.entry.c
	if type(c) == "string" then
		for w in string.gmatch(c, "[^,%s]+") do
			local m = MAT[w]
			if m then
				t["mat:" .. m] = true
				if m == "metal" then
					t.metal = true
				end
				if FLAMMABLE[m] then
					t.flammable = true
				end
			end
		end
	end
	if item.mat == "metal" or item.mat == "gold" then
		t.metal = true
	end
	if item.legend then
		t.legend = true
	end
	if item.kind == "summon" or item.family == "Creature" then
		t.creature = true
	end
	-- etichette dei comportamenti unici (Shared/Comportamenti, campo g): "g:fire", "g:frog"...
	local B = G and G.Behaviors
	local be = B and B.DATA and B.DATA[item.id]
	if be and type(be.g) == "string" then
		for w in string.gmatch(be.g, "[^,]+") do
			t["g:" .. w] = true
		end
	end
	t.any = true
	item.comboTags = t
	return t
end
Combos.tagsOf = tagsOf

local function parse(s)
	local out = {}
	for w in string.gmatch(s or "", "[^,]+") do
		w = string.gsub(w, "^%s+", "")
		w = string.gsub(w, "%s+$", "")
		if w ~= "" then
			out[#out + 1] = w
		end
	end
	return out
end

local function matches(alts, tags)
	for i = 1, #alts do
		if tags[alts[i]] then
			return true
		end
	end
	return false
end

---------------------------------------------------------------------
-- dove sono le idee
---------------------------------------------------------------------
local function aliveUnits(rec)
	local out = {}
	if rec.weapon or rec.power then
		local u = rec.ps.unit
		if u and u.alive then
			out[1] = u
		end
		return out
	end
	for _, u in ipairs(rec.units or {}) do
		if u.alive then
			out[#out + 1] = u
		end
	end
	return out
end

local function posOf(rec)
	local us = aliveUnits(rec)
	if us[1] then
		return G.pos(us[1])
	end
	if typeof(rec.pos) == "Vector3" then
		return rec.pos
	end
	return nil
end

-- tutte le idee in campo (anche le armi in mano)
local function allRecs()
	local out = {}
	for _, ps in pairs(G.players) do
		for _, rec in ipairs(ps.active or {}) do
			if rec.alive then
				out[#out + 1] = rec
			end
		end
		if ps.unit and ps.unit.alive then
			if ps.weapon and ps.weapon.item then
				out[#out + 1] = { ps = ps, item = ps.weapon.item, weapon = ps.weapon, alive = true }
			end
			local t = now()
			if ps.lastWeapon and t - ps.lastWeapon.at < 3 then
				out[#out + 1] = { ps = ps, item = ps.lastWeapon.item, weapon = ps.lastWeapon, alive = true }
			end
			if ps.lastPower and ps.lastPower.item and t - ps.lastPower.at < 3 then
				out[#out + 1] = { ps = ps, item = ps.lastPower.item, power = true, alive = true }
			end
		end
	end
	return out
end

local function uidOf(rec)
	return tostring(rec.item.uid)
end

local function remove(rec)
	if rec.power then
		return
	end
	if rec.weapon then
		if rec.ps.weapon == rec.weapon and G.Ideas.dropWeapon then
			G.Ideas.dropWeapon(rec.ps)
		end
	elseif rec.alive and G.Ideas.despawn then
		G.Ideas.despawn(rec)
	end
end

---------------------------------------------------------------------
-- danni con tetto per bersaglio
---------------------------------------------------------------------
local function hurt(ctx, t, dmg, info)
	if not t or not t.alive or not ctx.src then
		return 0
	end
	ctx.dealt[t] = ctx.dealt[t] or 0
	local left = TARGET_CAP - ctx.dealt[t]
	if left <= 0 then
		return 0
	end
	dmg = math.min(dmg, left)
	local d = G.damage(ctx.src, t, dmg, info or {}) or 0
	ctx.dealt[t] = ctx.dealt[t] + d
	return d
end

local function enemiesNear(ctx, pos, r)
	local out = {}
	for _, e in ipairs(G.targets(ctx.team, pos, r)) do
		out[#out + 1] = e.u
	end
	return out
end

local function colorOf(name, fallback)
	if G.Kit and G.Kit.color then
		local ok, c = pcall(G.Kit.color, name, fallback)
		if ok and typeof(c) == "Color3" then
			return c
		end
	end
	return fallback
end

local function buffUnit(u, power, time, heal)
	if not u or not u.alive then
		return
	end
	if heal and heal > 0 then
		G.heal(u, heal, u)
	end
	if power and power > 1 then
		if u.isFighter or u.player then
			-- giocatore: potere come i buff (moltiplica i danni)
			if u.buffs then
				G.buff(u, "power", power, time or 8)
			end
		elseif u.dmg and not u.comboBuff then
			u.comboBuff = true
			local base = u.dmg
			u.dmg = base * power
			G.after(time or 8, function()
				u.dmg = base
				u.comboBuff = nil
			end, "combo buff")
		end
		G.fx("status", { model = u.model, name = "power", time = time or 8 })
	end
end

---------------------------------------------------------------------
-- scene
---------------------------------------------------------------------
local S = {}

S.cloud = function(ctx, p)
	local at, r = ctx.pos, p.r or 9
	local part = G.zonePart(r, Color3.fromRGB(235, 235, 240), "ball", 0.55)
	part.Material = Enum.Material.SmoothPlastic
	part.CFrame = CFrame.new(at + Vector3.new(0, 2, 0))
	part.Parent = G.Folders.Effects
	local seen = {}
	local t0, nextTick = now(), 0
	G.step(function()
		local t = now()
		if t - t0 > (p.time or 5) then
			if part.Parent then
				part:Destroy()
			end
			return false
		end
		if t < nextTick then
			return
		end
		nextTick = t + 0.5
		for _, o in ipairs(enemiesNear(ctx, at, r)) do
			if p.status and not seen[o] then
				seen[o] = true
				G.status(o, p.status, 1.5, 1, ctx.src)
			end
			if (p.dmg or 0) > 0 then
				hurt(ctx, o, p.dmg * 0.5, { pos = G.pos(o) })
			end
		end
	end, "combo nuvola")
end

S.zone = function(ctx, p)
	local at, r = G.ground(ctx.pos), p.r or 8
	local part = G.zonePart(r, ctx.color, "disc", 0.35)
	part.CFrame = CFrame.new(at + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.rad(90))
	part.Parent = G.Folders.Effects
	local t0, nextTick = now(), 0
	G.step(function()
		local t = now()
		if t - t0 > (p.time or 5) then
			if part.Parent then
				part:Destroy()
			end
			return false
		end
		if t < nextTick then
			return
		end
		nextTick = t + 0.5
		for _, o in ipairs(enemiesNear(ctx, at, r)) do
			if p.status then
				G.status(o, p.status, 0.8, p.power or 1, ctx.src)
			end
			if (p.dmg or 0) > 0 then
				hurt(ctx, o, p.dmg * 0.5, { pos = G.pos(o) })
			end
		end
	end, "combo zona")
end

S.burst = function(ctx, p)
	local at, r = ctx.posB or ctx.pos, p.r or 12
	G.fx("warn", { pos = G.ground(at), r = r, time = 0.6, c = ctx.color })
	G.after(0.6, function()
		G.fx("impact", { pos = at, r = r, c = ctx.color, big = r >= 14 })
		G.fx("boom", { pos = at, r = r * 0.6 })
		for _, o in ipairs(enemiesNear(ctx, at, r)) do
			hurt(ctx, o, p.dmg or 15, { knock = p.knock or 0, dir = G.flatDir(at, G.pos(o)), pos = G.pos(o) })
			if p.status then
				G.status(o, p.status, p.stime or 1, 0.5, ctx.src)
			end
			if p.up then
				G.knock(o, Vector3.new(0, p.up, 0))
			end
		end
	end, "combo esplosione")
end

S.chain = function(ctx, p)
	local from = ctx.posB or ctx.pos
	local hit = {}
	local jumps = p.jumps or 4
	local function jump(pos, n)
		if n > jumps then
			return
		end
		local best, bd = nil, p.r or 14
		for _, o in ipairs(enemiesNear(ctx, pos, p.r or 14)) do
			local d = (G.pos(o) - pos).Magnitude
			if not hit[o] and d < bd then
				best, bd = o, d
			end
		end
		if not best then
			return
		end
		hit[best] = true
		local to = G.pos(best)
		G.fx("bolt", { from = pos, to = to, c = ctx.color })
		hurt(ctx, best, p.dmg or 12, { fx = { shock = true }, pos = to })
		G.after(0.15, function()
			jump(to, n + 1)
		end, "combo catena")
	end
	G.fx("warn", { pos = G.ground(from), r = 4, time = 0.5, c = ctx.color })
	G.after(0.5, function()
		jump(from, 1)
	end, "combo catena via")
end

S.pull = function(ctx, p)
	local at, r = ctx.posA or ctx.pos, p.r or 16
	G.fx("vortex", { pos = at, r = r, c = ctx.color, time = 1.2 })
	G.fx("warn", { pos = G.ground(at), r = r, time = 0.6, c = ctx.color })
	G.after(0.6, function()
		for _, o in ipairs(enemiesNear(ctx, at, r)) do
			local d = at - G.pos(o)
			if d.Magnitude > 1 then
				G.knock(o, d.Unit * 55 + Vector3.new(0, 15, 0))
			end
			hurt(ctx, o, p.dmg or 12, { pos = G.pos(o), fx = p.status == "burn" and { fire = true } or {} })
		end
		if p.destroy and ctx.recB then
			remove(ctx.recB)
		end
	end, "combo risucchio")
end

S.pounce = function(ctx, p)
	local hunters = aliveUnits(ctx.recA)
	local preys = aliveUnits(ctx.recB)
	if not preys[1] then
		return
	end
	for i, h in ipairs(hunters) do
		local prey = preys[(i - 1) % #preys + 1]
		if h ~= ctx.ownerUnit and prey and prey.alive then
			local to = G.pos(prey)
			G.fx("warn", { pos = G.ground(to), r = 3, time = 0.5, c = ctx.color })
			G.fx("dash", { model = h.model, c = ctx.color })
			G.after(0.5, function()
				if not h.alive or not prey.alive then
					return
				end
				if h.pos then
					h.pos = G.ground(G.pos(prey))
				end
				G.fx("impact", { pos = G.pos(prey), r = 4, c = ctx.color })
				local hp = G.getHp(prey)
				local small = p.kill and not prey.isFighter and hp <= p.kill
				if small then
					G.kill(prey, h)
				elseif G.isEnemy(ctx.src, prey) then
					hurt(ctx, prey, p.dmg or 25, { knock = 40, dir = G.flatDir(G.pos(h), G.pos(prey)), pos = G.pos(prey) })
				else
					-- la preda e' del padrone stesso: la mette solo in fuga
					G.knock(prey, G.flatDir(G.pos(h), G.pos(prey)) * 50 + Vector3.new(0, 20, 0))
				end
			end, "combo agguato")
		end
	end
end

S.eat = function(ctx, p)
	local eaters = aliveUnits(ctx.recA)
	local pb = ctx.posB or ctx.pos
	G.fx("poof", { pos = pb, r = 4, c = ctx.color })
	remove(ctx.recB)
	for _, u in ipairs(eaters) do
		buffUnit(u, p.power, p.time, p.heal)
	end
	G.fx("super", { pos = (ctx.posA or ctx.pos) + Vector3.new(0, 5, 0), text = "YUM!", c = ctx.color })
end

S.bless = function(ctx, p)
	local targets = aliveUnits(ctx.recB)
	local ownerB = ctx.recB.ps
	if ownerB ~= ctx.ps and not (ctx.recB.weapon) then
		-- benedire l'idea di un nemico la cancella con un lampo
		G.fx("legend", { pos = ctx.posB or ctx.pos, r = 6, c = ctx.color })
		for _, u in ipairs(targets) do
			hurt(ctx, u, 999, { pos = G.pos(u) })
		end
		remove(ctx.recB)
		return
	end
	G.fx("legend", { pos = ctx.posB or ctx.pos, r = 5, c = ctx.color })
	for _, u in ipairs(targets) do
		buffUnit(u, p.power, p.time, p.heal)
	end
end

S.hatch = function(ctx, p)
	local at = G.ground(ctx.posB or ctx.pos)
	local entry = G.Archivio.ById[p.item or ""]
	G.fx("warn", { pos = at, r = 3, time = 1, c = ctx.color })
	remove(ctx.recB)
	G.after(1, function()
		local item = entry and G.Stats.make(entry, {}, 0) or (ctx.recA and ctx.recA.item)
		if not item then
			return
		end
		local u = G.spawnNpc({ item = item, pos = at, team = ctx.team, owner = ctx.ps.player, hp = p.hp or 100, speed = 20, dmg = 10, atk = p.atk or "bite", life = p.life or 12, scale = p.scale or 0.5 })
		if u then
			u.aggro = 150
			G.fx("poof", { pos = at, r = 4, c = ctx.color })
			G.fx("super", { pos = at + Vector3.new(0, 4, 0), text = "HATCHED!", c = ctx.color })
		end
	end, "combo schiusa")
end

S.swarm = function(ctx, p)
	local at = ctx.posB or ctx.pos
	local item = ctx.recB and ctx.recB.item
	if not item then
		return
	end
	for i = 1, (p.n or 3) do
		local a = i / (p.n or 3) * math.pi * 2
		local pos = G.ground(at + Vector3.new(math.cos(a) * 3, 0, math.sin(a) * 3))
		local u = G.spawnNpc({ item = item, pos = pos, team = ctx.team, owner = ctx.ps.player, hp = p.hp or 10, speed = 24, dmg = p.dmg or 5, atk = "bite", life = p.life or 8, scale = p.scale or 0.6, quiet = true })
		if u then
			u.aggro = 120
		end
	end
	G.fx("poof", { pos = at, r = 5, c = ctx.color })
end

S.jackpot = function(ctx, p)
	local at = (ctx.posA or ctx.pos) + Vector3.new(0, 4, 0)
	local n = p.n or 10
	for i = 1, n do
		G.after(i * 0.06, function()
			local a = i / n * math.pi * 2
			local dir = Vector3.new(math.cos(a), 0.35, math.sin(a)).Unit
			local visual, orient = G.projVisual("coin", Color3.fromRGB(255, 205, 60), 1)
			G.launch({
				owner = ctx.src,
				pos = at,
				vel = dir * 60,
				gravity = 40,
				radius = 1.2,
				life = 1.5,
				visual = visual,
				orient = orient,
				dmg = 0,
				fx = {},
				onHit = function(pp, o)
					hurt(ctx, o, p.dmg or 6, { pos = G.pos(o) })
					return false
				end,
			})
		end, "combo monete")
	end
	G.fx("coins", { pos = at })
	if G.Progress and p.coins and G.isRealPlayer(ctx.ps.player) then
		pcall(G.Progress.addCoins, ctx.ps, p.coins)
	end
end

S.banish = function(ctx, p)
	local at = ctx.posB or ctx.pos
	G.fx("legend", { pos = at, r = p.r or 8, c = ctx.color })
	for _, u in ipairs(aliveUnits(ctx.recB)) do
		if not u.isFighter and not u.player then
			G.kill(u, ctx.src)
		end
	end
	remove(ctx.recB)
	for _, o in ipairs(enemiesNear(ctx, at, p.r or 8)) do
		hurt(ctx, o, p.dmg or 10, { pos = G.pos(o) })
	end
end

S.launch = function(ctx, p)
	local at, r = ctx.posB or ctx.pos, p.r or 14
	G.fx("warn", { pos = G.ground(at), r = r, time = 0.7, c = ctx.color })
	G.after(0.7, function()
		G.fx("geyser", { pos = at, r = r * 0.5, c = ctx.color })
		for _, o in ipairs(enemiesNear(ctx, at, r)) do
			G.knock(o, Vector3.new(0, p.up or 100, 0))
			local target = o
			G.after(1, function()
				if target.alive then
					hurt(ctx, target, p.dmg or 15, { pos = G.pos(target) })
				end
			end, "combo caduta")
		end
	end, "combo lancio")
end

S.heal = function(ctx, p)
	local at, r = G.ground(ctx.pos), p.r or 10
	local part = G.zonePart(r, ctx.color, "disc", 0.4)
	part.CFrame = CFrame.new(at + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, math.rad(90))
	part.Parent = G.Folders.Effects
	local t0, nextTick = now(), 0
	G.step(function()
		local t = now()
		if t - t0 > (p.time or 6) then
			if part.Parent then
				part:Destroy()
			end
			return false
		end
		if t < nextTick then
			return
		end
		nextTick = t + 1
		local u = ctx.ownerUnit
		if u and u.alive and (G.pos(u) - at).Magnitude <= r then
			G.heal(u, p.amt or 5, u)
		end
	end, "combo cura")
end

S.timber = function(ctx, p)
	local from = ctx.posB or ctx.pos
	local target = enemiesNear(ctx, from, (p.len or 26) + 4)[1]
	local dir = target and G.flatDir(from, G.pos(target)) or Vector3.new(0, 0, -1)
	local len = p.len or 26
	for i = 1, 4 do
		G.fx("warn", { pos = G.ground(from + dir * (len * i / 4)), r = 3, time = 0.8, c = ctx.color })
	end
	G.after(0.8, function()
		G.fx("quake", { pos = from + dir * (len * 0.5), r = len * 0.5 })
		local hit = {}
		for i = 1, 4 do
			local at = from + dir * (len * i / 4)
			for _, o in ipairs(enemiesNear(ctx, at, 3.5)) do
				if not hit[o] then
					hit[o] = true
					hurt(ctx, o, p.dmg or 25, { knock = 30, dir = dir, pos = G.pos(o) })
				end
			end
		end
		if ctx.recB then
			remove(ctx.recB)
		end
	end, "combo albero")
end

-- per Server/CombosPlus (scene e combo in piu')
Combos.S = S
Combos.parse = parse
Combos.hurt = hurt
Combos.enemiesNear = enemiesNear
Combos.aliveUnits = aliveUnits
Combos.remove = remove
Combos.buffUnit = buffUnit
Combos.posOf = posOf

---------------------------------------------------------------------
-- ricerca
---------------------------------------------------------------------
local function findCombo(tA, tB)
	for i = 1, #LIST do
		local c = LIST[i]
		if matches(c.A, tA) and matches(c.B, tB) then
			return c, false
		end
		if matches(c.A, tB) and matches(c.B, tA) then
			return c, true
		end
	end
	return nil
end

function Combos.run(combo, newRec, other, swapped)
	local recA, recB = newRec, other
	if swapped then
		recA, recB = other, newRec
	end
	local ps = newRec.ps
	local u = ps.unit
	if not u or not u.alive then
		return false
	end
	local pa, pb = posOf(recA), posOf(recB)
	if not pa or not pb then
		return false
	end
	local ctx = {
		combo = combo,
		ps = ps,
		ownerUnit = u,
		src = u,
		team = u.team,
		recA = recA,
		recB = recB,
		posA = pa,
		posB = pb,
		pos = (pa + pb) / 2,
		color = colorOf(combo.c or "magenta", Color3.fromRGB(255, 120, 220)),
		dealt = {},
	}
	local f = S[combo.s]
	if not f then
		G.report("combo", "scena sconosciuta: " .. tostring(combo.s))
		return false
	end
	ps.comboAt = now()
	Combos.count[combo.id] = (Combos.count[combo.id] or 0) + 1
	G.fx("combo", { pos = ctx.pos, a = pa, b = pb, name = combo.name, c = ctx.color, owner = ps.player })
	if G.Remotes and G.Remotes.Notify and G.isRealPlayer(ps.player) then
		G.Remotes.Notify:FireClient(ps.player, "COMBO! " .. combo.name, "good")
	end
	if G.charge then
		G.charge(ps.player, 10)
	end
	local ok, err = pcall(f, ctx, combo.p or {})
	if not ok then
		G.report("combo " .. tostring(combo.id), err)
	end
	return true
end

-- un'idea e' appena entrata in campo: cerca una combo con le idee vicine
function Combos.check(rec)
	if not rec or not rec.item or rec.item.mystery then
		return nil
	end
	local ps = rec.ps
	if not ps or (ps.comboAt and now() - ps.comboAt < COOLDOWN) then
		return nil
	end
	if G.Round and G.Round.phase and G.Round.phase ~= "round" then
		return nil
	end
	local pos = posOf(rec)
	if not pos then
		return nil
	end
	local tNew = tagsOf(rec.item)
	local uNew = uidOf(rec)
	local best, bestSwap, bestRec, bestD = nil, false, nil, 1e9
	for _, other in ipairs(allRecs()) do
		local uOther = uidOf(other)
		if uOther ~= uNew and not done[uNew .. "|" .. uOther] and not done[uOther .. "|" .. uNew] then
			local po = posOf(other)
			if po then
				local c, swapped = findCombo(tNew, tagsOf(other.item))
				if c then
					local d = (po - pos).Magnitude
					if d <= (c.r or RADIUS) and d < bestD then
						best, bestSwap, bestRec, bestD = c, swapped, other, d
					end
				end
			end
		end
	end
	if not best then
		return nil
	end
	done[uNew .. "|" .. uidOf(bestRec)] = true
	if Combos.run(best, rec, bestRec, bestSwap) then
		return best.id
	end
	return nil
end

-- ogni secondo: idee che si incontrano dopo (creature che camminano, armi in mano...).
-- La scena e' di chi ha creato l'idea piu' giovane delle due.
local function bornOf(rec)
	if rec.power then
		return rec.ps.lastPower and rec.ps.lastPower.at or 0
	end
	if rec.weapon and rec.weapon.at then
		return rec.weapon.at
	end
	if rec.weapon then
		return (rec.weapon.expires or 0) - (rec.weapon.life or 0)
	end
	return rec.born or 0
end

function Combos.scan()
	if G.Round and G.Round.phase and G.Round.phase ~= "round" then
		return
	end
	local recs = allRecs()
	table.sort(recs, function(a, b)
		return bornOf(a) > bornOf(b)
	end)
	local t = now()
	for i = 1, #recs do
		local rec = recs[i]
		if t - bornOf(rec) >= DELAY and not (rec.ps.comboAt and t - rec.ps.comboAt < COOLDOWN) then
			local fired = Combos.check(rec)
			if fired then
				return
			end
		end
	end
end

-- da Ideas: dopo l'entrata in scena
function Combos.later(rec)
	G.after(DELAY, function()
		local ok, err = pcall(Combos.check, rec)
		if not ok then
			G.report("combo", err)
		end
	end, "combo")
end

function Combos.init(g)
	G = g
	local mod = G.Shared and G.Shared:FindFirstChild("Combos")
	local data = mod and require(mod) or {}
	for i = 1, #data do
		local c = data[i]
		LIST[#LIST + 1] = {
			id = c.id,
			name = c.name,
			A = parse(c.a),
			B = parse(c.b),
			r = c.r,
			s = c.s,
			p = c.p,
			c = c.c,
		}
	end
	G.Combos = Combos
	local function loop()
		local ok, err = pcall(Combos.scan)
		if not ok then
			G.report("combo", err)
		end
		G.after(1, loop, "combo scan")
	end
	G.after(1, loop, "combo scan")
end

return Combos
