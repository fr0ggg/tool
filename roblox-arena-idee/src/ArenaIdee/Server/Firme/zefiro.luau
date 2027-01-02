-- ZEFIRO (stella K, buff): i salti da piuma per te e per gli amici restano. In piu' sopra la tua testa
-- spunta una nuvoletta paffuta che gonfia le guance e soffia un venticello rosa, "FFFIUU~": sul nemico
-- arrivano girando petali bianchi e rosa (il cerchio a terra e' l'avviso) e lo sollevano piano come una
-- piuma, "UPLA'!". Poi la nuvoletta resta senza fiato, "UFF... BASTA", e lui ricade giu': "PUF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local PINK = Color3.fromRGB(255, 180, 200)
	local DARK = Color3.fromRGB(40, 40, 60)
	local NP = 8

	local function breeze(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		local L = 3
		local cloud = {}
		for i = 1, 3 do
			local s = (i == 2) and 1.9 or 1.4
			cloud[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = cW, life = L })
		end
		local cheek = {
			S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = PINK, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = PINK, life = L }),
		}
		local eye = S.part({ size = Vector3.new(0.9, 0.18, 0.1), color = DARK, life = L })
		local pet = {}
		for i = 1, NP do
			pet[i] = S.part({ size = Vector3.new(0.5, 0.08, 0.35), color = (i % 2 == 0) and cW or cP, life = L })
		end
		-- st.puff = guance gonfie, st.ext = petali in viaggio (0 = sulla nuvola, 1 = sul nemico), st.y = quota
		local st = { P = nil, puff = 0, ext = 0, y = 1, spread = 1 }
		S.loop(function(dt, t)
			if not cloud[1].Parent or not (u.alive and u.root) then
				return false
			end
			local look = u.root.CFrame.LookVector
			look = Vector3.new(look.X, 0, look.Z)
			if look.Magnitude < 0.1 then
				look = Vector3.new(0, 0, -1)
			end
			local C = u.root.Position + UP * (5 + math.sin(t * 3) * 0.2)
			local face = S.face(C, look.Unit)
			cloud[1].CFrame = face * CFrame.new(-1, 0, 0)
			cloud[2].CFrame = face * CFrame.new(0, 0.3, 0)
			cloud[3].CFrame = face * CFrame.new(1, 0, 0)
			local cs = 0.6 + 0.5 * st.puff
			for j = 1, 2 do
				cheek[j].Size = Vector3.new(cs, cs, cs)
				cheek[j].CFrame = face * CFrame.new((j == 1) and -0.6 or 0.6, 0, -0.85)
			end
			eye.CFrame = face * CFrame.new(0, 0.5, -0.95)
			for i = 1, NP do
				local a = t * 4 + i * (math.pi * 2 / NP)
				local home = C + Vector3.new(math.cos(a), 0, math.sin(a)) * 0.8
				local far = home
				if st.P then
					far = st.P + Vector3.new(math.cos(a), 0, math.sin(a)) * (1.6 * st.spread) + UP * (st.y + (i % 3) * 0.6)
				end
				pet[i].CFrame = CFrame.new(home:Lerp(far, st.ext)) * CFrame.Angles(a, a * 0.7, 0)
			end
			return t < L
		end, L)
		S.seq({
			{ 0.2, function()
				if not (u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 50)
				st.P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
				S.warn(st.P, 3.5, 0.75, c)
				S.say(cloud[2], "FFFIUU~", cP, 0.8)
				S.anim(0.3, function(a)
					st.puff = a
				end)
				S.anim(0.6, function(a)
					st.ext = S.ease.inOut(a)
				end)
			end },
			{ 0.95, function()
				if not (u.alive and st.P) then
					return
				end
				S.show("label", st.P + UP * 6, { tx = "UPLA'!", c = cP, size = 1 })
				S.hit(u, st.P, 3.5, 3 * k, { up = 24, fx = item.fx, bag = bag })
				S.anim(0.6, function(a)
					st.y = 1 + 5 * S.ease.out(a)
				end)
			end },
			{ 1.55, function()
				if not st.P then
					return
				end
				S.say(cloud[2], "UFF... BASTA", cW, 0.6)
				S.anim(0.3, function(a)
					st.puff = 1 - a
				end)
				S.warn(st.P, 3.8, 0.65, Color3.fromRGB(255, 120, 150))
			end },
			{ 1.9, function()
				S.anim(0.3, function(a)
					st.y = 6 - 5 * a * a
					st.spread = 1 + a
				end)
			end },
			{ 2.2, function()
				if not (u.alive and st.P) then
					return
				end
				S.show("label", st.P + UP * 5, { tx = "PUF!", c = cW, size = 1.3 })
				S.fx("poof", { c = cP, pos = st.P + UP, r = 3 })
				S.hit(u, st.P, 3.8, 6 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				st.ext = 0
				for i = 1, 3 do
					S.fade(cloud[i], 0.4)
				end
				S.fade(cheek[1], 0.4)
				S.fade(cheek[2], 0.4)
				S.fade(eye, 0.4)
				for i = 1, NP do
					S.fade(pet[i], 0.4)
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
			breeze(ps, item)
		end,
	}
end
