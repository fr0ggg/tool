-- ELETTRICITA' (stella C, arma che spara): le scariche normali restano. Al primo colpo e poi ogni 5,
-- la "MARIONETTA ELETTRICA": sopra il nemico vicino compare una croce di luce da burattinaio con tre
-- fili che scendono fino a lui (cerchio d'avviso, "BZZ...?"). Poi i fili danno la scossa a strattoni:
-- ZIP! ZAP! ZOP! il nemico balla a destra, a sinistra e in alto come un burattino. All'ultimo
-- strattone i fili si spezzano ("TAC!") e la scarica salta sul nemico piu' vicino a lui (se c'e'),
-- che fa un ultimo balletto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(90, 200, 255)
	local WHITE = Color3.fromRGB(235, 250, 255)
	local JERKS = { "ZIP!", "ZAP!", "ZOP!" }

	local function puppet(u, o, item, w, c, k, hops)
		if not (u.alive and o.alive) then
			return
		end
		-- croce del burattinaio + 3 fili (5 parti)
		local barA = S.part({ size = Vector3.new(4, 0.3, 0.3), color = c, neon = true, life = 3 })
		local barB = S.part({ size = Vector3.new(0.3, 0.3, 3), color = c, neon = true, life = 3 })
		local strings = {}
		for i = 1, 3 do
			strings[i] = S.part({ size = Vector3.new(0.08, 0.08, 1), color = WHITE, neon = true, transp = 0.2, life = 3 })
		end
		local tilt = 0
		local alive = true
		S.loop(function(dt, t)
			if not (alive and o.alive and barA.Parent) then
				return false
			end
			local p = G.pos(o)
			local top = p + UP * 7
			local cf = CFrame.new(top) * CFrame.Angles(0, t * 0.8, tilt)
			barA.CFrame = cf
			barB.CFrame = cf
			local ends = {
				{ cf * Vector3.new(-2, 0, 0), p + UP * 1 + cf.RightVector * -1 },
				{ cf * Vector3.new(2, 0, 0), p + UP * 1 + cf.RightVector * 1 },
				{ cf * Vector3.new(0, 0, 0), p + UP * 2.5 },
			}
			for i = 1, 3 do
				local a, b = ends[i][1], ends[i][2]
				local s = strings[i]
				if s.Parent then
					s.Size = Vector3.new(0.08, 0.08, (b - a).Magnitude)
					s.CFrame = CFrame.lookAt((a + b) / 2, b)
					s.Transparency = 0.2 + math.random() * 0.4
				end
			end
			tilt = tilt * 0.9
			return true
		end, 3)
		local function cleanup()
			alive = false
			S.remove(barA)
			S.remove(barB)
			for i = 1, 3 do
				S.remove(strings[i])
			end
		end

		S.warn(S.ground(G.pos(o)), 3.5, 0.7, c)
		S.say(o.model, "BZZ...?", WHITE, 0.8)
		local steps = {}
		for j = 1, 3 do
			steps[#steps + 1] = { 0.7 + (j - 1) * 0.4, function()
				if not (u.alive and o.alive) then
					cleanup()
					return
				end
				local p = G.pos(o)
				local side = G.flatDir(G.pos(u), p)
				side = Vector3.new(-side.Z, 0, side.X)
				local push
				if j == 1 then
					push = side * 22 + UP * 12
					tilt = 0.5
				elseif j == 2 then
					push = side * -22 + UP * 12
					tilt = -0.5
				else
					push = UP * 38
					tilt = 0
				end
				G.knock(o, push)
				S.hitOne(u, o, 3 * k, { knock = 0, fx = item.fx, bag = w })
				S.fx("bolt", { from = p + UP * 7, to = p, c = c })
				S.show("label", p + UP * 3, { tx = JERKS[j], c = c })
			end }
		end
		steps[#steps + 1] = { 1.75, function()
			cleanup()
			if not (u.alive and o.alive) then
				return
			end
			local p = G.pos(o)
			S.say(p + UP * 7, "TAC!", WHITE, 0.6)
			S.show("sparkle", p + UP * 6, { c = c, n = 8 })
			if hops <= 0 then
				return
			end
			-- la scarica salta sul vicino
			local list = G.targets(u.team, p, 14)
			for i = 1, #list do
				local o2 = list[i].u
				if o2 ~= o then
					S.fx("bolt", { from = p + UP * 2, to = G.pos(o2), c = c })
					puppet(u, o2, item, w, c, k * 0.7, hops - 1)
					break
				end
			end
		end }
		S.seq(steps)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return
			end
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local o = S.enemy(u, 32)
			if not o then
				return
			end
			local c = G.fxColor(item.fx, item.colors[2] or BLUE)
			S.show("beamto", G.pos(o) + UP * 7, { c = c, from = G.pos(u) + UP * 1.5 })
			puppet(u, o, item, w, c, S.mul(item), 1)
		end,
	}
end
