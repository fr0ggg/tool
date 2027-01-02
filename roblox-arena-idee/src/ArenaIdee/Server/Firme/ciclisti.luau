-- GRUPPO DI CICLISTI (stella Q, summon): dalla ciclabile sbucano i ciclisti come sempre. In piu' attorno al
-- nemico si accende una pista rotonda: un gruppetto di quattro ciclisti coi caschetti colorati ci gira
-- intorno in fila indiana, "A RUOTA! A RUOTA!", sempre piu' veloce, e il vento del gruppo lo fa girare come
-- una trottola, lento e confuso. Poi suona la campanella dell'ultimo giro, "DRIN DRIN!", e il gruppo si apre
-- a ventaglio in volata: la folata lo spinge via e compare lo striscione: "TRAGUARDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIRE = Color3.fromRGB(30, 30, 35)
	local HELM = { Color3.fromRGB(240, 70, 70), Color3.fromRGB(70, 200, 90), Color3.fromRGB(250, 250, 250), Color3.fromRGB(250, 140, 40) }

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local item = rec.item
				local k = S.mul(item)
				local cY = item.colors[1] or Color3.fromRGB(250, 210, 40)
				local cB = item.colors[2] or Color3.fromRGB(50, 90, 220)
				local c = G.fxColor(item.fx, cY)
				local e = S.enemy(u, 60)
				if not e then
					return
				end
				local P = S.ground(G.pos(e))
				local L = 3.2
				local R = 6.5
				local riders = {}
				for i = 1, 4 do
					riders[i] = {
						w1 = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.8, 1.8), color = TIRE, life = L }),
						w2 = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.8, 1.8), color = TIRE, life = L }),
						frame = S.part({ size = Vector3.new(0.25, 0.25, 2.2), color = cB, mat = "Metal", life = L }),
						body = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = (i % 2 == 0) and cB or cY, life = L }),
						helm = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = HELM[i], life = L }),
					}
				end
				local st = { th = 0, r = R, spread = 0, roll = 0 }
				S.loop(function(dt)
					if not riders[1].body.Parent then
						return false
					end
					for i = 1, 4 do
						local rd = riders[i]
						local a = st.th - (i - 1) * (0.55 - 0.3 * st.spread) + st.spread * (i - 2.5) * 1.4
						local o = Vector3.new(math.cos(a), 0, math.sin(a))
						local tg = Vector3.new(-o.Z, 0, o.X)
						local dirv = tg:Lerp(o, st.spread)
						if dirv.Magnitude < 0.05 then
							dirv = o
						end
						local p = P + o * st.r + UP * 0.9
						local cf = CFrame.lookAt(p, p + dirv) * CFrame.Angles(0, 0, -0.25 * (1 - st.spread))
						rd.w1.CFrame = cf * CFrame.new(0, 0, -1.1) * CFrame.Angles(st.roll, 0, 0)
						rd.w2.CFrame = cf * CFrame.new(0, 0, 1.1) * CFrame.Angles(st.roll, 0, 0)
						rd.frame.CFrame = cf * CFrame.new(0, 0.6, 0)
						rd.body.CFrame = cf * CFrame.new(0, 1.7, -0.3)
						rd.helm.CFrame = cf * CFrame.new(0, 2.5, -0.7)
					end
					return S.alive(rec)
				end, L)
				S.warn(P, R + 1, 1.4, c)
				S.say(P + UP * 6, "A RUOTA! A RUOTA!", cY, 0.8)
				S.anim(1.9, function(a, dt)
					st.th = st.th + (2 + 6 * a) * (dt or 0.03)
					st.roll = st.roll + 14 * (dt or 0.03)
				end)
				local function gust(t0)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("smoke", P + UP * 2, { c = Color3.fromRGB(230, 240, 255), n = 4 })
						local n, list = S.hit(u, P, R - 0.5, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "confuse", 1.2, 1, u)
						end
					end, "ciclisti vento")
				end
				gust(0.8)
				gust(1.4)
				S.seq({
					{ 1.55, function()
						S.say(riders[4].helm, "DRIN DRIN!", cY, 0.5)
						S.warn(P, R + 1, 0.7, c)
					end },
					{ 1.9, function()
						S.anim(0.6, function(a)
							st.spread = S.ease.out(a)
							st.r = R + 12 * a * a
						end)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "TRAGUARDO!", c = cY, size = 1.3 })
						S.show("confetti", P + UP * 5, { c = cY, c2 = cB, n = 16 })
						S.hit(u, P, R + 1, 8 * k, { knock = 26, up = 4, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						for i = 1, 4 do
							for _, p in pairs(riders[i]) do
								S.fade(p, 0.3)
							end
						end
					end },
				})
			end, "ciclisti")
		end,
	}
end
