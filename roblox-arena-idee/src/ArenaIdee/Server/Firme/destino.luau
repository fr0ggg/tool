-- DESTINO (stella T, buff): il destino e' dalla tua e meta' dei colpi tornano a chi li tira, come sempre. In
-- piu' accanto al nemico spunta un palo con una grande FRECCIA viola e oro con scritto DESTINO. La freccia
-- gira come una trottola, "DI QUA? DI LA'?", poi si ferma puntata su di lui: "TU!". Si stacca dal palo e
-- si stende per terra sotto i suoi piedi come un tappeto a forma di freccia (il cerchio e' l'avviso):
-- "SI PARTE!", e lo fa scivolare via lungo la strada decisa. In punta la freccia si alza come un trampolino,
-- "HOP!", e lo lancia in aria. Il palo, soddisfatto: "ERA DESTINO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(130, 60, 200)
	local GOLD = Color3.fromRGB(250, 200, 60)
	local WOOD = Color3.fromRGB(120, 85, 55)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cV = item.colors[1] or VIOLET
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P + sd * 4.5)
		local T = P + d * 7
		local L = 3.7
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(7, 0.6, 0.6), color = WOOD, mat = "Wood", life = L })
		local board = S.part({ size = Vector3.new(1.8, 0.4, 6), color = cV, mat = "Wood", life = L })
		local chev = {}
		for i = 1, 2 do
			chev[i] = S.part({ size = Vector3.new(0.6, 0.45, 2.8), color = cG, life = L })
		end
		-- y: palo che sale; ang: direzione della freccia sul palo; lay: quanto e' stesa (0..1); ramp: punta alzata
		local st = { y = -7, ang = 0, spin = 14, lay = 0, ramp = 0 }
		local toE = math.atan2(-(-sd).Z, (-sd).X)
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			st.ang = st.ang + st.spin * dt
			pole.CFrame = CFrame.new(Q + UP * (st.y + 3.5)) * CFrame.Angles(0, 0, math.pi / 2)
			-- in piedi sul palo: tavola verticale che punta in orizzontale nella direzione ang
			local dirA = Vector3.new(math.cos(st.ang), 0, -math.sin(st.ang))
			local standC = Q + UP * (st.y + 6.2) + dirA * 2.2
			local stand = CFrame.lookAt(standC, standC + dirA) * CFrame.Angles(0, 0, math.pi / 2)
			-- stesa per terra sotto il nemico, punta verso d
			local layC = P + d * 2 + UP * 0.25
			local flat = CFrame.lookAt(layC, layC + d)
			local F = stand:Lerp(flat, S.ease.inOut(st.lay))
			local len = 6 + 4 * st.lay
			board.Size = Vector3.new(1.8, 0.4, len)
			board.CFrame = F
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				chev[i].CFrame = F * CFrame.new(0, 0, -len / 2) * CFrame.Angles(-st.ramp * 0.9, 0, 0)
					* CFrame.new(0, st.ramp * 0.3, 0) * CFrame.Angles(0, s * 0.75, 0) * CFrame.new(0, 0.05, 1.1)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = -7 * (1 - S.ease.out(a))
		end)
		S.say(pole, "DI QUA? DI LA'?", cG, 0.7)
		S.seq({
			{ 0.7, function()
				-- si ferma puntata sul nemico
				st.spin = 0
				local a0 = st.ang % (math.pi * 2)
				local tgt = toE % (math.pi * 2)
				if tgt < a0 then
					tgt = tgt + math.pi * 2
				end
				S.anim(0.25, function(a)
					st.ang = a0 + (tgt - a0) * S.ease.out(a)
				end)
			end },
			{ 0.95, function()
				S.show("label", Q + UP * 9, { tx = "TU!", c = cV, size = 1.3 })
				S.warn(P, 4, 0.8, c)
			end },
			{ 1.15, function()
				S.anim(0.4, function(a)
					st.lay = a
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				board.Material = Enum.Material.Neon
				S.show("label", P + UP * 5, { tx = "SI PARTE!", c = cG, size = 1.1 })
				S.show("smoke", P, { c = cV, n = 5 })
				-- la spinta parte dalla coda della freccia: scivola verso la punta
				S.hit(u, P - d * 3, 4.5, 6 * k, { knock = 26, slow = 0.6, fx = item.fx, bag = bag })
				S.warn(T, 3.5, 0.65, c)
			end },
			{ 2.2, function()
				S.anim(0.18, function(a)
					st.ramp = S.ease.back(a)
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", T + UP * 6, { tx = "HOP!", c = cG, size = 1.3 })
				S.show("sparkle", T + UP * 2, { c = cG, n = 8 })
				S.hit(u, T, 3.5, 8 * k, { knock = 8, up = 34, fx = item.fx, bag = bag })
			end },
			{ 2.75, function()
				S.say(pole, "ERA DESTINO!", cV, 0.8)
				board.Material = Enum.Material.Wood
			end },
			{ 3.2, function()
				for _, p in ipairs({ pole, board, chev[1], chev[2] }) do
					S.fade(p, 0.4)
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
				go(ps, item)
			end, "destino")
		end,
	}
end
