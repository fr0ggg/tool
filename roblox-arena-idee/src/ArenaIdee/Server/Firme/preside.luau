-- PRESIDE (stella F, arma forza): la calamita normale "tutti in presidenza" resta. Al primo uso e poi ogni
-- terzo, davanti a te cala lo scatolone dei SEQUESTRI: il coperchio si apre e per un attimo risucchia i
-- colpi nemici che volano li' vicino ("SEQUESTRATO!"). Poi si richiude, trema tutto... e il preside
-- restituisce la roba: palloni, aeroplanini e trottole volano ad arco sul nemico piu' vicino (cerchio
-- d'avviso): "TE LI RIDO' A FINE ANNO!". Ogni colpo sequestrato rende la pioggia piu' pesante.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(190, 150, 95)
	local TOYS = { Color3.fromRGB(230, 70, 60), Color3.fromRGB(60, 140, 230), Color3.fromRGB(250, 210, 50), Color3.fromRGB(90, 200, 100) }

	local function confiscate(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(150, 150, 160))
		local dir = S.dir(u, ps.aim)
		local at = S.ground(G.pos(u) + dir * 5)
		local face = S.face(at, dir)
		-- lo scatolone: fondo + coperchio a cerniera
		local box = S.part({ size = Vector3.new(3, 2.2, 3), cf = face * CFrame.new(0, 1.1, 0), color = CARD, mat = "Cardboard", life = 3.6 })
		local lid = S.part({ size = Vector3.new(3.1, 0.2, 3.1), color = CARD, mat = "Cardboard", life = 3.6 })
		local hinge = face * CFrame.new(0, 2.25, 1.5)
		local open = 0
		local function drawLid()
			if lid.Parent then
				lid.CFrame = hinge * CFrame.Angles(math.rad(open), 0, 0) * CFrame.new(0, 0, -1.55)
			end
		end
		drawLid()
		S.anim(0.3, function(a)
			open = 120 * S.ease.back(a)
			drawLid()
		end)
		S.say(box, "SEQUESTRATO!", Color3.fromRGB(30, 30, 30), 1)
		S.show("glyphs", at + UP * 3, { tx = "!", c = c, n = 5, mode = "swirl", r = 4, dur = 1.2 })
		-- 1,2 s: risucchia i proiettili nemici vicini
		local taken = 0
		local t0 = 0
		S.loop(function(dt)
			t0 = t0 + dt
			if t0 > 1.2 or not box.Parent then
				return false
			end
			local list = S.projectiles(u, at, 16)
			for i = 1, #list do
				if taken < 6 then
					taken = taken + 1
					S.fx("beamhit", { c = c, pos = list[i].pos })
					S.absorb(list[i])
				end
			end
			return true
		end, 1.4)
		S.seq({
			-- si chiude e trema
			{ 1.2, function()
				S.anim(0.2, function(a)
					open = 120 * (1 - a)
					drawLid()
				end)
				S.anim(0.5, function(a)
					if box.Parent then
						box.CFrame = face * CFrame.new(math.sin(a * 50) * 0.2, 1.1, 0) * CFrame.Angles(0, 0, math.sin(a * 40) * 0.08)
					end
					drawLid()
				end)
			end },
			-- mira bloccata: cerchio d'avviso sul nemico piu' vicino, poi la pioggia di giocattoli
			{ 1.3, function()
				if not (u.alive and box.Parent) then
					return
				end
				local e = S.enemy(u, 40)
				local target = S.ground(e and G.pos(e) or (at + dir * 10))
				S.warn(target, 5, 0.8, c)
				S.say(box, "TE LI RIDO' A FINE ANNO!", Color3.fromRGB(30, 30, 30), 1.2)
				G.after(0.3, function()
					if not (u.alive and box.Parent) then
						return
					end
					open = 120
					drawLid()
					local n = 3 + math.min(taken, 3)
					for i = 1, n do
						local toy = S.part({ shape = (i % 2 == 0) and "Wedge" or "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = TOYS[(i - 1) % 4 + 1], life = 1.6 })
						local land = target + Vector3.new(math.cos(i * 2.1), 0.6, math.sin(i * 2.1)) * 2
						S.fly(toy, at + UP * 2.5, land, 0.5, 7, function()
							S.fx("pop", { pos = land, r = 1.5, c = toy.Color })
							S.fade(toy, 0.4)
						end, 1)
					end
				end, "preside lancio")
				G.after(0.8, function()
					if not u.alive then
						return
					end
					S.show("props", target + UP, { mode = "cube", c = TOYS[1], c2 = TOYS[3], n = 10, r = 5 })
					S.show("label", target + UP * 4, { tx = "RESTITUITO!", c = c, size = 1.1 })
					S.hit(u, target, 5, (6 + math.min(taken, 4)) * k, { knock = 30, stun = 0.5, fx = item.fx, bag = w })
				end, "preside colpo")
			end },
			{ 2.8, function()
				S.fade(box, 0.4)
				S.fade(lid, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			confiscate(ps, item, w)
		end,
	}
end
