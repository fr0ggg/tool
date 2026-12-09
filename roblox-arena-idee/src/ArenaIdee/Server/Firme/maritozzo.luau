-- MARITOZZO (stella K, throw): la brioche piena di panna in faccia resta. In piu' un MARITOZZO gigante
-- vola sopra il nemico facendo le capriole (cerchio d'avviso) e gli atterra in testa come un CAPPELLO
-- troppo grande: "CIAF!". La panna gli cola sugli occhi, lui gira a vuoto ("DOVE SONO?") e la brioche
-- lo segue ovunque. Poi salta via con un "PLOP!" e ricade li' vicino: "SPLAF!", ultimo schizzo di panna.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BUN = Color3.fromRGB(215, 160, 90)
	local CREAM = Color3.fromRGB(255, 252, 240)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local s = math.clamp(item.size or 1, 0.8, 1.4)
			local cB = item.colors[1] or BUN
			local cC = item.colors[2] or CREAM
			local c = G.fxColor(item.fx, cB)
			local fwd = dir or S.dir(u, rec.ps.aim)
			local lo = S.part({ shape = "Cylinder", size = Vector3.new(4.4, 2.4, 2.4) * s, color = cB, mat = "Sand", life = 3.6 })
			local hi = S.part({ shape = "Cylinder", size = Vector3.new(4.2, 2.2, 2.2) * s, color = cB, mat = "Sand", life = 3.6 })
			local cream = S.part({ shape = "Cylinder", size = Vector3.new(4.6, 1.8, 1.8) * s, color = cC, life = 3.6 })
			local st = { pos = G.pos(u) + fwd * 2 + UP * 3, flip = 0, open = 0.3, follow = nil }
			S.loop(function(dt, t)
				if not (S.alive(rec) and lo.Parent) then
					return false
				end
				if st.follow then
					if st.follow.alive then
						st.pos = G.pos(st.follow) + UP * 3.2 + Vector3.new(0, math.sin(t * 12) * 0.15, 0)
					else
						st.follow = nil
					end
				end
				local base = CFrame.lookAt(st.pos, st.pos + fwd) * CFrame.Angles(st.flip, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
				lo.CFrame = base
				cream.CFrame = base * CFrame.new(0, 0.9 * s, 0)
				hi.CFrame = base * CFrame.new(0, 1.0 * s, -1.1 * s) * CFrame.Angles(-st.open, 0, 0) * CFrame.new(0, 0.6 * s, 1.1 * s)
				return true
			end, 3.6)
			S.say(lo, "CAPPELLO?", cB, 0.7)
			local e, P
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					e = S.enemy(u, 55)
					P = S.ground(e and G.pos(e) or (G.pos(u) + fwd * 18))
					S.warn(P, 3.5, 0.8, c)
					local from = st.pos
					S.anim(0.8, function(a)
						st.pos = from:Lerp(P + UP * 3.2, a) + UP * (10 * 4 * a * (1 - a))
						st.flip = a * math.pi * 4
					end)
				end },
				{ 1.05, function()
					if not (S.alive(rec) and P) then
						return
					end
					st.flip = 0
					st.open = 0
					S.show("label", P + UP * 8, { tx = "CIAF!", c = cC, size = 1.3 })
					S.show("props", P + UP * 4, { c = cC, n = 10, mode = "ball", dur = 0.6 })
					if not u.alive then
						return
					end
					local list = S.targets(u.team, P, 3.5)
					S.hit(u, P, 3.5, 8 * k, { knock = 2, slow = 2, fx = item.fx, bag = rec })
					for i = 1, #list do
						if list[i].u and list[i].u.alive then
							S.status(list[i].u, "confuse", 1.5)
							if not st.follow then
								st.follow = list[i].u
							end
						end
					end
					S.say(P + UP * 6, "DOVE SONO?", cC, 1)
				end },
				{ 1.5, function()
					if st.follow then
						S.show("smoke", st.pos, { c = cC, n = 4 })
					end
				end },
				{ 2.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local now = st.pos
					st.follow = nil
					local Q = S.ground(now + G.flatDir(G.pos(u), now) * 3)
					S.say(lo, "PLOP!", cB, 0.5)
					S.warn(Q, 4, 0.65, c)
					st.open = 0.5
					S.anim(0.65, function(a)
						st.pos = now:Lerp(Q + UP * 1.3, a) + UP * (8 * 4 * a * (1 - a))
						st.flip = a * math.pi * 2
					end, function()
						st.flip = 0
						S.show("label", Q + UP * 6, { tx = "SPLAF!", c = cC, size = 1.2 })
						S.fx("poof", { c = cC, pos = Q + UP, r = 4 })
						if u.alive then
							S.hit(u, Q, 4, 5 * k, { knock = 18, up = 6, slow = 1.5, fx = item.fx, bag = rec })
						end
					end)
				end },
				{ 3.2, function()
					S.fade(lo, 0.4)
					S.fade(hi, 0.4)
					S.fade(cream, 0.4)
				end },
			})
		end,
	}
end
