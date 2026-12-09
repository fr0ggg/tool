-- ACIDO (stella F, trappola): le pozze di acido si posano come sempre. In piu' dalla pozza parte un
-- rivolo verde che striscia per terra verso il nemico sfrigolando "SSSS..." e lasciando chiazze fumanti.
-- Quando lo raggiunge, sotto di lui il pavimento si scioglie: il cerchio bolle, si apre un buco fumante e
-- chi ci sta sopra resta impantanato, rallenta e si corrode tre volte ("FRIZZ!"). Poi il buco si richiude.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(25, 35, 20)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(150, 255, 60))
			local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
			local head = S.ground(typeof(spot) == "Vector3" and spot or S.front(u, 6))
			local last = head
			local drops = 0
			local hole
			S.say(head + UP * 3, "SSSS...", c, 1)
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive) then
					return false
				end
				if t < 0.2 then
					return true
				end
				local e = G.nearestEnemy(u.team, head, 60)
				local goal = e and S.ground(G.pos(e)) or S.front(u, 14, rec.ps.aim)
				local d = goal - head
				local flat = Vector3.new(d.X, 0, d.Z)
				if flat.Magnitude < 1.5 or t > 1.4 then
					hole = S.ground(head)
					return false
				end
				head = S.ground(head + flat.Unit * math.min(flat.Magnitude, 32 * dt))
				if (head - last).Magnitude > 1.6 and drops < 14 then
					last = head
					drops = drops + 1
					local s = 1.2 + math.random() * 0.8
					local pd = S.part({ shape = "Cylinder", size = Vector3.new(0.12, s, s), cf = CFrame.new(head + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = c, neon = true, transp = 0.2, life = 2.5 })
					S.fade(pd, 2.4)
				end
				return true
			end, 2)
			-- il buco: parte quando il rivolo arriva (al massimo dopo 1,4 s)
			local started = false
			S.loop(function()
				if started or not (S.alive(rec) and u.alive) then
					return false
				end
				if not hole then
					return true
				end
				started = true
				local at = hole
				S.warn(at, R, 0.7, c)
				S.show("smoke", at, { c = c, n = 6 })
				S.say(at + UP * 5, "BLUB BLUB...", c, 0.7)
				local pit = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.2, 0.2), cf = CFrame.new(at + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = DARK, mat = "Slate", life = 3.4 })
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.2, 0.2), cf = CFrame.new(at + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2), color = c, neon = true, life = 3.4 })
				S.anim(0.7, function(a)
					if pit.Parent then
						local s = R * 2 * S.ease.out(a)
						pit.Size = Vector3.new(0.15, s * 0.85, s * 0.85)
						ring.Size = Vector3.new(0.1, s, s)
					end
				end)
				for n = 1, 3 do
					S.seq({ { 0.7 + (n - 1) * 0.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("geyser", { c = c, pos = at, r = R * 0.6 })
						S.show("label", at + UP * 4, { tx = "FRIZZ!", c = c })
						S.hit(u, at, R, (n == 3 and 6 or 4) * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
					end } })
				end
				S.seq({ { 2.4, function()
					S.anim(0.6, function(a)
						if pit.Parent then
							local s = R * 2 * (1 - a) + 0.1
							pit.Size = Vector3.new(0.15, s * 0.85, s * 0.85)
							ring.Size = Vector3.new(0.1, s, s)
						end
					end, function()
						S.remove(pit)
						S.remove(ring)
					end)
				end } })
				return false
			end, 3)
		end,
	}
end
