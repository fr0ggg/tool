-- MITRAGLIATRICE (stella D, arma): le raffiche normali restano. Ogni 30 colpi: "TREPPIEDE!", davanti a
-- te si pianta una mitragliatrice pesante su tre gambe. Tre cerchi a ventaglio (avviso), poi la canna
-- gira di qua e di la' sparando: chi viene preso salta come se ballasse ("BALLA!"). Le canne diventano
-- roventi, un secchio d'acqua ci si rovescia sopra, "PSSSS!", e il vapore acceca chi c'e' davanti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local METAL = Color3.fromRGB(60, 62, 66)
	local HOT = Color3.fromRGB(255, 80, 30)
	local STEAM = Color3.fromRGB(235, 240, 245)
	local TRACER = Color3.fromRGB(255, 220, 120)

	local function nest(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local bag = { item = item, cap = 40 }
		local c = G.fxColor(item.fx, TRACER)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local base = S.ground(G.pos(u) + dir * 2.5)
		local top = base + UP * 2.6
		w.nestUntil = G.now() + 3.6
		S.say(u.model, "TREPPIEDE!", METAL, 0.8)
		local parts = {}
		for i = 0, 2 do
			local a = i * math.pi * 2 / 3
			local foot = base + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.6
			parts[#parts + 1] = S.part({ size = Vector3.new(0.25, 0.25, (top - foot).Magnitude), cf = CFrame.lookAt((top + foot) / 2, top), color = METAL, mat = "Metal", life = 4 })
		end
		local gun = S.model(item, { height = 1.6 })
		S.remove(gun, 4)
		local yaw = 0
		local function aimDir()
			return (dir * math.cos(yaw) + side * math.sin(yaw)).Unit
		end
		S.loop(function(dt, t)
			if not gun.Parent then
				return false
			end
			S.place(gun, S.face(top, aimDir()))
			return t < 3.6
		end, 3.7)
		-- avviso: tre cerchi a ventaglio
		for i = -1, 1 do
			yaw = i * 0.6
			S.warn(S.ground(top + aimDir() * 12), 4, 0.6, c)
		end
		S.fx("cone", { c = c, dir = dir, from = top, range = 26 })
		yaw = -0.7
		local glow = nil
		S.seq({
			-- la raffica a ventaglio
			{ 0.6, function()
				local seen = {}
				local last = 0
				S.anim(1.5, function(a)
					if not (u.alive and gun.Parent) then
						return
					end
					yaw = math.sin(a * math.pi * 2.5) * 0.7
					if a - last >= 0.08 then
						last = a
						local from = top + aimDir() * 1.5
						local to = from + aimDir() * 26
						S.fx("line", { from = from, to = to, c = c, w = 0.12 })
						S.fx("muzzle", { c = c, pos = from })
						local list = S.sweep(u, from, to, 1.5, 3 * k, { fx = item.fx, knock = 8, bag = bag })
						for i = 1, #list do
							local o = list[i]
							G.knock(o, side * (math.random() < 0.5 and 18 or -18) + UP * 14)
							if not seen[o] then
								seen[o] = true
								S.show("label", o, { tx = "BALLA!", c = c })
							end
						end
					end
				end)
			end },
			-- canne roventi
			{ 2.1, function()
				if not gun.Parent then
					return
				end
				glow = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), cf = CFrame.new(top + aimDir() * 1.2), color = HOT, neon = true, transp = 0.3, life = 1.4 })
				S.say(gun, "ROVENTE!", HOT, 0.7)
				S.show("smoke", top, { c = Color3.fromRGB(90, 90, 90), n = 4 })
				S.warn(S.ground(top + dir * 8), 7, 0.8, STEAM)
			end },
			-- il secchio si rovescia: PSSSS!
			{ 2.3, function()
				if not gun.Parent then
					return
				end
				local bucket = S.part({ shape = "Cylinder", size = Vector3.new(1.3, 1.2, 1.2), color = Color3.fromRGB(110, 140, 170), mat = "Metal", life = 1.5 })
				S.anim(0.5, function(a)
					if bucket.Parent then
						bucket.CFrame = CFrame.new(top + UP * (4 - a * 1.5)) * CFrame.Angles(0, 0, math.pi / 2 + a * 2.2)
					end
				end, function()
					S.fx("geyser", { c = Color3.fromRGB(80, 160, 230), pos = top, r = 1.5 })
					S.fade(bucket, 0.4)
				end)
			end },
			{ 2.9, function()
				if glow and glow.Parent then
					glow:Destroy()
				end
				if not u.alive then
					return
				end
				local at = S.ground(top + dir * 8)
				S.say(top + UP * 2, "PSSSSS!", STEAM, 0.9)
				S.fx("cloud", { pos = at + UP * 2, r = 8, c = STEAM, time = 2 })
				S.show("smoke", at, { c = STEAM, n = 10, dur = 1.8 })
				local n, list = S.hit(u, at, 7, 4 * k, { knock = 10, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 2, 1, u)
					S.show("label", list[i].u, { tx = "CHE NUVOLONE CALDO!", c = STEAM })
				end
			end },
			{ 3.5, function()
				for i = 1, #parts do
					if parts[i].Parent then
						S.fade(parts[i], 0.4)
					end
				end
				if gun.Parent then
					S.fade(gun, 0.4)
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w then
				return false
			end
			if w.nestUntil and G.now() < w.nestUntil then
				return true -- la mitragliatrice sul treppiede sta gia' sparando
			end
			if (w.n or 1) % 30 ~= 8 then
				return false
			end
			return nest(ps, item, w)
		end,
	}
end
