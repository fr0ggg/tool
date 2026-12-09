-- VANIGLIA (stella K, aura): il profumo di vaniglia che fa addormentare chi ti sta vicino resta. In piu'
-- sopra il nemico compare un CONTAGOCCE gigante pieno di essenza di vaniglia: la pompetta si strizza,
-- "PLIC..." e "PLOC...", e ogni goccia dorata cade nel cerchio rendendolo sempre piu' assonnato. Alla terza
-- strizzata esce una goccia enorme: "SPLOSH!", lo innaffia di vaniglia e lui si addormenta in piedi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(220, 235, 245)
	local GOLD = Color3.fromRGB(240, 200, 110)

	local function dropper(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or Color3.fromRGB(90, 55, 35)
		local cC = item.colors[2] or Color3.fromRGB(250, 235, 200)
		local c = G.fxColor(item.fx, GOLD)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
			local T = P + UP * 9
			local L = 3.2
			local tube = S.part({ shape = "Cylinder", size = Vector3.new(4, 1.6, 1.6), color = GLASS, mat = "Glass", transp = 0.45, life = L })
			local juice = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.2, 1.2), color = GOLD, transp = 0.1, life = L })
			local tip = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.5, 0.5), color = GLASS, mat = "Glass", transp = 0.3, life = L })
			local bulb = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cP, life = L })
			-- sq = quanto e' strizzata la pompetta (0..1), lvl = livello dell'essenza
			local st = { sq = 0, lvl = 1, y = 6 }
			S.loop(function(dt, t)
				if not tube.Parent then
					return false
				end
				local B = T + UP * (st.y + math.sin(t * 2.5) * 0.2)
				local rot = CFrame.Angles(0, 0, math.pi / 2)
				tube.CFrame = CFrame.new(B) * rot
				local h = 3 * st.lvl + 0.1
				juice.Size = Vector3.new(h, 1.2, 1.2)
				juice.CFrame = CFrame.new(B - UP * (1.8 - h / 2)) * rot
				tip.CFrame = CFrame.new(B - UP * 2.6) * rot
				bulb.Size = Vector3.new(2.2 + st.sq * 0.9, 2.2 - st.sq * 1, 2.2 + st.sq * 0.9)
				bulb.CFrame = CFrame.new(B + UP * (2.6 - st.sq * 0.4))
				return t < L - 0.05
			end, L)
			S.anim(0.35, function(a)
				st.y = 6 * (1 - S.ease.out(a))
			end)
			S.say(bulb, "UN GOCCIO DI VANIGLIA?", cC, 0.9)
			S.warn(P, 4.5, 1.3, c)
			-- una strizzata: la pompetta si schiaccia e una goccia cade fino a terra
			local function drip(size, lvl, fall, done)
				S.anim(0.18, function(a)
					st.sq = math.sin(a * math.pi)
					st.lvl = st.lvl + (lvl - st.lvl) * a
				end)
				local from = T - UP * 3
				local d = S.part({ shape = "Ball", size = Vector3.new(size, size * 1.2, size), color = GOLD, transp = 0.1, cf = CFrame.new(from), life = fall + 0.4 })
				S.anim(fall, function(a)
					d.CFrame = CFrame.new(from:Lerp(P + UP * 2, a * a))
				end, function()
					S.fade(d, 0.15)
					if u.alive then
						done()
					end
				end)
			end
			S.seq({
				{ 0.45, function()
					drip(0.8, 0.8, 0.4, function()
						S.say(P + UP * 5, "PLIC...", GOLD, 0.5)
						S.hit(u, P, 4.5, 2 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = bag })
					end)
				end },
				{ 0.95, function()
					drip(1, 0.6, 0.4, function()
						S.say(P + UP * 5, "PLOC...", GOLD, 0.5)
						S.show("glyphs", P + UP * 3, { tx = "z", c = cC, n = 4, mode = "rise", dur = 0.6 })
						S.hit(u, P, 4.5, 2 * k, { knock = 0, slow = 0.8, fx = item.fx, bag = bag })
					end)
				end },
				{ 1.4, function()
					S.say(bulb, "E ORA... TUTTA!", cP, 0.6)
					S.warn(P, 5.5, 0.8, cC)
				end },
				{ 1.75, function()
					drip(2.6, 0.05, 0.45, function()
						S.show("label", P + UP * 6, { tx = "SPLOSH!", c = GOLD, size = 1.3 })
						S.show("smoke", P + UP, { c = cC, n = 8 })
						S.fx("pop", { c = GOLD, pos = P + UP, r = 5 })
						local _, list = S.hit(u, P, 5.5, 6 * k, { knock = 8, fx = item.fx, bag = bag })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "sleep", 1.3)
						end
						S.show("glyphs", P + UP * 3, { tx = "ZZZ", c = cC, n = 6, mode = "rise", dur = 1 })
					end)
				end },
				{ 2.7, function()
					S.fade(tube, 0.3)
					S.fade(juice, 0.3)
					S.fade(tip, 0.3)
					S.fade(bulb, 0.3)
				end },
			})
		end, "vaniglia")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			dropper(ps, item)
		end,
	}
end
