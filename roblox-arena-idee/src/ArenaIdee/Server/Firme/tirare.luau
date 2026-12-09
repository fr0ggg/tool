-- TIRARE (stella R, force): lo strattone che ti porta addosso chi hai davanti resta. Al primo colpo e poi
-- ogni tre, dietro al nemico spunta una PAPERA DI LEGNO A ROTELLE gigante, il giocattolo da tirare con lo
-- spago, e lo spago arriva fino a una manona davanti a te: "TIRA LA CORDICELLA!". Lo spago steso per terra e
-- il cerchio sono l'avviso. Due tiratine, "CRI... CRI...", la papera avanza di un passo, poi "TIRAAA!": la
-- mano da' lo strattone e la papera corre verso di te sulle rotelle col becco che sbatte, "QUA-QUA!",
-- raccogliendo il nemico e portandoselo dietro, stordito. Sbatte contro la mano, "TOC!": "ANCORA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DUCK = Color3.fromRGB(250, 205, 60)
	local BEAK = Color3.fromRGB(240, 130, 40)
	local WHEEL = Color3.fromRGB(210, 60, 55)
	local GLOVE = Color3.fromRGB(235, 210, 170)
	local STRING = Color3.fromRGB(245, 245, 235)

	local function toy(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.tiT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or DUCK
		local cH = item.colors[2] or GLOVE
		local c = G.fxColor(item.fx, WHEEL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local H = S.ground(G.pos(u) + d * 3)
		local D0 = P + d * 5
		local L = 2.8
		local body = S.part({ shape = "Ball", size = Vector3.new(3, 2.6, 4.4), color = cD, mat = "Wood", life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cD, mat = "Wood", life = L })
		local beakT = S.part({ size = Vector3.new(1, 0.3, 1.1), color = BEAK, life = L })
		local beakB = S.part({ size = Vector3.new(0.9, 0.25, 1), color = BEAK, life = L })
		local eyes, wheels = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(25, 25, 30), life = L })
		end
		for i = 1, 4 do
			wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.4, 1.4), color = WHEEL, mat = "Wood", life = L })
		end
		local str = S.part({ size = Vector3.new(0.15, 0.15, 1), color = STRING, mat = "Fabric", life = L })
		local palm = S.part({ size = Vector3.new(1.8, 1.4, 1.2), color = cH, life = L })
		local thumb = S.part({ size = Vector3.new(0.45, 1, 0.45), color = cH, life = L })
		-- pos: punto a terra della papera; hy: salita della mano; taut: spago teso (0 a terra, 1 teso); quack: becco
		local st = { pos = D0, rise = -3, hy = -3, back = 0, taut = 0, quack = 0, roll = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			-- la papera guarda verso di te (va avanti verso -d)
			local F = S.face(st.pos + UP * (2.4 + st.rise), -d)
			body.CFrame = F
			head.CFrame = F * CFrame.new(0, 1.6, -1.6)
			beakT.CFrame = head.CFrame * CFrame.new(0, 0.1, -1.3) * CFrame.Angles(st.quack * 0.4, 0, 0)
			beakB.CFrame = head.CFrame * CFrame.new(0, -0.25, -1.2) * CFrame.Angles(-st.quack * 0.4, 0, 0)
			for i = 1, 2 do
				eyes[i].CFrame = head.CFrame * CFrame.new((i == 1) and 0.6 or -0.6, 0.4, -0.75)
			end
			for i = 1, 4 do
				local x = (i % 2 == 0) and 1.6 or -1.6
				local z = (i <= 2) and -1.3 or 1.3
				wheels[i].CFrame = F * CFrame.new(x, -1.7, z) * CFrame.Angles(st.roll, 0, 0)
			end
			local hp = H + UP * (1.2 + st.hy) - d * st.back
			palm.CFrame = S.face(hp, d)
			thumb.CFrame = palm.CFrame * CFrame.new(0, 0.9, 0.2)
			local a = hp + d * 0.7
			local b = F * CFrame.new(0, -0.6, -2.2)
			local bp = b.Position
			local lo = 0.12 - (a.Y - S.ground(a).Y)
			local mid = (a + bp) / 2 + UP * (lo * (1 - st.taut))
			local len = (bp - a).Magnitude
			str.Size = Vector3.new(0.15, 0.15, math.max(0.5, len))
			str.CFrame = CFrame.lookAt(mid, bp)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = -3 * (1 - S.ease.out(a))
			st.hy = -3 * (1 - S.ease.out(a))
		end)
		S.say(palm, "TIRA LA CORDICELLA!", cH, 0.8)
		S.warn(P, 3.5, 0.95, c)
		-- una tiratina: la mano indietro, la papera avanza di un passo
		local function tug(step, word)
			S.show("label", st.pos + UP * 6, { tx = word, c = cD, size = 0.8 })
			local p0 = st.pos
			S.anim(0.2, function(a)
				st.taut = math.sin(a * math.pi)
				st.back = math.sin(a * math.pi) * 0.8
				st.pos = p0 - d * step * a
				st.roll = st.roll + step * 0.1
			end)
		end
		S.seq({
			{ 0.4, function()
				tug(0.6, "CRI...")
			end },
			{ 0.7, function()
				tug(0.6, "CRI...")
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TIRAAA!", c = c, size = 1.3 })
				st.taut = 1
				local p0 = st.pos
				local p1 = H + d * 3
				local last = p0
				local seen = {}
				S.anim(0.4, function(a)
					st.back = 2 * math.min(1, a * 3)
					st.pos = p0:Lerp(p1, a)
					st.roll = st.roll + 0.6
					st.quack = math.abs(math.sin(a * 20))
					-- il colpo parte da dietro: la spinta lo porta verso di te
					local hit = S.sweep(u, last, st.pos, 2.6, 8 * k, { knock = 30, up = 10, stun = 0.9, fx = item.fx, bag = bag }, seen)
					if #hit > 0 then
						S.show("label", st.pos + UP * 7, { tx = "QUA-QUA!", c = cD, size = 1.2 })
					end
					last = st.pos
				end, function()
					st.quack = 0
					st.taut = 0.3
					S.show("label", H + UP * 4, { tx = "TOC!", c = WHEEL, size = 1 })
					S.say(head, "ANCORA!", cD, 0.7)
				end)
			end },
			{ 2.25, function()
				local all = { body, head, beakT, beakB, str, palm, thumb, eyes[1], eyes[2], wheels[1], wheels[2], wheels[3], wheels[4] }
				for i = 1, #all do
					S.fade(all[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.tiT or 0) then
				return
			end
			toy(ps, item, w)
		end,
	}
end
