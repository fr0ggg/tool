-- SCIARPA (stella L, melee): la frustata di lana che rallenta resta. Al primo colpo e poi ogni quattro, la
-- sciarpa si allunga per terra a righe, da te fino oltre il nemico: "SCIARPONE!". Tu ne scuoti un capo e
-- lungo la lana corre un'ONDA ("FRUSH!") che gli passa sotto e lo fa saltare. Poi uno scossone piu' forte:
-- "OLA'!", l'onda gigante arriva fino a lui (il cerchio e' l'avviso) e lo lancia in aria tra le frange.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 50)
	local WHITE = Color3.fromRGB(245, 240, 230)
	local N = 14

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local A = S.ground(G.pos(u) + d * 2.5)
		local Bend = P + d * 4
		local total = math.max(6, (Bend - A).Magnitude)
		local seg = total / N
		local fracP = math.clamp((P - A).Magnitude / total, 0, 1)
		local L = 3.1
		local parts = {}
		for i = 1, N do
			parts[i] = S.part({ size = Vector3.new(2, 0.35, seg + 0.05), color = (i % 2 == 1) and c1 or c2, mat = "Fabric", transp = 1, life = L })
		end
		local fringe = {}
		for j = 1, 3 do
			fringe[j] = S.part({ size = Vector3.new(0.25, 0.2, 1.2), color = c2, mat = "Fabric", transp = 1, life = L })
		end
		-- show = quanto si e' srotolata; waves = onde in viaggio { pos 0..1, amp }
		local st = { show = 0, waves = {} }
		local function height(x)
			local h = 0
			for i = 1, #st.waves do
				local wv = st.waves[i]
				local z = (x - wv.pos) / 0.07
				h = h + wv.amp * math.exp(-z * z)
			end
			return h
		end
		S.loop(function(dt, t)
			if not parts[1].Parent then
				return false
			end
			local prev = A + UP * (0.25 + height(0))
			for i = 1, N do
				local x = i / N
				local p = A + d * (total * x) + UP * (0.25 + height(x))
				local m = (prev + p) / 2
				parts[i].Transparency = (x <= st.show) and 0 or 1
				parts[i].Size = Vector3.new(2, 0.35, (p - prev).Magnitude + 0.05)
				parts[i].CFrame = CFrame.lookAt(m, p)
				prev = p
			end
			for j = 1, 3 do
				local fp = prev + d * 0.6 + Vector3.new(-d.Z, 0, d.X) * ((j - 2) * 0.6)
				fringe[j].Transparency = (st.show >= 1) and 0 or 1
				fringe[j].CFrame = CFrame.lookAt(fp, fp + d) * CFrame.Angles(math.sin(t * 15 + j) * 0.3, 0, 0)
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.show = a
		end)
		S.say(A + UP * 4, "SCIARPONE!", c, 0.7)
		local function wave(amp, time, at, dmg, opts, txt, minD)
			local wv = { pos = 0, amp = amp }
			st.waves[#st.waves + 1] = wv
			S.anim(time, function(a)
				wv.pos = a * 1.15
				wv.amp = amp * (1 - 0.3 * a)
			end)
			G.after(math.max(minD, time * fracP / 1.15), function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = txt, c = c, size = (amp > 2) and 1.3 or 0.9 })
				opts.fx = item.fx
				opts.bag = w
				S.hit(u, P, at, dmg * k, opts)
			end, "sciarpa onda")
		end
		S.warn(P, 3.5, 0.75, c)
		S.seq({
			{ 0.25, function()
				S.show("label", A + UP * 3, { tx = "FRUSH!", c = c2, size = 0.7 })
				wave(1.8, 0.65, 3.5, 2.5, { knock = 6, up = 12, slow = 0.8 }, "HOP!", 0.3)
			end },
			{ 1.15, function()
				S.say(A + UP * 4, "OLA'!", c, 0.6)
				S.warn(P, 4.2, 0.95, Color3.fromRGB(255, 230, 90))
			end },
			{ 1.3, function()
				wave(4.5, 0.95, 4.2, 6, { knock = 10, up = 26, slow = 1.5 }, "OLAAA'!", 0.4)
				G.after(0.95 * fracP / 1.15 + 0.05, function()
					S.show("confetti", P + UP * 3, { c = c1, c2 = c2, n = 12 })
				end, "sciarpa frange")
			end },
			{ 2.55, function()
				for i = 1, N do
					S.fade(parts[i], 0.4)
				end
				for j = 1, 3 do
					S.fade(fringe[j], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.olaT or -10) < 3.5 then
				return
			end
			w.olaT = G.now()
			play(ps, item, w)
		end,
	}
end
