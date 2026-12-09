-- IRRIGATORE OSCILLANTE (stella N, strike): la pioggia che non finisce resta. In piu' accanto al nemico si
-- posa l'IRRIGATORE A VENTAGLIO del giardino: il tubo con i forellini si inclina avanti e indietro, "TIC..
-- TIC.. TIC..", e l'arco d'acqua spazza tutto il rettangolo acceso, andata e ritorno. Poi si inceppa a
-- meta' strada: trema, "INCEPPATO?!", e "SPLOOSH!" spara una colonna d'acqua dritta che lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(110, 195, 255)
	local TUBE = Color3.fromRGB(240, 210, 60)
	local N = 5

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cT = item.colors[2] or TUBE
			local c = G.fxColor(item.fx, item.colors[1] or WATER)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local Q = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), Q)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = Q - d * 6 -- il tubo sta sul bordo vicino, l'acqua cade da Q-d*3 a Q+d*4
				local st = { x = -3, shake = 0 }
				local tube = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.6, 0.6), color = cT, life = 3.5 })
				local foot = S.part({ size = Vector3.new(6.4, 0.4, 1.2), color = Color3.fromRGB(70, 160, 80), life = 3.5, cf = CFrame.lookAt(B + UP * 0.2, B + UP * 0.2 + d) * CFrame.Angles(0, math.pi / 2, 0) })
				local drops = {}
				for i = 1, N * 2 do
					drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, transp = 0.2, life = 3.5 })
				end
				S.loop(function(dt, t)
					if not tube.Parent then
						return false
					end
					local tilt = (st.x / 7) * 1.1 + math.sin(t * 60) * st.shake
					tube.CFrame = CFrame.lookAt(B + UP * 0.9, B + UP * 0.9 + side) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(tilt, 0, 0)
					for i = 1, N do
						local f = (i - (N + 1) / 2) / ((N - 1) / 2)
						local land = Q + d * st.x + side * f * 3.2
						local mid = (B + land) / 2 + UP * (5 - math.abs(st.x) * 0.2)
						drops[i].CFrame = CFrame.new(mid + side * f * 0.3)
						drops[N + i].CFrame = CFrame.new(land + UP * 0.4)
					end
					return S.alive(rec)
				end, 3.5)
				-- avviso: tutto il rettangolo bagnato
				S.part({ size = Vector3.new(7, 0.1, 8), color = c, neon = true, transp = 0.6, life = 0.8, cf = CFrame.lookAt(Q + d * 0.5 + UP * 0.08, Q + d * 0.5 + UP * 0.08 + side) })
				S.warn(Q + d * 0.5, 4.5, 0.8, c)
				S.say(B + UP * 3, "TIC.. TIC.. TIC..", cT, 0.9)
				-- spazzata: andata (x da -3 a 4) e ritorno, colpisce chi sta sotto la riga d'acqua
				local function sweep(x0, x1, seen)
					S.anim(0.7, function(a)
						st.x = x0 + (x1 - x0) * S.ease.inOut(a)
						local land = Q + d * st.x
						local list = S.targets(u.team, land, 4)
						for i = 1, #list do
							local t = list[i].u
							local off = (G.pos(t) - land):Dot(d)
							if not seen[t] and math.abs(off) < 1.6 then
								seen[t] = true
								S.hitOne(u, t, 4 * k, { knock = 8, slow = 1, fx = item.fx, bag = rec })
								S.show("label", G.pos(t) + UP * 3, { tx = "SPLISH!", c = c })
							end
						end
					end)
				end
				S.seq({
					{ 0.8, function()
						if S.alive(rec) and u.alive then
							sweep(-3, 4, {})
						end
					end },
					{ 1.5, function()
						if S.alive(rec) and u.alive then
							sweep(4, -3, {})
						end
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- si inceppa a meta' e trema
						S.anim(0.25, function(a)
							st.x = -3 + 3.5 * a
						end)
						st.shake = 0.12
						local P = S.ground(e and e.alive and G.pos(e) or (Q + d * 0.5))
						S.warn(P, 3.2, 0.7, c)
						S.say(tube, "INCEPPATO?!", cT, 0.7)
						G.after(0.7, function()
							st.shake = 0
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.fx("geyser", { c = c, pos = P, r = 3 })
							S.show("label", P + UP * 8, { tx = "SPLOOSH!", c = c, size = 1.4 })
							S.hit(u, P, 3.2, 7 * k, { knock = 6, up = 34, fx = item.fx, bag = rec })
							S.show("rainbow", P + UP * 2, { c = c, dur = 1 })
						end, "irrigatore oscillante getto")
					end },
					{ 3.3, function()
						S.fade(tube, 0.3)
						S.fade(foot, 0.3)
						for i = 1, #drops do
							S.fade(drops[i], 0.2)
						end
					end },
				})
			end, "irrigatore oscillante")
		end,
	}
end
