-- CRAMPO (stella I, strike): il crampo normale arriva come sempre. In piu' attorno al nemico si piantano
-- quattro saette a zig-zag rosse e gialle che si stringono come un nodo al polpaccio: "AHIA! CRAMPO!" e
-- lui resta bloccato. Poi zoppica: un cerchietto lo insegue e lo fa saltellare su una gamba sola,
-- "HOP!" e "HOP!". Per finire dal cielo cade una banana gigante: "CI VUOLE POTASSIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BANANA = Color3.fromRGB(255, 220, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local red = item.colors[1] or Color3.fromRGB(230, 50, 50)
			local yel = item.colors[2] or Color3.fromRGB(255, 210, 40)
			local c = G.fxColor(item.fx, red)
			local st = { rad = 5.5 }
			local function enemyPos(extra)
				local e = S.enemy(u, 60)
				return S.ground(e and G.pos(e) or (G.pos(u) + dir * (15 + (extra or 0))))
			end
			S.seq({
				-- le quattro saette si piantano e si stringono
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local P = enemyPos()
					st.P = P
					S.warn(P, 5.5, 0.7, c)
					local zig = {}
					for i = 1, 4 do
						for j = 1, 3 do
							zig[#zig + 1] = { i = i, j = j, p = S.part({ size = Vector3.new(0.5, 1.6, 0.5), color = (j == 2) and yel or red, neon = true, life = 1.6 }) }
						end
					end
					st.zig = zig
					S.loop(function(dt, t)
						if not (zig[1].p.Parent) then
							return false
						end
						for n = 1, #zig do
							local z = zig[n]
							local a = z.i * math.pi / 2 + t * 2
							local base = P + Vector3.new(math.cos(a), 0, math.sin(a)) * st.rad
							local side = (z.j % 2 == 0) and 0.45 or -0.45
							z.p.CFrame = CFrame.new(base + UP * (0.8 + (z.j - 1) * 1.3)) * CFrame.Angles(0, -a, side)
						end
						return t < 1.5
					end, 1.6)
					S.anim(0.7, function(a)
						st.rad = 5.5 - 4 * a * a
					end)
				end },
				{ 0.9, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", st.P + UP * 7, { tx = "AHIA! CRAMPO!", c = yel, size = 1.1 })
					S.show("bolt", st.P, { c = red })
					S.hit(u, st.P, 5.5, 5 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = rec })
					for n = 1, #(st.zig or {}) do
						S.fade(st.zig[n].p, 0.5)
					end
				end },
			})
			-- zoppica: due saltelli su una gamba sola
			for h = 1, 2 do
				local t0 = 1.15 + (h - 1) * 0.6
				local key = "hop" .. h
				S.seq({
					{ t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st[key] = enemyPos(h)
						S.warn(st[key], 3.2, 0.55, yel)
					end },
					{ t0 + 0.55, function()
						if not (st[key] and S.alive(rec) and u.alive) then
							return
						end
						S.show("label", st[key] + UP * 5, { tx = "HOP!", c = red, size = 0.8 })
						S.fx("jump", { c = yel, pos = st[key] })
						S.hit(u, st[key], 3.2, 2 * k, { knock = 4, up = 22, slow = 1.2, fx = item.fx, bag = rec })
					end },
				})
			end
			-- la banana del potassio
			S.seq({
				{ 2.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local P = enemyPos(3)
					st.B = P
					S.warn(P, 4, 0.6, BANANA)
					S.say(P + UP * 9, "CI VUOLE POTASSIO!", BANANA, 0.9)
					local ok, ban = pcall(S.prop, "food_long", "banana", { BANANA, Color3.fromRGB(120, 90, 40) }, 4)
					if ok and ban then
						S.remove(ban, 1.6)
						S.fly(ban, P + UP * 16, P + UP * 1.5, 0.6, 0, function()
							S.fade(ban, 0.5)
						end, 1)
					end
				end },
				{ 3.0, function()
					if not (st.B and S.alive(rec) and u.alive) then
						return
					end
					S.fx("thud", { pos = st.B, r = 4 })
					S.show("label", st.B + UP * 6, { tx = "BONK!", c = BANANA, size = 1.2 })
					S.hit(u, st.B, 4, 5 * k, { knock = 12, stun = 0.5, fx = item.fx, bag = rec })
				end },
			})
		end,
	}
end
