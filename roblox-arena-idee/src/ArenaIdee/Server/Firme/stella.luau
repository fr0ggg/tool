-- STELLA (stella C, potere): oltre a brillare (l'armatura normale), una stellina esce da te e ti gira
-- intorno come un satellite: prima si accende la sua orbita per terra (l'avviso), poi chi ci entra
-- prende una botta luminosa "DING!". Dopo qualche giro la stella si ferma sopra la tua testa, punta il
-- nemico piu' vicino (cerchio dorato sotto di lui) e ci si tuffa: scoppia in una pioggia di stelline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 220, 70)

	local function satellite(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, (item.colors and item.colors[1]) or GOLD)
		local bag = { item = item }
		local r = 4.5 * math.max(1, math.sqrt(item.size or 1))
		local star = S.model(item, { height = 1.6 })
		for _, d in ipairs(star:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
			end
		end
		S.say(u.model, "BRILLA!", GOLD, 0.8)
		S.warn(S.ground(G.pos(u)), r, 0.6, c)
		local last = {}
		local dead = false
		S.anim(4, function(a)
			if dead then
				return
			end
			if not (u.alive and u.root and star.Parent) then
				dead = true
				S.remove(star)
				return
			end
			local tt = a * 4
			local ang = tt * 5
			local p = G.pos(u) + Vector3.new(math.cos(ang) * r, 1.5 + math.sin(tt * 3) * 0.5, math.sin(ang) * r)
			S.place(star, CFrame.new(p) * CFrame.Angles(0, -ang * 2, 0))
			if tt > 0.6 then
				for _, e in ipairs(G.targets(u.team, p, 2.2)) do
					local o = e.u
					if G.now() - (last[o] or -9) > 0.8 then
						last[o] = G.now()
						S.hitOne(u, o, 3 * k, { knock = 18, fx = item.fx, bag = bag })
						S.show("label", p + UP * 2, { tx = "DING!", c = c, size = 0.6 })
						S.fx("pop", { pos = p, r = 1.2, c = c })
					end
				end
			end
		end, function()
			if dead or not (u.alive and star.Parent) then
				S.remove(star)
				return
			end
			-- tuffo finale sul nemico piu' vicino
			local t = S.enemy(u, 35)
			local land = S.ground(t and G.pos(t) or S.front(u, 10))
			local from = G.pos(u) + UP * 5
			S.place(star, CFrame.new(from))
			S.show("sparkle", from, { c = c, n = 10 })
			S.warn(land, 4.5, 0.7, c)
			S.seq({
				{ 0.4, function()
					if not star.Parent then
						return
					end
					S.fly(star, from, land + UP, 0.3, 3, function()
						S.remove(star)
						if u.alive then
							S.boom(u, land + UP * 1.5, 4.5, 10 * k, { fx = item.fx, knock = 40, c = c, bag = bag })
							S.show("glyphs", land + UP, { tx = "*", c = c, mode = "burst", n = 14 })
							S.show("confetti", land + UP * 2, { c = c, c2 = Color3.new(1, 1, 1), n = 20 })
						end
					end, 2)
				end },
			})
		end)
	end

	return {
		route = "power",
		onUse = function(ps, item)
			satellite(ps, item)
		end,
	}
end
