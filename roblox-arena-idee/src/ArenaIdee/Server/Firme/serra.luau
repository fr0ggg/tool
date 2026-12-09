-- SERRA (stella I, aura): l'angolo caldo che ti fa ricrescere la vita resta. In piu' il giardiniere fa un
-- TRAPIANTO: sul nemico si accende un cerchio e dal cielo gli cade addosso un enorme vaso di terracotta
-- ("INVASATO!") che lo tiene incollato. Un annaffiatoio lo innaffia ("GLU GLU"), dalla terra spunta un
-- germoglio che cresce cresce... e un fiore gigante SBOCCIA di colpo, sparandolo in aria. Poi il vaso si crepa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLAY = Color3.fromRGB(200, 105, 60)
	local SOIL = Color3.fromRGB(85, 55, 35)
	local LEAF = Color3.fromRGB(70, 170, 70)
	local WATER = Color3.fromRGB(120, 190, 255)

	local function vertical(pos)
		return CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2)
	end

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local petalC = item.colors[2] or Color3.fromRGB(255, 120, 190)
		local c = G.fxColor(item.fx, LEAF)
		local P, pot, soil, can, stem, petals
		S.say(u.model, "TRAPIANTO!", c, 0.7)
		S.seq({
			-- il cerchio e il vaso che cade
			{ 0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				S.warn(P, 3.2, 0.8, CLAY)
				pot = S.part({ shape = "Cylinder", size = Vector3.new(3, 5.6, 5.6), color = CLAY, mat = "Slate", life = 3.4, cf = vertical(P + UP * 16) })
				soil = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 5, 5), color = SOIL, mat = "Ground", life = 3.4, cf = vertical(P + UP * 17.5) })
				S.anim(0.8, function(a)
					local y = 16 - 14.5 * a * a
					if pot.Parent then
						pot.CFrame = vertical(P + UP * y)
						soil.CFrame = vertical(P + UP * (y + 1.45))
					end
				end)
			end },
			{ 1.0, function()
				if not (P and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "INVASATO!", c = CLAY, size = 1.1 })
				S.shake(P, 0.5)
				local _, list = S.hit(u, P, 3.2, 6 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.6, 1, u)
				end
			end },
			-- l'annaffiatoio
			{ 1.15, function()
				if not P then
					return
				end
				can = S.part({ size = Vector3.new(1.6, 1.4, 2.2), color = Color3.fromRGB(80, 150, 90), mat = "Metal", life = 1.2 })
				local spout = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.3, 0.3), color = Color3.fromRGB(80, 150, 90), mat = "Metal", life = 1.2 })
				S.anim(0.9, function(a)
					if can.Parent then
						local cf = CFrame.new(P + UP * 6.5 + Vector3.new(-2.5, 0, 0)) * CFrame.Angles(0, 0, -0.6 * math.sin(a * math.pi))
						can.CFrame = cf
						spout.CFrame = cf * CFrame.new(1.6, 0.3, 0) * CFrame.Angles(0, 0, -0.5)
					end
				end)
				S.say(P + UP * 8.5, "GLU GLU", WATER, 0.8)
				S.show("props", P + UP * 5, { mode = "ball", c = WATER, n = 6, size = 0.25 })
			end },
			-- il germoglio cresce: avviso
			{ 1.5, function()
				if not (P and u.alive) then
					return
				end
				S.warn(P, 3.6, 0.8, petalC)
				stem = S.part({ size = Vector3.new(0.5, 0.2, 0.5), color = LEAF, mat = "Grass", life = 2 })
				S.anim(0.8, function(a)
					if stem.Parent then
						local h = 0.2 + 3.5 * a
						stem.Size = Vector3.new(0.5, h, 0.5)
						stem.CFrame = CFrame.new(P + UP * (1.5 + h / 2))
					end
				end)
				S.say(P + UP * 7, "CRESCE...", LEAF, 0.7)
			end },
			-- SBOCCIATO!
			{ 2.3, function()
				if not (P and u.alive) then
					return
				end
				petals = {}
				local top = P + UP * 5.3
				for i = 1, 5 do
					local ang = i * math.pi * 2 / 5
					local off = Vector3.new(math.cos(ang), 0, math.sin(ang))
					local p = S.part({ shape = "Ball", size = Vector3.new(1.6, 0.5, 2.6), color = petalC, life = 1.2 })
					petals[i] = p
					S.anim(0.25, function(a)
						if p.Parent then
							local r = 1.6 * S.ease.back(a)
							p.CFrame = CFrame.lookAt(top + off * r, top + off * (r + 1))
						end
					end)
				end
				S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = Color3.fromRGB(255, 220, 60), life = 1.2, cf = CFrame.new(top) })
				S.show("label", P + UP * 9, { tx = "SBOCCIATO!", c = petalC, size = 1.3 })
				S.show("sparkle", top, { c = petalC, n = 8 })
				S.hit(u, P, 3.6, 7 * k, { knock = 18, up = 30, fx = item.fx, bag = bag })
			end },
			-- il vaso si crepa
			{ 3.0, function()
				if pot and pot.Parent then
					S.show("props", P + UP * 1.5, { mode = "wedge", c = CLAY, n = 8, size = 0.6 })
					S.fade(pot, 0.3)
					S.fade(soil, 0.3)
				end
				if stem and stem.Parent then
					S.fade(stem, 0.3)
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
