-- SCATOLA DI CIOCCOLATINI (stella R, buff): la scatola da dividere con gli amici che cura tutti resta. In piu'
-- sopra di te si apre una scatola a CUORE gigante: il coperchio si alza e i cioccolatini saltano fuori verso
-- di te, "GNAM!". "E PER TE?": al nemico arrivano solo i PIROTTINI di carta vuoti, che gli piovono attorno
-- (il cerchio e' l'avviso) e lo lasciano confuso, "VUOTI?!". Per finire il coperchio a cuore vola su di lui e
-- lo schiaccia giu' con un "SMACK!" pieno di cuoricini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(215, 30, 60)
	local CHOCO = Color3.fromRGB(105, 60, 35)
	local GOLD = Color3.fromRGB(240, 195, 70)
	local PINK = Color3.fromRGB(255, 130, 180)

	-- cuore visto dall'alto: due dischi e un rombo (offset locali)
	local function heart(cf, th, s, col, parts)
		parts[1].Size = Vector3.new(th, 2.4 * s, 2.4 * s)
		parts[1].CFrame = cf * CFrame.new(-0.95 * s, 0, -0.5 * s) * CFrame.Angles(0, 0, math.pi / 2)
		parts[2].Size = Vector3.new(th, 2.4 * s, 2.4 * s)
		parts[2].CFrame = cf * CFrame.new(0.95 * s, 0, -0.5 * s) * CFrame.Angles(0, 0, math.pi / 2)
		parts[3].Size = Vector3.new(2.45 * s, th, 2.45 * s)
		parts[3].CFrame = cf * CFrame.new(0, 0, 0.55 * s) * CFrame.Angles(0, math.pi / 4, 0)
	end

	local function box(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cC = item.colors[2] or CHOCO
		local cG = item.colors[3] or GOLD
		local c = G.fxColor(item.fx, PINK)
		local L = 3.4
		local base, lid = {}, {}
		for i = 1, 3 do
			base[i] = S.part({ shape = (i < 3) and "Cylinder" or nil, color = cG, life = L })
			lid[i] = S.part({ shape = (i < 3) and "Cylinder" or nil, color = cR, life = L })
		end
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		-- at = scatola sopra di te, open = angolo del coperchio, lidAt = coperchio in volo (nil = sulla scatola)
		local st = { open = 0, lidAt = nil, lidSpin = 0 }
		S.loop(function(dt, t)
			if not base[1].Parent then
				return false
			end
			local at = G.pos(u) + UP * 6
			local cf = CFrame.lookAt(at, at - d)
			heart(cf, 0.9, 1, cG, base)
			local lcf
			if st.lidAt then
				lcf = CFrame.new(st.lidAt) * CFrame.Angles(0, st.lidSpin, 0)
			else
				lcf = cf * CFrame.new(0, 0.6, -1.6) * CFrame.Angles(st.open, 0, 0) * CFrame.new(0, 0, 1.6)
			end
			heart(lcf, 0.35, st.lidAt and 1.6 or 1.05, cR, lid)
			return u.alive
		end, L)
		S.say(u.model, "SI DIVIDE!", cR, 0.6)
		S.anim(0.35, function(a)
			st.open = -1.9 * S.ease.back(a)
		end)
		local P
		S.seq({
			{ 0.3, function()
				local from = G.pos(u) + UP * 6.5
				for i = 1, 4 do
					local ch = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cC, life = 1 })
					local off = Vector3.new(math.cos(i * 1.57), 0, math.sin(i * 1.57)) * 2.5
					S.fly(ch, from, G.pos(u) + off, 0.5, 3, function()
						S.remove(ch)
					end)
				end
				S.show("label", G.pos(u) + UP * 9, { tx = "GNAM!", c = cC, size = 0.9 })
			end },
			{ 0.6, function()
				local e2 = S.enemy(u, 55)
				if not e2 then
					return
				end
				P = S.ground(G.pos(e2))
				S.say(u.model, "E PER TE?", c, 0.7)
				S.warn(P, 4, 0.6, c)
				local from = G.pos(u) + UP * 6.5
				for i = 1, 5 do
					local cup = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.4, 1.4), color = Color3.fromRGB(250, 245, 235), life = 1.4 })
					local a = i * math.pi * 2 / 5
					S.fly(cup, from, P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.4 + UP * 0.4, 0.5 + i * 0.02, 5, function()
						S.fade(cup, 0.5)
					end, 2)
				end
			end },
			{ 1.2, function()
				if not (P and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "VUOTI?!", c = cG, size = 1 })
				local _, list = S.hit(u, P, 4, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "confuse", 1.3, 1, u)
				end
				S.warn(P, 4, 0.65, c)
				local from = G.pos(u) + UP * 7
				S.anim(0.4, function(a)
					st.lidAt = from:Lerp(P + UP * 9, a) + UP * 4 * math.sin(a * math.pi)
					st.lidSpin = a * 6
				end)
			end },
			{ 1.65, function()
				if not P then
					return
				end
				local from = P + UP * 9
				S.anim(0.2, function(a)
					st.lidAt = from:Lerp(P + UP * 0.6, a * a)
				end)
			end },
			{ 1.85, function()
				if not (P and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "SMACK!", c = cR, size = 1.3 })
				S.show("glyphs", P + UP * 3, { tx = "♥", c = c, n = 10, mode = "burst", r = 3 })
				S.shake(P, 0.6)
				S.hit(u, P, 4, 9 * k, { knock = 14, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				for i = 1, 3 do
					S.fade(base[i], 0.3)
					S.fade(lid[i], 0.3)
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
			G.after(0.15, function()
				box(ps, item)
			end, "scatola_cioccolatini")
		end,
	}
end
