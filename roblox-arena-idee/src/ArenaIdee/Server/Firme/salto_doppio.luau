-- SALTO DOPPIO (stella G, potere): il salto potenziato resta. In piu' le tue scarpe si sdoppiano: un paio
-- di scarpe da ginnastica fantasma parte da sola verso il nemico piu' vicino. Primo salto "HOP!" (cerchio
-- piccolo dove atterrano), poi a mezz'aria rimbalzano su una nuvoletta: "E HOP!" e ricadono a piedi uniti
-- sul nemico (cerchio grande) lasciando a terra due impronte di suola fumanti: "TUMP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 50, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function hop(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or RED)
		local sole = item.colors[2] or WHITE
		local shoes = {}
		for i = 1, 2 do
			shoes[i] = {
				top = S.part({ size = Vector3.new(1, 0.9, 2), color = c, transp = 0.25, life = 2.8 }),
				sole = S.part({ size = Vector3.new(1.1, 0.35, 2.2), color = sole, transp = 0.25, life = 2.8 }),
			}
		end
		local st = { pos = G.pos(u) + S.dir(u, ps.aim) * 2 - UP * 2.5, d = S.dir(u, ps.aim), tilt = 0 }
		S.loop(function()
			if not shoes[1].top.Parent then
				return false
			end
			local side = Vector3.new(-st.d.Z, 0, st.d.X)
			for i = 1, 2 do
				local cf = S.face(st.pos + side * (i == 1 and 0.7 or -0.7), st.d) * CFrame.Angles(st.tilt, 0, 0)
				shoes[i].sole.CFrame = cf
				shoes[i].top.CFrame = cf * CFrame.new(0, 0.6, 0.2)
			end
			return true
		end, 2.8)
		S.say(G.pos(u) + UP * 4, "SDOPPIO!", c, 0.5)
		local function jump(to, time, height, done)
			local from = st.pos
			st.d = G.flatDir(from, to).Magnitude > 0.1 and G.flatDir(from, to) or st.d
			S.anim(time, function(a)
				st.pos = from:Lerp(to, a) + UP * (height * 4 * a * (1 - a))
				st.tilt = math.sin(a * math.pi * 2) * 0.4
			end, done)
		end
		local mid, goal
		-- primo salto: a meta' strada
		G.after(0.15, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 40)
			local tp = S.ground(e and G.pos(e) or (G.pos(u) + st.d * 14))
			mid = S.ground(G.pos(u):Lerp(tp, 0.55))
			S.warn(mid, 3, 0.6, c)
			S.show("label", st.pos + UP * 3, { tx = "HOP!", c = c, size = 0.8 })
			jump(mid + UP * 0.2, 0.6, 5)
		end, "salto uno")
		G.after(0.75, function()
			if not (mid and u.alive) then
				return
			end
			S.fx("thud", { pos = mid, r = 3 })
			S.hit(u, mid, 3, 4 * k, { knock = 20, fx = item.fx, bag = bag })
			-- secondo salto: si blocca la mira sul nemico
			local e = S.enemy(u, 40)
			goal = S.ground(e and G.pos(e) or (mid + st.d * 8))
			S.warn(goal, 4.5, 0.8, c)
			jump(mid + G.flatDir(mid, goal) * 2 + UP * 6, 0.35, 1)
		end, "salto due")
		G.after(1.1, function()
			if not (goal and u.alive) then
				return
			end
			local cloud = S.part({ shape = "Ball", size = Vector3.new(3, 1.2, 3), cf = CFrame.new(st.pos - UP * 0.8), color = WHITE, transp = 0.2, life = 0.8 })
			S.fade(cloud, 0.6)
			S.show("label", st.pos + UP * 2, { tx = "E HOP!", c = WHITE })
			jump(goal + UP * 0.2, 0.45, 4)
		end, "salto nuvola")
		G.after(1.55, function()
			if not (goal and u.alive) then
				return
			end
			S.show("label", goal + UP * 5, { tx = "TUMP!", c = c, size = 1.3 })
			S.fx("crater", { pos = goal, r = 3 })
			S.shake(goal, 0.7)
			S.hit(u, goal, 4.5, 9 * k, { knock = 30, up = 20, stun = 0.6, fx = item.fx, bag = bag })
			local side = Vector3.new(-st.d.Z, 0, st.d.X)
			for i = 1, 2 do
				local pr = S.part({ size = Vector3.new(1.3, 0.08, 2.6), cf = S.face(goal + UP * 0.05 + side * (i == 1 and 0.8 or -0.8), st.d), color = Color3.fromRGB(40, 35, 35), life = 2.2 })
				S.fade(pr, 2)
			end
			S.show("smoke", goal, { c = Color3.fromRGB(200, 200, 200), n = 4 })
		end, "salto atterra")
		G.after(2.2, function()
			for i = 1, 2 do
				S.fade(shoes[i].top, 0.4)
				S.fade(shoes[i].sole, 0.4)
			end
		end, "salto via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			hop(ps, item)
		end,
	}
end
