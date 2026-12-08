-- TRANSFORM: ti trasforma per un po': gigante, minuscolo, fantasma, pietra, bestia, robot,
-- fiamma, liquido, supereroe. All'inizio fa un'onda con il danno d.
return function(G)
	local K = {}

	local FORMS = {
		giant = { scale = 2.3, power = 1.6, armor = 0.3, speed = 0.95 },
		tiny = { scale = 0.45, speed = 1.5, invis = false },
		ghost = { speed = 1.3, armor = 0.6, invis = true, ghost = true },
		stone = { armor = 0.8, speed = 0.55, noKnock = true },
		beast = { speed = 1.5, power = 1.6, jump = 1.4 },
		robot = { armor = 0.4, auto = "laser" },
		flame = { auto = "fire", immune = "burn" },
		liquid = { speed = 1.3, armor = 0.5, noKnock = true },
		hero = { fly = true, power = 1.8, speed = 1.6, armor = 0.3 },
	}

	function K.use(u, item, aim, ps)
		local p = item.p
		local formName = p.form or "giant"
		local f = FORMS[formName] or FORMS.giant
		local time = p.time or 12
		local char = u.model
		local pos = G.pos(u)
		-- onda iniziale
		G.fx("nova", { pos = pos - Vector3.new(0, 2.5, 0), r = 10, c = item.colors[1] })
		local list = G.targets(u.team, pos, 10)
		for i = 1, #list do
			G.damage(u, list[i].u, item.d, { fx = item.fx, knock = 40, pos = G.pos(list[i].u) })
		end
		if f.power then
			G.buff(u, "power", f.power, time)
		end
		if f.speed then
			G.buff(u, "speed", f.speed, time)
		end
		if f.armor then
			G.buff(u, "armor", f.armor, time)
		end
		if f.jump then
			G.buff(u, "jump", f.jump, time)
		end
		if f.invis then
			G.buff(u, "invis", 1, time)
		end
		if f.fly then
			G.buff(u, "fly", 1, time)
		end
		if f.noKnock then
			u.anchoredKnock = true
		end
		if f.immune then
			u.immune = { [f.immune] = true }
		end
		if f.scale and u.player then
			pcall(function()
				char:ScaleTo(f.scale)
			end)
		end
		char:SetAttribute("Form", formName)
		char:SetAttribute("FormColor", item.colors[1])
		local endTime = G.now() + time
		local cd = 0
		G.step(function(dt)
			local now = G.now()
			if now >= endTime or not u.alive or not char.Parent then
				if char.Parent then
					char:SetAttribute("Form", "")
					if f.scale then
						pcall(function()
							char:ScaleTo(1)
						end)
					end
				end
				u.anchoredKnock = nil
				if f.immune then
					u.immune = nil
				end
				return false
			end
			if f.auto and now >= cd then
				if f.auto == "laser" then
					local t = G.nearestEnemy(u.team, G.pos(u), 50)
					if t then
						cd = now + 0.5
						local from = G.pos(u) + Vector3.new(0, 1.5, 0)
						local visual, orient = G.projVisual("laser", item.colors[1], 1)
						G.launch({ owner = u, pos = from, vel = (G.pos(t) - from).Unit * 160, radius = 0.6, life = 1, visual = visual, orient = orient, dmg = item.d * 0.35, fx = item.fx })
					end
				else
					cd = now + 0.5
					local near = G.targets(u.team, G.pos(u), 9)
					for i = 1, #near do
						G.damage(u, near[i].u, item.d * 0.25, { fx = { fire = true }, pos = G.pos(near[i].u), noChain = true })
					end
				end
			end
		end, "trasformazione")
	end

	return K
end
