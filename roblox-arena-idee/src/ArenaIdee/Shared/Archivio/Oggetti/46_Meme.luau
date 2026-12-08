-- Archivio: Meme e leggende del web (creepypasta, meme virali, archetipi da gioco online).
-- Nomi e aspetti generici e originali: la parola famosa e' solo un sinonimo per riconoscerla.
return {
	cat = "Meme e leggende del web",
	voci = {
		-- ================================================= creepypasta e criptidi
		{ id = "inseguitore_senza_volto", n = "inseguitore senza volto,uomo senza volto,uomo alto,slenderman,slender man,slender|faceless stalker,faceless man,tall man,slenderman,slender", k = "summon", m = "biped:ninja_shadow", c = "nero,bianco", s = 1.6, d = 18, cd = 22, fx = "dark", x = { atk = "grab", hp = 260, speed = 14, life = 20 }, desc = "Compare dietro di te. Non guardarlo." },
		{ id = "gigante_megafono", n = "gigante megafono,testa sirena,siren head,sirenhead|loudspeaker giant,siren head,sirenhead", k = "summon", m = "biped:giant", c = "ruggine,grigio_scuro", s = 1.8, d = 24, cd = 28, fx = "sound,stun", x = { atk = "charge", hp = 380, speed = 12, life = 18 }, desc = "Un urlo da sirena che stordisce tutto intorno" },
		{ id = "uomo_falena", n = "uomo falena,mothman|moth creature,mothman,moth man", k = "summon", m = "bug:moth", c = "grigio_scuro,neon_rosso", s = 1.6, d = 14, cd = 20, fx = "confuse", x = { atk = "fly", hp = 180, speed = 24, life = 20 }, desc = "Occhi rossi nel buio e ali che oscurano la vista" },
		{ id = "minatore_occhi_vuoti", n = "minatore dagli occhi vuoti,minatore fantasma,herobrine|hollow eyed miner,ghost miner,herobrine", k = "summon", m = "biped:human", c = "azzurro,bianco", d = 16, cd = 20, fx = "dark", x = { atk = "leap", hp = 220, speed = 20, life = 20 }, desc = "Una vecchia leggenda di server: occhi bianchi, nessuna parola" },
		{ id = "stanze_gialle", n = "stanze gialle,stanze infinite,backrooms,back rooms|yellow rooms,endless rooms,backrooms,back rooms", k = "build", m = "structure:wall", c = "giallo_chiaro,beige", d = 6, cd = 18, fx = "slow", x = { mode = "wall", hp = 500 }, desc = "Muri gialli che ronzano: chi ci finisce dentro si perde" },
		-- ================================================= meme virali
		{ id = "water_ballerino", n = "water ballerino,gabinetto che canta,testa nel water,skibidi,skibidi toilet|dancing toilet,singing toilet,skibidi,skibidi toilet", k = "summon", m = "toilet:toilet", c = "bianco,pelle", d = 12, cd = 16, fx = "knock", x = { atk = "charge", hp = 160, speed = 22, life = 18 }, desc = "Canta, balla e ti carica addosso" },
		{ id = "blob_brainrot", n = "blob brainrot,cervello fritto,brainrot,brain rot|brainrot blob,fried brain,brainrot,brain rot", k = "aura", m = "blob:goo", c = "rosa_chiaro,lime", d = 8, cd = 14, fx = "slow", x = { radius = 12, time = 6 }, desc = "Una nube di nonsense che rallenta il cervello di tutti" },
		{ id = "totem_tambureggiante", n = "totem tambureggiante,tronco che bussa,tung tung,tung tung tung sahur,sahur|thumping totem,knocking log,tung tung,tung tung tung sahur,sahur", k = "melee", m = "structure:totem", c = "legno_chiaro,marrone", s = 1.4, d = 28, cd = 1.1, fx = "stun", x = { reach = 5, arc = 90 }, desc = "Tung. Tung. Tung. E poi la mazzata." },
		{ id = "sguardo_sigma", n = "sguardo sigma,lupo solitario,sigma,sigma male|sigma stare,lone wolf,sigma,sigma grindset", k = "buff", m = "orb:face_laugh", c = "grigio_scuro,oro", cd = 18, x = { stat = "power", amt = 1.4, time = 8 }, desc = "Silenzio, mascella serrata, colpi piu' forti" },
		{ id = "sei_sette", n = "sei sette,6 7,67,six seven|six seven,6 7,67", k = "throw", m = "orb:face_laugh", c = "neon_giallo,neon_rosso", d = 13, cd = 0.8, x = { speed = 70, bounce = 2 }, desc = "Due numeri lanciati a mano aperta, su e giu'" },
		{ id = "mascella_scolpita", n = "mascella scolpita,mewing|chiseled jaw,mewing", k = "shield", m = "orb:face_laugh", c = "pelle,bianco", cd = 16, x = { hp = 120, time = 6 }, desc = "Lingua sul palato: la mascella diventa uno scudo" },
		{ id = "aura_assurda", n = "aura assurda,citta' strana,ohio,only in ohio|weird town aura,weird town,ohio,only in ohio", k = "force", m = "terrain:tornado", c = "lilla,lime", d = 9, cd = 16, x = { mode = "vortex" }, desc = "Succede solo li': la realta' si piega e gira" },
		{ id = "tassa_del_panino", n = "tassa del panino,fanum tax,tassa sul cibo|snack tax,fanum tax,food tax", k = "melee", m = "food_round:apple", c = "rosso,foglia", d = 14, cd = 0.9, fx = "drain", x = { reach = 4, arc = 80 }, desc = "Ti ruba un morso. E un po' di vita." },
		-- ================================================= archetipi da gioco online
		{ id = "obby_rossa", n = "torre obby,obby|obby tower,obby,lava obby", k = "trap", m = "trap_obj:caltrops", c = "neon_rosso,neon_giallo", d = 12, cd = 8, fx = "pierce", x = { mode = "spikes", count = 5, life = 20 }, desc = "Blocchi rossi: toccali e ricominci da capo" },
	},
}
