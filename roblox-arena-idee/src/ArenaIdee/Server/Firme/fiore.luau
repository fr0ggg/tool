-- FIORE (stella D, potere): la piccola cura resta. Ai tuoi piedi sboccia un fiore che si gira verso il
-- sole; sotto il nemico vicino compare un cerchio (l'avviso) e i petali si staccano uno alla volta,
-- volano girando e lo colpiscono "FIU FIU!". Alla fine resta solo il cuore del fiore: un polline
-- dorato che brilla e ti cura ancora per qualche secondo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 130, 190)
	local GOLD = Color3.fromRGB(255, 215, 60)
	local STEM = Color3.fromRGB(80, 170, 70)

	local function bloom(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local pc = item.colors[1] or PINK
		local cc = G.fxColor(item.fx, item.colors[2] or GOLD)
		local g = S.ground(G.pos(u) + u.root.CFrame.LookVector * 2)
		local head = g + UP * 2.4
		local stem = S.part({ size = Vector3.new(0.3, 2.4, 0.3), cf = CFrame.new(g + UP * 1.2), color = STEM, life = 5 })
		local heart = S.part({ size = Vector3.new(1, 1, 1), shape = "Ball", color = cc, neon = true, life = 5 })
		heart.CFrame = CFrame.new(head)
		local petals = {}
		for i = 1, 6 do
			petals[i] = S.part({ size = Vector3.new(0.2, 0.2, 0.2), shape = "Ball", color = pc, life = 4 })
		end
		local tilt = 0
		local free = {}
		local function arrange(open)
			local cf = CFrame.new(head) * CFrame.Angles(tilt, 0, 0)
			for i = 1, 6 do
				if not free[i] and petals[i].Parent then
					local a = i * math.pi / 3
					petals[i].Size = Vector3.new(0.3, 0.8 * open + 0.1, 1.4 * open + 0.1)
					petals[i].CFrame = cf * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -0.9 * open)
				end
			end
		end
		-- sboccia e si gira verso il sole
		S.say(head, "SBOCCIO!", pc, 0.8)
		S.anim(0.5, function(a)
			arrange(S.ease.back(a))
		end)
		G.after(0.5, function()
			S.anim(0.3, function(a)
				tilt = math.rad(-25) * a
				arrange(1)
			end)
		end, "fiore")
		local e = S.enemy(u, 30)
		local spot = e and S.ground(G.pos(e)) or nil
		if spot then
			S.warn(spot, 3.5, 1.5, pc)
			S.say(head + UP, "FIU FIU!", pc, 1.2)
		end
		for i = 1, 6 do
			G.after(0.8 + (i - 1) * 0.15, function()
				local p = petals[i]
				if not p.Parent then
					return
				end
				free[i] = true
				local from = p.Position
				local to = spot and (spot + UP * 1.5) or (from + UP * 8 + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4)))
				S.fly(p, from, to, 0.6, 3, function()
					if spot and u.alive then
						S.fx("poof", { pos = to, r = 1.2, c = pc })
						S.hit(u, spot, 3.5, 3 * k, { knock = 10, fx = item.fx, bag = bag })
					end
					S.remove(p)
				end, 2)
			end, "petalo")
		end
		-- il polline dorato che cura
		for i = 1, 4 do
			G.after(2.2 + (i - 1) * 0.6, function()
				if heart.Parent and u.alive then
					heart.Size = Vector3.new(1.4, 1.4, 1.4)
					S.show("sparkle", heart.Position, { c = cc, n = 6 })
					G.heal(u, 3, u)
					if i == 4 then
						S.fx("heal", { amt = 12, pos = G.pos(u) + UP * 2 })
						S.fade(heart, 0.5)
						S.fade(stem, 0.5)
					end
				end
			end, "polline")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			bloom(ps, item)
		end,
	}
end
