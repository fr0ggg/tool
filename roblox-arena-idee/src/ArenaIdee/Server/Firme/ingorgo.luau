-- INGORGO (stella I, strike): verso il nemico si forma una coda di cinque auto paraurti contro paraurti
-- che suonano spazientite ("BEEP!", "MUOVITI!"), e la corsia si segna per terra. Poi l'ultima auto da' un
-- colpetto: TUM-TUM-TUM, il tamponamento passa da un'auto all'altra come un'onda fino alla prima, che
-- schizza via come una palla da biliardo e travolge il nemico: "TAMPONAMENTO A CATENA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 5
	local PALETTE = {
		Color3.fromRGB(220, 50, 50), Color3.fromRGB(250, 200, 40), Color3.fromRGB(60, 140, 230),
		Color3.fromRGB(80, 190, 90), Color3.fromRGB(240, 240, 240),
	}
	local GLASS = Color3.fromRGB(170, 220, 255)
	local HONKS = { "BEEP!", "MUOVITI!", "PEEE!", "DAI DAI!", "UFFA!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 40))
			local GAP = 4.6
			local cars = {}
			local P, d
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					for i = 1, N do
						-- i = 1 e' la prima auto (la piu' vicina al nemico)
						local col = (i == 1 and item.colors[1]) or (i == 2 and item.colors[2]) or PALETTE[i]
						local car = {
							pos = P - d * (4.5 + (i - 1) * GAP),
							y = 10, roll = 0,
							body = S.part({ size = Vector3.new(2.2, 1.3, 4), color = col, life = 3.2 }),
							top = S.part({ size = Vector3.new(1.9, 1, 2.1), color = GLASS, mat = "Glass", transp = 0.2, life = 3.2 }),
						}
						cars[i] = car
						G.after(0.06 * (N - i), function()
							S.anim(0.3, function(a)
								car.y = 10 * (1 - S.ease.bounce(a))
							end)
						end, "ingorgo arrivo")
					end
					S.loop(function(dt, t)
						if not cars[N].body.Parent then
							return false
						end
						for i = 1, N do
							local car = cars[i]
							if car.body.Parent then
								local cf = S.face(car.pos + UP * (1.1 + car.y), d) * CFrame.Angles(0, car.roll, 0)
								car.body.CFrame = cf
								car.top.CFrame = cf * CFrame.new(0, 1.1, 0.3)
							end
						end
						return t < 3
					end, 3.1)
					local L = 4.5 + 7
					local lane = S.part({ size = Vector3.new(3.4, 0.1, L), color = c, neon = true, transp = 0.55, life = 1.6, shadow = false,
						cf = S.face(P + UP * 0.08 + d * (7 - L / 2), d) })
					S.fade(lane, 1.5)
					S.warn(P, 4, 1.3, c)
					for i = 1, 3 do
						local car = cars[math.random(1, N)]
						G.after(0.35 + i * 0.15, function()
							if car.body.Parent then
								S.say(car.body, HONKS[math.random(1, #HONKS)], Color3.new(1, 1, 1), 0.5)
							end
						end, "ingorgo clacson")
					end
				end },
				-- l'onda del tamponamento: dall'ultima alla prima
				{ 0.95, function()
					if not (S.alive(rec) and P) then
						return
					end
					for i = N, 1, -1 do
						local car = cars[i]
						G.after((N - i) * 0.11, function()
							if not car.body.Parent then
								return
							end
							local p0 = car.pos
							S.anim(0.1, function(a)
								car.pos = p0 + d * 0.6 * math.sin(a * math.pi)
								car.y = 0.4 * math.sin(a * math.pi)
							end)
							if i > 1 then
								S.say(car.body, "TUM!", c, 0.3)
							end
						end, "ingorgo tum")
					end
				end },
				-- la prima auto schizza via
				{ 1.55, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					local car = cars[1]
					local A = car.pos
					local B = P + d * 7
					local seen = {}
					local prev = A + UP * 1.5
					S.show("label", P + UP * 7, { tx = "TAMPONAMENTO A CATENA!", c = c, size = 1.1 })
					S.anim(0.25, function(a)
						car.pos = A:Lerp(B, a)
						car.roll = a * 2.5
						local p = car.pos + UP * 1.5
						if u.alive then
							S.sweep(u, prev, p, 2.4, 14 * k, { knock = 50, up = 12, fx = item.fx, bag = rec }, seen)
						end
						prev = p
					end, function()
						S.shake(B, 0.8)
						S.fx("poof", { c = Color3.fromRGB(200, 200, 200), pos = B, r = 2 })
					end)
				end },
				{ 2.4, function()
					for i = 1, #cars do
						S.fade(cars[i].body, 0.5)
						S.fade(cars[i].top, 0.5)
					end
				end },
			})
		end,
	}
end
