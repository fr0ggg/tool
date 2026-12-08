-- LUNA (stella B): la luna sale alle tue spalle e la gravita' cala: i nemici vicini si staccano
-- da terra e fluttuano lenti come astronauti, poi ricadono con un tonfo. Dalla luna cadono tre
-- stelline (ognuna col suo avviso) e alla fine un raggio d'argento li addormenta: "ZZZ".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 225, 255)
	local NIGHT = Color3.fromRGB(70, 80, 170)
	local STAR = Color3.fromRGB(255, 245, 170)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local H = 6 * sz
		local R = math.clamp(16 * math.sqrt(sz), 12, 24)
		local c = G.fxColor(item.fx, SILVER)
		local moon = S.model(item, { height = H })
		rec.model = moon
		local home = G.pos(u)
		local center = S.ground(home + dir * 10)
		local low = home - dir * 6 - UP * H
		local high = home - dir * 4 + UP * 16
		S.place(moon, CFrame.new(low))
		local st = { rock = 0 }
		-- la luna sale e poi dondola come una culla
		S.loop(function(dt, t)
			if not (S.alive(rec) and moon.Parent) then
				return false
			end
			if st.free then
				return true
			end
			local a = math.min(1, t / 1.3)
			local p = low:Lerp(high, S.ease.out(a)) + UP * math.sin(t * 1.4) * 0.5
			S.place(moon, S.face(p, dir) * CFrame.Angles(0, 0, math.sin(t * 2.2) * 0.15 * st.rock))
			return true
		end, 9)
		S.show("tint", home, { c = NIGHT, dur = 1 })
		S.seq({
			{ 1.0, function()
				if moon.Parent then
					S.say(moon, "SHHH... GRAVITA' GIU'!", SILVER, 1.4)
					S.show("glyphs", moon, { tx = "*", c = STAR, mode = "spin", dur = 1.5 })
				end
			end },
			-- 1) gravita' bassa: avviso, poi chi c'e' dentro galleggia (niente danni, solo fluttuare)
			{ 1.2, function()
				if S.alive(rec) then
					S.warn(center, R, 0.7, c)
					S.show("ring", center, { c = c, r = R, dur = 0.7 })
				end
			end },
			{ 1.9, function()
				if not S.alive(rec) then
					return
				end
				local floaters = G.targets(u.team, center, R)
				for i = 1, #floaters do
					local t = floaters[i].u
					S.status(t, "lift", 1.6, 1, u)
					S.status(t, "slow", 3, 0.5, u)
					G.knock(t, UP * 28)
					S.show("glyphs", t, { tx = "?", c = SILVER, mode = "rise", dur = 1.2 })
					if t.model and i <= 3 then
						S.say(t.model, "FLUTTUO!", SILVER, 1)
					end
				end
				-- 2) ricadono: avviso dove sono, poi il tonfo
				S.seq({
					{ 1.0, function()
						for i = 1, #floaters do
							local t = floaters[i].u
							if t.alive then
								local g = S.ground(G.pos(t))
								S.warn(g, 3, 0.6, c)
								S.seq({
									{ 0.6, function()
										if S.alive(rec) then
											S.fx("thud", { pos = g, r = 3 })
											S.hit(u, g + UP, 3, 5 * k, { fx = item.fx, knock = 10, bag = rec })
										end
									end },
								})
							end
						end
					end },
				})
			end },
		})

		-- 3) tre stelline cadenti sui nemici
		for i = 1, 3 do
			S.seq({
				{ 3.2 + i * 0.45, function()
					if not (S.alive(rec) and moon.Parent and u.alive) then
						return
					end
					local list = G.targets(u.team, G.pos(u), 40)
					local t = list[((i - 1) % math.max(1, #list)) + 1]
					local land = t and S.ground(G.pos(t.u)) or S.ground(center + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 5)
					S.warn(land, 3, 0.7, STAR)
					local from = S.cf(moon).Position + UP * H * 0.5
					local star = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = STAR, neon = true, life = 2 })
					S.fly(star, from, land + UP * 0.5, 0.7, 4, function()
						S.remove(star)
						if S.alive(rec) then
							S.fx("pop", { pos = land + UP, r = 3, c = STAR })
							S.hit(u, land + UP, 3, 5 * k, { fx = item.fx, knock = 8, bag = rec })
						end
					end, 2)
				end },
			})
		end

		-- 4) ninna nanna: la luna dondola, poi il raggio d'argento che addormenta
		S.seq({
			{ 5.3, function()
				if not (S.alive(rec) and moon.Parent and u.alive) then
					return
				end
				st.rock = 1
				S.say(moon, "NINNA NANNA...", SILVER, 1.2)
				local list = G.targets(u.team, G.pos(u), 40)
				for i = 1, math.min(3, #list) do
					local t = list[i].u
					local g = S.ground(G.pos(t))
					S.warn(g, 3.5, 0.8, SILVER)
					S.seq({
						{ 0.8, function()
							if not (S.alive(rec) and moon.Parent) then
								return
							end
							local from = S.cf(moon).Position + UP * H * 0.5
							S.fx("line", { big = true, from = from, to = g + UP, c = SILVER, w = 1 })
							S.fx("beamhit", { pos = g + UP, c = SILVER })
							local _, hitList = S.hit(u, g + UP, 3.5, 9 * k, { fx = item.fx, knock = 0, bag = rec })
							for j = 1, #hitList do
								local v = hitList[j].u
								S.status(v, "sleep", 2.5, 1, u)
								S.show("glyphs", v, { tx = "ZZZ", c = SILVER, mode = "rise", dur = 2.2 })
							end
						end },
					})
				end
			end },
			-- 5) sbadiglio e tramonto
			{ 7.0, function()
				if moon.Parent then
					st.free = true
					S.say(moon, "BUONANOTTE!", SILVER, 1)
					local p0 = S.cf(moon).Position
					S.fly(moon, p0, p0 - UP * (H + 18), 1.0, 0)
					S.fade(moon, 1.0)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 8.5
			rec.expires = G.now() + 8.5
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
