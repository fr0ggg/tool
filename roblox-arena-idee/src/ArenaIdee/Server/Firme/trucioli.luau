-- TRUCIOLI (stella S, shoot): la manciata di riccioli di legno che volano dappertutto resta. Al primo tiro e
-- poi ogni quattro tre riccioli giganti atterrano in triangolo attorno al nemico e si comprimono come molle:
-- "RICCIOLI A MOLLA!". Uno alla volta scattano, "BOING! BOING! BOING!" (ognuno accende il suo cerchio prima),
-- e se lo passano come una palla da uno all'altro. Poi scattano tutti insieme, "BOINGGG!", e lo sparano in
-- alto. Alla fine si srotolano e restano lunghi e lisci per terra: "TUTTI STIRATI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(230, 195, 140)
	local DARK = Color3.fromRGB(185, 135, 80)
	local RINGS = 4

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.trucioliT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LIGHT
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, cD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.4
		local spots, coils = {}, {}
		for i = 1, 3 do
			local a = math.atan2(d.Z, d.X) + math.pi + (i - 1) * (math.pi * 2 / 3)
			spots[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.2
			coils[i] = {}
			for j = 1, RINGS do
				coils[i][j] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.4, 2.4), color = (j % 2 == 0) and cD or cL, mat = "Wood", life = L })
			end
		end
		-- gap[i] = distanza tra gli anelli (molla carica/scattata), drop = arrivo, flat = srotolati per terra
		local st = { gap = { 0.6, 0.6, 0.6 }, drop = 10, flat = 0 }
		S.loop(function(dt, t)
			if not coils[1][1].Parent then
				return false
			end
			for i = 1, 3 do
				for j = 1, RINGS do
					local y = 0.2 + st.drop + (j - 1) * st.gap[i]
					local wob = math.sin(t * 9 + j) * 0.15 * (1 - st.flat)
					local up = CFrame.new(spots[i] + UP * y * (1 - st.flat) + Vector3.new(wob, 0, 0)) * CFrame.Angles(0, j * 0.6, math.pi / 2)
					if st.flat > 0 then
						local p = spots[i] + (spots[i] - P).Unit * ((j - 1) * 1.4 * st.flat) + UP * 0.2
						up = up:Lerp(CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2), st.flat)
					end
					coils[i][j].CFrame = up
				end
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.drop = 10 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = P, r = 4 })
			S.say(P + UP * 5, "RICCIOLI A MOLLA!", cL, 0.8)
			for i = 1, 3 do
				S.anim(0.35, function(a)
					st.gap[i] = 0.6 - 0.4 * a
				end)
			end
		end)
		local function pop(i, t0, dmg)
			G.after(t0 - 0.6, function()
				S.warn(spots[i], 4.6, 0.6, c)
			end, "trucioli avviso")
			G.after(t0, function()
				S.anim(0.12, function(a)
					st.gap[i] = 0.2 + 1.2 * a
				end, function()
					S.anim(0.3, function(a)
						st.gap[i] = 1.4 - 1.2 * a
					end)
				end)
				S.show("label", spots[i] + UP * 4, { tx = "BOING!", c = cL, size = 0.8 })
				if u.alive then
					S.hit(u, spots[i], 4.6, dmg, { knock = 18, up = 14, fx = item.fx, bag = bag })
				end
			end, "trucioli boing")
		end
		pop(1, 0.9, 3 * k)
		pop(2, 1.4, 3 * k)
		pop(3, 1.9, 3 * k)
		S.seq({
			{ 1.9, function()
				S.warn(P, 5.5, 0.6, c)
			end },
			{ 2.5, function()
				for i = 1, 3 do
					S.anim(0.15, function(a)
						st.gap[i] = 0.2 + 1.8 * a
					end)
				end
				S.show("label", P + UP * 6, { tx = "BOINGGG!", c = c, size = 1.3 })
				S.show("ring", P + UP, { c = cL, r = 6 })
				if u.alive then
					S.hit(u, P, 5.5, 7 * k, { knock = 6, up = 30, fx = item.fx, bag = bag })
				end
			end },
			{ 2.75, function()
				S.anim(0.35, function(a)
					st.flat = S.ease.out(a)
				end)
				S.say(P + UP * 4, "TUTTI STIRATI!", cD, 0.6)
			end },
			{ 3.0, function()
				for i = 1, 3 do
					for j = 1, RINGS do
						S.fade(coils[i][j], 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.trucioliT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
