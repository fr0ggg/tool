-- SEME (stella J, trap): i semi nascosti che sbocciano in spine restano. In piu' un semino salta ai piedi
-- del nemico e vive tutte le QUATTRO STAGIONI in tre secondi: "PRIMAVERA!" spunta il germoglio che si
-- piega sopra di lui (cerchio verde); "ESTATE!" sboccia e il frutto maturo gli cade in testa, "TONF!";
-- "AUTUNNO!" piovono le foglie (cerchio grande); "INVERNO!" uno sbuffo di neve lo lascia mezzo gelato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEM = Color3.fromRGB(90, 170, 60)
	local SEED = Color3.fromRGB(210, 180, 120)
	local FRUIT = Color3.fromRGB(240, 90, 60)
	local AUT = Color3.fromRGB(230, 140, 40)
	local SNOW = Color3.fromRGB(235, 245, 255)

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
			local stemC = item.colors[2] or STEM
			local c = G.fxColor(item.fx, stemC)
			local st = {}
			S.seq({
				-- il semino salta dal giocatore ai piedi del nemico
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 60)
					local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
					local d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					st.P, st.d = P, d
					st.root = P - d * 3
					local seed = S.part({ shape = "Ball", size = Vector3.new(0.8, 1, 0.8), color = item.colors[1] or SEED, mat = "Wood", life = 0.5 })
					S.fly(seed, G.pos(u) + UP * 2, st.root + UP * 0.4, 0.3, 4)
					S.warn(P, 3.5, 1.2, c)
				end },
				-- PRIMAVERA: il germoglio cresce e si piega sopra il nemico, col bocciolo
				{ 0.5, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					S.show("label", st.root + UP * 4, { tx = "PRIMAVERA!", c = stemC, size = 1 })
					local R, top = st.root, st.P + UP * 8
					local stem = S.part({ size = Vector3.new(0.5, 0.5, 0.5), color = stemC, mat = "Grass", life = 3 })
					local bud = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.4, 1.2), color = stemC, life = 1.2 })
					st.stem, st.top = stem, top
					S.anim(0.7, function(a)
						local s = S.ease.back(a)
						local tip = R:Lerp(top, s) + UP * (2 * math.sin(a * math.pi))
						if stem.Parent then
							stem.Size = Vector3.new(0.5, 0.5, math.max(0.2, (tip - R).Magnitude))
							stem.CFrame = CFrame.lookAt((R + tip) / 2, tip)
						end
						if bud.Parent then
							bud.CFrame = CFrame.new(tip)
						end
					end, function()
						S.remove(bud)
					end)
				end },
				-- ESTATE: sboccia il fiore e il frutto gonfio cade
				{ 1.3, function()
					if not (S.alive(rec) and u.alive and st.top) then
						return
					end
					S.show("label", st.top + UP * 3, { tx = "ESTATE!", c = Color3.fromRGB(255, 220, 60), size = 1 })
					for i = 1, 5 do
						local a = i * 2 * math.pi / 5
						local off = Vector3.new(math.cos(a), 0, math.sin(a)) * 1.1
						S.part({ shape = "Ball", size = Vector3.new(1.3, 0.3, 1.3), color = item.colors[3] or Color3.fromRGB(255, 200, 230), life = 1.6, cf = CFrame.new(st.top + off + UP * 0.3) })
					end
					local fruit = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = FRUIT, life = 1.2, cf = CFrame.new(st.top - UP * 1.2) })
					S.fly(fruit, st.top - UP * 1.2, st.P + UP * 1, 0.25, 0, function()
						S.remove(fruit)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", st.P + UP * 5, { tx = "TONF!", c = FRUIT, size = 1.2 })
						S.fx("pop", { c = FRUIT, pos = st.P + UP, r = 3 })
						S.hit(u, st.P, 3.5, 8 * k, { knock = 8, stun = 0.4, fx = item.fx, bag = rec })
					end)
					S.warn(st.P, 5.5, 0.7, AUT)
				end },
				-- AUTUNNO: piovono le foglie
				{ 1.75, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					S.show("label", st.top + UP * 3, { tx = "AUTUNNO!", c = AUT, size = 1 })
					if st.stem and st.stem.Parent then
						st.stem.Color = AUT
					end
					for i = 1, 6 do
						local q = st.P + Vector3.new(math.cos(i * 1.7), 0, math.sin(i * 1.7)) * (1 + i % 3 * 1.5)
						local lf = S.part({ size = Vector3.new(0.8, 0.1, 0.6), color = (i % 2 == 0) and AUT or FRUIT, life = 1.2 })
						S.fly(lf, q + UP * 8, q + UP * 0.2, 0.6, 0, nil, 2)
					end
				end },
				-- INVERNO: sbuffo di neve
				{ 2.5, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					S.show("label", st.P + UP * 6, { tx = "INVERNO!", c = SNOW, size = 1.1 })
					S.show("smoke", st.P + UP, { c = SNOW, n = 10, r = 5 })
					S.fx("nova", { c = SNOW, pos = st.P, r = 5.5 })
					S.hit(u, st.P, 5.5, 5 * k, { knock = 6, slow = 2, fx = item.fx, bag = rec })
					if st.stem then
						S.fade(st.stem, 0.6)
					end
				end },
			})
		end,
	}
end
