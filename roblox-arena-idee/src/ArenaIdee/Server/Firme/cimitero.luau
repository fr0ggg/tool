-- CIMITERO (stella D, creature): oltre agli zombie normali, attorno al nemico piu' vicino spuntano dal
-- terreno quattro lapidi storte ("R.I.P."), con un cerchio verde sotto. Dal prato escono mani di ossa che
-- lo afferrano per le caviglie ("LASCIAMI!") e lo rallentano, mentre un fantasmino gli gira attorno
-- ridendo "UH UH UH!". Poi il cerchio si riaccende: le quattro lapidi cadono di faccia verso il centro,
-- "TUMP!", e il fantasmino fa "BUUU!" e svanisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(130, 135, 140)
	local BONE = Color3.fromRGB(235, 228, 205)
	local POISON = Color3.fromRGB(120, 230, 90)

	local function graveyard(rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, POISON)
		local stoneC = item.colors[2] or STONE
		local R = math.clamp(5 * (item.size or 1), 4, 8)
		local tp = S.ground(G.pos(e))
		-- 1) le lapidi salgono
		local stones = {}
		for i = 1, 4 do
			local ang = i * math.pi / 2 + math.pi / 4
			local base = tp + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
			stones[i] = { S.part({ size = Vector3.new(2.2, 3, 0.6), color = stoneC, mat = "Slate", life = 4 }), base, G.flatDir(base, tp) }
		end
		S.warn(tp, R, 1, c)
		S.anim(0.7, function(a)
			for i = 1, 4 do
				local s = stones[i]
				s[1].CFrame = S.face(s[2] + UP * (-1.5 + 3 * S.ease.back(a)), s[3]) * CFrame.Angles(0, 0, (i % 2 == 0) and 0.12 or -0.12)
			end
		end)
		S.say(stones[1][1], "R.I.P.", stoneC, 1.2)
		-- il fantasmino che gira attorno
		local ghost = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = Color3.new(1, 1, 1), transp = 0.35, life = 3.8 })
		local eye = S.part({ size = Vector3.new(0.9, 0.3, 0.1), color = Color3.new(0, 0, 0), life = 3.8 })
		S.say(ghost, "UH UH UH!", Color3.new(1, 1, 1), 1.5)
		S.anim(3.4, function(a)
			if ghost.Parent then
				local ang = a * 12
				local p = tp + UP * (3.5 + math.sin(a * 16) * 0.5) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (R * 0.6)
				ghost.CFrame = CFrame.lookAt(p, tp + UP * 3.5) * CFrame.Angles(0, math.pi / 2, 0)
				eye.CFrame = ghost.CFrame * CFrame.new(0, 0.2, -0.85)
				ghost.Transparency = 0.35 + 0.65 * math.max(0, a - 0.85) / 0.15
			end
		end)
		S.seq({
			-- 2) le mani di ossa afferrano le caviglie
			{ 1, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local n, list = S.hit(u, tp, R, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
				for i = 1, math.min(#list, 2) do
					local t = list[i].u
					S.say(G.pos(t) + UP * 4, "LASCIAMI!", BONE, 0.9)
					local hands = { S.part({ size = Vector3.new(0.8, 1.6, 0.4), color = BONE, life = 1.8 }), S.part({ size = Vector3.new(0.8, 1.6, 0.4), color = BONE, life = 1.8 }) }
					S.anim(1.6, function(a)
						if t.alive then
							local g = S.ground(G.pos(t))
							for j = 1, 2 do
								local off = Vector3.new((j == 1) and 0.8 or -0.8, -0.8 + math.min(1, a * 4) * 1.4, 0)
								hands[j].CFrame = CFrame.new(g + off) * CFrame.Angles(0, 0, math.sin(a * 30) * 0.2)
							end
						end
					end, function()
						S.fade(hands[1], 0.3)
						S.fade(hands[2], 0.3)
					end)
				end
			end },
			-- 3) le lapidi cadono verso il centro
			{ 2.1, function()
				if S.alive(rec) and u.alive then
					S.warn(tp, R, 0.7, c)
				end
			end },
			{ 2.8, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.25, function(a)
					for i = 1, 4 do
						local s = stones[i]
						s[1].CFrame = S.face(s[2] + UP * 1.5, s[3]) * CFrame.new(0, -1.5, 0) * CFrame.Angles(-a * 1.5, 0, 0) * CFrame.new(0, 1.5, 0)
					end
				end, function()
					S.show("label", tp + UP * 4, { tx = "TUMP!", c = stoneC, size = 1.3 })
					S.fx("thud", { pos = tp, r = R })
					S.hit(u, tp, R, 6 * k, { knock = 25, stun = 0.5, fx = item.fx, bag = rec })
					S.say(ghost, "BUUU!", Color3.new(1, 1, 1), 0.6)
					for i = 1, 4 do
						S.fade(stones[i][1], 0.6)
					end
				end)
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.3, function()
				graveyard(rec)
			end, "cimitero")
		end,
	}
end
