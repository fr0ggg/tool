-- PAINTBALL (stella H, shoot): le raffiche di vernice partono come sempre. Al primo colpo e poi ogni dieci
-- dietro al nemico salta fuori da terra un BERSAGLIO da luna park su una molla, che dondola: "TIRO A SEGNO!"
-- (e attorno al nemico si accende il cerchio). Poi il fucile spara da solo cinque palle colorate ad arco
-- sul bersaglio: "SPLAT! SPLAT!", ogni schizzo sporca chi gli sta davanti. All'ultimo colpo il tabellone
-- segna "CENTRO! 100", esplode in coriandoli e il bersaglio si ribalta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RINGS = { Color3.fromRGB(240, 240, 240), Color3.fromRGB(230, 40, 50), Color3.fromRGB(255, 220, 40) }

	local function target(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cols = { item.colors[1] or Color3.fromRGB(60, 220, 80), item.colors[2] or Color3.fromRGB(255, 60, 200), item.colors[3] or Color3.fromRGB(255, 230, 50) }
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local B = P + d * 3.5
		local R = 5
		local st = { up = 0, tilt = 0 }
		local discs = {}
		for i = 1, 3 do
			discs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 5 - (i - 1) * 1.6, 5 - (i - 1) * 1.6), color = RINGS[i], life = 2.6 })
		end
		local pole = S.part({ size = Vector3.new(0.4, 3, 0.4), color = Color3.fromRGB(150, 150, 160), mat = "Metal", life = 2.6 })
		local function draw(t)
			local wob = math.sin(t * 9) * 0.18 * (1 - st.tilt)
			local root = CFrame.lookAt(B, B - d) * CFrame.Angles(-st.tilt * 1.5 + wob, 0, 0)
			local cf = root * CFrame.new(0, (3 + 2.5) * st.up, 0)
			for i = 1, 3 do
				if discs[i].Parent then
					discs[i].CFrame = cf * CFrame.new(0, 0, -0.05 * i) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
			if pole.Parent then
				pole.CFrame = root * CFrame.new(0, 1.5 * st.up, 0.2)
			end
			return cf
		end
		S.anim(0.35, function(a)
			st.up = S.ease.back(a)
		end)
		S.loop(function(dt, t)
			if not discs[1].Parent then
				return false
			end
			draw(t)
			return true
		end, 2.6)
		S.say(B + UP * 8, "TIRO A SEGNO!", cols[2], 0.8)
		S.warn(P, R, 1.45, cols[2])
		-- cinque palle colorate ad arco sul bersaglio
		for i = 1, 5 do
			G.after(0.6 + (i - 1) * 0.13, function()
				if not (u.alive and u.root and discs[1].Parent) then
					return
				end
				local col = cols[(i % 3) + 1]
				local ball = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = col, life = 0.5 })
				local aimAt = B + UP * 5.5 + Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * 2
				S.fly(ball, u.root.Position + UP + d * 2, aimAt, 0.25, 1.5, function()
					S.remove(ball)
					if not u.alive then
						return
					end
					S.show("label", aimAt + UP * 1.5, { tx = "SPLAT!", c = col, size = 0.6 + i * 0.08 })
					local blot = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.4, 1.4), color = col, life = 1.6,
						cf = CFrame.lookAt(aimAt - d * 0.3, aimAt - d) * CFrame.Angles(0, math.pi / 2, 0) })
					S.remove(blot, 1.6)
					S.hit(u, P, R, 2 * k, { knock = 5, fx = item.fx, bag = w })
				end)
			end, "paintball")
		end
		-- il finale: centro, coriandoli, bersaglio che si ribalta
		G.after(1.45, function()
			if not (u.alive and discs[1].Parent) then
				return
			end
			S.show("label", B + UP * 9, { tx = "CENTRO! 100", c = RINGS[3], size = 1.2 })
			S.show("confetti", B + UP * 6, { c = cols[1], c2 = cols[2], n = 20 })
			S.hit(u, P, R, 4 * k, { knock = 25, slow = 1, fx = item.fx, bag = w })
			S.anim(0.4, function(a)
				st.tilt = S.ease.bounce(a)
			end, function()
				for i = 1, 3 do
					S.fade(discs[i], 0.5)
				end
				S.fade(pole, 0.5)
			end)
		end, "paintball")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 10 ~= 1 then
				return
			end
			target(ps, item, w)
		end,
	}
end
