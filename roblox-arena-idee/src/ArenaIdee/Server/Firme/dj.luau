-- DJ (stella E, potere aura): accanto a te si apre una console con due casse e il disco che gira; le luci
-- pulsano a tempo. Sopra la tua testa parte il conto "3-2-1" e un cerchio a terra avvisa chi balla vicino:
-- al "DROP!" le casse si gonfiano e un'onda di bassi spinge via tutti, mentre il pavimento si accende a
-- quadri colorati. Secondo giro di conto e secondo drop, poi il disco rallenta e la console si chiude.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NEON = { Color3.fromRGB(190, 70, 255), Color3.fromRGB(60, 200, 255), Color3.fromRGB(255, 70, 170) }
	local BLACK = Color3.fromRGB(25, 25, 30)

	return {
		route = "power",
		onUse = function(ps, item)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local bag = { item = item }
			local c = G.fxColor(item.fx, (item.colors or {})[2] or NEON[1])
			local R = 15 * math.clamp(item.size or 1, 0.8, 1.5)
			local fwd = S.dir(u)
			local side = Vector3.new(-fwd.Z, 0, fwd.X)
			local cp = S.ground(G.pos(u) - fwd * 2.5)
			local deck = S.part({ size = Vector3.new(4, 1.6, 1.6), color = BLACK, cf = S.face(cp + UP * 0.8, fwd), life = 7 })
			local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.3, 1.3), color = c, neon = true, life = 7 })
			local spk = {}
			for i = 1, 2 do
				spk[i] = S.part({ size = Vector3.new(1.6, 2.6, 1.6), color = BLACK, cf = S.face(cp + side * ((i == 1) and -3.2 or 3.2) + UP * 1.3, fwd), life = 7 })
			end
			local beat = 0
			local spin = 1
			S.anim(6.5, function(a, dt)
				beat = beat + dt
				if disc.Parent then
					disc.CFrame = S.face(cp + UP * 1.7, fwd) * CFrame.Angles(0, beat * 9 * spin, 0) * CFrame.Angles(0, 0, math.pi / 2)
					disc.Color = NEON[(math.floor(beat * 4) % 3) + 1]
				end
			end, function()
				for i = 1, 2 do
					S.fade(spk[i], 0.4)
				end
				S.fade(deck, 0.4)
				S.fade(disc, 0.4)
			end)
			S.say(u.model, "SU LE MANI!", c, 1)
			local function drop(n)
				if not (u.alive and u.root) then
					return
				end
				local me = S.ground(G.pos(u))
				S.show("count", u, { n = 3, tx = "DROP!", c = c, c2 = NEON[3], dur = 2.4 })
				S.warn(me, R, 1.8, c)
				G.after(1.8, function()
					if not (u.alive and u.root) then
						return
					end
					local here = S.ground(G.pos(u))
					-- casse che si gonfiano
					for i = 1, 2 do
						local sp = spk[i]
						if sp.Parent then
							local cf0 = sp.CFrame
							S.anim(0.4, function(a)
								if sp.Parent then
									local s = 1 + 0.5 * math.sin(a * math.pi)
									sp.Size = Vector3.new(1.6 * s, 2.6 * s, 1.6 * s)
									sp.CFrame = cf0
								end
							end)
						end
					end
					S.show("ring", here, { c = c, r = R, n = 3 })
					S.show("shake", here, { r = R + 6, size = 1 })
					S.hit(u, here, R, (n == 1 and 8 or 6) * k, { knock = 70, up = 15, fx = item.fx, bag = bag })
					-- pavimento a quadri che si illumina
					for x = -2, 2 do
						for z = -2, 2 do
							if (x + z) % 2 == 0 then
								local tile = S.part({ size = Vector3.new(3.6, 0.1, 3.6), color = NEON[((x + z + n) % 3) + 1], neon = true, transp = 0.3, cf = CFrame.new(here + Vector3.new(x * 4, 0.06, z * 4)), life = 1.2 })
								S.fade(tile, 1.1)
							end
						end
					end
				end, "firma dj")
			end
			S.seq({
				{ 0.2, function() drop(1) end },
				{ 3.4, function() drop(2) end },
				{ 5.6, function()
					spin = 0.3
					if u.alive then
						S.say(u.model, "GRAZIE ARENA!", c, 1)
					end
				end },
			})
		end,
	}
end
