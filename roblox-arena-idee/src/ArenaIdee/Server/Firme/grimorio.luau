-- GRIMORIO (stella F, colpo dall'alto): il libro degli incantesimi si apre a mezz'aria davanti a te e si
-- sfoglia da solo. Tre pagine si strappano ("PAGINA UNO... DUE... TRE!") e volano attorno al nemico, dove
-- si piantano in piedi a triangolo. Fra una pagina e l'altra si tendono fili di luce (l'avviso) e il
-- triangolo diventa un SIGILLO: i fili scattano e bruciano chi c'e' sopra, poi il centro esplode in
-- scintille dorate. Le pagine si accartocciano in cenere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 70)
	local PAPER = Color3.fromRGB(245, 235, 205)
	local WORDS = { "PAGINA UNO...", "DUE...", "TRE!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[3] or GOLD)
			local cover = item.colors[1] or Color3.fromRGB(120, 20, 40)
			local R = 7 * math.clamp(item.size or 1, 0.8, 1.4)
			-- il libro fluttua davanti e si apre (la copertina gira sul dorso)
			local face = S.dir(u, nil)
			local bookAt = G.pos(u) + face * 3 + UP * 3
			local base = S.part({ size = Vector3.new(2.4, 0.3, 3), cf = S.face(bookAt, face), color = cover, life = 3 })
			local pages = S.part({ size = Vector3.new(2.2, 0.32, 2.8), cf = S.face(bookAt + UP * 0.1, face), color = PAPER, life = 3 })
			local lid = S.part({ size = Vector3.new(2.4, 0.15, 3), color = cover, life = 3 })
			local hinge = S.face(bookAt + UP * 0.25, face) * CFrame.new(-1.2, 0, 0)
			S.anim(0.4, function(a)
				if lid.Parent then
					lid.CFrame = hinge * CFrame.Angles(0, 0, math.rad(175) * S.ease.back(a)) * CFrame.new(1.2, 0, 0)
				end
			end)
			S.say(base, "FRRRRT...", GOLD, 0.6)
			S.show("glyphs", bookAt, { tx = "*", c = c, n = 8, mode = "rise", dur = 1 })
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local center = S.ground(e and G.pos(e) or spot)
				-- i tre vertici del triangolo
				local vtx, sheets = {}, {}
				for i = 1, 3 do
					local ang = math.rad(90 + i * 120)
					vtx[i] = center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
					local sh = S.part({ size = Vector3.new(1.4, 1.9, 0.08), cf = CFrame.new(bookAt), color = PAPER, life = 3 })
					sheets[i] = sh
					G.after((i - 1) * 0.12, function()
						if sh.Parent then
							S.say(bookAt + UP * 1.5, WORDS[i], GOLD, 0.5)
							S.fly(sh, bookAt, vtx[i] + UP * 1.2, 0.4, 4, nil, 1)
						end
					end)
				end
				S.warn(center, R, 1.4, c)
				-- fili di luce fra le pagine (si accendono piano)
				local threads = {}
				G.after(0.65, function()
					for i = 1, 3 do
						local a, b = vtx[i], vtx[i % 3 + 1]
						local mid = (a + b) / 2 + UP * 0.6
						threads[i] = S.part({ size = Vector3.new(0.25, 0.25, (b - a).Magnitude), cf = CFrame.lookAt(mid, b + UP * 0.6), color = c, neon = true, transp = 0.6, life = 1.6 })
					end
				end)
				G.after(1.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", center + UP * 5, { tx = "SIGILLO!", c = c, size = 1.4 })
					local seen = {}
					for i = 1, 3 do
						if threads[i] and threads[i].Parent then
							threads[i].Transparency = 0
						end
						local a, b = vtx[i], vtx[i % 3 + 1]
						S.fx("bolt", { c = c, from = a + UP, to = b + UP })
						S.sweep(u, a + UP * 1.5, b + UP * 1.5, 1.8, 5 * k, { knock = 15, fx = item.fx, bag = rec }, seen)
					end
					S.fx("nova", { c = c, pos = center + UP, r = R })
					S.show("sparkle", center + UP * 2, { c = c, n = 16, r = R })
					S.hit(u, center, R * 0.75, 8 * k, { knock = 40, up = 15, fx = item.fx, bag = rec })
					-- le pagine bruciano
					for i = 1, 3 do
						local sh = sheets[i]
						if sh.Parent then
							sh.Color = Color3.fromRGB(60, 40, 30)
							S.fx("poof", { pos = sh.Position, r = 1.5, c = Color3.fromRGB(90, 80, 70) })
							S.fade(sh, 0.5)
						end
					end
				end, "grimorio sigillo")
			end, "grimorio pagine")
			G.after(2.2, function()
				if lid.Parent then
					S.anim(0.25, function(a)
						if lid.Parent then
							lid.CFrame = hinge * CFrame.Angles(0, 0, math.rad(175) * (1 - a)) * CFrame.new(1.2, 0, 0)
						end
					end, function()
						S.fade(base, 0.4)
						S.fade(pages, 0.4)
						S.fade(lid, 0.4)
					end)
				end
			end, "grimorio chiude")
		end,
	}
end
