--[[
	CONFIGURAZIONE di Arena delle Idee. Cambia i numeri qui: niente altro da toccare.
]]

local Config = {}

-- idee
Config.IdeaCooldown = 2.5 -- secondi tra un'idea e l'altra (per giocatore)
Config.MaxSlots = 5 -- oggetti tenuti insieme (tasti 1-5)
Config.ChatIdeas = true -- anche i messaggi in chat diventano idee
Config.ChatPrefix = "" -- es. "!" = solo i messaggi che iniziano con "!" diventano idee ("" = tutti)
Config.MaxIdeaLength = 60 -- caratteri letti di una frase

-- combattimento
Config.PlayerHealth = 200
Config.PvP = false -- true = i giocatori si possono colpire tra loro
Config.RespawnTime = 4
Config.KnockScale = 1 -- quanto forte scaraventano gli oggetti
Config.FriendlyFire = false

-- ultimate
Config.UltChargePerSecond = 0.6 -- punti al secondo (100 = pronta)
Config.UltChargePerDamage = 0.12 -- punti per ogni punto di danno fatto
Config.DefaultUlt = "supernova" -- id in Archivio/Ultimate.luau

-- limiti (per giocatore)
Config.MaxSummons = 8
Config.MaxBuilds = 6
Config.MaxTraps = 10
Config.MaxProjectiles = 50
Config.MaxObjectSize = 40 -- studs: niente oggetti piu' grandi di cosi'
Config.HeldMaxHeight = 9 -- un oggetto in mano non supera questa altezza (studs)

-- ondate di nemici
Config.Waves = true
Config.WaveFirstDelay = 8
Config.WaveBreak = 6 -- secondi tra un'ondata e l'altra
Config.WaveBaseCount = 4 -- nemici della prima ondata
Config.WaveGrowth = 2 -- nemici in piu' a ogni ondata
Config.WaveMaxAlive = 30
Config.BossEvery = 5 -- un boss ogni N ondate
Config.EnemyHealthGrowth = 0.12 -- +12% di vita a ogni ondata

-- arena
Config.BuildArena = true -- crea il pavimento e i bordi (spegnilo se usi una mappa tua)
Config.ArenaSize = 260
Config.ArenaCenter = Vector3.new(0, 0, 0)

-- mosse firma e statistiche
Config.Cinematics = true -- le stelle A mostrano una breve cinematica a chi le usa (max una ogni 15 s)
Config.CountIdeas = true -- conta le voci piu' create (DataStore "ArenaIdeeConteggi"); comando "/topidee"
Config.CountFlush = 60 -- ogni quanti secondi salvare i conteggi

-- grafica
Config.DamageNumbers = true
Config.ReducedFlashing = false

return Config
