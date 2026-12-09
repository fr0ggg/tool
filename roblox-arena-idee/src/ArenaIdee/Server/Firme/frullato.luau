-- FRULLATO (stella F, potere): oltre alla forza in piu', accanto a te spunta un frullatore gigante. Fragola,
-- banana e kiwi ci saltano dentro, il coperchio si chiude e le lame partono: "VRRRRR!". Il frullatore trema,
-- il succo cambia colore e a terra si allarga il cerchio, mentre un piccolo mulinello tira dentro i nemici
-- vicini. Poi il coperchio salta via: "SPLAT!", un'onda di frullato appiccicoso e tu ti fai un bel sorso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRUIT = { Color3.fromRGB(230, 40, 60), Color3.fromRGB(255, 225, 70), Color3.fromRGB(110, 200, 60) }
	local GLASS = Color3.fromRGB(200, 230, 255)

	local function blend(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(160, 230, 120)
		local c2 = item.colors[2] or Color3.fromRGB(255, 110, 150)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local g = S.ground(G.pos(u) + side * 3 + dir * 2)
		local R = 14 * math.clamp(item.size or 1, 0.85, 1.3)
		-- il frullatore: base, caraffa, succo, lama, coperchio
		local base = S.part({ size = Vector3.new(2.6, 1.6, 2.6), cf = CFrame.new(g + UP * 0.8), color = Color3.fromRGB(60, 60, 70), life = 3.6 })
		local jar = S.part({ shape = "Cylinder", size = Vector3.new(4, 2.2, 2.2), cf = CFrame.new(g + UP * 3.6) * CFrame.Angles(0, 0, math.pi / 2), color = GLASS, transp = 0.65, mat = "Glass", life = 3.6 })
		local juice = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2, 2), color = c1, life = 3.6 })
		local blade = S.part({ size = Vector3.new(1.8, 0.1, 0.3), color = Color3.fromRGB(220, 220, 230), mat = "Metal", life = 3.6 })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.4, 2.4), cf = CFrame.new(g + UP * 7) * CFrame.Angles(0, 0, math.pi / 2), color = c2, life = 3.6 })
		local st = { fill = 0.1, spin = 0, shake = 0 }
		S.say(u.model, "FRULLA!", c2, 0.8)
		-- la frutta salta dentro
		for i = 1, 3 do
			local f = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = FRUIT[i], life = 1 })
			local from = g + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 5 + UP
			S.fly(f, from, g + UP * 4, 0.3 + i * 0.08, 5, function()
				S.remove(f)
				st.fill = st.fill + 0.25
			end)
		end
		S.seq({ { 0.45, function()
			S.anim(0.15, function(a)
				if lid.Parent then
					lid.CFrame = CFrame.new(g + UP * (7 - 1.3 * a)) * CFrame.Angles(0, 0, math.pi / 2)
				end
			end)
		end } })
		local blendT = 0.55
		local popT = 1.65
		S.loop(function(dt, t)
			if not (u.alive and jar.Parent) or t > popT then
				return false
			end
			if t > blendT then
				st.spin = st.spin + dt * 40
				st.shake = 0.15
				if not st.said then
					st.said = true
					S.say(jar, "VRRRRR!", c2, 1)
					S.warn(g, R, popT - blendT, c2)
					S.fx("vortex", { pos = g, r = R * 0.6, time = popT - blendT, c = c2 })
				end
				-- mulinello: tira dentro piano i nemici vicini
				local list = S.targets(u.team, g, R)
				for i = 1, #list do
					local v = list[i].u
					local off = g - G.pos(v)
					off = Vector3.new(off.X, 0, off.Z)
					if off.Magnitude > 3 then
						G.pull(v, off.Unit * 5 * dt)
					end
				end
			end
			local j = Vector3.new(math.sin(t * 60), 0, math.cos(t * 50)) * st.shake
			local fill = math.min(1, st.fill)
			juice.Size = Vector3.new(3.6 * fill, 2, 2)
			juice.Color = c1:Lerp(c2, math.clamp((t - blendT) / 1, 0, 1))
			juice.CFrame = CFrame.new(g + j + UP * (1.8 + 1.8 * fill)) * CFrame.Angles(0, 0, math.pi / 2)
			jar.CFrame = CFrame.new(g + j + UP * 3.6) * CFrame.Angles(0, 0, math.pi / 2)
			blade.CFrame = CFrame.new(g + j + UP * 1.9) * CFrame.Angles(0, st.spin, 0)
			return true
		end, 2)
		S.seq({ { popT, function()
			if not u.alive then
				return
			end
			S.fly(lid, lid.Position, lid.Position + UP * 12 + dir * 3, 0.6, 0, function()
				S.remove(lid)
			end, 3)
			S.show("label", g + UP * 8, { tx = "SPLAT!", c = c2, size = 1.3 })
			S.show("props", g + UP * 5, { c = c2, n = 12, mode = "ball" })
			S.show("ring", g, { c = c2, r = R, n = 2 })
			S.hit(u, g, R, 10 * k, { knock = 30, slow = 2, fx = item.fx, bag = bag })
			juice.Size = Vector3.new(0.4, 2, 2)
			G.heal(u, 6 * math.min(k, 1.5), u)
			S.say(u.model, "SLURP!", c1, 0.8)
			for _, p in ipairs({ base, jar, juice, blade }) do
				S.fade(p, 0.8)
			end
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item)
			blend(ps, item)
		end,
	}
end
