-- CAMPANACCIO (stella I, summon): la mandria arriva al galoppo come sempre. Ogni tanto la mucca in testa
-- da' una zuccata al suo campanaccio, che vola e si aggancia al collo del nemico: "DLIN DLON!". Le mucche
-- si girano tutte verso il suono ("MUU?" "IL CAPO!"), a terra si accendono le loro corsie e il cerchio
-- (l'avviso)... e corrono tutte insieme dal nuovo "capo mandria", da tre lati. Alla fine il campanaccio cade.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(205, 160, 60)
	local STRAP = Color3.fromRGB(120, 70, 40)
	local CREAM = Color3.fromRGB(255, 245, 225)

	local function bell(me, t, rec)
		if rec.dlin or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, BRASS)
		rec.dlin = true
		local herd = {}
		for i = 1, #rec.units do
			local o = rec.units[i]
			if o.alive and o.model and o.model.Parent then
				herd[#herd + 1] = o
				S.hold(o, 2.4)
			end
		end
		local cb = S.prop("bell", "cowbell", { item.colors[1] or BRASS, STRAP, STRAP }, 1.6)
		S.remove(cb, 2.6)
		local st = { on = false }
		S.say(me.model, "MUUU... DLIN!", CREAM, 0.7)
		S.fly(cb, G.pos(me) + UP * 3, G.pos(t) + UP * 2, 0.5, 5, function()
			st.on = true
		end)
		-- il campanaccio dondola al collo del nemico
		S.loop(function(dt, tt)
			if not cb.Parent or tt > 2 then
				return false
			end
			if st.on and t.alive then
				S.place(cb, CFrame.new(G.pos(t) + UP * 1.2) * CFrame.Angles(0, 0, math.sin(tt * 18) * 0.5))
			end
			return true
		end, 2.1)
		local P
		S.seq({
			-- DLIN DLON: le mucche si girano, corsie e cerchio
			{ 0.5, function()
				if not (S.alive(rec) and t.alive) then
					return
				end
				P = S.ground(G.pos(t))
				S.show("label", P + UP * 6, { tx = "DLIN DLON!", c = c, size = 1 })
				S.show("ring", P + UP * 2, { c = c, r = 6, dur = 0.6 })
				S.warn(P, 3, 0.85, c)
				for i = 1, #herd do
					local o = herd[i]
					if o.alive then
						o.facing = G.flatDir(o.pos, P)
						S.say(o.model, (i == 1) and "IL CAPO!" or "MUU?", CREAM, 0.7)
						S.fx("line", { c = c, from = S.ground(o.pos) + UP * 0.2, to = P + UP * 0.2, w = 0.5 })
					end
				end
			end },
			-- tutte insieme dal capo mandria
			{ 1.35, function()
				if not (S.alive(rec) and P) then
					return
				end
				for i = 1, #herd do
					local o = herd[i]
					G.after((i - 1) * 0.12, function()
						if not (o.alive and S.alive(rec)) then
							return
						end
						local from = S.ground(o.pos)
						local dd = G.flatDir(from, P)
						local to = P + dd * 3
						local seen, last = {}, from + UP * 2
						S.anim(0.35, function(a)
							if not o.alive then
								return
							end
							o.pos = S.ground(from:Lerp(to, a))
							o.facing = dd
							local p = o.pos + UP * 2
							S.sweep(o, last, p, 2.4, 5 * k, { knock = 26, fx = item.fx, bag = rec }, seen)
							last = p
						end)
					end, "campanaccio carica")
				end
				S.show("label", P + UP * 7, { tx = "MUUUUU!", c = CREAM, size = 1.2 })
			end },
			-- il campanaccio cade
			{ 2.0, function()
				st.on = false
				if cb.Parent then
					local from = S.cf(cb).Position
					S.fly(cb, from, S.ground(from) + UP * 0.3, 0.3, 1)
					S.say(from, "DLONG!", c, 0.6)
					S.fade(cb, 0.5)
				end
			end },
			{ 2.5, function()
				rec.dlin = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 40,
				pause = 2.4,
				next = G.now() + 0.3,
				fn = function(me, t)
					return bell(me, t, rec)
				end,
			}
		end,
	}
end
