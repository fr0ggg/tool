-- DINOSAURO (stella A): un uovo gigante cade dal cielo, traballa, si crepa e ne esce un cucciolo
-- che cresce a scatti fino a diventare enorme (cinematica). Poi combatte a turno con due mosse:
-- la codata rotante che spazza tutto attorno e il verso tremendo che fa scappare i nemici.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(245, 238, 210)
	local GREEN = Color3.fromRGB(150, 220, 110)

	local function live(rec, me)
		return S.alive(rec) and me.alive and me.model and me.model.Parent
	end

	local function scaleOf(model)
		local s0 = 1
		pcall(function()
			s0 = model:GetScale()
		end)
		if type(s0) ~= "number" or s0 <= 0 then
			s0 = 1
		end
		return s0
	end

	-- l'uovo cade, si crepa e il cucciolo cresce a scatti (niente danni: l'entrata non uccide)
	local function hatch(rec, me, withCine)
		local u = S.owner(rec)
		local item = rec.item
		local p = me.pos
		local h = math.clamp(me.height or 6, 3, 30)
		local eh = math.clamp(h * 0.7, 3, 14)
		local speed = me.speed
		me.speed = 0
		me.hover = -(h + 4)
		me.cool = G.now() + 3.4
		if me.special then
			me.special.next = G.now() + 3.6
		end
		local c2 = item.colors[2] or GREEN
		local egg = S.part({ shape = "Ball", size = Vector3.new(eh, eh, eh), color = SHELL, life = 3 })
		local spots = {}
		for i = 1, 3 do
			spots[i] = S.part({ shape = "Ball", size = Vector3.new(eh * 0.3, eh * 0.3, eh * 0.3), color = c2, life = 3 })
		end
		local function placeEgg(pos, tilt)
			local cf = CFrame.new(pos) * CFrame.Angles(0, 0, tilt)
			egg.CFrame = cf
			for i = 1, 3 do
				local a = i * 2.1
				spots[i].CFrame = cf * CFrame.new(math.cos(a) * eh * 0.36, (i - 2) * eh * 0.18, math.sin(a) * eh * 0.36)
			end
		end
		S.warn(p, eh * 0.8, 0.6, c2)
		if withCine and u then
			local dir = G.flatDir(G.pos(u), p)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			S.cine(u, {
				title = "L'UOVO SI E' SCHIUSO!",
				c = Color3.fromRGB(200, 255, 160),
				shots = {
					{ from = p - dir * eh * 2.2 + UP * eh * 0.4, at = p + UP * eh * 0.5, t = 1.1, fov = 55 },
					{ from = p + side * h * 2 - dir * h + UP * h * 0.5, at = p + UP * h * 0.6, t = 1.1, fov = 62 },
				},
			})
		end
		-- 1) caduta
		local top = p + UP * 60
		local rest = p + UP * (eh * 0.5)
		S.anim(0.6, function(a)
			if egg.Parent then
				placeEgg(top:Lerp(rest, a * a), 0)
			end
		end, function()
			S.fx("thud", { pos = p, r = eh })
			S.shake(p, 1)
			-- 2) traballa e si crepa
			S.say(rest + UP * eh * 0.6, "CRIC...", SHELL, 0.7)
			S.anim(0.75, function(a)
				if egg.Parent then
					placeEgg(rest, math.sin(a * 22) * 0.25 * a)
				end
			end, function()
				if not live(rec, me) then
					return
				end
				S.say(rest + UP * eh * 0.6, "CRAC!", SHELL, 0.7)
				S.fx("poof", { pos = rest, r = eh, c = SHELL })
				-- i pezzi di guscio volano via
				for i = 1, 4 do
					local a = i * math.pi / 2 + 0.4
					local chip = S.part({ shape = "Wedge", size = Vector3.new(eh * 0.15, eh * 0.45, eh * 0.45), color = SHELL, life = 1.6 })
					S.fly(chip, rest, S.ground(p + Vector3.new(math.cos(a), 0, math.sin(a)) * eh * 1.3), 0.6, eh, function()
						S.fade(chip, 0.5)
					end, 2)
				end
				S.remove(egg)
				for i = 1, 3 do
					S.remove(spots[i])
				end
				-- 3) cucciolo che cresce a scatti
				local model = me.model
				local s0 = scaleOf(model)
				me.hover = 0
				S.grow(model, s0 * 0.3, s0 * 0.3, 0.05)
				S.say(model, "PIIIP!", Color3.fromRGB(255, 255, 200), 0.6)
				local steps = { { 0.5, 0.55, "GNE!" }, { 1.0, 0.8, "GRR!" }, { 1.5, 1.0, nil } }
				for i = 1, #steps do
					local st = steps[i]
					local from = i == 1 and 0.3 or steps[i - 1][2]
					S.seq({
						{ st[1], function()
							if not live(rec, me) then
								return
							end
							S.grow(model, s0 * from, s0 * st[2], 0.25)
							S.fx("pop", { pos = me.pos + UP * h * 0.3 * st[2], r = h * 0.6 * st[2], c = item.colors[1] })
							if st[3] then
								S.say(model, st[3], Color3.fromRGB(255, 240, 180), 0.5)
							end
						end },
					})
				end
				-- 4) ruggito finale: scossa e spinta, niente danni
				S.seq({
					{ 1.8, function()
						if not live(rec, me) then
							return
						end
						S.pose(model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.2)
						S.pose(model, "Jaw", CFrame.Angles(math.rad(40), 0, 0), 0.15)
						S.say(model, "GRAAOOO!", Color3.fromRGB(255, 200, 80), 1.2)
						S.shake(p, 2)
						S.fx("nova", { pos = p, r = h * 1.8, c = item.colors[1] })
						if u then
							for _, e in ipairs(G.targets(u.team, p, h * 1.4)) do
								G.knock(e.u, G.flatDir(p, G.pos(e.u)) * 35 + UP * 18)
							end
						end
					end },
					{ 2.5, function()
						if me.model and me.model.Parent then
							S.pose(me.model, "Head", CFrame.new(), 0.25)
							S.pose(me.model, "Jaw", CFrame.new(), 0.25)
						end
						me.speed = speed
					end },
				})
			end)
		end)
	end

	-- codata rotante: anello d'avviso 0,7 s, coda alzata, poi un giro completo che spazza
	local function tailSpin(me, rec)
		local item = rec.item
		local k = S.mul(item)
		local model = me.model
		local R = math.clamp((me.radius or 2) + 7, 8, 16)
		local speed = me.speed
		me.speed = 0
		S.warn(me.pos, R, 0.7, item.colors[1])
		S.pose(model, "Tail", CFrame.Angles(math.rad(30), 0, 0), 0.3)
		S.say(model, "GRR...", Color3.fromRGB(255, 230, 150), 0.7)
		S.seq({
			{ 0.7, function()
				if not live(rec, me) then
					me.speed = speed
					return
				end
				local base = me.facing or Vector3.new(0, 0, -1)
				S.say(model, "SWOOOSH!", Color3.new(1, 1, 1), 0.8)
				S.fx("swing", { model = model, arc = 360, spin = true, reach = R, n = 1, c = G.fxColor(item.fx, item.colors[1]) })
				S.anim(0.5, function(a)
					if me.alive then
						local ang = a * math.pi * 2
						me.facing = CFrame.Angles(0, ang, 0):VectorToWorldSpace(base)
					end
				end)
				S.hit(me, me.pos, R, 7 * k, { knock = 65, fx = item.fx, bag = rec })
				S.fx("quake", { pos = me.pos, r = R })
			end },
			{ 1.3, function()
				if model.Parent then
					S.pose(model, "Tail", CFrame.new(), 0.3)
				end
				me.speed = speed
			end },
		})
		return true
	end

	-- verso tremendo: testa alta e cono d'avviso, poi un'onda che spinge via e rallenta (scappano)
	local function bigRoar(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local model = me.model
		local h = math.clamp(me.height or 6, 3, 30)
		local from = me.pos + UP * h * 0.4
		local dir = G.flatDir(from, G.pos(t))
		S.pose(model, "Head", CFrame.Angles(math.rad(-30), 0, 0), 0.3)
		S.pose(model, "Jaw", CFrame.Angles(math.rad(15), 0, 0), 0.3)
		S.warn(S.ground(from + dir * 10), 9, 0.7, Color3.fromRGB(255, 200, 80))
		S.seq({
			{ 0.7, function()
				if not live(rec, me) then
					return
				end
				S.pose(model, "Jaw", CFrame.Angles(math.rad(45), 0, 0), 0.12)
				S.pose(model, "Head", CFrame.Angles(math.rad(10), 0, 0), 0.12)
				S.say(model, "GRAAAAH!", Color3.fromRGB(255, 190, 70), 1)
				S.fx("cone", { from = from, dir = dir, range = 20, c = Color3.fromRGB(255, 220, 150) })
				S.fx("pulse", { pos = from, r = 12, c = Color3.fromRGB(255, 220, 150) })
				S.shake(me.pos, 1.5)
				local list = G.targets(me.team, from, 20)
				S.cone(me, from, dir, 20, 70, 5 * k, { knock = 75, slow = 2, fx = item.fx, bag = rec })
				for i = 1, math.min(#list, 4) do
					local o = list[i].u
					if G.flatDir(from, G.pos(o)):Dot(dir) > 0.5 then
						S.say(G.pos(o), "AIUTO!", Color3.new(1, 1, 1), 0.9)
					end
				end
			end },
			{ 1.5, function()
				if model.Parent then
					S.pose(model, "Jaw", CFrame.new(), 0.25)
					S.pose(model, "Head", CFrame.new(), 0.25)
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for i, me in ipairs(rec.units) do
				if me.alive and me.model then
					hatch(rec, me, i == 1)
				end
			end
		end,
		onUnit = function(u, rec)
			local n = 0
			u.special = {
				every = 4.5,
				range = 16,
				pause = 1.6,
				next = G.now() + 3.6,
				fn = function(me, t)
					if not live(rec, me) then
						return false
					end
					n = n + 1
					if n % 2 == 1 then
						return tailSpin(me, rec)
					end
					return bigRoar(me, t, rec)
				end,
			}
		end,
	}
end
