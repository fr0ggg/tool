-- LUNA VULCANICA (stella L, trap): la lunetta sputa le sue tre pozze di zolfo bollente come sempre. In
-- piu' va a mettersi sopra il nemico e cambia FASE: "PRIMO QUARTO!" e mezza luna si accende, e sotto
-- erutta di zolfo solo quella meta' del cerchio; "ULTIMO QUARTO!", tocca all'altra meta'. Poi l'ombra
-- sparisce del tutto, "LUNA PIENA!": erutta tutto il cerchio e il nemico vola via scottato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SULFUR = Color3.fromRGB(250, 220, 60)
	local SHADOW = Color3.fromRGB(45, 35, 50)
	local LAVA = Color3.fromRGB(255, 120, 30)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or SULFUR
			local cL = G.fxColor(item.fx, item.colors[2] or LAVA)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), E)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local rt = Vector3.new(-d.Z, 0, d.X)
				local L = 3.2
				local moon = S.part({ shape = "Ball", size = Vector3.new(4, 4, 4), color = cY, mat = "Slate", life = L })
				local shade = S.part({ shape = "Ball", size = Vector3.new(4.1, 4.1, 4.1), color = SHADOW, transp = 0.1, life = L })
				local spots = {}
				for i = 1, 3 do
					spots[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = cL, neon = true, life = L })
				end
				local st = { off = 0, P = E, hide = 0 }
				S.loop(function(dt, t)
					if not moon.Parent then
						return false
					end
					local c = st.P + UP * (10 + math.sin(t * 3) * 0.4)
					moon.CFrame = CFrame.new(c) * CFrame.Angles(0, t, 0)
					shade.CFrame = CFrame.new(c - d * 0.6 + rt * st.off)
					shade.Transparency = 0.1 + 0.9 * st.hide
					for i = 1, 3 do
						local a = i * 2.1 + t
						spots[i].CFrame = CFrame.new(c + Vector3.new(math.cos(a), 0.6 * math.sin(i), math.sin(a)) * 1.85)
					end
					return true
				end, L)
				local function erupt(T, r, many)
					for j = 1, many do
						local q = T + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * r
						local col = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.2, 1.2), color = cY, neon = true, life = 0.7, cf = CFrame.new(q) * CFrame.Angles(0, 0, math.pi / 2) })
						S.anim(0.35, function(a)
							if col.Parent then
								col.Size = Vector3.new(0.4 + 7 * a, 1.2, 1.2)
								col.CFrame = CFrame.new(q + UP * (3.5 * a)) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end, function()
							S.fade(col, 0.3)
						end)
					end
					S.fx("geyser", { c = cY, pos = T, r = r })
				end
				-- tre fasi: centro dell'area, raggio, ombra, testo
				local phases = {
					{ 0.1, rt * 2, 2.9, -2.2, "PRIMO QUARTO!", 3, nil },
					{ 0.9, -rt * 2, 2.9, 2.2, "ULTIMO QUARTO!", 3, nil },
					{ 1.7, Vector3.new(), 4.5, 0, "LUNA PIENA!", 7, 16 },
				}
				for i = 1, 3 do
					local ph = phases[i]
					G.after(ph[1], function()
						if not (S.alive(rec) and u.alive and moon.Parent) then
							return
						end
						st.P = S.ground(e and e.alive and G.pos(e) or st.P)
						local T = st.P + ph[2]
						local from = st.off
						S.anim(0.3, function(a)
							st.off = from + (ph[4] - from) * a
							if i == 3 then
								st.hide = a
							end
						end)
						S.show("label", st.P + UP * 13, { tx = ph[5], c = cY, size = (i == 3) and 1.3 or 0.9 })
						local wt = (i == 3) and 0.7 or 0.6
						S.warn(T, ph[3], wt, cL)
						G.after(wt, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							erupt(T, ph[3], (i == 3) and 4 or 2)
							S.show("label", T + UP * 5, { tx = (i == 3) and "SPLOOOT!" or "SPLOT!", c = cL, size = 0.9 })
							S.hit(u, T, ph[3], ph[6] * k, { knock = (i == 3) and 14 or 6, up = ph[7], burn = (i == 3) and 2 or 1, fx = item.fx, bag = rec })
						end, "luna fase colpo")
					end, "luna fase")
				end
				G.after(2.7, function()
					S.fade(moon, 0.4)
					S.fade(shade, 0.3)
					for i = 1, 3 do
						S.fade(spots[i], 0.3)
					end
				end, "luna via")
			end, "luna_vulcanica")
		end,
	}
end
