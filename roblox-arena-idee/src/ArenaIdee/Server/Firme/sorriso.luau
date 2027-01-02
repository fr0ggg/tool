-- SORRISO (stella R, beam): il sorriso splendente che acceca resta. Al primo colpo e poi ogni quattro sotto
-- il nemico si disegna un SORRISONE gigante, una mezzaluna gialla con le fossette rosa, che lo prende in
-- braccio come un'amaca (il cerchio e' l'avviso). Il sorriso dondola, "UIII!" a destra, "UIII!" a sinistra,
-- cullandolo sempre piu' in alto, poi si allarga da un orecchio all'altro, "CHEEESE!", e lo fa volare via
-- come una catapulta, tra le scintille. Alla fine il sorriso ti fa l'occhiolino e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIP = Color3.fromRGB(255, 215, 60)
	local DIMPLE = Color3.fromRGB(255, 130, 170)
	local N = 8

	local function rod(p, a, b, w)
		local v = b - a
		if v.Magnitude < 0.05 then
			return
		end
		p.Size = Vector3.new(v.Magnitude, w, w)
		p.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	end

	local function cradle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 35)
		if not e then
			return
		end
		local k = S.mul(item)
		local s = math.clamp(item.size or 1, 0.8, 1.5)
		local lip = item.colors[1] or LIP
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 250, 200))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.1
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.9 * s, 0.9 * s), color = lip, neon = (i % 2 == 0), life = L })
		end
		local dL = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * s, color = item.colors[2] or DIMPLE, life = L })
		local dR = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3) * s, color = item.colors[2] or DIMPLE, life = L })
		-- R = raggio della mezzaluna, span = quanto e' larga, rock = dondolo, grow = da sotto terra
		local st = { R = 4.5 * s, span = 0.2, rock = 0, grow = 0 }
		S.loop(function()
			if not dL.Parent then
				return false
			end
			local R = st.R
			local piv = P + UP * (R + 0.3 - (1 - st.grow) * (R + 1))
			local pts = {}
			for i = 0, N do
				local f = -st.span + 2 * st.span * i / N + st.rock
				pts[i] = piv + side * (R * math.sin(f)) - UP * (R * math.cos(f))
			end
			for i = 1, N do
				rod(segs[i], pts[i - 1], pts[i], 0.9 * s)
			end
			dL.CFrame = CFrame.new(pts[0])
			dR.CFrame = CFrame.new(pts[N])
			return true
		end, L)
		S.anim(0.35, function(a)
			st.grow = S.ease.out(a)
			st.span = 0.2 + 0.9 * S.ease.back(a)
		end)
		S.warn(P, 4.5, 0.9, lip)
		local function rock(to, t)
			local r0 = st.rock
			S.anim(t, function(a)
				st.rock = r0 + (to - r0) * S.ease.inOut(a)
			end)
		end
		S.seq({
			{ 0.4, function()
				rock(0.45, 0.5)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.say(P + side * 3 + UP * 6, "UIII!", lip, 0.5)
				S.hit(u, P - side * 2.5, 3.5, 3 * k, { knock = 8, up = 14, fx = item.fx, bag = w })
				S.warn(P, 4.5, 0.6, lip)
				rock(-0.5, 0.55)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.say(P - side * 3 + UP * 6, "UIII!", lip, 0.5)
				S.hit(u, P + side * 2.5, 3.5, 3 * k, { knock = 8, up = 18, fx = item.fx, bag = w })
				S.warn(P, 4.5, 0.75, c)
				rock(0, 0.3)
			end },
			{ 1.85, function()
				-- si allarga da un orecchio all'altro
				S.anim(0.35, function(a)
					st.span = 1.1 + 0.4 * a
					st.R = 4.5 * s * (1 - 0.25 * a)
				end)
				S.show("label", P + UP * 8, { tx = "CHEEESE!", c = lip, size = 1.3 })
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.R = 4.5 * s * (0.75 + 0.45 * a)
				end)
				S.flash(P + UP * 2, c, 8)
				S.show("sparkle", P + UP * 2, { c = lip, n = 14, r = 5 })
				S.hit(u, P - d * 2, 4.5, 8 * k, { knock = 30, up = 30, stun = 0.4, fx = item.fx, bag = w })
			end },
			{ 2.55, function()
				S.say(dL, ";)", lip, 0.5)
				for i = 1, N do
					S.fade(segs[i], 0.4)
				end
				S.fade(dL, 0.4)
				S.fade(dR, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.sorT or -10) < 3.2 then
				return
			end
			w.sorT = G.now()
			cradle(ps, item, w)
		end,
	}
end
