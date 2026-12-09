-- UOVO DI PASQUA (stella D, bomba): l'uovo colorato salta verso il nemico come un fagiolo ballerino
-- ("TOC! TOC! TOC!"). Poi si ferma, il guscio di sopra si apre e salta fuori un coniglietto: "SORPRESA!".
-- Il coniglietto richiude l'uovo ("TAC!") e lo calcia ad arco sul nemico (cerchio d'avviso dove cade):
-- l'uovo scoppia in cioccolato e lascia una pozza marrone su cui si scivola ("SCIVOLA!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHOCO = Color3.fromRGB(105, 60, 30)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local PINK = Color3.fromRGB(255, 170, 200)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			rec.life = 8
			rec.expires = G.now() + 8
			dir = dir or S.dir(u)
			local shell = item.colors[2] or Color3.fromRGB(170, 90, 220)
			local gold = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(255, 200, 60))
			local h = 2.4 * math.clamp(item.size or 1, 0.8, 1.5)
			local egg = S.model(item, { height = h })
			local pos = S.ground(spot)
			S.place(egg, S.face(pos, dir))
			local target = nil
			local bunny = nil
			local cap = nil

			-- salto da fagiolo ballerino verso il nemico
			local function hop()
				if not (S.alive(rec) and egg.Parent and u and u.alive) then
					return
				end
				if not (target and target.alive) then
					target = S.enemy(u, 60)
				end
				local goal = target and S.ground(G.pos(target)) or S.ground(pos + dir * 10)
				local flat = Vector3.new(goal.X - pos.X, 0, goal.Z - pos.Z)
				local step = math.max(0, math.min(flat.Magnitude - 5, 5))
				local nxt = flat.Magnitude > 0.5 and S.ground(pos + flat.Unit * step) or pos
				local from = pos
				pos = nxt
				S.anim(0.42, function(a)
					if egg.Parent then
						local p = from:Lerp(nxt, a) + UP * (3 * 4 * a * (1 - a))
						S.place(egg, S.face(p, dir) * CFrame.Angles(0, 0, math.sin(a * math.pi * 3) * 0.5))
					end
				end, function()
					S.say(pos + UP * (h + 1), "TOC!", shell, 0.4)
					S.fx("poof", { pos = pos, r = 1.5, c = shell })
				end)
			end

			S.seq({
				{ 0.2, hop },
				{ 0.7, hop },
				{ 1.2, hop },
				-- il guscio si apre: SORPRESA!
				{ 1.8, function()
					if not (S.alive(rec) and egg.Parent) then
						return
					end
					cap = S.lid(egg, { size = Vector3.new(h * 0.7, h * 0.3, h * 0.7), pos = Vector3.new(0, h * 0.85, 0), color = shell, hinge = Vector3.new(0, 0, h * 0.35) })
					cap:open(0.35, 120)
					bunny = S.prop("quad", "rabbit", { WHITE, PINK }, 1.3)
					local top = pos + UP * h
					S.anim(0.4, function(a)
						if bunny.Parent then
							S.place(bunny, S.face(top + UP * (1.2 * S.ease.back(a) - 1), dir))
						end
					end)
					S.say(bunny, "SORPRESA!", PINK, 0.9)
					S.show("confetti", top, { c = shell, c2 = gold, n = 14 })
				end },
				-- il coniglietto salta giu' e richiude l'uovo
				{ 2.5, function()
					if not (bunny and bunny.Parent and egg.Parent) then
						return
					end
					local side = Vector3.new(-dir.Z, 0, dir.X)
					S.fly(bunny, S.cf(bunny).Position, S.ground(pos - dir * 1.8 + side * 1.5), 0.35, 2)
					if cap then
						cap:close(0.2)
					end
					S.say(egg, "TAC!", WHITE, 0.4)
				end },
				-- calcio ad arco: avviso dove cadra'
				{ 3.0, function()
					if not (S.alive(rec) and egg.Parent and u and u.alive) then
						return
					end
					local land = (target and target.alive) and S.ground(G.pos(target)) or S.ground(pos + dir * 8)
					local R = 6 * math.clamp(item.size or 1, 0.8, 1.6)
					S.warn(land, R, 0.9, gold)
					if bunny and bunny.Parent then
						S.say(bunny, "HOP... VAI!", PINK, 0.7)
						S.fade(bunny, 0.8)
					end
					S.fly(egg, pos + UP * 0.5, land, 0.9, 10, function()
						S.remove(egg)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.boom(u, land + UP, R, 12 * k, { fx = item.fx, knock = 30, c = CHOCO, bag = rec })
						S.show("props", land + UP * 2, { mode = "ball", c = CHOCO, n = 10, size = 0.5 })
						S.show("label", land + UP * 4, { tx = "CIOCCOLATO!", c = gold })
						-- la pozza scivolosa
						local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), cf = CFrame.new(land + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = CHOCO, life = 4.6 })
						local seen = {}
						S.loop(function(dt, t)
							if not (S.alive(rec) and u.alive and pool.Parent) then
								return false
							end
							if t > 0.6 then
								local list = S.targets(u.team, land, R)
								for i = 1, #list do
									local o = list[i].u
									if not seen[o] or G.now() - seen[o] > 1.2 then
										seen[o] = G.now()
										local a = math.random() * math.pi * 2
										G.knock(o, Vector3.new(math.cos(a), 0, math.sin(a)) * 50 + UP * 6)
										S.status(o, "slow", 1, 0.5, u)
										S.hitOne(u, o, 2 * k, { knock = 0, bag = rec })
										S.show("label", o, { tx = "SCIVOLA!", c = CHOCO })
									end
								end
							end
							if t > 4 then
								S.fade(pool, 0.5)
								return false
							end
							return true
						end, 5)
					end, 2)
				end },
			})
		end,
	}
end
