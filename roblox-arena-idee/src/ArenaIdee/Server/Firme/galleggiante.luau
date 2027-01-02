-- GALLEGGIANTE (stella I, trappola): i galleggianti-mina sparsi per terra restano. In piu' tre galleggianti
-- rossi e bianchi saltellano attorno al nemico e fra loro sale l'acqua come in una vasca (cerchio azzurro =
-- avviso): "PLIN... PLON...". Chi e' dentro va a galla e resta sospeso come un tappo, con un cappellino da
-- galleggiante in testa ("A GALLA!"). Poi "GLU GLU GLU": l'acqua si scarica e lui ricade di botto, "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 45, 45)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local WATER = Color3.fromRGB(70, 170, 235)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, WATER)
			local red = item.colors[1] or RED
			local R = 5.5 * math.clamp(item.size or 1, 0.8, 1.4)
			local C
			local bob, cork, level = {}, {}, -0.5
			local pool
			local caps = {}
			S.seq({
				-- i tre galleggianti saltano attorno al nemico
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 45)
					C = S.ground(e and G.pos(e) or S.ground(spot))
					for i = 1, 3 do
						local a = i * math.pi * 2 / 3
						local spotI = C + Vector3.new(math.cos(a), 0, math.sin(a)) * R
						bob[i] = { spot = spotI }
						bob[i].ball = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = red, life = 3.6 })
						bob[i].tip = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.35, 0.35), color = WHITE, life = 3.6, transp = 1 })
						S.fly(bob[i].ball, G.pos(u) + UP * 2, spotI + UP * 0.8, 0.45, 5)
					end
					pool = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = c, mat = "Glass", transp = 0.45, life = 3.6,
						cf = CFrame.new(C - UP) * CFrame.Angles(0, 0, math.pi / 2) })
					-- dondolano a pelo d'acqua
					S.loop(function(dt, t)
						if not (pool.Parent and S.alive(rec)) then
							return false
						end
						if t > 0.47 then
							local speed = (level > 2) and 9 or 4
							for i = 1, 3 do
								local b = bob[i]
								local p = b.spot + UP * (math.max(0.8, level + 0.5) + math.sin(t * speed + i) * 0.25)
								b.ball.CFrame = CFrame.new(p)
								b.tip.Transparency = 0
								b.tip.CFrame = CFrame.new(p + UP * 1.1) * CFrame.Angles(0, 0, math.pi / 2)
							end
							pool.CFrame = CFrame.new(C + UP * level) * CFrame.Angles(0, 0, math.pi / 2)
						end
						return t < 3.3
					end, 3.4)
				end },
				-- l'acqua sale
				{ 0.7, function()
					if not (C and S.alive(rec)) then
						return
					end
					S.warn(C, R, 1, c)
					S.show("ring", C + UP * 0.3, { c = c, r = R, dur = 1 })
					S.say(C + UP * 5, "PLIN... PLON...", WHITE, 0.9)
					S.anim(0.9, function(a)
						level = -0.5 + 3.5 * a
					end)
				end },
				-- A GALLA: chi e' dentro resta sospeso come un tappo
				{ 1.7, function()
					if not (C and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", C + UP * 7, { tx = "A GALLA!", c = c, size = 1.2 })
					local _, list = S.hit(u, C, R, 5 * k, { knock = 0, up = 30, fx = item.fx, bag = rec })
					for i = 1, #list do
						local t = list[i].u
						S.status(t, "lift", 1.2, 1, u)
						if #caps < 2 then
							caps[#caps + 1] = { t = t, p = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = red, life = 1.5 }) }
						end
					end
					S.loop(function(dt, tt)
						for i = 1, #caps do
							local cp = caps[i]
							if cp.p.Parent and cp.t.alive then
								cp.p.CFrame = CFrame.new(G.pos(cp.t) + UP * (3.2 + math.sin(tt * 8) * 0.2))
							end
						end
						return tt < 1.3
					end, 1.4)
				end },
				-- GLU GLU: l'acqua si scarica
				{ 2.4, function()
					if not (C and S.alive(rec)) then
						return
					end
					S.say(C + UP * 5, "GLU GLU GLU", c, 0.6)
					S.warn(C, R, 0.6, WHITE)
					S.anim(0.6, function(a)
						level = 3 - 3.5 * a
					end)
				end },
				{ 3.0, function()
					if not (C and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", C + UP * 5, { tx = "PLOF!", c = WHITE, size = 1.3 })
					S.show("props", C + UP, { mode = "ball", c = c, c2 = WHITE, n = 10, size = 0.5 })
					local _, list = S.hit(u, C, R, 7 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = rec })
					for i = 1, #list do
						G.knock(list[i].u, Vector3.new(0, -60, 0))
					end
					for i = 1, 3 do
						if bob[i] and bob[i].ball.Parent then
							S.fade(bob[i].ball, 0.4)
							S.fade(bob[i].tip, 0.4)
						end
					end
					if pool and pool.Parent then
						S.fade(pool, 0.4)
					end
					for i = 1, #caps do
						S.fade(caps[i].p, 0.3)
					end
				end },
			})
		end,
	}
end
