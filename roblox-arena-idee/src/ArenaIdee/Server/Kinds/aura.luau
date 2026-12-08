-- AURA: zona attorno a te che ferisce i nemici (o cura gli alleati). Con time <= 1 e' un'onda unica.
-- x.self potenzia anche te; x.ground lascia la nuvola dove sei invece di seguirti.
return function(G)
	local K = {}

	function K.use(u, item, aim, ps)
		local p = item.p
		local r = p.radius or 12
		local time = p.time or 6
		local color = G.fxColor(item.fx, item.colors[1])
		if p.heal then
			color = Color3.fromRGB(110, 255, 140)
		end
		local pos = G.pos(u) - Vector3.new(0, 2.5, 0)
		if time <= 1 then
			-- onda unica
			G.fx("nova", { pos = pos, r = r, c = color })
			if p.heal then
				local list = G.allies(u.team, pos, r)
				for i = 1, #list do
					G.heal(list[i].u, item.d * 1.5, u)
				end
			else
				local list = G.targets(u.team, pos, r)
				for i = 1, #list do
					local t = list[i].u
					G.damage(u, t, item.d * 1.5, { fx = item.fx, dir = G.flatDir(pos, G.pos(t)), knock = 40, pos = G.pos(t) })
				end
			end
		else
			local part = G.zonePart(r, color, "ball", 0.55)
			part.Transparency = 0.75
			local z = {
				owner = u,
				pos = pos,
				r = r,
				time = time,
				every = 0.5,
				visual = part,
				fx = item.fx,
			}
			if not p.ground then
				z.follow = u
			end
			if p.heal then
				z.heal = item.d * 0.5
			else
				z.dmg = item.d * 0.5 * (1 + 0.3 * (item.count - 1))
			end
			G.zone(z)
		end
		if p.self and p.self ~= "none" then
			local amt = { speed = 1.35, power = 1.3, armor = 0.35, regen = 6, jump = 1.4 }
			G.buff(u, p.self, amt[p.self] or 1.3, math.max(time, 3))
		end
		G.fx("aura", { model = u.model, r = r, time = time, c = color })
	end

	return K
end
