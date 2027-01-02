-- ARCHEOPTERIGE (stella I, move): plani lontanissimo come sempre. In piu' perdi una manciata di PIUME
-- che volano fino al nemico e gli girano attorno scendendo a spirale (cerchio a terra): gli fanno il
-- solletico, "AH AH AH! BASTA!", e lui resta li' a ridere. Intanto il piccolo archeopterige si stacca da
-- te e plana su di lui con gli artigli delle ali in avanti: "ZAC!". Poi risale e sparisce tra le piume.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	local function feathers(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or Color3.fromRGB(40, 90, 50), item.colors[2] or Color3.fromRGB(110, 75, 45), item.colors[3] or Color3.fromRGB(30, 30, 30) }
		local c = G.fxColor(item.fx, Color3.fromRGB(140, 220, 120))
		S.say(u.model, "PIUME AL VENTO!", c, 0.8)
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local N = 5
		local fe = {}
		for i = 1, N do
			fe[i] = S.part({ size = Vector3.new(0.12, 0.5, 1.6), color = cols[(i % 3) + 1], mat = "Fabric", life = 2.6,
				cf = CFrame.new(u.root.Position + UP * 1.5) })
		end
		-- volano fino al nemico, poi scendono a spirale attorno a lui
		local from = u.root.Position + UP * 1.5
		S.loop(function(dt, t)
			if not fe[1].Parent then
				return false
			end
			for i = 1, N do
				local a = i * (2 * math.pi / N) + t * 5
				local p
				if t < 0.5 then
					local q = P + UP * 7
					p = from:Lerp(q, t / 0.5) + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.5
				else
					local y = math.max(1.2, 7 - (t - 0.5) * 7)
					p = P + UP * y + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.2
				end
				fe[i].CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(a), 0, math.cos(a))) * CFrame.Angles(math.sin(t * 9 + i) * 0.6, 0, 0)
			end
			return t < 2.4
		end, 2.6)
		S.warn(P, 3.6, 1.0, c)
		local bird
		S.seq({
			-- solletico
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SOLLETICO!", c = c, size = 1 })
				local _, list = S.hit(u, P, 3.6, 3 * k, { knock = 0, stun = 1, fx = item.fx, bag = bag })
				for j = 1, #list do
					S.say(list[j].u.model, "AH AH AH! BASTA!", Color3.new(1, 1, 1), 0.9)
					S.show("glyphs", list[j].u.model, { tx = "AH", c = c, n = 4, mode = "burst" })
				end
			end },
			-- il piccolo archeopterige si stacca e plana con gli artigli avanti
			{ 1.1, function()
				if not (u.alive and u.root) then
					return
				end
				local ok, m = pcall(S.model, item, { height = 2.5 })
				if ok and m then
					bird = m
					S.remove(bird, 2)
					S.fly(bird, u.root.Position + UP * 3, P + UP * 1.5, 0.75, 4)
				end
				S.warn(P, 3.6, 0.75, cols[1])
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "ZAC!", c = cols[1], size = 1.3 })
				if bird and bird.Parent then
					S.fx("swing", { arc = 160, c = c, model = bird, n = 2, reach = 3 })
				end
				S.hit(u, P, 3.6, 8 * k, { knock = 30, up = 10, fx = item.fx, bag = bag })
				S.show("props", P + UP * 2, { c = cols[2], n = 5, mode = "wedge" })
				if bird and bird.Parent then
					S.fly(bird, P + UP * 1.5, P + UP * 14 + G.flatDir(G.pos(u), P) * 6, 0.5, 0, function()
						if bird.Parent then
							S.fade(bird, 0.2)
						end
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
			feathers(ps, item)
		end,
	}
end
