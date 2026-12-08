--[[
	IMPACT FRAMES - disegnati a mano, un frame alla volta.

	Ogni sequenza e' una lista di frame. Ogni frame dura "n" tick (1 tick = 1/60 s)
	e descrive ESATTAMENTE cosa si vede in quell'istante:

	  bg     = come diventa il mondo:  "white" | "black" | "tone" (bianco/nero contrastato) | "none"
	  fig    = colore pieno del bersaglio (silhouette):  "white" | "black" | nome colore | nil
	  figA   = silhouette dell'attaccante (se manca usa fig)
	  out    = colore del contorno delle silhouette
	  flash  = { colore, opacita' }  velo colorato a tutto schermo
	  rays   = { n, seed, r0, r1, w, col }  raggi/spine che esplodono dal punto d'impatto
	  streaks= { {x, y, angolo, lunghezza, spessore, colore}, ... }  tagli a schermo
	  blobs  = { {x, y, raggio, colore}, ... }  macchie / scintille tonde
	  glyph  = { testo, x, y, grandezza, rotazione, colore }
	  cam    = { dx, dy, zoom, roll }  scossone di camera di QUEL frame

	Coordinate: l'origine e' il punto d'impatto a schermo (focus), l'unita' e' l'altezza
	dello schermo (0.5 = meta' schermo). y positivo = verso il basso. Angoli in gradi,
	positivi = la linea sale verso destra.

	Colori: "white", "black", oppure una chiave di Config.Palette in minuscolo
	("core", "edge", "hot", "dark", "gold").
]]

local Seq = {}

---------------------------------------------------------------------
-- 1) Primo colpo: lo scatto che attraversa il bersaglio
---------------------------------------------------------------------
Seq.dash = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 26, seed = 11, r0 = 0.17, r1 = 1.7, w = 0.030, col = "black" },
		streaks = { { 0, 0, -7, 2.8, 0.055, "black" } },
		cam = { dx = 0, dy = 0, zoom = 1.14, roll = -2 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rays = { n = 14, seed = 12, r0 = 0.34, r1 = 1.7, w = 0.020, col = "white" },
		streaks = { { 0.02, 0, -7, 3.2, 0.10, "white" }, { 0, -0.01, -7, 3.4, 0.02, "edge" } },
		cam = { dx = 0.5, dy = 0.1, zoom = 1.2, roll = -4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		streaks = { { -0.03, 0, -7, 3.4, 0.035, "hot" } },
		blobs = { { 0.02, 0, 0.07, "white" }, { 0.3, -0.04, 0.02, "white" }, { -0.26, 0.05, 0.015, "white" } },
		cam = { dx = -0.45, dy = -0.1, zoom = 1.2, roll = 3 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 40, seed = 13, r0 = 0.30, r1 = 1.7, w = 0.014, col = "black" },
		streaks = { { 0.05, 0.01, -7, 2.4, 0.02, "black" } },
		cam = { dx = 0.25, dy = 0.05, zoom = 1.1, roll = -1 },
	},
	{
		n = 2, bg = "tone", flash = { "edge", 0.28 },
		rays = { n = 18, seed = 14, r0 = 0.55, r1 = 1.7, w = 0.012, col = "white" },
		cam = { dx = -0.12, dy = 0, zoom = 1.05, roll = 0 },
	},
	{ n = 1, bg = "tone", flash = { "white", 0.12 } },
}

---------------------------------------------------------------------
-- 2) e 3) Colpi della combo
---------------------------------------------------------------------
Seq.light1 = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		rays = { n = 10, seed = 21, r0 = 0.30, r1 = 1.6, w = 0.018, col = "white" },
		streaks = { { 0, 0, 52, 2.6, 0.07, "white" } },
		cam = { dx = 0.3, dy = 0.3, zoom = 1.1, roll = 5 },
	},
	{
		n = 1, bg = "white", fig = "black",
		rays = { n = 30, seed = 22, r0 = 0.24, r1 = 1.6, w = 0.016, col = "black" },
		streaks = { { 0.02, -0.02, 52, 3.0, 0.03, "black" } },
		cam = { dx = -0.2, dy = -0.2, zoom = 1.12, roll = -3 },
	},
	{
		n = 2, bg = "tone", flash = { "hot", 0.22 },
		streaks = { { 0.03, -0.03, 52, 3.2, 0.012, "white" } },
		cam = { dx = 0.1, dy = 0.1, zoom = 1.04, roll = 1 },
	},
}

