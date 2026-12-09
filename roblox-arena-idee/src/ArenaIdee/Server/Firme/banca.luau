-- BANCA (stella D, cosa dal cielo): la banca cade dal cielo e resta piantata li'. Appena atterra, sul
-- davanti si spalanca la porta tonda del caveau "CAVEAU APERTO!": un cerchio dorato segna dove arriva
-- la pioggia di monete e banconote, che investe chi c'e' sotto. Le monete restano a terra a luccicare
-- (un'esca!)... poi il cerchio diventa rosso, la porta si richiude "CLANG!" e dal cielo cade una
-- gabbia di sbarre su chi si e' fermato a raccogliere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local CASH = Color3.fromRGB(90, 190, 100)
	local STEEL = Color3.fromRGB(120, 125, 135)

	local function vault(rec, unit)
		local u = S.owner(rec)
		print("DBG0", u and u.alive, unit and unit.alive, S.alive(rec))
		if not (u and u.alive and unit and unit.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cg = G.fxColor(item.fx, item.colors[2] or GOLD)
		local bp = S.ground(unit.pos)
		local t = G.nearestEnemy(u.team, bp, 45)
		local dir = t and G.flatDir(bp, G.pos(t)) or G.flatDir(bp, G.pos(u))
		if dir.Magnitude < 0.1 then
			dir = Vector3.new(0, 0, -1)
		end
		local door0 = bp + dir * ((unit.radius or 6) + 0.8) + UP * 4
		local zone = S.ground(t and G.pos(t) or door0 + dir * 10)
		if (zone - bp).Magnitude < (unit.radius or 6) + 4 then
			zone = S.ground(door0 + dir * 10)
		end
		-- la porta tonda del caveau, con il cardine a lato
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local hinge = door0 + side * 3.5
		local door = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 7, 7), color = STEEL, mat = "DiamondPlate", life = 4.5 })
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.5, 2.5), color = cg, mat = "Metal", life = 4.5 })
		local ang = 0
		local function placeDoor()
			if door.Parent then
				local cf = CFrame.lookAt(hinge, hinge + dir) * CFrame.Angles(0, ang, 0) * CFrame.new(-3.5, 0, 0)
				door.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
				wheel.CFrame = cf * CFrame.new(0, 0, -0.5) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(ang * 3, 0, 0)
			end
		end
		placeDoor()
		S.say(door, "CAVEAU APERTO!", cg, 1.2)
		S.anim(0.5, function(a)
			ang = -1.9 * S.ease.back(a)
			placeDoor()
		end)
		S.warn(zone, 6, 0.8, cg)
		local loot = {}
		S.seq({
			-- la pioggia di soldi
			{ 0.4, function()
				for i = 1, 12 do
					local coin = i % 3 ~= 0
					local p = S.part({ shape = coin and "Cylinder" or nil, size = coin and Vector3.new(0.25, 1.1, 1.1) or Vector3.new(1.6, 0.1, 0.8), color = coin and cg or CASH, mat = coin and "Metal" or "SmoothPlastic", life = 3.6 })
					local land = zone + Vector3.new(math.random(-50, 50) / 10, 0.2, math.random(-50, 50) / 10)
					loot[#loot + 1] = p
					S.fly(p, door0, land, 0.4 + (i % 4) * 0.05, 6, nil, 2)
				end
			end },
			{ 0.8, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.show("glyphs", zone + UP * 2, { tx = "$", c = cg, n = 10, mode = "burst" })
				local e = S.enemy(u, 80); print("DBG1", zone, e and G.pos(e), bp, unit.radius, S.hit(u, zone, 6, 7 * k, { knock = 35, fx = item.fx, bag = rec }))
				S.show("sparkle", zone, { c = cg, n = 12 })
			end },
			-- la trappola: avviso rosso, porta che sbatte, gabbia che cade
			{ 2.0, function()
				S.warn(zone, 4.5, 0.7, Color3.fromRGB(255, 60, 50))
				S.anim(0.3, function(a)
					ang = -1.9 * (1 - a)
					placeDoor()
				end)
			end },
			{ 2.3, function()
				S.show("label", door0 + UP * 3, { tx = "CLANG!", c = STEEL })
				S.shake(door0, 1)
			end },
			{ 2.7, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				for i = 1, 6 do
					local a = i / 6 * math.pi * 2
					local p = zone + Vector3.new(math.cos(a) * 4, 0, math.sin(a) * 4)
					local bar = S.part({ size = Vector3.new(0.4, 6, 0.4), cf = CFrame.new(p + UP * 3), color = STEEL, mat = "Metal", life = 2 })
					S.fly(bar, p + UP * 14, p + UP * 3, 0.15, 0)
					S.remove(bar, 1.6)
				end
				local n = S.hit(u, zone, 4.5, 9 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = rec })
				S.show("label", zone + UP * 7, { tx = n > 0 and "PRESO CON LE MANI NEL SACCO!" or "CHIUSO!", c = cg })
				for i = 1, #loot do
					if loot[i].Parent then
						S.fade(loot[i], 0.5)
					end
				end
			end },
		})
	end

	return {
		spec = { speed = 0 },
		onLand = function(rec, unit)
			S.seq({
				{ 0.4, function()
					vault(rec, unit)
				end },
			})
		end,
	}
end
