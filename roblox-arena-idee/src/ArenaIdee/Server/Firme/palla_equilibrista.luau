-- PALLA DA EQUILIBRISTA (stella M, mount): sali sulla palla e la fai rotolare come sempre. In piu' davanti
-- a te cadono dal cielo tre palle a stelle, grande, media e piccola, che si impilano in una TORRE con la
-- bandierina in cima: "PIRAMIDE!". La torre ondeggia sempre di piu', "OOOH... OOOH...", e sulla linea
-- verso il nemico si accendono i cerchi. Poi crolla come un albero: le palle cadono una dopo l'altra
-- sempre piu' lontano, "BOING! BOING! BOING!", e la piccola, l'ultima, gli atterra proprio in testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RS = { 2.4, 1.8, 1.2 }
	local HS = { 2.4, 6.6, 9.6 }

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
			local cols = { cA, cB, Color3.fromRGB(60, 120, 230) }
			local c = G.fxColor(item.fx, cB)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local A = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local B = A + d * 4
				local D = math.max(6, (P - B).Magnitude)
				local sc = D / HS[3]
				local T = 3.6
				local balls, bands = {}, {}
				for i = 1, 3 do
					local r = RS[i]
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(r * 2, r * 2, r * 2), color = cols[i], life = T })
					bands[i] = S.part({ shape = "Cylinder", size = Vector3.new(r * 0.7, r * 2.05, r * 2.05), color = (i == 2) and cA or cB, life = T })
				end
				local flag = S.part({ size = Vector3.new(0.12, 1.6, 0.9), color = cB, neon = true, life = T })
				local st = { phi = 0, drop = 1, free = false }
				S.loop(function(dt, t)
					if not balls[1].Parent then
						return false
					end
					if st.free then
						return false
					end
					for i = 1, 3 do
						local h = HS[i]
						local y = math.max(RS[i], h * math.cos(st.phi)) + st.drop * (8 + i * 4)
						local p = B + UP * y + d * h * sc * math.sin(st.phi)
						balls[i].CFrame = CFrame.new(p) * CFrame.Angles(st.phi, t * (i - 2), 0)
						bands[i].CFrame = balls[i].CFrame * CFrame.Angles(0, 0, math.pi / 2)
					end
					flag.CFrame = balls[3].CFrame * CFrame.new(0, RS[3] + 0.8, 0)
					return t < T
				end, T)
				S.anim(0.35, function(a)
					st.drop = 1 - S.ease.bounce(a)
				end, function()
					S.say(flag, "PIRAMIDE!", cB, 0.6)
				end)
				-- dondolio sempre piu' ampio
				S.anim(1.0, function(a)
					st.phi = math.sin(a * math.pi * 4) * 0.12 * a
				end)
				G.after(0.45, function()
					S.say(balls[2], "OOOH... OOOH...", cA, 0.9)
				end, "equilibrista oooh")
				local lands = {}
				for i = 1, 3 do
					lands[i] = S.ground(B + d * HS[i] * sc)
				end
				S.seq({
					{ 0.75, function()
						S.warn(lands[2], 3, 1.0, cA)
						S.warn(lands[3], 3.8, 1.25, c)
					end },
					{ 1.45, function()
						local p0 = st.phi
						S.anim(0.5, function(a)
							st.phi = p0 + (math.pi / 2 - p0) * a * a
						end, function()
							st.free = true
						end)
					end },
				})
				for i = 1, 3 do
					local tl = 1.45 + 0.5 * (0.55 + i * 0.15)
					G.after(tl, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local L = lands[i]
						S.show("label", L + UP * (4 + i), { tx = "BOING!", c = cols[i], size = 0.8 + i * 0.2 })
						S.fx("thud", { pos = L, r = 2 + i * 0.5 })
						if i >= 2 then
							S.hit(u, L, (i == 3) and 3.8 or 3, ((i == 3) and 8 or 4) * k, { knock = (i == 3) and 14 or 8, up = (i == 3) and 10 or 0, stun = (i == 3) and 0.5 or nil, fx = item.fx, bag = rec })
						end
					end, "equilibrista boing")
				end
				G.after(2.25, function()
					S.show("confetti", lands[3] + UP * 3, { c = cA, c2 = cB, n = 15 })
					for i = 1, 3 do
						local b = balls[i]
						if b.Parent then
							S.fly(b, b.Position, S.ground(lands[i] + d * (4 + i * 2)) + UP * RS[i], 0.6, 3 + i, function()
								S.fade(b, 0.3)
							end, 1)
						end
						S.fade(bands[i], 0.2)
					end
					S.fade(flag, 0.2)
				end, "equilibrista via")
			end, "palla equilibrista")
		end,
	}
end
