-- NAVE MADRE (stella L, strike): l'enorme nave grigia scivola in cielo sopra il nemico e la sua ombra copre
-- il prato. "HANGAR APERTO!": sotto la pancia si aprono due portelloni e scendono sei capsule-drone con
-- l'occhio blu, che si piantano a terra in cerchio attorno a lui. Le capsule si collegano coi raggi e
-- chiudono un recinto esagonale (l'avviso). "FUOCO INCROCIATO!": tutte sparano al centro insieme al
-- grande raggio della nave. Poi "RIENTRO!": le capsule risalgono e la nave se ne va.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HULL = Color3.fromRGB(70, 75, 85)
	local BLUE = Color3.fromRGB(60, 170, 255)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cH = item.colors[1] or HULL
			local cB = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, cB)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local R = 6
				local Y = 24
				local ok, m = pcall(S.model, item, { height = 7 })
				local ship = ok and m or S.part({ size = Vector3.new(14, 4, 20), color = cH, mat = "Metal" })
				S.remove(ship, 4.2)
				local doorL = S.part({ size = Vector3.new(2.4, 0.4, 5), color = cH, mat = "Metal", life = 4.2 })
				local doorR = S.part({ size = Vector3.new(2.4, 0.4, 5), color = cH, mat = "Metal", life = 4.2 })
				local bay = S.part({ size = Vector3.new(4.6, 0.3, 4.8), color = cB, neon = true, life = 4.2 })
				local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 18, 18), color = Color3.new(0, 0, 0), transp = 0.6, life = 4.2, shadow = false })
				local st = { pos = P - d * 45 + UP * (Y + 8), open = 0 }
				S.loop(function(dt, t)
					if not (ship.Parent and S.alive(rec)) then
						return false
					end
					local cf = S.face(st.pos + UP * math.sin(t * 1.5) * 0.4, d)
					S.place(ship, cf)
					local bottom = cf * CFrame.new(0, -1.2, 0)
					doorL.CFrame = bottom * CFrame.new(-1.2 - st.open * 2.2, 0, 0)
					doorR.CFrame = bottom * CFrame.new(1.2 + st.open * 2.2, 0, 0)
					bay.CFrame = bottom * CFrame.new(0, 0.2, 0)
					local g = S.ground(st.pos)
					shadow.CFrame = CFrame.new(g + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
					return true
				end, 4.2)
				local from = st.pos
				S.anim(0.6, function(a)
					st.pos = from:Lerp(P + UP * Y, S.ease.out(a))
				end)
				S.show("shake", P, { r = 30, size = 0.6 })
				local pods, fence = {}, {}
				local Q = {}
				for i = 1, N do
					local a = i * math.pi * 2 / N
					Q[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
				end
				S.seq({
					{ 0.6, function()
						if not S.alive(rec) then
							return
						end
						S.say(ship, "HANGAR APERTO!", cB, 0.8)
						S.anim(0.3, function(a)
							st.open = a
						end)
						S.warn(P, R, 1.5, c)
						for i = 1, N do
							pods[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cH, mat = "Metal", life = 3.6 })
							local eye = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cB, neon = true, life = 3.6 })
							local p = pods[i]
							G.after(0.05 * i, function()
								if p.Parent then
									S.fly(p, P + UP * (Y - 1.5), Q[i] + UP * 0.7, 0.45, 2)
								end
							end, "nave madre capsula")
							S.loop(function()
								if not (p.Parent and eye.Parent) then
									S.remove(eye)
									return false
								end
								eye.CFrame = CFrame.new(p.Position + G.flatDir(p.Position, P) * 0.5 + UP * 0.3)
								return true
							end, 3.6)
						end
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 6, "RECINTO!", cB, 0.6)
						for i = 1, N do
							local j = (i % N) + 1
							fence[i] = S.part({ size = Vector3.new(0.3, 0.3, (Q[j] - Q[i]).Magnitude), cf = CFrame.lookAt((Q[i] + Q[j]) / 2 + UP * 0.8, Q[j] + UP * 0.8), color = c, neon = true, transp = 0.3, life = 1.2, shadow = false })
						end
					end },
					{ 2.1, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "FUOCO INCROCIATO!", c = c, size = 1.3 })
						for i = 1, N do
							S.fx("line", { c = c, from = Q[i] + UP * 0.8, to = P + UP * 1.5, w = 0.5 })
						end
						S.fx("line", { big = true, c = c, from = st.pos - UP * 1.5, to = P, w = 1.6 })
						S.fx("blast", { c = c, pos = P + UP, r = R - 1 })
						S.hit(u, P, R, 11 * k, { knock = 14, up = 10, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						if not S.alive(rec) then
							return
						end
						S.say(ship, "RIENTRO!", cB, 0.7)
						for i = 1, N do
							local p = pods[i]
							if p and p.Parent then
								S.fly(p, p.Position, st.pos - UP, 0.4, 0, function()
									S.remove(p)
								end)
							end
						end
					end },
					{ 3.1, function()
						S.anim(0.3, function(a)
							st.open = 1 - a
						end)
						local p0 = st.pos
						S.anim(0.9, function(a)
							st.pos = p0 + d * (50 * a * a) + UP * (10 * a)
						end)
						S.fade(shadow, 0.8)
					end },
				})
			end, "nave madre")
		end,
	}
end
