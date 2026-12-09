-- CARAMELLA FRIZZANTE (stella H, trappola): lanci un pizzico di granelli colorati che piovono attorno al
-- nemico (cerchio d'avviso). Per terra cominciano a scoppiettare con scintille: "CRIC!" "CRAC!", piccole
-- scosse che fanno ballare i piedi. Poi la polverina fa effetto tutta insieme: da sotto il nemico sale una
-- fontana di bollicine come da una bibita agitata e lo stappa in aria: "FRIZZ-POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 80, 200)
	local BLUE = Color3.fromRGB(80, 200, 255)
	local N = 12

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cols = { item.colors[1] or PINK, item.colors[2] or BLUE, item.colors[3] or Color3.new(1, 1, 1) }
			local c = G.fxColor(item.fx, cols[1])
			local fwd = dir or S.dir(u, rec.ps.aim)
			local R = 5.5
			S.say(u.model, "UN PIZZICO...", cols[1], 0.7)
			local T
			local grains = {}
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					T = S.ground(e and G.pos(e) or (G.pos(u) + fwd * 18))
					S.warn(T, R, 1.2, c)
					local hand = G.pos(u) + UP * 2
					for i = 1, N do
						local ang = i * 2.4
						local r = 1.2 + (i % 4) * 1.1
						local to = S.ground(T + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r) + UP * 0.3
						local g = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cols[(i % 3) + 1], neon = true, life = 2.2 })
						grains[i] = g
						S.fly(g, hand, to, 0.45 + (i % 3) * 0.05, 6)
					end
				end },
			})
			-- gli scoppiettii: due piccole scosse con scintille
			local words = { "CRIC!", "CRAC!" }
			for n = 1, 2 do
				S.seq({ { 0.3 + n * 0.45, function()
					if not (T and S.alive(rec)) then
						return
					end
					for i = n, N, 3 do
						local g = grains[i]
						if g and g.Parent then
							S.show("sparkle", g.Position, { c = g.Color, n = 4 })
							g.Position = g.Position + UP * 0.8
						end
					end
					S.show("label", T + UP * (4 + n), { tx = words[n], c = cols[n], size = 0.9 })
					S.hit(u, T, R, 2 * k, { knock = 0, stun = 0.25, fx = item.fx, bag = rec })
				end } })
			end
			S.seq({
				{ 1.3, function()
					if not (T and S.alive(rec)) then
						return
					end
					S.warn(T, 4, 0.7, cols[2])
					S.say(T + UP * 5, "FRRRRR...", cols[2], 0.7)
					S.loop(function(dt, t)
						for i = 1, N do
							local g = grains[i]
							if g and g.Parent then
								g.Position = S.ground(g.Position) + UP * (0.3 + math.abs(math.sin(t * 25 + i)) * 0.8)
							end
						end
						return t < 0.7
					end, 0.8)
				end },
				{ 2.0, function()
					if not (T and S.alive(rec)) then
						return
					end
					S.fx("geyser", { c = cols[2], pos = T, r = 4 })
					S.show("confetti", T + UP * 3, { c = cols[1], c2 = cols[2], n = 16 })
					S.show("label", T + UP * 9, { tx = "FRIZZ-POP!", c = cols[1], size = 1.3 })
					S.hit(u, T, 4, 9 * k, { knock = 5, up = 50, stun = 0.6, fx = item.fx, bag = rec })
					for i = 1, N do
						local g = grains[i]
						if g and g.Parent then
							S.fly(g, g.Position, g.Position + UP * 10 + Vector3.new(math.cos(i), 0, math.sin(i)) * 2, 0.5, 0, function()
								S.remove(g)
							end)
						end
					end
				end },
			})
		end,
	}
end
