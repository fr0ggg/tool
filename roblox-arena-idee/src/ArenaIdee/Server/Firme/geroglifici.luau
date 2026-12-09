-- GEROGLIFICI (stella S, trap): i simboli magici a terra fanno rallentare e confondere chi li calpesta, come
-- sempre. In piu' accanto al nemico si alza una tavoletta di pietra e quello che c'e' scritto SI AVVERA,
-- un segno alla volta. Prima si illumina il segno dell'ONDA: un'onda di sabbia parte dalla pietra e gli
-- passa sopra (la striscia e' l'avviso). Poi il segno dell'UCCELLO: un uccello piatto come un disegno si
-- stacca, sale in cielo e gli piomba addosso in picchiata (cerchio d'avviso), poi torna al suo posto: "FINE".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(215, 190, 140)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local NAVY = Color3.fromRGB(30, 50, 110)
	local SAND = Color3.fromRGB(230, 200, 130)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or STONE
			local cA = item.colors[2] or GOLD
			local cB = item.colors[3] or NAVY
			local c = G.fxColor(item.fx, cA)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local sd = Vector3.new(-d.Z, 0, d.X)
				local T = P + sd * 7
				local face = G.flatDir(T, P)
				local L = 3.5
				local tab = S.part({ size = Vector3.new(4.6, 5, 0.6), color = cS, mat = "Sandstone", life = L })
				local wave = {}
				for i = 1, 3 do
					wave[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.8, 0.8), color = cB, neon = true, life = L })
				end
				local bird = {
					S.part({ shape = "Wedge", size = Vector3.new(0.3, 1, 2.2), color = cA, neon = true, life = L }),
					S.part({ size = Vector3.new(0.3, 0.5, 1.6), color = cB, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.3, 0.8, 0.8), color = cA, neon = true, life = L }),
				}
				-- rise = la pietra che esce; bpos/bscale/free = l'uccello quando vola; flap = battito d'ala
				local st = { rise = -5, free = false, bpos = T, bs = 1, glow = 0 }
				local function slot(row)
					return T + UP * (st.rise + ((row == 1) and 3.6 or 1.7)) + face * 0.4
				end
				S.loop(function(dt, t)
					if not tab.Parent then
						return false
					end
					tab.CFrame = CFrame.lookAt(T + UP * (st.rise + 2.5), T + UP * (st.rise + 2.5) + face)
					local W = slot(1)
					for i = 1, 3 do
						if wave[i].Parent then
							wave[i].CFrame = CFrame.fromMatrix(W + face:Cross(UP) * (i - 2) * 0.9 + UP * ((i % 2) * 0.3), face, UP)
						end
					end
					local bp = st.free and st.bpos or slot(2)
					local bf = st.free and st.bdir or face:Cross(UP)
					local Fb = CFrame.lookAt(bp, bp + bf)
					local s = st.bs
					local flap = st.free and math.sin(t * 14) * 0.6 or 0
					bird[1].Size = Vector3.new(0.3, 1, 2.2) * s
					bird[1].CFrame = Fb
					bird[2].Size = Vector3.new(0.3, 0.5, 1.6) * s
					bird[2].CFrame = Fb * CFrame.new(0, 0.5 * s, 0.2 * s) * CFrame.Angles(flap, 0, 0)
					bird[3].Size = Vector3.new(0.3, 0.8, 0.8) * s
					bird[3].CFrame = Fb * CFrame.new(0, 0.5 * s, -1.2 * s)
					return true
				end, L)
				S.anim(0.35, function(a)
					st.rise = -5 * (1 - S.ease.out(a))
				end)
				S.say(T + UP * 6.5, "SI AVVERA: ONDA!", cA, 0.7)
				local B = P + d * 5
				local A0 = T - face * 1
				S.seq({
					{ 0.4, function()
						S.show("sparkle", slot(1), { c = cB, n = 6 })
						local len = (B - A0).Magnitude
						S.part({ size = Vector3.new(4, 0.1, len), cf = CFrame.lookAt((A0 + B) / 2 + UP * 0.1, B + UP * 0.1), color = c, neon = true, transp = 0.6, life = 1.2 })
						S.warn(P, 3, 0.8, c)
						for i = 1, 3 do
							S.fade(wave[i], 0.4)
						end
					end },
					{ 0.8, function()
						local crest = S.part({ shape = "Wedge", size = Vector3.new(5, 2.8, 3), color = SAND, mat = "Sand", life = 1 })
						local seen = {}
						local last
						local wd = G.flatDir(A0, B)
						S.anim(0.6, function(a)
							local p = S.ground(A0:Lerp(B, a))
							if crest.Parent then
								crest.CFrame = CFrame.lookAt(p + UP * 1.4, p + UP * 1.4 - wd)
							end
							if last and u.alive and S.alive(rec) then
								S.sweep(u, last, p + UP * 2, 3, 5 * k, { knock = 12, slow = 1.5, fx = item.fx, bag = rec }, seen)
							end
							last = p + UP * 2
						end, function()
							S.show("smoke", B + UP, { c = SAND, n = 6 })
							S.fade(crest, 0.3)
						end)
					end },
					{ 1.5, function()
						S.say(T + UP * 6.5, "...E UCCELLO!", cA, 0.7)
						local t = (e and e.alive) and e or S.enemy(u, 55)
						st.Q = S.ground(t and G.pos(t) or P)
						S.warn(st.Q, 3.5, 0.85, c)
						st.free = true
						st.bdir = G.flatDir(T, st.Q)
						local from = slot(2)
						S.anim(0.45, function(a)
							st.bpos = from:Lerp(st.Q - st.bdir * 4 + UP * 10, a)
							st.bs = 1 + 2 * a
						end)
					end },
					{ 1.95, function()
						local from = st.bpos
						S.anim(0.4, function(a)
							st.bpos = from:Lerp(st.Q + UP * 1.5, a * a)
						end)
					end },
					{ 2.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", st.Q + UP * 6, { tx = "PICCHIATA!", c = cA, size = 1.2 })
						S.show("glyphs", st.Q + UP * 2, { tx = "~*", c = cA, mode = "burst", n = 6 })
						local _, list = S.hit(u, st.Q, 3.5, 8 * k, { knock = 14, up = 10, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1, 1, u)
						end
						local from = st.bpos
						S.anim(0.5, function(a)
							st.bpos = from:Lerp(slot(2), a) + UP * (4 * 4 * a * (1 - a))
							st.bs = 3 - 2 * a
						end, function()
							st.free = false
						end)
					end },
					{ 2.9, function()
						S.say(tab, "FINE", cB, 0.6)
						S.show("sparkle", T + UP * 3, { c = cA, n = 8 })
					end },
					{ 3.1, function()
						S.fade(tab, 0.35)
						for i = 1, 3 do
							S.fade(bird[i], 0.35)
						end
					end },
				})
			end, "geroglifici")
		end,
	}
end
