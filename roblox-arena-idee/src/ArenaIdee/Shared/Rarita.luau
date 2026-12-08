--[[
	RARITA' delle voci (Idea Index) e SET a tema. Stesso calcolo su server e client.
	La rarita' dipende dalla PAROLA, mai dalla fortuna: la stessa voce ha sempre la stessa rarita'.

	  Rarita.of(entryOrId, Elenco) -> indice 1..7
	  Rarita.NAMES[i], Rarita.COLORS[i], Rarita.REWARD[i] (monete una volta sola)
	  Rarita.SETS: set a tema -> titolo + aura (solo estetica)
]]

local Rarita = {}

Rarita.NAMES = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" }
Rarita.COLORS = {
	Color3.fromRGB(200, 200, 205),
	Color3.fromRGB(110, 220, 110),
	Color3.fromRGB(80, 160, 255),
	Color3.fromRGB(180, 90, 255),
	Color3.fromRGB(255, 170, 40),
	Color3.fromRGB(255, 70, 120),
	Color3.fromRGB(40, 255, 230),
}
Rarita.REWARD = { 5, 10, 25, 50, 100, 250, 500 }
Rarita.COMMON, Rarita.UNCOMMON, Rarita.RARE, Rarita.EPIC, Rarita.LEGENDARY, Rarita.MYTHIC, Rarita.SECRET = 1, 2, 3, 4, 5, 6, 7

-- scelte a mano (le parole piu' desiderate)
local MYTHIC = {
	drago = true, blob_brainrot = true, buco_nero_oggetto = true, unicorno = true, tirannosauro = true,
	kraken = true, fenice = true, ufo = true, sole = true,
}
local SECRET = {
	sei_sette = true, stanze_gialle = true, minatore_occhi_vuoti = true, inseguitore_senza_volto = true,
	water_ballerino = true, gigante_megafono = true,
}
Rarita.MYTHIC_IDS = MYTHIC
Rarita.SECRET_IDS = SECRET

local function hash(s)
	local h = 7
	for i = 1, #s do
		h = (h * 31 + string.byte(s, i)) % 100003
	end
	return h % 100
end

local function family(entry, Elenco)
	local m = type(entry.m) == "string" and entry.m or ""
	local recipe = string.match(m, "^([%w_]+)") or m
	local e = Elenco and Elenco[recipe]
	return e and e[1] or "Oggetti"
end

function Rarita.of(entry, Elenco)
	if type(entry) == "string" then
		if string.sub(entry, 1, 7) == "legend_" then
			return 6
		end
		entry = { id = entry }
	end
	local id = tostring(entry.id or "")
	if string.sub(id, 1, 7) == "legend_" then
		return 6
	end
	if SECRET[id] then
		return 7
	end
	if MYTHIC[id] then
		return 6
	end
	if entry.mystery then
		return 1
	end
	local h = hash(id)
	local cd = entry.cd or 1
	local t = 1
	if cd >= 6 then
		t = 2
	end
	if cd >= 12 then
		t = 3
	end
	if family(entry, Elenco) == "Grandi" and t < 2 then
		t = 2
	end
	if cd >= 20 or (t == 3 and h < 15) then
		return 5
	end
	if t == 3 then
		return h < 55 and 4 or 3
	end
	if t == 2 then
		return h < 60 and 3 or 2
	end
	return h < 70 and 1 or 2
end

-- set a tema: trova tutte le voci del set -> titolo e aura (estetica, nessun vantaggio)
Rarita.SETS = {
	{ id = "starter", name = "Starter", title = "Idea Rookie", aura = "sparkle", ids = { "cane", "spada", "mela", "fuoco", "rana", "albero", "razzo", "fulmine", "gatto", "pizza" } },
	{ id = "animals", name = "Animal Friends", title = "Zookeeper", aura = "leaf", ids = { "cane", "gatto", "mucca", "rana", "pinguino", "orso", "lupo", "coniglio" } },
	{ id = "food", name = "Snack Time", title = "Master Chef", aura = "sparkle", ids = { "pizza", "banana", "hamburger", "torta", "mela", "sushi", "panino", "ciambella" } },
	{ id = "memes", name = "Brainrot Club", title = "Meme Lord", aura = "rainbow", ids = { "blob_brainrot", "sei_sette", "water_ballerino", "sguardo_sigma", "mascella_scolpita", "aura_assurda", "totem_tambureggiante", "tassa_del_panino" } },
	{ id = "weapons", name = "Armory", title = "Weapon Master", aura = "fire", ids = { "spada", "pistola", "arco", "martello", "bomba", "scudo", "cannone", "laser" } },
	{ id = "folklore", name = "Night Tales", title = "Myth Hunter", aura = "ghost", ids = { "fantasma", "vampiro", "zombie", "yeti", "kraken", "lupo_mannaro", "chupacabra", "bigfoot" } },
	{ id = "space", name = "Star Voyager", title = "Astronaut", aura = "stars", ids = { "ufo", "razzo", "alieno", "buco_nero_oggetto", "luna", "sole", "astronauta", "pianeta" } },
}

-- set completati da un indice { id = ... }
function Rarita.setsDone(index)
	local out = {}
	for i = 1, #Rarita.SETS do
		local s = Rarita.SETS[i]
		local all = true
		for j = 1, #s.ids do
			if not index[s.ids[j]] then
				all = false
				break
			end
		end
		if all then
			out[#out + 1] = s
		end
	end
	return out
end

return Rarita
