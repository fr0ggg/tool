-- SOTTOMARINO (stella B): il prato davanti a te diventa una pozza d'acqua, il sottomarino affiora e
-- poi si immerge nel terreno: resta fuori solo il periscopio, che gira e fa "PING..." a ogni giro
-- di sonar. Quando trova i nemici partono siluri sotterranei: si vedono le bolle e il solco che corrono
-- sotto il prato, un cerchio blu sotto il bersaglio, e poi una colonna d'acqua che lo sbalza in aria.
-- Alla fine il sottomarino riaffiora un attimo ("BLUB!") e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 150, 255)
	local FOAM = Color3.fromRGB(220, 245, 255)
	local SONAR = Color3.fromRGB(120, 255, 170)
	local DIRT = Color3.fromRGB(110, 80, 50)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local P0 = S.ground(spot)
		local extra = {}
		rec.extra = extra

		-- pozza d'acqua (disco piatto) dove si immerge
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), cf = CFrame.new(P0 + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = WATER, transp = 0.25, mat = "Glass", life = 9 })
		extra[#extra + 1] = pool
		S.anim(0.4, function(a)
			if pool.Parent then
				local r = 12 * S.ease.back(a)
				pool.Size = Vector3.new(0.15, math.max(1, r), math.max(1, r))
			end
		end)

		local sub = S.model(item, { height = 4 })
		rec.model = sub
		local sh = math.clamp(S.height(sub), 2, 6)
		local face = S.face(P0, dir)
		S.place(sub, face - UP * sh * 1.5)
		-- periscopio: tubo + testa che gira
		local tube = S.part({ size = Vector3.new(0.35, 3, 0.35), color = item.colors[1], mat = "Metal", transp = 1, life = 9 })
		local head = S.part({ size = Vector3.new(0.6, 0.5, 1.1), color = item.colors[2] or item.colors[1], mat = "Metal", transp = 1, life = 9 })
		local lens = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = SONAR, neon = true, transp = 1, life = 9 })
		extra[#extra + 1] = tube
		extra[#extra + 1] = head
		extra[#extra + 1] = lens

		-- 1) affiora (spruzzi), saluta e si immerge
		S.anim(0.6, function(a)
			if sub.Parent then
				S.place(sub, face - UP * (sh * 1.5 * (1 - S.ease.out(a))))
			end
		end, function()
			if okm(rec, sub) then
				S.fx("geyser", { pos = P0, r = 4, c = FOAM })
				S.say(sub, "IMMERSIONE!", c, 1)
			end
		end)

		local st = { spin = 0, scope = false, lock = nil }
		S.seq({
			{ 1.2, function()
				if not okm(rec, sub) then
					return
				end
				S.fx("poof", { pos = P0, r = 4, c = FOAM })
				S.anim(0.6, function(a)
					if sub.Parent then
						S.place(sub, (face - UP * (sh * 1.6 * S.ease.inOut(a))) * CFrame.Angles(math.rad(-12) * math.sin(a * math.pi), 0, 0))
					end
				end, function()
					st.scope = true
					tube.Transparency = 0
					head.Transparency = 0
					lens.Transparency = 0
				end)
			end },
		})

		-- il periscopio gira (e punta il bersaglio quando lo trova)
		local pingAt = 2.0
		S.loop(function(dt, t)
			if not S.alive(rec) then
				return false
			end
			if st.scope and tube.Parent then
				local rise = math.min(1, (t - 1.8) * 3)
				local base = P0 + UP * (1.5 * math.max(0, rise))
				tube.CFrame = CFrame.new(base)
				local look
				if st.lock then
					look = G.flatDir(base, st.lock)
				else
					st.spin = st.spin + dt * 4
					look = Vector3.new(math.cos(st.spin), 0, math.sin(st.spin))
				end
				if look.Magnitude < 0.1 then
					look = dir
				end
				head.CFrame = S.face(base + UP * 1.6, look)
				lens.CFrame = CFrame.new(base + UP * 1.6 + look * 0.6)
				if t >= pingAt and not st.lock then
					pingAt = t + 0.6
					S.fx("pulse", { pos = P0 + UP * 0.5, r = 14, c = SONAR })
					S.say(base + UP * 3, "PING...", SONAR, 0.5)
				end
			end
			return true
		end, 9)

		-- un siluro sotterraneo verso un punto: bolle e solco che corrono, poi colonna d'acqua
		local function torpedo(target, delay, i)
			S.seq({
				{ delay, function()
					if not okm(rec, sub) then
						return
					end
					local tp = S.ground(target.alive and G.pos(target) or (P0 + dir * 20))
					st.lock = tp
					local from = P0 + UP * 0.2
					local d = G.flatDir(from, tp)
					local len = (Vector3.new(tp.X, from.Y, tp.Z) - from).Magnitude
					local travel = math.clamp(len / 30, 0.45, 1.0)
					S.warn(tp, 5, travel + 0.15, c)
					local puff = 0
					S.anim(travel, function(a)
						if a >= puff then
							puff = a + 0.12
							local p = S.ground(from:Lerp(tp, a))
							S.fx("poof", { pos = p, r = 1.4, c = DIRT })
							S.show("props", p + UP * 0.3, { c = FOAM, n = 2, mode = "ball", size = 0.4 })
							if #extra < 34 then
								local f = S.part({ size = Vector3.new(0.8, 0.1, len / 7), cf = S.face(p + UP * 0.06, d), color = DIRT, life = 1.6 })
								S.fade(f, 1.5)
							end
						end
					end, function()
						if not S.alive(rec) then
							return
						end
						-- colonna d'acqua
						S.fx("geyser", { pos = tp, r = 5, c = c })
						local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 4, 4), cf = CFrame.new(tp) * CFrame.Angles(0, 0, math.pi / 2), color = WATER, transp = 0.3, mat = "Glass", life = 1.4 })
						S.anim(0.9, function(a)
							if col.Parent then
								local hgt = 14 * math.sin(math.min(1, a * 1.6) * math.pi * 0.5) * (1 - math.max(0, a - 0.6) * 2.5)
								col.Size = Vector3.new(math.max(0.5, hgt), 4, 4)
								col.CFrame = CFrame.new(tp + UP * (hgt * 0.5)) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end, function()
							S.remove(col)
						end)
						S.show("label", tp + UP * 6, { tx = "SPLAAASH!", c = FOAM })
						S.hit(u, tp + UP * 2, 5, 11 * k, { knock = 20, up = 55, fx = item.fx, bag = rec })
						S.shake(tp, 1)
						if i == 3 then
							st.lock = nil
						end
					end)
				end },
			})
		end

		-- 2) sonar: trova fino a 3 nemici e lancia i siluri
		S.seq({
			{ 3.0, function()
				if not okm(rec, sub) then
					return
				end
				local list = G.targets(u.team, P0, 55)
				S.say(P0 + UP * 5, "BERSAGLIO!", SONAR, 0.8)
				local n = math.max(1, math.min(3, #list))
				for i = 1, 3 do
					local t = list[((i - 1) % math.max(1, #list)) + 1]
					if t then
						torpedo(t.u, (i - 1) * 0.6, i)
					elseif i <= n then
						torpedo({ alive = false }, (i - 1) * 0.6, i)
					end
				end
			end },
			-- 3) riaffiora, "BLUB!" e se ne va
			{ 5.4, function()
				if not okm(rec, sub) then
					return
				end
				st.scope = false
				S.remove(tube)
				S.remove(head)
				S.remove(lens)
				S.fx("geyser", { pos = P0, r = 4, c = FOAM })
				S.anim(0.5, function(a)
					if sub.Parent then
						S.place(sub, face - UP * (sh * 1.6 * (1 - S.ease.out(a))))
					end
				end, function()
					if not sub.Parent then
						return
					end
					S.say(sub, "BLUB!", c, 0.8)
					S.anim(0.8, function(a)
						if sub.Parent then
							S.place(sub, face * CFrame.Angles(math.rad(-20) * a, 0, 0) - UP * (sh * 2 * a) + dir * (6 * a))
						end
					end, function()
						if sub.Parent then
							sub:Destroy()
						end
						if pool.Parent then
							S.fade(pool, 0.5)
						end
					end)
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7.5
			rec.expires = G.now() + 7.5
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
