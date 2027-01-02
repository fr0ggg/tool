-- NEBULOSA (stella H, aura): la nube che fa girare la testa resta. In piu' la polvere di stelle si
-- stacca da te in otto granelli colorati che girano a spirale sopra il nemico (il cerchio rosa a terra e'
-- l'avviso) e si stringono fino a toccarsi: "NASCE UNA STELLA!". La stellina neonata si accende con un
-- lampo che stordisce chi c'e' sotto, dice "CIAO!" e prima di spegnersi fa un ultimo sbadiglio di luce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 120, 220)
	local GOLD = Color3.fromRGB(255, 240, 170)

	local function birth(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or PINK
		local c2 = item.colors[2] or Color3.fromRGB(170, 120, 255)
		local R = 6 * math.clamp(item.size or 1, 0.8, 1.5)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local top = P + UP * 6
		S.warn(P, R, 1.5, c1)
		S.say(u.model, "POLVERE DI STELLE...", c1, 1)
		local motes, start = {}, {}
		for i = 1, 8 do
			motes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = (i % 2 == 0) and c2 or c1, neon = true, life = 1.6 })
			start[i] = G.pos(u) + Vector3.new(math.random(-6, 6), math.random(1, 5), math.random(-6, 6))
		end
		-- i granelli girano a spirale e si stringono sopra il nemico
		S.anim(1.4, function(a)
			for i = 1, 8 do
				local m = motes[i]
				if m.Parent then
					local ang = i * math.pi / 4 + a * 9
					local rr = 7 * (1 - a) + 0.3
					local ring = top + Vector3.new(math.cos(ang) * rr, math.sin(a * 12 + i) * 0.6, math.sin(ang) * rr)
					m.Position = start[i]:Lerp(ring, math.min(1, a * 2.5))
				end
			end
		end, function()
			for i = 1, 8 do
				S.remove(motes[i])
			end
			if not u.alive then
				return
			end
			-- la stellina: una palla con due raggi a croce
			local star = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = GOLD, neon = true, life = 3 })
			local bar1 = S.part({ size = Vector3.new(4, 0.3, 0.3), color = GOLD, neon = true, life = 3 })
			local bar2 = S.part({ size = Vector3.new(0.3, 4, 0.3), color = GOLD, neon = true, life = 3 })
			S.show("label", top + UP * 3, { tx = "NASCE UNA STELLA!", c = GOLD, size = 1.2 })
			S.fx("nova", { c = GOLD, pos = top, r = R })
			S.show("flash", P, { c = GOLD, r = R + 6 })
			local n, list = S.hit(u, P, R, 10 * k, { bag = bag, fx = item.fx, knock = 15 })
			for i = 1, #list do
				S.status(list[i].u, "confuse", 1.5, 1, u)
			end
			S.loop(function(dt, t)
				if not star.Parent then
					S.remove(bar1)
					S.remove(bar2)
					return false
				end
				local cf = CFrame.new(top + UP * math.sin(t * 3) * 0.3) * CFrame.Angles(0, 0, t * 2)
				star.CFrame = cf
				bar1.CFrame = cf
				bar2.CFrame = cf
				return t < 2.8
			end, 3)
			G.after(0.4, function()
				S.say(star, "CIAO!", c1, 0.9)
				S.warn(P, R * 0.8, 0.7, GOLD)
			end, "nebulosa ciao")
			-- lo sbadiglio di luce finale
			G.after(1.1, function()
				if not u.alive then
					return
				end
				S.say(star, "UAAAH...", GOLD, 0.8)
				S.show("ring", P, { c = c2, r = R * 0.8, n = 2 })
				S.hit(u, P, R * 0.8, 5 * k, { bag = bag, fx = item.fx, knock = 20, up = 5 })
				if star.Parent then
					S.fade(star, 1.2)
				end
			end, "nebulosa sbadiglio")
		end)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				birth(ps, item)
			end, "nebulosa")
		end,
	}
end
