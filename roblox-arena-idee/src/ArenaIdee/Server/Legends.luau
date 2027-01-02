--[[
	LEGENDS: le abilita' uniche delle parole leggendarie (dati in Shared/Leggende.luau).
	  Legends.match(text) -> voce o nil
	  Legends.submit(ps, leg)    costo, una volta per turno, entrata enorme, poi l'abilita'
	Ogni abilita' usa i comportamenti che esistono (armi in mano, proiettili, esplosioni,
	stati, NPC) e ha sempre un avviso visibile prima del colpo.
]]

local Legends = {}
local G
local Leggende

local function now()
	return G.now()
end

local function flat(v)
	local f = Vector3.new(v.X, 0, v.Z)
	if f.Magnitude < 0.01 then
		return Vector3.new(0, 0, -1)
	end
	return f.Unit
end

local function aimPos(ps)
	local u = ps.unit
	if ps.aim and typeof(ps.aim.pos) == "Vector3" then
		return ps.aim.pos
	end
	return u.root.Position + u.root.CFrame.LookVector * 30
end

local function makeItem(entryId, modIds, label)
	local e = G.Archivio.ById[entryId]
	if not e then
		return nil
	end
	local mods = {}
	for _, m in ipairs(modIds or {}) do
		if G.Archivio.ModById[m] then
			table.insert(mods, G.Archivio.ModById[m])
		end
	end
	local item = G.Stats.make(e, mods, 0, label)
	item.legend = true
	return item
end

local function pillar(u, pos, r, dmg, c, big, label)
	G.fx("warn", { pos = G.ground(pos), r = r, time = 0.5, c = c })
	G.after(0.5, function()
		if not u.alive then
			return
		end
		local g = G.ground(pos)
		G.fx("legend", { pos = g, r = r, c = c, beam = true, big = big })
		G.fx("impact", { pos = g, r = r, c = c, big = big })
		for _, e in ipairs(G.targets(u.team, g, r)) do
			G.damage(u, e.u, dmg, { fx = { holy = true }, knock = big and 70 or 35, pos = G.pos(e.u) })
		end
		if label then
			G.fx("super", { pos = g + Vector3.new(0, 5, 0), text = label, c = c })
		end
	end, "pilastro di luce")
end

local RUN = {}

-- spada divina: ogni colpo un pilastro di luce sul punto mirato; il terzo e' JUDGMENT
RUN.divine_blade = function(ps, leg, spot)
	local item = makeItem("spada", leg.mods, leg.label)
	if not item then
		return
	end
	item.cd = 0.9
	G.Ideas.giveWeapon(ps, item, spot, {
		replaceUse = function(p, it, w)
			local u = p.unit
			local to = aimPos(p)
			local from = u.root.Position
			if (to - from).Magnitude > 45 then
				to = from + (to - from).Unit * 45
			end
			G.fx("swing", { model = u.model, c = leg.c })
			if w.n % 3 == 0 then
				pillar(u, to, 12, 28, leg.c, true, "JUDGMENT")
			else
				pillar(u, to, 6, 14, leg.c, false)
			end
			return true
		end,
	})
end

-- martello del ban: chi colpisce vola in cielo
RUN.ban_hammer = function(ps, leg, spot)
	local item = makeItem("martello", leg.mods, leg.label)
	if not item then
		return
	end
	item.cd = 1.4
	G.Ideas.giveWeapon(ps, item, spot, {
		replaceUse = function(p, it, w)
			local u = p.unit
			local from = u.root.Position
			local dir = flat(aimPos(p) - from)
			G.fx("swing", { model = u.model, c = leg.c })
			for _, e in ipairs(G.targets(u.team, from + dir * 4, 7)) do
				G.damage(u, e.u, 20, { pos = G.pos(e.u) })
				G.knock(e.u, Vector3.new(0, 150, 0) + dir * 10)
				G.fx("super", { pos = G.pos(e.u) + Vector3.new(0, 4, 0), text = "BANNED!", c = leg.c })
				G.fx("impact", { pos = G.pos(e.u), r = 8, c = leg.c, big = true })
			end
			return true
		end,
	})
end

