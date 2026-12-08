-- ZOMBIE (stella A): una mano verde spunta dal terreno in primo piano (cinematica), poi gli zombie
-- escono da terra barcollando con le braccia tese ("CERVEEELLI..."). Ogni tanto uno alza le
-- braccia, ringhia (cerchio d'avviso 0,6 s) e morde: chi viene morso diventa verdolino. Le
-- creature nemiche passano dalla tua parte per qualche secondo; i giocatori restano imbambolati
-- e da loro salta fuori uno zombie piccolo che combatte per te.
return function(G, S)
	local GREEN = Color3.fromRGB(120, 190, 90)
	local SICK = Color3.fromRGB(150, 255, 120)
	local UP = Vector3.new(0, 1, 0)

	local function fxOf(item)
		local t = {}
		for key, v in pairs(item.fx or {}) do
			if key ~= "shock" and key ~= "explode" and key ~= "earth" then
				t[key] = v
			end
		end
		return t
	end

	-- diventa verdolino per qualche secondo
	local function greenify(o, secs)
		if not (o.model and o.model.Parent) then
			return
		end
		local hl = Instance.new("Highlight")
		hl.Name = "Zombificato"
		hl.FillColor = SICK
		hl.FillTransparency = 0.45
		hl.OutlineColor = GREEN
		hl.OutlineTransparency = 0.3
		hl.Parent = o.model
		S.remove(hl, secs)
	end

	local function infect(me, o, rec)
		rec.infected = rec.infected or {}
		local now = G.now()
		if (rec.infected[o] or 0) > now then
			return
		end
		rec.infected[o] = now + 6
		greenify(o, 4)
		if o.isNpc and not o.isFighter and not o.boss and not o.isBuild then
			-- una creatura nemica combatte per te per 4 s
			local old = o.team
			o.team = me.team
			o.target = nil
			S.say(o.model, "GRRR... AMICI!", SICK, 1.2)
			G.after(4, function()
				if o.team == me.team then
					o.team = old
				end
			end, "zombie amico")
			return
		end
		-- un giocatore: resta imbambolato e ne esce uno zombie piccolo
		S.status(o, "charm", 2, 1, me)
		S.status(o, "slow", 3, 0.5, me)
		S.say(G.pos(o) + UP * 3, "CERVELLI...?", SICK, 1.2)
		local own = S.owner(rec)
		rec.minis = rec.minis or 0
		if own and own.alive and rec.minis < 2 then
			rec.minis = rec.minis + 1
			local at = S.ground(G.pos(o) + G.flatDir(G.pos(o), G.pos(me)) * 2.5)
			S.fx("uproot", { pos = at, r = 2 })
			local mini = S.summon(own, rec.item, { pos = at, hp = 25, dmg = 3, speed = 10, atk = "bite", life = 6, scale = 0.55, rec = rec })
			if mini and mini.model then
				greenify(mini, 6)
				S.say(mini.model, "BRAAAIN!", SICK, 1)
			end
		end
	end

	-- morso: braccia su, ringhio e avviso 0,6 s, poi uno scatto e il morso sul punto avvisato
	local function bite(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t.alive) then
			return false
		end
		local k = S.mul(rec.item)
		local at = S.ground(G.pos(t))
		S.warn(at, 3, 0.6, GREEN)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(-150), 0, 0), 0.3)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.3)
		S.pose(model, "Jaw", CFrame.Angles(math.rad(30), 0, 0), 0.3)
		S.say(model, "GRAAAH!", GREEN, 0.7)
		S.seq({
			{ 0.6, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				local d = at - me.pos
				local flat = Vector3.new(d.X, 0, d.Z)
				if flat.Magnitude > 2 then
					me.pos = S.ground(me.pos + flat.Unit * math.min(3, flat.Magnitude - 1.5))
				end
				S.fx("bite", { model = model, pos = at + UP })
				local list = G.targets(me.team, at, 2.6)
				S.hit(me, at, 2.6, 6 * k, { fx = fxOf(rec.item), knock = 10, bag = rec })
				for i = 1, #list do
					infect(me, list[i].u, rec)
				end
				S.pose(model, "ArmL", CFrame.Angles(math.rad(-80), 0, 0), 0.3)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-80), 0, 0), 0.3)
				S.pose(model, "Jaw", CFrame.new(), 0.3)
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			local first = rec.units[1]
			rec.life = 11
			rec.expires = G.now() + 11
			if not (u and first and first.model) then
				return
			end
			local p = G.pos(first)
			local dir = G.flatDir(G.pos(u), p)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			-- la mano che spunta dal terreno
			local hp = S.ground(G.pos(u):Lerp(p, 0.6) + side * 2)
			local arm = S.part({ size = Vector3.new(0.6, 2.2, 0.6), color = GREEN, life = 2.2 })
			local palm = S.part({ size = Vector3.new(1, 0.7, 0.45), color = GREEN, life = 2.2 })
			local fingers = {}
			for i = 1, 4 do
				fingers[i] = S.part({ size = Vector3.new(0.2, 0.7, 0.2), color = GREEN, life = 2.2 })
			end
			S.fx("uproot", { pos = hp, r = 2 })
			S.anim(1.9, function(a)
				if not arm.Parent then
					return
				end
				local rise = math.min(1, a * 3.5)
				if a > 0.75 then
					rise = 1 - (a - 0.75) * 4
				end
				local base = CFrame.new(hp + UP * (-2.4 + 2.6 * S.ease.out(math.max(0, rise)))) * CFrame.Angles(0, math.atan2(dir.X, dir.Z), math.sin(a * 20) * 0.15)
				arm.CFrame = base * CFrame.new(0, 1.1, 0)
				palm.CFrame = base * CFrame.new(0, 2.5, 0)
				for i = 1, #fingers do
					local curl = math.sin(a * 18 + i) * 0.5
					fingers[i].CFrame = base * CFrame.new(-0.38 + (i - 1) * 0.25, 2.85, 0) * CFrame.Angles(curl, 0, 0) * CFrame.new(0, 0.35, 0)
				end
			end)
			S.cine(u, {
				title = "ESCONO DALLA TERRA!",
				c = SICK,
				shots = {
					{ from = hp - dir * 3.5 + UP * 1.2, at = hp + UP * 1.2, t = 0.9, fov = 45 },
					{ from = G.pos(u) - dir * 3 + UP * 3, at = p + UP * 2, t = 1.1, fov = 65 },
				},
			})
			-- gli zombie escono da terra barcollando
			for i, me in ipairs(rec.units) do
				local h = me.height or 4
				local speed = me.speed
				me.speed = 0
				me.hover = -h
				-- sottoterra non attacca
				me.cool = G.now() + 1.8
				if me.special then
					me.special.next = G.now() + 2
				end
				G.after(0.5 + i * 0.15, function()
					if not me.alive then
						return
					end
					S.fx("uproot", { pos = me.pos, r = 2.5 })
					S.anim(0.9, function(a)
						if me.alive then
							me.hover = -h * (1 - S.ease.out(a)) + math.sin(a * 30) * 0.1
						end
					end, function()
						if me.alive then
							me.hover = 0
							me.speed = speed
							S.say(me.model, i == 1 and "CERVEEELLI..." or "GRUUUH...", GREEN, 1.4)
						end
					end)
				end, "zombie esce")
			end
		end,
		onUnit = function(u, rec)
			S.pose(u.model, "ArmL", CFrame.Angles(math.rad(-80), 0, 0), 0.4)
			S.pose(u.model, "ArmR", CFrame.Angles(math.rad(-80), 0, 0), 0.4)
			u.special = {
				every = 3.5,
				range = 7,
				pause = 1.2,
				fn = function(me, t)
					return bite(me, t, rec)
				end,
			}
		end,
	}
end
