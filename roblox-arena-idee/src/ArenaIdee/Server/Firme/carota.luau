-- CAROTA (stella C, arma da lancio): i lanci normali restano. Al primo lancio e poi ogni quarto la
-- carota vola ad arco e si pianta per terra vicino al nemico ("TUNK!"), col ciuffo che trema. Di lato
-- si apre una tana: un coniglio mette fuori la testa e annusa ("SNIF SNIF?"), e a terra si accende la
-- sua corsia, dalla tana alla carota e oltre. Poi parte a balzi lunghissimi e travolge chi trova;
-- quando passa sulla carota la sgranocchia ("CRUNCH!") e va ancora piu' forte, fino a tuffarsi in
-- un'altra tana in fondo ("POP!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local DIRT = Color3.fromRGB(110, 75, 45)
	local HOLE = Color3.fromRGB(35, 25, 18)
	local FUR = Color3.fromRGB(240, 235, 230)

	local function holeAt(pos)
		local h = S.part({ size = Vector3.new(0.15, 3.2, 3.2), shape = "Cylinder", color = HOLE, life = 4,
			cf = CFrame.new(pos + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
		S.show("props", pos, { mode = "ball", c = DIRT, n = 6, r = 3, size = 0.5 })
		return h
	end

	local function bunny(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or ORANGE)
		local dir = S.dir(u, ps.aim)
		local me = G.pos(u)
		local p = S.aim(u, ps.aim, 28)
		local flat = Vector3.new(p.X - me.X, 0, p.Z - me.Z)
		if flat.Magnitude < 8 then
			p = me + dir * 12
		end
		local spot = S.ground(p)
		item.ready = math.max(item.ready or 0, G.now() + 2)

		-- la carota vola e si pianta
		local carrot = S.model(item, { height = 2.2 })
		local from = u.root.Position + UP * 1.5 + dir
		S.anim(0.5, function(a)
			if carrot.Parent then
				local q = from:Lerp(spot + UP * 0.8, a) + UP * (7 * 4 * a * (1 - a))
				S.place(carrot, S.face(q, dir) * CFrame.Angles((1 - a) * math.pi / 2 + a * 0.25, 0, 0))
			end
		end, function()
			S.say(spot + UP * 2, "TUNK!", c, 0.6)
			S.fx("thud", { pos = spot, r = 2 })
			-- il ciuffo trema
			S.anim(0.6, function(a)
				if carrot.Parent then
					S.place(carrot, S.face(spot + UP * 0.8, dir) * CFrame.Angles(0.25, 0, math.sin(a * 40) * 0.15 * (1 - a)))
				end
			end)
		end)

		-- la tana di lato, la corsia del coniglio
		local side = Vector3.new(-dir.Z, 0, dir.X)
		if math.random() < 0.5 then
			side = -side
		end
		local start = S.ground(spot + side * 11)
		local lane = G.flatDir(start, spot)
		local finish = S.ground(spot + lane * 11)
		local rabbit = nil
		local h1, h2 = nil, nil

		S.seq({
			{ 0.5, function()
				if not u.alive then
					return
				end
				h1 = holeAt(start)
				rabbit = S.prop("quad", "rabbit", { FUR, Color3.fromRGB(255, 170, 190) }, 2.4)
				S.anim(0.35, function(a)
					if rabbit.Parent then
						S.place(rabbit, S.face(start + UP * (-2.4 + 2.4 * S.ease.back(a)), lane))
					end
				end)
				S.say(rabbit, "SNIF SNIF?", FUR, 0.9)
				for i = 0, 5 do
					S.warn(S.ground(start + lane * (i * 4.4)), 2.4, 0.85, c)
				end
			end },
			{ 1.4, function()
				if not (u.alive and rabbit and rabbit.Parent) then
					if rabbit then
						S.remove(rabbit)
					end
					return
				end
				local total = (finish - start).Magnitude
				local atCarrot = (spot - start).Magnitude / total
				local seen1, seen2 = {}, {}
				local ate = false
				local prev = start + UP
				S.anim(1.0, function(a)
					if not rabbit.Parent then
						return
					end
					local hop = math.abs(math.sin(a * math.pi * 4)) * 3
					local q = start:Lerp(finish, a) + UP * (hop + 0.3)
					S.place(rabbit, S.face(q, lane) * CFrame.Angles(math.sin(a * math.pi * 8) * 0.25, 0, 0))
					if not u.alive then
						return
					end
					if not ate and a >= atCarrot then
						ate = true
						if carrot.Parent then
							S.remove(carrot)
						end
						S.show("label", spot + UP * 3, { tx = "CRUNCH!", c = c })
						S.show("props", spot, { mode = "wedge", c = c, n = 6, r = 3, size = 0.4 })
					end
					if ate then
						S.sweep(u, prev, q, 2, 8 * k, { knock = 50, fx = item.fx, bag = w }, seen2)
					else
						S.sweep(u, prev, q, 2, 5 * k, { knock = 30, bag = w }, seen1)
					end
					prev = q
				end, function()
					if not rabbit.Parent then
						return
					end
					h2 = holeAt(finish)
					S.anim(0.3, function(a)
						if rabbit.Parent then
							S.place(rabbit, S.face(finish + UP * (0.3 - 2.8 * a), lane) * CFrame.Angles(-a, 0, 0))
						end
					end, function()
						S.remove(rabbit)
						S.say(finish + UP * 2, "POP!", FUR, 0.6)
						S.fx("poof", { pos = finish, r = 2.5, c = DIRT })
					end)
				end)
			end },
			{ 3.3, function()
				if carrot.Parent then
					S.fade(carrot, 0.4)
				end
				if h1 and h1.Parent then
					S.fade(h1, 0.5)
				end
				if h2 and h2.Parent then
					S.fade(h2, 0.5)
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return bunny(ps, item, w)
		end,
	}
end
