-- TIROLESE (stella K, move): ti agganci alla carrucola e scivoli via come sempre. In piu' da te fino a dietro
-- al nemico si tende un cavo fra due pali del parco giochi (la striscia a terra e' l'avviso) e dalla cima
-- parte un COPERTONE appeso alla carrucola: "WIIIII!", scende a tutta velocita' e travolge chi c'e' sotto.
-- In fondo sbatte contro il fermo a molla, "DOING!", torna indietro su per il cavo e riscende per un
-- secondo giro. Poi si sgancia e rotola via: "ARRIVATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POLE = Color3.fromRGB(120, 85, 50)
	local CABLE = Color3.fromRGB(40, 40, 45)
	local TYRE = Color3.fromRGB(30, 30, 32)
	local ROPE = Color3.fromRGB(230, 200, 120)
	local DROP = 2.6

	local function zip(ps, item)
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
		local c1 = item.colors[1] or Color3.fromRGB(255, 210, 40)
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Ab = S.ground(P - d * 15 + side * 1.5)
		local Bb = S.ground(P + d * 8)
		local A = Ab + UP * 12
		local B = Bb + UP * 6.2
		local poleA = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.8, 0.8), color = POLE, mat = "Wood", life = 3.6 })
		local poleB = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.8, 0.8), color = POLE, mat = "Wood", life = 3.6 })
		local stopper = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, life = 3.6, cf = CFrame.new(B - (B - A).Unit * 1) })
		local cable = S.part({ size = Vector3.new(0.15, 0.15, (B - A).Magnitude), color = CABLE, mat = "Metal", life = 3.6, cf = CFrame.lookAt((A + B) / 2, B) })
		local trolley = S.part({ size = Vector3.new(0.6, 0.7, 1.1), color = c, mat = "Metal", life = 3.6 })
		local rope = S.part({ size = Vector3.new(0.12, DROP, 0.12), color = ROPE, life = 3.6 })
		local tyre = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 2.8, 2.8), color = TYRE, mat = "Rubber", life = 3.6 })
		-- s = posizione sul cavo (0 = in cima, 1 = in fondo), sw = dondolio del copertone
		local st = { s = 0.02, sw = 0, g = 0 }
		local function tyrePos()
			return A:Lerp(B, st.s) - UP * (DROP + 1.2)
		end
		S.loop(function(dt, t)
			if not tyre.Parent then
				return false
			end
			local h = 0.2 + 12 * st.g
			poleA.Size = Vector3.new(h, 0.8, 0.8)
			poleA.CFrame = CFrame.new(Ab + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			local h2 = 0.2 + 6.2 * st.g
			poleB.Size = Vector3.new(h2, 0.8, 0.8)
			poleB.CFrame = CFrame.new(Bb + UP * (h2 / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			local T = A:Lerp(B, st.s)
			trolley.CFrame = CFrame.lookAt(T, T + (B - A))
			local sw = CFrame.lookAt(T, T + d) * CFrame.Angles(st.sw, 0, 0)
			rope.CFrame = sw * CFrame.new(0, -DROP / 2, 0)
			if st.free then
				return true
			end
			tyre.CFrame = sw * CFrame.new(0, -DROP - 1.2, 0) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, 3.6)
		S.anim(0.3, function(a)
			st.g = S.ease.back(a)
		end)
		S.say(trolley, "CARRUCOLA PRONTA!", c, 0.7)
		-- la striscia a terra sotto il cavo: l'avviso (vale per tutti e due i passaggi)
		for i = 1, 3 do
			S.warn(S.ground(Ab:Lerp(Bb, 0.35 + i * 0.17)), 3.2, 2.3, c)
		end
		local function ride(s0, s1, time, ease, dmg, tag)
			local seen, prev = {}, tyrePos()
			S.anim(time, function(a)
				local w = ease(a)
				st.s = s0 + (s1 - s0) * w
				st.sw = (s1 > s0 and -0.5 or 0.5) * math.sin(math.pi * a)
				local p = tyrePos()
				if u.alive then
					S.sweep(u, prev, p, 2.2, dmg, { knock = 26, up = 12, fx = item.fx, bag = bag }, seen)
				end
				prev = p
			end, function()
				if tag and u.alive then
					S.show("label", tyrePos() + UP * 4, { tx = tag, c = c, size = 1 })
				end
			end)
		end
		S.seq({
			{ 0.55, function()
				if not u.alive then
					return
				end
				S.say(tyre, "WIIIII!", c, 0.8)
				ride(0.02, 0.93, 0.6, function(a)
					return a * a
				end, 8 * k, "DOING!")
			end },
			{ 1.2, function()
				S.shake(B, 0.5)
				ride(0.93, 0.45, 0.5, S.ease.out, 5 * k, nil)
			end },
			{ 1.75, function()
				if u.alive then
					S.say(tyre, "ANCORA!", c, 0.6)
				end
				ride(0.45, 0.93, 0.45, function(a)
					return a * a
				end, 4 * k, "DOING!")
			end },
			{ 2.3, function()
				S.say(tyre, "ARRIVATO!", c1, 0.8)
				S.remove(rope)
				st.free = true
				local p0 = tyre.Position
				S.fly(tyre, p0, S.ground(p0 + d * 6) + UP * 1.4, 0.5, 2, function()
					S.fade(tyre, 0.3)
				end, 1.5)
			end },
			{ 2.9, function()
				S.fade(poleA, 0.4)
				S.fade(poleB, 0.4)
				S.fade(cable, 0.4)
				S.fade(trolley, 0.4)
				S.fade(stopper, 0.4)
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
				zip(ps, item)
			end, "tirolese")
		end,
	}
end
