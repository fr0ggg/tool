-- OLOGRAMMA (stella F, potere): sparisci come sempre, ma ai tuoi piedi resta un piccolo proiettore.
-- Proietta una tua copia azzurra e tremolante che corre dal nemico, lo saluta ("CIAO! SONO IO!") e gli
-- si pianta davanti. Sopra parte il conto alla rovescia del SOVRACCARICO col suo cerchio: la copia si
-- gonfia, sfarfalla e scoppia in mille quadratini di luce che stordiscono chi e' rimasto li'. "BZZZT!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOLO = Color3.fromRGB(80, 230, 255)

	-- la copia: testa, busto, braccia, gambe (offset dal centro della figura)
	local BODY = {
		{ Vector3.new(1.2, 1.2, 1.2), CFrame.new(0, 2.6, 0), "Ball" },
		{ Vector3.new(2, 2, 1), CFrame.new(0, 1, 0) },
		{ Vector3.new(0.8, 2, 0.8), CFrame.new(-1.45, 1, 0) },
		{ Vector3.new(0.8, 2, 0.8), CFrame.new(1.45, 1, 0) },
		{ Vector3.new(0.9, 2, 0.9), CFrame.new(-0.5, -1, 0) },
		{ Vector3.new(0.9, 2, 0.9), CFrame.new(0.5, -1, 0) },
	}

	local function decoy(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or HOLO)
		local home = S.ground(G.pos(u))
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.2, 2.2), color = c, neon = true, life = 3.2, cf = CFrame.new(home + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2) })
		local beam = S.part({ size = Vector3.new(0.3, 0.3, 1), color = c, neon = true, transp = 0.6, life = 3 })
		local parts = {}
		for i = 1, #BODY do
			parts[i] = S.part({ size = BODY[i][1], shape = BODY[i][3], color = c, neon = true, transp = 0.45, life = 3 })
		end
		local foe = S.enemy(u, 45)
		local st = { pos = home + UP * 3, face = S.dir(u, ps.aim), scale = 1, run = 0 }
		local function draw(tt)
			local root = CFrame.lookAt(st.pos, st.pos + st.face)
			for i = 1, #BODY do
				local off = BODY[i][2]
				if i >= 3 then
					local sw = math.sin(st.run * 14 + i * 1.6) * 0.6
					off = off * CFrame.Angles(sw, 0, 0)
				end
				local p = parts[i]
				if p.Parent then
					p.Size = BODY[i][1] * st.scale
					p.CFrame = root * CFrame.new(off.Position * st.scale) * (off - off.Position)
					p.Transparency = 0.35 + 0.3 * math.abs(math.sin(tt * 23 + i))
				end
			end
			local a, b = home + UP * 0.4, st.pos
			beam.Size = Vector3.new(0.3, 0.3, math.max(0.1, (b - a).Magnitude))
			beam.CFrame = CFrame.lookAt((a + b) / 2, b)
		end
		S.say(disc, "CIAO! SONO IO!", c, 1)
		-- 1) la copia corre dal nemico (poi si pianta li': posizione bloccata)
		S.loop(function(dt, tt)
			if not (parts[2].Parent and u.alive) then
				return false
			end
			if tt < 0.8 then
				local goal = foe and foe.alive and G.pos(foe) or (home + st.face * 14 + UP * 3)
				local d = Vector3.new(goal.X - st.pos.X, 0, goal.Z - st.pos.Z)
				if d.Magnitude > 2 then
					st.face = d.Unit
					st.pos = st.pos + d.Unit * math.min(d.Magnitude - 2, 22 * dt)
					st.pos = S.ground(st.pos) + UP * 3
					st.run = st.run + dt
				end
			end
			draw(tt)
			return true
		end, 2.4)
		local spot
		S.seq({
			{ 0.8, function()
				if not (u.alive and parts[2].Parent) then
					return
				end
				spot = S.ground(st.pos + st.face * 2)
				S.warn(spot, 6, 1.3, c)
				S.show("count", st.pos + UP * 2, { n = 3, tx = "SOVRACCARICO!", c = c })
				S.show("glitch", parts[2], { c = c })
				S.anim(1.3, function(a)
					st.scale = 1 + 0.8 * a * a
				end)
			end },
			-- 2) scoppia in quadratini di luce
			{ 2.1, function()
				for i = 1, #parts do
					S.remove(parts[i])
				end
				S.remove(beam)
				if not (spot and u.alive) then
					return
				end
				S.show("props", spot + UP * 3, { c = c, n = 16, mode = "cube" })
				S.show("label", spot + UP * 5, { tx = "BZZZT!", c = c })
				S.flash(spot + UP * 2, c, 7)
				S.hit(u, spot, 6, 12 * k, { knock = 30, stun = 1, fx = item.fx, bag = bag })
				S.fade(disc, 0.5)
			end },
		})
	end

	return {
		onUse = function(ps, item)
			decoy(ps, item)
		end,
	}
end
