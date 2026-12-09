-- FELICITA' (stella R, aura): la tua allegria contagiosa cura te e chi ti sta vicino, come sempre. In piu'
-- sei cosi' felice che LANCI IL CAPPELLO IN ARIA: "EVVIVA!". Lassu' il cappello si moltiplica in tre
-- cappelli colorati che girano come trottole sopra il nemico e ricadono uno alla volta, ognuno sul suo
-- cerchio: "TOC!", "TOC!", "TOC!". Per ultimo scende un cappellino da festa GIGANTE col pompon: "CHE
-- FESTA!", gli atterra in testa, lo fa girare come una trottola e lo lancia in aria tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 215, 60)
	local PINK = Color3.fromRGB(255, 120, 170)
	local HATS = { Color3.fromRGB(80, 170, 255), Color3.fromRGB(120, 210, 90), Color3.fromRGB(190, 120, 255) }

	-- un cappello = tesa + cupola, ritorna la funzione che lo mette in un punto
	local function hat(col, sc, L)
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.6 * sc, 2.6 * sc), color = col, life = L })
		local top = S.part({ shape = "Cylinder", size = Vector3.new(1.4 * sc, 1.6 * sc, 1.6 * sc), color = col, life = L })
		return function(p, spin)
			local cf = CFrame.new(p) * CFrame.Angles(0, spin, 0)
			brim.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			top.CFrame = cf * CFrame.new(0, 0.7 * sc, 0) * CFrame.Angles(0, 0, math.pi / 2)
		end, { brim, top }
	end

	local function joy(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SUN
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cS)
		local L = 3.4
		local me = G.pos(u) + UP * 3
		S.say(u.model, "EVVIVA!", cS, 1)
		S.show("confetti", me, { c = cS, c2 = cP, n = 8 })
		local list = {}
		for i = 1, 3 do
			local put, parts = hat(HATS[i], 1, L)
			local ang = i * 2 * math.pi / 3
			list[i] = { put = put, parts = parts, land = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.2, y = 0 }
		end
		-- salgono tutti insieme da te fino al cielo sopra il nemico, poi scendono uno alla volta
		S.anim(0.6, function(a)
			for i = 1, 3 do
				local h = list[i]
				local sky = h.land + UP * 16
				h.put(me:Lerp(sky, S.ease.out(a)) + UP * math.sin(a * math.pi) * 4, a * 12 + i)
			end
		end)
		for i = 1, 3 do
			local h = list[i]
			G.after(0.6 + (i - 1) * 0.42, function()
				local now = S.enemy(u, 55)
				if now then
					h.land = S.ground(G.pos(now)) + (h.land - P) * 0.5
				end
				S.warn(h.land, 2.6, 0.6, HATS[i])
				S.anim(0.6, function(a)
					h.put(h.land + UP * (16 * (1 - a * a) + 0.5), 12 + a * 14)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", h.land + UP * 4, { tx = "TOC!", c = HATS[i], size = 0.9 })
					S.hit(u, h.land, 2.6, 4 * k, { knock = 6, fx = item.fx, bag = bag })
					for j = 1, 2 do
						S.fade(h.parts[j], 0.5)
					end
				end)
			end, "felicita")
		end
		-- il cappellino da festa gigante
		local tiers = {}
		for j = 1, 3 do
			tiers[j] = S.part({ shape = "Cylinder", size = Vector3.new(1.3, 1, 1), color = (j == 2) and cS or cP, life = L })
		end
		local pom = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cS, neon = true, life = L })
		local st = { y = 30, spin = 0, w = 0.3 }
		S.loop(function(dt, t)
			if not pom.Parent then
				return false
			end
			local base = P + UP * (st.y + 3.5)
			for j = 1, 3 do
				local d = (4.6 - j * 1.3) * st.w
				tiers[j].Size = Vector3.new(1.3 * st.w, d, d)
				tiers[j].CFrame = CFrame.new(base + UP * (j - 0.5) * 1.3 * st.w) * CFrame.Angles(0, st.spin, math.pi / 2)
			end
			pom.CFrame = CFrame.new(base + UP * (3.9 * st.w + 0.5))
			return true
		end, L)
		S.seq({
			{ 1.45, function()
				local now = S.enemy(u, 55)
				P = S.ground(now and G.pos(now) or P)
				S.say(P + UP * 9, "CHE FESTA!", cP, 1)
				S.warn(P, 4.2, 0.85, c)
				S.anim(0.4, function(a)
					st.w = 0.3 + 0.7 * a
				end)
				S.anim(0.85, function(a)
					st.y = 30 * (1 - a * a)
				end)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "WHEEE!", c = cS, size = 1.4 })
				S.show("confetti", P + UP * 4, { c = cP, c2 = cS, n = 14 })
				S.hit(u, P, 4.2, 9 * k, { knock = 14, up = 20, fx = item.fx, bag = bag })
				S.anim(0.6, function(a)
					st.spin = a * 20
					st.y = a * 6
				end)
			end },
			{ 2.95, function()
				for j = 1, 3 do
					S.fade(tiers[j], 0.35)
				end
				S.fade(pom, 0.35)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				joy(ps, item)
			end, "felicita")
		end,
	}
end
