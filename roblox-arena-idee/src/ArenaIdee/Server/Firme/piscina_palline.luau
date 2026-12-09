-- PISCINA DI PALLINE (stella M, trap): la vasca di palline che rallenta e confonde resta. In piu' sotto il
-- nemico si gonfia una piscina tonda col bordo morbido a strisce: le palline cominciano a girare in tondo
-- come un mulinello, "GLU... GLU...", e lui ci resta impantanato. Il mulinello accelera, il cerchio diventa
-- rosso e... "SPLOFF!": la vasca lo sputa in aria con tutte le palline, che ricadono a pioggia colorata.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BALLS = {
		Color3.fromRGB(235, 60, 60),
		Color3.fromRGB(250, 210, 50),
		Color3.fromRGB(60, 130, 235),
		Color3.fromRGB(80, 200, 100),
	}
	local NB = 14
	local R = 5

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or BALLS[1]
			local c2 = item.colors[2] or BALLS[2]
			local c = G.fxColor(item.fx, item.colors[3] or BALLS[3])
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 10))
				local L = 4.1
				local all = {}
				for i = 1, 8 do
					local a = i * math.pi / 4
					local cf = CFrame.new(P + Vector3.new(math.cos(a) * R, 0.7, math.sin(a) * R)) * CFrame.Angles(0, -a, 0)
					all[i] = S.part({ size = Vector3.new(1.2, 0.1, 4.2), cf = cf, color = (i % 2 == 0) and c1 or Color3.new(1, 1, 1), mat = "Fabric", life = L })
				end
				local balls = {}
				for i = 1, NB do
					local b = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = (i <= 3) and (i == 1 and c1 or c2) or BALLS[(i % 4) + 1], life = L })
					balls[i] = { p = b, a = i * 2 * math.pi / NB, r = 1 + (i % 4) * 1, free = false }
					all[#all + 1] = b
				end
				S.anim(0.3, function(a)
					for i = 1, 8 do
						all[i].Size = Vector3.new(1.2, 0.1 + 1.3 * S.ease.back(a), 4.2)
					end
				end)
				S.warn(P, R, 1, c)
				S.say(P + UP * 5, "TUFFO!", c1, 0.7)
				local st = { spd = 1.5 }
				S.loop(function(dt, t)
					if not (S.alive(rec) and all[1].Parent) then
						return false
					end
					for i = 1, NB do
						local b = balls[i]
						if not b.free and b.p.Parent then
							b.a = b.a + st.spd * dt * (1.6 - b.r * 0.2)
							b.p.CFrame = CFrame.new(P + Vector3.new(math.cos(b.a) * b.r, 0.6 + math.abs(math.sin(t * 6 + i)) * 0.6, math.sin(b.a) * b.r))
						end
					end
					return true
				end, L)
				S.anim(2, function(a)
					st.spd = 1.5 + a * 7
				end)
				S.seq({
					{ 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 4, { tx = "GLU... GLU...", c = c, size = 0.9 })
						local _, list = S.hit(u, P, R, 3 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "sticky", 1.4, 1, u)
						end
					end },
					{ 1.5, function()
						if S.alive(rec) then
							S.warn(P, R + 0.5, 0.7, Color3.fromRGB(255, 90, 90))
							S.say(P + UP * 6, "TRATTIENI IL FIATO...", c2, 0.7)
						end
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLOFF!", c = c1, size = 1.5 })
						S.show("confetti", P + UP * 2, { c = c1, c2 = c2, n = 16 })
						S.shake(P, 0.8)
						local _, list = S.hit(u, P, R + 0.5, 8 * k, { knock = 10, up = 32, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.5, 1, u)
						end
						-- la pioggia: tre palline ricadono nei cerchietti, le altre volano via
						for i = 1, NB do
							local b = balls[i]
							b.free = true
							local to
							if i <= 3 then
								local a = i * 2.1
								to = P + Vector3.new(math.cos(a) * 2.2, 0.5, math.sin(a) * 2.2)
								S.warn(S.ground(to), 2.5, 0.75, b.p.Color)
							else
								local a = b.a
								to = P + Vector3.new(math.cos(a) * 9, 0.5, math.sin(a) * 9)
							end
							S.fly(b.p, b.p.Position, to, 0.8, 14, function()
								if i <= 3 and S.alive(rec) and u.alive then
									S.show("label", to + UP * 2, { tx = "POC!", c = b.p.Color, size = 0.6 })
									S.hit(u, S.ground(to), 2.5, 2 * k, { knock = 6, fx = item.fx, bag = rec })
								end
								S.fade(b.p, 0.3)
							end)
						end
					end },
					{ 3.5, function()
						for i = 1, 8 do
							if all[i].Parent then
								S.fade(all[i], 0.4)
							end
						end
					end },
				})
			end, "piscina_palline")
		end,
	}
end
