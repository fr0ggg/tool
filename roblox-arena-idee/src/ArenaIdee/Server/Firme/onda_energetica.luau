-- ONDA ENERGETICA (stella C, arma): al posto del raggio normale, la carica. Fra le mani a coppa nasce
-- una sfera di luce che cresce e cresce, mentre tre lucine le girano attorno e scintille le volano
-- dentro (barra "CARICA"); per terra si accende la corsia. Poi "HAAAA!": parte un raggio enorme lungo
-- il quale scorrono anelli di luce, e il contraccolpo ti fa scivolare un po' indietro. In fondo gli
-- anelli si staccano e si allargano come onde d'urto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(110, 200, 255)
	local CORE = Color3.fromRGB(240, 250, 255)

	local function handPos(u, dir)
		local chest = u.root.Position + UP * 0.8
		local m = G.muzzle and G.muzzle(u)
		if not m or (m - chest).Magnitude > 8 then
			m = chest + dir * 1.8
		end
		return m
	end

	local function wave(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or BLUE)
		local dir = S.dir(u, ps.aim)
		local range = math.clamp((item.p and item.p.range) or 70, 30, 50)
		local width = math.clamp(((item.p and item.p.width) or 2.5) * (item.size or 1), 1.5, 5)
		local charge = 1.1

		-- 1) la sfera cresce con le lucine che girano
		local orb = S.part({ size = Vector3.new(0.5, 0.5, 0.5), shape = "Ball", color = CORE, neon = true, life = charge + 0.2 })
		local sats = {}
		for i = 1, 3 do
			sats[i] = S.part({ size = Vector3.new(0.3, 0.3, 0.3), shape = "Ball", color = c, neon = true, life = charge + 0.2 })
		end
		S.say(u.model, "CARICA...", c, 0.8)
		S.show("meter", u, { tx = "CARICA", c = c, dur = charge })
		for i = 1, 5 do
			S.warn(S.ground(G.pos(u) + dir * (i * range / 5)), width + 0.5, charge, c)
		end
		S.anim(charge, function(a)
			if not (u.alive and u.root and orb.Parent) then
				return
			end
			local p = handPos(u, dir) + dir * 0.6
			local s = 0.5 + a * width
			orb.Size = Vector3.new(s, s, s)
			orb.CFrame = CFrame.new(p)
			for i = 1, 3 do
				local ang = a * 18 + i * 2.1
				sats[i].CFrame = CFrame.new(p + Vector3.new(math.cos(ang), math.sin(ang * 0.7) * 0.6, math.sin(ang)) * (s * 0.5 + 0.8))
			end
		end, function()
			S.remove(orb)
			for i = 1, 3 do
				S.remove(sats[i])
			end
		end)

		-- 2) il raggio con gli anelli che scorrono
		S.seq({
			{ charge, function()
				if not (u.alive and u.root) then
					return
				end
				S.say(u.model, "HAAAA!", CORE, 0.8)
				local from = handPos(u, dir) + dir * 0.6
				local to = from + dir * range
				local beam = S.part({ size = Vector3.new(width, width, range), color = c, neon = true, transp = 0.2, life = 0.9, cf = CFrame.lookAt((from + to) / 2, to) })
				local core = S.part({ size = Vector3.new(width * 0.4, width * 0.4, range), color = CORE, neon = true, life = 0.9, cf = beam.CFrame })
				local rings = {}
				for i = 1, 3 do
					rings[i] = S.part({ size = Vector3.new(0.3, width * 1.6, width * 1.6), shape = "Cylinder", color = CORE, neon = true, transp = 0.3, life = 1.2 })
				end
				S.anim(0.7, function(a)
					local s = 1 + math.sin(a * 40) * 0.12
					if beam.Parent then
						beam.Size = Vector3.new(width * s, width * s, range)
					end
					for i = 1, 3 do
						local f = (a * 1.6 + i / 3) % 1
						if rings[i].Parent then
							rings[i].CFrame = CFrame.lookAt(from + dir * range * f, to) * CFrame.Angles(0, math.pi / 2, 0)
						end
					end
				end, function()
					S.fade(beam, 0.2)
					S.fade(core, 0.2)
					-- 3) gli anelli si staccano in fondo come onde d'urto
					for i = 1, 3 do
						S.remove(rings[i])
					end
					S.show("ring", S.ground(to), { c = c, r = 8, n = 3 })
					S.fx("nova", { pos = S.ground(to), r = 6, c = c })
				end)
				S.line(u, from, to, width * 0.6, 14 * k, { knock = 70, fx = item.fx, bag = w })
				-- contraccolpo
				G.motion(u, "dash", -dir * 25, 0.25)
			end },
		})
		item.ready = math.max(item.ready or 0, G.now() + charge + 0.6)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w then
				return false
			end
			return wave(ps, item, w)
		end,
	}
end
