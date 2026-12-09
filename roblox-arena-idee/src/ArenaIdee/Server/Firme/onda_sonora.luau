-- ONDA SONORA (stella G, raggio): l'onda d'urto parte come sempre. Al primo colpo e poi uno si' e uno no,
-- dietro al nemico piu' vicino si alza una parete di cerchi viola che vibra: "...ECO!". A terra si accende
-- la corsia di ritorno (l'avviso) e l'onda rimbalza sulla parete e torna indietro verso di te, risucchiando
-- chi trova verso chi l'ha lanciata. Arrivata a te si spegne in tanti "eco... eco..." sempre piu' piccoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(160, 80, 255)
	local WHITE = Color3.fromRGB(245, 240, 255)

	local function echo(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cv = item.colors[1] or VIOLET
		local c = G.fxColor(item.fx, cv)
		local home = S.ground(G.pos(u))
		local f = G.flatDir(home, G.pos(e))
		local W = S.ground(G.pos(e) + f * 6)
		-- la parete: tre anelli verticali che vibrano
		local rings = {}
		for i = 1, 3 do
			local d = 3 + i * 1.6
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, d, d), color = (i == 2) and WHITE or c, neon = true, transp = 0.35 + i * 0.12, life = 2.6 })
		end
		local wallCF = CFrame.lookAt(W + UP * 3.5, W + UP * 3.5 - f) * CFrame.Angles(0, math.pi / 2, 0)
		S.loop(function(dt, t)
			if not rings[1].Parent then
				return false
			end
			for i = 1, 3 do
				local d = (3 + i * 1.6) * (1 + 0.08 * math.sin(t * 30 + i))
				rings[i].Size = Vector3.new(0.3, d, d)
				rings[i].CFrame = wallCF
			end
			return true
		end, 2.6)
		S.show("label", W + UP * 8, { tx = "...ECO!", c = cv })
		local len = (W - home).Magnitude
		local lane = S.part({ size = Vector3.new(5, 0.12, len), cf = CFrame.lookAt((W + home) / 2 + UP * 0.08, home + UP * 0.08), color = c, neon = true, transp = 0.65, life = 1.8 })
		S.warn(W - f * 6, 3.5, 0.7, c)
		local wave = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 6, 6), color = c, neon = true, transp = 0.3, life = 2.4 })
		wave.CFrame = wallCF
		local seen = {}
		S.seq({ { 0.75, function()
			if not (u.alive and wave.Parent) then
				return
			end
			S.fx("pulse", { c = c, pos = W + UP * 3, r = 5 })
			local prev = W
			S.anim(0.9, function(a)
				if not wave.Parent then
					return
				end
				local p = W:Lerp(home, a)
				wave.CFrame = CFrame.lookAt(p + UP * 3, p + UP * 3 - f) * CFrame.Angles(0, math.pi / 2, 0)
				local hit = S.sweep(u, prev + UP * 2, p + UP * 2, 2.8, 9 * k, { knock = 35, stun = 0.4, fx = item.fx, bag = w }, seen)
				for i = 1, #hit do
					S.show("glyphs", hit[i], { tx = "♪", c = cv, n = 4, dur = 0.8 })
				end
				prev = p
			end, function()
				S.fade(wave, 0.3)
				if lane.Parent then
					S.fade(lane, 0.3)
				end
				for i = 1, 3 do
					G.after(i * 0.3, function()
						S.say(home + UP * (5 + i), "eco...", WHITE, 0.5)
						S.fx("pulse", { c = c, pos = home + UP, r = 4 - i })
					end, "onda_sonora")
				end
			end)
		end } })
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return
			end
			echo(ps, item, w)
		end,
	}
end
