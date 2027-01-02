-- ELEFANTE (stella A): entra alzando la proboscide e barrisce "PRRRUUU!" (cinematica). Poi a turno:
-- aspira l'acqua da una pozza che compare per terra e la spruzza come un idrante (tre getti a cono),
-- oppure si impenna e ricade facendo tremare tutta l'arena.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 160, 255)
	local DUST = Color3.fromRGB(190, 170, 140)

	local function live(rec, me)
		return S.alive(rec) and me.alive and me.model and me.model.Parent
	end

	local function trumpet(me, text, time)
		if not (me.model and me.model.Parent) then
			return
		end
		S.pose(me.model, "Head", CFrame.Angles(math.rad(-35), 0, 0), 0.25)
		S.say(me.model, text, Color3.fromRGB(230, 230, 255), time or 1)
		G.after(time or 1, function()
			if me.model and me.model.Parent then
				S.pose(me.model, "Head", CFrame.new(), 0.3)
			end
		end, "elefante")
	end

	-- idrante: pozza + gocce aspirate (avviso 0,9 s), poi tre getti a cono
	local function hydrant(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local model = me.model
		local h = math.clamp(me.height or 5, 3, 20)
		local c = G.fxColor(item.fx, WATER)
		local speed = me.speed
		me.speed = 0
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local tip = me.pos + dir * ((me.radius or 2) + 1.5) + UP * h * 0.55
		local puddlePos = S.ground(me.pos + dir * ((me.radius or 2) + 2.5))
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), cf = CFrame.new(puddlePos + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = c, mat = "Glass", transp = 0.3, life = 2.4 })
		S.anim(0.4, function(a)
			if puddle.Parent then
				local d = 1 + 5 * a
				puddle.Size = Vector3.new(0.15, d, d)
			end
		end)
		S.pose(model, "Head", CFrame.Angles(math.rad(20), 0, 0), 0.3)
		S.say(model, "SLURRRP!", c, 0.9)
		S.warn(S.ground(me.pos + dir * 11), 9, 0.9, c)
		for i = 1, 4 do
			S.seq({
				{ i * 0.15, function()
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, mat = "Glass", transp = 0.2, life = 1 })
					S.fly(drop, puddlePos + UP * 0.3, tip, 0.35, 1, function()
						S.remove(drop)
					end)
				end },
			})
		end
		S.seq({
			{ 0.9, function()
				S.fade(puddle, 0.4)
				if not live(rec, me) then
					me.speed = speed
					return
				end
				S.pose(model, "Head", CFrame.Angles(math.rad(-15), 0, 0), 0.15)
				S.say(model, "SPLAAASH!", c, 1)
				for i = 0, 2 do
					G.after(i * 0.3, function()
						if not live(rec, me) then
							return
						end
						local d = (dir + Vector3.new(-dir.Z, 0, dir.X) * ((i - 1) * 0.3)).Unit
						local tipNow = me.pos + d * ((me.radius or 2) + 1) + UP * h * 0.5
						S.fx("cone", { from = tipNow, dir = d, range = 20, c = c })
						S.fx("line", { from = tipNow, to = S.ground(tipNow + d * 18), c = c, w = 1.2 })
						-- il cono parte dal centro dell'elefante: prende anche chi gli sta addosso
						S.cone(me, me.pos + UP * h * 0.5, d, 21 + (me.radius or 2), 50, 4 * k, { knock = 40, fx = item.fx, bag = rec })
					end, "idrante")
				end
			end },
			{ 1.9, function()
				if model.Parent then
					S.pose(model, "Head", CFrame.new(), 0.25)
				end
				me.speed = speed
			end },
		})
		return true
	end

	-- impennata: si alza sulle zampe di dietro (avviso grande 0,9 s) e ricade: terremoto
	local function rearUp(me, rec)
		local item = rec.item
		local k = S.mul(item)
		local model = me.model
		local h = math.clamp(me.height or 5, 3, 20)
		local R = math.clamp(10 + h * 0.6, 12, 22)
		local speed = me.speed
		me.speed = 0
		local base = me.hover or 0
		S.warn(me.pos, R, 0.9, DUST)
		trumpet(me, "PRRRUUU!", 0.9)
		S.anim(0.7, function(a)
			if me.alive then
				me.hover = base + h * 0.45 * S.ease.out(a)
			end
		end)
		S.seq({
			{ 0.7, function()
				S.anim(0.2, function(a)
					if me.alive then
						me.hover = base + h * 0.45 * (1 - a * a)
					end
				end, function()
					me.hover = base
					if not live(rec, me) then
						return
					end
					S.fx("quake", { pos = me.pos, r = R * 1.3, big = true })
					S.fx("crater", { pos = me.pos, r = R * 0.4 })
					S.fx("thud", { pos = me.pos, r = R })
					S.shake(me.pos, 3)
					S.say(model, "BUUUM!", DUST, 0.9)
					S.hit(me, me.pos, R, 10 * k, { knock = 60, slow = 1.5, fx = item.fx, bag = rec })
				end)
			end },
			{ 1.5, function()
				me.speed = speed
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
			local p = first.pos
			local h = math.clamp(first.height or 5, 3, 20)
			local toward = G.flatDir(p, G.pos(u))
			local side = Vector3.new(-toward.Z, 0, toward.X)
			S.cine(u, {
				title = "PRRRUUU!",
				c = Color3.fromRGB(200, 210, 255),
				shots = {
					{ from = p + toward * h * 2.2 + side * h + UP * h * 0.3, at = p + UP * h * 0.8, t = 1.0, fov = 55 },
					{ from = p + toward * h * 1.4 - side * h * 0.6 + UP * h * 1.2, at = p + UP * h * 0.5, t = 0.9, fov = 65 },
				},
			})
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					if me.special then
						me.special.next = G.now() + 2.2
					end
					S.seq({
						{ 0.4, function()
							if live(rec, me) then
								trumpet(me, "PRRRUUU!", 1.3)
								S.fx("pulse", { pos = me.pos + UP * h, r = h * 1.5, c = Color3.fromRGB(220, 220, 255) })
								S.shake(me.pos, 1)
							end
						end },
					})
				end
			end
		end,
		onUnit = function(u, rec)
			local n = 0
			u.special = {
				every = 4.5,
				range = 18,
				pause = 1.8,
				next = G.now() + 2.2,
				fn = function(me, t)
					if not live(rec, me) then
						return false
					end
					n = n + 1
					if n % 2 == 1 then
						return hydrant(me, t, rec)
					end
					return rearUp(me, rec)
				end,
			}
		end,
	}
end
