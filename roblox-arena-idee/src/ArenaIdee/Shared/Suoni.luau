--[[
	SUONI: id della libreria pubblica di Roblox (Pro Sound Effects "(SFX)" e suoni classici di Roblox).
	Trovati con ricerche web (models/suoni-trovati.tsv), NON ancora ascoltati in Studio:
	se un id non va, quel suono semplicemente non si sente (nessun errore).
	Per cambiarne uno: metti un altro numero. { id, volume, intonazione, variazione casuale }
]]

return {
	-- interfaccia
	click = { 12221967, 0.5, 1.1, 0.05 },
	hover = { 9126084837, 0.25, 1, 0 },
	type = { 9126109935, 0.25, 1.4, 0.15 },
	create = { 9116410978, 0.55, 1.15, 0.05 }, -- woosh magico quando premi CREA
	nocost = { 9126109935, 0.5, 0.6, 0 },
	coin = { 1169755927, 0.6, 1, 0.05 },
	unlock = { 12222253, 0.7, 1, 0 },
	-- turni
	beep = { 9113083860, 0.5, 1.2, 0 },
	go = { 9120769331, 0.8, 1, 0 },
	finale = { 9113083860, 0.7, 0.8, 0 },
	victory = { 12222253, 0.8, 1, 0 },
	ko = { 9126073011, 0.8, 1, 0 }, -- hai fatto KO a qualcuno
	assist = { 9126072433, 0.5, 1.1, 0 },
	died = { 12221944, 0.8, 0.7, 0 },
	-- idee
	manifest = { 9116420445, 0.45, 1.2, 0.1 }, -- il cerchio runico si carica
	portal = { 9126232612, 0.7, 1, 0.1 },
	poof = { 9113263649, 0.5, 0.9, 0.15 },
	skydrop = { 9120705982, 0.9, 0.9, 0.1 },
	land = { 9114224800, 1, 1, 0.1 },
	orb = { 9116420445, 0.6, 1.6, 0.1 },
	spin = { 12222200, 0.6, 1.2, 0.1 },
	cube = { 9125594507, 0.6, 1, 0.1 },
	-- combattimento
	punch = { 9113964719, 0.6, 1, 0.12 },
	punchMiss = { 12222200, 0.35, 1.4, 0.1 },
	punchFinal = { 9113511616, 0.9, 0.85, 0.05 },
	swing = { 12222216, 0.55, 1, 0.12 },
	slash = { 9119752920, 0.6, 1.1, 0.1 },
	shoot = { 9113052249, 0.45, 1.2, 0.15 },
	laser = { 9116231442, 0.5, 1.1, 0.1 },
	hit = { 12222046, 0.45, 1, 0.15 },
	metal = { 9116673068, 0.5, 1, 0.15 },
	explosion = { 9114363548, 0.8, 1, 0.1 },
	bigExplosion = { 9114554766, 1, 1, 0.08 },
	fire = { 9114444008, 0.6, 1, 0.1 },
	ice = { 9119049084, 0.6, 1.2, 0.1 },
	zap = { 9114247505, 0.6, 1, 0.15 },
	thunder = { 9116273112, 0.8, 1, 0.1 },
	splash = { 9120584388, 0.6, 1, 0.1 },
	clank = { 9116673068, 0.6, 1, 0.15 },
	can = { 9125594507, 0.5, 1.3, 0.2 }, -- lattine del distributore
	dash = { 9120769331, 0.4, 1.6, 0.1 },
	shield = { 9116669896, 0.5, 1.2, 0.1 },
	heal = { 9126073011, 0.4, 1.4, 0.1 },
	quake = { 9114224800, 0.8, 0.9, 0.1 },
}
