-- BRACCIO MAGNETICO (stella S, force): apri la mano e i nemici davanti ti volano incontro, come sempre. Al
-- primo uso e poi ogni tre sotto il nemico sale la vasca del GIOCO DELLA PESCA delle feste, coi pesciolini
-- di latta che girano e aprono la bocca, "GNAM! GNAM!". Dal tuo braccio parte una canna con una calamita
-- rossa a ferro di cavallo che cala su di lui (il cerchio e' l'avviso): "ABBOCCATO!", lo tira su e lo fa
-- dondolare... poi "TROPPO GROSSO! RIBUTTALO!" e lui ripiomba nella vasca: "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 40)
	local TUB = Color3.fromRGB(255, 200, 60)
	local WATER = Color3.fromRGB(70, 160, 240)
	local FISH = { Color3.fromRGB(255, 120, 60), Color3.fromRGB(120, 220, 90), Color3.fromRGB(240, 90, 200), Color3.fromRGB(90, 200, 230) }

	local function fishing(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.pescaT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local tub = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 9, 9), color = TUB, life = L })
		local water = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 8.2, 8.2), color = WATER, transp = 0.25, life = L })
		local fish = {}
		for i = 1, 4 do
			fish[i] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 1.6), color = FISH[i], mat = "Metal", life = L })
		end
		local rod = S.part({ size = Vector3.new(0.25, 0.25, 1), color = Color3.fromRGB(120, 80, 40), life = L })
		local line = S.part({ size = Vector3.new(0.08, 1, 0.08), color = Color3.fromRGB(240, 240, 240), life = L })
		local legA = S.part({ size = Vector3.new(0.6, 1.6, 0.6), color = cR, life = L })
		local legB = S.part({ size = Vector3.new(0.6, 1.6, 0.6), color = cR, life = L })
		local top = S.part({ size = Vector3.new(2, 0.6, 0.6), color = cR, life = L })
		local st = { y = -1.4, mag = 10, swing = 0 }
		S.loop(function(dt, t)
			if not (tub.Parent and u.alive) then
				return false
			end
			local base = P + UP * st.y
			tub.CFrame = CFrame.new(base + UP * 0.6) * CFrame.Angles(0, 0, math.pi / 2)
			water.CFrame = CFrame.new(base + UP * 1.15) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 4 do
				local a = t * 1.6 + i * math.pi / 2
				local q = base + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.2 + UP * (1.4 + math.abs(math.sin(t * 6 + i)) * 0.4)
				fish[i].CFrame = CFrame.lookAt(q, q + Vector3.new(-math.sin(a), 0.6, math.cos(a)))
			end
			local tip = P - d * 3 + UP * 11
			local M = P + UP * st.mag + side * st.swing
			local hand = G.pos(u) + UP * 1.5
			rod.Size = Vector3.new(0.25, 0.25, (tip - hand).Magnitude)
			rod.CFrame = CFrame.lookAt((hand + tip) / 2, tip)
			line.Size = Vector3.new(0.08, (tip - M).Magnitude, 0.08)
			line.CFrame = CFrame.lookAt((tip + M) / 2, M) * CFrame.Angles(math.pi / 2, 0, 0)
			local cf = CFrame.lookAt(M, M + d) * CFrame.Angles(0, 0, st.swing * 0.12)
			top.CFrame = cf * CFrame.new(0, 0.5, 0)
			legA.CFrame = cf * CFrame.new(-0.7, -0.5, 0)
			legB.CFrame = cf * CFrame.new(0.7, -0.5, 0)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.y = -1.4 * (1 - S.ease.back(a))
		end)
		S.say(P + UP * 5, "GNAM! GNAM!", FISH[1], 0.7)
		S.warn(P, 4, 0.9, c)
		S.seq({
			{ 0.3, function()
				S.anim(0.6, function(a)
					st.mag = 10 - 6.5 * S.ease.out(a)
				end)
			end },
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "ABBOCCATO!", c = cR, size = 1.2 })
				S.fx("force", { c = c, mode = "pull", pos = P + UP * 3, r = 4, time = 0.5 })
				S.hit(u, P, 4, 4 * k, { knock = -6, up = 16, stun = 1.6, fx = item.fx, bag = bag })
				S.anim(0.3, function(a)
					st.mag = 3.5 + 4 * a
				end)
				S.warn(P, 4, 1.5, c)
			end },
			{ 1.25, function()
				S.anim(0.7, function(a)
					st.swing = math.sin(a * math.pi * 3) * 2.5
				end)
				S.say(P + UP * 9, "DONDOLA...", WATER, 0.6)
			end },
			{ 1.55, function()
				if u.alive then
					S.hit(u, P, 4, 2 * k, { knock = 0, up = 6, stun = 0.8, fx = item.fx, bag = bag })
				end
			end },
			{ 1.95, function()
				S.say(P + UP * 9, "TROPPO GROSSO! RIBUTTALO!", cR, 0.8)
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "PLOF!", c = WATER, size = 1.4 })
				S.show("ring", P + UP * 1.2, { c = WATER, r = 6, n = 2 })
				S.show("props", P + UP * 1.5, { mode = "ball", c = WATER, n = 8 })
				S.hit(u, P, 4.5, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = bag })
				S.anim(0.4, function(a)
					st.mag = 7.5 + 4 * a
				end)
			end },
			{ 2.8, function()
				S.anim(0.35, function(a)
					st.y = -1.6 * a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.pescaT or 0) then
				return
			end
			fishing(ps, item, w)
		end,
	}
end
