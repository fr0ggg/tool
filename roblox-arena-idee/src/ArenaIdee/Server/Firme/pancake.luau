-- PANCAKE (stella D): davanti a te compare una padella con una pila di pancake che trema ("COLAZIONE!").
-- Sotto ogni nemico vicino si accende un cerchio; la padella si inclina indietro e poi scatta: i pancake
-- volano come frisbee e si spiaccicano in faccia ("SPLAT!"), restano appiccicati e il nemico gira a
-- vuoto. L'ultimo pancake vola piu' in alto col ciuffo di sciroppo: dove cade si allarga una pozza
-- marrone (cerchio d'avviso) che incolla tutti al terreno ("GLU GLU!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(232, 178, 98)
	local SYRUP = Color3.fromRGB(140, 70, 20)
	local IRON = Color3.fromRGB(45, 45, 50)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local c1 = item.colors[1] or DOUGH
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			local base = S.ground(spot)
			local n = math.clamp(2 + math.floor(item.count or 1), 3, 5)
			local pan = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4.2, 4.2), color = IRON, mat = "Metal", life = 6 })
			local handle = S.part({ size = Vector3.new(0.45, 0.45, 3.2), color = IRON, mat = "Metal", life = 6 })
			local stack, flying = {}, {}
			for i = 1, n do
				stack[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 3.3, 3.3), color = (i == n) and SYRUP or c1, life = 6 })
			end
			local tilt = 0
			local placing = S.anim(2.4, function(a)
				local cf = S.face(base + UP * 2.4, dir) * CFrame.Angles(tilt, 0, 0)
				pan.CFrame = cf * FLAT
				handle.CFrame = cf * CFrame.new(0, 0, 3.6)
				for i = 1, n do
					if not flying[i] and stack[i].Parent then
						stack[i].CFrame = cf * CFrame.new(math.sin(a * 40 + i) * 0.08, 0.3 + i * 0.5, 0) * FLAT
					end
				end
			end)
			S.say(pan, "COLAZIONE!", c1, 1)
			local spots = {}
			local function toss(i, goal, arc, done)
				flying[i] = true
				local p = stack[i]
				local from = p.Position
				S.anim(0.6, function(a)
					if p.Parent then
						p.CFrame = CFrame.new(from:Lerp(goal, a) + UP * (arc * 4 * a * (1 - a))) * CFrame.Angles(0, a * 14, 0) * FLAT
					end
				end, done)
			end
			S.seq({
				-- bersagli bloccati: cerchi sotto i nemici
				{ 0.3, function()
					if not (S.alive(rec) and u and u.alive) then
						return
					end
					local list = S.targets(u.team, base, 32)
					for i = 1, n - 1 do
						local e = list[i] and list[i].u
						local p = e and G.pos(e) or S.ground(base + dir * (8 + i * 3) + Vector3.new(-dir.Z, 0, dir.X) * (i - n / 2) * 4)
						spots[i] = p
						S.warn(S.ground(p), 2.6, 0.9, c1)
					end
				end },
				{ 0.5, function()
					tilt = -0.45
				end },
				-- la padella scatta: i pancake partono come frisbee
				{ 0.8, function()
					tilt = 0.5
					if not S.alive(rec) then
						return
					end
					S.show("label", base + UP * 6, { tx = "HOP!", c = c1 })
					for i = 1, n - 1 do
						local goal = spots[i] or S.ground(base + dir * 10)
						toss(i, goal + UP * 1.5, 7, function()
							local p = stack[i]
							if not (p.Parent and S.alive(rec) and u.alive) then
								return
							end
							S.show("label", goal + UP * 3, { tx = "SPLAT!", c = c1, dur = 0.6 })
							local _, hits = S.hit(u, goal, 2.6, 6 * k, { knock = 6, fx = item.fx, bag = rec })
							local t = hits and hits[1] and hits[1].u
							if t then
								S.status(t, "confuse", 1.2)
								-- resta appiccicato in faccia
								S.anim(1.2, function()
									if p.Parent and t.alive then
										p.CFrame = CFrame.new(G.pos(t) + UP * ((t.height or 5) * 0.45) + G.flatDir(G.pos(t), base) * 0.9) * CFrame.Angles(0, 0, 0)
									end
								end, function()
									S.fade(p, 0.3)
								end)
							else
								S.fade(p, 0.5)
							end
						end)
					end
				end },
				{ 1.2, function()
					tilt = 0
				end },
				-- l'ultimo porta lo sciroppo
				{ 1.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local sum, m = Vector3.new(), 0
					for i = 1, #spots do
						sum = sum + spots[i]
						m = m + 1
					end
					local mid = S.ground(m > 0 and sum / m or base + dir * 10)
					local R = 6 * math.clamp(item.size or 1, 0.8, 1.5)
					S.say(pan, "E ORA LO SCIROPPO!", SYRUP, 1)
					S.warn(mid, R, 0.9, SYRUP)
					toss(n, mid + UP * 0.4, 12, function()
						S.remove(stack[n])
						if not (S.alive(rec) and u.alive) then
							return
						end
						local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = SYRUP, mat = "Glass", transp = 0.15, life = 3 })
						S.anim(0.35, function(a)
							pool.Size = Vector3.new(0.2, R * 2 * a, R * 2 * a)
							pool.CFrame = CFrame.new(mid + UP * 0.1) * FLAT
						end, function()
							S.fade(pool, 2.4)
						end)
						S.show("label", mid + UP * 4, { tx = "GLU GLU!", c = SYRUP })
						local _, hits = S.hit(u, mid, R, 5 * k, { knock = 0, bag = rec })
						for i = 1, #(hits or {}) do
							S.status(hits[i].u, "glue", 1.6)
						end
					end)
				end },
				{ 3.4, function()
					placing:stop()
					S.fade(pan, 0.5)
					S.fade(handle, 0.5)
				end },
			})
		end,
	}
end
