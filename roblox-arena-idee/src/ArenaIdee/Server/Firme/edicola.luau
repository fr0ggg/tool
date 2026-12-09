-- EDICOLA (stella J, lancio): le sberle di giornale arrotolato restano. Al primo lancio e poi ogni quarto,
-- sotto il nemico si stampa per terra un CRUCIVERBA gigante a caselle bianche e nere (l'avviso). Sopra la
-- riga di mezzo compaiono le lettere una alla volta, "B", "U", "M": "ORIZZONTALE!" e le caselle della riga
-- saltano su come tasti. Poi "VERTICALE!": scatta la colonna di mezzo e lancia in aria chi c'e' sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(248, 246, 238)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local WORD = { "B", "U", "M" }

	local function puzzle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local paper = item.colors[1] or WHITE
		local ink = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 90, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local CELL = 2.6
		local base = S.face(P, d)
		local cells = {}
		local lift = {}
		-- griglia 3x3: (r, q) con r lungo d e q di lato; gli angoli sono neri
		for r = -1, 1 do
			for q = -1, 1 do
				local black = (r ~= 0 and q ~= 0)
				local p = S.part({ size = Vector3.new(CELL - 0.15, 0.3, CELL - 0.15), color = black and ink or paper, life = 2.9 })
				local id = (r + 1) * 3 + (q + 2)
				cells[id] = { p = p, r = r, q = q }
				lift[id] = 0
			end
		end
		local st = { y = -0.6 }
		S.loop(function(dt, t)
			if not cells[5].p.Parent then
				return false
			end
			for id = 1, 9 do
				local cl = cells[id]
				cl.p.CFrame = base * CFrame.new(cl.q * CELL, st.y + lift[id], -cl.r * CELL)
			end
			return t < 2.8
		end, 2.9)
		S.anim(0.25, function(a)
			st.y = -0.6 + 0.75 * a
		end)
		S.warn(P, CELL * 1.6, 1.25, c)
		S.say(P + UP * 8, "CRUCIVERBA!", ink, 0.7)
		for i = 1, 3 do
			G.after(0.3 + (i - 1) * 0.25, function()
				if not cells[5].p.Parent then
					return
				end
				S.show("label", P + side * ((i - 2) * CELL) + UP * 3.5, { tx = WORD[i], c = ink, size = 0.9 })
			end, "edicola lettera")
		end
		local function jump(ids, h)
			for j = 1, #ids do
				local id = ids[j]
				S.anim(0.35, function(a)
					lift[id] = h * math.sin(a * math.pi)
				end, function()
					lift[id] = 0
				end)
			end
		end
		S.seq({
			{ 1.25, function()
				if not (u.alive and cells[5].p.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "ORIZZONTALE!", c = c, size = 1.1 })
				jump({ 4, 5, 6 }, 2.5)
				local list = S.sweep(u, P - side * CELL * 1.5, P + side * CELL * 1.5, CELL, 4 * k, { knock = 12, fx = item.fx, bag = w }, {})
				S.warn(P, CELL * 1.6, 0.6, ink)
				for j = 1, #list do
					S.status(list[j], "confuse", 1)
				end
			end },
			{ 1.85, function()
				if not (u.alive and cells[5].p.Parent) then
					return
				end
				S.show("label", P + UP * 7, { tx = "VERTICALE!", c = c, size = 1.3 })
				jump({ 2, 5, 8 }, 4)
				S.fx("pop", { c = paper, pos = P + UP, r = 3 })
				S.line(u, P - d * CELL * 1.5, P + d * CELL * 1.5, CELL, 6 * k, { knock = 6, up = 20, fx = item.fx, bag = w })
				G.after(0.5, function()
					for id = 1, 9 do
						S.fade(cells[id].p, 0.4)
					end
				end, "edicola via")
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.cruciBusy or 0) then
				return
			end
			w.cruciBusy = G.now() + 2.9
			puzzle(ps, item, w)
		end,
	}
end
