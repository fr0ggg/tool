-- CORNAMUSA (stella H, aura): il lamento che rallenta chi ti sta attorno resta. In piu' la sacca sulla
-- tua spalla si gonfia come un pallone ("UUUH...") e attorno al nemico spuntano da terra tre canne
-- giganti, unite da fili di suono: e' una gabbia musicale. Le canne suonano a turno "HOOO!" e rallentano,
-- poi tutte insieme: "UUUAAAH!", un'onda che confonde e spinge via. La sacca si sgonfia: "PFFF".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CORD = Color3.fromRGB(255, 240, 180)

	local function pipes(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or Color3.fromRGB(200, 40, 40)
		local c2 = item.colors[2] or Color3.fromRGB(30, 90, 50)
		local c = G.fxColor(item.fx, Color3.fromRGB(200, 160, 255))
		local R = 7 * sz
		local H = 7 * sz
		local P = S.ground(G.pos(e))
		S.warn(P, R, 1, c)
		S.say(u.model, "UUUH...", c, 0.9)
		local st = { rise = 0, bag = 1, glow = 0 }
		local cane, tops, cords, spots = {}, {}, {}, {}
		for i = 1, 3 do
			local a = i * (2 * math.pi / 3)
			spots[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
			cane[i] = S.part({ shape = "Cylinder", size = Vector3.new(H, sz, sz), color = c2, mat = "Wood", life = 3.6 })
			tops[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4) * sz, color = c1, life = 3.6 })
			cords[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = CORD, neon = true, transp = 1, life = 3.6 })
		end
		local sack = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c1, mat = "Fabric", life = 3.6 })
		S.loop(function(dt, t)
			if not sack.Parent then
				return false
			end
			if u.alive and u.root then
				local s = 1.2 + 1.8 * st.bag
				sack.Size = Vector3.new(s, s, s)
				sack.CFrame = u.root.CFrame * CFrame.new(1.4, 1.6 + s * 0.3, 0.6)
			end
			for i = 1, 3 do
				local y = -H / 2 + H * st.rise
				local wob = (st.glow == i or st.glow == 4) and 0.25 * math.sin(t * 40) or 0
				cane[i].CFrame = CFrame.new(spots[i] + UP * y + Vector3.new(wob, 0, 0)) * CFrame.Angles(0, 0, math.pi / 2)
				tops[i].CFrame = CFrame.new(spots[i] + UP * (y + H / 2 + 0.5))
				local a, b = spots[i] + UP * 2.5, spots[i % 3 + 1] + UP * 2.5
				cords[i].Size = Vector3.new(0.25, 0.25, (b - a).Magnitude)
				cords[i].CFrame = CFrame.lookAt((a + b) / 2, b)
			end
			return t < 3.5
		end, 3.6)
		S.anim(0.5, function(a)
			st.rise = S.ease.back(a)
		end)
		G.after(0.6, function()
			for i = 1, 3 do
				if cords[i].Parent then
					cords[i].Transparency = 0.3
				end
			end
		end, "cornamusa fili")
		S.anim(1, function(a)
			st.bag = 1 + 0.8 * a
		end)
		-- tre note a turno
		for i = 1, 3 do
			G.after(1 + (i - 1) * 0.45, function()
				if not (u.alive and sack.Parent) then
					return
				end
				st.glow = i
				S.show("label", spots[i] + UP * (H + 2), { tx = "HOOO!", c = c, size = 0.8 + i * 0.1 })
				S.show("ring", P, { r = R, c = c })
				S.hit(u, P, R, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
			end, "cornamusa nota")
		end
		G.after(2.1, function()
			S.warn(P, R + 1, 0.6, c1)
		end, "cornamusa avviso")
		G.after(2.7, function()
			if not (u.alive and sack.Parent) then
				return
			end
			st.glow = 4
			S.show("label", P + UP * (H + 3), { tx = "UUUAAAH!", c = c1, size = 1.4 })
			S.fx("nova", { c = c, pos = P + UP, r = R + 1 })
			local _, list = S.hit(u, P, R + 1, 6 * k, { knock = 35, up = 10, fx = item.fx, bag = bag })
			for j = 1, #list do
				S.status(list[j].u, "confuse", 2)
			end
			S.say(sack, "PFFF", c1, 0.6)
			S.anim(0.5, function(a)
				st.bag = 1.8 * (1 - a)
				st.rise = 1 - a
			end)
		end, "cornamusa finale")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			pipes(ps, item)
		end,
	}
end
