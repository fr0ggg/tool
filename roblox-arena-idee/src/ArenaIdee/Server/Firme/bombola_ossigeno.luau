-- BOMBOLA D'OSSIGENO (stella L, buff): l'aria fresca ti fa recuperare vita come sempre. In piu' la bombola ti
-- salta giu' dalla schiena e col suo tubo gonfia un lungo PALLONCINO: "FSSSS!". Il palloncino si attorciglia
-- da solo, "SQUIIK! SQUIIK!", e diventa un CAGNOLINO DI PALLONCINO che trotterella fino al nemico (il cerchio
-- e' l'avviso) e gli salta addosso: "BOING!". Poi la bombola gli soffia dentro ancora un po' d'aria... troppa:
-- il cagnolino si gonfia, si gonfia e scoppia in coriandoli: "POP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 245, 250)
	local SKY = Color3.fromRGB(120, 200, 255)
	local HOSE = Color3.fromRGB(40, 40, 45)
	-- forma del cagnolino: { dimensioni, posizione locale, piega }
	local DOG = {
		{ Vector3.new(1, 1, 2.4), Vector3.new(0, 1.6, 0), 0 },
		{ Vector3.new(1.1, 1.1, 1.1), Vector3.new(0, 2.5, -1.4), 0 },
		{ Vector3.new(0.6, 0.6, 1), Vector3.new(0, 2.4, -2.2), 0 },
		{ Vector3.new(0.4, 1, 0.4), Vector3.new(-0.35, 3.2, -1.3), 0 },
		{ Vector3.new(0.4, 1, 0.4), Vector3.new(0.35, 3.2, -1.3), 0 },
		{ Vector3.new(0.5, 1.4, 0.5), Vector3.new(-0.45, 0.7, -0.8), 0 },
		{ Vector3.new(0.5, 1.4, 0.5), Vector3.new(0.45, 0.7, -0.8), 0 },
		{ Vector3.new(0.5, 1.4, 0.5), Vector3.new(-0.45, 0.7, 0.8), 0 },
		{ Vector3.new(0.5, 1.4, 0.5), Vector3.new(0.45, 0.7, 0.8), 0 },
		{ Vector3.new(0.4, 1.2, 0.4), Vector3.new(0, 2.3, 1.4), -0.6 },
	}

	local function dog(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = G.fxColor(item.fx, item.colors[2] or SKY)
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
		local O0 = S.ground(G.pos(u))
		local d = G.flatDir(O0, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local O = O0 + side * 3
		local L = 3.4
		local ok, m = pcall(S.model, item, { height = 2.4 })
		local tank = ok and m or S.part({ shape = "Cylinder", size = Vector3.new(2.4, 1.3, 1.3), color = WHITE })
		S.remove(tank, L)
		S.place(tank, CFrame.new(O + UP * 1.2))
		local valve = O + UP * 2.6
		local hose = {}
		for i = 1, 4 do
			hose[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = HOSE, life = L, cf = CFrame.new(valve + side * (i * 0.4) + UP * (i * 0.15)) })
		end
		local parts = {}
		for i = 1, #DOG do
			parts[i] = S.part({ shape = "Ball", size = DOG[i][1], color = cA, mat = "SmoothPlastic", transp = 1, life = L })
		end
		-- twist: 0 = palloncino dritto, 1 = cagnolino; pos: dove sta il cane; hop: saltello; scale: gonfiaggio
		local st = { twist = 0, pos = O + side * 2.2, hop = 0, scale = 1, wob = 0 }
		S.loop(function(dt, t)
			if not parts[1].Parent then
				return false
			end
			local base = S.face(st.pos + UP * st.hop, d)
			local line = valve + side * 2
			for i = 1, #DOG do
				local q = DOG[i]
				local dogCf = base * CFrame.new(q[2] * st.scale) * CFrame.Angles(q[3], 0, math.sin(t * 20 + i) * 0.08 * st.wob)
				local straight = CFrame.new(line + UP * (i * 0.55)) * CFrame.Angles(0, 0, math.pi / 2)
				if parts[i].Parent then
					parts[i].Size = q[1] * st.scale
					parts[i].CFrame = straight:Lerp(dogCf, st.twist)
				end
			end
			return true
		end, L)
		S.say(tank, "FSSSS!", WHITE, 0.6)
		for i = 1, #DOG do
			G.after(0.04 * i, function()
				if parts[i].Parent then
					parts[i].Transparency = 0
				end
			end, "bombola palloncino")
		end
		S.seq({
			{ 0.5, function()
				S.show("label", O + side * 2 + UP * 6, { tx = "SQUIIK! SQUIIK!", c = cA, size = 0.9 })
				S.anim(0.45, function(a)
					st.twist = S.ease.inOut(a)
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.say(parts[2], "BAU! (SQUIIK)", cA, 0.5)
				S.warn(P, 3.6, 0.9, cA)
				local from = st.pos
				local to = P - d * 1.5
				S.anim(0.7, function(a)
					st.pos = from:Lerp(to, a)
					st.hop = math.abs(math.sin(a * math.pi * 4)) * 1.2
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				local from = st.pos
				S.anim(0.25, function(a)
					st.pos = from:Lerp(P, a)
					st.hop = math.sin(a * math.pi) * 3
				end)
				S.show("label", P + UP * 6, { tx = "BOING!", c = cA, size = 1.1 })
				S.hit(u, P, 3.6, 4 * k, { knock = 4, up = 6, fx = item.fx, bag = bag })
			end },
			{ 2.0, function()
				S.say(tank, "ANCORA UN PO' D'ARIA...", WHITE, 0.6)
				S.warn(P, 4.6, 0.6, cA)
				st.wob = 1
				S.anim(0.55, function(a)
					st.scale = 1 + 0.7 * a
				end)
			end },
			{ 2.6, function()
				for i = 1, #DOG do
					S.remove(parts[i])
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "POP!", c = cA, size = 1.5 })
				S.show("confetti", P + UP * 2, { c = cA, c2 = WHITE, n = 16 })
				S.fx("pop", { c = cA, pos = P + UP * 2, r = 4.6 })
				S.hit(u, P, 4.6, 8 * k, { knock = 18, up = 6, stun = 0.4, fx = item.fx, bag = bag })
				S.show("sparkle", u.model, { c = cA, n = 8 })
			end },
			{ 2.8, function()
				S.fade(tank, 0.3)
				for i = 1, 4 do
					S.fade(hose[i], 0.3)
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
			G.after(0.1, function()
				dog(ps, item)
			end, "bombola ossigeno")
		end,
	}
end
