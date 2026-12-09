-- CRATERE (stella J, strike): l'impatto normale apre il suo cratere come sempre. In piu' dal cielo scende
-- un PORZIONATORE da gelato gigante sopra il nemico (il cerchio e' l'avviso): "UNA PALLINA... DI TERRA!".
-- Affonda nel terreno, "SCAV!", fa saltare il nemico e tira su una pallina di terra lasciando la buca;
-- ci spunta sopra la ciliegina e poi... "PLOF!": la pallina gli ricade addosso e lo stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local EARTH = Color3.fromRGB(120, 80, 50)
	local CHERRY = Color3.fromRGB(220, 30, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local earthC = item.colors[1] or EARTH
			local c = G.fxColor(item.fx, Color3.fromRGB(240, 170, 80))
			local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.3)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local st = { pos = P + UP * 18, tilt = 0.5, ball = false, drop = false }
				local bowl = S.part({ shape = "Ball", size = Vector3.new(R * 1.3, R * 1.1, R * 1.3), color = STEEL, mat = "Metal", life = 3.6 })
				local handle = S.part({ size = Vector3.new(0.8, 0.8, 7), color = STEEL, mat = "Metal", life = 3.6 })
				local grip = S.part({ size = Vector3.new(1.1, 1.1, 3), color = Color3.fromRGB(60, 60, 70), life = 3.6 })
				local ball = S.part({ shape = "Ball", size = Vector3.new(R * 1.1, R * 1.1, R * 1.1), color = earthC, mat = "Ground", transp = 1, life = 3.6 })
				local cherry = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = CHERRY, transp = 1, life = 3.6 })
				S.loop(function()
					if not bowl.Parent then
						return false
					end
					local base = CFrame.lookAt(st.pos, st.pos - d) * CFrame.Angles(st.tilt, 0, 0)
					bowl.CFrame = base
					handle.CFrame = base * CFrame.new(0, R * 0.3, R * 0.5 + 3.5)
					grip.CFrame = base * CFrame.new(0, R * 0.3, R * 0.5 + 6)
					if st.ball and not st.drop then
						ball.CFrame = CFrame.new(st.pos + UP * (R * 0.55))
						cherry.CFrame = CFrame.new(st.pos + UP * (R * 1.15))
					end
					return S.alive(rec)
				end, 3.6)
				S.warn(P, R, 1, c)
				S.say(u.model, "UNA PALLINA... DI TERRA!", c, 0.9)
				S.anim(0.6, function(a)
					st.pos = P + UP * (18 - 12 * S.ease.out(a))
				end)
				S.seq({
					-- affonda nel terreno
					{ 0.85, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.15, function(a)
							st.pos = P + UP * (6 - 5.5 * a)
							st.tilt = 0.5 - 0.5 * a
						end)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SCAV!", c = earthC, size = 1.1 })
						S.fx("crater", { pos = P, r = R })
						S.hit(u, P, R, 6 * k, { knock = 4, up = 26, fx = item.fx, bag = rec })
						st.ball = true
						ball.Transparency = 0
						S.anim(0.45, function(a)
							st.pos = P + UP * (0.5 + 8.5 * S.ease.out(a))
							st.tilt = -0.4 * a
						end)
					end },
					-- la ciliegina, e l'avviso del PLOF
					{ 1.55, function()
						if not S.alive(rec) then
							return
						end
						cherry.Transparency = 0
						S.say(cherry, "CON LA CILIEGINA!", CHERRY, 0.7)
						S.warn(P, R, 0.75, c)
					end },
					{ 2.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.drop = true
						local from = ball.Position
						local cf0 = cherry.Position
						S.anim(0.2, function(a)
							ball.CFrame = CFrame.new(from:Lerp(P + UP * (R * 0.4), a * a))
							cherry.CFrame = CFrame.new(cf0:Lerp(P + UP * (R * 0.95), a * a))
						end, function()
							S.show("label", P + UP * 6, { tx = "PLOF!", c = earthC, size = 1.3 })
							S.fx("thud", { pos = P, r = R })
							S.hit(u, P, R, 8 * k, { knock = 22, stun = 0.6, fx = item.fx, bag = rec })
							S.anim(0.25, function(a)
								if ball.Parent then
									ball.Size = Vector3.new(R * (1.1 + 0.6 * a), R * (1.1 - 0.6 * a), R * (1.1 + 0.6 * a))
								end
							end)
							S.fade(ball, 0.8)
							S.fade(cherry, 0.8)
						end)
						S.anim(0.5, function(a)
							st.pos = P + UP * (9 + 10 * a)
						end, function()
							S.fade(bowl, 0.3)
							S.fade(handle, 0.3)
							S.fade(grip, 0.3)
						end)
					end },
				})
			end, "cratere")
		end,
	}
end
