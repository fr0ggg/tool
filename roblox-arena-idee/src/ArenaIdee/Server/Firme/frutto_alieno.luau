-- FRUTTO ALIENO (stella L, buff): curi e salti di piu', come sempre. Ma un secondo frutto non ci sta a
-- farsi mangiare: gli spuntano due antenne e due zampette, "NO! NON ME! MANGIA LUI!", e salta via a
-- balzi verso il nemico. Gli atterra in testa due volte (ogni volta il cerchio avvisa) con una scossa
-- frizzante, "BOING-ZAP!", e alla fine scoppia in scintille rosa: "SAPEVO DI FRAGOLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(170, 70, 255)
	local BLUE = Color3.fromRGB(70, 150, 255)
	local PINK = Color3.fromRGB(255, 120, 170)

	local function escape(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cV = item.colors[1] or VIOLET
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local L = 3.3
		local fruit = S.part({ shape = "Ball", size = Vector3.new(2, 2.2, 2), color = cV, mat = "Glass", life = L })
		local ants, legs = {}, {}
		for i = 1, 2 do
			ants[i] = S.part({ size = Vector3.new(0.15, 1.2, 0.15), color = cB, life = L })
			ants[i + 2] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = cB, neon = true, life = L })
			legs[i] = S.part({ size = Vector3.new(0.25, 1, 0.25), color = cB, life = L })
		end
		local st = { pos = G.pos(u) + S.dir(u, ps.aim) * 2.5 + UP * 1.5, sq = 0, look = S.dir(u, ps.aim) }
		S.loop(function(dt, t)
			if not fruit.Parent then
				return false
			end
			local s = 1 - st.sq * 0.3
			local cf = S.face(st.pos, st.look)
			fruit.Size = Vector3.new(2 * (2 - s), 2.2 * s, 2 * (2 - s))
			fruit.CFrame = cf
			for i = 1, 2 do
				local side = (i == 1) and -0.45 or 0.45
				local wig = math.sin(t * 14 + i) * 0.25
				ants[i].CFrame = cf * CFrame.new(side, 1.5 * s, 0) * CFrame.Angles(0, 0, side + wig)
				ants[i + 2].CFrame = cf * CFrame.new(side * 1.8 + wig, 2.1 * s, 0)
				legs[i].CFrame = cf * CFrame.new(side * 1.2, -1.4 * s, 0) * CFrame.Angles(math.sin(t * 20) * 0.4 * (i == 1 and 1 or -1), 0, 0)
			end
			return t < L
		end, L)
		S.say(fruit, "NO! NON ME! MANGIA LUI!", cV, 1)
		local function hop(to, time, done)
			local from = st.pos
			st.look = G.flatDir(from, to).Magnitude > 0.1 and G.flatDir(from, to) or st.look
			S.anim(time, function(a)
				st.sq = a < 0.15 and (1 - a / 0.15) or 0
				st.pos = from:Lerp(to, a) + UP * 6 * 4 * a * (1 - a)
			end, done)
		end
		G.after(0.3, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + st.look * 14))
			local mid = st.pos:Lerp(P + UP * 1.5, 0.5)
			S.warn(P, 3.5, 1.1, c)
			hop(mid, 0.4, function()
				hop(P + UP * 6, 0.45, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 9, { tx = "BOING-ZAP!", c = cB, size = 1.1 })
					S.fx("bolt", { c = cB, from = P + UP * 6, to = P })
					S.hit(u, P, 3.5, 6 * k, { knock = 4, stun = 0.5, fx = item.fx, bag = bag })
					S.warn(P, 4, 0.6, c)
					hop(P + UP * 6.5, 0.6, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 9, { tx = "SAPEVO DI FRAGOLA!", c = PINK, size = 1.1 })
						S.show("sparkle", P + UP * 5, { c = PINK, n = 14 })
						S.fx("pop", { c = PINK, pos = st.pos, r = 3 })
						S.hit(u, P, 4, 8 * k, { knock = 22, up = 10, fx = item.fx, bag = bag })
						fruit:Destroy()
						for i = 1, 4 do
							ants[i]:Destroy()
						end
						legs[1]:Destroy()
						legs[2]:Destroy()
					end)
				end)
			end)
		end, "frutto_alieno")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			escape(ps, item)
		end,
	}
end
