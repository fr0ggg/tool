-- CHURROS (stella F, arma): i due colpi normali restano. Al primo colpo e poi ogni terzo davanti a te spunta
-- una tazza di cioccolata calda: un churro gigante ci fa la "PUCCIA!", esce gocciolante, ti gira sopra la
-- testa spargendo zucchero e poi con una frustata lancia tre goccioloni di cioccolata a ventaglio (un cerchio
-- a terra per ognuno). "SPLOTCH!": chi viene preso resta impiastricciato e le pozze restano appiccicose.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHOC = Color3.fromRGB(90, 50, 25)
	local SUGAR = Color3.fromRGB(255, 250, 240)

	local function dip(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local cc = item.colors[1] or Color3.fromRGB(210, 150, 70)
		local ch = G.fxColor(item.fx, CHOC)
		local dir = S.dir(u, ps.aim)
		local foe = G.nearestEnemy(u.team, G.pos(u) + dir * 12, 16)
		if foe then
			dir = G.flatDir(G.pos(u), G.pos(foe))
		end
		local dist = foe and math.clamp((G.pos(foe) - G.pos(u)).Magnitude, 7, 18) or 12
		item.ready = math.max(item.ready or 0, G.now() + 1.6)
		local g = S.ground(G.pos(u) + dir * 2.5)
		-- la tazza e il churro gigante
		local cup = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 2.2, 2.2), cf = CFrame.new(g + UP * 0.9) * CFrame.Angles(0, 0, math.pi / 2), color = Color3.fromRGB(240, 240, 235), life = 2 })
		local hot = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.9, 1.9), cf = CFrame.new(g + UP * 1.75) * CFrame.Angles(0, 0, math.pi / 2), color = CHOC, life = 2 })
		local churro = S.part({ size = Vector3.new(0.6, 4, 0.6), color = cc, life = 2 })
		local tip = S.part({ size = Vector3.new(0.7, 1.3, 0.7), color = cc, life = 2 })
		local function draw(cf)
			churro.CFrame = cf
			tip.CFrame = cf * CFrame.new(0, -1.5, 0)
		end
		S.anim(0.4, function(a)
			draw(CFrame.new(g + UP * (5 - 2.6 * math.sin(a * math.pi))))
		end, function()
			tip.Color = CHOC
		end)
		S.say(u.model, "PUCCIA!", ch, 0.6)
		S.show("smoke", g + UP * 2, { c = SUGAR, n = 3 })
		-- i tre punti d'arrivo, fissi da adesso
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local spots = {}
		for i = -1, 1 do
			local d = (dir + side * i * 0.45).Unit
			spots[#spots + 1] = S.ground(G.pos(u) + d * dist)
		end
		S.seq({ { 0.4, function()
			for i = 1, 3 do
				S.warn(spots[i], 3.2, 0.75, ch)
			end
			-- il churro gira sopra la testa spargendo zucchero
			S.anim(0.5, function(a)
				if u.alive then
					local p = G.pos(u) + UP * 4.5
					draw(CFrame.new(p) * CFrame.Angles(0, a * 12, 1.2) * CFrame.new(0, 1, 0))
				end
			end)
			S.show("sparkle", u, { c = SUGAR, n = 12 })
		end } })
		S.seq({ { 0.9, function()
			if not (u.alive and ps.weapon == w) then
				return
			end
			S.say(u.model, "FRUSTATA!", cc, 0.5)
			S.fx("swing", { model = u.model, c = ch, arc = 120, reach = 4 })
			local from = G.pos(u) + UP * 3
			local puddles = {}
			for i = 1, 3 do
				local drop = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.3, 1.1), color = CHOC, life = 0.6 })
				local at = spots[i]
				S.fly(drop, from, at + UP * 0.5, 0.3, 5, function()
					S.remove(drop)
					if not (u.alive and ps.weapon == w) then
						return
					end
					S.show("label", at + UP * 3, { tx = "SPLOTCH!", c = ch })
					S.hit(u, at, 3.2, 6 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = w })
					local pd = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 4.5, 4.5), cf = CFrame.new(at + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = CHOC, life = 3 })
					puddles[#puddles + 1] = at
					S.seq({ { 2.4, function()
						S.fade(pd, 0.5)
					end } })
				end)
			end
			S.remove(cup, 0.3)
			S.remove(hot, 0.3)
			S.remove(churro, 0.3)
			S.remove(tip, 0.3)
			-- le pozze restano appiccicose (rallentano, senza danni)
			local stuck = {}
			S.loop(function(dt, t)
				if t > 2.6 or not u.alive then
					return false
				end
				for i = 1, #puddles do
					local list = S.targets(u.team, puddles[i], 2.2)
					for j = 1, #list do
						local v = list[j].u
						if not stuck[v] or stuck[v] < t then
							stuck[v] = t + 1
							S.status(v, "slow", 1, 0.5, u)
						end
					end
				end
				return true
			end, 3)
		end } })
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return dip(ps, item, w)
		end,
	}
end
