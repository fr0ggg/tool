-- NUGOLO DI MOSCERINI (stella N, force): il vortice di moscerini che trascina resta. Al primo colpo e poi
-- ogni quattro i moscerini si radunano sopra il nemico e, puntino dopo puntino, disegnano nell'aria una
-- gigantesca PALETTA ACCHIAPPAMOSCHE ("INDOVINA COSA SIAMO?", il cerchio e' l'avviso). "SCIAF!": la paletta
-- fatta di moscerini lo schiaccia, poi si sfalda di nuovo in una nuvoletta che gli ronza attorno e lo confonde.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GNAT = Color3.fromRGB(45, 45, 50)

	local function swatter(ps, item)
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
		local cG = item.colors[1] or GNAT
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 120, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local s = Vector3.new(-d.Z, 0, d.X)
		local H = P - d * 7 + UP * 0.8 -- cerniera: il fondo del manico
		local L = 3
		-- puntini: griglia della paletta (5 x 4) + manico (6)
		local dots = {}
		for row = 1, 5 do
			for col = 1, 4 do
				dots[#dots + 1] = { along = 4.6 + row * 0.95, across = (col - 2.5) * 1.05 }
			end
		end
		for i = 1, 6 do
			dots[#dots + 1] = { along = i * 0.75, across = 0 }
		end
		for i = 1, #dots do
			local dt = dots[i]
			dt.p = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cG, life = L })
			dt.from = P + UP * (5 + math.random() * 4) + s * (math.random() * 8 - 4) + d * (math.random() * 6 - 3)
		end
		local st = { gather = 0, ang = 0, spread = 0, orbit = 0 }
		S.loop(function(dt, t)
			if not dots[1].p.Parent then
				return false
			end
			local v = UP * math.cos(st.ang) + d * math.sin(st.ang)
			for i = 1, #dots do
				local q = dots[i]
				local buzz = Vector3.new(math.sin(t * 31 + i), math.sin(t * 27 + i * 3), math.cos(t * 29 + i)) * 0.25
				local shape = H + v * q.along + s * q.across
				local pos = q.from:Lerp(shape, st.gather)
				if st.orbit > 0 then
					local a = t * 7 + i * 0.6
					local ring = P + UP * (1.5 + (i % 4) * 0.8) + Vector3.new(math.cos(a), 0, math.sin(a)) * (2 + (i % 3))
					pos = pos:Lerp(ring, st.orbit)
				end
				q.p.CFrame = CFrame.new(pos + buzz * (1 + st.spread * 3))
			end
			return true
		end, L)
		S.say(P + UP * 9, "INDOVINA COSA SIAMO?", cG, 1)
		S.warn(P, 4.5, 1.15, c)
		S.anim(0.8, function(a)
			st.gather = S.ease.inOut(a)
		end)
		S.seq({
			{ 0.85, function()
				S.show("label", P + UP * 11, { tx = "?!", c = c, size = 1 })
				S.anim(0.2, function(a)
					st.ang = -0.35 * a
				end)
			end },
			{ 1.05, function()
				S.anim(0.12, function(a)
					st.ang = -0.35 + (math.pi / 2 + 0.35) * a * a
				end)
			end },
			{ 1.17, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCIAF!", c = cG, size = 1.4 })
				S.fx("thud", { pos = P, r = 4.5 })
				S.shake(P, 1)
				S.hit(u, P, 4.5, 9 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = bag })
				S.warn(P, 6, 0.75, c)
			end },
			{ 1.4, function()
				st.spread = 1
				S.anim(0.4, function(a)
					st.orbit = a
				end)
				S.show("glyphs", P + UP * 3, { tx = "bz", c = cG, mode = "spin", n = 6 })
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 7, "BZZZZZ!", cG, 0.8)
				local _, list = S.hit(u, P, 6, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5)
				end
			end },
			{ 2.5, function()
				for i = 1, #dots do
					S.fade(dots[i].p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			swatter(ps, item)
		end,
	}
end
