-- VERBI IRREGOLARI (stella P, force): il vortice di verbi che risucchia e confonde resta. Al primo colpo e poi
-- ogni quattro sul nemico salta un CUBO-VERBO che coniuga a saltelli regolari, ognuno col suo cerchio:
-- "IO VADO!", "TU VAI!", "LUI VA!", un saltino preciso per volta. Poi "NOI... ANDIAMO?!": il verbo cambia
-- tutto, il cubo diventa una palla a strisce che rimbalza a zig-zag senza nessuna regola e piomba sul nemico
-- da dove non te l'aspetti (il cerchio si accende prima): "IRREGOLARE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function conjugate(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.verbT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or Color3.fromRGB(50, 90, 230)
		local cR = item.colors[2] or Color3.fromRGB(225, 50, 50)
		local c = G.fxColor(item.fx, cR)
		local function aimNow(fallback)
			return S.ground(e.alive and G.pos(e) or fallback)
		end
		local cube = S.part({ size = Vector3.new(2.2, 2.2, 2.2), color = cB, life = 3.2, cf = CFrame.new(G.pos(u) + UP * 3) })
		local ball = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cR, neon = true, life = 3.2, cf = CFrame.new(G.pos(u) - UP * 30) })
		local st = { at = G.pos(u) + UP * 3 }
		-- tre saltelli regolari: cerchio, salto di 0,5 s, colpetto
		local words = { "IO VADO!", "TU VAI!", "LUI VA!" }
		for i = 1, 3 do
			local t0 = 0.1 + (i - 1) * 0.55
			G.after(t0, function()
				if not (u.alive and cube.Parent) then
					return
				end
				local T = aimNow(st.at)
				S.warn(T, 2.4, 0.5, cB)
				S.fly(cube, st.at, T + UP * 1.1, 0.5, 4, nil, 0.25)
				st.at = T + UP * 1.1
				G.after(0.5, function()
					if not (u.alive and cube.Parent) then
						return
					end
					S.say(cube, words[i], cB, 0.45)
					S.fx("thud", { pos = T, r = 2.4 })
					S.hit(u, T, 2.4, 2 * k, { knock = 4, fx = item.fx, bag = bag })
				end, "verbi salto")
			end, "verbi avviso")
		end
		-- ANDIAMO: il cubo diventa la palla e rimbalza senza regole
		G.after(1.75, function()
			if not (u.alive and cube.Parent) then
				return
			end
			local p0 = cube.Position
			S.remove(cube)
			ball.CFrame = CFrame.new(p0)
			S.show("label", p0 + UP * 4, { tx = "NOI... ANDIAMO?!", c = cR, size = 1 })
			S.show("glyphs", ball, { tx = "?!", c = cR, n = 5, mode = "burst" })
			local base = aimNow(p0)
			local zig = {}
			for j = 1, 3 do
				local a = math.random() * math.pi * 2
				zig[j] = S.ground(base + Vector3.new(math.cos(a), 0, math.sin(a)) * (5 + j)) + UP * 1.5
			end
			local from = p0
			for j = 1, 3 do
				local a0, b0 = from, zig[j]
				G.after((j - 1) * 0.22, function()
					if ball.Parent then
						S.fly(ball, a0, b0, 0.22, 3 + j, nil, 1)
					end
				end, "verbi zig")
				from = b0
			end
			G.after(0.3, function()
				if not u.alive then
					return
				end
				local Q = aimNow(base)
				S.warn(Q, 3.4, 0.7, c)
				G.after(0.36, function()
					if ball.Parent then
						S.fly(ball, zig[3], Q + UP * 1.5, 0.34, 7, nil, 2)
					end
				end, "verbi tuffo")
				G.after(0.7, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 6, { tx = "IRREGOLARE!", c = cR, size = 1.3 })
					S.boom(u, Q + UP, 3.4, 8 * k, { knock = 22, up = 8, c = c, fx = item.fx, bag = bag })
					S.show("props", Q + UP, { mode = "ball", c = cB, n = 6, size = 0.6 })
					if ball.Parent then
						S.fade(ball, 0.3)
					end
				end, "verbi botto")
			end, "verbi mira")
		end, "verbi andiamo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.verbT or 0) then
				return
			end
			conjugate(ps, item, w)
		end,
	}
end
