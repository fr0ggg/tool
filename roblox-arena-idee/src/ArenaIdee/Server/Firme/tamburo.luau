-- TAMBURO (stella E, potere): colpisci piu' forte come sempre, ma prima il tamburo ti si appende
-- davanti e due bacchette suonano un ritmo di quattro colpi: "BUM" - "BUM" - "BUM" - "BOOM!". A ogni colpo
-- la pelle si schiaccia, un anello colorato si allarga a terra e diventi un po' piu' veloce. Prima del terzo colpo
-- si accende il cerchio grande (l'avviso); al quarto il tamburo esplode in un'onda d'urto che spinge via
-- chi ti sta attorno, e le bacchette volano in aria girando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RING = { Color3.fromRGB(255, 220, 80), Color3.fromRGB(255, 160, 60), Color3.fromRGB(255, 90, 60), Color3.fromRGB(230, 40, 60) }
	local SKIN = Color3.fromRGB(245, 235, 215)
	local WOOD = Color3.fromRGB(170, 120, 70)

	local function rhythm(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local R = 15
		local drum = S.model(item, { height = 1.8 })
		S.remove(drum, 3)
		local sticks = {}
		for i = 1, 2 do
			sticks[i] = S.part({ size = Vector3.new(0.2, 0.2, 1.8), color = WOOD, mat = "Wood", life = 3.2 })
		end
		local beatAt = -1
		-- il tamburo resta davanti alla pancia, le bacchette battono a tempo
		S.loop(function(dt, t)
			if not (u.alive and u.root and drum.Parent) or t > 2.3 then
				return false
			end
			local squash = math.max(0, 1 - (t - beatAt) / 0.15)
			local base = u.root.CFrame * CFrame.new(0, -0.2 - squash * 0.2, -1.8)
			S.place(drum, base)
			for i = 1, 2 do
				local hit = (i == 1) == (math.floor((beatAt + 0.01) / 0.5) % 2 == 0)
				local lift = hit and (1 - squash) or 0.6
				if sticks[i].Parent then
					sticks[i].CFrame = base * CFrame.new((i == 1) and -0.6 or 0.6, 1.4, 0.4) * CFrame.Angles(math.rad(-20 - lift * 50), 0, 0) * CFrame.new(0, 0, -0.6)
				end
			end
			return true
		end, 2.4)
		local words = { "BUM", "BUM", "BUM", "BOOM!" }
		local steps = {}
		for i = 1, 4 do
			steps[i] = { 0.2 + (i - 1) * 0.5, function()
				if not (u.alive and u.root) then
					return
				end
				beatAt = 0.2 + (i - 1) * 0.5
				local at = S.ground(G.pos(u))
				S.show("ring", at, { c = RING[i], n = 1, r = 3 + i * 3 })
				S.show("label", G.pos(u) + UP * (4 + i * 0.5), { tx = words[i], c = RING[i] })
				G.buff(u, "speed", 1 + i * 0.1, 6)
				if i == 4 then
					S.fx("nova", { pos = at, r = R, c = RING[4] })
					S.shake(at, 2)
					local _, list = S.hit(u, at, R, 8 * k, { knock = 0, fx = item.fx, bag = bag })
					for j = 1, #list do
						local v = list[j].u
						G.knock(v, G.flatDir(at, G.pos(v)) * 70 + UP * 30)
					end
					for j = 1, 2 do
						local st = sticks[j]
						if st.Parent then
							S.fly(st, st.Position, S.ground(at + Vector3.new(j == 1 and -3 or 3, 0, 2)) + UP * 0.2, 0.9, 7, function()
								S.fade(st, 0.5)
							end, 3)
						end
					end
					S.fx("poof", { pos = at + UP * 1.5, r = 2, c = SKIN })
					S.remove(drum, 0.1)
				end
			end }
		end
		-- avviso del colpo grande: il cerchio si accende tra il secondo e il terzo colpo
		steps[5] = { 1.0, function()
			if u.alive then
				S.warn(S.ground(G.pos(u)), R, 0.7, RING[4])
			end
		end }
		S.seq(steps)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			rhythm(ps, item)
		end,
	}
end
