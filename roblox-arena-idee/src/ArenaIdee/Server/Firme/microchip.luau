-- MICROCHIP (stella S, buff): l'overclock che potenzia tutti i tuoi colpi resta. In piu' il microchip mette
-- giu' le sue dodici zampette dorate e zampetta via come un insettino, "TIC-TIC-TIC!". Corre attorno al
-- nemico disegnando per terra un quadrato di piste luminose (il quadrato e' l'avviso): "PISTA... PISTA...".
-- Quando il circuito si chiude, "BIP!", la piastra verde sotto il nemico scatta su come una molla e lo
-- lancia in aria. Il chip torna da te e fa un inchino: "COMPILATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOARD = Color3.fromRGB(30, 90, 50)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local TRACE = Color3.fromRGB(120, 255, 160)
	local HALF = 4.5

	local function chip(ps, item)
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
		local cB = item.colors[1] or BOARD
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, TRACE)
		local L = 3.8
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = d:Cross(UP).Unit
		local body = S.part({ size = Vector3.new(2.6, 0.6, 2.6), color = Color3.fromRGB(35, 35, 40), life = L })
		local dot = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, neon = true, life = L })
		local pins = {}
		for i = 1, 12 do
			pins[i] = S.part({ size = Vector3.new(0.25, 0.25, 0.9), color = cG, mat = "Metal", life = L })
		end
		-- st.pos = dove sta il chip, st.face = verso dove guarda, st.run = quanto zampetta
		local st = { pos = O + sd * 3 + UP * 0.9, face = d, run = 0, hop = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local f = st.face
			if f.Magnitude < 0.05 then
				f = d
			end
			local cf = CFrame.lookAt(st.pos + UP * st.hop, st.pos + UP * st.hop + f)
			body.CFrame = cf
			dot.CFrame = cf * CFrame.new(0.7, 0.35, -0.7)
			for i = 1, 12 do
				local side = math.floor((i - 1) / 3)
				local j = ((i - 1) % 3) - 1
				local wig = math.sin(t * 30 + i * 1.7) * 0.35 * st.run
				local off
				if side == 0 then
					off = CFrame.new(1.6, -0.2, j * 0.8 + wig) * CFrame.Angles(0, math.pi / 2, 0)
				elseif side == 1 then
					off = CFrame.new(-1.6, -0.2, j * 0.8 - wig) * CFrame.Angles(0, math.pi / 2, 0)
				elseif side == 2 then
					off = CFrame.new(j * 0.8 + wig, -0.2, 1.6)
				else
					off = CFrame.new(j * 0.8 - wig, -0.2, -1.6)
				end
				pins[i].CFrame = cf * off
			end
			return true
		end, L)
		S.say(body, "TIC-TIC-TIC!", cG, 0.6)
		-- angoli del quadrato attorno al nemico
		local C = {
			P - d * HALF - sd * HALF,
			P - d * HALF + sd * HALF,
			P + d * HALF + sd * HALF,
			P + d * HALF - sd * HALF,
		}
		local traces = {}
		local function walk(a, b, t, done)
			st.face = G.flatDir(a, b)
			S.anim(t, function(x)
				st.pos = a:Lerp(b, x) + UP * 0.9
			end, done)
		end
		st.run = 1
		walk(st.pos - UP * 0.9, C[1], 0.45, function()
			S.warn(P, HALF + 0.5, 1.45, c)
			S.say(P + UP * 7, "PISTA... PISTA...", c, 0.9)
			local function side(i)
				if i > 4 then
					return
				end
				local a, b = C[i], C[(i % 4) + 1]
				local tr = S.part({ size = Vector3.new(0.5, 0.12, 0.1), color = c, neon = true, life = L - 0.5 })
				traces[i] = tr
				local dv = G.flatDir(a, b)
				st.face = dv
				S.anim(0.26, function(x)
					st.pos = a:Lerp(b, x) + UP * 0.9
					local len = math.max(0.1, (b - a).Magnitude * x)
					tr.Size = Vector3.new(0.5, 0.12, len)
					tr.CFrame = CFrame.lookAt(a + dv * (len / 2) + UP * 0.08, a + dv * len + UP * 0.08)
				end, function()
					side(i + 1)
				end)
			end
			side(1)
		end)
		local plate
		G.after(1.55, function()
			if not u.alive then
				return
			end
			st.run = 0
			S.say(body, "BIP!", c, 0.5)
			S.show("label", P + UP * 5, { tx = "CIRCUITO CHIUSO!", c = c, size = 1 })
			plate = S.part({ size = Vector3.new(HALF * 2 - 0.6, 0.4, HALF * 2 - 0.6), color = cB, life = 1.4, cf = CFrame.lookAt(P + UP * 0.2, P + UP * 0.2 + d) })
			S.anim(0.18, function(a)
				plate.CFrame = CFrame.lookAt(P + UP * (0.2 + 3 * a), P + UP * (0.2 + 3 * a) + d) * CFrame.Angles(a * 0.3, 0, 0)
			end)
			S.hit(u, P, HALF + 0.5, 9 * k, { knock = 6, up = 16, fx = item.fx, bag = bag })
			S.show("props", P + UP * 2, { mode = "cube", c = cG, c2 = c, n = 8, size = 0.4 })
			for i = 1, 4 do
				if traces[i] then
					traces[i].Color = Color3.new(1, 1, 1)
				end
			end
		end, "microchip bip")
		G.after(2.05, function()
			if not u.alive then
				return
			end
			st.run = 1
			local from = st.pos - UP * 0.9
			local to = S.ground(G.pos(u)) + sd * 2.5
			st.face = G.flatDir(from, to)
			S.anim(0.6, function(a)
				st.pos = from:Lerp(to, a) + UP * 0.9
				st.hop = math.abs(math.sin(a * math.pi * 3)) * 1.2
			end)
		end, "microchip torna")
		G.after(2.75, function()
			st.run = 0
			st.hop = 0
			st.face = G.flatDir(st.pos, G.pos(u))
			S.say(body, "COMPILATO!", cG, 0.7)
			S.show("sparkle", st.pos, { c = cG, n = 8, r = 2 })
		end, "microchip inchino")
		G.after(3.3, function()
			S.fade(body, 0.3)
			S.fade(dot, 0.3)
			for i = 1, 12 do
				S.fade(pins[i], 0.3)
			end
			for i = 1, 4 do
				if traces[i] then
					S.fade(traces[i], 0.3)
				end
			end
			if plate then
				S.fade(plate, 0.3)
			end
		end, "microchip fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				chip(ps, item)
			end, "microchip")
		end,
	}
end
