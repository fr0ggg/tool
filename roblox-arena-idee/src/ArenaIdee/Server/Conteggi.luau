--[[
	CONTEGGI: quante volte viene creata ogni voce dell'archivio, per scoprire quali sono davvero
	gli "oggetti stella" (quelli che meritano una mossa firma).

	- Ogni idea creata aumenta il contatore della sua voce (anche le idee misteriose: id "mistero").
	- Ogni Config.CountFlush secondi (60) i conteggi si sommano in un DataStore ("ArenaIdeeConteggi",
	  chiave "totali"). Se i DataStore non sono disponibili (Studio senza "Enable Studio Access to API
	  Services", o un errore), i conteggi restano solo in memoria e il gioco va avanti uguale.
	- Comando in chat per il proprietario del gioco (o in Studio): "/topidee" mostra le 20 voci piu'
	  create (totale salvato + questa partita); "/topidee 50" ne mostra 50.
]]

local Conteggi = {}
local G
local pending = {}
local session = {}
local saved = nil
local store = nil
local warned = false
local flushT = 0

function Conteggi.init(g)
	G = g
	if G.Config.CountIdeas == false then
		return
	end
	local ok, ds = pcall(function()
		return game:GetService("DataStoreService"):GetDataStore("ArenaIdeeConteggi")
	end)
	if ok and ds then
		store = ds
	end
	G.step(function(dt)
		flushT = flushT + dt
		if flushT >= (G.Config.CountFlush or 60) then
			flushT = 0
			Conteggi.flush()
		end
		return true
	end, "conteggi")
end

function Conteggi.add(id)
	if type(id) ~= "string" then
		return
	end
	if string.sub(id, 1, 8) == "mistero_" then
		id = "mistero"
	end
	pending[id] = (pending[id] or 0) + 1
	session[id] = (session[id] or 0) + 1
end

function Conteggi.flush()
	if not store or next(pending) == nil then
		return
	end
	local batch = pending
	pending = {}
	coroutine.wrap(function()
		local ok, err = pcall(function()
			store:UpdateAsync("totali", function(old)
				local t = type(old) == "table" and old or {}
				for id, n in pairs(batch) do
					t[id] = (t[id] or 0) + n
				end
				saved = t
				return t
			end)
		end)
		if not ok then
			-- rimette i conteggi in coda per il prossimo tentativo
			for id, n in pairs(batch) do
				pending[id] = (pending[id] or 0) + n
			end
			if not warned then
				warned = true
				warn("[ArenaIdee] conteggi non salvati (DataStore non disponibile): restano in memoria. " .. tostring(err))
			end
		end
	end)()
end

-- le voci piu' create: { {id, n}, ... }
function Conteggi.top(n)
	local all = {}
	for id, c in pairs(saved or {}) do
		all[id] = c
	end
	for id, c in pairs(pending) do
		all[id] = (all[id] or 0) + c
	end
	if not saved then
		all = {}
		for id, c in pairs(session) do
			all[id] = c
		end
	end
	local list = {}
	for id, c in pairs(all) do
		list[#list + 1] = { id, c }
	end
	table.sort(list, function(a, b)
		return a[2] > b[2]
	end)
	local out = {}
	for i = 1, math.min(n or 20, #list) do
		out[i] = list[i]
	end
	return out
end

-- "/topidee [n]" in chat: solo per il proprietario del gioco o in Studio
function Conteggi.command(player, msg)
	local n = string.match(msg, "^/topidee%s*(%d*)")
	if not n then
		return false
	end
	local RunService = game:GetService("RunService")
	local allowed = RunService:IsStudio() or player.UserId == game.CreatorId
	if not allowed then
		return true
	end
	local top = Conteggi.top(tonumber(n) or 20)
	if #top == 0 then
		G.notify(player, "Nessuna idea contata finora", "info")
		return true
	end
	local names = {}
	for i = 1, #top do
		local id = top[i][1]
		local e = G.Archivio.ById and G.Archivio.ById[id]
		local label = (e and e.name) or id
		names[#names + 1] = i .. ". " .. label .. " (" .. top[i][2] .. ")"
	end
	-- a blocchi di 5 per non fare righe lunghissime
	for i = 1, #names, 5 do
		local chunk = {}
		for j = i, math.min(i + 4, #names) do
			chunk[#chunk + 1] = names[j]
		end
		G.notify(player, table.concat(chunk, "   "), "info")
	end
	print("[ArenaIdee] top idee: " .. table.concat(names, ", "))
	return true
end

return Conteggi
