-- BANANA (stella B): tre bucce volano a ventaglio davanti a te; chi le pesta fa un giro e scivola
-- addosso a chi ha vicino ("WHOOPS!"). Poi la banana sbucciata parte come boomerang e torna in mano.
return function(G, S)
	local YELLOW = Color3.fromRGB(255, 225, 60)

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local base = G.pos(u)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		S.say(u.model, "BUCCE!", YELLOW, 0.8)
		-- 1) bucce a ventaglio
		local peels = {}
		for i = 1, 3 do
			local land = S.ground(base + dir * (9 + i * 2) + side * ((i - 2) * 7))
			local peel = S.part({ size = Vector3.new(0.3, 1.8, 1.8), shape = "Cylinder", color = YELLOW, life = 15 })
			peels[i] = { pos = land, part = peel, live = false }
			S.fly(peel, base + Vector3.new(0, 2, 0), land + Vector3.new(0, 0.2, 0), 0.5 + i * 0.08, 6, function()
				if peel.Parent then
					peel.CFrame = CFrame.new(land + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, math.random() * 6, math.pi / 2)
					peels[i].live = true
					S.fx("poof", { pos = land, r = 2, c = YELLOW })
				end
			end, 2)
		end
		S.loop(function()
			if not S.alive(rec) then
				for _, p in ipairs(peels) do
					S.remove(p.part)
				end
				return false
			end
			local any = false
			for _, pe in ipairs(peels) do
				if pe.part.Parent then
					any = true
					if pe.live then
						local hit = G.targets(u.team, pe.pos, 2.4)[1]
						if hit then
							local t = hit.u
							pe.live = false
							S.status(t, "stun", 1, 1, u)
							G.knock(t, G.flatDir(pe.pos, G.pos(t)) * 45 + Vector3.new(0, 18, 0))
							S.hit(u, G.pos(t), 1, 7 * k, { knock = 0, bag = rec })
							S.say(G.pos(t), "WHOOPS!", YELLOW, 0.9)
							S.spin(pe.part, 2, 0.4)
							-- va a sbattere contro chi ha vicino
							local near = G.targets(u.team, G.pos(t), 7)
							for j = 1, #near do
								if near[j].u ~= t then
									S.hit(u, G.pos(near[j].u), 1, 4 * k, { knock = 30, stun = 0.5, bag = rec })
								end
							end
							S.fade(pe.part, 0.5)
						end
					end
				end
			end
			return any
		end, 15)

		-- 2) boomerang: banana sbucciata che va e torna su una curva
		S.seq({
			{ 0.7, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local d = e and G.flatDir(G.pos(u), G.pos(e)) or dir
				local sd = Vector3.new(-d.Z, 0, d.X)
				local far = G.pos(u) + d * 32 + Vector3.new(0, 2, 0)
				S.warn(S.ground(G.pos(u) + d * 16), 4, 0.5, YELLOW)
				local nana = S.part({ size = Vector3.new(0.7, 2.6, 0.7), shape = "Cylinder", color = Color3.fromRGB(255, 245, 200), life = 3 })
				local hitOnce = {}
				S.seq({
					{ 0.5, function()
						S.anim(1.6, function(a)
							if not (nana.Parent and u.alive) then
								return
							end
							local home = G.pos(u) + Vector3.new(0, 2, 0)
							local p = home:Lerp(far, math.sin(a * math.pi)) + sd * (math.sin(a * math.pi * 2) * 6)
							nana.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 30, math.pi / 2)
							local list = G.targets(u.team, p, 3)
							for i = 1, #list do
								local t = list[i].u
								if not hitOnce[t] then
									hitOnce[t] = true
									S.hit(u, G.pos(t), 1, 9 * k, { knock = 20, fx = item.fx, bag = rec })
									S.fx("hit", { pos = G.pos(t), c = YELLOW })
								end
							end
						end, function()
							S.remove(nana)
							if u.alive and u.model then
								S.say(u.model, "PRESA!", YELLOW, 0.6)
							end
						end)
					end },
				})
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 15
			rec.expires = G.now() + 15
			run(rec, dir or S.dir(S.owner(rec)))
		end,
	}
end
