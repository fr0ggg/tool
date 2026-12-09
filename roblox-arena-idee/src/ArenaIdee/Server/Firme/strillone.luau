-- STRILLONE (stella K, shoot): i giornali arrotolati a ventaglio partono come sempre. Al primo lancio e poi
-- ogni quattro, dietro al nemico si apre un GIORNALE gigante e lo strillone grida i titoli: "EDIZIONE
-- STRAORDINARIA!". E i titoli si avverano! "PIOVONO GIORNALI!": tre pacchi di giornali cadono sui loro
-- cerchi, "PLAF!". Poi "TITOLONE: VENTO IN PIAZZA!": le pagine gli girano attorno e lo portano in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(240, 238, 228)
	local INK = Color3.fromRGB(35, 35, 40)
	local FUNNY = { "TROVATO IL CALZINO PERDUTO!", "IL GATTO DEL SINDACO SA NUOTARE!", "RECORD: PIZZA LUNGA DUE PIAZZE!" }

	local function extra(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or PAPER
		local cI = item.colors[2] or INK
		local c = G.fxColor(item.fx, Color3.fromRGB(230, 60, 50))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		-- il giornale gigante: due pagine incernierate al centro, con righe di testo
		local pages, lines = {}, {}
		for i = 1, 2 do
			pages[i] = S.part({ size = Vector3.new(4, 5.5, 0.2), color = cP, life = L })
			lines[i] = {}
			for j = 1, 2 do
				lines[i][j] = S.part({ size = Vector3.new(3.2, 0.35, 0.05), color = cI, life = L })
			end
		end
		local st = { open = 1.5, y = -6, swirl = 0, cf = S.face(P + d * 4, -d) }
		S.loop(function(dt, t)
			if not pages[1].Parent then
				return false
			end
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local cf
				if st.swirl > 0 then
					local a = t * 9 + i * math.pi
					cf = CFrame.lookAt(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3 + UP * (3 + st.swirl * 6), P + UP * (3 + st.swirl * 6))
				else
					cf = st.cf * CFrame.new(0, 4 + st.y, 0) * CFrame.Angles(0, s * st.open, 0) * CFrame.new(-s * 2, 0, 0)
				end
				pages[i].CFrame = cf
				lines[i][1].CFrame = cf * CFrame.new(0, 1.8, -0.12)
				lines[i][2].CFrame = cf * CFrame.new(0, 0.8, -0.12)
			end
			return t < L - 0.05
		end, L)
		S.anim(0.3, function(a)
			st.y = -6 + 6 * S.ease.out(a)
		end)
		S.say(u.model, "EDIZIONE STRAORDINARIA!", c, 0.8)
		S.seq({
			{ 0.3, function()
				S.anim(0.25, function(a)
					st.open = 1.5 * (1 - a)
				end)
				S.show("label", P + d * 4 + UP * 9, { tx = FUNNY[math.random(1, #FUNNY)], c = cI, size = 0.7 })
			end },
			{ 0.7, function()
				S.say(u.model, "ULTIM'ORA: PIOVONO GIORNALI!", c, 0.8)
				local spots = { P, P + side * 2.5, P - side * 2.5 }
				for i = 1, 3 do
					local q = spots[i]
					S.warn(q, 2.5, 0.6 + (i - 1) * 0.15, c)
					local pack = S.part({ size = Vector3.new(2, 0.8, 1.4), cf = CFrame.new(q + UP * 18), color = cP, life = 1.6 })
					G.after(0.3 + (i - 1) * 0.15, function()
						S.fly(pack, q + UP * 18, q + UP * 0.4, 0.3, 0, function()
							S.fade(pack, 0.6)
							if u.alive then
								S.show("label", q + UP * 4, { tx = "PLAF!", c = cI, size = 0.8 })
								S.hit(u, q, 2.5, 2.5 * k, { knock = 4, fx = item.fx, bag = w })
							end
						end)
					end, "strillone pacco")
				end
			end },
			{ 1.5, function()
				P = S.ground(G.pos(e))
				S.say(u.model, "TITOLONE: VENTO IN PIAZZA!", c, 0.8)
				S.warn(P, 4.5, 0.75, c)
				S.show("smoke", P + UP * 2, { c = cP, n = 6 })
			end },
			{ 2.25, function()
				st.swirl = 0.01
				S.anim(0.7, function(a)
					st.swirl = 0.01 + a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "SPIAZZATO!", c = c, size = 1.3 })
				S.fx("vortex", { c = cP, pos = P, r = 4.5, time = 0.8 })
				S.hit(u, P, 4.5, 7 * k, { knock = 10, up = 24, fx = item.fx, bag = w })
			end },
			{ 2.7, function()
				for i = 1, 2 do
					S.fade(pages[i], 0.3)
					S.fade(lines[i][1], 0.3)
					S.fade(lines[i][2], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			extra(ps, item, w)
		end,
	}
end
