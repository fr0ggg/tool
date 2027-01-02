--[[
	ECLIPSE BLADE - Configurazione
	Tutto quello che ti puo' servire cambiare sta qui dentro.
	Non serve toccare gli altri script.
]]

local Config = {}

---------------------------------------------------------------------
-- INPUT
---------------------------------------------------------------------
Config.Key = Enum.KeyCode.E -- tasto da PC: usa la mossa scelta
Config.GamepadKey = Enum.KeyCode.ButtonY -- tasto da controller
Config.PrevKey = Enum.KeyCode.Q -- mossa precedente
Config.NextKey = Enum.KeyCode.R -- mossa successiva
Config.GamepadPrevKey = Enum.KeyCode.DPadLeft
Config.GamepadNextKey = Enum.KeyCode.DPadRight
Config.ShowMoveBar = true -- barra in basso con il nome della mossa e le frecce (serve su telefono)

---------------------------------------------------------------------
-- MOSSE
-- Quali mosse si possono usare e in che ordine. Togli una riga per disattivarla.
-- La prima e' quella scelta all'inizio.
---------------------------------------------------------------------
Config.Moves = {
	"Eclipse", -- Lama dell'Eclissi (viola, fulmine + eclissi)
	"Fenice", -- Fenice Cremisi (spadone di fuoco)
	"ZeroAssoluto", -- Zero Assoluto (ghiaccio)
	"Tuono", -- Giudizio del Tuono (scatti fulminei)
	"Ombra", -- Mietitore d'Ombre (cloni d'ombra)
	"Stellare", -- Lama Stellare (costellazioni e meteore)
	"Petali", -- Danza dei Petali (ciliegio)
	"Drago", -- Drago Ascendente (drago di giada)
	"MilleLame", -- Mille Lame (spade evocate)
	"Vuoto", -- Fenditura del Vuoto (squarci e buco nero)
	"Tempesta", -- Gemelle Tempesta (due lame, vento)
}

---------------------------------------------------------------------
-- GAMEPLAY
---------------------------------------------------------------------
Config.Range = 70 -- distanza massima dal bersaglio (studs)
Config.Cooldown = 15 -- secondi tra un uso e l'altro
Config.TotalDamage = 100 -- danno totale di una mossa (100 = uccide un Humanoid normale)
Config.DamageByMove = {} -- danno diverso per una mossa sola, es. { Eclipse = 60 }
Config.CanTargetPlayers = true -- false = colpisce solo gli NPC
Config.ProtectDuringCutscene = true -- ForceField invisibile su entrambi mentre dura la scena
Config.SpawnTestDummy = true -- crea un manichino di prova vicino allo spawn (mettilo false nel gioco vero)

---------------------------------------------------------------------
-- REGIA
---------------------------------------------------------------------
Config.CinematicCamera = true -- camera cinematografica per chi attacca e per chi subisce
Config.ImpactFrames = true -- impact frames bianco/nero
Config.ReducedFlashing = false -- true = niente lampi bianco/nero a tutto schermo (fotosensibilita')
Config.Kanji = true -- kanji a schermo nell'ultimo impact frame
Config.Letterbox = true -- bande nere cinema durante la scena
Config.Sounds = true

---------------------------------------------------------------------
-- COLORI
-- Questi sono i colori della Lama dell'Eclissi e quelli di riserva.
-- Ogni altra mossa ha la sua tavolozza in cima al suo file (Shared/Moves/...).
---------------------------------------------------------------------
Config.Palette = {
	Core = Color3.fromRGB(255, 255, 255), -- cuore dei fendenti
	Edge = Color3.fromRGB(150, 90, 255), -- viola energia
	Hot = Color3.fromRGB(255, 70, 150), -- magenta degli accenti
	Dark = Color3.fromRGB(18, 8, 38), -- ombra / eclissi
	Gold = Color3.fromRGB(255, 205, 110), -- guardia della spada
	Steel = Color3.fromRGB(42, 40, 58), -- lama
}

---------------------------------------------------------------------
-- TEXTURE
-- Di base uso texture che esistono gia' dentro Roblox (zero upload).
-- Se carichi le tue immagini, metti qui "rbxassetid://NUMERO".
---------------------------------------------------------------------
Config.Textures = {
	Spark = "rbxasset://textures/particles/sparkles_main.dds",
	Smoke = "rbxasset://textures/particles/smoke_main.dds",
	Fire = "rbxasset://textures/particles/fire_main.dds",
	Shockwave = "rbxasset://textures/particles/explosion01_shockwave_main.dds",
	Flash = "rbxasset://textures/particles/explosion01_core_main.dds",
	Implosion = "rbxasset://textures/particles/explosion01_implosion_main.dds",
	Slash = "", -- texture opzionale che scorre dentro ai fendenti (Beam)
	Trail = "", -- texture opzionale della scia della spada
}

---------------------------------------------------------------------
-- SUONI (anche questi sono quelli integrati di Roblox: cambiali con i tuoi)
---------------------------------------------------------------------
Config.SoundIds = {
	Unsheath = "rbxasset://sounds/unsheath.wav",
	Slash = "rbxasset://sounds/swordslash.wav",
	Lunge = "rbxasset://sounds/swordlunge.wav",
	Boom = "rbxasset://sounds/collide.wav",
	Thunder = "rbxasset://sounds/Rocket shot.wav",
}

return Config
