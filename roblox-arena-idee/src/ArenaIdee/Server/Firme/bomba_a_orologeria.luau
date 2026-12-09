-- BOMBA A OROLOGERIA (stella E, bomba): una sveglia legata a tre candelotti rossi si pianta davanti a te con
-- un grande "5" sopra. A ogni "TIC" il numero scende, la sveglia sobbalza e il cerchio rosso si allarga.
-- Chi ci passa accanto prima dello zero la calcia ("CALCIO!") e la manda a scoppiare piu' in la' (il cerchio
-- si sposta con lei). Sull'1 suona "DRIIIN!", poi BOOM: ingranaggi e molle schizzano dappertutto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 35)
	local TICK = 0.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local rc = G.fxColor(item.fx, item.colors[1] or RED)
			local R = 11 * sz
			dir = dir or S.dir(u)
			local st = { pos = S.ground(G.pos(u) + dir * 7), kicks = 0, nextKick = 0, jig = 0, flying = false }
			local clock = S.model(item, { height = 2.4 * sz })
			local sticks = {}
			for i = 1, 3 do
				sticks[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.8 * sz, 0.5 * sz, 0.5 * sz), color = RED, life = 4.5 })
			end
			S.remove(clock, 4.5)
			local function draw()
				if not clock.Parent then
					return
				end
				local cf = S.face(st.pos + UP * (1.2 * sz + st.jig), dir) * CFrame.Angles(0, 0, math.sin(st.jig * 30) * 0.15)
				S.place(clock, cf)
				for i = 1, 3 do
					if sticks[i].Parent then
						sticks[i].CFrame = cf * CFrame.new((i - 2) * 0.55 * sz, -0.4 * sz, 0.9 * sz) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end
			end
			draw()
			local t0 = G.now()
			local boomAt = t0 + 0.3 + TICK * 5
			-- i "TIC": il numero scende e il cerchio si allarga
			for n = 5, 1, -1 do
				G.after(0.3 + TICK * (5 - n), function()
					if not (S.alive(rec) and clock.Parent) then
						return
					end
					S.say(clock, tostring(n), n <= 2 and RED or Color3.new(1, 1, 1), TICK)
					S.show("label", st.pos + UP * 2, { tx = (n % 2 == 1) and "TIC" or "TAC", c = rc, size = 0.6 })
					S.warn(st.pos, R * (0.45 + 0.11 * (5 - n)), TICK + 0.05, rc)
					S.anim(0.18, function(a)
						st.jig = math.sin(a * math.pi) * 0.5
						draw()
					end)
					if n == 1 then
						S.say(st.pos + UP * 5, "DRIIIN!", Color3.fromRGB(255, 220, 80), 0.6)
						S.show("ring", st.pos + UP * 2, { c = rc, r = R, n = 2 })
					end
				end, "bomba")
			end
			-- la calciata: chi la tocca la manda piu' in la'
			S.loop(function(dt, t)
				if not (S.alive(rec) and clock.Parent) or G.now() >= boomAt then
					return false
				end
				if st.flying or st.kicks >= 1 or G.now() < st.nextKick or boomAt - G.now() < 0.8 then
					return true
				end
				local list = G.targets(u.team, st.pos + UP * 2, 2.6)
				local e = list[1] and list[1].u
				if not e then
					return true
				end
				st.kicks = st.kicks + 1
				st.nextKick = G.now() + 0.6
				st.flying = true
				local kd = G.flatDir(G.pos(e), st.pos)
				local to = S.ground(st.pos + kd * 9)
				S.show("label", st.pos + UP * 3, { tx = "CALCIO!", c = Color3.new(1, 1, 1) })
				S.warn(to, R, boomAt - G.now(), rc)
				local from = st.pos
				S.anim(0.4, function(a)
					st.pos = from:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
					draw()
				end, function()
					st.pos = to
					st.flying = false
					draw()
				end)
				return true
			end, 4)
			G.after(boomAt - t0, function()
				if not (S.alive(rec) and u.alive) then
					S.remove(clock)
					return
				end
				local p = st.pos
				S.remove(clock)
				for i = 1, 3 do
					S.remove(sticks[i])
				end
				S.show("label", p + UP * 6, { tx = "BOOM!", c = rc, size = 1.6 })
				S.show("props", p + UP * 2, { mode = "cyl", c = Color3.fromRGB(200, 170, 60), c2 = Color3.fromRGB(150, 150, 160), n = 12, size = 0.5 })
				S.shake(p, 2)
				local ee = S.enemy(u, 80) local h0 = ee and G.getHp(ee) print("HPDBG", h0, rec.sceneDmg, item.fx and next(item.fx))
				S.boom(u, p, R, 15 * k, { knock = 75, up = 20, fx = item.fx, bag = rec, c = rc })
				print("HPDBG2", ee and G.getHp(ee), rec.sceneDmg)
			end, "bomba")
		end,
	}
end
