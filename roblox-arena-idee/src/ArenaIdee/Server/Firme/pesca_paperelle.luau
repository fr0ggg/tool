-- PESCA DELLE PAPERELLE (stella M, summon): le sei paperelle escono a beccare caviglie come sempre. In
-- piu' attorno al nemico si allarga il LAGHETTO del luna park, con cinque paperelle di gomma che girano
-- in tondo: "QUA QUA QUA!" (l'acqua e' l'avviso). Dall'alto scende una canna da pesca gigante con
-- l'anellino, pesca una paperella e la gira: sotto c'e' scritto "SUPERPREMIO!". Allora il laghetto fa
-- uno spruzzo enorme che lancia in aria chi ci sta dentro, e le paperelle schizzano via squittendo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 160, 235)
	local ROD = Color3.fromRGB(120, 80, 45)
	local N = 5

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cY = item.colors[1] or Color3.fromRGB(255, 215, 40)
			local cO = item.colors[2] or Color3.fromRGB(255, 140, 30)
			local c = G.fxColor(item.fx, WATER)
			local L = 3.8
			local R = 5.5
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local pond = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = c, transp = 0.25, life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1, 1), color = cO, life = L })
				local ducks = {}
				for i = 1, N do
					local ok, m = pcall(S.prop, "toy", "duck", { cY, cO, cY }, 1.4)
					if not ok or not m then
						m = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.2, 1.3), color = cY })
					end
					S.remove(m, L)
					ducks[i] = { m = m, off = (i - 1) / N * math.pi * 2, free = true }
				end
				local st = { g = 0, spin = 0 }
				S.loop(function(dt)
					if not (S.alive(rec) and pond.Parent) then
						return false
					end
					st.spin = st.spin + dt * 1.6
					local r = R * st.g
					pond.Size = Vector3.new(0.2, r * 2 + 0.1, r * 2 + 0.1)
					pond.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2)
					rim.Size = Vector3.new(0.5, r * 2 + 1, r * 2 + 1)
					rim.CFrame = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, N do
						local dk = ducks[i]
						if dk.free and dk.m.Parent then
							local a = st.spin + dk.off
							local p = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (r * 0.75) + UP * (0.5 + math.sin(a * 3) * 0.15)
							S.place(dk.m, CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a))))
						end
					end
					return true
				end, L)
				S.anim(0.35, function(a)
					st.g = S.ease.back(a)
				end)
				S.warn(P, R, 1.5, c)
				S.say(P + UP * 4, "QUA QUA QUA!", cY, 0.9)
				-- la canna da pesca gigante con l'anellino
				local pivot = P - side * 9 + UP * 12
				local rod = S.part({ shape = "Cylinder", size = Vector3.new(10, 0.4, 0.4), color = ROD, mat = "Wood", life = L })
				local line = S.part({ size = Vector3.new(0.08, 1, 0.08), color = Color3.fromRGB(240, 240, 240), life = L })
				local hook = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.1, 1.1), color = cO, mat = "Metal", life = L })
				local rs = { tip = pivot, drop = 0, prize = nil }
				S.loop(function()
					if not (S.alive(rec) and rod.Parent) then
						return false
					end
					rod.CFrame = CFrame.lookAt((pivot + rs.tip) / 2, rs.tip) * CFrame.Angles(0, math.pi / 2, 0)
					local hp = rs.tip - UP * rs.drop
					line.Size = Vector3.new(0.08, math.max(0.1, rs.drop), 0.08)
					line.CFrame = CFrame.new(rs.tip - UP * rs.drop / 2)
					hook.CFrame = CFrame.new(hp) * CFrame.Angles(0, 0, math.pi / 2)
					if rs.prize and rs.prize.Parent then
						S.place(rs.prize, CFrame.new(hp - UP * 0.9) * CFrame.Angles(math.pi, 0, 0))
					end
					return true
				end, L)
				S.anim(0.5, function(a)
					rs.tip = pivot + (P + UP * 12 - pivot) * S.ease.out(a)
				end, function()
					S.anim(0.4, function(a)
						rs.drop = 11 * a
					end, function()
						local dk = ducks[1]
						dk.free = false
						rs.prize = dk.m
						S.say(hook, "PESCATA!", cO, 0.7)
						S.anim(0.4, function(a)
							rs.drop = 11 - 6 * a
						end)
						G.after(0.25, function()
							S.show("label", P + UP * 10, { tx = "SUPERPREMIO!", c = cY, size = 1.2 })
						end, "paperelle premio")
					end)
				end)
				-- lo spruzzo del laghetto (avviso dall'inizio: 1,5 s)
				G.after(1.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("geyser", { c = c, pos = P, r = R })
					S.show("ring", P + UP * 0.5, { c = Color3.fromRGB(235, 250, 255), r = R + 2, dur = 0.5 })
					S.shake(P, 0.8)
					S.hit(u, P, R, 11 * k, { knock = 10, up = 30, fx = item.fx, bag = rec })
					for i = 2, N do
						local dk = ducks[i]
						if dk.m.Parent then
							dk.free = false
							local from = S.cf(dk.m).Position
							S.fly(dk.m, from, from + (from - P).Unit * 6 + UP * 0.5, 0.6, 5, nil, 1)
						end
					end
					S.say(P + UP * 6, "SQUIIIK!", cY, 0.8)
				end, "paperelle spruzzo")
				G.after(3, function()
					for _, p in ipairs({ pond, rim, rod, line, hook }) do
						if p.Parent then
							S.fade(p, 0.5)
						end
					end
					for i = 1, N do
						if ducks[i].m.Parent then
							S.fade(ducks[i].m, 0.5)
						end
					end
				end, "paperelle via")
			end, "pesca paperelle")
		end,
	}
end
