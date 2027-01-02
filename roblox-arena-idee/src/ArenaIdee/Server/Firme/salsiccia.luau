-- SALSICCIA (stella F, arma): la catena di salsicce frusta come sempre. Ogni terzo colpo arriva di corsa
-- un CAGNOLINO goloso: "BAU!", addenta l'ultima salsiccia e scappa via felice. Tu tieni l'altro capo, la
-- catena si tende rasoterra e il cagnolino corre dietro al nemico e poi taglia di traverso (il cerchio e'
-- l'avviso): la catena tesa gli spazza le caviglie, "INCIAMPO!", e lui fa una capriola. Il cagnolino
-- molla la presa e se ne va scodinzolando: "BAU BAU!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MEAT = Color3.fromRGB(205, 110, 90)
	local PINK = Color3.fromRGB(255, 160, 170)
	local FUR = Color3.fromRGB(235, 225, 205)
	local SPOT = Color3.fromRGB(120, 80, 50)
	local N = 6

	local function puppy(ps, item, w)
		local u = ps.unit
		local e = S.enemy(u, 24)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or MEAT
		local c2 = item.colors[2] or PINK
		local c = G.fxColor(item.fx, c2)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local D = (P - A).Magnitude
		local L = 2.4
		local links = {}
		for i = 1, N do
			links[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.3, 0.6, 0.6), color = (i % 2 == 0) and c2 or c1, life = L })
		end
		local dog = {
			body = S.part({ size = Vector3.new(1, 0.9, 1.8), color = FUR, life = L }),
			head = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = FUR, life = L }),
			ear = S.part({ size = Vector3.new(1.2, 0.5, 0.25), color = SPOT, life = L }),
			tail = S.part({ size = Vector3.new(0.2, 0.2, 0.8), color = SPOT, life = L }),
			legA = S.part({ size = Vector3.new(0.25, 0.6, 0.25), color = SPOT, life = L }),
			legB = S.part({ size = Vector3.new(0.25, 0.6, 0.25), color = SPOT, life = L }),
		}
		-- pos = cagnolino, look = verso dove corre, held = tiene la catena
		local st = { pos = A + side * 5 + d * 1, look = -side, held = true, run = 0 }
		S.loop(function(dt, t)
			if not dog.body.Parent then
				return false
			end
			local lk = (st.look.Magnitude > 0.1) and st.look or d
			local hop = math.abs(math.sin(t * 18)) * 0.3 * st.run
			local cf = CFrame.lookAt(st.pos + UP * (0.9 + hop), st.pos + UP * (0.9 + hop) + lk)
			dog.body.CFrame = cf
			dog.head.CFrame = cf * CFrame.new(0, 0.5, -1.1)
			dog.ear.CFrame = cf * CFrame.new(0, 0.9, -1.1) * CFrame.Angles(0, 0, math.sin(t * 14) * 0.3)
			dog.tail.CFrame = cf * CFrame.new(0, 0.4, 1.1) * CFrame.Angles(0.6, math.sin(t * 30) * 0.8, 0)
			local s = math.sin(t * 24) * 0.6 * st.run
			dog.legA.CFrame = cf * CFrame.new(0, -0.6, -0.5) * CFrame.Angles(s, 0, 0)
			dog.legB.CFrame = cf * CFrame.new(0, -0.6, 0.5) * CFrame.Angles(-s, 0, 0)
			-- catena: dal tuo pugno alla bocca del cagnolino, rasoterra
			local hand = (u.alive and S.ground(G.pos(u)) or A) + UP * 0.9
			local mouth = st.held and (cf * CFrame.new(0, 0.2, -1.6)).Position or (hand + (st.pos - hand) * 0.4)
			for i = 1, N do
				local a0 = (i - 1) / N
				local a1 = i / N
				local p0 = hand:Lerp(mouth, a0)
				local p1 = hand:Lerp(mouth, a1)
				local mid = (p0 + p1) / 2
				if (p1 - p0).Magnitude > 0.05 then
					links[i].CFrame = CFrame.lookAt(mid, p1) * CFrame.Angles(0, math.pi / 2, 0)
				else
					links[i].CFrame = CFrame.new(mid)
				end
			end
			return u.alive
		end, L)
		S.say(dog.head, "BAU!", SPOT, 0.5)
		S.warn(P, 3.5, 1.0, c)
		local seen = {}
		local B1 = P + d * 5 + side * 4
		local B2 = P + d * 5 - side * 6
		local function run(from, to, t, sweep, done)
			S.anim(t, function(a)
				local q = from:Lerp(to, a)
				local dv = q - st.pos
				if Vector3.new(dv.X, 0, dv.Z).Magnitude > 0.05 then
					st.look = Vector3.new(dv.X, 0, dv.Z).Unit
				end
				st.pos = q
				if sweep and u.alive and st.held then
					local hand = S.ground(G.pos(u)) + UP * 0.9
					local hit = S.sweep(u, hand, q + UP * 0.9, 1.2, 7 * k, { knock = 10, up = 16, stun = 0.6, fx = item.fx, bag = bag }, seen)
					for i = 1, #hit do
						S.show("label", G.pos(hit[i]) + UP * 5, { tx = "INCIAMPO!", c = c2, size = 1.2 })
						S.show("glyphs", G.pos(hit[i]) + UP * 4, { tx = "*", c = Color3.fromRGB(255, 230, 80), mode = "spin", n = 4 })
					end
				end
			end, done)
		end
		st.run = 1
		run(st.pos, B1, math.max(0.6, 0.7 * D / 14), false, function()
			S.say(dog.head, "GRRR!", SPOT, 0.3)
			run(B1, B2, 0.45, true, function()
				st.held = false
				S.say(dog.head, "BAU BAU!", SPOT, 0.5)
				run(B2, B2 + d * 6 - side * 4, 0.5, false)
				for i = 1, N do
					S.fade(links[i], 0.4)
				end
				for _, p in pairs(dog) do
					S.fade(p, 0.6)
				end
			end)
		end)
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (w and u and u.alive and u.root) then
				return
			end
			if (w.n or 1) % 3 == 0 then
				puppy(ps, item, w)
			end
		end,
	}
end
