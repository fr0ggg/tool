-- PESCE LANTERNA (stella H, forza): la lucina che attira i nemici resta. In piu' tutto si fa buio come in
-- fondo al mare e il pesce lanterna allunga la sua esca luminosa fino al naso del nemico, che la guarda
-- girare e resta incantato ("LUCINA..."). Poi "ABBOCCATO!": l'esca lo tira dritto davanti al pesce, dove
-- si spalanca una boccona piena di denti (cerchio a terra) che si chiude "GLOMP!" e lo risputa: "PTUI!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOW = Color3.fromRGB(255, 240, 110)
	local DARK = Color3.fromRGB(20, 25, 50)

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
			local glow = item.colors[3] or GLOW
			local c = G.fxColor(item.fx, glow)
			local skin = item.colors[1] or DARK
			local fish = S.model(item, { height = 3 })
			S.remove(fish, 4)
			local st = { look = dir, lure = nil, gape = 0, M = nil, P = nil }
			local lure = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = glow, neon = true, life = 3.8 })
			local line = S.part({ size = Vector3.new(0.12, 0.12, 1), color = glow, neon = true, transp = 0.3, life = 3.8 })
			local jaws = {}
			S.loop(function(dt, t)
				if not (fish.Parent and S.alive(rec) and u.alive) or t > 3.8 then
					return false
				end
				local cf = S.face(G.pos(u) + st.look * 3 + UP * (2.5 + math.sin(t * 2) * 0.3), st.look)
				S.place(fish, cf)
				local top = (cf * CFrame.new(0, 2, -1.2)).Position
				local lp = st.lure or (top + st.look * 1.2 + UP * 0.6)
				if lure.Parent then
					lure.CFrame = CFrame.new(lp)
					line.Size = Vector3.new(0.12, 0.12, math.max(0.2, (lp - top).Magnitude))
					line.CFrame = CFrame.lookAt((top + lp) / 2, lp)
				end
				return true
			end, 3.9)
			S.seq({
				-- buio degli abissi; l'esca parte verso il nemico
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 45)
					st.P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 15)
					st.e = e
					st.look = G.flatDir(G.pos(u), st.P)
					S.show("flash", G.pos(u), { c = DARK, r = 30 })
					S.show("smoke", G.pos(u) + UP, { c = DARK, n = 6 })
					S.say(fish, "BUIO...", glow, 0.7)
					local from = lure.Position
					S.anim(0.7, function(a)
						local to = (st.e and st.e.alive) and (G.pos(st.e) + UP * 2.5 + st.look * -1.5) or (st.P + UP * 3)
						st.lure = from:Lerp(to, S.ease.out(a)) + UP * math.sin(a * math.pi) * 3
					end, function()
						if st.e and st.e.alive then
							S.say(lure, "LUCINA...", glow, 0.7)
							S.status(st.e, "confuse", 1.2, 1, u)
						end
					end)
					S.warn(st.P, 4, 1.2, c)
				end },
				-- la boccona si apre davanti al pesce
				{ 1.0, function()
					if not (st.P and S.alive(rec)) then
						return
					end
					st.M = S.ground(G.pos(u) + st.look * 10)
					for i = 1, 2 do
						jaws[i] = S.part({ size = Vector3.new(5, 0.8, 3), color = skin, life = 2.6 })
					end
					for i = 3, 8 do
						jaws[i] = S.part({ shape = "Wedge", size = Vector3.new(0.4, 0.9, 0.5), color = Color3.new(1, 1, 1), life = 2.6 })
					end
					S.anim(0.3, function(a)
						st.gape = a
					end)
					S.loop(function(dt, t)
						if not (jaws[1].Parent and S.alive(rec)) or t > 2.5 then
							return false
						end
						local base = S.face(st.M + UP * 2.2, -st.look)
						local g = math.rad(55 * st.gape)
						local up = base * CFrame.new(0, 0, 1.5) * CFrame.Angles(g, 0, 0) * CFrame.new(0, 0.4, -1.5)
						local lo = base * CFrame.new(0, -1.2, 1.5) * CFrame.Angles(-g * 0.5, 0, 0) * CFrame.new(0, -0.4, -1.5)
						jaws[1].CFrame = up
						jaws[2].CFrame = lo
						for i = 3, 8 do
							local x = ((i - 3) % 3 - 1) * 1.5
							if i <= 5 then
								jaws[i].CFrame = up * CFrame.new(x, -0.8, -1) * CFrame.Angles(math.pi, 0, 0)
							else
								jaws[i].CFrame = lo * CFrame.new(x, 0.8, -1)
							end
						end
						return true
					end, 2.6)
					S.warn(st.M, 5, 1.2, c)
				end },
				-- ABBOCCATO: l'esca lo tira verso la bocca
				{ 1.45, function()
					local e = st.e
					if not (st.M and S.alive(rec) and u.alive and e and e.alive) then
						return
					end
					S.show("label", G.pos(e) + UP * 5, { tx = "ABBOCCATO!", c = glow, size = 1 })
					S.hitOne(u, e, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					local M = st.M
					S.anim(0.5, function(a, dt)
						if e.alive then
							local away = M - G.pos(e)
							away = Vector3.new(away.X, 0, away.Z)
							if away.Magnitude > 1.5 then
								G.pull(e, away.Unit * math.min(away.Magnitude, 30 * dt))
							end
							st.lure = G.pos(e) + UP * 2.5
						end
					end)
				end },
				-- GLOMP!
				{ 2.2, function()
					if not (st.M and S.alive(rec) and u.alive) then
						return
					end
					st.gape = 0
					st.lure = nil
					S.show("label", st.M + UP * 6, { tx = "GLOMP!", c = glow, size = 1.2 })
					S.shake(st.M, 0.8)
					S.hit(u, st.M, 5, 9 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
					S.warn(st.M, 5, 0.6, glow)
				end },
				-- PTUI!
				{ 2.8, function()
					if not (st.M and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.15, function(a)
						st.gape = a
					end)
					S.show("label", st.M + UP * 6, { tx = "PTUI!", c = skin, size = 1 })
					S.show("smoke", st.M + UP * 2, { c = Color3.fromRGB(170, 220, 255), n = 4 })
					S.hit(u, st.M, 5, 4 * k, { knock = 45, up = 14, fx = item.fx, bag = rec })
				end },
				{ 3.2, function()
					for i = 1, #jaws do
						S.fade(jaws[i], 0.4)
					end
					S.fade(lure, 0.4)
					S.fade(line, 0.4)
					if fish.Parent then
						S.fade(fish, 0.5)
					end
				end },
			})
		end,
	}
end
