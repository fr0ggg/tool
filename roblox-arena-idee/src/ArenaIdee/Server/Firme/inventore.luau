-- INVENTORE (stella F, bomba): sopra la tua testa si accende la lampadina ("IDEA!") e davanti a te si
-- monta da solo il PROTOTIPO N.7: ingranaggi che arrivano volando e un'elica in cima. Decolla traballando,
-- va sopra il nemico (cerchio a terra) e... "ERRORE!": l'elica si ferma, il prototipo precipita e scoppia
-- con una scossa. Gli ingranaggi schizzano via e rimbalzano su quattro cerchi tutt'intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COPPER = Color3.fromRGB(200, 120, 60)
	local BULB = Color3.fromRGB(255, 240, 120)
	local SPARK = Color3.fromRGB(90, 180, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, SPARK)
			local cc = item.colors[1] or COPPER
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local n = math.clamp((item.x and item.x.cluster) or 4, 3, 6)
			local base = S.ground(spot)
			local proto = S.model(item, { height = 2.6 })
			S.remove(proto, 4.4)
			S.place(proto, S.face(base, dir))
			S.grow(proto, 0.2, 1, 0.4)
			-- la lampadina dell'idea
			local bulb = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = BULB, neon = true, life = 1 })
			S.anim(0.9, function(a)
				if bulb.Parent and u.alive then
					bulb.CFrame = CFrame.new(G.pos(u) + UP * (4 + a))
					bulb.Transparency = (math.floor(a * 10) % 2 == 0) and 0 or 0.5
				end
			end)
			S.say(u.model, "IDEA!", BULB, 0.8)
			-- elica e ingranaggi che arrivano volando
			local prop = S.part({ size = Vector3.new(4, 0.15, 0.5), color = item.colors[2] or Color3.fromRGB(170, 170, 180), mat = "Metal", life = 4.4 })
			local gears = {}
			for i = 1, n do
				local g = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.3, 1.3), color = cc, mat = "Metal", life = 4.4 })
				gears[i] = g
				local a = (i / n) * math.pi * 2
				local from = base + Vector3.new(math.cos(a), 0, math.sin(a)) * 9 + UP * 6
				S.fly(g, from, base + UP * 1.4, 0.35 + i * 0.05, 2)
			end
			S.show("label", base + UP * 5, { tx = "PROTOTIPO N.7", c = cc, size = 0.7 })
			local pos = base
			local spin, wob = 18, 0
			local P
			S.loop(function(dt, t)
				if t > 2.4 or not proto.Parent then
					return false
				end
				if P and t > 0.7 then
					-- vola sopra il nemico traballando
					local goal = P + UP * 7
					pos = pos:Lerp(goal, math.min(1, dt * 3))
					wob = math.sin(t * 17) * 0.25
				end
				S.place(proto, S.face(pos, dir) * CFrame.Angles(wob, 0, wob * 0.6))
				local top = S.cf(proto) * CFrame.new(0, 2.8, 0)
				prop.CFrame = top * CFrame.Angles(0, t * spin, 0)
				for i = 1, n do
					if gears[i].Parent and t > 0.6 then
						local a = (i / n) * math.pi * 2
						gears[i].CFrame = S.cf(proto) * CFrame.new(math.cos(a) * 1.6, 1.3, math.sin(a) * 1.6) * CFrame.Angles(0, -a, t * 8)
					end
				end
				return true
			end, 2.6)
			S.seq({
				{ 0.3, function()
					local e = S.enemy(u, 50)
					P = e and S.ground(G.pos(e)) or S.ground(base + dir * 10)
				end },
				{ 0.9, function()
					if not (S.alive(rec) and P) then
						return
					end
					S.say(proto, "PRRT... PRRT...", cc, 0.8)
					S.warn(P, 6, 1.4, c)
				end },
				{ 1.8, function()
					if not proto.Parent then
						return
					end
					spin = 2
					S.show("glitch", proto, { c = c, dur = 0.5 })
					S.show("label", pos + UP * 4, { tx = "ERRORE!", c = Color3.fromRGB(255, 60, 60), size = 1 })
				end },
				{ 2.3, function()
					if not (S.alive(rec) and P and proto.Parent) then
						return
					end
					local from = pos
					S.anim(0.25, function(a)
						if proto.Parent then
							S.place(proto, S.face(from:Lerp(P, a * a), dir) * CFrame.Angles(a * 2, 0, a))
						end
					end, function()
						S.remove(proto)
						S.remove(prop)
						if not S.alive(rec) then
							return
						end
						S.shake(P, 1.5)
						S.show("bolt", P, { c = c })
						S.boom(u, P, 6, 10 * k, { knock = 35, up = 12, stun = 0.4, fx = item.fx, bag = rec, c = c })
						-- gli ingranaggi schizzano via e cadono sui cerchi tutt'intorno
						for i = 1, n do
							local g = gears[i]
							local a = (i / n) * math.pi * 2 + 0.4
							local land = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 7)
							S.warn(land, 2.5, 0.6, c)
							S.fly(g, P + UP * 1.5, land + UP * 0.6, 0.6, 5, function()
								S.remove(g)
								if S.alive(rec) then
									S.fx("pop", { pos = land, r = 2.5, c = cc })
									S.hit(u, land, 2.5, 3 * k, { knock = 12, fx = item.fx, bag = rec })
								end
							end, 2)
						end
					end)
				end },
			})
		end,
	}
end
