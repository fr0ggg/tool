-- CHA CHA CHA (stella P, move): il passo avanti, due indietro... e ti ritrovi da un'altra parte, come
-- sempre. Ma il nemico resta senza compagno di ballo, e allora arriva lui: un ATTACCAPANNI elegante col
-- cappello e la sciarpa, che scivola fino al nemico e si inchina, "MI CONCEDE?" (il cerchio e' l'avviso).
-- Poi lo fa ballare a forza: "UNO!" (lo tira avanti), "DUE!" (lo spinge indietro), "CHA-CHA-CHA!" (tre
-- spintine veloci di qua e di la') e infine "GIRAVOLTA!": lo fa girare come una trottola e lo lascia andare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(110, 70, 40)
	local RED = Color3.fromRGB(220, 40, 50)
	local YELLOW = Color3.fromRGB(255, 210, 50)
	local BLACK = Color3.fromRGB(25, 25, 30)

	local function partner(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.4, 0.4), color = WOOD, mat = "Wood", life = L })
		local footA = S.part({ size = Vector3.new(2.6, 0.3, 0.4), color = WOOD, mat = "Wood", life = L })
		local footB = S.part({ size = Vector3.new(0.4, 0.3, 2.6), color = WOOD, mat = "Wood", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = WOOD, mat = "Wood", life = L })
		local hat = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.3, 1.3), color = BLACK, life = L })
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 2.2, 2.2), color = BLACK, life = L })
		local scarf = S.part({ size = Vector3.new(0.5, 2.6, 0.25), color = cR, mat = "Fabric", life = L })
		-- st.pos = piede dell'attaccapanni, st.tilt = inchino/dondolo, st.spin = giravolta
		local st = { pos = P + side * 9, tilt = 0, roll = 0, spin = 0 }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			local base = CFrame.lookAt(st.pos, st.pos - side) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(st.tilt, 0, st.roll)
			pole.CFrame = base * CFrame.new(0, 3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			footA.CFrame = base * CFrame.new(0, 0.15, 0)
			footB.CFrame = base * CFrame.new(0, 0.15, 0)
			knob.CFrame = base * CFrame.new(0, 6.1, 0)
			hat.CFrame = base * CFrame.new(0, 6.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
			brim.CFrame = base * CFrame.new(0, 6.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			scarf.CFrame = base * CFrame.new(0.3, 4.6, -0.3) * CFrame.Angles(0, 0, math.sin(t * 6) * 0.25)
			return true
		end, L)
		local from = st.pos
		S.anim(0.4, function(a)
			st.pos = from:Lerp(P + side * 2.4, S.ease.out(a))
		end, function()
			S.say(knob, "MI CONCEDE?", cY, 0.7)
			S.anim(0.25, function(a)
				st.tilt = 0.5 * math.sin(a * math.pi)
			end)
		end)
		S.warn(P, 4.5, 1.1, c)
		-- un passo di danza: spinge chi e' sul cerchio nella direzione "verso"
		local function step(at, word, verso, dmg, size, extra)
			G.after(at, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = word, c = cY, size = size })
				st.roll = 0.25 * ((verso:Dot(side) >= 0) and -1 or 1)
				G.after(0.12, function()
					st.roll = 0
				end, "cha passo fine")
				local _, list = S.hit(u, P - verso * 2, 4.5, dmg * k, { knock = 7, fx = item.fx, bag = bag })
				if extra then
					for i = 1, #list do
						S.status(list[i].u, "confuse", 0.8)
					end
				end
			end, "cha passo")
		end
		step(0.7, "UNO!", -d, 2, 0.9)
		step(1.0, "DUE!", d, 2, 0.9)
		G.after(1.0, function()
			if u.alive then
				S.warn(P, 4.5, 0.75, c)
			end
		end, "cha avviso")
		step(1.3, "CHA!", side, 1.5, 0.8, true)
		step(1.45, "CHA!", -side, 1.5, 0.8, true)
		step(1.6, "CHA!", side, 1.5, 0.8, true)
		G.after(1.55, function()
			if u.alive then
				S.warn(P, 4.5, 0.6, c)
			end
		end, "cha avviso finale")
		G.after(2.15, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 8, { tx = "GIRAVOLTA!", c = cR, size = 1.4 })
			S.anim(0.5, function(a)
				st.spin = a * math.pi * 6
			end)
			S.show("ring", P, { c = cR, c2 = cY, r = 7 })
			S.show("confetti", P + UP * 4, { c = cR, c2 = cY, n = 12 })
			local _, list = S.hit(u, P, 4.5, 7 * k, { knock = 20, up = 10, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.show("glyphs", list[i].u, { tx = "♪", c = cY, n = 6, mode = "swirl" })
			end
		end, "cha giravolta")
		G.after(2.6, function()
			S.say(knob, "CHE BALLERINO!", cY, 0.5)
			local parts = { pole, footA, footB, knob, hat, brim, scarf }
			for i = 1, #parts do
				S.fade(parts[i], 0.3)
			end
		end, "cha via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- dopo il salto il nemico va ritrovato: si sceglie un attimo dopo
			G.after(0.2, function()
				partner(ps, item)
			end, "cha_cha_cha")
		end,
	}
end
