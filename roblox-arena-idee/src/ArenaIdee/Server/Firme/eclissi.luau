-- ECLISSI (stella H, trasformazione): diventi un'ombra come sempre. In piu' sopra il nemico compare un
-- piccolo sole e una luna nera gli scivola davanti: a terra l'ombra si allarga sotto i suoi piedi (e'
-- l'avviso). "TOTALITA'!": il buio lo colpisce e lo rallenta, attorno alla luna si accende la corona.
-- Poi dal bordo spunta un punto di luce, "ANELLO DI DIAMANTE!", e un raggio lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 190, 70)
	local DARK = Color3.fromRGB(20, 15, 30)
	local WHITE = Color3.fromRGB(255, 255, 240)

	local function eclipse(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[2] or SUN
		local R = 7 * math.clamp(item.size or 1, 0.8, 1.5)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local side = S.dir(u):Cross(UP)
		local sky = P + UP * 15
		local sun = S.part({ shape = "Ball", size = Vector3.new(6, 6, 6), color = c, neon = true, life = 3.6 })
		local moon = S.part({ shape = "Ball", size = Vector3.new(6.3, 6.3, 6.3), color = DARK, life = 3.6 })
		local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = DARK, transp = 0.9, life = 3.6 })
		sun.Position = sky
		S.say(sun, "SI SPEGNE LA LUCE...", c, 1.2)
		S.warn(P, R, 1.4, DARK)
		-- la luna scivola davanti al sole, l'ombra a terra cresce
		S.anim(1.4, function(a)
			if not moon.Parent then
				return
			end
			moon.Position = sky + side * (9 * (1 - a)) - S.dir(u) * 0.6
			local d = R * 2 * a + 1
			shadow.Size = Vector3.new(0.2, d, d)
			shadow.CFrame = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, 0, math.rad(90))
			shadow.Transparency = 0.9 - a * 0.6
		end, function()
			if not (u.alive and moon.Parent) then
				return
			end
			S.show("label", sky + UP * 5, { tx = "TOTALITA'!", c = WHITE, size = 1.2 })
			S.show("tint", P, { c = DARK, r = R, dur = 0.8 })
			S.show("ring", sky, { c = WHITE, r = 4.5, n = 2 })
			-- la corona: sei lingue di luce attorno alla luna
			for i = 1, 6 do
				local ang = i * math.pi / 3
				local off = (side * math.cos(ang) + UP * math.sin(ang)) * 3.8
				local f = S.part({ size = Vector3.new(0.4, 0.4, 2.2), cf = CFrame.lookAt(sky + off, sky + off * 2), color = WHITE, neon = true, transp = 0.2, life = 1.4 })
				S.fade(f, 1.4)
			end
			S.hit(u, P, R, 9 * k, { bag = bag, fx = item.fx, knock = 8, slow = 2, stun = 0.3 })
			-- l'anello di diamante: il punto di luce si vede prima, poi il raggio
			local gem = sky + side * 3.2 + UP * 1.5
			S.warn(P, R * 0.6, 0.7, WHITE)
			S.show("sparkle", gem, { c = WHITE, n = 10, r = 1.5 })
			G.after(0.7, function()
				if not u.alive then
					return
				end
				S.show("label", gem + UP * 2, { tx = "ANELLO DI DIAMANTE!", c = WHITE, size = 1 })
				S.fx("bolt", { big = true, c = WHITE, from = gem, to = P + UP })
				S.flash(P + UP, WHITE, R)
				S.hit(u, P, R * 0.6, 7 * k, { bag = bag, fx = item.fx, knock = 28, up = 7 })
				-- la luna se ne va, il sole torna e tutto sfuma
				local m0 = moon.Position
				S.anim(0.8, function(a)
					if moon.Parent then
						moon.Position = m0 - side * 9 * a
					end
					if shadow.Parent then
						shadow.Transparency = 0.3 + a * 0.7
					end
				end, function()
					S.remove(moon)
					S.remove(shadow)
					if sun.Parent then
						S.fade(sun, 0.5)
					end
				end)
			end, "eclissi diamante")
		end)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				eclipse(ps, item)
			end, "eclissi")
		end,
	}
end
