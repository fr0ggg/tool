-- MANDARINO (stella H, lancio): "UNO, DUE, TRE... SEI!": lanci sei mandarini a raffica che atterrano
-- in cerchio attorno al nemico (il cerchio arancione e' l'avviso). "GIROTONDO!": i mandarini ballano in
-- tondo saltellando e il cerchio si stringe sempre di piu', urtando chi c'e' dentro. Alla fine si
-- scontrano tutti nel mezzo: "SPRUZZ!", una spruzzata di succo appiccicoso che rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 150, 30)
	local JUICE = Color3.fromRGB(255, 200, 80)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = item.colors[1] or ORANGE
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			local R = 7 * sz
			local N = 6
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or S.front(u, 15))
				S.warn(P, R, 1.7, c)
				S.say(u.model, "UNO, DUE, TRE... SEI!", c, 0.9)
				local fruits, base = {}, math.random() * math.pi * 2
				for i = 1, N do
					local m = S.model(item, { height = 1.3 * sz })
					S.remove(m, 3.2)
					fruits[i] = m
					local a = base + i * math.pi * 2 / N
					local land = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * R) + UP * 0.1
					S.place(m, CFrame.new(G.pos(u) + UP * 2))
					G.after((i - 1) * 0.08, function()
						if m.Parent then
							S.fly(m, G.pos(u) + UP * 2, land, 0.35, 4, nil, 2)
						end
					end, "mandarino lancio")
				end
				-- il girotondo: il cerchio gira e si stringe, i mandarini saltellano
				local seen = {}
				G.after(0.85, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "GIROTONDO!", c = c, size = 1 })
					local prev = {}
					S.anim(1.05, function(a)
						for i = 1, N do
							local m = fruits[i]
							if m.Parent then
								local ang = base + i * math.pi * 2 / N + a * 5
								local rr = R * (1 - a * 0.85)
								local p = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * rr) + UP * (0.1 + math.abs(math.sin(a * 14 + i)) * 1.2)
								S.place(m, CFrame.new(p) * CFrame.Angles(0, ang, 0))
								if prev[i] and u.alive then
									S.sweep(u, prev[i], p + UP * 2.5, 1.5, 2 * k, { bag = rec, fx = item.fx, knock = 6 }, seen)
								end
								prev[i] = p + UP * 2.5
							end
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, N do
							S.remove(fruits[i])
						end
						S.show("label", P + UP * 4, { tx = "SPRUZZ!", c = JUICE, size = 1.3 })
						S.show("props", P + UP, { c = c, n = 10, mode = "ball" })
						S.show("smoke", P, { c = JUICE, n = 6, r = 3 })
						S.fx("pop", { c = JUICE, pos = P + UP, r = R * 0.7 })
						S.hit(u, P, R * 0.7, 11 * k, { bag = rec, fx = item.fx, knock = 22, up = 5, slow = 2 })
					end)
				end, "mandarino girotondo")
			end, "mandarino")
		end,
	}
end
