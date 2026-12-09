-- BOCCAGLIO (stella I, potenziamento): ti immergi e sparisci come sempre. Ma accanto al nemico, dal prato,
-- spunta un boccaglio giallo con la maschera che si guarda in giro ("?"). Sopra parte il conto
-- dell'APNEA "3... 2... 1..." e il boccaglio risucchia aria (cerchio azzurro = avviso), poi "PUAAAH!":
-- soffia fuori tutta l'acqua in un getto che spara in aria chi ci sta sopra, e torna giu' sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 215, 40)
	local BLUE = Color3.fromRGB(40, 110, 220)
	local WATER = Color3.fromRGB(90, 190, 245)
	local GLASS = Color3.fromRGB(200, 235, 255)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, WATER)
		local tube = item.colors[1] or YEL
		-- dove sparisci resta solo un cerchio di bolle
		S.show("ring", S.ground(G.pos(u)) + UP * 0.3, { c = WATER, r = 3, dur = 0.6 })
		S.show("props", G.pos(u), { mode = "ball", c = GLASS, n = 6, size = 0.4 })
		local P, B
		local st = { up = 0, look = 0 }
		local parts = {}
		local function put()
			if not (B and parts[1] and parts[1].Parent) then
				return
			end
			local base = CFrame.new(B + UP * (-4.5 + 4.5 * st.up)) * CFrame.Angles(0, st.look, 0)
			parts[1].CFrame = base * CFrame.new(0, 3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			parts[2].CFrame = base * CFrame.new(0, 6, 0.4) * CFrame.Angles(0, math.rad(90), 0)
			parts[3].CFrame = base * CFrame.new(0, 3.2, -0.9)
			parts[4].CFrame = base * CFrame.new(-0.45, 3.4, -1.2)
			parts[5].CFrame = base * CFrame.new(0.45, 3.4, -1.2)
		end
		S.seq({
			{ 0.3, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				B = S.ground(P + Vector3.new(-d.Z, 0, d.X) * 2.5)
				parts[1] = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.5, 0.5), color = tube, life = 3 })
				parts[2] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.9, 0.9), color = tube, neon = true, life = 3 })
				parts[3] = S.part({ size = Vector3.new(1.8, 1, 0.4), color = item.colors[2] or BLUE, life = 3 })
				parts[4] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = GLASS, mat = "Glass", transp = 0.3, life = 3 })
				parts[5] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = GLASS, mat = "Glass", transp = 0.3, life = 3 })
				S.fx("uproot", { pos = B, r = 1.5 })
				S.anim(0.3, function(a)
					st.up = S.ease.back(a)
					put()
				end)
				S.say(B + UP * 7, "?", GLASS, 0.6)
				-- la maschera si guarda in giro
				S.loop(function(dt, t)
					if not (parts[1].Parent and u.alive) then
						return false
					end
					if t > 0.3 then
						st.look = math.sin(t * 4) * 0.8
						put()
					end
					return t < 2.6
				end, 2.7)
			end },
			-- APNEA: conto alla rovescia e risucchio
			{ 0.7, function()
				if not (P and u.alive) then
					return
				end
				S.show("count", B + UP * 5, { n = 3, tx = "PUAAAH!", c = c, c2 = YEL, dur = 1.6 })
				S.say(B + UP * 8, "APNEA...", c, 0.8)
			end },
			{ 1.3, function()
				if not (P and u.alive) then
					return
				end
				S.warn(P, 3.5, 1, c)
				S.show("ring", P + UP * 0.3, { c = c, r = 3.5, dur = 1 })
				S.show("smoke", B + UP * 6, { c = GLASS, n = 4 })
			end },
			-- PUAAAH: il getto d'acqua
			{ 2.3, function()
				if not (P and u.alive) then
					return
				end
				S.fx("geyser", { c = c, pos = P, r = 3.5 })
				S.show("label", P + UP * 7, { tx = "PUAAAH!", c = c, size = 1.4 })
				S.show("props", P + UP * 2, { mode = "ball", c = c, c2 = GLASS, n = 12, size = 0.5 })
				S.hit(u, P, 3.5, 9 * k, { knock = 8, up = 40, fx = item.fx, bag = bag })
			end },
			-- torna sotto terra
			{ 2.6, function()
				if parts[1] and parts[1].Parent then
					S.anim(0.35, function(a)
						st.up = 1 - a
						put()
					end)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
