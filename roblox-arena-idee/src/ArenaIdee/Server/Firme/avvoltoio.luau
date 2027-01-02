-- AVVOLTOIO (stella F, evocazione): gli avvoltoi arrivano come sempre. In piu' il capo si annoda un
-- bavaglino bianco al collo e gracchia "SI MANGIA!": sotto il nemico compare un piatto bianco con le
-- posate (l'avviso). Un avvoltoio enorme piomba giu' in picchiata, lo arraffa e lo porta in alto
-- ("ARRAFFATO!"), poi lo lascia cadere nel piatto: "SBAM!". Due gocce rosse volano a te e ti curano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = item.colors[1] or Color3.fromRGB(40, 35, 40)
			local pink = item.colors[2] or Color3.fromRGB(230, 150, 160)
			local red = G.fxColor(item.fx, Color3.fromRGB(200, 30, 50))
			local boss = rec.units and rec.units[1]
			local src = (boss and boss.model) or u.model
			local e, lock, plate, bib
			S.seq({
				{ 0.3, function()
					e = S.enemy(u, 55)
					if not (e and S.alive(rec)) then
						return
					end
					S.say(src, "SI MANGIA!", pink, 1)
					if boss and boss.model then
						S.pose(boss.model, "WingL", CFrame.Angles(0, 0, -1), 0.2)
						S.pose(boss.model, "WingR", CFrame.Angles(0, 0, 1), 0.2)
						-- il bavaglino che segue il capo per un po'
						bib = S.part({ shape = "Wedge", size = Vector3.new(1.4, 1.2, 0.2), color = WHITE, mat = "Fabric", life = 2.6 })
						S.loop(function(dt, t)
							if not (bib.Parent and boss.alive and boss.root) then
								return false
							end
							bib.CFrame = boss.root.CFrame * CFrame.new(0, 0.2, -(boss.radius or 1.2) - 0.2) * CFrame.Angles(math.pi, 0, 0)
							return true
						end, 2.6)
					end
				end },
				{ 0.8, function()
					if not (e and e.alive and S.alive(rec)) then
						return
					end
					lock = S.ground(G.pos(e))
					S.warn(lock, 3.6, 0.9, red)
					-- il piatto con forchetta e coltello ai lati
					plate = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1, 1), cf = CFrame.new(lock + UP * 0.1) * FLAT, color = WHITE, life = 3 })
					S.part({ size = Vector3.new(0.3, 0.12, 3), pos = lock + Vector3.new(-4.3, 0.12, 0), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = 3 })
					S.part({ size = Vector3.new(0.4, 0.12, 3), pos = lock + Vector3.new(4.3, 0.12, 0), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = 3 })
					S.anim(0.4, function(a)
						if plate.Parent then
							plate.Size = Vector3.new(0.25, 1 + 6.4 * S.ease.back(a), 1 + 6.4 * S.ease.back(a))
						end
					end)
				end },
				{ 1.0, function()
					if not (lock and S.alive(rec) and u.alive) then
						return
					end
					-- l'avvoltoio gigante che piomba dall'alto
					local big = S.model(item, { height = 4.5 * math.clamp(item.size or 1, 0.8, 1.6) })
					S.remove(big, 2.4)
					local from = lock + Vector3.new(14, 22, 8)
					S.place(big, CFrame.new(from))
					S.fly(big, from, lock + UP * 3, 0.7, -3, function()
						if not (S.alive(rec) and u.alive and big.Parent) then
							return
						end
						S.show("label", lock + UP * 5, { tx = "ARRAFFATO!", c = pink })
						S.fx("grab", { model = big, target = e and e.model })
						S.hit(u, lock, 3.6, 6 * k, { knock = 2, up = 45, fx = item.fx, bag = rec })
						-- se ne vola in alto con la preda
						S.fly(big, lock + UP * 3, lock + UP * 15, 0.6, 0, function()
							S.fly(big, lock + UP * 15, lock + Vector3.new(-20, 26, -10), 0.6, 0)
						end)
					end)
				end },
				{ 2.4, function()
					if not (lock and S.alive(rec) and u.alive) then
						return
					end
					S.fx("thud", { pos = lock, r = 4 })
					S.show("label", lock + UP * 4, { tx = "SBAM!", c = WHITE, size = 1.1 })
					local n = S.hit(u, lock, 4, 7 * k, { knock = 14, fx = item.fx, bag = rec })
					if plate and plate.Parent then
						S.fx("pop", { pos = lock, r = 4, c = WHITE })
						S.remove(plate)
					end
					-- il "sugo" torna a te: due gocce rosse che curano
					if n > 0 then
						for i = 1, 2 do
							local drop = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = red, neon = true, life = 1.2, pos = lock + UP * 2 })
							S.fly(drop, lock + UP * 2, G.pos(u) + UP * (1 + i), 0.6 + i * 0.15, 5, function()
								S.remove(drop)
								if u.alive then
									G.heal(u, 4, u)
								end
							end)
						end
					end
					if boss and boss.model then
						S.pose(boss.model, "WingL", CFrame.new(), 0.2)
						S.pose(boss.model, "WingR", CFrame.new(), 0.2)
					end
				end },
			})
		end,
	}
end
