--[[
	PARSER: dal testo scritto dal giocatore a "che cosa gli diamo".

	  Parser.parse("casa di fuoco gigante")
	    -> { ok = true, entry = <voce casa>, mods = { fuoco, gigante }, label = "Casa di fuoco gigante", ... }
	  Parser.parse("ulti pioggia di squali")
	    -> { ok = true, ult = true, template = <pioggia>, entry = <voce squalo>, ... }

	Come cerca:
	  1) toglie articoli, accenti e punteggiatura (Normalize)
	  2) "ulti"/"ultimate" davanti = vuole cambiare l'ultimate
	  3) cerca lo schema ("pioggia di", "esercito di"...) se c'e' anche un oggetto
	  4) cerca l'oggetto: frase piu' lunga possibile, prima uguale, poi al singolare, poi "simile"
	     (errori di battitura: stessa prima lettera, un errore fino a 8 lettere, due da 9, tasti vicini);
	     se una parola e' sia oggetto sia modificatore ("fuoco") vince l'altra
	  5) le parole che restano diventano modificatori (gigante, di fuoco, doppio...) o numeri
	  6) se non trova niente: idea misteriosa (oggetto inventato, sempre uguale per la stessa parola)
]]

local Normalize = require(script.Parent.Normalize)
local Archivio = require(script.Parent.Archivio)

local Parser = {}

local ULT_WORDS = {
	ulti = true, ult = true, ultimate = true, ultimata = true, ulta = true, ultra_mossa = true,
	definitiva = true, suprema = true, finale = true, special = true, speciale = true,
}
Parser.UltWords = ULT_WORDS

local QUALITY_NAMES = { [3] = "esatta", [2] = "singolare", [1] = "simile" }

-- ------------------------------------------------------------------ ricerca nell'indice
local fuzzyCache = { item = {}, mod = {}, ult = {}, tpl = {} }

