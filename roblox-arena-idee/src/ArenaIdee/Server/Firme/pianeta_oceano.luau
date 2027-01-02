-- PIANETA OCEANO (stella L, strike): l'oceano alieno si rovescia sull'arena come sempre. In piu' sopra
-- il campo resta sospeso il pianetino d'acqua, e dal suo mare saltano fuori i PESCI VOLANTI ALIENI, con
-- tre occhi e le pinne come ali: "PESCI IN ARRIVO!". Uno dopo l'altro tuffano ad arco sul nemico (il
-- cerchio avvisa dove cadono), "SPLASH!", e per ultimo arriva il pescione: "SPLASHONE!", che fa volare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(40, 140, 220)
	local FOAM = Color3.fromRGB(230, 250, 255)
	local FISH = { Color3.fromRGB(120, 230, 200), Color3.fromRGB(250, 170, 60), Color3.fromRGB(200, 120, 250) }
	local EYE = Color3.fromRGB(255, 255, 120)

	local function makeFish(sc, col, L)
		local parts = {
			{ S.part({ shape = "Ball", size = Vector3.new(1.3, 1.2, 2.4) * sc, color = col, mat = "SmoothPlastic", life = L }), CFrame.new() },
			{ S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.3, 1.1) * sc, color = col, life = L }), CFrame.new(0, 0, 1.5 * sc) },
			{ S.part({ size = Vector3.new(2.6, 0.12, 0.8) * sc, color = FOAM, transp = 0.3, life = L }), CFrame.new(0, 0.2 * sc, -0.1 * sc) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35) * sc, color = EYE, neon = true, life = L }), CFrame.new(-0.35 * sc, 0.5 * sc, -0.8 * sc) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35) * sc, color = EYE, neon = true, life = L }), CFrame.new(0.35 * sc, 0.5 * sc, -0.8 * sc) },
			{ S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4) * sc, color = EYE, neon = true, life = L }), CFrame.new(0, 0.62 * sc, -0.5 * sc) },
		}
		local function put(cf)
			for i = 1, #parts do
				if parts[i][1].Parent then
					parts[i][1].CFrame = cf * parts[i][2]
				end
			end
		end
		local function fade()
			for i = 1, #parts do
				S.fade(parts[i][1], 0.3)
			end
		end
		return put, fade
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SEA
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(60, 220, 210))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local Pp = (G.pos(u) + E) / 2 + UP * 14
				local planet = S.part({ shape = "Ball", size = Vector3.new(6, 6, 6), color = cS, mat = "Glass", transp = 0.15, life = 3.4 })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 7.2, 7.2), color = FOAM, transp = 0.4, life = 3.4 })
				S.loop(function(dt, t)
					if not planet.Parent then
						return false
					end
					local cf = CFrame.new(Pp + UP * math.sin(t * 2) * 0.5) * CFrame.Angles(0, t * 1.5, 0.3)
					planet.CFrame = cf
					band.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(math.sin(t * 6) * 0.1, 0, 0)
					return true
				end, 3.4)
				S.anim(0.35, function(a)
					local g = math.max(0.1, S.ease.back(a))
					planet.Size = Vector3.new(6, 6, 6) * g
					band.Size = Vector3.new(0.4, 7.2 * g, 7.2 * g)
				end)
				S.say(planet, "PESCI IN ARRIVO!", c, 0.9)
				for i = 1, 3 do
					local big = (i == 3)
					G.after(0.3 + (i - 1) * 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local T = S.ground(e and e.alive and G.pos(e) or E)
						local R = big and 4 or 2.8
						S.warn(T, R, 0.6, c)
						local put, fade = makeFish(big and 2 or 1, FISH[i], 1.6)
						local from = Pp
						local last = from
						S.fx("pop", { c = FOAM, pos = Pp, r = 2 })
						S.anim(0.6, function(a)
							local p = from:Lerp(T + UP, a) + UP * (7 * 4 * a * (1 - a))
							local v = p - last
							if v.Magnitude > 0.01 then
								put(CFrame.lookAt(p, p + v))
							end
							last = p
						end, function()
							G.after(0.4, fade, "pesce via")
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", T + UP * 6, { tx = big and "SPLASHONE!" or "SPLASH!", c = FOAM, size = big and 1.4 or 0.9 })
							S.fx("geyser", { c = cS, pos = T, r = R })
							S.hit(u, T, R, (big and 7 or 3) * k, { knock = big and 16 or 10, up = big and 18 or nil, fx = item.fx, bag = rec })
						end)
					end, "pianeta_oceano pesce")
				end
				G.after(2.8, function()
					S.fade(planet, 0.5)
					S.fade(band, 0.5)
				end, "pianeta_oceano via")
			end, "pianeta_oceano")
		end,
	}
end
