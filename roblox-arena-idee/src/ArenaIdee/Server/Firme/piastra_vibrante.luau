-- PIASTRA VIBRANTE (stella N, aura): il terreno trema attorno a te e tu ti corazzi, come sempre. In piu'
-- parte da sola la piastra vibrante gialla, col manubrio che sbatacchia: "T-T-T-TREMO TUTTO!". Corre
-- traballando lungo la corsia accesa fino al nemico, gli si ferma addosso (cerchio d'avviso) e "BRR! BRR!
-- BRRR!": tre scosse che lo pigiano come un marciapiede nuovo. Alla fine lo spiana del tutto e lo fa
-- rimbalzare via basso basso: "LISCIO COME UN BILIARDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 195, 30)
	local DARK = Color3.fromRGB(60, 60, 65)

	local function compact(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YEL
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, Color3.fromRGB(190, 140, 80))
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		A = A + d * 3
		local L = 3.8
		local plate = S.part({ size = Vector3.new(3.4, 0.5, 4), color = cD, mat = "Metal", life = L })
		local motor = S.part({ size = Vector3.new(2.4, 1.6, 2), color = cY, life = L })
		local railA = S.part({ size = Vector3.new(0.25, 0.25, 3.6), color = cD, mat = "Metal", life = L })
		local railB = S.part({ size = Vector3.new(0.25, 0.25, 3.6), color = cD, mat = "Metal", life = L })
		local grip = S.part({ size = Vector3.new(2.4, 0.3, 0.3), color = Color3.fromRGB(30, 30, 30), life = L })
		local st = { pos = A, buzz = 0.08 }
		S.loop(function(dt, t)
			if not plate.Parent then
				return false
			end
			local j = Vector3.new(math.sin(t * 53) * st.buzz, math.abs(math.sin(t * 71)) * st.buzz * 2, math.cos(t * 47) * st.buzz)
			local F = S.face(st.pos + UP * 0.3 + j, d)
			plate.CFrame = F
			motor.CFrame = F * CFrame.new(0, 1.05, 0.2)
			local h = F * CFrame.new(0, 1.6, 2.6) * CFrame.Angles(-0.7 + math.sin(t * 60) * st.buzz, 0, 0)
			railA.CFrame = h * CFrame.new(0.9, 0, 0)
			railB.CFrame = h * CFrame.new(-0.9, 0, 0)
			grip.CFrame = h * CFrame.new(0, 0, 1.8)
			return true
		end, L)
		S.say(motor, "T-T-T-TREMO TUTTO!", cY, 0.8)
		-- avviso della corsia: tre cerchi dal punto di partenza al nemico
		for i = 1, 3 do
			S.warn(A:Lerp(P, i / 3), 2.6, 0.65, c)
		end
		local seen = {}
		S.seq({
			{ 0.65, function()
				if not (u.alive and plate.Parent) then
					return
				end
				st.buzz = 0.18
				local last = st.pos
				S.anim(0.7, function(a)
					st.pos = A:Lerp(P, a)
					S.sweep(u, last, st.pos, 2.6, 4 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = bag }, seen)
					last = st.pos
				end)
				S.show("smoke", A + UP, { c = c, n = 5 })
			end },
			{ 1.35, function()
				S.say(motor, "ORA COMPATTO!", cY, 0.6)
				S.warn(P, 3.5, 0.6, c)
				st.buzz = 0.1
			end },
		})
		local words = { "BRR!", "BRR!", "BRRR!" }
		for i = 1, 3 do
			G.after(1.95 + (i - 1) * 0.3, function()
				if not (u.alive and plate.Parent) then
					return
				end
				st.buzz = 0.35
				S.show("label", P + UP * (5 + i), { tx = words[i], c = cY, size = 0.7 + i * 0.15 })
				S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
				S.shake(P, 0.6)
				S.fx("quake", { pos = P, r = 3.5 })
			end, "piastra scossa")
		end
		S.seq({
			{ 2.85, function()
				if not (u.alive and plate.Parent) then
					return
				end
				st.buzz = 0.05
				S.show("label", P + UP * 8, { tx = "LISCIO COME UN BILIARDO!", c = cY, size = 1 })
				local n, list = S.hit(u, P, 3.5, 6 * k, { knock = 12, up = 14, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "shrink", 2.5, 0.6, u)
				end
				S.part({ shape = "Cylinder", size = Vector3.new(0.12, 7, 7), color = Color3.fromRGB(110, 110, 115), mat = "Slate", life = 1.5,
					cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
			end },
			{ 3.2, function()
				local a0 = st.pos
				S.anim(0.4, function(a)
					st.pos = a0 + d * 5 * a
				end)
				S.fade(plate, 0.4)
				S.fade(motor, 0.4)
				S.fade(railA, 0.4)
				S.fade(railB, 0.4)
				S.fade(grip, 0.4)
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
				compact(ps, item)
			end, "piastra vibrante")
		end,
	}
end
