-- OCCHI A CUORICINO (stella O, beam): il raggio di cuoricini resta. Al primo colpo e poi ogni quarto ti
-- battono gli occhi, "TU-TUM!", e otto cuoricini ti volano fuori e si mettono in fila per terra attorno al
-- nemico disegnando un CUORE GIGANTE (l'avviso): "SEI NEL MIO CUORE...". I cuoricini battono sempre piu'
-- forte, poi si alzano tutti insieme e gli piombano addosso, "SMACK!": resta incantato, coi cuori in testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 180)
	local RED = Color3.fromRGB(230, 30, 80)
	local N = 8

	-- punto sulla curva del cuore (t da 0 a 2pi): x di lato, y verso l'alto del disegno
	local function curve(t)
		local x = 16 * math.sin(t) ^ 3
		local y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
		return x * 0.3, y * 0.3
	end

	local function heartRing(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.heartT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or RED
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local hs = {}
		for i = 1, N do
			local col = (i % 2 == 0) and c2 or c1
			hs[i] = {
				S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.5), color = col, life = L }),
				S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.5), color = col, life = L }),
				S.part({ size = Vector3.new(0.8, 0.8, 0.45), color = col, life = L }),
			}
		end
		local eye = (u.root.CFrame * CFrame.new(0, 1.5, -0.8)).Position
		local st = { pos = {}, scale = 1, beat = 0 }
		local goal = {}
		for i = 1, N do
			st.pos[i] = eye
			local x, y = curve((i - 0.5) / N * 2 * math.pi)
			goal[i] = P + side * x + d * (y + 1) + UP * 1
		end
		S.loop(function(dt, t)
			if not hs[1][1].Parent then
				return false
			end
			local s = st.scale * (1 + st.beat * math.max(0, math.sin(t * 14)) * 0.5)
			for i = 1, N do
				local q = st.pos[i]
				local cf = CFrame.lookAt(q, q - d) * CFrame.Angles(0, math.sin(t * 3 + i) * 0.3, 0)
				local h = hs[i]
				h[1].Size = Vector3.new(0.9, 0.9, 0.5) * s
				h[2].Size = h[1].Size
				h[3].Size = Vector3.new(0.8, 0.8, 0.45) * s
				h[1].CFrame = cf * CFrame.new(-0.28 * s, 0.2 * s, 0)
				h[2].CFrame = cf * CFrame.new(0.28 * s, 0.2 * s, 0)
				h[3].CFrame = cf * CFrame.new(0, -0.12 * s, 0) * CFrame.Angles(0, 0, math.pi / 4)
			end
			return true
		end, L)
		S.show("label", G.pos(u) + UP * 4.5, { tx = "TU-TUM!", c = c2, size = 0.9 })
		-- i cuoricini volano a disegnare il cuore attorno al nemico
		for i = 1, N do
			local g = goal[i]
			S.seq({ { 0.04 * i, function()
				S.anim(0.5, function(a)
					st.pos[i] = eye:Lerp(g, S.ease.out(a)) + UP * (3 * 4 * a * (1 - a))
				end)
			end } })
		end
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.warn(P + d, 5, 1.1, c)
				S.say(P + UP * 6, "SEI NEL MIO CUORE...", c1, 1)
				S.anim(0.6, function(a)
					st.beat = a
				end)
			end },
			{ 1.4, function()
				-- tutti insieme verso il centro, in alto, e poi giu'
				local from = {}
				for i = 1, N do
					from[i] = st.pos[i]
				end
				S.anim(0.4, function(a)
					for i = 1, N do
						local top = P + UP * (4 - 2.5 * a * a)
						st.pos[i] = from[i]:Lerp(top, S.ease.inOut(a))
					end
					st.beat = 1 - a
				end)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SMACK!", c = c2, size = 1.3 })
				S.show("confetti", P + UP * 3, { c = c1, c2 = c2, n = 22, r = 4 })
				S.flash(P + UP * 2, c1, 6)
				local n, list = S.hit(u, P + d, 5, 11 * k, { knock = 10, up = 6, fx = item.fx, bag = bag })
				for i = 1, n do
					S.status(list[i].u, "charm", 1.6)
				end
				S.show("glyphs", P + UP * 4, { tx = "♥", c = c1, n = 8 })
				st.scale = 1.5
				local from = {}
				for i = 1, N do
					from[i] = st.pos[i]
				end
				S.anim(0.5, function(a)
					for i = 1, N do
						local ang = i / N * 2 * math.pi
						st.pos[i] = from[i] + Vector3.new(math.cos(ang), 0.6, math.sin(ang)) * 6 * a
					end
					st.scale = 1.5 * (1 - a) + 0.2
				end)
			end },
			{ 2.3, function()
				S.say(P + UP * 5, "SOSPIRO...", c1, 0.6)
				for i = 1, N do
					for j = 1, 3 do
						S.remove(hs[i][j])
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.heartT or 0) then
				return
			end
			G.after(0.1, function()
				heartRing(ps, item, w)
			end, "occhi_a_cuoricino")
		end,
	}
end
