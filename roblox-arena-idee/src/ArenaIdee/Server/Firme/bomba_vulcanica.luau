-- BOMBA VULCANICA (stella M, bomba): attorno al nemico spuntano tre vulcanetti e giocano a PALLAVOLO con una
-- bomba di lava fumante: "PASSA!", "ALZA!", la bomba vola da un cratere all'altro sopra la sua testa. Il terzo
-- vulcano grida "BOMBA!" e la schiaccia giu' su di lui (il cerchio avvisa dove cade): "BADABUM!". Per finire i
-- tre vulcanetti esultano sputandogli addosso un lapillo a testa, poi sprofondano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(60, 45, 40)
	local CONE = Color3.fromRGB(95, 70, 55)
	local LAVA = Color3.fromRGB(255, 110, 30)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cL = G.fxColor(item.fx, item.colors[1] or LAVA)
			local cR = item.colors[2] or ROCK
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.9
				local vols = {}
				for i = 1, 3 do
					local a = i * 2 * math.pi / 3 + 0.5
					local V = S.ground(E + Vector3.new(math.cos(a), 0, math.sin(a)) * 6.5)
					vols[i] = {
						V = V,
						base = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 4, 4), color = CONE, mat = "Slate", life = L }),
						top = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 2.4, 2.4), color = CONE, mat = "Slate", life = L }),
						mouth = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.8, 1.8), color = cL, neon = true, life = L }),
					}
				end
				local st = { rise = 0, sink = 0, puff = { 0, 0, 0 } }
				S.loop(function(dt, t)
					if not vols[1].base.Parent then
						return false
					end
					for i = 1, 3 do
						local v = vols[i]
						local y = -3.2 * (1 - st.rise) - 3.2 * st.sink
						local sq = 1 + 0.25 * st.puff[i]
						v.base.CFrame = CFrame.new(v.V + UP * (0.8 + y)) * VERT
						v.top.CFrame = CFrame.new(v.V + UP * (2.2 + y)) * VERT
						v.top.Size = Vector3.new(1.4 * sq, 2.4 / sq, 2.4 / sq)
						v.mouth.CFrame = CFrame.new(v.V + UP * (2.95 + y + 0.4 * (sq - 1))) * VERT
						st.puff[i] = math.max(0, st.puff[i] - dt * 4)
					end
					return true
				end, L)
				S.anim(0.4, function(a)
					st.rise = S.ease.back(a)
				end)
				S.show("label", E + UP * 9, { tx = "PARTITA!", c = cL, size = 1 })
				local bomb = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cR, mat = "Basalt", life = 3 })
				local core = S.part({ shape = "Ball", size = Vector3.new(1.95, 1.2, 1.2), color = cL, neon = true, transp = 0.3, life = 3 })
				local function placeBomb(p, t)
					bomb.CFrame = CFrame.new(p) * CFrame.Angles(t * 7, t * 5, 0)
					core.CFrame = bomb.CFrame
				end
				local function crater(i)
					return vols[i].V + UP * 3.4
				end
				placeBomb(crater(1), 0)
				local function toss(i, to, time, arc, text, done)
					st.puff[i] = 1
					S.say(vols[i].top, text, cL, 0.6)
					S.fx("pop", { c = cL, pos = crater(i), r = 1.5 })
					local from = crater(i)
					S.anim(time, function(a)
						placeBomb(from:Lerp(to, a) + UP * (arc * 4 * a * (1 - a)), a)
					end, done)
				end
				S.seq({
					{ 0.45, function()
						toss(1, crater(2), 0.5, 7, "PASSA!")
					end },
					{ 0.95, function()
						toss(2, crater(3), 0.5, 9, "ALZA!")
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local T = S.ground(e and e.alive and G.pos(e) or E)
						S.warn(T, 5, 0.8, cL)
						toss(3, T + UP * 0.9, 0.8, 13, "BOMBA!", function()
							S.fade(bomb, 0.2)
							S.fade(core, 0.2)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", T + UP * 7, { tx = "BADABUM!", c = cL, size = 1.4 })
							S.fx("boom", { c = cL, pos = T, r = 5 })
							S.shake(T, 0.7)
							S.hit(u, T, 5, 10 * k, { knock = 26, up = 6, burn = 1.5, fx = item.fx, bag = rec })
						end)
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local T = S.ground(e and e.alive and G.pos(e) or E)
						S.warn(T, 3.5, 0.6, cL)
						for i = 1, 3 do
							st.puff[i] = 1
							local lap = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cL, neon = true, life = 1 })
							S.fly(lap, crater(i), T + UP * 0.5 + Vector3.new(i - 2, 0, 0), 0.6, 6, function()
								S.fade(lap, 0.15)
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.fx("pop", { c = cL, pos = T + UP, r = 2 })
								S.hit(u, T, 3.5, 3 * k, { knock = 6, burn = 1, fx = item.fx, bag = rec })
							end)
						end
						S.say(vols[2].top, "EVVIVA!", cL, 0.7)
					end },
					{ 3.3, function()
						S.anim(0.5, function(a)
							st.sink = a
						end)
					end },
				})
			end, "bomba_vulcanica")
		end,
	}
end
