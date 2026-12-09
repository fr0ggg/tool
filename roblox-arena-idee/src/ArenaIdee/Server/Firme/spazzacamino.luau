-- SPAZZACAMINO (stella K, aura): la nuvola di fuliggine scossa dalla spazzola resta. In piu' dietro al nemico
-- spunta da terra un COMIGNOLO di mattoni: "C'E' DA SPAZZARE!". Dalla cima esce il riccio nero della
-- spazzola che gira, "SPAZZ! SPAZZ!", e fa cadere tre palle di fuliggine sui loro cerchi. Poi il comignolo
-- si gonfia, trema e sbuffa giu' una nuvolona nera sul nemico: "FULIGGINE!", che lo lascia stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRICK = Color3.fromRGB(170, 70, 50)
	local SOOT = Color3.fromRGB(30, 30, 32)
	local GREY = Color3.fromRGB(90, 90, 95)
	local H = 8

	local function sweep(ps, item)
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
		local cB = item.colors[2] or BRICK
		local c = G.fxColor(item.fx, GREY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = S.ground(P + d * 4)
		local L = 3
		local stack = S.part({ size = Vector3.new(3, H, 3), color = cB, mat = "Brick", life = L })
		local cap = S.part({ size = Vector3.new(3.8, 0.7, 3.8), color = GREY, mat = "Concrete", life = L })
		local rod = S.part({ size = Vector3.new(0.25, 3, 0.25), color = Color3.fromRGB(120, 85, 50), mat = "Wood", life = L })
		local brush = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = item.colors[1] or SOOT, mat = "Fabric", life = L })
		local bristles = {}
		for i = 1, 6 do
			bristles[i] = S.part({ size = Vector3.new(3.2, 0.2, 0.2), color = SOOT, life = L })
		end
		local st = { y = -H - 1, b = -2, ang = 0, puff = 1 }
		S.loop(function(dt, t)
			if not stack.Parent then
				return false
			end
			st.ang = st.ang + dt * 14
			local base = CFrame.new(C + UP * st.y)
			local s = st.puff
			stack.Size = Vector3.new(3 * s, H, 3 * s)
			stack.CFrame = base * CFrame.new(math.sin(t * 50) * (s - 1) * 0.4, H / 2, 0)
			cap.CFrame = base * CFrame.new(0, H + 0.35, 0)
			local top = base * CFrame.new(0, H + 0.7 + st.b, 0) * CFrame.Angles(0, st.ang, 0)
			rod.CFrame = top * CFrame.new(0, -1.5, 0)
			brush.CFrame = top * CFrame.new(0, 0.6, 0)
			for i = 1, 6 do
				bristles[i].CFrame = top * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, i * math.pi / 6, (i % 2) * 0.6 - 0.3)
			end
			return t < L - 0.05
		end, L)
		S.anim(0.35, function(a)
			st.y = (-H - 1) * (1 - S.ease.out(a))
		end)
		S.say(stack, "C'E' DA SPAZZARE!", c, 0.8)
		local spots = { P + side * 2.4, P - side * 2.4, P - d * 2.4 }
		S.seq({
			{ 0.35, function()
				S.anim(0.25, function(a)
					st.b = -2 + 3.5 * S.ease.back(a)
				end)
				S.show("label", C + UP * (H + 5), { tx = "SPAZZ! SPAZZ!", c = SOOT, size = 0.9 })
				S.show("smoke", C + UP * (H + 2), { c = SOOT, n = 8 })
				for i = 1, 3 do
					S.warn(spots[i], 2.6, 0.7, c)
				end
			end },
			{ 0.55, function()
				for i = 1, 3 do
					local q = spots[i]
					local ball = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = SOOT, cf = CFrame.new(C + UP * (H + 2)), life = 1.2 })
					S.fly(ball, C + UP * (H + 2), q + UP * 0.6, 0.5, 5, function()
						S.fade(ball, 0.3)
						S.fx("poof", { c = SOOT, pos = q + UP, r = 2.5 })
						if u.alive then
							S.hit(u, q, 2.6, 2 * k, { knock = 4, slow = 1, fx = item.fx, bag = bag })
						end
					end)
				end
			end },
			{ 1.3, function()
				P = S.ground(G.pos(e))
				S.say(stack, "UH... UH... UUUH...", c, 0.7)
				S.warn(P, 5, 0.8, SOOT)
				S.anim(0.75, function(a)
					st.puff = 1 + 0.45 * a
				end)
			end },
			{ 2.1, function()
				st.puff = 1
				if not u.alive then
					return
				end
				S.fx("cloud", { c = SOOT, pos = P + UP * 2, r = 5, time = 1.2 })
				S.show("flash", P, { c = SOOT, r = 9 })
				S.show("label", P + UP * 7, { tx = "FULIGGINE!", c = SOOT, size = 1.3 })
				local _, list = S.hit(u, P, 5, 8 * k, { knock = 16, up = 8, stun = 0.9, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.show("tint", list[j].u, { c = SOOT, dur = 1.2 })
				end
			end },
			{ 2.4, function()
				S.say(brush, "TUTTO PULITO!", GREY, 0.6)
				S.anim(0.5, function(a)
					st.y = (-H - 1) * a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				sweep(ps, item)
			end, "spazzacamino")
		end,
	}
end
