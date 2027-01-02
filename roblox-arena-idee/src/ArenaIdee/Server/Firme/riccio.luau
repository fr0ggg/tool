-- RICCIO (stella E, aura): oltre all'aura che punge, ti appallottoli in una palla marrone che rotola con te.
-- Gli aculei si drizzano UNO PER UNO (l'avviso: "SPIN SPIN..."); poi chi ti tocca rimbalza via punto.
-- Quando ti srotoli ("SROTOLATO!") tre aculei si staccano e volano sui nemici attorno (cerchio sotto
-- ciascuno), piantandosi a terra con una piccola fontana di terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(120, 80, 45)
	local CREAM = Color3.fromRGB(235, 215, 170)
	local DIRS = {
		Vector3.new(1, 0.2, 0), Vector3.new(-1, 0.2, 0), Vector3.new(0, 0.2, 1), Vector3.new(0, 0.2, -1),
		Vector3.new(0.7, 0.8, 0.7), Vector3.new(-0.7, 0.8, -0.7), Vector3.new(0.7, -0.6, -0.7), Vector3.new(-0.7, -0.6, 0.7),
	}

	local function curl(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or BROWN)
		local R = 2.2 * math.clamp(item.size or 1, 0.8, 1.4)
		local ball = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = c, mat = "Fabric", life = 2.8 })
		local spikes, len = {}, {}
		for i = 1, #DIRS do
			spikes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.35, 0.35), color = CREAM, life = 2.8 })
			len[i] = 0.2
			-- si drizzano uno alla volta
			G.after(0.08 * i, function()
				if spikes[i].Parent then
					len[i] = 1.8
					S.fx("pop", { pos = spikes[i].Position, r = 0.6, c = CREAM })
				end
			end, "firma")
		end
		S.say(u.model, "SPIN SPIN...", CREAM, 0.9)
		local roll, last = 0, G.pos(u)
		local hitAt = {}
		local flying = {}
		S.loop(function(dt, t)
			if not (u.alive and u.root and ball.Parent) or t > 2.6 then
				S.remove(ball)
				for i = 1, #spikes do
					if not flying[i] then
						S.remove(spikes[i])
					end
				end
				return false
			end
			local p = G.pos(u)
			roll = roll + (Vector3.new(p.X - last.X, 0, p.Z - last.Z)).Magnitude / R + dt * 2
			last = p
			local frame = S.face(p, u.root.CFrame.LookVector) * CFrame.Angles(-roll, 0, 0)
			ball.CFrame = frame
			for i = 1, #spikes do
				if not flying[i] and spikes[i].Parent then
					local s = spikes[i]
					s.Size = Vector3.new(len[i], 0.35, 0.35)
					s.CFrame = frame * CFrame.lookAt(Vector3.new(), DIRS[i]) * CFrame.new(0, 0, -(R + len[i] / 2 - 0.2)) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
			-- aculei dritti: chi ti tocca rimbalza via
			if t > 0.7 and t < 1.9 then
				local list = S.targets(u.team, p, R + 2)
				for i = 1, #list do
					local e = list[i].u
					if not hitAt[e] or t - hitAt[e] > 0.8 then
						hitAt[e] = t
						S.hitOne(u, e, 3 * k, { knock = 60, up = 15, fx = item.fx, bag = bag })
						S.show("label", e, { tx = "PUNTO!", c = CREAM, size = 0.8 })
					end
				end
			end
			return true
		end, 2.8)
		-- srotolamento: tre aculei volano sui nemici attorno
		local spots = {}
		S.seq({
			{ 1.2, function()
				if not (u.alive and u.root) then
					return
				end
				local list = S.targets(u.team, G.pos(u), 30)
				for i = 1, 3 do
					local e = list[i] and list[i].u
					local a = i * 2.1 + math.random() * 0.6
					spots[i] = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + Vector3.new(math.cos(a), 0, math.sin(a)) * 9)
					S.warn(spots[i], 3, 0.7, c)
				end
				S.say(u.model, "SROTOLATO!", CREAM, 0.8)
			end },
			{ 1.4, function()
				for i = 1, 3 do
					local s = spikes[i]
					if spots[i] and s and s.Parent then
						flying[i] = true
						S.fly(s, s.Position, spots[i] + UP * 0.6, 0.5, 4, function()
							S.remove(s, 0.6)
							if not u.alive then
								return
							end
							S.fx("uproot", { pos = spots[i], r = 1.5 })
							S.hit(u, spots[i], 3, 6 * k, { knock = 25, fx = item.fx, bag = bag })
						end)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			curl(ps, item)
		end,
	}
end
