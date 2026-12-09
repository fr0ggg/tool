-- PIANTA ALIENA (stella L, trap): le radici aliene spuntano e bloccano come sempre. In piu' accanto a te
-- cresce un fiore viola fluorescente che apre i petali di scatto: "SEMINA!". I suoi semi sono tre DISCHI
-- VOLANTI in miniatura che ronzano fuori dal fiore e girano in tondo sopra il nemico (il cerchio e'
-- l'avviso). Uno dopo l'altro lo pizzicano con un raggetto, "PIU! PIU! PIU!", poi si mettono in fila e
-- sparano tutti insieme: "ATTERRAGGIO!", il nemico resta piantato per terra come una carota.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLA = Color3.fromRGB(190, 80, 255)
	local VERDE = Color3.fromRGB(90, 255, 120)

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
			local cV = item.colors[1] or VIOLA
			local cG = item.colors[2] or VERDE
			local c = G.fxColor(item.fx, cG)
			local L = 3.8
			local F = S.ground(G.pos(u) + dir * 4 + Vector3.new(-dir.Z, 0, dir.X) * 3)
			local stalk = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.5, 0.5), color = cG, life = L, cf = CFrame.new(F + UP * 2) * CFrame.Angles(0, 0, math.pi / 2) })
			local bud = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = Color3.fromRGB(255, 240, 120), neon = true, life = L, cf = CFrame.new(F + UP * 4.3) })
			local petals = {}
			for i = 1, 4 do
				petals[i] = S.part({ size = Vector3.new(1.4, 0.2, 2.6), color = cV, life = L })
			end
			local st = { open = 0 }
			local saucers = {}
			for i = 1, 3 do
				local disk = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = Color3.fromRGB(200, 200, 215), mat = "Metal", life = L })
				local dome = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cG, neon = true, transp = 0.2, life = L })
				saucers[i] = { disk = disk, dome = dome, pos = F + UP * 4.3 }
			end
			S.loop(function(dt, t)
				if not bud.Parent then
					return false
				end
				for i = 1, 4 do
					local a = i * math.pi / 2
					petals[i].CFrame = CFrame.new(F + UP * 4.3) * CFrame.Angles(0, a, 0) * CFrame.Angles(math.rad(80 - 70 * st.open), 0, 0) * CFrame.new(0, 0, -1.4)
				end
				for i = 1, 3 do
					local s = saucers[i]
					s.disk.CFrame = CFrame.new(s.pos) * CFrame.Angles(0, t * 8, math.pi / 2)
					s.dome.CFrame = CFrame.new(s.pos + UP * 0.3)
				end
				return S.alive(rec)
			end, L)
			S.anim(0.3, function(a)
				st.open = S.ease.back(a)
			end)
			S.say(bud, "SEMINA!", cV, 0.7)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
				local orbit = { a = 0, r = 3.5, on = false }
				for i = 1, 3 do
					local s = saucers[i]
					local from = s.pos
					local ang = i * math.pi * 2 / 3
					S.anim(0.4, function(a)
						s.pos = from:Lerp(P + UP * 6.5 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 3.5, S.ease.out(a)) + UP * math.sin(a * math.pi) * 3
					end, function()
						orbit.on = true
					end)
				end
				S.loop(function(dt, t)
					if not saucers[1].disk.Parent then
						return false
					end
					if orbit.on then
						orbit.a = orbit.a + dt * 3
						for i = 1, 3 do
							local ang = orbit.a + i * math.pi * 2 / 3
							saucers[i].pos = P + UP * (6.5 + math.sin(t * 5 + i) * 0.3) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * orbit.r
						end
					end
					return S.alive(rec)
				end, 2.6)
				S.say(P + UP * 8, "BZZZ...", c, 0.6)
				S.warn(P, 3.5, 1.2, c)
				for i = 1, 3 do
					G.after(0.65 + (i - 1) * 0.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = saucers[i].pos
						S.fx("line", { c = c, from = from, to = P + UP, w = 0.25 })
						S.show("label", P + UP * (6 + i), { tx = "PIU!", c = c, size = 0.7 })
						S.hit(u, P, 3.5, 2 * k, { knock = 2, fx = item.fx, bag = rec })
					end, "pianta zap")
				end
				-- in fila e tutti insieme
				G.after(1.5, function()
					if not S.alive(rec) then
						return
					end
					orbit.on = false
					S.warn(P, 3.8, 0.6, cV)
					for i = 1, 3 do
						local s = saucers[i]
						local from = s.pos
						S.anim(0.3, function(a)
							s.pos = from:Lerp(P + UP * (5 + i * 1.6), a)
						end)
					end
				end, "pianta fila")
				G.after(2.1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					for i = 1, 3 do
						S.fx("line", { c = cV, from = saucers[i].pos, to = P, w = 0.6 })
					end
					S.show("label", P + UP * 6, { tx = "ATTERRAGGIO!", c = cV, size = 1.3 })
					S.show("ring", P, { c = cG, r = 5, n = 3 })
					S.fx("uproot", { pos = P, r = 3 })
					local _, list = S.hit(u, P, 3.8, 9 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.2)
						S.show("glyphs", list[i].u, { tx = "v", c = cG, n = 3 })
					end
				end, "pianta raggio")
				G.after(2.7, function()
					for i = 1, 3 do
						local s = saucers[i]
						local from = s.pos
						S.anim(0.5, function(a)
							s.pos = from + UP * 30 * a * a + Vector3.new(i - 2, 0, 0) * 8 * a
						end)
					end
					S.say(P + UP * 9, "CIAO TERRESTRE!", c, 0.8)
				end, "pianta via")
			end, "pianta semi")
			G.after(3.3, function()
				S.anim(0.3, function(a)
					st.open = 1 - a
				end)
				S.fade(stalk, 0.4)
				S.fade(bud, 0.4)
			end, "pianta chiude")
		end,
	}
end
