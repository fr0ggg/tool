-- GEYSER DI LAVA (stella M, strike): accanto al nemico zampilla un getto di lava con in cima un sasso
-- nero che balla IN EQUILIBRIO, come la pallina sulla fontanella. Il getto scivola verso di lui (cerchio) e lo
-- scotta da sotto: "SCOTTA!". Poi fa "PFF... SPENTO!" e il sasso gli cade in testa: "TONK!". Ma la lava non ha
-- finito: il getto riparte proprio sotto di lui, "FIUUUM!", e lo spara in aria insieme al sasso, che scoppia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LAVA = Color3.fromRGB(255, 130, 30)
	local GOLD = Color3.fromRGB(255, 220, 80)
	local ROCK = Color3.fromRGB(45, 40, 40)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cL = G.fxColor(item.fx, item.colors[1] or LAVA)
			local cG = item.colors[2] or GOLD
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), E)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4.1
				local jet = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.6, 1.6), color = cL, neon = true, transp = 0.1, life = L })
				local cap = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = cG, neon = true, transp = 0.3, life = L })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.5, 3.5), color = ROCK, mat = "Basalt", life = L })
				local ball = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = item.colors[3] or ROCK, mat = "Basalt", life = L })
				local st = { B = S.ground(E + side * 7), h = 0, ride = true, by = 0, w = 1 }
				S.loop(function(dt, t)
					if not jet.Parent then
						return false
					end
					local h = math.max(0.05, st.h)
					local wob = 0.15 * math.sin(t * 17)
					jet.Size = Vector3.new(h, 1.6 * st.w, 1.6 * st.w)
					jet.CFrame = CFrame.new(st.B + UP * (h / 2) + side * wob * 0.3) * VERT
					cap.CFrame = CFrame.new(st.B + UP * h)
					cap.Transparency = (st.h > 0.3) and 0.3 or 1
					pool.CFrame = CFrame.new(st.B + UP * 0.1) * VERT
					if st.ride then
						st.by = st.B.Y + h + 1.4 + 0.4 * math.abs(math.sin(t * 6))
						ball.CFrame = CFrame.new(Vector3.new(st.B.X, st.by, st.B.Z) + side * wob) * CFrame.Angles(t * 4, t * 3, 0)
					end
					return true
				end, L)
				S.anim(0.35, function(a)
					st.h = 7 * S.ease.back(a)
				end)
				S.say(ball, "IN EQUILIBRIO!", cG, 0.8)
				local function target()
					return S.ground(e and e.alive and G.pos(e) or E)
				end
				S.seq({
					{ 0.4, function()
						-- il getto insegue il nemico scivolando (si vede bene: e' lui il pericolo)
						S.anim(0.6, function(a, dt)
							local T = target()
							local v = T - st.B
							local m = Vector3.new(v.X, 0, v.Z)
							local step = math.min(m.Magnitude, 18 * dt)
							if step > 0.01 then
								st.B = S.ground(st.B + m.Unit * step)
							end
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local T = st.B
							S.warn(T, 4, 0.5, cL)
							S.say(T + UP * 9, "BLUB BLUB...", cL, 0.5)
							G.after(0.5, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", T + UP * 9, { tx = "SCOTTA!", c = cL, size = 1 })
								S.hit(u, T, 4, 5 * k, { knock = 8, up = 8, burn = 1, fx = item.fx, bag = rec })
							end, "geyser scotta")
						end)
					end },
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(st.B + UP * 5, "PFF... SPENTO!", cG, 0.7)
						local h0 = st.h
						S.anim(0.25, function(a)
							st.h = h0 * (1 - a)
						end)
						st.ride = false
						local T = target()
						S.warn(T, 3, 0.65, cG)
						local y0 = st.by
						local p0 = ball.Position
						G.after(0.25, function()
							S.anim(0.4, function(a)
								if ball.Parent then
									local p = p0:Lerp(T + UP * 1.1, a)
									ball.CFrame = CFrame.new(Vector3.new(p.X, y0 + (T.Y + 1.1 - y0) * a * a, p.Z))
								end
							end, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", T + UP * 6, { tx = "TONK!", c = cG, size = 1.1 })
								S.hit(u, T, 3, 7 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
								st.B = T
							end)
						end, "geyser sasso")
					end },
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(st.B, 4.5, 0.7, cL)
						S.show("smoke", st.B + UP, { c = cL, n = 6, r = 2.5 })
						S.say(st.B + UP * 4, "BRRR...", cL, 0.6)
					end },
					{ 3.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.ride = true
						st.w = 2.4
						S.anim(0.3, function(a)
							st.h = 13 * S.ease.out(a)
						end)
						S.fx("geyser", { c = cL, pos = st.B, r = 4.5 })
						S.show("label", st.B + UP * 10, { tx = "FIUUUM!", c = cL, size = 1.4 })
						S.hit(u, st.B, 4.5, 7 * k, { knock = 10, up = 20, burn = 1.5, fx = item.fx, bag = rec })
						G.after(0.35, function()
							S.show("props", ball.Position, { mode = "ball", c = ROCK, c2 = cL, n = 10, size = 0.5 })
							S.fade(ball, 0.1)
							S.anim(0.35, function(a)
								st.h = 13 * (1 - a)
							end)
							S.fade(cap, 0.3)
							S.fade(pool, 0.4)
						end, "geyser fine")
					end },
				})
			end, "geyser_di_lava")
		end,
	}
end
