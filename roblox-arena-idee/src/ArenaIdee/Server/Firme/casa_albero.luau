-- CASA SULL'ALBERO (stella D): un albero spunta sotto i tuoi piedi e ti porta in alto, con la casetta
-- di legno in cima (porticina, finestra accesa, tetto a punta). Dalla finestra si apre lo sportello e
-- partono due pigne e un palloncino d'acqua (cerchio d'avviso per ognuno: "TOC!", "SPLASH!"). Alla fine
-- srotoli la scala di corda verso il nemico: chi ci sta sopra inciampa ("INCIAMPO!"). Poi l'albero
-- torna sottoterra e ti rimette giu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(110, 75, 45)
	local PLANK = Color3.fromRGB(190, 140, 85)
	local ROOF = Color3.fromRGB(170, 60, 45)
	local ROPE = Color3.fromRGB(215, 185, 120)
	local WATER = Color3.fromRGB(80, 170, 255)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			dir = dir or S.dir(u)
			local leaf = item.colors[1] or Color3.fromRGB(80, 160, 60)
			local base = S.ground(G.pos(u))
			local H = 11 * math.clamp(item.size or 1, 0.8, 1.6)
			local trunk = S.part({ shape = "Cylinder", size = Vector3.new(1, 2, 2), color = BARK, mat = "Wood", life = 8.2 })
			local floor = S.part({ size = Vector3.new(7, 0.6, 7), color = PLANK, mat = "Wood", solid = true, life = 8.2 })
			local house = S.part({ size = Vector3.new(4, 3.4, 4), color = PLANK, mat = "WoodPlanks", life = 8.2 })
			local roof = S.part({ shape = "Wedge", size = Vector3.new(4.6, 2, 4.8), color = ROOF, life = 8.2 })
			local win = S.part({ size = Vector3.new(1.4, 1.2, 0.2), color = Color3.fromRGB(255, 220, 120), neon = true, life = 8.2 })
			local shutter = S.lid(house, { size = Vector3.new(1.6, 1.4, 0.15), pos = Vector3.new(0.6, 0.4, -2.1), hinge = Vector3.new(-0.8, 0, 0), color = BARK, axis = "y" })
			local crown = {}
			for i = 1, 3 do
				crown[i] = S.part({ shape = "Ball", size = Vector3.new(6, 6, 6), color = leaf, mat = "Grass", life = 8.2 })
			end
			local grow = 0
			local face = S.face(base, dir)
			S.loop(function()
				if not (S.alive(rec) and floor.Parent) then
					return false
				end
				local h = math.max(0.3, H * grow)
				trunk.Size = Vector3.new(h, 1.8, 1.8)
				trunk.CFrame = face * CFrame.new(0, h / 2, 1.5) * FLAT
				floor.CFrame = face * CFrame.new(0, h, 0)
				house.CFrame = face * CFrame.new(1.2, h + 2, 1.2)
				roof.CFrame = face * CFrame.new(1.2, h + 4.7, 1.2)
				win.CFrame = face * CFrame.new(1.8, h + 2.4, -0.85)
				for i = 1, 3 do
					crown[i].CFrame = face * CFrame.new(-2.5 + i * 1.8, h + 4 + (i % 2) * 1.5, 3.5)
				end
				return true
			end, 8.2)
			S.show("smoke", base, { c = BARK, n = 8, r = 2 })
			S.anim(1, function(a)
				grow = S.ease.back(a)
			end)
			S.ride(u, floor, 6.2)
			S.say(floor, "SU, IN CASETTA!", leaf, 1)

			local function lob(i)
				if not (S.alive(rec) and u.alive and win.Parent) then
					return
				end
				local balloon = i == 3
				local e = S.enemy(u, 45)
				local land = e and S.ground(G.pos(e)) or S.ground(base + dir * (12 + i * 3))
				local aimAt = e and G.pos(e) or land
				local r = balloon and 5 or 3
				S.warn(land, r, 0.7, balloon and WATER or BARK)
				shutter:open(0.25, 100)
				local ammo = S.part({ shape = "Ball", size = balloon and Vector3.new(1.6, 1.8, 1.6) or Vector3.new(0.9, 1.3, 0.9),
					color = balloon and WATER or BARK, mat = balloon and "Glass" or "Wood", transp = balloon and 0.2 or 0, life = 2 })
				G.after(0.2, function()
					S.fly(ammo, win.Position, land + UP * 0.5, 0.5, 6, function()
						S.remove(ammo)
						shutter:close(0.2)
						if not u.alive then
							return
						end
						S.show("label", land + UP * 3, { tx = balloon and "SPLASH!" or "TOC!", c = balloon and WATER or PLANK })
						if balloon then
							S.show("props", land, { mode = "ball", c = WATER, n = 10, r = 5, size = 0.35 })
							S.hit(u, aimAt, r, 6 * k, { knock = 20, slow = 1.5, fx = item.fx, bag = rec })
						else
							S.hit(u, aimAt, r, 5 * k, { knock = 15, fx = item.fx, bag = rec })
						end
					end, 3)
				end, "firma")
			end

			S.seq({
				{ 1.3, function() lob(1) end },
				{ 2.2, function() lob(2) end },
				{ 3.1, function() lob(3) end },
				{ 4.3, function()
					-- la scala di corda srotolata verso il nemico
					if not (S.alive(rec) and u.alive and floor.Parent) then
						return
					end
					local e = S.enemy(u, 30)
					local d = e and G.flatDir(base, G.pos(e)) or dir
					local a, b = base + d * 2, S.ground(base + d * 16)
					for i = 0, 3 do
						S.warn(S.ground(a:Lerp(b, (i + 0.5) / 4)), 2.6, 0.7, ROPE)
					end
					S.say(floor, "SCALA GIU'!", ROPE, 0.8)
					local from = floor.Position
					for i = 1, 6 do
						local spotI = S.ground(a:Lerp(b, i / 6)) + UP * 0.2
						local rung = S.part({ size = Vector3.new(2.6, 0.25, 0.35), color = ROPE, mat = "Fabric", cf = CFrame.new(from), life = 3.2 })
						S.fly(rung, from, spotI, 0.3 + i * 0.07, 2)
						S.remove(rung, 3)
					end
					G.after(0.75, function()
						if not u.alive then
							return
						end
						local n = S.line(u, a, b, 2.6, 6 * k, { knock = 10, up = 15, stun = 0.8, fx = item.fx, bag = rec })
						if n > 0 then
							S.show("label", b + UP * 3, { tx = "INCIAMPO!", c = ROPE })
						end
					end, "firma")
				end },
				{ 6.3, function()
					S.unride(u)
					S.anim(1, function(a)
						grow = 1 - a
					end)
					S.show("smoke", base, { c = BARK, n = 8, r = 2 })
				end },
			})
		end,
	}
end
