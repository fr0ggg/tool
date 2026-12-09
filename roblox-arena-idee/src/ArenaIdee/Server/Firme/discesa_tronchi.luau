-- DISCESA DEI TRONCHI (stella M, mount): il tronco sfreccia lasciando la scia scivolosa come sempre. In
-- piu' dietro al nemico si monta da solo lo SCIVOLO della discesa, alto alto, con un tronco in cima che
-- dondola sul bordo: "OH-OH...". Sotto il nemico si allarga la pozza (l'avviso), il tronco si butta giu'
-- per lo scivolo e "SPLAAASH!": un'ondata enorme che spinge via e lascia tutti fradici e lenti, mentre
-- piovono goccioloni. Alla fine il tronco riemerge galleggiando: "ANCORA UN GIRO?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 55)
	local FOAM = Color3.fromRGB(235, 250, 255)

	return {
		onSpawn = function(rec)
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cA = item.colors[2] or Color3.fromRGB(80, 170, 240)
			local c = G.fxColor(item.fx, cA)
			local L = 4.4
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local B = P + d * 3 + UP * 0.6
				local T = P + d * 13 + UP * 11
				local len = (T - B).Magnitude
				local slope = CFrame.lookAt((T + B) / 2, B)
				local all = {}
				all[1] = S.part({ size = Vector3.new(3.2, 0.4, len), color = cW, mat = "Wood", life = L, cf = slope })
				all[2] = S.part({ size = Vector3.new(0.4, 1, len), color = cW, mat = "Wood", life = L, cf = slope * CFrame.new(-1.6, 0.5, 0) })
				all[3] = S.part({ size = Vector3.new(0.4, 1, len), color = cW, mat = "Wood", life = L, cf = slope * CFrame.new(1.6, 0.5, 0) })
				all[4] = S.part({ size = Vector3.new(0.6, 11, 0.6), color = cW, mat = "Wood", life = L, cf = CFrame.new(S.ground(T) + UP * 5.5) })
				all[5] = S.part({ size = Vector3.new(3, 0.25, len * 0.98), color = cA, transp = 0.4, life = L, cf = slope * CFrame.new(0, 0.3, 0) })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = cA, transp = 0.3, life = L })
				all[6] = pool
				S.fx("build", { c = cW, pos = S.ground(T), r = 4 })
				local okL, log = pcall(S.prop, "boat", "canoe", { cW, cA, cW }, 1.8)
				if not okL or not log then
					log = S.part({ shape = "Cylinder", size = Vector3.new(5, 1.6, 1.6), color = cW, mat = "Wood" })
				end
				S.remove(log, L)
				local st = { a = 0, rock = 0 }
				local function put()
					if not log.Parent then
						return
					end
					local p = T + (B - T) * st.a
					S.place(log, slope * CFrame.new(0, 1.2, 0) + (p - slope.Position) * 0 + (p - (T + B) / 2) * 0)
					local cf = CFrame.lookAt(p + UP * 1.2, p + UP * 1.2 + (B - T).Unit) * CFrame.Angles(st.rock, 0, 0)
					S.place(log, cf)
				end
				put()
				S.anim(0.5, function(a)
					pool.Size = Vector3.new(0.2, 11 * S.ease.back(a), 11 * S.ease.back(a))
					pool.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
				end)
				S.say(T + UP * 3, "OH-OH...", cW, 0.9)
				S.anim(0.8, function(a)
					st.rock = math.sin(a * math.pi * 4) * 0.35
					put()
				end)
				S.warn(P, 5.5, 1.2, c)
				G.after(0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(log, "WIIIII!", FOAM, 0.6)
					S.anim(0.4, function(a)
						st.rock = 0
						st.a = a * a
						put()
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SPLAAASH!", c = FOAM, size = 1.4 })
						S.fx("geyser", { c = cA, pos = P, r = 5.5 })
						S.show("ring", P + UP * 0.5, { c = FOAM, r = 7, dur = 0.6 })
						S.show("glyphs", P, { tx = "●", c = cA, c2 = FOAM, n = 14, r = 7, mode = "rain" })
						S.shake(P, 1)
						local _, list = S.hit(u, P, 5.5, 11 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "slow", 2)
						end
						if log.Parent then
							S.fly(log, S.cf(log).Position, P + d * 1 + UP * 0.6, 0.5, 4)
						end
					end)
				end, "tronchi discesa")
				G.after(2.4, function()
					if log.Parent then
						S.say(log, "ANCORA UN GIRO?", cW, 0.9)
					end
				end, "tronchi fine")
				G.after(3.4, function()
					for i = 1, #all do
						if all[i].Parent then
							S.fade(all[i], 0.5)
						end
					end
					if log.Parent then
						S.fade(log, 0.5)
					end
				end, "tronchi via")
			end, "discesa tronchi")
		end,
	}
end
