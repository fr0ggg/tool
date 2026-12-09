-- SEMINARE (stella N, strike): la fila di piantine che spuntano sotto i piedi resta. In piu' butti una
-- manciata di semi a ventaglio verso il nemico... e aspetti. Spunta un germoglietto striminzito: "...TUTTO
-- QUI?". Poi la terra trema (cerchio) e "CAVOLO!": sotto il nemico esplode fuori un CAVOLO gigante che lo
-- lancia in aria, poi rotola via lungo il solco travolgendo chi c'e' (cerchi sulla strada) e fa "BLOP".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CABBAGE = Color3.fromRGB(120, 190, 90)
	local SOIL = Color3.fromRGB(110, 75, 45)
	local SEED = Color3.fromRGB(230, 200, 120)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local cC = item.colors[1] or CABBAGE
			local c = G.fxColor(item.fx, cC)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 4
				local R = 4 * sz
				local seeds = {}
				local hand = G.pos(u) + d * 1.5 + UP * 1.5
				S.say(G.pos(u) + UP * 6, "UN PUGNO DI SEMI!", SEED, 0.7)
				for i = 1, 6 do
					local s = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.35, 0.45), color = SEED, life = 1.3 })
					seeds[i] = s
					local to = P + d * ((i - 3.5) * 1.5) + side * ((i % 2 == 0) and 0.8 or -0.8) + UP * 0.2
					S.fly(s, hand, to, 0.5, 4, nil, 1)
				end
				local sprout = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.25, 0.25), color = cC, life = L })
				local leaf = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.15, 0.4), color = cC, transp = 1, life = L })
				local core = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6) * sz, color = cC:Lerp(Color3.new(1, 1, 1), 0.25), mat = "Grass", transp = 1, life = L })
				local leaves = {}
				for i = 1, 4 do
					leaves[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 3.4, 1.4) * sz, color = cC, mat = "Grass", transp = 1, life = L })
				end
				local st = { sh = 0, cab = false, pos = P - UP * 3, spin = 0, s = 0.3 }
				S.loop(function(dt, t)
					if not core.Parent then
						return false
					end
					sprout.Size = Vector3.new(math.max(0.1, st.sh), 0.25, 0.25)
					sprout.CFrame = CFrame.new(P + UP * (st.sh / 2)) * CFrame.Angles(0, 0, math.pi / 2 + math.sin(t * 5) * 0.15)
					leaf.Transparency = (st.sh > 0.3) and 0 or 1
					leaf.CFrame = CFrame.new(P + UP * st.sh) * CFrame.Angles(0, t, 0.3)
					local vis = st.cab and 0 or 1
					local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(-st.spin, 0, 0)
					core.Transparency = vis
					core.Size = Vector3.new(2.6, 2.6, 2.6) * sz * st.s
					core.CFrame = cf
					for i = 1, 4 do
						leaves[i].Transparency = vis
						leaves[i].Size = Vector3.new(2.6, 3.4, 1.4) * sz * st.s
						leaves[i].CFrame = cf * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, 0, -1.1 * sz * st.s) * CFrame.Angles(-0.35, 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.seq({
					{ 0.6, function()
						for i = 1, 6 do
							S.remove(seeds[i])
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.3, function(a)
							st.sh = 0.9 * a
						end)
						S.warn(P, R, 1.0, c)
						S.say(sprout, "...TUTTO QUI?", cC, 0.8)
					end },
					{ 1.2, function()
						if S.alive(rec) then
							S.shake(P, 0.6)
							S.show("props", P, { c = SOIL, n = 5, mode = "cube" })
						end
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.remove(sprout)
						S.remove(leaf)
						st.cab = true
						S.anim(0.25, function(a)
							st.pos = (P - UP * 3):Lerp(P + UP * 2.4 * sz, S.ease.back(a))
							st.s = 0.3 + 0.7 * a
						end)
						S.fx("uproot", { pos = P, r = R })
						S.show("label", P + UP * 8, { tx = "CAVOLO!", c = c, size = 1.5 })
						S.hit(u, P, R, 8 * k, { knock = 6, up = 40, fx = item.fx, bag = rec })
						for j = 1, 3 do
							S.warn(P + d * (j * 4), 3, 0.8, c)
						end
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local seen = {}
						local from = st.pos
						local last = from
						S.anim(1.0, function(a)
							st.pos = from:Lerp(from + d * 13, a) + UP * (math.abs(math.sin(a * math.pi * 3)) * 1.2)
							st.spin = a * math.pi * 6
							if S.alive(rec) and u.alive then
								S.sweep(u, last, st.pos, 3 * sz, 5 * k, { knock = 16, slow = 1.5, fx = item.fx, bag = rec }, seen)
							end
							last = st.pos
						end, function()
							S.show("label", st.pos + UP * 5, { tx = "BLOP", c = cC, size = 0.9 })
							S.fx("poof", { c = cC, pos = st.pos, r = 3 })
						end)
					end },
					{ 3.5, function()
						S.fade(core, 0.4)
						for i = 1, 4 do
							S.fade(leaves[i], 0.4)
						end
					end },
				})
			end, "seminare")
		end,
	}
end
