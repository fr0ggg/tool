-- VASO DI FIORI (stella L, strike): accanto al nemico compare un BALCONE con il vaso sul bordo. Il fiore si
-- sporge a guardare giu': "CHI C'E' LAGGIU'?". Il vaso traballa ("OPS...", il cerchio e' l'avviso) e cade
-- di fianco a lui: "TONK!", la botta fa tremare tutto. Il vaso e' intero e il fiore cresce di colpo,
-- enorme. Si guarda attorno e vede che proprio dove sta il nemico batte il sole: "LI' C'E' PIU' SOLE!".
-- Salta fuori dal vaso su tre zampette di radice, hop!, e si ripianta sul suo posto spingendolo via:
-- "POSTO MIO!". Poi si gode il calduccio: "CHE BEL SOLE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(190, 90, 55)
	local LEAF = Color3.fromRGB(70, 170, 70)
	local STONE = Color3.fromRGB(215, 210, 195)
	local POLLEN = Color3.fromRGB(255, 220, 60)
	local PETAL = Color3.fromRGB(255, 120, 170)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)
	local H = 15

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cB = item.colors[1] or BRICK
			local cL = item.colors[2] or LEAF
			local c = G.fxColor(item.fx, POLLEN)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local V = P + side * 3.6
				local L = 3.6
				local F = CFrame.lookAt(V, V - side)
				local wall = S.part({ size = Vector3.new(7, 6, 0.5), cf = F * CFrame.new(0, H + 2.6, 4.7), color = STONE, mat = "Concrete", life = L, transp = 0.2 })
				local slab = S.part({ size = Vector3.new(7, 0.6, 3.6), cf = F * CFrame.new(0, H - 0.3, 2.7), color = STONE, mat = "Concrete", life = L })
				local rail = S.part({ size = Vector3.new(7, 0.3, 0.3), cf = F * CFrame.new(0, H + 2.2, 1), color = Color3.fromRGB(40, 40, 45), mat = "Metal", life = L })
				local shelf = S.part({ size = Vector3.new(2.8, 0.2, 2.8), cf = F * CFrame.new(0, H + 0.9, 0), color = Color3.fromRGB(40, 40, 45), mat = "Metal", life = L })
				local pot = S.part({ shape = "Cylinder", size = Vector3.new(2, 2.6, 2.6), color = cB, mat = "Slate", life = L })
				local soil = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.3, 2.3), color = Color3.fromRGB(80, 50, 30), life = L })
				local stem = S.part({ size = Vector3.new(0.3, 2, 0.3), color = cL, life = L })
				local neck = S.part({ size = Vector3.new(0.3, 1, 0.3), color = cL, life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = POLLEN, life = L })
				local petals = {}
				for i = 1, 5 do
					petals[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = PETAL, life = L })
				end
				local roots = {}
				for i = 1, 3 do
					roots[i] = S.part({ size = Vector3.new(0.6, 0.6, 2.6), color = Color3.fromRGB(120, 80, 45), mat = "Wood", transp = 1, life = L })
				end
				-- low = stelo dritto, high = collo che si piega verso il nemico (th), big = fiore gigante
				local st = { pot = V + UP * (H + 1), wob = 0, th = 0.6, low = 1, high = 1, big = 1 }
				S.loop(function(dt, t)
					if not pot.Parent then
						return false
					end
					local w = math.sin(t * 30) * 0.18 * st.wob
					local base = CFrame.new(st.pot) * CFrame.fromAxisAngle(d, w)
					pot.CFrame = base * CFrame.new(0, 1, 0) * VERT
					soil.CFrame = base * CFrame.new(0, 1.95, 0) * VERT
					local s0 = st.root or (st.pot + UP * 2)
					if st.root then
						for i = 1, 3 do
							local a = i * math.pi * 2 / 3 + 0.5
							local out = Vector3.new(math.cos(a), 0, math.sin(a))
							roots[i].CFrame = CFrame.lookAt(s0 + out * (0.8 * st.spread) - UP * 0.4, s0 + out * 3 - UP * 1.2)
						end
					end
					local s1 = s0 + UP * st.low
					local ax = UP * math.cos(st.th) - side * math.sin(st.th)
					local top = s1 + ax * st.high
					stem.Size = Vector3.new(0.3 * st.big, st.low, 0.3 * st.big)
					stem.CFrame = CFrame.new((s0 + s1) / 2)
					neck.Size = Vector3.new(0.3 * st.big, st.high, 0.3 * st.big)
					neck.CFrame = CFrame.lookAt((s1 + top) / 2, top, d) * CFrame.Angles(math.pi / 2, 0, 0)
					local hb = 1.3 * st.big
					head.Size = Vector3.new(hb, hb, hb)
					head.CFrame = CFrame.new(top)
					for i = 1, 5 do
						local a = i * math.pi * 2 / 5 + t
						local off = d * math.cos(a) + UP * math.sin(a)
						petals[i].Size = Vector3.new(1.1, 1.1, 1.1) * st.big
						petals[i].CFrame = CFrame.new(top + off * hb * 0.75)
					end
					return true
				end, L)
				S.say(head, "CHI C'E' LAGGIU'?", PETAL, 0.9)
				S.seq({
					{ 0.35, function()
						st.wob = 1
						S.warn(V, 4.6, 0.95, c)
						S.say(pot, "OPS...", cB, 0.6)
					end },
					{ 0.85, function()
						st.wob = 0
						local from = st.pot
						S.anim(0.45, function(a)
							st.pot = from:Lerp(V, a * a)
						end)
					end },
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", V + UP * 6, { tx = "TONK!", c = cB, size = 1.2 })
						S.fx("thud", { pos = V, r = 4 })
						S.shake(V, 0.4)
						S.hit(u, V, 4.6, 6 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
						S.fade(wall, 0.5)
						S.fade(slab, 0.5)
						S.fade(rail, 0.5)
						S.fade(shelf, 0.5)
					end },
					{ 1.4, function()
						S.say(head, "CRESCI!", cL, 0.5)
						S.fx("uproot", { pos = V, r = 3 })
						S.anim(0.25, function(a)
							st.low = 1 + 5 * S.ease.out(a)
							st.high = 1 + 4.2 * S.ease.out(a)
							st.big = 1 + 1.3 * a
							st.th = 0.6 * (1 - a)
						end)
					end },
					{ 1.75, function()
						if not S.alive(rec) then
							return
						end
						-- il raggio di sole proprio sul nemico: e' anche l'avviso
						S.show("spot", P, { c = POLLEN, r = 3.5, dur = 1.6 })
						S.warn(P, 4, 1.05, c)
						S.say(head, "LI' C'E' PIU' SOLE!", POLLEN, 0.8)
						S.anim(0.3, function(a)
							st.th = 0.5 * a
						end)
					end },
					-- salta fuori dal vaso sulle zampette di radice
					{ 2.2, function()
						if not S.alive(rec) then
							return
						end
						local from = st.pot + UP * 2
						st.root = from
						st.spread = 1
						for i = 1, 3 do
							roots[i].Transparency = 0
						end
						S.show("label", V + UP * 5, { tx = "HOP!", c = cL, size = 0.9 })
						S.anim(0.6, function(a)
							st.root = from:Lerp(P + UP * 0.6, a) + UP * (5 * 4 * a * (1 - a))
							st.th = 0.5 * (1 - a)
						end)
					end },
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "POSTO MIO!", c = PETAL, size = 1.3 })
						S.fx("uproot", { pos = P, r = 3.5 })
						S.shake(P, 0.4)
						S.show("props", P + UP * 2, { mode = "wedge", c = cL, c2 = PETAL, n = 8, size = 0.5 })
						S.hit(u, P, 4, 9 * k, { knock = 26, up = 16, fx = item.fx, bag = rec })
						S.anim(0.25, function(a)
							st.spread = 1 + a
							st.root = P + UP * (0.6 - 0.5 * a)
						end)
					end },
					{ 3.05, function()
						if S.alive(rec) then
							S.say(head, "CHE BEL SOLE!", POLLEN, 0.6)
							S.show("sparkle", P + UP * 6, { c = POLLEN, c2 = PETAL, n = 10, r = 2 })
						end
					end },
					{ 3.25, function()
						for _, p in ipairs({ pot, soil, stem, neck, head, roots[1], roots[2], roots[3] }) do
							S.fade(p, 0.4)
						end
						for i = 1, 5 do
							S.fade(petals[i], 0.4)
						end
					end },
				})
			end, "vaso_di_fiori")
		end,
	}
end
