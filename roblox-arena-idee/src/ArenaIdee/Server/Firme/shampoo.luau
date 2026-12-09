-- SHAMPOO (stella G, bomba): il flacone vola accanto al nemico e segue alla lettera le ISTRUZIONI PER
-- L'USO, scritte una alla volta: "1. APPLICA" (gli spruzza in testa una corona di schiuma, cerchio
-- d'avviso), "2. MASSAGGIA" (la schiuma gira vorticosa: "SCRUB SCRUB!", brucia negli occhi e rallenta),
-- "3. RISCIACQUA" (spunta un soffione e giu' acqua a secchiate) e infine "4. RIPETI!": un'ultima
-- spruzzata di schiuma prima che il flacone, vuoto, si accasci.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(245, 250, 255)
	local WATER = Color3.fromRGB(90, 170, 255)
	local NF = 5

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
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(150, 230, 150))
			local R = 5 * math.clamp(item.size or 1, 0.8, 1.5)
			local bottle = S.model(item, { height = 2.5 })
			S.remove(bottle, 4)
			S.place(bottle, CFrame.new(G.pos(u) + UP * 2))
			local P, foam, spin = nil, {}, 0
			local function step(tx, col)
				if P then
					S.show("label", P + UP * 8, { tx = tx, c = col or c, size = 0.9 })
				end
			end
			local function ok()
				return P and u.alive and S.alive(rec)
			end
			-- la corona di schiuma gira attorno alla testa
			S.loop(function(dt, t)
				if not P then
					return t < 1
				end
				for i = 1, NF do
					local f = foam[i]
					if f and f.Parent then
						local ang = spin + i * math.pi * 2 / NF
						f.CFrame = CFrame.new(P + UP * 4.6 + Vector3.new(math.cos(ang), math.sin(t * 6 + i) * 0.15, math.sin(ang)) * 1.1)
					end
				end
				return t < 3.6
			end, 3.7)
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (spot or S.front(u, 14)))
					local land = P - G.flatDir(G.pos(u), P) * 3
					S.fly(bottle, G.pos(u) + UP * 2, land + UP * 1.3, 0.35, 5, nil, 1)
					S.warn(P, R, 0.8, c)
					step("1. APPLICA")
					for i = 1, NF do
						foam[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = FOAM, mat = "SmoothPlastic", life = 3.8 })
						foam[i].CFrame = CFrame.new(land + UP * 2)
					end
					S.say(bottle, "SPLORT!", c, 0.6)
				end },
				{ 1.0, function()
					if not ok() then
						return
					end
					step("2. MASSAGGIA")
					S.say(P + UP * 6, "SCRUB SCRUB!", FOAM, 0.8)
					S.anim(0.6, function(a)
						spin = spin + 0.5
					end)
					S.show("sparkle", P + UP * 4, { c = FOAM, n = 8 })
					S.hit(u, P, R, 5 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = rec })
				end },
				{ 1.5, function()
					if not ok() then
						return
					end
					step("3. RISCIACQUA", WATER)
					S.warn(P, R, 0.6, WATER)
					local head = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3.4, 3.4), cf = CFrame.new(P + UP * 11) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(200, 205, 215), mat = "Metal", life = 1.6 })
					S.fade(head, 1.5)
				end },
				{ 2.1, function()
					if not ok() then
						return
					end
					S.fx("geyser", { c = WATER, pos = P, r = R })
					S.show("glyphs", P + UP * 10, { tx = "|", c = WATER, n = 10, mode = "rain", dur = 0.6 })
					S.hit(u, P, R, 8 * k, { knock = 25, fx = item.fx, bag = rec })
					for i = 1, NF do
						if foam[i] then
							S.fade(foam[i], 0.3)
						end
					end
				end },
				{ 2.4, function()
					if not ok() then
						return
					end
					step("4. RIPETI!")
					S.warn(P, R * 0.8, 0.6, c)
					S.say(bottle, "ANCORA!", c, 0.6)
				end },
				{ 3.0, function()
					if not ok() then
						return
					end
					S.fx("pop", { c = FOAM, pos = P + UP * 3, r = R * 0.8 })
					S.fx("cloud", { c = FOAM, pos = P, r = R * 0.8, time = 0.8 })
					S.hit(u, P, R * 0.8, 4 * k, { knock = 10, slow = 1, fx = item.fx, bag = rec })
					S.say(bottle, "VUOTO...", c, 0.8)
					S.fade(bottle, 0.6)
				end },
			})
		end,
	}
end
