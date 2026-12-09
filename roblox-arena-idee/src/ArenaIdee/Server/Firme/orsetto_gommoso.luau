-- ORSETTO GOMMOSO (stella D): gli orsetti saltellano e mordicchiano come al solito. Dopo un po' fischiano
-- "TUTTI INSIEME!", saltano uno sull'altro e si FONDONO in un orsetto gommoso gigante e tremolante. Il gigante
-- salta sul nemico: cerchio d'avviso, "BOING!" e il prato rimbalza; poi un secondo salto "BOIIING!". Alla
-- fine si squaglia in uno sbuffo di zucchero e i piccoli tornano fuori.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUGAR = Color3.fromRGB(255, 240, 250)

	local function merge(rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cols = item.colors or {}
		local c = G.fxColor(item.fx, cols[1] or Color3.fromRGB(255, 80, 120))
		local bears = {}
		local mid = Vector3.new()
		for i = 1, #rec.units do
			local b = rec.units[i]
			if b.alive then
				bears[#bears + 1] = b
				mid = mid + b.pos
			end
		end
		if #bears == 0 then
			return
		end
		mid = mid / #bears
		local t = G.nearestEnemy(u.team, mid, 50)
		local meet = S.ground(t and mid:Lerp(G.pos(t), 0.4) or mid)
		-- 1) i piccoli saltano nel punto d'incontro e ci "affondano"
		for i = 1, #bears do
			local b = bears[i]
			S.hold(b, 3.8)
			local from = b.pos
			local h = math.max(b.height or 2, 1.5)
			S.anim(0.6, function(a)
				if b.alive then
					b.pos = from:Lerp(meet, a)
					b.hover = 4 * 4 * a * (1 - a) - (a > 0.8 and (a - 0.8) * 5 * h or 0)
				end
			end)
		end
		S.say(meet + UP * 4, "TUTTI INSIEME!", c, 0.9)
		local big
		local pos = meet
		local function jump(word, dmg, at)
			if not (S.alive(rec) and u.alive and big and big.Parent) then
				return
			end
			local tgt = G.nearestEnemy(u.team, pos, 40)
			local land = S.ground(tgt and G.pos(tgt) or pos)
			S.warn(land, 5, 0.8, c)
			local from = pos
			S.anim(0.8, function(a)
				if big.Parent then
					local p = from:Lerp(land, a) + UP * (10 * 4 * a * (1 - a))
					local sq = 1 - 0.25 * math.sin(a * math.pi)
					S.place(big, CFrame.new(p) * CFrame.Angles(0, a * math.pi, 0))
					pcall(function()
						big:ScaleTo(sq * 1)
					end)
				end
			end, function()
				pos = land
				if not (S.alive(rec) and u.alive and big.Parent) then
					return
				end
				S.place(big, CFrame.new(land))
				S.shake(land, 1.2)
				S.show("ring", land, { c = c, r = 5, n = 2 })
				local n = S.hit(u, land, 5, dmg * k, { knock = 35, up = 45, fx = item.fx, bag = rec })
				S.show("label", land + UP * 7, { tx = word, c = c })
				if n > 0 then
					S.fx("pop", { pos = land + UP, r = 3, c = c })
				end
			end)
		end
		S.seq({
			{ 0.6, function()
				if not S.alive(rec) then
					return
				end
				S.fx("poof", { pos = meet, r = 3, c = SUGAR })
				big = S.model(item, { height = 6 })
				S.place(big, CFrame.new(meet))
				S.remove(big, 3.4)
				S.grow(big, 0.3, 1, 0.4)
				S.say(big, "ORSONE!", c, 0.8)
			end },
			{ 1.1, function()
				jump("BOING!", 10, 1)
			end },
			{ 2.2, function()
				jump("BOIIING!", 8, 2)
			end },
			{ 3.2, function()
				-- si squaglia: tornano i piccoli
				if big and big.Parent then
					S.fx("poof", { pos = pos + UP * 2, r = 4, c = SUGAR })
					S.show("confetti", pos + UP * 3, { c = cols[1] or c, c2 = cols[2] or SUGAR, n = 16 })
					S.remove(big)
				end
				for i = 1, #bears do
					local b = bears[i]
					if b.alive then
						local a0 = i / #bears * math.pi * 2
						b.pos = S.ground(pos + Vector3.new(math.cos(a0), 0, math.sin(a0)) * 3)
						local h0 = b.hover or 0
						S.anim(0.4, function(a)
							if b.alive then
								b.hover = h0 * (1 - a)
							end
						end, function()
							if b.alive then
								b.hover = 0
							end
							S.release(b)
						end)
					end
				end
			end },
		})
	end

	return {
		onSpawn = function(rec)
			S.seq({ { 5.5, function()
				merge(rec)
			end } })
		end,
	}
end
