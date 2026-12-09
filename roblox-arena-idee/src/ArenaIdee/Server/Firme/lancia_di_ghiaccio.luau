-- LANCIA DI GHIACCIO (stella M, shoot): la lancia di ghiaccio che trapassa la fila e congela resta. Al primo
-- colpo e poi ogni tre una lancia gigante si pianta dritta accanto al nemico e diventa un ALBERO DELLA
-- CUCCAGNA ghiacciato, con in cima la ruota dei premi surgelati. Un omino di neve ci si arrampica, "SU...
-- SU...", ma scivola giu' ("SCIVOLAAA!"); ci riprova, arriva in cima e "PRESO!": stacca la ruota e i premi
-- (un pesce, un cono gelato e una forma di formaggio) piovono uno dopo l'altro sul nemico (cerchio d'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(180, 230, 255)
	local SNOW = Color3.fromRGB(250, 252, 255)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local PRIZES = {
		{ Vector3.new(0.8, 0.8, 2.2), Color3.fromRGB(120, 170, 200), nil },
		{ Vector3.new(1.2, 1.2, 1.2), Color3.fromRGB(255, 170, 200), "Ball" },
		{ Vector3.new(0.8, 1.8, 1.8), Color3.fromRGB(250, 210, 70), "Cylinder" },
	}
	local H = 10

	local function pole(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		w.poleBusy = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or ICE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P + side * 2.4)
		local life = 2.9
		local stick = S.part({ size = Vector3.new(0.7, H, 0.7), cf = CFrame.new(Q + UP * (H / 2) + UP * 40), color = c, mat = "Ice", transp = 0.15, life = life })
		local wheel = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.4, 3.4), color = ICE, neon = true, transp = 0.3, life = life })
		local prizes = {}
		for i = 1, 3 do
			prizes[i] = S.part({ size = PRIZES[i][1], color = PRIZES[i][2], shape = PRIZES[i][3], life = life })
		end
		local man = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = SNOW, mat = "Snow", life = life })
		local eye = S.part({ size = Vector3.new(0.7, 0.2, 0.2), color = BLACK, life = life })
		local st = { drop = 40, climb = 0, free = {}, done = false }
		S.loop(function(dt, t)
			if st.done or not stick.Parent then
				return false
			end
			stick.CFrame = CFrame.new(Q + UP * (H / 2 + st.drop))
			local topP = Q + UP * (H + st.drop)
			wheel.CFrame = CFrame.new(topP) * CFrame.Angles(0, t * 2, math.pi / 2)
			for i = 1, 3 do
				if not st.free[i] and prizes[i].Parent then
					local a = t * 2 + i * math.pi * 2 / 3
					prizes[i].CFrame = CFrame.new(topP + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.5 - UP * 1.2)
				end
			end
			local mp = Q - d * 0.9 + UP * (0.8 + st.climb * (H - 1.5))
			man.CFrame = S.face(mp, d)
			eye.CFrame = S.face(mp, d) * CFrame.new(0, 0.3, -0.65)
			return true
		end, life)
		S.anim(0.25, function(a)
			st.drop = 40 * (1 - a * a)
		end, function()
			S.show("label", Q + UP * 4, { tx = "TUNK!", c = c, size = 1 })
			S.fx("spikes", { c = c, pos = Q, r = 2 })
		end)
		S.warn(P, 4, 1.5, c)
		S.seq({
			{ 0.3, function()
				S.say(man, "SU... SU...", SNOW, 0.6)
				S.anim(0.6, function(a)
					st.climb = 0.6 * a
				end)
			end },
			{ 0.9, function()
				S.say(man, "SCIVOLAAA!", c, 0.5)
				S.anim(0.3, function(a)
					st.climb = 0.6 * (1 - a * a)
				end)
			end },
			{ 1.2, function()
				S.say(man, "CE LA FACCIO!", SNOW, 0.5)
				S.anim(0.5, function(a)
					st.climb = a
				end)
			end },
			{ 1.6, function()
				S.warn(P, 4, 0.9, c)
			end },
			{ 1.75, function()
				S.show("label", Q + UP * (H + 3), { tx = "PRESO!", c = SNOW, size = 1.2 })
			end },
		})
		for i = 1, 3 do
			G.after(1.8 + (i - 1) * 0.18, function()
				local p = prizes[i]
				if not p.Parent then
					return
				end
				st.free[i] = true
				S.fly(p, p.Position, P + UP * 1, 0.3, 1, nil, 1)
				G.after(0.3, function()
					if not u.alive then
						return
					end
					S.fx("pop", { c = c, pos = P + UP, r = 3 })
					S.show("props", P + UP, { c = p.Color, n = 4, mode = "cube", size = 0.3 })
					local last = i == 3
					S.hit(u, P, 4, (last and 7 or 4) * k, { knock = last and 14 or 4, up = last and 10 or 0, freeze = last and 0.8 or nil, fx = item.fx, bag = bag })
					S.fade(p, 0.2)
				end, "cuccagna premio")
			end, "cuccagna caduta")
		end
		G.after(2.5, function()
			st.done = true
			for _, p in ipairs({ stick, wheel, man, eye }) do
				S.fade(p, 0.3)
			end
		end, "cuccagna fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.poleBusy or 0) then
				return
			end
			pole(ps, item, w)
		end,
	}
end
