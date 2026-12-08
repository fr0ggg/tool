-- BOMB: esplosivo lanciato con miccia (o appiccicoso, o a grappolo).
return function(G)
	local K = {}

	local function blowUp(u, item, pos, scale)
		local p = item.p
		local r = (p.radius or 12) * (scale or 1)
		G.explode(u, pos, r, item.d * (scale or 1), { fx = item.fx, knock = 70 * (scale or 1) })
		G.fx("crater", { pos = pos, r = r })
	end

	local function throwOne(u, item, from, target, scale)
		local p = item.p
		local h = math.clamp(item.height * item.size * (scale or 1), 0.6, 8)
		local model = G.Models.make(item, { height = h })
		local dist = (target - from).Magnitude
		local t = math.clamp(dist / 60, 0.45, 1.5)
		local gravity = 80
		local stuckTo = nil
		local landed = false
		local proj
		local function arm(pos)
			if landed then
				return
			end
			landed = true
			G.fx("fuse", { pos = pos, time = p.fuse or 1.6 })
			G.after(p.fuse or 1.6, function()
				local where = pos
				if stuckTo and stuckTo.alive then
					where = G.pos(stuckTo)
				elseif proj and proj.visual and proj.visual.Parent then
					where = proj.visual:GetPivot().Position
				end
				if proj then
					G.Projectiles.finish(proj, where)
				end
				blowUp(u, item, where, scale)
				if (p.cluster or 0) > 0 and (scale or 1) >= 1 then
					for i = 1, math.min(8, p.cluster) do
						local a = math.rad(i * (360 / p.cluster))
						local to = where + Vector3.new(math.cos(a), 0, math.sin(a)) * (6 + math.random() * 8)
						throwOne(u, item, where + Vector3.new(0, 2, 0), G.ground(to), 0.45)
					end
				end
			end, "bomba")
		end
		proj = G.launch({
			owner = u,
			pos = from,
			vel = G.arcVel(from, target, t, gravity),
			gravity = gravity,
			radius = math.max(0.8, h * 0.45),
			life = (p.fuse or 1.6) + t + 3,
			visual = model,
			spin = 1.5,
			orient = CFrame.new(0, -h * 0.5, 0),
			dmg = 0,
			fx = {},
			bounce = p.sticky and 0 or 1,
			onHit = function(pr, t2, pos)
				if p.sticky then
					stuckTo = t2
					pr.stuckCF = CFrame.new(pos)
					G.step(function()
						if pr.dead or not t2.alive then
							return false
						end
						local cf = CFrame.new(G.pos(t2) + Vector3.new(0, 1, 0))
						G.Models.place(pr.visual, cf)
					end, "bomba appiccicata")
					arm(pos)
					return true
				end
				return true -- vola oltre: esplode a terra
			end,
			onLand = function(pr, pos)
				pr.stuckCF = CFrame.new(pos + Vector3.new(0, h * 0.1, 0))
				arm(pos)
			end,
		})
		return proj
	end

	function K.use(u, item, aim, ps)
		local from = G.muzzle(u)
		local target = G.aimPoint(u, aim, 70)
		for i = 1, item.count do
			local off = i == 1 and Vector3.new() or Vector3.new(math.random(-6, 6), 0, math.random(-6, 6))
			throwOne(u, item, from, G.ground(target + off), 1)
		end
	end

	return K
end
