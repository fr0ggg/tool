-- NUOTARE (stella R, move): nuoti nell'aria come in piscina, come sempre. In piu' da te fino al nemico si
-- stendono per terra due CORSIE GALLEGGIANTI a palline, e in mezzo spunta un nuotatore fatto solo di cuffia,
-- occhialini e due braccia che fa lo stile libero sul pavimento asciutto: "SPLASH! SPLASH!", a ogni bracciata
-- uno schizzo. Arrivato in fondo (il cerchio e' l'avviso) grida "VIRATA!": sparisce di testa, spuntano due
-- pinne che sbattono sul nemico con un gran "SPLAAASH!". Poi la cuffia riemerge: "ARIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(80, 170, 240)
	local RED = Color3.fromRGB(225, 60, 60)
	local SKIN = Color3.fromRGB(240, 200, 160)
	local DARK = Color3.fromRGB(30, 30, 40)

	local function swim(ps, item)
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
		local cA = item.colors[1] or WATER
		local cW = item.colors[2] or Color3.fromRGB(245, 245, 245)
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = S.ground(G.pos(u) + d * 3)
		local B = P - d * 3.5
		local E = P + d * 2
		local len = (E - A).Magnitude
		local L = 3.5
		local mid = (A + E) / 2
		local pool = S.part({ size = Vector3.new(5.6, 0.1, len), color = cA, transp = 0.45, mat = "Glass", cf = CFrame.lookAt(mid + UP * 0.05, mid + UP * 0.05 + d), life = L })
		local buoys = {}
		for i = 1, 12 do
			buoys[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = (i % 2 == 0) and cW or RED, life = L })
		end
		local cap = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = cA, life = L })
		local gog = S.part({ size = Vector3.new(1.5, 0.35, 0.3), color = DARK, mat = "Glass", life = L })
		local arms, hands, fins = {}, {}, {}
		for i = 1, 2 do
			arms[i] = S.part({ size = Vector3.new(0.5, 0.5, 2.6), color = SKIN, life = L })
			hands[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = SKIN, life = L })
			fins[i] = S.part({ size = Vector3.new(1.3, 0.25, 2), color = cA, cf = CFrame.new(B - UP * 6), life = L })
		end
		-- s: avanzamento sulla corsia; ang: giro delle braccia; dive: testa sotto (0..1); kick: pinne (0 su, 1 a terra)
		local st = { s = 0, ang = 0, spd = 0, dive = 0, kick = -1, strokes = 0 }
		S.loop(function(dt, t)
			if not cap.Parent then
				return false
			end
			for i = 1, 12 do
				local j = (i - 1) % 6
				local s = (i <= 6) and 1 or -1
				buoys[i].CFrame = CFrame.new(A + d * (len * (j + 0.5) / 6) + side * (2.8 * s) + UP * (0.4 + math.sin(t * 4 + j) * 0.12))
			end
			st.ang = st.ang + st.spd * dt
			local H = A:Lerp(B, st.s) + side * (math.sin(t * 8) * 0.2) + UP * (0.9 - st.dive * 3)
			cap.CFrame = CFrame.lookAt(H, H + d)
			gog.CFrame = cap.CFrame * CFrame.new(0, 0, -0.75)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local th = -st.ang - (i - 1) * math.pi
				local v = d * math.cos(th) + UP * math.sin(th)
				local sh = H + side * (1.1 * s)
				local ac = sh + v * 1.4
				arms[i].CFrame = CFrame.lookAt(ac, ac + v)
				hands[i].CFrame = CFrame.new(sh + v * 2.8)
				arms[i].Transparency = st.dive > 0.5 and 1 or 0
				hands[i].Transparency = st.dive > 0.5 and 1 or 0
			end
			local n = math.floor(st.ang / math.pi)
			if n > st.strokes and st.dive < 0.5 then
				st.strokes = n
				S.show("ring", H - UP * 0.6 + d * 2, { c = cA, r = 2 })
				if n % 2 == 0 then
					S.show("label", H + UP * 3, { tx = "SPLASH!", c = cW, size = 0.7 })
				end
			end
			if st.kick >= 0 then
				local root = B + d * 0.5
				for i = 1, 2 do
					local s = (i == 1) and 1 or -1
					local v = UP * math.cos(st.kick * math.pi / 2) + d * math.sin(st.kick * math.pi / 2)
					local tip = root + side * (0.7 * s) + v * 3.6
					fins[i].CFrame = CFrame.lookAt(tip, tip + v) * CFrame.new(0, 0, -0.6)
				end
			end
			return u.alive
		end, L)
		S.say(cap, "STILE LIBERO!", cW, 0.8)
		st.spd = 9
		S.anim(1.5, function(a)
			st.s = a
		end)
		S.seq({
			{ 1.0, function()
				S.warn(P, 4.5, 0.95, c)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				st.spd = 0
				S.show("label", B + UP * 4, { tx = "VIRATA!", c = cA, size = 1 })
				S.anim(0.25, function(a)
					st.dive = a
				end)
			end },
			{ 1.7, function()
				st.kick = 0
				S.anim(0.25, function(a)
					st.kick = a * a
				end)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLAAASH!", c = cA, size = 1.4 })
				S.show("props", P + UP, { mode = "ball", c = cA, n = 10, size = 0.4 })
				S.fx("geyser", { c = cA, pos = P, r = 3 })
				S.hit(u, P, 4.5, 10 * k, { knock = 24, up = 12, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				for i = 1, 2 do
					S.fade(fins[i], 0.3)
				end
				S.anim(0.3, function(a)
					st.dive = 1 - a
				end)
				S.say(cap, "ARIA!", cW, 0.7)
			end },
			{ 3.0, function()
				S.fade(pool, 0.4)
				S.fade(cap, 0.4)
				S.fade(gog, 0.4)
				for i = 1, 12 do
					S.fade(buoys[i], 0.4)
				end
				for i = 1, 2 do
					S.fade(arms[i], 0.3)
					S.fade(hands[i], 0.3)
				end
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
				swim(ps, item)
			end, "nuotare")
		end,
	}
end
