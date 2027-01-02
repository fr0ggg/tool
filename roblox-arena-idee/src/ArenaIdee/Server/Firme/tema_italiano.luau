-- TEMA IN CLASSE (stella P, shoot): i fogli fitti fitti che trapassano tutti in fila restano. Al primo colpo
-- e poi ogni quattro sopra il nemico si apre il foglio protocollo con la traccia: "TEMA: LA MIA ESTATE". E il
-- tema prende vita, riga dopo riga: "AL MARE..." un pallone da spiaggia gli rimbalza in testa, "...CASTELLI
-- DI SABBIA..." un secchiello gigante gli si capovolge addosso, "...E L'OMBRELLONE!" che si apre di scatto
-- da sotto i suoi piedi e lo lancia in aria. "FINE!". Ogni riga ha il suo cerchio d'avviso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 248, 235)
	local SAND = Color3.fromRGB(235, 205, 130)

	local function essay(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		w.temaT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[2] or Color3.fromRGB(50, 90, 220)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local Q = P + UP * 9
		local sheet = S.part({ size = Vector3.new(6, 4, 0.1), color = PAPER, mat = "Fabric", life = 3.4, cf = S.face(Q, -d) })
		local margin = S.part({ size = Vector3.new(0.12, 4, 0.12), color = Color3.fromRGB(230, 60, 60), life = 3.4, cf = S.face(Q, -d) * CFrame.new(-2.4, 0, -0.08) })
		S.show("label", Q + UP * 3, { tx = "TEMA: LA MIA ESTATE", c = cB, size = 0.9 })
		S.warn(P, 2.6, 0.6, c)
		local function aimNow()
			return S.ground(e.alive and G.pos(e) or P)
		end
		local spot = {}
		S.seq({
			-- 1: il pallone da spiaggia
			{ 0.3, function()
				S.say(sheet, "AL MARE...", cB, 0.6)
				local ball = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = Color3.fromRGB(250, 220, 60), life = 1.6 })
				S.fly(ball, Q, P + UP * 1.5, 0.3, 0, function()
					S.fly(ball, P + UP * 1.5, S.ground(P + d * 7) + UP * 1.2, 0.6, 6, function()
						S.fade(ball, 0.3)
					end, 1)
				end, 1)
			end },
			{ 0.6, function()
				if u.alive then
					S.fx("pop", { c = c, pos = P + UP * 3, r = 2 })
					S.hit(u, P, 2.6, 3 * k, { knock = 6, fx = item.fx, bag = bag })
				end
				spot.b = aimNow()
				S.warn(spot.b, 2.6, 0.65, cB)
			end },
			-- 2: il secchiello capovolto
			{ 0.75, function()
				S.say(sheet, "...CASTELLI DI SABBIA...", cB, 0.6)
				spot.pail = S.part({ shape = "Cylinder", size = Vector3.new(3, 3.2, 3.2), color = cB, life = 1.8, cf = CFrame.new(spot.b + UP * 14) * CFrame.Angles(0, 0, math.pi / 2) })
			end },
			{ 1.0, function()
				local pl = spot.pail
				if pl and pl.Parent then
					S.anim(0.25, function(a)
						if pl.Parent then
							pl.CFrame = CFrame.new(spot.b + UP * (1.5 + 12.5 * (1 - a * a))) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end)
				end
			end },
			{ 1.27, function()
				if u.alive then
					S.fx("thud", { pos = spot.b, r = 2.6 })
					S.hit(u, spot.b, 2.6, 4 * k, { knock = 2, stun = 0.6, fx = item.fx, bag = bag })
				end
			end },
			{ 1.7, function()
				if spot.pail and spot.pail.Parent then
					S.fly(spot.pail, spot.pail.Position, spot.pail.Position + UP * 6, 0.3, 0)
					S.fade(spot.pail, 0.3)
				end
				S.part({ shape = "Ball", size = Vector3.new(3, 1.6, 3), color = SAND, mat = "Sand", life = 1.4, cf = CFrame.new(spot.b + UP * 0.3) })
				spot.u = aimNow()
				S.warn(spot.u, 3.4, 0.7, c)
				S.say(sheet, "...E L'OMBRELLONE!", cB, 0.7)
			end },
			-- 3: l'ombrellone si apre da sotto
			{ 2.4, function()
				local U = spot.u
				local pole = S.part({ size = Vector3.new(0.4, 0.4, 0.4), color = PAPER, life = 1.2, cf = CFrame.new(U) })
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1, 1), color = c, life = 1.2, cf = CFrame.new(U) })
				S.anim(0.2, function(a)
					if pole.Parent then
						local h = 6 * a
						pole.Size = Vector3.new(0.4, math.max(0.4, h), 0.4)
						pole.CFrame = CFrame.new(U + UP * (h / 2))
						local r = 1 + 7 * S.ease.back(a)
						cap.Size = Vector3.new(0.6, r, r)
						cap.CFrame = CFrame.new(U + UP * (h + 0.3)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					S.fade(pole, 0.6)
					S.fade(cap, 0.6)
				end)
				if u.alive then
					S.hit(u, U, 3.4, 7 * k, { knock = 8, up = 24, fx = item.fx, bag = bag })
					S.show("confetti", U + UP * 6, { c = c, c2 = cB, n = 14 })
				end
			end },
			{ 2.8, function()
				S.show("label", Q + UP * 2, { tx = "FINE!", c = cB, size = 1.2 })
				S.fade(sheet, 0.5)
				S.fade(margin, 0.5)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.temaT or 0) then
				return
			end
			essay(ps, item, w)
		end,
	}
end
