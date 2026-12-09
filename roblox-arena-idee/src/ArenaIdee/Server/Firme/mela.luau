-- MELA (stella C, potere): la cura normale resta. Poi lanci la mela in alto ("OPLA'!"): sale girando
-- e sparisce in cielo, mentre sotto il nemico vicino un cerchio rosso lo segue. La mela cade dritta
-- sulla sua testa: TOC! resta un attimo stordito e sopra di lui si accende una lampadina che
-- lampeggia ("DING!"), con le stelline che gli girano attorno. La mela rimbalza e torna in mano
-- a te: tre morsi ("GNAM!"), la mela si rimpicciolisce a ogni morso e ti cura ancora un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)
	local LEAF = Color3.fromRGB(90, 170, 60)
	local BULB = Color3.fromRGB(255, 235, 120)

	local function toss(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or RED
		local apple = S.prop("food_round", "apple", { c1, item.colors[2] or LEAF }, 1.4)
		local hand = G.pos(u) + UP * 2
		local sky = hand + UP * 26
		S.place(apple, CFrame.new(hand))
		S.say(u.model, "OPLA'!", c1, 0.8)
		S.fly(apple, hand, sky, 0.6, 0, nil, 2)

		local o = S.enemy(u, 30)
		local target = o
		S.seq({
			-- avviso: il cerchio segue il nemico
			{ 0.6, function()
				if target and target.alive then
					S.warn(S.ground(G.pos(target)), 2.5, 0.8, c1)
					S.show("spot", S.ground(G.pos(target)), { c = c1, r = 2, dur = 0.8 })
				end
			end },
			-- cade sulla testa
			{ 1.4, function()
				if not apple.Parent then
					return
				end
				local land
				if target and target.alive and u.alive then
					land = G.pos(target) + UP * ((target.height or 5) * 0.6 + 1)
				else
					land = S.front(u, 6) + UP * 0.7
					target = nil
				end
				S.fly(apple, land + UP * 26, land, 0.35, 0, function()
					if not apple.Parent then
						return
					end
					if target and target.alive and u.alive then
						local tp = G.pos(target)
						S.hitOne(u, target, 8 * k, { knock = 0, stun = 0.7, bag = bag })
						S.show("label", land + UP * 1.5, { tx = "TOC!", c = c1 })
						S.show("glyphs", tp + UP * 3, { tx = "*", c = BULB, n = 5, mode = "spin" })
						-- lampadina che si accende sopra la testa
						local bulb = S.prop("gadget", "bulb", { BULB, Color3.fromRGB(170, 170, 170) }, 1.6)
						local glow = S.part({ size = Vector3.new(1.4, 1.4, 1.4), shape = "Ball", color = BULB, neon = true, transp = 1, life = 2 })
						S.say(glow, "DING!", BULB, 1)
						S.anim(1.8, function(a)
							if not (bulb.Parent and target.alive) then
								return
							end
							local top = G.pos(target) + UP * ((target.height or 5) * 0.6 + 3.2 + S.ease.back(math.min(1, a * 3)) * 0.8)
							S.place(bulb, CFrame.new(top))
							glow.CFrame = CFrame.new(top + UP * 0.3)
							glow.Transparency = (math.floor(a * 9) % 2 == 0) and 0.35 or 0.85
						end, function()
							S.remove(bulb)
							S.remove(glow)
						end)
					else
						S.fx("thud", { pos = S.ground(land), r = 2 })
					end
					-- rimbalza e torna da te
					if u.alive and u.root then
						S.fly(apple, land, G.pos(u) + UP * 2.5, 0.7, 6, nil, 3)
					end
				end, 4)
			end },
		})
		-- tre morsi
		for b = 1, 3 do
			G.after(2.6 + (b - 1) * 0.45, function()
				if not (apple.Parent and u.alive and u.root) then
					return
				end
				local p = G.pos(u) + UP * 2.5 + u.root.CFrame.LookVector * 1.2
				S.place(apple, CFrame.new(p))
				pcall(function()
					apple:ScaleTo(1 - b * 0.28)
				end)
				S.say(u.model, "GNAM!", c1, 0.4)
				S.show("props", p, { c = Color3.fromRGB(250, 240, 200), n = 3, mode = "cube" })
				G.heal(u, 4, u)
				if b == 3 then
					S.fx("heal", { amt = 12, pos = G.pos(u) + UP * 2 })
					S.remove(apple)
				end
			end, "firma mela")
		end
		S.remove(apple, 4.5)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			toss(ps, item)
		end,
	}
end
