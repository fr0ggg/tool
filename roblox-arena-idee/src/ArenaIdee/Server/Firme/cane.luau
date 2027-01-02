-- CANE (stella A): scodinzola e abbaia in camera. Mossa: scava una buca e sparisce; sotto il
-- nemico la terra ribolle (avviso), il cane spunta fuori e lo morde alla caviglia (rallenta).
-- Poi gli corre intorno stendendo il guinzaglio a cerchio, e tira: chi resta dentro e' legato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(120, 85, 55)
	local LEASH = Color3.fromRGB(220, 50, 60)

	local function wag(model, times)
		for i = 1, times do
			S.seq({
				{ (i - 1) * 0.15, function()
					if model.Parent then
						S.pose(model, "Tail", CFrame.Angles(0, math.rad((i % 2 == 0) and -35 or 35), 0), 0.12)
					end
				end },
			})
		end
		S.seq({
			{ times * 0.15, function()
				if model.Parent then
					S.pose(model, "Tail", CFrame.new(), 0.15)
				end
			end },
		})
	end

	local function hole(pos, r)
		return S.part({ size = Vector3.new(0.15, r * 2, r * 2), cf = CFrame.new(pos + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), shape = "Cylinder", color = Color3.fromRGB(45, 30, 20), life = 3 })
	end

	local function attack(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive) or me.busy then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, LEASH)
		local h = math.clamp(me.height or 3, 1.5, 10)
		local speed0 = me.speed
		me.busy = true
		me.dash = nil
		me.speed = 0
		local function restore()
			me.busy = nil
			me.speed = speed0
			me.untargetable = nil
			me.hover = 0
		end
		-- 1) scava e sparisce
		local start = me.pos
		S.pose(model, "Head", CFrame.Angles(math.rad(30), 0, 0), 0.2)
		S.say(model, "SCAV SCAV!", DIRT, 0.8)
		hole(start, h * 0.5)
		for i = 0, 2 do
			S.seq({
				{ i * 0.15, function()
					S.fx("poof", { pos = start - (me.facing or Vector3.new(0, 0, -1)) * h * 0.5, r = 1.5, c = DIRT })
				end },
			})
		end
		S.anim(0.45, function(a)
			if me.alive then
				me.hover = -h * 1.3 * a
			end
		end, function()
			if me.alive then
				me.untargetable = true
			end
		end)
		S.seq({
			-- 2) la terra ribolle sotto il nemico (avviso 0,7 s)
			{ 0.5, function()
				if not (me.alive and t.alive) then
					restore()
					return
				end
				local at = S.ground(G.pos(t))
				S.warn(at, 3.5, 0.7, DIRT)
				for i = 0, 3 do
					S.seq({
						{ i * 0.17, function()
							S.fx("poof", { pos = at + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 2, r = 1.2, c = DIRT })
						end },
					})
				end
				-- 3) spunta e morde la caviglia
				S.seq({
					{ 0.7, function()
						if not me.alive then
							restore()
							return
						end
						me.pos = at
						me.untargetable = nil
						hole(at, h * 0.5)
						S.fx("uproot", { pos = at, r = 2.5 })
						S.anim(0.25, function(a)
							if me.alive then
								me.hover = -h * 1.3 * (1 - a) + math.sin(a * math.pi) * h * 0.4
							end
						end, function()
							if me.alive then
								me.hover = 0
							end
						end)
						S.pose(model, "Head", CFrame.Angles(math.rad(20), 0, 0), 0.1)
						S.fx("bite", { model = model, pos = at })
						local n = S.hit(me, at, 3.5, 7 * k, { knock = 5, slow = 2.5, fx = item.fx, bag = rec })
						S.say(model, n > 0 and "GNAM! CAVIGLIA!" or "GRR!", Color3.new(1, 1, 1), 0.9)
						-- 4) corre in cerchio stendendo il guinzaglio (il cerchio e' l'avviso)
						local R = 6
						local ring = {}
						local segs = 10
						local turn = 1.0
						S.anim(turn, function(a)
							if not me.alive then
								return
							end
							local ang = a * math.pi * 2
							local p = S.ground(at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R)
							local tang = Vector3.new(-math.sin(ang), 0, math.cos(ang))
							me.pos = p
							me.facing = tang
							local want = math.floor(a * segs)
							while #ring < want do
								local i = #ring
								local a0 = i / segs * math.pi * 2
								local a1 = (i + 1) / segs * math.pi * 2
								local p0 = at + Vector3.new(math.cos(a0), 0, math.sin(a0)) * R + UP * 0.8
								local p1 = at + Vector3.new(math.cos(a1), 0, math.sin(a1)) * R + UP * 0.8
								local len = (p1 - p0).Magnitude
								ring[#ring + 1] = S.part({ size = Vector3.new(0.3, 0.3, len), cf = CFrame.lookAt((p0 + p1) / 2, p1), color = c, mat = "Fabric", life = 3 })
							end
						end, function()
							if not me.alive then
								for i = 1, #ring do
									S.remove(ring[i])
								end
								restore()
								return
							end
							-- 5) tira il guinzaglio: il cerchio si stringe e lega chi c'e' dentro
							S.say(model, "LEGATI!", c, 0.9)
							wag(model, 4)
							local caught = G.targets(me.team, at, R + 0.5)
							S.anim(0.3, function(a)
								local r = R * (1 - 0.7 * a)
								for i = 1, #ring do
									local p = ring[i]
									if p.Parent then
										local a0 = (i - 0.5) / segs * math.pi * 2
										local m = at + Vector3.new(math.cos(a0), 0, math.sin(a0)) * r + UP * 0.8
										local tang = Vector3.new(-math.sin(a0), 0, math.cos(a0))
										p.Size = Vector3.new(0.3, 0.3, 2 * math.pi * r / segs)
										p.CFrame = CFrame.lookAt(m, m + tang)
									end
								end
							end, function()
								S.fx("pulse", { pos = at, r = 3, c = c })
								for i = 1, #caught do
									local o = caught[i].u
									if o.alive then
										G.knock(o, G.flatDir(G.pos(o), at) * 25)
										S.status(o, "glue", 1.5, 1, me)
									end
								end
								S.hit(me, at, R * 0.6, 5 * k, { knock = 0, bag = rec })
								for i = 1, #ring do
									if ring[i].Parent then
										S.fade(ring[i], 0.8)
									end
								end
								S.pose(model, "Head", CFrame.new(), 0.2)
								restore()
							end)
						end)
					end },
				})
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			local first = rec.units[1]
			if not (u and first and first.model) then
				return
			end
			local p = G.pos(first)
			local h = math.clamp(first.height or 3, 1.5, 10)
			local dir = G.flatDir(G.pos(u), p)
			if dir.Magnitude < 0.1 then
				dir = S.dir(u)
			end
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					me.facing = -dir
					wag(me.model, 6)
					S.seq({
						{ 0.5, function()
							if me.alive and me.model then
								S.pose(me.model, "Head", CFrame.Angles(math.rad(-20), 0, 0), 0.1)
								S.say(me.model, "BAU!", Color3.fromRGB(255, 230, 160), 0.8)
								S.fx("pulse", { pos = me.pos + UP * h * 0.6, r = 3, c = Color3.fromRGB(255, 230, 160) })
							end
						end },
						{ 0.9, function()
							if me.alive and me.model then
								S.pose(me.model, "Head", CFrame.new(), 0.15)
								S.say(me.model, "BAU BAU!", Color3.fromRGB(255, 230, 160), 0.8)
							end
						end },
					})
				end
			end
			S.cine(u, {
				title = "AMICO FEDELE!",
				c = Color3.fromRGB(255, 220, 150),
				shots = {
					{ from = p - dir * (h * 2.2) + UP * (h * 0.6), at = p + UP * (h * 0.5), t = 1.2, fov = 45 },
					{ from = p - dir * (h * 4) + Vector3.new(-dir.Z, 0, dir.X) * h * 2 + UP * h, at = p + UP * (h * 0.4), t = 0.7, fov = 60 },
				},
			})
		end,
		onUnit = function(u, rec)
			u.speed = math.max(u.speed or 22, 22)
			u.special = {
				every = 6.5,
				range = 30,
				pause = 3.2,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
