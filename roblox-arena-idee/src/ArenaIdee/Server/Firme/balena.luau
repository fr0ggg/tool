-- BALENA (stella A): per un attimo il terreno davanti a te diventa mare. La balena affiora, lo spruzzo
-- dello sfiatatoio sbalza i nemici in aria, poi salta fuori in primo piano (cinematica) e ricade di pancia
-- con uno SPLASH enorme che travolge tutti; infine si rituffa e il mare sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(40, 120, 220)
	local FOAM = Color3.fromRGB(220, 240, 255)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.6, 2.5)
		local radius = (item.p and item.p.radius) or 16
		local R = math.clamp(radius * math.sqrt(size), 10, 22)
		local c = G.fxColor(item.fx, SEA)
		local t0 = G.Ideas and G.Ideas.enemyInFront and G.Ideas.enemyInFront(u, G.pos(u), dir, 40)
		local center = t0 and S.ground(G.pos(t0)) or S.ground(spot + dir * 6)
		-- il mare: disco blu che si allarga + schiuma
		local sea = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2, 2), cf = CFrame.new(center + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = SEA, mat = "Glass", transp = 0.25, life = 6 })
		local foam = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2, 2), cf = CFrame.new(center + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2), color = FOAM, transp = 0.6, life = 6 })
		rec.parts = { sea, foam }
		S.anim(0.7, function(a)
			local d = 2 + R * 2 * S.ease.out(a)
			if sea.Parent then
				sea.Size = Vector3.new(0.2, d, d)
			end
			if foam.Parent then
				foam.Size = Vector3.new(0.25, d * 0.5, d * 0.5)
			end
		end)
		S.say(center + UP * 3, "BLUB BLUB...", FOAM, 1.2)
		S.fx("poof", { pos = center, r = 4, c = FOAM })
		-- avviso dello spruzzo (1,5 s) al centro
		S.warn(center, 7, 1.5, c)
		local Hw = math.clamp(6 * size, 4, 16)
		local whale = S.model(item, { height = Hw })
		rec.model = whale
		local face = S.face(center, dir)
		local under = face * CFrame.new(0, -Hw * 1.5, 0)
		S.place(whale, under)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.seq({
			-- 1) affiora
			{ 0.9, function()
				if not (S.alive(rec) and whale.Parent) then
					return
				end
				S.anim(0.5, function(a)
					if whale.Parent then
						S.place(whale, face * CFrame.new(0, -Hw * 1.5 + Hw * 1.1 * S.ease.out(a), 0))
					end
				end)
				S.fx("poof", { pos = center, r = Hw, c = FOAM })
			end },
			-- 2) spruzzo dello sfiatatoio: sbalza in aria
			{ 1.5, function()
				if not (S.alive(rec) and u and u.alive) then
					return
				end
				S.say(center + UP * 6, "PFFFSHHH!", FOAM, 1)
				S.fx("geyser", { pos = center, r = 7, c = c })
				local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.5, 2.5), color = FOAM, mat = "Glass", transp = 0.3, life = 1.2 })
				S.anim(0.5, function(a)
					if col.Parent then
						local len = 2 + 16 * S.ease.out(a)
						col.Size = Vector3.new(len, 2.5 + a, 2.5 + a)
						col.CFrame = CFrame.new(center + UP * (len * 0.5)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					S.fade(col, 0.5)
				end)
				local _, list = S.hit(u, center, 7, 6 * k, { knock = 0, fx = item.fx, bag = rec })
				for i = 1, #list do
					G.knock(list[i].u, UP * 80 + G.flatDir(center, G.pos(list[i].u)) * 10)
				end
				-- avviso della panciata, per tutto il salto
				S.warn(center, R * 0.8, 1.4, c)
			end },
			-- 3) salto fuori dall'acqua, in primo piano
			{ 1.9, function()
				if not (S.alive(rec) and whale.Parent) then
					return
				end
				if u then
					S.cine(u, {
						title = "SPLASH!",
						c = FOAM,
						shots = {
							{ from = center - dir * (Hw * 1.6) + side * Hw * 0.6 + UP * 1, at = center + UP * Hw * 1.2, t = 1.0, fov = 60 },
							{ from = center + side * Hw * 2.6 + UP * Hw * 0.6, at = center + UP * 3, t = 1.0, fov = 55 },
						},
					})
				end
				S.fx("geyser", { pos = center, r = Hw, c = FOAM })
				local from = center - dir * Hw * 0.6
				local to = center + dir * Hw * 0.2
				local peak = 14 + Hw * 0.5
				S.anim(1.0, function(a)
					if whale.Parent then
						local p = from:Lerp(to, a) + UP * (-Hw * 0.4 * (1 - a) + 0.3 * a + peak * 4 * a * (1 - a))
						local pitch = (0.5 - a) * 1.8
						S.place(whale, S.face(p, dir) * CFrame.Angles(pitch, 0, math.sin(a * math.pi) * 0.3))
					end
				end)
				S.say(center + UP * (peak + Hw), "WHOOOSH!", FOAM, 0.8)
			end },
			-- 4) panciata: SPLASH che travolge
			{ 2.9, function()
				if not (S.alive(rec) and u and u.alive) then
					return
				end
				S.say(center + UP * 6, "SPLAAASH!", FOAM, 1.2)
				S.fx("blast", { pos = center, r = R, c = c })
				S.fx("geyser", { pos = center, r = R * 0.7, c = FOAM })
				S.fx("nova", { pos = center, r = R, c = FOAM, big = true })
				S.shake(center, 3)
				S.hit(u, center, R * 0.8, 16 * k, { knock = 70, fx = item.fx, bag = rec })
			end },
			-- 5) si rituffa e il mare sparisce
			{ 3.5, function()
				if whale.Parent then
					local start = S.cf(whale)
					S.say(center + UP * 3, "GLU GLU!", FOAM, 0.8)
					S.anim(0.8, function(a)
						if whale.Parent then
							S.place(whale, start * CFrame.new(0, -Hw * 1.6 * a, 0))
						end
					end, function()
						S.remove(whale)
					end)
				end
			end },
			{ 4.2, function()
				S.anim(0.6, function(a)
					local d = 2 + R * 2 * (1 - a)
					if sea.Parent then
						sea.Size = Vector3.new(0.2, d, d)
					end
					if foam.Parent then
						foam.Size = Vector3.new(0.25, d * 0.5, d * 0.5)
					end
				end, function()
					S.remove(sea)
					S.remove(foam)
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.2
			rec.expires = G.now() + 5.2
			local u = S.owner(rec)
			dir = dir or S.dir(u)
			run(rec, spot or S.front(u, 10), dir)
		end,
		onEnd = function(rec)
			if rec.parts then
				for i = 1, #rec.parts do
					S.remove(rec.parts[i])
				end
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
