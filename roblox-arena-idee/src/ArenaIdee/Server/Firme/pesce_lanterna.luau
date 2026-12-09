-- PESCE LANTERNA (stella H, forza): la lucina che attira i nemici resta. In piu' tutto si fa buio come in
-- fondo al mare e il pesce lanterna allunga la sua esca luminosa fino al naso del nemico, che resta
-- incantato ("LUCINA..."). L'esca scatta di qua, "DI QUA...", e di la', "DI LA'...", e lui dietro. Poi
-- schizza dritta in alto: il nemico salta per acchiapparla, "LA VOGLIO!" (il cerchio e' l'avviso)... e
-- proprio in cima il pesce spegne la luce, "CLIC!": al buio lui ricasca giu' di peso, "TUMP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOW = Color3.fromRGB(255, 240, 110)
	local DARK = Color3.fromRGB(20, 25, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = typeof(spot) == "Vector3" and spot or S.front(u, 15) }, rec.ps)
			local k = S.mul(item)
			local glow = item.colors[3] or GLOW
			local c = G.fxColor(item.fx, glow)
			local fish = S.model(item, { height = 3 })
			S.remove(fish, 3.8)
			local st = { look = dir, lure = nil }
			local lure = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = glow, neon = true, life = 3.6 })
			local line = S.part({ size = Vector3.new(0.12, 0.12, 1), color = glow, neon = true, transp = 0.3, life = 3.6 })
			S.loop(function(dt, t)
				if not (fish.Parent and S.alive(rec) and u.alive) or t > 3.6 then
					return false
				end
				local cf = S.face(G.pos(u) + st.look * 3 + UP * (2.5 + math.sin(t * 2) * 0.3), st.look)
				S.place(fish, cf)
				local top = (cf * CFrame.new(0, 2, -1.2)).Position
				local lp = st.lure or (top + st.look * 1.2 + UP * 0.6)
				if lure.Parent then
					lure.CFrame = CFrame.new(lp)
					line.Size = Vector3.new(0.12, 0.12, math.max(0.2, (lp - top).Magnitude))
					line.CFrame = CFrame.lookAt((top + lp) / 2, lp)
				end
				return true
			end, 3.7)
			-- l'esca va da dove si trova a "to" in "tm" secondi
			local function dart(to, tm)
				local from = lure.Position
				S.anim(tm, function(a)
					st.lure = from:Lerp(to, S.ease.out(a))
				end)
			end
			S.seq({
				-- buio degli abissi; l'esca va davanti al naso del nemico
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 45)
					st.P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + dir * 15)
					st.e = e
					st.look = G.flatDir(G.pos(u), st.P)
					st.side = Vector3.new(-st.look.Z, 0, st.look.X)
					S.show("flash", G.pos(u), { c = DARK, r = 30 })
					S.show("smoke", G.pos(u) + UP, { c = DARK, n = 6 })
					S.say(fish, "BUIO...", glow, 0.6)
					dart(st.P + UP * 4 - st.look * 1.5, 0.5)
				end },
				{ 0.75, function()
					if st.e and st.e.alive then
						S.say(lure, "LUCINA...", glow, 0.5)
						S.status(st.e, "confuse", 1.2, 1, u)
					end
				end },
				{ 1.0, function()
					if not st.P then
						return
					end
					dart(st.P + UP * 4 + st.side * 2.5, 0.2)
					S.show("label", st.P + UP * 6 + st.side * 3, { tx = "DI QUA...", c = glow, size = 0.7 })
					S.warn(st.P, 4, 0.75, c)
				end },
				{ 1.3, function()
					if not st.P then
						return
					end
					dart(st.P + UP * 4 - st.side * 2.5, 0.2)
					S.show("label", st.P + UP * 6 - st.side * 3, { tx = "DI LA'...", c = glow, size = 0.7 })
				end },
				-- l'esca schizza in alto: il nemico salta a prenderla
				{ 1.75, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					dart(st.P + UP * 13, 0.3)
					if st.e and st.e.alive and st.e.model then
						S.say(st.e.model, "LA VOGLIO!", Color3.new(1, 1, 1), 0.6)
					end
					S.hit(u, st.P, 4, 3 * k, { knock = 0, up = 30, fx = item.fx, bag = rec })
				end },
				-- CLIC: la luce si spegne
				{ 2.2, function()
					if not (st.P and S.alive(rec)) then
						return
					end
					lure.Transparency = 0.85
					line.Transparency = 1
					S.show("label", st.P + UP * 14, { tx = "CLIC!", c = glow, size = 1.1 })
					S.show("flash", st.P, { c = DARK, r = 20 })
					S.warn(st.P, 4, 0.55, c)
				end },
				{ 2.75, function()
					if not (st.P and S.alive(rec) and u.alive) then
						return
					end
					S.show("label", st.P + UP * 5, { tx = "TUMP!", c = Color3.fromRGB(170, 220, 255), size = 1.3 })
					S.fx("thud", { pos = st.P, r = 3 })
					S.shake(st.P, 0.6)
					S.hit(u, st.P, 4, 10 * k, { knock = 6, stun = 0.7, fx = item.fx, bag = rec })
				end },
				{ 3.1, function()
					S.fade(lure, 0.3)
					S.fade(line, 0.3)
					if fish.Parent then
						S.fade(fish, 0.4)
					end
				end },
			})
		end,
	}
end
