-- NAVE PIRATA (stella A): la nave emerge dal terreno come dal mare, fra onde finte che la seguono mentre
-- naviga sul prato (cinematica). Poi a turno: si mette di fianco e spara una bordata di quattro cannoni
-- sulle zone segnate, oppure lancia l'ancora che aggancia un nemico e lo trascina fino a bordo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(60, 140, 230)
	local FOAM = Color3.fromRGB(220, 240, 255)
	local IRON = Color3.fromRGB(60, 60, 65)

	local function live(rec, me)
		return S.alive(rec) and me.alive and me.model and me.model.Parent
	end

	-- onde finte attorno alla nave, che la seguono
	local function waves(rec, me)
		local h = math.clamp(me.height or 4, 2, 20)
		local r = (me.radius or 2) * 2.4 + 3
		local w1 = S.part({ shape = "Cylinder", size = Vector3.new(0.2, r * 2, r * 2), color = SEA, mat = "Glass", transp = 0.35 })
		local w2 = S.part({ shape = "Cylinder", size = Vector3.new(0.25, r * 1.4, r * 1.4), color = FOAM, transp = 0.5 })
		rec.waves = { w1, w2 }
		local splashAt = 0
		S.loop(function(dt, t)
			if not (S.alive(rec) and me.alive) then
				S.fade(w1, 0.4)
				S.fade(w2, 0.4)
				return false
			end
			local g = S.ground(me.pos)
			local bob = math.sin(t * 2.5) * 0.15
			w1.CFrame = CFrame.new(g + UP * (0.1 + bob)) * CFrame.Angles(0, t * 0.3, math.pi / 2)
			local s = 1 + math.sin(t * 3) * 0.08
			w2.Size = Vector3.new(0.25, r * 1.4 * s, r * 1.4 * s)
			w2.CFrame = CFrame.new(g + UP * (0.18 - bob)) * CFrame.Angles(0, -t * 0.5, math.pi / 2)
			if t >= splashAt and (me.lastSpeed or 0) > 1 then
				splashAt = t + 0.8
				S.fx("poof", { pos = g + (me.facing or UP) * r * 0.8, r = 2, c = FOAM })
			end
			return true
		end, 30)
	end

	local function emerge(rec, me, withCine)
		local u = S.owner(rec)
		local p = me.pos
		local h = math.clamp(me.height or 4, 2, 20)
		local speed = me.speed
		me.speed = 0
		me.hover = -(h + 2)
		me.cool = G.now() + 2.2
		if me.special then
			me.special.next = G.now() + 2.6
		end
		waves(rec, me)
		S.fx("geyser", { pos = p, r = (me.radius or 2) * 2, c = SEA })
		if withCine and u then
			local toward = G.flatDir(p, G.pos(u))
			local side = Vector3.new(-toward.Z, 0, toward.X)
			S.cine(u, {
				title = "NAVE IN VISTA!",
				c = Color3.fromRGB(255, 220, 120),
				shots = {
					{ from = p + toward * h * 3 + side * h * 1.5 + UP * 1, at = p + UP * h * 0.5, t = 1.2, fov = 55 },
					{ from = p + toward * h * 2 - side * h * 2 + UP * h * 1.5, at = p + UP * h * 0.6, t = 0.9, fov = 60 },
				},
			})
		end
		S.anim(1.2, function(a)
			if me.alive then
				me.hover = -(h + 2) * (1 - S.ease.back(a)) + math.sin(a * 12) * 0.2 * (1 - a)
			end
		end, function()
			if not me.alive then
				return
			end
			me.hover = 0
			me.speed = speed
			S.fx("poof", { pos = p, r = h, c = FOAM })
			if me.model then
				S.say(me.model, "AHOY!", Color3.fromRGB(255, 230, 150), 1)
			end
		end)
	end

	-- bordata: la nave si mette di fianco, quattro zone segnate, quattro palle a raffica
	local function broadside(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 4, 2, 20)
		local tp = S.ground(G.pos(t))
		local toT = G.flatDir(me.pos, tp)
		local along = Vector3.new(-toT.Z, 0, toT.X)
		me.facing = along
		local speed = me.speed
		me.speed = 0
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 160, 60))
		S.say(me.model, "FUOCO!", c, 0.8)
		for i = 1, 4 do
			local off = (i - 2.5) * 4
			local spot = S.ground(tp + along * off)
			S.warn(spot, 3.5, 1.0, c)
			S.seq({
				{ 0.45 + i * 0.12, function()
					if not live(rec, me) then
						return
					end
					local gun = me.pos + along * (off * 0.4) + toT * ((me.radius or 2) + 0.5) + UP * h * 0.45
					S.fx("muzzle", { pos = gun, c = Color3.fromRGB(255, 220, 140) })
					S.fx("poof", { pos = gun, r = 1.5, c = Color3.fromRGB(200, 200, 200) })
					local ball = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = IRON, mat = "Metal", life = 1.5 })
					S.fly(ball, gun, spot + UP * 0.5, 0.5, 4, function()
						S.remove(ball)
						S.fx("boom", { pos = spot, r = 3.5, c = c })
						S.hit(me, spot, 3.5, 5 * k, { knock = 35, fx = item.fx, bag = rec })
					end)
				end },
			})
		end
		S.seq({
			{ 0.7, function()
				if me.model and me.model.Parent then
					S.say(me.model, "BUM! BUM!", Color3.new(1, 1, 1), 0.8)
				end
			end },
			{ 1.6, function()
				me.speed = speed
			end },
		})
		return true
	end

	-- ancora: avviso 0,6 s, aggancia il primo che trova e lo trascina verso la nave
	local function anchor(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 4, 2, 20)
		local spot = S.ground(G.pos(t))
		local from = me.pos + UP * h * 0.6
		local speed = me.speed
		me.speed = 0
		S.warn(spot, 3, 0.6, Color3.fromRGB(255, 80, 60))
		S.say(me.model, "ANCORA!", Color3.fromRGB(255, 230, 150), 0.8)
		local hook = S.prop("hook", "anchor", { IRON, IRON }, 2.4)
		S.place(hook, CFrame.new(from))
		S.fly(hook, from, spot + UP * 0.5, 0.6, 6, function()
			if not live(rec, me) then
				S.fade(hook, 0.3)
				me.speed = speed
				return
			end
			S.fx("thud", { pos = spot, r = 3 })
			local n, list = S.hit(me, spot, 3, 6 * k, { knock = 0, fx = item.fx, bag = rec })
			local o = list[1] and list[1].u
			if not o then
				S.say(spot + UP * 2, "CLANG!", Color3.new(1, 1, 1), 0.6)
				S.fade(hook, 0.6)
				me.speed = speed
				return
			end
			S.status(o, "grab", 1.2, 1, me)
			S.say(G.pos(o) + UP * 3, "PESCATO CON L'ANCORA!", Color3.fromRGB(255, 230, 150), 1)
			S.fx("grapple", { model = me.model, to = G.pos(o), c = IRON })
			local lineAt = 0
			S.anim(1.0, function(a, dt)
				if not (o.alive and me.alive) then
					return
				end
				local to = me.pos - G.pos(o)
				local flat = Vector3.new(to.X, 0, to.Z)
				if flat.Magnitude > (me.radius or 2) + 3 then
					G.pull(o, flat.Unit * math.min(flat.Magnitude, 22 * dt))
				end
				if hook.Parent then
					S.place(hook, CFrame.new(G.pos(o) + UP * 0.5))
				end
				if a >= lineAt then
					lineAt = lineAt + 0.35
					S.fx("line", { from = me.pos + UP * h * 0.6, to = G.pos(o), c = IRON, w = 0.2 })
				end
			end, function()
				if hook.Parent then
					S.fade(hook, 0.4)
				end
				me.speed = speed
			end)
		end, 2)
		return true
	end

	return {
		onSpawn = function(rec)
			for i, me in ipairs(rec.units) do
				if me.alive and me.model then
					emerge(rec, me, i == 1)
				end
			end
		end,
		onUnit = function(u, rec)
			local n = 0
			u.special = {
				every = 4.5,
				range = 30,
				pause = 1.8,
				next = G.now() + 2.6,
				fn = function(me, t)
					if not live(rec, me) then
						return false
					end
					n = n + 1
					if n % 2 == 1 then
						return broadside(me, t, rec)
					end
					return anchor(me, t, rec)
				end,
			}
		end,
		onEnd = function(rec)
			if rec.waves then
				for i = 1, #rec.waves do
					S.remove(rec.waves[i])
				end
			end
		end,
	}
end
