-- TALPA (stella E, trappola): a terra spuntano tre cumuli di terra che strisciano piano verso il nemico.
-- Quando uno gli arriva sotto, il cumulo trema e si accende un cerchio marrone (0,55 s); poi sbuca la talpa
-- col caschetto da minatore e la lucetta accesa ("SCAVA SCAVA!") e lui sprofonda nella buca per 1 s.
-- Dopo un secondo la buca lo risputa in aria ("PUF!") e la talpa si rituffa sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(110, 75, 45)
	local HELMET = Color3.fromRGB(250, 200, 40)

	local function popOut(rec, u, m, k, item)
		local mole = S.prop("quad", "mole", { item.colors[1] or Color3.fromRGB(50, 45, 45), item.colors[2] or Color3.fromRGB(240, 160, 170) }, 1.6)
		local hat = S.prop("hat", "helmet", { HELMET, HELMET }, 0.8)
		local lamp = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = Color3.fromRGB(255, 255, 200), neon = true, life = 2.6 })
		S.remove(mole, 2.6)
		S.remove(hat, 2.6)
		local f = G.flatDir(m.pos, G.pos(u))
		local y = -2
		S.loop(function(dt, t)
			if not mole.Parent or t > 2.5 then
				return false
			end
			local cf = S.face(m.pos + UP * y, f)
			S.place(mole, cf)
			S.place(hat, cf * CFrame.new(0, 1.6, -0.5))
			lamp.CFrame = cf * CFrame.new(0, 1.7, -1)
			return true
		end, 2.6)
		S.anim(0.25, function(a)
			y = -2 + 2 * S.ease.back(a)
		end)
		S.say(mole, "SCAVA SCAVA!", HELMET, 0.9)
		S.fx("pit", { pos = m.pos, r = 2.5 })
		local _, list = S.hit(u, m.pos, 2.6, 7 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
		for i = 1, #list do
			S.show("label", list[i].u, { tx = "SPROFONDA!", c = DIRT })
		end
		G.after(1, function()
			for i = 1, #list do
				local v = list[i].u
				if v.alive and S.alive(rec) then
					G.knock(v, UP * 45)
					S.show("label", v, { tx = "PUF!", c = HELMET })
				end
			end
			S.fx("poof", { pos = m.pos, r = 2.5, c = DIRT })
			S.anim(0.4, function(a)
				y = -2 * a
			end, function()
				S.remove(mole)
				S.remove(hat)
				S.remove(lamp)
			end)
		end, "talpa")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			dir = dir or S.dir(u)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local start = S.ground(spot or (G.pos(u) + dir * 6))
			local mounds = {}
			for i = 1, 3 do
				local p = S.ground(start + side * (i - 2) * 3)
				mounds[i] = { pos = p, ofs = side * (i - 2) * 1.5, part = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = DIRT, mat = "Ground", cf = CFrame.new(p), life = 9 }) }
				S.fx("poof", { pos = p, r = 1.5, c = DIRT })
			end
			S.say(start + UP * 2, "SCRITCH SCRITCH...", DIRT, 1)
			local target = nil
			local busy = 0.4 -- un cumulo alla volta
			S.loop(function(dt, t)
				if not (S.alive(rec) and u.alive) then
					return false
				end
				if not (target and target.alive) or t % 0.5 < dt then
					target = S.enemy(u, 45)
				end
				local live = 0
				for i = 1, 3 do
					local m = mounds[i]
					if m.part.Parent and not m.done then
						live = live + 1
						if not m.lock then
							if target then
								local goal = S.ground(G.pos(target) + m.ofs)
								local d = goal - m.pos
								if d.Magnitude > 0.3 then
									m.pos = S.ground(m.pos + d.Unit * math.min(d.Magnitude, 7 * dt))
								end
							end
							m.part.CFrame = CFrame.new(m.pos + UP * (0.1 + math.abs(math.sin(t * 8 + i)) * 0.2))
							if t > busy and S.targets(u.team, m.pos, 2.2)[1] then
								m.lock = t
								busy = t + 1.8
								S.warn(m.pos, 2.6, 0.55, DIRT)
							end
						else
							m.part.CFrame = CFrame.new(m.pos + Vector3.new(math.random() - 0.5, 0.1, math.random() - 0.5) * 0.4)
							if t - m.lock >= 0.55 then
								m.done = true
								S.remove(m.part)
								popOut(rec, u, m, k, item)
							end
						end
					end
				end
				return live > 0
			end, 9)
		end,
	}
end
