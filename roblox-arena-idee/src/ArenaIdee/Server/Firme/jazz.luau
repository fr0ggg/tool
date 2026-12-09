-- JAZZ (stella K, shoot): le cinque note storte che vanno dove vogliono restano. Al primo colpo e poi ogni
-- quattro parte l'ASSOLO IMPROVVISATO: dal sax a te fino al nemico si accende una scia di puntini d'oro tutta
-- riccioli e giravolte (la strada dell'assolo, e' l'avviso). Una grossa nota d'oro la percorre a tempo di
-- swing, un po' lenta e un po' di corsa, "SCIUBIDU...", "DUBIDA!", pizzicando chi sta sulla strada e
-- spegnendo i puntini; arrivata in fondo fa l'ultima piroetta sopra di lui: "YEAH!", e lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 195, 60)
	local BLACK = Color3.fromRGB(25, 22, 20)
	local ND = 10

	local function solo(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GOLD
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cG)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A2 = A + d * 2
		-- la strada dell'assolo: avanza verso il nemico facendo tre riccioli
		local function path(s)
			local r = 3 * math.sin(math.pi * s)
			local w2 = s * math.pi * 6
			return A2:Lerp(P, s) + side * (math.sin(w2) * r) + d * ((math.cos(w2) - 1) * r * 0.5) + UP * (1.5 + math.sin(s * math.pi * 4) * 0.6)
		end
		local dots = {}
		for i = 1, ND do
			local q = path(i / (ND + 1))
			local dot = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), cf = CFrame.new(q), color = c, neon = true, transp = 1, life = 2.6 })
			dots[i] = { p = dot, s = i / (ND + 1) }
			G.after(i * 0.035, function()
				if dot.Parent then
					dot.Transparency = 0.15
				end
			end, "jazz puntino")
		end
		S.warn(P, 3.8, 2, c)
		local head = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.1, 1.5), color = cG, mat = "Metal", life = 2.6 })
		local stem = S.part({ size = Vector3.new(0.25, 2.6, 0.25), color = cB, life = 2.6 })
		local flag = S.part({ shape = "Wedge", size = Vector3.new(0.25, 1.2, 0.9), color = cB, life = 2.6 })
		local st = { s = 0, spin = 0 }
		S.loop(function(dt, t)
			if not head.Parent then
				return false
			end
			local p = path(st.s)
			local cf = CFrame.new(p) * CFrame.Angles(0, st.spin + t * 3, math.sin(t * 9) * 0.25)
			head.CFrame = cf
			stem.CFrame = cf * CFrame.new(0.62, 1.3, 0)
			flag.CFrame = cf * CFrame.new(0.95, 2.1, 0) * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, ND do
				local o = dots[i]
				if o.p.Parent and not o.off and st.s >= o.s then
					o.off = true
					S.fade(o.p, 0.2)
				end
			end
			return t < 2.5
		end, 2.6)
		S.say(head, "SCIUBIDU...", cG, 0.7)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				local seen = {}
				local prev = path(0)
				S.anim(1.2, function(a)
					-- swing: un passo lungo e uno corto
					st.s = math.min(1, a + 0.05 * math.sin(a * math.pi * 8))
					local p = path(st.s)
					if u.alive then
						S.sweep(u, prev, p, 1.5, 2.5 * k, { knock = 3, fx = item.fx, bag = w }, seen)
					end
					prev = p
				end)
			end },
			{ 1.2, function()
				S.say(head, "DUBIDA!", cG, 0.6)
				S.warn(P, 3.8, 0.6, Color3.fromRGB(255, 90, 60))
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.spin = a * math.pi * 4
				end)
				S.show("label", P + UP * 6, { tx = "YEAH!", c = cG, size = 1.4 })
				S.show("sparkle", P + UP * 2, { c = cG, n = 12 })
				S.fx("pop", { c = c, pos = P + UP * 1.5, r = 3.5 })
				S.hit(u, P, 3.8, 7 * k, { knock = 22, up = 16, fx = item.fx, bag = w })
			end },
			{ 2.15, function()
				S.fade(head, 0.3)
				S.fade(stem, 0.3)
				S.fade(flag, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			solo(ps, item, w)
		end,
	}
end
