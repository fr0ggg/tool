-- MOTO (stella B): la moto compare e si impenna sgasando, con scintille che schizzano dalla ruota
-- dietro. Davanti spunta dal terreno una rampa d'acciaio (cerchio rosso dove atterrera'): la moto
-- la imbocca, vola facendo un giro completo e atterra in mezzo ai nemici con un'onda d'urto.
-- La scia di gomma bruciata resta a terra e rallenta chi ci passa sopra. Poi un "donut" e via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPARK = Color3.fromRGB(255, 220, 90)
	local RUBBER = Color3.fromRGB(20, 18, 18)
	local SMOKE = Color3.fromRGB(110, 105, 100)
	local STEEL = Color3.fromRGB(170, 175, 185)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 70, 50))
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local bike = S.model(item, { height = math.clamp(item.height * (item.size or 1), 3, 7) })
		rec.model = bike
		local h = math.clamp(S.height(bike), 2.5, 8)
		local P0 = S.ground(spot - dir * 3)
		S.place(bike, S.face(P0, dir))
		S.fx("spawn", { pos = P0, r = 4, c = item.colors[1] })
		local extra = {}
		rec.extra = extra
		local trail = {} -- pezzi di scia: { pos, part }

		-- dove atterra: si decide quando spunta la rampa (sul nemico piu' vicino, o avanti)
		local runDir = dir
		local dist, land, rampAt, rampLen, rampCf
		local function plan()
			local e = S.enemy(u, 60)
			local goal = e and S.ground(G.pos(e)) or S.ground(P0 + dir * 24)
			runDir = G.flatDir(P0, goal)
			if runDir.Magnitude < 0.1 then
				runDir = dir
			end
			dist = math.clamp((Vector3.new(goal.X, P0.Y, goal.Z) - P0).Magnitude, 12, 40)
			land = S.ground(P0 + runDir * dist)
			rampAt = S.ground(P0 + runDir * (dist * 0.38))
			rampLen = math.clamp(dist * 0.22, 4, 8)
			-- la parte alta del cuneo sta verso la direzione di corsa
			rampCf = CFrame.lookAt(rampAt, rampAt - runDir)
		end
		plan()

		-- un pezzo di gomma bruciata dietro la moto
		local function skid(p, d)
			if #extra > 30 then
				return
			end
			local g = S.ground(p) + UP * 0.07
			local s = S.part({ size = Vector3.new(0.9, 0.08, 2.4), cf = S.face(g, d), color = RUBBER, life = 7 })
			extra[#extra + 1] = s
			trail[#trail + 1] = { pos = g, part = s }
		end

		-- 1) impennata con scintille
		S.say(bike, "VRRRAAAM!", c, 1)
		S.title(u, "IMPENNATA!", c)
		local spark = 0
		S.anim(1.0, function(a)
			if not bike.Parent then
				return
			end
			local tilt = math.rad(38) * math.sin(math.min(1, a * 1.4) * math.pi * 0.5) * (1 - math.max(0, a - 0.8) * 5)
			-- si alza sulla ruota dietro (cardine a meta' lunghezza verso il retro)
			S.place(bike, S.face(P0, runDir) * CFrame.new(0, 0, h * 0.6) * CFrame.Angles(tilt, 0, 0) * CFrame.new(0, 0, -h * 0.6))
			if a >= spark then
				spark = a + 0.12
				local rear = S.ground(P0 - runDir * (h * 0.4))
				S.fx("muzzle", { pos = rear + UP * 0.4, c = SPARK })
				S.fx("poof", { pos = rear - runDir * 1.5, r = 2, c = SMOKE })
			end
		end)

		-- 2) la rampa spunta dal terreno e il cerchio d'atterraggio
		local rampH = math.clamp(h * 0.9, 2.5, 5)
		local ramp = S.part({ shape = "Wedge", size = Vector3.new(h * 1.1, 0.2, 4), color = STEEL, mat = "DiamondPlate", transp = 1, life = 7 })
		extra[#extra + 1] = ramp
		S.seq({
			{ 0.5, function()
				if not okm(rec, bike) then
					return
				end
				plan()
				S.place(bike, S.face(P0, runDir))
				ramp.Transparency = 0
				S.fx("uproot", { pos = rampAt, r = 3 })
				S.anim(0.45, function(a)
					if ramp.Parent then
						local hh = math.max(0.2, rampH * S.ease.back(a))
						ramp.Size = Vector3.new(h * 1.1, hh, rampLen)
						ramp.CFrame = rampCf * CFrame.new(0, hh * 0.5, 0)
					end
				end)
				S.say(rampAt + UP * 4, "RAMPA!", STEEL, 0.8)
				S.warn(land, 9, 1.3, c)
				S.fx("line", { from = P0 + UP * 0.2, to = land + UP * 0.2, c = c, w = 1.2 })
			end },
			-- 3) partenza: corre sulla rampa lasciando la scia
			{ 1.05, function()
				if not okm(rec, bike) then
					return
				end
				S.fx("dash", { model = bike, c = c })
				local face = S.face(P0, runDir)
				local lastSkid = 0
				S.anim(0.4, function(a)
					if not bike.Parent then
						return
					end
					local p = P0:Lerp(rampAt, a * a)
					S.place(bike, face + (S.ground(p) - face.Position))
					if a >= lastSkid then
						lastSkid = a + 0.34
						skid(p, runDir)
					end
				end, function()
					if not okm(rec, bike) then
						return
					end
					-- 4) salto con giro completo
					local top = rampAt + UP * rampH
					S.say(bike, "YEEEHAA!", SPARK, 0.8)
					local arcH = 9 + h
					S.anim(0.85, function(a)
						if not bike.Parent then
							return
						end
						local p = top:Lerp(land, a) + UP * (arcH * 4 * a * (1 - a))
						S.place(bike, S.face(p, runDir) * CFrame.Angles(-S.ease.inOut(a) * math.pi * 2, 0, 0))
					end, function()
						if not okm(rec, bike) then
							return
						end
						-- 5) atterraggio: onda d'urto
						S.place(bike, S.face(land, runDir))
						S.fx("nova", { pos = land, r = 10, c = c })
						S.fx("thud", { pos = land, r = 6 })
						S.shake(land, 2)
						S.show("ring", land, { c = c, r = 10 })
						S.show("label", land + UP * 5, { tx = "SBAAM!", c = SPARK })
						S.hit(u, land, 9, 16 * k, { knock = 60, up = 25, fx = item.fx, bag = rec })
						-- 6) donut: un giro su se stessa lasciando un cerchio di gomma
						local mark = 0
						S.anim(0.9, function(a)
							if not bike.Parent then
								return
							end
							local ang = a * math.pi * 2
							local d = CFrame.Angles(0, ang, 0):VectorToWorldSpace(runDir)
							local p = land + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.5
							S.place(bike, S.face(S.ground(p), d) * CFrame.Angles(0, 0, math.rad(-14)))
							if a >= mark then
								mark = a + 0.17
								skid(p, Vector3.new(-d.Z, 0, d.X))
								S.fx("poof", { pos = p, r = 2.5, c = SMOKE })
							end
						end, function()
							if not bike.Parent then
								return
							end
							S.say(bike, "ALLA PROSSIMA CURVA!", Color3.new(1, 1, 1), 0.8)
							local p0 = S.cf(bike).Position
							local away = -side
							S.anim(0.6, function(a)
								if bike.Parent then
									S.place(bike, S.face(p0 + away * (26 * a * a), away))
								end
							end, function()
								if bike.Parent then
									S.fade(bike, 0.3)
								end
							end)
						end)
					end)
				end)
			end },
		})

		-- la scia di gomma bruciata rallenta (si vede a terra: niente danni)
		S.loop(function(dt, t)
			if not S.alive(rec) then
				return false
			end
			for i = 1, #trail do
				local tr = trail[i]
				if tr.part.Parent then
					local list = G.targets(u.team, tr.pos, 1.6)
					for j = 1, #list do
						local o = list[j].u
						if not G.has(o, "slow") then
							S.status(o, "slow", 1.2, 0.5, u)
							S.fx("poof", { pos = tr.pos, r = 1.5, c = SMOKE })
						end
					end
				end
			end
			return true
		end, 8)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7
			rec.expires = G.now() + 7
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
