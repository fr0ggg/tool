-- LANCIAMISSILI (stella C, arma): al primo colpo e poi uno si' e uno no, la "FONTANA". Sei missiletti
-- escono dal tubo e salgono a spirale attorno a te come una fontana di fumo. Lassu' si fermano un
-- istante, si girano a punta in giu' e ognuno sceglie un bersaglio diverso (un cerchio per ciascuno:
-- nemici diversi, o un anello attorno all'unico nemico). Poi piombano uno dopo l'altro: "BUM-BUM-BUM".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 240)
	local RED = Color3.fromRGB(230, 50, 40)
	local SMOKE = Color3.fromRGB(200, 200, 200)

	local function pickSpots(u, aim)
		local spots = {}
		local foes = G.targets(u.team, aim, 40)
		for i = 1, math.min(6, #foes) do
			spots[#spots + 1] = foes[i].u
		end
		local main = foes[1] and G.pos(foes[1].u) or aim
		local i = 0
		while #spots < 6 do
			local a = (i / 5) * math.pi * 2
			spots[#spots + 1] = (#spots == 1 and foes[1]) and main or main + Vector3.new(math.cos(a), 0, math.sin(a)) * 4
			i = i + 1
		end
		return spots
	end

	local function fountain(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local aim = S.aim(u, ps.aim, 70)
		local spots = pickSpots(u, aim)
		local base = G.pos(u)
		S.say(u.model, "SEI IN VOLO!", WHITE, 0.8)
		for i = 1, 6 do
			local s = spots[i]
			local land = S.ground(typeof(s) == "Vector3" and s or G.pos(s))
			local m = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.5, 0.5), color = WHITE, mat = "Metal", life = 2.6 })
			local tip = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = c, neon = true, life = 2.6 })
			local a0 = (i / 6) * math.pi * 2
			local top
			-- salita a spirale
			S.anim(0.8, function(a)
				if not m.Parent then
					return
				end
				local ang = a0 + a * math.pi * 3
				local r = 2 + a * 4
				local p = base + Vector3.new(math.cos(ang) * r, 2 + a * 22, math.sin(ang) * r)
				m.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
				tip.CFrame = CFrame.new(p + UP * 0.9)
				top = p
				if math.random() < 0.25 then
					S.fx("poof", { pos = p - UP, r = 0.8, c = SMOKE })
				end
			end)
			-- il bersaglio si segna subito (avviso lungo), poi la picchiata
			S.warn(land, 3.5, 1.1 + i * 0.12, c)
			S.seq({
				{ 0.9 + i * 0.12, function()
					if not (m.Parent and top) then
						return
					end
					local from = top
					local goal = land
					if typeof(s) ~= "Vector3" and s.alive and (G.pos(s) - land).Magnitude < 4 then
						goal = S.ground(G.pos(s))
					end
					S.anim(0.3, function(a)
						if m.Parent then
							local p = from:Lerp(goal, a * a)
							m.CFrame = CFrame.lookAt(p, goal) * CFrame.Angles(0, math.pi / 2, 0)
							tip.CFrame = CFrame.new(p + (goal - from).Unit * 0.9)
						end
					end, function()
						S.remove(m)
						S.remove(tip)
						if u.alive then
							S.boom(u, goal + UP * 1.5, 4, 6 * k, { fx = item.fx, knock = 35, c = c, bag = w })
							S.show("label", goal + UP * 3, { tx = "BUM!", c = c, size = 0.7 })
						end
					end)
				end },
			})
		end
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return false
			end
			return fountain(ps, item, w)
		end,
	}
end
