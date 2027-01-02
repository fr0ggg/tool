--[[
	MISSIONI (testi in inglese), salvate nel profilo di Progress:
	  3 giornaliere (da 20) + 1 settimanale, si rinnovano alle 00:00 UTC (settimana da lunedi');
	  calendario di 7 giorni: un premio per ogni giorno in cui entri, NON si azzera se salti giorni;
	  Word of the Day: stessa parola per tutti, scelta dalla data UTC (os.date("!%Y%m%d")).
	Gli eventi arrivano da Progress (rounds, points, discover, rarityN, ideas), da Round (ko, object, win, podium)
	e qui (combo: guarda ps.comboAt; wotd: Missions.onIdea).
	Niente si perde: la serie del calendario non punisce chi salta.
]]

local Missions = {}
local G

local DAILY_COINS = 50
local WEEKLY_COINS = 300
local WEEKLY_XP = 300
local WOTD_COINS = 25
local CALENDAR = { 25, 50, 75, 100, 150, 200, 500 }

-- kind = evento contato, n = obiettivo
local POOL = {
	{ id = "play3", text = "Play 3 rounds", kind = "rounds", n = 3 },
	{ id = "play5", text = "Play 5 rounds", kind = "rounds", n = 5 },
	{ id = "pts500", text = "Score 500 points", kind = "points", n = 500 },
	{ id = "pts1500", text = "Score 1500 points", kind = "points", n = 1500 },
	{ id = "disc3", text = "Discover 3 new ideas", kind = "discover", n = 3 },
	{ id = "disc6", text = "Discover 6 new ideas", kind = "discover", n = 6 },
	{ id = "ideas15", text = "Create 15 ideas", kind = "ideas", n = 15 },
	{ id = "ideas40", text = "Create 40 ideas", kind = "ideas", n = 40 },
	{ id = "ko3", text = "Get 3 KOs", kind = "ko", n = 3 },
	{ id = "ko8", text = "Get 8 KOs", kind = "ko", n = 8 },
	{ id = "combo2", text = "Trigger 2 combos", kind = "combo", n = 2 },
	{ id = "combo5", text = "Trigger 5 combos", kind = "combo", n = 5 },
	{ id = "rare1", text = "Discover a Rare (or rarer) idea", kind = "rarityMin3", n = 1 },
	{ id = "epic1", text = "Discover an Epic (or rarer) idea", kind = "rarityMin4", n = 1 },
	{ id = "unc2", text = "Discover 2 Uncommon (or rarer) ideas", kind = "rarityMin2", n = 2 },
	{ id = "win1", text = "Win a round", kind = "win", n = 1 },
	{ id = "podium2", text = "Finish in the top 3 twice", kind = "podium", n = 2 },
	{ id = "obj5", text = "Destroy 5 enemy ideas", kind = "object", n = 5 },
	{ id = "obj15", text = "Destroy 15 enemy ideas", kind = "object", n = 15 },
	{ id = "wotd", text = "Use the Word of the Day", kind = "wotd", n = 1 },
}
local WEEKLY = {
	{ id = "w_rounds", text = "Play 25 rounds", kind = "rounds", n = 25 },
	{ id = "w_disc", text = "Discover 25 new ideas", kind = "discover", n = 25 },
	{ id = "w_ko", text = "Get 40 KOs", kind = "ko", n = 40 },
	{ id = "w_combo", text = "Trigger 20 combos", kind = "combo", n = 20 },
	{ id = "w_win", text = "Win 5 rounds", kind = "win", n = 5 },
	{ id = "w_pts", text = "Score 10000 points", kind = "points", n = 10000 },
}
Missions.POOL = POOL
Missions.WEEKLY = WEEKLY

-- parole del giorno: voci comuni e divertenti dell'archivio (si salta quella che manca)
local WOTD = {
	"rana", "pinguino", "banana", "pizza", "razzo", "fulmine", "tostapane", "cactus", "squalo", "robot",
	"panda", "vulcano", "ombrello", "gallina", "fantasma", "anguria", "tornado", "martello", "ciambella", "gatto",
	"polpo", "meteora", "cannone", "trampolino", "calamita", "coniglio", "lupo", "drago", "torta", "ufo",
}

local function now()
	return G.now()
end

local function ostime()
	local ok, t = pcall(os.time)
	return ok and t or 0
end

-- giorno e settimana UTC (numeri: giorni/settimane dal 1970; la settimana parte dal lunedi')
function Missions.dayKey(t)
	return math.floor((t or ostime()) / 86400)
end

function Missions.weekKey(t)
	return math.floor((Missions.dayKey(t) + 3) / 7)
end

function Missions.dateString(t)
	local ok, s = pcall(os.date, "!%Y%m%d", t or ostime())
	if ok and type(s) == "string" then
		return s
	end
	return tostring(Missions.dayKey(t))
end

-- piccolo generatore con seme (non tocca math.random)
local function hash(s)
	local h = 5381
	for i = 1, #s do
		h = (h * 33 + string.byte(s, i)) % 2147483647
	end
	return h
end

local function rng(seed)
	local x = seed % 2147483647
	if x <= 0 then
		x = x + 2147483646
	end
	return function(n)
		x = (x * 48271) % 2147483647
		return (x % n) + 1
	end
end

function Missions.wordOfTheDay(t)
	local h = hash(Missions.dateString(t))
	local r = rng(h)
	for _ = 1, 10 do
		local id = WOTD[r(#WOTD)]
		local e = G.Archivio.ById[id]
		if e then
			return id, e.name or id
		end
	end
	return "rana", "Frog"
end

local function eventTo(ps, name, data)
	if G.isRealPlayer(ps.player) and G.Remotes.Event then
		G.Remotes.Event:FireClient(ps.player, name, data)
	end
end

local function notify(ps, text, kind)
	if G.isRealPlayer(ps.player) and G.Remotes.Notify then
		G.Remotes.Notify:FireClient(ps.player, text, kind)
	end
end

local function findIn(list, id)
	for i = 1, #list do
		if list[i].id == id then
			return list[i]
		end
	end
	return nil
end

local function userSeed(ps)
	local uid = 0
	pcall(function()
		uid = ps.player.UserId
	end)
	return tonumber(uid) or 0
end

-- rinnova giornaliere e settimanale se e' cambiato il giorno/la settimana
function Missions.refresh(ps)
	local d = ps.data
	if not d then
		return
	end
	local day = Missions.dayKey()
	if type(d.dailies) ~= "table" or d.dailies.day ~= day then
		local r = rng(hash(tostring(day) .. ":" .. tostring(userSeed(ps))))
		local picked, list = {}, {}
		local guard = 0
		while #list < 3 and guard < 100 do
			guard = guard + 1
			local m = POOL[r(#POOL)]
			if not picked[m.kind] then
				picked[m.kind] = true
				list[#list + 1] = { id = m.id, p = 0, done = false }
			end
		end
		d.dailies = { day = day, list = list }
	end
	local week = Missions.weekKey()
	if type(d.weekly) ~= "table" or d.weekly.week ~= week then
		local r = rng(hash("w" .. tostring(week) .. ":" .. tostring(userSeed(ps))))
		d.weekly = { week = week, id = WEEKLY[r(#WEEKLY)].id, p = 0, done = false }
	end
	if type(d.calendar) ~= "table" then
		d.calendar = { day = 0, last = -1 }
	end
end

local function reward(ps, coins, xp, text)
	if G.Progress then
		G.Progress.addCoins(ps, coins)
		G.Progress.addXP(ps, xp, "mission")
	end
	notify(ps, "MISSION COMPLETE: " .. text .. "  +" .. coins .. " coins", "good")
	eventTo(ps, "mission", { text = text, coins = coins, xp = xp })
end

local function bump(ps, kind, n)
	local d = ps.data
	local changed = false
	for _, m in ipairs(d.dailies.list) do
		local def = findIn(POOL, m.id)
		if def and def.kind == kind and not m.done then
			m.p = math.min(def.n, m.p + n)
			changed = true
			if m.p >= def.n then
				m.done = true
				reward(ps, DAILY_COINS, (G.Progress and G.Progress.XP_MISSION) or 100, def.text)
			end
		end
	end
	local w = d.weekly
	local wd = findIn(WEEKLY, w.id)
	if wd and wd.kind == kind and not w.done then
		w.p = math.min(wd.n, w.p + n)
		changed = true
		if w.p >= wd.n then
			w.done = true
			reward(ps, WEEKLY_COINS, WEEKLY_XP, "Weekly: " .. wd.text)
		end
	end
	return changed
end

function Missions.progress(ps, kind, n)
	if not ps or not ps.data or type(kind) ~= "string" then
		return
	end
	n = tonumber(n) or 1
	if n <= 0 then
		return
	end
	Missions.refresh(ps)
	local changed = bump(ps, kind, n)
	-- "rarity4" conta anche per "rarityMin2..4"
	local r = tonumber(string.match(kind, "^rarity(%d+)$"))
	if r then
		for k = 1, r do
			if bump(ps, "rarityMin" .. k, n) then
				changed = true
			end
		end
	end
	if changed then
		ps.missionsDirty = true
	end
end

-- dopo ogni idea: Word of the Day (una volta al giorno: monete + missione)
function Missions.onIdea(ps, id)
	if not ps or not ps.data or type(id) ~= "string" then
		return
	end
	local wid = Missions.wordOfTheDay()
	if id ~= wid then
		return
	end
	Missions.refresh(ps)
	local d = ps.data
	local day = Missions.dayKey()
	if d.wotdDay ~= day then
		d.wotdDay = day
		if G.Progress then
			G.Progress.addCoins(ps, WOTD_COINS)
		end
		notify(ps, "WORD OF THE DAY!  +" .. WOTD_COINS .. " coins", "good")
		Missions.progress(ps, "wotd", 1)
	end
end

-- calendario: un passo per ogni giorno UTC nuovo in cui entri (mai azzerato)
function Missions.login(ps)
	Missions.refresh(ps)
	local d = ps.data
	local cal = d.calendar
	local day = Missions.dayKey()
	if cal.last ~= day then
		cal.last = day
		cal.day = (cal.day % #CALENDAR) + 1
		local coins = CALENDAR[cal.day]
		if G.Progress then
			G.Progress.addCoins(ps, coins)
		end
		eventTo(ps, "calendar", { day = cal.day, coins = coins, rewards = CALENDAR })
		notify(ps, "DAILY REWARD  Day " .. cal.day .. "/7:  +" .. coins .. " coins", "good")
	end
end

local function view(ps)
	local d = ps.data
	local out = {}
	for _, m in ipairs(d.dailies.list) do
		local def = findIn(POOL, m.id)
		if def then
			out[#out + 1] = { text = def.text, p = m.p, n = def.n, done = m.done }
		end
	end
	local wd = findIn(WEEKLY, d.weekly.id)
	local wk = wd and { text = wd.text, p = d.weekly.p, n = wd.n, done = d.weekly.done } or nil
	local t = ostime()
	return {
		daily = out,
		weekly = wk,
		resetIn = 86400 - (t % 86400),
		calendar = { day = d.calendar.day, rewards = CALENDAR },
	}
end

function Missions.stateFields(ps, t)
	if not ps.data then
		return
	end
	Missions.refresh(ps)
	local _, label = Missions.wordOfTheDay()
	t.wotd = label
	t.missions = view(ps)
end

function Missions.request(ps, action)
	if action == "missions" then
		Missions.refresh(ps)
		eventTo(ps, "missions", view(ps))
		return true
	end
	return false
end

-- combo fatte (Combos scrive ps.comboAt) e stato da rinviare
local function step()
	for _, ps in pairs(G.players) do
		if ps.data then
			if ps.comboAt and ps.comboAt ~= ps.comboSeen then
				ps.comboSeen = ps.comboAt
				Missions.progress(ps, "combo", 1)
			end
			if ps.missionsDirty then
				ps.missionsDirty = false
				if G.Progress then
					G.Progress.sendState(ps)
				end
			end
		end
	end
end

function Missions.init(g)
	G = g
	G.Missions = Missions
	local function loop()
		pcall(step)
		G.after(0.5, loop, "missioni")
	end
	G.after(1, loop, "missioni")
end

return Missions
