-- CIOCCOLATINO (stella J, throw): lanci il cioccolatino come sempre. In piu' sopra di te compare una
-- PRALINA gigante incartata d'oro: i due codini della carta girano come eliche ("FRRRR!") e la pralina
-- vola sopra il nemico. Li' la carta si apre come un fiore, "SORPRESA!", e il cioccolato gli cade in
-- testa: "PLOC!", cuoricini e nemico innamorato. Poi si scioglie in una pozza che rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHOC = Color3.fromRGB(95, 55, 30)
	local GOLD = Color3.fromRGB(240, 195, 70)
	local PINK = Color3.fromRGB(255, 110, 170)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cC = item.colors[1] or CHOC
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, PINK)
			local R = 1.6 * sz
			local st = { pos = G.pos(u) + UP * 6, spin = 0, open = 0 }
			local ball = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * R, color = cC, life = 4 })
			local ends, petals = {}, {}
			for i = 1, 2 do
				ends[i] = S.part({ size = Vector3.new(0.3, 1.8 * sz, 0.5 * sz), color = cG, mat = "Foil", life = 4 })
			end
			for i = 1, 4 do
				petals[i] = S.part({ size = Vector3.new(1.8 * R, 1.8 * R, 0.12), color = cG, mat = "Foil", life = 4 })
			end
			S.loop(function(dt)
				if not ball.Parent then
					return false
				end
				st.spin = st.spin + dt * 25
				local base = CFrame.new(st.pos)
				ball.CFrame = base
				for i = 1, 2 do
					local sx = (i == 1) and -1 or 1
					ends[i].CFrame = base * CFrame.new(sx * (R + 0.4), 0, 0) * CFrame.Angles(st.spin * sx, 0, 0)
				end
				for i = 1, 4 do
					petals[i].CFrame = base * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, R * 0.2, -R) * CFrame.Angles(st.open * 1.7, 0, 0) * CFrame.new(0, -R, 0)
				end
				return S.alive(rec)
			end, 4)
			S.say(ball, "FRRRR!", cG, 0.8)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local from = st.pos
				S.anim(0.7, function(a)
					st.pos = from:Lerp(P + UP * 9, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 3
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.warn(P, 3 * sz, 0.9, c)
					S.anim(0.4, function(a)
						st.open = S.ease.back(a)
					end)
					S.show("label", P + UP * 12, { tx = "SORPRESA!", c = cG, size = 1.1 })
					S.show("sparkle", P + UP * 9, { c = cG, n = 8 })
				end)
				S.seq({
					{ 1.6, function()
						if not ball.Parent then
							return
						end
						for i = 1, 4 do
							S.fade(petals[i], 0.4)
						end
						S.fade(ends[1], 0.4)
						S.fade(ends[2], 0.4)
						local top = st.pos
						S.anim(0.15, function(a)
							st.pos = top:Lerp(P + UP * R, a * a)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "PLOC!", c = cC, size = 1.2 })
							S.show("confetti", P + UP * 4, { c = PINK, c2 = cG, n = 12 })
							local _, list = S.hit(u, P, 3 * sz, 7 * k, { knock = 8, up = 8, fx = item.fx, bag = rec })
							for i = 1, #list do
								S.status(list[i].u, "charm", 1.6, 1, u)
								S.show("glyphs", list[i].u, { tx = "<3", c = PINK, n = 5 })
							end
							-- si scioglie: pozza che rallenta
							S.anim(0.5, function(a)
								if ball.Parent then
									ball.Size = Vector3.new(2 * R + a * 4, 2 * R * (1 - a) + 0.2, 2 * R + a * 4)
									st.pos = P + UP * (R * (1 - a) + 0.1)
								end
							end)
							S.warn(P, 3.5 * sz, 0.7, cC)
						end)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 3, "SI SCIOGLIE...", cC, 0.8)
						S.hit(u, P, 3.5 * sz, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						if ball.Parent then
							S.fade(ball, 0.6)
						end
					end },
				})
			end, "cioccolatino")
		end,
	}
end