-- sole tascabile: ti segue sopra la testa 12 s, brucia chi e' vicino, poi supernova
RUN.pocket_sun = function(ps, leg)
	local u = ps.unit
	local ball = Instance.new("Part")
	ball.Name = "PocketSun"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(5, 5, 5)
	ball.Material = Enum.Material.Neon
	ball.Color = leg.c
	ball.Anchored = true
	ball.CanCollide = false
	ball.CanQuery = false
	ball.CanTouch = false
	ball.CastShadow = false
	local light = Instance.new("PointLight")
	light.Color = leg.c
	light.Range = 30
	light.Brightness = 3
	light.Parent = ball
	local fire = Instance.new("Fire")
	fire.Size = 6
	fire.Heat = 0
	fire.Color = Color3.fromRGB(255, 200, 80)
	fire.SecondaryColor = Color3.fromRGB(255, 90, 20)
	fire.Parent = ball
	ball.Parent = G.Folders.Effects
	local t0 = now()
	local nextBurn = t0 + 1
	G.step(function()
		local t = now()
		if not u.alive or t - t0 > 12 then
			local at = ball.Position
			ball:Destroy()
			if u.alive then
				G.fx("warn", { pos = G.ground(at), r = 16, time = 0.6, c = leg.c })
				G.after(0.6, function()
					G.fx("nova", { pos = at, r = 16, c = leg.c })
					G.fx("impact", { pos = G.ground(at), r = 16, c = leg.c, big = true })
					for _, e in ipairs(G.targets(u.team, at, 16)) do
						G.damage(u, e.u, 25, { fx = { fire = true }, knock = 60, pos = G.pos(e.u) })
					end
				end, "supernova")
			end
			return false
		end
		local p = u.root.Position + Vector3.new(math.sin(t * 2) * 2, 9 + math.sin(t * 3) * 0.6, math.cos(t * 2) * 2)
		ball.CFrame = CFrame.new(p)
		if t >= nextBurn then
			nextBurn = t + 1
			for _, e in ipairs(G.targets(u.team, u.root.Position, 14)) do
				G.damage(u, e.u, 4, { fx = { fire = true }, pos = G.pos(e.u) })
				G.status(e.u, "burn", 2, 1, u)
			end
		end
	end, "sole tascabile")
end

-- clessidra: il tempo si ferma per i nemici intorno (40 studs), poi tre rintocchi
RUN.hourglass = function(ps, leg)
	local u = ps.unit
	local at = u.root.Position
	G.fx("timestop", { pos = at, r = 40, time = 2.5, c = leg.c })
	local list = G.targets(u.team, at, 40)
	for _, e in ipairs(list) do
		G.status(e.u, "freeze", 5, 1, u)
		G.motion(e.u, "freeze", 2.5)
	end
	for k = 1, 3 do
		G.after(0.6 * k, function()
			for _, e in ipairs(list) do
				if e.u.alive then
					G.damage(u, e.u, 8, { pos = G.pos(e.u) })
				end
			end
		end, "rintocco")
	end
end

-- corona: tre cavalieri difendono il re per 15 s
RUN.crown = function(ps, leg, spot, dir)
	local item = makeItem("cavaliere", { "oro" }, "Royal Knight")
	if not item then
		return
	end
	local u = ps.unit
	for i = 1, 3 do
		local a = (i / 3) * math.pi * 2
		local pos = u.root.Position + Vector3.new(math.cos(a) * 6, 0, math.sin(a) * 6)
		local k = G.spawnNpc({
			item = item,
			pos = pos,
			team = u.team,
			owner = ps.player,
			hp = 90,
			speed = 20,
			dmg = 9,
			atk = "bite",
			life = 15,
			quiet = true,
			barColor = ps.color,
			facing = dir,
		})
		k.aggro = 60
		G.fx("legend", { pos = G.ground(pos), r = 4, c = leg.c, beam = true })
		if G.Ideas.decorate then
			G.Ideas.decorate(k.model, { ps = ps, label = "Royal Knight", item = item })
		end
	end
end

-- raggio omega: linea d'avviso 1 s, poi un raggio enorme
RUN.omega_beam = function(ps, leg)
	local u = ps.unit
	local from = u.root.Position + Vector3.new(0, 2, 0)
	local dir = flat(aimPos(ps) - from)
	local tip = from + dir * 70
	G.fx("line", { from = from, to = tip, c = leg.c, w = 0.3 })
	G.motion(u, "freeze", 1)
	G.after(1, function()
		if not u.alive then
			return
		end
		G.fx("line", { from = from, to = tip, c = Color3.new(1, 1, 1), w = 5, big = true })
		G.fx("bolt", { from = from, to = tip, c = leg.c, big = true })
		local list = G.targets(u.team, from, 72)
		for _, e in ipairs(list) do
			if G.segDist(G.pos(e.u), from, tip) < 5 then
				G.damage(u, e.u, 35, { dir = dir, knock = 60, pos = G.pos(e.u) })
			end
		end
		G.fx("impact", { pos = G.ground(from + dir * 20), r = 10, c = leg.c, big = true })
	end, "raggio omega")
end

