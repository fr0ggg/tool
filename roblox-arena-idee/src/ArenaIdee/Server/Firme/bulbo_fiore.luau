-- BULBO DA FIORE (stella N, trap): i bulbi-mina nascosti restano. In piu' un bulbo salta ai piedi del
-- nemico, si scava la buca e ci si infila; sopra parte il conto alla rovescia "3... 2... 1..." (cerchio).
-- "SBOCCIA!": uno stelo a molla schizza su da terra e lo lancia in aria, e in cima si apre un tulipone.
-- Poi tre petali si staccano e scendono volteggiando come elicotteri dove ricade: "PLIC! PLIC! PLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEIGE = Color3.fromRGB(215, 190, 140)
	local DIRT = Color3.fromRGB(110, 75, 45)
	local STEM = Color3.fromRGB(80, 160, 70)
	local PETAL = Color3.fromRGB(240, 70, 110)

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
			local cB = item.colors[1] or BEIGE
			local cP = item.colors[3] or PETAL
			local c = G.fxColor(item.fx, cP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local R = 4 * sz
				local L = 4
				local bulb = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.5, 1.8), color = cB, mat = "Sand", life = L })
				local mound = S.part({ shape = "Ball", size = Vector3.new(3.5, 0.1, 3.5), color = DIRT, mat = "Ground", life = L })
				local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.6, 0.6), color = STEM, mat = "Grass", life = L })
				local core = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = Color3.fromRGB(255, 215, 70), life = L })
				local petals = {}
				for i = 1, 4 do
					petals[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 2.6, 0.5), color = cP, mat = "SmoothPlastic", life = L })
				end
				local st = { h = 0, open = 0, free = {}, quiver = 0 }
				S.loop(function(dt, t)
					if not stem.Parent then
						return false
					end
					local q = math.sin(t * 40) * 0.15 * st.quiver
					mound.Size = Vector3.new(3.5 + q, 0.6 + st.quiver * 0.4 + q, 3.5 - q)
					mound.CFrame = CFrame.new(P + UP * 0.1)
					stem.Size = Vector3.new(math.max(0.1, st.h), 0.6, 0.6)
					stem.CFrame = CFrame.new(P + UP * (st.h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					local top = P + UP * (st.h + 0.6)
					core.CFrame = CFrame.new(top)
					core.Transparency = (st.h > 0.5) and 0 or 1
					for i = 1, 4 do
						if not st.free[i] and petals[i].Parent then
							local a = i * math.pi / 2
							local tilt = 0.15 + 1.1 * st.open
							petals[i].Transparency = (st.h > 0.5) and 0 or 1
							petals[i].CFrame = CFrame.new(top) * CFrame.Angles(0, a, 0) * CFrame.Angles(tilt, 0, 0) * CFrame.new(0, 1.2, -0.5)
						end
					end
					return S.alive(rec)
				end, L)
				local from = G.pos(u) + UP * 2
				S.say(G.pos(u) + UP * 6, "LO PIANTO QUI!", cP, 0.7)
				S.fly(bulb, from, P + UP * 0.8, 0.5, 6, nil, 2)
				S.seq({
					{ 0.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("props", P, { c = DIRT, n = 6, mode = "ball" })
						S.show("label", P + UP * 4, { tx = "SCAV SCAV", c = DIRT, size = 0.8 })
						S.anim(0.3, function(a)
							if bulb.Parent then
								bulb.CFrame = CFrame.new(P + UP * (0.8 - 1.8 * a))
							end
						end, function()
							S.remove(bulb)
						end)
						st.quiver = 1
						S.warn(P, R, 1.15, c)
						S.show("count", P + UP * 2, { n = 3, tx = "SBOCCIA!", c = cP, dur = 1.45 })
					end },
					{ 1.65, function()
						st.quiver = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.h = 9 * S.ease.back(a)
						end)
						S.fx("uproot", { pos = P, r = 3 })
						S.show("ring", P + UP * 0.5, { c = cP, r = R, dur = 0.4 })
						S.hit(u, P, R, 8 * k, { knock = 4, up = 42, fx = item.fx, bag = rec })
						S.anim(0.4, function(a)
							st.open = S.ease.out(a)
						end)
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 3.2 * sz, 0.75, cP)
						for i = 1, 3 do
							local p = petals[i]
							if p.Parent then
								st.free[i] = true
								local a0 = i * 2 * math.pi / 3
								local start = p.Position
								local goal = P + Vector3.new(math.cos(a0), 0, math.sin(a0)) * 1.4 + UP * 0.4
								S.anim(0.75, function(a)
									if p.Parent then
										local r = (1 - a) * 2.5
										local ang = a0 + a * 10
										local pos = start:Lerp(goal, a) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r
										p.CFrame = CFrame.new(pos) * CFrame.Angles(0, ang * 2, 1.3)
									end
								end)
							end
						end
					end },
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "PLIC! PLIC! PLAC!", c = cP, size = 1 })
						S.fx("pop", { c = cP, pos = P + UP, r = 3 })
						S.hit(u, P, 3.2 * sz, 4 * k, { knock = 8, slow = 1.2, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						S.fade(stem, 0.5)
						S.fade(core, 0.5)
						S.fade(mound, 0.5)
						for i = 1, 4 do
							if petals[i].Parent then
								S.fade(petals[i], 0.5)
							end
						end
					end },
				})
			end, "bulbo_fiore")
		end,
	}
end
