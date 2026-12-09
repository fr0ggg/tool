-- PLUTONE (stella F, lancio): lanci Plutone insieme alla sua lunetta grigia. Arrivati sul nemico non lo
-- colpiscono subito: gli girano attorno in un'orbita che si stringe sempre di piu' (l'anello a terra e'
-- l'avviso), con Plutone offeso che brontola "SONO UN PIANETA!". Al centro i due si scontrano: "BONK!",
-- e il nemico gira confuso. Poi Plutone, ancora arrabbiato, rimbalza via tre volte su chi trova ("NANO A CHI?!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(220, 200, 170)
	local MOON = Color3.fromRGB(150, 150, 160)
	local SULK = { "UFF!", "NANO A CHI?!", "HMPF!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, ICE)
			local size = math.clamp(item.size or 1, 0.6, 2)
			local R = 8
			S.seq({ { 0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local at = e and S.ground(G.pos(e)) or S.front(u, 14, rec.ps.aim)
				local planet = S.model(item, { height = 2 * size })
				local moon = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * size, color = MOON, mat = "Slate", life = 2.5 })
				S.remove(planet, 6.5)
				local from = G.pos(u) + UP * 2
				local a0 = math.atan2((from - at).Z, (from - at).X)
				local start = at + Vector3.new(math.cos(a0), 0, math.sin(a0)) * R + UP * 2
				S.fly(planet, from, start, 0.5, 4)
				S.fly(moon, from, start, 0.5, 6)
				S.warn(at, R, 1.6, c)
				S.seq({ { 0.5, function()
					if not (S.alive(rec) and u.alive and planet.Parent) then
						return
					end
					S.say(planet, "SONO UN PIANETA!", c, 1.2)
					S.show("ring", at + UP * 0.3, { c = c, r = R, n = 1 })
					-- orbita che si stringe
					S.anim(1.1, function(a)
						if not planet.Parent then
							return
						end
						local r = R * (1 - S.ease.inOut(a))
						local ang = a0 + a * a * math.pi * 5
						S.place(planet, CFrame.new(at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r + UP * 2) * CFrame.Angles(0, ang * 2, 0))
						if moon.Parent then
							moon.CFrame = CFrame.new(at + Vector3.new(math.cos(ang + math.pi), 0, math.sin(ang + math.pi)) * r + UP * 2)
						end
					end, function()
						S.remove(moon)
						if not (S.alive(rec) and u.alive and planet.Parent) then
							return
						end
						S.show("label", at + UP * 5, { tx = "BONK!", c = c })
						S.fx("nova", { pos = at + UP * 2, r = 4, c = c })
						local _, list = S.hit(u, at, 4, 12 * k, { knock = 35, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 2, 1, u)
							S.show("glyphs", list[i].u, { tx = "*", c = c, n = 5, mode = "swirl", dur = 1.5 })
						end
						-- tre rimbalzi arrabbiati
						local cur = at
						local function hop(n)
							if n > 3 or not (S.alive(rec) and u.alive and planet.Parent) then
								S.fade(planet, 0.4)
								return
							end
							local o = G.nearestEnemy(u.team, cur, 24)
							local goal
							if o and (G.pos(o) - cur).Magnitude > 2 then
								goal = S.ground(G.pos(o))
							else
								local r = math.random() * math.pi * 2
								goal = S.ground(cur + Vector3.new(math.cos(r), 0, math.sin(r)) * 7)
							end
							S.warn(goal, 3, 0.55, c)
							S.say(planet, SULK[n], c, 0.6)
							S.fly(planet, cur + UP * 2, goal + UP * 1, 0.55, 5, function()
								S.fx("thud", { pos = goal, r = 3 })
								S.hit(u, goal, 3, 3 * k, { knock = 25, fx = item.fx, bag = rec })
								cur = goal
								hop(n + 1)
							end, 1)
						end
						hop(1)
					end)
				end } })
			end } })
		end,
	}
end
