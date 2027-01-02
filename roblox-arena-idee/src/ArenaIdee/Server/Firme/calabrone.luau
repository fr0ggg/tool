-- CALABRONE (stella H, summon): i calabroni grossi pungono forte come sempre, ma ogni tanto fanno la
-- TENAGLIA: si mettono ai due lati del nemico, tra loro si tende una riga arancione che passa su di lui
-- (l'avviso) e "ZZZAC!" si scambiano di posto incrociandosi a tutta velocita'. Poi si spostano di un
-- quarto di giro, nuova riga... secondo incrocio a X, e chi ci finisce in mezzo resta frastornato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)

	local function pincer(me, t, rec)
		if me.tenaglia or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or ORANGE)
		-- il compagno libero (se c'e') fa l'altra meta' della tenaglia
		local mate = nil
		for i = 1, #rec.units do
			local o = rec.units[i]
			if o ~= me and o.alive and o.model and o.model.Parent and not o.tenaglia then
				mate = o
				break
			end
		end
		local team = { me, mate }
		for i = 1, 2 do
			if team[i] then
				team[i].tenaglia = true
				S.hold(team[i], 2.7)
			end
		end
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local axes = { Vector3.new(-d.Z, 0, d.X), d }
		local R = 7
		local function fly(b, to, time, hov)
			local from, h0 = b.pos, b.hover or 0
			S.anim(time, function(a)
				if b.alive then
					b.pos = from:Lerp(to, a)
					b.hover = h0 + (hov - h0) * a
					b.facing = G.flatDir(b.pos, P)
				end
			end)
		end
		S.say(me.model, "BZZ... TENAGLIA!", c, 0.8)
		for pass = 1, 2 do
			local ax = axes[pass]
			local t0 = (pass - 1) * 1.15
			S.seq({
				-- ai due lati del nemico + riga d'avviso
				{ t0, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					fly(me, P + ax * R, 0.4, 2)
					if mate and mate.alive then
						fly(mate, P - ax * R, 0.4, 2)
					end
					S.fx("line", { c = c, from = P + ax * R + UP * 0.2, to = P - ax * R + UP * 0.2, w = 0.6 })
					S.warn(P, 2.6, 0.7, c)
				end },
				-- ZZZAC! si incrociano
				{ t0 + 0.75, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					local seen = {}
					local A, B = P + ax * R + UP * 2, P - ax * R + UP * 2
					S.show("label", P + UP * 5, { tx = (pass == 1) and "ZZZAC!" or "INCROCIO!", c = c, size = 1.1 })
					local last = A
					S.anim(0.2, function(a)
						local p = A:Lerp(B, a)
						S.sweep(me, last, p, 1.8, 5 * k, { knock = 12, fx = item.fx, bag = rec }, seen)
						last = p
					end, function()
						if pass == 2 and seen[t] and t.alive then
							S.status(t, "confuse", 1.2, 1, me)
							S.show("glyphs", t, { tx = "?!", c = c, n = 4 })
						end
					end)
					fly(me, P - ax * R, 0.2, 2)
					if mate and mate.alive then
						fly(mate, P + ax * R, 0.2, 2)
					end
				end },
			})
		end
		G.after(2.6, function()
			for i = 1, 2 do
				local b = team[i]
				if b then
					b.tenaglia = nil
				end
			end
		end, "calabrone")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec.calN = (rec.calN or 0) + 1
			u.special = {
				every = 7,
				range = 35,
				pause = 2.4,
				next = G.now() + 0.4 + (rec.calN - 1) * 3.5,
				fn = function(me, t)
					return pincer(me, t, rec)
				end,
			}
		end,
	}
end
