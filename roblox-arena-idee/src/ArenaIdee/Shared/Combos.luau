--[[
	COMBO: quando due idee sono vicine (una appena creata, l'altra gia' in campo) succede una scena.
	Solo dati: il motore e' Server/Combos.luau.

	Ogni combo: { id, name (inglese, nel popup "COMBO!"), a, b, r (raggio, studs), s (scena), p (parametri), c (colore) }
	a e b dicono che cosa deve combaciare; piu' scelte separate da virgola (basta una):
	  id:gatto       una voce precisa             k:summon     comportamento (Tipi)
	  fx:fire        un effetto (anche dai modificatori: "fire dragon" ha fx:fire)
	  mod:golden     un modificatore              m:quad       ricetta del modello (quad, biped, dragon...)
	  cat:Cibo       categoria dell'archivio      fam:Creature famiglia del modello
	  mat:wood|metal|gold|stone|glass|ice|plant|paper|cloth   materiale (dai colori della voce)
	  flammable      legno, carta, stoffa, piante  metal (= mat:metal)   legend (parola leggendaria)
	  creature       qualsiasi creatura           any          qualsiasi idea
	L'ordine conta: vince la prima combo della lista che combacia (le precise prima di quelle generiche).

	Scene (s) e parametri:
	  cloud    zona che acceca e fa danni a tick       p = { r, time, dmg, status }
	  zone     zona a terra con uno stato              p = { r, time, status, power, dmg }
	  burst    esplosione / onda sul secondo            p = { r, dmg, knock, status, stime, up }
	  chain    fulmine a catena dal secondo             p = { r, dmg, jumps }
	  pull     tira tutto verso il primo                p = { r, dmg, destroy }
	  pounce   le creature del primo saltano sul secondo p = { dmg, kill }
	  eat      il primo mangia il secondo (sparisce)    p = { heal, power, time }
	  bless    il primo potenzia il secondo             p = { heal, power, time }
	  hatch    nasce una creatura dal secondo           p = { item, hp, scale, life, atk }
	  swarm    escono creaturine                        p = { n, hp, dmg, life, scale }
	  jackpot  pioggia di monete-proiettile             p = { n, dmg, coins }
	  banish   il primo cancella il secondo             p = { r, dmg }
	  launch   lancia in aria i nemici vicini            p = { r, up, dmg }
	  heal     zona di cura per il padrone              p = { r, amt, time }
	  timber   cade un tronco in linea                   p = { len, dmg }
]]

