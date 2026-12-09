-- CORRETTORE AUTOMATICO (stella O, beam): il raggio che confonde resta. Al primo colpo e poi ogni quarto,
-- sopra il nemico spuntano quattro tasselli bianchi con scritto "C I A O" e sotto compare la riga rossa a
-- zigzag degli errori (il cerchio a terra e' l'avviso). Arriva la matitona: "FORSE INTENDEVI...?", passa sui
-- tasselli, che fanno la capriola e diventano "B O O M". Poi i tasselli gli piombano in testa uno dopo
-- l'altro: "CORRETTO!", e lui non sa piu' da che parte andare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local INK = Color3.fromRGB(25, 25, 30)
	local WOOD = Color3.fromRGB(240, 200, 120)
	local OLD = { "C", "I", "A", "O" }
	local NEW = { "B", "O", "O", "M" }

	local function fix(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.fixT = G.now() + 3.5
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local H = 7.5
		local tiles, home = {}, {}
		for i = 1, 4 do
			tiles[i] = S.part({ size = Vector3.new(2, 2, 0.5), color = cW, life = L })
			home[i] = P + UP * H + side * ((i - 2.5) * 2.3)
		end
		local zig = {}
		for i = 1, 6 do
			zig[i] = S.part({ size = Vector3.new(1.7, 0.25, 0.25), color = cR, neon = true, life = 2.3 })
		end
		local pen = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.8, 0.8), color = cR, life = L })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = WOOD, life = L })
		-- pos[i] = dove sta il tassello, flip[i] = capriola, drop = discesa, pen = dove sta la matita
		local st = { pos = {}, flip = {}, shake = 0, pen = P + UP * (H + 6) - side * 9 }
		for i = 1, 4 do
			st.pos[i] = home[i]
			st.flip[i] = 0
		end
		S.loop(function(dt, t)
			if not tiles[1].Parent then
				return false
			end
			for i = 1, 4 do
				local q = st.pos[i] + UP * math.sin(t * 4 + i) * 0.15
				q = q + side * math.sin(t * 50 + i) * 0.12 * st.shake
				tiles[i].CFrame = CFrame.lookAt(q, q - d) * CFrame.Angles(0, st.flip[i] * math.pi * 2, 0)
			end
			for i = 1, 6 do
				if zig[i].Parent then
					local a = (i - 3.5) * 1.5
					zig[i].CFrame = CFrame.lookAt(P + UP * (H - 1.6) + side * a, P + UP * (H - 1.6) + side * a + d)
						* CFrame.Angles(0, math.pi / 2 + ((i % 2 == 0) and 0.5 or -0.5), 0)
				end
			end
			local pc = CFrame.lookAt(st.pen, st.pen + UP) * CFrame.Angles(0, 0, 0)
			pen.CFrame = CFrame.new(st.pen) * CFrame.Angles(0, 0, math.pi / 2 + 0.4)
			tip.CFrame = pen.CFrame * CFrame.new(-2.6, 0, 0)
			return u.alive
		end, L)
		local function letters(set, life)
			for i = 1, 4 do
				S.say(st.pos[i] - UP * 4, set[i], INK, life)
			end
		end
		letters(OLD, 0.9)
		S.say(P + UP * (H + 2.5), "CIAO?", cW, 0.6)
		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				S.warn(P, 4.5, 1.75, c)
				S.show("label", P + UP * (H + 3.5), { tx = "FORSE INTENDEVI...?", c = cR, size = 0.9 })
				local from = st.pen
				S.anim(0.5, function(a)
					st.pen = from:Lerp(home[1] + UP * 2.5 - side * 1.5, S.ease.out(a))
				end)
			end },
			{ 0.9, function()
				if not u.alive then
					return
				end
				local from = st.pen
				S.anim(0.6, function(a)
					st.pen = from:Lerp(home[4] + UP * 2.5 + side * 1.5, a)
				end)
				for i = 1, 4 do
					G.after(0.12 * i, function()
						S.anim(0.25, function(a)
							st.flip[i] = S.ease.out(a)
						end)
						S.say(st.pos[i] - UP * 4, NEW[i], cR, 1.2 - 0.12 * i)
						S.fx("pop", { c = cW, pos = st.pos[i], r = 1 })
					end, "correttore lettera")
				end
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				st.shake = 1
				S.show("label", P + UP * (H + 3.5), { tx = "BOOM!", c = cR, size = 1.3 })
				S.fade(pen, 0.3)
				S.fade(tip, 0.3)
			end },
			{ 1.95, function()
				st.shake = 0
				for i = 1, 4 do
					G.after(0.06 * i, function()
						local from = st.pos[i]
						local goal = P + UP * (1 + i * 0.5) + side * ((i - 2.5) * 0.4)
						S.anim(0.14, function(a)
							st.pos[i] = from:Lerp(goal, a * a)
						end)
					end, "correttore cade")
				end
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CORRETTO!", c = cR, size = 1.3 })
				S.fx("thud", { pos = P, r = 3 })
				local n, list = S.hit(u, P, 4.5, 9 * k, { knock = 10, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5)
				end
				S.show("glyphs", P + UP * 3, { tx = "?!", c = cR, n = 6 })
			end },
			{ 2.6, function()
				for i = 1, 4 do
					S.fade(tiles[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.fixT or 0) then
				return
			end
			G.after(0.1, function()
				fix(ps, item, w)
			end, "correttore_automatico")
		end,
	}
end
