-- FLUIDO NON NEWTONIANO (stella O, trap): le pozze di pappa d'amido che impantanano restano. In piu' sotto il
-- nemico si allarga una pozza bianca: "SE STAI FERMO... AFFONDI!", e lui ci resta invischiato. Dal bordo
-- spunta una MANO DI PAPPA che si fa una pallina e la rotola velocissima: "PIU' LA STRIZZO, PIU' E' DURA!".
-- La lancia (cerchio d'avviso): "TOC!", dura come un sasso... ma appena la mano la lascia la palla si
-- squaglia addosso al nemico in una colata appiccicosa: "...E ORA SI SQUAGLIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or Color3.fromRGB(245, 245, 240)
			local cC = item.colors[2] or Color3.fromRGB(240, 225, 185)
			local c = G.fxColor(item.fx, cC)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local H = P + Vector3.new(-d.Z, 0, d.X) * 4.5
				local L = 3.6
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.5, 0.5), color = cW, life = L })
				local arm = S.part({ shape = "Cylinder", size = Vector3.new(4, 1.4, 1.4), color = cW, life = L })
				local palm = S.part({ shape = "Ball", size = Vector3.new(2.6, 1, 2.6), color = cW, life = L })
				local ball = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cC, transp = 1, life = L })
				-- r = raggio pozza; up = quanto e' uscita la mano; roll = giri della pallina; held = in mano
				local st = { r = 0.5, up = 0, roll = 0, rs = 0, held = true, wob = 0 }
				S.loop(function(dt, t)
					if not pool.Parent then
						return false
					end
					local w = 1 + st.wob * math.sin(t * 30) * 0.08
					pool.Size = Vector3.new(0.3, st.r * 2 * w, st.r * 2 / w)
					pool.CFrame = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
					local top = H + UP * (5 * st.up - 1)
					arm.CFrame = CFrame.new(top - UP * 2) * CFrame.Angles(0, 0, math.pi / 2)
					palm.CFrame = CFrame.new(top) * CFrame.Angles(0, t * st.rs * 0.3, 0)
					st.roll = st.roll + dt * st.rs
					if st.held then
						ball.CFrame = CFrame.new(top + UP * 1.1 + Vector3.new(math.cos(st.roll), 0, math.sin(st.roll)) * 0.5) * CFrame.Angles(st.roll, st.roll * 0.7, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.r = 0.5 + 3.6 * S.ease.out(a)
				end)
				S.say(P + UP * 6, "SE STAI FERMO...", cC, 0.6)
				S.warn(P, 3.8, 0.6, c)
				local Q = P
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "...AFFONDI!", c = cC, size = 1 })
						st.wob = 1
						local _, list = S.hit(u, P, 3.8, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "glue", 0.8)
						end
					end },
					{ 0.7, function()
						st.wob = 0
						S.anim(0.3, function(a)
							st.up = S.ease.back(a)
						end)
						ball.Transparency = 0
						S.anim(0.8, function(a)
							st.rs = 4 + 26 * a
							ball.Color = cC:Lerp(Color3.fromRGB(170, 160, 140), a)
						end)
					end },
					{ 1.0, function()
						S.say(palm, "PIU' LA STRIZZO, PIU' E' DURA!", cC, 0.7)
						local t = (e and e.alive) and e or S.enemy(u, 55)
						Q = S.ground(t and G.pos(t) or P)
						S.warn(Q, 3, 0.85, c)
					end },
					{ 1.5, function()
						st.held = false
						S.fly(ball, ball.Position, Q + UP * 1, 0.35, 4, nil, 2)
					end },
					{ 1.86, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 5, { tx = "TOC! DURA!", c = cC, size = 1.1 })
						S.fx("thud", { pos = Q, r = 2.5 })
						S.hit(u, Q, 3, 6 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = rec })
						S.anim(0.3, function(a)
							st.up = 1 - a
						end)
					end },
					{ 2.0, function()
						S.say(Q + UP * 6, "...E ORA SI SQUAGLIA!", cW, 0.6)
						S.warn(Q, 3.6, 0.6, c)
						S.anim(0.55, function(a)
							if ball.Parent then
								local s = 1.6 + 5 * a
								ball.Size = Vector3.new(s, 1.6 * (1 - 0.85 * a), s)
								ball.CFrame = CFrame.new(Q + UP * (1 - 0.8 * a))
								ball.Color = ball.Color:Lerp(cW, a)
							end
						end)
					end },
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 5, { tx = "SPLOTCH!", c = cW, size = 1.2 })
						for i = 1, 4 do
							local a = i * math.pi / 2
							local b = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cW, life = 0.8 })
							S.fly(b, Q + UP * 0.5, Q + Vector3.new(math.cos(a), 0, math.sin(a)) * 3 + UP * 0.5, 0.35, 2.5)
						end
						local _, list = S.hit(u, Q, 3.6, 5 * k, { knock = 4, slow = 2.5, fx = item.fx, bag = rec })
						for j = 1, #(list or {}) do
							S.status(list[j].u, "glue", 0.6)
						end
					end },
					{ 3.1, function()
						S.fade(pool, 0.4)
						S.fade(ball, 0.4)
						S.fade(arm, 0.3)
						S.fade(palm, 0.3)
					end },
				})
			end, "fluido_non_newtoniano")
		end,
	}
end
