-- CANILE (stella J, summon): dalla cuccia escono tre cagnacci che attaccano, come sempre. In piu' la
-- cuccia resta li' e dal tetto salta fuori un OSSO GIGANTE: "RIPORTA!". L'osso vola ad arco e atterra
-- sul nemico (il cerchio a terra dice dove), e tutti i cani ci si tuffano sopra insieme: una nuvola di
-- polvere e zampe, "WOF! WOF! WOF!". Alla fine un cane scappa via con l'osso, "MIO!", e il nemico vola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(190, 70, 50)
	local ROOF = Color3.fromRGB(90, 60, 40)
	local BONE = Color3.fromRGB(245, 240, 225)
	local DUST = Color3.fromRGB(200, 180, 150)

	local function makeBone()
		local parts = {}
		parts[1] = { p = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.8, 0.8), color = BONE, life = 4 }), off = CFrame.new() }
		for s = -1, 1, 2 do
			for t = -1, 1, 2 do
				parts[#parts + 1] = { p = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = BONE, life = 4 }), off = CFrame.new(s * 1.8, 0, t * 0.4) }
			end
		end
		return function(cf)
			for i = 1, #parts do
				if parts[i].p.Parent then
					parts[i].p.CFrame = cf * parts[i].off
				end
			end
		end, parts
	end

	local function fetch(rec, house)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 60))
		local P = S.ground(G.pos(e))
		local A = house.Position + UP * 4
		local put, parts = makeBone()
		put(CFrame.new(A))
		S.say(house, "RIPORTA!", c, 0.9)
		S.warn(P, 5, 0.9, c)
		S.anim(0.8, function(a)
			put(CFrame.new(A:Lerp(P + UP * 1, a) + UP * (10 * 4 * a * (1 - a))) * CFrame.Angles(a * 9, a * 4, 0))
		end)
		-- i cani corrono sull'osso
		local dogs = {}
		for i = 1, #rec.units do
			local b = rec.units[i]
			if b.alive and b.model and b.model.Parent and #dogs < 4 then
				dogs[#dogs + 1] = b
				S.hold(b, 2.4)
				local from = b.pos
				local goal = S.ground(P + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 1.8)
				S.anim(0.75, function(a)
					if b.alive then
						b.pos = S.ground(from:Lerp(goal, S.ease.inOut(a)))
						b.facing = G.flatDir(b.pos, P)
					end
				end)
				S.pose(b.model, "Tail", CFrame.Angles(0, 0.7, 0), 0.15)
			end
		end
		-- la zuffa: tre colpetti nella nuvola di polvere
		for j = 1, 3 do
			G.after(0.8 + (j - 1) * 0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("smoke", P + UP * 2, { c = DUST, n = 6 })
				S.show("label", P + UP * (4 + j), { tx = "WOF!", c = c, size = 0.8 + j * 0.1 })
				S.hit(u, P, 5, 3 * k, { knock = 4, fx = item.fx, bag = rec })
				for i = 1, #dogs do
					if dogs[i].alive and dogs[i].model then
						S.pose(dogs[i].model, "Tail", CFrame.Angles(0, (j % 2 == 0) and 0.7 or -0.7, 0), 0.1)
					end
				end
			end, "canile zuffa")
		end
		-- MIO!: l'osso scappa via, il nemico vola
		G.after(1.9, function()
			local away = S.ground(P + G.flatDir(G.pos(u), P) * 10)
			S.anim(0.5, function(a)
				put(CFrame.new(P:Lerp(away, a) + UP * (1 + 4 * a * (1 - a))) * CFrame.Angles(0, a * 6, 0))
			end, function()
				for i = 1, #parts do
					S.fade(parts[i].p, 0.3)
				end
			end)
			if not (S.alive(rec) and u.alive) then
				return
			end
			if dogs[1] and dogs[1].model then
				S.say(dogs[1].model, "MIO!", c, 0.7)
			end
			S.show("props", P + UP, { c = DUST, n = 8, mode = "ball" })
			S.hit(u, P, 5, 6 * k, { knock = 30, up = 16, fx = item.fx, bag = rec })
		end, "canile mio")
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not u then
				return
			end
			-- la cuccia: dietro ai cani, con il tetto a due falde e la porticina scura
			local d = S.dir(u, rec.ps and rec.ps.aim)
			local base = S.ground(G.pos(u) + d * 3)
			local cf = S.face(base, -d)
			local house = S.part({ size = Vector3.new(4, 3.2, 4), cf = cf * CFrame.new(0, 1.6, 0), color = rec.item.colors[3] or WOOD, mat = "WoodPlanks", life = 10 })
			local r1 = S.part({ shape = "Wedge", size = Vector3.new(4.6, 1.6, 2.4), cf = cf * CFrame.new(0, 4, -1.1), color = ROOF, life = 10 })
			local r2 = S.part({ shape = "Wedge", size = Vector3.new(4.6, 1.6, 2.4), cf = cf * CFrame.new(0, 4, 1.1) * CFrame.Angles(0, math.pi, 0), color = ROOF, life = 10 })
			local door = S.part({ size = Vector3.new(1.8, 2, 0.1), cf = cf * CFrame.new(0, 1.1, 2.02), color = Color3.fromRGB(25, 20, 18), life = 10 })
			S.fx("build", { c = WOOD, pos = base, r = 3 })
			S.say(house, "GRRR...", WOOD, 0.8)
			G.after(9.4, function()
				S.fade(house, 0.5)
				S.fade(r1, 0.5)
				S.fade(r2, 0.5)
				S.fade(door, 0.5)
			end, "canile via")
			G.after(0.5, function()
				fetch(rec, house)
			end, "canile")
			G.after(7, function()
				if house.Parent then
					fetch(rec, house)
				end
			end, "canile")
		end,
	}
end
