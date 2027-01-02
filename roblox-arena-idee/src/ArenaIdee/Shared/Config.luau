--[[
	CONFIGURAZIONE di Arena delle Idee (PvP). Cambia i numeri qui: niente altro da toccare.
]]

local Config = {}

-- turni
Config.LobbyTime = 15 -- secondi di intervallo in lobby tra un turno e l'altro
Config.CountdownTime = 3 -- 3-2-1 prima della partita
Config.RoundTime = 180 -- durata della partita (tutti contro tutti)
Config.FinaleTime = 30 -- ultimi secondi (FINAL RUSH): punti doppi, ricariche a meta'
Config.ResultsTime = 13 -- risultati: podio 8 s + KillCam 5 s
Config.FirstLobbyTime = 8 -- il primo intervallo dopo l'avvio del server (piu' corto)

-- punti
Config.PointsKO = 100
Config.PointsAssist = 40
Config.PointsObject = 25 -- distruggere un'idea di un nemico
Config.PointsFirstDiscovery = 50 -- prima volta in assoluto che usi una parola (Diario)
Config.NewWordBonus = 1.2 -- parola nuova nel turno: danni +20%
Config.RepeatDamageStep = 0.25 -- stessa parola di nuovo nel turno: -25% danni a ogni ripetizione
Config.RepeatDamageMin = 0.5
Config.AssistWindow = 8 -- secondi: chi ti ha colpito entro questo tempo prende l'assist
Config.FallCreditWindow = 6 -- caduta nel vuoto: il KO va all'ultimo che ti ha colpito entro questo tempo
Config.CoinsPerPlace = { 60, 40, 25 } -- monete per 1o, 2o, 3o posto
Config.CoinsPerRound = 10 -- monete a tutti quelli che hanno giocato il turno
Config.CoinsPerKO = 5
Config.CoinsPerDiscovery = 5 -- prima volta che usi una voce dell'archivio (Diario)

-- giocatore
Config.PlayerHealth = 150
Config.RespawnTime = 3
Config.SpawnProtection = 2 -- secondi di protezione dopo la rinascita (finisce prima se attacchi)
Config.PunchDamage = 8
Config.PunchCooldown = 0.45
Config.PunchReach = 6
Config.DashCooldown = 2.5
Config.DashSpeed = 90
Config.KnockScale = 1

-- idee
Config.InspirationMax = 100
Config.InspirationRegen = 10 -- punti al secondo
Config.CostByTier = { 20, 35, 55 } -- costo per livello della parola (1, 2, 3)
Config.CostPerMod = 10 -- in piu' per ogni modificatore
Config.CostQuantity = 1.5 -- moltiplicatore con "tre ...", "doppio ..."
Config.RepeatPenalty = 0.5 -- +50% a ogni ripetizione della stessa parola nello stesso turno
Config.MaxActive = 3 -- idee attive per giocatore (la quarta fa sparire la piu' vecchia)
Config.MaxActiveServer = 24
Config.IdeaLife = 20 -- secondi di vita di un'idea nel mondo (creature e oggetti)
Config.WeaponLife = 15 -- secondi di un'arma in mano
Config.ManifestTime = 0.5 -- il cerchio runico prima dell'entrata
Config.SpawnDistance = 9 -- quanto davanti al giocatore appare l'idea
Config.MaxIdeaLength = 60
Config.ChatIdeas = true -- anche i messaggi in chat diventano idee
Config.ChatPrefix = "" -- es. "!" = solo i messaggi che iniziano con "!"
Config.GoldenPenEvery = 40 -- ogni N secondi l'ultimo in classifica riceve la Penna d'oro (0 = mai)

-- mossa finale (Eclipse Blade)
Config.FinisherChargePerKO = 50 -- 100 = pronta (circa 2 KO)
Config.FinisherChargePerDamage = 0.15
Config.FinisherRange = 40
Config.FinisherHpThreshold = 0.35 -- il bersaglio deve avere meno di questa frazione di vita
Config.FinisherOncePerRound = true

-- bot (per giocare da soli o in pochi)
Config.Bots = true
Config.BotsFillTo = 4 -- combattenti totali (giocatori + bot)
Config.BotIdeaEvery = { 4, 7 } -- secondi tra un'idea e l'altra di un bot
Config.BotNames = { "Pixel", "Biscotto", "Turbo", "Nuvola", "Scintilla", "Gomitolo", "Razzo", "Muffin" }

-- limiti
Config.MaxSummons = 6
Config.MaxBuilds = 4
Config.MaxTraps = 6
Config.MaxProjectiles = 50
Config.MaxObjectSize = 40
Config.HeldMaxHeight = 7
Config.FriendlyFire = false
Config.PvP = true

-- mappa
Config.BuildArena = true -- crea arena e lobby (spegnilo solo se hai una mappa tua con ArenaSpawns)
Config.ArenaY = 40 -- altezza del pavimento dell'arena (sopra la Baseplate, cosi' niente sovrapposizioni)
Config.ArenaRadius = 95
Config.LobbyPos = Vector3.new(0, 260, 0)
Config.VoidY = 5 -- sotto questa altezza sei caduto nel vuoto
Config.HideBaseplate = true

