-- HOVERBOARD (stella D): la tavola fluttuante carica i nemici come sempre. In piu' fa una serie di
-- trick ("OLLIE!", "360!", "KICKFLIP!"): se sei vicino ci sali sopra. A ogni piroetta lascia a terra un
-- anello di luce (prima lampeggia il cerchio) che si allarga e spinge via chi c'e' dentro. Finale:
-- sale altissima girando, il cerchio grande si accende sotto il nemico e atterra "TADAA!" con un'onda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NEON = Color3.fromRGB(80, 200, 255)
	local PINK = Color3.fromRGB(255, 90, 200)
	local NAMES = { "OLLIE!", "360!", "KICKFLIP!" }

	local function rotate(v, ang)
		local c, s = math.cos(ang), math.sin(ang)
		return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
	end

	local function tricks(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local c = G.fxColor(item.fx, cols[2] or NEON)
		local c2 = cols[1] or PINK
		S.hold(me, 4)
		local o = S.owner(rec)
		local riding = o and o.alive and (G.pos(o) - me.pos).Magnitude < 14
		if riding then
			S.ride(o, model, 3.6)
			S.say(model, "SALI!", c, 0.7)
		end
		-- tre trick, ognuno con il suo anello di luce
		for i = 1, 3 do
			local t0 = (i - 1) * 0.75
			S.seq({ { t0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local a0 = me.pos
				local goal = t.alive and G.pos(t) or (a0 + me.facing * 5)
				local d = Vector3.new(goal.X - a0.X, 0, goal.Z - a0.Z)
				local step = d.Magnitude > 6 and d.Unit * 5 or Vector3.new()
				local b0 = S.ground(a0 + step)
				local f0 = me.facing
				S.warn(b0, 6, 0.6, c)
				S.show("label", b0 + UP * 5, { tx = NAMES[i], c = c2 })
				S.anim(0.6, function(a)
					if me.alive then
						me.pos = a0:Lerp(b0, a)
						me.hover = 1.5 + 3 * math.sin(a * math.pi)
						me.facing = rotate(f0, a * math.pi * 2)
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					me.facing = f0
					S.show("ring", b0, { c = c, r = 6, dur = 0.5 })
					S.show("sparkle", b0 + UP, { c = c2, n = 6 })
					S.hit(me, b0, 6, 4 * k, { knock = 45, up = 12, fx = item.fx, bag = rec })
				end)
			end } })
		end
		-- finale: capriola altissima e atterraggio sul nemico
		S.seq({ { 2.3, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local a0 = me.pos
			local land = S.ground(t.alive and G.pos(t) or (a0 + me.facing * 8))
			local f0 = me.facing
			S.warn(land, 9, 0.9, c2)
			S.say(model, "GUARDA QUA!", c2, 0.8)
			S.anim(0.9, function(a)
				if me.alive then
					me.pos = a0:Lerp(land, S.ease.inOut(a))
					me.hover = 1.5 + 14 * math.sin(a * math.pi)
					me.facing = rotate(f0, a * math.pi * 4)
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				me.facing = f0
				me.hover = 0
				S.show("label", land + UP * 6, { tx = "TADAA!", c = c2 })
				S.show("confetti", land + UP * 3, { c = c, c2 = c2 })
				S.fx("quake", { pos = land, r = 9 })
				S.show("ring", land, { c = c2, r = 9, dur = 0.6 })
				S.hit(me, land, 9, 8 * k, { knock = 55, up = 35, fx = item.fx, bag = rec })
				if riding then
					S.unride(o)
				end
				S.release(me)
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 26,
				pause = 3.6,
				next = G.now() + 0.8,
				fn = function(me, t)
					return tricks(me, t, rec)
				end,
			}
		end,
	}
end
