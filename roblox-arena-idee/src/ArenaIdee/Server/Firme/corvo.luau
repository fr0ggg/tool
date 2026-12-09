-- CORVO (stella E, evocazione): lo stormo arriva come sempre. In piu' il capo corvo gracchia "CRA!" e lascia
-- cadere una piuma nera che va a fermarsi sopra la testa del nemico e lo segue. Attorno a lui girano le
-- ombre dello stormo, sempre piu' strette (avviso a terra). Poi tre corvi neri piombano giu' uno dopo
-- l'altro a beccarlo ("TOC! TOC! TOC!"): lui rallenta, e dall'alto piove una manciata di piume nere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(28, 26, 34)
	local BEAK = Color3.fromRGB(240, 190, 60)
	local SHADOW = Color3.fromRGB(10, 10, 14)

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = item.colors[1] or BLACK
			local dc = G.fxColor(item.fx, Color3.fromRGB(110, 70, 160))
			local boss = rec.units and rec.units[1]
			local src = (boss and boss.model) or u.model
			local e, lock
			local shadows, birds = {}, {}
			S.seq({
				{ 0.3, function()
					e = S.enemy(u, 55)
					if not (e and S.alive(rec)) then
						return
					end
					S.say(src, "CRA!", c, 0.8)
					if boss and boss.model then
						S.pose(boss.model, "WingL", CFrame.Angles(0, 0, -0.9), 0.15)
						S.pose(boss.model, "WingR", CFrame.Angles(0, 0, 0.9), 0.15)
					end
					-- la piuma scende e segue il nemico
					local feather = S.part({ size = Vector3.new(0.15, 1.6, 0.5), color = c, mat = "Fabric", life = 3.2 })
					local from = (boss and boss.pos or G.pos(u)) + UP * 4
					S.anim(1.2, function(a)
						if feather.Parent and e.alive then
							local top = G.pos(e) + UP * ((e.height or 5) * 0.6 + 2)
							feather.CFrame = CFrame.new(from:Lerp(top, S.ease.out(math.min(1, a * 1.6))) + Vector3.new(math.sin(a * 12) * 0.4, 0, 0)) * CFrame.Angles(0, a * 6, math.sin(a * 9) * 0.5)
						end
					end, function()
						S.fade(feather, 1.6)
					end)
					-- le ombre dello stormo girano attorno, sempre piu' strette
					for i = 1, 5 do
						shadows[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.08, 1.8, 1.8), color = SHADOW, transp = 0.45, life = 1.8 })
					end
					S.anim(1.3, function(a)
						if not e.alive then
							return
						end
						local g = S.ground(G.pos(e)) + UP * 0.08
						local r = 7 - a * 4.5
						for i = 1, 5 do
							local ang = i * math.pi * 2 / 5 + a * 7
							if shadows[i].Parent then
								shadows[i].CFrame = CFrame.new(g + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end
					end)
				end },
				{ 1.0, function()
					if not (e and e.alive and S.alive(rec)) then
						return
					end
					lock = S.ground(G.pos(e))
					S.warn(lock, 3.2, 0.7, dc)
				end },
				{ 1.7, function()
					if not (lock and S.alive(rec)) then
						return
					end
					for i = 1, 3 do
						G.after((i - 1) * 0.18, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local ang = i * 2.1
							local start = lock + Vector3.new(math.cos(ang) * 10, 14, math.sin(ang) * 10)
							local body = S.part({ shape = "Ball", size = Vector3.new(1.1, 0.9, 1.6), color = c, life = 1.2 })
							local beak = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.3, 0.6), color = BEAK, life = 1.2 })
							birds[#birds + 1] = body
							S.anim(0.22, function(a)
								local p = start:Lerp(lock + UP * 1.5, a * a)
								local cf = CFrame.lookAt(p, p + (lock + UP * 1.5 - start))
								if body.Parent then
									body.CFrame = cf
									beak.CFrame = cf * CFrame.new(0, 0, -1)
								end
							end, function()
								S.show("label", lock + UP * (4 + i), { tx = "TOC!", c = BEAK, size = 0.8 })
								S.hit(u, lock, 3.2, 4 * k, { knock = 8, slow = 2, fx = item.fx, bag = rec })
								S.fly(body, body.Position, lock + Vector3.new(-math.cos(ang) * 12, 16, -math.sin(ang) * 12), 0.6, 2, function()
									S.remove(body)
								end)
								S.remove(beak)
							end)
						end, "corvo")
					end
				end },
				{ 2.4, function()
					if lock and S.alive(rec) then
						S.show("glyphs", lock + UP * 5, { tx = "CRA", c = c, n = 3, mode = "rise" })
						S.show("props", lock + UP * 6, { mode = "wedge", c = c, n = 8, size = 0.4 })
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
