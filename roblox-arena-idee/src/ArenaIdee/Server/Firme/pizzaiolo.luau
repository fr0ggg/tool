-- PIZZAIOLO (stella E, lancio): alle tue spalle spunta da terra un forno a legna col fuoco acceso.
-- Attorno al nemico si disegna un bersaglio a cerchi come sul ghiaccio (l'avviso), poi la pala
-- esce tre volte dal forno ("SFORNO!") e fa scivolare a terra tre pizze fumanti a ventaglio, come
-- pietre che rallentano: scottano chi travolgono. Quella arrivata piu' lontano si gonfia e scoppia
-- in una nuvola di farina che rallenta chi c'e' dentro ("PUFF!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(170, 80, 50)
	local FIRE = Color3.fromRGB(255, 140, 40)
	local FLOUR = Color3.fromRGB(250, 246, 235)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cDough = item.colors[1] or Color3.fromRGB(230, 190, 120)
			local cTop = item.colors[2] or Color3.fromRGB(210, 40, 30)
			local cHot = G.fxColor(item.fx, FIRE)
			dir = S.dir(u, rec.ps.aim)
			local ov = S.ground(G.pos(u) - dir * 4)
			-- il forno: cupola, bocca col fuoco, comignolo (sale da terra)
			local dome = S.part({ shape = "Ball", size = Vector3.new(5, 5, 5), color = BRICK, mat = "Brick", life = 5.5 })
			local mouth = S.part({ size = Vector3.new(2, 1.4, 0.4), color = Color3.fromRGB(30, 20, 15), life = 5.5 })
			local fire = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cHot, neon = true, life = 5.5 })
			local chim = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.7, 0.7), color = BRICK, mat = "Brick", life = 5.5 })
			S.anim(0.4, function(a)
				local y = -2.5 + S.ease.back(a) * 2.5
				local cf = S.face(ov + UP * y, dir)
				dome.CFrame = cf
				mouth.CFrame = cf * CFrame.new(0, 0.9, -2.2)
				fire.CFrame = cf * CFrame.new(0, 0.9, -1.6)
				chim.CFrame = cf * CFrame.new(0, 2.8, 0.8) * FLAT
			end)
			S.show("smoke", ov + UP * 4, { c = Color3.fromRGB(120, 120, 120), n = 6, dur = 2 })
			G.after(3.4, function()
				S.fade(dome, 0.6)
				S.fade(mouth, 0.6)
				S.fade(fire, 0.6)
				S.fade(chim, 0.6)
			end, "pizzaiolo forno")
			local peel = S.part({ size = Vector3.new(0.3, 0.2, 4), color = Color3.fromRGB(150, 110, 60), mat = "Wood", life = 3 })
			local blade = S.part({ size = Vector3.new(2, 0.15, 2), color = Color3.fromRGB(170, 130, 80), mat = "Wood", life = 3 })
			local launchAt = S.ground(G.pos(u) + dir * 2)
			local house, dist = nil, 14
			local pizzas = {}
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				house = e and S.ground(G.pos(e)) or S.front(u, 14)
				dir = G.flatDir(launchAt, house)
				dist = math.clamp((house - launchAt).Magnitude, 8, 30)
				for i = 1, 3 do
					S.part({ shape = "Cylinder", size = Vector3.new(0.1, i * 2.4, i * 2.4), cf = CFrame.new(house + UP * (0.06 + 0.02 * (3 - i))) * FLAT,
						color = (i == 2) and Color3.new(1, 1, 1) or cHot, neon = i ~= 2, transp = 0.3, life = 2.6 })
				end
				S.warn(house, 3.6, 0.9, cHot)
				S.say(dome, "SFORNO!", cHot, 0.9)
			end, "pizzaiolo")
			for i = 1, 3 do
				G.after(0.3 + i * 0.4, function()
					if not (S.alive(rec) and u.alive and house) then
						return
					end
					local ang = math.rad((i - 2) * 9)
					local d = (CFrame.Angles(0, ang, 0) * CFrame.new(dir)).Position
					local L = dist + (math.random() * 6 - 3)
					-- la pala esce dalla bocca e appoggia la pizza
					S.anim(0.2, function(a)
						local p = ov + UP * 0.9 + d * (2.4 + a * 3)
						peel.CFrame = S.face(p - d * 2, d)
						blade.CFrame = S.face(p + UP * -0.1, d)
					end)
					local base = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2.6, 2.6), color = cDough, life = 4 })
					local top = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.1, 2.1), color = cTop, life = 4 })
					local from = launchAt + d * 1 + UP * 0.25
					local last, seen = from, {}
					local pz = { base = base, top = top }
					pizzas[#pizzas + 1] = pz
					S.show("smoke", from + UP, { c = FLOUR, n = 3 })
					S.anim(1.1, function(a)
						if not base.Parent then
							return
						end
						local p = from + d * L * S.ease.out(a)
						base.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 9, 0) * FLAT
						top.CFrame = base.CFrame * CFrame.new(0.05, 0, 0)
						if u.alive then
							S.sweep(u, last, p, 1.6, 4 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
						end
						last = p
						pz.pos = p
						pz.L = L
					end)
				end, "pizzaiolo pizza")
			end
			-- la piu' lontana si gonfia e scoppia di farina
			G.after(2.6, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local best
				for i = 1, #pizzas do
					if pizzas[i].pos and (not best or pizzas[i].L > best.L) then
						best = pizzas[i]
					end
				end
				if not best then
					return
				end
				local at = S.ground(best.pos)
				S.warn(at, 4.5, 0.6, FLOUR)
				S.say(at + UP * 2, "SSSH...", cHot, 0.6)
				S.anim(0.6, function(a)
					if best.base.Parent then
						best.base.Size = Vector3.new(0.25 + a * 1.2, 2.6 + a * 1.2, 2.6 + a * 1.2)
					end
				end, function()
					S.remove(best.base)
					S.remove(best.top)
					if not u.alive then
						return
					end
					S.fx("cloud", { pos = at, r = 4.5, c = FLOUR, time = 1.5 })
					S.show("label", at + UP * 4, { tx = "PUFF!", c = cHot, size = 1.2 })
					S.hit(u, at, 4.5, 6 * k, { knock = 14, slow = 2, fx = item.fx, bag = rec })
				end)
				for i = 1, #pizzas do
					if pizzas[i] ~= best then
						S.fade(pizzas[i].base, 0.6)
						S.fade(pizzas[i].top, 0.6)
					end
				end
			end, "pizzaiolo farina")
		end,
	}
end
