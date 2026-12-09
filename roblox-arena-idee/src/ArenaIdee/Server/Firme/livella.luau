-- LIVELLA (stella I, buff): ti rimette in bolla come sempre (via veleni, fuoco e stordimenti). In piu' sotto
-- al nemico si posa una livella gigante con la sua fialetta verde: la bolla d'aria trema, poi scappa verso
-- un'estremita' e la livella si inclina come uno scivolo: "FUORI BOLLA!", il nemico scivola via con lei.
-- In fondo scatta su la squadra di metallo: "CLAC!"... e la livella torna dritta: "IN BOLLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIAL = Color3.fromRGB(150, 255, 120)
	local STEEL = Color3.fromRGB(180, 185, 195)

	local function level(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local body = item.colors[1] or Color3.fromRGB(250, 210, 40)
		local glass = item.colors[2] or VIAL
		local c = G.fxColor(item.fx, glass)
		local d0 = S.dir(u, ps.aim)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + d0 * 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.5 then
				d = d0
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local L = 14
			local E = P + side * 4.5
			local bar = S.part({ size = Vector3.new(L, 0.8, 2.2), color = body, life = 2.8 })
			local vial = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.9, 0.9), color = glass, transp = 0.4, mat = "Glass", life = 2.8 })
			local bubble = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(255, 255, 255), neon = true, life = 2.8 })
			local stop = S.part({ size = Vector3.new(0.5, 0.2, 3), color = STEEL, mat = "Metal", life = 2.8 })
			local st = { tilt = 0, bub = 0, stop = 0 }
			S.warn(P, 3.5, 0.9, c)
			S.warn(E, 5, 1.4, glass)
			S.say(P + UP * 4, "...?", glass, 0.6)
			S.loop(function(dt, t)
				if not bar.Parent then
					return false
				end
				local cf = CFrame.lookAt(P + UP * 0.4, P + UP * 0.4 + side) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, -st.tilt)
				bar.CFrame = cf
				vial.CFrame = cf * CFrame.new(0, 0.55, 0)
				local wob = t < 0.6 and math.sin(t * 30) * 0.3 or 0
				bubble.CFrame = cf * CFrame.new(math.clamp(st.bub + wob, -1.2, 1.2), 0.6, 0)
				stop.CFrame = cf * CFrame.new(L / 2 - 0.3, 0.4 + 1.5 * st.stop, 0)
				stop.Size = Vector3.new(0.5, 0.2 + 3 * st.stop, 3)
				return t < 2.7
			end, 2.8)
			-- la bolla scappa e la livella si inclina: si scivola
			G.after(0.6, function()
				if not (u.alive and bar.Parent) then
					return
				end
				S.show("label", P + UP * 6, { tx = "FUORI BOLLA!", c = glass, size = 1.1 })
				S.anim(0.5, function(a)
					st.bub = -1.2 * S.ease.out(a)
					st.tilt = 0.18 * a
				end)
				S.hit(u, P, 3.5, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = bag })
				local t0 = G.now()
				S.loop(function(dt)
					if not (e and e.alive and bar.Parent) or G.now() - t0 > 0.8 then
						return false
					end
					if G.hitDist(e, P - side * (L / 2), E) <= 3.5 then
						G.pull(e, side * 12 * dt)
					end
					return true
				end, 1)
			end, "livella scivolo")
			-- la squadra in fondo: CLAC!
			G.after(1.4, function()
				if not (u.alive and bar.Parent) then
					return
				end
				S.anim(0.12, function(a)
					st.stop = a
				end)
				S.show("label", E + UP * 5, { tx = "CLAC!", c = STEEL, size = 1.3 })
				S.fx("shieldhit", { model = u.model, pos = E + UP * 2 })
				S.shake(E, 0.6)
				S.hit(u, E, 5, 7 * k, { knock = 26, up = 6, stun = 0.6, fx = item.fx, bag = bag })
			end, "livella clac")
			G.after(1.9, function()
				if not bar.Parent then
					return
				end
				S.anim(0.4, function(a)
					st.bub = -1.2 * (1 - S.ease.back(a))
					st.tilt = 0.18 * (1 - a)
					st.stop = 1 - a
				end)
				S.say(bar, "IN BOLLA!", body, 0.7)
				S.show("sparkle", P + UP, { c = glass, n = 6 })
				S.fade(bar, 0.6)
				S.fade(vial, 0.6)
				S.fade(bubble, 0.6)
				S.fade(stop, 0.6)
			end, "livella dritta")
		end, "livella")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			level(ps, item)
		end,
	}
end
