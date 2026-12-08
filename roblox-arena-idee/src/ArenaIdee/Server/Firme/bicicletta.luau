-- BICICLETTA (stella B): la bici arriva da sola e i pedali girano sempre piu' veloci, a mulinello,
-- con le righe del vento dietro. Poi il campanello trilla "DRIN DRIN!": un anello sonoro (cerchio
-- d'avviso) stordisce chi e' vicino. Infine la bici fa un balzo enorme e atterra sul nemico
-- (cerchio azzurro dove cade), rimbalza, suona un ultimo "DRIN!" e se ne va pedalando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BELL = Color3.fromRGB(255, 230, 80)
	local SKY = Color3.fromRGB(110, 200, 255)
	local WIND = Color3.fromRGB(235, 245, 255)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SKY)
		local bike = S.model(item, { height = math.clamp(item.height * (item.size or 1), 3, 6) })
		rec.model = bike
		local h = math.clamp(S.height(bike), 2.5, 7)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local P0 = S.ground(spot)
		local face = S.face(P0, dir)
		S.place(bike, face)
		S.fx("spawn", { pos = P0, r = 3, c = item.colors[1] })
		local extra = {}
		rec.extra = extra

		-- pedivella e pedali (girano attorno al centro della bici) + campanello sul manubrio
		local crank = S.part({ size = Vector3.new(0.25, h * 0.38, 0.25), color = Color3.fromRGB(60, 60, 70), mat = "Metal", life = 8 })
		local pedals = {}
		for i = 1, 2 do
			pedals[i] = S.part({ size = Vector3.new(0.9, 0.2, 0.5), color = item.colors[2] or item.colors[1], life = 8 })
		end
		local bell = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = BELL, mat = "Metal", life = 8 })
		extra[1], extra[2], extra[3], extra[4] = crank, pedals[1], pedals[2], bell
		local st = { spin = 0, rate = 2, ring = 0 }
		S.loop(function(dt)
			if not okm(rec, bike) then
				return false
			end
			st.spin = st.spin + dt * st.rate
			local cf = S.cf(bike)
			local hub = cf * CFrame.new(0, h * 0.28, 0)
			local rot = hub * CFrame.Angles(st.spin, 0, 0)
			crank.CFrame = rot
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				pedals[i].CFrame = hub * CFrame.Angles(st.spin + (i - 1) * math.pi, 0, 0) * CFrame.new(sx * 0.5, h * 0.19, 0) * CFrame.Angles(-(st.spin + (i - 1) * math.pi), 0, 0)
			end
			local wob = st.ring > 0 and math.sin(st.spin * 9) * 0.15 or 0
			bell.CFrame = cf * CFrame.new(h * 0.18 + wob, h * 0.82, -h * 0.55)
			st.ring = math.max(0, st.ring - dt)
			return true
		end, 8)

		-- 1) pedali a mulinello (sempre piu' veloci) e righe del vento
		S.say(bike, "PEDALA!", c, 0.9)
		local gust = 0
		S.anim(1.3, function(a)
			st.rate = 2 + 40 * a * a
			if not bike.Parent then
				return
			end
			S.place(bike, face * CFrame.new(0, math.abs(math.sin(a * 30)) * 0.15 * a, 0))
			if a >= gust then
				gust = a + 0.18
				local back = S.cf(bike).Position - dir * (h * 0.8) + UP * (h * (0.3 + math.random() * 0.5)) + side * ((math.random() - 0.5) * h)
				local w = S.part({ size = Vector3.new(0.12, 0.12, 2.5 + a * 4), cf = S.face(back, dir), color = WIND, neon = true, transp = 0.3, life = 0.35 })
				S.fade(w, 0.3)
			end
		end)

		S.seq({
			-- 2) campanello: anello sonoro d'avviso, poi stordisce
			{ 1.3, function()
				if not okm(rec, bike) then
					return
				end
				local p = S.cf(bike).Position
				st.ring = 0.9
				S.say(bike, "DRIN DRIN!", BELL, 1)
				S.warn(S.ground(p), 11, 0.6, BELL)
				S.show("ring", p + UP * h * 0.8, { c = BELL, r = 11, n = 2 })
			end },
			{ 1.9, function()
				if not okm(rec, bike) then
					return
				end
				local p = S.ground(S.cf(bike).Position)
				S.fx("pulse", { pos = p + UP * 2, r = 11, c = BELL })
				S.show("label", p + UP * (h + 3), { tx = "DRIIIN!", c = BELL })
				local _, list = S.hit(u, p + UP * 2, 11, 4 * k, { knock = 25, stun = 1, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.show("glyphs", list[i].u, { tx = "DRIN", c = BELL, mode = "spin", dur = 1 })
				end
			end },
			-- 3) il balzo: la bici si abbassa, poi salta sul nemico
			{ 2.4, function()
				if not okm(rec, bike) then
					return
				end
				local from = S.cf(bike).Position
				local f0 = S.cf(bike)
				S.say(bike, "HOP!", c, 0.7)
				local to, d
				-- si abbassa caricando il salto; il punto d'arrivo si sceglie quando parte
				S.anim(0.35, function(a)
					if bike.Parent then
						S.place(bike, f0 * CFrame.new(0, -0.6 * math.sin(a * math.pi), 0) * CFrame.Angles(math.rad(10) * math.sin(a * math.pi), 0, 0))
					end
				end, function()
					if not okm(rec, bike) then
						return
					end
					local e = S.enemy(u, 45)
					to = e and S.ground(G.pos(e)) or S.ground(from + dir * 18)
					d = G.flatDir(from, to)
					if d.Magnitude < 0.1 then
						d = dir
					end
					S.warn(to, 7, 0.75, c)
					S.place(bike, S.face(from, d))
					S.fx("jump", { pos = from, c = c })
					S.anim(0.75, function(a)
						if not bike.Parent then
							return
						end
						local p = from:Lerp(to, a) + UP * (12 * 4 * a * (1 - a))
						S.place(bike, S.face(p, d) * CFrame.Angles(math.rad(25) - math.rad(50) * a, 0, 0))
					end, function()
						if not okm(rec, bike) then
							return
						end
						S.place(bike, S.face(to, d))
						S.fx("boom", { pos = to, r = 6, c = c })
						S.fx("thud", { pos = to, r = 5 })
						S.hit(u, to + UP * 2, 7, 12 * k, { knock = 45, up = 20, fx = item.fx, bag = rec })
						-- piccolo rimbalzo, ultimo DRIN e via pedalando
						S.anim(0.4, function(a)
							if bike.Parent then
								S.place(bike, S.face(to + UP * (2.5 * 4 * a * (1 - a)), d))
							end
						end, function()
							if not bike.Parent then
								return
							end
							st.ring = 0.6
							S.say(bike, "DRIN!", BELL, 0.7)
							local away = Vector3.new(-d.Z, 0, d.X)
							S.anim(0.9, function(a)
								if bike.Parent then
									S.place(bike, S.face(S.ground(to + away * (22 * a * a)), away))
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
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			run(rec, spot or S.front(u, 7), dir or S.dir(u))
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
