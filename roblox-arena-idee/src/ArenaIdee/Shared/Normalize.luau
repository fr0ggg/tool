--[[
	Normalize: trasforma quello che il giocatore scrive in parole "pulite" da cercare nell'archivio.
	  "La CASA di Fuoco!!"  ->  { "casa", "fuoco" }
	- minuscole, niente accenti, niente punteggiatura
	- toglie articoli e preposizioni (il, la, di, da, the, of...)
	- sa proporre il singolare di una parola italiana o inglese (case -> casa, knives -> knife)
	Le stesse regole valgono per i nomi scritti nell'archivio, cosi' tutto combacia.
	Solo Lua puro.
]]

local Normalize = {}

local ACCENTS = {
	{ "à", "a" }, { "á", "a" }, { "â", "a" }, { "ä", "a" }, { "ã", "a" }, { "å", "a" },
	{ "À", "a" }, { "Á", "a" }, { "Â", "a" }, { "Ä", "a" },
	{ "è", "e" }, { "é", "e" }, { "ê", "e" }, { "ë", "e" }, { "È", "e" }, { "É", "e" },
	{ "ì", "i" }, { "í", "i" }, { "î", "i" }, { "ï", "i" }, { "Ì", "i" }, { "Í", "i" },
	{ "ò", "o" }, { "ó", "o" }, { "ô", "o" }, { "ö", "o" }, { "õ", "o" }, { "Ò", "o" }, { "Ó", "o" },
	{ "ù", "u" }, { "ú", "u" }, { "û", "u" }, { "ü", "u" }, { "Ù", "u" }, { "Ú", "u" },
	{ "ç", "c" }, { "ñ", "n" }, { "ß", "ss" }, { "œ", "oe" }, { "æ", "ae" },
	{ "’", " " }, { "‘", " " }, { "´", " " }, { "`", " " },
}

-- parole che non dicono niente (articoli, preposizioni, riempitivi)
local STOP = {}
for w in string.gmatch([[
il lo la i gli le l un uno una un d del dello della dei degli delle di da dal dallo dalla dai dagli dalle
a al allo alla ai agli alle ad con col coi per su sul sullo sulla sui sugli sulle in nel nello nella nei negli nelle
tra fra e ed o od che mi ti ci vi si me ne mio mia miei mie tuo tua suo sua questo questa quello quella
voglio vorrei dammi dai fammi metti evoca evocare crea creare usa usare prendi spawn give
the a an of with and or to for in on at by my your some please i want
]], "%S+") do
	STOP[w] = true
end
Normalize.Stop = STOP

-- toglie accenti e simboli, lascia lettere, numeri e spazi singoli
function Normalize.clean(text)
	if type(text) ~= "string" then
		return ""
	end
	local s = text
	for i = 1, #ACCENTS do
		s = string.gsub(s, ACCENTS[i][1], ACCENTS[i][2])
	end
	s = string.lower(s)
	s = string.gsub(s, "[^%w%s]", " ")
	s = string.gsub(s, "%s+", " ")
	s = string.match(s, "^%s*(.-)%s*$") or ""
	return s
end

