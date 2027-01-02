-- RAGNO LANCIARETE (stella R, shoot): la retina tirata in testa ai nemici resta. Al primo colpo e poi ogni
-- cinque arriva un ragnetto simpatico con due occhioni enormi che fa come i veri ragni lanciarete: da' le
-- spalle al nemico e ASCOLTA. A ogni "TAP TAP" dei suoi passi lancia la rete all'indietro sopra la testa,
-- senza guardare: la prima volta "MANCATO!", la seconda "PRESO!" (il cerchio e' l'avviso) e lo incolla. Poi
-- si gira sbattendo gli occhioni, "PRESO AL VOLO!", e tira la rete verso di se': "OOOH, ISSA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(130, 85, 50)
	local SILK = Color3.fromRGB(245, 245, 250)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local BLACK = Color3.fromRGB(20, 20, 25)

	local function listen(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cB = item.colors[1] or BROWN
		local cG = item.colors[2] or Color3.fromRGB(150, 150, 150)
		local c = G.fxColor(item.fx, SILK)
		local L = 3.6
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = P - d * 7
		local spider = S.prop("bug", "spider", { cB, cG }, 1.6)
		S.remove(spider, L)
		local eyes, pups = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = WHITE, life = L })
			pups[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BLACK, life = L })
		end
		-- la rete: un quadrato di seta con due fili in croce
		local bars = {}
		for i = 1, 6 do
			bars[i] = S.part({ size = Vector3.new(0.12, 0.12, 3), color = SILK, mat = "Fabric", life = L })
		end
		-- face = dove guarda il ragno, net = centro della rete, blink = occhi chiusi
		local st = { face = -d, net = H + UP * 3.2, blink = 0 }
		S.loop(function(dt, t)
			if not (spider.Parent and u.alive) then
				return false
			end
			local cf = CFrame.lookAt(H + UP * 1, H + UP * 1 + st.face)
			S.place(spider, cf)
			for i = 1, 2 do
				local ex = (i == 1) and -0.4 or 0.4
				local ecf = cf * CFrame.new(ex, 0.9, -0.9)
				eyes[i].Size = Vector3.new(0.9, 0.9 * (1 - st.blink * 0.85), 0.9)
				eyes[i].CFrame = ecf
				pups[i].Transparency = st.blink > 0.5 and 1 or 0
				pups[i].CFrame = ecf * CFrame.new(0, 0, -0.3)
			end
			local n = CFrame.lookAt(st.net, st.net + d) * CFrame.Angles(math.sin(t * 5) * 0.1, 0, 0)
			local e1 = { CFrame.new(0, 1.5, 0), CFrame.new(0, -1.5, 0), CFrame.new(1.5, 0, 0) * CFrame.Angles(0, 0, math.pi / 2), CFrame.new(-1.5, 0, 0) * CFrame.Angles(0, 0, math.pi / 2) }
			for i = 1, 4 do
				bars[i].CFrame = n * e1[i] * CFrame.Angles(0, math.pi / 2, 0)
			end
			bars[5].CFrame = n * CFrame.Angles(0, 0, math.pi / 4) * CFrame.Angles(0, math.pi / 2, 0)
			bars[6].CFrame = n * CFrame.Angles(0, 0, -math.pi / 4) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, L)
		S.say(spider, "SHHH... ASCOLTO...", cB, 0.7)
		-- lancio all'indietro sopra la testa
		local function cast(to, done)
			local from = st.net
			S.anim(0.4, function(a)
				st.net = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 6
			end, done)
		end
		local function back(t0)
			G.after(t0, function()
				local from = st.net
				S.anim(0.3, function(a)
					st.net = from:Lerp(H + UP * 3.2, a)
				end)
			end, "ragno riprende")
		end
		G.after(0.3, function()
			S.show("label", P + UP * 4, { tx = "TAP TAP", c = cG, size = 0.6 })
		end, "ragno tap")
		G.after(0.6, function()
			cast(P + side * 4 + UP * 0.5, function()
				S.show("label", P + side * 4 + UP * 3, { tx = "MANCATO!", c = cB, size = 0.8 })
			end)
		end, "ragno lancio1")
		back(1.1)
		local lock
		G.after(1.05, function()
			if not (u.alive and w.item == item) then
				return
			end
			lock = e.alive and S.ground(G.pos(e)) or P
			S.show("label", lock + UP * 4, { tx = "TAP TAP!", c = cG, size = 0.7 })
			S.warn(lock, 3, 0.85, c)
		end, "ragno tap2")
		G.after(1.5, function()
			if not lock then
				return
			end
			cast(lock + UP * 2.5, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", lock + UP * 5, { tx = "PRESO!", c = SILK, size = 1.1 })
				local _, list = S.hit(u, lock, 3, 5 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.2)
				end
			end)
		end, "ragno lancio2")
		-- si gira, sbatte gli occhioni e tira la rete
		G.after(2.15, function()
			if not (u.alive and lock) then
				return
			end
			st.face = d
			S.anim(0.3, function(a)
				st.blink = math.sin(a * math.pi * 2) > 0 and 1 or 0
			end, function()
				st.blink = 0
			end)
			S.say(spider, "PRESO AL VOLO!", cB, 0.6)
			S.warn(lock, 3.4, 0.65, c)
		end, "ragno si gira")
		G.after(2.8, function()
			if not (u.alive and w.item == item and lock) then
				return
			end
			S.say(spider, "OOOH, ISSA!", cB, 0.5)
			S.show("label", lock + UP * 5, { tx = "STRAPPO!", c = SILK, size = 1.1 })
			S.hit(u, lock + d * 3, 4.5, 5 * k, { knock = 24, up = 6, fx = item.fx, bag = w })
			back(0)
		end, "ragno tira")
		G.after(3.2, function()
			for i = 1, 6 do
				S.fade(bars[i], 0.3)
			end
			for i = 1, 2 do
				S.fade(eyes[i], 0.3)
				S.fade(pups[i], 0.3)
			end
			S.fade(spider, 0.3)
		end, "ragno via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			listen(ps, item, w)
		end,
	}
end
