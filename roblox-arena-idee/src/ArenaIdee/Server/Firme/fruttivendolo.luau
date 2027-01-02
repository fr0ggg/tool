-- FRUTTIVENDOLO (stella R, shoot): i grappoli di pomodori maturi restano. Al primo colpo e poi ogni quarto,
-- dietro al nemico si piantano i pali della bancarella e si srotola la TENDA A RIGHE, inclinata sopra di lui
-- (il cerchio e' l'avviso): "PRIMIZIE!". Sulla tenda rotolano giu' una dopo l'altra un'arancia, una mela e un
-- melone che dal bordo gli cascano in testa, "TOC! TOC! TONF!". Poi la tenda si riavvolge di scatto, "ZAC!",
-- e il colpo d'aria del rullo lo butta indietro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POLE = Color3.fromRGB(120, 85, 55)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local FRUIT = { Color3.fromRGB(255, 150, 30), Color3.fromRGB(220, 40, 40), Color3.fromRGB(130, 200, 90) }
	local SIZE = { 1.3, 1.3, 2.2 }
	local W = 7

	local function awning(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.tendaT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or Color3.fromRGB(220, 50, 50)
		local cB = item.colors[2] or Color3.fromRGB(80, 160, 70)
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = P + d * 5 + UP * 8
		local Ed = P - d * 0.5 + UP * 5.5
		local L = 3
		local poles = {}
		for i = 1, 2 do
			local s = (i == 1) and -1 or 1
			poles[i] = S.part({ shape = "Cylinder", size = Vector3.new(8, 0.5, 0.5), color = POLE, mat = "Wood", life = L, cf = CFrame.new(P + d * 5 + side * (s * W / 2) + UP * 4) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		local stripes = {}
		for i = 1, 4 do
			stripes[i] = S.part({ size = Vector3.new(W / 4, 0.15, 1), color = (i % 2 == 0) and WHITE or cA, mat = "Fabric", life = L })
		end
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(W + 0.4, 0.9, 0.9), color = cA, mat = "Fabric", life = L })
		local st = { len = 0.05 }
		S.loop(function(dt, t)
			if not roll.Parent then
				return false
			end
			local tip = H:Lerp(Ed, st.len)
			local mid = (H + tip) / 2
			local l = math.max(0.2, (tip - H).Magnitude)
			for i = 1, 4 do
				local off = side * ((i - 2.5) * W / 4)
				stripes[i].Size = Vector3.new(W / 4, 0.15, l)
				stripes[i].CFrame = CFrame.lookAt(mid + off, tip + off)
			end
			roll.CFrame = CFrame.lookAt(tip, tip + side) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.len * 12, 0, 0)
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.len = 0.05 + 0.95 * S.ease.out(a)
		end)
		S.say(P + UP * 9, "PRIMIZIE!", cB, 0.8)
		S.warn(P, 3.2, 1.0, c)
		local words = { "TOC!", "TOC!", "TONF!" }
		for i = 1, 3 do
			G.after(0.35 + (i - 1) * 0.35, function()
				if not (roll.Parent and u.alive) then
					return
				end
				local f = S.part({ shape = "Ball", size = Vector3.new(SIZE[i], SIZE[i], SIZE[i]), color = (i == 3) and cB or FRUIT[i], life = 1.2 })
				S.fly(f, H + UP * 0.8, Ed + UP * 0.8, 0.35, 0.3, function()
					S.fly(f, Ed + UP * 0.8, P + UP * 2.5, 0.3, 0.5, function()
						S.show("label", P + UP * 5, { tx = words[i], c = FRUIT[i], size = (i == 3) and 1.2 or 0.8 })
						if u.alive then
							S.hit(u, P, 3.2, ((i == 3) and 4 or 2) * k, { knock = (i == 3) and 6 or 0, fx = item.fx, bag = bag })
						end
						S.fly(f, P + UP * 2.5, S.ground(P + side * ((i - 2) * 3) - d * 2) + UP * 0.6, 0.35, 2, function()
							S.fade(f, 0.3)
						end)
					end, 2)
				end, 3)
			end, "fruttivendolo frutto")
		end
		S.seq({
			{ 1.55, function()
				S.say(H + UP * 2, "ATTENTO ALLA TENDA!", cA, 0.6)
				S.warn(P, 4.2, 0.6, c)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.len = 1 - 0.95 * a
				end)
				S.show("label", P + UP * 7, { tx = "ZAC!", c = cA, size = 1.3 })
				S.show("smoke", P + UP * 2, { c = WHITE, n = 6 })
				S.hit(u, P + d * 3, 6, 5 * k, { knock = 22, up = 6, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				S.fade(roll, 0.3)
				for i = 1, 4 do
					S.fade(stripes[i], 0.3)
				end
				S.fade(poles[1], 0.4)
				S.fade(poles[2], 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.tendaT or 0) then
				return
			end
			awning(ps, item, w)
		end,
	}
end
