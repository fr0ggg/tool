-- ERBA ALTA (stella S, buff): ti acquatti nell'erba alta e nessuno ti vede piu', come sempre. In piu' due
-- CIUFFI D'ERBA con gli occhietti strisciano verso il nemico da due lati opposti, di nascosto: un passetto,
-- "FRUSC...", e poi fermi immobili, "...SONO SOLO ERBA". Arrivati ai suoi fianchi si vedono a vicenda:
-- "AAAH! UN CIUFFO!" (il cerchio e' l'avviso). Saltano in aria dallo spavento e si scontrano proprio
-- sulla sua testa: "SBONK!", lui resta stordito e i ciuffi scappano via di corsa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRASS = Color3.fromRGB(95, 160, 60)
	local GRASS2 = Color3.fromRGB(130, 150, 60)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(20, 20, 25)

	local function sneak(ps, item)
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
		local cA = item.colors[1] or GRASS
		local cB = item.colors[2] or GRASS2
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.5
		local tufts = {}
		for j = 1, 2 do
			local tf = { sg = (j == 1) and 1 or -1, blades = {} }
			for i = 1, 4 do
				tf.blades[i] = S.part({ size = Vector3.new(0.35, 3.4, 0.9), color = (i % 2 == 0) and cB or cA, mat = "Grass", life = L })
			end
			tf.eyeL = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = WHITE, life = L })
			tf.eyeR = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = WHITE, life = L })
			tf.pup = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = BLACK, life = L })
			tufts[j] = tf
		end
		-- a: quanto si sono avvicinati (0 = lontani 9, 1 = ai fianchi), move: frusciano, y: salto, sp: giravolta
		local st = { a = 0, move = 0, y = 0, sp = 0, away = 0 }
		S.loop(function(dt, t)
			if not tufts[1].eyeL.Parent then
				return false
			end
			for j = 1, 2 do
				local tf = tufts[j]
				local off = 9 - 7.6 * st.a + st.away * 10
				local pos = P + side * (tf.sg * off) + UP * st.y
				local face = -side * tf.sg
				local base = CFrame.lookAt(pos, pos + face) * CFrame.Angles(0, st.sp * tf.sg, 0)
				local sway = math.sin(t * 22 + j) * 0.25 * st.move
				for i = 1, 4 do
					local ang = (i - 2.5) * 0.35
					tf.blades[i].CFrame = base * CFrame.Angles(0, 0, ang + sway) * CFrame.new(0, 1.5, 0)
				end
				tf.eyeL.CFrame = base * CFrame.new(-0.35, 2.1, -0.45)
				tf.eyeR.CFrame = base * CFrame.new(0.35, 2.1, -0.45)
				tf.pup.CFrame = base * CFrame.new(0.35, 2.1, -0.75)
			end
			return u.alive
		end, L)
		-- tre passetti di nascosto con le pause
		local hops = { { 0.05, 0.3 }, { 0.55, 0.62 }, { 1.05, 1 } }
		local prev = 0
		for h = 1, 3 do
			local t0, goal = hops[h][1], hops[h][2]
			local from = prev
			prev = goal
			G.after(t0, function()
				st.move = 1
				S.say(tufts[(h % 2) + 1].eyeL, "FRUSC...", cA, 0.3)
				S.anim(0.3, function(a)
					st.a = from + (goal - from) * S.ease.inOut(a)
				end, function()
					st.move = 0
					if h < 3 then
						S.say(tufts[h].eyeR, "...SONO SOLO ERBA", cB, 0.35)
					end
				end)
			end, "erba passetto")
		end
		G.after(1.45, function()
			S.warn(P, 3, 0.85, c)
			S.say(tufts[1].eyeL, "AAAH! UN CIUFFO!", WHITE, 0.6)
			S.say(tufts[2].eyeL, "AAAH!", WHITE, 0.5)
			S.show("glyphs", P + UP * 5, { tx = "!", c = cA, n = 4, mode = "rise" })
		end, "erba spavento")
		G.after(1.8, function()
			S.anim(0.5, function(a)
				st.y = 6 * math.sin(a * math.pi * 0.6)
				st.sp = a * math.pi * 2
				st.a = 1 + 0.18 * a
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SBONK!", c = cA, size = 1.3 })
				S.show("glyphs", P + UP * 5, { tx = "*", c = Color3.fromRGB(255, 230, 80), n = 5, mode = "orbit" })
				S.fx("pop", { c = cA, pos = P + UP * 4, r = 3 })
				local _, list = S.hit(u, P, 3, 11 * k, { knock = 6, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "stun", 1)
				end
				S.anim(0.25, function(a)
					st.y = 4.8 * (1 - a)
				end)
			end)
		end, "erba scontro")
		G.after(2.75, function()
			S.say(tufts[2].eyeL, "SCAPPIAMO!", cB, 0.5)
			st.move = 1
			S.anim(0.5, function(a)
				st.away = a
			end)
			for j = 1, 2 do
				local tf = tufts[j]
				for i = 1, 4 do
					S.fade(tf.blades[i], 0.5)
				end
				S.fade(tf.eyeL, 0.5)
				S.fade(tf.eyeR, 0.5)
				S.fade(tf.pup, 0.5)
			end
		end, "erba via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				sneak(ps, item)
			end, "erba_alta")
		end,
	}
end
