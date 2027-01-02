-- SENSO UNICO (stella Q, force): il soffio che spinge tutti in una direzione sola resta. Al primo uso e poi
-- ogni terzo, sopra il nemico compare un disco blu con la FRECCIA BIANCA che gira come l'ago di una bussola
-- impazzita: "DI QUA? DI LA'? DI SU'?". Rallenta... e si blocca puntando lontano da te: "SENSO UNICO!".
-- La corsia si accende per terra (l'avviso), la freccia si stacca dal cartello, scende dietro al nemico e
-- parte a tutta lungo la corsia spingendolo via: "SI VA DI LA'!". In fondo si pianta a terra: "TONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(30, 90, 200)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function arrow(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.sensoT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLUE
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3
		local dial = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7, 7), color = cB, life = L })
		local shaft = S.part({ size = Vector3.new(0.9, 0.5, 4), color = cW, life = L })
		local heads = {}
		for j = 1, 2 do
			heads[j] = S.part({ size = Vector3.new(0.9, 0.5, 2.4), color = cW, life = L })
		end
		-- A: centro della freccia; ang: angolo dell'ago (0 = punta lontano da te); sc: grandezza
		local base = math.atan2(-d.X, -d.Z)
		local st = { A = P + UP * 7, ang = 0, spd = 14, sc = 1, dial = 0 }
		S.loop(function(dt, t)
			if not shaft.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			local v = (CFrame.Angles(0, base + st.ang, 0)).LookVector
			local f = CFrame.lookAt(st.A, st.A + v)
			shaft.Size = Vector3.new(0.9 * st.sc, 0.5, 4 * st.sc)
			shaft.CFrame = f * CFrame.new(0, 0, 0.6 * st.sc)
			for j = 1, 2 do
				local side = (j == 1) and -1 or 1
				heads[j].Size = Vector3.new(0.9 * st.sc, 0.5, 2.4 * st.sc)
				heads[j].CFrame = f * CFrame.new(0, 0, -1.6 * st.sc) * CFrame.Angles(0, side * 0.75, 0) * CFrame.new(0, 0, 1.1 * st.sc)
			end
			dial.CFrame = CFrame.new(P + UP * 6.6 + UP * st.dial) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.say(P + UP * 10, "DI QUA? DI LA'? DI SU'?", cW, 0.9)
		S.show("glyphs", P + UP * 8, { tx = "?", c = cW, mode = "orbit", n = 3, r = 3 })
		-- l'ago rallenta e si ferma sulla direzione giusta (un giro intero in piu')
		G.after(0.5, function()
			local a0 = st.ang
			local goal = math.ceil(a0 / (2 * math.pi) + 1) * 2 * math.pi
			st.spd = 0
			S.anim(0.6, function(a)
				st.ang = a0 + (goal - a0) * S.ease.out(a)
			end)
		end, "senso ago")
		local A0 = P - d * 3 + UP * 2.2
		local A1 = P + d * 16 + UP * 2.2
		S.seq({
			{ 1.1, function()
				S.say(P + UP * 11, "SENSO UNICO!", cB, 0.8)
				local mid = P + d * 6.5 + UP * 0.1
				S.part({ size = Vector3.new(5, 0.1, 19), color = c, neon = true, transp = 0.6, cf = S.face(mid, d), life = 0.75 })
				S.warn(P, 3.5, 0.65, c)
				S.anim(0.3, function(a)
					st.dial = -a * 7
				end)
				local from = st.A
				S.anim(0.5, function(a)
					st.A = from:Lerp(A0, S.ease.inOut(a))
					st.sc = 1 + 0.6 * a
				end)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SI VA DI LA'!", c = cW, size = 1.1 })
				local seen = {}
				local prev = A0
				S.anim(0.45, function(a)
					st.A = A0:Lerp(A1, a)
					S.sweep(u, prev, st.A, 3, 8 * k, { knock = 30, up = 8, fx = item.fx, bag = bag }, seen)
					prev = st.A
				end)
			end },
			{ 2.22, function()
				S.show("label", A1 + UP * 4, { tx = "TONK!", c = cB, size = 1.2 })
				S.fx("thud", { pos = A1 - UP * 2, r = 3 })
				S.anim(0.15, function(a)
					st.A = A1 - UP * 1.2 * a
				end)
			end },
			{ 2.55, function()
				S.fade(shaft, 0.35)
				S.fade(heads[1], 0.35)
				S.fade(heads[2], 0.35)
				S.fade(dial, 0.35)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.sensoT or 0) then
				return
			end
			arrow(ps, item, w)
		end,
	}
end