-- parole pulite, senza articoli e preposizioni
function Normalize.tokens(text)
	local out = {}
	for w in string.gmatch(Normalize.clean(text), "%S+") do
		if not STOP[w] then
			out[#out + 1] = w
		end
	end
	return out
end

-- la "chiave" di un nome dell'archivio: le sue parole pulite unite da uno spazio
function Normalize.key(text)
	return table.concat(Normalize.tokens(text), " ")
end

-- possibili singolari di una parola (la parola stessa e' sempre la prima)
function Normalize.singulars(w)
	local out = { w }
	local n = #w
	if n < 3 then
		return out
	end
	local function add(s)
		if s and #s >= 2 then
			for i = 1, #out do
				if out[i] == s then
					return
				end
			end
			out[#out + 1] = s
		end
	end
	local last = string.sub(w, -1)
	local stem = string.sub(w, 1, -2)
	-- inglese
	if string.sub(w, -3) == "ies" then
		add(string.sub(w, 1, -4) .. "y")
	end
	if string.sub(w, -3) == "ves" then
		add(string.sub(w, 1, -4) .. "f")
		add(string.sub(w, 1, -4) .. "fe")
	end
	if string.sub(w, -2) == "es" then
		add(string.sub(w, 1, -3))
	end
	if last == "s" and string.sub(w, -2) ~= "ss" then
		add(stem)
	end
	if w == "mice" then
		add("mouse")
	end
	if w == "geese" then
		add("goose")
	end
	if w == "teeth" then
		add("tooth")
	end
	if w == "feet" then
		add("foot")
	end
	if w == "men" or string.sub(w, -3) == "men" then
		add(string.sub(w, 1, -4) .. "man")
	end
	if w == "people" then
		add("person")
	end
	-- italiano
	if string.sub(w, -3) == "chi" then
		add(string.sub(w, 1, -4) .. "co")
		add(string.sub(w, 1, -4) .. "ca")
	end
	if string.sub(w, -3) == "ghi" then
		add(string.sub(w, 1, -4) .. "go")
		add(string.sub(w, 1, -4) .. "ga")
	end
	if string.sub(w, -3) == "che" then
		add(string.sub(w, 1, -4) .. "ca")
	end
	if string.sub(w, -3) == "ghe" then
		add(string.sub(w, 1, -4) .. "ga")
	end
	if string.sub(w, -3) == "cie" or string.sub(w, -3) == "gie" then
		add(stem .. "a")
	end
	if last == "i" then
		add(stem .. "o")
		add(stem .. "e")
		add(stem .. "a")
		add(stem .. "io")
	elseif last == "e" then
		add(stem .. "a")
		add(stem .. "e")
	end
	-- uomo/uomini, uovo/uova, dito/dita
	if w == "uomini" then
		add("uomo")
	end
	if w == "uova" then
		add("uovo")
	end
	return out
end

-- tasti vicini sulla tastiera (QWERTY, anche quella italiana e quella del telefono) e lettere che si
-- confondono scrivendo (c/k, s/z, i/y/j, v/w): sbagliare una di queste e' un errore di battitura,
-- cambiare una lettera con una lontana invece fa quasi sempre un'altra parola ("boss" non e' "moss")
local NEAR = {}
do
	local rows = { "qwertyuiop", "asdfghjkl", "zxcvbnm" }
	local function link(a, b)
		if a and b and a ~= "" and b ~= "" then
			NEAR[a .. b] = true
			NEAR[b .. a] = true
		end
	end
	for r = 1, #rows do
		local row = rows[r]
		for c = 1, #row do
			local ch = string.sub(row, c, c)
			link(ch, string.sub(row, c + 1, c + 1))
			if rows[r + 1] then
				-- la riga sotto e' spostata di mezzo tasto: tocca i tasti c-1 e c
				if c > 1 then
					link(ch, string.sub(rows[r + 1], c - 1, c - 1))
				end
				link(ch, string.sub(rows[r + 1], c, c))
			end
		end
	end
	link("c", "k")
	link("s", "z")
	link("i", "y")
	link("i", "j")
	link("v", "w")
end
Normalize.Near = NEAR

local function subCost(x, y)
	if x == y then
		return 0
	end
	if NEAR[string.char(x, y)] then
		return 1
	end
	return 2
end

-- distanza tra due parole (quante lettere sbagliate, mancanti, in piu' o scambiate).
-- Una lettera cambiata con un tasto lontano conta 2.
function Normalize.distance(a, b, limit)
	local la, lb = #a, #b
	if math.abs(la - lb) > (limit or 99) then
		return 99
	end
	if la == 0 then
		return lb
	end
	if lb == 0 then
		return la
	end
	local prev2, prev, cur = {}, {}, {}
	for j = 0, lb do
		prev[j] = j
	end
	for i = 1, la do
		cur[0] = i
		local ai = string.byte(a, i)
		local rowMin = cur[0]
		for j = 1, lb do
			local bj = string.byte(b, j)
			local cost = subCost(ai, bj)
			local v = prev[j] + 1
			if cur[j - 1] + 1 < v then
				v = cur[j - 1] + 1
			end
			if prev[j - 1] + cost < v then
				v = prev[j - 1] + cost
			end
			if i > 1 and j > 1 and ai == string.byte(b, j - 1) and string.byte(a, i - 1) == bj then
				if prev2[j - 2] + 1 < v then
					v = prev2[j - 2] + 1
				end
			end
			cur[j] = v
			if v < rowMin then
				rowMin = v
			end
		end
		if limit and rowMin > limit then
			return 99
		end
		prev2, prev, cur = prev, cur, prev2
	end
	return prev[lb]
end

-- quanti errori accettiamo per una parola di quella lunghezza
-- (fino a 8 lettere uno solo: con due, troppe parole vere diventano un'altra parola)
function Normalize.tolerance(len)
	if len <= 3 then
		return 0
	end
	if len <= 8 then
		return 1
	end
	return 2
end

-- parole vere e comuni che assomigliano a un nome dell'archivio ma non sono un errore di battitura:
-- non vengono mai "corrette" (diventano un'idea misteriosa). Solo se non c'e' una voce adatta.
Normalize.NoFuzzy = {}
for w in string.gmatch([[
lampone lamponi pera pere mango kiwi
]], "%S+") do
	Normalize.NoFuzzy[w] = true
end

-- numeri scritti a parole
Normalize.Numbers = {
	["2"] = 2, ["3"] = 3, ["4"] = 4, ["5"] = 5, ["10"] = 10, ["100"] = 100, ["1000"] = 1000,
	due = 2, tre = 3, quattro = 4, cinque = 5, sei = 6, dieci = 10, cento = 100, mille = 1000,
	two = 2, three = 3, four = 4, five = 5, ten = 10, hundred = 100, thousand = 1000,
}

return Normalize
