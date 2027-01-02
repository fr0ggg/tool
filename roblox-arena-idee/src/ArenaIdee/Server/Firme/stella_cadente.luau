-- STELLA CADENTE (stella D, colpo dal cielo): una stella attraversa il cielo alto sopra l'arena con
-- una lunga scia luminosa. Tu esprimi un desiderio (fumetto "VORREI... VINCERE!") e la stella ti sente:
-- frena in cielo con un "!", fa inversione e punta il nemico con piu' vita. Sotto di lui si accende il
-- cerchio dorato (fissato: chi si sposta in tempo si salva), poi la stella piomba giu' e scoppia in
-- brillantini. Dal punto dell'impatto tre polverine di stelle tornano volando da te e ti curano un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 225, 90)
	local PALE = Color3.fromRGB(200, 230, 255)

	local function strongest(u)
		local list = G.targets(u.team, G.pos(u), 60)
		local best, hp = nil, -1
		for i = 1, #list do
			local h = G.getHp(list[i].u)
			if h > hp then
				best, hp = list[i].u, h
			end
		end
		return best
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GOLD)
		local R = 5 * math.clamp(item.size or 1, 0.8, 1.6)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local star = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = GOLD, neon = true, life = 3.2 })
		local trail = {}
		for i = 1, 6 do
			trail[i] = S.part({ shape = "Ball", size = Vector3.new(1.8 - i * 0.22, 1.8 - i * 0.22, 1.8 - i * 0.22), color = (i % 2 == 0) and PALE or c, neon = true, transp = 0.2 + i * 0.1, life = 3.2 })
		end
		local hist = {}
		local function put(p)
			star.CFrame = CFrame.new(p)
			table.insert(hist, 1, p)
			if #hist > 18 then
				hist[19] = nil
			end
			for i = 1, 6 do
				if trail[i].Parent then
					trail[i].CFrame = CFrame.new(hist[math.min(#hist, i * 3)] or p)
				end
			end
		end
		local center = G.pos(u) + dir * 18
		local a0 = center - side * 60 + UP * 55
		local b0 = center + side * 20 + UP * 45
		-- 1) attraversa il cielo
		S.anim(1, function(a)
			if star.Parent then
				put(a0:Lerp(b0, a))
			end
		end)
		local target, land
		S.seq({
			{ 0.4, function()
				if u.alive then
					S.show("bubble", u, { tx = "VORREI... VINCERE!", c = PALE, dur = 1.2 })
				end
			end },
			-- 2) frena, "!", e punta il nemico piu' forte (cerchio fissato)
			{ 1.0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.say(star, "!", GOLD, 0.6)
				target = strongest(u)
				land = target and S.ground(G.pos(target)) or S.ground(spot)
				S.warn(land, R, 1, c)
				S.show("spot", land, { c = c, dur = 1 })
				local p0 = b0
				S.anim(0.4, function(a)
					if star.Parent then
						put(p0 + UP * math.sin(a * math.pi) * 4 + side * math.sin(a * math.pi) * 3)
					end
				end)
			end },
			-- 3) la picchiata
			{ 1.4, function()
				if not (S.alive(rec) and land) then
					return
				end
				local p0 = b0
				S.anim(0.6, function(a)
					if star.Parent then
						put(p0:Lerp(land + UP, S.ease.inOut(a)))
					end
				end, function()
					S.remove(star)
					for i = 1, 6 do
						S.fade(trail[i], 0.3)
					end
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("sparkle", land + UP * 2, { c = c, n = 24 })
					S.show("confetti", land + UP * 3, { c = GOLD, c2 = PALE })
					S.boom(u, land, R, 16 * k, { fx = item.fx, knock = 40, c = c, bag = rec })
					-- 4) la polverina di stelle torna da te e ti cura
					for i = 1, 3 do
						local dust = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = PALE, neon = true, life = 2 })
						local from = land + UP * 2 + side * ((i - 2) * 1.5)
						G.after(0.2 * i, function()
							if not (u.alive and dust.Parent) then
								S.remove(dust)
								return
							end
							S.fly(dust, from, G.pos(u) + UP, 0.6, 5, function()
								S.remove(dust)
								if u.alive then
									G.heal(u, 4 * math.clamp(k, 0.8, 1.5), u)
									S.show("sparkle", u, { c = PALE, n = 6 })
								end
							end)
						end, "stella cadente")
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 5
			rec.expires = G.now() + 5
			run(rec, spot, dir or S.dir(u))
		end,
	}
end
