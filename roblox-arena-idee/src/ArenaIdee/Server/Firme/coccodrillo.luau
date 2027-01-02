-- COCCODRILLO (stella B): il coccodrillo si mimetizza da tronco (un tronco con due occhi gialli che
-- ammiccano). Quando un nemico si avvicina gli occhi si accendono, il tronco trema e le fauci si aprono
-- piano (cerchio d'avviso): poi il tronco salta in schegge e lui scatta a bocca spalancata. Chi viene
-- preso finisce in un "rotolone" della morte: il coccodrillo gira su se' stesso e con la coda sbalza
-- via chi sta intorno. Infine sputa la preda lontano, torna al suo posto e si rifa' tronco.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(110, 75, 45)
	local EYE = Color3.fromRGB(255, 220, 40)
	local WATER = Color3.fromRGB(90, 170, 120)

	-- il travestimento: un tronco sopra al coccodrillo e due occhi che spuntano
	local function disguise(me, rec)
		if me.log or not (me.alive and me.model and me.model.Parent) then
			return
		end
		local h = math.clamp(me.height or 2, 1.5, 8)
		local len = h * 2.6
		local log = S.part({ shape = "Cylinder", size = Vector3.new(len, h * 0.9, h * 0.9), color = BARK, mat = "Wood", life = 30 })
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.15, h * 0.75, h * 0.75), color = Color3.fromRGB(200, 160, 110), mat = "Wood", life = 30 })
		local e1 = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45) * h * 0.5, color = EYE, neon = true, life = 30 })
		local e2 = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45) * h * 0.5, color = EYE, neon = true, life = 30 })
		local L = { log = log, ring = ring, e1 = e1, e2 = e2, shake = 0, h = h, len = len }
		me.log = L
		S.fx("poof", { pos = me.pos, r = h, c = BARK })
		S.loop(function(dt, t)
			if me.log ~= L or not (me.alive and S.alive(rec) and me.model and me.model.Parent) then
				for _, p in pairs({ log, ring, e1, e2 }) do
					S.remove(p)
				end
				return false
			end
			local f = me.facing or Vector3.new(0, 0, -1)
			local side = Vector3.new(-f.Z, 0, f.X)
			local jig = side * math.sin(t * 50) * 0.15 * L.shake
			local mid = me.pos + UP * (h * 0.45) + jig
			log.CFrame = CFrame.lookAt(mid, mid + f) * CFrame.Angles(0, math.pi / 2, 0)
			ring.CFrame = CFrame.lookAt(mid - f * (len * 0.5), mid - f * len) * CFrame.Angles(0, math.pi / 2, 0)
			-- occhi: ammiccano ogni tanto
			local blink = (math.floor(t * 1.3) % 4 == 0) and 0.15 or 1
			local eye = mid + f * (len * 0.35) + UP * (h * 0.45)
			e1.Size = Vector3.new(0.5, 0.5 * blink, 0.5) * h * 0.5
			e2.Size = e1.Size
			e1.CFrame = CFrame.new(eye + side * h * 0.22)
			e2.CFrame = CFrame.new(eye - side * h * 0.22)
			return true
		end, 30)
	end

	local function undisguise(me)
		local L = me.log
		if not L then
			return
		end
		me.log = nil
		if L.log.Parent then
			S.show("props", L.log.Position, { c = BARK, n = 10, mode = "wedge" })
			S.fx("poof", { pos = L.log.Position, r = L.h * 1.2, c = BARK })
		end
	end

	local function attack(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local h = math.clamp(me.height or 2, 1.5, 8)
		me.busy = true
		me.dash = nil
		S.hold(me, 4)
		local home = me.pos
		local function done()
			me.busy = nil
			S.release(me)
			if model.Parent then
				S.pose(model, "Jaw", CFrame.new(), 0.2)
				S.pose(model, "Head", CFrame.new(), 0.2)
			end
		end
		-- 1) gli occhi si accendono, il tronco trema, le fauci si aprono piano (avviso)
		local at = S.ground(G.pos(t))
		local L = me.log
		if L then
			L.shake = 1
			L.e1.Color = Color3.fromRGB(255, 60, 40)
			L.e2.Color = Color3.fromRGB(255, 60, 40)
		end
		me.facing = G.flatDir(me.pos, at)
		S.say(model, "...!", EYE, 0.7)
		S.warn(at, 3.5, 0.75, Color3.fromRGB(255, 80, 40))
		S.pose(model, "Jaw", CFrame.Angles(math.rad(25), 0, 0), 0.7)
		S.seq({
			-- 2) il tronco esplode in schegge: scatto a fauci spalancate
			{ 0.75, function()
				undisguise(me)
				if not (me.alive and S.alive(rec)) then
					done()
					return
				end
				S.pose(model, "Jaw", CFrame.Angles(math.rad(50), 0, 0), 0.1)
				S.say(model, "SNAP!", Color3.new(1, 1, 1), 0.7)
				local from = me.pos
				local to = at - G.flatDir(from, at) * 1.5
				S.anim(0.22, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, a))
					end
				end, function()
					if not me.alive then
						done()
						return
					end
					S.pose(model, "Jaw", CFrame.Angles(math.rad(5), 0, 0), 0.08)
					S.fx("bite", { model = model, pos = at })
					local prey = nil
					local _, list = S.hit(me, at, 3.5, 10 * k, { knock = 0, fx = item.fx, bag = rec })
					if list[1] then
						prey = list[1].u
						S.status(prey, "grab", 1.4, 1, me)
						S.show("label", G.pos(prey) + UP * 3, { tx = "CHOMP!", c = EYE })
					end
					-- 3) rotolone: gira su se' stesso con la preda in bocca; la coda spazza (avviso 0,6 s)
					local R = h + 5
					S.warn(me.pos, R, 0.6, WATER)
					S.say(model, "GRRRR!", WATER, 1)
					local f0 = me.facing
					local swept = false
					S.anim(1.3, function(a, dt)
						if not me.alive then
							return
						end
						local ang = a * math.pi * 2 * 3
						me.facing = Vector3.new(f0.X * math.cos(ang) - f0.Z * math.sin(ang), 0, f0.X * math.sin(ang) + f0.Z * math.cos(ang))
						S.pose(model, "Tail", CFrame.Angles(0, math.sin(ang * 2) * 0.8, 0), 0.05)
						if prey and prey.alive then
							local mouth = me.pos + me.facing * (h * 1.2)
							G.pull(prey, (mouth - G.pos(prey)) * math.min(1, dt * 12))
						end
						if a >= 0.47 and not swept then
							swept = true
							local skip = {}
							if prey then
								skip[prey] = true
							end
							S.fx("swing", { model = model, arc = 360, reach = R, c = WATER, spin = true })
							S.hit(me, me.pos, R, 6 * k, { knock = 70, up = 25, skip = skip, bag = rec })
						end
					end, function()
						-- 4) sputa la preda lontano
						if prey and prey.alive and me.alive then
							local away = G.flatDir(me.pos, G.pos(prey))
							S.hitOne(me, prey, 5 * k, { knock = 0, bag = rec })
							G.knock(prey, away * 80 + UP * 35)
							S.say(model, "PTUH!", WATER, 0.7)
						end
						S.pose(model, "Tail", CFrame.new(), 0.2)
						-- 5) torna al suo posto e si rifa' tronco
						local back = me.pos
						S.seq({ { 0.5, function()
							if not me.alive then
								done()
								return
							end
							S.anim(0.6, function(a)
								if me.alive then
									me.pos = S.ground(back:Lerp(home, a))
								end
							end, function()
								done()
								if S.alive(rec) then
									S.say(model, "zzz...", Color3.fromRGB(200, 220, 200), 0.8)
									disguise(me, rec)
								end
							end)
						end } })
					end)
				end)
			end },
		})
		return true
	end

	return {
		route = "creature",
		spec = { still = true },
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				G.after(0.8, function()
					if S.alive(rec) and me.alive then
						disguise(me, rec)
					end
				end, "tronco")
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 16,
				pause = 4,
				next = G.now() + 1.6,
				fn = function(me, t)
					return attack(me, t, rec)
				end,
			}
		end,
	}
end
