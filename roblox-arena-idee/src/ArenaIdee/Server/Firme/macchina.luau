-- MACCHINA (stella A): inquadratura bassa sui fari che si accendono, sgommata nel fumo. Sul cofano
-- spuntano due razzi: scatto a tutta velocita' lungo la corsia illuminata, derapata a 180 gradi
-- che spazza chi e' vicino, poi il clacson "PAAA-PAAA!" stordisce chi ha davanti. E riparte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEAM = Color3.fromRGB(255, 245, 190)
	local FLAME = Color3.fromRGB(255, 140, 40)
	local SMOKE = Color3.fromRGB(150, 150, 150)
	local TIRE = Color3.fromRGB(25, 25, 25)

	local function sizeOf(model, h)
		local ok, _, size = pcall(function()
			return model:GetBoundingBox()
		end)
		if ok and typeof(size) == "Vector3" then
			return math.clamp(math.max(size.X, size.Z), h, h * 4), math.clamp(math.min(size.X, size.Z), h * 0.5, h * 2)
		end
		return h * 2, h
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FLAME)
		local car = S.model(item)
		rec.model = car
		local h = math.clamp(S.height(car), 2, 10)
		local L, W = sizeOf(car, h)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local cf0 = S.face(spot, dir)
		S.place(car, cf0)
		S.fx("spawn", { pos = spot, r = L * 0.5, c = item.colors[1] })

		-- fari e razzi seguono la macchina (un solo ciclo)
		local lights, rockets, flames = {}, {}, {}
		for i = 1, 2 do
			lights[i] = S.part({ size = Vector3.new(W * 0.18, h * 0.12, 0.2), color = BEAM, neon = true, transp = 1, life = 7 })
			rockets[i] = S.part({ size = Vector3.new(h * 0.2, h * 0.2, 0.1), shape = "Cylinder", color = Color3.fromRGB(200, 200, 210), mat = "Metal", transp = 1, life = 7 })
			flames[i] = S.part({ size = Vector3.new(0.6, 0.6, 0.6), shape = "Ball", color = FLAME, neon = true, transp = 1, life = 7 })
		end
		rec.extra = { lights[1], lights[2], rockets[1], rockets[2], flames[1], flames[2] }
		local st = { rocketLen = 0, flame = false }
		S.loop(function()
			if not (car.Parent and S.alive(rec)) then
				for i = 1, 2 do
					S.remove(lights[i])
					S.remove(rockets[i])
					S.remove(flames[i])
				end
				return false
			end
			local cf = S.cf(car)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				if lights[i].Parent then
					lights[i].CFrame = cf * CFrame.new(sx * W * 0.3, h * 0.35, -L * 0.5)
				end
				if rockets[i].Parent then
					local len = math.max(0.1, st.rocketLen)
					rockets[i].Size = Vector3.new(len, h * 0.2, h * 0.2)
					rockets[i].Transparency = st.rocketLen > 0.05 and 0 or 1
					-- cilindro sdraiato lungo la macchina, appoggiato sul cofano
					rockets[i].CFrame = cf * CFrame.new(sx * W * 0.25, h * 0.62, -L * 0.15) * CFrame.Angles(0, math.pi / 2, 0)
				end
				if flames[i].Parent then
					flames[i].Transparency = st.flame and 0.1 or 1
					local s = st.flame and (0.8 + math.random() * 0.8) or 0.3
					flames[i].Size = Vector3.new(s, s, s * 1.6)
					flames[i].CFrame = cf * CFrame.new(sx * W * 0.25, h * 0.62, -L * 0.15 + st.rocketLen * 0.5 + s * 0.5)
				end
			end
			return true
		end, 7)

		S.cine(u, {
			title = "MOTORE ACCESO!",
			c = BEAM,
			shots = {
				{ from = spot + dir * (L * 1.1) + side * (W * 0.4) + UP * 0.8, at = spot + dir * (L * 0.4) + UP * (h * 0.35), t = 1.0, fov = 50 },
				{ from = spot + side * (L * 1.6) + dir * 2 + UP * (h * 0.8), at = spot + UP * (h * 0.4), t = 1.0, fov = 60 },
			},
		})

		-- la corsia si decide quando si accendono i fari (il nemico puo' ancora spostarsi)
		local P0 = spot
		local runDir = dir
		local P1 = S.ground(spot + dir * 20)
		local drift = 7 + W * 0.5
		local function aim()
			local e = S.enemy(u, 60)
			local goal = e and G.pos(e) or (spot + dir * 20)
			runDir = G.flatDir(spot, goal)
			local len = math.clamp((Vector3.new(goal.X, spot.Y, goal.Z) - spot).Magnitude + 6, 14, 32)
			P1 = S.ground(spot + runDir * len)
		end

		S.seq({
			-- 1) fari accesi
			{ 0.25, function()
				for i = 1, 2 do
					if lights[i].Parent then
						lights[i].Transparency = 0
					end
				end
				S.flash(spot + dir * (L * 0.5) + UP * h * 0.4, BEAM, 4)
				S.say(car, "VROOOM!", BEAM, 0.9)
			end },
			-- 2) sgommata nel fumo e corsia illuminata (avviso della corsa e della derapata)
			{ 0.4, function()
				if not (S.alive(rec) and car.Parent) then
					return
				end
				aim()
				S.fx("line", { from = P0 + UP * 0.3, to = P1 + UP * 0.3, c = BEAM, w = W })
				S.warn(S.ground((P0 + P1) / 2), W, 0.9, BEAM)
				local puff = 0
				local face = S.face(P0, runDir)
				S.anim(0.9, function(a)
					if not car.Parent then
						return
					end
					S.place(car, face * CFrame.new((math.random() - 0.5) * 0.25, 0, (math.random() - 0.5) * 0.15) * CFrame.Angles(math.rad(-2), 0, 0))
					if a >= puff then
						puff = a + 0.15
						S.fx("poof", { pos = S.cf(car).Position - runDir * (L * 0.5) + side * ((math.random() - 0.5) * W), r = 2.5, c = SMOKE })
					end
				end)
			end },
			-- 3) spuntano i razzi sul cofano
			{ 0.6, function()
				S.anim(0.4, function(a)
					st.rocketLen = L * 0.45 * S.ease.back(a)
				end)
				S.say(car, "RAZZI PRONTI!", FLAME, 0.7)
			end },
			-- 4) scatto: chi e' sulla corsia viene investito
			{ 1.3, function()
				if not (S.alive(rec) and car.Parent) then
					return
				end
				S.warn(P1, drift, 0.85, Color3.fromRGB(255, 80, 50))
				st.flame = true
				S.fx("dash", { model = car, c = c })
				local face = S.face(P0, runDir)
				local hitOnce = {}
				local last = P0
				S.anim(0.55, function(a)
					if not car.Parent then
						return
					end
					local p = S.ground(P0:Lerp(P1, a * a))
					S.place(car, face + (p - face.Position))
					local seg = (p - last).Magnitude
					local n = math.max(1, math.ceil(seg / 2))
					for j = 1, n do
						local q = last:Lerp(p, j / n)
						S.hit(u, q + runDir * (L * 0.4), W * 0.5 + 1.5, 9 * k, { knock = 60, fx = item.fx, skip = hitOnce, bag = rec })
						for _, t in ipairs(G.targets(u.team, q + runDir * (L * 0.4), W * 0.5 + 1.5)) do
							hitOnce[t.u] = true
						end
					end
					last = p
				end, function()
					-- 5) derapata a 180 gradi: spazza tutto intorno
					st.flame = false
					if not (S.alive(rec) and car.Parent) then
						return
					end
					S.say(car, "SKRRRR!", Color3.new(1, 1, 1), 0.8)
					local center = P1
					local swept = false
					local mark = 0
					S.anim(0.6, function(a)
						if not car.Parent then
							return
						end
						local ang = math.pi * S.ease.inOut(a)
						local slide = center + side * (3 * math.sin(a * math.pi)) + runDir * (2 * a)
						local f = CFrame.Angles(0, ang, 0):VectorToWorldSpace(runDir)
						S.place(car, S.face(S.ground(slide), f) * CFrame.Angles(0, 0, math.rad(-6) * math.sin(a * math.pi)))
						if a >= mark then
							mark = a + 0.25
							local m = S.ground(slide) + UP * 0.06
							S.part({ size = Vector3.new(0.5, 0.06, L * 0.6), cf = CFrame.lookAt(m, m + f), color = TIRE, life = 2.5 })
							S.fx("poof", { pos = slide, r = 3, c = SMOKE })
						end
						if not swept and a >= 0.4 then
							swept = true
							S.fx("swing", { model = car, arc = 360, spin = true, reach = drift, c = c })
							S.hit(u, center, drift, 7 * k, { knock = 70, fx = item.fx, bag = rec })
						end
					end, function()
						-- 6) clacson: avviso a cono davanti, poi stordisce
						if not (S.alive(rec) and car.Parent) then
							return
						end
						local back = -runDir
						local from = S.cf(car).Position
						S.warn(S.ground(from + back * 7), 6, 0.6, BEAM)
						S.fx("line", { from = from + UP * 0.3, to = from + back * 14 + UP * 0.3, c = BEAM, w = 6 })
						for i = 1, 2 do
							if lights[i].Parent then
								lights[i].Transparency = 0.6
							end
						end
						S.seq({
							{ 0.6, function()
								if not (S.alive(rec) and car.Parent) then
									return
								end
								for i = 1, 2 do
									if lights[i].Parent then
										lights[i].Transparency = 0
									end
								end
								S.say(car, "PAAA-PAAA!", BEAM, 1)
								S.fx("cone", { from = from + UP, dir = back, range = 14, c = BEAM })
								S.fx("pulse", { pos = from + back * 3 + UP, r = 5, c = BEAM })
								S.cone(u, from, back, 14, 70, 3 * k, { knock = 40, stun = 1, bag = rec })
							end },
							-- 7) riparte sgommando e sparisce
							{ 1.2, function()
								if not car.Parent then
									return
								end
								st.flame = true
								local p0 = S.cf(car).Position
								local away = side
								local f0 = S.face(p0, away)
								S.fx("poof", { pos = p0, r = 3, c = SMOKE })
								S.anim(0.7, function(a)
									if car.Parent then
										S.place(car, f0 + away * (30 * a * a))
									end
								end, function()
									st.flame = false
									if car.Parent then
										S.fade(car, 0.3)
									end
								end)
							end },
						})
					end)
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6
			rec.expires = G.now() + 6
			run(rec, spot or S.front(u, 8), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			for _, p in ipairs(rec.extra or {}) do
				S.remove(p)
			end
		end,
	}
end
