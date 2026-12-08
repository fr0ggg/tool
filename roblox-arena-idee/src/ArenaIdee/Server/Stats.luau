--[[
	STATS: dal risultato del Parser all'oggetto vero, con i numeri gia' calcolati.

	  item = {
	    uid, id, label, kind, cat, desc, entry,
	    d (danno), cd (ricarica), size (grandezza), count (copie),
	    p  (parametri del comportamento, gia' moltiplicati),
	    fx (insieme di effetti), colors {Color3 x3}, mat, glow, ghost,
	    model, variant (aspetto), height (altezza del modello a grandezza naturale)
	  }
]]

local Stats = {}

local G -- contesto, impostato da init

function Stats.init(g)
	G = g
end

local function copy(t)
	local out = {}
	for k, v in pairs(t or {}) do
		out[k] = v
	end
	return out
end

local function splitModel(m)
	if type(m) ~= "string" then
		return "box", ""
	end
	local recipe, variant = string.match(m, "^([%w_]+):([%w_]+)$")
	if recipe then
		return recipe, variant
	end
	return m, ""
end
Stats.splitModel = splitModel

function Stats.height(recipe)
	local e = G.Elenco[recipe]
	if e then
		return e[2] or 4, e[1]
	end
	return 4, "Oggetti"
end

-- costruisce l'oggetto da una voce dell'archivio e dai modificatori
function Stats.make(entry, mods, extraCount, label)
	mods = mods or {}
	local item = {
		uid = G.uid(),
		id = entry.id,
		entry = entry,
		label = label or entry.name,
		kind = entry.k,
		cat = entry.cat,
		desc = entry.desc,
		d = entry.d or 10,
		cd = entry.cd or 1,
		size = entry.s or 1,
		count = 1 + (extraCount or 0),
		p = copy(entry.p),
		fx = G.fxSet(entry.fx),
		mystery = entry.mystery,
		mods = {},
	}
	local recipe, variant = splitModel(entry.m)
	item.model = recipe
	item.variant = variant
	item.height, item.family = Stats.height(recipe)

	local colors = G.Kit.palette(entry.c)
	local speed, time, hp = 1, 1, 1
	for i = 1, #mods do
		local m = mods[i]
		if m.id then
			table.insert(item.mods, m.id)
		end
		item.d = item.d * (m.dmg or 1)
		item.cd = item.cd * (m.cd or 1)
		item.size = item.size * (m.size or 1)
		speed = speed * (m.speed or 1)
		time = time * (m.time or 1)
		hp = hp * (m.hp or 1)
		item.count = item.count + (m.count or 0)
		if m.fx then
			for w in string.gmatch(m.fx, "[^,%s]+") do
				item.fx[w] = true
			end
		end
		if m.tint then
			local c = G.Kit.color(m.tint, colors[1])
			colors[2] = colors[1]:Lerp(c, 0.5)
			colors[1] = c
		end
		if m.mat then
			item.mat = m.mat
		end
		if m.glow then
			item.glow = true
		end
		if m.ghost then
			item.ghost = true
		end
	end
	item.colors = colors

	-- limiti
	local maxSize = G.Config.MaxObjectSize / math.max(1, item.height)
	item.size = math.clamp(item.size, 0.2, math.max(1, maxSize))
	item.cd = math.max(0.08, item.cd)
	item.count = math.min(item.count, 6)
	item.speedMul = speed
	item.timeMul = time
	item.hpMul = hp

	-- parametri
	local p = item.p
	local function mul(key, f)
		if type(p[key]) == "number" then
			p[key] = p[key] * f
		end
	end
	mul("speed", speed)
	mul("time", time)
	mul("life", time)
	mul("hp", hp)
	local grow = math.sqrt(item.size)
	mul("radius", grow)
	mul("reach", math.max(1, item.size ^ 0.7))
	mul("width", grow)
	mul("range", math.max(1, grow))
	return item
end

-- dal risultato del parser: oggetto (o nil se e' un'ultimate)
function Stats.fromParse(r)
	if not r.ok or r.ult then
		return nil
	end
	return Stats.make(r.entry, r.mods, r.count, r.label)
end

--[[
	Ultimate dal risultato del parser:
	  { type = "rain"/"army"/..., label, desc, item (oggetto usato, se c'e'), entry (voce dell'ultimate) }
]]
function Stats.ult(r)
	local u = { label = r.label }
	if r.isUltEntry then
		local e = r.entry
		u.type = e.u
		u.entry = e
		u.desc = e.desc
		u.fx = G.fxSet(e.fx)
		u.colors = G.Kit.palette(e.c)
		-- alcune ultimate dell'elenco usano un oggetto (es. "sciame di api", "drago finale")
		if e.item and G.Archivio.ById[e.item] then
			u.item = Stats.make(G.Archivio.ById[e.item], r.mods, r.count)
		end
		local mods = r.mods or {}
		u.power = 1
		for i = 1, #mods do
			u.power = u.power * (mods[i].dmg or 1)
			if mods[i].fx then
				for w in string.gmatch(mods[i].fx, "[^,%s]+") do
					u.fx[w] = true
				end
			end
		end
	else
		u.item = Stats.make(r.entry, r.mods, r.count)
		u.type = r.template and r.template.u or G.Parser.defaultUltType(r.entry)
		u.fx = u.item.fx
		u.colors = u.item.colors
		u.power = 1
		local t = G.Archivio.UltTypes[u.type]
		u.desc = t
	end
	return u
end

-- l'ultimate di partenza
function Stats.defaultUlt()
	local e = G.Archivio.UltById[G.Config.DefaultUlt] or G.Archivio.Ults[1]
	return {
		type = e.u,
		entry = e,
		label = e.name,
		desc = e.desc,
		fx = G.fxSet(e.fx),
		colors = G.Kit.palette(e.c),
		power = 1,
	}
end

return Stats
