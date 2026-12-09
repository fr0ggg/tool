-- CAPPUCCETTO ROSSO (stella G, potere): corri veloce nel bosco e incassi meglio, come sempre. In piu' la
-- tua mantellina rossa si stacca dalle spalle ("VAI, MANTELLINA!") e vola come un aquilone sopra il nemico,
-- girandogli attorno mentre sotto di lui si accende il cerchio. Poi gli piomba in testa e gli tira giu'
-- il cappuccio fin sul naso: "NON CI VEDO!". Barcolla confuso e alla fine il cappuccio scoppia in fiori.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 25, 35)
	local WHITE = Color3.fromRGB(250, 245, 240)
	local FLOWERS = { Color3.fromRGB(255, 220, 60), Color3.fromRGB(255, 140, 190), Color3.fromRGB(150, 120, 255) }

	local function cape(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cr = G.fxColor(item.fx, item.colors[1] or RED)
		local cw = item.colors[2] or WHITE
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local cloth = S.part({ size = Vector3.new(2.6, 0.12, 3), color = cr, mat = "Fabric", life = 4 })
		local hood = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cr, mat = "Fabric", life = 4 })
		local trim = S.part({ size = Vector3.new(2.7, 0.14, 0.3), color = cw, mat = "Fabric", life = 4 })
		local mode, pos, P, victim = "back", nil, nil, nil
		S.loop(function(dt, t)
			if not cloth.Parent then
				return false
			end
			local cf
			if mode == "back" then
				if not (u.alive and u.root) then
					return false
				end
				cf = u.root.CFrame * CFrame.new(0, 0.8, 0.9) * CFrame.Angles(math.rad(80), 0, 0)
			elseif mode == "fly" then
				local a = t * 4
				cf = CFrame.new(P + UP * 7 + Vector3.new(math.cos(a), 0, math.sin(a)) * R * 0.7) * CFrame.Angles(math.sin(t * 12) * 0.3, a, 0)
			elseif mode == "head" then
				if not (victim and victim.alive) then
					mode = "gone"
					return true
				end
				cf = CFrame.new(G.pos(victim) + UP * 2.2) * CFrame.Angles(math.sin(t * 10) * 0.2, t * 2, 0)
			else
				return true
			end
			if pos then
				cf = CFrame.new(pos) * (cf - cf.Position)
			end
			cloth.CFrame = cf * CFrame.new(0, 0, 0.6) * CFrame.Angles(math.sin(t * 14) * 0.25, 0, 0)
			hood.CFrame = cf * CFrame.new(0, 0, -1.1)
			trim.CFrame = cf * CFrame.new(0, 0.02, 2.05)
			return t < 3.9
		end, 4)
		S.say(u.model, "VAI, MANTELLINA!", cr, 0.8)
		S.seq({
			{ 0.25, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 45)
				P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + S.dir(u, ps.aim) * 12)
				local a0 = hood.Position
				mode = "fly"
				local goal = P + UP * 7 + Vector3.new(R * 0.7, 0, 0)
				S.anim(0.3, function(a)
					pos = a0:Lerp(goal, S.ease.out(a)) + UP * (3 * 4 * a * (1 - a))
				end, function()
					pos = nil
				end)
				S.warn(P, R, 1.0, cr)
				S.show("glyphs", P + UP * 6, { tx = "~", c = cw, n = 5, mode = "spin" })
			end },
			{ 1.25, function()
				if not (u.alive and P) then
					return
				end
				-- in picchiata sulla testa
				local a0 = hood.Position
				mode = "dive"
				S.anim(0.12, function(a)
					pos = a0:Lerp(P + UP * 2.5, a)
					cloth.CFrame = CFrame.new(pos)
					hood.CFrame = CFrame.new(pos)
				end)
			end },
			{ 1.4, function()
				pos = nil
				if not (u.alive and P) then
					return
				end
				S.show("label", P + UP * 5, { tx = "CAPPUCCIO!", c = cr, size = 1 })
				local _, list = S.hit(u, P, R, 10 * k, { knock = 6, stun = 0.4, fx = item.fx, bag = bag })
				list = list or {}
				for j = 1, #list do
					S.status(list[j].u, "confuse", 1.6, 1, u)
					S.show("bubble", list[j].u, { tx = "NON CI VEDO!", c = cr })
				end
				victim = list[1] and list[1].u
				if victim then
					mode = "head"
				else
					mode = "gone"
					S.fade(cloth, 0.3)
					S.fade(hood, 0.3)
					S.fade(trim, 0.3)
				end
			end },
			{ 3.0, function()
				local at = hood.Parent and hood.Position or (P or G.pos(u))
				mode = "gone"
				S.remove(cloth)
				S.remove(hood)
				S.remove(trim)
				S.show("props", at, { c = FLOWERS[1], c2 = FLOWERS[2], n = 10, mode = "ball", size = 0.4 })
				S.show("sparkle", at, { c = FLOWERS[3], n = 6 })
				S.say(at + UP * 2, "PER LA NONNA!", cr, 0.7)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			cape(ps, item)
		end,
	}
end
