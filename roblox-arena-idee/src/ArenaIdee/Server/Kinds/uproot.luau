-- UPROOT: la cosa esce dal terreno davanti a te, la sollevi sopra la testa e la scagli.
return function(G)
	local K = {}

	local RISE, LIFT, HOLD = 0.6, 0.35, 0.2

	function K.use(u, item, aim, ps)
		local p = item.p
		local model = G.Models.make(item)
		local h = model:GetAttribute("Height") or 10
		local pos = G.pos(u)
		local look = u.root.CFrame.LookVector
		if aim and aim.pos then
			look = G.flatDir(pos, aim.pos)
		end
		local spot = G.ground(pos + look * (4 + h * 0.4))
		local facing = CFrame.lookAt(spot, spot + look)
		model.Parent = G.Folders.Objects
		G.Models.place(model, facing * CFrame.new(0, -h, 0))
		G.fx("uproot", { pos = spot, r = math.max(4, h * 0.5) })
		u.model:SetAttribute("Lifting", true)
		local t = 0
		local thrown = false
		G.step(function(dt)
			if thrown then
				return false
			end
			if not u.alive or not model.Parent then
				model:Destroy()
				return false
			end
			t = t + dt
			local cf
			if t < RISE then
				-- esce dal terreno tremando
				local a = t / RISE
				local shake = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.6
				cf = facing * CFrame.new(shake.X, -h * (1 - a), shake.Z)
			elseif t < RISE + LIFT + HOLD then
				-- vola sopra la testa
				local a = math.clamp((t - RISE) / LIFT, 0, 1)
				a = 1 - (1 - a) * (1 - a)
				local head = G.pos(u) + Vector3.new(0, 3 + h * 0.15, 0)
				local from = spot
				local p2 = from:Lerp(head, a)
				cf = CFrame.lookAt(p2, p2 + look) * CFrame.Angles(math.rad(-20) * a, 0, 0)
			else
				thrown = true
				u.model:SetAttribute("Lifting", false)
				local start = G.pos(u) + Vector3.new(0, 3 + h * 0.15, 0)
				local target = G.aimPoint(u, (ps and ps.aim) or aim, 110)
				local dist = (target - start).Magnitude
				local time = math.clamp(dist / 55, 0.5, 1.6)
				local gravity = 90
				local r = p.radius or 10
				G.launch({
					owner = u,
					pos = start,
					vel = G.arcVel(start, target, time, gravity),
					gravity = gravity,
					radius = math.max(2, h * 0.35),
					life = 5,
					visual = model,
					spin = 0.6,
					orient = CFrame.new(0, -h * 0.5, 0),
					dmg = item.d,
					fx = item.fx,
					knock = 60,
					keepVisual = true,
					onHit = function(pr, t2, hitPos)
						return false -- si ferma sul primo che colpisce: l'impatto lo fa onEnd
					end,
					onEnd = function(pr, endPos)
						local where = G.ground(endPos)
						G.explode(u, where, r, item.d, { fx = item.fx, knock = 75 })
						G.fx("quake", { pos = where, r = r * 1.3 })
						if model.Parent then
							G.Models.shatter(model, where + Vector3.new(0, h * 0.3, 0), 45)
						end
					end,
				})
				return false
			end
			G.Models.place(model, cf)
		end, "uproot")
	end

	return K
end
