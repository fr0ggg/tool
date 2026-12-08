-- PIANETA (stella C): un pianetino con l'anello compare davanti a te e lo tiri come una boccia (la corsia
-- si accende per terra: l'avviso). Rotola verso il nemico e chi gli passa vicino viene catturato nella
-- sua ORBITA: gira attorno al pianeta come una luna ("SONO UNA LUNA?!") mentre l'anello lo affetta.
-- In fondo il pianeta si ferma, l'anello si allarga (cerchio d'avviso) e scaglia via tutte le sue lune.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RING = Color3.fromRGB(230, 210, 150)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, (item.colors and item.colors[1]) or Color3.fromRGB(90, 170, 255))
			rec.life = 7
			rec.expires = G.now() + 7
			local sz = math.max(1, math.sqrt(item.size or 1))
			local h = 3 * sz
			local t0 = S.enemy(u, 45)
			dir = t0 and G.flatDir(G.pos(u), G.pos(t0)) or dir or S.dir(u)
			local start = S.ground(spot)
			local len = 26
			local planet = S.model(item, { height = h })
			S.remove(planet, 7.5)
			local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, h * 2.2, h * 2.2), color = RING, neon = true, transp = 0.35, life = 8 })
			for i = 1, 5 do
				S.warn(S.ground(start + dir * (i * 5)), 3 * sz, 0.7, c)
			end
			S.say(start + UP * (h + 2), "VAI, BOCCIA!", RING, 0.8)
			local moons = {}
			local orbitR = h + 2
			local spin = 0
			local function placeAll(center, a)
				S.place(planet, CFrame.new(center) * CFrame.Angles(a * 6, 0, 0))
				ring.CFrame = CFrame.new(center + UP * (h * 0.5)) * CFrame.Angles(0.35, spin, math.pi / 2 + 0.3)
			end
			placeAll(start, 0)
			local pos = start
			local lastCut = {}
			S.seq({
				{ 0.7, function()
					S.anim(2, function(a, dt)
						if not (S.alive(rec) and u.alive and planet.Parent) then
							return
						end
						spin = spin + dt * 6
						pos = S.ground(start + dir * len * S.ease.out(a))
						placeAll(pos, a * 4)
						local center = pos + UP * (h * 0.5)
						-- cattura nell'orbita
						for _, e in ipairs(G.targets(u.team, center, orbitR + 1)) do
							local o = e.u
							if not moons[o] then
								moons[o] = true
								S.say(G.pos(o) + UP * 3, "SONO UNA LUNA?!", c, 1)
								S.status(o, "slow", 2, 1, u)
							end
						end
						for o in pairs(moons) do
							if o.alive then
								local off = G.pos(o) - center
								local flat = Vector3.new(off.X, 0, off.Z)
								if flat.Magnitude < 0.1 then
									flat = Vector3.new(1, 0, 0)
								end
								local tang = Vector3.new(-flat.Z, 0, flat.X).Unit
								local want = center + flat.Unit * orbitR + tang * 2
								local tp = G.pos(o)
								G.pull(o, Vector3.new(want.X - tp.X, 0, want.Z - tp.Z) * 0.5)
								if G.now() - (lastCut[o] or -9) > 0.6 then
									lastCut[o] = G.now()
									S.hitOne(u, o, 3 * k, { knock = 0, fx = item.fx, bag = rec })
									S.fx("hit", { pos = tp, c = RING })
								end
							end
						end
					end, function()
						if not (S.alive(rec) and u.alive and planet.Parent) then
							return
						end
						-- l'anello si allarga e scaglia via le lune
						S.warn(pos, orbitR + 2, 0.6, c)
						S.anim(0.6, function(a)
							if ring.Parent then
								local s = h * 2.2 + a * 6
								ring.Size = Vector3.new(0.2, s, s)
								ring.CFrame = CFrame.new(pos + UP * (h * 0.5)) * CFrame.Angles(0, a * 10, math.pi / 2)
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("ring", pos, { c = RING, r = orbitR + 4, n = 2 })
							local list = G.targets(u.team, pos + UP * 1.5, orbitR + 2.5)
							S.hit(u, pos + UP * 1.5, orbitR + 2.5, 8 * k, { knock = 75, fx = item.fx, bag = rec })
							for i = 1, #list do
								G.knock(list[i].u, G.flatDir(pos, G.pos(list[i].u)) * 70 + UP * 30)
							end
							S.fade(ring, 0.4)
							S.fade(planet, 0.6)
						end)
					end)
				end },
			})
		end,
	}
end
