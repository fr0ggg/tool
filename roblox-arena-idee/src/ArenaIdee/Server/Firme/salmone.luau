-- SALMONE (stella G, throw): il salmone parte come sempre, ma poi va CONTROCORRENTE. Da te al nemico
-- si stende per terra un fiumiciattolo azzurro e il salmone lo risale a balzi ("SPLASH! SPLASH!").
-- Arrivato sotto il nemico, dal terreno sale una cascata che lo spara in aria insieme al salmone;
-- poi il pesce si gira in volo e ricade di coda sul cerchio: "SCIAF!". Alla fine fa FLOP FLOP e sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 160, 255)
	local FOAM = Color3.fromRGB(225, 245, 255)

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
			S.base(u, item, { pos = typeof(spot) == "Vector3" and spot or S.front(u, 20) }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, WATER)
			local st = {}
			local fish = S.model(item, { height = 2.6 * math.clamp(item.size or 1, 0.8, 1.6) })
			S.remove(fish, 4.2)
			S.place(fish, CFrame.new(G.pos(u) + UP * 2))
			S.seq({
				-- il fiume: mira bloccata qui
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					local A = S.ground(G.pos(u))
					local P = e and S.ground(G.pos(e)) or S.ground(A + dir * 20)
					st.A, st.P = A, P
					local d = G.flatDir(A, P)
					local len = math.max(4, (P - A).Magnitude)
					S.part({ size = Vector3.new(3, 0.1, len), color = c, neon = true, transp = 0.45, life = 2.4,
						cf = S.face((A + P) / 2 + UP * 0.07, d) })
					S.warn(P, 4, 1.35, c)
					S.say(u.model, "CONTROCORRENTE!", c, 0.9)
				end },
				-- tre balzi lungo il fiume
				{ 0.4, function()
					local A, P = st.A, st.P
					if not (A and fish.Parent and S.alive(rec)) then
						return
					end
					local pts = { A, A:Lerp(P, 0.35), A:Lerp(P, 0.7), P }
					for i = 1, 3 do
						G.after((i - 1) * 0.36, function()
							if not (fish.Parent and S.alive(rec)) then
								return
							end
							S.fly(fish, pts[i] + UP * 0.5, pts[i + 1] + UP * 0.5, 0.34, 4, function()
								S.fx("pop", { c = FOAM, pos = pts[i + 1], r = 2 })
								if i < 3 then
									S.say(pts[i + 1] + UP * 3, "SPLASH!", FOAM, 0.4)
								end
							end, 0.5)
						end, "salmone")
					end
				end },
				-- la cascata lo spara in aria
				{ 1.6, function()
					local P = st.P
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.fx("geyser", { c = c, pos = P, r = 4 })
					S.show("label", P + UP * 6, { tx = "CASCATA!", c = c, size = 1.1 })
					S.hit(u, P, 4, 7 * k, { knock = 5, up = 45, fx = item.fx, bag = rec })
					if fish.Parent then
						S.fly(fish, P + UP * 0.5, P + UP * 14, 0.35, 0, nil, 1)
					end
					S.warn(P, 4.5, 0.7, c)
				end },
				-- ricade di coda
				{ 2.3, function()
					local P = st.P
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					if fish.Parent then
						S.fly(fish, P + UP * 14, P + UP * 0.8, 0.15, 0, nil, -1)
					end
					G.after(0.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "SCIAF!", c = FOAM, size = 1.3 })
						S.fx("blast", { c = c, pos = P, r = 4.5 })
						S.shake(P, 1)
						S.hit(u, P, 4.5, 8 * k, { knock = 35, fx = item.fx, bag = rec })
					end, "salmone")
				end },
				{ 3.1, function()
					if fish.Parent then
						S.say(fish, "FLOP FLOP", item.colors[1] or WATER, 0.8)
						S.spin(fish, 2, 0.6)
						S.fade(fish, 0.9)
					end
				end },
			})
		end,
	}
end
