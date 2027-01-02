-- IMPERMEABILE (stella L, buff): tutto ti scivola addosso e meta' dei colpi torna indietro, come sempre. In
-- piu' sopra di te si forma una nuvoletta che piove: "TUTTO MI SCIVOLA!". I goccioloni ti rimbalzano sul
-- cappuccio e volano ad arco fino al nemico, dove si allarga una pozzanghera. Poi dal cielo plana un
-- IMPERMEABILE GIALLO vuoto, col cappuccio, e salta nella pozzanghera: "SPLASH!" e un altro salto, "CIAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 210, 40)
	local GREY = Color3.fromRGB(120, 125, 140)
	local DARK = Color3.fromRGB(40, 45, 60)

	local function rain(ps, item)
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
		local c1 = item.colors[1] or YELLOW
		local water = G.fxColor(item.fx, Color3.fromRGB(90, 170, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local cloud = S.prop("cloud", "rain", { GREY, Color3.fromRGB(160, 165, 180) }, 3)
		S.remove(cloud, 3.4)
		S.loop(function()
			if not cloud.Parent then
				return false
			end
			if u.alive and u.root then
				S.place(cloud, CFrame.new(u.root.Position + UP * 7))
			end
			return true
		end, 3)
		S.say(u.root, "TUTTO MI SCIVOLA!", c1, 1.2)
		S.warn(P, 4.5 * sz, 1.9, water)
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = water, transp = 0.3, life = 3.6 })
		local pr = { r = 1 }
		for i = 1, 4 do
			G.after(0.15 * i, function()
				if not (u.alive and u.root) then
					return
				end
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = water, transp = 0.2, life = 1 })
				local A = u.root.Position + UP * 6
				local H = u.root.Position + UP * 2.5
				local B = P + side * ((i - 2.5) * 1.2) + UP * 0.4
				S.anim(0.7, function(a)
					if a < 0.3 then
						drop.CFrame = CFrame.new(A:Lerp(H, a / 0.3))
					else
						local b = (a - 0.3) / 0.7
						drop.CFrame = CFrame.new(H:Lerp(B, b) + UP * (6 * 4 * b * (1 - b)))
					end
				end, function()
					drop:Destroy()
					pr.r = math.min(9 * sz, pr.r + 2 * sz)
					puddle.Size = Vector3.new(0.2, pr.r, pr.r)
				end)
			end, "impermeabile goccia")
		end
		-- l'impermeabile vuoto che plana e salta
		local st = { y = 16, sway = 0, flap = 0 }
		local coat = {}
		local function mk(shape, size, color)
			local p = S.part({ shape = shape, size = size * sz, color = color, mat = "SmoothPlastic", life = 3.6 })
			coat[#coat + 1] = p
			return p
		end
		local body = mk(nil, Vector3.new(3.4, 3.8, 1.8), c1)
		local hood = mk("Ball", Vector3.new(2.6, 2.6, 2.6), c1)
		local hole = mk("Ball", Vector3.new(1.5, 1.6, 0.6), DARK)
		local sl = mk(nil, Vector3.new(1, 3, 1), c1)
		local sr = mk(nil, Vector3.new(1, 3, 1), c1)
		local F = CFrame.lookAt(P, P - d)
		S.loop(function()
			if not body.Parent then
				return false
			end
			local cf = CFrame.new(P + UP * (2.8 * sz + st.y) + side * st.sway) * (F - F.Position) * CFrame.Angles(0, 0, st.sway * 0.08)
			body.CFrame = cf
			hood.CFrame = cf * CFrame.new(0, 2.6 * sz, 0)
			hole.CFrame = cf * CFrame.new(0, 2.5 * sz, -1.05 * sz)
			sl.CFrame = cf * CFrame.new(-2 * sz, 1.4 * sz, 0) * CFrame.Angles(0, 0, -0.3 - st.flap) * CFrame.new(0, -1.4 * sz, 0)
			sr.CFrame = cf * CFrame.new(2 * sz, 1.4 * sz, 0) * CFrame.Angles(0, 0, 0.3 + st.flap) * CFrame.new(0, -1.4 * sz, 0)
			return true
		end, 3.6)
		S.anim(1.9, function(a)
			local b = math.clamp((a - 0.5) / 0.5, 0, 1)
			st.y = 16 * (1 - b * b)
			st.sway = math.sin(a * math.pi * 4) * 2.5 * (1 - b)
			st.flap = 0.6 + 0.4 * math.sin(a * 20)
		end)
		S.seq({
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "SPLASH!", c = water, size = 1.3 })
				S.fx("geyser", { c = water, pos = P, r = 4 * sz })
				S.show("props", P + UP, { c = water, n = 8, mode = "ball" })
				S.hit(u, P, 4.5 * sz, 8 * k, { knock = 10, up = 10, slow = 2, fx = item.fx, bag = bag })
				S.warn(P, 4.5 * sz, 0.7, water)
				S.anim(0.7, function(a)
					st.y = 5 * 4 * a * (1 - a)
					st.flap = 1.2 * (1 - a)
				end)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "CIAF!", c = c1, size = 1.2 })
				S.fx("geyser", { c = water, pos = P, r = 5 * sz })
				S.hit(u, P, 4.5 * sz, 6 * k, { knock = 15, up = 30, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				for i = 1, #coat do
					if coat[i].Parent then
						S.fade(coat[i], 0.4)
					end
				end
				if puddle.Parent then
					S.fade(puddle, 0.5)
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
			rain(ps, item)
		end,
	}
end
