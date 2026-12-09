-- SALTO TRA I PALAZZI (stella Q, move): un balzo lunghissimo da un tetto all'altro, come sempre. In piu' fra
-- te e il nemico spuntano dal terreno tre TETTI di palazzo uno dopo l'altro, con l'antenna storta e il
-- comignolo, e una sagoma di eroe col mantello ci corre sopra saltando di tetto in tetto: "HOP! HOP!".
-- L'ultimo tetto e' una terrazza proprio sotto i piedi del nemico (il cerchio e' l'avviso): la sagoma ci
-- piomba sopra a piedi uniti, "SBADABUM!", la terrazza fa da trampolino e lui schizza in aria. Onda finale.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WALL = Color3.fromRGB(150, 110, 90)
	local ROOF = Color3.fromRGB(190, 70, 50)
	local DARK = Color3.fromRGB(30, 35, 60)
	local BLUE = Color3.fromRGB(40, 90, 200)
	local WIN = Color3.fromRGB(255, 225, 120)

	local function act(ps, item)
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
		local cCape = item.colors[1] or BLUE
		local cBody = item.colors[2] or DARK
		local c = G.fxColor(item.fx, ROOF)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.4
		local spots = { O:Lerp(P, 0.33), O:Lerp(P, 0.64), P }
		local hs = { 4.5, 6, 1.4 }
		local roofs = {}
		for i = 1, 3 do
			local h = hs[i]
			local w = (i == 3) and 5.5 or 3.6
			roofs[i] = {
				{ S.part({ size = Vector3.new(w, h, w), color = WALL, mat = "Brick", life = L }), CFrame.new(0, h / 2, 0) },
				{ S.part({ size = Vector3.new(w + 0.4, 0.4, w + 0.4), color = ROOF, mat = "Slate", life = L }), CFrame.new(0, h + 0.2, 0) },
				{ S.part({ size = Vector3.new(0.8, 1.4, 0.8), color = ROOF, mat = "Brick", life = L }), CFrame.new(w / 2 - 0.7, h + 1, w / 2 - 0.7) },
				{ S.part({ size = Vector3.new(0.12, 2.2, 0.12), color = DARK, mat = "Metal", life = L }), CFrame.new(-w / 2 + 0.6, h + 1.3, 0) * CFrame.Angles(0, 0, 0.3) },
				{ S.part({ size = Vector3.new(w * 0.5, h * 0.4, 0.1), color = WIN, neon = true, life = L }), CFrame.new(0, h * 0.5, -w / 2 - 0.06) },
			}
		end
		local body = S.part({ size = Vector3.new(0.9, 1.8, 0.6), color = cBody, transp = 1, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cBody, transp = 1, life = L })
		local cape = S.part({ shape = "Wedge", size = Vector3.new(1, 2.2, 1.2), color = cCape, mat = "Fabric", transp = 1, life = L })
		local st = { y = { -6, -6, -2 }, hero = O + UP * 1, show = false, sink = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			for i = 1, 3 do
				local base = CFrame.lookAt(spots[i], spots[i] + d) * CFrame.new(0, st.y[i] - ((i == 3) and st.sink or 0), 0)
				for j = 1, #roofs[i] do
					roofs[i][j][1].CFrame = base * roofs[i][j][2]
				end
			end
			if st.show then
				local cf = CFrame.lookAt(st.hero, st.hero + d)
				body.CFrame = cf * CFrame.new(0, 0.9, 0)
				head.CFrame = cf * CFrame.new(0, 2.25, 0)
				cape.CFrame = cf * CFrame.new(0, 1, 0.55) * CFrame.Angles(0.35 + math.sin(t * 18) * 0.15, math.pi, 0)
			end
			return true
		end, L)
		for i = 1, 3 do
			G.after((i - 1) * 0.12, function()
				S.anim(0.25, function(a)
					st.y[i] = ((i == 3) and -2 or -6) * (1 - S.ease.back(a))
				end)
			end, "salto tetto")
		end
		-- la sagoma salta di tetto in tetto
		local function jump(t0, from, to, arc, dur, word, done)
			G.after(t0, function()
				if not (u.alive and body.Parent) then
					return
				end
				S.anim(dur, function(a)
					st.hero = from:Lerp(to, a) + UP * (arc * 4 * a * (1 - a))
				end, function()
					if word then
						S.show("label", to + UP * 3.5, { tx = word, c = cCape, size = 0.8 })
					end
					if done then
						done()
					end
				end)
			end, "salto sagoma")
		end
		G.after(0.4, function()
			st.show = true
			body.Transparency, head.Transparency, cape.Transparency = 0, 0, 0
			S.say(O + UP * 4, "DA UN TETTO ALL'ALTRO!", cCape, 0.7)
		end, "salto via")
		jump(0.45, O + UP * 1, spots[1] + UP * hs[1], 5, 0.4, "HOP!")
		jump(0.95, spots[1] + UP * hs[1], spots[2] + UP * hs[2], 4, 0.4, "HOP!")
		G.after(1.15, function()
			if u.alive then
				S.warn(P, 3.8, 0.9, c)
			end
		end, "salto avviso")
		jump(1.45, spots[2] + UP * hs[2], P + UP * hs[3], 7, 0.55, nil, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "SBADABUM!", c = ROOF, size = 1.4 })
			S.show("props", P + UP * 2, { c = ROOF, c2 = WALL, n = 10, mode = "cube", size = 0.5 })
			S.hit(u, P, 3.8, 10 * k, { knock = 6, up = 30, stun = 0.3, fx = item.fx, bag = bag })
			S.warn(P, 6, 0.6, c)
			S.anim(0.35, function(a)
				st.sink = 1.2 * math.sin(a * math.pi)
			end)
		end)
		G.after(2.6, function()
			if not u.alive then
				return
			end
			S.show("ring", P + UP, { c = WALL, r = 6, n = 2 })
			S.hit(u, P, 6, 3 * k, { knock = 14, fx = item.fx, bag = bag })
		end, "salto onda")
		G.after(2.85, function()
			for i = 1, 3 do
				for j = 1, #roofs[i] do
					S.fade(roofs[i][j][1], 0.4)
				end
			end
			S.fade(body, 0.4)
			S.fade(head, 0.4)
			S.fade(cape, 0.4)
		end, "salto fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				act(ps, item)
			end, "salto_tra_i_palazzi")
		end,
	}
end