-- sfera del caos: un'arma, ogni clic una cosa diversa
local CHAOS = {
	function(u, to)
		G.explode(u, to, 9, 18, { knock = 50, fx = { fire = true } })
		G.fx("boom", { pos = to, r = 9 })
	end,
	function(u, to)
		for _, e in ipairs(G.targets(u.team, to, 10)) do
			G.status(e.u, "freeze", 2, 1, u)
		end
		G.fx("nova", { pos = to, r = 10, c = Color3.fromRGB(170, 230, 255) })
	end,
	function(u, to)
		G.fx("bolt", { from = to + Vector3.new(0, 60, 0), to = to, c = Color3.fromRGB(255, 240, 90), big = true })
		for _, e in ipairs(G.targets(u.team, to, 6)) do
			G.damage(u, e.u, 22, { fx = { shock = true }, pos = G.pos(e.u) })
		end
	end,
	function(u)
		G.heal(u, 20, u)
		G.fx("heal", { model = u.model })
	end,
	function(u, to)
		for _, e in ipairs(G.targets(u.team, to, 10)) do
			G.knock(e.u, Vector3.new(0, 90, 0))
		end
		G.fx("geyser", { pos = to, r = 10 })
	end,
}

RUN.chaos_orb = function(ps, leg, spot)
	local item = makeItem("sfera_magica", { "magico" }, leg.label) or makeItem("bacchetta_magica", { "magico" }, leg.label) or makeItem("spada", { "magico" }, leg.label)
	if not item then
		return
	end
	item.cd = 1.1
	G.Ideas.giveWeapon(ps, item, spot, {
		replaceUse = function(p)
			local u = p.unit
			local to = aimPos(p)
			if (to - u.root.Position).Magnitude > 45 then
				to = u.root.Position + (to - u.root.Position).Unit * 45
			end
			G.fx("warn", { pos = G.ground(to), r = 6, time = 0.5, c = leg.c })
			local pick = CHAOS[math.random(1, #CHAOS)]
			G.after(0.5, function()
				if u.alive then
					pick(u, G.ground(to) + Vector3.new(0, 1, 0))
				end
			end, "caos")
			return true
		end,
	})
end

-- tutto: tre idee a caso nello stesso momento
RUN.everything = function(ps, leg, spot, dir)
	local items = G.Archivio.Items
	local n = 0
	local tries = 0
	while n < 3 and tries < 40 do
		tries = tries + 1
		local e = items[math.random(1, #items)]
		if e and not e.mystery then
			local item = G.Stats.make(e, {}, 0)
			local r = G.Ideas.route(item)
			if r == "creature" or r == "object" then
				n = n + 1
				local side = Vector3.new(-dir.Z, 0, dir.X)
				G.Ideas.spawn(ps, item, spot + side * ((n - 2) * 7), dir)
			end
		end
	end
end

-- niente: diventi niente (invisibile e veloce per 6 s)
RUN.nothing = function(ps)
	local u = ps.unit
	u.invisible = true
	if u.model then
		u.model:SetAttribute("Invisible", true)
	end
	G.buff(u, "speed", 0.6, 6)
	G.after(6, function()
		u.invisible = nil
		if u.model and u.model.Parent then
			u.model:SetAttribute("Invisible", nil)
		end
	end, "niente")
end

function Legends.match(text)
	return Leggende.match(text)
end

function Legends.submit(ps, leg)
	local u = ps.unit
	if not u or not u.alive then
		return
	end
	ps.legendsUsed = ps.legendsUsed or {}
	if ps.legendsUsed[leg.id] then
		G.notify(ps.player, leg.label .. " was already used this round", "warn")
		return
	end
	local cost = Leggende.COST
	if ps.inspiration + 0.01 < cost then
		G.notify(ps.player, "Not enough inspiration (" .. cost .. " needed)", "warn")
		if G.Round then
			G.Round.eventTo(ps, "nocost", { need = cost })
		end
		return
	end
	ps.inspiration = ps.inspiration - cost
	ps.legendsUsed[leg.id] = true
	ps.lastIdea = now()
	if G.Round then
		G.Round.attacked(ps)
		G.Round.event("idea", { who = ps.name, color = ps.color, label = "★ " .. leg.label, big = true })
		G.Round.event("announce", { text = string.upper(leg.label), sub = ps.name .. " found a LEGENDARY word!", style = "legend", c = leg.c })
	end
	if G.Progress and G.Progress.discover then
		pcall(G.Progress.discover, ps, "legend_" .. leg.id, leg.label)
	end
	G.stat(ps.player, "Ideas", 1)
	local spot, dir = G.Ideas.frontSpot(u)
	G.fx("legend", { pos = G.ground(spot), r = 10, c = leg.c, beam = true, big = true, model = u.model, entrance = true })
	G.after(0.8, function()
		if not u.alive or (G.Round and G.Round.phase ~= "round") then
			return
		end
		local f = RUN[leg.id]
		if f then
			local ok, err = pcall(f, ps, leg, spot, dir)
			if not ok then
				G.report("leggenda " .. leg.id, err)
			end
		end
		if G.Ideas then
			G.Ideas.sendState(ps.player)
		end
	end, "leggenda")
	if G.Ideas then
		G.Ideas.sendState(ps.player)
	end
end

function Legends.init(g)
	G = g
	Leggende = require(G.Shared.Leggende)
end

return Legends
