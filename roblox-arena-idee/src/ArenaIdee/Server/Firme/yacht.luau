-- YACHT (stella F, potere): la festa di lusso normale resta. In piu' attorno a te spuntano da terra i
-- paletti dorati con il cordone rosso di velluto: "SOLO SU INVITO!". Si accende un grande cerchio d'oro
-- (l'avviso), poi il cordone si allarga di colpo come un elastico e butta fuori dalla festa chi trova
-- ("FUORI LISTA!"). Alla fine i paletti girano su se stessi e sparano coriandoli e monete d'oro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local VELVET = Color3.fromRGB(170, 20, 40)
	local N = 8

	local function party(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local gold = G.fxColor(item.fx, item.colors[3] or GOLD)
		local Rmax = 16 * math.clamp(item.size or 1, 0.8, 1.3)
		local center = S.ground(G.pos(u))
		local radius = 4
		local posts, ropes = {}, {}
		for i = 1, N do
			posts[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.45, 0.45), color = gold, mat = "Metal", life = 3.2 })
			ropes[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = VELVET, mat = "Fabric", life = 3.2 })
		end
		local rise = 0
		local function draw()
			for i = 1, N do
				local a1 = (i / N) * math.pi * 2
				local a2 = ((i + 1) / N) * math.pi * 2
				local p1 = center + Vector3.new(math.cos(a1), 0, math.sin(a1)) * radius
				local p2 = center + Vector3.new(math.cos(a2), 0, math.sin(a2)) * radius
				local h = -1.3 + 2.6 * rise
				if posts[i].Parent then
					posts[i].CFrame = CFrame.new(p1 + UP * h) * CFrame.Angles(0, 0, math.pi / 2)
				end
				if ropes[i].Parent then
					local m = (p1 + p2) / 2 + UP * (h + 0.6)
					ropes[i].Size = Vector3.new(0.25, 0.25, (p2 - p1).Magnitude)
					ropes[i].CFrame = CFrame.lookAt(m, p2 + UP * (h + 0.6))
				end
			end
		end
		S.anim(0.35, function(a)
			rise = S.ease.back(a)
			draw()
		end)
		S.say(u.model, "SOLO SU INVITO!", gold, 1)
		S.show("glyphs", center + UP * 4, { tx = "VIP", c = gold, n = 3, mode = "spin", dur = 0.9 })
		S.seq({
			{ 0.25, function()
				S.warn(center, Rmax, 0.85, gold)
			end },
			-- il cordone si allarga e spinge fuori chi trova (una volta sola a testa)
			{ 1.1, function()
				if not u.alive then
					return
				end
				local seen = {}
				S.anim(0.45, function(a)
					radius = 4 + (Rmax - 4) * S.ease.out(a)
					draw()
					local list = S.targets(u.team, center, radius + 1)
					for j = 1, #list do
						local t = list[j].u
						local d = (G.pos(t) - center)
						d = Vector3.new(d.X, 0, d.Z).Magnitude
						if not seen[t] and d >= radius - 3 then
							seen[t] = true
							S.hitOne(u, t, 8 * k, { knock = 70, up = 12, fx = item.fx, bag = bag })
							S.show("label", t, { tx = "FUORI LISTA!", c = VELVET, size = 0.9 })
						end
					end
				end)
			end },
			-- finale: coriandoli e monete dai paletti
			{ 1.8, function()
				for i = 1, N do
					if posts[i].Parent then
						S.show("confetti", posts[i].Position + UP * 2, { c = gold, c2 = VELVET, n = 6 })
					end
				end
				S.fx("coins", { pos = center + UP * 2 })
				S.say(center + UP * 4, "CHE FESTA!", gold, 0.9)
			end },
			{ 2.4, function()
				S.anim(0.6, function(a)
					rise = 1 - a
					draw()
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			party(ps, item)
		end,
	}
end
