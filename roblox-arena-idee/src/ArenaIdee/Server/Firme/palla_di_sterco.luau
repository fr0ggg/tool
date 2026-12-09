-- PALLA DI TERRA (stella N, throw): arrivano due scarabei giocherelloni con la loro grossa palla di terra
-- e muschio. Si mettono ai due lati del nemico e se la passano spingendola all'indietro con le zampe,
-- come fanno davvero gli scarabei: "A TE!" "A ME!", e ogni passaggio gli rotola in mezzo ai piedi (la
-- corsia accesa e' l'avviso). Al terzo tocco la palla vola alta, "PALLONETTO!", gli cade in testa
-- (cerchio d'avviso), si sbriciola in terriccio e dalla zolla spunta una margherita: "FIORITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MOSS = Color3.fromRGB(95, 165, 70)
	local SOIL = Color3.fromRGB(205, 170, 110)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local YELLOW = Color3.fromRGB(255, 210, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local r = 1.2 * sz
			local cB = item.colors[1] or Color3.fromRGB(90, 70, 50)
			local cB2 = item.colors[2] or Color3.fromRGB(150, 110, 70)
			local ball = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * r, color = MOSS, mat = "Grass", life = 4.4, pos = spot + UP * r })
			local band = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.06 * r, 2.06 * r), color = SOIL, mat = "Sand", life = 4.4 })
			local bugs = {}
			for i = 1, 2 do
				bugs[i] = S.prop("bug", "beetle", { cB, cB2 }, 1.4 * sz)
				S.remove(bugs[i], 4.4)
				S.place(bugs[i], S.face(spot, dir))
			end
			local spin = 0
			local function put(p)
				ball.CFrame = CFrame.new(p) * CFrame.Angles(spin, 0, 0)
				band.CFrame = ball.CFrame
			end
			put(spot + UP * r)
			S.say(ball, "PALLA DI TERRA!", MOSS, 0.7)
			local E, side, hold = nil, nil, 1
			local spots = {}
			local function pass(n)
				local a, b = spots[hold], spots[3 - hold]
				local seen = {}
				local last = a + UP * r
				S.say(bugs[hold], n % 2 == 1 and "A TE!" or "A ME!", cB2, 0.5)
				S.fly(bugs[hold], S.cf(bugs[hold]).Position, a + side * (hold == 1 and -1.6 or 1.6), 0.2, 1)
				S.anim(0.4, function(x)
					local p = a:Lerp(b, x) + UP * r
					spin = spin + 0.5
					put(p)
					S.sweep(u, last, p, r, 4 * k, { knock = 14, fx = item.fx, bag = rec }, seen)
					last = p
				end)
				hold = 3 - hold
			end
			S.seq({
				-- gli scarabei si mettono ai lati del nemico
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					E = S.ground(e and G.pos(e) or (spot + dir * 10))
					local d = G.flatDir(G.pos(u), E)
					side = Vector3.new(-d.Z, 0, d.X)
					spots[1] = S.ground(E - side * 6.5)
					spots[2] = S.ground(E + side * 6.5)
					S.fly(bugs[1], spot, spots[1] - side * 1.6, 0.35, 3)
					S.fly(bugs[2], spot, spots[2] + side * 1.6, 0.35, 3)
					S.fly(ball, ball.Position, spots[1] + UP * r, 0.35, 4, function()
						put(spots[1] + UP * r)
					end)
					S.fx("line", { c = SOIL, from = spots[1] + UP * 0.2, to = spots[2] + UP * 0.2, w = 2 * r })
					S.warn(E, 2.6, 0.75, MOSS)
				end },
				{ 0.95, function()
					if E and S.alive(rec) and u.alive then
						pass(1)
						S.warn(E, 2.6, 0.6, MOSS)
					end
				end },
				{ 1.6, function()
					if E and S.alive(rec) and u.alive then
						pass(2)
					end
				end },
				-- pallonetto: cade in testa al nemico
				{ 2.05, function()
					if not (E and S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local L = (e and (G.pos(e) - E).Magnitude < 12) and S.ground(G.pos(e)) or E
					S.say(bugs[hold], "PALLONETTO!", cB2, 0.6)
					S.warn(L, 3.2, 0.7, YELLOW)
					S.fly(ball, ball.Position, L + UP * r, 0.7, 11, function()
						band.Transparency = 1
						S.remove(ball)
						S.remove(band)
						S.show("label", L + UP * 5, { tx = "PATAPUM!", c = SOIL, size = 1.2 })
						S.show("props", L + UP, { mode = "cube", c = SOIL, n = 8, size = 0.4 })
						S.fx("poof", { c = SOIL, pos = L + UP, r = 3 })
						S.hit(u, L, 3.2, 7 * k, { knock = 16, up = 10, stun = 0.5, fx = item.fx, bag = rec })
						-- dalla zolla spunta una margherita
						local stem = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.2, 0.2), color = MOSS, life = 1.6, cf = CFrame.new(L + UP * 0.8) * CFrame.Angles(0, 0, math.pi / 2) })
						local mid = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = YELLOW, life = 1.6, pos = L + UP * 1.7 })
						for i = 1, 5 do
							local an = i * math.pi * 2 / 5
							S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = WHITE, life = 1.6, pos = L + UP * 1.7 + Vector3.new(math.cos(an), 0, math.sin(an)) * 0.5 })
						end
						S.say(mid, "FIORITO!", YELLOW, 0.8)
						S.fade(stem, 1.4)
					end)
				end },
				{ 3.2, function()
					for i = 1, 2 do
						if bugs[i].Parent then
							S.say(bugs[i], "EVVIVA!", cB2, 0.5)
							S.fly(bugs[i], S.cf(bugs[i]).Position, S.cf(bugs[i]).Position, 0.3, 2)
							S.fade(bugs[i], 0.9)
						end
					end
				end },
			})
		end,
	}
end
