--[[
	Progress: profilo del giocatore (monete, XP e livello, Idea Index con rarita', maestria, set,
	missioni, cosmetici), negozio delle Mosse finali, prime scoperte globali, salvataggio.

	Salvataggio: DataStore "ArenaIdee_v2" con blocco di sessione (UpdateAsync): un server scrive
	solo se il blocco e' suo; il blocco scade dopo LOCK_TTL (server caduto). Salva ogni 60 s, all'uscita
	e alla chiusura. Senza DataStore (Studio senza API, bot) resta in una tabella di sessione.
	I vecchi dati v1 ("ArenaIdee_v1": coins, owned, move, diary) vengono letti una volta.

	Idea Index: ogni voce usata per la prima volta -> monete secondo la rarita' (Shared/Rarita),
	+20 XP, +PointsFirstDiscovery nel turno; Rare+ annunciata a tutti; Epic+ prova a diventare la
	PRIMA SCOPERTA del gioco (DataStore "ArenaIdee_First", scrive solo se vuoto) -> "Discovered by X"
	sopra quella voce per sempre.
	Nessun vantaggio a pagamento: tutto qui si guadagna giocando, e i cosmetici non danno statistiche.

	Remote "Shop" (client -> server): ("buy", id) | ("equip", id) | ("diary") | ("index") | ("title", t) | ("aura", a)
]]

local Progress = {}
local G
local Rarita

local STORE_NAME = "ArenaIdee_v2"
local OLD_STORE = "ArenaIdee_v1"
local FIRST_STORE = "ArenaIdee_First"
local SAVE_EVERY = 60
local LOCK_TTL = 300
local XP_ROUND, XP_DISCOVERY, XP_MISSION = 50, 20, 100
local MASTERY = { 10, 50, 200 }
local MASTERY_NAMES = { "Bronze", "Silver", "Gold" }
local MASTERY_COLORS = { Color3.fromRGB(205, 127, 50), Color3.fromRGB(215, 220, 230), Color3.fromRGB(255, 205, 60) }
local UNLOCKS = { { level = 5, id = "dash", name = "Dash" }, { level = 10, id = "doublejump", name = "Double Jump" }, { level = 20, id = "shieldburst", name = "Shield Burst" }, { level = 30, id = "groundslam", name = "Ground Slam" } }
Progress.UNLOCKS = UNLOCKS
Progress.ROOKIE_ROUNDS = 3

-- mosse in vendita (monete del gioco): id di Eclipse Blade -> nome inglese e prezzo
local MOVES = {
	{ id = "Eclipse", name = "Eclipse Slash", price = 0 },
	{ id = "Fenice", name = "Crimson Phoenix", price = 150 },
	{ id = "ZeroAssoluto", name = "Absolute Zero", price = 150 },
	{ id = "Tuono", name = "Thunder Verdict", price = 200 },
	{ id = "Petali", name = "Petal Dance", price = 200 },
	{ id = "Ombra", name = "Shadow Reaper", price = 250 },
	{ id = "Tempesta", name = "Twin Tempest", price = 250 },
	{ id = "Stellare", name = "Starfall Blade", price = 300 },
	{ id = "Drago", name = "Rising Dragon", price = 350 },
	{ id = "MilleLame", name = "Thousand Blades", price = 400 },
	{ id = "Vuoto", name = "Void Rift", price = 500 },
}
local BY_ID = {}
for i = 1, #MOVES do
	BY_ID[MOVES[i].id] = MOVES[i]
end
Progress.MOVES = MOVES

local session = {} -- chiave -> profilo (ripiego e cache)
local store, oldStore, firstStore = nil, nil, nil
local firstBy = {} -- id -> nome del primo scopritore (cache), false = nessuno
local jobId = "studio"

local function now()
	return G.now()
end

local function keyOf(ps)
	local p = ps.player
	if typeof(p) == "Instance" and p:IsA("Player") then
		return "p_" .. tostring(p.UserId)
	end
	return "s_" .. tostring(ps.name)
end

local function isReal(ps)
	return G.isRealPlayer(ps.player)
end

function Progress.xpNext(level)
	return 100 + 40 * (level or 1)
end

