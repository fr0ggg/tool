-- TARTARUGA MARINA (stella H, lancio): il guscio parte e rimbalza come sempre. In piu' davanti al nemico
-- spunta un mucchietto di sabbia pieno di uova e dietro di lui si apre una striscia di mare. "CRIC...
-- CRAC!": le uova si schiudono e cinque tartarughine corrono in fila verso il mare passandogli tra i
-- piedi (lo fanno inciampare). Il mare le accoglie con un'onda che torna indietro e lo travolge: "SPLAAASH!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(230, 210, 160)
	local SEA = Color3.fromRGB(60, 150, 220)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = typeof(spot) == "Vector3" and spot or S.front(u, 20) }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, SEA)
			local shell = item.colors[1] or Color3.fromRGB(80, 150, 80)
			local st = {}
			S.seq({
				-- nido e mare: mira bloccata qui
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					local A = S.ground(G.pos(u))
					local P = e and S.ground(G.pos(e)) or S.ground(A + dir * 18)
					local d = G.flatDir(A, P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					local N = P - d * 6
					st.P, st.d, st.N = P, d, N
					st.mound = S.part({ shape = "Ball", size = Vector3.new(4, 1.6, 4), color = SAND, mat = "Sand", life = 3.6, cf = CFrame.new(N) })
					st.eggs = {}
					for i = 1, 5 do
						local a = i * 2 * math.pi / 5
						st.eggs[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 1, 0.8), color = Color3.new(1, 1, 1), life = 1.2,
							cf = CFrame.new(N + Vector3.new(math.cos(a), 0.7, math.sin(a)) * 1.1) })
					end
					st.sea = S.part({ size = Vector3.new(12, 0.2, 6), color = c, neon = true, transp = 0.35, life = 3.6,
						cf = S.face(P + d * 6 + UP * 0.1, d) })
					S.part({ size = Vector3.new(3, 0.08, 9), color = SAND, neon = true, transp = 0.6, life = 1.4,
						cf = S.face((N + P) / 2 + d * 1.5 + UP * 0.05, d) })
					S.warn(P, 4, 1.25, c)
					S.say(N + UP * 2.5, "CRIC... CRAC!", SAND, 0.7)
				end },
				-- le uova si schiudono e le tartarughine corrono
				{ 0.85, function()
					if not (st.P and S.alive(rec)) then
						return
					end
					for i = 1, 5 do
						S.fx("pop", { c = Color3.new(1, 1, 1), pos = st.eggs[i].Position, r = 0.8 })
						S.remove(st.eggs[i])
					end
					local P, d, N = st.P, st.d, st.N
					local side = Vector3.new(-d.Z, 0, d.X)
					local goal = P + d * 6
					local babies = {}
					for i = 1, 5 do
						babies[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 0.5, 1.4), color = shell, life = 2.4 })
					end
					S.anim(1.0, function(a)
						for i = 1, 5 do
							local b = babies[i]
							if b.Parent then
								local aa = math.clamp(a * 1.25 - (i - 1) * 0.06, 0, 1)
								local lane = (i - 3) * 0.8 + math.sin(aa * 25 + i) * 0.3
								local p = N:Lerp(goal, aa) + side * lane + UP * (0.3 + math.abs(math.sin(aa * 30)) * 0.2)
								b.CFrame = S.face(p, d)
							end
						end
					end)
					S.say(N + UP * 2, "AL MARE!", shell, 0.6)
					st.babies = babies
				end },
				-- inciampa
				{ 1.4, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", st.P + UP * 5, { tx = "INCIAMPA!", c = shell, size = 0.8 })
					S.hit(u, st.P, 4, 4 * k, { knock = 6, stun = 0.5, fx = item.fx, bag = rec })
					S.warn(st.P, 5, 0.9, c)
				end },
				-- l'onda torna indietro
				{ 1.9, function()
					if not (st.P and S.alive(rec)) then
						return
					end
					local P, d = st.P, st.d
					local wave = S.part({ shape = "Wedge", size = Vector3.new(12, 4, 4), color = c, transp = 0.25, life = 1.5 })
					S.anim(0.4, function(a)
						if wave.Parent then
							local p = (P + d * 6):Lerp(P - d * 1, a)
							wave.CFrame = S.face(p + UP * 2, -d)
						end
					end, function()
						S.fade(wave, 0.4)
					end)
					for i = 1, #st.babies do
						S.fade(st.babies[i], 0.4)
					end
				end },
				{ 2.3, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					S.fx("geyser", { c = c, pos = st.P, r = 4 })
					S.show("label", st.P + UP * 6, { tx = "SPLAAASH!", c = c, size = 1.2 })
					S.hit(u, st.P, 5, 9 * k, { knock = 40, up = 12, fx = item.fx, bag = rec })
				end },
				{ 2.9, function()
					if st.sea then
						S.fade(st.sea, 0.6)
						S.fade(st.mound, 0.6)
					end
				end },
			})
		end,
	}
end
