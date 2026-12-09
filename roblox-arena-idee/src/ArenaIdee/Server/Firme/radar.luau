-- RADAR (stella G, colpo dal cielo): accanto a te spunta l'antenna che gira, e per terra attorno a te si
-- accende un enorme SCHERMO RADAR verde con la lancetta che spazza in tondo. Ogni volta che la lancetta
-- passa sopra un nemico fa "BIP!" e gli lascia sotto un puntino luminoso: e' il cerchio d'avviso. Poco dopo
-- sul puntino piomba un colpo dal cielo. Tre giri di lancetta, tre "BIP!"... e chi resta fermo li prende tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 255, 120)
	local DARK = Color3.fromRGB(20, 80, 40)
	local TURN = 0.8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or GREEN)
			local RANGE = 28 * math.clamp(item.size or 1, 0.8, 1.3)
			local R = 4.5
			local shots = math.clamp(math.floor(((item.p and item.p.count) or 3) * (item.count or 1)), 2, 5)
			local center = S.ground(G.pos(u))
			local face = dir or S.dir(u)
			local side = Vector3.new(-face.Z, 0, face.X)
			-- l'antenna accanto a te e lo schermo a terra
			local dish = S.model(item, { height = 4 })
			S.remove(dish, 3.8)
			local dpos = center + side * 3 + UP * 2
			local screen = S.part({ shape = "Cylinder", size = Vector3.new(0.1, RANGE * 2, RANGE * 2), cf = CFrame.new(center + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2), color = item.colors[1] or DARK, neon = true, transp = 0.85, life = 3.6 })
			local hand = S.part({ size = Vector3.new(0.3, 0.2, RANGE), color = c, neon = true, transp = 0.1, life = 3.6 })
			local trail = S.part({ size = Vector3.new(0.3, 0.15, RANGE), color = c, neon = true, transp = 0.6, life = 3.6 })
			S.show("ring", center, { c = c, r = RANGE, n = 3 })
			S.say(dish, "SCANSIONE...", c, 1)
			local done, prevA, lastBip = 0, 0, {}
			local function strike(at)
				S.warn(at, R, 0.7, c)
				G.after(0.7, function()
					if not (u.alive and S.alive(rec)) then
						return
					end
					S.fx("bolt", { big = true, c = c, from = at + UP * 40, to = at })
					S.fx("blast", { c = c, pos = at, r = R })
					S.hit(u, at, R, 7 * k, { knock = 18, up = 8, stun = 0.3, fx = item.fx, bag = rec })
				end, "radar colpo")
			end
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive and hand.Parent) then
					S.remove(screen)
					S.remove(hand)
					S.remove(trail)
					return false
				end
				if dish.Parent then
					S.place(dish, CFrame.new(dpos) * CFrame.Angles(0, t * 8, 0))
				end
				if t < 0.3 then
					return true
				end
				local ang = (t - 0.3) * math.pi * 2 / TURN
				local function bar(p, a)
					local d = Vector3.new(math.cos(a), 0, math.sin(a))
					p.CFrame = CFrame.lookAt(center + UP * 0.15 + d * RANGE / 2, center + UP * 0.15 + d * RANGE)
				end
				bar(hand, ang)
				bar(trail, ang - 0.25)
				-- chi passa sotto la lancetta: BIP (una volta per giro)
				local list = S.targets(u.team, center, RANGE)
				for i = 1, #list do
					local e = list[i].u
					local p = G.pos(e)
					local ea = math.atan2(p.Z - center.Z, p.X - center.X)
					local rel = (ea - prevA) % (math.pi * 2)
					local step = (ang - prevA) % (math.pi * 2)
					if rel <= step and done < shots and (not lastBip[e] or t - lastBip[e] > TURN * 0.8) then
						lastBip[e] = t
						done = done + 1
						local at = S.ground(p)
						S.show("label", at + UP * 6, { tx = "BIP!", c = c, size = 0.7 })
						S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), cf = CFrame.new(at + UP * 0.3), color = c, neon = true, life = 0.8 })
						strike(at)
					end
				end
				prevA = ang
				if t > 0.3 + TURN * 3.2 then
					S.fade(screen, 0.4)
					S.fade(hand, 0.4)
					S.fade(trail, 0.4)
					S.say(dish, done > 0 and "BERSAGLI AGGANCIATI!" or "NESSUN SEGNALE", c, 1)
					return false
				end
				return true
			end, 3.6)
		end,
	}
end
