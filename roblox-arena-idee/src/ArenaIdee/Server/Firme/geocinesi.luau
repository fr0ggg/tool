-- GEOCINESI (stella K, strike): la lunga crepa nel terreno davanti a te resta. In piu' sotto il nemico la
-- terra comincia a SCOPPIETTARE come una padella di popcorn (il cerchio marrone e' l'avviso): sassolini
-- saltano su e giu' sempre piu' veloci, "POP!" "POP POP!", e ogni scoppio pizzica. Alla fine "POPCORN DI
-- ROCCIA!": un macigno schizza fuori da sotto i suoi piedi, lo lancia in aria e si apre in tanti chicchi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = Color3.fromRGB(130, 110, 90)
	local DUST = Color3.fromRGB(190, 160, 120)
	local NP = 6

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[2] or ROCK
			local c = G.fxColor(item.fx, item.colors[1] or DUST)
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.3)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				S.warn(P, R, 1.6, c)
				S.fx("crater", { pos = P, r = R * 0.8 })
				S.say(P + UP * 4, "BLOB... BLOB...", c, 0.6)
				-- i sassolini che scoppiettano
				local peb = {}
				for i = 1, NP do
					local a = i * math.pi * 2 / NP + math.random() * 0.5
					local r = 1 + math.random() * (R - 1.8)
					local s = 0.6 + math.random() * 0.5
					peb[i] = {
						p = S.part({ shape = "Ball", size = Vector3.new(s, s * 0.8, s), color = cR, mat = "Slate", life = 2.2 }),
						at = P + Vector3.new(math.cos(a) * r, 0.3, math.sin(a) * r),
						ph = math.random() * 6,
					}
				end
				S.loop(function(dt, t)
					if not S.alive(rec) then
						return false
					end
					local f = 5 + 12 * math.min(1, t / 1.5)
					for i = 1, NP do
						local q = peb[i]
						if q.p.Parent then
							local h = math.abs(math.sin(t * f * 0.5 + q.ph)) * (1 + 2 * math.min(1, t / 1.5))
							q.p.CFrame = CFrame.new(q.at + UP * h) * CFrame.Angles(t * 7 + q.ph, t * 5, 0)
						end
					end
					return t < 1.6
				end, 1.7)
				local pops = { { 0.65, "POP!" }, { 0.95, "POP POP!" }, { 1.2, "POP POP POP!" } }
				for i = 1, #pops do
					G.after(pops[i][1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (4 + i), { tx = pops[i][2], c = c, size = 0.6 + 0.15 * i })
						S.show("props", P + UP * 0.5, { c = cR, n = 3 + i, mode = "cube" })
						S.hit(u, P, R, 2 * k, { knock = 3, up = 6, fx = item.fx, bag = rec })
					end, "geocinesi pop")
				end
				-- il macigno schizza fuori
				G.after(1.8, function()
					for i = 1, NP do
						S.remove(peb[i].p)
					end
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "POPCORN DI ROCCIA!", c = c, size = 1.3 })
					S.fx("quake", { big = true, pos = P, r = R })
					S.shake(P, 1)
					S.hit(u, P, R * 0.85, 12 * k, { knock = 10, up = 24, stun = 0.6, fx = item.fx, bag = rec })
					local rock = S.part({ shape = "Ball", size = Vector3.new(3.5, 3.2, 3.5), color = cR, mat = "Slate", life = 1.4, cf = CFrame.new(P - UP * 2) })
					S.anim(0.45, function(a)
						if rock.Parent then
							rock.CFrame = CFrame.new(P + UP * (-2 + 11 * S.ease.out(a))) * CFrame.Angles(a * 4, a * 3, 0)
						end
					end, function()
						if rock.Parent then
							S.show("props", rock.Position, { c = cR, n = 14, mode = "ball" })
							S.show("smoke", rock.Position, { c = DUST, n = 5 })
							S.remove(rock)
						end
					end)
				end, "geocinesi")
			end, "geocinesi")
		end,
	}
end
