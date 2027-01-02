-- CASA DI MARZAPANE (stella H, potere): ne sgranocchi un pezzo e corri carico di zuccheri, come sempre
-- ("CRUNCH!"). In piu' la casetta spunta accanto a te e dalla porta rotola fuori una fila di briciole
-- colorate che segna la strada fino al nemico (cerchio d'avviso). Poi le briciole scoppiano una dopo
-- l'altra, "POP POP POP", fino a lui, dove esplode una nuvola di glassa bianca: "GLASSATO!", appiccicato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICING = Color3.fromRGB(255, 252, 245)
	local CANDY = { Color3.fromRGB(255, 80, 110), Color3.fromRGB(110, 220, 120), Color3.fromRGB(255, 210, 60), Color3.fromRGB(120, 190, 255) }

	local function sweet(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(255, 120, 150))
		local d0 = S.dir(u, ps.aim)
		local side = Vector3.new(-d0.Z, 0, d0.X)
		local Hp = S.ground(G.pos(u) + side * 6)
		local house = S.model(item, { height = 6 })
		S.remove(house, 3.6)
		S.place(house, S.face(Hp, d0))
		S.grow(house, 0.1, 1, 0.3)
		S.say(house, "CRUNCH!", c, 0.6)
		S.show("props", Hp + UP * 4, { mode = "cube", c = item.colors[1] or Color3.fromRGB(200, 140, 80), n = 6, size = 0.4 })
		local crumbs = {}
		local st = {}
		local N = 7
		S.seq({
			-- la fila di briciole fino al nemico
			{ 0.3, function()
				if not (u.alive and house.Parent) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				st.P = P
				local d = G.flatDir(Hp, P)
				if d.Magnitude < 0.5 then
					d = d0
				end
				S.place(house, S.face(Hp, d))
				local A = Hp + d * 3
				S.warn(P, 4, 1.7, c)
				for i = 1, N do
					G.after(i * 0.06, function()
						if not u.alive then
							return
						end
						local q = A:Lerp(P, (i - 0.5) / N) + UP * 0.4
						local b = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = CANDY[(i % 4) + 1], neon = true, cf = CFrame.new(q), life = 2.5 })
						crumbs[i] = b
						S.fly(b, A + UP, q, 0.25, 2)
					end, "marzapane")
				end
			end },
			-- POP POP POP lungo la fila
			{ 1.2, function()
				if not (u.alive and st.P) then
					return
				end
				local seen = {}
				for i = 1, N do
					G.after((i - 1) * 0.11, function()
						local b = crumbs[i]
						if not (b and b.Parent and u.alive) then
							return
						end
						local q = b.Position
						S.remove(b)
						S.fx("pop", { pos = q, r = 1.5, c = b.Color })
						if i % 2 == 1 then
							S.show("label", q + UP * 3, { tx = "POP!", c = b.Color, size = 0.6 })
						end
						S.hit(u, q, 2.2, 3 * k, { knock = 6, fx = item.fx, skip = seen, bag = bag })
						local list = S.targets(u.team, q, 2.2)
						for j = 1, #list do
							seen[list[j].u] = true
						end
					end, "marzapane")
				end
			end },
			-- la nuvola di glassa
			{ 2.05, function()
				if not (u.alive and st.P) then
					return
				end
				local P = st.P
				local cloud = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), cf = CFrame.new(P + UP * 1.5), color = ICING, mat = "Sand", life = 1.4 })
				S.anim(0.25, function(a)
					if cloud.Parent then
						cloud.Size = Vector3.new(7, 4, 7) * S.ease.back(a)
					end
				end)
				S.fade(cloud, 1.3)
				S.show("label", P + UP * 6, { tx = "GLASSATO!", c = c, size = 1.2 })
				S.show("confetti", P + UP * 3, { c = ICING, c2 = c, n = 18 })
				local n, list = S.hit(u, P, 4, 7 * k, { knock = 12, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.5)
				end
			end },
			{ 2.9, function()
				if house.Parent then
					S.fade(house, 0.6)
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
			sweet(ps, item)
		end,
	}
end
