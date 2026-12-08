-- APE (stella B): un'ape fa "BZZZ!" e chiama lo sciame: tutte le api salgono in cielo e si mettono
-- in formazione a freccia puntata sul nemico (cerchio giallo sotto di lui). Poi picchiano una dopo
-- l'altra: chi viene punto si gonfia come un pallone rosa, diventa lento e goffo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 210, 40)
	local SWELL = Color3.fromRGB(255, 150, 170)

	-- posti della freccia (x di lato, z indietro rispetto alla punta)
	local SLOTS = {
		Vector3.new(0, 0, 0), Vector3.new(-1.8, 0, 1.8), Vector3.new(1.8, 0, 1.8),
		Vector3.new(-3.6, 0, 3.6), Vector3.new(3.6, 0, 3.6), Vector3.new(0, 0, 2.4),
	}

	local function swell(me, t)
		if not (t and t.alive) or (t.swellUntil and G.now() < t.swellUntil) then
			return
		end
		t.swellUntil = G.now() + 3
		S.status(t, "slow", 3, 0.5, me)
		S.status(t, "confuse", 0.8, 1, me)
		local ball = S.part({ size = Vector3.new(3, 3, 3), shape = "Ball", color = SWELL, transp = 0.55, life = 3.4 })
		S.loop(function(dt, tt)
			if tt > 3 or not t.alive or not ball.Parent then
				if ball.Parent then
					S.fx("pop", { pos = ball.Position, r = 2, c = SWELL })
				end
				S.remove(ball)
				return false
			end
			local s = 3 + math.min(1, tt * 2) * 2 + math.sin(tt * 12) * 0.2
			ball.Size = Vector3.new(s, s, s)
			ball.CFrame = CFrame.new(G.pos(t) + UP * 0.5)
			return true
		end, 4)
	end

	local function arrow(me0, t, rec)
		if not (S.alive(rec) and t and t.alive) then
			return false
		end
		if rec.swarmUntil and G.now() < rec.swarmUntil then
			return false
		end
		local bees = {}
		for _, b in ipairs(rec.units) do
			if b.alive and b.model and b.model.Parent and #bees < #SLOTS then
				bees[#bees + 1] = b
			end
		end
		if #bees == 0 then
			return false
		end
		rec.swarmUntil = G.now() + 6
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, YELLOW)
		for i = 1, #bees do
			S.hold(bees[i], 3.2)
			-- lassu' in formazione non si possono colpire (scendono in picchiata subito dopo)
			bees[i].untargetable = true
		end
		S.say(me0.model, "BZZZ!", YELLOW, 1)

		-- 1) salgono in formazione a freccia
		local center = Vector3.new(0, 0, 0)
		for i = 1, #bees do
			center = center + bees[i].pos
		end
		center = center / #bees
		local dir = G.flatDir(center, G.pos(t))
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local tip = center + dir * 3
		local starts = {}
		for i = 1, #bees do
			starts[i] = { pos = bees[i].pos, hover = bees[i].hover or 0 }
		end
		S.anim(0.8, function(a)
			for i = 1, #bees do
				local b = bees[i]
				if b.alive then
					local sl = SLOTS[i]
					local goal = tip + side * sl.X - dir * sl.Z
					b.pos = S.ground(starts[i].pos:Lerp(goal, S.ease.out(a)))
					b.hover = starts[i].hover + (9 - starts[i].hover) * S.ease.out(a)
					b.facing = dir
				end
			end
		end)
		local P
		S.seq({
			{ 0.8, function()
				if not t.alive then
					return
				end
				P = S.ground(G.pos(t))
				S.warn(P, 4, 0.8, c)
				for i = 1, #bees do
					if bees[i].alive and bees[i].model then
						S.say(bees[i].model, "BZZ", YELLOW, 0.6)
					end
				end
			end },
			-- 2) picchiano una dopo l'altra
			{ 1.6, function()
				if not P then
					for i = 1, #bees do
						bees[i].untargetable = nil
					end
					return
				end
				for i = 1, #bees do
					local b = bees[i]
					S.seq({
						{ (i - 1) * 0.13, function()
							b.untargetable = nil
							if not (b.alive and S.alive(rec)) then
								return
							end
							local from = b.pos
							local spot = S.ground(P + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 2)
							S.anim(0.22, function(a)
								if b.alive then
									b.pos = S.ground(from:Lerp(spot, a))
									b.hover = 9 * (1 - a) + 1
								end
							end, function()
								if not (b.alive and S.alive(rec)) then
									return
								end
								local list = G.targets(b.team, spot, 3)
								S.hit(b, spot, 3, 3 * k, { knock = 4, fx = item.fx, bag = rec })
								S.fx("pop", { pos = spot + UP, r = 1, c = c })
								for j = 1, #list do
									swell(b, list[j].u)
								end
								if #list > 0 and i == 1 then
									S.show("label", spot + UP * 4, { tx = "AHIA!", c = SWELL })
								end
								local back = b.pos
								S.anim(0.3, function(a)
									if b.alive then
										b.pos = S.ground(back - dir * 4 * a)
										b.hover = 1 + 4 * a
									end
								end)
							end)
						end },
					})
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 3,
				fn = function(me, t)
					return arrow(me, t, rec)
				end,
			}
		end,
	}
end
