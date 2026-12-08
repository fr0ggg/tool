--[[
	Progress: monete, Diario delle idee, negozio delle Mosse finali, salvataggio.

	- Monete: fine turno (Round), prima volta che usi una parola (Diario).
	- Diario: ogni voce dell'archivio usata per la prima volta -> +CoinsPerDiscovery e
	  notifica. Si vede solo la propria lista (etichette, mai il testo scritto).
	- Negozio: le mosse di Eclipse Blade (Shared/Moves), una gratis ("Eclipse"), le altre a
	  prezzo fisso. ps.move = mossa usata dal finisher.
	- Salvataggio: DataStore "ArenaIdee_v1" se c'e' (pcall), altrimenti tabella di sessione
	  (in Studio senza API, nei test, per i bot). Salva all'uscita, ogni 120 s e alla chiusura.

	Remote "Shop" (client -> server): ("buy", id) | ("equip", id) | ("diary")
	Risposte: stato (coins, move, owned, shop) dentro State; lista del diario via Event "diary".
]]

local Progress = {}
local G

local STORE_NAME = "ArenaIdee_v1"
local SAVE_EVERY = 120

-- mosse in vendita: id di Eclipse Blade -> nome inglese e prezzo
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

local session = {} -- chiave -> dati (ripiego senza DataStore)
local store = nil

local function keyOf(ps)
	local p = ps.player
	if typeof(p) == "Instance" and p:IsA("Player") then
		return "p_" .. tostring(p.UserId)
	end
	return "s_" .. tostring(ps.name)
end

local function fresh()
	return { coins = 0, owned = { Eclipse = true }, move = "Eclipse", diary = {}, count = 0, v = 1 }
end

local function sanitize(d)
	local out = fresh()
	if type(d) ~= "table" then
		return out
	end
	if type(d.coins) == "number" and d.coins >= 0 then
		out.coins = math.floor(d.coins)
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
	if type(d.diary) == "table" then
		local n = 0
		for id, label in pairs(d.diary) do
			if type(id) == "string" and type(label) == "string" then
				out.diary[id] = label
				n = n + 1
			end
		end
		out.count = n
	end
	return out
end

local function isReal(ps)
	return G.isRealPlayer(ps.player)
end

local function notify(ps, msg, kind)
	if isReal(ps) and G.Remotes and G.Remotes.Notify then
		G.Remotes.Notify:FireClient(ps.player, msg, kind)
	end
end

local function sendState(ps)
	if G.Ideas and G.Ideas.sendState then
		G.Ideas.sendState(ps.player)
	end
end

local function apply(ps, data)
	ps.data = data
	ps.coins = data.coins
	ps.move = data.move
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
		local ok, res = pcall(function()
			return store:GetAsync(key)
		end)
		if ok then
			local loaded = sanitize(res)
			-- quello che si e' guadagnato nel frattempo non si perde
			loaded.coins = loaded.coins + data.coins
			for id, label in pairs(data.diary) do
				if not loaded.diary[id] then
					loaded.diary[id] = label
					loaded.count = loaded.count + 1
				end
			end
			session[key] = loaded
			if G.players[ps.player] == ps then
				apply(ps, loaded)
				ps.loaded = true
				sendState(ps)
			end
		else
			warn("[ArenaIdee] DataStore non letto: " .. tostring(res))
			ps.loadFailed = true -- non sovrascrivere i dati veri con quelli vuoti
		end
	end)
end

function Progress.save(ps)
	local data = ps.data
	if not data then
		return
	end
	local key = keyOf(ps)
	session[key] = data
	if not store or not isReal(ps) or ps.loadFailed then
		return
	end
	local copy = { coins = data.coins, owned = data.owned, move = data.move, diary = data.diary, v = 1 }
	task.spawn(function()
		local ok, err = pcall(function()
			store:SetAsync(key, copy)
		end)
		if not ok then
			warn("[ArenaIdee] DataStore non salvato: " .. tostring(err))
		end
	end)
end

function Progress.addCoins(ps, n)
	if not ps.data then
		Progress.load(ps)
	end
	ps.data.coins = ps.data.coins + math.floor(n)
	ps.coins = ps.data.coins
end

function Progress.discover(ps, id, label)
	if not ps.data then
		Progress.load(ps)
	end
	if type(id) ~= "string" or ps.data.diary[id] then
		return false
	end
	ps.data.diary[id] = label or id
	ps.data.count = ps.data.count + 1
	local gain = G.Config.CoinsPerDiscovery or 5
	Progress.addCoins(ps, gain)
	if G.Round and G.Round.phase == "round" and G.Round.award then
		G.Round.award(ps, G.Config.PointsFirstDiscovery or 50, "NEW IDEA")
	end
	if isReal(ps) then
		notify(ps, "New in your Diary: " .. tostring(label or id) .. "  +" .. gain .. " coins", "good")
		if G.Remotes.Event then
			G.Remotes.Event:FireClient(ps.player, "discover", { label = label, count = ps.data.count, total = Progress.total() })
		end
	end
	return true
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
end

local function diaryList(ps)
	local list = {}
	for _, label in pairs(ps.data.diary) do
		list[#list + 1] = label
	end
	table.sort(list)
	return list
end

function Progress.request(player, action, id)
	local ps = G.players[player]
	if not ps or not ps.data then
		return
	end
	if action == "diary" then
		G.Remotes.Event:FireClient(player, "diary", { list = diaryList(ps), count = ps.data.count, total = Progress.total() })
		return
	end
	local m = BY_ID[id]
	if not m then
		return
	end
	if action == "buy" then
		if ps.data.owned[id] then
			ps.data.move = id
			ps.move = id
			notify(ps, "Finisher equipped: " .. m.name, "good")
		elseif ps.data.coins < m.price then
			notify(ps, "Not enough coins (" .. m.price .. " needed)", "bad")
			return
		else
			ps.data.coins = ps.data.coins - m.price
			ps.coins = ps.data.coins
			ps.data.owned[id] = true
			ps.data.move = id
			ps.move = id
			notify(ps, "Unlocked finisher: " .. m.name, "good")
			Progress.save(ps)
		end
	elseif action == "equip" then
		if not ps.data.owned[id] then
			return
		end
		ps.data.move = id
		ps.move = id
		notify(ps, "Finisher equipped: " .. m.name, "good")
	end
	sendState(ps)
end

function Progress.init(g)
	G = g
	local ok, ds = pcall(function()
		return game:GetService("DataStoreService"):GetDataStore(STORE_NAME)
	end)
	if ok and ds then
		store = ds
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
			if not store then
				return
			end
			for _, ps in pairs(G.players) do
				if ps.data and isReal(ps) and not ps.loadFailed then
					pcall(function()
						store:SetAsync(keyOf(ps), { coins = ps.data.coins, owned = ps.data.owned, move = ps.data.move, diary = ps.data.diary, v = 1 })
					end)
				end
			end
		end)
	end)
	G.Progress = Progress
end

return Progress
