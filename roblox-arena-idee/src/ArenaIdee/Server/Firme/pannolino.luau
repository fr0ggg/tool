-- PANNOLINO (stella D, bomba): un pannolino gigante vola girando sopra il nemico (cerchio d'avviso) e
-- gli si allaccia addosso da solo, "CLIC! CLIC!": il nemico cammina goffo a gambe larghe, lento, e il
-- pannolino ondeggia di qua e di la'. Sopra di lui parte il conto alla rovescia: quando prova a sedersi
-- il pannolino scoppia in una nuvola di borotalco che acceca tutti quelli vicini ("PUF!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local TALC = Color3.fromRGB(245, 240, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			rec.life = 7
			rec.expires = G.now() + 7
			dir = dir or S.dir(u)
			local tape = item.colors[2] or Color3.fromRGB(130, 200, 255)
			local s = math.clamp(item.size or 1, 0.8, 1.5)
			-- il pannolino: pannello, due alette, due nastri
			local pieces = {
				{ S.part({ size = Vector3.new(2.6, 1.8, 0.5) * s, color = WHITE, mat = "Fabric", life = 7 }), Vector3.new(0, 0, -0.9) * s },
				{ S.part({ size = Vector3.new(2.6, 1.8, 0.5) * s, color = WHITE, mat = "Fabric", life = 7 }), Vector3.new(0, 0, 0.9) * s },
				{ S.part({ size = Vector3.new(2.4, 0.5, 1.4) * s, color = WHITE, mat = "Fabric", life = 7 }), Vector3.new(0, -0.8, 0) * s },
				{ S.part({ size = Vector3.new(0.3, 0.5, 0.8) * s, color = tape, neon = true, life = 7 }), Vector3.new(-1.35, 0.5, -0.9) * s },
				{ S.part({ size = Vector3.new(0.3, 0.5, 0.8) * s, color = tape, neon = true, life = 7 }), Vector3.new(1.35, 0.5, -0.9) * s },
			}
			local function place(cf)
				for i = 1, #pieces do
					if pieces[i][1].Parent then
						pieces[i][1].CFrame = cf * CFrame.new(pieces[i][2])
					end
				end
			end
			local start = S.ground(spot) + UP * 2
			place(S.face(start, dir))
			local target = nil
			local worn = false

			S.seq({
				-- sceglie il nemico e vola girando sopra di lui (avviso)
				{ 0.25, function()
					if not (S.alive(rec) and u and u.alive) then
						return
					end
					target = S.enemy(u, 60)
					local at = target and G.pos(target) or (start + dir * 12)
					S.warn(S.ground(at), 3, 0.8, tape)
					S.say(start + UP * 2, "CAMBIO!", tape, 0.8)
					S.anim(0.8, function(a)
						local goal = (target and target.alive) and G.pos(target) or at
						local p = start:Lerp(goal, a) + UP * (8 * 4 * a * (1 - a))
						place(S.face(p, dir) * CFrame.Angles(0, a * math.pi * 4, 0))
					end)
				end },
				-- CLIC! CLIC!: allacciato
				{ 1.05, function()
					if not (S.alive(rec) and u.alive and target and target.alive) then
						return
					end
					worn = true
					S.say(target.model, "CLIC! CLIC!", tape, 0.8)
					S.hitOne(u, target, 4 * k, { knock = 0, fx = item.fx, bag = rec })
					S.status(target, "slow", 3, 0.6, u)
					S.show("label", target, { tx = "A GAMBE LARGHE!", c = tape })
					S.show("count", target, { n = 3, tx = "PUF!", c = tape })
					S.loop(function(dt, t)
						if not (worn and target.alive and S.alive(rec)) then
							return false
						end
						local base = target.root and target.root.CFrame or CFrame.new(G.pos(target))
						place(base * CFrame.new(0, -1.2, 0) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.25))
						return true
					end, 4)
				end },
				-- avviso dello scoppio, poi il borotalco
				{ 3.4, function()
					if worn and target and target.alive then
						S.warn(S.ground(G.pos(target)), 7, 0.7, TALC)
						S.say(target.model, "MI SIEDO UN ATTIMO...", WHITE, 0.7)
					end
				end },
				{ 4.1, function()
					local at = (worn and target and target.alive) and G.pos(target) or nil
					worn = false
					for i = 1, #pieces do
						if pieces[i][1].Parent then
							S.fly(pieces[i][1], pieces[i][1].Position, pieces[i][1].Position + Vector3.new(math.random(-6, 6), 0, math.random(-6, 6)), 0.7, 5)
							S.remove(pieces[i][1], 0.8)
						end
					end
					if not (at and S.alive(rec) and u.alive) then
						return
					end
					S.fx("cloud", { pos = at, r = 8, c = TALC, time = 2 })
					S.show("smoke", at, { c = TALC, n = 10, dur = 2 })
					S.show("label", at + UP * 4, { tx = "PUF!", c = WHITE })
					local n, list = S.hit(u, at, 7, 12 * k, { fx = item.fx, knock = 25, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 2, 1, u)
						S.show("glyphs", list[i].u, { tx = "?!", c = WHITE, mode = "spin", n = 3, dur = 1.5 })
					end
				end },
			})
		end,
	}
end
