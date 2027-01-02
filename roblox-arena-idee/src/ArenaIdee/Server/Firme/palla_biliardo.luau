-- PALLA DA BILIARDO (stella G, throw): dietro di te compare una stecca gigante e per terra si accende
-- la riga di mira fino al nemico ("MIRA..."). "TOC!": la stecca colpisce e la palla corre lungo la riga.
-- In fondo fa "SPONDA!" su un bordo invisibile e torna indietro dritta sul nemico (nuova riga d'avviso).
-- Finale: sotto di lui si apre una buca nera, la palla ci gira attorno e ci cade dentro: "BUCA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(40, 150, 80)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local CHALK = Color3.fromRGB(70, 140, 230)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, CLOTH)
			local RANGE, SPEED, BR = 38, 75, 1.4 * (item.size or 1)
			local ball = S.part({ shape = "Ball", size = Vector3.new(BR * 2, BR * 2, BR * 2), color = item.colors[2] or Color3.new(1, 1, 1), mat = "Glass", life = 5 })
			local band = S.part({ shape = "Cylinder", size = Vector3.new(BR * 2.05, BR * 0.8, BR * 0.8), color = item.colors[1] or Color3.new(0, 0, 0), life = 5 })
			local cue = S.part({ shape = "Cylinder", size = Vector3.new(14, 0.5, 0.5), color = WOOD, mat = "Wood", life = 2 })
			local tip = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.55, 0.55), color = CHALK, life = 2 })
			local st = { roll = 0 }
			local function putBall(p, d)
				if ball.Parent then
					ball.CFrame = CFrame.new(p)
					band.CFrame = S.face(p, d) * CFrame.Angles(st.roll, 0, 0) * CFrame.Angles(0, math.rad(90), 0)
				end
			end
			local function putCue(B, d, back)
				if cue.Parent then
					local tp = B - d * (BR + 0.3 + back)
					local cf = CFrame.lookAt(tp, tp + d) * CFrame.Angles(0, math.rad(90), 0)
					tip.CFrame = cf
					cue.CFrame = cf * CFrame.new(7.2, 0, 0) * CFrame.Angles(0, 0, math.rad(8))
				end
			end
			local function strip(a, d, len, t)
				S.part({ size = Vector3.new(1.2, 0.1, len), color = c, neon = true, transp = 0.45, life = t,
					cf = S.face(S.ground(a) + d * (len / 2) + UP * 0.1, d) })
			end
			-- rotola da a verso d per len; fine(pos) quando arriva
			local function roll(a, d, len, dmg, fine)
				local pos, gone, seen = a, 0, {}
				S.loop(function(dt)
					if not (S.alive(rec) and ball.Parent) then
						return false
					end
					local step = math.min(SPEED * dt, len - gone)
					local nxt = pos + d * step
					gone = gone + step
					st.roll = st.roll - step / BR
					S.sweep(u, pos, nxt, BR + 0.6, dmg, { knock = 35, fx = item.fx, bag = rec }, seen)
					pos = nxt
					putBall(pos, d)
					if gone >= len then
						fine(pos)
						return false
					end
					return true
				end, 2)
			end
			local A, d, E
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 50)
					E = e
					local T = e and G.pos(e) or (G.pos(u) + dir * 20)
					d = G.flatDir(G.pos(u), T)
					A = S.ground(G.pos(u) + d * 3) + UP * BR
					putBall(A, d)
					putCue(A, d, 0)
					strip(A, d, RANGE, 0.75)
					S.say(u.model, "MIRA...", CHALK, 0.7)
					S.anim(0.6, function(a)
						putCue(A, d, 3 * S.ease.out(a))
					end)
				end },
				{ 0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.08, function(a)
						putCue(A, d, 3 * (1 - a))
					end, function()
						S.fade(cue, 0.4)
						S.fade(tip, 0.4)
					end)
					S.show("label", A + UP * 4, { tx = "TOC!", c = Color3.new(1, 1, 1), size = 1 })
					roll(A, d, RANGE, 7 * k, function(B)
						-- sponda: torna dritta sul nemico
						S.show("ring", B, { c = c, r = 3 })
						S.say(B + UP * 3, "SPONDA!", c, 0.7)
						local T = (E and E.alive) and S.ground(G.pos(E)) + UP * BR or A
						local d2 = G.flatDir(B, T)
						local len = (Vector3.new(T.X - B.X, 0, T.Z - B.Z)).Magnitude
						strip(B, d2, len, 0.6)
						S.warn(S.ground(T), 3, 0.6, c)
						G.after(0.6, function()
							if not S.alive(rec) then
								return
							end
							roll(B, d2, len, 6 * k, function(H)
								-- la buca
								local Hg = S.ground(H)
								S.warn(Hg, 3.2, 0.6, Color3.new(0, 0, 0))
								local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.1, 0.1), color = Color3.new(0, 0, 0), life = 1.8,
									cf = CFrame.new(Hg + UP * 0.08) * CFrame.Angles(0, 0, math.rad(90)) })
								S.anim(0.6, function(a)
									if hole.Parent then
										hole.Size = Vector3.new(0.12, 6.4 * a, 6.4 * a)
									end
									putBall(Hg + UP * BR + Vector3.new(math.cos(a * 12) * 2 * (1 - a), 0, math.sin(a * 12) * 2 * (1 - a)), d2)
								end, function()
									if not S.alive(rec) then
										return
									end
									S.show("label", Hg + UP * 5, { tx = "BUCA!", c = c, size = 1.3 })
									S.hit(u, Hg, 3.2, 5 * k, { knock = 0, up = 30, stun = 0.8, fx = item.fx, bag = rec })
									S.anim(0.3, function(a)
										putBall(Hg + UP * (BR - BR * 2.5 * a), d2)
									end, function()
										S.remove(ball)
										S.remove(band)
										S.fade(hole, 0.6)
									end)
								end)
							end)
						end, "biliardo")
					end)
				end },
			})
		end,
	}
end
