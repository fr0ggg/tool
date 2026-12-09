-- FIBBIONE (stella Q, throw): il fibbione che vola in curva e fa TONK resta. In piu' ai due lati del nemico
-- spuntano due PASSANTI di cuoio giganti, quelli dove passa la cintura, e in mezzo si accende la striscia
-- d'avviso. Un fibbione d'oro ci rimbalza dentro avanti e indietro, sempre piu' veloce, "TONK! TONK! TONK!",
-- passandogli attraverso ogni volta; poi si infila nel passante, "INFILATO!", e la cintura fa "SCHIOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local LEATHER = Color3.fromRGB(120, 75, 40)
	local DARK = Color3.fromRGB(60, 35, 20)
	local PASS = { 0.45, 0.36, 0.28, 0.22 }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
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
				local cG = item.colors[1] or GOLD
				local cL = item.colors[2] or LEATHER
				local c = G.fxColor(item.fx, cG)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local W = 5.5
				local L = 3.1
				local ends = { P + side * W + UP * 2, P - side * W + UP * 2 }
				local loops = {}
				for i = 1, 2 do
					local cf = CFrame.lookAt(ends[i], ends[i] + side)
					loops[i] = {
						S.part({ size = Vector3.new(2.6, 4, 0.6), color = cL, mat = "Fabric", life = L, cf = cf }),
						S.part({ size = Vector3.new(1.6, 2.8, 0.7), color = DARK, mat = "Fabric", life = L, cf = cf }),
					}
				end
				local strip = S.part({ size = Vector3.new(2.6, 0.1, W * 2), color = c, neon = true, transp = 0.6, life = L, cf = CFrame.lookAt(P + UP * 0.1, P + UP * 0.1 + side) })
				local D = 2.6
				local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.5, D, D), color = cG, mat = "Metal", life = L })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.6, D * 0.55, D * 0.55), color = cL, mat = "Fabric", life = L })
				local st = { at = G.pos(u) + UP * 3, roll = 0 }
				S.loop(function(dt)
					if not disc.Parent then
						return false
					end
					st.roll = st.roll + dt * 14
					local cf = CFrame.lookAt(st.at, st.at + side) * CFrame.Angles(st.roll, 0, 0)
					disc.CFrame = cf
					hole.CFrame = cf
					return true
				end, L)
				S.warn(P, 3, 0.7, c)
				S.say(P + UP * 6, "PASSANTI PRONTI!", cL, 0.6)
				-- arriva al primo passante
				S.anim(0.45, function(a)
					st.at = (G.pos(u) + UP * 3):Lerp(ends[1], a) + UP * (5 * 4 * a * (1 - a))
				end)
				local t0 = 0.7
				for i = 1, #PASS do
					local A, B = ends[((i - 1) % 2) + 1], ends[(i % 2) + 1]
					local seen = {}
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local last = A
						S.anim(PASS[i], function(a)
							st.at = A:Lerp(B, a)
							S.sweep(u, last, st.at, 1.8, 3 * k, { knock = 6, fx = item.fx, bag = rec }, seen)
							last = st.at
						end, function()
							S.show("label", B + UP * 3, { tx = "TONK!", c = cG, size = 0.6 + i * 0.15 })
							S.fx("thud", { pos = S.ground(B), r = 1.5 })
						end)
					end, "fibbione rimbalzo")
					t0 = t0 + PASS[i]
				end
				-- t0 ~ 2.0: infilato nel passante, poi la cintura schiocca lungo la striscia
				G.after(t0 - 0.6, function()
					if S.alive(rec) then
						S.warn(P, 3.5, 0.75, c)
					end
				end, "fibbione avviso")
				G.after(t0, function()
					S.say(ends[1] + UP * 3, "INFILATO!", cG, 0.6)
				end, "fibbione infilato")
				G.after(t0 + 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					strip.Transparency = 0.1
					S.show("label", P + UP * 5, { tx = "SCHIOC!", c = cL, size = 1.3 })
					S.fx("line", { c = c, from = ends[1] - UP * 1.5, to = ends[2] - UP * 1.5, w = 1.5 })
					S.line(u, ends[1] - UP * 1.5, ends[2] - UP * 1.5, 2, 8 * k, { knock = 14, up = 6, stun = 0.6, fx = item.fx, bag = rec })
				end, "fibbione schiocco")
				G.after(t0 + 0.6, function()
					for _, p in ipairs({ disc, hole, strip, loops[1][1], loops[1][2], loops[2][1], loops[2][2] }) do
						S.fade(p, 0.3)
					end
				end, "fibbione fine")
			end, "fibbione passanti")
		end,
	}
end
