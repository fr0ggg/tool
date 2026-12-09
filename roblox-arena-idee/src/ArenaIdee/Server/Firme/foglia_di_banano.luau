-- FOGLIA DI BANANO (stella T, shield): ti ripari dietro la grande foglia come sempre. In piu' davanti al
-- nemico si stende una seconda FOGLIA DI BANANO lunghissima, inclinata come uno scivolo, e sopra la sua
-- cima arriva una nuvoletta: "PLIC... PLIC...". Le gocce si raccolgono nella nervatura e una goccia rotola
-- giu' per tutta la foglia ingrandendosi come una palla di neve d'acqua (il cerchio e' l'avviso), salta
-- dalla punta e "SPLASH!". Poi la foglia si inclina ancora, "SCOLA!", e versa il resto in una cascatella.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(60, 150, 55)
	local RIB = Color3.fromRGB(170, 210, 110)
	local WATER = Color3.fromRGB(120, 190, 245)
	local CLOUD = Color3.fromRGB(215, 220, 230)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LEAF
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3
		local halves = {}
		for i = 1, 2 do
			halves[i] = S.part({ size = Vector3.new(2.2, 0.15, 14), color = cL, mat = "Grass", life = L })
		end
		local rib = S.part({ size = Vector3.new(0.35, 0.2, 14), color = RIB, life = L })
		local clouds = {}
		for i = 1, 2 do
			clouds[i] = S.part({ shape = "Ball", size = Vector3.new(3.2, 2.2, 3.2), color = CLOUD, transp = 0.1, life = L })
		end
		local drop = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = WATER, transp = 0.3, life = L })
		local fall = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.2, 1.2), color = WATER, transp = 1, life = L })
		-- tip = punta, top = cima; steep = quanto si inclina in piu' alla fine
		local st = { steep = 0, open = 0, a = 0 }
		local tip0 = P - d * 4 + UP * 3
		local function ends()
			local tip = tip0 - UP * (2.5 * st.steep)
			local top = tip - d * 12 + UP * (8 + 2 * st.steep)
			return top, tip
		end
		S.loop(function(dt, tt)
			if not rib.Parent then
				return false
			end
			local top, tip = ends()
			local s = st.open
			local cf = CFrame.lookAt((top + tip) / 2, tip)
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				halves[i].Size = Vector3.new(0.2 + 2 * s, 0.15, 14 * (0.3 + 0.7 * s))
				halves[i].CFrame = cf * CFrame.new(sg * (0.1 + 1 * s), 0.25 * s, 0) * CFrame.Angles(0, 0, sg * 0.3)
			end
			rib.Size = Vector3.new(0.35, 0.2, 14 * (0.3 + 0.7 * s))
			rib.CFrame = cf
			for i = 1, 2 do
				clouds[i].CFrame = CFrame.new(top + UP * (5 + math.sin(tt * 3 + i) * 0.3) + d * ((i - 1.5) * 2.4))
			end
			if st.a > 0 and st.a < 1 then
				local p = top:Lerp(tip, st.a)
				local r = 0.6 + 2.4 * st.a
				drop.Size = Vector3.new(r, r, r)
				drop.CFrame = CFrame.new(p + UP * (r / 2 + 0.2))
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.open = S.ease.back(a)
		end)
		local top0 = tip0 - d * 12 + UP * 8
		S.say(top0 + UP * 8, "PLIC... PLIC...", WATER, 0.8)
		for i = 0, 2 do
			G.after(0.1 + i * 0.15, function()
				local dp = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.7, 0.5), color = WATER, transp = 0.2, life = 0.4 })
				S.fly(dp, top0 + UP * 4, top0 + UP * 0.4, 0.3, 0)
			end, "banano goccia")
		end
		S.warn(P, 4, 1.45, c)
		S.seq({
			{ 0.45, function()
				S.anim(0.75, function(a)
					st.a = math.max(0.001, a * a)
				end, function()
					st.a = 1
					local _, tip = ends()
					S.show("label", tip + UP * 3, { tx = "PLIN!", c = WATER, size = 0.7 })
					S.fly(drop, drop.Position, P + UP * 1.5, 0.25, 3)
				end)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLASH!", c = WATER, size = 1.3 })
				S.fx("pop", { c = WATER, pos = P + UP, r = 4 })
				drop.Transparency = 1
				S.hit(u, P, 4, 9 * k, { knock = 14, up = 10, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.65, c)
				S.say(rib, "SCOLA!", cL, 0.6)
				S.anim(0.3, function(a)
					st.steep = S.ease.out(a)
				end)
			end },
			{ 1.75, function()
				local _, tip = ends()
				fall.Transparency = 0.3
				local G0 = P + UP * 0.3
				fall.Size = Vector3.new(math.max(1, (tip - G0).Magnitude), 1.2, 1.2)
				fall.CFrame = CFrame.lookAt((tip + G0) / 2, G0) * CFrame.Angles(0, math.pi / 2, 0)
				S.fx("geyser", { c = WATER, pos = P, r = 3 })
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.hit(u, P, 4.5, 5 * k, { knock = 22, slow = 2, fx = item.fx, bag = bag })
				S.show("ring", P + UP * 0.5, { c = WATER, r = 5 })
			end },
			{ 2.4, function()
				for i = 1, 2 do
					S.fade(halves[i], 0.3)
					S.fade(clouds[i], 0.3)
				end
				S.fade(rib, 0.3)
				S.fade(fall, 0.3)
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
				go(ps, item)
			end, "foglia_di_banano")
		end,
	}
end
