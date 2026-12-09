-- LANCIA DEL FULMINE (stella M, throw): la lancia elettrica che si pianta e fulmina i vicini resta. In
-- piu' una seconda lancia vola e si pianta dritta accanto al nemico, "TUNK!", e diventa il palo della
-- PALLA AL PALO: dalla punta pende una corda crepitante con una palla di fulmine. "BZZ... PRONTI?" e la
-- palla comincia a girare attorno al palo, sempre piu' veloce (il cerchio e' il suo giro): tre giri, e a
-- ogni giro chi c'e' si prende la pallata. Poi "TWANG!": la corda si spezza e la palla gli finisce addosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 235, 60)
	local BLUE = Color3.fromRGB(120, 200, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YEL
			local c = G.fxColor(item.fx, item.colors[2] or YEL)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local R = 4
				local Q = S.ground(P - d * R)
				local L = 3.6
				local shaft = S.part({ shape = "Cylinder", size = Vector3.new(8, 0.5, 0.5), color = cY, neon = true, life = L })
				local tip = S.part({ shape = "Wedge", size = Vector3.new(0.5, 1.4, 0.8), color = BLUE, neon = true, life = L })
				local cord = S.part({ size = Vector3.new(0.15, 0.15, 1), color = BLUE, neon = true, life = L })
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = c, neon = true, life = L })
				local st = { pole = G.pos(u) + UP * 4, tilt = 1, ang = 0, rad = 0.6, h = 6.5, on = false, ballPos = nil }
				S.loop(function(dt, t)
					if not shaft.Parent then
						return false
					end
					local cf = CFrame.new(st.pole) * CFrame.Angles(st.tilt * 1.2, 0, 0)
					shaft.CFrame = cf * CFrame.new(0, 4, 0) * CFrame.Angles(0, 0, math.pi / 2)
					tip.CFrame = cf * CFrame.new(0, 8.5, 0)
					local top = (cf * CFrame.new(0, 7.8, 0)).Position
					if st.on then
						local bp = Q + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.rad + UP * (st.h + math.sin(t * 20) * 0.1)
						st.ballPos = bp
						ball.CFrame = CFrame.new(bp)
						cord.Transparency = 0.2
						cord.Size = Vector3.new(0.15, 0.15, math.max(0.2, (bp - top).Magnitude))
						cord.CFrame = CFrame.lookAt((bp + top) / 2, bp)
					elseif not st.free then
						ball.CFrame = CFrame.new(top + UP * 0.6)
						cord.Transparency = 1
					end
					return S.alive(rec)
				end, L)
				-- la lancia vola e si pianta
				S.say(G.pos(u) + UP * 6, "AL PALO!", cY, 0.6)
				S.anim(0.4, function(a)
					st.pole = (G.pos(u) + UP * 4):Lerp(Q, a) + UP * (6 * 4 * a * (1 - a))
					st.tilt = 1 - a
				end, function()
					S.fx("thud", { pos = Q, r = 2 })
					S.show("label", Q + UP * 10, { tx = "TUNK!", c = cY, size = 1 })
					st.on = true
					st.h = 6.5
				end)
				S.warn(Q, R + 1.6, 1.0, c)
				S.say(Q + UP * 11, "BZZ... PRONTI?", c, 0.8)
				S.anim(0.6, function(a)
					st.rad = 0.6 + (R - 0.6) * a
					st.h = 6.5 - 3.5 * a
				end)
				-- tre giri sempre piu' veloci (S.sweep: la palla e' veloce)
				local seen = {}
				local laps = 0
				S.seq({ { 1.0, function()
					S.warn(Q, R + 1.6, 1.4, c)
					local last = nil
					S.anim(1.5, function(a)
						local x = a * a * 0.4 + a * 0.6
						st.ang = x * math.pi * 6
						local lap = math.floor(x * 3)
						if lap ~= laps then
							laps = lap
							seen = {}
							S.fx("bolt", { c = c, from = Q + UP * 8, to = st.ballPos or Q })
						end
						if st.ballPos and last and u.alive then
							S.sweep(u, last, st.ballPos, 1.6, 4 * k, { knock = 8, fx = item.fx, bag = rec }, seen)
						end
						last = st.ballPos
					end)
				end } })
				S.seq({
					{ 2.4, function()
						S.warn(P, 3, 0.55, c)
					end },
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.on = false
						st.free = true
						cord.Transparency = 1
						local from = st.ballPos or (Q + UP * 3)
						S.show("label", Q + UP * 9, { tx = "TWANG!", c = c, size = 1.2 })
						S.fly(ball, from, P + UP * 1.5, 0.35, 2, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("flash", P, { c = c, r = 8 })
							S.fx("bolt", { c = c, from = P + UP * 14, to = P })
							S.hit(u, P, 3, 8 * k, { knock = 14, up = 12, stun = 0.5, fx = item.fx, bag = rec })
							S.fade(ball, 0.25)
						end)
					end },
					{ 3.1, function()
						S.fade(shaft, 0.35)
						S.fade(tip, 0.35)
					end },
				})
			end, "palla al palo")
		end,
	}
end
