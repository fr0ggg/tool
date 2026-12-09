-- UNBOXING (stella F, bomba): "CIAO A TUTTI, OGGI SCARTIAMO...": il pacco con il puntino rosso della
-- diretta salta ai piedi del nemico, e sopra gira la ruota della rarita': COMUNE... RARO... EPICO...
-- LEGGENDARIO? Il cerchio d'avviso e' tanto piu' grande quanto e' rara la sorpresa. Poi il coperchio
-- salta, "BOOM!", e dal pacco schizzano fuori quattro giocattoli che scoppiano dove atterrano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TIERS = {
		{ tx = "COMUNE", c = Color3.fromRGB(190, 190, 190), r = 5.5, d = 5 },
		{ tx = "RARO", c = Color3.fromRGB(70, 150, 255), r = 6.5, d = 6 },
		{ tx = "EPICO", c = Color3.fromRGB(180, 90, 255), r = 7.5, d = 7 },
		{ tx = "LEGGENDARIO!", c = Color3.fromRGB(255, 200, 40), r = 9, d = 9 },
	}
	local TOYS = { { "toy", "duck" }, { "toy", "teddy" }, { "food_dish", "donut" }, { "toy", "dice" } }

	local function roll()
		local x = math.random(100)
		if x <= 35 then
			return 1
		elseif x <= 65 then
			return 2
		elseif x <= 87 then
			return 3
		end
		return 4
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local cols = item.colors or {}
			local o = S.ground(spot)
			local box = S.prop("box", "gift", { cols[1] or Color3.fromRGB(220, 40, 50), cols[2] or Color3.fromRGB(240, 190, 60) }, 2.4 * math.clamp(item.size or 1, 0.8, 1.6))
			S.remove(box, 4.5)
			S.place(box, S.face(o, dir))
			local h = S.height(box)
			local lid = S.lid(box, { size = Vector3.new(h * 1.05, 0.35, h * 1.05), color = cols[2] or Color3.fromRGB(240, 190, 60), hinge = Vector3.new(0, 0, h * 0.5) })
			S.say(box, "CIAO A TUTTI!", Color3.new(1, 1, 1), 0.9)
			S.show("label", o + UP * (h + 2), { tx = "● REC", c = Color3.fromRGB(255, 50, 50), size = 0.7 })
			local tier = roll()
			local T = TIERS[tier]
			local at = o + dir * 10
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 40)
					at = e and S.ground(G.pos(e)) or S.ground(o + dir * 10)
					S.fly(box, o, at, 0.45, 6)
				end },
				{ 0.7, function()
					if not S.alive(rec) then
						return
					end
					S.place(box, S.face(at, dir))
					S.warn(at, T.r, 1.1, T.c)
					S.shake(at, 0.4)
					-- la ruota della rarita': passa dai livelli e si ferma su quello uscito
					local steps = tier + 4
					for i = 1, steps do
						G.after((i - 1) * 0.9 / steps, function()
							local tt = TIERS[((i - 1) % 4) + 1]
							if i == steps then
								tt = T
							end
							S.show("label", at + UP * (h + 3), { tx = tt.tx, c = tt.c, size = (i == steps) and 1.3 or 0.7 })
						end, "unboxing ruota")
					end
					S.anim(1.1, function(a)
						if box.Parent then
							S.place(box, S.face(at, dir) * CFrame.Angles(0, 0, math.sin(a * 40) * 0.12 * a))
						end
					end)
				end },
				{ 1.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					lid:open(0.2, 150)
					S.show("label", at + UP * (h + 4), { tx = "BOOM!", c = T.c, size = 1.5 })
					if tier == 4 then
						S.show("firework", at, { c = T.c, n = 4 })
					end
					S.boom(u, at, T.r, T.d * k, { knock = 50, up = 18, fx = item.fx, c = T.c, bag = rec })
					for i = 1, 4 do
						local ang = i * math.pi / 2 + 0.6
						local land = S.ground(at + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (T.r * 0.7))
						local toy = S.prop(TOYS[i][1], TOYS[i][2], { T.c, cols[1] or T.c }, 1.2)
						S.remove(toy, 1.6)
						S.warn(land, 2.8, 0.6, T.c)
						S.fly(toy, at + UP * h, land, 0.6, 7, function()
							S.fx("pop", { pos = land, r = 3, c = T.c })
							S.hit(u, land, 2.8, 3 * k, { knock = 20, fx = item.fx, bag = rec })
							S.remove(toy)
						end, 2)
					end
				end },
				{ 3, function()
					if box.Parent then
						S.fade(box, 0.5)
					end
				end },
			})
		end,
	}
end
