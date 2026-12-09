-- GIOCO (stella T, throw): giochiamo! la palla rimbalza da un nemico all'altro, come sempre. In piu' attorno al
-- nemico si gioca alle SEDIE MUSICALI: spuntano quattro seggioline colorate in cerchio e tre amichetti tondi
-- ci girano attorno saltellando, "LA LA LA LA!". La musica si interrompe: "SEDIE!", tutti corrono a
-- sedersi... e la quarta sedia, rimasta libera, scatta verso il centro e lo prende alle ginocchia (il cerchio
-- e' l'avviso): "SIEDITI TU!". Lo fa girare come una giostrina, "GIRA GIRA!", e poi lo sbalza in alto
-- con una molla: "HOP!". Gli amichetti applaudono: "HAI VINTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 60, 60)
	local YELLOW = Color3.fromRGB(255, 210, 50)
	local BLUE = Color3.fromRGB(60, 120, 230)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local R = 5.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cols = { item.colors[1] or RED, item.colors[2] or YELLOW, item.colors[3] or BLUE }
				local c = G.fxColor(item.fx, cols[2])
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local base = math.atan2(d.Z, d.X)
				local L = 3.8
				local chairs, kids = {}, {}
				for i = 1, 4 do
					local cc = cols[(i - 1) % 3 + 1]
					chairs[i] = {
						a = base + (i - 1) * math.pi / 2,
						pos = nil,
						seat = S.part({ size = Vector3.new(2, 0.4, 2), color = cc, life = L }),
						back = S.part({ size = Vector3.new(2, 2, 0.4), color = cc, life = L }),
						legs = S.part({ size = Vector3.new(0.5, 1.6, 0.5), color = cc, life = L }),
					}
				end
				for i = 1, 3 do
					kids[i] = {
						body = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = cols[i], life = L }),
						eye = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = BLACK, life = L }),
						pos = nil,
					}
				end
				-- run: angolo dei bambini che girano; spin: giro della sedia al centro; y: salita delle sedie
				local st = { run = 0, runSpd = 3, spin = 0, y = -3, hop = 0 }
				S.loop(function(dt, t)
					if not chairs[1].seat.Parent then
						return false
					end
					st.run = st.run + st.runSpd * dt
					for i = 1, 4 do
						local ch = chairs[i]
						local ring = P + Vector3.new(math.cos(ch.a), 0, math.sin(ch.a)) * R
						local p = ch.pos or ring
						local yaw = (i == 4 and ch.pos) and st.spin or 0
						local F = CFrame.lookAt(p, p + (P - ring)) * CFrame.Angles(0, yaw, 0)
						F = F + UP * (st.y + ((i == 4) and st.hop or 0))
						ch.legs.CFrame = F * CFrame.new(0, 0.8, 0)
						ch.seat.CFrame = F * CFrame.new(0, 1.8, 0)
						ch.back.CFrame = F * CFrame.new(0, 2.9, 0.8)
					end
					for i = 1, 3 do
						local kd = kids[i]
						local an = st.run + i * math.pi * 2 / 3
						local p = kd.pos or (P + Vector3.new(math.cos(an), 0, math.sin(an)) * (R + 2.2))
						local hop = kd.pos and 0 or math.abs(math.sin(t * 10 + i)) * 0.8
						local C = CFrame.lookAt(p + UP * (1 + hop), P + UP * (1 + hop))
						kd.body.CFrame = C
						kd.eye.CFrame = C * CFrame.new(0, 0.3, -0.85)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = -3 * (1 - S.ease.out(a))
				end)
				S.say(kids[1].body, "LA LA LA LA!", cols[2], 0.9)
				S.show("glyphs", P + UP * 4, { tx = "LA", c = cols[3], n = 6, mode = "orbit", r = R })
				S.seq({
					{ 0.75, function()
						S.warn(P, 3.8, 0.75, c)
					end },
					{ 1.0, function()
						S.show("label", P + UP * 7, { tx = "SEDIE!", c = cols[1], size = 1.2 })
						st.runSpd = 0
						for i = 1, 3 do
							local kd = kids[i]
							local ch = chairs[i]
							local from = kd.body.Position - UP
							local to = P + Vector3.new(math.cos(ch.a), 0, math.sin(ch.a)) * R + UP * 2.2
							S.anim(0.3, function(a)
								kd.pos = from:Lerp(to, a) + UP * (1.5 * 4 * a * (1 - a))
							end)
						end
						-- la sedia libera scatta al centro
						local ch = chairs[4]
						local from = P + Vector3.new(math.cos(ch.a), 0, math.sin(ch.a)) * R
						S.anim(0.5, function(a)
							ch.pos = from:Lerp(P, S.ease.inOut(a))
						end)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(chairs[4].back, "SIEDITI TU!", cols[1], 0.7)
						S.hit(u, P, 3.8, 6 * k, { knock = 2, stun = 0.6, fx = item.fx, bag = rec })
						S.anim(0.7, function(a)
							st.spin = a * math.pi * 6
						end)
						S.show("label", P + UP * 6, { tx = "GIRA GIRA!", c = cols[3], size = 1 })
					end },
					{ 1.75, function()
						S.warn(P, 3.5, 0.65, c)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.hop = 3 * math.sin(a * math.pi)
						end)
						S.show("label", P + UP * 7, { tx = "HOP!", c = cols[2], size = 1.3 })
						S.hit(u, P, 3.5, 7 * k, { knock = 10, up = 32, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.say(kids[2].body, "HAI VINTO!", cols[2], 0.8)
						S.show("confetti", P + UP * 5, { n = 20 })
					end },
					{ 3.3, function()
						for i = 1, 4 do
							S.fade(chairs[i].seat, 0.4)
							S.fade(chairs[i].back, 0.4)
							S.fade(chairs[i].legs, 0.4)
						end
						for i = 1, 3 do
							S.fade(kids[i].body, 0.4)
							S.fade(kids[i].eye, 0.4)
						end
					end },
				})
			end, "gioco")
		end,
	}
end
