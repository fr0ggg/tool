-- POEMA EROICO (stella P, transform): diventi l'eroe del poema come sempre. In piu' sopra di te si srotola
-- una pergamena e una voce solenne declama quattro versi, tutti in rima, e ogni verso succede davvero:
-- "CANTA, O MUSA, L'EROE SENZA PAURA" (ti spunta in testa la corona d'alloro), "CHE AL CATTIVO LANCIO'
-- UNA VERDURA!" (un cavolo gigante gli piomba in testa), "LUI GRIDO': AHIME', CHE SVENTURA!" (sotto di
-- lui si posa una piuma d'oro) e "E VOLO' PIU' IN ALTO DELLE MURA!": la piuma scatta e lo lancia in cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PARCH = Color3.fromRGB(240, 225, 180)
	local LEAF = Color3.fromRGB(70, 160, 70)
	local CABBAGE = Color3.fromRGB(140, 205, 110)
	local VERSES = {
		"CANTA, O MUSA, L'EROE SENZA PAURA",
		"CHE AL CATTIVO LANCIO' UNA VERDURA!",
		"LUI GRIDO': AHIME', CHE SVENTURA!",
		"E VOLO' PIU' IN ALTO DELLE MURA!",
	}

	local function poem(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or Color3.fromRGB(240, 190, 50)
		local cR = item.colors[2] or Color3.fromRGB(130, 30, 50)
		local c = G.fxColor(item.fx, cG)
		local L = 3.6
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local scroll = S.part({ size = Vector3.new(0.2, 2.4, 0.08), color = PARCH, mat = "Fabric", life = L })
		local rolls = {}
		for i = 1, 2 do
			rolls[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.8, 0.45, 0.45), color = cR, life = L })
		end
		local leaves = {}
		for i = 1, 6 do
			leaves[i] = S.part({ size = Vector3.new(0.6, 0.15, 0.3), color = LEAF, transp = 1, life = L })
		end
		local st = { w = 0.2 }
		S.loop(function(dt, t)
			if not scroll.Parent then
				return false
			end
			if u.alive and u.root then
				local h = G.pos(u) + UP * 6.5
				local cf = CFrame.lookAt(h, h + d)
				scroll.Size = Vector3.new(st.w, 2.4, 0.08)
				scroll.CFrame = cf
				for i = 1, 2 do
					local s = (i == 1) and -1 or 1
					rolls[i].CFrame = cf * CFrame.new(s * st.w / 2, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
				for i = 1, 6 do
					local a = i * math.pi / 3 + t * 0.6
					leaves[i].CFrame = CFrame.new(G.pos(u) + UP * 3.4 + Vector3.new(math.cos(a), 0, math.sin(a)) * 0.9) * CFrame.Angles(0, -a, 0.4)
				end
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.w = 0.2 + 5.6 * S.ease.out(a)
		end)
		local function verse(i)
			S.say(scroll, VERSES[i], cG, 0.75)
		end
		local P1, P2 = S.ground(G.pos(e)), S.ground(G.pos(e))
		local cab = {}
		local quill = {}
		S.seq({
			{ 0.05, function()
				verse(1)
				for i = 1, 6 do
					leaves[i].Transparency = 0
				end
				S.show("sparkle", G.pos(u) + UP * 3.4, { c = cG, n = 6 })
			end },
			{ 0.7, function()
				verse(2)
				P1 = S.ground(e.alive and G.pos(e) or P1)
				S.warn(P1, 3, 0.75, c)
				cab[1] = S.part({ shape = "Ball", size = Vector3.new(2.8, 2.6, 2.8), color = CABBAGE, life = 1.4 })
				cab[2] = S.part({ shape = "Ball", size = Vector3.new(1.6, 3, 3.2), color = item.colors[3] or LEAF, life = 1.4 })
				S.anim(0.75, function(a)
					local p = P1 + UP * (16 - 14.6 * a * a)
					cab[1].CFrame = CFrame.new(p) * CFrame.Angles(a * 6, 0, 0)
					cab[2].CFrame = cab[1].CFrame * CFrame.new(0.9, 0, 0)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P1 + UP * 5, { tx = "CAVOLO!", c = CABBAGE, size = 1.2 })
					S.fx("pop", { c = CABBAGE, pos = P1 + UP, r = 3 })
					S.hit(u, P1, 3, 6 * k, { stun = 0.6, knock = 4, fx = item.fx, bag = bag })
					S.fade(cab[1], 0.3)
					S.fade(cab[2], 0.3)
				end)
			end },
			{ 1.6, function()
				verse(3)
				P2 = S.ground(e.alive and G.pos(e) or P1)
				S.show("glyphs", P2 + UP * 4, { tx = "?!", c = cR, mode = "rise", n = 4 })
				S.warn(P2, 3.4, 0.9, c)
				-- la piuma d'oro sdraiata sotto di lui, la punta verso di te
				local base = CFrame.lookAt(P2 + UP * 0.3, P2 + UP * 0.3 + d)
				quill[1] = S.part({ size = Vector3.new(1.6, 0.15, 6), color = cG, neon = true, life = 1.6 })
				quill[2] = S.part({ shape = "Cylinder", size = Vector3.new(7.4, 0.25, 0.25), color = PARCH, life = 1.6 })
				local function pose(th)
					local cf = base * CFrame.new(0, 0, 3) * CFrame.Angles(th, 0, 0) * CFrame.new(0, 0, -3)
					quill[1].CFrame = cf
					quill[2].CFrame = cf * CFrame.new(0, 0.1, 0.6) * CFrame.Angles(0, math.pi / 2, 0)
				end
				pose(0)
				G.after(0.9, function()
					verse(4)
					S.anim(0.18, function(a)
						pose(a * 1.2)
					end, function()
						if u.alive then
							S.show("label", P2 + UP * 8, { tx = "IN ALTO!", c = cG, size = 1.3 })
							S.hit(u, P2, 3.4, 7 * k, { up = 32, knock = 6, fx = item.fx, bag = bag })
						end
						S.fade(quill[1], 0.4)
						S.fade(quill[2], 0.4)
					end)
				end, "poema piuma")
			end },
			{ 3.1, function()
				S.say(scroll, "FINE DEL CANTO", cR, 0.5)
				S.fade(scroll, 0.4)
				S.fade(rolls[1], 0.4)
				S.fade(rolls[2], 0.4)
				for i = 1, 6 do
					S.fade(leaves[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				poem(ps, item)
			end, "poema_eroico")
		end,
	}
end
