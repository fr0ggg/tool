-- MELANZANA (stella H, mischia): le mazzate normali restano. Al primo colpo e poi ogni quinto la melanzana
-- fa "CRAC!" e si apre in due MEZZE MELANZANE RIPIENE, che diventano due barchette con la vela di basilico.
-- Atterrano ai due lati del nemico e gli navigano incontro sul prato, dondolando, "BARCHETTE IN ARRIVO!"
-- (il cerchio e' l'avviso), finche' si scontrano proprio su di lui: "TOC!". Poi il ripieno salta fuori
-- tutto insieme, pangrattato e cubetti di formaggio: "RIPIENO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(110, 50, 140)
	local FILL = Color3.fromRGB(235, 200, 120)
	local BASIL = Color3.fromRGB(60, 160, 60)
	local CHEESE = Color3.fromRGB(250, 235, 170)

	local function boats(ps, item, w)
		local u = ps.unit
		local e = S.enemy(u, 32)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PURPLE
		local cL = item.colors[2] or BASIL
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		S.show("label", G.pos(u) + UP * 5, { tx = "CRAC!", c = cP, size = 0.8 })
		S.say(u.model, "BARCHETTE IN ARRIVO!", cL, 0.9)
		local hull, fill, sail = {}, {}, {}
		for i = 1, 2 do
			hull[i] = S.part({ shape = "Ball", size = Vector3.new(4, 1.4, 1.8), color = cP, life = L })
			fill[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.5, 3.4), color = FILL, life = L })
			sail[i] = S.part({ size = Vector3.new(0.15, 1.8, 1.4), color = cL, mat = "Grass", life = L })
		end
		-- x: distanza dal centro lungo il lato (+/-); y: alzata in volo
		local st = { x = { 9, 9 }, y = { 0, 0 }, sink = 0 }
		S.loop(function(dt, t)
			if not hull[1].Parent then
				return false
			end
			for i = 1, 2 do
				local sg = (i == 1) and -1 or 1
				local bob = math.sin(t * 9 + i * 2) * 0.25
				local q = P + side * sg * st.x[i] + UP * (0.5 + st.y[i] + bob - st.sink)
				local cf = CFrame.lookAt(q, q - side * sg) * CFrame.Angles(0, 0, math.sin(t * 7 + i) * 0.15)
				hull[i].CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				fill[i].CFrame = cf * CFrame.new(0, 0.55, 0) * CFrame.Angles(0, math.pi / 2, math.pi / 2)
				sail[i].CFrame = cf * CFrame.new(0, 1.7, 0.2)
			end
			return u.alive
		end, L)
		-- in volo dalla tua mano fino ai lati del nemico
		S.anim(0.35, function(a)
			for i = 1, 2 do
				st.y[i] = 6 * math.sin(a * math.pi)
				st.x[i] = 9 + 3 * (1 - a)
			end
		end)
		S.warn(P, 3.5, 1.05, c)
		S.seq({
			{ 0.4, function()
				S.show("label", P + side * 9 + UP * 3, { tx = "SPLASH!", c = cL, size = 0.6 })
				S.anim(0.65, function(a)
					local x = 9 * (1 - S.ease.inOut(a)) + 1
					st.x[1] = x
					st.x[2] = x
				end)
			end },
			{ 1.05, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TOC!", c = cP, size = 1.1 })
				S.shake(P, 0.6)
				S.hit(u, P, 3.5, 6 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.6, FILL)
			end },
			{ 1.65, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 6, { tx = "RIPIENO!", c = FILL, size = 1.2 })
				S.show("props", P + UP * 2, { c = FILL, c2 = CHEESE, n = 12, size = 0.4 })
				S.show("confetti", P + UP * 2, { c = CHEESE, c2 = cL, n = 10 })
				S.hit(u, P, 4.5, 5 * k, { knock = 12, up = 12, slow = 1.2, fx = item.fx, bag = bag })
				for i = 1, 2 do
					S.fade(fill[i], 0.2)
				end
				S.anim(0.6, function(a)
					st.sink = 1.5 * a
				end)
			end },
			{ 2.3, function()
				for i = 1, 2 do
					S.fade(hull[i], 0.3)
					S.fade(sail[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not (w and ps.unit and ps.unit.alive) then
				return
			end
			if w.n ~= 1 and w.n % 5 ~= 0 then
				return
			end
			if w.barcUntil and G.now() < w.barcUntil then
				return
			end
			w.barcUntil = G.now() + 4
			boats(ps, item, w)
		end,
	}
end
