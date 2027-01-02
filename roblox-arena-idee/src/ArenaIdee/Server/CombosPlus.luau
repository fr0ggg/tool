--[[
	COMBO PLUS: altre scene e altre combo per Server/Combos.luau, senza cambiarne il motore.
	Dati: Shared/CombosPlus.luau (stesso formato di Shared/Combos.luau, piu' le scene qui sotto).
	Una combo con first = true va prima delle combo generiche (elementi, leggende), le altre in fondo.
	Campo v = uno o piu' eventi di scena (come ACT.show: { k, tx, c, c2, n, r, dur, mode, size, on }) che partono
	con la combo. { patch = true, id = ..., v = ... } aggiunge solo l'evento a una combo di Combos.luau.

	Scene nuove (s) e parametri (p):
	  freeze    congela i nemici vicini al secondo         { r, time, dmg }
	  status    uno stato qualsiasi in un'onda             { r, st, time, dmg, power }
	  rain      pioggia di proiettili dal cielo            { r, n, dmg, look, fx, time }
	  fireworks scoppi colorati qua e la'                  { n, r, dmg }
	  beam      raggio fra le due idee (fa danni a chi passa) { dmg, w, time }
	  quake     onde di terremoto che si allargano         { rings, r, dmg, up }
	  clone     copie della prima idea                     { n, hp, dmg, life, scale }
	  stampede  carica in linea verso il nemico            { len, w, dmg, knock }
	  shield    corazza al padrone e alle sue creature     { amt, time, heal }
	  party     i nemici ballano (confusi), il padrone guarisce { r, time, heal }
	  tornado   vortice che insegue i nemici               { r, time, dmg, speed }
]]

local CombosPlus = {}
local G
local C

local V3 = Vector3.new

local function now()
	return G.now()
end

local function hurt(ctx, t, dmg, info)
	return C.hurt(ctx, t, dmg, info)
end

local function near(ctx, pos, r)
	return C.enemiesNear(ctx, pos, r)
end

local S = {}

S.freeze = function(ctx, p)
	local at, r = ctx.posB or ctx.pos, p.r or 12
	G.fx("warn", { pos = G.ground(at), r = r, time = 0.5, c = ctx.color })
	G.after(0.5, function()
		G.fx("spikes", { pos = G.ground(at), r = r, c = ctx.color })
		G.fx("nova", { pos = at, r = r, c = ctx.color })
		for _, o in ipairs(near(ctx, at, r)) do
			G.status(o, "freeze", p.time or 2, 1, ctx.src)
			if (p.dmg or 0) > 0 then
				hurt(ctx, o, p.dmg, { fx = { ice = true }, pos = G.pos(o) })
			end
		end
	end, "combo gelo")
end

S.status = function(ctx, p)
	local at, r = ctx.posB or ctx.pos, p.r or 12
	G.fx("pulse", { pos = at, r = r, c = ctx.color })
	G.fx("wave", { pos = at, r = r, c = ctx.color })
	for _, o in ipairs(near(ctx, at, r)) do
		G.status(o, p.st or "stun", p.time or 2, p.power or 1, ctx.src)
		if (p.dmg or 0) > 0 then
			hurt(ctx, o, p.dmg, { pos = G.pos(o) })
		end
	end
end

S.rain = function(ctx, p)
	local at, r = ctx.posB or ctx.pos, p.r or 14
	local n = p.n or 10
	local span = p.time or 1.6
	G.fx("warn", { pos = G.ground(at), r = r, time = 0.6, c = ctx.color })
	local foes = near(ctx, at, r + 6)
	for i = 1, n do
		G.after(0.4 + span * i / n, function()
			local aim
			local f = foes[(i - 1) % math.max(1, #foes) + 1]
			if f and f.alive and i % 2 == 1 then
				aim = G.pos(f)
			else
				local a, d = math.random() * math.pi * 2, math.random() * r
				aim = at + V3(math.cos(a) * d, 0, math.sin(a) * d)
			end
			aim = G.ground(aim)
			local from = aim + V3(math.random(-4, 4), 40, math.random(-4, 4))
			local visual, orient = G.projVisual(p.look or "ball", ctx.color, 1.2)
			G.launch({
				owner = ctx.src,
				pos = from,
				vel = (aim - from).Unit * 90,
				gravity = 0,
				radius = 1.6,
				life = 1.2,
				visual = visual,
				orient = orient,
				dmg = 0,
				fx = {},
				onHit = function(pp, o)
					hurt(ctx, o, p.dmg or 6, { fx = p.fx and { [p.fx] = true } or {}, pos = G.pos(o) })
					return false
				end,
				onEnd = function(pp, where)
					G.fx("impact", { pos = where or aim, r = 3, c = ctx.color })
				end,
			})
		end, "combo pioggia")
	end
end

local FIRE_COLORS = {
	Color3.fromRGB(255, 80, 80),
	Color3.fromRGB(255, 220, 60),
	Color3.fromRGB(90, 200, 255),
	Color3.fromRGB(170, 100, 255),
	Color3.fromRGB(90, 255, 140),
}

S.fireworks = function(ctx, p)
	local at = ctx.pos
	local n, r = p.n or 6, p.r or 14
	for i = 1, n do
		G.after(0.25 * i, function()
			local a, d = math.random() * math.pi * 2, math.random() * r
			local spot = at + V3(math.cos(a) * d, 0, math.sin(a) * d)
			local c = FIRE_COLORS[(i - 1) % #FIRE_COLORS + 1]
			G.fx("nova", { pos = spot + V3(0, 6, 0), r = 5, c = c })
			G.fx("boom", { pos = spot, r = 4 })
			for _, o in ipairs(near(ctx, spot, 5)) do
				hurt(ctx, o, p.dmg or 6, { knock = 20, dir = G.flatDir(spot, G.pos(o)), pos = G.pos(o) })
			end
		end, "combo fuochi")
	end
	G.fx("sfx", { key = "boom", pos = at, p = 1.3 })
end

S.beam = function(ctx, p)
	local w = p.w or 3
	local t0, nextTick = now(), 0
	local hits = {}
	G.step(function()
		local t = now()
		if t - t0 > (p.time or 2.5) then
			return false
		end
		if t < nextTick then
			return
		end
		nextTick = t + 0.25
		local a = ctx.recA and C.aliveUnits(ctx.recA)[1]
		local b = ctx.recB and C.aliveUnits(ctx.recB)[1]
		local pa = a and G.pos(a) or ctx.posA
		local pb = b and G.pos(b) or ctx.posB
		if not pa or not pb then
			return false
		end
		G.fx("bolt", { from = pa + V3(0, 2, 0), to = pb + V3(0, 2, 0), c = ctx.color })
		local mid, len = (pa + pb) / 2, (pb - pa).Magnitude
		for _, o in ipairs(near(ctx, mid, len / 2 + w)) do
			local d = G.segDist(G.pos(o), pa, pb)
			if d <= w and (hits[o] or 0) < 4 then
				hits[o] = (hits[o] or 0) + 1
				hurt(ctx, o, (p.dmg or 20) / 4, { pos = G.pos(o) })
			end
		end
	end, "combo raggio")
end

S.quake = function(ctx, p)
	local at = G.ground(ctx.posB or ctx.pos)
	local rings, r = p.rings or 3, p.r or 18
	local hit = {}
	for i = 1, rings do
		G.after(0.3 * i, function()
			local rr = r * i / rings
			G.fx("quake", { pos = at, r = rr, big = i == rings })
			for _, o in ipairs(near(ctx, at, rr)) do
				if not hit[o] then
					hit[o] = true
					hurt(ctx, o, p.dmg or 14, { knock = 20, dir = G.flatDir(at, G.pos(o)), pos = G.pos(o) })
					G.knock(o, V3(0, p.up or 45, 0))
				end
			end
		end, "combo terremoto")
	end
end

S.clone = function(ctx, p)
	local item = ctx.recA and ctx.recA.item
	local at = ctx.posA or ctx.pos
	if not item then
		return
	end
	for i = 1, (p.n or 2) do
		local a = i / (p.n or 2) * math.pi * 2
		local pos = G.ground(at + V3(math.cos(a) * 4, 0, math.sin(a) * 4))
		local u = G.spawnNpc({ item = item, pos = pos, team = ctx.team, owner = ctx.ps.player, hp = p.hp or 40, speed = 22, dmg = p.dmg or 8, atk = "bite", life = p.life or 10, scale = p.scale or 0.8, quiet = true })
		if u then
			u.aggro = 140
			G.fx("poof", { pos = pos, r = 3, c = ctx.color })
		end
	end
	G.fx("super", { pos = at + V3(0, 5, 0), text = "CLONED!", c = ctx.color })
end

S.stampede = function(ctx, p)
	local from = ctx.posA or ctx.pos
	local len, w = p.len or 30, p.w or 5
	local target = near(ctx, from, len + 4)[1]
	local dir = target and G.flatDir(from, G.pos(target)) or V3(0, 0, -1)
	for i = 1, 5 do
		G.fx("warn", { pos = G.ground(from + dir * (len * i / 5)), r = w, time = 0.6, c = ctx.color })
	end
	G.after(0.6, function()
		G.fx("line", { from = from, to = from + dir * len, w = w })
		local hit = {}
		for i = 1, 5 do
			local spot = from + dir * (len * i / 5)
			G.after(0.08 * i, function()
				G.fx("crater", { pos = G.ground(spot), r = 3, c = ctx.color })
			end, "combo carica fx")
			for _, o in ipairs(near(ctx, spot, w)) do
				if not hit[o] then
					hit[o] = true
					hurt(ctx, o, p.dmg or 18, { knock = p.knock or 60, dir = dir, pos = G.pos(o) })
				end
			end
		end
	end, "combo carica")
end

S.shield = function(ctx, p)
	local list = { ctx.ownerUnit }
	for _, u in ipairs(C.aliveUnits(ctx.recA)) do
		list[#list + 1] = u
	end
	for _, u in ipairs(C.aliveUnits(ctx.recB)) do
		if not G.isEnemy(ctx.src, u) then
			list[#list + 1] = u
		end
	end
	local seen = {}
	for _, u in ipairs(list) do
		if u and u.alive and not seen[u] then
			seen[u] = true
			if u.buffs then
				G.buff(u, "armor", p.amt or 1.8, p.time or 6)
			end
			if (p.heal or 0) > 0 then
				G.heal(u, p.heal, u)
			end
			G.fx("status", { model = u.model, name = "armor", time = p.time or 6 })
		end
	end
	G.fx("legend", { pos = ctx.pos, r = 6, c = ctx.color })
end

S.party = function(ctx, p)
	local at, r = ctx.pos, p.r or 14
	G.fx("pulse", { pos = at, r = r, c = ctx.color })
	S.fireworks(ctx, { n = 3, r = r * 0.6, dmg = 3 })
	for _, o in ipairs(near(ctx, at, r)) do
		G.status(o, "confuse", p.time or 3, 1, ctx.src)
	end
	local u = ctx.ownerUnit
	if u and u.alive and (p.heal or 0) > 0 then
		G.heal(u, p.heal, u)
		G.fx("heal", { pos = G.pos(u), amt = p.heal })
	end
	G.fx("super", { pos = at + V3(0, 6, 0), text = "PARTY!", c = ctx.color })
end

S.tornado = function(ctx, p)
	local pos = G.ground(ctx.pos)
	local r = p.r or 7
	local speed = p.speed or 14
	local t0, nextTick = now(), 0
	local part = G.zonePart(r, ctx.color, "ball", 0.6)
	part.CFrame = CFrame.new(pos + V3(0, r * 0.6, 0))
	part.Parent = G.Folders.Effects
	local last = now()
	G.step(function()
		local t = now()
		local dt = t - last
		last = t
		if t - t0 > (p.time or 4) then
			if part.Parent then
				part:Destroy()
			end
			return false
		end
		local f = near(ctx, pos, 40)[1]
		if f then
			local to = G.pos(f) - pos
			to = V3(to.X, 0, to.Z)
			if to.Magnitude > 0.5 then
				pos = G.ground(pos + to.Unit * math.min(to.Magnitude, speed * dt))
			end
		end
		if part.Parent then
			part.CFrame = CFrame.new(pos + V3(0, r * 0.6, 0)) * CFrame.Angles(0, t * 8, 0)
		end
		if t < nextTick then
			return
		end
		nextTick = t + 0.5
		G.fx("vortex", { pos = pos, r = r, c = ctx.color, time = 0.6 })
		for _, o in ipairs(near(ctx, pos, r)) do
			local d = pos - G.pos(o)
			local side = V3(-d.Z, 0, d.X)
			if side.Magnitude > 0.1 then
				G.knock(o, side.Unit * 25 + V3(0, 30, 0))
			end
			hurt(ctx, o, (p.dmg or 16) / 4, { pos = G.pos(o) })
		end
	end, "combo tornado")
end

CombosPlus.S = S

function CombosPlus.init(g)
	G = g
	C = G.Combos
	if not C or not C.S or not C.parse then
		return
	end
	for k, f in pairs(S) do
		if C.S[k] == nil then
			C.S[k] = f
		end
	end
	local mod = G.Shared and G.Shared:FindFirstChild("CombosPlus")
	local data = mod and require(mod) or {}
	local LIST = C.LIST
	-- dove finiscono le precise: prima della prima combo che non nomina una voce (id:)
	local cut = #LIST + 1
	for i = 1, #LIST do
		local only = true
		for _, a in ipairs(LIST[i].A) do
			if string.sub(a, 1, 3) ~= "id:" then
				only = false
			end
		end
		if not only then
			cut = i
			break
		end
	end
	local seen = {}
	for _, c in ipairs(LIST) do
		seen[c.id] = true
	end
	local added = 0
	local byId = {}
	for _, row in ipairs(LIST) do
		byId[row.id] = row
	end
	for i = 1, #data do
		local c = data[i]
		if c.patch then
			-- solo l'evento di scena per una combo che c'e' gia'
			if byId[c.id] then
				byId[c.id].v = c.v
			end
		elseif not seen[c.id] and C.S[c.s] then
			seen[c.id] = true
			local row = { id = c.id, name = c.name, A = C.parse(c.a), B = C.parse(c.b), r = c.r, s = c.s, p = c.p, c = c.c, v = c.v }
			if c.first then
				table.insert(LIST, cut, row)
				cut = cut + 1
			else
				LIST[#LIST + 1] = row
			end
			added = added + 1
		elseif not C.S[c.s] then
			G.report("combo+", "scena sconosciuta: " .. tostring(c.s) .. " in " .. tostring(c.id))
		end
	end
	CombosPlus.added = added
	-- eventi di scena delle combo (campo v: uno o piu' { k, tx, c, c2, n, r, dur, mode, size, on }), come ACT.show
	local Kit = G.Kit
	local function col(x, def)
		if type(x) == "string" and Kit and Kit.color then
			local ok, c = pcall(Kit.color, (string.sub(x, 1, 1) == "#") and x or ("#" .. x), def)
			if ok and typeof(c) == "Color3" then
				return c
			end
		end
		return def
	end
	local origRun = C.run
	C.run = function(combo, newRec, other, swapped)
		local ok = origRun(combo, newRec, other, swapped)
		if ok and type(combo.v) == "table" then
			pcall(function()
				local list = combo.v[1] and combo.v or { combo.v }
				local pa = C.posOf(newRec)
				local pb = C.posOf(other)
				local mid = (pa and pb) and (pa + pb) / 2 or pa or pb
				if not mid then
					return
				end
				for i, v in ipairs(list) do
					G.after(0.15 * (i - 1), function()
						local function emit(pos, model)
							G.fx("bhfx", { k = v.k or "glyphs", tx = v.tx, c = col(v.c, Color3.fromRGB(255, 220, 80)), c2 = v.c2 and col(v.c2, nil) or nil, n = v.n, r = v.r, dur = v.dur, mode = v.mode, size = v.size, pos = pos, from = pa or mid, model = model, h = 5 })
						end
						if v.on == "enemies" then
							local team = newRec.ps and newRec.ps.unit and newRec.ps.unit.team
							local n = 0
							for _, e in ipairs(G.targets(team, mid, v.rg or 20)) do
								n = n + 1
								if n > 6 then
									break
								end
								emit(G.pos(e.u), e.u.model)
							end
						else
							emit(mid, nil)
						end
					end, "combo scena")
				end
			end)
		end
		return ok
	end
end

return CombosPlus
