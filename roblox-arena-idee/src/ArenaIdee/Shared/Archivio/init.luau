--[[
	ARCHIVIO: carica tutte le voci (cartella Oggetti, un modulo per categoria), i modificatori
	e le ultimate, e costruisce l'indice per trovarle in fretta dal testo.

	Formato di un file della cartella Oggetti:
	  return {
	    cat = "Armi bianche",
	    voci = {
	      { id = "spada", n = "spada,lama|sword,blade", k = "melee", m = "sword", c = "acciaio,oro" },
	      ...
	    },
	  }
	I campi di una voce sono spiegati in docs/ARCHIVIO.md.
]]

local Normalize = require(script.Parent.Normalize)
local Tipi = require(script.Parent.Tipi)

local Archivio = {}

Archivio.Items = {} -- tutte le voci, in ordine di caricamento
Archivio.ById = {}
Archivio.Mods = {}
Archivio.ModById = {}
Archivio.Ults = {}
Archivio.UltById = {}
Archivio.Templates = {}
Archivio.UltTypes = {}
Archivio.Categories = {} -- { { cat = "...", count = n } }
-- indice: tipo ("item", "mod", "ult", "tpl") -> chiave del nome -> voce
Archivio.Index = { item = {}, mod = {}, ult = {}, tpl = {} }
-- chiavi in elenco (per la ricerca "simile")
Archivio.Keys = { item = {}, mod = {}, ult = {}, tpl = {} }
-- doppioni trovati durante il caricamento (li segnala il controllo dell'archivio)
Archivio.Problems = {}

local function problem(msg)
	Archivio.Problems[#Archivio.Problems + 1] = msg
end

-- "casa,casetta|house,home" -> { "casa", "casetta", "house", "home" }
function Archivio.splitNames(n)
	local out = {}
	if type(n) ~= "string" then
		return out
	end
	for part in string.gmatch(n, "[^|]+") do
		for name in string.gmatch(part, "[^,]+") do
			local trimmed = string.match(name, "^%s*(.-)%s*$")
			if trimmed and trimmed ~= "" then
				out[#out + 1] = trimmed
			end
		end
	end
	return out
end

local function capitalize(s)
	return string.upper(string.sub(s, 1, 1)) .. string.sub(s, 2)
end

-- nome inglese da mostrare: il primo nome dopo "|", con le iniziali maiuscole ("fire dragon" -> "Fire Dragon")
function Archivio.englishName(n, fallback)
	local en = type(n) == "string" and string.match(n, "|%s*([^,|]+)") or nil
	if not en or en == "" then
		local names = Archivio.splitNames(n)
		en = names[1] or tostring(fallback)
	end
	en = string.match(en, "^%s*(.-)%s*$")
	return (string.gsub(en, "(%a)([%w']*)", function(a, b)
		return string.upper(a) .. b
	end))
end
local englishName = Archivio.englishName

local function addKeys(kind, entry, label)
	local names = Archivio.splitNames(entry.n)
	if #names == 0 then
		problem(label .. " '" .. tostring(entry.id) .. "': nessun nome")
	end
	local index = Archivio.Index[kind]
	local keys = Archivio.Keys[kind]
	for i = 1, #names do
		local key = Normalize.key(names[i])
		if key ~= "" then
			local old = index[key]
			if old == nil then
				index[key] = entry
				keys[#keys + 1] = key
			elseif old ~= entry then
				problem(label .. " '" .. tostring(entry.id) .. "': il nome \"" .. names[i] .. "\" e' gia' di '" .. tostring(old.id) .. "'")
			end
		end
	end
	return names
end

local function finishItem(e, cat)
	e.cat = cat
	local names = Archivio.splitNames(e.n)
	e.nameIt = capitalize(names[1] or tostring(e.id))
	e.name = englishName(e.n, e.id)
	local t = Tipi.List[e.k]
	if t then
		if e.d == nil then
			e.d = t.d
		end
		if e.cd == nil then
			e.cd = t.cd
		end
	end
	e.p = Tipi.params(e)
end

function Archivio.addItems(cat, list)
	local count = 0
	for i = 1, #list do
		local e = list[i]
		if type(e) ~= "table" or type(e.id) ~= "string" then
			problem(cat .. ": voce " .. i .. " senza id")
		elseif Archivio.ById[e.id] then
			problem(cat .. ": id '" .. e.id .. "' doppio (c'e' gia' in " .. tostring(Archivio.ById[e.id].cat) .. ")")
		else
			finishItem(e, cat)
			Archivio.ById[e.id] = e
			Archivio.Items[#Archivio.Items + 1] = e
			addKeys("item", e, cat)
			count = count + 1
		end
	end
	Archivio.Categories[#Archivio.Categories + 1] = { cat = cat, count = count }
end

function Archivio.addMods(list)
	for i = 1, #list do
		local m = list[i]
		m.en = englishName(m.n, m.id)
		Archivio.Mods[#Archivio.Mods + 1] = m
		Archivio.ModById[m.id] = m
		addKeys("mod", m, "modificatore")
	end
end

function Archivio.addUltimates(data)
	Archivio.UltTypes = data.Types or {}
	for i = 1, #(data.List or {}) do
		local u = data.List[i]
		local names = Archivio.splitNames(u.n)
		u.nameIt = capitalize(names[1] or u.id)
		u.name = englishName(u.n, u.id)
		u.isUlt = true
		Archivio.Ults[#Archivio.Ults + 1] = u
		Archivio.UltById[u.id] = u
		addKeys("ult", u, "ultimate")
	end
	for i = 1, #(data.Templates or {}) do
		local t = data.Templates[i]
		local names = Archivio.splitNames(t.n)
		t.nameIt = capitalize(names[1] or t.id)
		t.name = englishName(t.n, t.id)
		Archivio.Templates[#Archivio.Templates + 1] = t
		addKeys("tpl", t, "schema")
	end
end

-- carica tutto dalla cartella (una volta sola)
local loaded = false
function Archivio.load()
	if loaded then
		return Archivio
	end
	loaded = true
	local folder = script:FindFirstChild("Oggetti")
	if folder then
		local modules = folder:GetChildren()
		table.sort(modules, function(a, b)
			return a.Name < b.Name
		end)
		for i = 1, #modules do
			local m = modules[i]
			if m:IsA("ModuleScript") then
				local ok, data = pcall(require, m)
				if ok and type(data) == "table" and type(data.voci) == "table" then
					Archivio.addItems(data.cat or m.Name, data.voci)
				else
					problem("il file '" .. m.Name .. "' non si carica: " .. tostring(data))
				end
			end
		end
	end
	Archivio.addMods(require(script.Modificatori))
	Archivio.addUltimates(require(script.Ultimate))
	return Archivio
end

return Archivio
