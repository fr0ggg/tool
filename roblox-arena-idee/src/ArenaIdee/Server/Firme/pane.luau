-- PANE (stella R, throw): il pane raffermo lanciato che rimbalza resta. In piu' sotto il nemico si allarga
-- una pozza di sugo rosso (e' l'avviso, e appiccica i piedi). Poi arriva una pagnotta gigante a fare la
-- SCARPETTA: striscia per terra di qua, "SCARPETTA!", torna di la' portandosi via il nemico, e all'ultima
-- passata lo raccoglie da sotto e lo lancia in aria. Il piatto resta pulito: "GNAM! SPAZZOLATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUGO = Color3.fromRGB(200, 40, 30)
	local CRUST = Color3.fromRGB(205, 150, 80)
	local HALF = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or CRUST
				local c = G.fxColor(item.fx, SUGO)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				-- la pozza di sugo che si allarga
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = c, life = L, cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
				S.anim(0.5, function(a)
					local r = 1 + 8 * S.ease.out(a)
					pool.Size = Vector3.new(0.15, r, r)
				end)
				S.say(P + UP * 4, "SUGO!", c, 0.6)
				S.warn(P, 4.5, 0.6, c)
				-- la pagnotta gigante
				local loaf = S.prop("food_dish", "bread", { cB, item.colors[2] or Color3.fromRGB(240, 215, 160) }, 3)
				local st = { pos = P + side * HALF + UP * 1.2, roll = 0 }
				S.place(loaf, CFrame.new(P - UP * 30))
				S.loop(function(dt, t)
					if not loaf.Parent then
						return false
					end
					S.place(loaf, CFrame.lookAt(st.pos, st.pos + side) * CFrame.Angles(st.roll, 0, 0))
					return S.alive(rec)
				end, L)
				local function lane(t0)
					G.after(t0, function()
						S.part({ size = Vector3.new(3.2, 0.1, HALF * 2), cf = CFrame.lookAt(P + UP * 0.12, P + UP * 0.12 + side), color = cB, neon = true, transp = 0.55, life = 0.65 })
						S.warn(P, 3.5, 0.6, cB)
					end, "pane corsia")
				end
				local function swipe(t0, from, to, dmg, opts, word)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local seen = {}
						local last = from
						S.show("label", P + UP * 6, { tx = word, c = cB, size = 1.1 })
						S.anim(0.35, function(a)
							local p = from:Lerp(to, a)
							st.pos = p
							st.roll = math.sin(a * math.pi) * 0.3
							S.sweep(u, last, p, 3, dmg, opts, seen)
							last = p
						end)
					end, "pane passata")
				end
				S.seq({
					{ 0.6, function()
						if u.alive then
							S.hit(u, P, 4.5, 2 * k, { slow = 1.5, fx = item.fx, bag = rec })
						end
					end },
				})
				local A = P + side * HALF + UP * 1.2
				local B = P - side * HALF + UP * 1.2
				lane(0.6)
				swipe(1.25, A, B, 5 * k, { knock = 10, fx = item.fx, bag = rec }, "SCARPETTA!")
				lane(1.7)
				swipe(2.3, B, A, 5 * k, { knock = 12, fx = item.fx, bag = rec }, "E RIPASSA!")
				S.seq({
					{ 2.7, function()
						S.warn(P, 4.5, 0.6, c)
						local p0 = st.pos
						S.anim(0.45, function(a)
							st.pos = p0:Lerp(P - UP * 1, a)
						end)
					end },
					{ 3.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P, 4.5, 7 * k, { knock = 6, up = 24, fx = item.fx, bag = rec })
						S.show("props", P + UP, { c = c, n = 6, mode = "ball" })
						S.say(P + UP * 5, "GNAM! SPAZZOLATO!", cB, 0.8)
						local p0 = st.pos
						S.anim(0.4, function(a)
							st.pos = p0 + UP * 9 * S.ease.out(a)
							st.roll = a * 2
						end, function()
							S.fade(loaf, 0.3)
						end)
						S.fade(pool, 0.4)
					end },
				})
			end, "pane")
		end,
	}
end
