-- SCARPE ARIEGGIATRICI (stella Q, move): scatti coi chiodi sotto la suola come sempre. In piu' i chiodi
-- lasciano una fila di BUCHETTI nel prato fino al nemico, "TIC TIC TIC". Il prato ringrazia: "AAAH,
-- RESPIRO!". I buchetti si gonfiano d'aria (la striscia e' l'avviso) e poi sbuffano uno dopo l'altro come
-- un domino, "FFF FFF FFF", fino all'ultimo, sotto il nemico, che sputa uno sbuffone che lo fa volare: "FFFUUU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(60, 40, 25)
	local GRASS = Color3.fromRGB(90, 190, 80)
	local AIR = Color3.fromRGB(235, 250, 255)
	local N = 7

	local function aerate(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local O = S.ground(G.pos(u))
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GRASS
		local c = G.fxColor(item.fx, AIR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.8
		local holes, tufts, spots = {}, {}, {}
		for i = 1, N do
			spots[i] = O:Lerp(P, i / N)
		end
		S.seq({
			{ 0.25, function()
				for i = 1, N do
					G.after(i * 0.05, function()
						holes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = DARK, mat = "Ground", life = L })
						holes[i].CFrame = CFrame.new(spots[i] + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
						tufts[i] = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.8, 0.5), color = cG, life = L })
						tufts[i].CFrame = S.face(spots[i] + UP * 0.4 + d * 0.6, d)
						if i % 3 == 1 then
							S.show("label", spots[i] + UP * 2.5, { tx = "TIC", c = DARK, size = 0.5 })
						end
					end, "arieggiatrici buco")
				end
			end },
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.say(spots[math.floor(N / 2)] + UP * 4, "AAAH, RESPIRO!", cG, 0.7)
				local lane = S.part({ size = Vector3.new(3, 0.1, (P - O).Magnitude), color = c, neon = true, transp = 0.55, life = 1.1 })
				lane.CFrame = CFrame.lookAt((O + P) / 2 + UP * 0.08, P + UP * 0.08)
				S.warn(P, 4, 1.25, c)
				-- i buchetti si gonfiano: diventano chiari e pulsano
				S.anim(0.6, function(a)
					for i = 1, N do
						local h = holes[i]
						if h and h.Parent then
							local s = 1 + 0.6 * a + 0.2 * math.sin(a * 20 + i)
							h.Size = Vector3.new(0.12, s, s)
							h.Color = DARK:Lerp(AIR, a * 0.6)
						end
					end
				end)
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				local seen = {}
				for i = 1, N - 1 do
					G.after((i - 1) * 0.07, function()
						if not u.alive then
							return
						end
						local q = spots[i]
						S.show("smoke", q + UP, { c = AIR, n = 2, r = 0.8 })
						if tufts[i] and tufts[i].Parent then
							tufts[i].CFrame = tufts[i].CFrame + UP * 0.8
						end
						if i % 2 == 0 then
							S.show("label", q + UP * 3, { tx = "FFF", c = AIR, size = 0.5 })
						end
						local prev = (i > 1) and spots[i - 1] or O
						S.sweep(u, prev + UP, q + UP, 2, 3 * k, { knock = 6, up = 5, fx = item.fx, bag = bag }, seen)
					end, "arieggiatrici sbuffo")
				end
			end },
			{ 2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FFFUUU!", c = c, size = 1.3 })
				S.show("smoke", P + UP, { c = AIR, n = 6, r = 2.5 })
				S.show("ring", P + UP * 0.3, { c = c, r = 5 })
				S.hit(u, P, 4, 9 * k, { up = 20, knock = 6, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				for i = 1, N do
					if holes[i] then
						S.fade(holes[i], 0.3)
						S.fade(tufts[i], 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				aerate(ps, item)
			end, "scarpe_arieggiatrici")
		end,
	}
end
