-- PALLA DA EQUILIBRISTA (stella M, mount): sali sulla palla e la fai rotolare come sempre. In piu' ai lati del
-- nemico spuntano due pali del circo con un FILO TESO in mezzo, proprio sopra di lui. In cima al primo palo
-- compare la palla a stelle e parte sul filo da sola, come un funambolo: "EHI... EHI... OH-OH!", ondeggia
-- sempre di piu' (il cerchio a terra e' l'avviso) e quando e' sopra di lui perde l'equilibrio e gli cade
-- addosso, "BOING!", poi rimbalza ancora due volte sul posto, "BOING! BOING!", e il filo vibra "TWANG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local H = 10
	local W = 7
	local R = 1.6

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(230, 50, 50)
			local cB = item.colors[2] or Color3.fromRGB(250, 210, 40)
			local c = G.fxColor(item.fx, cB)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local T = 3.6
				local poles = {}
				for i = 1, 2 do
					poles[i] = S.part({ shape = "Cylinder", size = Vector3.new(H, 0.6, 0.6), color = (i == 1) and cA or cB, life = T })
				end
				local rope = S.part({ size = Vector3.new(0.15, 0.15, W * 2), color = Color3.fromRGB(240, 240, 240), life = T })
				local ball = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = cA, life = T })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(R * 0.7, R * 2.05, R * 2.05), color = cB, life = T })
				local st = { rise = 1, x = -W, wob = 0, y = H + R, sag = 0, twang = 0, roll = 0 }
				S.loop(function(dt, t)
					if not (ball.Parent and S.alive(rec)) then
						return false
					end
					local top = H - st.rise * H
					for i = 1, 2 do
						local b = P + side * ((i == 1) and -W or W)
						poles[i].CFrame = CFrame.new(b + UP * (top - H / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					end
					local mid = P + UP * (top + math.sin(t * 50) * 0.15 * st.twang - st.sag)
					rope.CFrame = CFrame.lookAt(mid, mid + side)
					st.roll = st.roll + dt * 4
					local wob = math.sin(t * 9) * st.wob
					local bp = P + side * st.x + d * wob * 1.2 + UP * st.y
					ball.CFrame = CFrame.new(bp) * CFrame.Angles(0, 0, -st.roll + wob)
					band.CFrame = ball.CFrame
					return true
				end, T)
				S.anim(0.35, function(a)
					st.rise = 1 - S.ease.out(a)
				end, function()
					S.say(ball, "FUNAMBOLO!", cB, 0.6)
				end)
				S.seq({
					{ 0.4, function()
						S.anim(1.1, function(a)
							st.x = -W + W * S.ease.out(a)
							st.wob = 0.15 + 0.6 * a
							st.sag = 0.6 * a
							st.y = H + R - st.sag
						end)
						S.say(ball, "EHI... EHI... OH-OH!", cA, 1)
						S.warn(P, 3.6, 1.45, c)
					end },
					{ 1.55, function()
						st.wob = 0
						local y0 = st.y
						S.anim(0.3, function(a)
							st.y = y0 + (R - y0) * a * a
						end)
						st.twang = 1
						S.show("label", P + UP * (H + 2), { tx = "TWANG!", c = cB, size = 0.9 })
					end },
				})
				local function boing(i, tm)
					G.after(tm, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (4 + i), { tx = "BOING!", c = (i == 2) and cB or cA, size = 1.4 - i * 0.2 })
						S.fx("thud", { pos = P, r = 3 - i * 0.4 })
						S.hit(u, P, 3.6 - i * 0.3, ((i == 1) and 8 or 3) * k, { knock = 6 + i * 4, up = (i == 3) and 12 or 4, stun = (i == 1) and 0.5 or nil, fx = item.fx, bag = rec })
						if i < 3 then
							S.warn(P, 3.3, 0.55, c)
							S.anim(0.55, function(a)
								st.y = R + math.sin(a * math.pi) * (6 - i * 2)
							end)
						end
					end, "equilibrista boing")
				end
				boing(1, 1.85)
				boing(2, 2.4)
				boing(3, 2.95)
				G.after(3.05, function()
					st.twang = 0
					S.show("confetti", P + UP * 3, { c = cA, c2 = cB, n = 14 })
					S.fly(ball, ball.Position, S.ground(P + d * 8) + UP * R, 0.5, 4, function()
						S.fade(ball, 0.2)
					end)
					S.fade(band, 0.2)
					S.fade(rope, 0.3)
					for i = 1, 2 do
						S.fade(poles[i], 0.3)
					end
				end, "equilibrista via")
			end, "palla equilibrista")
		end,
	}
end
