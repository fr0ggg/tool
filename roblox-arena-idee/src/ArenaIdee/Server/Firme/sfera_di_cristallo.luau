-- SFERA DI CRISTALLO (stella G, colpo): davanti a te si posa una sfera di vetro lilla su un piedistallo
-- d'oro, con la nebbia che le vortica dentro: "LEGGO LE STELLE...". Attorno al nemico si accendono cinque
-- stelline a terra e una dopo l'altra si uniscono con fili di luce, disegnando una costellazione (l'avviso).
-- Quando la stella si chiude, "LE STELLE HANNO PARLATO!": un fulmine cade nel mezzo e chi c'e' resta confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LILAC = Color3.fromRGB(190, 140, 255)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local MIST = Color3.fromRGB(240, 225, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local cg = item.colors[2] or LILAC
			local cb = item.colors[3] or GOLD
			local c = G.fxColor(item.fx, LILAC)
			dir = dir or S.dir(u)
			local B = S.ground(G.pos(u) + dir * 4)
			S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2, 2) * sz, cf = CFrame.new(B + UP * 0.4 * sz) * CFrame.Angles(0, 0, math.pi / 2), color = cb, mat = "Metal", life = 4.2 })
			local ball = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6) * sz, cf = CFrame.new(B + UP * 2.1 * sz), color = cg, mat = "Glass", transp = 0.4, life = 4.2 })
			local mist = {}
			for i = 1, 3 do
				mist[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7) * sz, color = MIST, neon = true, transp = 0.3, life = 4.2 })
			end
			local st = { fast = 0 }
			S.loop(function(dt, t)
				if not ball.Parent then
					return false
				end
				local C = B + UP * (2.1 + math.sin(t * 3) * 0.15) * sz
				ball.CFrame = CFrame.new(C)
				for i = 1, 3 do
					if mist[i].Parent then
						local a = t * (2 + st.fast * 7) + i * 2.1
						mist[i].CFrame = CFrame.new(C + Vector3.new(math.cos(a), math.sin(a * 1.3) * 0.5, math.sin(a)) * 0.6 * sz)
					end
				end
				return S.alive(rec)
			end, 4.2)
			S.say(ball, "LEGGO LE STELLE...", cg, 1.3)
			local P
			local R = 5 * sz
			S.seq({
				{ 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 45)
					P = S.ground(e and G.pos(e) or (B + dir * 14))
					st.fast = 1
					S.warn(P, R, 1.3, c)
					-- cinque stelline a terra; i fili le uniscono saltando una punta (la stella a cinque punte)
					local pts = {}
					for i = 1, 5 do
						local a = (i - 1) * math.pi * 2 / 5
						pts[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * 0.4
						S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), cf = CFrame.new(pts[i]), color = cb, neon = true, life = 1.6 })
					end
					for j = 1, 5 do
						G.after(j * 0.2, function()
							local a, b = pts[(j * 2 - 2) % 5 + 1], pts[(j * 2) % 5 + 1]
							local len = (b - a).Magnitude
							S.part({ size = Vector3.new(0.2, 0.2, len), cf = CFrame.lookAt((a + b) / 2, b), color = c, neon = true, life = 1.4 - j * 0.2 + 0.1 })
						end, "sfera")
					end
				end },
				{ 1.6, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					st.fast = 0
					S.fx("bolt", { from = P + UP * 60, to = P, big = true, c = c })
					S.show("label", P + UP * 6, { tx = "LE STELLE HANNO PARLATO!", c = cb })
					S.show("sparkle", P + UP * 2, { c = cg, n = 14, r = R })
					local _, list = S.hit(u, P, R, 12 * k, { knock = 25, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.5, 1, u)
						S.show("glyphs", list[i].u, { tx = "?", c = cg, mode = "spin", dur = 1.5 })
					end
				end },
				{ 2.4, function()
					if ball.Parent then
						S.say(ball, "TORNA PRESTO!", cb, 1)
						S.show("ring", ball, { c = cg })
					end
				end },
				{ 3.6, function()
					if ball.Parent then
						S.fade(ball, 0.5)
					end
				end },
			})
		end,
	}
end
