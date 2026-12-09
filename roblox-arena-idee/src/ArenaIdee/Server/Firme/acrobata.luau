-- ACROBATA (stella F, movimento): la capriola altissima normale resta. In piu' dal cielo scende un
-- trapezio da circo e un'acrobata ci si appende a testa in giu' ("HOP-LA'!"). Una fila di cerchi a terra
-- segna dove passera': il trapezio oscilla giu' e lei spazza via il nemico con le braccia tese, poi si
-- lancia con un triplo salto mortale e atterra a braccia alzate "TA-DAAN!" tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROPE = Color3.fromRGB(235, 220, 190)

	local function trapeze(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local col = item.colors[1] or Color3.fromRGB(150, 70, 200)
		local gold = item.colors[2] or Color3.fromRGB(255, 200, 60)
		local c = G.fxColor(item.fx, gold)
		local bag = { item = item }
		local t = S.enemy(u, 70)
		local at = t and S.ground(G.pos(t)) or S.front(u, 16, ps.aim)
		local d = G.flatDir(G.pos(u), at)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 13
		local pivot = at + UP * (L + 4.5)
		local ropes = {}
		for i = 1, 2 do
			ropes[i] = S.part({ size = Vector3.new(0.2, L, 0.2), color = ROPE, mat = "Fabric", life = 3.4 })
		end
		local bar = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.3, 0.3), color = gold, mat = "Metal", life = 3.4 })
		local girl = S.model(item, { height = 4 })
		S.remove(girl, 3.6)
		local swinging = true
		local theta = -math.rad(85)
		local drop = 30
		local function barPos()
			return pivot + UP * drop + (d * math.sin(theta) - UP * math.cos(theta)) * L
		end
		local function draw()
			local b = barPos()
			local top = pivot + UP * drop
			for i = 1, 2 do
				local s = side * ((i == 1) and 1.4 or -1.4)
				local a, z = top + s, b + s
				ropes[i].Size = Vector3.new(0.2, (a - z).Magnitude, 0.2)
				ropes[i].CFrame = CFrame.lookAt((a + z) / 2, z) * CFrame.Angles(math.pi / 2, 0, 0)
			end
			bar.CFrame = CFrame.lookAt(b, b + side) * CFrame.Angles(0, math.pi / 2, 0)
			if swinging and girl.Parent then
				-- appesa per le ginocchia: a testa in giu' sotto la sbarra
				S.place(girl, CFrame.lookAt(b, b + d) * CFrame.Angles(0, 0, math.pi) * CFrame.new(0, 0.2, 0))
			end
		end
		draw()
		-- scende dal cielo
		S.anim(0.4, function(a)
			drop = 30 * (1 - S.ease.out(a))
			draw()
		end)
		S.say(bar, "HOP-LA'!", col, 0.8)
		local lows = { -0.35, 0, 0.35 }
		for i = 1, #lows do
			S.warn(S.ground(at + d * (math.sin(lows[i]) * L)), 3, 0.8, c)
		end
		local seen = {}
		local last = nil
		S.seq({
			-- l'oscillazione: spazza tutto quello che sta sotto
			{ 0.4, function()
				S.anim(0.75, function(a)
					theta = -math.rad(85) + math.rad(160) * S.ease.inOut(a)
					draw()
					local hand = barPos() - UP * 2.5
					if last and u.alive then
						S.sweep(u, last, hand, 2.5, 9 * k, { knock = 26, up = 10, fx = item.fx, bag = bag }, seen)
					end
					last = hand
				end)
			end },
			-- si lancia: triplo salto mortale
			{ 1.15, function()
				swinging = false
				if not (girl.Parent and u.alive) then
					return
				end
				local land = S.ground(at + d * 10)
				S.warn(land, 3.5, 0.7, c)
				S.say(girl, "OPLA'!", col, 0.6)
				S.fly(girl, barPos(), land, 0.7, 6, function()
					if not u.alive then
						return
					end
					S.place(girl, S.face(land, -d))
					S.show("label", land + UP * 6, { tx = "TA-DAAN!", c = gold })
					S.show("confetti", land + UP * 2, { c = col, c2 = gold, n = 18 })
					S.hit(u, land, 3.5, 5 * k, { knock = 12, fx = item.fx, bag = bag })
					S.pose(girl, "ArmL", CFrame.Angles(0, 0, math.rad(150)), 0.2)
					S.pose(girl, "ArmR", CFrame.Angles(0, 0, math.rad(-150)), 0.2)
				end, 3)
				-- il trapezio risale
				S.anim(0.6, function(a)
					theta = math.rad(75) * (1 - a)
					drop = 30 * a * a
					draw()
				end)
			end },
			{ 2.9, function()
				if girl.Parent then
					S.fade(girl, 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item)
			S.seq({ { 0.2, function()
				trapeze(ps, item)
			end } })
		end,
	}
end
