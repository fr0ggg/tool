-- DORMIRE (stella G, potere): il pisolino che cura resta. In piu' sopra la tua testa spunta una GIOSTRINA
-- da culla con la luna, una stella e una nuvoletta che girano piano. Suona la ninna nanna: le note volano
-- sul nemico piu' vicino (cerchio azzurro) e lui sbadiglia e si appisola ("UAAAH..."). Poi la luna si
-- stacca dalla giostrina e gli cade in testa: "SOGNI D'ORO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MOON = Color3.fromRGB(255, 230, 120)
	local NIGHT = Color3.fromRGB(40, 50, 120)

	local function lullaby(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 200, 255))
		local cn = item.colors[1] or NIGHT
		-- la giostrina: asta, braccio a croce e tre pendagli
		local rod = S.part({ size = Vector3.new(0.2, 1.6, 0.2), color = cn, life = 3.2 })
		local arm = S.part({ size = Vector3.new(4, 0.2, 0.2), color = cn, life = 3.2 })
		local moon = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = MOON, neon = true, life = 3.2 })
		local star = S.part({ size = Vector3.new(0.8, 0.8, 0.2), color = Color3.fromRGB(255, 255, 200), neon = true, life = 3.2 })
		local cloud = S.part({ shape = "Ball", size = Vector3.new(1.5, 1, 1), color = item.colors[2] or Color3.new(1, 1, 1), life = 3.2 })
		local moonFree = false
		S.loop(function(dt, t)
			if not (u.alive and rod.Parent) or t > 3 then
				return false
			end
			local top = G.pos(u) + UP * 6.5
			local spin = t * 1.6
			rod.CFrame = CFrame.new(top + UP * 0.8)
			arm.CFrame = CFrame.new(top) * CFrame.Angles(0, spin, 0)
			local hang = { moon, star, cloud }
			for i = 1, 3 do
				if not (i == 1 and moonFree) and hang[i].Parent then
					local ang = spin + i * math.pi * 2 / 3
					hang[i].CFrame = CFrame.new(top + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.9 - UP * (1 + math.sin(t * 3 + i) * 0.2)) * CFrame.Angles(0, -ang, 0)
				end
			end
			return true
		end, 3.2)
		S.say(rod, "LA LA LAAA...", c, 1)
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		S.warn(P, 4, 0.9, c)
		-- le note volano sul cerchio
		for i = 1, 4 do
			S.seq({ { (i - 1) * 0.12, function()
				local note = S.part({ size = Vector3.new(0.5, 0.9, 0.2), color = c, neon = true, life = 1 })
				S.fly(note, G.pos(u) + UP * 5, P + UP * (2 + i * 0.4), 0.6, 4, function()
					S.fade(note, 0.2)
				end, 1)
			end } })
		end
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.show("glyphs", P + UP * 2, { tx = "ZZZ", c = c, n = 5, mode = "rise", dur = 1.2 })
				local _, list = S.hit(u, P, 4, 4 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "sleep", 1, 1, u)
					S.say(list[i].u.model, "UAAAH...", c, 0.9)
				end
				-- la luna si stacca: nuovo cerchio dove cadra'
				S.warn(P, 3.5, 0.7, MOON)
			end },
			{ 1.0, function()
				if not (u.alive and moon.Parent) then
					return
				end
				moonFree = true
				S.fly(moon, moon.Position, P + UP * 0.8, 0.6, 6, nil, 2)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = P, r = 3 })
				S.show("label", P + UP * 4, { tx = "SOGNI D'ORO!", c = MOON })
				S.show("sparkle", P + UP, { c = MOON, n = 8 })
				S.hit(u, P, 3.5, 9 * k, { knock = 25, up = 10, fx = item.fx, bag = bag })
				S.fade(moon, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			lullaby(ps, item)
		end,
	}
end
