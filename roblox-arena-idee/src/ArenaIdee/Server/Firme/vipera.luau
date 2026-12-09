-- VIPERA (stella F, trappola): attorno al nemico spuntano tre ciuffi d'erba e la vipera e' nascosta in
-- uno solo. I ciuffi frusciano a turno ("fsss...") per confonderti, poi uno si apre: una riga verde a
-- terra punta dritta sul nemico (l'avviso) e la vipera scatta come una molla: "MORSO!". Dove morde
-- restano due forellini velenosi che pungono chi li pesta. Poi si rintana in un altro ciuffo e riprova.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRASS = Color3.fromRGB(70, 150, 50)
	local VENOM = Color3.fromRGB(150, 230, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, VENOM)
			local tufts = {}
			local center = S.ground(spot)
			local real = math.random(1, 3)

			local function blades(t, wob)
				for j = 1, 3 do
					local b = t.blades[j]
					if b.Parent then
						b.CFrame = CFrame.new(t.pos + UP * 1.1) * CFrame.Angles(0, j * 2.1, 0) * CFrame.Angles(0.25 + math.sin(wob + j) * 0.35, 0, 0)
					end
				end
			end

			local function bite(n)
				if not (S.alive(rec) and u.alive) then
					return
				end
				local from = tufts[real].pos
				local e = G.nearestEnemy(u.team, center, 22) or S.enemy(u, 40)
				local goal = e and S.ground(G.pos(e)) or center
				S.say(from + UP * 2, "fsss...", c, 0.6)
				S.fx("line", { c = c, from = from + UP * 0.2, to = goal + UP * 0.2, w = 0.4 })
				S.warn(goal, 3.5, 0.6, c)
				local snake = S.model(item, { height = 1.2 * math.clamp(item.size or 1, 0.7, 1.6) })
				S.remove(snake, 2)
				S.place(snake, S.face(from - UP * 1, goal - from))
				S.anim(0.5, function(a)
					if snake.Parent then
						S.place(snake, S.face(from + UP * (a - 1) * 0.8, goal - from) * CFrame.new(0, 0, math.sin(a * 30) * 0.1))
					end
				end)
				S.seq({
					{ 0.6, function()
						if not (snake.Parent and u.alive and S.alive(rec)) then
							return
						end
						S.fly(snake, from, goal, 0.18, 1, function()
							S.show("label", goal + UP * 4, { tx = "MORSO!", c = c })
							S.fx("bite", { model = snake, pos = goal + UP })
							S.hit(u, goal, 3.5, 10 * k, { knock = 12, fx = item.fx, bag = rec })
							-- due forellini velenosi a terra
							local holes = {}
							for j = 1, 2 do
								holes[j] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.2, 0.5), pos = goal + Vector3.new((j - 1.5) * 1.2, 0.1, 0), color = c, neon = true, life = 4 })
							end
							local stung = {}
							S.loop(function(dt, t)
								if not (S.alive(rec) and u.alive) or t > 3.8 then
									return false
								end
								local list = S.targets(u.team, goal, 2.5)
								for i = 1, #list do
									local o = list[i].u
									if not stung[o] and t > 0.3 then
										stung[o] = true
										S.hitOne(u, o, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
										S.show("glyphs", o, { tx = "!", c = c, n = 3, dur = 0.6 })
									end
								end
								return true
							end, 4)
							-- si rintana in un altro ciuffo
							real = real % 3 + 1
							S.fly(snake, goal, tufts[real].pos - UP * 0.8, 0.4, 2, function()
								S.remove(snake)
							end)
						end)
					end },
				})
			end

			S.seq({
				{ 0.25, function()
					local e = S.enemy(u, 45)
					if e then
						center = S.ground(G.pos(e))
					end
					local a0 = math.random() * math.pi * 2
					for i = 1, 3 do
						local a = a0 + i * math.pi * 2 / 3
						local t = { pos = S.ground(center + Vector3.new(math.cos(a), 0, math.sin(a)) * 6), blades = {} }
						for j = 1, 3 do
							t.blades[j] = S.part({ shape = "Wedge", size = Vector3.new(0.5, 2.2, 0.8), color = item.colors[2] or GRASS, life = 7.5 })
						end
						tufts[i] = t
						blades(t, 0)
						S.fx("uproot", { pos = t.pos, r = 1.5 })
					end
					-- fruscio a turno
					S.loop(function(dt, t)
						if not S.alive(rec) or t > 7 then
							return false
						end
						local who = math.floor(t * 4) % 3 + 1
						for i = 1, 3 do
							blades(tufts[i], (i == who) and t * 25 or 0)
						end
						return true
					end, 7.2)
				end },
				{ 1.2, function()
					bite(1)
				end },
				{ 3.4, function()
					bite(2)
				end },
			})
		end,
	}
end
