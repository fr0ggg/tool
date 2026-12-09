-- HULA HOOP (stella H, aura): il cerchio che gira e travolge chi si avvicina resta. In piu' un secondo
-- cerchio ti scivola giu' dai fianchi e parte ROTOLANDO come una ruota verso il nemico (corsia a terra).
-- Arrivato salta: "HOP!" e gli cade attorno alla vita. Lo fa girare in tondo come una trottola
-- ("GIRA GIRA!"), poi "VIA!": lo scaglia lontano e rotola via da solo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 10

	local function hoop(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local c1 = item.colors[1] or Color3.fromRGB(255, 60, 180)
		local c2 = item.colors[2] or Color3.fromRGB(170, 255, 60)
		local c = G.fxColor(item.fx, c1)
		local r = 3 * sz
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.45, 0.45, 2 * math.pi * r / N + 0.15), color = (i % 2 == 0) and c2 or c1, life = 3.4 })
		end
		local st = { mode = "waist", pos = G.pos(u), d = S.dir(u, ps.aim), roll = 0, spin = 0, h = 0 }
		local function draw(base)
			for i = 1, N do
				segs[i].CFrame = base * CFrame.Angles(0, i * (2 * math.pi / N), 0) * CFrame.new(r, 0, 0)
			end
		end
		S.loop(function(dt, t)
			if not segs[1].Parent then
				return false
			end
			st.spin = st.spin + dt * 14
			if st.mode == "waist" then
				local p = u.alive and G.pos(u) or st.pos
				draw(CFrame.new(p) * CFrame.Angles(0.25 * math.sin(st.spin), st.spin, 0))
			elseif st.mode == "roll" then
				local base = CFrame.lookAt(st.pos + UP * (r + st.h), st.pos + UP * (r + st.h) + st.d)
				draw(base * CFrame.Angles(st.roll, 0, 0) * CFrame.Angles(0, 0, math.pi / 2))
			else
				local p = st.pos
				if st.v and st.v.alive then
					p = G.pos(st.v)
				end
				draw(CFrame.new(p + UP * st.h) * CFrame.Angles(0.3 * math.sin(st.spin * 0.7), st.spin, 0))
			end
			return t < 3.3
		end, 3.4)
		S.seq({
			{ 0.3, function()
				if not (u.alive and segs[1].Parent) then
					return
				end
				local e = S.enemy(u, 45)
				local from = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (from + st.d * 15))
				local d = G.flatDir(from, P)
				if d.Magnitude > 0.1 then
					st.d = d
				end
				st.P = P
				st.pos = from
				st.mode = "roll"
				local len = (P - from).Magnitude
				S.part({ size = Vector3.new(1.6, 0.1, len), color = c, neon = true, transp = 0.55, life = 1.1,
					cf = S.face(from + st.d * (len / 2) + UP * 0.08, st.d) })
				S.warn(P, 4 * sz, 1.1, c)
				S.anim(0.7, function(a)
					st.pos = from:Lerp(P, a)
					st.roll = -a * len / r
				end)
			end },
			{ 1.0, function()
				if not (st.P and segs[1].Parent) then
					return
				end
				S.show("label", st.P + UP * 6, { tx = "HOP!", c = c2, size = 1 })
				S.anim(0.4, function(a)
					st.h = 5 * 4 * a * (1 - a)
					if a > 0.5 and st.mode == "roll" then
						st.mode = "spin"
					end
				end, function()
					st.h = 2.5
				end)
			end },
			{ 1.4, function()
				if not (st.P and u.alive and segs[1].Parent) then
					return
				end
				local _, list = S.hit(u, st.P, 4 * sz, 6 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
				st.v = list[1] and list[1].u
				S.say(st.v and st.v.model or st.P, st.v and "GIRA GIRA!" or "OPS!", c, 1)
				if not st.v then
					return
				end
				local P = st.P
				for i = 1, 3 do
					G.after(i * 0.3, function()
						local v = st.v
						if not (v and v.alive and segs[1].Parent) then
							return
						end
						local a = i * 2.1
						local goal = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3
						local off = goal - G.pos(v)
						G.pull(v, Vector3.new(off.X, 0, off.Z))
						S.hitOne(u, v, 3 * k, { knock = 0, fx = item.fx, bag = bag })
					end, "hula giro")
				end
			end },
			{ 2.6, function()
				local v = st.v
				if v and v.alive and u.alive and segs[1].Parent then
					S.show("label", G.pos(v) + UP * 5, { tx = "VIA!", c = c2, size = 1.3 })
					S.hitOne(u, v, 7 * k, { knock = 60, up = 30, fx = item.fx, bag = bag })
					st.pos = G.pos(v)
				end
				st.v = nil
				st.h = 0
				for i = 1, N do
					S.fade(segs[i], 0.6)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			hoop(ps, item)
		end,
	}
end
