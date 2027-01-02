--[[
	Colori con un nome, da usare nel campo c delle voci dell'archivio: c = "rosso,oro".
	Si puo' anche scrivere un colore esadecimale: c = "#ff8800".
	Solo dati (r, g, b da 0 a 255).
]]

return {
	-- base
	bianco = { 245, 245, 245 }, nero = { 20, 20, 24 }, grigio = { 128, 128, 132 }, grigio_chiaro = { 190, 190, 195 },
	grigio_scuro = { 70, 70, 76 }, rosso = { 220, 40, 40 }, rosso_scuro = { 130, 20, 25 }, rosa = { 255, 140, 190 },
	rosa_chiaro = { 255, 200, 220 }, fucsia = { 240, 50, 160 }, arancione = { 255, 140, 30 }, giallo = { 255, 220, 40 },
	giallo_chiaro = { 255, 240, 150 }, verde = { 60, 180, 70 }, verde_scuro = { 30, 100, 45 }, verde_chiaro = { 150, 230, 120 },
	lime = { 170, 240, 40 }, verde_acqua = { 40, 200, 170 }, azzurro = { 100, 190, 255 }, celeste = { 170, 220, 255 },
	blu = { 40, 80, 220 }, blu_scuro = { 20, 35, 110 }, blu_notte = { 15, 20, 55 }, viola = { 140, 60, 210 },
	lilla = { 200, 160, 240 }, indaco = { 75, 0, 130 }, marrone = { 120, 75, 40 }, marrone_scuro = { 70, 42, 22 },
	beige = { 225, 205, 165 }, crema = { 255, 245, 215 }, turchese = { 30, 210, 200 }, ciano = { 0, 230, 255 },
	magenta = { 255, 0, 200 }, corallo = { 255, 120, 100 }, salmone = { 250, 150, 120 }, pesca = { 255, 190, 150 },
	senape = { 210, 170, 40 }, oliva = { 120, 130, 50 }, bordeaux = { 110, 15, 40 }, ocra = { 200, 140, 50 },
	-- materiali e cose
	oro = { 255, 200, 60 }, argento = { 200, 205, 215 }, bronzo = { 190, 120, 60 }, rame = { 200, 110, 70 },
	ferro = { 105, 108, 115 }, acciaio = { 160, 165, 175 }, ruggine = { 150, 70, 35 }, legno = { 150, 100, 55 },
	legno_chiaro = { 205, 160, 105 }, legno_scuro = { 90, 55, 30 }, pietra = { 140, 140, 135 }, pietra_scura = { 85, 85, 85 },
	mattone = { 170, 70, 50 }, cemento = { 175, 175, 170 }, sabbia = { 230, 210, 150 }, terra = { 115, 80, 50 },
	erba = { 80, 160, 60 }, foglia = { 60, 140, 50 }, corteccia = { 100, 70, 45 }, neve = { 250, 252, 255 },
	ghiaccio = { 180, 230, 255 }, acqua = { 60, 140, 230 }, lava = { 255, 90, 20 }, fuoco = { 255, 120, 20 },
	fiamma = { 255, 180, 40 }, fumo = { 90, 90, 95 }, vetro = { 200, 230, 240 }, plastica = { 230, 230, 230 },
	gomma = { 35, 35, 38 }, carta = { 245, 240, 225 }, cartone = { 190, 150, 100 }, stoffa = { 170, 60, 60 },
	pelle = { 255, 205, 160 }, pelle_scura = { 150, 100, 70 }, cuoio = { 140, 85, 45 }, osso = { 235, 225, 200 },
	carne = { 190, 80, 70 }, sangue = { 150, 0, 10 }, slime = { 120, 230, 60 }, veleno = { 140, 230, 30 },
	cioccolato = { 95, 55, 30 }, caramello = { 210, 140, 60 }, crema_gelato = { 255, 235, 200 }, fragola = { 240, 80, 110 },
	menta = { 150, 240, 200 }, pane = { 220, 165, 90 }, formaggio = { 255, 210, 70 }, pomodoro = { 230, 50, 35 },
	-- energia ed effetti
	neon_rosso = { 255, 40, 70 }, neon_verde = { 60, 255, 120 }, neon_blu = { 60, 140, 255 }, neon_rosa = { 255, 80, 220 },
	neon_giallo = { 255, 250, 80 }, neon_viola = { 180, 80, 255 }, laser = { 255, 30, 30 }, plasma = { 120, 220, 255 },
	fulmine = { 210, 240, 255 }, magia = { 170, 110, 255 }, ombra = { 30, 15, 45 }, luce = { 255, 250, 210 },
	arcobaleno = { 255, 120, 200 }, cosmo = { 40, 20, 90 }, radioattivo = { 160, 255, 40 }, sacro = { 255, 240, 170 },
	-- animali
	pelo_marrone = { 140, 95, 55 }, pelo_chiaro = { 220, 190, 140 }, pelo_grigio = { 150, 150, 150 }, pelo_nero = { 40, 35, 35 },
	pelo_arancio = { 230, 130, 50 }, piume = { 240, 240, 235 }, squame = { 70, 140, 70 }, conchiglia = { 240, 200, 180 },
}
