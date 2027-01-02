-- CARAMELLINA (stella R, shoot): le caramelle dure che rimbalzano dappertutto restano. Al primo colpo e poi
-- ogni cinque, ai due lati del nemico spuntano due PIOLI a strisce e una caramella MOU gigante gli si appiccica
-- addosso (il cerchio e' l'avviso): "GNE'!". I pioli si allontanano e la mou si allunga, si allunga, sempre
-- piu' sottile: "TIIIRA..." (secondo cerchio). Poi "...E MOLLA!": la mou scatta come un elastico, "SBOING!",
-- e lo fionda in alto tra le scintille di zucchero.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TOFFEE = Color3.fromRGB(205, 140, 70)
	local RED = Color3.fromRGB(230, 50, 60)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function taffy(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.mouT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cT = item.colors[3] or TOFFEE
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(S.ground(G.pos(u)), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.9
		local poles, caps, segs = {}, {}, {}
		for i = 1, 2 do
			poles[i] = S.part({ shape = "Cylinder", size = Vector3.new(5, 0.8, 0.8), color = (i == 1) and cR or WHITE, life = L })
			caps[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = (i == 1) and WHITE or cR, life = L })
			segs[i] = S.part({ size = Vector3.new(1, 1, 1), color = cT, transp = 1, life = L })
		end
		local blob = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cT, transp = 1, life = L })
		-- rise = pioli fuori da terra, dist = distanza dei pioli, on = mou attaccata, snap = 0..1 scatto
		local st = { rise = 0, dist = 3, on = false, thick = 1.4, by = 2.5 }
		S.loop(function(dt, t)
			if not blob.Parent then
				return false
			end
			local mid = P + UP * st.by
			for i = 1, 2 do
				local sgn = (i == 1) and 1 or -1
				local base = P + side * sgn * st.dist
				local h = 5 * st.rise
				poles[i].CFrame = CFrame.new(base + UP * (h - 2.5)) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(t * 3, 0, 0)
				caps[i].CFrame = CFrame.new(base + UP * (h + 0.3))
				local a = base + UP * (h - 0.6)
				segs[i].Transparency = st.on and 0 or 1
				local len = math.max(0.3, (mid - a).Magnitude)
				segs[i].Size = Vector3.new(st.thick, st.thick, len)
				segs[i].CFrame = CFrame.lookAt((a + mid) / 2, mid)
			end
			blob.Transparency = st.on and 0 or 1
			blob.CFrame = CFrame.new(mid)
			return u.alive
		end, L)
		S.warn(P, 3.2, 0.6, c)
		S.anim(0.4, function(a)
			st.rise = S.ease.back(a)
		end)
		S.seq({
			{ 0.6, function()
				st.on = true
				S.say(P + UP * 6, "GNE'!", cT, 0.6)
				if not u.alive then
					return
				end
				local _, list = S.hit(u, P, 3.2, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.status(list[j].u, "glue", 1.4, 1, u)
				end
				S.warn(P, 3.4, 1.0, c)
			end },
			{ 0.7, function()
				S.say(P + UP * 7, "TIIIRA...", cR, 0.8)
				S.anim(0.8, function(a)
					st.dist = 3 + 5 * S.ease.inOut(a)
					st.thick = 1.4 - 0.9 * a
					st.by = 2.5 - 0.8 * a
				end)
			end },
			{ 1.6, function()
				S.say(P + UP * 7, "...E MOLLA!", WHITE, 0.5)
				S.anim(0.12, function(a)
					st.dist = 8 - 7 * a
					st.thick = 0.5 + 0.9 * a
					st.by = 1.7 + 4 * a
				end, function()
					st.on = false
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "SBOING!", c = cT, size = 1.3 })
				S.show("sparkle", P + UP * 4, { c = WHITE, c2 = cR, n = 10 })
				S.hit(u, P, 3.4, 8 * k, { knock = 8, up = 40, fx = item.fx, bag = bag })
			end },
			{ 2.2, function()
				S.anim(0.4, function(a)
					st.rise = 1 - a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.mouT or 0) then
				return
			end
			taffy(ps, item, w)
		end,
	}
end
