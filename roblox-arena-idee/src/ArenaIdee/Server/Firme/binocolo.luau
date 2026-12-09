-- BINOCOLO (stella F, potere): resta il potenziamento normale (colpi piu' forti). In piu' un binocolo
-- ti compare davanti agli occhi e allunga le lenti, "ZOOM!": attorno al nemico piu' vicino si disegna a
-- terra la sagoma del binocolo, due cerchi che lo seguono. Poi si fermano e diventano rossi
-- ("AVVISTATO!", l'avviso): due raggi partono dalle lenti, si incrociano sul suo punto debole e "CRITICO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(30, 40, 30)
	local LENS = Color3.fromRGB(120, 220, 255)
	local RED = Color3.fromRGB(255, 50, 50)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function spot(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local e = S.enemy(u, 60)
		if not e then
			S.say(u.model, "NIENTE IN VISTA...", LENS, 1)
			return
		end
		local bag = { item = item }
		-- il binocolo davanti agli occhi: due tubi che si allungano
		local tubes = {}
		for i = 1, 2 do
			tubes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.7, 0.7), color = item.colors[1] or DARK, life = 1.8 })
		end
		local lenses = {}
		for i = 1, 2 do
			lenses[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.6, 0.6), color = LENS, neon = true, life = 1.8 })
		end
		S.say(u.model, "ZOOM!", LENS, 0.8)
		-- due cerchi a terra attorno al nemico (la sagoma del binocolo)
		local rings = {}
		for i = 1, 2 do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 5, 5), color = LENS, neon = true, transp = 0.5, life = 1.8 })
		end
		local lock = nil
		local t0 = G.now()
		local function lensPos(i)
			local cf = u.root.CFrame
			local look = cf.LookVector
			local ext = math.min(1, (G.now() - t0) / 0.4)
			return cf.Position + UP * 1.5 + cf.RightVector * (i - 1.5) * 0.8 + look * (1 + ext * 0.8), look, ext
		end
		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > 1.6 then
				return false
			end
			for i = 1, 2 do
				local p, look, ext = lensPos(i)
				if tubes[i].Parent then
					tubes[i].Size = Vector3.new(0.6 + ext * 1, 0.7, 0.7)
					tubes[i].CFrame = CFrame.lookAt(p - look * 0.5, p + look) * CFrame.Angles(0, math.pi / 2, 0)
					lenses[i].CFrame = CFrame.lookAt(p, p + look) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
			local center = lock or (e.alive and S.ground(G.pos(e))) or nil
			if center then
				local side = Vector3.new(-u.root.CFrame.LookVector.Z, 0, u.root.CFrame.LookVector.X)
				for i = 1, 2 do
					if rings[i].Parent then
						rings[i].CFrame = CFrame.new(center + side * (i - 1.5) * 4.2 + UP * 0.1) * FLAT
					end
				end
			end
			return true
		end, 1.8)
		S.seq({
			{ 0.7, function()
				if not (u.alive and e.alive) then
					return
				end
				lock = S.ground(G.pos(e))
				for i = 1, 2 do
					if rings[i].Parent then
						rings[i].Color = c
					end
				end
				S.warn(lock, 3.5, 0.6, c)
				S.show("label", lock + UP * 6, { tx = "AVVISTATO!", c = c })
			end },
			{ 1.3, function()
				if not (u.alive and u.root and lock) then
					return
				end
				for i = 1, 2 do
					S.fx("line", { c = LENS, from = (lensPos(i)), to = lock + UP * 2, w = 0.3 })
				end
				S.show("label", lock + UP * 4.5, { tx = "CRITICO!", c = c })
				S.show("sparkle", lock + UP * 2, { c = c, n = 10 })
				local _, list = S.hit(u, lock, 3.5, 10 * k, { knock = 30, slow = 2, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.show("glyphs", list[i].u, { tx = "X", c = c, n = 3, dur = 1.5 })
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			spot(ps, item)
		end,
	}
end