Seq.light2 = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 16, seed = 23, r0 = 0.22, r1 = 1.6, w = 0.026, col = "black" },
		streaks = { { 0, 0, -58, 2.8, 0.06, "black" } },
		cam = { dx = -0.3, dy = 0.35, zoom = 1.12, roll = -5 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = { { -0.02, 0.02, -58, 3.2, 0.09, "white" }, { -0.02, 0.02, -58, 3.4, 0.02, "edge" } },
		blobs = { { 0, 0, 0.05, "white" } },
		cam = { dx = 0.25, dy = -0.25, zoom = 1.16, roll = 4 },
	},
	{
		n = 1, bg = "white", fig = "black",
		rays = { n = 34, seed = 24, r0 = 0.30, r1 = 1.6, w = 0.012, col = "black" },
		cam = { dx = -0.1, dy = 0.1, zoom = 1.08, roll = -1 },
	},
	{
		n = 2, bg = "tone", flash = { "edge", 0.2 },
		streaks = { { -0.03, 0.03, -58, 3.2, 0.012, "white" } },
		cam = { dx = 0.05, dy = 0, zoom = 1.03, roll = 0 },
	},
}

---------------------------------------------------------------------
-- 4) Montante che lancia in aria
---------------------------------------------------------------------
Seq.launch = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 22, seed = 31, r0 = 0.20, r1 = 1.8, w = 0.034, col = "black" },
		streaks = { { 0, 0.1, 88, 3.2, 0.08, "black" } },
		cam = { dx = 0, dy = -0.4, zoom = 1.18, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, 0, 88, 3.4, 0.14, "white" }, { 0.04, 0, 88, 3.4, 0.03, "edge" } },
		cam = { dx = 0.2, dy = 0.6, zoom = 1.25, roll = 6 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rays = { n = 16, seed = 32, r0 = 0.40, r1 = 1.8, w = 0.020, col = "edge" },
		blobs = { { 0, -0.1, 0.09, "white" } },
		cam = { dx = -0.3, dy = 0.9, zoom = 1.2, roll = -5 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 44, seed = 33, r0 = 0.32, r1 = 1.8, w = 0.012, col = "black" },
		streaks = { { 0, -0.2, 88, 2.6, 0.02, "black" } },
		cam = { dx = 0.1, dy = 0.5, zoom = 1.1, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "edge", 0.3 }, cam = { dx = 0, dy = 0.2, zoom = 1.04, roll = 0 } },
}

---------------------------------------------------------------------
-- 5) Raffica in aria: sei tagli, due/tre frame l'uno, tutti diversi
---------------------------------------------------------------------
Seq.f1 = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", streaks = { { 0, 0, 25, 3.2, 0.05, "black" } }, cam = { dx = 0.3, dy = 0.1, zoom = 1.1, roll = 3 } },
	{ n = 2, bg = "black", fig = "white", streaks = { { 0, 0, 25, 3.4, 0.02, "white" } }, rays = { n = 8, seed = 41, r0 = 0.3, r1 = 1.5, w = 0.014, col = "white" }, cam = { dx = -0.15, dy = -0.05, zoom = 1.06, roll = -1 } },
}

Seq.f2 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", streaks = { { 0, 0, -40, 3.2, 0.06, "white" } }, cam = { dx = -0.3, dy = 0.2, zoom = 1.1, roll = -4 } },
	{ n = 2, bg = "white", fig = "black", streaks = { { 0, 0, -40, 3.4, 0.02, "black" } }, rays = { n = 12, seed = 42, r0 = 0.28, r1 = 1.5, w = 0.016, col = "black" }, cam = { dx = 0.15, dy = -0.1, zoom = 1.06, roll = 2 } },
}

