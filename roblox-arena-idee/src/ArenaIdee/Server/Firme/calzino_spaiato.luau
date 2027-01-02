-- CALZINO SPAIATO (stella E, evocazione): il calzino solitario saltella qua e la' cercando il suo gemello
-- e annusa i nemici ("SNIFF... SEI TU, GEMELLO?"). Sceglie quello con piu' vita: sopra di lui compare
-- "!" e a terra il cerchio rosa (0,6 s). Poi il calzino gli salta in faccia e ci resta attaccato 2 s:
-- quello non vede niente (schermo rosa, gira a vuoto). Poi si stacca ("PFUI, NON SEI TU!") e salta su
-- un altro nemico, se c'e'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 190)

	local function richest(me, range, skip)
		local list = S.targets(me.team, me.pos, range)
		local best, hp = nil, -1
		for i = 1, #list do
			local v = list[i].u
			local h = G.getHp(v) or 0
			if v ~= skip and h > hp then
				best, hp = v, h
			end
		end
		return best
	end

	local function leap(me, v, rec, hops)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local P = S.ground(G.pos(v))
		S.warn(P, 2.6, 0.6, c)
		S.show("label", v, { tx = "!", c = c })
		G.after(0.6, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			local from = me.pos
			S.anim(0.3, function(a)
				if me.alive then
					me.pos = S.ground(from:Lerp(P, a))
					me.hover = 5 * 4 * a * (1 - a) + a * 3
				end
			end, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				if not (v.alive and (G.pos(v) - P).Magnitude < 4) then
					me.hover = 0
					S.say(me.model, "MANCATO...", c, 0.7)
					return
				end
				S.hitOne(me, v, 5 * k, { knock = 0, fx = item.fx, bag = rec })
				S.status(v, "confuse", 2, 1, me)
				S.show("tint", v, { c = PINK, dur = 2 })
				S.show("label", v, { tx = "IO NON HO UN GEMELLO!", c = PINK })
				-- resta attaccato alla faccia
				S.loop(function(dt, t)
					if not (S.alive(rec) and me.alive and v.alive) or t > 2 then
						if me.alive then
							me.hover = 0
							S.say(me.model, "PFUI, NON SEI TU!", c, 0.9)
							S.fx("poof", { pos = me.pos, r = 2, c = c })
							local nxt = hops < 2 and richest(me, 20, v)
							if nxt and S.alive(rec) then
								leap(me, nxt, rec, hops + 1)
							end
						end
						return false
					end
					me.pos = S.ground(G.pos(v)) + G.flatDir(G.pos(v), G.pos(S.owner(rec) or v)) * 0.6
					me.hover = (v.height or 5) * 0.75
					return true
				end, 2.3)
			end)
		end, "calzino")
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.5,
				fn = function(me, t)
					if not (S.alive(rec) and t and t.alive) then
						return false
					end
					local v = richest(me, 30) or t
					S.hold(me, 3.6)
					S.say(me.model, "SNIFF... SEI TU, GEMELLO?", PINK, 1)
					-- saltelli mentre annusa
					S.anim(0.5, function(a)
						if me.alive then
							me.hover = math.abs(math.sin(a * math.pi * 3)) * 1.2
						end
					end)
					leap(me, v, rec, 1)
					return true
				end,
			}
		end,
	}
end
