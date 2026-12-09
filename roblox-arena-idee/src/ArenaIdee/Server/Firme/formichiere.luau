-- FORMICHIERE (stella H, beam): la lingua lunga e appiccicosa resta. Al primo colpo e poi ogni tre fiuti
-- un TERMITAIO: "SNIFF... TERMITI!", sotto il nemico la terra si crepa (cerchio = avviso) e spunta una
-- torre di terra brulicante che lo sbalza su. Poi la tua lingua ci si infila dentro quattro volte di fila,
-- "SLURP! SLURP!", e ogni leccata lo appiccica; alla fine il termitaio crolla in una nuvola: "GNAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(150, 100, 60)
	local DARK = Color3.fromRGB(100, 65, 40)
	local TONGUE = Color3.fromRGB(240, 120, 150)

	local function termites(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, DIRT)
		local P = S.ground(G.pos(e))
		S.warn(P, 3, 0.8, c)
		S.say(u.model, "SNIFF... TERMITI!", TONGUE, 0.8)
		S.show("props", P, { mode = "cube", c = DARK, n = 5, size = 0.3 })
		-- la torre: tre pezzi uno sull'altro
		local tiers = {}
		local sizes = { 3.2, 2.4, 1.5 }
		for i = 1, 3 do
			tiers[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.6, sizes[i], sizes[i]), color = (i % 2 == 0) and DARK or DIRT, mat = "Ground", life = 3.2,
				cf = CFrame.new(P - UP * 3) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		local function stack(rise, n)
			for i = 1, 3 do
				local t = tiers[i]
				if t.Parent then
					local y = (i <= n) and (0.8 + (i - 1) * 1.5) or -3
					t.CFrame = CFrame.new(P + UP * (y * rise - 3 * (1 - rise))) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end
		end
		local left = 3
		G.after(0.8, function()
			if not u.alive then
				return
			end
			S.anim(0.25, function(a)
				stack(S.ease.back(a), 3)
			end)
			S.show("label", P + UP * 6, { tx = "BRRR!", c = c, size = 0.9 })
			S.show("glyphs", P + UP * 2, { tx = "..", c = Color3.fromRGB(30, 20, 15), n = 8, mode = "swirl", r = 2.5 })
			S.hit(u, P, 3, 4 * k, { knock = 5, up = 18, fx = item.fx, bag = w })
			S.warn(P, 3, 1.4, TONGUE)
		end, "termitaio su")
		-- quattro leccate
		for j = 1, 4 do
			G.after(1.2 + (j - 1) * 0.3, function()
				if not (u.alive and u.root) then
					return
				end
				local from = u.root.Position + UP * 0.6 + G.flatDir(u.root.Position, P) * 1.2
				local to = P + UP * (1 + left * 1.2)
				local len = (to - from).Magnitude
				local tg = S.part({ size = Vector3.new(0.35, 0.35, 0.1), color = TONGUE, life = 0.3 })
				S.anim(0.24, function(a)
					if tg.Parent then
						local s = len * math.sin(a * math.pi)
						tg.Size = Vector3.new(0.35, 0.35, math.max(0.1, s))
						tg.CFrame = CFrame.lookAt(from, to) * CFrame.new(0, 0, -s / 2)
					end
				end)
				S.show("label", P + UP * (4 + j * 0.4), { tx = "SLURP!", c = TONGUE, size = 0.7 })
				S.hit(u, P, 3, 2.5 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = w })
				if j == 2 or j == 4 then
					left = left - 1
					stack(1, left)
				end
			end, "formichiere leccata")
		end
		G.after(2.05, function()
			if u.alive then
				S.warn(P, 3.5, 0.55, c)
			end
		end, "formichiere avviso")
		G.after(2.6, function()
			for i = 1, 3 do
				S.remove(tiers[i])
			end
			if not u.alive then
				return
			end
			S.fx("poof", { pos = P + UP, r = 3.5, c = DIRT })
			S.show("label", P + UP * 5, { tx = "GNAM!", c = TONGUE, size = 1.3 })
			S.hit(u, P, 3.5, 5 * k, { knock = 35, fx = item.fx, bag = w })
		end, "termitaio crolla")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			termites(ps, item, w)
		end,
	}
end
