-- RIASSUNTO (stella P, buff): ti riassumi e diventi piccolo e velocissimo, come sempre. In piu' da dietro il
-- nemico parte un rotolo di carta che si srotola per terra fino a te, pieno di righe scritte: "TROPPO
-- LUNGO!". Allora "RIASSUMO!": il foglio si riavvolge di corsa all'indietro e il rotolo diventa sempre piu'
-- grosso man mano che arrotola, finche' travolge il nemico (la striscia di carta e' l'avviso). Alla fine il
-- rotolone si strizza in un foglietto minuscolo che gli salta in testa: "IN BREVE: CIAO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 248, 235)
	local W = 4

	local function summary(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or Color3.fromRGB(70, 190, 90)
		local cInk = Color3.fromRGB(60, 90, 200)
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local far = P + d * 5
		local near = S.ground(G.pos(u)) + d * 3
		if (far - near).Magnitude < 8 then
			near = far - d * 8
		end
		local len = (far - near).Magnitude
		local L = 3.2
		local strip = S.part({ size = Vector3.new(W, 0.1, 0.1), color = PAPER, mat = "Fabric", life = L, cf = CFrame.new(far) })
		local lines = {}
		for i = 1, 3 do
			lines[i] = S.part({ size = Vector3.new(0.2, 0.12, 0.1), color = cInk, neon = true, life = L, cf = CFrame.new(far) })
		end
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(W + 0.4, 2, 2), color = PAPER, mat = "Fabric", life = L, cf = CFrame.new(far) })
		local st = { a = far, b = far, diam = 2, spin = 0, go = true }
		-- la striscia va da st.a (il rotolo) a st.b (il capo fisso), il rotolo sta in st.a
		S.loop(function(dt)
			if not (st.go and roll.Parent) then
				return false
			end
			local l = math.max(0.1, (st.b - st.a).Magnitude)
			local m = (st.a + st.b) / 2 + UP * 0.1
			strip.Size = Vector3.new(W, 0.1, l)
			strip.CFrame = CFrame.lookAt(m, m + d)
			for i = 1, 3 do
				lines[i].Size = Vector3.new(0.2, 0.12, math.max(0.1, l - 0.6))
				lines[i].CFrame = CFrame.lookAt(m, m + d) * CFrame.new((i - 2) * 1.1, 0.02, 0)
			end
			roll.Size = Vector3.new(W + 0.4, st.diam, st.diam)
			roll.CFrame = CFrame.lookAt(st.a + UP * (st.diam / 2), st.a + UP * (st.diam / 2) + d) * CFrame.Angles(st.spin, 0, 0)
			return true
		end, L)
		-- si srotola da dietro il nemico fino a te
		S.anim(0.6, function(a, dt)
			st.a = far:Lerp(near, a)
			st.diam = 2 - 1.3 * a
			st.spin = st.spin + dt * 14
		end, function()
			S.say(roll, "TROPPO LUNGO!", cInk, 0.6)
		end)
		S.warn(P, 3, 1.4, c)
		local seen = {}
		S.seq({
			{ 0.9, function()
				S.show("label", near + UP * 5, { tx = "RIASSUMO!", c = c, size = 1.1 })
			end },
			-- si riavvolge all'indietro, sempre piu' grosso, e travolge
			{ 1.2, function()
				if not u.alive then
					return
				end
				local last = st.a
				S.anim(0.55, function(a, dt)
					st.a = near:Lerp(far, a)
					st.diam = 0.7 + 4 * a
					st.spin = st.spin - dt * 18
					local r = math.max(1.5, st.diam / 2 + 0.5)
					S.sweep(u, last, st.a, r, 8 * k, { knock = 22, up = 6, fx = item.fx, bag = bag }, seen)
					last = st.a
				end)
			end },
			-- il rotolone si strizza in un foglietto
			{ 1.85, function()
				st.go = false
				S.remove(strip)
				for i = 1, 3 do
					S.remove(lines[i])
				end
				local p0 = roll.Position
				S.anim(0.3, function(a)
					if roll.Parent then
						local s = 4.7 * (1 - a) + 0.6 * a
						roll.Size = Vector3.new(math.max(0.6, (W + 0.4) * (1 - a)), s, s)
					end
				end)
				local Q = S.ground(e.alive and G.pos(e) or P)
				S.warn(Q, 2.6, 0.6, c)
				G.after(0.3, function()
					if roll.Parent then
						S.fly(roll, p0, Q + UP * 4, 0.3, 4, nil, 2)
					end
				end, "riassunto foglietto")
				G.after(0.6, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 6, { tx = "IN BREVE: CIAO!", c = c, size = 1 })
					S.fx("pop", { c = PAPER, pos = Q + UP * 3, r = 2 })
					S.hit(u, Q, 2.6, 3 * k, { knock = 4, stun = 0.4, fx = item.fx, bag = bag })
					S.remove(roll)
				end, "riassunto ciao")
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			summary(ps, item)
		end,
	}
end
