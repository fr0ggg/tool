-- MOVE: mobilita'. Lo scatto, il rampino e i salti li fa il client (e' lui che muove il suo
-- personaggio): il server manda il comando con il remote "Motion". Il teletrasporto lo fa il server.
-- x.hit = true: durante lo scatto travolge chi incontri con il danno d.
return function(G)
	local K = {}

	local params
	local function rp()
		if not params then
			params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
		end
		params.FilterDescendantsInstances = G.ignoreList()
		return params
	end

	local function teleport(u, to)
		local root = u.root
		local look = root.CFrame.LookVector
		local g = G.ground(to)
		local dest = g + Vector3.new(0, 3, 0)
		G.fx("blink", { from = root.Position, to = dest })
		root.CFrame = CFrame.lookAt(dest, dest + Vector3.new(look.X, 0, look.Z))
	end

	local function hitAlong(u, item, time)
		local hit = {}
		local t = 0
		G.step(function(dt)
			t = t + dt
			if not u.alive or t > time then
				return false
			end
			local list = G.targets(u.team, G.pos(u), 4)
			for i = 1, #list do
				local o = list[i].u
				if not hit[o] then
					hit[o] = true
					G.damage(u, o, item.d, { fx = item.fx, knock = 45, pos = G.pos(o) })
				end
			end
		end, "scatto")
	end

	function K.use(u, item, aim, ps)
		local p = item.p
		local mode = p.mode or "dash"
		local dist = (p.dist or 40) * (item.speedMul or 1)
		local time = p.time or 3
		local root = u.root
		local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit
		if aim and aim.pos and mode ~= "dash" then
			look = G.flatDir(root.Position, aim.pos)
		end
		local M = G.Remotes.Motion
		if mode == "dash" then
			M:FireClient(u.player, "dash", look * (dist / 0.3), 0.3)
			G.fx("dash", { model = u.model, c = item.colors[1] })
			if p.hit then
				hitAlong(u, item, 0.4)
			end
		elseif mode == "blink" then
			local hit = workspace:Raycast(root.Position, look * dist, rp())
			local to = hit and (hit.Position - look * 2) or (root.Position + look * dist)
			teleport(u, to)
		elseif mode == "teleport" then
			local to = G.aimPoint(u, aim, dist * 2)
			teleport(u, to)
		elseif mode == "grapple" then
			local to = (aim and aim.pos) or (root.Position + look * dist)
			local d = to - root.Position
			if d.Magnitude > dist * 1.5 then
				d = d.Unit * dist * 1.5
			end
			G.fx("grapple", { model = u.model, to = root.Position + d, c = item.colors[1] })
			M:FireClient(u.player, "dash", d / 0.45 + Vector3.new(0, 18, 0), 0.45)
			if p.hit then
				hitAlong(u, item, 0.5)
			end
		elseif mode == "superjump" then
			local h = math.max(15, dist)
			M:FireClient(u.player, "impulse", Vector3.new(look.X * 20, math.sqrt(2 * workspace.Gravity * h), look.Z * 20))
			G.fx("jump", { pos = G.ground(root.Position), c = item.colors[1] })
		elseif mode == "glide" or mode == "jetpack" then
			M:FireClient(u.player, mode, time)
			if mode == "jetpack" then
				G.fx("jet", { model = u.model, time = time })
			end
		end
	end

	return K
end
