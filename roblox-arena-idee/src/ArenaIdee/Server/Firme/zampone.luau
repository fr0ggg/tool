-- ZAMPONE (stella R, melee): le botte normali restano. Al primo colpo e poi ogni quattro sopra il nemico
-- parte il conto alla rovescia di capodanno, "3... 2... 1...", mentre gli piove attorno una pioggia di
-- LENTICCHIE che rotolano come biglie e lo rallentano (il cerchio e' l'avviso). Allo scoccare della
-- mezzanotte uno zampone gigante cala giu' di piatto, "ZAMPATA!": le lenticchie saltano in aria come
-- popcorn tra i coriandoli, "BUON ANNO!". Poi rimbalza e fa un'ultima zampata: "E UNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LENTIL = Color3.fromRGB(150, 100, 50)
	local GOLD = Color3.fromRGB(255, 210, 70)
	local N = 8

	local function midnight(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 30)
		if not e then
			return
		end
		w.zpT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or Color3.fromRGB(240, 150, 160)
		local cD = item.colors[2] or Color3.fromRGB(140, 40, 50)
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local L = 3
		S.show("count", P + UP * 6, { n = 3, dur = 1.8, tx = "BUON ANNO!", c = GOLD, c2 = cP, size = 1.2 })
		S.warn(P, 4.5, 1.35, c)
		S.say(P + UP * 4, "LENTICCHIE!", LENTIL, 0.6)
		-- le lenticchie che piovono e restano a terra
		local beans = {}
		for i = 1, N do
			local a = i * 2 * math.pi / N + math.random() * 0.5
			local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * (1.2 + math.random() * 3) + UP * 0.15
			beans[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 0.7, 0.7), color = LENTIL, life = L, cf = CFrame.new(to + UP * 14) })
			G.after(i * 0.05, function()
				if beans[i].Parent then
					S.fly(beans[i], to + UP * 14, to, 0.35, 0, nil, 2)
				end
			end, "zampone lenticchia")
		end
		-- lo zampone gigante: corpo rosa e zoccolo scuro
		local body = S.part({ shape = "Cylinder", size = Vector3.new(6, 2.6, 2.6), color = cP, life = L, cf = CFrame.new(P - UP * 30) })
		local hoof = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2.9, 2.9), color = cD, life = L, cf = CFrame.new(P - UP * 30) })
		local st = { pos = P + UP * 22 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local f = CFrame.new(st.pos) * CFrame.Angles(0, 0, math.pi / 2)
			body.CFrame = f * CFrame.new(3.6, 0, 0)
			hoof.CFrame = f * CFrame.new(0.4, 0, 0)
			return u.alive
		end, L)
		S.anim(0.5, function(a)
			st.pos = P + UP * (22 - 10 * S.ease.out(a))
		end)
		local function stomp(T, word, dmg, opts, after)
			local p0 = st.pos
			S.anim(0.15, function(a)
				st.pos = p0:Lerp(T + UP * 0.6, a * a)
			end, function()
				if not u.alive then
					return
				end
				S.shake(T, 0.5)
				S.fx("thud", { pos = T, r = 4 })
				S.show("label", T + UP * 7, { tx = word, c = cP, size = 1.3 })
				S.hit(u, T, 3.6, dmg, opts)
				if after then
					after()
				end
			end)
		end
		local T2 = P
		S.seq({
			{ 0.6, function()
				if u.alive then
					S.hit(u, P, 4.5, 2 * k, { slow = 1.4, fx = item.fx, bag = bag })
				end
			end },
			{ 1.2, function()
				stomp(P, "ZAMPATA!", 9 * k, { knock = 10, stun = 0.4, fx = item.fx, bag = bag }, function()
					S.show("confetti", P + UP * 4, { c = GOLD, c2 = cP, n = 16 })
					for i = 1, N do
						local b = beans[i]
						if b.Parent then
							S.fly(b, b.Position, b.Position + Vector3.new(math.random() * 4 - 2, 0, math.random() * 4 - 2), 0.6, 4 + math.random() * 3, function()
								S.fade(b, 0.4)
							end, 3)
						end
					end
				end)
			end },
			{ 1.4, function()
				if e and e.alive then
					T2 = S.ground(G.pos(e))
				end
				S.warn(T2, 3.6, 0.7, c)
				local p0 = st.pos
				S.anim(0.4, function(a)
					st.pos = p0:Lerp(T2 + UP * 9, S.ease.out(a))
				end)
			end },
			{ 2.0, function()
				stomp(T2, "E UNO!", 5 * k, { knock = 16, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.45, function()
				S.fade(body, 0.4)
				S.fade(hoof, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.zpT or 0) then
				return
			end
			midnight(ps, item, w)
		end,
	}
end
