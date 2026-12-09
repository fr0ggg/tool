-- PALO (stella T, strike): i pali di recinzione che spuntano in fila restano. In piu' attorno al nemico
-- spuntano quattro PALI a quadrato, "TUNC! TUNC! TUNC! TUNC!", e tra un palo e l'altro scorrono le
-- traverse: "RECINTATO!" (il quadrato e' l'avviso), e lui resta chiuso dentro, rallentato. Poi dal lato
-- verso di te il CANCELLETTO cigola, "IIIIK...", e si spalanca di colpo verso l'interno spazzandolo fuori
-- dall'altra parte: "FUORI DAL RECINTO!". Il cancelletto torna al suo posto: "CLAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local DARKW = Color3.fromRGB(95, 65, 40)
	local HS = 3.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WOOD
				local cD = item.colors[2] or DARKW
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 80))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.5
				-- angoli: 1 = vicino/sinistra (cardine), 2 = vicino/destra, 3 = lontano/destra, 4 = lontano/sinistra
				local C = { P - d * HS - side * HS, P - d * HS + side * HS, P + d * HS + side * HS, P + d * HS - side * HS }
				local posts, rise = {}, { 0, 0, 0, 0 }
				for i = 1, 4 do
					posts[i] = S.part({ size = Vector3.new(0.8, 5, 0.8), color = cD, mat = "Wood", life = L })
				end
				-- traverse fisse sui tre lati lontani: (da, a) e altezza
				local rails = {}
				local sides = { { 2, 3 }, { 3, 4 }, { 4, 1 } }
				for s = 1, 3 do
					for h = 1, 2 do
						rails[#rails + 1] = { part = S.part({ size = Vector3.new(0.3, 0.5, 7), color = cW, mat = "WoodPlanks", life = L }), a = sides[s][1], b = sides[s][2], y = h * 1.7 }
					end
				end
				local gate = {}
				for h = 1, 2 do
					gate[h] = S.part({ size = Vector3.new(0.3, 0.5, 7), color = cW, mat = "WoodPlanks", life = L })
				end
				local brace = S.part({ size = Vector3.new(0.3, 0.4, 7.4), color = cD, mat = "WoodPlanks", life = L })
				local st = { slide = 0, th = 0, sink = 0 }
				S.loop(function()
					if not posts[1].Parent then
						return false
					end
					local low = -5 * st.sink
					for i = 1, 4 do
						posts[i].CFrame = CFrame.new(C[i] + UP * (2.5 - 5 * (1 - rise[i]) + low))
					end
					for i = 1, #rails do
						local r = rails[i]
						local a, b = C[r.a], C[r.b]
						local m = (a + b) / 2
						local out = G.flatDir(P, m) * (6 * (1 - st.slide))
						local p = m + out + UP * (r.y + low)
						r.part.CFrame = CFrame.lookAt(p, p + (b - a).Unit)
					end
					local gd = side * math.cos(st.th) + d * math.sin(st.th)
					for h = 1, 2 do
						local p = C[1] + gd * HS + UP * (h * 1.7 + low)
						gate[h].CFrame = CFrame.lookAt(p, p + gd)
					end
					local bp = C[1] + gd * HS + UP * (2.55 + low)
					brace.CFrame = CFrame.lookAt(bp, bp + gd) * CFrame.Angles(0.25, 0, 0)
					return S.alive(rec)
				end, L)
				S.warn(P, 3.6, 0.95, c)
				for i = 1, 4 do
					G.after(0.12 * (i - 1), function()
						S.anim(0.18, function(a)
							rise[i] = S.ease.back(a)
						end)
						S.fx("uproot", { pos = C[i], r = 1 })
					end, "palo su")
				end
				S.show("label", P + UP * 6, { tx = "TUNC! TUNC! TUNC! TUNC!", c = cW, size = 0.9 })
				S.seq({
					{ 0.6, function()
						S.anim(0.3, function(a)
							st.slide = S.ease.out(a)
						end)
					end },
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "RECINTATO!", c = cD, size = 1.1 })
						S.hit(u, P, 3.6, 4 * k, { knock = 0, slow = 1.6, bag = rec })
					end },
					{ 1.2, function()
						S.say(C[1] + side * HS + UP * 4, "IIIIK...", cW, 0.7)
						S.warn(P, 3.6, 0.8, c)
						S.anim(0.6, function(a)
							st.th = -0.15 * a
						end)
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.22, function(a)
							st.th = -0.15 + 2.05 * S.ease.out(a)
						end)
						S.show("label", P + UP * 7, { tx = "FUORI DAL RECINTO!", c = cW, size = 1.3 })
						S.hit(u, P - d * 3, 5.5, 9 * k, { knock = 30, up = 14, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						local t0 = st.th
						S.anim(0.25, function(a)
							st.th = t0 * (1 - a * a)
						end, function()
							S.say(C[1] + side * HS + UP * 4, "CLAC!", cD, 0.5)
						end)
					end },
					{ 3.0, function()
						S.anim(0.4, function(a)
							st.sink = a
						end)
					end },
				})
			end, "palo")
		end,
	}
end
