-- BIGLIE (stella E, trappola): un sacchetto di stoffa si rovescia davanti a te ("RATATATA!") e le biglie
-- di vetro rotolano a ventaglio verso il nemico, luccicando mentre si fermano (l'avviso). Chi ne pesta una
-- scivola lungo la direzione in cui andava e cade a gambe all'aria ("WHOA!"); le biglie rosse invece
-- fanno anche "POP!" e scoppiano. Ogni biglia pestata schizza via e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = { Color3.fromRGB(120, 200, 255), Color3.fromRGB(110, 230, 140), Color3.fromRGB(255, 230, 120) }
	local RED = Color3.fromRGB(240, 50, 50)
	local SACK = Color3.fromRGB(150, 110, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			rec.life = 8
			rec.expires = G.now() + 8
			local o = S.ground(spot)
			local sack = S.prop("container", "bag", { SACK, SACK }, 1.6)
			S.place(sack, S.face(o, dir))
			S.anim(0.3, function(a)
				if sack.Parent then
					S.place(sack, S.face(o, dir) * CFrame.Angles(-a * 1.6, 0, 0))
				end
			end)
			S.say(sack, "RATATATA!", SACK, 0.8)
			S.remove(sack, 1.4)
			local marbles = {}
			-- dopo 0,25 s si mira il nemico (o la direzione davanti) e le biglie rotolano a ventaglio
			G.after(0.25, function()
				if not (u and u.alive and S.alive(rec)) then
					return
				end
				local e = S.enemy(u, 30)
				local goal = e and S.ground(G.pos(e)) or S.ground(o + dir * 12)
				local d = G.flatDir(o, goal)
				if d.Magnitude < 0.01 then
					d = dir
				end
				local L = math.clamp((goal - o).Magnitude, 6, 18)
				local n = 9 + math.min(4, (item.count or 1) - 1)
				for i = 1, n do
					local red = (i % 3 == 0)
					local c = red and RED or (cols[(i % 3) + 1] or GLASS[(i % 3) + 1])
					local ang = ((i - 1) / (n - 1) - 0.5) * 1.1
					local fd = d * math.cos(ang) + Vector3.new(-d.Z, 0, d.X) * math.sin(ang)
					local p = S.ground(o + fd * (L * (0.55 + 0.5 * ((i * 7) % 5) / 4)))
					local ball = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, mat = "Glass", transp = 0.15, cf = CFrame.new(o + UP * 0.6), life = 7.5 })
					S.anim(0.5, function(a)
						if ball.Parent then
							ball.CFrame = CFrame.new(o:Lerp(p, S.ease.out(a)) + UP * 0.4) * CFrame.Angles(a * 12, 0, 0)
						end
					end)
					marbles[#marbles + 1] = { p = ball, pos = p, red = red, armed = G.now() + 0.85 }
				end
				S.show("sparkle", goal, { c = Color3.new(1, 1, 1), n = 10 })
				S.show("glyphs", goal + UP, { tx = "✦", c = Color3.new(1, 1, 1), n = 6, mode = "burst", dur = 0.6 })
			end, "firma biglie")
			local slipped = {}
			S.loop(function()
				if not (u and u.alive and S.alive(rec)) then
					return false
				end
				local now = G.now()
				for i = 1, #marbles do
					local m = marbles[i]
					if m.p.Parent and now >= m.armed then
						local list = S.targets(u.team, m.pos, 1.8)
						local t = list[1] and list[1].u
						if t and (slipped[t] or 0) < now then
							slipped[t] = now + 0.9
							local vel = t.vel
							local sd = (typeof(vel) == "Vector3" and Vector3.new(vel.X, 0, vel.Z).Magnitude > 1) and Vector3.new(vel.X, 0, vel.Z).Unit or G.flatDir(o, G.pos(t))
							S.hitOne(u, t, 3 * k, { knock = 0, fx = item.fx, bag = rec })
							G.knock(t, sd * 45 + UP * 22)
							S.status(t, "confuse", 0.9, 1, u)
							S.say(G.pos(t) + UP * 2, "WHOA!", Color3.new(1, 1, 1), 0.7)
							if m.red then
								S.show("label", m.pos + UP * 2.5, { tx = "POP!", c = RED })
								S.fx("pop", { c = RED, pos = m.pos, r = 3 })
								S.hit(u, m.pos, 3, 4 * k, { knock = 20, bag = rec })
								S.remove(m.p)
							else
								local p0 = m.pos
								S.fly(m.p, p0 + UP * 0.4, p0 + sd * 6 + UP * 0.4, 0.4, 1.5, function()
									S.remove(m.p)
								end)
							end
						end
					end
				end
				return true
			end, 8)
		end,
	}
end
