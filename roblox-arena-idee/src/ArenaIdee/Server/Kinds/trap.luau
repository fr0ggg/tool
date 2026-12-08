-- TRAP: trappole a terra che scattano quando passa un nemico.
return function(G)
	local K = {}
	local traps = {} -- Player -> lista
	local ONE_SHOT = { mine = true, snare = true, pit = true, bounce = true, teleport = true, grab = true, root = true }

	local EFFECT = {
		mine = function(u, tr, t, item)
			G.explode(u, tr.pos, 8 * tr.scale, item.d, { fx = item.fx, knock = 65 })
		end,
		spikes = function(u, tr, t, item)
			G.damage(u, t, item.d * 0.5, { fx = item.fx, pos = G.pos(t), noChain = true })
			G.status(t, "slow", 1.5, 0.5, u)
		end,
		slip = function(u, tr, t, item)
			local a = math.random() * math.pi * 2
			G.knock(t, Vector3.new(math.cos(a) * 40, 25, math.sin(a) * 40))
			G.status(t, "stun", 1, 1, u)
			G.damage(u, t, item.d * 0.4, { fx = item.fx, pos = G.pos(t), noChain = true })
		end,
		glue = function(u, tr, t, item)
			G.status(t, "glue", 2.5, 1, u)
		end,
		mud = function(u, tr, t, item)
			G.status(t, "slow", 1.5, 0.35, u)
		end,
		snare = function(u, tr, t, item)
			G.knock(t, Vector3.new(0, 45, 0))
			G.status(t, "lift", 2.2, 1, u)
			G.damage(u, t, item.d, { fx = item.fx, pos = G.pos(t) })
		end,
		fire = function(u, tr, t, item)
			G.damage(u, t, item.d * 0.35, { fx = { fire = true }, pos = G.pos(t), noChain = true })
		end,
		pit = function(u, tr, t, item)
			G.status(t, "stun", 2, 1, u)
			G.damage(u, t, item.d, { fx = item.fx, pos = G.pos(t) })
			G.fx("pit", { pos = tr.pos, r = tr.r })
		end,
		shock = function(u, tr, t, item)
			G.damage(u, t, item.d * 0.6, { fx = { shock = true }, pos = G.pos(t) })
		end,
		root = function(u, tr, t, item)
			G.status(t, "glue", 3, 1, u)
			G.damage(u, t, item.d, { fx = item.fx, pos = G.pos(t) })
		end,
		ice = function(u, tr, t, item)
			G.damage(u, t, item.d * 0.4, { fx = { ice = true }, pos = G.pos(t), noChain = true })
		end,
		poison = function(u, tr, t, item)
			G.damage(u, t, item.d * 0.3, { fx = { poison = true }, pos = G.pos(t), noChain = true })
		end,
		grab = function(u, tr, t, item)
			G.status(t, "grab", 2.5, 1, u)
			G.damage(u, t, item.d, { fx = item.fx, pos = G.pos(t) })
		end,
		bounce = function(u, tr, t, item)
			G.knock(t, Vector3.new(0, 120, 0))
			G.damage(u, t, item.d * 0.5, { fx = item.fx, pos = G.pos(t) })
		end,
		teleport = function(u, tr, t, item)
			local a = math.random() * math.pi * 2
			G.knock(t, Vector3.new(math.cos(a) * 120, 70, math.sin(a) * 120))
			G.status(t, "confuse", 3, 1, u)
		end,
	}

	local function place(u, item, pos)
		local p = item.p
		local mode = p.mode or "mine"
		local h = math.clamp(item.height * item.size, 0.5, 4)
		local model = G.Models.make(item, { height = h })
		model.Parent = G.Folders.Objects
		G.Models.place(model, CFrame.new(pos) * CFrame.Angles(0, math.random() * 6.28, 0))
		local tr = {
			pos = pos,
			mode = mode,
			model = model,
			scale = math.sqrt(item.size),
			r = 4 * math.sqrt(item.size),
			armed = G.now() + 0.5,
			endTime = G.now() + (p.life or 30),
			hitCd = {},
		}
		local list = traps[u.player or u.owner or "?"] or {}
		traps[u.player or u.owner or "?"] = list
		while #list >= G.Config.MaxTraps do
			local old = table.remove(list, 1)
			old.dead = true
			if old.model then
				old.model:Destroy()
			end
		end
		list[#list + 1] = tr
		G.step(function()
			if tr.dead then
				return false
			end
			local now = G.now()
			if now >= tr.endTime or not model.Parent then
				tr.dead = true
				model:Destroy()
				return false
			end
			if now < tr.armed then
				return
			end
			local targets = G.targets(u.team, pos, tr.r, { noBuild = true })
			for i = 1, #targets do
				local t = targets[i].u
				if (tr.hitCd[t] or 0) <= now then
					tr.hitCd[t] = now + 0.8
					G.fx("trap", { pos = pos, mode = mode, c = item.colors[1] })
					local fn = EFFECT[mode] or EFFECT.mine
					fn(u, tr, t, item)
					if ONE_SHOT[mode] then
						tr.dead = true
						if mode == "root" or mode == "grab" then
							G.after(2.5, function()
								model:Destroy()
							end)
						else
							model:Destroy()
						end
						return false
					end
				end
			end
		end, "trappola")
	end

	function K.use(u, item, aim, ps)
		local p = item.p
		local count = math.min(8, math.max(1, (p.count or 1) * item.count))
		local center = G.aimPoint(u, aim, 30)
		for i = 1, count do
			local off = Vector3.new()
			if count > 1 then
				local a = (i / count) * math.pi * 2
				off = Vector3.new(math.cos(a), 0, math.sin(a)) * (3 + count)
			end
			place(u, item, G.ground(center + off))
		end
	end

	return K
end
