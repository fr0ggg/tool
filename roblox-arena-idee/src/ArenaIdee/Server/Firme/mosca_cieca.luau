-- MOSCA CIECA (stella R, strike): la zona che benda e fa girare a vuoto resta. In piu' da te parte una
-- BENDA rossa e nera che vola sul nemico e gli si annoda sugli occhi: "BENDATO!". Poi, come all'inizio
-- del gioco, lo fa girare su se stesso: "GIRA... GIRA... GIRA!". Quando si ferma e' tutto confuso, e
-- accanto a lui spunta da terra un muro di cartone (il cerchio avvisa)... ci va a sbattere: "TONK!",
-- con le stelline che gli girano attorno alla testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 28, 32)
	local RED = Color3.fromRGB(220, 50, 50)
	local CARD = Color3.fromRGB(196, 150, 100)
	local NB = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BLACK
			local cR = item.colors[2] or RED
			local c = G.fxColor(item.fx, cR)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				if not e then
					return
				end
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local band, tails = {}, {}
				for i = 1, NB do
					band[i] = S.part({ size = Vector3.new(1.45, 0.7, 0.2), color = (i == 1) and cR or cB, mat = "Fabric", life = L })
				end
				for j = 1, 2 do
					tails[j] = S.part({ size = Vector3.new(0.25, 0.5, 1.8), color = cR, mat = "Fabric", life = L })
				end
				local st = { C = G.pos(u) + UP * 2, spin = 0, r = 2.5, follow = false }
				S.loop(function(dt, t)
					if not band[1].Parent then
						return false
					end
					if st.follow and e.alive then
						st.C = st.C:Lerp(G.pos(e) + UP * 1.6, math.min(1, dt * 10))
					end
					local yaw = st.spin + t * 0.5
					for i = 1, NB do
						local a = yaw + i * math.pi * 2 / NB
						local v = Vector3.new(math.cos(a), 0, math.sin(a))
						band[i].CFrame = CFrame.lookAt(st.C + v * st.r, st.C + v * st.r * 2)
					end
					local back = Vector3.new(math.cos(yaw + math.pi), 0, math.sin(yaw + math.pi))
					for j = 1, 2 do
						local fl = math.sin(t * 14 + j) * 0.4
						tails[j].CFrame = CFrame.lookAt(st.C + back * (st.r + 0.9), st.C + back * (st.r + 3)) * CFrame.new((j - 1.5) * 0.5, -0.4 + fl, 0) * CFrame.Angles(0.5, 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.warn(P, 4, 0.6, c)
				local from = st.C
				S.anim(0.55, function(a)
					st.C = from:Lerp(P + UP * 1.6, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 4
					st.r = 2.5 - 1.3 * a
				end)
				S.seq({
					{ 0.6, function()
						st.follow = true
						if not u.alive then
							return
						end
						S.show("label", P + UP * 7, { tx = "BENDATO!", c = cR, size = 1.1 })
						local _, list = S.hit(u, P, 4, 3 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 2.4)
						end
						S.warn(G.pos(e), 4, 1.0, c)
					end },
					{ 0.8, function()
						S.anim(1.0, function(a)
							st.spin = a * math.pi * 6
						end)
					end },
				})
				local spins = { "GIRA...", "GIRA...", "GIRA!" }
				for i = 1, 3 do
					G.after(0.85 + i * 0.32, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", st.C + UP * (4 + i * 0.5), { tx = spins[i], c = cB, size = 0.7 + i * 0.15 })
						S.show("ring", st.C, { c = cR, r = 2.5, n = 1 })
						S.hit(u, st.C, 4, 1.2 * k, { knock = 0, fx = item.fx, bag = rec })
					end, "mosca_cieca gira")
				end
				G.after(1.9, function()
					if not (S.alive(rec) and u.alive and e.alive) then
						return
					end
					local P2 = S.ground(G.pos(e))
					local sx = (math.random() < 0.5) and 1 or -1
					local W = P2 + side * sx * 4.5
					local wall = S.part({ size = Vector3.new(6, 5, 0.6), color = CARD, mat = "Cardboard", life = 1.6 })
					local wcf = S.face(W, side * sx)
					S.anim(0.3, function(a)
						wall.CFrame = wcf * CFrame.new(0, -2.5 + 5 * S.ease.back(a), 0)
					end)
					S.fx("build", { c = CARD, pos = W, r = 3 })
					S.warn(P2, 5, 0.6, c)
					S.seq({
						{ 0.6, function()
							if not u.alive then
								return
							end
							S.show("label", W + UP * 7, { tx = "TONK!", c = CARD, size = 1.4 })
							-- il centro sta dall'altra parte: la spinta lo manda contro il muro
							S.hit(u, P2 - side * sx * 2.5, 5, 8 * k, { knock = 30, stun = 1.1, fx = item.fx, bag = rec })
							S.show("glyphs", P2 + UP * 5, { tx = "★", c = Color3.fromRGB(255, 220, 60), n = 5, mode = "orbit", r = 1.6 })
							S.anim(0.5, function(a)
								wall.CFrame = wcf * CFrame.new(0, 2.5, 0) * CFrame.Angles(math.sin(a * math.pi * 4) * 0.2 * (1 - a), 0, 0)
							end)
						end },
						{ 1.1, function()
							S.fade(wall, 0.4)
							for i = 1, NB do
								S.fade(band[i], 0.4)
							end
							for j = 1, 2 do
								S.fade(tails[j], 0.4)
							end
						end },
					})
				end, "mosca_cieca muro")
			end, "mosca_cieca")
		end,
	}
end
