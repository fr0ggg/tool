-- CASERMA DEI POMPIERI (stella H, summon): i pompieri spazzano tutto con le manichette come sempre, ma ogni
-- tanto suonano la campanella ("DLIN DLIN! IL TELONE!"): corrono ai due lati del nemico e tendono sotto di lui
-- il telone rosso e bianco di salvataggio (il cerchio d'avviso). Poi tirano tutti insieme: "HOP!" e il
-- telone fa da trampolino, il nemico vola altissimo... e quando ricade, "SPLASH!": doccia dalle manichette.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 35)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local WATER = Color3.fromRGB(90, 170, 255)

	local function net(rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = d:Cross(UP).Unit
		local R = 4 * math.clamp(item.size or 1, 0.8, 1.3)
		local c1 = item.colors[1] or RED
		local crew = {}
		for i = 1, #rec.units do
			local b = rec.units[i]
			if b.alive and b.model and #crew < 2 then
				crew[#crew + 1] = b
			end
		end
		for i = 1, #crew do
			local b = crew[i]
			S.hold(b, 2.6)
			local from = b.pos
			local goal = S.ground(P + side * ((i == 1) and (R + 1.5) or -(R + 1.5)))
			S.anim(0.45, function(a)
				if b.alive then
					b.pos = S.ground(from:Lerp(goal, S.ease.out(a)))
					b.facing = G.flatDir(b.pos, P)
				end
			end)
			S.pose(b.model, "ArmL", CFrame.Angles(math.rad(-80), 0, 0), 0.3)
			S.pose(b.model, "ArmR", CFrame.Angles(math.rad(-80), 0, 0), 0.3)
		end
		if crew[1] then
			S.say(crew[1].model, "DLIN DLIN! IL TELONE!", c1, 0.9)
		end
		local outer = S.part({ shape = "Cylinder", size = Vector3.new(0.3, R * 2, R * 2), color = c1, mat = "Fabric", life = 2.8 })
		local inner = S.part({ shape = "Cylinder", size = Vector3.new(0.32, R * 1.1, R * 1.1), color = WHITE, mat = "Fabric", life = 2.8 })
		local st = { y = 1.2, on = false }
		S.loop(function(dt, t)
			if not outer.Parent then
				return false
			end
			local cf = CFrame.new(P + UP * st.y) * CFrame.Angles(0, 0, math.pi / 2)
			outer.CFrame = cf
			inner.CFrame = cf
			return true
		end, 2.8)
		S.seq({
			{ 0.45, function()
				if S.alive(rec) then
					S.warn(P, R + 0.5, 0.8, c1)
				end
			end },
			{ 1.0, function()
				S.anim(0.25, function(a)
					st.y = 1.2 - 0.9 * a
				end)
			end },
			{ 1.25, function()
				if not S.alive(rec) then
					return
				end
				S.anim(0.15, function(a)
					st.y = 0.3 + 1.6 * a
				end)
				S.show("label", P + UP * 6, { tx = "HOP!", c = c1, size = 1.3 })
				S.show("ring", P, { c = c1, c2 = WHITE, r = R + 1, n = 2 })
				S.hit(u, P, R + 0.5, 8 * k, { knock = 4, up = 60, fx = item.fx, bag = rec })
				S.warn(P, R + 1.5, 0.9, WATER)
				for i = 1, #crew do
					local b = crew[i]
					if b.alive and b.model then
						S.pose(b.model, "ArmL", CFrame.Angles(math.rad(-150), 0, 0), 0.2)
						S.pose(b.model, "ArmR", CFrame.Angles(math.rad(-150), 0, 0), 0.2)
					end
				end
			end },
			{ 2.15, function()
				if not S.alive(rec) then
					return
				end
				for i = 1, #crew do
					local b = crew[i]
					if b.alive then
						S.fx("line", { c = WATER, from = G.pos(b) + UP * 2, to = P + UP, w = 0.6 })
					end
				end
				S.show("label", P + UP * 5, { tx = "SPLASH!", c = WATER })
				S.show("props", P + UP * 2, { mode = "ball", c = WATER, c2 = WHITE, n = 12, r = 5, size = 0.4 })
				S.hit(u, P, R + 1.5, 5 * k, { knock = 26, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				S.fade(outer, 0.3)
				S.fade(inner, 0.3)
				for i = 1, #crew do
					local b = crew[i]
					if b.model and b.model.Parent then
						S.pose(b.model, "ArmL", CFrame.new(), 0.3)
						S.pose(b.model, "ArmR", CFrame.new(), 0.3)
					end
				end
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.5, function()
				net(rec)
			end, "caserma telone")
			G.after(9, function()
				net(rec)
			end, "caserma telone")
		end,
	}
end
