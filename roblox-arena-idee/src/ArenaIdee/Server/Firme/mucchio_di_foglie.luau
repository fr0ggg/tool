-- MUCCHIO DI FOGLIE (stella S, trap): il mucchietto innocuo con la buca sotto resta. In piu' le foglie
-- secche volano a spirale attorno al nemico e gli si ammucchiano fino alla vita: "CHE BEL MUCCHIO...".
-- Da lontano arriva di corsa un CAGNOLINO tondo che non resiste: "WOOF! TUFFOOO!", e con un salto enorme
-- si butta a pancia in giu' nel mucchio (il cerchio e' l'avviso): "FRUSSSH!", foglie dappertutto e il
-- nemico in aria. Il cane sbuca con una foglia in testa: "ANCORA!", e si rituffa una seconda volta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAVES = {
		Color3.fromRGB(230, 120, 35),
		Color3.fromRGB(200, 150, 50),
		Color3.fromRGB(180, 70, 30),
	}
	local FUR = Color3.fromRGB(235, 200, 140)
	local EAR = Color3.fromRGB(150, 95, 55)
	local BLACK = Color3.fromRGB(25, 20, 20)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cA = item.colors[1] or LEAVES[1]
				local cB = item.colors[2] or LEAVES[2]
				local c = G.fxColor(item.fx, cA)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.9
				local mound = S.part({ shape = "Ball", size = Vector3.new(6, 3.4, 6), color = cB, mat = "Grass", life = L, cf = CFrame.new(P - UP * 2) })
				local leaves = {}
				for i = 1, 8 do
					leaves[i] = S.part({ shape = "Wedge", size = Vector3.new(0.15, 1, 1.4), color = (i % 3 == 0) and LEAVES[3] or ((i % 2 == 0) and cB or cA), life = L })
				end
				-- il cagnolino: corpo, testa, orecchie, naso, coda
				local body = S.part({ shape = "Ball", size = Vector3.new(2.2, 2, 2.6), color = FUR, mat = "Fabric", life = L })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.7, 1.7, 1.7), color = FUR, mat = "Fabric", life = L })
				local earL = S.part({ size = Vector3.new(0.3, 1.1, 0.7), color = EAR, mat = "Fabric", life = L })
				local earR = S.part({ size = Vector3.new(0.3, 1.1, 0.7), color = EAR, mat = "Fabric", life = L })
				local nose = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = BLACK, life = L })
				local tail = S.part({ size = Vector3.new(0.3, 0.3, 1.1), color = EAR, mat = "Fabric", life = L })
				-- swirl: foglie che girano (1) o ammucchiate (0), burst: foglie sparate fuori
				local st = { swirl = 1, gather = 0, mound = 0, burst = 0, dog = P - d * 13, dogDir = d, hide = true, wag = 0 }
				S.loop(function(dt, t)
					if not mound.Parent then
						return false
					end
					mound.CFrame = CFrame.new(P + UP * (-2 + 2.6 * st.mound))
					for i = 1, 8 do
						local a = i * math.pi / 4 + t * 7 * st.swirl
						local r = (6 - 4 * st.gather) + st.burst * 7
						local y = 0.6 + (1 - st.gather) * 2.5 + st.burst * (3 + (i % 3) * 2) + math.sin(t * 5 + i) * 0.3
						leaves[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * r + UP * y) * CFrame.Angles(a, a * 2, 0.5)
					end
					local q = st.dog
					local face = st.dogDir
					local cf = CFrame.lookAt(q, q + face)
					if st.hide then
						cf = cf - UP * 20
					end
					body.CFrame = cf
					head.CFrame = cf * CFrame.new(0, 0.9, -1.3)
					earL.CFrame = cf * CFrame.new(-0.85, 1.1, -1.2) * CFrame.Angles(0, 0, 0.3)
					earR.CFrame = cf * CFrame.new(0.85, 1.1, -1.2) * CFrame.Angles(0, 0, -0.3)
					nose.CFrame = cf * CFrame.new(0, 0.85, -2.15)
					tail.CFrame = cf * CFrame.new(0, 0.7, 1.4) * CFrame.Angles(0.6, math.sin(t * 25) * 0.6 * st.wag, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.6, function(a)
					st.gather = S.ease.out(a)
					st.mound = S.ease.out(a)
					st.swirl = 1 - a
				end, function()
					S.say(P + UP * 4, "CHE BEL MUCCHIO...", cA, 0.6)
				end)
				-- il cane arriva di corsa e si tuffa (dive: da dove a dove, in quanto)
				local function dive(from, t, h, dmg, up, tx)
					st.dogDir = G.flatDir(from, P)
					S.anim(t, function(a)
						st.dog = from:Lerp(P + UP * 1.4, a) + UP * h * math.sin(a * math.pi)
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.hide = true
						st.burst = 0
						S.anim(0.4, function(a)
							st.burst = S.ease.out(a)
						end)
						S.show("label", P + UP * 6, { tx = tx, c = cA, size = 1.2 })
						S.show("props", P + UP * 2, { c = cA, c2 = cB, n = 12, mode = "wedge" })
						local _, list = S.hit(u, P, 3.5, dmg * k, { knock = 8, up = up, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1)
						end
					end)
				end
				S.seq({
					{ 0.55, function()
						st.hide = false
						st.wag = 1
						S.fx("poof", { c = FUR, pos = st.dog + UP, r = 2 })
						S.say(head, "WOOF! TUFFOOO!", EAR, 0.6)
						S.warn(P, 3.5, 1.05, c)
						local from = st.dog
						S.anim(0.45, function(a)
							st.dog = from:Lerp(P - d * 6, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 0.6
						end)
					end },
					{ 1.05, function()
						dive(P - d * 6, 0.55, 5, 9, 18, "FRUSSSH!")
					end },
					{ 2.0, function()
						if not S.alive(rec) then
							return
						end
						st.hide = false
						st.burst = 0
						st.dog = P + d * 3
						S.say(head, "ANCORA!", EAR, 0.5)
						S.warn(P, 3, 0.75, c)
					end },
					{ 2.2, function()
						dive(P + d * 3, 0.55, 4, 5, 10, "FRUSH!")
					end },
					{ 3.0, function()
						st.hide = false
						st.dog = P + d * 1.5
						S.say(head, "WOOF!", EAR, 0.5)
						for _, p in ipairs({ body, head, earL, earR, nose, tail, mound }) do
							S.fade(p, 0.5)
						end
						for i = 1, 8 do
							S.fade(leaves[i], 0.5)
						end
					end },
				})
			end, "mucchio di foglie")
		end,
	}
end
