-- IDROVOLANTE (stella J, strike): sul prato si stende una striscia d'acqua che passa dal nemico (e' la
-- corsia d'avviso). L'idrovolante ammara sui suoi galleggianti e la percorre a pelo d'acqua per fare il
-- pieno ("SI FA IL PIENO!"), schizzando e travolgendo chi ci sta sopra. Poi riprende quota, fa
-- inversione e torna sopra il nemico (cerchio blu): apre la pancia e scarica TUTTO quello che ha
-- pescato insieme all'acqua, uno stivale vecchio, una paperella e un pesce compresi: "CARICO IN ARRIVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(50, 150, 235)
	local FOAM = Color3.fromRGB(230, 248, 255)
	local YELLOW = Color3.fromRGB(255, 205, 40)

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
			local c = G.fxColor(item.fx, WATER)
			local cP = item.colors[1] or YELLOW
			local st = {}
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 18))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					st.d = d
					st.L0 = S.ground(P - d * 12)
					st.L1 = S.ground(P + d * 7)
					local mid = (st.L0 + st.L1) / 2
					st.lane = S.part({ size = Vector3.new(4, 0.15, 19), color = c, mat = "Glass", transp = 0.3, life = 1.8, shadow = false, cf = S.face(mid + UP * 0.08, d) })
					S.warn(P, 3, 0.75, c)
					local ok, m = pcall(S.model, item, { height = 4 })
					if not (ok and m) then
						return
					end
					st.m = m
					S.remove(m, 4)
					local sky = st.L0 - d * 14 + UP * 14
					S.anim(0.7, function(a)
						if m.Parent then
							local p = sky:Lerp(st.L0 + UP * 1.2, S.ease.out(a))
							S.place(m, S.face(p, d) * CFrame.Angles(-0.3 * (1 - a), 0, 0))
						end
					end)
				end },
				{ 0.95, function()
					if not (S.alive(rec) and u.alive and st.m and st.m.Parent) then
						return
					end
					S.say(st.m, "SI FA IL PIENO!", cP, 0.9)
					local seen = {}
					local prev = st.L0
					local nextSpray = 0
					S.anim(0.6, function(a, dt)
						local p = st.L0:Lerp(st.L1, a)
						if st.m.Parent then
							S.place(st.m, S.face(p + UP * 1.2, st.d))
						end
						if u.alive then
							S.sweep(u, prev, p, 2.2, 4 * k, { knock = 18, slow = 1, fx = item.fx, bag = rec }, seen)
						end
						prev = p
						nextSpray = nextSpray - dt
						if nextSpray <= 0 then
							nextSpray = 0.08
							S.part({ shape = "Ball", size = Vector3.new(1.6, 0.8, 1.6), color = FOAM, transp = 0.3, life = 0.6, cf = CFrame.new(p + UP * 0.3) })
						end
					end)
				end },
				{ 1.6, function()
					if not (S.alive(rec) and u.alive and st.m and st.m.Parent) then
						return
					end
					local tgt = S.enemy(u, 60)
					st.T = tgt and S.ground(G.pos(tgt)) or st.L1
					S.warn(st.T, 4.5, 0.85, c)
					S.fade(st.lane, 0.3)
					local p0 = S.cf(st.m).Position
					local top = st.T + UP * 11
					S.anim(0.75, function(a)
						if st.m.Parent then
							local p = p0:Lerp(top, a) + st.d * math.sin(a * math.pi) * 8 + UP * math.sin(a * math.pi) * 4
							local look = st.d * (1 - 2 * a)
							if look.Magnitude < 0.1 then
								look = Vector3.new(-st.d.Z, 0, st.d.X)
							end
							S.place(st.m, S.face(p, look) * CFrame.Angles(0.4 * math.sin(a * math.pi), 0, math.sin(a * math.pi) * 0.8))
						end
					end)
				end },
				{ 2.4, function()
					if not (S.alive(rec) and u.alive and st.T) then
						return
					end
					local T = st.T
					S.say(T + UP * 13, "CARICO IN ARRIVO!", cP, 0.8)
					local water = S.part({ shape = "Cylinder", size = Vector3.new(2, 3.5, 3.5), color = c, mat = "Glass", transp = 0.3, life = 1,
						cf = CFrame.new(T + UP * 9) * CFrame.Angles(0, 0, math.pi / 2) })
					S.anim(0.25, function(a)
						if water.Parent then
							water.Size = Vector3.new(2 + 7 * a, 3.5, 3.5)
							water.CFrame = CFrame.new(T + UP * (9 - 4 * a)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end)
					local junk = {
						{ "shoe", "boot", Color3.fromRGB(90, 70, 50) },
						{ "toy", "duck", YELLOW },
					}
					for i = 1, #junk do
						local ok, pr = pcall(S.prop, junk[i][1], junk[i][2], { junk[i][3] }, 1.3)
						if ok and pr then
							S.remove(pr, 1.6)
							local land = T + Vector3.new(i * 1.6 - 2.4, 0.5, 0.8)
							S.fly(pr, T + UP * 9, land, 0.3, 0, function()
								S.fade(pr, 0.6)
							end, 1)
						end
					end
					local fish = S.part({ size = Vector3.new(0.5, 0.8, 1.8), color = Color3.fromRGB(150, 170, 190), mat = "Foil", life = 1.4, cf = CFrame.new(T + UP * 9) })
					S.fly(fish, T + UP * 9, T + Vector3.new(0, 0.4, -1.2), 0.3, 0, nil, 2)
					G.after(0.25, function()
						if not (u.alive and S.alive(rec)) then
							return
						end
						S.show("label", T + UP * 6, { tx = "SPLASH!", c = FOAM, size = 1.3 })
						S.fx("geyser", { c = c, pos = T, r = 4.5 })
						S.hit(u, T, 4.5, 9 * k, { knock = 16, up = 12, slow = 1.5, fx = item.fx, bag = rec })
						S.fade(water, 0.4)
					end, "idrovolante carico")
				end },
				{ 3.1, function()
					if st.m and st.m.Parent then
						local p0 = S.cf(st.m).Position
						S.anim(0.6, function(a)
							if st.m.Parent then
								S.place(st.m, S.face(p0 + st.d * 25 * a + UP * 8 * a, st.d))
							end
						end, function()
							S.fade(st.m, 0.3)
						end)
					end
				end },
			})
		end,
	}
end
