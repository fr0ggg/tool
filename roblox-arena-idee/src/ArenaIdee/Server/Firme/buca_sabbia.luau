-- BUCA NELLA SABBIA (stella P, trap): le buche dove si affonda fino alle ginocchia restano. In piu' fai il
-- gioco di tutti i bambini al mare: scavi un CANALE dritto fino al nemico, "SCAV! SCAV! SCAV!", e sotto di
-- lui si apre la buca (il cerchio e' l'avviso). Poi "ARRIVA IL MARE!": l'acqua corre giu' per il canale,
-- riempie la buca e lui ci affonda ("GLU GLU!"), gira nel mulinello e alla fine la buca trabocca: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(215, 180, 120)
	local SEA = Color3.fromRGB(60, 160, 230)
	local N = 7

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
			local k = S.mul(item)
			local cS = item.colors[1] or SAND
			local cW = G.fxColor(item.fx, SEA)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local O = S.ground(G.pos(u))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local D = math.max(6, (Vector3.new(P.X, 0, P.Z) - Vector3.new(O.X, 0, O.Z)).Magnitude - 3)
				local L = 4
				-- canale: zolle scavate (scure) e argini; acqua: striscia che avanza; buca: disco
				local trench = S.part({ size = Vector3.new(1.8, 0.1, 0.1), color = Color3.fromRGB(150, 115, 70), mat = "Sand", life = L })
				local water = S.part({ size = Vector3.new(1.6, 0.14, 0.1), color = cW, mat = "Glass", transp = 0.2, life = L })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.1, 0.1), color = Color3.fromRGB(120, 90, 55), mat = "Sand", life = L })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.16, 0.1, 0.1), color = cW, mat = "Glass", transp = 0.25, life = L })
				local mounds = {}
				for i = 1, N do
					mounds[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 0.8, 1.4), color = cS, mat = "Sand", transp = 1, life = L })
				end
				local st = { dig = 0, wet = 0, hole = 0, fill = 0 }
				local A = O + d * 2
				S.loop(function(dt, t)
					if not trench.Parent then
						return false
					end
					local len = math.max(0.1, D * st.dig)
					trench.Size = Vector3.new(1.8, 0.1, len)
					trench.CFrame = S.face(A + d * (len / 2) + UP * 0.05, d)
					local wl = math.max(0.1, D * st.wet)
					water.Size = Vector3.new(1.6, 0.14, wl)
					water.CFrame = S.face(A + d * (wl / 2) + UP * 0.08, d)
					water.Transparency = (st.wet > 0) and 0.2 or 1
					local r = 8 * st.hole
					hole.Size = Vector3.new(0.12, math.max(0.1, r), math.max(0.1, r))
					hole.CFrame = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
					local f = 7.6 * st.fill
					pool.Size = Vector3.new(0.16, math.max(0.1, f), math.max(0.1, f))
					pool.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(t * 4, 0, math.pi / 2)
					pool.Transparency = (st.fill > 0) and 0.25 or 1
					return S.alive(rec)
				end, L)
				-- tre palate: le zolle volano ai lati del canale
				for i = 1, 3 do
					G.after(0.12 * i, function()
						S.show("label", A + d * (D * i / 3) + UP * 3, { tx = "SCAV!", c = cS, size = 0.8 })
					end, "buca scav")
				end
				S.anim(0.45, function(a)
					st.dig = a
				end)
				for i = 1, N do
					local side = Vector3.new(-d.Z, 0, d.X) * ((i % 2 == 0) and 1.6 or -1.6)
					local m = mounds[i]
					m.Transparency = 0
					m.CFrame = CFrame.new(A + d * (D * i / N) + side + UP * 0.2)
				end
				S.anim(0.3, function(a)
					st.hole = S.ease.back(a)
				end)
				S.warn(P, 4, 1.15, cW)
				S.seq({
					{ 0.55, function()
						S.say(A + UP * 4, "ARRIVA IL MARE!", cW, 0.8)
						S.show("ring", A, { c = cW, r = 3 })
						S.anim(0.6, function(a)
							st.wet = a
						end)
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.fill = a
						end)
						S.show("label", P + UP * 6, { tx = "GLU GLU!", c = cW, size = 1.1 })
						S.fx("vortex", { c = cW, pos = P, r = 4, time = 1.2 })
						local n, list = S.hit(u, P, 4, 6 * k, { knock = 0, slow = 1.8, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 1.2)
						end
						S.warn(P, 4.5, 0.85, cW)
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "SPLASH!", c = cW, size = 1.4 })
						S.fx("geyser", { c = cW, pos = P, r = 4 })
						S.hit(u, P, 4.5, 8 * k, { knock = 14, up = 22, fx = item.fx, bag = rec })
						S.anim(0.4, function(a)
							st.fill = 1 + a * 0.4
						end)
					end },
					{ 3.2, function()
						for _, p in ipairs({ trench, water, hole, pool }) do
							S.fade(p, 0.4)
						end
						for i = 1, N do
							S.fade(mounds[i], 0.4)
						end
					end },
				})
			end, "buca_sabbia")
		end,
	}
end
