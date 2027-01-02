-- RICCIOLI (stella O, trap): i riccioli a molla nascosti a terra restano. In piu' attorno al nemico spunta
-- dal pavimento un RICCIOLONE gigante che sale a spirale come un cavaturaccioli (il cerchio e' l'avviso):
-- "BOCCOLO!", si stringe e lo fa girare come una trottola, "GIRA GIRA!". Poi il ricciolo si stira troppo e
-- si srotola di colpo come una frusta di capelli, "STOING!", schizzando il nemico lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(150, 95, 50)
	local GOLD = Color3.fromRGB(250, 220, 140)
	local N = 12

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or BROWN
			local cB = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, cB)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				local L = 3.4
				local balls = {}
				for i = 1, N do
					balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = (i % 2 == 0) and cB or cA, mat = "Fabric", life = L })
				end
				-- h = altezza della spirale, r = raggio, spin = velocita', unroll = srotolato (0..1)
				local st = { h = 0, r = 3.2, spin = 3, ang = 0, unroll = 0 }
				S.loop(function(dt, t)
					if not balls[1].Parent then
						return false
					end
					st.ang = st.ang + dt * st.spin
					for i = 1, N do
						local f = (i - 1) / (N - 1)
						local a = st.ang + f * math.pi * 4
						local curl = Vector3.new(math.cos(a), 0, math.sin(a)) * st.r
						local line = d * (f * 14 - 2) + UP * 1.5
						local p = P + (curl + UP * f * st.h) * (1 - st.unroll) + line * st.unroll
						balls[i].CFrame = CFrame.new(p)
						balls[i].Size = Vector3.new(1, 1, 1) * (0.7 + 0.8 * (1 - f))
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 3.5, 0.9, c)
				S.say(P + UP * 9, "BOCCOLO!", cB, 0.8)
				S.anim(0.8, function(a)
					st.h = 7 * S.ease.back(a)
				end)
				G.after(1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "GIRA GIRA!", c = cA, size = 1 })
					S.show("glyphs", P + UP * 3, { tx = "@", c = cB, mode = "swirl", n = 5 })
					local _, list = S.hit(u, P, 3.5, 5 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.4, 1, u)
					end
					S.anim(0.9, function(a)
						st.spin = 3 + 12 * a
						st.r = 3.2 - 1.6 * a
					end)
					S.warn(P, 4.5, 1.1, c)
				end, "riccioli gira")
				G.after(1.8, function()
					S.say(P + UP * 10, "SI STIRA...", cA, 0.6)
					S.anim(0.4, function(a)
						st.h = 7 + 4 * a
					end)
				end, "riccioli stira")
				G.after(2.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.15, function(a)
						st.unroll = S.ease.out(a)
					end)
					S.show("label", P + UP * 7, { tx = "STOING!", c = c, size = 1.4 })
					local side = Vector3.new(-d.Z, 0, d.X)
					S.hit(u, P, 4.5, 8 * k, { knock = 42, up = 12, fx = item.fx, bag = rec })
					S.show("props", P + UP * 2 + side, { c = cA, n = 6, mode = "ball" })
				end, "riccioli frusta")
				G.after(2.8, function()
					for i = 1, N do
						S.fade(balls[i], 0.4)
					end
				end, "riccioli via")
			end, "riccioli")
		end,
	}
end
