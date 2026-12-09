-- BORSA DELL'ACQUA CALDA (stella H, potenziamento): il tepore che ti fa recuperare vita resta. In piu'
-- la borsa ti salta giu' dalla pancia e parte a balzi verso il nemico come un ranocchio di gomma
-- (cerchio d'avviso): "BLOB!" gli rimbalza in testa, ad ogni salto si gonfia e diventa piu' rossa,
-- la barra del CALORE sale... e al terzo balzo il tappo salta: "SPLASH BOLLENTE!", scotta tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEAM = Color3.fromRGB(245, 245, 250)
	local HOT = Color3.fromRGB(255, 70, 40)

	local function hop(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(220, 50, 60)
		local c2 = item.colors[2] or Color3.fromRGB(255, 170, 190)
		local fxc = G.fxColor(item.fx, HOT)
		local start = S.front(u, 2.5, ps.aim) + UP * 1.5
		local body = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.2, 3), color = c1, mat = "SmoothPlastic", life = 3.4, cf = CFrame.new(start) })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 0.8, 0.8), color = c2, life = 3.4 })
		local st = { s = 1 }
		S.loop(function(dt, t)
			if not (body.Parent and cap.Parent) then
				return false
			end
			local wob = 1 + math.sin(t * 14) * 0.06
			body.Size = Vector3.new(2.4 * st.s * wob, 1.2 * st.s / wob, 3 * st.s)
			body.Color = c1:Lerp(HOT, (st.s - 1) / 0.8)
			cap.CFrame = body.CFrame * CFrame.new(0, 0, -1.6 * st.s) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, 3.4)
		S.say(body, "BLOB?", c2, 0.5)
		G.after(0.3, function()
			if not (u.alive and body.Parent) then
				return
			end
			local e = S.enemy(u, 45)
			local P = e and S.ground(G.pos(e)) or S.front(u, 12, ps.aim)
			local R = 3.4
			S.warn(P, R, 2.3, fxc)
			S.show("meter", P + UP * 7, { tx = "CALORE", c = fxc, dur = 2.2 })
			local from = body.Position
			for i = 1, 3 do
				G.after((i - 1) * 0.55, function()
					if not (u.alive and body.Parent) then
						return
					end
					S.fly(body, from, P + UP * (1 + i * 0.3), 0.5, 4 + i, function()
						if not (u.alive and body.Parent) then
							return
						end
						from = body.Position
						st.s = 1 + i * 0.25
						S.show("label", P + UP * 5, { tx = "BLOB!", c = c2, size = 0.7 + i * 0.15 })
						S.show("smoke", P + UP * 2, { c = STEAM, n = 3 + i })
						S.hit(u, P, R, 3 * k, { knock = 6, burn = 1, fx = item.fx, bag = bag })
					end)
				end, "borsa balzo")
			end
			G.after(1.65, function()
				if body.Parent then
					S.say(body, "TROPPO CALDA!", HOT, 0.6)
				end
			end, "borsa")
			G.after(2.3, function()
				if not (u.alive and body.Parent) then
					return
				end
				S.fly(cap, cap.Position, P + UP * 14, 0.5, 0)
				S.remove(body)
				S.show("label", P + UP * 6, { tx = "SPLASH BOLLENTE!", c = fxc, size = 1.3 })
				S.fx("geyser", { c = Color3.fromRGB(170, 215, 255), pos = P, r = R + 1 })
				S.show("smoke", P + UP * 2, { c = STEAM, n = 10, r = 4 })
				S.hit(u, P, R + 1, 7 * k, { knock = 35, up = 15, burn = 2, fx = item.fx, bag = bag })
			end, "borsa splash")
		end, "borsa")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			hop(ps, item)
		end,
	}
end
