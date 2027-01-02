-- MURENA (stella H, trappola): la tagliola-morso si posa come sempre. In piu' vicino al nemico sale dal
-- terreno uno scoglio con una tana buia: la murena si affaccia e ondeggia ("..."), poi la striscia a terra
-- si accende e lei scatta fuori a fauci spalancate: "CHOMP!". E non e' finita: dalla sua bocca esce di
-- scatto una SECONDA BOCCA piu' piccola che morde ancora e lo tira verso la tana. "...BUONO."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(110, 105, 100)
	local PINK = Color3.fromRGB(230, 120, 140)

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
			S.base(u, item, { pos = typeof(spot) == "Vector3" and spot or S.front(u, 15) }, rec.ps)
			local k = S.mul(item)
			local skin = item.colors[1] or Color3.fromRGB(200, 180, 60)
			local c = G.fxColor(item.fx, skin)
			local st = { len = 0.6, gape = 0, inner = 0, sway = 0 }
			local parts = {}
			S.seq({
				-- lo scoglio con la tana: mira bloccata qui
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					local A = S.ground(G.pos(u))
					local P = e and S.ground(G.pos(e)) or S.ground(A + dir * 15)
					local d = G.flatDir(A, P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					local D = P - d * 6
					st.P, st.d, st.D = P, d, D
					S.part({ shape = "Ball", size = Vector3.new(5, 4.5, 5), color = ROCK, mat = "Slate", life = 3.5, cf = CFrame.new(D + UP * 1.2) })
					S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.4, 2.4), color = Color3.new(0.05, 0.05, 0.08), life = 3.5,
						cf = S.face(D + UP * 1.6 + d * 2.3, d) * CFrame.Angles(0, math.rad(90), 0) })
					parts.body = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.3, 1.3), color = skin, life = 3.4 })
					parts.up = S.part({ shape = "Wedge", size = Vector3.new(1.3, 0.5, 1.6), color = skin, life = 3.4 })
					parts.lo = S.part({ shape = "Wedge", size = Vector3.new(1.3, 0.5, 1.6), color = skin, life = 3.4 })
					parts.iu = S.part({ shape = "Wedge", size = Vector3.new(0.7, 0.3, 0.9), color = PINK, life = 3.4 })
					parts.il = S.part({ shape = "Wedge", size = Vector3.new(0.7, 0.3, 0.9), color = PINK, life = 3.4 })
					S.fx("uproot", { pos = D, r = 3 })
					S.say(D + UP * 4, "...", skin, 0.7)
					S.loop(function(dt, t)
						if not (parts.body.Parent and S.alive(rec)) or t > 3.3 then
							return false
						end
						local root = D + UP * 1.6 + d * 2.3
						local wob = Vector3.new(-d.Z, 0, d.X) * math.sin(t * 6) * st.sway
						local tip = root + d * st.len + wob
						parts.body.Size = Vector3.new(math.max(0.4, st.len), 1.3, 1.3)
						parts.body.CFrame = S.face((root + tip) / 2, d) * CFrame.Angles(0, math.rad(90), 0)
						local head = S.face(tip + d * 0.6, d)
						local g = math.rad(35 * st.gape)
						parts.up.CFrame = head * CFrame.new(0, 0.25, 0) * CFrame.Angles(g, 0, 0) * CFrame.new(0, 0, -0.5) * CFrame.Angles(0, math.pi, 0)
						parts.lo.CFrame = head * CFrame.new(0, -0.25, 0) * CFrame.Angles(-g, 0, 0) * CFrame.new(0, 0, -0.5) * CFrame.Angles(0, math.pi, math.pi)
						local ih = head * CFrame.new(0, 0, -st.inner)
						parts.iu.CFrame = ih * CFrame.new(0, 0.15, -0.4) * CFrame.Angles(0, math.pi, 0)
						parts.il.CFrame = ih * CFrame.new(0, -0.15, -0.4) * CFrame.Angles(0, math.pi, math.pi)
						return true
					end, 3.4)
				end },
				-- ondeggia e avvisa
				{ 0.5, function()
					if not st.P then
						return
					end
					st.sway = 0.6
					S.anim(0.3, function(a)
						st.len = 0.6 + 0.9 * a
					end)
					S.part({ size = Vector3.new(2.5, 0.08, 5), color = c, neon = true, transp = 0.55, life = 1.3,
						cf = S.face((st.D + st.P) / 2 + st.d * 1 + UP * 0.05, st.d) })
					S.warn(st.P, 3.5, 1.0, c)
				end },
				-- CHOMP!
				{ 1.3, function()
					if not (st.P and S.alive(rec)) then
						return
					end
					st.sway = 0
					S.anim(0.2, function(a)
						st.len = 1.5 + 2.4 * a
						st.gape = math.sin(a * math.pi) * 1.2
					end)
				end },
				{ 1.5, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", st.P + UP * 5, { tx = "CHOMP!", c = skin, size = 1.1 })
					S.fx("bite", { model = parts.body, pos = st.P + UP * 1.5 })
					S.hit(u, st.P, 3.5, 7 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = rec })
					S.warn(st.P, 3.5, 0.6, PINK)
					S.anim(0.2, function(a)
						st.gape = 0.8 * a
					end)
				end },
				-- la seconda bocca
				{ 2.1, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.15, function(a)
						st.inner = 2.2 * a
					end, function()
						S.anim(0.3, function(a)
							st.inner = 2.2 * (1 - a)
						end)
					end)
					S.show("label", st.P + UP * 6, { tx = "SECONDA BOCCA!", c = PINK, size = 0.9 })
					local _, list = S.hit(u, st.P, 3.5, 5 * k, { knock = 0, fx = item.fx, bag = rec })
					local pull = -st.d * 0.25
					S.anim(0.35, function()
						for i = 1, #list do
							G.pull(list[i].u, pull)
						end
					end)
				end },
				{ 2.6, function()
					st.gape = 0
					S.anim(0.4, function(a)
						st.len = 3.9 * (1 - a) + 0.4
					end)
					if st.D then
						S.say(st.D + UP * 4, "...BUONO.", skin, 0.7)
					end
				end },
			})
		end,
	}
end
