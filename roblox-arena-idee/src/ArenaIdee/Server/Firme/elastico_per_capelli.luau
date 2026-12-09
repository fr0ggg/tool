-- ELASTICO PER CAPELLI (stella R, shoot): l'elastico tirato dal polso che torna indietro resta. Al primo
-- colpo e poi ogni quattro parte un ELASTICONE morbido e arricciato, gigante, che atterra attorno al nemico
-- come un anello (il cerchio e' l'avviso): "PRESO!". Un filo elastico resta teso tra lui e il tuo polso e
-- si allunga, "STIIIRA...", sempre piu' sottile e tremolante... finche' "SNAP!": schiocca, lo sbalza via
-- lontano e l'elasticone torna di corsa al tuo polso: "...E TORNA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(240, 70, 170)
	local PINK = Color3.fromRGB(255, 170, 220)
	local NP = 8

	local function ring(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.scrunchT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or FUCHSIA
		local c2 = item.colors[2] or PINK
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.8
		local puffs = {}
		for i = 1, NP do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = (i % 2 == 0) and c2 or c1, mat = "Fabric", life = L })
		end
		local cord = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.5, 0.5), color = c1, mat = "Fabric", life = L })
		local st = { pos = u.root.Position, r = 0.8, cord = false, thick = 0.5, wob = 0 }
		S.loop(function(dt, t)
			if not cord.Parent then
				return false
			end
			for i = 1, NP do
				local ang = i * 2 * math.pi / NP + t * 2
				local puff = 1 + 0.15 * math.sin(t * 9 + i)
				local p = st.pos + (side * math.cos(ang) + d * math.sin(ang)) * st.r + UP * math.sin(t * 25 + i) * st.wob
				puffs[i].Size = Vector3.new(1.6, 1.6, 1.6) * puff
				puffs[i].CFrame = CFrame.new(p)
			end
			if st.cord and u.alive and u.root then
				local a = u.root.Position
				local b = st.pos - d * st.r
				local wig = side * math.sin(t * 30) * st.wob
				local mid = (a + b) / 2 + wig
				cord.Transparency = 0
				cord.Size = Vector3.new(math.max(0.5, (b - a).Magnitude), st.thick, st.thick)
				cord.CFrame = CFrame.lookAt(mid, b + wig) * CFrame.Angles(0, math.pi / 2, 0)
			else
				cord.Transparency = 1
			end
			return true
		end, L)
		S.warn(P, 3.4, 0.6, c)
		local from = st.pos
		S.anim(0.5, function(a)
			st.pos = from:Lerp(P + UP * 2, a) + UP * (7 * 4 * a * (1 - a))
			st.r = 0.8 + 2.4 * a
		end, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "PRESO!", c = c1, size = 1 })
			local _, list = S.hit(u, P, 3.4, 3 * k, { knock = 0, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.status(list[i].u, "slow", 1.2)
			end
			st.cord = true
			S.warn(P, 4, 1.1, c)
			S.say(P + UP * 8, "STIIIRA...", c2, 0.9)
			S.anim(1, function(a)
				st.thick = 0.5 - 0.35 * a
				st.r = 3.2 - 1 * a
				st.wob = 0.4 * a
			end, function()
				if not u.alive then
					return
				end
				st.cord = false
				st.wob = 0
				S.show("label", P + UP * 7, { tx = "SNAP!", c = c1, size = 1.3 })
				S.fx("pulse", { c = c, pos = P + UP * 2, r = 4 })
				S.hit(u, P - d * 1.5, 4.2, 9 * k, { knock = 16, up = 16, fx = item.fx, bag = bag })
				local back = st.pos
				S.anim(0.45, function(a)
					local to = (u.root and u.root.Position) or back
					st.pos = back:Lerp(to, a) + UP * (5 * 4 * a * (1 - a))
					st.r = 2.2 * (1 - a) + 0.5
				end, function()
					S.say(u.root, "...E TORNA!", c2, 0.6)
					for i = 1, NP do
						S.fade(puffs[i], 0.2)
					end
				end)
			end)
		end)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.scrunchT or 0) then
				return
			end
			G.after(0.1, function()
				ring(ps, item, w)
			end, "elastico_per_capelli")
		end,
	}
end
