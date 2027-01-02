-- SCUDO DI CORTECCIA (stella M, shield): ti avvolgi di corteccia dura come sempre. In piu' da una crepa della
-- corteccia salta fuori la RAGANELLA che ci abita, verde e con gli occhioni: tre balzi e arriva dal nemico.
-- Gonfia la gola e fa le previsioni del tempo: "CRA CRA! PIOGGIA IN ARRIVO!". Sopra di lui si raduna una
-- nuvoletta che gli piove addosso (il cerchio e' l'avviso), poi si strizza tutta come una spugna:
-- "ACQUAZZONE!", una colonna d'acqua lo travolge. La raganella, fiera: "PREVISIONE ESATTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(110, 75, 45)
	local FROG = Color3.fromRGB(90, 200, 80)
	local THROAT = Color3.fromRGB(240, 235, 160)
	local CLOUD = Color3.fromRGB(200, 205, 215)
	local RAIN = Color3.fromRGB(90, 170, 250)

	local function forecast(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BARK
		local cF = item.colors[2] or FROG
		local c = G.fxColor(item.fx, RAIN)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local F = P - d * 3.2 + side * 1.5
		local L = 3.2
		-- la raganella: corpo, gola, due occhioni con la pupilla
		local body = S.part({ shape = "Ball", size = Vector3.new(1.6, 1, 1.9), color = cF, life = L })
		local throat = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = THROAT, life = L })
		local eyes, pups = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cF, life = L })
			pups[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = Color3.fromRGB(20, 20, 20), life = L })
		end
		-- la nuvoletta (tre sbuffi)
		local puffs = {}
		for i = 1, 3 do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = CLOUD, transp = 0.1, life = L })
		end
		local st = { pos = A + d * 1.5 + UP * 0.5, face = d, gola = 0, cloud = 0, squeeze = 0, rain = false, nextDrop = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local f = st.face
			local sd = Vector3.new(-f.Z, 0, f.X)
			local p = st.pos
			body.CFrame = CFrame.lookAt(p, p + f)
			local g = 0.8 + st.gola * (1 + math.sin(t * 25) * 0.15)
			throat.Size = Vector3.new(g, g, g)
			throat.CFrame = CFrame.new(p + f * 0.75 - UP * 0.15)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				eyes[i].CFrame = CFrame.new(p + f * 0.45 + UP * 0.5 + sd * 0.45 * s)
				pups[i].CFrame = CFrame.new(p + f * 0.65 + UP * 0.55 + sd * 0.45 * s)
			end
			local cs = st.cloud
			for i = 1, 3 do
				local off = (i - 2) * 1.6
				local r = (i == 2) and 3.4 or 2.6
				puffs[i].Size = Vector3.new(r * cs * (1 + st.squeeze * 0.4), r * cs * (1 - st.squeeze * 0.6), r * cs)
				puffs[i].CFrame = CFrame.new(P + UP * (9 + (i == 2 and 0.5 or 0)) + side * off * cs)
			end
			if st.rain and t > st.nextDrop then
				st.nextDrop = t + 0.09
				local a = math.random() * math.pi * 2
				local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * math.random() * 3.5
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.6, 0.3), color = RAIN, transp = 0.2, life = 0.5, shadow = false })
				S.fly(drop, q + UP * 8.5, q, 0.4, 0)
			end
			return true
		end, L)
		local function hop(to, t, h)
			local from = st.pos
			S.anim(t, function(a)
				st.pos = from:Lerp(to, a) + UP * (h * 4 * a * (1 - a))
			end)
		end
		S.say(u.model, "SCRICCH...", cB, 0.5)
		local H1 = A:Lerp(F, 0.35) + UP * 0.5
		local H2 = A:Lerp(F, 0.7) + UP * 0.5
		local H3 = F + UP * 0.5
		S.seq({
			{ 0, function()
				hop(H1, 0.24, 3)
			end },
			{ 0.25, function()
				hop(H2, 0.24, 3)
			end },
			{ 0.5, function()
				hop(H3, 0.24, 3)
				S.warn(P, 4, 0.85, c)
			end },
			-- la previsione: gola gonfia e nuvola che si raduna
			{ 0.75, function()
				if not body.Parent then
					return
				end
				st.face = G.flatDir(F, P)
				S.say(body, "CRA CRA! PIOGGIA IN ARRIVO!", cF, 0.9)
				S.anim(0.4, function(a)
					st.gola = 0.9 * math.sin(a * math.pi)
					st.cloud = S.ease.back(a)
				end)
			end },
			{ 1.1, function()
				st.rain = true
			end },
			{ 1.35, function()
				if u.alive then
					S.show("label", P + UP * 5, { tx = "PLIC PLIC!", c = RAIN, size = 0.8 })
					S.hit(u, P, 4, 2 * k, { knock = 2, slow = 1.5, fx = item.fx, bag = bag })
				end
			end },
			{ 1.65, function()
				if u.alive then
					S.hit(u, P, 4, 2 * k, { knock = 2, slow = 1.5, fx = item.fx, bag = bag })
					S.warn(P, 4.5, 0.7, c)
					S.say(body, "ACQUAZZONE!", cF, 0.6)
				end
				S.anim(0.6, function(a)
					st.squeeze = a
					st.gola = 1.2 * math.sin(a * math.pi)
				end)
			end },
			-- la nuvola si strizza: colonna d'acqua
			{ 2.25, function()
				st.rain = false
				if not u.alive then
					return
				end
				local col = S.part({ shape = "Cylinder", size = Vector3.new(9, 4, 4), cf = CFrame.new(P + UP * 4.5) * CFrame.Angles(0, 0, math.pi / 2), color = RAIN, transp = 0.35, life = 0.8, shadow = false })
				S.fade(col, 0.6)
				S.show("label", P + UP * 6, { tx = "SPLAAASH!", c = RAIN, size = 1.4 })
				S.show("ring", P, { c = RAIN, c2 = CLOUD, n = 3, r = 6 })
				S.show("props", P + UP, { mode = "ball", c = RAIN, n = 12, size = 0.4 })
				S.hit(u, P, 4.5, 8 * k, { knock = 18, up = 12, fx = item.fx, bag = bag })
				st.squeeze = 0
				S.anim(0.4, function(a)
					st.cloud = 1 - a
				end)
			end },
			{ 2.5, function()
				if body.Parent then
					S.say(body, "PREVISIONE ESATTA!", cF, 0.6)
				end
			end },
			{ 2.8, function()
				for _, p in ipairs({ body, throat, eyes[1], eyes[2], pups[1], pups[2] }) do
					S.fade(p, 0.3)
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
			forecast(ps, item)
		end,
	}
end
