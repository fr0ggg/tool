--[[
	MODIFICATORI: parole che cambiano un oggetto ("casa GIGANTE DI FUOCO").
	Si combinano tra loro: piu' modificatori nella stessa frase si sommano.
	Campi:
	  id     nome interno
	  n      nomi "italiano,sinonimi|english,synonyms"
	  a      come appare nel nome dell'oggetto ("di fuoco", "gigante")
	  size   moltiplica la grandezza        dmg   moltiplica il danno
	  cd     moltiplica la ricarica         speed moltiplica la velocita' (proiettili, alleati, veicoli)
	  time   moltiplica le durate           hp    moltiplica la vita (alleati, scudi, strutture)
	  count  aggiunge copie (proiettili, alleati, trappole)
	  fx     aggiunge effetti (vedi Tipi.Fx)
	  tint   colore che prende l'oggetto    mat   materiale (Neon, Ice, Glass, Gold...)
	  glow   l'oggetto fa luce              ghost l'oggetto diventa trasparente
	Solo dati.
]]

return {
	-- grandezza
	{ id = "gigante", n = "gigante,enorme,colossale,gigantesco,maxi,mega,grandissimo,grosso,grande,immenso|giant,huge,big,mega,colossal,enormous,large,massive", a = "gigante", size = 2.4, dmg = 1.6, cd = 1.5, speed = 0.8, hp = 1.8 },
	{ id = "titanico", n = "titanico,titanica,titano,mostruoso,smisurato|titanic,titan,gargantuan", a = "titanico", size = 3.6, dmg = 2.2, cd = 2.2, speed = 0.65, hp = 2.6 },
	{ id = "mini", n = "mini,piccolo,piccolissimo,minuscolo,micro,tascabile,nano|mini,small,tiny,little,micro,pocket", a = "mini", size = 0.45, dmg = 0.6, cd = 0.5, speed = 1.3, hp = 0.6, count = 1 },
	-- elementi
	{ id = "fuoco", n = "fuoco,infuocato,fiammeggiante,ardente,rovente,bollente,fiamme,fiamma|fire,flaming,burning,blazing,hot,flame", a = "di fuoco", fx = "fire", tint = "fuoco", mat = "Neon", glow = true },
	{ id = "lava", n = "lava,magma,vulcanico,fuso|lava,magma,molten,volcanic", a = "di lava", fx = "fire,earth", tint = "lava", mat = "Neon", glow = true, dmg = 1.15 },
	{ id = "ghiaccio", n = "ghiaccio,ghiacciato,gelato,congelato,gelido,glaciale,polare,freddo|ice,icy,frozen,cold,frost,frosty,glacial", a = "di ghiaccio", fx = "ice", tint = "ghiaccio", mat = "Ice" },
	{ id = "neve", n = "neve,nevoso,innevato|snow,snowy", a = "di neve", fx = "slow", tint = "neve", mat = "Snow" },
	{ id = "elettrico", n = "elettrico,fulmine,fulminante,elettrizzato,tuono,saetta,voltaggio|electric,lightning,thunder,shock,shocking,electrified,volt", a = "elettrico", fx = "shock", tint = "fulmine", mat = "Neon", glow = true },
	{ id = "acqua", n = "acqua,acquatico,bagnato,marino,oceano,liquido|water,aqua,wet,ocean,sea,liquid", a = "d'acqua", fx = "water", tint = "acqua", mat = "Glass" },
	{ id = "vento", n = "vento,ventoso,aria,tornado,uragano,tempesta|wind,windy,air,storm,hurricane", a = "del vento", fx = "wind", tint = "celeste", ghost = true },
	{ id = "terra", n = "terra,roccia,pietra,sasso,terremoto|earth,rock,stone,quake", a = "di pietra", fx = "earth", tint = "pietra", mat = "Slate", hp = 1.5, speed = 0.85 },
	{ id = "veleno", n = "velenoso,veleno,tossico,acido,avvelenato,radioattivo,nucleare|poison,poisonous,toxic,acid,venom,radioactive,nuclear", a = "velenoso", fx = "poison", tint = "veleno", mat = "Neon", glow = true },
	{ id = "luce", n = "luce,luminoso,sacro,santo,divino,celeste,angelico,splendente|light,holy,divine,shining,angelic,radiant,sacred", a = "sacro", fx = "holy", tint = "sacro", mat = "Neon", glow = true },
	{ id = "ombra", n = "ombra,oscuro,buio,tenebroso,maledetto,demoniaco,infernale,nero|shadow,dark,cursed,demonic,evil,void", a = "oscuro", fx = "dark", tint = "ombra", mat = "Neon", glow = true },
	{ id = "magico", n = "magico,incantato,mistico,arcano,stregato|magic,magical,enchanted,mystic,arcane", a = "magico", fx = "confuse", tint = "magia", mat = "Neon", glow = true, dmg = 1.1 },
	{ id = "cosmico", n = "cosmico,spaziale,stellare,galattico,astrale|cosmic,space,stellar,galactic,astral", a = "cosmico", fx = "gravity", tint = "cosmo", mat = "Neon", glow = true, dmg = 1.2 },
	{ id = "sangue", n = "sangue,vampiro,vampiresco|blood,vampire,vampiric", a = "vampiro", fx = "drain", tint = "sangue" },
	-- materiali
	{ id = "oro", n = "oro,dorato,d oro,doro|gold,golden", a = "d'oro", fx = "gold", tint = "oro", mat = "Foil", glow = true, dmg = 1.2 },
	{ id = "diamante", n = "diamante,cristallo,di cristallo,cristallino|diamond,crystal", a = "di diamante", tint = "celeste", mat = "Glass", dmg = 1.3, hp = 1.4 },
	{ id = "metallo", n = "metallo,ferro,acciaio,metallico,corazzato,blindato|metal,iron,steel,metallic,armored", a = "d'acciaio", tint = "acciaio", mat = "Metal", hp = 1.6, speed = 0.9 },
	{ id = "legno", n = "legno,di legno,ligneo|wood,wooden", a = "di legno", tint = "legno", mat = "Wood", dmg = 0.85, cd = 0.8 },
	{ id = "plastica", n = "plastica,giocattolo,finto|plastic,toy,fake", a = "giocattolo", tint = "plastica", mat = "SmoothPlastic", dmg = 0.5, cd = 0.6 },
	{ id = "gomma", n = "gomma,gommoso,elastico,rimbalzante,molla|rubber,bouncy,elastic,springy", a = "rimbalzante", fx = "bounce", tint = "gomma" },
	{ id = "slime", n = "slime,appiccicoso,colla,gelatinoso,viscido,melmoso|slime,sticky,slimy,gooey,glue", a = "appiccicoso", fx = "sticky", tint = "slime", mat = "Glass" },
	{ id = "caramella", n = "caramella,zucchero,dolce,zuccherato,candito|candy,sugar,sweet", a = "di caramella", fx = "slow", tint = "fragola", mat = "SmoothPlastic", dmg = 0.8 },
	{ id = "cioccolato", n = "cioccolato,cioccolata|chocolate,choco", a = "di cioccolato", tint = "cioccolato", mat = "SmoothPlastic" },
	{ id = "carta", n = "carta,cartone,origami|paper,cardboard,origami", a = "di carta", tint = "carta", mat = "Fabric", dmg = 0.4, cd = 0.4, speed = 1.2 },
	-- potenza e velocita'
	{ id = "esplosivo", n = "esplosivo,bomba,esplodente,dinamite,atomico|explosive,exploding,bomb,atomic", a = "esplosivo", fx = "explode", dmg = 1.25 },
	{ id = "veloce", n = "veloce,velocissimo,rapido,turbo,supersonico,razzo,lampo|fast,quick,rapid,turbo,speedy,supersonic,swift", a = "turbo", speed = 1.7, cd = 0.7, dmg = 0.9 },
	{ id = "lento", n = "lento,lentissimo,pigro|slow,lazy", a = "lento", speed = 0.5, dmg = 1.4 },
	{ id = "pesante", n = "pesante,pesantissimo,massiccio,tonnellata|heavy,ton,weighty", a = "pesante", dmg = 1.4, speed = 0.75, fx = "knock" },
	{ id = "leggero", n = "leggero,leggerissimo,piuma,volante,fluttuante|light weight,feather,flying,floating", a = "volante", speed = 1.3, dmg = 0.85, fx = "wind" },
	{ id = "super", n = "super,iper,ultra,potente,potentissimo,forte,fortissimo,leggendario,epico,definitivo|super,hyper,ultra,powerful,strong,legendary,epic,ultimate", a = "leggendario", dmg = 1.5, cd = 1.3, glow = true },
	{ id = "debole", n = "debole,rotto,vecchio,usato,scarso|weak,broken,old,used", a = "rotto", dmg = 0.6, cd = 0.6 },
	{ id = "affilato", n = "affilato,tagliente,appuntito,seghettato|sharp,razor,pointy,serrated", a = "affilato", dmg = 1.25, fx = "pierce" },
	{ id = "chiodato", n = "chiodato,spinoso,spine,spuntoni,punte|spiked,spiky,thorny,thorns", a = "chiodato", dmg = 1.2, fx = "pierce" },
	{ id = "robotico", n = "robot,robotico,meccanico,cibernetico,tecnologico,cyber,futuristico,laser|robot,robotic,mechanical,cyber,tech,futuristic,laser", a = "robotico", tint = "acciaio", mat = "DiamondPlate", glow = true, hp = 1.3 },
	{ id = "zombie", n = "zombie,non morto,putrido,marcio|zombie,undead,rotten", a = "zombie", fx = "poison", tint = "slime" },
	{ id = "fantasma", n = "fantasma,spettrale,invisibile,trasparente,spirito|ghost,ghostly,spectral,invisible,transparent,spirit", a = "fantasma", ghost = true, fx = "pierce", tint = "celeste" },
	{ id = "arcobaleno", n = "arcobaleno,colorato,multicolore|rainbow,colorful,colourful", a = "arcobaleno", tint = "arcobaleno", mat = "Neon", glow = true, fx = "confuse" },
	{ id = "amore", n = "amore,romantico,cuore,carino,tenero,kawaii|love,cute,heart,romantic", a = "dell'amore", fx = "love", tint = "rosa", mat = "Neon" },
	{ id = "sonoro", n = "rumoroso,sonoro,musicale,assordante|loud,sonic,musical,noisy", a = "assordante", fx = "sound", tint = "viola" },
	{ id = "gravita", n = "gravita,gravitazionale,magnetico,calamita|gravity,gravitational,magnetic,magnet", a = "magnetico", fx = "gravity", tint = "viola" },
	{ id = "curativo", n = "curativo,guaritore,medico,salutare|healing,healer,medic,healthy", a = "curativo", fx = "heal", tint = "verde_chiaro", mat = "Neon" },
	{ id = "stordente", n = "stordente,ipnotico,confuso,pazzo|stunning,hypnotic,crazy,dizzy", a = "ipnotico", fx = "stun,confuse", tint = "lilla" },
	{ id = "rimpicciolente", n = "rimpicciolente,restringente|shrinking,shrink", a = "rimpicciolente", fx = "shrink", tint = "verde_acqua" },
	{ id = "eterno", n = "eterno,infinito,immortale|eternal,infinite,immortal,endless", a = "eterno", time = 2.2, hp = 2, cd = 1.4 },
	{ id = "istantaneo", n = "istantaneo,immediato,flash|instant,instantly,flash", a = "lampo", time = 0.5, cd = 0.5, speed = 2 },
	{ id = "gelatina", n = "budino,gelatina,morbido,molle|jelly,soft,squishy,pudding", a = "di gelatina", fx = "bounce,slow", tint = "fragola", mat = "Glass", dmg = 0.7 },
	{ id = "puzzolente", n = "puzzolente,puzza,fetido,schifoso|stinky,smelly,gross", a = "puzzolente", fx = "poison,confuse", tint = "oliva" },
	{ id = "ninja", n = "ninja,silenzioso,furtivo|ninja,stealth,silent", a = "ninja", speed = 1.4, fx = "pierce", tint = "nero" },
	{ id = "pirata", n = "pirata,piratesco|pirate", a = "pirata", fx = "gold", tint = "legno_scuro" },
	{ id = "medievale", n = "medievale,antico,cavalleresco|medieval,ancient,knight", a = "medievale", tint = "ferro", mat = "Metal", hp = 1.3 },
	-- quantita'
	{ id = "doppio", n = "doppio,doppia,due,coppia,gemello|double,twin,two,pair,dual", a = "doppio", count = 1 },
	{ id = "triplo", n = "triplo,tripla,tre|triple,three,tri", a = "triplo", count = 2, dmg = 0.9 },
	{ id = "multi", n = "multiplo,tanti,tantissimi,molti,mille,cento,infiniti,sciame|multi,many,lots,hundred,thousand,swarm", a = "a raffica", count = 3, dmg = 0.75 },
}
