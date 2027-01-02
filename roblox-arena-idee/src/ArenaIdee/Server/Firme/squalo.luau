-- SQUALO (stella A): arriva nuotando sotto terra, si vede solo la pinna che taglia il prato.
-- Mossa: si rituffa nel terreno, la pinna corre verso il nemico lasciando un solco; sotto di lui
-- compare un vortice d'acqua (avviso), poi lo squalo salta fuori a bocca spalancata, lo ingoia
-- e dopo un attimo lo risputa lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 160, 255)
	local DIRT = Color3.fromRGB(110, 80, 55)

	-- pinna: un cuneo grigio che scorre sul terreno (lascia un solco di zolle)
	local function makeFin(h, color)
		local s = math.clamp(h * 0.5, 1.2, 4)
		return S.part({ size = Vector3.new(0.35, s, s * 1.3), shape = "Wedge", color = color, life = 6 })
	end

	local function finAt(fin, pos, dir)
		local s = fin.Size.Y
		fin.CFrame = CFrame.lookAt(pos + UP * (s * 0.45), pos + UP * (s * 0.45) - dir)
	end

	-- nuota sotto terra da "from" a "to" (la pinna fuori); fine() all'arrivo
	local function swim(me, fin, from, to, time, done)
		local dir = G.flatDir(from, to)
		local nextClod = 0
		S.anim(time, function(a)
			if not (fin.Parent and me.alive) then
				return
			end
			local p = S.ground(from:Lerp(to, a))
			finAt(fin, p, dir)
			me.pos = p
			if a >= nextClod then
				nextClod = a + 0.2
				S.part({ size = Vector3.new(1.4, 0.35, 1.4), cf = CFrame.new(p + UP * 0.1) * CFrame.Angles(0, math.random() * 6, 0), color = DIRT, mat = "Ground", life = 1.6 })
				S.fx("poof", { pos = p, r = 1.5, c = DIRT })
			end
		end, done)
	end

	local function attack(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive) then
			return false
		end
		local h = math.clamp(me.height or 3, 2, 12)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local speed0 = me.speed
		me.dash = nil
		me.speed = 0
		me.busy = true
		-- 1) si tuffa nel terreno
		local start = me.pos
		S.fx("uproot", { pos = start, r = h * 0.6 })
		S.say(model, "SPLOSH!", c, 0.7)
		S.anim(0.35, function(a)
			if me.alive then
				me.hover = -h * 1.2 * a
			end
		end)
		local fin = makeFin(h, item.colors[1] or Color3.fromRGB(120, 130, 140))
		finAt(fin, S.ground(start), me.facing or Vector3.new(0, 0, -1))
		local function restore()
			me.speed = speed0
			me.untargetable = nil
			me.busy = nil
			me.hover = 0
			if fin.Parent then
				fin:Destroy()
			end
		end
		S.seq({
			{ 0.35, function()
				if not (me.alive and t.alive) then
					restore()
					return
				end
				me.untargetable = true
				local goal = S.ground(G.pos(t))
				local dist = (goal - start).Magnitude
				-- 2) la pinna corre verso il nemico
				swim(me, fin, start, goal, math.clamp(dist / 30, 0.4, 1.1), function()
					if not me.alive then
						restore()
						return
					end
					-- 3) vortice d'acqua sotto il bersaglio: avviso
					local at = S.ground(goal)
					S.warn(at, 5, 0.7, c)
					S.fx("vortex", { pos = at, r = 4, c = c, time = 0.7 })
					S.say(at + UP * 2, "...", Color3.new(1, 1, 1), 0.6)
					S.seq({
						{ 0.7, function()
							if fin.Parent then
								fin:Destroy()
							end
							if not me.alive then
								restore()
								return
							end
							-- 4) salta fuori a bocca spalancata
							me.untargetable = nil
							me.pos = at
							S.fx("geyser", { pos = at, r = 5, c = c })
							S.shake(at, 1.5)
							S.pose(model, "Jaw", CFrame.Angles(math.rad(40), 0, 0), 0.12)
							S.pose(model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.12)
							S.anim(0.7, function(a)
								if me.alive then
									me.hover = -h + (h * 2.2) * math.sin(a * math.pi) + h * a
								end
							end, function()
								if me.alive then
									me.hover = 0
								end
							end)
							local n, list = S.hit(me, at, 5, 12 * k, { knock = 0, fx = item.fx, bag = rec })
							S.say(model, n > 0 and "GLOM!" or "CHOMP!", Color3.new(1, 1, 1), 0.9)
							-- 5) ingoiato: tirato su e tenuto fermo un attimo...
							local eaten = {}
							for i = 1, #list do
								local o = list[i].u
								if o.alive then
									eaten[#eaten + 1] = o
									G.knock(o, UP * 55)
									S.status(o, "stun", 0.8, 1, me)
								end
							end
							S.pose(model, "Jaw", CFrame.new(), 0.15)
							-- ...e risputato lontano
							S.seq({
								{ 0.75, function()
									if not me.alive then
										restore()
										return
									end
									S.pose(model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.1)
									local away = G.flatDir(G.pos(S.owner(rec) or me), at)
									if away.Magnitude < 0.1 then
										away = me.facing or Vector3.new(0, 0, -1)
									end
									for i = 1, #eaten do
										local o = eaten[i]
										if o.alive then
											S.hit(me, G.pos(o), 0.5, 6 * k, { knock = 0, bag = rec })
											G.knock(o, away * 90 + UP * 35)
											S.fx("poof", { pos = G.pos(o), r = 2.5, c = c })
										end
									end
									if #eaten > 0 then
										S.say(model, "PTUI!", c, 0.8)
									end
									S.fx("pulse", { pos = at, r = 6, c = c })
								end },
								{ 1.0, function()
									if model.Parent then
										S.pose(model, "Jaw", CFrame.new(), 0.2)
										S.pose(model, "Head", CFrame.new(), 0.2)
									end
									restore()
								end },
							})
						end },
					})
				end)
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			local me = rec.units[1]
			if not (u and me and me.model) then
				return
			end
			local h = math.clamp(me.height or 3, 2, 12)
			local p = G.pos(me)
			local dir = G.flatDir(G.pos(u), p)
			if dir.Magnitude < 0.1 then
				dir = S.dir(u)
			end
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local c = G.fxColor(rec.item.fx, WATER)
			-- entrata: tutti gli squali partono sotto terra, la pinna arriva di lato
			for _, s in ipairs(rec.units) do
				if s.alive then
					local speed0 = s.speed
					s.speed = 0
					s.hover = -h * 1.3
					s.untargetable = true
					local goal = s.pos
					local from = S.ground(goal - side * 14 - dir * 4)
					local fin = makeFin(h, rec.item.colors[1] or Color3.fromRGB(120, 130, 140))
					finAt(fin, from, G.flatDir(from, goal))
					swim(s, fin, from, goal, 1.1, function()
						if fin.Parent then
							fin:Destroy()
						end
						if not s.alive then
							return
						end
						s.untargetable = nil
						S.fx("geyser", { pos = goal, r = 4, c = c })
						S.say(s.model, "SPLASH!", c, 0.9)
						S.pose(s.model, "Jaw", CFrame.Angles(math.rad(35), 0, 0), 0.12)
						-- salta fuori e ricade: spinge chi e' vicino (niente danni all'entrata)
						for _, e in ipairs(G.targets(u.team, goal, 6)) do
							G.knock(e.u, G.flatDir(goal, G.pos(e.u)) * 35 + UP * 25)
						end
						S.anim(0.6, function(a)
							if s.alive then
								s.hover = -h + h * 2.4 * math.sin(a * math.pi) + h * a
							end
						end, function()
							if s.alive then
								s.hover = 0
								s.speed = speed0
								S.pose(s.model, "Jaw", CFrame.new(), 0.2)
							end
						end)
					end)
				end
			end
			S.cine(u, {
				title = "PINNA IN VISTA!",
				c = c,
				shots = {
					{ from = p - side * 4 + dir * 6 + UP * 1.2, at = p - side * 12 + UP * 0.8, to = p - dir * 2 + side * 3 + UP * 1.2, t = 1.1, fov = 50 },
					{ from = p + dir * 9 + UP * 2, at = p + UP * h, t = 0.9, fov = 60 },
				},
			})
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 35,
				pause = 3.2,
				fn = function(me, t)
					if me.busy then
						return false
					end
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