Seq.f3 = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", streaks = { { 0, 0, 70, 3.2, 0.05, "black" }, { 0, 0, 25, 3.0, 0.012, "black" } }, cam = { dx = 0.1, dy = 0.35, zoom = 1.12, roll = 5 } },
	{ n = 2, bg = "black", fig = "white", out = "hot", streaks = { { 0, 0, 70, 3.4, 0.025, "hot" } }, blobs = { { 0, 0, 0.05, "white" } }, cam = { dx = -0.1, dy = -0.15, zoom = 1.07, roll = -2 } },
}

Seq.f4 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", streaks = { { 0, 0, -12, 3.4, 0.07, "white" }, { 0, 0, -40, 3.0, 0.012, "white" } }, cam = { dx = -0.35, dy = 0, zoom = 1.12, roll = -3 } },
	{ n = 2, bg = "white", fig = "black", streaks = { { 0, 0, -12, 3.4, 0.02, "black" } }, rays = { n = 16, seed = 44, r0 = 0.26, r1 = 1.5, w = 0.018, col = "black" }, cam = { dx = 0.2, dy = 0.05, zoom = 1.07, roll = 1 } },
}

Seq.f5 = {
	focus = "T",
	{ n = 1, bg = "white", fig = "black", streaks = { { 0, 0, 48, 3.4, 0.06, "black" }, { 0, 0, 70, 3.0, 0.012, "black" }, { 0, 0, -12, 3.0, 0.012, "black" } }, cam = { dx = 0.3, dy = -0.25, zoom = 1.14, roll = 4 } },
	{ n = 2, bg = "black", fig = "white", out = "edge", streaks = { { 0, 0, 48, 3.4, 0.03, "edge" } }, rays = { n = 14, seed = 45, r0 = 0.3, r1 = 1.5, w = 0.014, col = "white" }, cam = { dx = -0.15, dy = 0.1, zoom = 1.08, roll = -2 } },
}

Seq.f6 = {
	focus = "T",
	{ n = 1, bg = "black", fig = "white", streaks = { { 0, 0, -75, 3.6, 0.09, "white" } }, cam = { dx = 0, dy = -0.4, zoom = 1.16, roll = -6 } },
	{
		n = 1, bg = "white", fig = "black",
		streaks = { { 0, 0, -75, 3.4, 0.014, "black" }, { 0, 0, 25, 3.4, 0.014, "black" }, { 0, 0, -40, 3.4, 0.014, "black" }, { 0, 0, 70, 3.4, 0.014, "black" }, { 0, 0, -12, 3.4, 0.014, "black" }, { 0, 0, 48, 3.4, 0.014, "black" } },
		cam = { dx = 0.2, dy = 0.2, zoom = 1.12, roll = 3 },
	},
	{ n = 2, bg = "black", fig = "white", out = "hot", rays = { n = 28, seed = 46, r0 = 0.3, r1 = 1.6, w = 0.014, col = "hot" }, blobs = { { 0, 0, 0.08, "white" } }, cam = { dx = -0.1, dy = -0.1, zoom = 1.08, roll = -1 } },
}

