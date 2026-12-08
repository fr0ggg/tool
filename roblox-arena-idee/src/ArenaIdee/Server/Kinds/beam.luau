-- BEAM: raggio continuo dalla mano verso dove miri, per qualche secondo.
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

	function K.use(u, item, aim, ps)
		local p = item.p
		local range = p.range or 60
		local width = (p.width or 1)
		local time = p.time or 2.5
		local color = G.fxColor(item.fx, item.colors[1])
		local part = Instance.new("Part")
		part.Name = "Beam"
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Color = color
		part.Transparency = 0.15
		part.Shape = Enum.PartType.Cylinder
		part.Parent = G.Folders.Effects
		local core = part:Clone()
		core.Color = Color3.new(1, 1, 1)
		core.Transparency = 0
		core.Parent = G.Folders.Effects
		G.buff(u, "speed", 0.55, time)
		u.model:SetAttribute("Beaming", true)
		local t, tick = 0, 0
		local count = item.count
		G.step(function(dt)
			t = t + dt
			if t >= time or not u.alive then
				part:Destroy()
				core:Destroy()
				if u.model.Parent then
					u.model:SetAttribute("Beaming", false)
				end
				return false
			end
			local from = G.muzzle(u)
			local a = (ps and ps.aim) or aim
			local dir = G.aimDir(u, a, from)
			local hit = workspace:Raycast(from, dir * range, rp())
			local to = hit and hit.Position or (from + dir * range)
			local len = (to - from).Magnitude
			local mid = from + dir * len * 0.5
			local w = width * (0.85 + math.sin(t * 30) * 0.15)
			part.Size = Vector3.new(len, w, w)
			part.CFrame = CFrame.lookAt(mid, to) * CFrame.Angles(0, math.rad(90), 0)
			core.Size = Vector3.new(len, w * 0.4, w * 0.4)
			core.CFrame = part.CFrame
			tick = tick + dt
			if tick >= 0.2 then
				tick = 0
				local hits = 0
				for i = 1, #G.units do
					local o = G.units[i]
					if o.alive and o.team ~= u.team and not o.untargetable then
						local d = G.hitDist(o, from, to)
						if d <= o.radius + width * 0.6 + 0.5 then
							hits = hits + 1
							G.damage(u, o, item.d * 0.2 * (1 + 0.3 * (count - 1)), { fx = item.fx, dir = dir, knock = item.fx.knock and 10 or 3, pos = G.pos(o), noChain = (t % 1) > 0.25, beam = true })
						end
					end
				end
				G.fx("beamhit", { pos = to, c = color })
			end
		end, "raggio")
	end

	return K
end
