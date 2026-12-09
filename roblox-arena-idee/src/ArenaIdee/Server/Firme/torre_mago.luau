-- TORRE DEL MAGO (stella H, costruzione): la torre piomba dal cielo e lancia incantesimi come sempre. Mentre
-- scende, attorno alla punta si accendono TRE LUNE colorate che le girano intorno sempre piu' veloci ("TRE
-- LUNE... IN FILA!"). Sotto il nemico si accende il cerchio viola, le lune si mettono in fila verso di lui
-- ("ALLINEAMENTO!") e dalla torre parte un raggio a tre colori che le attraversa: lo colpisce e lo confonde.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DEF = { Color3.fromRGB(170, 80, 255), Color3.fromRGB(80, 230, 140), Color3.fromRGB(80, 200, 255) }

	local function spell(rec, me)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me and me.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local th = math.clamp((me.height or 12) * 0.85, 6, 26)
		local function where()
			local m = me.model
			if m and m.Parent then
				return S.cf(m).Position + UP * th
			end
			return G.pos(me) + UP * th
		end
		local top = where()
		local cols = {}
		local moons = {}
		for i = 1, 3 do
			cols[i] = item.colors[i] or DEF[i]
			moons[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cols[i], neon = true, life = 2.6, cf = CFrame.new(top) })
		end
		S.say(moons[1], "TRE LUNE... IN FILA!", cols[1], 0.9)
		local st = { line = 0, P = nil, d = Vector3.new(0, 0, -1) }
		S.loop(function(dt, t)
			if not moons[1].Parent then
				return false
			end
			top = where()
			for i = 1, 3 do
				local a = t * (3 + t * 4) + i * math.pi * 2 / 3
				local orbit = top + Vector3.new(math.cos(a) * 3.5, math.sin(a * 0.5 + i) * 0.8, math.sin(a) * 3.5)
				local lined = top + st.d * (2 + i * 2.5)
				moons[i].CFrame = CFrame.new(orbit:Lerp(lined, st.line))
			end
			return true
		end, 2.7)
		S.seq({
			{ 0.6, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local e = S.enemy(me, 60)
				if not e then
					return
				end
				st.P = S.ground(G.pos(e))
				st.d = (st.P + UP * 1.5 - top).Unit
				S.warn(st.P, 4.5, 0.9, cols[1])
				S.anim(0.6, function(a)
					st.line = S.ease.inOut(a)
				end)
			end },
			{ 1.2, function()
				if st.P and S.alive(rec) then
					S.show("label", top + UP * 3, { tx = "ALLINEAMENTO!", c = cols[2], size = 1.1 })
				end
			end },
			{ 1.5, function()
				if not (st.P and S.alive(rec) and me.alive) then
					return
				end
				local to = st.P + UP * 1.5
				S.fx("line", { big = true, c = cols[1], from = top, to = to, w = 1.4 })
				S.fx("line", { c = cols[2], from = top + UP * 0.4, to = to, w = 0.8 })
				S.fx("line", { c = cols[3], from = top - UP * 0.4, to = to, w = 0.5 })
				S.fx("beamhit", { c = cols[3], pos = to })
				local _, list = S.hit(u, st.P, 4.5, 11 * k, { knock = 25, up = 8, fx = item.fx, bag = rec })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 2.5, 1, u)
					S.show("glyphs", G.pos(list[i].u) + UP * 4, { tx = "?!", c = cols[1], n = 5, mode = "spin" })
				end
				S.show("ring", st.P, { c = cols[1], c2 = cols[3], r = 5, n = 2 })
				for i = 1, 3 do
					S.fade(moons[i], 0.5)
				end
			end },
		})
	end

	return {
		-- primo incantesimo mentre la torre scende dal cielo, il secondo dopo l'atterraggio
		onUnit = function(me, rec)
			G.after(0.1, function()
				spell(rec, me)
			end, "torre mago")
		end,
		onLand = function(rec, me)
			G.after(5, function()
				spell(rec, me)
			end, "torre mago")
		end,
	}
end
