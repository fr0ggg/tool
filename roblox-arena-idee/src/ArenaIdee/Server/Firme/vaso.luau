-- VASO (stella J, throw): lanci il vaso di ceramica sul nemico (cerchio dove cade)... "BOING!": non si rompe!
-- Rimbalza come una palla di gomma, ricade poco piu' in la' (secondo cerchio) e lo ribecca, "BOING!".
-- Poi atterra in piedi, intero, e si vanta: "VISTO? INFRANGIBILE!". Un attimo di silenzio, "tic"... si
-- crepa e scoppia in una pioggia di cocci, "CRASH!", che stordisce chi c'e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local BLUE = Color3.fromRGB(50, 90, 190)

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
			local k = S.mul(item)
			local cA = item.colors[1] or WHITE
			local cB = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, cB)
			local st = {}
			local function vase()
				local ok, m = pcall(S.model, item, { height = 2.6 })
				if ok and m then
					return m
				end
				return S.part({ shape = "Ball", size = Vector3.new(2, 2.6, 2), color = cA })
			end
			local function bounce(from, to, time, arc, r, dmg, label, done)
				S.fly(st.v, from, to + UP * 1.3, time, arc, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", to + UP * 5, { tx = label, c = cB, size = 1.1 })
					S.fx("thud", { pos = to, r = r })
					if dmg > 0 then
						S.hit(u, to, r, dmg * k, { knock = 10, stun = 0.4, fx = item.fx, bag = rec })
					end
					if done then
						done()
					end
				end, 1)
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					local P1 = S.ground(e and G.pos(e) or spot)
					local d = G.flatDir(G.pos(u), P1)
					if d.Magnitude < 0.1 then
						d = dir
					end
					st.v = vase()
					S.remove(st.v, 4)
					local P2 = S.ground(P1 + d * 4.5)
					local P3 = S.ground(P2 + d * 2.5)
					S.say(u.model, "OCCHIO AL VASO!", cB, 0.7)
					S.warn(P1, 3, 0.8, c)
					bounce(G.pos(u) + UP * 3, P1, 0.8, 9, 3, 6, "BOING!", function()
						S.warn(P2, 3, 0.6, c)
						bounce(P1 + UP * 1.3, P2, 0.6, 6, 3, 5, "BOING!", function()
							-- l'ultimo saltello va a piazzarsi vicino al nemico, se e' li' intorno
							if e and e.alive and (S.ground(G.pos(e)) - P2).Magnitude < 9 then
								P3 = S.ground(G.pos(e))
							end
							bounce(P2 + UP * 1.3, P3, 0.35, 2, 3, 0, "TOC.", function()
								st.P = P3
								S.say(st.v, "VISTO? INFRANGIBILE!", cA, 0.9)
								S.warn(P3, 4, 0.9, c)
								local base = S.cf(st.v)
								S.anim(0.6, function(a)
									if st.v.Parent then
										S.place(st.v, base * CFrame.Angles(math.sin(a * 30) * 0.08 * a, 0, math.sin(a * 24) * 0.06))
									end
								end)
							end)
						end)
					end)
				end },
				{ 2.5, function()
					if st.P then
						S.show("label", st.P + UP * 3.5, { tx = "tic", c = cA, size = 0.6 })
					end
				end },
				{ 2.85, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					local P = st.P
					S.show("label", P + UP * 6, { tx = "CRASH!", c = c, size = 1.5 })
					S.fx("pop", { c = cA, pos = P + UP * 1.3, r = 4 })
					S.shake(P, 0.6)
					S.hit(u, P, 4, 8 * k, { knock = 20, stun = 0.8, fx = item.fx, bag = rec })
					if st.v and st.v.Parent then
						st.v:Destroy()
					end
					-- i cocci volano tutt'intorno
					for i = 1, 6 do
						local a = i * math.pi / 3
						local shard = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.9, 0.8), color = (i % 2 == 0) and cB or cA, life = 1.4 })
						local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 5) + UP * 0.2
						S.fly(shard, P + UP * 1.3, to, 0.5, 3, function()
							S.fade(shard, 0.6)
						end, 2)
					end
				end },
			})
		end,
	}
end
