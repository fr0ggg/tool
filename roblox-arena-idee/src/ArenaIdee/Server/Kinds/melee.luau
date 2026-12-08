-- MELEE: arma da mischia. Colpisce chi e' davanti (arco) o tutto attorno (spin).
return function(G)
	local K = {}

	function K.use(u, item, aim, ps)
		local p = item.p
		local reach = (p.reach or 5) + (ps and ps.heldHeight and ps.heldHeight * 0.6 or 0)
		local arc = p.spin and 360 or (p.arc or 110)
		local hits = math.max(1, (p.hits or 1) + item.count - 1)
		local cosHalf = math.cos(math.rad(arc / 2))
		for n = 1, hits do
			G.after((n - 1) * 0.16, function()
				if not u.alive then
					return
				end
				local pos = G.pos(u)
				local look = u.root.CFrame.LookVector
				if aim and aim.pos then
					look = G.flatDir(pos, aim.pos)
				end
				G.fx("swing", { model = u.model, arc = arc, reach = reach, c = item.colors[1], n = n, spin = p.spin })
				local list = G.targets(u.team, pos, reach + 1)
				for i = 1, #list do
					local t = list[i].u
					local dir = G.flatDir(pos, G.pos(t))
					if arc >= 360 or dir:Dot(look) >= cosHalf or list[i].d < 1 then
						G.damage(u, t, item.d, { fx = item.fx, dir = dir, knock = 12 + item.d * 0.35, pos = G.pos(t) })
					end
				end
			end, "melee")
		end
	end

	return K
end
