-- LOTO (stella J, shield): il bocciolo che ti protegge resta. In piu' accanto a te galleggia una grande
-- foglia rotonda con un fiore di loto chiuso che "SBOCCIA!": i petali rosa si aprono, poi cadono e resta
-- il suo buffo baccello verde pieno di buchi, come il soffione di una doccia. Il baccello prende la mira e
-- spara i suoi semi uno alla volta, "POP! POP! POP!", ognuno sul suo cerchietto attorno al nemico. Alla
-- fine salta lui stesso e gli atterra in testa: "TONF!", in una pioggia di petali.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 170, 200)
	local PAD = Color3.fromRGB(60, 150, 70)
	local POD = Color3.fromRGB(170, 200, 90)
	local SEED = Color3.fromRGB(70, 90, 40)

	local function bloom(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, cP)
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(G.pos(u) + side * 4.5 + d * 1.5)
		local L = 3.6
		local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 5, 5), color = item.colors[2] or PAD, life = L, cf = CFrame.new(B + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2) })
		local pod = S.part({ shape = "Cylinder", size = Vector3.new(1, 1.6, 1.6), color = POD, life = L, cf = CFrame.new(B + UP * 1) * CFrame.Angles(0, 0, math.pi / 2) })
		local petals = {}
		for i = 1, 8 do
			petals[i] = S.part({ size = Vector3.new(1.1, 2.4, 0.2), color = (i % 2 == 0) and cP or Color3.fromRGB(255, 235, 240), life = 1.4 })
		end
		local function putPetals(open)
			for i = 1, 8 do
				local a = i * math.pi / 4
				if petals[i].Parent then
					petals[i].CFrame = CFrame.new(B + UP * 0.6) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -0.7) * CFrame.Angles(-0.15 - 1.1 * open, 0, 0) * CFrame.new(0, 1.2, 0)
				end
			end
		end
		putPetals(0)
		S.seq({
			{ 0.2, function()
				S.say(pod, "SBOCCIA!", cP, 0.8)
				S.anim(0.4, function(a)
					putPetals(S.ease.back(a))
				end)
			end },
			{ 0.8, function()
				for i = 1, 8 do
					S.fade(petals[i], 0.4)
				end
				S.anim(0.2, function(a)
					if pod.Parent then
						pod.CFrame = CFrame.new(B + UP * (1 + 0.8 * a)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end)
				S.show("sparkle", B + UP * 2, { c = cP, n = 6, r = 2 })
			end },
		})
		-- i semi: uno alla volta, ognuno col suo cerchio
		local st = {}
		for n = 1, 5 do
			S.seq({ { 0.95 + (n - 1) * 0.18, function()
				if not (u.alive and pod.Parent) then
					return
				end
				if not st.T then
					local e = S.enemy(u, 45)
					if not e then
						return
					end
					st.T = S.ground(G.pos(e))
					S.say(pod, "SEMI DI LOTO!", POD, 0.8)
				end
				local ang = n * math.pi * 0.5
				local spot = (n == 5) and st.T or S.ground(st.T + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.4)
				S.warn(spot, 2.3, 0.6, c)
				local from = pod.Position + UP * 0.6
				local seed = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = SEED, life = 1, cf = CFrame.new(from) })
				S.show("label", from + UP, { tx = "POP!", c = POD, size = 0.6 })
				S.fly(seed, from, spot + UP * 0.4, 0.6, 5, function()
					S.remove(seed)
					if not u.alive then
						return
					end
					S.fx("pop", { c = POD, pos = spot + UP * 0.5, r = 1.5 })
					S.hit(u, spot, 2.3, 3 * k, { knock = 8, up = 6, fx = item.fx, bag = bag })
				end)
			end } })
		end
		-- il baccello salta in testa al nemico
		S.seq({
			{ 2.3, function()
				if not (u.alive and pod.Parent) then
					return
				end
				local e = S.enemy(u, 45)
				local T = e and S.ground(G.pos(e)) or st.T
				if not T then
					S.fade(pod, 0.3)
					S.fade(pad, 0.3)
					return
				end
				S.warn(T, 3.2, 0.65, c)
				S.say(pod, "E ORA IO!", POD, 0.6)
				local from = pod.Position
				S.anim(0.65, function(a)
					if pod.Parent then
						local p = from:Lerp(T + UP * 0.8, a) + UP * (8 * 4 * a * (1 - a))
						pod.CFrame = CFrame.new(p) * CFrame.Angles(a * 8, 0, math.pi / 2)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", T + UP * 5, { tx = "TONF!", c = POD, size = 1.2 })
					S.show("confetti", T + UP * 3, { c = cP, c2 = Color3.fromRGB(255, 240, 245), n = 14 })
					S.hit(u, T, 3.2, 6 * k, { knock = 18, up = 12, fx = item.fx, bag = bag })
					S.fade(pod, 0.4)
				end)
				S.fade(pad, 0.8)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			bloom(ps, item)
		end,
	}
end