local function fuzzy(kind, key)
	local cache = fuzzyCache[kind]
	local hit = cache[key]
	if hit ~= nil then
		if hit == false then
			return nil
		end
		return hit
	end
	local tol = Normalize.tolerance(#key)
	if Normalize.NoFuzzy[key] then
		tol = 0
	end
	local best, bestD = nil, tol + 1
	if tol > 0 then
		local first = string.byte(key, 1)
		local keys = Archivio.Keys[kind]
		for i = 1, #keys do
			local k = keys[i]
			-- la prima lettera si sbaglia di rado; e un nome corto ("pea") non accetta errori
			-- nemmeno quando e' lui il bersaglio
			local kt = math.min(tol, Normalize.tolerance(#k))
			if kt > 0 and string.byte(k, 1) == first and math.abs(#k - #key) <= kt then
				local d = Normalize.distance(key, k, kt)
				if d <= kt and d < bestD then
					bestD = d
					best = k
					if d == 1 then
						break
					end
				end
			end
		end
	end
	local result = nil
	if best then
		result = Archivio.Index[kind][best]
	end
	cache[key] = result or false
	return result
end

-- combinazioni di singolari per una sequenza di parole (al massimo 3 parole)
local function singularCombos(words)
	local combos = { "" }
	for i = 1, #words do
		local forms = Normalize.singulars(words[i])
		local nextCombos = {}
		for a = 1, #combos do
			for b = 1, #forms do
				local c = combos[a]
				if c == "" then
					c = forms[b]
				else
					c = c .. " " .. forms[b]
				end
				nextCombos[#nextCombos + 1] = c
				if #nextCombos > 150 then
					break
				end
			end
		end
		combos = nextCombos
	end
	return combos
end

-- cerca una sequenza di parole. Ritorna voce, qualita' (3 esatta, 2 singolare, 1 simile)
function Parser.lookup(kind, words, allowFuzzy)
	local key = table.concat(words, " ")
	local index = Archivio.Index[kind]
	local e = index[key]
	if e then
		return e, 3
	end
	if #words <= 3 then
		local combos = singularCombos(words)
		for i = 2, #combos do
			e = index[combos[i]]
			if e then
				return e, 2
			end
		end
	end
	-- i modificatori sono scritti al maschile: "magica", "velenose", "magiche" -> "magico", "velenoso"
	if kind == "mod" and #words == 1 and #key >= 4 then
		local stem = nil
		local tail3 = string.sub(key, -3)
		if tail3 == "che" or tail3 == "ghe" then
			stem = string.sub(key, 1, -3)
		elseif string.sub(key, -1) == "a" or string.sub(key, -1) == "e" then
			stem = string.sub(key, 1, -2)
		end
		if stem then
			e = index[stem .. "o"]
			if e then
				return e, 2
			end
		end
	end
	if allowFuzzy and #key >= 4 then
		e = fuzzy(kind, key)
		if e then
			return e, 1
		end
	end
	return nil, 0
end

local function slice(t, i, n)
	local out = {}
	for k = i, i + n - 1 do
		out[#out + 1] = t[k]
	end
	return out
end

local function isModWord(w)
	return Archivio.Index.mod[w] ~= nil
end

-- la frase migliore dentro le parole: { entry, i, n, q, kind }
local function findBest(tokens, kinds)
	local best = nil
	local bestScore = -1
	local maxN = math.min(4, #tokens)
	for n = maxN, 1, -1 do
		for i = 1, #tokens - n + 1 do
			local words = slice(tokens, i, n)
			for ki = 1, #kinds do
				local kind = kinds[ki].kind
				local e, q = Parser.lookup(kind, words, true)
				-- un nome solo "simile" non ruba le parole che sono modificatori ("forte", "veloce")
				if e and q == 1 then
					for w = 1, #words do
						if isModWord(words[w]) then
							e = nil
							break
						end
					end
				end
				if e then
					local score = n * 10 + q * 3 + kinds[ki].bonus
					-- un nome lungo "simile" non deve battere un nome corto esatto ("aglio di fuoco")
					if q == 1 and n >= 2 then
						score = score - (n - 1) * 8
					end
					-- una parola che e' anche modificatore perde contro qualunque altro nome,
					-- anche solo "simile" ("dargo gigante" e' un drago gigante)
					if n == 1 and isModWord(words[1]) then
						score = score - 7
					end
					-- a parita' vince la prima parola (in italiano il nome viene prima)
					score = score - i * 0.01
					if score > bestScore then
						bestScore = score
						best = { entry = e, i = i, n = n, q = q, kind = kind }
					end
				end
			end
		end
	end
	return best
end

-- ------------------------------------------------------------------ idea misteriosa
local MYSTERY_KINDS = {
	{ k = "throw", m = { "rock:crystal", "ball:disco", "orb:soul", "symbol:question", "gem:amethyst", "toy:dice" } },
	{ k = "melee", m = { "club:bone", "staff:crystal", "wand:star", "glove:hand" } },
	{ k = "shoot", m = { "blaster:toy", "wand:wand", "pistol:raygun" }, proj = { "star", "bubble", "note", "card", "goo" } },
	{ k = "summon", m = { "blob:slime", "blob:spirit", "monster:eyeball", "blob:wisp", "monster:blob_eye" } },
	{ k = "strike", m = { "symbol:exclamation", "orb:eye" }, shape = { "bolt", "spikes", "geyser", "fall" } },
	{ k = "bomb", m = { "bomb:cherry", "orb:atom", "gem:ruby" } },
	{ k = "trap", m = { "trap_obj:marbles", "slime_puddle:ink", "trap_obj:spikes" } },
	{ k = "aura", m = { "orb:soul", "flame:green" } },
}
local MYSTERY_COLORS = { "magia", "neon_rosa", "neon_verde", "ciano", "oro", "arcobaleno", "viola", "lime", "corallo", "turchese" }
local MYSTERY_FX = { "confuse", "shock", "bounce", "love", "shrink", "gravity", "sound", "poison", "ice", "fire" }

local function hash(s)
	local h = 5381
	for i = 1, #s do
		h = (h * 33 + string.byte(s, i)) % 2147483647
	end
	return h
end

function Parser.mystery(text)
	local key = Normalize.clean(text)
	local h = hash(key)
	local function pick(list, salt)
		return list[((h + salt * 7919) % #list) + 1]
	end
	local kind = pick(MYSTERY_KINDS, 1)
	local e = {
		id = "mistero_" .. tostring(h % 100000),
		name = "Mystery Idea",
		cat = "Misteri",
		k = kind.k,
		m = pick(kind.m, 2),
		c = pick(MYSTERY_COLORS, 3) .. "," .. pick(MYSTERY_COLORS, 4),
		fx = pick(MYSTERY_FX, 5),
		mystery = true,
	}
	local x = {}
	if kind.proj then
		x.proj = pick(kind.proj, 6)
	end
	if kind.shape then
		x.shape = pick(kind.shape, 7)
	end
	e.x = x
	local Tipi = require(script.Parent.Tipi)
	local t = Tipi.List[e.k]
	e.d = math.floor(t.d * (0.8 + (h % 50) / 100))
	e.cd = t.cd
	e.p = Tipi.params(e)
	return e
end

-- ------------------------------------------------------------------ parse
function Parser.parse(text)
	Archivio.load()
	local tokens = Normalize.tokens(text)
	local result = { ok = false, mods = {}, count = 0, unknown = {}, ult = false }
	if #tokens == 0 then
		-- solo parole vuote o simboli ("the", "!!!"): diventa comunque un'idea misteriosa
		local raw = string.gsub(string.lower(tostring(text or "")), "%s+", "")
		if raw == "" then
			result.reason = "vuoto"
			return result
		end
		tokens = { string.sub(raw, 1, 20) }
	end
	if #tokens > 8 then
		local cut = {}
		for i = 1, 8 do
			cut[i] = tokens[i]
		end
		tokens = cut
	end

	-- 1) "ulti ..."
	while tokens[1] and ULT_WORDS[tokens[1]] do
		result.ult = true
		table.remove(tokens, 1)
	end
	if #tokens == 0 then
		result.reason = "manca la parola dopo ulti"
		return result
	end

	-- 2) schema ("pioggia di ...") solo se c'e' anche altro
	if #tokens >= 2 then
		-- un nome di piu' parole dell'archivio vince sullo schema ("nuvola di pioggia")
		local whole = findBest(tokens, { { kind = "item", bonus = 0 } })
		for i = 1, #tokens do
			local tpl = Parser.lookup("tpl", { tokens[i] }, false)
			local inside = whole and whole.n >= 2 and whole.q >= 2 and i >= whole.i and i < whole.i + whole.n
			if tpl and not inside then
				local rest = {}
				for k = 1, #tokens do
					if k ~= i then
						rest[#rest + 1] = tokens[k]
					end
				end
				local probe = findBest(rest, { { kind = "item", bonus = 0 } })
				if probe then
					result.template = tpl
					result.ult = true
					tokens = rest
					break
				end
			end
		end
	end

	-- 3) l'oggetto (o l'ultimate)
	local kinds = { { kind = "item", bonus = 0 } }
	if result.ult and not result.template then
		kinds[2] = { kind = "ult", bonus = 2 }
	end
	local best = findBest(tokens, kinds)
	-- una parola che e' anche modificatore ("gigante", "acqua") diventa la sua voce solo se nella
	-- frase non c'e' altro da capire: "pippo gigante" resta un'idea misteriosa gigante
	if best and best.n == 1 and isModWord(tokens[best.i]) then
		for k = 1, #tokens do
			local w = tokens[k]
			if k ~= best.i and not Normalize.Numbers[w] and not Parser.lookup("mod", { w }, true) then
				best = nil
				break
			end
		end
	end
	if not result.ult then
		-- "tsunami" anche senza "ulti" diventa l'ultimate; e un'ultimate scritta giusta
		-- vince su un oggetto trovato solo "simile" ("tempo fermo" non e' "tempio")
		local ultBest = findBest(tokens, { { kind = "ult", bonus = 0 } })
		if ultBest and (not best or (ultBest.q >= 2 and (best.q == 1 or ultBest.n > best.n))) then
			best = ultBest
			result.ult = true
		end
	end

	local leftover = {}
	if best then
		for k = 1, #tokens do
			if k < best.i or k >= best.i + best.n then
				leftover[#leftover + 1] = tokens[k]
			end
		end
		result.entry = best.entry
		result.quality = QUALITY_NAMES[best.q]
		result.isUltEntry = best.kind == "ult"
	else
		leftover = tokens
	end

	-- 4) modificatori e numeri
	local seenMods = {}
	for k = 1, #leftover do
		local w = leftover[k]
		local num = Normalize.Numbers[w]
		local mod = Parser.lookup("mod", { w }, true)
		if mod and not seenMods[mod.id] then
			seenMods[mod.id] = true
			result.mods[#result.mods + 1] = mod
		elseif num then
			result.count = math.max(result.count, math.min(num, 5) - 1)
		elseif not mod then
			result.unknown[#result.unknown + 1] = w
		end
	end

	-- 5) niente oggetto: idea misteriosa (anche solo con modificatori)
	if not result.entry then
		result.entry = Parser.mystery(text)
		result.mystery = true
		result.quality = "misteriosa"
		result.unknown = {}
	end

	result.ok = true
	result.label = Parser.label(result)
	return result
end

-- nome da mostrare (solo testo dell'archivio: mai quello scritto dal giocatore)
function Parser.label(r)
	-- in inglese: i modificatori vanno davanti ("Giant Fire Dragon")
	local s = r.entry.name
	for i = 1, #r.mods do
		s = (r.mods[i].en or r.mods[i].a) .. " " .. s
	end
	if r.template then
		s = s .. " " .. r.template.name
	end
	if r.count > 0 then
		s = s .. " x" .. tostring(r.count + 1)
	end
	return s
end

-- che ultimate diventa un oggetto scritto dopo "ulti" senza schema
function Parser.defaultUltType(entry)
	local k = entry.k
	if k == "summon" then
		return "army"
	end
	if k == "melee" or k == "beam" then
		return "giantweapon"
	end
	if k == "shoot" or k == "throw" or k == "bomb" then
		return "rain"
	end
	if k == "mount" then
		return "titan"
	end
	return "fall"
end

return Parser
