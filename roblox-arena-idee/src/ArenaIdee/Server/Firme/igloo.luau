-- IGLOO (stella D): l'igloo si costruisce attorno a te BLOCCO PER BLOCCO, in cerchio, con un "TOC!" a
-- ogni mattone di ghiaccio (i blocchi di sotto sono un vero muro: ti chiudono dentro). Dal buco in cima
-- parte una raffica di palle di neve ad arco sul nemico, ognuna col suo cerchio azzurro. Poi "CRACK!":
-- l'igloo crolla e i blocchi di sotto partono come slittini verso l'esterno, in tutte le direzioni
-- (le corsie si accendono prima), travolgendo chi c'e' intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local ICE = Color3.fromRGB(170, 215, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, ICE)
			rec.life = 6
			rec.expires = G.now() + 6
			local center = S.ground(G.pos(u))
			local R = 5 * math.clamp(item.size or 1, 0.9, 1.4)
			local n = 8
			local low, high = {}, {}
			-- 1) blocco per blocco: due anelli e una cupola con il buco in cima
			for i = 1, n * 2 + 4 do
				G.after((i - 1) * 0.045, function()
					if not S.alive(rec) then
						return
					end
					local ring = (i <= n) and 1 or ((i <= n * 2) and 2 or 3)
					local j = (ring == 3) and (i - n * 2) or ((i - 1) % n + 1)
					local m = (ring == 3) and 4 or n
					local ang = (j / m) * math.pi * 2 + ((ring == 2) and math.pi / n or 0)
					local rr = (ring == 3) and R * 0.55 or R * ((ring == 2) and 0.9 or 1)
					local off = Vector3.new(math.cos(ang), 0, math.sin(ang))
					local y = (ring == 1) and 1.1 or ((ring == 2) and 3.2 or 4.9)
					local cf = CFrame.lookAt(center + off * rr + UP * y, center + UP * (y + ((ring == 3) and -3 or 0)))
					local b = S.part({ size = Vector3.new(3.6, 2.1, 1.4), cf = cf - UP * 2, color = (i % 2 == 0) and SNOW or ICE, mat = "Ice", solid = ring == 1, life = 7 })
					S.anim(0.18, function(a)
						if b.Parent then
							b.CFrame = cf - UP * 2 * (1 - S.ease.back(a))
						end
					end)
					if ring == 1 then
						low[#low + 1] = { part = b, off = off }
					else
						high[#high + 1] = b
					end
					if i % 4 == 0 then
						S.say(cf.Position + UP, "TOC!", ICE, 0.4)
					end
				end, "igloo")
			end
			-- 2) raffica di palle di neve dal buco in cima
			local top = center + UP * 6.5
			for s = 1, 4 do
				G.after(1.2 + (s - 1) * 0.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local foe = G.nearestEnemy(u.team, center, 45)
					if not foe then
						return
					end
					local p = S.ground(G.pos(foe))
					S.warn(p, 2.6, 0.7, c)
					if s == 1 then
						S.say(top, "PALLE DI NEVE!", SNOW, 1)
					end
					local ball = S.part({ size = Vector3.new(1.2, 1.2, 1.2), shape = "Ball", color = SNOW, life = 2 })
					S.fly(ball, top, p + UP * 0.6, 0.7, 7, function()
						S.remove(ball)
						if not S.alive(rec) then
							return
						end
						S.fx("poof", { pos = p + UP * 0.5, r = 2.5, c = SNOW })
						S.hit(u, p, 2.6, 4 * k, { knock = 10, slow = 1, fx = item.fx, bag = rec })
					end)
				end, "igloo")
			end
			-- 3) crolla: i blocchi di sotto partono come slittini
			S.seq({
				{ 3.3, function()
					if not S.alive(rec) then
						return
					end
					S.say(center + UP * 7, "CRACK!", ICE, 0.8)
					S.shake(center, 1)
					for i = 1, #high do
						if high[i].Parent then
							local b = high[i]
							local from = b.Position
							S.fly(b, from, S.ground(from) + UP * 0.5, 0.4, 0.5, function()
								S.fade(b, 0.4)
							end)
						end
					end
					for i = 1, #low do
						local o = low[i].off
						S.warn(center + o * (R + 5), 2.4, 0.65, c)
						S.warn(center + o * (R + 11), 2.4, 0.65, c)
					end
				end },
				{ 3.95, function()
					if not S.alive(rec) then
						return
					end
					local seen = {}
					for i = 1, #low do
						local b, o = low[i].part, low[i].off
						if b.Parent then
							b.CanCollide = false
							local from = b.Position
							local prev = from
							S.anim(0.8, function(a)
								if not b.Parent then
									return
								end
								local p = from + o * 14 * S.ease.out(a)
								b.CFrame = CFrame.lookAt(p, p + o) * CFrame.Angles(0, 0, a * 0.6)
								S.sweep(u, prev, p, 2, 6 * k, { knock = 35, fx = item.fx, bag = rec }, seen)
								prev = p
							end, function()
								S.fade(b, 0.5)
							end)
						end
					end
				end },
			})
		end,
	}
end
