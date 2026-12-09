-- CAPPELLINO CON L'ELICA (stella Q, buff): gira l'elica e voli via sopra a tutti, come sempre. In piu' un
-- CAPPELLINO A SPICCHI gigante con l'elica plana sul nemico (il cerchio e' l'avviso) e gli si infila in
-- testa: "TAC!". L'elica parte da sola, "FRRRRR!", gira sempre piu' veloce e se lo porta su in aria che
-- scalcia. Poi tossisce, "PUT... PUT... PUF!", l'elica si stacca e vola via come una trottola, e lui
-- ricade giu' nel secondo cerchio: "TONF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 50)
	local YELLOW = Color3.fromRGB(255, 215, 60)
	local BLUE = Color3.fromRGB(60, 130, 230)
	local GREEN = Color3.fromRGB(80, 190, 90)

	local function copter(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or RED
		local c2 = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local L = 4
		local cols = { c1, c2, BLUE, GREEN }
		local slices = {}
		for i = 1, 4 do
			slices[i] = S.part({ shape = "Ball", size = Vector3.new(3.2, 3.2, 3.2), color = cols[i], mat = "Fabric", life = L })
		end
		local visor = S.part({ size = Vector3.new(2.6, 0.2, 1.6), color = c1, life = L })
		local stick = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.3, 0.3), color = Color3.fromRGB(200, 200, 205), mat = "Metal", life = L })
		local bladeA = S.part({ size = Vector3.new(4.6, 0.12, 0.8), color = c2, life = L })
		local bladeB = S.part({ size = Vector3.new(4.6, 0.12, 0.8), color = c1, life = L })
		-- pos: dove sta il cappellino; spin: giri dell'elica; free: elica staccata (vola per conto suo)
		local st = { pos = G.pos(u) + UP * 8, spin = 0, rate = 4, free = nil, on = false }
		S.loop(function(dt, t)
			if not visor.Parent then
				return false
			end
			if st.on and e.alive then
				st.pos = G.pos(e) + UP * 2.6
			end
			st.spin = st.spin + st.rate * dt
			local cf = CFrame.new(st.pos)
			for i = 1, 4 do
				local a = (i - 0.5) * math.pi / 2
				slices[i].CFrame = cf * CFrame.new(math.cos(a) * 0.35, 0, math.sin(a) * 0.35)
			end
			visor.CFrame = cf * CFrame.new(0, -0.9, -1.8)
			local top = st.free or (st.pos + UP * 2)
			stick.CFrame = CFrame.new(st.pos + UP * 1.6) * CFrame.Angles(0, 0, math.pi / 2)
			bladeA.CFrame = CFrame.new(top + UP * 0.4) * CFrame.Angles(0, st.spin, 0)
			bladeB.CFrame = CFrame.new(top + UP * 0.4) * CFrame.Angles(0, st.spin + math.pi / 2, 0)
			return u.alive
		end, L)
		local from = st.pos
		S.anim(0.6, function(a)
			st.pos = from:Lerp(P + UP * 3.2, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 4
		end)
		S.warn(P, 3.4, 0.65, c)
		S.seq({
			{ 0.65, function()
				if not (u.alive and e.alive) then
					return
				end
				st.on = true
				S.show("label", P + UP * 7, { tx = "TAC!", c = c1, size = 1.1 })
				S.hit(u, P, 3.4, 4 * k, { knock = 0, up = 34, fx = item.fx, bag = bag })
				S.status(e, "lift", 1.4)
				S.say(bladeA, "FRRRRR!", c2, 1)
				S.anim(0.55, function(a)
					st.rate = 4 + 40 * a
				end)
			end },
			{ 1.25, function()
				S.say(bladeA, "PUT... PUT...", Color3.fromRGB(240, 240, 240), 0.6)
				S.show("smoke", st.pos + UP * 2, { c = Color3.fromRGB(200, 200, 200), n = 4 })
				S.anim(0.5, function(a)
					st.rate = 44 * (1 - a) + 6 * math.sin(a * 30)
				end)
				S.warn(P, 3.8, 0.9, c)
			end },
			{ 1.6, function()
				S.show("label", st.pos + UP * 4, { tx = "PUF!", c = c2, size = 1 })
				local f0 = st.pos + UP * 2
				st.free = f0
				st.rate = 30
				S.anim(1, function(a)
					st.free = f0 + UP * 12 * a + Vector3.new(math.sin(a * 9) * 3, 0, a * 6)
				end)
			end },
			{ 1.85, function()
				st.on = false
				local p0 = st.pos
				S.anim(0.28, function(a)
					st.pos = p0:Lerp(P + UP * 3, a * a)
				end)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TONF!", c = c1, size = 1.3 })
				S.fx("thud", { pos = P, r = 3.8 })
				S.hit(u, P, 3.8, 8 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 2.7, function()
				for i = 1, 4 do
					S.fade(slices[i], 0.5)
				end
				S.fade(visor, 0.5)
				S.fade(stick, 0.5)
				S.fade(bladeA, 0.5)
				S.fade(bladeB, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				copter(ps, item)
			end, "cappellino_elica")
		end,
	}
end
