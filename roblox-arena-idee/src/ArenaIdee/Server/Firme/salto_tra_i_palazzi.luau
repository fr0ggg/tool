-- SALTO TRA I PALAZZI (stella Q, move): un balzo lunghissimo da un tetto all'altro, come sempre. In piu' fra
-- te e il nemico spuntano tre PALAZZI e una sagoma di eroe col mantello ci corre sopra: "HOP! HOP! HOP!".
-- Dall'ultimo, il piu' alto, sporge l'asta della bandiera: la sagoma ci si appende e fa due giri completi come
-- un ginnasta alla sbarra, "OOOP!" (il cerchio e' l'avviso), poi si lancia a piedi uniti attraverso il nemico.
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
		local L = 3.7
		-- tre palazzi: due tetti per i salti e un palazzo alto prima del nemico, con l'asta della bandiera
		local spots = { O:Lerp(P - d * 4.5, 0.35), O:Lerp(P - d * 4.5, 0.68), P - d * 4.5 }
		local hs = { 4.5, 6, 7.5 }
		local roofs = {}
		for i = 1, 3 do
			local h = hs[i]
			local w = 3.6
			roofs[i] = {
				{ S.part({ size = Vector3.new(w, h, w), color = WALL, mat = "Brick", life = L }), CFrame.new(0, h / 2, 0) },
				{ S.part({ size = Vector3.new(w + 0.4, 0.4, w + 0.4), color = ROOF, mat = "Slate", life = L }), CFrame.new(0, h + 0.2, 0) },
				{ S.part({ size = Vector3.new(w * 0.5, h * 0.4, 0.1), color = WIN, neon = true, life = L }), CFrame.new(0, h * 0.5, -w / 2 - 0.06) },
			}
		end
		-- l'asta orizzontale che sporge dal palazzo alto verso il nemico, con la bandierina
		local barH = hs[3] - 1.4
		table.insert(roofs[3], { S.part({ shape = "Cylinder", size = Vector3.new(3.2, 0.25, 0.25), color = DARK, mat = "Metal", life = L }), CFrame.new(0, barH, -3.4) * CFrame.Angles(0, math.pi / 2, 0) })
		table.insert(roofs[3], { S.part({ size = Vector3.new(0.08, 1, 1.4), color = cCape, mat = "Fabric", life = L }), CFrame.new(0, barH - 0.6, -4.2) })
		local Bp = spots[3] + d * 4.9 + UP * barH
		local body = S.part({ size = Vector3.new(0.9, 1.8, 0.6), color = cBody, transp = 1, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cBody, transp = 1, life = L })
		local cape = S.part({ shape = "Wedge", size = Vector3.new(1, 2.2, 1.2), color = cCape, mat = "Fabric", transp = 1, life = L })
		local st = { y = { -6, -6, -7.5 }, hero = O + UP * 1, show = false, tilt = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			for i = 1, 3 do
				local base = CFrame.lookAt(spots[i], spots[i] + d) * CFrame.new(0, st.y[i], 0)
				for j = 1, #roofs[i] do
					roofs[i][j][1].CFrame = base * roofs[i][j][2]
				end
			end
			if st.show then
				local cf = CFrame.lookAt(st.hero, st.hero + d) * CFrame.Angles(st.tilt, 0, 0)
				body.CFrame = cf * CFrame.new(0, 0.9, 0)
				head.CFrame = cf * CFrame.new(0, 2.25, 0)
				cape.CFrame = cf * CFrame.new(0, 1, 0.55) * CFrame.Angles(0.35 + math.sin(t * 18) * 0.15, math.pi, 0)
			end
			return true
		end, L)
		for i = 1, 3 do
			G.after((i - 1) * 0.12, function()
				local h0 = st.y[i]
				S.anim(0.25, function(a)
					st.y[i] = h0 * (1 - S.ease.back(a))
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
		G.after(0.25, function()
			st.show = true
			body.Transparency, head.Transparency, cape.Transparency = 0, 0, 0
			S.say(O + UP * 4, "DA UN TETTO ALL'ALTRO!", cCape, 0.7)
		end, "salto via")
		jump(0.3, O + UP * 1, spots[1] + UP * hs[1], 5, 0.28, "HOP!")
		jump(0.62, spots[1] + UP * hs[1], spots[2] + UP * hs[2], 4, 0.28, "HOP!")
		jump(0.94, spots[2] + UP * hs[2], spots[3] + UP * hs[3], 4, 0.28, "HOP!", function()
			-- si appende all'asta e fa due giri completi, come alla sbarra
			local R = 2.2
			S.show("label", Bp + UP * 3, { tx = "OOOP!", c = cCape, size = 1 })
			S.warn(P + d * 1.5, 4.5, 0.8, c)
			S.anim(0.6, function(a)
				local th = a * math.pi * 4
				st.hero = Bp + (d * math.sin(th) - UP * math.cos(th)) * R - UP * 1
				st.tilt = -th
			end, function()
				st.tilt = 0
				if not u.alive then
					return
				end
				S.say(Bp + UP * 3, "PIEDI UNITI!", cCape, 0.6)
				-- si lancia a piedi uniti attraverso il nemico
				local from = st.hero
				local land = S.ground(P + d * 3) + UP * 0.2
				local seen, last = {}, from
				S.anim(0.3, function(a)
					st.hero = from:Lerp(land, a) + UP * (2 * 4 * a * (1 - a))
					if u.alive then
						S.sweep(u, last, st.hero + UP, 2.6, 11 * k, { knock = 26, up = 10, stun = 0.3, fx = item.fx, bag = bag }, seen)
					end
					last = st.hero + UP
				end, function()
					if not u.alive then
						return
					end
					S.show("label", land + UP * 5, { tx = "ATTERRAGGIO!", c = ROOF, size = 1.2 })
					S.show("ring", land + UP, { c = WALL, r = 5, n = 2 })
					S.hit(u, land, 4, 3 * k, { knock = 14, fx = item.fx, bag = bag })
				end)
			end)
		end)
		G.after(2.9, function()
			for i = 1, 3 do
				for j = 1, #roofs[i] do
					S.fade(roofs[i][j][1], 0.3)
				end
			end
			S.fade(body, 0.3)
			S.fade(head, 0.3)
			S.fade(cape, 0.3)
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
