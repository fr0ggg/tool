-- PALUDE (stella H, aura): attorno a te il terreno diventa palude puzzolente come sempre, ma sotto il
-- nemico si apre anche una pozza di melma con un cerchio di canne che spuntano ("BLUB... BLUB...").
-- La melma lo risucchia fino alle ginocchia ("SPROFONDA!") e lo rallenta; poi dal fondo sale una
-- bollona verde di gas che si gonfia sempre di piu' e scoppia con un ruttone: "BUUURP!", lo lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MUD = Color3.fromRGB(70, 75, 35)
	local REED = Color3.fromRGB(110, 130, 50)
	local CAT = Color3.fromRGB(110, 70, 40)
	local GAS = Color3.fromRGB(150, 210, 70)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GAS)
		local R = 4.5
		local P, pool
		local reeds = {}
		S.seq({
			-- la pozza e le canne
			{ 0.15, function()
				local e = S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), color = item.colors[2] or MUD, mat = "Mud", life = 3.4,
					cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
				for i = 1, 6 do
					local ang = i * math.pi / 3
					local B = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (R + 0.5))
					local stick = S.part({ size = Vector3.new(0.3, 4, 0.3), color = REED, mat = "Grass", life = 3.4 })
					local tip = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.6, 0.6), color = CAT, mat = "Fabric", life = 3.4 })
					reeds[i] = { s = stick, t = tip, b = B, ang = ang }
					S.anim(0.4 + i * 0.04, function(a)
						if stick.Parent then
							local h = 4 * S.ease.back(a)
							stick.CFrame = CFrame.new(B + UP * (h - 2))
							tip.CFrame = CFrame.new(B + UP * (h + 0.3)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end)
				end
				S.say(P + UP * 5, "BLUB... BLUB...", c, 0.9)
				S.warn(P, R, 0.7, c)
			end },
			-- la melma risucchia
			{ 0.85, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 5, { tx = "SPROFONDA!", c = MUD, size = 1 })
				local _, list = S.hit(u, P, R, 5 * k, { knock = 0, slow = 2.5, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1, 1, u)
				end
				S.show("smoke", P, { c = MUD, n = 6, r = 3 })
			end },
			-- la bolla di gas si gonfia
			{ 1.25, function()
				if not (u.alive and P) then
					return
				end
				local bub = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Glass", transp = 0.4, life = 1.2 })
				S.anim(0.7, function(a)
					if bub.Parent then
						local s = 1 + 6 * a
						bub.Size = Vector3.new(s, s, s)
						bub.CFrame = CFrame.new(P + UP * (s * 0.4))
					end
				end, function()
					S.remove(bub)
				end)
				S.say(P + UP * 7, "GLU GLU GLU...", c, 0.7)
				S.warn(P, R, 0.7, c)
			end },
			-- BUUURP
			{ 1.95, function()
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 7, { tx = "BUUURP!", c = c, size = 1.5 })
				S.show("smoke", P + UP * 2, { c = c, n = 10, r = 5 })
				S.fx("geyser", { pos = P, r = 3, c = c })
				S.hit(u, P, R, 8 * k, { knock = 20, up = 32, fx = item.fx, bag = bag })
				-- le canne si piegano all'esterno e affondano
				for i = 1, 6 do
					local q = reeds[i]
					if q.s.Parent then
						local out = Vector3.new(math.cos(q.ang), 0, math.sin(q.ang))
						S.anim(0.3, function(a)
							if q.s.Parent then
								local cf = CFrame.lookAt(q.b, q.b + out) * CFrame.Angles(-a * 1.2, 0, 0)
								q.s.CFrame = cf * CFrame.new(0, 2 - a, 0)
								q.t.CFrame = cf * CFrame.new(0, 4.3 - a, 0) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end)
						S.fade(q.s, 0.9)
						S.fade(q.t, 0.9)
					end
				end
				if pool and pool.Parent then
					S.fade(pool, 0.9)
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
			run(ps, item)
		end,
	}
end
