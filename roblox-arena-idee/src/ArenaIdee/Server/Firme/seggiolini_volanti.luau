-- SEGGIOLINI VOLANTI (stella M, aura): la zona che respinge e la corsa veloce restano. In piu' sopra di te
-- si pianta la giostra a catene: un tettuccio a spicchi e sei seggiolini che girano sempre piu' larghi.
-- Poi il tettuccio si INCLINA come un'onda verso il nemico: dal lato basso i seggiolini sfiorano terra e
-- spazzano il cerchio acceso, "WHEEE!" a ogni passaggio. Alla fine "TUTTI GIU'!": le catene si sganciano e
-- i seggiolini volano a raggiera; tre piombano attorno al nemico nei loro cerchietti, "PLONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHAIN = Color3.fromRGB(170, 170, 180)
	local NS = 6
	local DROP = 6

	local function ride(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or Color3.fromRGB(110, 190, 255)
		local cB = item.colors[2] or Color3.fromRGB(255, 215, 60)
		local c = G.fxColor(item.fx, cB)
		local C0 = S.ground(G.pos(u))
		local e = S.enemy(u, 30)
		local P = S.ground(e and G.pos(e) or S.front(u, 12))
		local td = G.flatDir(C0, P)
		local dist = math.clamp((P - C0).Magnitude, 6, 16)
		local C = C0 + UP * 10
		local T = 3.9
		local roof = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 9, 9), color = cA, life = T })
		local top = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = cB, life = T })
		local mast = S.part({ shape = "Cylinder", size = Vector3.new(10, 0.8, 0.8), color = CHAIN, mat = "Metal", life = T, cf = CFrame.new(C0 + UP * 5) * CFrame.Angles(0, 0, math.pi / 2) })
		local chains, seats = {}, {}
		for i = 1, NS do
			chains[i] = S.part({ size = Vector3.new(0.15, DROP, 0.15), color = CHAIN, mat = "Metal", life = T })
			seats[i] = { p = S.part({ size = Vector3.new(1.5, 1.2, 1.3), color = (i % 2 == 0) and cA or cB, life = T }), free = false }
		end
		-- a0: fase scelta perche' un seggiolino passi sopra il nemico a 1.2, 1.7 e 2.2 s
		local a0 = math.atan2(td.Z, td.X)
		local w = (2 * math.pi / NS) / 0.5
		local axis = Vector3.new(-td.Z, 0, td.X)
		local st = { r = 4.5, tilt = 0 }
		S.loop(function(dt, t)
			if not (roof.Parent and u.alive) then
				return false
			end
			local tilt = CFrame.new(C) * CFrame.fromAxisAngle(axis, -st.tilt)
			roof.CFrame = tilt * CFrame.Angles(0, 0, math.pi / 2)
			top.CFrame = tilt * CFrame.new(0, 0.9, 0)
			local ang = a0 + w * (t - 1.2)
			for i = 1, NS do
				local s = seats[i]
				local a = ang + i * 2 * math.pi / NS
				local hang = tilt * CFrame.new(math.cos(a) * 4.2, 0, math.sin(a) * 4.2)
				local seatPos = Vector3.new(C.X + math.cos(a) * st.r, 0, C.Z + math.sin(a) * st.r)
				local lowY = hang.Position.Y - DROP
				seatPos = Vector3.new(seatPos.X, math.max(C0.Y + 1, lowY), seatPos.Z)
				local link = seatPos - hang.Position
				chains[i].CFrame = CFrame.lookAt((hang.Position + seatPos) / 2, seatPos) * CFrame.Angles(math.pi / 2, 0, 0)
				chains[i].Size = Vector3.new(0.15, link.Magnitude, 0.15)
				if not s.free then
					s.p.CFrame = CFrame.new(seatPos) * CFrame.Angles(0, -a, 0)
				end
			end
			return t < T - 0.05
		end, T)
		S.say(C + UP * 2, "SI GIRA!", cA, 0.7)
		S.anim(0.6, function(a)
			st.r = 4.5 + (dist - 4.5) * a
		end)
		G.after(0.45, function()
			if not u.alive then
				return
			end
			S.warn(P, 4, 1.8, c)
			S.show("label", C + UP * 3, { tx = "ONDA!", c = cB, size = 1 })
			S.anim(0.5, function(a)
				st.tilt = 0.55 * a
			end)
		end, "seggiolini onda")
		for n = 0, 2 do
			G.after(1.2 + n * 0.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 4, { tx = "WHEEE!", c = cA, size = 0.8 + n * 0.15 })
				S.fx("cone", { c = c, dir = Vector3.new(-td.Z, 0, td.X), from = P, range = 4 })
				S.hit(u, P, 4, 3 * k, { knock = 16, up = 5, fx = item.fx, bag = bag })
			end, "seggiolini passaggio")
		end
		-- il gran finale: catene sganciate, seggiolini a raggiera
		G.after(2.45, function()
			if not (u.alive and roof.Parent) then
				return
			end
			S.say(C + UP * 2, "TUTTI GIU'!", cB, 0.8)
			local side = Vector3.new(-td.Z, 0, td.X)
			local spots = { P, P + side * 3.2, P - side * 3.2 }
			for i = 1, NS do
				local s = seats[i]
				s.free = true
				local to
				if i <= 3 then
					to = spots[i]
					S.warn(to, 2.8, 0.7, cB)
				else
					local a = i * 2 * math.pi / NS
					to = S.ground(C0 + Vector3.new(math.cos(a) * 18, 0, math.sin(a) * 18))
				end
				S.fly(s.p, s.p.Position, to + UP * 0.6, 0.7, 9, function()
					if i <= 3 and u.alive then
						S.show("label", to + UP * 3, { tx = "PLONK!", c = s.p.Color, size = 0.8 })
						S.fx("thud", { pos = to, r = 2.8 })
						S.hit(u, to, 2.8, ((i == 1) and 5 or 3) * k, { knock = 12, up = (i == 1) and 12 or 4, fx = item.fx, bag = bag })
					end
					S.fade(s.p, 0.4)
				end)
				S.fade(chains[i], 0.3)
			end
			S.anim(0.5, function(a)
				st.tilt = 0.55 * (1 - a)
			end)
		end, "seggiolini finale")
		G.after(3.3, function()
			for _, p in ipairs({ roof, top, mast }) do
				if p.Parent then
					S.fade(p, 0.5)
				end
			end
		end, "seggiolini fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				ride(ps, item)
			end, "seggiolini_volanti")
		end,
	}
end
