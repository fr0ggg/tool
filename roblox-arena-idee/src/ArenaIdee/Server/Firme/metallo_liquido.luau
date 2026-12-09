-- METALLO LIQUIDO (stella M, transform): diventi una pozza di metallo che scivola via, come sempre. In piu'
-- una goccia d'argento si stacca da te, scivola sotto il nemico (il cerchio e' l'avviso) e non sa che forma
-- prendere: "PALLA?" ... "CUBO?" ... "PAPERELLA?" ... e alla fine "MOLLA!": si arrotola in una molla
-- d'argento schiacciata sotto i suoi piedi che scatta, "BOING!", e lo spara in aria. Poi la molla dondola,
-- si squaglia di nuovo e torna da te strisciando: "SLURP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local BEAK = Color3.fromRGB(255, 170, 40)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)
	local NAMES = { "PALLA?", "CUBO?", "PAPERELLA?" }

	local function morph(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or SILVER)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local function metal(spec)
			spec.color = c
			spec.mat = "Metal"
			spec.life = 3.6
			spec.transp = 1
			return S.part(spec)
		end
		local pool = metal({ shape = "Cylinder", size = Vector3.new(0.2, 3, 3) })
		pool.Transparency = 0
		S.anim(0.4, function(a)
			pool.CFrame = CFrame.new(O:Lerp(P, a) + UP * 0.1) * ROT
		end)
		S.say(pool, "BLOB BLOB...", c, 0.6)
		S.warn(P, 3.4, 1.75, c)
		-- le forme che prova
		local shapes = {
			{ metal({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), cf = CFrame.new(P + UP * 1.2) }) },
			{ metal({ size = Vector3.new(2.2, 2.2, 2.2), cf = S.face(P + UP * 1.1, d) * CFrame.Angles(0, 0.6, 0) }) },
			{
				metal({ shape = "Ball", size = Vector3.new(2.4, 1.8, 2.8), cf = S.face(P + UP * 0.9, -d) }),
				metal({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), cf = S.face(P + UP * 2.2 - d * 0.9, -d) }),
				metal({ shape = "Wedge", size = Vector3.new(0.6, 0.4, 0.7), cf = S.face(P + UP * 2.1 - d * 1.8, -d) }),
			},
		}
		shapes[3][3].Color = BEAK
		local function show(n)
			for i = 1, 3 do
				for j = 1, #shapes[i] do
					shapes[i][j].Transparency = (i == n) and 0 or 1
				end
			end
		end
		for n = 1, 3 do
			S.seq({ { 0.4 + (n - 1) * 0.25, function()
				show(n)
				S.show("label", P + UP * 5, { tx = NAMES[n], c = c, size = 0.8 })
				S.fx("poof", { c = c, pos = P + UP, r = 1.2 })
			end } })
		end
		-- la molla
		local coils = {}
		for i = 1, 5 do
			coils[i] = metal({ shape = "Cylinder", size = Vector3.new(0.35, 3, 3) })
		end
		local st = { h = 0.25, on = false }
		S.loop(function()
			if not coils[1].Parent then
				return false
			end
			if st.on then
				for i = 1, 5 do
					coils[i].CFrame = CFrame.new(P + UP * (0.2 + (i - 1) * st.h)) * CFrame.Angles(0, i * 0.5, 0) * ROT * CFrame.Angles(0.15, 0, 0)
				end
			end
			return true
		end, 3.6)
		S.seq({
			{ 1.15, function()
				show(0)
				st.on = true
				for i = 1, 5 do
					coils[i].Transparency = 0
				end
				S.show("label", P + UP * 6, { tx = "...MOLLA!", c = c, size = 1 })
				S.say(P + UP * 3, "NNNGH...", c, 0.6)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.h = 0.25 + 1.25 * a
				end)
				S.show("label", P + UP * 8, { tx = "BOING!", c = c, size = 1.4 })
				S.fx("jump", { c = c, pos = P })
				S.hit(u, P, 3.4, 10 * k, { knock = 6, up = 34, fx = item.fx, bag = bag })
			end },
			{ 1.9, function()
				S.anim(0.7, function(a)
					st.h = 1.5 - 1.2 * a + 0.3 * math.sin(a * 18) * (1 - a)
				end)
			end },
			-- si squaglia e torna
			{ 2.6, function()
				for i = 1, 5 do
					S.remove(coils[i])
				end
				S.show("label", P + UP * 4, { tx = "SLURP!", c = c, size = 0.8 })
				S.anim(0.5, function(a)
					if pool.Parent and u.alive then
						pool.CFrame = CFrame.new(P:Lerp(S.ground(G.pos(u)), a) + UP * 0.1) * ROT
					end
				end, function()
					S.remove(pool)
					for i = 1, 3 do
						for j = 1, #shapes[i] do
							S.remove(shapes[i][j])
						end
					end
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
			G.after(0.15, function()
				morph(ps, item)
			end, "metallo liquido")
		end,
	}
end
