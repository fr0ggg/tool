-- GRANATA STORDENTE (stella H, bomb): lanci la granata accanto al nemico, la sicura salta via ("PLIN!")
-- e la granata si spacca in TRE granatine bianche che saltellano attorno a lui a triangolo, ognuna dentro
-- il suo cerchio e con il suo "BIP". Poi scoppiano in fila: "FLASH!", "FLASH!!", "FLASH!!!", e chi e' nel
-- lampo vede tutto bianco. Alla fine le tre granatine saltano insieme al centro per il gran finale:
-- "FLASH-BANG!", e chi e' in mezzo resta stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(255, 255, 255)
	local SHELL = Color3.fromRGB(215, 218, 225)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.4
			rec.expires = G.now() + 3.4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or WHITE)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local r = 4.5 * sz
			local st = {}
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 60)
				local P = e and S.ground(G.pos(e)) or S.front(u, 14)
				st.P = P
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.5 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local g = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2) * sz, color = SHELL, mat = "Metal", life = 0.6 })
				S.fly(g, u.root.Position + UP * 2, P + UP * 0.6, 0.4, 5, function()
					S.remove(g)
					if not S.alive(rec) then
						return
					end
					S.show("label", P + UP * 3, { tx = "PLIN!", c = c, size = 0.8 })
					local pin = S.part({ size = Vector3.new(0.6, 0.1, 0.6), color = Color3.fromRGB(255, 210, 60), mat = "Metal", life = 0.6 })
					S.fly(pin, P + UP, P + UP + side * 3, 0.5, 4, nil, 3)
					-- tre granatine a triangolo attorno al nemico
					local spots = {}
					for i = 1, 3 do
						local a = (i - 1) * math.pi * 2 / 3
						local off = (d * math.cos(a) + side * math.sin(a)) * r
						spots[i] = S.ground(P + off)
						local m = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8) * sz, color = SHELL, mat = "Metal", life = 1.7 + i * 0.25 })
						S.fly(m, P + UP * 0.6, spots[i] + UP * 0.4, 0.35, 2.5)
						S.warn(spots[i], r, 0.75 + i * 0.25, c)
						G.after(0.35, function()
							if m.Parent then
								S.say(m, "BIP", c, 0.4)
							end
						end, "flashbang")
						-- scoppio in fila
						G.after(0.75 + i * 0.25, function()
							S.remove(m)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", spots[i] + UP * 4, { tx = "FLASH" .. string.rep("!", i), c = c, size = 0.8 + i * 0.15 })
							S.show("flash", spots[i], { c = WHITE, r = r * 2 })
							S.flash(spots[i], WHITE, r)
							local n, list = S.hit(u, spots[i], r, 3 * k, { knock = 8, fx = item.fx, bag = rec })
							for j = 1, #list do
								S.show("tint", list[j].u, { c = WHITE, dur = 0.5 })
							end
						end, "flashbang")
					end
					-- il gran finale al centro
					S.warn(P, r * 1.2, 2.1, c)
					G.after(1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local balls = {}
						for i = 1, 3 do
							balls[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8) * sz, color = WHITE, neon = true, life = 0.4 })
							S.fly(balls[i], spots[i] + UP * 0.4, P + UP * 1.5, 0.3, 3)
						end
						G.after(0.3, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "FLASH-BANG!", c = c, size = 1.4 })
							S.show("ring", P + UP, { c = WHITE, r = r * 1.5, n = 2 })
							S.flash(P, WHITE, r * 2)
							S.shake(P, 1)
							local n, list = S.hit(u, P, r * 1.2, 5 * k, { knock = 20, stun = 1, fx = item.fx, bag = rec })
							for j = 1, #list do
								S.show("tint", list[j].u, { c = Color3.new(1, 1, 0.9), dur = 1 })
							end
						end, "flashbang")
					end, "flashbang")
				end)
			end, "flashbang")
		end,
	}
end
