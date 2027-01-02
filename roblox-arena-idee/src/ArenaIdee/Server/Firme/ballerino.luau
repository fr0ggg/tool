-- BALLERINO (stella G, aura): le piroette normali fanno girare la testa a chi ti sta vicino. In piu'
-- davanti a te si apre un carillon e ne esce una ballerina in miniatura che gira: "DLIN... DLIN...".
-- Al terzo DLIN spicca un grande salto ad arco verso il nemico piu' vicino (dove atterra si apre un
-- cerchio rosa), e all'arrivo il suo tutu gira come una trottola gigante: "PIROETTA!" spinge via e
-- confonde. Poi fa l'inchino ("GRAZIE!") e torna nella scatola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 160, 200)
	local WOOD = Color3.fromRGB(120, 60, 40)
	local GOLD = Color3.fromRGB(255, 210, 90)

	local function show(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local c2 = item.colors[2] or Color3.fromRGB(255, 255, 255)
		local d = S.dir(u, ps.aim)
		local boxAt = S.ground(G.pos(u) + d * 3)
		local box = S.part({ size = Vector3.new(2, 1.2, 1.6), cf = S.face(boxAt + UP * 0.6, d), color = WOOD, mat = "Wood", life = 3.2 })
		local lid = S.part({ size = Vector3.new(2, 0.2, 1.6), color = WOOD, mat = "Wood", life = 3.2 })
		local body = S.part({ shape = "Ball", size = Vector3.new(0.5, 1.4, 0.5), color = c2, life = 3.2 })
		local headP = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.fromRGB(255, 220, 190), life = 3.2 })
		local tutu = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.4, 1.4), color = c, life = 3.2 })
		local st = { pos = boxAt + UP * 1.4, spin = 0, lid = 0, tutu = 1, bow = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			st.spin = st.spin + dt * 9
			local hinge = S.face(boxAt + UP * 1.2, d) * CFrame.new(0, 0, 0.8)
			lid.CFrame = hinge * CFrame.Angles(math.rad(st.lid), 0, 0) * CFrame.new(0, 0, -0.8)
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(st.bow, 0, 0)
			body.CFrame = cf * CFrame.new(0, 0.7, 0)
			headP.CFrame = cf * CFrame.new(0, 1.6, 0)
			tutu.Size = Vector3.new(0.2, 1.4 * st.tutu, 1.4 * st.tutu)
			tutu.CFrame = cf * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
			return t < 3.1
		end, 3.2)
		S.anim(0.3, function(a)
			st.lid = -110 * S.ease.back(a)
		end)
		for i = 1, 3 do
			G.after(0.2 + (i - 1) * 0.3, function()
				S.show("label", boxAt + UP * 3.5, { tx = "DLIN", c = GOLD, size = 0.5 + i * 0.15 })
			end, "carillon nota")
		end
		-- la mira si blocca con il cerchio rosa, poi il gran salto
		local spot
		local R = 5 * math.clamp(item.size or 1, 0.8, 1.4)
		G.after(0.5, function()
			if not (u.alive and body.Parent) then
				return
			end
			local e = S.enemy(u, 40)
			spot = S.ground(e and G.pos(e) or (boxAt + d * 12))
			S.warn(spot, R, 1, c)
		end, "carillon mira")
		G.after(0.9, function()
			if not (spot and body.Parent) then
				return
			end
			local from = st.pos
			S.anim(0.6, function(a)
				st.pos = from:Lerp(spot + UP * 0.3, a) + UP * (10 * 4 * a * (1 - a))
			end, function()
				if not (u.alive and body.Parent) then
					return
				end
				S.show("label", spot + UP * 5, { tx = "PIROETTA!", c = c, size = 1.2 })
				S.show("ring", spot + UP * 0.5, { c = c, r = R })
				S.anim(0.45, function(a)
					st.tutu = 1 + (R * 1.4 - 1) * math.sin(a * math.pi)
				end)
				local _, list = S.hit(u, spot, R, 9 * k, { knock = 35, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.5)
				end
			end)
		end, "carillon salto")
		G.after(2.1, function()
			if not body.Parent then
				return
			end
			S.say(body, "GRAZIE!", c, 0.7)
			S.anim(0.3, function(a)
				st.bow = math.rad(50) * math.sin(a * math.pi)
			end)
		end, "carillon inchino")
		G.after(2.6, function()
			for _, p in ipairs({ box, lid, body, headP, tutu }) do
				S.fade(p, 0.4)
			end
		end, "carillon fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			show(ps, item)
		end,
	}
end
