-- SOSIA (stella F, evocazione): il tuo gemello CATTIVO (coi baffetti finti) si butta sui nemici come
-- sempre. Ogni tanto corre davanti a uno di loro, fra i due compare la cornice di uno specchio e lui fa il
-- RIFLESSO: copia ogni passo del nemico al contrario ("FACCIO COME TE!"). Poi la cornice sparisce, sotto
-- il nemico si accende il cerchio e il gemello alza la mano: "BATTI CINQUE!"... ed e' uno schiaffo: "CIAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local EVIL = Color3.fromRGB(170, 60, 220)
	local BLACK = Color3.fromRGB(25, 25, 30)

	local function mirror(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, EVIL)
		local cs = item.colors[1] or SILVER
		S.hold(me, 3)
		local tp0 = G.pos(t)
		local toMe = G.flatDir(tp0, me.pos)
		if toMe.Magnitude < 0.5 then
			toMe = -me.facing
		end
		-- piano dello specchio a 3 studs dal nemico; il gemello sta dall'altra parte
		local M = S.ground(tp0 + toMe * 3)
		local n = toMe
		local side = Vector3.new(-n.Z, 0, n.X)
		local stand = M + n * 3
		local from = me.pos
		S.say(model, "IO SONO TE!", c, 0.6)
		S.anim(0.35, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(stand, S.ease.out(a)))
				me.facing = -n
			end
		end)
		-- la cornice dello specchio (quattro sbarre d'argento) e i baffetti finti
		local bars = {}
		local fc = CFrame.lookAt(M + UP * 3, M + UP * 3 + n)
		local dims = { { 0, 3, 3.6, 0.3 }, { 0, -3, 3.6, 0.3 }, { -1.8, 0, 0.3, 6.3 }, { 1.8, 0, 0.3, 6.3 } }
		for i = 1, 4 do
			local d = dims[i]
			bars[i] = S.part({ size = Vector3.new(d[3], d[4], 0.3), cf = fc * CFrame.new(d[1], d[2], 0), color = cs, mat = "Metal", life = 1.8 })
		end
		local glass = S.part({ size = Vector3.new(3.3, 5.7, 0.1), cf = fc, color = Color3.fromRGB(180, 220, 255), transp = 0.8, life = 1.8 })
		local stache = S.part({ size = Vector3.new(1.1, 0.2, 0.2), color = BLACK, life = 3 })
		S.show("sparkle", glass, { c = cs, n = 6 })
		-- riflesso: la posizione del nemico specchiata rispetto al vetro
		S.loop(function(dt, tt)
			if tt > 2.9 or not (me.alive and model.Parent) then
				S.remove(stache)
				return false
			end
			stache.CFrame = S.cf(model) * CFrame.new(0, (me.height or 5) * 0.78, -0.75)
			if tt > 0.4 and tt < 1.6 and t.alive then
				local e = G.pos(t)
				local d = (e - M):Dot(n)
				local r = e - n * (2 * d)
				-- resta dalla sua parte del vetro
				local back = (r - M):Dot(n)
				if back < 1.5 then
					r = r + n * (1.5 - back)
				end
				me.pos = S.ground(Vector3.new(r.X, me.pos.Y, r.Z))
				local tf = t.root and t.root.CFrame.LookVector or -n
				tf = Vector3.new(tf.X, 0, tf.Z)
				local mf = tf - n * (2 * tf:Dot(n))
				me.facing = mf.Magnitude > 0.1 and mf.Unit or -n
			end
			return true
		end, 3)
		S.seq({
			{ 0.45, function()
				if model.Parent then
					S.say(model, "FACCIO COME TE!", c, 1)
					S.pose(model, "ArmL", CFrame.Angles(0, 0, math.rad(-60)), 0.2)
				end
				if t.alive then
					S.say(t.model, "CHI E' QUELLO?", Color3.new(1, 1, 1), 0.9)
				end
			end },
			{ 1.6, function()
				for i = 1, 4 do
					S.fade(bars[i], 0.25)
				end
				S.fade(glass, 0.25)
				if not (me.alive and t.alive and S.alive(rec)) then
					return
				end
				-- il cerchio resta dove si trova adesso il nemico
				local tp = S.ground(G.pos(t))
				me.facing = G.flatDir(me.pos, tp)
				S.warn(tp, 3.5, 0.6, c)
				S.pose(model, "ArmL", CFrame.new(), 0.15)
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.2)
				S.say(model, "BATTI CINQUE!", c, 0.6)
				S.seq({ { 0.6, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.pose(model, "ArmR", CFrame.Angles(math.rad(-60), 0, 0), 0.08)
					S.show("label", tp + UP * 4, { tx = "CIAF!", c = c, size = 1.2 })
					S.hit(me, tp, 3.5, 8 * k, { knock = 40, up = 8, stun = 0.5, fx = item.fx, bag = rec })
				end } })
			end },
			{ 2.6, function()
				if model.Parent then
					S.pose(model, "ArmR", CFrame.new(), 0.2)
					S.say(model, "MUAHAH!", c, 0.6)
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local m = rec.units and rec.units[1] and rec.units[1].model
			if m then
				S.say(m, "SONO IL TUO GEMELLO... CATTIVO!", EVIL, 1.2)
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.9,
				next = G.now() + 0.3,
				fn = function(me, t)
					return mirror(me, t, rec)
				end,
			}
		end,
	}
end
