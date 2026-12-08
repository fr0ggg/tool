--[[
	Tipi: i 17 COMPORTAMENTI che un oggetto puo' avere.
	Ogni voce dell'archivio sceglie un comportamento (campo k) e il motore fa il resto.
	Qui ci sono, per ogni comportamento:
	  d, cd    danno e ricarica di base (la voce puo' cambiarli)
	  x        i parametri che la voce puo' mettere nel campo x, con il loro valore di base
	           (un valore stringa elenca le scelte possibili separate da "/": la prima e' quella di base)
	  desc     come lo spieghiamo al giocatore
	Solo dati, niente API di Roblox.
]]

local Tipi = {}

Tipi.List = {
	melee = {
		d = 18, cd = 0.55,
		x = { reach = 5, arc = 110, spin = false, hits = 1 },
		desc = "arma da mischia: colpisci chi hai davanti",
	},
	shoot = {
		d = 9, cd = 0.35,
		x = { proj = "bullet/arrow/ball/laser/flame/water/ice/rocket/seed/note/bubble/card/star/bolt/goo/coin/dart/nail",
			speed = 140, count = 1, spread = 4, pierce = false, arc = false, ammo = 0, burst = 1, homing = false, pull = false, back = false },
		desc = "spara proiettili",
	},
	throw = {
		d = 22, cd = 1.2,
		x = { speed = 75, bounce = 0, stick = false, back = false, uses = 0, roll = false, pull = false, homing = false, curve = 0, splash = 0 },
		desc = "lo lanci contro i nemici",
	},
	uproot = {
		d = 55, cd = 9,
		x = { radius = 10 },
		desc = "lo strappi dal terreno, lo sollevi sopra la testa e lo scagli",
	},
	bomb = {
		d = 45, cd = 4,
		x = { fuse = 1.6, radius = 12, cluster = 0, sticky = false },
		desc = "esplosivo da lanciare",
	},
	summon = {
		d = 10, cd = 14,
		x = { hp = 120, speed = 18, atk = "bite/shoot/explode/fly/tank/heal/charge/swarm/leap/grab/decoy", life = 30, count = 1, drop = false, mix = false, proj = "ball/bullet/arrow/laser/flame/water/ice/rocket/seed/note/bubble/card/star/bolt/goo/coin/dart/nail" },
		desc = "evoca un alleato che combatte per te",
	},
	mount = {
		d = 30, cd = 12,
		x = { speed = 55, fly = false, life = 20, seats = 1, gun = "none/bullet/rocket/laser/flame/water/ice/star/arrow/note", trail = "none/fire/glue/slip/ice/poison/coin", hop = false },
		desc = "ci sali sopra e travolgi i nemici",
	},
	shield = {
		d = 0, cd = 12,
		x = { mode = "bubble/front/dome/reflect", hp = 160, time = 6 },
		desc = "ti protegge dai colpi",
	},
	build = {
		d = 12, cd = 14,
		x = { mode = "wall/turret/cage/tower/ramp/fort/healer/speaker", hp = 300, life = 25, drop = false, proj = "bullet/arrow/ball/laser/flame/water/ice/rocket/seed/note/bubble/card/star/bolt/goo/coin/dart/nail", aura = false },
		desc = "costruisci una struttura sul campo",
	},
	trap = {
		d = 30, cd = 6,
		x = { mode = "mine/spikes/slip/glue/snare/fire/pit/shock/mud/root/ice/poison/grab/bounce/teleport", life = 30, count = 1 },
		desc = "trappola da piazzare a terra",
	},
	buff = {
		d = 0, cd = 10,
		x = { stat = "heal/speed/jump/regen/armor/power/giant/tiny/invis/fly/gravity/cleanse/reflect/lifesteal", amt = 1, time = 8, team = false, extra = "none/speed/jump/power/armor/regen/heal" },
		desc = "ti potenzia",
	},
	beam = {
		d = 30, cd = 6,
		x = { range = 60, width = 1, time = 2.5 },
		desc = "raggio continuo (danno al secondo)",
	},
	aura = {
		d = 14, cd = 12,
		x = { radius = 12, time = 6, heal = false, self = "none/speed/power/armor/regen/jump", ground = false },
		desc = "zona attorno a te che danneggia i nemici (danno al secondo)",
	},
	strike = {
		d = 40, cd = 5,
		x = { shape = "bolt/circle/spikes/geyser/line/cone/fall/wave/rain/pull/topple", radius = 10, delay = 0.5, count = 1, follow = false },
		desc = "colpo dall'alto o dal terreno dove miri",
	},
	move = {
		d = 0, cd = 4,
		x = { mode = "dash/blink/grapple/glide/jetpack/superjump/teleport", dist = 40, time = 3, hit = false },
		desc = "ti fa muovere in modi speciali",
	},
	transform = {
		d = 20, cd = 25,
		x = { form = "giant/tiny/ghost/stone/beast/robot/flame/liquid/hero", time = 12 },
		desc = "ti trasforma per un po'",
	},
	force = {
		d = 8, cd = 8,
		x = { mode = "magnet/vacuum/wind/repel/vortex/gravity", radius = 18, power = 60, time = 3, cone = false },
		desc = "attira o spinge via i nemici",
	},
}

-- elementi / effetti (campo fx, si possono combinare: "fire,knock")
Tipi.Fx = {
	fire = "brucia (danno nel tempo)",
	ice = "congela e rallenta",
	shock = "fulmina e stordisce un attimo, salta al nemico vicino",
	poison = "avvelena (danno lento e lungo)",
	explode = "esplode quando colpisce",
	slow = "rallenta",
	stun = "stordisce",
	knock = "scaraventa lontano",
	heal = "cura chi lo usa quando colpisce",
	sticky = "appiccica: il nemico non puo' saltare",
	bounce = "rimbalza",
	holy = "luce sacra: danno extra ai mostri",
	dark = "ombra: acceca (il nemico perde il bersaglio)",
	water = "acqua: spinge e spegne il fuoco",
	wind = "vento: solleva in aria",
	earth = "terra: fa tremare il terreno attorno",
	pierce = "trapassa",
	drain = "ruba vita",
	confuse = "confonde (il nemico si gira)",
	shrink = "rimpicciolisce il nemico per un po'",
	gold = "fa cadere monete",
	love = "incanta: il nemico smette di attaccare per un po'",
	sound = "onda sonora: stordisce in un'area piccola",
	gravity = "attira verso il punto d'impatto",
	sleep = "addormenta: il nemico resta fermo finche' non viene colpito",
}

-- valore di base di un parametro (la prima scelta se e' un elenco "a/b/c")
function Tipi.default(kind, key)
	local t = Tipi.List[kind]
	if not t then
		return nil
	end
	local v = t.x[key]
	if type(v) == "string" then
		local firstChoice = string.match(v, "^([^/]+)")
		return firstChoice
	end
	return v
end

-- le scelte possibili di un parametro stringa, oppure nil
function Tipi.choices(kind, key)
	local t = Tipi.List[kind]
	if not t or type(t.x[key]) ~= "string" then
		return nil
	end
	local out = {}
	for w in string.gmatch(t.x[key], "[^/]+") do
		out[#out + 1] = w
	end
	return out
end

-- tutti i parametri di una voce, riempiti con i valori di base
function Tipi.params(entry)
	local t = Tipi.List[entry.k]
	local out = {}
	if not t then
		return out
	end
	for key, _ in pairs(t.x) do
		out[key] = Tipi.default(entry.k, key)
	end
	if type(entry.x) == "table" then
		for key, v in pairs(entry.x) do
			out[key] = v
		end
	end
	return out
end

return Tipi
