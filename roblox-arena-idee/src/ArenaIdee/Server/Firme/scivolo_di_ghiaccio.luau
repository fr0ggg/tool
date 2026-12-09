-- SCIVOLO DI GHIACCIO (stella M, move): sfrecci sulla tua pista di ghiaccio travolgendo chi incontri, come
-- sempre. Ma dove arrivi spunta un PARCO ACQUATICO di ghiaccio: una torretta con uno scivolo a curve
-- girato verso il nemico, e a terra si accende la corsia. Dalla cima parte una grossa ciambella
-- gonfiabile che grida "WHEEE!", scende a zig-zag, attraversa la corsia e piomba sul nemico: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(180, 230, 255)
	local RING = Color3.fromRGB(255, 120, 60)
	local WATER = Color3.fromRGB(70, 170, 255)
	local N = 7

	local function park(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cI = item.colors[1] or ICE
		local cR = item.colors[2] and item.colors[2] ~= cI and item.colors[2] or RING
		local c = G.fxColor(item.fx, WATER)
		local e = S.enemy(u, 60)
		local here = S.ground(G.pos(u))
		local P = S.ground(e and G.pos(e) or (here + S.dir(u, ps.aim) * 20))
		local d = G.flatDir(here, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local O = here + side * 3.5
		local dist = (Vector3.new(P.X, 0, P.Z) - Vector3.new(O.X, 0, O.Z)).Magnitude
		local Lr = math.clamp(dist * 0.5, 4, 10)
		local function path(s)
			return O + d * (Lr * s) + side * (math.sin(s * math.pi * 2) * 1.6) + UP * (0.7 + 10 * (1 - s) * (1 - s))
		end
		local L = 2.6
		local tower = S.part({ size = Vector3.new(1.2, 10, 1.2), cf = CFrame.new(O - d * 0.8 + UP * 5), color = cI, mat = "Ice", transp = 0.15, life = L })
		local deck = S.part({ size = Vector3.new(3.6, 0.5, 3.6), cf = S.face(O - d * 0.4 + UP * 10.5, d), color = cI, mat = "Ice", life = L })
		local segs = {}
		for i = 1, N do
			local a, b = path((i - 1) / N), path(i / N)
			segs[i] = S.part({ size = Vector3.new(3.2, 0.4, (b - a).Magnitude + 0.4), cf = CFrame.lookAt((a + b) / 2, b), color = cI, mat = "Ice", transp = 0.2, life = L })
		end
		S.fx("build", { c = cI, pos = O, r = 4 })
		S.say(deck, "PARCO ACQUATICO APERTO!", c, 0.8)
		local B = path(1)
		local G0 = S.ground(B)
		local lane = (P - G0)
		local mid = (G0 + P) / 2 + UP * 0.08
		S.part({ size = Vector3.new(3.4, 0.08, lane.Magnitude + 1), cf = CFrame.lookAt(mid, mid + d), color = c, neon = true, transp = 0.55, life = 1.3 })
		S.warn(P, 3.6, 1.3, c)
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 3.6, 3.6), color = cR, life = L })
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.5, 1.5), color = c, neon = true, life = L })
		local st = { pos = path(0) + UP * 0.6, spin = 0 }
		S.loop(function(dt)
			if not ring.Parent then
				return false
			end
			st.spin = st.spin + dt * 9
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(0, 0, math.pi / 2)
			ring.CFrame = cf
			hole.CFrame = cf
			return true
		end, L)
		local seen = {}
		S.seq({
			{ 0.5, function()
				if not u.alive then
					return
				end
				S.say(ring, "WHEEE!", cR, 0.8)
				local last = st.pos
				S.anim(0.5, function(a)
					st.pos = path(a * a) + UP * 0.6
					if u.alive then
						S.sweep(u, last, st.pos, 2, 3 * k, { knock = 10, slow = 1, fx = item.fx, bag = bag }, seen)
					end
					last = st.pos
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				local from = st.pos
				local last = from
				S.anim(0.3, function(a)
					st.pos = from:Lerp(P + UP * 1.2, a)
					if u.alive then
						S.sweep(u, last, st.pos, 2, 3 * k, { knock = 10, slow = 1, fx = item.fx, bag = bag }, seen)
					end
					last = st.pos
				end)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = c, size = 1.4 })
				S.fx("geyser", { c = c, pos = P, r = 3 })
				S.show("props", P + UP, { c = c, c2 = cI, n = 10, mode = "ball" })
				S.hit(u, P, 3.6, 8 * k, { knock = 24, up = 10, slow = 2, fx = item.fx, bag = bag })
			end },
			{ 1.9, function()
				S.fade(tower, 0.6)
				S.fade(deck, 0.6)
				S.fade(ring, 0.5)
				S.fade(hole, 0.5)
				for i = 1, N do
					S.fade(segs[i], 0.6)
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
			G.after(0.4, function()
				park(ps, item)
			end, "scivolo di ghiaccio")
		end,
	}
end
