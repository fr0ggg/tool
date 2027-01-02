-- RAZZO (stella A): un razzo spunta accanto a te, conto alla rovescia 3-2-1 nei fumetti, ci sali
-- sopra e decolli in verticale. In alto si ferma al rallentatore e gira il muso verso il gruppo di
-- nemici piu' grosso (cerchio rosso), tu scendi planando e lui picchia giu': esplosione e nemici in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLAME = Color3.fromRGB(255, 150, 50)
	local RED = Color3.fromRGB(255, 60, 40)

	-- il centro del gruppo di nemici piu' numeroso
	local function biggestGroup(u, from, range)
		local list = G.targets(u.team, from, range)
		local best, bestN = nil, 0
		for i = 1, #list do
			local p = G.pos(list[i].u)
			local n = 0
			for j = 1, #list do
				if (G.pos(list[j].u) - p).Magnitude < 10 then
					n = n + 1
				end
			end
			if n > bestN then
				best, bestN = p, n
			end
		end
		if not best then
			return nil, 0
		end
		local sum, cnt = Vector3.new(), 0
		for j = 1, #list do
			local q = G.pos(list[j].u)
			if (q - best).Magnitude < 10 then
				sum = sum + q
				cnt = cnt + 1
			end
		end
		return sum / math.max(1, cnt), bestN
	end

	-- il muso (in alto nella ricetta) che punta lungo v
	local function nose(p, v)
		if v.Magnitude < 0.01 then
			return CFrame.new(p)
		end
		local up = math.abs(v.Unit.Y) > 0.95 and Vector3.new(0, 0, 1) or UP
		return CFrame.lookAt(p, p + v, up) * CFrame.Angles(-math.pi / 2, 0, 0)
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local fx = {}
		for key, v in pairs(item.fx or {}) do
			if key ~= "explode" then
				fx[key] = v -- l'esplosione la fa gia' la mossa
			end
		end
		local c = G.fxColor(item.fx, FLAME)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local base = S.ground((u and u.root and u.root.Position or spot) + side * 3)
		local rocket = S.prop("aircraft", "rocket", { item.colors[1], item.colors[2] or item.colors[1], RED }, 6)
		rec.model = rocket
		local rh = math.clamp(S.height(rocket), 3, 10)
		S.place(rocket, CFrame.new(base - UP * rh))
		S.fx("uproot", { pos = base, r = 3 })
		S.anim(0.4, function(a)
			if rocket.Parent then
				S.place(rocket, CFrame.new(base - UP * rh * (1 - S.ease.out(a))))
			end
		end)
		local flame = S.part({ size = Vector3.new(1, 1, 1), shape = "Ball", color = c, neon = true, transp = 1, life = 6 })
		rec.flame = flame
		local st = { mode = "ground", fire = false }
		local apex = base + UP * 36

		-- il razzo segue chi ci e' sopra mentre sale; la fiamma segue il razzo
		S.loop(function(dt, t)
			if not (rocket.Parent and S.alive(rec)) then
				S.remove(flame)
				return false
			end
			if st.mode == "ride" then
				local p
				if u and u.alive and u.root then
					p = u.root.Position - UP * (3 + rh)
				else
					p = base + UP * (36 * math.min(1, t / 2))
				end
				S.place(rocket, CFrame.new(p) * CFrame.Angles(0, t * 3, 0))
			end
			if flame.Parent then
				local cf = S.cf(rocket)
				flame.Transparency = st.fire and 0.05 or 1
				local s = 1 + math.random() * 1.2
				flame.Size = Vector3.new(s, s * 1.6, s)
				flame.CFrame = cf * CFrame.new(0, -s * 0.6, 0)
			end
			return true
		end, 6)

		S.cine(u, {
			title = "3, 2, 1... VIA!",
			c = FLAME,
			shots = {
				{ from = base - side * 6 - dir * 4 + UP * 1, at = base + UP * (rh + 2), to = base - side * 6 - dir * 4 + UP * 8, t = 1.3, fov = 65 },
				{ from = base + UP * 6 - side * 10, at = apex, t = 0.8, fov = 55 },
			},
		})
		-- conto alla rovescia nei fumetti
		local counts = { "3", "2", "1", "VIA!" }
		for i = 1, 4 do
			S.seq({
				{ (i - 1) * 0.35, function()
					if rocket.Parent then
						S.say(rocket, counts[i], (i == 4) and FLAME or Color3.new(1, 1, 1), 0.4)
						if i < 4 then
							S.fx("poof", { pos = base, r = 2, c = Color3.fromRGB(200, 200, 200) })
						end
					end
				end },
			})
		end

		local target = nil
		S.seq({
			-- 1) decollo in verticale con te sopra
			{ 1.05, function()
				if not (S.alive(rec) and rocket.Parent) then
					return
				end
				st.mode = "ride"
				st.fire = true
				S.fx("blast", { pos = base, r = 5, c = c })
				S.fx("jet", { model = rocket, time = 1 })
				S.shake(base, 1.5)
				if u and u.alive and u.root then
					G.motion(u, "dash", UP * 55, 0.7)
					S.say(u.model, "SI VOLA!", FLAME, 0.9)
				end
			end },
			-- 2) in alto si ferma al rallentatore e prende la mira
			{ 1.8, function()
				if not (S.alive(rec) and rocket.Parent) then
					return
				end
				st.mode = "aim"
				st.fire = false
				if u and u.alive then
					G.motion(u, "glide", 2.5) -- tu scendi planando
				end
				local here = S.cf(rocket).Position
				local center = biggestGroup(u, G.pos(u), 70)
				target = S.ground(center or (spot + dir * 16))
				local R = 10 * math.clamp(item.size or 1, 0.8, 1.6)
				S.warn(target, R, 0.95, RED)
				S.say(rocket, "BERSAGLIO!", RED, 0.8)
				local v0 = UP
				local v1 = target - here
				S.anim(0.45, function(a)
					if rocket.Parent then
						local v = v0:Lerp(v1.Unit, S.ease.inOut(a))
						S.place(rocket, nose(here + UP * (1.5 * math.sin(a * math.pi)), v))
					end
				end)
				-- 3) picchiata
				S.seq({
					{ 0.5, function()
						if not (S.alive(rec) and rocket.Parent) then
							return
						end
						st.fire = true
						local from = S.cf(rocket).Position
						S.anim(0.45, function(a)
							if rocket.Parent then
								local p = from:Lerp(target + UP * 1, a * a)
								S.place(rocket, nose(p, target - from))
							end
						end, function()
							st.fire = false
							if not S.alive(rec) then
								return
							end
							if rocket.Parent then
								rocket:Destroy()
							end
							S.remove(flame)
							-- 4) esplosione: tutti in aria
							S.fx("boom", { pos = target + UP, r = R, c = c })
							S.fx("crater", { pos = target, r = R * 0.5 })
							S.flash(target + UP * 3, Color3.fromRGB(255, 230, 160), R)
							S.shake(target, 3)
							S.say(target + UP * 4, "KABOOM!", c, 1)
							local n, list = S.hit(u, target, R, 18 * k, { knock = 30, fx = fx, bag = rec })
							for i = 1, #list do
								local o = list[i].u
								if o.alive then
									G.knock(o, G.flatDir(target, G.pos(o)) * 20 + UP * 80)
								end
							end
							local ring = S.part({ size = Vector3.new(0.3, 2, 2), shape = "Cylinder", color = c, neon = true, cf = CFrame.new(target + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2), life = 0.8 })
							S.anim(0.5, function(a)
								if ring.Parent then
									local d = 2 + R * 2.4 * a
									ring.Size = Vector3.new(0.3, d, d)
									ring.Transparency = a
								end
							end)
						end)
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 5
			rec.expires = G.now() + 5
			run(rec, spot or S.front(u, 8), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			if rec.flame then
				S.remove(rec.flame)
			end
		end,
	}
end
