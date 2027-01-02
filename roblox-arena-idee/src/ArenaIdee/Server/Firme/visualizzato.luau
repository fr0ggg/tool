-- VISUALIZZATO (stella O, strike): sopra il nemico si apre un fumettone con la tua domanda: "CI SEI?".
-- Accanto si spalanca un grande OCCHIO che lo fissa: "VISTO.". Nel fumetto ballano i tre puntini di chi
-- sta scrivendo... e poi si fermano. Silenzio. I tre puntini, offesi, gli cadono in testa uno dopo l'altro
-- ("TOC! TOC! TOC!") e il fumettone gli piomba addosso: "LASCIATO SUL VISUALIZZATO!", e resta di sasso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 130, 240)
	local SKY = Color3.fromRGB(150, 210, 255)
	local WHITE = Color3.fromRGB(245, 248, 255)
	local GREY = Color3.fromRGB(120, 125, 140)
	local INK = Color3.fromRGB(25, 25, 35)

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
			local cB = item.colors[1] or BLUE
			local cS = item.colors[2] or SKY
			local c = G.fxColor(item.fx, cB)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = P + UP * 9
				local L = 3.4
				local face = CFrame.lookAt(B, B - d)
				local bubble = S.part({ size = Vector3.new(7, 3.4, 0.6), color = WHITE, life = L })
				local tail = S.part({ shape = "Wedge", size = Vector3.new(0.6, 1.6, 1.4), color = WHITE, life = L })
				local dots = {}
				for i = 1, 3 do
					dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = GREY, life = L })
				end
				local eye = S.part({ shape = "Ball", size = Vector3.new(2.6, 0.2, 2.6), color = WHITE, life = L })
				local iris = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cB, transp = 1, life = L })
				local pupil = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = INK, transp = 1, life = L })
				-- pop = grandezza del fumetto, open = occhio aperto, typing = puntini che ballano, drop[i] = puntino caduto
				local st = { pop = 0.1, open = 0, typing = false, slam = 0, drop = {} }
				local E = B + side * 5.3 - UP * 0.4
				S.loop(function(dt, t)
					if not bubble.Parent then
						return false
					end
					local cf = face + UP * (-st.slam * 7.5)
					bubble.Size = Vector3.new(7, 3.4, 0.6) * st.pop
					bubble.CFrame = cf
					tail.CFrame = cf * CFrame.new(-1.8 * st.pop, -2.2 * st.pop, 0) * CFrame.Angles(0, math.pi / 2, math.pi)
					for i = 1, 3 do
						if not st.drop[i] then
							local hop = st.typing and math.max(0, math.sin(t * 9 - i * 0.9)) * 0.6 or 0
							dots[i].CFrame = cf * CFrame.new((i - 2) * 1.5 * st.pop, hop, -0.45)
						end
					end
					eye.Size = Vector3.new(2.6, 0.2 + 2.4 * st.open, 2.6)
					local look = CFrame.lookAt(E, P + UP * 2)
					eye.CFrame = look
					iris.CFrame = look * CFrame.new(0, 0, -0.8)
					pupil.CFrame = look * CFrame.new(0, 0, -1.3)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.pop = 0.1 + 0.9 * S.ease.back(a)
				end)
				S.say(B - UP * 3.6, "CI SEI?", cB, 0.9)
				S.seq({
					{ 0.4, function()
						S.anim(0.3, function(a)
							st.open = a
						end, function()
							iris.Transparency = 0
							pupil.Transparency = 0
						end)
						S.show("label", E + UP * 2.5, { tx = "VISTO.", c = cS, size = 0.8 })
					end },
					{ 0.7, function()
						st.typing = true
						S.warn(P, 4, 1.6, c)
						S.say(B + UP * 0.5, "sta scrivendo...", GREY, 0.8)
					end },
					{ 1.5, function()
						st.typing = false
						S.say(B - UP * 3.6, "...", GREY, 0.6)
					end },
				})
				-- i tre puntini offesi cadono in testa uno alla volta
				for i = 1, 3 do
					G.after(1.6 + i * 0.22, function()
						if not (S.alive(rec) and u.alive and dots[i].Parent) then
							return
						end
						st.drop[i] = true
						S.fly(dots[i], dots[i].Position, P + UP * 3.5, 0.18, 0, function()
							S.show("label", P + UP * 5, { tx = "TOC!", c = GREY, size = 0.7 })
							S.hit(u, P, 4, 2 * k, { knock = 2, fx = item.fx, bag = rec })
							S.fade(dots[i], 0.2)
						end)
					end, "visualizzato puntino")
				end
				-- il fumettone gli piomba addosso
				G.after(2.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					bubble.Color = GREY
					bubble.Material = Enum.Material.Slate
					tail.Color = GREY
					S.anim(0.18, function(a)
						st.slam = a * a
					end, function()
						S.show("label", P + UP * 6, { tx = "LASCIATO SUL VISUALIZZATO!", c = cB, size = 1.1 })
						S.fx("thud", { pos = P, r = 4 })
						S.show("props", P + UP * 2, { mode = "cube", c = GREY, c2 = cS, n = 10, size = 0.4 })
						S.hit(u, P, 4.5, 8 * k, { knock = 6, stun = 1.2, fx = item.fx, bag = rec })
						st.open = 0.05
						S.fade(bubble, 0.5)
						S.fade(tail, 0.5)
						S.fade(eye, 0.6)
						S.remove(iris)
						S.remove(pupil)
					end)
				end, "visualizzato schianto")
			end, "visualizzato")
		end,
	}
end
