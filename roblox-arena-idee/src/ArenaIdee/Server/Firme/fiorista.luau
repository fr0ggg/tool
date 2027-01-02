-- FIORISTA (stella K, aura): regali un fiore a tutti e i nemici vicini si innamorano, come sempre. In piu'
-- il fiorista prepara un MAZZO per il nemico: cinque fiori di colori diversi volano uno dopo l'altro e si
-- piantano attorno a lui (il cerchio e' l'avviso), poi la carta da fiorista si alza da terra e lo incarta
-- tutto: "FIOCCO!", legato e innamorato. Alla fine il mazzo SBOCCIA: carta e petali volano via e lui con loro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEM = Color3.fromRGB(70, 150, 60)
	local PAPER = Color3.fromRGB(235, 220, 190)
	local PINK = Color3.fromRGB(245, 120, 170)
	local FLOWERS = {
		Color3.fromRGB(230, 40, 60), Color3.fromRGB(250, 210, 40), Color3.fromRGB(245, 245, 250),
		Color3.fromRGB(170, 90, 220), Color3.fromRGB(255, 140, 40),
	}
	local N = 6

	local function bouquet(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local L = 3
		S.say(u.model, "CONSEGNA FLOREALE!", cP, 0.9)
		S.warn(P, 4, 1.2, c)
		-- i fiori: gambo e corolla, volano da te e si piantano attorno al nemico
		for i = 1, 5 do
			local a = i * math.pi * 2 / 5
			local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.6
			local stem = S.part({ size = Vector3.new(0.3, 5, 0.3), color = item.colors[2] or STEM, life = L })
			local head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = FLOWERS[i], life = L })
			local from = G.pos(u) + UP * 2
			G.after((i - 1) * 0.1, function()
				S.fly(stem, from, q + UP * 2.5, 0.4, 5)
				S.fly(head, from, q + UP * 5.2, 0.4, 5, function()
					S.show("sparkle", head, { c = FLOWERS[i], n = 4 })
				end)
			end, "fiorista fiore")
			G.after(2.1, function()
				S.fly(head, head.Position, S.ground(q + (q - P) * 4) + UP, 0.5, 6, nil, 2)
				S.fade(head, 0.6)
				S.fade(stem, 0.3)
			end, "fiorista via")
		end
		-- la carta che si alza e incarta (stesa a terra -> inclinata verso il centro)
		local panels = {}
		for i = 1, N do
			panels[i] = S.part({ size = Vector3.new(2.8, 6, 0.15), color = (i % 2 == 0) and PAPER or cP, mat = "Fabric", life = L })
		end
		local ribbon = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.1, 0.1), color = Color3.fromRGB(220, 30, 60), life = L })
		local st = { th = 1.5, out = 0, rib = 0 }
		S.loop(function(dt, t)
			if not panels[1].Parent then
				return false
			end
			for i = 1, N do
				local a = i * math.pi * 2 / N
				local v = Vector3.new(math.cos(a), 0, math.sin(a))
				local base = P + v * (3.2 + st.out)
				panels[i].CFrame = CFrame.lookAt(base, P) * CFrame.Angles(st.th, 0, 0) * CFrame.new(0, 3, 0)
			end
			local r = 5.6 * st.rib
			ribbon.Size = Vector3.new(0.6, math.max(0.1, r), math.max(0.1, r))
			ribbon.CFrame = CFrame.new(P + UP * 2.6) * CFrame.Angles(0, 0, math.pi / 2)
			return t < L - 0.05
		end, L)
		S.seq({
			{ 0.55, function()
				S.show("label", P + UP * 7, { tx = "INCARTO!", c = cP, size = 0.9 })
				S.anim(0.45, function(a)
					st.th = 1.5 - 1.8 * S.ease.out(a)
				end)
			end },
			{ 1.2, function()
				st.rib = 1
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "FIOCCO!", c = c, size = 1.2 })
				local _, list = S.hit(u, P, 4, 4 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "charm", 1.5, 1, u)
				end
				S.warn(P, 4.5, 0.85, c)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				st.rib = 0
				S.anim(0.4, function(a)
					st.th = -0.3 + 1.9 * a
					st.out = 6 * a
				end)
				S.show("label", P + UP * 8, { tx = "SBOCCIA!", c = cP, size = 1.4 })
				S.show("props", P + UP * 3, { mode = "ball", c = cP, c2 = FLOWERS[2], n = 14, size = 0.4 })
				S.show("confetti", P + UP * 5, { c = cP, c2 = FLOWERS[3], n = 16 })
				S.hit(u, P, 4.5, 8 * k, { knock = 22, up = 14, fx = item.fx, bag = bag })
			end },
			{ 2.45, function()
				for i = 1, N do
					S.fade(panels[i], 0.4)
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
			G.after(0.2, function()
				bouquet(ps, item)
			end, "fiorista")
		end,
	}
end
