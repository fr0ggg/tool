-- FRONTE FREDDO (stella M, strike): la linea di aria gelida taglia il campo come sempre. In piu' davanti al
-- nemico si disegna per terra il FRONTE FREDDO delle cartine del meteo: una lunga riga blu coi triangolini,
-- e accanto spunta un termometro che crolla, "BRRR... MENO VENTI!". I triangolini si alzano come pinne di
-- ghiaccio e il fronte AVANZA (la riga e il cerchio sono l'avviso): passa sopra il nemico e lo congela,
-- poi le pinne si spezzano tutte insieme in schegge: "CRIC CRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(40, 110, 230)
	local ICE = Color3.fromRGB(190, 230, 255)
	local GLASS = Color3.fromRGB(235, 240, 250)
	local MERC = Color3.fromRGB(230, 50, 60)
	local N = 5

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, item.colors[1] or ICE)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local W = 14
				local line = S.part({ size = Vector3.new(0.6, 0.2, 0.1), color = cB, neon = true, life = L })
				local fins = {}
				for i = 1, N do
					fins[i] = S.part({ shape = "Wedge", size = Vector3.new(0.4, 0.3, 1.6), color = c, mat = "Ice", transp = 0.15, life = L })
				end
				local tube = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.6, 0.6), color = GLASS, transp = 0.3, life = L })
				local bulb = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = MERC, life = L })
				local merc = S.part({ size = Vector3.new(0.3, 3, 0.3), color = MERC, neon = true, life = L })
				local st = { x = -6, draw = 0, h = 0.3, temp = 1, tilt = 0 }
				local T = P - d * 6 + side * (W / 2 + 1.5)
				local Q = P + d * 6
				S.loop(function(dt, t)
					if not line.Parent then
						return false
					end
					local O = P + d * st.x + UP * 0.1
					local w = math.max(0.6, W * st.draw)
					line.Size = Vector3.new(w, 0.2, 0.6)
					line.CFrame = CFrame.lookAt(O, O + d)
					for i = 1, N do
						local off = (i - (N + 1) / 2) * (W / N)
						local vis = math.abs(off) <= w / 2 + 0.1
						local h = vis and st.h or 0.05
						fins[i].Size = Vector3.new(0.4, h, 1.6)
						fins[i].CFrame = CFrame.lookAt(O + side * off, O + side * off + d) * CFrame.new(0, h / 2, -0.8) * CFrame.Angles(-st.tilt, 0, 0)
					end
					tube.CFrame = CFrame.new(T + UP * 3) * CFrame.Angles(0, 0, math.pi / 2)
					bulb.CFrame = CFrame.new(T + UP * 0.8)
					local mh = 0.2 + 3 * st.temp
					merc.Size = Vector3.new(0.3, mh, 0.3)
					merc.CFrame = CFrame.new(T + UP * (1 + mh / 2))
					return S.alive(rec)
				end, L)
				S.anim(0.5, function(a)
					st.draw = a
					st.temp = 1 - a
				end)
				S.say(tube, "BRRR... MENO VENTI!", cB, 0.8)
				S.warn(P, 4, 1.0, c)
				S.seq({
					{ 0.5, function()
						S.anim(0.4, function(a)
							st.h = 0.3 + 2.9 * S.ease.back(a)
						end)
						S.show("sparkle", P - d * 6 + UP, { c = c, n = 8 })
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "AVANTI IL FRONTE!", c = cB, size = 1 })
						local seen = {}
						S.anim(0.6, function(a)
							st.x = -6 + 12 * a
							if u.alive then
								local O = P + d * st.x + UP
								S.sweep(u, O - side * (W / 2), O + side * (W / 2), 1.6, 8 * k, { knock = 14, freeze = 1.0, fx = item.fx, bag = rec }, seen)
							end
						end)
					end },
					{ 1.3, function()
						Q = S.ground((e and e.alive) and G.pos(e) or (P + d * 6))
						S.warn(Q, 5, 0.6, c)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 7, { tx = "CRIC CRAC!", c = c, size = 1.3 })
						S.anim(0.2, function(a)
							st.tilt = 1.4 * a
						end)
						S.show("props", Q + UP, { mode = "wedge", c = c, c2 = cB, n = 12, size = 0.5 })
						S.hit(u, Q, 5, 5 * k, { knock = 16, up = 6, slow = 2, fx = item.fx, bag = rec })
					end },
					{ 2.4, function()
						S.fade(line, 0.5)
						for i = 1, N do
							S.fade(fins[i], 0.4)
						end
						S.fade(tube, 0.5)
						S.fade(bulb, 0.5)
						S.fade(merc, 0.5)
					end },
				})
			end, "fronte_freddo")
		end,
	}
end