local function fresh()
	return {
		v = 2,
		coins = 0,
		xp = 0,
		level = 1,
		index = {}, -- id -> etichetta inglese
		count = 0,
		mastery = {}, -- id -> usi
		dailies = nil,
		weekly = nil,
		calendar = nil,
		cosmetics = { owned = {}, aura = nil },
		titles = {},
		title = nil,
		sets = {},
		owned = { Eclipse = true },
		move = "Eclipse",
		rounds = 0,
		seenTutorial = false,
		favs = {},
		products = {}, -- ricevute gia' elaborate (acquisti)
		lastLogin = 0,
	}
end

local function num(v, def)
	if type(v) == "number" and v == v and v >= 0 then
		return math.floor(v)
	end
	return def
end

local function strMap(t)
	local out, n = {}, 0
	if type(t) == "table" then
		for k, v in pairs(t) do
			if type(k) == "string" and type(v) == "string" then
				out[k] = string.sub(v, 1, 40)
				n = n + 1
			end
		end
	end
	return out, n
end

local function sanitize(d)
	local out = fresh()
	if type(d) ~= "table" then
		return out
	end
	out.coins = num(d.coins, 0)
	out.xp = num(d.xp, 0)
	out.level = math.max(1, num(d.level, 1))
	out.rounds = num(d.rounds, 0)
	out.lastLogin = num(d.lastLogin, 0)
	out.wotdDay = num(d.wotdDay, 0)
	out.firsts = num(d.firsts, 0)
	out.codes = {}
	if type(d.codes) == "table" then
		for k, v in pairs(d.codes) do
			if type(k) == "string" and v then
				out.codes[k] = true
			end
		end
	end
	out.seenTutorial = d.seenTutorial == true
	local idx = d.index or d.diary -- v1: diary
	out.index, out.count = strMap(idx)
	if type(d.mastery) == "table" then
		for k, v in pairs(d.mastery) do
			if type(k) == "string" then
				out.mastery[k] = num(v, 0)
			end
		end
	end
	if type(d.owned) == "table" then
		for id, v in pairs(d.owned) do
			if BY_ID[id] and v then
				out.owned[id] = true
			end
		end
	end
	if type(d.move) == "string" and out.owned[d.move] then
		out.move = d.move
	end
	if type(d.titles) == "table" then
		for k, v in pairs(d.titles) do
			if type(k) == "string" and v then
				out.titles[k] = true
			end
		end
	end
	if type(d.title) == "string" and out.titles[d.title] then
		out.title = d.title
	end
	if type(d.sets) == "table" then
		for k, v in pairs(d.sets) do
			if type(k) == "string" and v then
				out.sets[k] = true
			end
		end
	end
	if type(d.cosmetics) == "table" then
		if type(d.cosmetics.owned) == "table" then
			for k, v in pairs(d.cosmetics.owned) do
				if type(k) == "string" and v then
					out.cosmetics.owned[k] = true
				end
			end
		end
		if type(d.cosmetics.aura) == "string" and out.cosmetics.owned[d.cosmetics.aura] then
			out.cosmetics.aura = d.cosmetics.aura
		end
	end
	if type(d.favs) == "table" then
		for i = 1, math.min(#d.favs, 12) do
			if type(d.favs[i]) == "string" then
				out.favs[#out.favs + 1] = string.sub(d.favs[i], 1, 40)
			end
		end
	end
	if type(d.products) == "table" then
		for k, v in pairs(d.products) do
			if type(k) == "string" and v then
				out.products[k] = true
			end
		end
	end
	if type(d.dailies) == "table" then
		out.dailies = d.dailies
	end
	if type(d.weekly) == "table" then
		out.weekly = d.weekly
	end
	if type(d.calendar) == "table" then
		out.calendar = d.calendar
	end
	return out
end
Progress.sanitize = sanitize

local function plain(d)
	-- solo i campi da salvare (niente blocco, niente funzioni)
	return {
		v = 2,
		coins = d.coins,
		xp = d.xp,
		level = d.level,
		index = d.index,
		mastery = d.mastery,
		dailies = d.dailies,
		weekly = d.weekly,
		calendar = d.calendar,
		cosmetics = d.cosmetics,
		titles = d.titles,
		title = d.title,
		sets = d.sets,
		owned = d.owned,
		move = d.move,
		rounds = d.rounds,
		seenTutorial = d.seenTutorial,
		favs = d.favs,
		products = d.products,
		lastLogin = d.lastLogin,
		wotdDay = d.wotdDay,
		firsts = d.firsts,
		codes = d.codes,
	}
end

local function notify(ps, msg, kind)
	if isReal(ps) and G.Remotes and G.Remotes.Notify then
		G.Remotes.Notify:FireClient(ps.player, msg, kind)
	end
end
Progress.notify = notify

local function eventTo(ps, name, data)
	if isReal(ps) and G.Remotes and G.Remotes.Event then
		G.Remotes.Event:FireClient(ps.player, name, data)
	end
end

local function sendState(ps)
	if G.Ideas and G.Ideas.sendState then
		G.Ideas.sendState(ps.player)
	end
end
Progress.sendState = sendState

local function applyTitle(ps)
	if isReal(ps) then
		pcall(function()
			ps.player:SetAttribute("Title", ps.data.title or "")
			ps.player:SetAttribute("Level", ps.data.level)
			ps.player:SetAttribute("Aura", ps.data.cosmetics.aura or "")
		end)
	end
end

local function apply(ps, data)
	ps.data = data
	ps.coins = data.coins
	ps.move = data.move
	ps.rookie = data.rounds < Progress.ROOKIE_ROUNDS
	applyTitle(ps)
end

local function ostime()
	local ok, t = pcall(os.time)
	return ok and t or 0
end

-- unisce quello che si e' guadagnato prima che il profilo vero arrivasse
local function merge(into, early)
	into.coins = into.coins + early.coins
	into.xp = into.xp + early.xp
	for id, label in pairs(early.index) do
		if not into.index[id] then
			into.index[id] = label
			into.count = into.count + 1
		end
	end
	for id, n in pairs(early.mastery) do
		into.mastery[id] = (into.mastery[id] or 0) + n
	end
	return into
end

local function loadFromStore(key)
	-- blocco di sessione: prende il profilo solo se nessun altro server lo tiene (o se il blocco e' vecchio)
	local result, locked = nil, false
	for attempt = 1, 4 do
		locked = false
		local ok, err = pcall(function()
			store:UpdateAsync(key, function(old)
				if type(old) == "table" and type(old.lock) == "table" and old.lock.job ~= jobId and ostime() - (old.lock.t or 0) < LOCK_TTL and attempt < 4 then
					locked = true
					return nil
				end
				local d = type(old) == "table" and old or {}
				d.lock = { job = jobId, t = ostime() }
				result = d
				return d
			end)
		end)
		if not ok then
			warn("[ArenaIdee] profilo non letto: " .. tostring(err))
			return nil, true
		end
		if not locked then
			break
		end
		task.wait(2)
	end
	return result, false
end

function Progress.load(ps)
	local key = keyOf(ps)
	if session[key] then
		apply(ps, session[key])
		return
	end
	local data = fresh()
	session[key] = data
	apply(ps, data)
	if not store or not isReal(ps) then
		return
	end
	task.spawn(function()
		local raw, failed = loadFromStore(key)
		if failed then
			ps.loadFailed = true -- non sovrascrivere i dati veri con quelli vuoti
			return
		end
		if type(raw) == "table" and raw.v == nil and oldStore then
			raw = nil
		end
		if raw == nil or raw.v == nil then
			-- primo ingresso con v2: prova i dati vecchi
			if oldStore then
				local ok, old = pcall(function()
					return oldStore:GetAsync(key)
				end)
				if ok and type(old) == "table" then
					raw = old
				end
			end
		end
		local loaded = merge(sanitize(raw), data)
		session[key] = loaded
		if G.players[ps.player] == ps then
			apply(ps, loaded)
			ps.loaded = true
			Progress.login(ps)
			sendState(ps)
		end
	end)
end

function Progress.save(ps, release)
	local data = ps.data
	if not data then
		return
	end
	local key = keyOf(ps)
	session[key] = data
	if not store or not isReal(ps) or ps.loadFailed then
		return
	end
	local copy = plain(data)
	local function write()
		local ok, err = pcall(function()
			store:UpdateAsync(key, function(old)
				if type(old) == "table" and type(old.lock) == "table" and old.lock.job ~= jobId and ostime() - (old.lock.t or 0) < LOCK_TTL then
					return nil -- un altro server ha il profilo: non sovrascrivere
				end
				if not release then
					copy.lock = { job = jobId, t = ostime() }
				end
				return copy
			end)
		end)
		if not ok then
			warn("[ArenaIdee] profilo non salvato: " .. tostring(err))
		end
	end
	if release then
		write()
	else
		task.spawn(write)
	end
end

-- salva SUBITO e dice se e' andata (per gli acquisti: si conferma solo dopo aver salvato)
function Progress.saveNow(ps)
	local data = ps.data
	if not data or ps.loadFailed or not ps.loaded then
		return false
	end
	if not store or not isReal(ps) then
		return true -- niente DataStore (Studio senza API): resta in memoria
	end
	local key = keyOf(ps)
	local copy = plain(data)
	local mine = false
	local ok = pcall(function()
		store:UpdateAsync(key, function(old)
			if type(old) == "table" and type(old.lock) == "table" and old.lock.job ~= jobId and ostime() - (old.lock.t or 0) < LOCK_TTL then
				return nil
			end
			mine = true
			copy.lock = { job = jobId, t = ostime() }
			return copy
		end)
	end)
	return ok and mine
end

function Progress.release(ps)
	Progress.save(ps, true)
	session[keyOf(ps)] = nil
end

---------------------------------------------------------------------
-- monete, XP, livelli
---------------------------------------------------------------------
local function ensure(ps)
	if not ps.data then
		Progress.load(ps)
	end
	return ps.data
end

function Progress.addCoins(ps, n)
	local d = ensure(ps)
	local mul = 1
	if G.Shop and G.Shop.coinMul then
		mul = G.Shop.coinMul(ps) -- moneta x2 (estetico per l'economia, non tocca il combattimento)
	end
	d.coins = d.coins + math.floor(n * mul)
	ps.coins = d.coins
end

function Progress.unlocked(ps, id)
	local d = ps.data
	if not d then
		return false
	end
	for i = 1, #UNLOCKS do
		if UNLOCKS[i].id == id then
			return d.level >= UNLOCKS[i].level
		end
	end
	return false
end

function Progress.favSlots(ps)
	local d = ps.data
	local extra = (G.Shop and G.Shop.extraFavs and G.Shop.extraFavs(ps)) or 0
	return 1 + math.floor(((d and d.level) or 1) / 5) + extra
end

function Progress.addXP(ps, n, why)
	local d = ensure(ps)
	if not n or n <= 0 then
		return
	end
	d.xp = d.xp + math.floor(n)
	local ups = 0
	while d.xp >= Progress.xpNext(d.level) do
		d.xp = d.xp - Progress.xpNext(d.level)
		d.level = d.level + 1
		ups = ups + 1
		local got = nil
		for i = 1, #UNLOCKS do
			if UNLOCKS[i].level == d.level then
				got = UNLOCKS[i].name
			end
		end
		local favUp = d.level % 5 == 0
		eventTo(ps, "levelup", { level = d.level, unlock = got, fav = favUp })
		notify(ps, "LEVEL UP! Level " .. d.level .. (got and ("  -  Unlocked: " .. got) or ""), "good")
	end
	if ups > 0 then
		applyTitle(ps)
	end
end

-- fine turno (da Round): XP 50 + punti/5, conta i turni (Rookie i primi 3)
function Progress.roundEnd(ps, points, place)
	local d = ensure(ps)
	d.rounds = d.rounds + 1
	ps.rookie = d.rounds < Progress.ROOKIE_ROUNDS
	Progress.addXP(ps, XP_ROUND + math.floor((points or 0) / 5), "round")
	if G.Missions and G.Missions.progress then
		pcall(G.Missions.progress, ps, "rounds", 1)
		pcall(G.Missions.progress, ps, "points", points or 0)
		if place == 1 and (points or 0) > 0 then
			pcall(G.Missions.progress, ps, "win", 1)
		end
		if place and place <= 3 and (points or 0) > 0 then
			pcall(G.Missions.progress, ps, "podium", 1)
		end
	end
end

Progress.XP_MISSION = XP_MISSION

---------------------------------------------------------------------
-- Idea Index e maestria
---------------------------------------------------------------------
function Progress.rarityOf(id)
	local e = G.Archivio and G.Archivio.ById[id]
	return Rarita.of(e or id, G.Elenco)
end

local function rarityName(r)
	return Rarita.NAMES[r] or "Common"
end

-- prima scoperta di tutto il gioco (Epic+): scrive solo se non c'e' ancora nessuno
local function tryFirstEver(ps, id, label, r)
	if not firstStore or not isReal(ps) then
		return
	end
	if firstBy[id] then
		return
	end
	task.spawn(function()
		local mine = false
		local ok = pcall(function()
			firstStore:UpdateAsync(id, function(old)
				if type(old) == "table" and old.n then
					firstBy[id] = old.n
					return nil
				end
				mine = true
				return { n = ps.name, t = ostime() }
			end)
		end)
		if ok and mine then
			firstBy[id] = ps.name
			if ps.data then
				ps.data.firsts = (ps.data.firsts or 0) + 1
			end
			if G.Round then
				G.Round.event("announce", { text = "FIRST EVER DISCOVERY!", sub = ps.name .. " found " .. tostring(label), style = "legend" })
			end
		end
	end)
end

function Progress.firstDiscoverer(id)
	if firstBy[id] ~= nil then
		return firstBy[id] or nil
	end
	if not firstStore then
		return nil
	end
	firstBy[id] = false
	task.spawn(function()
		local ok, v = pcall(function()
			return firstStore:GetAsync(id)
		end)
		if ok and type(v) == "table" and type(v.n) == "string" then
			firstBy[id] = v.n
		end
	end)
	return nil
end

function Progress.discover(ps, id, label)
	local d = ensure(ps)
	if type(id) ~= "string" or d.index[id] then
		return false
	end
	d.index[id] = string.sub(tostring(label or id), 1, 40)
	d.count = d.count + 1
	local r = Progress.rarityOf(id)
	local gain = Rarita.REWARD[r] or 5
	Progress.addCoins(ps, gain)
	Progress.addXP(ps, XP_DISCOVERY, "discovery")
	if G.Round and G.Round.phase == "round" and G.Round.award then
		G.Round.award(ps, G.Config.PointsFirstDiscovery or 50, "NEW IDEA")
	end
	notify(ps, "New in your Index: " .. tostring(label or id) .. " (" .. rarityName(r) .. ")  +" .. gain .. " coins", "good")
	eventTo(ps, "discover", { label = label, count = d.count, total = Progress.total(), rarity = r, coins = gain })
	if r >= Rarita.RARE and G.Round then
		G.Round.event("discovery", { who = ps.name, color = ps.color, label = label, rarity = r })
	end
	if r >= Rarita.EPIC then
		tryFirstEver(ps, id, label, r)
	end
	-- set a tema
	for _, s in ipairs(Rarita.setsDone(d.index)) do
		if not d.sets[s.id] then
			d.sets[s.id] = true
			d.titles[s.title] = true
			d.cosmetics.owned[s.aura] = true
			if not d.title then
				d.title = s.title
			end
			applyTitle(ps)
			eventTo(ps, "announce", { text = "SET COMPLETE!", sub = s.name .. "  -  title: " .. s.title, style = "legend" })
			notify(ps, "Set complete: " .. s.name .. ". New title \"" .. s.title .. "\" and aura!", "good")
		end
	end
	if G.Missions and G.Missions.progress then
		pcall(G.Missions.progress, ps, "discover", 1)
		pcall(G.Missions.progress, ps, "rarity" .. r, 1)
	end
	return true
end

-- ogni uso di una voce: maestria (10/50/200 = bronzo/argento/oro, solo aspetto)
function Progress.used(ps, id)
	local d = ensure(ps)
	if type(id) ~= "string" then
		return
	end
	local n = (d.mastery[id] or 0) + 1
	d.mastery[id] = n
	for i = 1, #MASTERY do
		if n == MASTERY[i] then
			notify(ps, MASTERY_NAMES[i] .. " mastery: " .. tostring(d.index[id] or id) .. "!", "good")
		end
	end
	if G.Missions and G.Missions.progress then
		pcall(G.Missions.progress, ps, "ideas", 1)
		if G.Missions.onIdea then
			pcall(G.Missions.onIdea, ps, id)
		end
	end
end

function Progress.masteryTier(ps, id)
	local d = ps.data
	local n = d and d.mastery[id] or 0
	local tier = 0
	for i = 1, #MASTERY do
		if n >= MASTERY[i] then
			tier = i
		end
	end
	return tier
end

-- aspetto di un modello appena creato: pelle della maestria, "Discovered by"
function Progress.decorate(model, rec)
	if not model or not rec or not rec.item then
		return
	end
	local ps, item = rec.ps, rec.item
	local tier = ps and Progress.masteryTier(ps, item.id) or 0
	if tier > 0 then
		local hl = model:FindFirstChild("Owner")
		if hl and hl:IsA("Highlight") then
			hl.FillColor = MASTERY_COLORS[tier]
			hl.FillTransparency = 0.78
		end
		model:SetAttribute("Mastery", MASTERY_NAMES[tier])
	end
	if Progress.rarityOf(item.id) >= Rarita.EPIC then
		local who = Progress.firstDiscoverer(item.id)
		if who then
			model:SetAttribute("DiscoveredBy", who)
			local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
			if root then
				local bb = Instance.new("BillboardGui")
				bb.Name = "DiscoveredBy"
				bb.Size = UDim2.fromOffset(180, 22)
				bb.StudsOffsetWorldSpace = Vector3.new(0, (rec.item.height or 4) * (rec.item.size or 1) + 2, 0)
				bb.MaxDistance = 80
				bb.LightInfluence = 0
				local l = Instance.new("TextLabel")
				l.BackgroundTransparency = 1
				l.Size = UDim2.fromScale(1, 1)
				l.Font = Enum.Font.FredokaOne
				l.TextScaled = true
				l.TextColor3 = Color3.fromRGB(255, 220, 120)
				l.TextStrokeTransparency = 0.3
				l.Text = "Discovered by " .. who
				l.Parent = bb
				bb.Adornee = root
				bb.Parent = model
			end
		end
	end
	model:SetAttribute("Rarity", Progress.rarityOf(item.id))
end

local totalCache = nil
function Progress.total()
	if totalCache then
		return totalCache
	end
	local n = 0
	if G.Archivio and G.Archivio.Items then
		n = #G.Archivio.Items
	end
	totalCache = n
	return n
end

-- campi aggiunti allo State
function Progress.stateFields(ps, t)
	local d = ps.data
	if not d then
		return
	end
	t.coins = d.coins
	t.owned = d.owned
	t.diaryCount = d.count
	t.diaryTotal = Progress.total()
	t.shop = MOVES
	t.xp = d.xp
	t.level = d.level
	t.xpNext = Progress.xpNext(d.level)
	t.rookie = ps.rookie or false
	t.title = d.title
	t.favSlots = Progress.favSlots(ps)
	t.favs = d.favs
	t.seenTutorial = d.seenTutorial
	local un = {}
	for i = 1, #UNLOCKS do
		if d.level >= UNLOCKS[i].level then
			un[UNLOCKS[i].id] = true
		end
	end
	t.unlocks = un
	t.aura = d.cosmetics.aura
	t.cosmetics = d.cosmetics.owned
	if G.Shop and G.Shop.stateFields then
		pcall(G.Shop.stateFields, ps, t)
	end
	if G.Missions and G.Missions.stateFields then
		pcall(G.Missions.stateFields, ps, t)
	end
end

local function diaryList(ps)
	local list = {}
	for _, label in pairs(ps.data.index) do
		list[#list + 1] = label
	end
	table.sort(list)
	return list
end

local function indexIds(ps)
	local ids = {}
	for id in pairs(ps.data.index) do
		ids[#ids + 1] = id
	end
	return ids
end

-- accesso (una volta per ingresso): calendario e missioni
function Progress.login(ps)
	local d = ps.data
	if not d then
		return
	end
	d.lastLogin = ostime()
	if G.Missions and G.Missions.login then
		pcall(G.Missions.login, ps)
	end
end

function Progress.request(player, action, id)
	local ps = G.players[player]
	if not ps or not ps.data then
		return
	end
	local d = ps.data
	if action == "diary" then
		G.Remotes.Event:FireClient(player, "diary", { list = diaryList(ps), count = d.count, total = Progress.total() })
		return
	elseif action == "index" then
		local sets = {}
		for k in pairs(d.sets) do
			sets[#sets + 1] = k
		end
		G.Remotes.Event:FireClient(player, "index", { ids = indexIds(ps), count = d.count, total = Progress.total(), sets = sets })
		return
	elseif action == "title" then
		if type(id) == "string" and d.titles[id] then
			d.title = id
			applyTitle(ps)
			sendState(ps)
		end
		return
	elseif action == "aura" then
		if id == nil or id == "" then
			d.cosmetics.aura = nil
		elseif type(id) == "string" and d.cosmetics.owned[id] then
			d.cosmetics.aura = id
		end
		if ps.unit and ps.unit.model then
			ps.unit.model:SetAttribute("Aura", d.cosmetics.aura or "")
		end
		applyTitle(ps)
		sendState(ps)
		return
	elseif action == "tutorial" then
		if G.Tutorial and G.Tutorial.active(ps) then
			G.Tutorial.finish(ps)
		end
		d.seenTutorial = true
		return
	elseif action == "fav" then
		-- id = etichetta da tenere fra i preferiti (lista corta, solo testo dell'archivio)
		if type(id) == "string" and #d.favs < Progress.favSlots(ps) then
			d.favs[#d.favs + 1] = string.sub(id, 1, 40)
			sendState(ps)
		end
		return
	elseif action == "unfav" then
		for i = #d.favs, 1, -1 do
			if d.favs[i] == id then
				table.remove(d.favs, i)
			end
		end
		sendState(ps)
		return
	end
	if G.Missions and G.Missions.request and G.Missions.request(ps, action, id) then
		return
	end
	if G.Shop and G.Shop.request and G.Shop.request(ps, action, id) then
		return
	end
	if G.Events and G.Events.request and G.Events.request(ps, action, id) then
		return
	end
	local m = BY_ID[id]
	if not m then
		return
	end
	if action == "buy" then
		if d.owned[id] then
			d.move = id
			ps.move = id
			notify(ps, "Finisher equipped: " .. m.name, "good")
		elseif d.coins < m.price then
			notify(ps, "Not enough coins (" .. m.price .. " needed)", "bad")
			return
		else
			d.coins = d.coins - m.price
			ps.coins = d.coins
			d.owned[id] = true
			d.move = id
			ps.move = id
			notify(ps, "Unlocked finisher: " .. m.name, "good")
			Progress.save(ps)
		end
	elseif action == "equip" then
		if not d.owned[id] then
			return
		end
		d.move = id
		ps.move = id
		notify(ps, "Finisher equipped: " .. m.name, "good")
	end
	sendState(ps)
end

function Progress.init(g)
	G = g
	Rarita = require(G.Shared.Rarita)
	Progress.Rarita = Rarita
	pcall(function()
		local j = game.JobId
		if type(j) == "string" and j ~= "" then
			jobId = j
		end
	end)
	local ok, dss = pcall(function()
		return game:GetService("DataStoreService")
	end)
	if ok and dss then
		pcall(function()
			store = dss:GetDataStore(STORE_NAME)
			oldStore = dss:GetDataStore(OLD_STORE)
			firstStore = dss:GetDataStore(FIRST_STORE)
		end)
	end
	if G.Remotes and G.Remotes.Shop then
		G.Remotes.Shop.OnServerEvent:Connect(function(player, action, id)
			if type(action) ~= "string" then
				return
			end
			if id ~= nil and type(id) ~= "string" then
				return
			end
			Progress.request(player, action, id)
		end)
	end
	local function autosave()
		for _, ps in pairs(G.players) do
			pcall(Progress.save, ps)
		end
		G.after(SAVE_EVERY, autosave)
	end
	G.after(SAVE_EVERY, autosave)
	pcall(function()
		game:BindToClose(function()
			for _, ps in pairs(G.players) do
				if ps.data and isReal(ps) and not ps.loadFailed then
					pcall(Progress.save, ps, true)
				end
			end
		end)
	end)
	G.Progress = Progress
end

return Progress
