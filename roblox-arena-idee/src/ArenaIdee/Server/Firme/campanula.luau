-- CAMPANULA (stella Q, aura): le campanelline del prato suonano tutte insieme e stordiscono, come sempre.
-- In piu' da te al nemico spunta un SENTIERO di campanule viola, e in fondo, proprio sopra di lui, ne
-- cresce una gigante (il cerchio avvisa). Poi arriva la brezza: corre lungo il sentiero e fa dondolare le
-- campanule una dopo l'altra, "DLIN! DLIN! DLIN!", sempre piu' vicine... finche' arriva alla campanula
-- gigante, che dondola fortissimo: "DLOOOON!", e l'onda di suono lo lascia stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(140, 100, 230)
	local LEAF = Color3.fromRGB(80, 160, 70)
	local WIND = Color3.fromRGB(210, 235, 255)
	local N = 5

	local function path(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cV = item.colors[1] or VIOLET
		local c = G.fxColor(item.fx, cV)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local dist = (P - A).Magnitude
		local L = 3.4
		local st = { grow = 0, swing = {}, big = 0, on = true }
		local stems, bells = {}, {}
		local spots = {}
		for i = 1, N + 1 do
			local giant = i == N + 1
			spots[i] = giant and P - d * 1.5 or A + d * (3 + math.max(1, dist - 5) * (i - 1) / N)
			local h = giant and 7 or 2.4
			stems[i] = S.part({ size = Vector3.new(0.3, h, 0.3), color = LEAF, mat = "Grass", life = L })
			bells[i] = S.part({ shape = "Ball", size = giant and Vector3.new(3.4, 3, 3.4) or Vector3.new(1.2, 1.1, 1.2), color = cV, life = L })
			st.swing[i] = 0
		end
		S.loop(function(dt, t)
			if not (st.on and bells[1].Parent) then
				return false
			end
			for i = 1, N + 1 do
				local giant = i == N + 1
				local h = (giant and 7 or 2.4) * st.grow
				local Q = spots[i]
				stems[i].Size = Vector3.new(0.3, math.max(0.1, h), 0.3)
				stems[i].CFrame = CFrame.new(Q + UP * h / 2)
				local sw = st.swing[i] * math.sin(t * 18)
				local top = CFrame.new(Q + UP * h) * CFrame.lookAt(Vector3.new(), d) * CFrame.Angles(sw * 0.8, 0, 0)
				-- la campanula pende a testa in giu' dalla cima dello stelo, verso il nemico
				bells[i].CFrame = top * CFrame.new(0, giant and -0.6 or -0.2, giant and -1.6 or -0.5)
			end
			return true
		end, L)
		S.anim(0.4, function(a)
			st.grow = S.ease.back(a)
		end)
		S.say(A + UP * 6, "SENTI LA BREZZA?", WIND, 0.8)
		local lane = S.part({ size = Vector3.new(2.2, 0.15, math.max(1, dist - 2)), color = c, neon = true, transp = 0.5, life = 1.3 })
		lane.CFrame = CFrame.lookAt(A + d * (dist / 2) + UP * 0.1, A + d * (dist / 2 + 1) + UP * 0.1)
		S.warn(P, 4.5, 1.6, c)
		local seen = {}
		for i = 1, N do
			G.after(0.55 + i * 0.16, function()
				st.swing[i] = 1
				local Q = spots[i]
				S.show("label", Q + UP * 4, { tx = "DLIN!", c = cV, size = 0.6 + i * 0.08 })
				S.show("smoke", Q + UP * 1.5, { c = WIND, n = 2, r = 1 })
				if u.alive then
					S.sweep(u, Q - d * 1.5, Q + d * 1.5, 1.8, 1.5 * k, { knock = 4, fx = item.fx, bag = bag }, seen)
				end
				G.after(0.5, function()
					st.swing[i] = 0.2
				end, "campanula calma")
			end, "campanula brezza")
		end
		S.seq({
			{ 1.6, function()
				st.swing[N + 1] = 1
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "DLOOOON!", c = cV, size = 1.4 })
				S.show("ring", P + UP * 2, { c = cV, r = 5, n = 3 })
				S.shake(P, 1)
				S.hit(u, P, 4.5, 9 * k, { knock = 14, stun = 1, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				st.on = false
				for i = 1, N + 1 do
					S.fade(stems[i], 0.4)
					S.fade(bells[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				path(ps, item)
			end, "campanula")
		end,
	}
end