return {
	-- ================================================= precise (coppie famose)
	{ id = "cat_mouse", name = "Cat & Mouse", a = "id:gatto", b = "id:topo,id:criceto", s = "pounce", p = { dmg = 35, kill = 60 }, c = "pelo_arancio" },
	{ id = "cats_dogs", name = "Cats & Dogs", a = "id:cane", b = "id:gatto", s = "pounce", p = { dmg = 25 }, c = "pelo_marrone" },
	{ id = "jackpot", name = "JACKPOT!", a = "id:distributore_automatico,id:slot_machine", b = "id:moneta", s = "jackpot", p = { n = 10, dmg = 6, coins = 5 }, c = "oro" },
	{ id = "baby_dragon", name = "Baby Dragon Hatches", a = "id:drago", b = "id:uovo", s = "hatch", p = { item = "drago", hp = 120, scale = 0.45, life = 15, atk = "fly" }, c = "rosso" },
	{ id = "dragon_slayer", name = "Dragon Slayer", a = "id:cavaliere", b = "id:drago", s = "pounce", p = { dmg = 40 }, c = "argento" },
	{ id = "abduction", name = "Abduction!", a = "id:ufo", b = "id:mucca", s = "launch", p = { r = 14, up = 110, dmg = 22 }, c = "lime" },
	{ id = "honey_rush", name = "Honey Rush", a = "id:fiore", b = "id:ape", s = "swarm", p = { n = 3, hp = 8, dmg = 5, life = 8, scale = 0.6 }, c = "giallo" },
	{ id = "sweet_tooth", name = "Sweet Tooth", a = "id:orso", b = "id:miele", s = "eat", p = { heal = 120, power = 1.5, time = 10 }, c = "caramello" },
	{ id = "banana_feast", name = "Banana Feast", a = "id:scimmia,id:gorilla", b = "id:banana", s = "eat", p = { heal = 60, power = 1.4, time = 8 }, c = "giallo" },
	{ id = "fish_snack", name = "Fish Snack", a = "id:pinguino,id:gatto,id:orso", b = "id:pesce", s = "eat", p = { heal = 50, power = 1.3, time = 8 }, c = "azzurro" },
	{ id = "feeding_frenzy", name = "Feeding Frenzy", a = "id:squalo", b = "id:pesce", s = "eat", p = { heal = 80, power = 1.6, time = 10 }, c = "blu" },
	{ id = "snack_attack", name = "Snack Attack", a = "id:rana", b = "id:mosca", s = "eat", p = { heal = 40, power = 1.3, time = 8 }, c = "verde" },
	{ id = "garlic_breath", name = "Garlic Breath", a = "id:aglio", b = "id:vampiro", s = "banish", p = { r = 8, dmg = 10 }, c = "bianco" },
	{ id = "ghost_busted", name = "Ghost Busted", a = "id:aspirapolvere,id:specchio", b = "id:fantasma", s = "banish", p = { r = 8, dmg = 12 }, c = "lilla" },
	{ id = "overcharged", name = "Overcharged", a = "id:batteria,fx:shock", b = "id:robot", s = "bless", p = { heal = 100, power = 1.6, time = 12 }, c = "fulmine" },
	{ id = "power_up", name = "Power Up", a = "id:pozione", b = "id:mago", s = "bless", p = { heal = 80, power = 1.6, time = 12 }, c = "viola" },
	{ id = "rainbow_magic", name = "Rainbow Magic", a = "id:arcobaleno", b = "id:unicorno", s = "heal", p = { r = 12, amt = 6, time = 6 }, c = "arcobaleno" },
	{ id = "timber", name = "TIMBER!", a = "id:ascia,id:sega,id:motosega", b = "id:albero", s = "timber", p = { len = 26, dmg = 25 }, c = "legno" },
	{ id = "fresh_pizza", name = "Fresh Pizza", a = "id:forno", b = "id:pizza", s = "heal", p = { r = 10, amt = 5, time = 6 }, c = "arancione" },
	{ id = "nailed_it", name = "Nailed It", a = "id:martello", b = "id:chiodo", s = "burst", p = { r = 12, dmg = 15, knock = 40 }, c = "ferro" },
	{ id = "mega_cannon", name = "Mega Cannon", a = "id:cannone", b = "k:bomb", s = "burst", p = { r = 16, dmg = 30, knock = 70 }, c = "grigio_scuro" },
	{ id = "avalanche", name = "Avalanche", a = "id:palla_di_neve", b = "fx:ice,id:pinguino", s = "burst", p = { r = 14, dmg = 18, knock = 50, status = "slow", stime = 2 }, c = "neve" },
	{ id = "infection", name = "Infection", a = "id:zombie", b = "m:biped", s = "pounce", p = { dmg = 30 }, c = "verde_scuro" },
	{ id = "moonshot", name = "Moonshot", a = "id:razzo", b = "id:luna,id:sole", s = "launch", p = { r = 16, up = 130, dmg = 15 }, c = "argento" },
	{ id = "spaghettified", name = "Spaghettified", a = "id:buco_nero_oggetto", b = "any", s = "pull", p = { r = 20, dmg = 18, destroy = true }, c = "viola" },
	{ id = "cold_storage", name = "Cold Storage", a = "id:frigorifero", b = "cat:Cibo,cat:Piatti del mondo", s = "heal", p = { r = 10, amt = 5, time = 6 }, c = "ghiaccio" },
	{ id = "sunny_growth", name = "Sunny Growth", a = "id:sole", b = "mat:plant", s = "bless", p = { heal = 80, power = 1.3, time = 10 }, c = "giallo" },

	-- ================================================= leggende
	{ id = "blessed", name = "Blessed!", a = "legend", b = "any", s = "bless", p = { heal = 100, power = 1.5, time = 12 }, c = "oro" },

	-- ================================================= elementi (valgono per migliaia di voci)
	{ id = "steam", name = "Steam Cloud", a = "fx:fire", b = "fx:water", s = "cloud", p = { r = 9, time = 5, dmg = 3, status = "blind" }, c = "bianco" },
	{ id = "shock_pool", name = "Shock Pool", a = "fx:shock", b = "fx:water", s = "burst", p = { r = 12, dmg = 18, status = "stun", stime = 0.6 }, c = "fulmine" },
	{ id = "conductor", name = "Conductor", a = "fx:shock", b = "metal", s = "chain", p = { r = 14, dmg = 12, jumps = 4 }, c = "fulmine" },
	{ id = "magnet_crush", name = "Magnet Crush", a = "id:calamita,k:force", b = "metal", s = "pull", p = { r = 16, dmg = 12 }, c = "rosso" },
	{ id = "deep_freeze", name = "Deep Freeze", a = "fx:ice", b = "fx:water", s = "zone", p = { r = 10, time = 5, status = "slow", power = 0.4, dmg = 0 }, c = "ghiaccio" },
	{ id = "meltdown", name = "Meltdown", a = "fx:fire", b = "fx:ice,mat:ice", s = "burst", p = { r = 10, dmg = 12, knock = 30, up = 30 }, c = "acqua" },
	{ id = "magma", name = "Magma", a = "fx:fire", b = "mat:stone,fx:earth", s = "zone", p = { r = 7, time = 5, status = "burn", power = 1, dmg = 4 }, c = "lava" },
	{ id = "chain_blast", name = "Chain Blast", a = "fx:fire", b = "k:bomb,fx:explode", s = "burst", p = { r = 15, dmg = 30, knock = 70 }, c = "fiamma" },
	{ id = "fire_tornado", name = "Fire Tornado", a = "fx:wind", b = "fx:fire", s = "pull", p = { r = 14, dmg = 14, status = "burn" }, c = "fuoco" },
	{ id = "hurricane", name = "Hurricane", a = "fx:wind", b = "fx:water", s = "launch", p = { r = 14, up = 90, dmg = 10 }, c = "celeste" },
	{ id = "mud_pit", name = "Mud Pit", a = "fx:earth", b = "fx:water", s = "zone", p = { r = 9, time = 6, status = "slow", power = 0.35, dmg = 0 }, c = "terra" },
	{ id = "toxic_swamp", name = "Toxic Swamp", a = "fx:poison", b = "fx:water", s = "zone", p = { r = 9, time = 5, status = "poison", power = 1, dmg = 3 }, c = "veleno" },
	{ id = "twilight", name = "Twilight Burst", a = "fx:holy", b = "fx:dark", s = "burst", p = { r = 14, dmg = 22, knock = 40 }, c = "lilla" },
	{ id = "growth_spurt", name = "Growth Spurt", a = "fx:water", b = "mat:plant", s = "bless", p = { heal = 60, power = 1.25, time = 10 }, c = "erba" },
	{ id = "thunderstorm", name = "Thunderstorm", a = "fx:shock", b = "fx:wind", s = "chain", p = { r = 16, dmg = 10, jumps = 5 }, c = "fulmine" },
	{ id = "wildfire", name = "Wildfire", a = "fx:fire", b = "flammable", s = "zone", p = { r = 8, time = 5, status = "burn", power = 1, dmg = 4 }, c = "fuoco" },
}
