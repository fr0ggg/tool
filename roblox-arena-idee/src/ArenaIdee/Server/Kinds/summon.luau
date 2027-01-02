-- SUMMON: evoca alleati che combattono per te.
return function(G)
	local K = {}

	local function variantsOf(recipe)
		local e = G.Elenco[recipe]
		local out = {}
		if e and type(e[3]) == "string" then
			for v in string.gmatch(e[3], "[^/]+") do
				out[#out + 1] = v
			end
		end
		return out
	end

	function K.use(u, item, aim, ps)
		local p = item.p
		local player = u.player
		local count = math.min(10, math.max(1, (p.count or 1) * item.count))
		-- limite di alleati: via i piu' vecchi
		local mine = G.npcsOf(player)
		local over = #mine + count - G.Config.MaxSummons
		for i = 1, over do
			if mine[i] then
				G.dismissNpc(mine[i])
			end
		end
		local center = G.aimPoint(u, aim, 18)
		local swarm = p.atk == "swarm"
		local variants = p.mix and variantsOf(item.model) or nil
		for i = 1, count do
			local a = (i / count) * math.pi * 2
			local spread = count > 1 and (2 + count * 0.6) or 0
			local pos = center + Vector3.new(math.cos(a) * spread, 0, math.sin(a) * spread)
			local it = item
			if variants and #variants > 0 then
				it = {}
				for k, v in pairs(item) do
					it[k] = v
				end
				it.variant = variants[math.random(1, #variants)]
				local h, s, v = it.colors[1]:ToHSV()
				it.colors = { Color3.fromHSV((h + math.random() * 0.6) % 1, math.max(0.3, s), v), item.colors[2], item.colors[3] }
			end
			G.spawnNpc({
				item = it,
				pos = pos,
				team = u.team,
				owner = player,
				hp = p.hp or 120,
				speed = p.speed or 18,
				dmg = item.d,
				atk = p.atk,
				life = p.life or 30,
				fx = item.fx,
				proj = p.proj,
				scale = swarm and 0.75 or 1,
				drop = p.drop,
				facing = u.root.CFrame.LookVector,
			})
		end
	end

	return K
end
