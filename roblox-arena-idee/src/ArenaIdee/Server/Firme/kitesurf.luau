-- KITESURF (stella I, move): il vento gonfia la vela e ti fa planare come sempre. In piu' la tavola resta
-- giu' con la sua vela ad arco e fa da sola un giro di surf attorno al nemico ("VENTO IN POPPA!"),
-- lasciando una scia di schiuma: chi sta sull'anello acceso viene travolto. Poi la vela tira forte e la
-- tavola fa un salto altissimo, "BIG AIR!", gira in aria e ricade di piatto sul nemico: "SPLASH!",
-- con uno spruzzo d'acqua che lo lancia in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 80, 180)
	local TEAL = Color3.fromRGB(40, 210, 200)
	local FOAM = Color3.fromRGB(230, 250, 255)

	local function surf(ps, item)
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
		local sail = item.colors[1] or PINK
		local deck = item.colors[2] or TEAL
		local c = G.fxColor(item.fx, TEAL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local R = 6
		local L = 3
		local board = S.part({ size = Vector3.new(1.3, 0.25, 4.2), color = deck, life = L })
		local panels, lines = {}, {}
		for i = 1, 3 do
			panels[i] = S.part({ size = Vector3.new(2.8, 0.25, 2.2), color = (i == 2) and sail or (item.colors[3] or FOAM), life = L })
		end
		for i = 1, 2 do
			lines[i] = S.part({ size = Vector3.new(0.08, 0.08, 1), color = Color3.fromRGB(40, 40, 40), life = L })
		end
		local st = { pos = S.ground(G.pos(u)) + UP * 0.3, dir = d, roll = 0 }
		local function draw()
			local side = Vector3.new(-st.dir.Z, 0, st.dir.X)
			board.CFrame = S.face(st.pos, st.dir) * CFrame.Angles(0, 0, st.roll) * CFrame.Angles(st.roll * 0.5, 0, 0)
			local K = st.pos:Lerp(P, 0.4) + UP * 13
			local kcf = S.face(K, st.dir)
			panels[2].CFrame = kcf
			panels[1].CFrame = kcf * CFrame.new(-2.5, -0.7, 0) * CFrame.Angles(0, 0, math.rad(35))
			panels[3].CFrame = kcf * CFrame.new(2.5, -0.7, 0) * CFrame.Angles(0, 0, math.rad(-35))
			local tips = { panels[1].CFrame * Vector3.new(-1.3, 0, 0), panels[3].CFrame * Vector3.new(1.3, 0, 0) }
			for i = 1, 2 do
				local a = st.pos + side * ((i == 1) and -0.5 or 0.5) + UP * 0.3
				local b = tips[i]
				lines[i].Size = Vector3.new(0.08, 0.08, math.max(0.1, (b - a).Magnitude))
				lines[i].CFrame = CFrame.lookAt((a + b) / 2, b)
			end
		end
		S.loop(function()
			if not (u.alive and board.Parent) then
				return false
			end
			draw()
			return true
		end, L)
		-- avvicinamento al bordo dell'anello, poi l'anello acceso (avviso) e il giro di surf
		local start = P - d * R
		local from = st.pos
		S.anim(0.4, function(a)
			st.pos = from:Lerp(start + UP * 0.3, a)
		end)
		S.say(u.model, "VENTO IN POPPA!", sail, 0.9)
		S.warn(P, R + 1.2, 0.55, c)
		S.show("ring", P + UP * 0.2, { c = FOAM, r = R, dur = 0.55 })
		local seen = {}
		S.seq({
			{ 0.5, function()
				if not (u.alive and board.Parent) then
					return
				end
				local a0 = math.atan2(-d.Z, -d.X)
				local prev = st.pos
				local nextFoam = 0
				S.anim(0.8, function(a, dt)
					local ang = a0 + a * math.pi * 2
					local p = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R + UP * 0.3
					local tan = Vector3.new(-math.sin(ang), 0, math.cos(ang))
					st.pos, st.dir, st.roll = p, tan, -0.35
					if u.alive then
						S.sweep(u, prev, p, 1.8, 4 * k, { knock = 14, fx = item.fx, bag = bag }, seen)
					end
					nextFoam = nextFoam - dt
					if nextFoam <= 0 then
						nextFoam = 0.1
						S.part({ shape = "Ball", size = Vector3.new(1.4, 0.4, 1.4), color = FOAM, transp = 0.3, life = 0.9, cf = CFrame.new(p - UP * 0.2) })
					end
					prev = p
				end)
			end },
			-- BIG AIR: sale sopra il nemico, gira e ricade
			{ 1.3, function()
				if not (u.alive and board.Parent) then
					return
				end
				local tgt = S.enemy(u, 50)
				local T = tgt and S.ground(G.pos(tgt)) or P
				st.T = T
				S.show("label", st.pos + UP * 5, { tx = "BIG AIR!", c = sail, size = 1.1 })
				S.warn(T, 4, 0.7, c)
				local p0 = st.pos
				S.anim(0.5, function(a)
					st.pos = p0:Lerp(T + UP * 10, S.ease.out(a))
					st.dir = d
					st.roll = a * math.pi * 2
				end)
			end },
			{ 1.9, function()
				if not (u.alive and board.Parent and st.T) then
					return
				end
				local T = st.T
				local p0 = st.pos
				S.anim(0.12, function(a)
					st.pos = p0:Lerp(T + UP * 0.4, a * a)
					st.roll = 0
				end, function()
					if not u.alive then
						return
					end
					S.show("label", T + UP * 6, { tx = "SPLASH!", c = FOAM, size = 1.3 })
					S.fx("geyser", { c = TEAL, pos = T, r = 4 })
					S.shake(T, 0.6)
					S.hit(u, T, 4, 9 * k, { knock = 10, up = 30, slow = 1, fx = item.fx, bag = bag })
					S.fade(board, 0.7)
					for i = 1, 3 do
						S.fade(panels[i], 0.7)
					end
					S.remove(lines[1])
					S.remove(lines[2])
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			surf(ps, item)
		end,
	}
end