---------------------------------------------------------------------
-- 6) Schianto dall'alto con la lama d'energia
---------------------------------------------------------------------
Seq.slam = {
	focus = "T",
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 20, seed = 51, r0 = 0.20, r1 = 1.9, w = 0.040, col = "black" },
		streaks = { { 0, 0, 90, 3.6, 0.09, "black" } },
		cam = { dx = 0, dy = 0.3, zoom = 1.2, roll = 0 },
	},
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, 0, 90, 3.8, 0.18, "white" }, { -0.13, 0, 90, 3.8, 0.02, "edge" }, { 0.13, 0, 90, 3.8, 0.02, "edge" } },
		cam = { dx = 0.1, dy = -0.8, zoom = 1.28, roll = 2 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		rays = { n = 24, seed = 52, r0 = 0.30, r1 = 1.9, w = 0.022, col = "hot" },
		blobs = { { 0, 0, 0.12, "white" } },
		cam = { dx = -0.3, dy = 0.5, zoom = 1.24, roll = -4 },
	},
	{
		n = 1, bg = "white", fig = "black",
		rays = { n = 60, seed = 53, r0 = 0.28, r1 = 1.9, w = 0.010, col = "black" },
		cam = { dx = 0.3, dy = 0.6, zoom = 1.18, roll = 4 },
	},
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, 0, 90, 3.8, 0.03, "white" }, { 0, 0.3, 4, 2.6, 0.02, "white" }, { 0.1, 0.34, -9, 1.6, 0.012, "white" } },
		cam = { dx = -0.15, dy = -0.3, zoom = 1.14, roll = -2 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 36, seed = 54, r0 = 0.40, r1 = 1.9, w = 0.016, col = "black" },
		cam = { dx = 0.1, dy = 0.2, zoom = 1.1, roll = 1 },
	},
	{
		n = 2, bg = "tone", flash = { "edge", 0.35 },
		rays = { n = 20, seed = 55, r0 = 0.60, r1 = 1.9, w = 0.012, col = "white" },
		cam = { dx = -0.05, dy = -0.1, zoom = 1.05, roll = 0 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.15 } },
}

---------------------------------------------------------------------
-- 7) Il taglio "iai": una riga sola nel buio
---------------------------------------------------------------------
Seq.iai = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, 0, -2, 4.2, 0.012, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.05, roll = 0 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 12, seed = 61, r0 = 0.30, r1 = 1.8, w = 0.012, col = "black" },
		streaks = { { 0, 0, -2, 4.2, 0.05, "black" } },
		cam = { dx = 0.4, dy = 0, zoom = 1.1, roll = -1 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, 0, -2, 4.2, 0.10, "edge" }, { 0, 0, -2, 4.2, 0.03, "white" } },
		blobs = { { 0, 0, 0.06, "white" } },
		cam = { dx = -0.3, dy = 0.05, zoom = 1.12, roll = 2 },
	},
	{
		-- tutto nero, resta solo la riga: il silenzio prima del botto
		n = 3, bg = "black", fig = "black", out = "black",
		streaks = { { 0, 0, -2, 4.4, 0.016, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.08, roll = 0 },
	},
	{
		n = 2, bg = "tone", flash = { "dark", 0.4 },
		streaks = { { 0, 0, -2, 4.4, 0.008, "white" } },
		cam = { dx = 0, dy = 0, zoom = 1.03, roll = 0 },
	},
}

