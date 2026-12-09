-- TARANTELLA (stella I, aura): il ballo veloce che ti fa correre e agita chi ti sta vicino resta. In piu'
-- un RAGNETTO BALLERINO salta fuori dalle tue mani e atterra davanti al nemico: con le otto zampe batte il
-- ritmo sempre piu' in fretta, "TA-TA-TA-TA!", e gira in tondo come una trottola dentro il cerchio rosso.
-- Ogni giro veloce pizzica i piedi a chi e' li'; alla fine fa un saltone sul nemico, "PIZZICO!", e il
-- ballo gli resta addosso: si agita tutto, avvelenato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BROWN = Color3.fromRGB(110, 70, 40)
	local RED = Color3.fromRGB(220, 50, 50)

	local function dance(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or BROWN
		local c2 = item.colors[2] or RED
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local R = 5
		local from = u.root.Position + UP * 2
		local land = P + G.flatDir(P, G.pos(u)) * 3
		-- il ragnetto: corpo, testa con occhi, 8 zampe
		local body = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.3, 2), color = c1, mat = "Fabric", life = 3.4, cf = CFrame.new(from) })
		local stripe = S.part({ size = Vector3.new(1.9, 0.2, 0.4), color = c2, life = 3.4 })
		local legs = {}
		for i = 1, 8 do
			legs[i] = S.part({ size = Vector3.new(0.18, 0.18, 1.6), color = c1, life = 3.4 })
		end
		local st = { pos = from, speed = 0, spin = 0, tap = 0, orbit = 0 }
		S.fly(body, from, land + UP * 0.9, 0.45, 5, function()
			st.landed = true
			S.fx("jump", { c = c1, pos = land })
		end)
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			st.tap = st.tap + dt * (6 + st.speed * 20)
			st.spin = st.spin + dt * st.speed * 9
			if st.landed then
				st.orbit = st.orbit + dt * st.speed * 4
				local off = land - P
				local a = math.atan2(off.Z, off.X) + st.orbit
				st.pos = P + Vector3.new(math.cos(a), 0, math.sin(a)) * off.Magnitude + UP * (0.9 + math.abs(math.sin(st.tap)) * 0.4)
				body.CFrame = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
			end
			local base = body.CFrame
			stripe.CFrame = base * CFrame.new(0, 0.62, 0)
			for i = 1, 8 do
				local side = (i <= 4) and 1 or -1
				local j = (i - 1) % 4
				local kick = math.sin(st.tap + i * 1.3) * 0.5
				legs[i].CFrame = base * CFrame.Angles(0, (j - 1.5) * 0.45 * side, 0) * CFrame.new(side * 1.1, -0.2, 0)
					* CFrame.Angles(kick, math.pi / 2, 0)
			end
			return t < 3.3
		end, 3.4)
		S.say(u.model, "BALLA, RAGNETTO!", c2, 0.8)
		S.seq({
			{ 0.5, function()
				if not u.alive then
					return
				end
				S.warn(P, R, 1.4, c)
				S.show("label", P + UP * 5, { tx = "TA-TA-TA-TA!", c = c2, size = 0.9 })
				S.anim(1.4, function(a)
					st.speed = a
				end)
			end },
			{ 1.2, function()
				if u.alive then
					S.show("ring", P + UP * 0.3, { c = c, r = R })
					S.hit(u, P, R, 3 * k, { knock = 4, fx = item.fx, bag = bag })
				end
			end },
			{ 1.7, function()
				if u.alive then
					S.show("ring", P + UP * 0.3, { c = c, r = R })
					S.hit(u, P, R, 3 * k, { knock = 4, fx = item.fx, bag = bag })
					S.warn(P, 3.5, 0.6, c2)
				end
			end },
			-- il saltone finale sul nemico
			{ 2.0, function()
				if not body.Parent then
					return
				end
				st.landed = false
				S.fly(body, st.pos, P + UP * 1.2, 0.3, 4)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "PIZZICO!", c = c, size = 1.3 })
				S.fx("pop", { c = c2, pos = P + UP, r = 3 })
				local _, list = S.hit(u, P, 3.5, 7 * k, { knock = 12, up = 14, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.8, 1, u)
				end
			end },
			{ 2.7, function()
				S.fade(body, 0.4)
				S.fade(stripe, 0.4)
				for i = 1, 8 do
					S.fade(legs[i], 0.4)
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
			dance(ps, item)
		end,
	}
end
