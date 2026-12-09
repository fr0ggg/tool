-- TELEFONO SENZA FILI (stella M, aura): l'aura che confonde i vicini resta. In piu' spuntano tre barattoli
-- legati con lo spago: uno accanto a te e due ai lati del nemico. Tu sussurri "UN BACIONE!", la pallina del
-- messaggio corre sullo spago e il secondo barattolo capisce "UN BACCANO?!": un'onda di rumore confonde il
-- nemico (cerchio d'avviso). Il terzo capisce ancora peggio, "UN BASTONE!": e dal cielo arriva davvero un
-- bastone di legno che gli fa "BONK!". Alla fine il nemico ha in testa solo punti interrogativi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIN = Color3.fromRGB(200, 205, 210)
	local STRING = Color3.fromRGB(240, 225, 180)
	local WOOD = Color3.fromRGB(150, 100, 55)

	local function chain(ps, item)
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
		local cY = item.colors[1] or Color3.fromRGB(255, 220, 60)
		local cA = item.colors[2] or Color3.fromRGB(110, 200, 255)
		local c = G.fxColor(item.fx, cA)
		local L = 3
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local spots = { O + side * 2 + UP * 2.5, P + side * 4 + UP * 3, P - side * 4 + UP * 3 }
		local cans = {}
		for i = 1, 3 do
			cans[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.1, 1.1), color = TIN, mat = "Metal", life = L })
			cans[i].CFrame = CFrame.new(spots[i]) * CFrame.Angles(0, 0, math.pi / 2)
			S.fx("spawn", { c = cY, pos = spots[i], r = 1 })
		end
		local function cord(a, b)
			local m = (a + b) / 2
			return S.part({ size = Vector3.new(0.08, 0.08, (b - a).Magnitude), cf = CFrame.lookAt(m, b), color = STRING, life = L })
		end
		cord(spots[1], spots[2])
		cord(spots[2], spots[3])
		local dot = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cY, neon = true, life = L })
		dot.CFrame = CFrame.new(spots[1])
		local function send(i, t)
			S.anim(t, function(a)
				if dot.Parent then
					dot.CFrame = CFrame.new(spots[i]:Lerp(spots[i + 1], a) + UP * 0.6 * math.sin(a * math.pi * 6))
				end
			end)
		end
		S.say(spots[1] + UP * 1.5, "UN BACIONE!", cY, 0.7)
		S.warn(P, 4, 1.0, c)
		send(1, 0.9)
		S.seq({
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.say(spots[2] + UP * 1.5, "UN BACCANO?!", cA, 0.8)
				S.show("ring", P + UP * 2, { c = cA, r = 4, dur = 0.4 })
				local _, list = S.hit(u, P, 4, 2.5 * k, { knock = 3, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.5)
				end
				send(2, 0.5)
			end },
			{ 1.35, function()
				-- il bastone mira dove sta il nemico adesso
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 3.6, 0.7, c)
			end },
			{ 1.5, function()
				S.say(spots[3] + UP * 1.5, "UN BASTONE!", cY, 0.8)
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				-- il bastone arriva davvero: si alza in piedi e cade sulla testa
				local stick = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.8, 0.8), color = WOOD, mat = "Wood", life = 1.4 })
				local hinge = P - d * 5.5 + UP * 0.4
				S.anim(0.45, function(a)
					local ang = (math.pi / 2) * (1 - a * a)
					local cf = CFrame.lookAt(hinge, hinge + d) * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 0, -3)
					stick.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "BONK!", c = WOOD, size = 1.4 })
					S.fx("thud", { pos = P, r = 3 })
					S.hit(u, P, 3.6, 7 * k, { knock = 16, up = 8, stun = 0.8, fx = item.fx, bag = bag })
					S.show("glyphs", P + UP * 5, { tx = "???", c = cA, dur = 1 })
					S.fade(stick, 0.5)
				end)
			end },
			{ 2.4, function()
				for i = 1, 3 do
					S.fade(cans[i], 0.4)
				end
				S.fade(dot, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			chain(ps, item)
		end,
	}
end
