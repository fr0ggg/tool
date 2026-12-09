-- FOLGORITE (stella I, lancio): il vetro del fulmine rimbalza come sempre. In piu' sotto il nemico la
-- sabbia si scalda in un cerchio dorato che sfrigola "FRZZZ..." (l'avviso); un fulmine ci cade dentro e
-- la sabbia fusa schizza su in una corona di canne di vetro storte che lo intrappolano: "VETRIFICATO!".
-- Le canne ronzano, si incrinano e poi si frantumano tutte insieme in schegge luccicanti: "CRASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 195, 130)
	local GLASS = Color3.fromRGB(200, 225, 210)
	local ELEC = Color3.fromRGB(255, 245, 140)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or ELEC)
			local sand = item.colors[2] or SAND
			local st = {}
			S.seq({
				-- la sabbia si scalda sotto il nemico
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					local P = S.ground(e and G.pos(e) or spot)
					st.P = P
					st.disc = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 8, 8), color = sand, neon = true, transp = 0.5, life = 2.6,
						cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
					S.warn(P, 4, 0.7, c)
					S.say(P + UP * 4, "FRZZZ...", sand, 0.7)
					S.show("smoke", P + UP, { c = sand, n = 5, r = 3 })
				end },
				-- il fulmine e la corona di canne di vetro
				{ 0.95, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					local P = st.P
					S.fx("bolt", { big = true, c = c, from = P + UP * 30, to = P })
					S.flash(P, c, 6)
					S.show("label", P + UP * 6, { tx = "VETRIFICATO!", c = GLASS, size = 1.1 })
					local tubes = {}
					for i = 1, 6 do
						local a = i * math.pi / 3
						local o = Vector3.new(math.cos(a), 0, math.sin(a))
						local h = 3.5 + (i % 3) * 0.8
						local root = P + o * 2.6
						local lean = 0.25 + (i % 2) * 0.15
						local v = UP * math.cos(lean) - o * math.sin(lean) -- storta verso il centro
						local tube = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.7, 0.7), color = GLASS, mat = "Glass", transp = 0.25, life = 2.2 })
						tubes[i] = tube
						S.anim(0.2, function(t)
							if tube.Parent then
								local len = math.max(h * S.ease.out(t), 0.2)
								local m = root + v * (len / 2)
								tube.Size = Vector3.new(len, 0.7, 0.7)
								tube.CFrame = CFrame.lookAt(m, m + v) * CFrame.Angles(0, math.pi / 2, 0)
							end
						end)
					end
					st.tubes = tubes
					local _, list = S.hit(u, P, 3.6, 6 * k, { knock = 0, stun = 0.4, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.2)
					end
					if st.disc then
						S.fade(st.disc, 0.6)
					end
				end },
				{ 1.3, function()
					if st.P and S.alive(rec) then
						S.warn(st.P, 4.5, 0.6, c)
						S.say(st.P + UP * 7, "ZIIING...", GLASS, 0.6)
					end
				end },
				-- CRASH: le canne si frantumano
				{ 1.9, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					local P = st.P
					S.show("label", P + UP * 6, { tx = "CRASH!", c = GLASS, size = 1.3 })
					S.show("sparkle", P + UP * 2, { c = GLASS, n = 14 })
					for i = 1, #(st.tubes or {}) do
						local t = st.tubes[i]
						if t.Parent then
							local a = i * math.pi / 3
							S.fly(t, t.Position, S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 8) + UP * 0.3, 0.4, 3, nil, 1)
							S.remove(t, 0.45)
						end
					end
					S.hit(u, P, 4.5, 7 * k, { knock = 30, up = 8, fx = item.fx, bag = rec })
				end },
			})
		end,
	}
end
