-- BANANA (stella B): sbucci la banana (le bucce restano a terra a ventaglio: chi ci passa scivola
-- e va a sbattere contro il vicino), poi la banana sbucciata parte come un boomerang e torna da te.
return function(G, S)
	local F = {}

	local YELLOW = Color3.fromRGB(255, 220, 60)

	function F.use(u, item, aim, ps)
		local dir = S.dir(u, aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local start = G.pos(u) + Vector3.new(0, 1.5, 0)
		local yellow = item.colors[1] or YELLOW
		S.say(u.model, "SBUCC!", yellow, 0.8)

		-- 1) tre bucce a ventaglio davanti a te
		local peels = {}
		for i = -1, 1 do
			local land = S.ground(G.pos(u) + dir * 9 + side * (i * 4))
			local peel = S.part({ size = Vector3.new(1.6, 0.3, 1.6), color = yellow, mat = "SmoothPlastic", name = "Buccia", life = 12 })
			S.fly(peel, start, land + Vector3.new(0, 0.15, 0), 0.45, 4, nil, 1)
			peels[#peels + 1] = { part = peel, pos = land, used = {} }
		end
		local slipT = 0
		S.loop(function(dt, t)
			slipT = slipT + dt
			if slipT < 0.15 then
				return true
			end
			slipT = 0
			local any = false
			for i = 1, #peels do
				local pe = peels[i]
				if pe.part.Parent then
					any = true
					local list = G.targets(u.team, pe.pos, 3)
					for j = 1, #list do
						local t = list[j].u
						if not pe.used[t] then
							pe.used[t] = true
							-- scivola, gira su se stesso e va a sbattere contro chi ha vicino
							S.status(t, "stun", 1.2, 1, u)
							G.damage(u, t, item.d, { knock = 45, dir = G.flatDir(pe.pos, G.pos(t)), pos = G.pos(t), fx = item.fx })
							S.say(G.pos(t), "WHOOPS!", yellow, 0.9)
							local near = G.targets(u.team, G.pos(t), 8)
							for k = 1, #near do
								if near[k].u ~= t then
									G.damage(u, near[k].u, item.d * 0.6, { knock = 30, dir = G.flatDir(G.pos(t), G.pos(near[k].u)), pos = G.pos(near[k].u) })
									S.status(near[k].u, "stun", 0.6, 1, u)
								end
							end
							pe.part.Transparency = 0.6
						end
					end
				end
			end
			return any
		end, 12)

		-- 2) la banana sbucciata fa da boomerang
		S.seq({
			{ 0.35, function()
				local nana = S.part({ size = Vector3.new(0.7, 2.6, 0.7), color = Color3.fromRGB(255, 245, 200), shape = "Cylinder", name = "Banana", life = 3 })
				local far = G.pos(u) + dir * 30 + Vector3.new(0, 2, 0)
				local hit = {}
				S.anim(1.6, function(a)
					if not nana.Parent or not u.alive then
						return
					end
					-- andata e ritorno su una curva
					local k = math.sin(a * math.pi)
					local home = G.pos(u) + Vector3.new(0, 2, 0)
					local p = home:Lerp(far, k) + side * (math.sin(a * math.pi * 2) * 6)
					nana.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 30, math.pi / 2)
					local list = G.targets(u.team, p, 3)
					for i = 1, #list do
						local t = list[i].u
						if not hit[t] then
							hit[t] = true
							G.damage(u, t, item.d * 1.2, { knock = 20, dir = dir, pos = G.pos(t), fx = item.fx })
							S.fx("hit", { pos = G.pos(t), c = yellow })
						end
					end
				end, function()
					if nana.Parent then
						nana:Destroy()
					end
					S.say(u.model, "PRESA!", yellow, 0.6)
				end)
			end },
		})
	end

	return F
end
