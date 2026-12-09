-- CASA STREGATA (stella H, aura): i fantasmi che confondono chi ti sta vicino restano. In piu' alle spalle
-- del nemico sorge la casa stregata con davanti un portone viola: cigola e si spalanca, "ENTRA...
-- ENTRA...", e un vento gelido lo risucchia verso la soglia (cerchio d'avviso). "SBAM!": il portone
-- sbatte e la casa trema tutta... finche' il malcapitato non viene sparato in aria dal camino, confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(150, 70, 220)
	local WOOD = Color3.fromRGB(60, 40, 50)

	local function haunt(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or PURPLE)
		local st = {}
		S.seq({
			-- la casa sorge dietro al nemico
			{ 0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.5 then
					d = S.dir(u, ps.aim)
				end
				local Dp = S.ground(P + d * 4.5)
				local Hc = S.ground(Dp + d * 6)
				st.P, st.d, st.Dp, st.Hc = P, d, Dp, Hc
				local house = S.model(item, { height = 13 })
				st.house = house
				S.remove(house, 3.6)
				S.fx("uproot", { pos = Hc, r = 6 })
				S.anim(0.4, function(a)
					if house.Parent then
						S.place(house, S.face(Hc - UP * 13 * (1 - S.ease.out(a)), -d))
					end
				end)
				-- il portone: due stipiti, l'architrave e l'anta
				local cf = S.face(Dp, -d)
				local side = Vector3.new(-d.Z, 0, d.X)
				local posts = {
					S.part({ size = Vector3.new(0.5, 4.6, 0.5), color = WOOD, cf = CFrame.new(Dp + side * 1.4 + UP * 2.3), life = 3.6 }),
					S.part({ size = Vector3.new(0.5, 4.6, 0.5), color = WOOD, cf = CFrame.new(Dp - side * 1.4 + UP * 2.3), life = 3.6 }),
					S.part({ size = Vector3.new(3.3, 0.5, 0.6), color = WOOD, cf = cf * CFrame.new(0, 4.6, 0), life = 3.6 }),
					S.part({ size = Vector3.new(2.3, 4.1, 0.1), color = c, neon = true, transp = 0.4, cf = cf * CFrame.new(0, 2.05, 0.15), life = 3.6 }),
				}
				st.posts = posts
				local anchor = S.part({ size = Vector3.new(0.2, 0.2, 0.2), transp = 1, cf = cf * CFrame.new(0, 2.05, 0), life = 3.6 })
				st.anchor = anchor
				st.door = S.lid(anchor, { size = Vector3.new(2.4, 4.1, 0.25), pos = Vector3.new(0, 0, 0), hinge = Vector3.new(-1.2, 0, 0), axis = "y", color = WOOD, mat = "WoodPlanks" })
			end },
			-- il portone cigola e si spalanca: risucchio
			{ 0.7, function()
				if not (u.alive and st.door) then
					return
				end
				st.door:open(0.4, 110)
				S.say(st.anchor, "ENTRA... ENTRA...", c, 1)
				S.warn(st.Dp, 6, 1.1, c)
				S.show("glyphs", st.Dp + UP * 2, { tx = "~", mode = "orbit", r = 3, n = 6, c = c, dur = 1.1 })
				S.loop(function(dt, t)
					if not u.alive then
						return false
					end
					local list = S.targets(u.team, st.Dp, 9)
					for i = 1, #list do
						local o = list[i].u
						local to = G.flatDir(G.pos(o), st.Dp)
						if to.Magnitude > 0.5 then
							G.pull(o, to * 6 * dt)
						end
					end
					return t < 1.05
				end, 1.1)
			end },
			-- SBAM! il portone sbatte
			{ 1.8, function()
				if not (u.alive and st.door) then
					return
				end
				st.door:close(0.12)
				S.show("label", st.Dp + UP * 6, { tx = "SBAM!", c = c, size = 1.2 })
				S.shake(st.Dp, 0.6)
				S.hit(u, st.Dp, 6, 6 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
				S.warn(st.Dp, 6, 0.75, c)
				local house = st.house
				S.anim(0.7, function(a)
					if house and house.Parent then
						S.place(house, S.face(st.Hc, -st.d) * CFrame.Angles(0, 0, math.sin(a * 40) * 0.04))
					end
				end)
			end },
			-- sparato fuori dal camino
			{ 2.55, function()
				if not u.alive then
					return
				end
				local top = st.Hc + UP * 14
				S.show("smoke", top, { c = c, n = 12, r = 3 })
				S.show("label", top + UP * 2, { tx = "PUFF!", c = c, size = 1 })
				local n, list = S.hit(u, st.Dp, 6, 5 * k, { knock = 10, up = 30, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 2)
				end
				S.show("glyphs", top, { tx = "?", mode = "burst", n = 6, c = c })
			end },
			{ 3, function()
				if st.house and st.house.Parent then
					S.fade(st.house, 0.5)
				end
				for i = 1, #(st.posts or {}) do
					S.fade(st.posts[i], 0.5)
				end
				if st.door then
					S.fade(st.door.part, 0.5)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			haunt(ps, item)
		end,
	}
end
