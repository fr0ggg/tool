-- TIRANNOSAURO (stella A): passi che fanno tremare la camera, poi il ruggito in primo piano con
-- un'onda d'urto. Mossa: abbassa la testa e raspa (linea di carica), carica a testa bassa,
-- azzanna chi trova e lo scuote a destra e sinistra, poi si alza e pesta: cerchio che stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AMBER = Color3.fromRGB(255, 180, 60)
	local DUST = Color3.fromRGB(170, 140, 100)

	local function moveSeq(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive) or me.busy then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, AMBER)
		local h = math.clamp(me.height or 8, 3, 30)
		local speed0 = me.speed
		me.busy = true
		me.dash = nil
		me.speed = 0
		local function restore()
			me.busy = nil
			me.speed = speed0
			me.hover = 0
			if model.Parent then
				S.pose(model, "Head", CFrame.new(), 0.25)
				S.pose(model, "Jaw", CFrame.new(), 0.2)
				S.pose(model, "Tail", CFrame.new(), 0.25)
			end
		end
		-- 1) testa bassa, raspa: la linea della carica (0,7 s)
		local from = me.pos
		local dir = G.flatDir(from, G.pos(t))
		local len = math.clamp((G.pos(t) - from).Magnitude + 4, 10, 26)
		local to = S.ground(from + dir * len)
		me.facing = dir
		S.pose(model, "Head", CFrame.Angles(math.rad(25), 0, 0), 0.3)
		S.pose(model, "Tail", CFrame.Angles(math.rad(-15), 0, 0), 0.3)
		S.say(model, "GRRR...", c, 0.8)
		S.fx("line", { from = from + UP * 0.3, to = to + UP * 0.3, c = Color3.fromRGB(255, 80, 50), w = me.radius * 1.4 })
		S.warn(to, me.radius + 2, 0.7)
		S.fx("poof", { pos = from - dir * me.radius, r = 2.5, c = DUST })
		S.seq({
			{ 0.35, function()
				S.fx("poof", { pos = from - dir * me.radius, r = 2.5, c = DUST })
			end },
			-- 2) carica: il primo che trova viene azzannato
			{ 0.7, function()
				if not me.alive then
					restore()
					return
				end
				local bitten = nil
				local hit = {}
				local stepAt = 0
				S.anim(0.45, function(a)
					if not me.alive or bitten then
						return
					end
					me.pos = S.ground(from:Lerp(to, a))
					me.facing = dir
					if a >= stepAt then
						stepAt = a + 0.25
						S.fx("thud", { pos = me.pos, r = h * 0.4 })
					end
					local n, list = S.hit(me, me.pos + dir * me.radius, me.radius + 1.5, 6 * k, { knock = 10, fx = item.fx, skip = hit, bag = rec })
					for i = 1, #list do
						hit[list[i].u] = true
						if not bitten and list[i].u.alive then
							bitten = list[i].u
						end
					end
				end, function()
					if not me.alive then
						restore()
						return
					end
					-- 3) morso e scossa (Jaw)
					local stompAt = 0.2
					if bitten and bitten.alive then
						stompAt = 1.0
						S.pose(model, "Jaw", CFrame.Angles(math.rad(40), 0, 0), 0.1)
						S.say(model, "CRUNCH!", Color3.new(1, 1, 1), 0.8)
						S.fx("bite", { model = model, pos = G.pos(bitten) })
						S.status(bitten, "stun", 0.7, 1, me)
						local side = Vector3.new(-dir.Z, 0, dir.X)
						for i = 1, 3 do
							S.seq({
								{ i * 0.17, function()
									if me.alive and bitten.alive then
										local sgn = (i % 2 == 0) and -1 or 1
										S.pose(model, "Head", CFrame.Angles(math.rad(10), math.rad(25 * sgn), 0), 0.12)
										G.knock(bitten, side * (22 * sgn) + UP * 8)
									end
								end },
							})
						end
						S.seq({
							{ 0.65, function()
								if me.alive and bitten.alive then
									S.pose(model, "Jaw", CFrame.new(), 0.1)
									S.hit(me, G.pos(bitten), 0.5, 7 * k, { knock = 0, bag = rec })
									G.knock(bitten, side * 65 + UP * 30)
									S.say(G.pos(bitten) + UP * 2, "VOLA!", c, 0.7)
								end
							end },
						})
					end
					-- 4) si alza e pesta: cerchio che stordisce (avviso 0,6 s)
					S.seq({
						{ stompAt, function()
							if not me.alive then
								restore()
								return
							end
							local R = 8 + me.radius
							S.warn(me.pos, R, 0.6, c)
							S.pose(model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.3)
							S.pose(model, "Tail", CFrame.Angles(math.rad(20), 0, 0), 0.3)
							S.anim(0.6, function(a)
								if me.alive then
									me.hover = math.sin(a * math.pi * 0.5) * h * 0.18
								end
							end, function()
								if not me.alive then
									restore()
									return
								end
								me.hover = 0
								S.fx("quake", { pos = me.pos, r = R, big = true })
								S.fx("crater", { pos = me.pos, r = R * 0.4 })
								S.shake(me.pos, 2.5)
								S.say(model, "BOOM!", c, 0.7)
								S.hit(me, me.pos, R, 7 * k, { knock = 35, stun = 1, fx = item.fx, bag = rec })
								S.seq({
									{ 0.4, restore },
								})
							end)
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
			local first = rec.units[1]
			if not (u and first and first.model) then
				return
			end
			local p = G.pos(first)
			local h = math.clamp(first.height or 8, 4, 30)
			local dir = G.flatDir(G.pos(u), p)
			if dir.Magnitude < 0.1 then
				dir = S.dir(u)
			end
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local c = G.fxColor(rec.item.fx, AMBER)
			-- passi: tre colpi a terra che fanno tremare tutto
			for i = 0, 2 do
				S.seq({
					{ i * 0.35, function()
						local fp = S.ground(p + side * ((i % 2 == 0) and 2 or -2) - dir * (3 - i))
						S.fx("thud", { pos = fp, r = h * 0.5 })
						S.shake(fp, 1 + i * 0.5)
					end },
				})
			end
			S.cine(u, {
				title = "IL RE DEI DINO",
				c = c,
				shots = {
					{ from = p + dir * (h * 0.9) + side * 3 + UP * 0.8, at = p + UP * (h * 0.3), t = 1.0, fov = 70 },
					{ from = p - dir * (h * 0.9) + UP * (h * 0.85), at = p + UP * (h * 0.8), t = 1.1, fov = 45 },
				},
			})
			-- ruggito in primo piano con onda d'urto (spinta, niente danni)
			S.seq({
				{ 1.05, function()
					for _, me in ipairs(rec.units) do
						if me.alive and me.model then
							S.pose(me.model, "Head", CFrame.Angles(math.rad(-20), 0, 0), 0.2)
							S.pose(me.model, "Jaw", CFrame.Angles(math.rad(45), 0, 0), 0.15)
							S.say(me.model, "GROOOAAAR!", c, 1.3)
							G.after(0.9, function()
								if me.model and me.model.Parent then
									S.pose(me.model, "Head", CFrame.new(), 0.3)
									S.pose(me.model, "Jaw", CFrame.new(), 0.25)
								end
							end, "ruggito t rex")
						end
					end
					local g = S.ground(p)
					S.fx("nova", { pos = g, r = h * 1.8, c = c })
					S.fx("pulse", { pos = g, r = h * 1.4, c = c })
					S.shake(g, 2.5)
					for _, e in ipairs(G.targets(u.team, g, h * 1.5)) do
						G.knock(e.u, G.flatDir(g, G.pos(e.u)) * 45 + UP * 20)
						S.status(e.u, "slow", 1.5, 0.5, first)
					end
				end },
			})
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6.5,
				range = 24,
				pause = 3,
				fn = function(me, t)
					return moveSeq(me, t, rec)
				end,
			}
		end,
	}
end
