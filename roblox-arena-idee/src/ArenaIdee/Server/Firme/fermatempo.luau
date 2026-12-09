-- FERMATEMPO (stella H, aura): il tempo rallenta come sempre. In piu' ai due lati del nemico spuntano due
-- enormi INGRANAGGI d'oro che girano in piedi e gli si stringono addosso (cerchio dorato: l'avviso).
-- "CLACK!": i denti si incastrano, il tempo si inceppa e lui resta fermo come in una foto. Poi gli
-- ingranaggi ripartono all'indietro a tutta velocita', "TIC-TAC-ROVESCIO!", e lo sputano via in alto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(235, 190, 70)
	local SAND = Color3.fromRGB(220, 200, 150)
	local SKY = Color3.fromRGB(150, 220, 255)
	local TEETH = 6

	local function jam(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local gc = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, item.colors[3] or SKY)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local side = G.flatDir(G.pos(u), P)
		side = Vector3.new(-side.Z, 0, side.X)
		local gears = {}
		for g = 1, 2 do
			local parts = { S.part({ shape = "Cylinder", size = Vector3.new(0.7, 5, 5), color = gc, mat = "Metal", life = 3.4 }) }
			parts[2] = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 1.4, 1.4), color = SAND, mat = "Metal", life = 3.4 })
			for t = 1, TEETH do
				parts[#parts + 1] = S.part({ size = Vector3.new(0.7, 1.1, 1), color = gc, mat = "Metal", life = 3.4 })
			end
			gears[g] = parts
		end
		local st = { gap = 9, spin = 3, ang = 0, lock = false }
		S.loop(function(dt, t)
			if not (u.alive and gears[1][1].Parent) then
				return false
			end
			if e and e.alive and not st.lock then
				P = S.ground(G.pos(e))
			end
			st.ang = st.ang + dt * st.spin
			for g = 1, 2 do
				local s = (g == 1) and 1 or -1
				local center = P + UP * 2.8 + side * s * st.gap
				local base = CFrame.lookAt(center, center + side) * CFrame.Angles(0, math.rad(90), 0)
				local rot = base * CFrame.Angles(st.ang * s + (g - 1) * 0.5, 0, 0)
				local parts = gears[g]
				parts[1].CFrame = rot
				parts[2].CFrame = rot
				for i = 1, TEETH do
					local a = i * math.pi * 2 / TEETH
					parts[2 + i].CFrame = rot * CFrame.Angles(a, 0, 0) * CFrame.new(0, 2.8, 0)
				end
			end
			return true
		end, 3.3)
		S.say(u.model, "FERMO LI'!", gc, 0.7)
		S.anim(1.3, function(a)
			st.gap = 9 - 6 * S.ease.inOut(a)
		end)
		S.seq({
			{ 0.8, function()
				st.lock = true
				S.warn(P, 3.5, 0.7, gc)
			end },
			-- CLACK: il tempo si inceppa
			{ 1.5, function()
				if not u.alive then
					return
				end
				st.spin = 0
				S.show("label", P + UP * 7, { tx = "CLACK!", c = gc, size = 1.2 })
				S.show("glyphs", P + UP * 4, { tx = "||", c = c, n = 4, mode = "spin", dur = 0.9 })
				S.shake(P, 0.5)
				S.hit(u, P, 3.5, 4 * k, { knock = 0, freeze = 1, fx = item.fx, bag = bag })
				S.warn(P, 4, 0.9, c)
			end },
			{ 1.9, function()
				if u.alive then
					S.say(P + UP * 6, "TIC-TAC-ROVESCIO!", c, 0.7)
					st.spin = -18
				end
			end },
			-- li sputa via
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("sparkle", P + UP * 3, { c = gc, n = 14 })
				S.fx("pulse", { c = c, pos = P, r = 4 })
				S.hit(u, P, 4, 8 * k, { knock = 20, up = 40, fx = item.fx, bag = bag })
				S.anim(0.5, function(a)
					st.gap = 3 + 8 * a
				end)
			end },
			{ 2.9, function()
				for g = 1, 2 do
					for i = 1, #gears[g] do
						S.fade(gears[g][i], 0.4)
					end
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
			jam(ps, item)
		end,
	}
end
