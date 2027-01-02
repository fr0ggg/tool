-- ROBOT (stella A): i pezzi volano da tutte le parti e si montano in aria; il robot atterra in posa.
-- Mosse a turno: (1) il petto si apre come uno sportello, mirini rossi a terra e una salva di
-- mini-missili che salgono e ricadono sui bersagli; (2) i piedi diventano razzi: si alza in volo e
-- piomba col pugno avanti sul nemico con piu' vita.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 60, 50)
	local JET = Color3.fromRGB(120, 200, 255)

	-- rende il modello invisibile (e lo rimette com'era)
	local function hideModel(model, on)
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				if on then
					if d:GetAttribute("RobotT") == nil then
						d:SetAttribute("RobotT", d.Transparency)
					end
					d.Transparency = 1
				else
					local t0 = d:GetAttribute("RobotT")
					if t0 ~= nil then
						d.Transparency = t0
						d:SetAttribute("RobotT", nil)
					end
				end
			end
		end
	end

	-- (1) sportello sul petto + salva di mini-missili
	local function missiles(me, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local h = math.clamp(me.height or 5, 3, 20)
		local hatch = S.lid(model, {
			size = Vector3.new(h * 0.28, h * 0.22, 0.25),
			pos = Vector3.new(0, h * 0.62, -(me.radius * 0.55)),
			hinge = Vector3.new(0, -h * 0.11, 0),
			color = item.colors[2] or Color3.fromRGB(60, 60, 70),
			deg = 100,
		})
		hatch:open(0.3, -100)
		S.say(model, "BERSAGLI AGGANCIATI", c, 1)
		-- mirini a terra sui nemici vicini (fino a 4 colpi, sparsi se sono meno)
		local list = G.targets(me.team, me.pos, 40)
		local spots = {}
		for i = 1, 4 do
			local e = list[((i - 1) % math.max(1, #list)) + 1]
			local base = e and G.pos(e.u) or (me.pos + (me.facing or Vector3.new(0, 0, -1)) * 12)
			local a = i * 1.7
			spots[i] = S.ground(base + Vector3.new(math.cos(a), 0, math.sin(a)) * ((i > #list) and 3 or 1.2))
			S.warn(spots[i], 3.5, 0.9, c)
		end
		for i = 1, 4 do
			S.seq({
				{ 0.35 + i * 0.1, function()
					if not (me.alive and model.Parent) then
						return
					end
					local from = S.cf(model).Position + UP * (h * 0.62) + (me.facing or Vector3.new(0, 0, -1)) * me.radius * 0.6
					local m = S.part({ size = Vector3.new(0.45, 0.45, 1.4), color = Color3.fromRGB(230, 230, 235), mat = "Metal", pos = from, life = 2 })
					local tail = S.part({ size = Vector3.new(0.5, 0.5, 0.5), shape = "Ball", color = Color3.fromRGB(255, 170, 60), neon = true, pos = from, life = 2 })
					local to = spots[i]
					local dur = 0.9 - i * 0.1 + 0.25
					local last = from
					S.anim(dur, function(a)
						if not m.Parent then
							return
						end
						local p = from:Lerp(to, a) + UP * (12 * 4 * a * (1 - a))
						local look = p - last
						if look.Magnitude < 0.01 then
							look = UP
						end
						m.CFrame = CFrame.lookAt(p, p + look)
						if tail.Parent then
							tail.CFrame = CFrame.new(p - look.Unit * 0.9)
						end
						last = p
					end, function()
						S.remove(m)
						S.remove(tail)
						S.fx("boom", { pos = to + UP * 0.5, r = 3.5, c = c })
						S.hit(me, to, 3.5, 4 * k, { knock = 25, fx = item.fx, bag = rec })
					end)
				end },
			})
		end
		S.seq({
			{ 1.6, function()
				hatch:close(0.25)
			end },
			{ 1.95, function()
				S.remove(hatch.part)
			end },
		})
	end

	-- (2) piedi a razzo e pugno volante sul nemico con piu' vita
	local function rocketPunch(me, t, rec)
		local model = me.model
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, JET)
		local h = math.clamp(me.height or 5, 3, 20)
		local best, bestHp = t, -1
		for _, e in ipairs(G.targets(me.team, me.pos, 40)) do
			local hp = (G.getHp and G.getHp(e.u)) or e.u.hp or 0
			if hp > bestHp then
				best, bestHp = e.u, hp
			end
		end
		local speed0 = me.speed
		me.busy = true
		me.dash = nil
		me.speed = 0
		-- fiamme sotto i piedi
		local flames = {}
		for i = 1, 2 do
			flames[i] = S.part({ size = Vector3.new(0.7, 1.6, 0.7), shape = "Ball", color = c, neon = true, transp = 0.2, life = 2.2 })
		end
		local function restore()
			me.busy = nil
			me.speed = speed0
			me.hover = 0
			for i = 1, #flames do
				S.remove(flames[i])
			end
			if model.Parent then
				S.pose(model, "ArmR", CFrame.new(), 0.2)
				S.pose(model, "ArmL", CFrame.new(), 0.2)
			end
		end
		local flying = true
		S.loop(function()
			if not (flying and me.alive and model.Parent) then
				return false
			end
			local base = S.cf(model)
			for i = 1, 2 do
				if flames[i].Parent then
					local sx = (i == 1) and -1 or 1
					local p = base.Position + base.RightVector * (sx * me.radius * 0.35) - UP * (0.6 + math.random() * 0.3)
					flames[i].CFrame = CFrame.new(p)
					flames[i].Size = Vector3.new(0.7, 1.2 + math.random(), 0.7)
				end
			end
			return true
		end, 2.5)
		S.fx("jet", { model = model, time = 1.5 })
		S.say(model, "SPINTA MASSIMA!", c, 1)
		local aimAt = S.ground(G.pos(best))
		S.warn(aimAt, 4.5, 0.8, RED)
		S.anim(0.6, function(a)
			if me.alive then
				me.hover = h * 0.9 * S.ease.out(a)
				me.facing = G.flatDir(me.pos, aimAt)
			end
		end)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(90), 0, 0), 0.4)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(-30), 0, 0), 0.4)
		S.seq({
			{ 0.8, function()
				if not me.alive then
					flying = false
					restore()
					return
				end
				local from = me.pos
				local h0 = me.hover or 0
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(aimAt, a))
						me.hover = h0 * (1 - a)
					end
				end, function()
					flying = false
					if not me.alive then
						restore()
						return
					end
					S.fx("boom", { pos = aimAt + UP, r = 4.5, c = c })
					S.shake(aimAt, 2)
					S.say(model, "SBAAAM!", Color3.new(1, 1, 1), 0.8)
					S.hit(me, aimAt, 4.5, 14 * k, { knock = 80, fx = item.fx, bag = rec })
					S.seq({
						{ 0.3, restore },
					})
				end)
			end },
		})
	end

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			local first = rec.units[1]
			if not (u and first and first.model) then
				return
			end
			local item = rec.item
			local p = G.pos(first)
			local h = math.clamp(first.height or 5, 3, 20)
			local dir = G.flatDir(G.pos(u), p)
			if dir.Magnitude < 0.1 then
				dir = S.dir(u)
			end
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local air = h * 1.4
			-- tutti i robot: invisibili e in aria, i pezzi volano a montarli
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					local speed0 = me.speed
					me.speed = 0
					me.hover = air
					me.untargetable = true
					hideModel(me.model, true)
					local center = me.pos + UP * (air + h * 0.5)
					local cols = { item.colors[1], item.colors[2] or item.colors[1], Color3.fromRGB(70, 70, 80) }
					for i = 1, 6 do
						local a = i / 6 * math.pi * 2
						local from = center + Vector3.new(math.cos(a), 0.4 + (i % 3) * 0.5, math.sin(a)) * 14
						local piece = S.part({ size = Vector3.new(h * 0.25, h * 0.25, h * 0.25), color = cols[(i % 3) + 1], mat = "Metal", pos = from, life = 1.6 })
						local to = center + Vector3.new(math.cos(a), (i % 3) - 1, math.sin(a)) * (h * 0.18)
						S.seq({
							{ i * 0.1, function()
								S.fly(piece, from, to, 0.6, 3, function()
									S.fx("pop", { pos = to, r = 1, c = Color3.fromRGB(255, 240, 160) })
									S.remove(piece, 0.15)
								end, 1)
							end },
						})
					end
					S.seq({
						{ 1.15, function()
							if not (me.alive and me.model) then
								return
							end
							hideModel(me.model, false)
							S.flash(center, Color3.fromRGB(200, 230, 255), h)
							S.say(me.model, "ASSEMBLATO.", Color3.fromRGB(200, 230, 255), 0.9)
							-- atterra in posa
							S.anim(0.35, function(a)
								if me.alive then
									me.hover = air * (1 - a * a)
								end
							end, function()
								if not me.alive then
									return
								end
								me.hover = 0
								me.untargetable = nil
								S.fx("thud", { pos = me.pos, r = h * 0.6 })
								S.shake(me.pos, 1.5)
								for _, e in ipairs(G.targets(u.team, me.pos, h)) do
									G.knock(e.u, G.flatDir(me.pos, G.pos(e.u)) * 30 + UP * 15)
								end
								S.pose(me.model, "ArmR", CFrame.Angles(math.rad(150), 0, 0), 0.2)
								S.pose(me.model, "ArmL", CFrame.Angles(0, 0, math.rad(-40)), 0.2)
								S.seq({
									{ 0.7, function()
										if me.alive and me.model then
											S.pose(me.model, "ArmR", CFrame.new(), 0.3)
											S.pose(me.model, "ArmL", CFrame.new(), 0.3)
											me.speed = speed0
										end
									end },
								})
							end)
						end },
					})
				end
			end
			S.cine(u, {
				title = "ASSEMBLAGGIO!",
				c = Color3.fromRGB(200, 230, 255),
				shots = {
					{ from = p + dir * 10 + side * 6 + UP * (air * 0.6), at = p + UP * (air + h * 0.5), to = p + dir * 10 - side * 6 + UP * (air * 0.8), t = 1.2, fov = 55 },
					{ from = p + dir * (h * 1.3) + UP * 1, at = p + UP * (h * 0.6), t = 0.9, fov = 60 },
				},
			})
		end,
		onUnit = function(u, rec)
			local n = 0
			u.special = {
				every = 5,
				range = 40,
				pause = 2,
				fn = function(me, t)
					if me.busy or not (me.model and me.model.Parent) then
						return false
					end
					n = n + 1
					if n % 2 == 1 then
						missiles(me, rec)
					else
						rocketPunch(me, t, rec)
					end
					return true
				end,
			}
		end,
	}
end
