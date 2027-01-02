-- RE (stella C, potere): la corona normale resta (meta' dei danni). In piu' il re alza lo scettro
-- d'oro ("GUARDIE!"): la gemma brilla e davanti a lui, in una nuvola di coriandoli, si schiera una
-- fila di guardie reali con l'elmo d'oro e la lancia dritta. I cerchi segnano la corsia, le guardie
-- abbassano le lance tutte insieme ("LANCE AVANTI!") e marciano a passo cadenzato ("UN-DUE!")
-- travolgendo chi trovano. In fondo si fermano, alzano le lance in saluto e spariscono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local SKIN = Color3.fromRGB(255, 205, 160)
	local STEEL = Color3.fromRGB(200, 205, 215)

	-- una guardia fatta di pezzi: corpo, testa, elmo, due gambe, asta e punta (7 parti)
	local function guard(red)
		local g = {}
		g.body = S.part({ size = Vector3.new(1.8, 2.2, 1.1), color = red, life = 7 })
		g.head = S.part({ size = Vector3.new(1.2, 1.2, 1.2), shape = "Ball", color = SKIN, life = 7 })
		g.helm = S.part({ size = Vector3.new(0.5, 1.4, 1.4), color = GOLD, shape = "Cylinder", mat = "Metal", life = 7 })
		g.legL = S.part({ size = Vector3.new(0.7, 1.8, 0.7), color = Color3.fromRGB(30, 30, 50), life = 7 })
		g.legR = S.part({ size = Vector3.new(0.7, 1.8, 0.7), color = Color3.fromRGB(30, 30, 50), life = 7 })
		g.shaft = S.part({ size = Vector3.new(0.25, 0.25, 6), color = Color3.fromRGB(120, 80, 40), life = 7 })
		g.tip = S.part({ size = Vector3.new(0.5, 0.5, 1.2), color = STEEL, mat = "Metal", life = 7 })
		return g
	end

	-- mette la guardia: base = CFrame a terra che guarda avanti, step = fase del passo, lower = 0 dritta / 1 abbassata
	local function pose(g, base, step, lower)
		local bob = math.abs(math.sin(step)) * 0.3
		local b = base + UP * bob
		g.body.CFrame = b * CFrame.new(0, 2.9, 0)
		g.head.CFrame = b * CFrame.new(0, 4.6, 0)
		g.helm.CFrame = b * CFrame.new(0, 5.3, 0) * CFrame.Angles(0, math.pi / 2, math.pi / 2)
		g.legL.CFrame = b * CFrame.new(-0.5, 0.9, 0) * CFrame.Angles(math.sin(step) * 0.6, 0, 0)
		g.legR.CFrame = b * CFrame.new(0.5, 0.9, 0) * CFrame.Angles(-math.sin(step) * 0.6, 0, 0)
		local arm = b * CFrame.new(1.2, 3, -0.4) * CFrame.Angles(math.rad(90) * (1 - lower), 0, 0)
		g.shaft.CFrame = arm * CFrame.new(0, 0, -1.5)
		g.tip.CFrame = arm * CFrame.new(0, 0, -5.1)
	end

	local function royal(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local red = item.colors[2] or Color3.fromRGB(200, 30, 40)
		local gold = item.colors[1] or GOLD
		local t = S.enemy(u, 40)
		local dir = t and G.flatDir(G.pos(u), G.pos(t)) or S.dir(u, ps.aim)
		if dir.Magnitude < 0.1 then
			dir = S.dir(u)
		end
		local side = Vector3.new(-dir.Z, 0, dir.X)

		-- 1) lo scettro si alza accanto al re
		local rod = S.part({ size = Vector3.new(0.3, 3, 0.3), color = gold, mat = "Metal", life = 2 })
		local gem = S.part({ size = Vector3.new(0.9, 0.9, 0.9), shape = "Ball", color = red, neon = true, life = 2 })
		S.anim(0.5, function(a)
			if u.root and rod.Parent then
				local p = G.pos(u) + side * 1.4 + UP * (1 + 3 * S.ease.back(a))
				rod.CFrame = CFrame.new(p)
				gem.CFrame = CFrame.new(p + UP * 1.7)
			end
		end)
		S.say(u.model, "GUARDIE!", gold, 1.2)
		S.show("sparkle", G.pos(u) + side * 1.4 + UP * 6, { c = red })

		-- 2) la fila di guardie si schiera
		local start = S.ground(G.pos(u) + dir * 5)
		local n = 4
		local guards = {}
		local base = S.face(start, dir)
		for i = 1, n do
			local g = guard(red)
			g.off = (i - (n + 1) / 2) * 3
			guards[i] = g
			pose(g, base + side * g.off, 0, 0)
			S.fx("poof", { pos = start + side * g.off, r = 2, c = gold })
		end
		S.show("confetti", start + UP * 4, { c = gold, c2 = red })
		local run = 22
		for i = 1, 3 do
			S.warn(start + dir * (run * i / 3), n * 1.6, 1.1, gold)
		end

		-- 3) lance avanti, poi la marcia
		local seen = {}
		S.seq({
			{ 0.6, function()
				S.say(guards[1].head, "LANCE AVANTI!", gold, 1)
				S.anim(0.4, function(a)
					for i = 1, n do
						pose(guards[i], base + side * guards[i].off, 0, S.ease.out(a))
					end
				end)
			end },
			{ 1.1, function()
				S.say(guards[n].head, "UN-DUE! UN-DUE!", gold, 1.6)
				local last = {}
				S.anim(1.8, function(a)
					local cf = base + dir * run * a
					for i = 1, n do
						local g = guards[i]
						if g.tip.Parent then
							pose(g, cf + side * g.off, a * 22, 1)
							local tp = g.tip.Position
							if last[i] and u.alive then
								S.sweep(u, last[i], tp, 1.6, 12 * k, { knock = 45, fx = item.fx, bag = bag }, seen)
							end
							last[i] = tp
						end
					end
				end, function()
					local cf = base + dir * run
					S.anim(0.4, function(a)
						for i = 1, n do
							pose(guards[i], cf + side * guards[i].off, 0, 1 - a)
						end
					end)
					S.say(guards[1].head, "PER IL RE!", gold, 1)
					G.after(0.9, function()
						for i = 1, n do
							for _, p in pairs(guards[i]) do
								if typeof(p) == "Instance" then
									S.fade(p, 0.4)
								end
							end
						end
						S.fx("poof", { pos = start + dir * run, r = n * 1.5, c = gold })
					end, "re")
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
			royal(ps, item)
		end,
	}
end
