-- PINZA A BECCHI LUNGHI (stella Q, melee): i pizzichi lunghissimi restano. Al primo colpo e poi ogni
-- quarto sopra il nemico arriva una pinza gigante col fil di ferro: gira e gira e gli piega attorno una
-- GABBIETTA a spirale, "TWIN! TWIN!", che lo rallenta (il cerchio e' l'avviso). Poi la pinza afferra il
-- capo del filo e tira: "ZIIIP!", la spirale si srotola di colpo e lo fa girare come una trottola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WIRE = Color3.fromRGB(170, 175, 185)
	local RED = Color3.fromRGB(215, 45, 40)
	local N = 12
	local R = 2.7

	local function helix(P, i, spin)
		local a = (i - 1) / N * math.pi * 3 + spin
		return P + Vector3.new(math.cos(a) * R, 0.6 + (i - 1) * 0.42, math.sin(a) * R)
	end

	local function cage(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.gabbiaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cW = item.colors[2] or WIRE
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local life = 2.8
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.25, 0.25, 1.6), color = cW, mat = "Metal", transp = 1, life = life })
		end
		local jawA = S.part({ shape = "Wedge", size = Vector3.new(0.35, 0.5, 3), color = cW, mat = "Metal", life = life })
		local jawB = S.part({ shape = "Wedge", size = Vector3.new(0.35, 0.5, 3), color = cW, mat = "Metal", life = life })
		local hA = S.part({ size = Vector3.new(0.5, 0.5, 3.2), color = cR, life = life })
		local hB = S.part({ size = Vector3.new(0.5, 0.5, 3.2), color = cR, life = life })
		-- tip = punta della pinza, open = apertura, shown = quante spire, spin/fly = srotolamento
		local st = { tip = G.pos(u) + UP * 4, open = 0.3, shown = 0, spin = 0, fly = 0, vis = {} }
		S.loop(function()
			if not jawA.Parent then
				return false
			end
			local look = G.flatDir(st.tip, P)
			if look.Magnitude < 0.1 then
				look = Vector3.new(0, 0, -1)
			end
			local cf = CFrame.lookAt(st.tip + UP * 3.2, st.tip + UP * 3.2 + look) * CFrame.Angles(-1.25, 0, 0)
			jawA.CFrame = cf * CFrame.Angles(0, st.open, 0) * CFrame.new(0, 0, -1.5) * CFrame.Angles(0, math.pi, 0)
			jawB.CFrame = cf * CFrame.Angles(0, -st.open, 0) * CFrame.new(0, 0, -1.5) * CFrame.Angles(0, math.pi, 0)
			hA.CFrame = cf * CFrame.Angles(0, -st.open * 1.4, 0) * CFrame.new(0, 0, 1.6)
			hB.CFrame = cf * CFrame.Angles(0, st.open * 1.4, 0) * CFrame.new(0, 0, 1.6)
			for i = 1, N do
				local s = segs[i]
				if i <= st.shown then
					local a = helix(P, i, st.spin)
					local b = helix(P, i + 1, st.spin)
					local out = (Vector3.new(a.X - P.X, 0, a.Z - P.Z)).Unit * st.fly * (1 + i * 0.5)
					if not st.vis[i] then
						st.vis[i] = true
						s.Transparency = 0
					end
					s.CFrame = CFrame.lookAt((a + b) / 2 + out + UP * st.fly * i * 0.3, b + out)
				end
			end
			return true
		end, life)
		S.say(u.model, "UN PO' DI FIL DI FERRO...", cR, 0.7)
		S.warn(P, 3, 0.8, c)
		local t0 = st.tip
		S.anim(0.2, function(a)
			st.tip = t0:Lerp(helix(P, 1, 0), a)
		end)
		S.anim(0.6, function(a)
			if a <= 0 then
				return
			end
			local n = math.max(1, math.min(N, math.ceil(a * N)))
			if n > st.shown and n % 4 == 0 then
				S.show("label", helix(P, n, 0) + UP * 1.5, { tx = "TWIN!", c = cW, size = 0.6 })
			end
			st.shown = n
			st.tip = helix(P, n + 1, 0)
			st.open = 0.15 + 0.15 * math.abs(math.sin(a * 20))
		end)
		S.seq({
			{ 0.8, function()
				if not (u.alive and jawA.Parent) then
					return
				end
				st.shown = N
				S.show("label", P + UP * 7, { tx = "GABBIETTA!", c = cW, size = 1 })
				S.hit(u, P, 3, 3 * k, { knock = 0, stun = 0.5, slow = 1.5, fx = item.fx, bag = bag })
				st.tip = helix(P, N + 1, 0) + UP * 0.5
				S.say(st.tip, "E ORA... TIRO!", cR, 0.7)
				S.warn(P, 4, 0.8, c)
			end },
			{ 1.6, function()
				if not (u.alive and jawA.Parent) then
					return
				end
				S.show("label", P + UP * 7, { tx = "ZIIIP!", c = cR, size = 1.3 })
				local t1 = st.tip
				S.anim(0.5, function(a)
					st.spin = -a * math.pi * 6
					st.fly = a * 1.5
					st.tip = t1 + UP * 5 * a
				end)
				local _, list = S.hit(u, P, 4, 7 * k, { knock = 18, up = 10, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 2, 1, u)
				end
				S.show("sparkle", P + UP * 3, { c = cW, c2 = cR, n = 8 })
			end },
			{ 2.2, function()
				for i = 1, N do
					S.fade(segs[i], 0.4)
				end
				S.fade(jawA, 0.4)
				S.fade(jawB, 0.4)
				S.fade(hA, 0.4)
				S.fade(hB, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.gabbiaT or 0) then
				return
			end
			cage(ps, item, w)
		end,
	}
end
