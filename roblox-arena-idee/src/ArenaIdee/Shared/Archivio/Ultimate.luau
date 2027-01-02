--[[
	ULTIMATE: l'abilita' speciale che si carica combattendo.
	Si cambia scrivendo "ulti" (o "ultimate") davanti a una parola: "ulti tsunami", "ulti casa".
	Tre modi:
	  1) un'ultimate dell'elenco qui sotto ("ulti terremoto")
	  2) uno SCHEMA + un oggetto qualsiasi dell'archivio ("pioggia di case", "esercito di pinguini",
	     "tornado di squali", "re dei gatti"): gli schemi si riconoscono anche senza scrivere "ulti"
	  3) "ulti" + un oggetto qualsiasi: il motore sceglie da solo la versione colossale di quell'oggetto
	Campi: id, n (nomi), u (che cosa fa, vedi Ultimate.Types), c (colori), fx (effetti), desc,
	       item (id di una voce dell'archivio da usare, es. "ape") oppure m (modello "ricetta:variante").
]]

local U = {}

-- cosa sa fare il motore
U.Types = {
	rain = "fa piovere l'oggetto dal cielo sui nemici",
	army = "evoca un esercito dell'oggetto",
	tornado = "un tornado che risucchia i nemici e fa girare l'oggetto",
	ring = "un anello di copie giganti dell'oggetto attorno a te che si chiude sui nemici",
	titan = "una versione colossale dell'oggetto combatte per te",
	fall = "una versione colossale dell'oggetto cade dal cielo",
	giantweapon = "l'arma diventa colossale e fa un fendente che spacca l'arena",
	meteor = "pioggia di meteore",
	wave = "un'onda gigante attraversa l'arena",
	quake = "terremoto: il terreno si spacca e lancia in aria i nemici",
	blackhole = "un buco nero risucchia tutto",
	nuke = "esplosione enorme dopo un conto alla rovescia",
	volcano = "un vulcano esce dal terreno e sputa lava",
	storm = "tempesta di fulmini",
	freeze = "congela tutti i nemici",
	laser = "un raggio dal cielo segue i nemici",
	clones = "copie di te che combattono",
	zone = "cupola che cura te e ferisce i nemici",
	timestop = "il tempo si ferma per tutti tranne te",
	nova = "esplosione di luce attorno a te",
	ascend = "diventi gigante e fortissimo per un po'",
}

-- SCHEMI: parola chiave + oggetto
U.Templates = {
	{ id = "pioggia", n = "pioggia,diluvio,grandinata,cascata,valanga,raffica|rain,shower,hail,avalanche,barrage", u = "rain" },
	{ id = "esercito", n = "esercito,armata,orda,legione,branco,stormo,sciame,mandria,squadra,banda,folla,invasione|army,horde,legion,pack,flock,herd,squad,gang,crowd,invasion", u = "army" },
	{ id = "tornado", n = "tornado,uragano,ciclone,vortice,turbine,tifone|tornado,hurricane,cyclone,vortex,whirlwind,typhoon", u = "tornado" },
	{ id = "anello", n = "anello,cerchio,muraglia,barriera,recinto,fortezza|ring,circle,barrier,fortress,fence", u = "ring" },
	{ id = "re", n = "re,regina,dio,dea,imperatore,signore,boss,divinita,padrone|king,queen,god,goddess,emperor,lord,boss,master", u = "titan" },
	{ id = "meteora", n = "meteora,meteorite,cometa,caduta|meteor,meteorite,comet,drop", u = "fall" },
}

