-- CAMPIONE (stella F, potere): picchi piu' forte e salti alto come sempre. In piu' parte la premiazione:
-- accanto a te sale il gradino d'oro col numero 1, mentre sotto il nemico si accende un cerchio
-- d'argento "SECONDO!". Il gradino del 2 schizza su dal pavimento e lo lancia in aria (se c'e' un
-- altro nemico vicino, lui si becca il bronzo del 3). Poi la medaglia d'oro vola al collo a te: "ORO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 40)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local BRONZE = Color3.fromRGB(205, 125, 60)

	local function step(u, item, bag, at, col, word, h, dmg)
		S.warn(at, 3.5, 0.8, col)
		S.say(at + UP, word, col, 0.9)
		local block = S.part({ size = Vector3.new(5, h, 5), cf = CFrame.new(at - UP * (h / 2)), color = col, mat = "Metal", life = 3 })
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					if block.Parent then
						block.CFrame = CFrame.new(at + UP * (h * (a - 0.5)))
					end
				end)
				S.show("label", at + UP * (h + 4), { tx = (h > 3) and "ARGENTO!" or "BRONZO!", c = col })
				S.hit(u, at, 3.5, dmg, { knock = 6, up = 45, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				if block.Parent then
					S.fade(block, 0.5)
				end
			end },
		})
	end

	local function podium(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local t = S.enemy(u, 60)
		local at = t and S.ground(G.pos(t)) or S.front(u, 14, ps.aim)
		local d = G.flatDir(G.pos(u), at)
		-- il gradino d'oro accanto a te
		local mine = S.ground(G.pos(u) - Vector3.new(-d.Z, 0, d.X) * 5)
		local one = S.part({ size = Vector3.new(5, 5, 5), cf = CFrame.new(mine - UP * 2.5), color = GOLD, mat = "Metal", life = 3.4 })
		S.anim(0.5, function(a)
			if one.Parent then
				one.CFrame = CFrame.new(mine + UP * (5 * S.ease.back(a) - 2.5))
			end
		end)
		S.say(one, "1", GOLD, 2.6)
		S.say(u.model, "IL NUMERO UNO!", GOLD, 1)
		step(u, item, bag, at, SILVER, "SECONDO!", 4, 9 * k)
		local other = nil
		local list = S.targets(u.team, at, 20)
		for i = 1, #list do
			if list[i].u ~= t then
				other = list[i].u
				break
			end
		end
		if other then
			S.seq({ { 0.3, function()
				if u.alive and other.alive then
					step(u, item, bag, S.ground(G.pos(other)), BRONZE, "TERZO!", 2.5, 6 * k)
				end
			end } })
		end
		-- la medaglia vola al collo del campione
		S.seq({
			{ 1.4, function()
				if not (u.alive and one.Parent) then
					return
				end
				local from = one.Position + UP * 3
				local medal = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.8, 1.8), cf = CFrame.new(from), color = GOLD, neon = true, life = 1.5 })
				local ribbon = S.part({ size = Vector3.new(0.5, 1.6, 0.1), cf = CFrame.new(from + UP), color = Color3.fromRGB(220, 30, 40), life = 1.5 })
				S.fly(medal, from, G.pos(u) + UP * 1.2, 0.6, 4, nil, 2)
				S.fly(ribbon, from + UP, G.pos(u) + UP * 2.2, 0.6, 4)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", u, { tx = "ORO!", c = GOLD })
				S.show("firework", u, { c = GOLD, c2 = Color3.new(1, 1, 1), n = 3 })
				S.show("confetti", u, { c = GOLD, c2 = SILVER, n = 20 })
			end },
			{ 2.9, function()
				if one.Parent then
					S.fade(one, 0.5)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item)
			S.seq({ { 0.2, function()
				podium(ps, item)
			end } })
		end,
	}
end
