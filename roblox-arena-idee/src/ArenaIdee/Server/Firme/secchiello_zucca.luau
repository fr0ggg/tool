-- SECCHIELLO DI ZUCCA (stella S, shoot): le caramelle appiccicose a ventaglio restano. Al primo lancio e poi
-- ogni cinque, davanti al nemico spunta un SECCHIELLO-ZUCCA gigante col sorriso intagliato e dentro si muove
-- qualcosa: "DOLCETTO?". Ne esce un VERME GOMMOSO a strisce lunghissimo che si curva sopra di lui e, "SPLAT!",
-- gli si spiaccica addosso (il cerchio e' l'avviso). Si rialza e lo frusta di lato come una liquirizia:
-- "SCIAF!", resta appiccicoso. Poi si rituffa nel secchiello, che sgranocchia contento e lancia coriandoli
-- di caramelle: "GNAM! GRAZIE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(245, 135, 30)
	local BLACK = Color3.fromRGB(30, 25, 30)
	local LIME = Color3.fromRGB(150, 230, 70)
	local PINK = Color3.fromRGB(255, 110, 170)
	local N = 8
	local LEN = 7

	local function worm(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.vermeT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or ORANGE
		local c = G.fxColor(item.fx, LIME)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(S.ground(G.pos(u)), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P - d * 5.5
		local L = 3.1
		local pail = S.part({ shape = "Cylinder", size = Vector3.new(3, 3.6, 3.6), color = cO, life = L })
		local eyeL = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.6, 0.7), color = BLACK, life = L })
		local eyeR = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.6, 0.7), color = BLACK, life = L })
		local grin = S.part({ size = Vector3.new(0.2, 0.4, 1.8), color = BLACK, life = L })
		local handle = S.part({ size = Vector3.new(0.25, 0.25, 4), color = BLACK, life = L })
		local segs = {}
		for i = 1, N do
			local sz = 1.3 - i * 0.04
			segs[i] = S.part({ shape = "Ball", size = Vector3.new(sz, sz, sz), color = (i % 2 == 0) and PINK or c, life = L })
		end
		-- rise = secchiello fuori da terra, out = quanto verme e' fuori, bend = curva (1 = steso sul nemico),
		-- h = direzione verso cui si piega, wig = dimenarsi
		local st = { rise = 0, out = 0, bend = 0, h = d, wig = 1 }
		S.loop(function(dt, t)
			if not pail.Parent then
				return false
			end
			local base = B + UP * (1.5 - 3.4 * (1 - st.rise))
			local F = S.face(base, -d)
			pail.CFrame = F * CFrame.Angles(0, 0, math.pi / 2)
			eyeL.CFrame = F * CFrame.new(-0.6, 0.5, -1.8) * CFrame.Angles(0, math.pi / 2, 0)
			eyeR.CFrame = F * CFrame.new(0.6, 0.5, -1.8) * CFrame.Angles(0, math.pi / 2, 0)
			grin.CFrame = F * CFrame.new(0, -0.5, -1.8) * CFrame.Angles(0, math.pi / 2, 0)
			handle.CFrame = F * CFrame.new(0, 1.9 + math.sin(t * 6) * 0.1, 0) * CFrame.Angles(0, math.pi / 2, 0)
			-- verme ad arco: ogni pezzo gira un po' di piu' verso h
			local p = base + UP * 1.2
			local step = LEN * st.out / N
			local turn = st.bend * (math.pi / 2 + 0.25)
			for i = 1, N do
				local a = turn * i / N + math.sin(t * 9 + i) * 0.12 * st.wig
				local dv = UP * math.cos(a) + st.h * math.sin(a)
				p = p + dv * step
				segs[i].CFrame = CFrame.new(p)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(pail, "DOLCETTO?", cO, 0.7)
		S.warn(P, 4, 0.75, c)
		S.seq({
			{ 0.25, function()
				S.anim(0.35, function(a)
					st.out = S.ease.out(a)
				end)
			end },
			{ 0.7, function()
				S.anim(0.3, function(a)
					st.bend = S.ease.inOut(a)
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				st.wig = 0.2
				S.show("label", P + UP * 5, { tx = "SPLAT!", c = c, size = 1 })
				S.hit(u, P, 4, 5 * k, { knock = 6, slow = 1.2, fx = item.fx, bag = bag })
			end },
			{ 1.25, function()
				st.wig = 1
				S.anim(0.35, function(a)
					st.bend = 1 - 0.7 * a
					st.h = (d * (1 - a) + side * a).Unit
				end)
				S.warn(P, 4.8, 0.75, PINK)
				S.say(segs[N], "UN'ALTRA?", PINK, 0.6)
			end },
			{ 1.75, function()
				S.anim(0.25, function(a)
					local ang = -math.pi / 2 * a
					st.bend = 0.3 + 0.7 * a
					st.h = (side * math.cos(ang) + d * -math.sin(ang)).Unit
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SCIAF!", c = PINK, size = 1.2 })
				local _, list = S.hit(u, P, 4.8, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sticky", 1.5, 1, u)
				end
			end },
			{ 2.3, function()
				S.anim(0.35, function(a)
					st.out = 1 - a
					st.bend = 0.3 * (1 - a)
				end)
			end },
			{ 2.7, function()
				S.say(pail, "GNAM! GRAZIE!", cO, 0.6)
				S.show("confetti", B + UP * 2, { c = c, c2 = PINK, n = 12 })
				S.anim(0.35, function(a)
					st.rise = 1 - a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.vermeT or 0) then
				return
			end
			worm(ps, item, w)
		end,
	}
end
