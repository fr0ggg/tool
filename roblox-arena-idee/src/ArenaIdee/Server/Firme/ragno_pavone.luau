-- RAGNO PAVONE (stella N, aura): l'aura che lascia tutti a bocca aperta resta. In piu' sotto il nemico si
-- accende una PISTA DA BALLO a quadrotti colorati e il ragnetto pavone salta fuori, alza il ventaglio a
-- strisce e agita due zampe: "A DESTRA!" "A SINISTRA!", e il nemico e' costretto a fare i passi con lui,
-- spinto di qua e di la'. Poi il gran finale: "INCHINO!", il ventaglio lampeggia e chi e' in pista resta
-- stordito e confuso dall'applauso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TURQ = Color3.fromRGB(40, 210, 200)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local BLUE = Color3.fromRGB(50, 80, 230)
	local DARK = Color3.fromRGB(35, 30, 40)

	local function dance(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or TURQ
		local c2 = item.colors[2] or ORANGE
		local c3 = item.colors[3] or BLUE
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		local cols = { c1, c2, c3 }
		local tiles = {}
		for i = 1, 9 do
			local x, z = (i - 1) % 3 - 1, math.floor((i - 1) / 3) - 1
			tiles[i] = S.part({ size = Vector3.new(2.6, 0.12, 2.6), color = cols[(i % 3) + 1], neon = true, transp = 0.35, life = L, cf = S.face(P + side * x * 2.7 + d * z * 2.7 + UP * 0.07, d) })
		end
		-- il ragnetto: corpo, addome, ventaglio a tre dischi, due zampe alzate e quattro a terra
		local home = P + d * 6 -- dietro al nemico, rivolto verso di te
		local abd = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = DARK, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = DARK, life = L })
		local fan = {}
		for i = 1, 3 do
			fan[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = cols[i], neon = i == 2, life = L })
		end
		local legs = {}
		for i = 1, 6 do
			legs[i] = S.part({ size = Vector3.new(0.18, 0.18, 1.6), color = (i <= 2) and c3 or DARK, life = L })
		end
		local st = { x = 0, open = 0, bow = 0, wave = 0 }
		S.loop(function(dt, t)
			if not abd.Parent then
				return false
			end
			local hop = math.abs(math.sin(t * 7)) * 0.4 * st.open
			local cf = S.face(home + side * st.x + UP * (0.9 + hop), -d) * CFrame.Angles(-st.bow, 0, 0)
			head.CFrame = cf * CFrame.new(0, 0, -0.6)
			abd.CFrame = cf * CFrame.new(0, 0.2, 0.6)
			local roll = math.sin(t * 9) * 0.35 * st.open
			for i = 1, 3 do
				local r = (3.6 - i * 0.9) * st.open + 0.1
				fan[i].Size = Vector3.new(0.12 + i * 0.02, r, r)
				fan[i].CFrame = cf * CFrame.new(0, 0.7 + 1.6 * st.open, 1) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(roll, 0, 0) * CFrame.new(-i * 0.03, 0, 0)
			end
			for i = 1, 6 do
				local s = (i % 2 == 0) and 1 or -1
				if i <= 2 then
					local w = math.sin(t * 12 + s) * 0.5 * st.wave
					legs[i].CFrame = cf * CFrame.new(s * 0.7, 0.6, -0.5) * CFrame.Angles(1.1 + w, 0, -s * 0.5) * CFrame.new(0, 0, -0.8)
				else
					local z = (i <= 4) and 0 or 0.6
					legs[i].CFrame = cf * CFrame.new(s * 1, -0.4, z) * CFrame.Angles(0.5, s * 1.2, 0)
				end
			end
			return true
		end, L)
		S.show("smoke", home, { c = c1, n = 4, r = 2 })
		S.say(home + UP * 4, "MUSICA!", c2, 0.7)
		S.warn(P, 4.5, 0.85, c)
		S.anim(0.4, function(a)
			st.open = S.ease.back(a)
			st.wave = a
		end)
		-- due passi di danza: il nemico viene spinto di lato insieme al ragno
		local steps = { { 0.85, 1, "A DESTRA!" }, { 1.35, -1, "A SINISTRA!" } }
		for i = 1, 2 do
			local sp = steps[i]
			G.after(sp[1], function()
				if not u.alive then
					return
				end
				local x0 = st.x
				S.anim(0.2, function(a)
					st.x = x0 + (sp[2] * 1.6 - x0) * a
				end)
				for j = 1, 9 do
					tiles[j].Color = cols[((j + i) % 3) + 1]
				end
				S.show("label", P + UP * 6, { tx = sp[3], c = cols[i + 1], size = 0.9 })
				S.hit(u, P - side * sp[2] * 2.5, 5.5, 2 * k, { knock = 14, fx = item.fx, bag = bag })
			end, "ragno pavone passo")
		end
		G.after(1.35, function()
			if u.alive then
				S.warn(P, 4.5, 0.6, c)
			end
		end, "ragno pavone avviso")
		G.after(1.95, function()
			if not u.alive then
				return
			end
			S.say(home + UP * 5, "INCHINO!", c3, 0.8)
			S.anim(0.3, function(a)
				st.bow = 0.6 * math.sin(a * math.pi)
			end)
			for j = 1, 9 do
				tiles[j].Transparency = 0
			end
			S.flash(P, c2, 8)
			S.show("confetti", P + UP * 3, { c = c1, c2 = c2, n = 14 })
			local _, list = S.hit(u, P, 4.5, 7 * k, { knock = 8, stun = 0.7, fx = item.fx, bag = bag })
			for j = 1, #list do
				S.status(list[j].u, "confuse", 1.4, 1, u)
				S.show("glyphs", list[j].u, { tx = "CLAP", c = c2, n = 3, mode = "spin" })
			end
		end, "ragno pavone inchino")
		G.after(2.5, function()
			for j = 1, 9 do
				S.fade(tiles[j], 0.3)
			end
			S.fade(abd, 0.3)
			S.fade(head, 0.3)
			for j = 1, 3 do
				S.fade(fan[j], 0.3)
			end
			for j = 1, 6 do
				S.fade(legs[j], 0.3)
			end
		end, "ragno pavone fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				dance(ps, item)
			end, "ragno_pavone")
		end,
	}
end
