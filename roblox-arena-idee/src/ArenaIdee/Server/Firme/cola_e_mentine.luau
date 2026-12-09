-- COLA E MENTINE (stella C): una bottiglia di cola cade ai tuoi piedi. Tre mentine bianche ti saltano di
-- mano e ci finiscono dentro una dopo l'altra ("PLIN! PLIN! PLIN!"); la bottiglia comincia a tremare e a
-- fare schiuma ("FSSSS...") mentre a terra si accende la corsia davanti a te. Il tappo salta, "SPRUUUSH!":
-- il geyser marrone ti spara in alto e la bottiglia si rovescia, mandando avanti un'ONDATA di cola e
-- schiuma che lava via chi trova sulla corsia. Dove l'onda si ferma resta una pozza appiccicosa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLA = Color3.fromRGB(85, 40, 20)
	local FOAM = Color3.fromRGB(245, 235, 215)
	local MINT = Color3.fromRGB(250, 255, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 7
			rec.expires = G.now() + 7
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or COLA)
			dir = dir or S.dir(u)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local base = S.ground(G.pos(u) + dir * 2.5)
			local bh = math.clamp(3 * (item.size or 1), 2.5, 6)
			local bottle = S.model(item, { height = bh })
			S.place(bottle, S.face(base + UP * 6, dir))
			S.fly(bottle, base + UP * 6, base, 0.35, 0)
			S.remove(bottle, 7)
			local top = base + UP * bh

			-- 1) le mentine (dalla mano alla bocca della bottiglia)
			for i = 1, 3 do
				G.after(0.35 + i * 0.22, function()
					if not (S.alive(rec) and u.alive and u.root) then
						return
					end
					local m = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.7, 0.7), color = MINT, life = 1 })
					S.fly(m, G.pos(u) + UP * 1.5, top + UP * 0.2, 0.3, 2.5, function()
						S.remove(m)
						S.say(top + UP * (1 + i * 0.6), "PLIN!", MINT, 0.5)
					end, 2)
				end, "cola")
			end

			-- 2) trema e fa schiuma; avviso sulla corsia e attorno alla bottiglia
			local len, width = 26, 5
			S.seq({
				{ 1.1, function()
					if not (S.alive(rec) and bottle.Parent) then
						return
					end
					S.say(bottle, "FSSSS...", FOAM, 0.9)
					S.warn(base, 4, 0.9, c)
					for i = 1, 4 do
						S.warn(S.ground(base + dir * (i * 6.5)), width, 0.9 + i * 0.1, c)
					end
					S.anim(0.9, function(a)
						if bottle.Parent then
							local j = 0.25 * a
							S.place(bottle, S.face(base + side * (math.random() - 0.5) * j + dir * (math.random() - 0.5) * j, dir))
						end
					end)
					for i = 1, 3 do
						local f = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = FOAM, life = 1.2 })
						S.fly(f, top, top + UP * (0.8 + i * 0.5) + side * (i - 2) * 0.6, 0.9, 0)
					end
				end },
				-- 3) SPRUUUSH: geyser che ti spara in alto, la bottiglia si rovescia, parte l'onda
				{ 2.0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", top + UP * 4, { tx = "SPRUUUSH!", c = FOAM })
					local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.8, 0.8), color = item.colors[2] or Color3.fromRGB(220, 30, 30), life = 1.4 })
					S.fly(cap, top, top + UP * 22 + side * 3, 1.2, 0, nil, 3)
					local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.2, 2.2), color = c, life = 1.6 })
					local head = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = FOAM, life = 1.6 })
					S.anim(1.4, function(a)
						local h = 26 * math.sin(math.min(1, a * 1.6) * math.pi * 0.5) * (1 - math.max(0, a - 0.7) / 0.3)
						h = math.max(0.5, h)
						col.Size = Vector3.new(h, 2.2, 2.2)
						col.CFrame = CFrame.new(top + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
						head.CFrame = CFrame.new(top + UP * h)
					end, function()
						S.remove(col)
						S.remove(head)
					end)
					-- il geyser ti lancia in alto (e i nemici vicini alla bottiglia volano)
					if (G.pos(u) - base).Magnitude < 9 then
						G.motion(u, "impulse", UP * 75 - dir * 6)
						S.say(u.model, "WHEEE!", FOAM, 0.8)
					end
					local _, near = S.hit(u, base, 4, 6 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #near do
						G.knock(near[i].u, UP * 70)
					end
					-- la bottiglia si rovescia in avanti
					if bottle.Parent then
						S.anim(0.3, function(a)
							if bottle.Parent then
								S.place(bottle, S.face(base, dir) * CFrame.new(0, 0.5, 0) * CFrame.Angles(-math.pi / 2 * a, 0, 0))
							end
						end)
					end
					-- l'onda: muro di cola + schiuma che corre sulla corsia
					local wall = S.part({ size = Vector3.new(width * 2, 2.5, 1.5), color = c, transp = 0.1, life = 2 })
					local crest = {}
					for i = 1, 4 do
						crest[i] = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = FOAM, life = 2 })
					end
					local seen = {}
					local from = base + dir * 1.5
					local prev = from
					S.anim(1.1, function(a)
						local p = from + dir * (len * a)
						local g = S.ground(p)
						local hgt = 2.5 + math.sin(a * math.pi) * 2
						if wall.Parent then
							wall.Size = Vector3.new(width * 2, hgt, 1.5)
							wall.CFrame = S.face(g + UP * (hgt / 2), dir)
						end
						for i = 1, 4 do
							if crest[i].Parent then
								crest[i].CFrame = CFrame.new(g + UP * hgt + side * ((i - 2.5) * width * 0.5) + UP * math.sin(a * 20 + i) * 0.4)
							end
						end
						local got = S.sweep(u, prev, p, width, 12 * k, { knock = 0, fx = item.fx, bag = rec }, seen)
						for i = 1, #got do
							G.knock(got[i], dir * 85 + UP * 25)
							S.show("label", got[i], { tx = "SPLASH!", c = FOAM })
						end
						prev = p
					end, function()
						S.remove(wall)
						for i = 1, 4 do
							S.remove(crest[i])
						end
						local endp = S.ground(base + dir * len)
						S.show("smoke", endp, { c = FOAM, n = 6 })
						local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 9, 9), color = c, transp = 0.2, cf = CFrame.new(endp + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), life = 3.5 })
						-- la pozza appiccica (si vede da 0,5 s prima: e' la pozza stessa)
						local stuck = {}
						S.loop(function(dt, t)
							if t > 2.8 or not (S.alive(rec) and u.alive) then
								S.fade(pool, 0.5)
								return false
							end
							if t > 0.5 then
								local list = G.targets(u.team, endp, 4.5)
								for i = 1, #list do
									local o = list[i].u
									if not stuck[o] then
										stuck[o] = true
										S.status(o, "slow", 2, 0.5, u)
										S.say(G.pos(o) + UP * 3, "CIAK CIAK", FOAM, 0.8)
									end
								end
							end
							return true
						end, 3.5)
					end)
				end },
			})
		end,
	}
end
