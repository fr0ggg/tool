-- PRO (stella E, potere): piu' danno e piu' velocita' come sempre. In piu' ti spuntano cuffie e
-- cappellino girato all'indietro, e un mirino rosso si aggancia al nemico piu' vicino e lo segue.
-- Tre volte il mirino si stringe sul punto dove si trova (avviso): "TAC!" e se lui e' ancora li'
-- il contatore sale "+1, +2, +3" e il colpo fa sempre piu' male; se si e' spostato: "MISS!" e si
-- riparte da zero. Anche i tuoi colpi sul bersaglio marcato fanno salire il contatore.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 40, 60)
	local BLACK = Color3.fromRGB(25, 25, 30)

	local function tryhard(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local cap = item.colors[1] or BLACK
		-- cuffie (archetto + due padiglioni) e cappellino con la visiera dietro
		local gear = {
			{ S.part({ size = Vector3.new(2.3, 0.25, 0.3), color = BLACK, life = 6.3 }), CFrame.new(0, 2.15, 0) },
			{ S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = c, neon = true, life = 6.3 }), CFrame.new(-1.05, 1.5, 0) },
			{ S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1, 1), color = c, neon = true, life = 6.3 }), CFrame.new(1.05, 1.5, 0) },
			{ S.part({ size = Vector3.new(1.6, 0.15, 1), color = cap, life = 6.3 }), CFrame.new(0, 2.05, 1.1) },
		}
		-- mirino: quattro tacche intorno al bersaglio
		local ticks = {}
		for i = 1, 4 do
			ticks[i] = S.part({ size = Vector3.new(0.3, 0.3, 1.4), color = c, neon = true, life = 6.3 })
		end
		local t = S.enemy(u, 45)
		S.say(u.model, "MODALITA' PRO", c, 1)
		local streak = 0
		local squeeze = 0
		local lockAt = nil
		local lastSeen = t and (t.lastHit or 0) or 0
		local function shot(i)
			S.seq({
				{ 0.2 + i * 0.8, function()
					if t and t.alive and u.alive then
						lockAt = S.ground(G.pos(t))
						S.warn(lockAt, 2.5, 0.6, c)
						S.anim(0.6, function(a)
							squeeze = a
						end)
					end
				end },
				{ 0.8 + i * 0.8, function()
					squeeze = 0
					if not (lockAt and u.alive and u.root) then
						return
					end
					local spot = lockAt
					lockAt = nil
					S.fx("line", { c = c, from = G.pos(u) + UP * 1.5, to = spot + UP * 2, w = 0.25 })
					local n = S.hit(u, spot, 2.5, (3 + 2 * streak) * k, { knock = 15, fx = item.fx, bag = bag })
					if n > 0 then
						streak = math.min(5, streak + 1)
						S.show("label", spot + UP * 5, { tx = "+" .. streak, c = c, size = 0.8 + streak * 0.15 })
						lastSeen = t and (t.lastHit or 0) or lastSeen
					else
						streak = 0
						S.show("label", spot + UP * 4, { tx = "MISS!", c = Color3.fromRGB(180, 180, 190) })
					end
				end },
			})
		end
		if t then
			for i = 1, 3 do
				shot(i - 1)
			end
		end
		S.loop(function(dt, tt)
			if not (u.alive and u.root) or tt > 6 then
				for i = 1, #gear do
					S.remove(gear[i][1])
				end
				for i = 1, 4 do
					S.remove(ticks[i])
				end
				return false
			end
			for i = 1, #gear do
				gear[i][1].CFrame = u.root.CFrame * gear[i][2]
			end
			if t and t.alive then
				-- i tuoi colpi sul marcato contano anche loro
				if (t.lastHit or 0) > lastSeen and t.lastAttacker == u then
					lastSeen = t.lastHit
					streak = math.min(5, streak + 1)
					S.show("label", t, { tx = "+" .. streak, c = c, size = 0.7 })
				end
				local center = lockAt or S.ground(G.pos(t))
				local r = 2.6 - squeeze * 1.4
				for i = 1, 4 do
					local ang = i * math.pi / 2 + tt * 1.5
					local d = Vector3.new(math.cos(ang), 0, math.sin(ang))
					ticks[i].CFrame = CFrame.lookAt(center + UP * 0.3 + d * r, center + UP * 0.3 + d * (r + 1))
				end
			else
				for i = 1, 4 do
					ticks[i].Transparency = 1
				end
			end
			return true
		end, 6.5)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			tryhard(ps, item)
		end,
	}
end
