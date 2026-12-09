-- BAMBINO (stella E): "GIOCHIAMO!" Il bambino lancia la sua scatola dei giocattoli vicino al nemico: la
-- scatola si rovescia, i mattoncini colorati si spargono a terra in cerchio (l'avviso) e un trenino ci
-- corre attorno fischiando. Dopo un secondo la scatola SCOPPIA: pupazzi a molla schizzano fuori in tutte
-- le direzioni e spingono via chi c'e' dentro. I mattoncini restano a terra un po': chi ci cammina sopra
-- fa "AHI!" e rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOX = Color3.fromRGB(240, 200, 70)
	local RED = Color3.fromRGB(230, 60, 60)
	local BLUE = Color3.fromRGB(70, 140, 240)
	local GREEN = Color3.fromRGB(80, 200, 90)
	local TOYS = { RED, BLUE, GREEN, BOX }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			local k = S.mul(item)
			local c1 = item.colors[1] or BLUE
			local cw = G.fxColor(item.fx, c1)
			dir = dir or S.dir(u)
			local R = 6 * math.clamp(item.size or 1, 0.8, 1.5)
			S.say(u.model, "GIOCHIAMO!", c1, 0.8)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local P = e and S.ground(G.pos(e)) or S.ground(spot)
				local box = S.prop("box", "cardboard", { BOX, RED }, 2.2)
				S.remove(box, 3)
				S.fly(box, G.pos(u) + UP * 4, P + UP * 1.1, 0.5, 6, function()
					if not (S.alive(rec) and u.alive and box.Parent) then
						return
					end
					-- si rovescia: avviso (cerchio + mattoncini) fermo per 1 s
					S.warn(P, R, 1, cw)
					S.say(P + UP * 3, "OPS!", BOX, 0.6)
					local base = S.cf(box)
					S.anim(0.3, function(a)
						if box.Parent then
							S.place(box, base * CFrame.Angles(0, 0, a * math.pi / 2))
						end
					end)
					local bricks = {}
					for i = 1, 8 do
						local ang = i * math.pi / 4 + math.random() * 0.4
						local to = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (1.5 + math.random() * (R - 2)))
						local b = S.part({ size = Vector3.new(0.9, 0.5, 0.6), color = TOYS[(i % 4) + 1], life = 4 })
						bricks[i] = b
						S.fly(b, P + UP * 1.5, to + UP * 0.25, 0.35, 2, nil, 1)
					end
					-- il trenino che corre in tondo
					local cars = {}
					for i = 1, 3 do
						cars[i] = S.part({ size = Vector3.new(1.2, 0.9, 0.8), color = (i == 1) and RED or TOYS[i + 1], life = 1.3 })
					end
					S.say(P + UP * 2.5, "CIUF CIUF!", RED, 0.8)
					S.anim(1, function(a)
						for i = 1, 3 do
							local ang = a * math.pi * 3 - i * 0.35
							local p = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (R - 0.8) + UP * 0.45
							local tg = Vector3.new(-math.sin(ang), 0, math.cos(ang))
							if cars[i].Parent then
								cars[i].CFrame = CFrame.lookAt(p, p + tg)
							end
						end
					end)
					G.after(1, function()
						S.remove(box)
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- BOOM: i pupazzi a molla
						S.fx("poof", { pos = P + UP, r = 3, c = BOX })
						S.show("label", P + UP * 4, { tx = "BOING!", c = BOX })
						S.show("confetti", P + UP * 2, { c = RED, c2 = BLUE, n = 18 })
						for i = 1, 4 do
							local ang = i * math.pi / 2
							local out = Vector3.new(math.cos(ang), 0, math.sin(ang))
							local spring = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.3, 0.3), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = 1 })
							local head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = TOYS[i], life = 1 })
							S.anim(0.6, function(a)
								local L = R * 0.8 * S.ease.elastic(a)
								local tip = P + UP * (1 + 2 * a) + out * L
								local mid = (P + UP + tip) / 2
								if spring.Parent then
									spring.Size = Vector3.new(math.max(0.3, (tip - P - UP).Magnitude), 0.3, 0.3)
									spring.CFrame = CFrame.lookAt(mid, tip) * CFrame.Angles(0, math.pi / 2, 0)
								end
								if head.Parent then
									head.CFrame = CFrame.new(tip)
								end
							end)
						end
						local _, list = S.hit(u, P, R, 10 * k, { knock = 45, up = 30, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.say(list[i].u.model, "UAAH!", cw, 0.7)
						end
						-- i mattoncini restano: chi ci passa sopra fa AHI e rallenta
						local stepped = {}
						S.loop(function(dt, t)
							if not (S.alive(rec) and u.alive) or t > 2.4 then
								return false
							end
							local near = S.targets(u.team, P, R)
							for i = 1, #near do
								local v = near[i].u
								if not stepped[v] and t > 0.3 then
									stepped[v] = true
									S.status(v, "slow", 1.5, 0.5, u)
									S.say(v.model, "AHI! MATTONCINO!", RED, 0.8)
								end
							end
							return true
						end, 3)
					end, "firma")
				end)
			end, "firma")
		end,
	}
end
