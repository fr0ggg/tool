-- ARATRO (stella I, colpo): l'aratro si pianta nel terreno a qualche passo dal nemico, "ARA, ARA..." (grande
-- cerchio d'avviso), e parte da solo ad arare a SPIRALE attorno a lui, sempre piu' stretto, lasciando un
-- solco di zolle scure: chi incrocia la lama viene sbalzato. Arrivato al centro affonda la lama e rivolta
-- tutta la terra in un colpo solo: "ARATO!", zolle in aria e il nemico scaraventato in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SOIL = Color3.fromRGB(95, 65, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.9, 1.6)
			local iron = item.colors[1] or Color3.fromRGB(130, 135, 145)
			local wood = item.colors[2] or Color3.fromRGB(150, 105, 60)
			local c = G.fxColor(item.fx, SOIL)
			local R0 = 8
			local P, a0
			local share = S.part({ shape = "Wedge", size = Vector3.new(1.4, 1.2, 2.4) * sz, color = iron, mat = "Metal", transp = 1, life = 3.4 })
			local beam = S.part({ size = Vector3.new(0.4, 0.4, 4.5) * sz, color = wood, mat = "Wood", transp = 1, life = 3.4 })
			local function put(pos, fwd)
				share.CFrame = S.face(pos + UP * 0.4, fwd)
				beam.CFrame = S.face(pos + UP * 1.8 - fwd * 1.8 * sz, fwd) * CFrame.Angles(math.rad(25), 0, 0)
			end
			local function at(a)
				local ang = a0 + a * math.pi * 3
				local r = R0 * (1 - a)
				return S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r)
			end
			local function ok()
				return S.alive(rec) and u.alive and P ~= nil
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					local back = G.flatDir(P, G.pos(u))
					a0 = math.atan2(back.Z, back.X)
					local start = at(0)
					put(start, (at(0.02) - start).Unit)
					share.Transparency = 0
					beam.Transparency = 0
					S.fx("thud", { pos = start, r = 2 })
					S.say(beam, "ARA, ARA...", wood, 0.8)
					S.warn(P, R0, 0.7, c)
				end },
				{ 0.9, function()
					if not ok() then
						return
					end
					local seen, prev, nextClod, lap = {}, at(0), 0, 0
					S.anim(1.5, function(a, dt)
						local cur = at(a)
						local fwd = cur - prev
						if fwd.Magnitude > 0.05 then
							put(cur, fwd.Unit)
						end
						if a >= lap + 0.5 then
							lap = lap + 0.5
							seen = {}
						end
						S.sweep(u, prev, cur, 2, 3 * k, { knock = 15, up = 6, fx = item.fx, bag = rec }, seen)
						nextClod = nextClod - (dt or 0)
						if nextClod <= 0 then
							nextClod = 0.15
							S.part({ size = Vector3.new(1.4, 0.5, 1.2), color = SOIL, mat = "Ground", life = 2.2,
								cf = CFrame.new(cur + UP * 0.25) * CFrame.Angles(0, a * 9, 0.3) })
						end
						prev = cur
					end)
				end },
				{ 1.8, function()
					if ok() then
						S.warn(P, 4, 0.75, c)
					end
				end },
				{ 2.55, function()
					if not ok() then
						return
					end
					S.anim(0.12, function(a)
						share.CFrame = share.CFrame - UP * (a * 0.2)
					end)
					S.show("label", P + UP * 6, { tx = "ARATO!", c = c, size = 1.3 })
					S.fx("uproot", { pos = P, r = 5 })
					S.shake(P, 1)
					S.hit(u, P, 4, 8 * k, { knock = 20, up = 35, stun = 0.4, fx = item.fx, bag = rec })
					for i = 1, 5 do
						local ang = i * math.pi * 2 / 5
						local dd = Vector3.new(math.cos(ang), 0, math.sin(ang))
						local clod = S.part({ size = Vector3.new(1.6, 1.2, 1.6), color = SOIL, mat = "Ground", life = 1.3 })
						S.fly(clod, P + UP, S.ground(P + dd * 7), 0.7, 8, nil, 1)
					end
				end },
				{ 3.0, function()
					S.fade(share, 0.3)
					S.fade(beam, 0.3)
				end },
			})
		end,
	}
end