---------------------------------------------------------------------
-- 8) Colpo finale: i tagli ritardati esplodono tutti insieme
---------------------------------------------------------------------
Seq.final = {
	focus = "T",
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, 0, 35, 3.6, 0.06, "white" } },
		cam = { dx = 0.2, dy = 0, zoom = 1.06, roll = 2 },
	},
	{
		n = 2, bg = "black", fig = "white",
		streaks = { { 0, 0, 35, 3.6, 0.03, "white" }, { 0, 0, -35, 3.6, 0.06, "white" } },
		cam = { dx = -0.2, dy = 0.1, zoom = 1.1, roll = -2 },
	},
	{
		n = 2, bg = "black", fig = "white", out = "edge",
		streaks = { { 0, 0, 35, 3.6, 0.02, "white" }, { 0, 0, -35, 3.6, 0.03, "white" }, { 0, 0, 80, 3.6, 0.06, "white" }, { 0, 0, -10, 3.8, 0.06, "edge" } },
		cam = { dx = 0.15, dy = -0.15, zoom = 1.14, roll = 3 },
	},
	{
		n = 1, bg = "white", fig = "black",
		rays = { n = 30, seed = 71, r0 = 0.26, r1 = 1.9, w = 0.016, col = "black" },
		streaks = { { 0, 0, 35, 3.6, 0.02, "black" }, { 0, 0, -35, 3.6, 0.02, "black" }, { 0, 0, 80, 3.6, 0.02, "black" }, { 0, 0, -10, 3.8, 0.02, "black" } },
		cam = { dx = -0.3, dy = 0.2, zoom = 1.18, roll = -4 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 18, seed = 72, r0 = 0.22, r1 = 1.9, w = 0.040, col = "black" },
		glyph = { "斬", 0.52, -0.06, 0.62, -8, "black" },
		cam = { dx = 0.3, dy = -0.1, zoom = 1.22, roll = 4 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "hot",
		streaks = { { 0, 0, 35, 3.8, 0.11, "white" }, { 0, 0, -35, 3.8, 0.11, "white" } },
		glyph = { "斬", 0.50, -0.05, 0.66, -8, "hot" },
		cam = { dx = -0.4, dy = 0.3, zoom = 1.26, roll = -5 },
	},
	{
		n = 2, bg = "black", fig = "white",
		rays = { n = 50, seed = 73, r0 = 0.24, r1 = 2.0, w = 0.010, col = "white" },
		blobs = { { 0, 0, 0.2, "white" } },
		cam = { dx = 0.2, dy = -0.3, zoom = 1.3, roll = 3 },
	},
	{
		-- il frame piu' pesante di tutta la mossa
		n = 2, bg = "white", fig = "black",
		rays = { n = 24, seed = 74, r0 = 0.30, r1 = 2.0, w = 0.055, col = "black" },
		blobs = { { 0, 0, 0.26, "black" }, { 0.36, -0.2, 0.04, "black" }, { -0.3, 0.24, 0.05, "black" }, { -0.42, -0.16, 0.025, "black" } },
		cam = { dx = -0.5, dy = 0.4, zoom = 1.34, roll = -6 },
	},
	{
		n = 1, bg = "black", fig = "white", out = "edge",
		rays = { n = 40, seed = 75, r0 = 0.34, r1 = 2.0, w = 0.018, col = "edge" },
		cam = { dx = 0.4, dy = -0.2, zoom = 1.26, roll = 5 },
	},
	{
		n = 2, bg = "white", fig = "black",
		rays = { n = 64, seed = 76, r0 = 0.50, r1 = 2.0, w = 0.009, col = "black" },
		streaks = { { 0, 0.34, 3, 2.8, 0.018, "black" }, { -0.2, 0.38, -6, 1.4, 0.01, "black" } },
		cam = { dx = -0.2, dy = 0.2, zoom = 1.18, roll = -3 },
	},
	{
		n = 2, bg = "black", fig = "white", flash = { "hot", 0.2 },
		rays = { n = 22, seed = 77, r0 = 0.5, r1 = 2.0, w = 0.02, col = "white" },
		cam = { dx = 0.1, dy = -0.1, zoom = 1.12, roll = 2 },
	},
	{ n = 2, bg = "tone", flash = { "white", 0.6 }, cam = { dx = -0.05, dy = 0.05, zoom = 1.08, roll = -1 } },
	{ n = 2, bg = "tone", flash = { "edge", 0.4 }, cam = { dx = 0, dy = 0, zoom = 1.04, roll = 0 } },
	{ n = 3, bg = "tone", flash = { "white", 0.2 } },
}

---------------------------------------------------------------------

local ImpactFrameData = {}

ImpactFrameData.Sequences = Seq
ImpactFrameData.TickRate = 60

-- durata reale (secondi) di una sequenza
function ImpactFrameData.duration(name)
	local seq = Seq[name]
	if not seq then
		return 0
	end
	local ticks = 0
	for i = 1, #seq do
		ticks = ticks + (seq[i].n or 1)
	end
	return ticks / ImpactFrameData.TickRate
end

-- quale frame si vede dopo "elapsed" secondi dall'inizio della sequenza
function ImpactFrameData.frameAt(name, elapsed)
	local seq = Seq[name]
	if not seq then
		return nil, 0
	end
	local tick = elapsed * ImpactFrameData.TickRate
	local acc = 0
	for i = 1, #seq do
		acc = acc + (seq[i].n or 1)
		if tick < acc then
			return seq[i], i
		end
	end
	return nil, 0
end

return ImpactFrameData
