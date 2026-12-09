-- LINGUA LUNGA (stella K, shoot): la linguona che afferra e tira resta. Al primo colpo e poi ogni quattro
-- fai la TROTTOLA: la lingua rosa arriva fino al nemico (cerchio = avviso) e gli si arrotola attorno
-- in tre giri, "SLURP SLURP SLURP!", come lo spago di una trottola. Poi la ritiri di scatto: "ZIIIP!",
-- lui gira come una trottola, resta tutto frastornato, e tu ti lecchi i baffi: "GNAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 160)
	local RED = Color3.fromRGB(220, 60, 90)

	local function top(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local P = S.ground(G.pos(e))
		local tongue = S.part({ size = Vector3.new(0.7, 0.35, 1), color = cP, life = 2.4 })
		local tip = S.part({ shape = "Ball", size = Vector3.new(1, 0.6, 1), color = cP, life = 2.4 })
		local st = { ext = 0, coil = 0 }
		local function put()
			local from = G.pos(u) + UP * 1.4
			local to = P + UP * 2
			local to2 = from:Lerp(to, st.ext)
			local L = math.max(0.2, (to2 - from).Magnitude)
			tongue.Size = Vector3.new(0.7, 0.35, L)
			tongue.CFrame = CFrame.lookAt((from + to2) / 2, to2 + UP * 0.01)
			tip.CFrame = CFrame.new(to2)
		end
		S.say(u.model, "SLURP... GIRA!", cP, 0.6)
		S.warn(P, 3, 1.35, c)
		S.anim(0.3, function(a)
			st.ext = S.ease.out(a)
			put()
		end)
		local rings = {}
		local spin = { a = 0, v = 0 }
		S.loop(function(dt)
			if not tongue.Parent then
				return false
			end
			spin.a = spin.a + spin.v * (dt or 0.03)
			for i = 1, #rings do
				local r = rings[i]
				if r.Parent then
					r.CFrame = CFrame.new(P + UP * (0.8 + 0.9 * i)) * CFrame.Angles(0, spin.a + i, math.pi / 2)
				end
			end
			if st.ext > 0 then
				put()
			end
			return true
		end, 2.4)
		for i = 1, 3 do
			G.after(0.3 + 0.17 * i, function()
				rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.55, 3, 3), color = (i % 2 == 0) and c or cP, transp = 0.15, life = 2 })
				S.say(P + UP * (3 + i * 0.6), "SLURP!", cP, 0.3)
			end, "lingua_lunga")
		end
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "AVVOLTO!", c = cP, size = 0.9 })
				S.hit(u, P, 3, 3 * k, { knock = 0, fx = item.fx, bag = w })
			end },
			{ 1.35, function()
				spin.v = 30
				S.anim(0.25, function(a)
					st.ext = 1 - a
					put()
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "ZIIIP!", c = c, size = 1.3 })
				S.show("glyphs", P + UP * 3, { tx = "@", c = cP, n = 8 })
				local _, list = S.hit(u, P, 3.5, 8 * k, { knock = 10, up = 8, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6, 1, u)
				end
			end },
			{ 1.7, function()
				for i = 1, #rings do
					S.fade(rings[i], 0.3)
				end
				S.remove(tongue, 0.05)
				S.remove(tip, 0.05)
				if u.alive then
					S.say(u.model, "GNAM!", cP, 0.5)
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
			top(ps, item, w)
		end,
	}
end
