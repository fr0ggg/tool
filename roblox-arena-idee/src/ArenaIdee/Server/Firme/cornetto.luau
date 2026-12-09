-- CORNETTO (stella G, potere): la cura della colazione resta. In piu' davanti a te un cornetto gigante mette
-- fuori quattro zampette e corre DI LATO come un granchio fino al nemico: "CLIC CLAC!". Si gira, apre le due
-- punte come chele e pizzica (il cerchio davanti e' l'avviso): "PIZZICO!", due volte. Poi lo afferra con
-- tutte e due le punte, "OPLA'!", lo lancia per aria... e si sbriciola contento in una pioggia di briciole.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(225, 165, 80)
	local CREAM = Color3.fromRGB(255, 235, 170)
	local EYE = Color3.fromRGB(30, 25, 25)

	local function crab(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or DOUGH
		local c2 = item.colors[2] or CREAM
		local fxc = G.fxColor(item.fx, c2)
		local e = S.enemy(u, 40)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local body = S.part({ shape = "Ball", size = Vector3.new(4.6, 2.6, 2.8), color = c, mat = "Sand", life = L })
		local horns, tips, legs, eyes = {}, {}, {}, {}
		for i = 1, 2 do
			horns[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.8, 1.8), color = c, mat = "Sand", life = L })
			tips[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.1, 1.6), color = c2, mat = "Sand", life = L })
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = EYE, life = L })
		end
		for i = 1, 4 do
			legs[i] = S.part({ size = Vector3.new(0.3, 1.6, 0.3), color = c2, life = L })
		end
		-- pos = dove sta, face = dove guarda, pinch = chele chiuse (0..1), lift = chele alzate, walk = passo
		local st = { pos = S.ground(G.pos(u) + d * 3), face = sd, pinch = 0, lift = 0, walk = 0, go = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			st.walk = st.walk + dt * 18 * st.go
			local F = CFrame.lookAt(st.pos + UP * 2.4, st.pos + UP * 2.4 + st.face)
			body.CFrame = F
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local open = 1 - st.pinch
				horns[i].CFrame = F * CFrame.new(s * 2.3, st.lift * 0.8, -0.6) * CFrame.Angles(0, -s * 0.6, 0)
				tips[i].CFrame = F * CFrame.new(s * (0.5 + 1.4 * open), st.lift * 2, -2.2)
				eyes[i].CFrame = F * CFrame.new(s * 0.7, 1.2, -1.2)
			end
			for i = 1, 4 do
				local s = (i <= 2) and -1 or 1
				local z = (i % 2 == 0) and 0.7 or -0.7
				local sw = math.sin(st.walk + i * 1.6) * 0.5
				legs[i].CFrame = F * CFrame.new(s * 1.4, -1.6, z) * CFrame.Angles(sw, 0, s * 0.4)
			end
			return u.alive
		end, L)
		S.say(body, "CLIC CLAC!", c, 0.6)
		local from = st.pos
		local F0 = S.ground(P - d * 3.5)
		st.go = 1
		S.anim(0.7, function(a)
			st.pos = from:Lerp(F0, a)
		end)
		local front = P
		S.seq({
			{ 0.3, function()
				S.say(body, "DI LATO! DI LATO!", c2, 0.5)
			end },
			{ 0.7, function()
				st.go = 0
				local f0 = st.face
				S.anim(0.2, function(a)
					st.face = f0:Lerp(d, a).Unit
				end)
				front = S.ground(F0 + d * 3)
				S.warn(front, 4, 0.6, fxc)
			end },
			{ 1.3, function()
				S.anim(0.12, function(a)
					st.pinch = a
				end, function()
					S.anim(0.2, function(a)
						st.pinch = 1 - a
					end)
				end)
				if not u.alive then
					return
				end
				S.show("label", front + UP * 5, { tx = "PIZZICO!", c = c2, size = 1 })
				S.hit(u, front, 4, 4 * k, { knock = 2, stun = 0.35, fx = item.fx, bag = bag })
				S.warn(front, 4, 0.55, fxc)
			end },
			{ 1.85, function()
				S.anim(0.12, function(a)
					st.pinch = a
				end)
				if not u.alive then
					return
				end
				S.show("label", front + UP * 5, { tx = "PIZZICO!", c = c2, size = 1.1 })
				S.hit(u, front, 4, 4 * k, { knock = 2, stun = 0.35, fx = item.fx, bag = bag })
				S.say(body, "OPLA'!", c, 0.6)
				S.warn(front, 4.5, 0.6, fxc)
			end },
			{ 2.45, function()
				S.anim(0.25, function(a)
					st.lift = S.ease.back(a)
				end)
				if not u.alive then
					return
				end
				S.show("label", front + UP * 7, { tx = "IN ALTO!", c = c, size = 1.2 })
				S.hit(u, front, 4.5, 7 * k, { knock = 10, up = 34, fx = item.fx, bag = bag })
			end },
			{ 2.95, function()
				S.fx("poof", { c = c2, pos = st.pos + UP * 2, r = 3 })
				S.show("props", st.pos + UP * 2, { c = c, c2 = c2, n = 12, mode = "cube", size = 0.35 })
				S.say(st.pos + UP * 4, "BRICIOLE!", c2, 0.6)
				local all = { body, horns[1], horns[2], tips[1], tips[2], eyes[1], eyes[2], legs[1], legs[2], legs[3], legs[4] }
				for i = 1, #all do
					S.fade(all[i], 0.3)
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
			-- breve attesa: il tempo di trovare il nemico davanti
			G.after(0.2, function()
				crab(ps, item)
			end, "cornetto")
		end,
	}
end
