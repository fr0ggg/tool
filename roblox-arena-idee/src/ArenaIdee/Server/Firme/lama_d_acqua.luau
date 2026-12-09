-- LAMA D'ACQUA (stella M, shoot): il getto sottile e velocissimo che trapassa tutto resta. Al primo colpo e
-- poi ogni quattro accanto al nemico si monta da sola una PIRAMIDE DI BICCHIERI pieni d'acqua, "TIN! TIN!".
-- Il getto la attraversa di netto, "SFFT!"... e non succede niente ("MANCATO?"). Poi la parte di sopra
-- scivola lungo il taglio e i bicchieri gli piovono addosso, "CLING! CLANG!" (cerchio d'avviso), e per
-- finire crolla anche il resto della piramide: "CRASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 235, 255)
	local WATER = Color3.fromRGB(60, 170, 240)
	local ROWS = { 4, 3, 2, 1 }

	local function tower(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		w.glassBusy = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local T = S.ground(P + side * 3.2)
		local life = 2.9
		local glasses = {}
		local n = 0
		for r = 1, 4 do
			for j = 1, ROWS[r] do
				n = n + 1
				local x = (j - (ROWS[r] + 1) / 2) * 1.25
				local pos = T + d * x + UP * (0.75 + (r - 1) * 1.55)
				local g = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.1, 1.1), cf = CFrame.new(pos - UP * 20) * CFrame.Angles(0, 0, math.pi / 2), color = (r % 2 == 0) and c or GLASS, mat = "Glass", transp = 0.35, life = life })
				glasses[n] = { p = g, row = r, home = pos }
				G.after(0.03 * n, function()
					if g.Parent then
						g.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, "lama bicchiere")
			end
		end
		S.show("label", T + UP * 7.5, { tx = "TIN! TIN!", c = GLASS, size = 0.8 })
		S.warn(P, 4.5, 1.15, c)
		S.seq({
			{ 0.55, function()
				if not (u.alive and u.root) then
					return
				end
				local y = T.Y + 3.9
				local from = Vector3.new(u.root.Position.X, y, u.root.Position.Z)
				local to = T + UP * 3.9 + G.flatDir(from, T) * 6
				S.part({ size = Vector3.new(0.25, 0.25, (to - from).Magnitude), cf = CFrame.lookAt((from + to) / 2, to), color = c, neon = true, life = 0.25 })
				S.show("label", T + UP * 5, { tx = "SFFT!", c = c, size = 1 })
			end },
			{ 0.85, function()
				S.say(T + UP * 8, "MANCATO?", GLASS, 0.6)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLING! CLANG!", c = GLASS, size = 1.1 })
				for i = 1, n do
					local g = glasses[i]
					if g.row >= 3 and g.p.Parent then
						local to = P + Vector3.new(math.random(-10, 10) / 10, 1, math.random(-10, 10) / 10)
						S.fly(g.p, g.p.Position, to, 0.25, 1.5, nil, 1)
					end
				end
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.show("props", P + UP, { c = GLASS, c2 = c, n = 8, mode = "cyl", size = 0.4 })
				S.fx("pop", { c = c, pos = P + UP, r = 4 })
				S.hit(u, P, 4.5, 8 * k, { knock = 12, up = 6, slow = 1.2, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.7, c)
				for i = 1, n do
					if glasses[i].row >= 3 then
						S.fade(glasses[i].p, 0.2)
					end
				end
			end },
			{ 1.75, function()
				for i = 1, n do
					local g = glasses[i]
					if g.row < 3 and g.p.Parent then
						local to = S.ground(P + side * (math.random(-15, 15) / 10) + d * (math.random(-15, 15) / 10)) + UP * 0.5
						S.fly(g.p, g.p.Position, to, 0.35, 2, nil, 1)
					end
				end
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "CRASH!", c = c, size = 1.3 })
				S.fx("geyser", { c = c, pos = P, r = 4 })
				S.hit(u, P, 4.5, 5 * k, { knock = 20, up = 10, fx = item.fx, bag = bag })
				for i = 1, n do
					S.fade(glasses[i].p, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.glassBusy or 0) then
				return
			end
			tower(ps, item, w)
		end,
	}
end
