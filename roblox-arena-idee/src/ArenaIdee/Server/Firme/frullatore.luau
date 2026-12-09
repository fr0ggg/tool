-- FRULLATORE (stella F, potere aura): le lame che girano attorno a te restano. In piu' sopra il nemico
-- scende una caraffa di vetro gigante (cerchio d'avviso) e lo chiude dentro con il coperchio. In fondo
-- partono le lame a impulsi: "BZZ! BZZ! BZZZZZ!" e dentro sale un frullato colorato. Alla fine il
-- coperchio salta via e il nemico schizza fuori in alto insieme al frullato: "SMOOTHIE!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 235, 255)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function blend(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local red = item.colors[2] or Color3.fromRGB(220, 40, 40)
		local juice = G.fxColor(item.fx, Color3.fromRGB(255, 120, 170))
		local bag = { item = item }
		local t = S.enemy(u, 60)
		local at = t and S.ground(G.pos(t)) or S.front(u, 14, ps.aim)
		local R = 3.4
		S.warn(at, R, 0.9, juice)
		S.say(u.model, "TRITATUTTO!", red, 0.8)
		local jar = S.part({ shape = "Cylinder", size = Vector3.new(8, 7, 7), cf = CFrame.new(at + UP * 24) * VERT, color = GLASS, mat = "Glass", transp = 0.65, life = 3.2 })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 7.4, 7.4), cf = CFrame.new(at + UP * 28.4) * VERT, color = red, life = 3.2 })
		local base = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 8, 8), cf = CFrame.new(at + UP * 0.6) * VERT, color = red, transp = 1, life = 3.2 })
		local liquid = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 6.6, 6.6), cf = CFrame.new(at + UP * 1.3) * VERT, color = juice, transp = 1, life = 3 })
		local blades = {}
		for i = 1, 2 do
			blades[i] = S.part({ size = Vector3.new(5, 0.12, 0.6), color = STEEL, mat = "Metal", transp = 1, life = 3 })
		end
		local spin, ang = 0, 0
		S.loop(function(dt)
			if not blades[1].Parent then
				return false
			end
			ang = ang + spin * dt
			for i = 1, 2 do
				blades[i].CFrame = CFrame.new(at + UP * 1.4) * CFrame.Angles(0, ang + i * math.pi / 2, (i == 1) and 0.15 or -0.15)
			end
			return true
		end, 3.2)
		-- la caraffa scende e si chiude
		S.anim(0.6, function(a)
			local y = 24 * (1 - S.ease.out(a))
			if jar.Parent then
				jar.CFrame = CFrame.new(at + UP * (4 + y)) * VERT
				lid.CFrame = CFrame.new(at + UP * (8.4 + y)) * VERT
			end
		end, function()
			base.Transparency = 0
			liquid.Transparency = 0.15
			for i = 1, 2 do
				blades[i].Transparency = 0
			end
			S.shake(at, 1)
			S.say(lid, "CLAC!", red, 0.5)
		end)
		local level = 0.1
		local texts = { "BZZ!", "BZZ!", "BZZZZZ!" }
		for i = 1, 3 do
			S.seq({ { 0.5 + i * 0.4, function()
				if not u.alive then
					return
				end
				spin = 20 + i * 10
				S.show("label", at + UP * 10, { tx = texts[i], c = STEEL, size = 0.4 + i * 0.15 })
				S.hit(u, at, R, 3 * k, { knock = 2, slow = 0.6, fx = item.fx, bag = bag })
				local from = level
				level = level + 1.8
				S.anim(0.3, function(a)
					if liquid.Parent then
						local l = from + (level - from) * a
						liquid.Size = Vector3.new(l, 6.6, 6.6)
						liquid.CFrame = CFrame.new(at + UP * (1.2 + l / 2)) * VERT
					end
				end, function()
					spin = 4
				end)
			end } })
		end
		S.seq({
			{ 2.3, function()
				if not u.alive then
					return
				end
				spin = 0
				S.show("label", at + UP * 9, { tx = "SMOOTHIE!", c = juice })
				S.show("props", at + UP * 6, { c = juice, n = 12, mode = "ball" })
				S.fx("geyser", { pos = at, r = 3, c = juice })
				S.hit(u, at, R + 0.4, 7 * k, { knock = 10, up = 40, fx = item.fx, bag = bag })
				if lid.Parent then
					S.fly(lid, lid.Position, at + UP * 18 + Vector3.new(4, 0, 2), 0.5, 2, function()
						S.fade(lid, 0.3)
					end, 2)
				end
				S.remove(liquid)
			end },
			{ 2.7, function()
				for i = 1, 2 do
					S.remove(blades[i])
				end
				if jar.Parent then
					S.fade(jar, 0.4)
					S.fade(base, 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item)
			S.seq({ { 0.15, function()
				blend(ps, item)
			end } })
		end,
	}
end
