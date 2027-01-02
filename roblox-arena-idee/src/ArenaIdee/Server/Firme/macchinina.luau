-- MACCHININA (stella J, lancio): le macchinine che sfrecciano restano. Al primo lancio e poi ogni quarto per
-- terra si srotola la pista arancione di plastica dei giocattoli, da te fino al nemico, con un trampolino
-- in fondo (la pista accesa e' l'avviso). Una macchinina a molla si carica tirandosi indietro, "RRR-RRR-RRR!",
-- poi "ZIIIP!": corre sulla pista travolgendo chi c'e', vola dal trampolino e atterra sul nemico: "CRASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 130, 20)
	local TYRE = Color3.fromRGB(25, 25, 25)

	local function race(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local body = item.colors[1] or Color3.fromRGB(220, 30, 30)
		local stripe = item.colors[2] or Color3.fromRGB(255, 220, 40)
		local c = G.fxColor(item.fx, ORANGE)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		A = A + d * 3
		local D = Vector3.new(P.X - A.X, 0, P.Z - A.Z).Magnitude
		local R0 = A + d * math.max(2, D - 7) -- piede del trampolino
		local L = 2.8
		local track = S.part({ size = Vector3.new(2.6, 0.12, 1), color = ORANGE, life = L })
		local ramp = S.part({ shape = "Wedge", size = Vector3.new(2.6, 1.4, 3), color = ORANGE, life = L,
			cf = S.face(R0 + UP * 0.7 + d * 1.5, -d) })
		S.anim(0.3, function(a)
			local len = math.max(1, (R0 - A).Magnitude * a)
			if track.Parent then
				track.Size = Vector3.new(2.6, 0.12, len)
				track.CFrame = S.face(A + d * (len / 2) + UP * 0.06, d)
			end
		end)
		S.fx("line", { from = A + UP * 0.2, to = R0 + UP * 0.2, c = c, w = 2.6 })
		-- la macchinina: scocca, abitacolo, due assi con le ruote
		local car = S.part({ size = Vector3.new(1.3, 0.6, 2.4), color = body, life = L })
		local cab = S.part({ size = Vector3.new(1, 0.5, 1), color = stripe, life = L })
		local wf = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.7, 0.7), color = TYRE, life = L })
		local wb = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.7, 0.7), color = TYRE, life = L })
		local st = { pos = A + UP * 0.5, pitch = 0, roll = 0 }
		S.loop(function(dt, t)
			if st.done or not car.Parent then
				return false
			end
			local cf = S.face(st.pos, d) * CFrame.Angles(st.pitch, 0, 0)
			car.CFrame = cf * CFrame.new(0, 0.35, 0)
			cab.CFrame = cf * CFrame.new(0, 0.85, 0.2)
			wf.CFrame = cf * CFrame.new(0, 0.1, -0.8) * CFrame.Angles(st.roll, 0, 0)
			wb.CFrame = cf * CFrame.new(0, 0.1, 0.8) * CFrame.Angles(st.roll, 0, 0)
			return t < L - 0.1
		end, L)
		S.warn(P, 3.2, 1.7, c)
		-- carica a molla: indietro a scatti
		for i = 1, 3 do
			G.after(0.1 + (i - 1) * 0.22, function()
				if not car.Parent then
					return
				end
				local p0 = st.pos
				S.anim(0.18, function(a)
					st.pos = p0 - d * 0.5 * a
					st.roll = st.roll - 0.3
				end)
				S.show("label", st.pos + UP * 3, { tx = "RRR!", c = stripe, size = 0.6 + i * 0.1 })
			end, "macchinina carica")
		end
		local seen = {}
		S.seq({
			{ 0.85, function()
				if not (u.alive and car.Parent) then
					return
				end
				S.say(car, "ZIIIP!", stripe, 0.6)
				local p0 = st.pos
				local p1 = R0 + UP * 0.5
				local last = p0
				S.anim(0.35, function(a)
					st.pos = p0:Lerp(p1, a * a)
					st.roll = st.roll + 0.8
					if u.alive then
						S.sweep(u, last, st.pos, 1.6, 3 * k, { knock = 20, fx = item.fx, bag = w }, seen)
					end
					last = st.pos
				end, function()
					-- dal trampolino in volo fino al nemico
					local q0 = st.pos + d * 3 + UP * 1.4
					S.anim(0.5, function(a)
						st.pos = q0:Lerp(P + UP * 0.5, a) + UP * (6 * 4 * a * (1 - a))
						st.pitch = -0.5 + a * 0.9
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 5, { tx = "CRASH!", c = body, size = 1.3 })
						S.fx("boom", { c = c, pos = P + UP, r = 3 })
						S.hit(u, P, 3.2, 8 * k, { knock = 25, up = 10, fx = item.fx, bag = w })
						st.done = true
						S.fly(car, car.Position, S.ground(P + d * 5) + UP * 0.4, 0.5, 3, nil, 2)
						S.fade(car, 0.6)
						S.fade(cab, 0.6)
						S.fade(wf, 0.4)
						S.fade(wb, 0.4)
						S.fade(track, 0.5)
						S.fade(ramp, 0.5)
					end)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.pistaBusy or 0) then
				return
			end
			w.pistaBusy = G.now() + 2.8
			race(ps, item, w)
		end,
	}
end
