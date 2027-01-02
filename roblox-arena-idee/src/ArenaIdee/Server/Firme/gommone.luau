-- GOMMONE (stella J, throw): il gommone che rimbalza su tutti resta. In piu' accanto al nemico compare un
-- gommone sgonfio con la sua pompa a pedale: "PFF! PFF! PFF!", si gonfia a ogni pompata fino a scoppiare
-- di salute. Poi la valvola salta e parte a zig-zag come un palloncino che si sgonfia ("PRRRT!") per
-- finire spiaccicato sul cerchio del nemico: "SPLAT!". E siccome e' di gomma, rimbalza ancora due volte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 120, 30)
	local BLACK = Color3.fromRGB(35, 35, 40)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or ORANGE
			local c = G.fxColor(item.fx, cA)
			local st = {}
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					st.P = S.ground(e and G.pos(e) or spot)
					st.d = G.flatDir(G.pos(u), st.P)
					if st.d.Magnitude < 0.1 then
						st.d = dir
					end
					local side = Vector3.new(-st.d.Z, 0, st.d.X)
					st.Q = S.ground(st.P - st.d * 7 + side * 5)
					local ok, m = pcall(S.model, item, { height = 2 })
					if not (ok and m) then
						return
					end
					st.m = m
					S.remove(m, 4.2)
					S.place(m, S.face(st.Q + UP * 0.8, st.d))
					S.grow(m, 0.35, 0.5, 0.2)
					-- la pompa a pedale con il tubo
					local pc = S.face(st.Q + side * 3, st.d)
					st.pedal = S.part({ size = Vector3.new(1.4, 0.4, 2), color = item.colors[2] or BLACK, life = 1.4, cf = pc * CFrame.new(0, 0.3, 0) })
					S.part({ size = Vector3.new(1.6, 0.2, 2.2), color = Color3.fromRGB(80, 80, 85), life = 1.4, cf = pc * CFrame.new(0, 0.1, 0) })
					S.part({ size = Vector3.new(0.25, 0.25, 3), color = BLACK, life = 1.4, cf = CFrame.lookAt(st.Q + side * 1.5 + UP * 0.3, st.Q + UP * 0.3) })
					st.pc = pc
				end },
			})
			-- tre pompate: il pedale scende, il gommone si gonfia
			for n = 1, 3 do
				S.seq({ { 0.3 + n * 0.25, function()
					if not (st.m and st.m.Parent and st.pedal and st.pedal.Parent) then
						return
					end
					S.show("label", st.Q + UP * (3 + n * 0.6), { tx = "PFF!", c = cA, size = 0.6 + n * 0.15 })
					S.anim(0.2, function(a)
						if st.pedal.Parent then
							st.pedal.CFrame = st.pc * CFrame.new(0, 0.3, 0.6) * CFrame.Angles(-0.5 * math.sin(a * math.pi), 0, 0) * CFrame.new(0, 0, -0.6)
						end
					end)
					S.grow(st.m, 0.5 + (n - 1) * 0.25, 0.75 + (n - 1) * 0.25, 0.2)
				end } })
			end
			-- la valvola salta: zig-zag sgonfiandosi fino al cerchio (fermo da qui)
			S.seq({
				{ 1.25, function()
					if not (S.alive(rec) and u.alive and st.m and st.m.Parent) then
						return
					end
					-- il nemico di adesso, se non e' appiccicato a te (se no il punto di prima)
					local tgt = S.enemy(u, 55)
					local T = st.P
					if tgt and (G.pos(tgt) - G.pos(u)).Magnitude > 7 then
						T = S.ground(G.pos(tgt))
					end
					st.T = T
					S.warn(T, 3.6, 0.75, c)
					S.say(st.m, "PRRRT!", cA, 0.8)
					local from = S.cf(st.m).Position
					local side = Vector3.new(-st.d.Z, 0, st.d.X)
					local nextPuff = 0
					S.anim(0.75, function(a, dt)
						if not st.m.Parent then
							return
						end
						local p = from:Lerp(T + UP * 0.8, a) + side * math.sin(a * math.pi * 5) * 4 * (1 - a) + UP * (4 * math.sin(a * math.pi))
						S.place(st.m, CFrame.lookAt(p, p + st.d) * CFrame.Angles(0, a * 9, math.sin(a * 30) * 0.4))
						pcall(function()
							st.m:ScaleTo(math.max(0.3, 1.25 - 0.6 * a))
						end)
						nextPuff = nextPuff - dt
						if nextPuff <= 0 then
							nextPuff = 0.12
							S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(240, 240, 240), transp = 0.5, life = 0.5, cf = CFrame.new(p) })
						end
					end, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", T + UP * 6, { tx = "SPLAT!", c = cA, size = 1.3 })
						S.fx("pop", { c = cA, pos = T + UP, r = 3.5 })
						S.hit(u, T, 3.6, 9 * k, { knock = 14, up = 10, fx = item.fx, bag = rec })
						-- i due rimbalzi, ognuno col suo cerchio
						local B1 = S.ground(T + st.d * 6)
						local B2 = S.ground(T + st.d * 11)
						S.warn(B1, 2.8, 0.55, c)
						S.fly(st.m, T + UP * 0.8, B1 + UP * 0.8, 0.55, 5, function()
							if not (u.alive and S.alive(rec)) then
								return
							end
							S.show("label", B1 + UP * 4, { tx = "BOING!", c = cA, size = 0.9 })
							S.hit(u, B1, 2.8, 4 * k, { knock = 10, up = 14, fx = item.fx, bag = rec })
							S.warn(B2, 2.4, 0.5, c)
							S.fly(st.m, B1 + UP * 0.8, B2 + UP * 0.8, 0.5, 3.5, function()
								if not (u.alive and S.alive(rec)) then
									return
								end
								S.show("label", B2 + UP * 4, { tx = "boing", c = cA, size = 0.7 })
								S.hit(u, B2, 2.4, 3 * k, { knock = 8, up = 10, fx = item.fx, bag = rec })
								S.fade(st.m, 0.5)
							end)
						end)
					end)
				end },
			})
		end,
	}
end
