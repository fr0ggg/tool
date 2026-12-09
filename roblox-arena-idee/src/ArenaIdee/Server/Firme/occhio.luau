-- OCCHIO (stella R, beam): l'occhiataccia che pietrifica resta. Al primo colpo e poi ogni quattro sopra il
-- nemico compare un OCCHIONE da cartone animato, simpatico e curioso, davanti a una tabella con le lettere,
-- come per misurare la vista: "LEGGIAMO!". Una alla volta le lettere giganti si staccano e cadono sul
-- nemico: "E!" (il cerchio avvisa), "F!", "T!". L'ultima riga e' minuscola: l'occhio strizza la palpebra,
-- "MMMH...?", poi fa l'occhiolino, "VISTA PERFETTA!", e dalla strizzata parte una stellina che lo stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(30, 30, 40)
	local LID = Color3.fromRGB(240, 190, 160)
	local STAR = Color3.fromRGB(255, 225, 60)

	-- lettere fatte di barrette: { x, y, larghezza, altezza } rispetto al centro della lettera
	local LETTERS = {
		{ tx = "E!", bars = { { -0.8, 0, 0.5, 2.6 }, { 0, 1.05, 2, 0.5 }, { -0.2, 0, 1.6, 0.5 }, { 0, -1.05, 2, 0.5 } } },
		{ tx = "F!", bars = { { -0.8, 0, 0.5, 2.6 }, { 0, 1.05, 2, 0.5 }, { -0.2, 0, 1.6, 0.5 } } },
		{ tx = "T!", bars = { { 0, 1.05, 2.2, 0.5 }, { 0, -0.2, 0.5, 2.1 } } },
	}

	local function chart(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 4.1
		local B = P + UP * 11 + d * 1.5
		local F = CFrame.lookAt(B, B - d)
		local board = S.part({ size = Vector3.new(7, 8.5, 0.3), color = Color3.new(1, 1, 1), life = L, cf = F })
		local slots = { CFrame.new(0, 2.4, -0.25), CFrame.new(-1.6, -0.6, -0.25), CFrame.new(1.6, -0.6, -0.25) }
		local groups = {}
		for i = 1, 3 do
			local g = { bars = {}, pos = nil }
			for j, b in ipairs(LETTERS[i].bars) do
				g.bars[j] = { p = S.part({ size = Vector3.new(b[3], b[4], 0.3), color = INK, life = L }), off = CFrame.new(b[1], b[2], 0) }
			end
			groups[i] = g
		end
		local dots = {}
		for i = 1, 4 do
			dots[i] = S.part({ size = Vector3.new(0.35, 0.35, 0.2), color = INK, life = L, cf = F * CFrame.new(-1.5 + i * 0.6, -3.2, -0.25) })
		end
		-- l'occhione accanto alla tabella
		local E0 = F * CFrame.new(-6, 0, -1)
		local white = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = Color3.new(1, 1, 1), life = L })
		local iris = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = item.colors[2] or Color3.fromRGB(90, 170, 255), life = L })
		local pupil = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = INK, life = L })
		local lid = S.part({ size = Vector3.new(4.3, 0.3, 0.4), color = LID, life = L })
		local star = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = STAR, neon = true, transp = 1, life = L })
		local st = { look = Vector3.new(0.6, 0.3, 0), lid = 0, starPos = nil }
		S.loop(function(dt, t)
			if not white.Parent then
				return false
			end
			for i = 1, 3 do
				local g = groups[i]
				local base = g.pos and (CFrame.new(g.pos) * (F - F.Position)) or (F * slots[i])
				for j = 1, #g.bars do
					g.bars[j].p.CFrame = base * g.bars[j].off
				end
			end
			white.CFrame = E0
			local lk = st.look
			iris.CFrame = E0 * CFrame.new(lk.X * 0.9, lk.Y * 0.9, -1.5)
			pupil.CFrame = E0 * CFrame.new(lk.X * 1.05, lk.Y * 1.05, -2)
			-- la palpebra scende dall'alto: 0 aperto, 1 chiuso
			local h = 0.3 + 4 * st.lid
			lid.Size = Vector3.new(4.3, h, 0.4)
			lid.CFrame = E0 * CFrame.new(0, 2.1 - h / 2, -2.1)
			if st.starPos then
				star.CFrame = CFrame.new(st.starPos) * CFrame.Angles(0, t * 8, 0)
			end
			return true
		end, L)
		S.say(white, "LEGGIAMO!", c, 0.8)
		-- ogni lettera prende la mira quando si accende il suo cerchio, poi il punto resta fermo
		local function aim()
			if e.alive and (G.pos(e) - G.pos(u)).Magnitude < 50 then
				P = S.ground(G.pos(e))
			end
		end
		local function drop(i, t0)
			S.seq({
				{ t0, function()
					aim()
					S.warn(P, 3.5, 0.6, c)
					st.look = Vector3.new(0.7, (i == 1) and 0.5 or -0.1, 0)
				end },
				{ t0 + 0.35, function()
					local g = groups[i]
					local from = (F * slots[i]).Position
					S.anim(0.25, function(a)
						g.pos = from:Lerp(P + UP * 1.6, a * a)
					end)
					st.look = Vector3.new(0.4, -0.7, 0)
				end },
				{ t0 + 0.6, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = LETTERS[i].tx, c = c, size = 1.1 })
					S.fx("thud", { pos = P, r = 3 })
					S.hit(u, P, 3.5, 3 * k, { knock = 6, fx = item.fx, bag = w })
					local g = groups[i]
					for j = 1, #g.bars do
						S.fade(g.bars[j].p, 0.4)
					end
				end },
			})
		end
		drop(1, 0.4)
		drop(2, 1.05)
		drop(3, 1.7)
		S.seq({
			{ 2.4, function()
				st.look = Vector3.new(0.7, -0.6, 0)
				S.anim(0.25, function(a)
					st.lid = 0.55 * a
				end)
				S.say(white, "MMMH...?", c, 0.6)
				aim()
				S.warn(P, 4.5, 0.85, STAR)
			end },
			{ 3.0, function()
				S.anim(0.12, function(a)
					st.lid = 0.55 + 0.45 * a
				end, function()
					S.anim(0.2, function(a)
						st.lid = 1 - a
					end)
				end)
				S.show("label", E0.Position + UP * 4, { tx = "VISTA PERFETTA!", c = STAR, size = 1 })
				star.Transparency = 0
				local from = E0.Position
				S.anim(0.25, function(a)
					st.starPos = from:Lerp(P + UP * 2, a)
				end)
			end },
			{ 3.25, function()
				if not u.alive then
					return
				end
				S.show("sparkle", P + UP * 2, { c = STAR, n = 12, r = 4 })
				S.show("glyphs", P + UP * 5, { tx = "*", c = STAR, n = 6, mode = "orbit" })
				S.hit(u, P, 4.5, 6 * k, { knock = 12, stun = 1, fx = item.fx, bag = w })
				S.fade(star, 0.3)
			end },
			{ 3.6, function()
				for _, p in ipairs({ board, white, iris, pupil, lid, dots[1], dots[2], dots[3], dots[4] }) do
					S.fade(p, 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.occT or -10) < 4.2 then
				return
			end
			w.occT = G.now()
			chart(ps, item, w)
		end,
	}
end
