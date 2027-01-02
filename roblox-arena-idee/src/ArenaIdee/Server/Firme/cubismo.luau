-- CUBISMO (stella P, aura): tutto diventa a cubetti e i nemici rimpiccioliscono, come sempre. In piu'
-- attorno al nemico girano quattro quadri piatti ocra e blu, storti e di traverso, ognuno con UN occhio solo
-- messo dove capita: "TI VEDO DA TUTTI I LATI!". Poi "PROSPETTIVA? NO GRAZIE!": i quadri si raddrizzano e
-- si chiudono attorno a lui come le pareti di una scatola, cala il coperchio (il cerchio e' l'avviso),
-- "CUBO!", e la scatola lo stringe. Infine si apre di botto, spiegata a croce: "SCOMPOSTO!" e lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local BLACK = Color3.fromRGB(20, 20, 25)
	-- storture dei quattro quadri e posto dell'occhio su ognuno
	local TILT = { { 0.5, 0.3 }, { -0.4, 0.6 }, { 0.7, -0.5 }, { -0.6, -0.3 } }
	local EYE = { { 0.8, 0.9 }, { -0.9, -0.3 }, { 0.2, -1 }, { -0.5, 1 } }

	local function cubes(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or Color3.fromRGB(205, 150, 60)
		local cB = item.colors[2] or Color3.fromRGB(50, 90, 180)
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(e))
		local L = 3.6
		local panels, eyes, pupils = {}, {}, {}
		for i = 1, 4 do
			panels[i] = S.part({ size = Vector3.new(4.2, 4.2, 0.3), color = (i % 2 == 1) and cO or cB, life = L })
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = WHITE, life = L })
			pupils[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = BLACK, life = L })
		end
		local lid = S.part({ size = Vector3.new(4.5, 0.3, 4.5), color = cB, transp = 1, life = L })
		local st = { r = 6.5, ang = 0, spd = 2.4, tilt = 1, open = 0, lidY = 9, bob = 1 }
		S.loop(function(dt, t)
			if not lid.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			local lp = P + UP * st.lidY
			lid.CFrame = CFrame.new(lp)
			for i = 1, 4 do
				local a = st.ang + i * math.pi / 2
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local y = 2.1 + st.bob * math.sin(t * 3 + i) * 0.8
				local pos = P + out * st.r + UP * y
				local base = CFrame.lookAt(pos, P + UP * y)
				base = base * CFrame.Angles(TILT[i][1] * st.tilt, 0, TILT[i][2] * st.tilt)
				-- apertura: ogni parete ruota all'indietro sul suo bordo di sotto
				base = base * CFrame.new(0, -2.1, 0) * CFrame.Angles(st.open * math.pi / 2, 0, 0) * CFrame.new(0, 2.1, 0)
				panels[i].CFrame = base
				local ep = base * CFrame.new(EYE[i][1], EYE[i][2], -0.45)
				eyes[i].CFrame = ep
				local look = G.pos(e) - ep.Position
				if not e.alive or look.Magnitude < 0.1 then
					look = P - ep.Position
				end
				pupils[i].CFrame = CFrame.new(ep.Position + look.Unit * 0.55)
			end
			return u.alive
		end, L)
		S.say(P + UP * 8, "TI VEDO DA TUTTI I LATI!", cO, 0.8)
		S.seq({
			{ 0.85, function()
				S.say(P + UP * 8, "PROSPETTIVA? NO GRAZIE!", cB, 0.8)
				S.warn(P, 2.8, 0.95, c)
				local r0 = st.r
				st.spd = 0
				local snap = math.floor(st.ang / (math.pi / 2) + 0.5) * math.pi / 2
				local a0 = st.ang
				S.anim(0.5, function(a)
					local q = S.ease.inOut(a)
					st.r = r0 + (2.2 - r0) * q
					st.tilt = 1 - q
					st.bob = 1 - q
					st.ang = a0 + (snap - a0) * q
				end)
			end },
			{ 1.45, function()
				lid.Transparency = 0
				S.anim(0.3, function(a)
					st.lidY = 9 - 4.6 * a * a
				end)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "CUBO!", c = c, size = 1.3 })
				S.fx("thud", { pos = P, r = 3 })
				local _, list = S.hit(u, P, 2.8, 7 * k, { stun = 0.8, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "shrink", 2.5)
				end
				S.anim(0.25, function(a)
					st.r = 2.2 - 0.4 * math.sin(a * math.pi)
				end)
			end },
			{ 2.2, function()
				S.warn(P, 5, 0.65, c)
			end },
			{ 2.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "SCOMPOSTO!", c = cB, size = 1.2 })
				S.show("props", P + UP * 2, { mode = "cube", c = cO, c2 = cB, n = 10 })
				S.hit(u, P, 5, 4 * k, { knock = 24, up = 8, fx = item.fx, bag = bag })
				S.anim(0.25, function(a)
					st.open = S.ease.back(a)
					st.lidY = 4.4 + 8 * a
				end)
			end },
			{ 3.2, function()
				for i = 1, 4 do
					S.fade(panels[i], 0.3)
					S.fade(eyes[i], 0.3)
					S.fade(pupils[i], 0.3)
				end
				S.fade(lid, 0.3)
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
				cubes(ps, item)
			end, "cubismo")
		end,
	}
end
