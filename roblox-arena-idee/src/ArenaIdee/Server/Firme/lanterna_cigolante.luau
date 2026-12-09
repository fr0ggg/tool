-- LANTERNA CIGOLANTE (stella I, throw): i lanci che si rompono in una pozza di fuoco restano. Al primo
-- lancio e poi ogni quarto la lanterna non cade: resta sospesa nel vuoto sopra il nemico, appesa a niente,
-- e dondola cigolando "CIIIK... CIIIK...". Dal fondo gocciola olio in fiamme, "PLIC!", tre gocce ognuna
-- sul suo cerchietto. Poi il manico si spezza, "CRAC!", e la lanterna gli piomba in testa: vetri in frantumi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IRON = Color3.fromRGB(60, 55, 50)
	local AMBER = Color3.fromRGB(255, 190, 90)
	local FLAME = Color3.fromRGB(255, 120, 30)

	local function haunt(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 30)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FLAME)
		local iron = item.colors[1] or IRON
		local L = 3.6
		local body = S.part({ size = Vector3.new(1.6, 2, 1.6), color = item.colors[3] or AMBER, transp = 0.45, mat = "Glass", life = L })
		local flame = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = c, neon = true, life = L })
		local cap = S.part({ size = Vector3.new(2, 0.4, 2), color = iron, mat = "Metal", life = L })
		local foot = S.part({ size = Vector3.new(2, 0.3, 2), color = iron, mat = "Metal", life = L })
		local ring = S.part({ size = Vector3.new(1.4, 0.2, 0.2), color = iron, mat = "Metal", life = L })
		local all = { body, flame, cap, foot, ring }
		-- st.hook = punto di aggancio (invisibile) sopra la lanterna
		local st = { hook = G.pos(u) + UP * 4, th = 0, amp = 0.35, fall = 0 }
		local function draw(t)
			local cf = CFrame.new(st.hook) * CFrame.Angles(st.th, 0, st.th * 0.6)
			ring.CFrame = cf * CFrame.new(0, -0.3, 0)
			cap.CFrame = cf * CFrame.new(0, -1, 0)
			body.CFrame = cf * CFrame.new(0, -2.2, 0)
			flame.CFrame = cf * CFrame.new(0, -2.3 + math.sin(t * 20) * 0.1, 0)
			foot.CFrame = cf * CFrame.new(0, -3.35, 0)
		end
		local top = P + UP * 10
		local from = st.hook
		S.anim(0.4, function(a)
			st.hook = from:Lerp(top, S.ease.out(a)) + UP * (3 * a * (1 - a))
		end)
		S.say(top, "CIIIK... CIIIK...", AMBER, 1.6)
		S.loop(function(dt, t)
			if not (body.Parent and u.alive) then
				for i = 1, #all do
					S.remove(all[i])
				end
				return false
			end
			st.th = math.sin(t * 5) * st.amp
			if st.fall > 0 then
				st.fall = st.fall + dt
				st.hook = top - UP * math.min(6.7, 30 * st.fall * st.fall)
			end
			draw(t)
			return st.fall < 0.48
		end, 3.4)
		-- tre gocce d'olio in fiamme, ognuna col suo cerchietto
		for n = 1, 3 do
			S.seq({ { 0.3 + (n - 1) * 0.45, function()
				if not (u.alive and body.Parent) then
					return
				end
				local tgt = S.enemy(u, 45)
				local tp = tgt and S.ground(G.pos(tgt)) or P
				local spot = P:Lerp(tp, 0.7) + Vector3.new(math.cos(n * 2.1), 0, math.sin(n * 2.1)) * 1.2
				spot = S.ground(spot)
				S.warn(spot, 2.4, 0.6, c)
				local drop = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.8, 0.6), color = c, neon = true, life = 1 })
				S.fly(drop, body.Position - UP * 1.4, spot + UP * 0.3, 0.6, 0, function()
					S.remove(drop)
					if not u.alive then
						return
					end
					S.show("label", spot + UP * 4, { tx = "PLIC!", c = c, size = 0.8 })
					S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3, 3), color = c, neon = true, transp = 0.35, life = 1.2,
						cf = CFrame.new(spot + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
					S.hit(u, spot, 2.4, 3 * k, { knock = 4, burn = 1, fx = item.fx, bag = w })
				end)
			end } })
		end
		-- il manico si spezza: la lanterna cade
		S.seq({
			{ 1.6, function()
				if not (u.alive and body.Parent) then
					return
				end
				S.warn(P, 4.5, 0.9, c)
				st.amp = 0.8
				S.say(top, "CRIII...", IRON, 0.6)
			end },
			{ 2.3, function()
				if not (u.alive and body.Parent) then
					return
				end
				S.show("label", top + UP * 2, { tx = "CRAC!", c = AMBER, size = 1.1 })
				st.fall = 0.001
			end },
			{ 2.8, function()
				if not u.alive then
					return
				end
				S.fx("boom", { c = c, pos = P, r = 5 })
				S.show("sparkle", P + UP * 1.5, { c = AMBER, n = 14, r = 3 })
				S.shake(P, 0.7)
				S.hit(u, P, 4.5, 9 * k, { knock = 12, up = 12, burn = 1.5, fx = item.fx, bag = w })
				for i = 1, 4 do
					local shard = S.part({ size = Vector3.new(0.7, 0.1, 0.5), color = item.colors[3] or AMBER, mat = "Glass", transp = 0.3, life = 1.2 })
					local out = Vector3.new(math.cos(i * 1.57), 0, math.sin(i * 1.57))
					S.fly(shard, P + UP, S.ground(P + out * 4) + UP * 0.1, 0.5, 2, nil, 2)
				end
				for i = 1, #all do
					S.remove(all[i])
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			haunt(ps, item, w)
		end,
	}
end
