-- VELA (stella P, force): la raffica a cono che scaraventa via resta. Al primo uso e poi ogni tre, accanto a
-- te si monta un CARRETTO A VELA con tre ruote: tu soffi "FFFUUU!", la vela si gonfia come una pancia e il
-- carretto parte a tutta velocita' sulla corsia segnata travolgendo chi c'e'. Arrivato oltre il nemico
-- inchioda, "STRAMBATA!": la vela gira di colpo dall'altra parte (il cerchio e' l'avviso) e la folata lo
-- solleva in aria. Il carretto si ribalta, "OPS!", e si sfascia in uno sbuffo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(245, 240, 225)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local DARK = Color3.fromRGB(40, 40, 45)

	local function cart(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.velaT = G.now() + 2.8
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or CREAM
		local c = G.fxColor(item.fx, Color3.fromRGB(170, 220, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = S.ground(G.pos(u) + d * 3 + side * 2.5)
		local Z = P + d * 4 + side * 2.5
		local L = 2.8
		local deck = S.part({ size = Vector3.new(2.6, 0.4, 4.6), color = WOOD, mat = "Wood", life = L })
		local wheels = {}
		for i = 1, 3 do
			wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.2, 1.2), color = DARK, life = L })
		end
		local mast = S.part({ size = Vector3.new(0.3, 6, 0.3), color = WOOD, life = L })
		local sail = S.part({ size = Vector3.new(0.15, 4.8, 3.2), color = cS, life = L })
		local belly = S.part({ shape = "Ball", size = Vector3.new(0.2, 4.4, 3), color = cS, life = L })
		local st = { pos = A, bulge = 0, swing = 0, roll = 0, tilt = 0 }
		S.loop(function(dt, t)
			if not deck.Parent then
				return false
			end
			st.roll = st.roll + dt * 6
			local F = S.face(st.pos + UP * 1, d) * CFrame.Angles(0, 0, st.tilt)
			deck.CFrame = F
			local wp = { Vector3.new(0, -0.4, -1.8), Vector3.new(-1.4, -0.4, 1.6), Vector3.new(1.4, -0.4, 1.6) }
			for i = 1, 3 do
				wheels[i].CFrame = F * CFrame.new(wp[i]) * CFrame.Angles(st.roll, 0, 0)
			end
			mast.CFrame = F * CFrame.new(0, 3.2, -0.6)
			local S0 = F * CFrame.new(0, 3.6, -0.6) * CFrame.Angles(0, st.swing, 0) * CFrame.new(0, 0, 1.7)
			sail.CFrame = S0
			belly.Size = Vector3.new(0.2 + 1.8 * st.bulge, 4.4, 3)
			belly.CFrame = S0 * CFrame.new(-0.9 * st.bulge * ((st.swing >= 0) and 1 or -1), 0, 0)
			return u.alive
		end, L)
		local lane = S.part({ size = Vector3.new(3.2, 0.12, (Z - A).Magnitude), cf = CFrame.lookAt((A + Z) / 2 + UP * 0.1, Z + UP * 0.1), color = c, neon = true, transp = 0.55, life = 0.85 })
		S.say(G.pos(u) + UP * 5, "FFFUUU!", c, 0.7)
		S.show("smoke", A - d * 2 + UP * 3, { c = c, n = 5 })
		S.anim(0.7, function(a)
			st.bulge = S.ease.out(a)
		end)
		S.warn(P, 4.5, 0.85, c)
		S.seq({
			{ 0.8, function()
				if not (u.alive and deck.Parent) then
					return
				end
				S.fade(lane, 0.2)
				S.show("label", A + UP * 6, { tx = "VIA!", c = cS, size = 0.9 })
				local seen = {}
				local prev = st.pos
				S.anim(0.4, function(a)
					st.pos = A:Lerp(Z, a)
					S.sweep(u, prev + UP, st.pos + UP, 2.6, 4 * k, { knock = 12, fx = item.fx, bag = bag }, seen)
					prev = st.pos
				end)
			end },
			{ 1.25, function()
				S.say(deck, "STRAMBATA!", cS, 0.6)
				S.warn(P + d * 1.5, 5, 0.6, c)
			end },
			{ 1.85, function()
				if not (u.alive and deck.Parent) then
					return
				end
				S.anim(0.2, function(a)
					st.swing = -1.6 * a
				end)
				S.fx("cone", { c = c, dir = -d, from = Z + UP * 2, range = 8 })
				S.hit(u, P + d * 1.5, 5, 7 * k, { knock = 18, up = 26, fx = item.fx, bag = bag })
			end },
			{ 2.15, function()
				S.say(deck, "OPS!", WOOD, 0.4)
				S.anim(0.3, function(a)
					st.tilt = 1.4 * S.ease.out(a)
				end)
			end },
			{ 2.45, function()
				S.show("smoke", st.pos + UP, { c = WOOD, n = 6 })
				S.show("props", st.pos + UP, { c = WOOD, n = 8, mode = "cube", size = 0.4 })
				for _, p in ipairs({ deck, mast, sail, belly, wheels[1], wheels[2], wheels[3] }) do
					S.fade(p, 0.25)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.velaT or 0) then
				return
			end
			cart(ps, item, w)
		end,
	}
end
