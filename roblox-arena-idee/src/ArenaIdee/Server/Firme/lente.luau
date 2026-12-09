-- LENTE (stella G, raggio): il raggio resta quello di sempre. Al primo colpo e poi ogni tre, in cielo si
-- accende un sole e una lente d'ingrandimento gigante col manico di legno scende sopra il campo: "UN PO' DI
-- SOLE?". Il sole passa dalla lente e fa un puntino rovente a terra che fuma e insegue il nemico piu' vicino
-- (piu' lento di chi corre!). Se lo raggiunge sfrigola e brucia; alla fine il puntino si gonfia: "FRIZZ!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 230, 90)
	local WOOD = Color3.fromRGB(110, 70, 40)
	local GLASS = Color3.fromRGB(200, 235, 255)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function focus(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 30))
		local f = G.flatDir(G.pos(u), G.pos(e))
		local dot = S.ground(G.pos(e) - f * 6)
		local sunPos = dot - f * 25 + UP * 45
		local sun = S.part({ shape = "Ball", size = Vector3.new(5, 5, 5), cf = CFrame.new(sunPos), color = SUN, neon = true, life = 3.2 })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 6.4, 6.4), color = item.colors[2] or WOOD, life = 3.2 })
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5.8, 5.8), color = item.colors[1] or GLASS, mat = "Glass", transp = 0.5, life = 3.2 })
		local handle = S.part({ size = Vector3.new(0.7, 0.7, 4), color = item.colors[2] or WOOD, life = 3.2 })
		local rayIn = S.part({ size = Vector3.new(0.6, 0.6, 1), color = SUN, neon = true, transp = 0.6, life = 3.2 })
		local rayOut = S.part({ size = Vector3.new(0.25, 0.25, 1), color = c, neon = true, transp = 0.2, life = 3.2 })
		local spotP = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.4, 2.4), color = c, neon = true, transp = 0.3, life = 3.2 })
		S.say(u.model, "UN PO' DI SOLE?", SUN, 1)
		S.warn(dot, 2.5, 0.6, c)
		local seen = 0
		local last = 0
		S.loop(function(dt, t)
			if not (u.alive and spotP.Parent) or t > 2.6 then
				return false
			end
			-- il puntino insegue dopo l'avviso, a 9 studs al secondo; poi si ferma per il gran finale
			if t > 0.6 and t < 1.9 and e.alive then
				local to = S.ground(G.pos(e))
				local d = Vector3.new(to.X - dot.X, 0, to.Z - dot.Z)
				if d.Magnitude > 0.1 then
					dot = S.ground(dot + d.Unit * math.min(d.Magnitude, 9 * dt))
				end
			end
			local L = dot + UP * 9
			rim.CFrame = CFrame.new(L) * FLAT
			glass.CFrame = CFrame.new(L) * FLAT
			handle.CFrame = CFrame.lookAt(L - f * 5.2, L - f * 4.2)
			spotP.CFrame = CFrame.new(dot + UP * 0.1) * FLAT
			local a, b = sunPos, L
			rayIn.Size = Vector3.new(0.6, 0.6, (b - a).Magnitude)
			rayIn.CFrame = CFrame.lookAt((a + b) / 2, b)
			rayOut.Size = Vector3.new(0.25, 0.25, 9)
			rayOut.CFrame = CFrame.lookAt(L - UP * 4.5, dot)
			if t > 0.6 and t - last > 0.4 then
				last = t
				S.show("smoke", dot + UP * 0.5, { c = Color3.fromRGB(90, 90, 90), n = 2 })
				local list = S.targets(u.team, dot, 2.4)
				if #list > 0 and seen < 3 then
					seen = seen + 1
					S.hitOne(u, list[1].u, 3 * k, { knock = 2, burn = 1.5, fx = item.fx, bag = w })
					S.show("label", list[1].u, { tx = "SFRIGOLA!", c = c, size = 0.6 })
				end
			end
			return true
		end, 2.8)
		S.seq({
			{ 1.9, function()
				if u.alive and spotP.Parent then
					S.warn(dot, 4, 0.6, c)
					spotP.Size = Vector3.new(0.15, 4.5, 4.5)
				end
			end },
			{ 2.5, function()
				if not (u.alive and spotP.Parent) then
					return
				end
				S.fx("pop", { c = c, pos = dot + UP, r = 4 })
				S.show("label", dot + UP * 5, { tx = "FRIZZ!", c = SUN })
				S.hit(u, dot, 4, 6 * k, { knock = 25, burn = 2, fx = item.fx, bag = w })
				S.fade(sun, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			focus(ps, item, w)
		end,
	}
end
