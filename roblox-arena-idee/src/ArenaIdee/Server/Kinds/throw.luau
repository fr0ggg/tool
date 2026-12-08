-- THROW: lanci l'oggetto stesso (rimbalza, si pianta, torna indietro, rotola...).
return function(G)
	local K = {}

	function K.use(u, item, aim, ps)
		local p = item.p
		local from = G.muzzle(u)
		local target = aim and aim.pos or (from + u.root.CFrame.LookVector * 50)
		local count = item.count
		local h = math.clamp(item.height * item.size, 0.6, 12)
		local speed = p.speed or 75
		for i = 1, count do
			local dir = (target - from)
			if dir.Magnitude < 1 then
				dir = u.root.CFrame.LookVector
			end
			dir = G.spread(dir.Unit, count > 1 and 14 or 2)
			local gravity = (p.back or p.roll) and 20 or 55
			local dist = math.max(8, (target - from).Magnitude)
			local t = math.clamp(dist / speed, 0.3, 2)
			local vel
			if p.back or p.homing then
				vel = dir * speed + Vector3.new(0, 4, 0)
				gravity = 0
			else
				vel = G.arcVel(from, from + dir * dist, t, gravity)
			end
			local model = G.Models.make(item, { height = h })
			local curve = p.curve or 0
			local proj
			proj = G.launch({
				owner = u,
				pos = from,
				vel = vel,
				gravity = gravity,
				radius = math.max(0.8, h * 0.4),
				life = p.back and 4 or (p.roll and 6 or 4),
				visual = model,
				spin = p.roll and 0 or 2,
				orient = CFrame.new(0, -h * 0.5, 0),
				dmg = item.d,
				fx = item.fx,
				knock = 20 + item.d * 0.5,
				bounce = p.bounce or 0,
				stick = p.stick,
				back = p.back,
				roll = p.roll,
				homing = p.homing,
				pull = p.pull,
				pierce = p.roll or item.fx.pierce,
				onHit = (p.splash and p.splash > 0) and function(pr, t2, pos)
					G.explode(u, pos, p.splash, item.d * 0.6, { fx = item.fx, knock = 20 })
					G.damage(u, t2, item.d, { fx = item.fx, pos = pos, dir = pr.vel.Unit, knock = 15 })
					return false
				end or nil,
				onLand = function(pr, pos)
					G.fx("thud", { pos = pos, r = math.max(1, h * 0.5) })
					if p.splash and p.splash > 0 then
						G.explode(u, pos, p.splash, item.d * 0.6, { fx = item.fx, knock = 20 })
					elseif item.fx.explode then
						G.explode(u, pos, 6 + h, item.d * 0.8, { fx = item.fx, noExplode = true })
					end
				end,
			})
			-- curva laterale (frisbee)
			if curve ~= 0 then
				local side = u.root.CFrame.RightVector * curve
				G.step(function(dt)
					if proj.dead or proj.stuckCF then
						return false
					end
					proj.vel = proj.vel + side * 60 * dt
				end, "curva")
			end
		end
	end

	return K
end
