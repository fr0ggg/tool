-- SCARAFAGGIO (stella F, potere): la corazza normale resta (indistruttibile!). In piu' da sotto i tuoi
-- piedi sguscia uno scarafaggio grosso come un gatto, corre a zig zag verso il nemico... e poi fa la cosa
-- piu' terribile di tutte: APRE LE ALI E VOLA! ("BZZZZ!"). Cerchio sotto il nemico, lo scarafaggio gli
-- plana in faccia: chi lo prende urla "AAAH! VOLA!", gira in tondo dal panico e si becca due zampettate.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(105, 55, 25)
	local WING = Color3.fromRGB(150, 85, 40)

	local function roach(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local bag = { item = item }
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or BROWN)
		local start = S.ground(G.pos(u))
		local m = S.model(item, { height = 1.4 })
		S.remove(m, 4.5)
		local wings = {}
		for i = 1, 2 do
			wings[i] = S.part({ size = Vector3.new(0.8, 0.08, 1.5), color = item.colors[2] or WING, mat = "Glass", transp = 0.15, life = 4.5 })
		end
		local st = { pos = start + UP * 0.4, dir = S.dir(u, ps.aim), wing = 0, flap = false, done = false }
		S.say(u.model, "INDISTRUTTIBILE!", c, 0.8)
		S.show("sparkle", u, { c = c, n = 6 })
		-- ali attaccate al corpo, che si aprono e sbattono
		S.loop(function(dt, tt)
			if st.done or not m.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.dir)
			S.place(m, cf)
			local ang = st.wing
			if st.flap then
				ang = ang + math.sin(tt * 60) * 0.35
			end
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				wings[i].CFrame = cf * CFrame.new(s * 0.2, 0.7, 0.3) * CFrame.Angles(0, 0, s * ang) * CFrame.new(s * 0.4, 0, 0)
			end
			return true
		end, 4.5)
		G.after(0.25, function()
			if not u.alive then
				st.done = true
				return
			end
			local t = S.enemy(u, 45)
			local at = S.ground(t and G.pos(t) or S.front(u, 16, ps.aim))
			local dir = G.flatDir(start, at)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local mid = S.ground(start:Lerp(at, 0.55))
			S.warn(at, 4, 1.2, c)
			-- corsa a zig zag
			S.anim(0.7, function(a)
				local p = start:Lerp(mid, a) + side * math.sin(a * math.pi * 4) * 1.5
				st.pos = S.ground(p) + UP * 0.4
				st.dir = (dir + side * math.cos(a * math.pi * 4) * 0.8).Unit
			end, function()
				-- ALI APERTE: vola in faccia al nemico
				S.say(m, "BZZZZ!", c, 0.8)
				st.wing = 1.1
				st.flap = true
				st.dir = dir
				local from = st.pos
				S.anim(0.5, function(a)
					st.pos = from:Lerp(at + UP * 3.5, a) + UP * (3 * 4 * a * (1 - a))
				end, function()
					if not u.alive then
						st.done = true
						return
					end
					local _, list = S.hit(u, at, 4, 9 * k, { knock = 12, fx = item.fx, bag = bag })
					local foe = list[1] and list[1].u
					for i = 1, #list do
						local o = list[i].u
						S.show("label", G.pos(o) + UP * 5, { tx = "AAAH! VOLA!", c = Color3.fromRGB(255, 240, 120) })
						S.status(o, "confuse", 1.5, 1, u)
						S.show("glyphs", o, { tx = "!", c = c, n = 4, mode = "burst", dur = 1 })
					end
					-- resta attaccato alla faccia: zampettate, poi scappa via
					S.anim(0.9, function(a)
						if foe and foe.alive then
							st.pos = G.pos(foe) + UP * 1.6 + G.flatDir(at, start) * 1.2
							st.dir = G.flatDir(st.pos, G.pos(foe))
						end
					end, function()
						if foe and foe.alive and u.alive then
							S.hitOne(u, foe, 4 * k, { knock = 20, fx = item.fx, bag = bag })
							S.show("label", G.pos(foe) + UP * 4, { tx = "ZAMPETTE!", c = c, size = 0.8 })
						end
						st.flap = false
						st.wing = 0
						local p0 = S.ground(st.pos)
						local p1 = S.ground(p0 + side * 8)
						S.anim(0.6, function(a)
							st.pos = p0:Lerp(p1, a) + UP * 0.4
							st.dir = side
						end, function()
							st.done = true
							S.fx("poof", { c = c, pos = p1 + UP, r = 2 })
							S.remove(m)
							S.remove(wings[1])
							S.remove(wings[2])
						end)
					end)
				end)
			end)
		end, "scarafaggio")
	end

	return {
		route = "power",
		onUse = function(ps, item)
			roach(ps, item)
		end,
	}
end