-- vecchie impostazioni ancora lette da alcuni moduli
Config.UltChargePerSecond = 0
Config.UltChargePerDamage = 0
Config.DefaultUlt = "supernova"
Config.MaxSlots = 3
Config.IdeaCooldown = 0.6

-- mosse firma e statistiche
Config.Cinematics = true -- le stelle A mostrano una breve cinematica a chi le usa (max una ogni 15 s)
Config.CountIdeas = true -- conta le voci piu' create (DataStore "ArenaIdeeConteggi"); comando "/topidee"
Config.CountFlush = 60 -- ogni quanti secondi salvare i conteggi

-- grafica
Config.DamageNumbers = true
Config.ReducedFlashing = false
Config.Lighting = true -- cielo, nebbia e colori dell'arena

Config.Tutorial = true -- primo ingresso: tutorial col manichino (false = spento)

-- Team Arena: un turno ogni N e' a squadre (con almeno 4 combattenti). 0 = mai.
Config.TeamEvery = 3

-- eventi
Config.GodHour = { wday = 7, hour = 18, minutes = 60, pointsMul = 2 } -- sabato 18:00-19:00 UTC (wday: 1 = domenica)
-- codici: NOME = { coins, aura?, title?, expires = AAAAMMGG (UTC, ultimo giorno valido) }. Scrivili in MAIUSCOLO.
Config.Codes = {
	LAUNCH = { coins = 250, expires = 20270331 },
	FIREFROG = { coins = 100, aura = "fire", expires = 20270630 },
	THANKYOU = { coins = 150, title = "Supporter", expires = 20271231 },
}

-- NEGOZIO ROBUX: gli id restano vuoti (0) finche' il proprietario non crea i prodotti sul sito.
-- Con id 0 il bottone mostra "Coming soon" e non si compra niente. Niente di pagato cambia danni, vita o ricariche.
-- Server privati (100 Robux) si attivano nelle impostazioni del gioco, non qui.
Config.Products = {
	passes = {
		{ key = "vip", name = "VIP", price = 299, id = 0, desc = "Gold name tag, VIP title and gold aura" },
		{ key = "coins2x", name = "2x Coins", price = 199, id = 0, desc = "Earn double coins forever" },
		{ key = "favs", name = "+3 Favourite Slots", price = 149, id = 0, desc = "Keep 3 more favourite ideas" },
		{ key = "effects", name = "Effects Pack", price = 249, id = 0, desc = "4 extra auras: ice, storm, galaxy, hearts" },
		{ key = "ideapass", name = "Idea Pass", price = 399, id = 0, desc = "Exclusive auras at levels 5, 10, 15, 20, 25" },
	},
	products = {
		{ key = "coins500", name = "500 Coins", price = 49, id = 0, coins = 500 },
		{ key = "coins1200", name = "1200 Coins", price = 99, id = 0, coins = 1200 },
		{ key = "coins3000", name = "3000 Coins", price = 199, id = 0, coins = 3000 },
		{ key = "aura_neon", name = "Neon Aura", price = 49, id = 0, aura = "neon" },
		{ key = "aura_lava", name = "Lava Aura", price = 79, id = 0, aura = "lava" },
		{ key = "aura_prism", name = "Prism Aura", price = 99, id = 0, aura = "prism" },
	},
}

return Config
