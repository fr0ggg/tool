-- LANCIA AL PLASMA (stella L, throw): la lancia rovente che si pianta nel bersaglio resta. In piu' una LANCIA
-- gigante cade dal cielo e si pianta accanto al nemico, "TUNK!": in cima c'e' legata una palla di plasma con
-- una corda di luce. "PALLA AL PALO!": la palla gira attorno alla lancia e la corda si avvolge, piu' corta e
-- piu' veloce a ogni giro (il cerchio a terra mostra dove passa) e lo colpisce a ogni passaggio. Quando la
-- corda e' finita, "TWANG!": la palla si stacca, vola in alto e gli piomba addosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PLASMA = Color3.fromRGB(255, 120, 230)
	local STEEL = Color3.fromRGB(180, 185, 195)
	local POLE = 10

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PLASMA
			local c = G.fxColor(item.fx, cP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local R0 = 4.2
				local Q = P + side * R0
				local L = 3.6
				local shaft = S.part({ shape = "Cylinder", size = Vector3.new(POLE, 0.6, 0.6), color = item.colors[2] or STEEL, mat = "Metal", life = L })
				local tip = S.part({ shape = "Ball", size = Vector3.new(1.2, 2.2, 1.2), color = c, neon = true, life = L })
				local coil = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.9, 0.9), color = c, neon = true, life = L })
				local rope = S.part({ size = Vector3.new(0.2, 0.2, 1), color = c, neon = true, transp = 0.2, life = L })
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = c, neon = true, life = L })
				-- drop = palo che cade, ang/spd/R = giro della palla, wound = corda avvolta, free = palla staccata
				local a0 = math.atan2(side.Z, side.X)
				local st = { drop = 0, ang = a0, spd = 0, R = R0, wound = 0, free = false, ballPos = Q }
				local seen = {}
				local lap = 0
				S.loop(function(dt)
					if not shaft.Parent then
						return false
					end
					dt = dt or 0.03
					local base = Q + UP * (40 * (1 - st.drop))
					local top = base + UP * POLE
					shaft.CFrame = CFrame.new(base + UP * (POLE / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					tip.CFrame = CFrame.new(top + UP * 0.9)
					coil.Size = Vector3.new(0.1 + st.wound * 3, 0.9, 0.9)
					coil.CFrame = CFrame.new(top - UP * (0.6 + st.wound * 1.5)) * CFrame.Angles(0, 0, math.pi / 2)
					if not st.free then
						local prev = st.ballPos
						st.ang = st.ang + st.spd * dt
						local bp = Q + Vector3.new(math.cos(st.ang) * st.R, 0, math.sin(st.ang) * st.R) + UP * (2.6 + st.wound * 1.5)
						if st.drop < 1 then
							bp = top - UP * 2
						end
						st.ballPos = bp
						ball.CFrame = CFrame.new(bp)
						local l = math.floor((st.ang - a0) / (2 * math.pi))
						if l ~= lap then
							lap = l
							seen = {}
						end
						if st.spd > 0 and S.alive(rec) and u.alive then
							local hit = S.sweep(u, prev, bp, 1.8, 4 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
							if #hit > 0 then
								S.show("label", bp + UP * 3, { tx = "PAM!", c = c, size = 0.8 })
							end
						end
					end
					local ropeFrom = top - UP * (0.6 + st.wound * 1.5)
					local bp2 = ball.Position
					rope.Size = Vector3.new(0.2, 0.2, math.max(0.2, (bp2 - ropeFrom).Magnitude))
					rope.CFrame = CFrame.lookAt((ropeFrom + bp2) / 2, bp2)
					return true
				end, L)
				S.warn(Q, 2, 0.5, c)
				S.anim(0.35, function(a)
					st.drop = a * a
				end, function()
					S.show("label", Q + UP * 6, { tx = "TUNK!", c = STEEL, size = 1 })
					S.fx("thud", { pos = Q, r = 2.5 })
					S.say(Q + UP * (POLE + 3), "PALLA AL PALO!", c, 1)
					S.warn(P, 3, 0.7, c)
					S.warn(Q, R0 + 1.5, 0.7, c)
				end)
				-- la palla aspetta l'avviso, poi parte dal lato opposto al nemico (angolo a0)
				S.seq({
					{ 0.75, function()
						S.anim(1.5, function(a)
							st.spd = 5 + 6 * a
							st.R = R0 + 0.4 - 0.9 * a
							st.wound = a
						end)
					end },
					{ 1.9, function()
						if S.alive(rec) then
							S.warn(S.ground(e and e.alive and G.pos(e) or P), 3.5, 0.7, c)
						end
					end },
					{ 2.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.free = true
						st.spd = 0
						local T = S.ground(e and e.alive and G.pos(e) or P)
						S.show("label", Q + UP * (POLE + 2), { tx = "TWANG!", c = c, size = 1 })
						S.fly(ball, ball.Position, T + UP * 1, 0.4, 9, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("pop", { c = c, pos = T + UP, r = 4 })
							S.show("sparkle", T + UP * 2, { c = c, n = 10 })
							S.hit(u, T, 3.8, 7 * k, { knock = 14, up = 16, fx = item.fx, bag = rec })
							S.fade(ball, 0.2)
						end)
					end },
					{ 3.0, function()
						S.fade(shaft, 0.4)
						S.fade(tip, 0.4)
						S.fade(coil, 0.4)
						S.fade(rope, 0.4)
					end },
				})
			end, "lancia palo")
		end,
	}
end
