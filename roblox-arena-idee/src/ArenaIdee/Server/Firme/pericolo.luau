-- PERICOLO (stella F, costruzione): il lampeggiante d'allarme spunta come sempre e stordisce chi gli sta
-- vicino. Ma il grande punto esclamativo rosso che ha in cima prende vita: salta giu' e va verso il
-- nemico a balzi, tre salti come una molla. Prima di ogni salto a terra si accende il cerchio dove
-- atterra ("ATTENZIONE!", "PERICOLO!", "ALLARME!"): ogni botta fa tremare il terreno e l'ultima stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 40)
	local YEL = Color3.fromRGB(255, 210, 40)
	local WORDS = { "ATTENZIONE!", "PERICOLO!", "ALLARME!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			if not (u and u.alive and u.root) then
				return
			end
			-- il lampeggiante normale (con la sua vita e i suoi impulsi)
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local cR = G.fxColor(item.fx, item.colors[1] or RED)
			local cY = item.colors[2] or YEL
			dir = dir or S.dir(u)
			local L = S.ground(spot)
			-- il punto esclamativo: asta + punto, bordati di giallo
			local bar = S.part({ size = Vector3.new(1, 3, 1) * sz, color = cR, neon = true, life = 3.6 })
			local dot = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1) * sz, color = cR, neon = true, life = 3.6 })
			local plate = S.part({ size = Vector3.new(1.6, 4.9, 0.3) * sz, color = cY, life = 3.6 })
			local st = { pos = L + UP * 5 * sz, squash = 1, tilt = 0 }
			local function draw()
				local cf = S.face(st.pos, dir) * CFrame.Angles(st.tilt, 0, 0)
				local bh = 3 * sz * st.squash
				if dot.Parent then
					dot.CFrame = cf * CFrame.new(0, 0.55 * sz, 0)
				end
				if bar.Parent then
					bar.Size = Vector3.new(1 * sz * (2 - st.squash), bh, 1 * sz)
					bar.CFrame = cf * CFrame.new(0, 1.5 * sz + bh / 2, 0)
				end
				if plate.Parent then
					plate.Size = Vector3.new(1.6 * sz, (1.9 * sz) + bh, 0.3 * sz)
					plate.CFrame = cf * CFrame.new(0, ((1.9 * sz) + bh) / 2 - 0.1, 0.4 * sz)
				end
			end
			draw()
			S.say(st.pos + UP * 5, "!!!", cR, 0.6)
			local function squash(done)
				S.anim(0.2, function(a)
					st.squash = 1 - 0.45 * math.sin(a * math.pi)
					draw()
				end, done)
			end
			for n = 1, 3 do
				G.after(0.3 + (n - 1) * 0.7, function()
					if not (S.alive(rec) and u.alive and bar.Parent) then
						return
					end
					local e = S.enemy(u, 45)
					local goal = S.ground(e and G.pos(e) or (L + dir * 15))
					local cur = S.ground(st.pos)
					-- un terzo, la meta', poi dritto sul nemico
					local to = S.ground(cur:Lerp(goal, 1 / (4 - n)))
					local r = (n == 3 and 5 or 3.5) * sz
					S.warn(to, r, 0.6, cR)
					local from = st.pos
					S.say(from + UP * 5 * sz, WORDS[n], cY, 0.6)
					squash(function()
						S.anim(0.4, function(a)
							st.pos = from:Lerp(to, a) + UP * (7 * 4 * a * (1 - a))
							st.tilt = math.sin(a * math.pi * 2) * 0.35
							draw()
						end, function()
							st.pos = to
							st.tilt = 0
							squash()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("thud", { pos = to, r = r })
							S.show("label", to + UP * 6, { tx = WORDS[n], c = cR, size = 0.6 + 0.2 * n })
							S.show("ring", to + UP * 0.5, { c = cY, r = r, n = 1 })
							S.shake(to, 0.4 + 0.3 * n)
							S.hit(u, to, r, (n == 3 and 8 or 4) * k, { knock = 20 + 10 * n, stun = (n == 3) and 1 or nil, fx = item.fx, bag = rec })
						end)
					end)
				end, "pericolo")
			end
			-- se ne va con un ultimo salto verso l'alto
			G.after(2.9, function()
				if bar.Parent then
					local from = st.pos
					S.anim(0.5, function(a)
						st.pos = from + UP * 12 * a
						draw()
					end)
					S.fade(bar, 0.5)
					S.fade(dot, 0.5)
					S.fade(plate, 0.5)
				end
			end, "pericolo")
		end,
	}
end
