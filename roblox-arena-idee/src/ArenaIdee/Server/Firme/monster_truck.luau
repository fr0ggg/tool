-- MONSTER TRUCK (stella B): il monster truck fa rombare il motore e sotto le ruote enormi spuntano
-- quattro molle verdi. Poi parte a balzi verso i nemici: ogni salto e' piu' alto del precedente
-- (1, 2, 3!), e a ogni atterraggio c'e' prima il cerchio dove cade, poi lo schianto che fa tremare la terra
-- e si allarga sempre di piu'. L'ultimo salto e' altissimo e finisce con un "CRUNCH!" e un cratere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIME = Color3.fromRGB(150, 255, 60)
	local MUD = Color3.fromRGB(110, 80, 45)
	local SMOKE = Color3.fromRGB(90, 90, 90)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, LIME)
		local truck = S.model(item, { height = math.clamp(item.height * (item.size or 1), 4, 8) })
		rec.model = truck
		local h = math.clamp(S.height(truck), 3, 9)
		local P0 = S.ground(spot)
		S.place(truck, S.face(P0, dir))
		S.fx("spawn", { pos = P0, r = h, c = item.colors[1] })
		local extra = {}
		rec.extra = extra

		-- molle sotto le ruote: si allungano quando salta
		local springs = {}
		for i = 1, 4 do
			springs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, h * 0.3, h * 0.3), color = c, neon = true, transp = 1, life = 9 })
			extra[#extra + 1] = springs[i]
		end
		local st = { spring = 0, show = false }
		local offs = { Vector3.new(-1, 0, -1), Vector3.new(1, 0, -1), Vector3.new(-1, 0, 1), Vector3.new(1, 0, 1) }
		S.loop(function(dt, t)
			if not okm(rec, truck) then
				return false
			end
			local cf = S.cf(truck)
			local len = math.max(0.2, st.spring)
			for i = 1, 4 do
				local o = offs[i]
				local p = cf * Vector3.new(o.X * h * 0.45, -len * 0.5, o.Z * h * 0.6)
				springs[i].Transparency = st.show and 0.1 or 1
				springs[i].Size = Vector3.new(len, h * 0.25, h * 0.25)
				-- cilindro in piedi che gira come una molla
				springs[i].CFrame = CFrame.new(p) * CFrame.Angles(0, t * 12, math.pi / 2)
			end
			return true
		end, 9)

		-- un balzo da "from" al punto mirato; avviso, volo, schianto
		local hops = { { 7, 6, 8 }, { 11, 8, 10 }, { 16, 11, 14 } } -- altezza, raggio, danno
		local function hop(i, from)
			if not okm(rec, truck) then
				return
			end
			local spec = hops[i]
			local e = S.enemy(u, 50)
			local goal = e and S.ground(G.pos(e)) or S.ground(from + dir * 10)
			local d = G.flatDir(from, goal)
			if d.Magnitude < 0.1 then
				d = dir
			end
			local dist = (Vector3.new(goal.X, from.Y, goal.Z) - from).Magnitude
			-- il primo salto atterra a meta' strada, gli altri addosso al nemico
			local to = (i == 1 and dist > 10) and S.ground(from + d * (dist * 0.55)) or goal
			local r = spec[2]
			local air = 0.5 + i * 0.12
			-- carica: si schiaccia sulle molle
			S.warn(to, r, 0.35 + air, c)
			S.show("label", truck, { tx = tostring(i) .. (i == 3 and "!!!" or "!"), c = c })
			local f0 = S.face(from, d)
			st.show = true
			S.anim(0.35, function(a)
				st.spring = h * 0.3 * (1 - 0.6 * a)
				if truck.Parent then
					S.place(truck, f0 + UP * st.spring)
				end
			end, function()
				if not okm(rec, truck) then
					return
				end
				S.fx("jump", { pos = from, c = c })
				S.fx("poof", { pos = from, r = 3, c = MUD })
				S.anim(air, function(a)
					st.spring = h * (0.3 + 0.5 * math.sin(math.min(1, a * 3) * math.pi * 0.5))
					if truck.Parent then
						local p = from:Lerp(to, a) + UP * (spec[1] * 4 * a * (1 - a) + st.spring * (1 - a))
						S.place(truck, S.face(p, d) * CFrame.Angles(math.rad(15) - math.rad(30) * a, 0, math.rad(8) * math.sin(a * math.pi * 2)))
					end
				end, function()
					if not okm(rec, truck) then
						return
					end
					st.spring = h * 0.12
					S.place(truck, S.face(to, d) + UP * st.spring)
					S.fx("quake", { pos = to, r = r * 1.4, big = i == 3 })
					S.fx("thud", { pos = to, r = r })
					S.show("ring", to, { c = c, r = r })
					S.shake(to, 1 + i * 0.6)
					S.hit(u, to + UP * 1.5, r, spec[3] * k, { knock = 40 + i * 10, up = 15 + i * 8, fx = item.fx, bag = rec })
					if i < 3 then
						S.say(truck, i == 1 and "BOING!" or "BOOOING!", c, 0.6)
						S.seq({
							{ 0.1, function()
								hop(i + 1, to)
							end },
						})
					else
						S.fx("crater", { pos = to, r = r * 0.8 })
						S.show("label", to + UP * 6, { tx = "CRUNCH!", c = LIME })
						S.show("props", to + UP, { c = MUD, n = 12, mode = "cube", size = 0.7 })
						-- fine: sgasata nel fumo e sparisce
						S.seq({
							{ 0.8, function()
								if not okm(rec, truck) then
									return
								end
								st.show = false
								S.say(truck, "VROAAAR!", c, 0.8)
								S.fx("poof", { pos = to, r = 4, c = SMOKE })
								local f1 = S.cf(truck)
								S.anim(0.6, function(a)
									if truck.Parent then
										S.place(truck, f1 + d * (22 * a * a))
									end
								end, function()
									if truck.Parent then
										S.fade(truck, 0.3)
									end
								end)
							end },
						})
					end
				end)
			end)
		end

		-- rombo del motore (sobbalza), poi i balzi
		S.say(truck, "VROOM VROOM!", c, 1)
		local f = S.face(P0, dir)
		local puff = 0
		S.anim(0.9, function(a)
			if truck.Parent then
				S.place(truck, f * CFrame.Angles(math.rad(3) * math.sin(a * 40), 0, math.rad(2) * math.sin(a * 33)))
				if a >= puff then
					puff = a + 0.2
					S.fx("poof", { pos = P0 - dir * (h * 0.8) + UP * h * 0.5, r = 2, c = SMOKE })
				end
			end
		end)
		S.seq({
			{ 1.0, function()
				hop(1, P0)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7
			rec.expires = G.now() + 7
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
