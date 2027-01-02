-- ACQUERELLI (stella I, shoot): gli schizzi di colore annacquato restano. Al primo colpo e poi ogni sei,
-- sopra il nemico compare il BICCHIERE DELL'ACQUA SPORCA dei pennelli, che si rovescia: "SPLASH!".
-- Tre gocce di colore (azzurro, rosa e verde, o i colori del tuo oggetto) cadono attorno a lui in tre
-- cerchi e si allargano a macchia, finche' non si toccano e si mescolano al centro: "SFUMATURA!". La
-- pozza colorata gli incolla i piedi e lo spruzza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 230, 255)
	local DEF = { Color3.fromRGB(90, 170, 255), Color3.fromRGB(255, 130, 190), Color3.fromRGB(140, 230, 140) }

	local function spill(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or DEF[1])
		local P = S.ground(G.pos(e))
		local R = 4.5
		local cols = { item.colors[1] or DEF[1], item.colors[2] or DEF[2], item.colors[3] or DEF[3] }
		-- il bicchiere che si rovescia sopra il nemico
		local G0 = P + UP * 9
		local cup = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1.8, 1.8), color = GLASS, transp = 0.45, mat = "Glass", life = 1.6,
			cf = CFrame.new(G0) * CFrame.Angles(0, 0, math.pi / 2) })
		local water = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.5, 1.5), color = cols[1]:Lerp(cols[2], 0.5), transp = 0.3, life = 1.6,
			cf = CFrame.new(G0 - UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2) })
		S.fx("spawn", { c = GLASS, pos = G0, r = 1.5 })
		S.anim(0.4, function(a)
			local tilt = S.ease.back(a) * 2.4
			local cf = CFrame.new(G0) * CFrame.Angles(tilt, 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
			if cup.Parent then
				cup.CFrame = cf
				water.CFrame = cf * CFrame.new(-0.3, 0, 0)
			end
		end)
		S.say(G0 + UP * 2, "SPLASH!", cols[1], 0.6)
		-- tre gocce in tre cerchi attorno al nemico
		local spots, blots = {}, {}
		for i = 1, 3 do
			local a = (i - 1) * math.pi * 2 / 3
			spots[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.4
			S.warn(spots[i], 2.6, 0.9, cols[i])
		end
		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				S.remove(water)
				for i = 1, 3 do
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.9, 1.2, 0.9), color = cols[i], transp = 0.2, life = 0.5 })
					S.fly(drop, G0, spots[i] + UP * 0.4, 0.35, 1, function()
						S.remove(drop)
						S.fx("pop", { c = cols[i], pos = spots[i], r = 1.5 })
						blots[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = cols[i], transp = 0.25, life = 2.2,
							cf = CFrame.new(spots[i] + UP * (0.06 + i * 0.02)) * CFrame.Angles(0, 0, math.pi / 2) })
					end)
				end
				S.fade(cup, 0.5)
			end },
			-- le macchie si allargano e scivolano verso il centro
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.warn(P, R, 0.75, c)
				S.anim(0.7, function(a)
					for i = 1, 3 do
						local b = blots[i]
						if b and b.Parent then
							local d = 1 + a * 5.5
							b.Size = Vector3.new(0.12, d, d)
							b.CFrame = CFrame.new(spots[i]:Lerp(P, a * 0.7) + UP * (0.06 + i * 0.02)) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end
				end)
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SFUMATURA!", c = c, size = 1.3 })
				S.show("rainbow", P + UP * 2, { c = cols[1], c2 = cols[2], r = R })
				S.fx("geyser", { c = cols[3], pos = P, r = R * 0.7 })
				local _, list = S.hit(u, P, R, 8 * k, { knock = 4, up = 26, fx = item.fx, bag = w })
				for i = 1, #list do
					S.status(list[i].u, "sticky", 1.5, 1, u)
				end
				for i = 1, 3 do
					if blots[i] then
						S.fade(blots[i], 0.6)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return
			end
			spill(ps, item, w)
		end,
	}
end
