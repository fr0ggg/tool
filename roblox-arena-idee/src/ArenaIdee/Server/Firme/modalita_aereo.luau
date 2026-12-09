-- MODALITA AEREO (stella O, buff): voli per sei secondi come sempre. In piu' sopra di te scatta un INTERRUTTORE
-- gigante, "CLIC! ON", e ne decolla un aeroplanino arancione piatto come un'icona. Fa un giro attorno al
-- nemico mentre per terra si accendono le luci di una PISTA che punta dritta su di lui (l'avviso): "DIN DON!
-- ALLACCIARE LE CINTURE". Poi l'aeroplanino scende e atterra di pancia lungo la pista travolgendo chi c'e'
-- sopra, "ATTERRAGGIO!", e si ferma in fondo con uno sbuffo di fumo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 150, 40)
	local GREY = Color3.fromRGB(120, 120, 130)
	local WHITE = Color3.fromRGB(250, 250, 240)
	-- pezzi dell'aeroplanino: { misura, spostamento }
	local PLANE = {
		{ Vector3.new(1.1, 0.7, 5.2), Vector3.new(0, 0, 0) },
		{ Vector3.new(6.4, 0.25, 1.5), Vector3.new(0, 0, -0.3) },
		{ Vector3.new(2.6, 0.25, 0.8), Vector3.new(0, 0, 2.2) },
		{ Vector3.new(0.25, 1.3, 0.9), Vector3.new(0, 0.7, 2.2) },
	}

	local function fly(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cA)
		local me = G.pos(u)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local rd = G.flatDir(me, P)
		if rd.Magnitude < 0.1 then
			rd = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-rd.Z, 0, rd.X)
		local A, B = P - rd * 10, P + rd * 10
		local T = me + UP * 7
		local L = 3.4
		local tface = CFrame.lookAt(T, T - rd)
		local track = S.part({ size = Vector3.new(3.4, 1.4, 0.5), cf = tface, color = GREY, life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = WHITE, life = L })
		local all = { track, knob }
		local st = { kx = -1, on = false }
		S.loop(function()
			if not knob.Parent then
				return false
			end
			knob.CFrame = tface * CFrame.new(st.kx, 0, -0.4)
			return true
		end, L)
		S.say(T + UP * 2, "CLIC!", cA, 0.6)
		S.anim(0.25, function(a)
			st.kx = -1 + 2 * S.ease.out(a)
		end, function()
			track.Color = cA
			S.show("label", T + UP * 3, { tx = "ON", c = cA, size = 0.8 })
		end)
		-- luci della pista: si accendono una dopo l'altra verso il nemico
		local lights = {}
		for i = 1, 5 do
			for s = -1, 1, 2 do
				local p = S.ground(A:Lerp(B, (i - 1) / 4)) + side * s * 2.8 + UP * 0.3
				local b = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), pos = p, color = GREY, life = L })
				lights[#lights + 1] = b
				all[#all + 1] = b
				G.after(0.7 + i * 0.12, function()
					if b.Parent then
						b.Color = c
						b.Material = Enum.Material.Neon
					end
				end, "aereo luci")
			end
		end
		local a0 = math.atan2(-rd.Z, -rd.X)
		local function circ(a)
			return P + Vector3.new(math.cos(a), 0, math.sin(a)) * 10 + UP * 9
		end
		local function path(t)
			if t < 0.75 then
				return T:Lerp(circ(a0), S.ease.out(math.max(0, (t - 0.45) / 0.3)))
			elseif t < 1.65 then
				return circ(a0 + math.pi * 2 * (t - 0.75) / 0.9)
			elseif t < 2.05 then
				return (A + UP * 9):Lerp(A + UP * 1.2, S.ease.inOut((t - 1.65) / 0.4))
			elseif t < 2.55 then
				return (A + UP * 1.2):Lerp(B + UP * 1.2, S.ease.out((t - 2.05) / 0.5))
			end
			return B + UP * 1.2
		end
		G.after(0.45, function()
			if not u.alive then
				return
			end
			local parts = {}
			for i = 1, #PLANE do
				parts[i] = S.part({ size = PLANE[i][1], color = cA, life = L - 0.45 })
				all[#all + 1] = parts[i]
			end
			local last = rd
			S.loop(function(dt, t)
				if not parts[1].Parent then
					return false
				end
				local tt = t + 0.45
				local p = path(tt)
				local v = path(tt + 0.03) - p
				if v.Magnitude > 0.02 then
					last = v.Unit
				end
				local roll = (tt > 0.75 and tt < 1.65) and 0.5 or 0
				local cf = CFrame.lookAt(p, p + last) * CFrame.Angles(0, 0, roll) * CFrame.Angles(0, math.pi, 0)
				for i = 1, #PLANE do
					parts[i].CFrame = cf * CFrame.new(PLANE[i][2])
				end
				return u.alive
			end, L - 0.45)
		end, "aereo decollo")
		S.seq({
			{ 0.9, function()
				S.show("bubble", P + UP * 10, { tx = "DIN DON! ALLACCIARE LE CINTURE", c = cA })
			end },
			{ 1.25, function()
				local mid = (A + B) / 2
				local lane = S.part({ size = Vector3.new(5, 0.1, 20), cf = CFrame.lookAt(S.ground(mid) + UP * 0.08, S.ground(mid) + UP * 0.08 + rd), color = c, neon = true, transp = 0.65, life = 1.4 })
				all[#all + 1] = lane
				S.warn(P, 4, 0.8, c)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ATTERRAGGIO!", c = cA, size = 1.3 })
				local seen = {}
				local prev = A
				S.anim(0.5, function(a)
					local cur = A:Lerp(B, S.ease.out(a))
					S.sweep(u, prev + UP * 1, cur + UP * 1, 3, 9 * k, { knock = 26, up = 8, fx = item.fx, bag = bag }, seen)
					prev = cur
				end)
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				S.show("smoke", B, { c = WHITE, n = 6 })
				S.hit(u, B, 3.5, 4 * k, { knock = 14, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.3)
					end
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
			G.after(0.15, function()
				fly(ps, item)
			end, "modalita_aereo")
		end,
	}
end
