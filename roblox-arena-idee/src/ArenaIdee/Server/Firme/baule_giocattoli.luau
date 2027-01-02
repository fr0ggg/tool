-- BAULE DEI GIOCATTOLI (stella M, summon): i giocattoli saltano fuori a combattere come sempre. In piu'
-- accanto a te resta il baule: il coperchio si apre e una vocina chiede "COSA ESCE?". Ogni volta esce un
-- giocattolo diverso, a sorpresa: il MARTELLO DI GOMMA che fa "BONK!" in testa al nemico, la TROTTOLA
-- che gli gira attorno a tutta velocita', oppure il RAZZETTO che sale, fa la curva e gli piomba addosso.
-- Alla fine il baule si richiude: "A POSTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 110, 60)
	local NAMES = { "MARTELLO DI GOMMA!", "TROTTOLA!", "RAZZETTO!" }

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.fromRGB(230, 50, 50)
			local c2 = item.colors[2] or Color3.fromRGB(250, 210, 40)
			local c3 = item.colors[3] or Color3.fromRGB(60, 120, 240)
			local c = G.fxColor(item.fx, c1)
			local L = 4.2
			local look = u.root.CFrame.LookVector
			local dir = G.flatDir(Vector3.new(), Vector3.new(look.X, 0, look.Z))
			if dir.Magnitude < 0.1 then
				dir = Vector3.new(0, 0, -1)
			end
			local B = S.ground(G.pos(u) + Vector3.new(-dir.Z, 0, dir.X) * 4)
			local box = S.part({ size = Vector3.new(3.2, 2, 2.2), color = c1, mat = "Wood", life = L, cf = S.face(B + UP, dir) })
			local lid = S.part({ size = Vector3.new(3.4, 0.4, 2.4), color = WOOD, mat = "Wood", life = L })
			local st = { lid = 0 }
			S.loop(function()
				if not lid.Parent then
					return false
				end
				lid.CFrame = box.CFrame * CFrame.new(0, 1.2, 1.2) * CFrame.Angles(st.lid * 1.9, 0, 0) * CFrame.new(0, 0, -1.2)
				return true
			end, L)
			S.fx("spawn", { c = c2, pos = B, r = 2.5 })
			S.seq({
				{ 0.3, function()
					S.anim(0.3, function(a)
						st.lid = S.ease.back(a)
					end)
					S.say(box, "COSA ESCE?", c2, 0.7)
					S.show("glyphs", B + UP * 4, { tx = "???", c = c3, n = 4, mode = "spin" })
				end },
				{ 0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					if not e then
						return
					end
					local P = S.ground(G.pos(e))
					local pick = math.random(1, 3)
					local top = B + UP * 3
					S.show("label", top + UP * 3, { tx = NAMES[pick], c = (pick == 1) and c1 or ((pick == 2) and c2 or c3), size = 1 })
					S.show("confetti", top, { c = c2, c2 = c3, n = 8 })
					local opts = { knock = 14, fx = item.fx, bag = rec }
					if pick == 1 then
						-- martello di gomma: sale sopra il nemico e cala con un BONK
						local head = S.part({ shape = "Cylinder", size = Vector3.new(3, 2, 2), color = c1, mat = "SmoothPlastic", life = 2.4 })
						local stick = S.part({ size = Vector3.new(0.5, 4, 0.5), color = c2, life = 2.4 })
						local pivot = P + UP * 9
						local function put(ang, at)
							local cf = CFrame.new(at) * CFrame.Angles(ang, 0, 0)
							stick.CFrame = cf * CFrame.new(0, -2, 0)
							head.CFrame = cf * CFrame.new(0, -4.5, 0)
						end
						S.warn(P, 3.5, 0.9, c)
						S.anim(0.5, function(a)
							put(-1.2, top:Lerp(pivot, a))
						end)
						G.after(0.6, function()
							S.anim(0.3, function(a)
								put(-1.2 + a * a * 1.2, pivot - UP * a * 2.5)
							end, function()
								if not u.alive then
									return
								end
								S.show("label", P + UP * 6, { tx = "BONK!", c = c1, size = 1.4 })
								S.show("glyphs", P + UP * 4, { tx = "*", c = c2, n = 5, mode = "spin" })
								opts.stun = 1
								S.hit(u, P, 3.5, 10 * k, opts)
								S.fade(head, 0.5)
								S.fade(stick, 0.5)
							end)
						end, "baule martello")
					elseif pick == 2 then
						-- trottola: corre al nemico e gli gira attorno
						local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 3, 3), color = c2, life = 2.6 })
						local tip = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c3, life = 2.6 })
						local seen = {}
						local spin = 0
						S.warn(P, 3, 1.4, c)
						S.say(disc, "TRRRRR!", c2, 0.8)
						S.anim(1.8, function(a, dt)
							spin = spin + 25 * (dt or 0.03)
							local orbit = math.max(0, (a - 0.3) / 0.7)
							local r = (orbit > 0) and (2.5 - orbit * 1.5) or 0
							local base = (a < 0.3) and B:Lerp(P, a / 0.3) or P
							local p = base + Vector3.new(math.cos(spin * 0.4), 0, math.sin(spin * 0.4)) * r + UP * 1.2
							disc.CFrame = CFrame.new(p) * CFrame.Angles(0, spin, math.pi / 2)
							tip.CFrame = CFrame.new(p - UP * 0.6)
							if a > 0.68 and not seen.again then
								seen = { again = true }
							end
							if a > 0.3 and S.alive(rec) and u.alive then
								S.sweep(u, p, p + UP * 0.1, 1.8, 6 * k, opts, seen)
							end
						end, function()
							S.say(P + UP * 3, "TRRR... PLAF.", c2, 0.6)
							S.fade(disc, 0.4)
							S.fade(tip, 0.4)
						end)
					else
						-- razzetto: sale, fa la curva e scende in picchiata
						local body = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1, 1), color = c3, life = 2.4 })
						local nose = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c1, life = 2.4 })
						local A, M = top, (top + P) / 2 + UP * 16
						local prev = A
						S.warn(P, 4, 1.2, c)
						S.anim(1.2, function(a)
							local p = A:Lerp(M, a):Lerp(M:Lerp(P + UP, a), a)
							if (p - prev).Magnitude > 0.01 then
								body.CFrame = CFrame.lookAt(p, p + (p - prev)) * CFrame.Angles(0, math.pi / 2, 0)
								nose.CFrame = CFrame.new(p + (p - prev).Unit * 1.3)
							end
							prev = p
						end, function()
							if not u.alive then
								return
							end
							S.show("label", P + UP * 6, { tx = "FIUUU... POP!", c = c3, size = 1.3 })
							S.show("firework", P + UP * 2, { c = c1, c2 = c2, n = 3 })
							opts.up = 14
							S.hit(u, P, 4, 10 * k, opts)
							S.remove(body)
							S.remove(nose)
						end)
					end
				end },
				{ 3.5, function()
					S.anim(0.25, function(a)
						st.lid = 1 - a
					end)
					S.say(box, "A POSTO!", c2, 0.6)
				end },
				{ 3.9, function()
					S.fade(box, 0.3)
					S.fade(lid, 0.3)
				end },
			})
		end,
	}
end