U.List = {
	{ id = "meteore", n = "meteora,meteore,meteorite,pioggia di meteore,asteroidi|meteor,meteors,meteor shower,asteroids", u = "meteor", m = "boulder:asteroid", c = "lava,pietra_scura", fx = "fire,explode" },
	{ id = "tsunami", n = "tsunami,maremoto,onda gigante,ondata,diluvio universale|tsunami,tidal wave,giant wave,flood", u = "wave", m = "terrain:wave", c = "acqua,bianco", fx = "water,knock" },
	{ id = "terremoto", n = "terremoto,sisma,scossa,frana,spaccatura|earthquake,quake,tremor,landslide", u = "quake", c = "terra,pietra", fx = "earth,stun" },
	{ id = "buco_nero", n = "buco nero,singolarita,abisso,vuoto|black hole,singularity,abyss,void", u = "blackhole", c = "nero,viola", fx = "gravity,dark" },
	{ id = "atomica", n = "bomba atomica,atomica,nucleare,bomba nucleare,testata|nuke,atomic bomb,nuclear bomb,a bomb", u = "nuke", c = "fuoco,giallo", fx = "explode,fire" },
	{ id = "uragano", n = "tornado,uragano,ciclone,tromba d aria|tornado,hurricane,cyclone,twister", u = "tornado", m = "terrain:tornado", c = "grigio_chiaro,bianco", fx = "wind" },
	{ id = "vulcano", n = "vulcano,eruzione,magma|volcano,eruption", u = "volcano", m = "boulder:volcano", c = "pietra_scura,lava", fx = "fire,earth" },
	{ id = "temporale", n = "temporale,tempesta di fulmini,fulmini,tempesta,tuoni|thunderstorm,lightning storm,storm,thunder", u = "storm", c = "fulmine,blu_scuro", fx = "shock" },
	{ id = "glaciazione", n = "era glaciale,glaciazione,bufera,tormenta,inverno eterno,congelamento|ice age,blizzard,eternal winter,freeze", u = "freeze", c = "ghiaccio,bianco", fx = "ice" },
	{ id = "laser_orbitale", n = "laser orbitale,raggio della morte,raggio dal cielo,satellite laser|orbital laser,death ray,sky laser,space laser", u = "laser", c = "laser,bianco", fx = "fire" },
	{ id = "cloni", n = "cloni,clonazione,copie,moltiplicazione,esercito di me|clones,clone army,copies,multiply", u = "clones", c = "azzurro,bianco" },
	{ id = "santuario", n = "santuario,cupola,zona sacra,barriera sacra,paradiso|sanctuary,dome,holy zone,heaven", u = "zone", c = "sacro,oro", fx = "holy,heal" },
	{ id = "tempo", n = "stop del tempo,tempo fermo,ferma il tempo,orologio del tempo,zawarudo|time stop,stop time,freeze time,za warudo", u = "timestop", c = "grigio,oro" },
	{ id = "supernova", n = "supernova,esplosione stellare,big bang,nova|supernova,big bang,nova,star explosion", u = "nova", c = "luce,arancione", fx = "fire,holy" },
	{ id = "ascensione", n = "ascensione,forma finale,trasformazione finale,super sayan,risveglio,forma divina|ascension,final form,awakening,god mode,super saiyan", u = "ascend", c = "oro,luce", fx = "holy" },
	{ id = "apocalisse", n = "apocalisse,fine del mondo,armageddon,caos|apocalypse,end of the world,armageddon,chaos", u = "meteor", m = "boulder:asteroid", c = "sangue,nero", fx = "fire,dark,explode" },
	{ id = "valanga", n = "valanga,slavina,frana di neve|avalanche,snow slide", u = "wave", m = "terrain:wave", c = "neve,ghiaccio", fx = "ice,knock" },
	{ id = "sciame_api", n = "sciame,nuvola di api,piaga,cavallette|swarm,plague,locusts", u = "army", item = "ape", c = "giallo,nero", fx = "poison" },
	{ id = "drago_finale", n = "drago supremo,drago divino,re dei draghi|dragon god,supreme dragon,dragon king", u = "titan", item = "drago", c = "rosso,oro", fx = "fire" },
	{ id = "pugno_divino", n = "pugno divino,pugno gigante,mano di dio,schiaffo divino|divine fist,giant fist,hand of god,god slap", u = "fall", m = "glove:hand", c = "pelle,oro", fx = "knock,earth" },
}

return U
