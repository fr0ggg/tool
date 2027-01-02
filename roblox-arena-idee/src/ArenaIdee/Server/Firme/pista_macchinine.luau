-- PISTA DELLE MACCHININE (stella M, strike): la fila di macchinine che travolge tutti arriva come sempre. In
-- piu' attorno al nemico si monta da sola un GIRO DELLA MORTE di plastica arancione, alto e in piedi, con
-- la rampa d'ingresso che si accende per terra (l'avviso). Tre macchinine ci entrano una dopo l'altra,
-- "VROOOM!": passando sotto lo investono e fanno il giro completo. La terza in cima si stacca dalla pista,
-- "OPS!", e gli ricade addosso: "CRASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TRACK = Color3.fromRGB(255, 140, 30)
	local CARS = { Color3.fromRGB(230, 40, 40), Color3.fromRGB(40, 120, 240), Color3.fromRGB(250, 210, 40) }
	local N = 10

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cT = item.colors[1] or TRACK
			local c = G.fxColor(item.fx, item.colors[2] or CARS[2])
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local R = 4.5
				local C = P + UP * R
				local L = 3.2
				local function at(th)
					return C + (-UP * math.cos(th) + d * math.sin(th)) * R
				end
				local function tan(th)
					return UP * math.sin(th) + d * math.cos(th)
				end
				for i = 1, N do
					local th = (i - 0.5) * 2 * math.pi / N
					local p = at(th)
					local s = S.part({ size = Vector3.new(2.4, 0.25, 2 * math.pi * R / N * 1.08), color = cT, life = L })
					s.CFrame = CFrame.lookAt(p, p + tan(th), (C - p).Unit)
					S.fx("build", { c = cT, pos = p, r = 0.6 })
				end
				local ramp = S.part({ size = Vector3.new(2.4, 0.15, 10), color = c, neon = true, transp = 0.4, life = L })
				ramp.CFrame = S.face(P - d * 5 + UP * 0.1, d)
				S.warn(P, 3.5, 1.6, c)
				S.say(P + UP * (2 * R + 2), "GIRO DELLA MORTE!", cT, 0.8)
				local function race(i)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local car = S.part({ size = Vector3.new(1.3, 0.8, 2.2), color = CARS[i], life = L })
					local A = P - d * 10 + UP * 0.5
					S.say(car, "VROOOM!", CARS[i], 0.5)
					S.anim(0.35, function(a)
						car.CFrame = S.face(A:Lerp(P + UP * 0.5, a), d)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P, 3.5, 2.5 * k, { knock = 5, up = 6, fx = item.fx, bag = rec })
						local stop = (i == 3) and 0.5 or 1
						S.anim(0.5 * stop, function(a)
							local th = a * 2 * math.pi * stop
							local p = at(th) + (C - at(th)).Unit * 0.5
							car.CFrame = CFrame.lookAt(p, p + tan(th), (C - p).Unit)
						end, function()
							if i < 3 then
								S.fly(car, car.Position, S.ground(P + d * 8) + UP * 0.5, 0.35, 1, function()
									S.fade(car, 0.3)
								end)
								return
							end
							-- la terza si stacca in cima e ricade sul nemico
							S.say(car, "OPS!", CARS[3], 0.5)
							S.warn(P, 4, 0.55, c)
							S.fly(car, car.Position, P + UP * 0.6, 0.5, 2, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", P + UP * 6, { tx = "CRASH!", c = CARS[3], size = 1.4 })
								S.show("props", P + UP, { c = cT, n = 8, mode = "cube" })
								S.shake(P, 0.6)
								S.hit(u, P, 4, 7 * k, { knock = 22, up = 12, stun = 0.6, fx = item.fx, bag = rec })
								S.fade(car, 0.4)
							end, 2)
						end)
					end)
				end
				S.seq({
					{ 0.5, function() race(1) end },
					{ 0.85, function() race(2) end },
					{ 1.2, function() race(3) end },
				})
			end, "pista giro")
		end,
	}
end
