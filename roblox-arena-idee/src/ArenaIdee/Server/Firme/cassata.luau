-- CASSATA (stella K, bomb): la cassata siciliana vola ai piedi del nemico e si mette in mostra: i quattro
-- lati di marzapane verde si aprono come i petali di un fiore, sulla glassa bianca i canditi colorati
-- girano come una giostrina e per terra si allarga il cerchio (l'avviso). "CHE MERAVIGLIA!" Poi "BOOM!":
-- il cuore di ricotta scoppia in una nuvola dolce che confonde, e la giostrina di canditi si allarga in un
-- anello colorato che spazza tutto attorno. "W LA CASSATA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(150, 210, 140)
	local ICING = Color3.fromRGB(250, 250, 245)
	local RICOTTA = Color3.fromRGB(255, 245, 225)
	local FRUITS = { Color3.fromRGB(220, 30, 40), Color3.fromRGB(255, 150, 30), Color3.fromRGB(60, 170, 70), Color3.fromRGB(250, 210, 50) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cG = item.colors[1] or GREEN
			local cW = item.colors[2] or ICING
			local c = G.fxColor(item.fx, FRUITS[1])
			local L = 3.6
			local core = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 4, 4) * sz, color = cW, life = L })
			local heart = S.part({ shape = "Ball", size = Vector3.new(2.6, 1.4, 2.6) * sz, color = RICOTTA, life = L })
			local petals, fruits = {}, {}
			for i = 1, 4 do
				petals[i] = S.part({ size = Vector3.new(4.2, 2, 0.35) * sz, color = cG, life = L })
				fruits[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9) * sz, color = FRUITS[i], neon = true, life = L })
			end
			local st = { pos = G.pos(u) + UP * 3, open = 0, spin = 0, spd = 1, lift = 0, R = 1.3, swell = 1 }
			S.loop(function(dt, t)
				if not core.Parent then
					return false
				end
				st.spin = st.spin + st.spd * (dt or 0.03)
				local p = st.pos
				core.CFrame = CFrame.new(p + UP * 0.9 * sz) * CFrame.Angles(0, 0, math.pi / 2)
				heart.Size = Vector3.new(2.6, 1.4, 2.6) * sz * st.swell
				heart.CFrame = CFrame.new(p + UP * 1.8 * sz)
				for i = 1, 4 do
					local a = i * math.pi / 2
					local o = Vector3.new(math.cos(a), 0, math.sin(a))
					local hinge = p + o * 2.1 * sz
					if petals[i].Parent then
						petals[i].CFrame = CFrame.lookAt(hinge, hinge + o) * CFrame.Angles(-st.open, 0, 0) * CFrame.new(0, sz, 0)
					end
					local b = st.spin + a
					if fruits[i].Parent then
						fruits[i].CFrame = CFrame.new(p + UP * (1.9 * sz + st.lift + math.sin(t * 6 + i) * 0.3 * st.lift) + Vector3.new(math.cos(b), 0, math.sin(b)) * st.R * sz)
					end
				end
				return true
			end, L)
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					local P = S.ground(e and G.pos(e) or spot)
					st.P = P
					local from = st.pos
					S.anim(0.6, function(a)
						st.pos = from:Lerp(P, a) + UP * (8 * 4 * a * (1 - a))
					end, function()
						S.fx("thud", { pos = P, r = 3 })
						S.warn(P, 5 * sz, 1.4, c)
						S.say(core, "CHE MERAVIGLIA!", cG, 0.9)
						S.anim(0.4, function(a)
							st.open = 1.45 * S.ease.back(a)
						end)
						S.anim(1.3, function(a)
							st.spd = 1 + 13 * a
							st.lift = 1.5 * a
							st.swell = 1 + 0.35 * a + math.sin(a * 30) * 0.05
						end)
					end)
				end },
				{ 2.2, function()
					local P = st.P
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "BOOM!", c = FRUITS[1], size = 1.5 })
					S.fx("pop", { c = RICOTTA, pos = P + UP * 2, r = 5 * sz })
					S.show("smoke", P + UP * 2, { c = RICOTTA, r = 5 * sz })
					local _, list = S.hit(u, P, 5 * sz, 10 * k, { knock = 18, up = 6, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.6)
					end
					S.fade(core, 0.3)
					S.fade(heart, 0.2)
					for i = 1, 4 do
						S.fade(petals[i], 0.5)
					end
					S.warn(P, 9 * sz, 0.6, c)
					st.lift = 0.3
				end },
				{ 2.4, function()
					S.anim(0.45, function(a)
						st.R = 1.3 + 6.7 * a
						st.lift = 0.3 - 1.8 * a
					end)
				end },
				{ 2.85, function()
					local P = st.P
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.show("ring", P + UP, { c = FRUITS[2], r = 9 * sz, dur = 0.4 })
					S.show("confetti", P + UP * 3, { c = FRUITS[1], c2 = FRUITS[3], n = 14 })
					S.hit(u, P, 9 * sz, 4 * k, { knock = 14, fx = item.fx, bag = rec })
					S.say(P + UP * 4, "W LA CASSATA!", cG, 0.9)
					for i = 1, 4 do
						S.fade(fruits[i], 0.4)
					end
				end },
			})
		end,
	}
end
