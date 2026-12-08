-- HOT DOG (stella B): all'hot dog spuntano quattro zampette e una codina: corre verso il nemico come
-- un bassotto abbaiando, e intanto spruzza ketchup e senape dietro di se': pozze scivolose che
-- diventano attive dopo un attimo. Arrivato, salta e morde (morso piccante), poi spruzza a ventaglio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local KETCHUP = Color3.fromRGB(210, 30, 30)
	local MUSTARD = Color3.fromRGB(255, 205, 30)
	local BUN = Color3.fromRGB(220, 160, 90)
	local SAUSAGE = Color3.fromRGB(170, 70, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(20, 20, 20)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local L = 3.2 * sz
		local dog = S.prop("food_long", "hotdog", { item.colors[1] or BUN, SAUSAGE, MUSTARD }, 1.4 * sz)
		rec.model = dog
		rec.bits = {}
		local pos = S.ground(G.pos(u) + dir * 4)
		S.place(dog, S.face(pos, dir))
		local legs = S.legs(dog, { n = 4, len = 1.1 * sz, color = SAUSAGE, width = 0.7 * sz, stride = 18 })
		rec.legs = legs
		-- occhi davanti e codina dietro (scodinzola)
		local eyes = {
			S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5) * sz, color = WHITE, life = 8 }),
			S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5) * sz, color = WHITE, life = 8 }),
			S.part({ shape = "Ball", size = Vector3.new(0.24, 0.24, 0.24) * sz, color = BLACK, life = 8 }),
			S.part({ shape = "Ball", size = Vector3.new(0.24, 0.24, 0.24) * sz, color = BLACK, life = 8 }),
		}
		local tail = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.3, 0.3) * sz, color = SAUSAGE, life = 8 })
		for _, p in ipairs(eyes) do
			rec.bits[#rec.bits + 1] = p
		end
		rec.bits[#rec.bits + 1] = tail
		S.loop(function(dt, t)
			if not (S.alive(rec) and dog.Parent) then
				for _, p in ipairs(rec.bits) do
					S.remove(p)
				end
				return false
			end
			local cf = S.cf(dog)
			local h = 0.7 * sz
			local head = cf * CFrame.new(0, h, -L * 0.5)
			eyes[1].CFrame = head * CFrame.new(-0.3 * sz, 0.25 * sz, 0)
			eyes[2].CFrame = head * CFrame.new(0.3 * sz, 0.25 * sz, 0)
			eyes[3].CFrame = head * CFrame.new(-0.3 * sz, 0.25 * sz, -0.22 * sz)
			eyes[4].CFrame = head * CFrame.new(0.3 * sz, 0.25 * sz, -0.22 * sz)
			tail.CFrame = cf * CFrame.new(0, h, L * 0.5) * CFrame.Angles(0, math.sin(t * 18) * 0.6, 0) * CFrame.new(0, 0.3 * sz, 0.35 * sz) * CFrame.Angles(0, math.pi / 2, 0.8)
			return true
		end, 8)
		S.say(dog, "BAU! BAU!", MUSTARD, 1)
		S.fx("spawn", { pos = pos, r = 3, c = KETCHUP })

		-- pozze scivolose: attive 0,6 s dopo essere apparse (si vedono prima)
		local puddles = {}
		local function squirt(col)
			if not dog.Parent then
				return
			end
			local cf = S.cf(dog)
			local back = cf.Position - cf.LookVector * L * 0.5 + UP * 0.6 * sz
			local land = S.ground(cf.Position - cf.LookVector * (3 + math.random() * 2) + cf.RightVector * (math.random() - 0.5) * 6)
			local blob = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = col, life = 1 })
			S.fly(blob, back, land, 0.35, 2.5, function()
				S.remove(blob)
				if not S.alive(rec) then
					return
				end
				local p = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 4.4, 4.4), cf = CFrame.new(land + UP * 0.08) * FLAT, color = col, transp = 0.6, life = 5 })
				rec.bits[#rec.bits + 1] = p
				puddles[#puddles + 1] = { part = p, pos = land, born = G.now(), seen = {} }
			end)
		end
		S.loop(function()
			if not S.alive(rec) then
				return false
			end
			local now = G.now()
			local any = false
			for i = 1, #puddles do
				local pd = puddles[i]
				if pd.part.Parent then
					any = true
					if now - pd.born >= 0.6 then
						pd.part.Transparency = 0.1
						for _, h in ipairs(G.targets(u.team, pd.pos, 2.2)) do
							local t = h.u
							if not pd.seen[t] then
								pd.seen[t] = true
								S.hitOne(u, t, 4 * k, { fx = item.fx, knock = 30, stun = 0.6, bag = rec })
								S.show("label", pd.pos + UP * 3, { tx = "SCIVOLONE!", c = pd.part.Color })
							end
						end
					end
				end
			end
			return any or #puddles < 4
		end, 8)

		-- 1) corsa da bassotto con spruzzi
		local nSquirt = 0
		local function bite()
			if not (S.alive(rec) and dog.Parent and u.alive) then
				return
			end
			local e = S.enemy(u, 40)
			if not e then
				return
			end
			local ep = S.ground(G.pos(e))
			S.say(dog, "GRRR!", KETCHUP, 0.7)
			S.warn(ep, 2.6, 0.6, KETCHUP)
			S.seq({
				{ 0.25, function()
					if dog.Parent and legs then
						legs:hop(2 * sz, 0.4)
					end
				end },
				{ 0.6, function()
					if not (S.alive(rec) and dog.Parent) then
						return
					end
					S.fx("bite", { model = dog, pos = ep + UP })
					S.hit(u, ep + UP, 2.6, 8 * k, { fx = item.fx, knock = 25, burn = 1.5, bag = rec })
					S.show("label", ep + UP * 4, { tx = "MORSO PICCANTE!", c = KETCHUP })
				end },
				-- 2) doppio spruzzo a ventaglio: ketchup a sinistra, senape a destra
				{ 1.3, function()
					if not (S.alive(rec) and dog.Parent) then
						return
					end
					local from = S.cf(dog).Position + UP * 0.5
					local d = (e and e.alive) and G.flatDir(from, G.pos(e)) or S.cf(dog).LookVector
					d = Vector3.new(d.X, 0, d.Z).Unit
					local sd = Vector3.new(-d.Z, 0, d.X)
					S.say(dog, "SALSE!", MUSTARD, 0.7)
					S.warn(S.ground(from + d * 7), 5, 0.6, MUSTARD)
					S.seq({
						{ 0.6, function()
							if not (S.alive(rec) and dog.Parent) then
								return
							end
							local d1 = (d + sd * 0.3).Unit
							local d2 = (d - sd * 0.3).Unit
							S.fx("cone", { from = from, dir = d1, range = 12, c = KETCHUP })
							S.fx("cone", { from = from, dir = d2, range = 12, c = MUSTARD })
							S.cone(u, from, d, 12, 50, 6 * k, { fx = item.fx, knock = 15, slow = 2, bag = rec })
						end },
					})
				end },
				-- 3) torna da te scodinzolando e sparisce
				{ 2.4, function()
					if not (dog.Parent and legs) then
						return
					end
					S.say(dog, "BAU!", WHITE, 0.7)
					local home = u.alive and G.pos(u) or S.cf(dog).Position
					legs:go(home, 26)
					S.seq({
						{ 0.9, function()
							if dog.Parent then
								S.show("smoke", dog, { c = BUN, n = 3 })
								legs:stop()
								S.fade(dog, 0.4)
							end
						end },
					})
				end },
			})
		end
		S.seq({
			{ 0.5, function()
				if not (S.alive(rec) and dog.Parent and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local goal = e and G.pos(e) or (pos + dir * 16)
				local d = G.flatDir(S.cf(dog).Position, goal)
				local arrived = false
				legs:go(S.ground(goal - d * 3), 18 * (item.speedMul or 1), function()
					if not arrived then
						arrived = true
						bite()
					end
				end)
				for i = 1, 4 do
					G.after(0.15 + (i - 1) * 0.5, function()
						if S.alive(rec) and not arrived then
							nSquirt = nSquirt + 1
							squirt((nSquirt % 2 == 1) and KETCHUP or MUSTARD)
						end
					end, "hotdog spruzzo")
				end
				-- se non arriva in tempo, morde lo stesso
				G.after(2.4, function()
					if not arrived then
						arrived = true
						if legs then
							legs.token = nil
							legs.moving = false
						end
						bite()
					end
				end, "hotdog morso")
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			local u = S.owner(rec)
			dir = dir and Vector3.new(dir.X, 0, dir.Z) or S.dir(u)
			if dir.Magnitude < 0.01 then
				dir = S.dir(u)
			end
			run(rec, spot or S.front(u, 8), dir.Unit)
		end,
		onEnd = function(rec)
			if rec.legs then
				rec.legs:stop()
			end
			for _, p in ipairs(rec.bits or {}) do
				S.remove(p)
			end
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
		end,
	}
end
