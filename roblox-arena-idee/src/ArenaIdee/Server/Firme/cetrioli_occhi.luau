-- CETRIOLI SUGLI OCCHI (stella N, buff): ti rilassi e nessuno ti vede, come sempre. Ma le due fettine di
-- cetriolo non stanno ferme: decollano come due DISCHI VOLANTI verdi, con i semini che lampeggiano come
-- lucine, e si fermano sopra il nemico: "BIP BIP... FRESCHEZZA IN ARRIVO!". Due raggi verdi freschi lo
-- sollevano piano da terra (il cerchio e' l'avviso), poi i dischi si spengono, "...PLOF!", e lui ricade
-- in una pozza di maschera al cetriolo, "SPLOTCH!", che lo lascia tutto lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEED = Color3.fromRGB(250, 250, 210)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function saucers(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or Color3.fromRGB(60, 150, 60)
		local cL = item.colors[2] or Color3.fromRGB(170, 230, 130)
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local disc = {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			local dd = {
				rind = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.6, 2.6), color = cD, life = L }),
				flesh = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.1, 2.1), color = cL, life = L }),
				beam = S.part({ shape = "Cylinder", size = Vector3.new(7, 1.6, 1.6), color = cL, neon = true, transp = 1, life = L }),
				seeds = {},
				from = G.pos(u) + UP * 1.5 + side * 0.4 * s,
				to = P + UP * 7.5 + side * 1.4 * s,
			}
			for j = 1, 3 do
				dd.seeds[j] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = SEED, neon = true, life = L })
			end
			dd.pos = dd.from
			disc[i] = dd
		end
		local st = { beam = 1 }
		S.loop(function(dt, t)
			if not disc[1].rind.Parent then
				return false
			end
			for i = 1, 2 do
				local dd = disc[i]
				local p = dd.pos + UP * math.sin(t * 5 + i * 2) * 0.25
				local cf = CFrame.new(p) * CFrame.Angles(math.sin(t * 3 + i) * 0.12, t * 6, 0)
				dd.rind.CFrame = cf * VERT
				dd.flesh.CFrame = cf * VERT
				for j = 1, 3 do
					local a = j / 3 * math.pi * 2
					dd.seeds[j].CFrame = cf * CFrame.new(math.cos(a) * 0.55, 0.22, math.sin(a) * 0.55)
					dd.seeds[j].Transparency = (math.floor(t * 8 + j) % 3 == 0) and 0.8 or 0
				end
				local g = S.ground(p)
				local hgt = math.max(0.5, p.Y - g.Y)
				dd.beam.Size = Vector3.new(hgt, 1.6, 1.6)
				dd.beam.CFrame = CFrame.new((p + g) / 2) * VERT
				dd.beam.Transparency = st.beam
			end
			return true
		end, L)
		-- i dischi decollano dagli occhi e volano sopra il nemico
		for i = 1, 2 do
			local dd = disc[i]
			S.anim(0.6, function(a)
				dd.pos = dd.from:Lerp(dd.to, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 4
			end)
		end
		G.after(0.6, function()
			S.say(P + UP * 10, "BIP BIP... FRESCHEZZA IN ARRIVO!", cL, 0.9)
			S.warn(P, 3.2, 0.75, c)
			S.anim(0.7, function(a)
				st.beam = 1 - a * 0.45
			end)
		end, "cetrioli bip")
		-- i raggi freschi lo sollevano
		for n = 1, 2 do
			G.after(1.35 + (n - 1) * 0.4, function()
				if not u.alive then
					return
				end
				st.beam = 0.3
				S.show("sparkle", P + UP * 2, { c = cL, n = 6 })
				S.hit(u, P, 3.2, 3 * k, { knock = 0, up = (n == 1) and 22 or 12, fx = item.fx, bag = bag })
			end, "cetrioli raggio")
		end
		G.after(1.8, function()
			S.warn(P, 4, 0.75, c)
		end, "cetrioli avviso")
		G.after(2.2, function()
			st.beam = 1
			S.say(P + UP * 9, "...PLOF!", cD, 0.6)
			for i = 1, 2 do
				local dd = disc[i]
				local from = dd.pos
				local to = S.ground(P + side * 3 * ((i == 1) and 1 or -1)) + UP * 0.3
				S.anim(0.35, function(a)
					dd.pos = from:Lerp(to, a * a)
				end)
			end
		end, "cetrioli spenti")
		G.after(2.55, function()
			if not u.alive then
				return
			end
			local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 8, 8), color = cL, transp = 0.3, life = 1.6, cf = CFrame.new(P + UP * 0.1) * VERT })
			S.show("label", P + UP * 5, { tx = "SPLOTCH!", c = cL, size = 1.2 })
			S.show("props", P + UP, { mode = "ball", c = cL, c2 = cD, n = 10, size = 0.4 })
			S.hit(u, P, 4, 6 * k, { knock = 10, slow = 2, fx = item.fx, bag = bag })
			S.fade(pool, 1.4)
			for i = 1, 2 do
				local dd = disc[i]
				S.fade(dd.rind, 0.5)
				S.fade(dd.flesh, 0.5)
				S.remove(dd.beam)
				for j = 1, 3 do
					S.remove(dd.seeds[j])
				end
			end
		end, "cetrioli plof")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				saucers(ps, item)
			end, "cetrioli occhi")
		end,
	}
end
