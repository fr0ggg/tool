-- NERO DI SEPPIA (stella T, buff): la forchettata di pasta nera che ti fa sparire nel buio resta. In piu'
-- attorno al nemico piovono sei gocce d'inchiostro, numerate come nel gioco dei puntini: "1", "2", "3"...
-- Un pennino luccicante le unisce in ordine, "UNISCI I PUNTINI!", e la riga d'inchiostro gli chiude un
-- recinto attorno (il cerchio e' l'avviso). Quando il disegno si chiude si riempie tutto di nero: "SPLOT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(15, 15, 25)
	local SHINE = Color3.fromRGB(150, 160, 230)
	local N, R = 6, 5

	local function flatDisc(pos, r, col, L)
		return S.part({ shape = "Cylinder", size = Vector3.new(0.12, r * 2, r * 2), color = col, life = L, cf = CFrame.new(pos + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
	end

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cI = item.colors[1] or INK
		local c = G.fxColor(item.fx, SHINE)
		local P = S.ground(G.pos(e))
		local L = 3
		local pts = {}
		for i = 1, N do
			local an = (i - 1) * math.pi * 2 / N + 0.3
			pts[i] = S.ground(P + Vector3.new(math.cos(an), 0, math.sin(an)) * R)
		end
		S.say(u.model, "UNISCI I PUNTINI!", c, 0.9)
		-- le gocce cadono una per una, ognuna col suo numero
		for i = 1, N do
			G.after(0.08 * i, function()
				if not u.alive then
					return
				end
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.9, 1.2, 0.9), color = cI, life = 0.5 })
				S.fly(drop, pts[i] + UP * 10, pts[i] + UP * 0.3, 0.25, 0, function()
					S.remove(drop, 0)
					flatDisc(pts[i], 0.7, cI, L - 0.1 * i)
					S.show("label", pts[i] + UP * 2.5, { tx = tostring(i), c = c, size = 0.7 })
				end)
			end, "seppia goccia")
		end
		local pen = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, life = 2.2, cf = CFrame.new(pts[1] + UP * 6) })
		local SEG = 0.17
		G.after(0.75, function()
			if not u.alive then
				return
			end
			S.warn(P, R, 1.3, c)
			local seen = {}
			for i = 1, N do
				local a0, b0 = pts[i], pts[i % N + 1]
				G.after((i - 1) * SEG, function()
					if not (u.alive and pen.Parent) then
						return
					end
					S.anim(SEG, function(a)
						local q = a0:Lerp(b0, a)
						pen.CFrame = CFrame.new(q + UP * 0.6)
					end, function()
						local mid = (a0 + b0) / 2
						local len = (b0 - a0).Magnitude
						S.part({ size = Vector3.new(0.5, 0.1, len), color = cI, life = L - 0.75 - (i - 1) * SEG, cf = CFrame.lookAt(mid + UP * 0.1, b0 + UP * 0.1) })
						S.sweep(u, a0, b0, 1.2, 2 * k, { knock = 3, fx = item.fx, bag = bag }, seen)
					end)
				end, "seppia riga")
			end
		end, "seppia pennino")
		G.after(0.75 + N * SEG + 0.12, function()
			if not u.alive then
				return
			end
			S.remove(pen, 0)
			local fill = flatDisc(P, R - 0.3, cI, 1)
			S.fade(fill, 0.8)
			S.show("label", P + UP * 6, { tx = "SPLOT!", c = c, size = 1.4 })
			S.show("smoke", P + UP, { c = cI, n = 6 })
			if e.alive then
				S.show("tint", e, { c = cI, dur = 0.8 })
			end
			S.hit(u, P, R, 8 * k, { knock = 12, up = 8, slow = 1.5, fx = item.fx, bag = bag })
		end, "seppia splot")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				go(ps, item)
			end, "nero_di_seppia")
		end,
	}
end
