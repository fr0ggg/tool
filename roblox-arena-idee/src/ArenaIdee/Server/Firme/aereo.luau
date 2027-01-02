-- AEREO (stella A): una pista si stende accanto a te, l'aereo rulla e decolla, le ruote rientrano.
-- Fa un giro della morte lasciando una scia di fumo colorato, poi passa sul nemico e sgancia una
-- fila di bombette col paracadute (ognuna col suo cerchio a terra). Infine risale e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ASPHALT = Color3.fromRGB(45, 45, 50)
	local CHUTE = Color3.fromRGB(255, 90, 90)
	local BOMB = Color3.fromRGB(35, 35, 40)

	-- bombetta col paracadute: scende piano fino al suo cerchio, poi scoppia
	local function dropBomb(rec, u, from, to, k, c, item)
		S.warn(to, 4.5, 1.1, Color3.fromRGB(255, 70, 50))
		local ball = S.part({ size = Vector3.new(0.9, 0.9, 0.9), shape = "Ball", color = BOMB, pos = from, life = 1.6 })
		local chute = S.part({ size = Vector3.new(2.6, 1, 2.6), shape = "Ball", color = CHUTE, transp = 1, pos = from + UP * 2, life = 1.6 })
		S.anim(1.1, function(a)
			if not ball.Parent then
				return
			end
			-- prima cade veloce, poi si apre il paracadute e scende dondolando
			local fall = a < 0.15 and (a / 0.15) * 0.25 or (0.25 + (a - 0.15) / 0.85 * 0.75)
			local p = from:Lerp(to + UP * 0.5, fall) + Vector3.new(math.sin(a * 9) * 0.5, 0, 0)
			ball.CFrame = CFrame.new(p)
			if chute.Parent then
				chute.Transparency = a < 0.15 and 1 or 0.05
				chute.CFrame = CFrame.new(p + UP * 2.2) * CFrame.Angles(0, 0, math.sin(a * 9) * 0.15)
			end
		end, function()
			S.remove(ball)
			S.remove(chute)
			if not S.alive(rec) then
				return
			end
			S.fx("boom", { pos = to + UP * 0.5, r = 4, c = c })
			S.hit(u, to, 4.5, 6 * k, { knock = 30, fx = item.fx, bag = rec })
		end)
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 60))
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local me = (u and u.root) and u.root.Position or spot
		local ph = math.clamp(item.height * (item.size or 1) * 0.45, 2.5, 7)
		local plane = S.model(item, { height = ph })
		rec.model = plane
		-- pista accanto a te
		local R0 = S.ground(me + side * 7 - dir * 10)
		local runLen = 24
		local R1 = S.ground(R0 + dir * runLen)
		local strip = S.part({ size = Vector3.new(5, 0.1, 0.1), cf = S.face(R0, dir), color = ASPHALT, mat = "Concrete", life = 6 })
		local dashes = {}
		for i = 1, 3 do
			dashes[i] = S.part({ size = Vector3.new(0.4, 0.12, 2.5), cf = S.face(R0 + dir * (i * 6) + UP * 0.03, dir), color = Color3.new(1, 1, 1), transp = 1, life = 6 })
		end
		rec.extra = { strip, dashes[1], dashes[2], dashes[3] }
		S.anim(0.4, function(a)
			if strip.Parent then
				local l = runLen * S.ease.out(a) + 0.1
				strip.Size = Vector3.new(5, 0.1, l)
				strip.CFrame = S.face(R0 + dir * (l * 0.5) + UP * 0.02, dir)
			end
			for i = 1, 3 do
				if dashes[i].Parent and a * runLen >= i * 6 then
					dashes[i].Transparency = 0
				end
			end
		end)
		S.place(plane, S.face(R0, dir))
		S.fx("spawn", { pos = R0, r = 3, c = item.colors[1] })
		-- ruote: rientrano dopo il decollo
		local wheels = {}
		local woff = { Vector3.new(0, 0, -ph * 0.6), Vector3.new(-ph * 0.35, 0, ph * 0.15), Vector3.new(ph * 0.35, 0, ph * 0.15) }
		for i = 1, 3 do
			wheels[i] = S.part({ size = Vector3.new(0.35, ph * 0.22, ph * 0.22), shape = "Cylinder", color = Color3.fromRGB(20, 20, 20), life = 3 })
		end
		local st = { wheelUp = 0, trail = false, hue = 0 }
		local nextPuff = 0
		S.loop(function(dt, t)
			if not (plane.Parent and S.alive(rec)) then
				for i = 1, 3 do
					S.remove(wheels[i])
				end
				return false
			end
			local cf = S.cf(plane)
			for i = 1, 3 do
				if wheels[i].Parent then
					local o = woff[i]
					wheels[i].CFrame = cf * CFrame.new(o.X, -ph * 0.08 + st.wheelUp, o.Z)
				end
			end
			if st.trail and t >= nextPuff then
				nextPuff = t + 0.07
				st.hue = st.hue + 1
				local cols = item.colors
				local col = cols[(st.hue % #cols) + 1] or Color3.new(1, 1, 1)
				S.fx("poof", { pos = cf.Position - cf.LookVector * ph * 0.8, r = 1.8, c = col })
			end
			return true
		end, 7)

		local loopC = R1 + UP * (12 + 10)
		S.cine(u, {
			title = "DECOLLO!",
			c = Color3.fromRGB(200, 230, 255),
			shots = {
				{ from = R0 + dir * 12 + side * 6 + UP * 1.2, at = R0 + UP * 2, to = R0 + dir * 16 + side * 6 + UP * 2, t = 1.2, fov = 55 },
				{ from = R1 + side * 34 + UP * 10, at = loopC, t = 1.0, fov = 60 },
			},
		})
		S.say(plane, "PISTA LIBERA!", Color3.fromRGB(200, 230, 255), 0.9)

		S.seq({
			-- 1) rullaggio e decollo
			{ 0.4, function()
				if not (S.alive(rec) and plane.Parent) then
					return
				end
				S.fx("poof", { pos = R0 - dir * 2, r = 2.5, c = Color3.fromRGB(200, 200, 200) })
				S.anim(1.0, function(a)
					if not plane.Parent then
						return
					end
					local lift = math.max(0, (a - 0.5) / 0.5)
					local p = R0:Lerp(R1, a * a) + UP * (12 * lift * lift)
					S.place(plane, S.face(p, dir) * CFrame.Angles(math.rad(14) * lift, 0, 0))
				end)
			end },
			{ 1.15, function()
				S.anim(0.3, function(a)
					st.wheelUp = ph * 0.15 * a
				end, function()
					for i = 1, 3 do
						S.remove(wheels[i])
					end
				end)
			end },
			-- 2) giro della morte con scia colorata
			{ 1.4, function()
				if not (S.alive(rec) and plane.Parent) then
					return
				end
				st.trail = true
				S.say(plane, "YIIIHAA!", Color3.new(1, 1, 1), 1)
				S.anim(1.5, function(a)
					if not plane.Parent then
						return
					end
					local th = a * math.pi * 2
					local p = loopC + dir * (math.sin(th) * 10) - UP * (math.cos(th) * 10)
					local tan = dir * math.cos(th) + UP * math.sin(th)
					local toC = loopC - p
					if toC.Magnitude < 0.01 then
						toC = UP
					end
					S.place(plane, CFrame.lookAt(p, p + tan, toC.Unit))
				end)
			end },
			-- 3) passaggio sul nemico: fila di bombette col paracadute
			{ 2.9, function()
				st.trail = false
				if not (S.alive(rec) and plane.Parent) then
					return
				end
				local L0 = R1 + UP * 12
				local e = S.enemy(u, 70)
				local T = e and S.ground(G.pos(e)) or S.ground(L0 + dir * 20)
				local runDir = G.flatDir(L0, T)
				if (Vector3.new(T.X, L0.Y, T.Z) - L0).Magnitude < 6 then
					runDir = dir
				end
				local B1 = Vector3.new(T.X, L0.Y - 2, T.Z) + runDir * 14
				local dur = math.clamp((B1 - L0).Magnitude / 32, 0.8, 1.6)
				S.say(plane, "BOMBETTE!", CHUTE, 0.8)
				S.anim(dur, function(a)
					if plane.Parent then
						local p = L0:Lerp(B1, a)
						S.place(plane, CFrame.lookAt(p, p + (B1 - L0)) * CFrame.Angles(0, 0, math.sin(a * math.pi * 2) * 0.12))
					end
				end, function()
					-- 4) risale e sparisce
					if not plane.Parent then
						return
					end
					local p0 = S.cf(plane).Position
					local p1 = p0 + runDir * 30 + UP * 25
					S.anim(0.9, function(a)
						if plane.Parent then
							local p = p0:Lerp(p1, a)
							S.place(plane, CFrame.lookAt(p, p + (p1 - p0)) * CFrame.Angles(0, 0, a * math.pi * 2))
						end
					end, function()
						if plane.Parent then
							S.fade(plane, 0.3)
						end
					end)
				end)
				local n = math.clamp(math.floor(5 * (item.count or 1) + 0.5), 4, 7)
				for i = 1, n do
					local off = (i - (n + 1) / 2) * 4
					local land = S.ground(T + runDir * off)
					S.seq({
						{ dur * (0.2 + 0.6 * (i - 1) / math.max(1, n - 1)), function()
							if plane.Parent and S.alive(rec) then
								local from = S.cf(plane).Position - UP * ph * 0.3
								dropBomb(rec, u, from, land, k, c, item)
							end
						end },
					})
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			run(rec, spot or S.front(u, 8), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			for _, p in ipairs(rec.extra or {}) do
				if p.Parent then
					S.fade(p, 0.4)
				end
			end
		end,
	}
end
