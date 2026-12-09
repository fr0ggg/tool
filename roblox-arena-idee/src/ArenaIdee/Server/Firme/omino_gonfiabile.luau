-- OMINO GONFIABILE (stella M, summon): l'omino che balla e si fa guardare da tutti resta. In piu' proprio
-- accanto al nemico si gonfia un suo fratello gigante, "FUUUU!", tutto a anelli colorati, che si agita come
-- un matto davanti al negozio: "SALDI! SALDI!". Le braccia molli girano e lo schiaffeggiano due volte,
-- "FLAP!" (il cerchio e' l'avviso). Poi il ventilatore si spegne, "pfff...", l'omino si affloscia e gli
-- crolla addosso come un grosso spaghetto: "FLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FAN = Color3.fromRGB(60, 60, 70)
	local EYE = Color3.fromRGB(20, 20, 25)
	local NSEG = 4

	local function dance(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c1 = item.colors[1] or Color3.fromRGB(230, 50, 50)
		local c2 = item.colors[2] or Color3.fromRGB(255, 210, 40)
		local c = G.fxColor(item.fx, c1)
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P + side * 4.5)
		local fall = G.flatDir(Q, P)
		if fall.Magnitude < 0.1 then
			fall = -side
		end
		local L = 3.8
		local fan = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2.6, 2.6), color = FAN, mat = "Metal", life = L, cf = CFrame.new(Q + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2) })
		local segs = {}
		for i = 1, NSEG do
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1.7, 1.7), color = (i % 2 == 1) and c1 or c2, life = L })
		end
		local head = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = c2, life = L })
		local eyes = { S.part({ shape = "Ball", size = Vector3.new(0.4, 0.5, 0.4), color = EYE, life = L }), S.part({ shape = "Ball", size = Vector3.new(0.4, 0.5, 0.4), color = EYE, life = L }) }
		local arms = { S.part({ shape = "Cylinder", size = Vector3.new(4.5, 0.7, 0.7), color = c1, life = L }), S.part({ shape = "Cylinder", size = Vector3.new(4.5, 0.7, 0.7), color = c1, life = L }) }
		local st = { inf = 0.05, wild = 1, flop = 0, armSpin = 0 }
		S.loop(function(dt, t)
			if not fan.Parent then
				return false
			end
			st.armSpin = st.armSpin + dt * 9 * st.wild
			local cf = CFrame.lookAt(Q + UP * 1.2, Q + UP * 1.2 + fall) * CFrame.Angles(-st.flop * 1.45, 0, 0)
			local h = 2.2 * st.inf
			for i = 1, NSEG do
				local bend = math.sin(t * 7 + i * 1.3) * 0.22 * st.wild * (1 - st.flop)
				local twist = math.cos(t * 5 + i) * 0.15 * st.wild * (1 - st.flop)
				cf = cf * CFrame.Angles(twist, 0, bend)
				segs[i].CFrame = cf * CFrame.new(0, h / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				segs[i].Size = Vector3.new(math.max(0.2, h), 1.7, 1.7)
				if i == 2 then
					for j = 1, 2 do
						local sg = (j == 1) and 1 or -1
						local swing = st.armSpin * sg + j
						arms[j].CFrame = cf * CFrame.new(sg * 0.8, h * 0.8, 0) * CFrame.Angles(0, 0, sg * (0.6 + math.sin(swing) * 1.1)) * CFrame.new(sg * 2.2, 0, 0)
					end
				end
				cf = cf * CFrame.new(0, h, 0)
			end
			local hc = cf * CFrame.new(0, 1 * st.inf, 0) * CFrame.Angles(0, math.sin(t * 6) * 0.5 * st.wild, 0)
			head.CFrame = hc
			eyes[1].CFrame = hc * CFrame.new(-0.45, 0.25, -0.85)
			eyes[2].CFrame = hc * CFrame.new(0.45, 0.25, -0.85)
			return S.alive(rec)
		end, L)
		S.anim(0.4, function(a)
			st.inf = 0.05 + 0.95 * S.ease.back(a)
		end)
		S.say(Q + UP * 6, "FUUUU!", c2, 0.5)
		S.warn(P, 4, 1.0, c)
		local function flap(txt)
			if not (S.alive(rec) and u.alive) then
				return
			end
			st.wild = 2.5
			S.show("label", P + UP * 7, { tx = txt, c = c1, size = 1.2 })
			S.hit(u, P, 4, 4 * k, { knock = 12, fx = item.fx, bag = rec })
			G.after(0.25, function()
				st.wild = 1.3
			end, "omino calma")
		end
		S.seq({
			{ 0.45, function()
				S.show("bubble", Q + UP * 11, { tx = "SALDI! SALDI!", c = c2, dur = 0.9 })
			end },
			{ 1.0, function() flap("FLAP!") end },
			{ 1.1, function() S.warn(P, 4, 0.6, c) end },
			{ 1.7, function() flap("FLAP FLAP!") end },
			{ 2.0, function()
				st.wild = 0.4
				S.say(fan, "pfff...", FAN, 0.7)
				S.warn(P, 3.5, 0.75, c)
				S.anim(0.6, function(a)
					st.inf = 1 - 0.15 * a
				end)
			end },
			{ 2.6, function()
				S.anim(0.25, function(a)
					st.flop = a * a
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "FLOP!", c = c2, size = 1.4 })
					S.fx("thud", { pos = P, r = 3.5 })
					S.hit(u, P, 3.5, 8 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
				end)
			end },
			{ 3.3, function()
				for _, p in ipairs({ fan, head, eyes[1], eyes[2], arms[1], arms[2] }) do
					S.fade(p, 0.4)
				end
				for i = 1, NSEG do
					S.fade(segs[i], 0.4)
				end
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.3, function()
				dance(rec)
			end, "omino gonfiabile")
		end,
	}
end
