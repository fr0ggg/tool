-- ROSMARINO (stella S, buff): il rametto che ti da' forza resta. In piu' il rametto diventa una BACCHETTA DA
-- DIRETTORE D'ORCHESTRA che ti fluttua davanti: "TAP TAP!". Attorno al nemico spuntano da terra tre
-- PATATE ARROSTO con gli occhietti, pronte per il concerto. La bacchetta da' il tempo e il coro canta una
-- nota alla volta, sempre piu' acuta: "LA!", "LA!", "LAAA!" (ogni nota lo scuote). Poi tutte insieme
-- l'acuto finale, "LAAAAAA!", che lo spazza via tra le note. Inchino delle patate, e giu' sottoterra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(45, 95, 60)
	local LILAC = Color3.fromRGB(190, 150, 230)
	local SPUD = Color3.fromRGB(205, 160, 85)
	local EYE = Color3.fromRGB(30, 25, 20)
	local NOTES = { "LA!", "LA!", "LAAA!" }

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cL = item.colors[2] or LILAC
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		-- la bacchetta di rosmarino: stelo e due ciuffi di aghetti
		local stem = S.part({ size = Vector3.new(0.2, 0.2, 3), color = Color3.fromRGB(110, 80, 50), mat = "Wood", life = L })
		local tuft1 = S.part({ size = Vector3.new(0.9, 0.15, 1.2), color = cG, mat = "Grass", life = L })
		local tuft2 = S.part({ size = Vector3.new(0.7, 0.15, 1), color = cG, mat = "Grass", life = L })
		local spots = { P + side * 3.6, P - side * 3.6, P + d * 3.6 }
		local spuds, eyes = {}, {}
		for i = 1, 3 do
			spuds[i] = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.5, 1.6), color = SPUD, mat = "Sand", life = L })
			eyes[2 * i - 1] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = EYE, life = L })
			eyes[2 * i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = EYE, life = L })
		end
		local st = { beat = 0, y = { -2, -2, -2 }, sing = { 0, 0, 0 }, bow = 0 }
		S.loop(function(dt, t)
			if not stem.Parent then
				return false
			end
			local hand = G.pos(u) + d * 2.5 + UP * 3.5
			local cf = CFrame.lookAt(hand, hand + d) * CFrame.Angles(0.5 + math.sin(st.beat) * 0.6, math.cos(st.beat) * 0.4, 0)
			stem.CFrame = cf * CFrame.new(0, 0, -1.5)
			tuft1.CFrame = cf * CFrame.new(0, 0.1, -2.4)
			tuft2.CFrame = cf * CFrame.new(0, 0.1, -1.4) * CFrame.Angles(0, 0.6, 0)
			for i = 1, 3 do
				local s = spots[i]
				local look = Vector3.new(P.X, s.Y, P.Z)
				local pcf = CFrame.lookAt(s + UP * (0.75 + st.y[i] + st.sing[i] * 0.5), look) * CFrame.Angles(-st.bow, 0, 0)
				spuds[i].CFrame = pcf
				eyes[2 * i - 1].CFrame = pcf * CFrame.new(-0.35, 0.3, -0.75)
				eyes[2 * i].CFrame = pcf * CFrame.new(0.35, 0.3, -0.75)
			end
			return u.alive
		end, L)
		S.say(stem, "TAP TAP!", cG, 0.6)
		S.anim(0.3, function(a)
			st.beat = a * 8
		end)
		S.warn(P, 4.2, 1.8, c)
		local function sing(i, dmg, big)
			if not u.alive then
				return
			end
			S.anim(0.25, function(a)
				st.sing[i] = math.sin(a * math.pi)
				st.beat = st.beat + 0.3
			end)
			S.show("label", spots[i] + UP * (3 + i * 0.6), { tx = NOTES[i], c = cL, size = 0.8 + i * 0.15 })
			S.show("glyphs", spots[i] + UP * 2, { tx = "♪", c = cL, n = 3, mode = "rise" })
			S.hit(u, P, 4.2, dmg, { knock = big and 26 or 5, up = big and 12 or 0, fx = item.fx, bag = bag })
		end
		S.seq({
			{ 0.3, function()
				for i = 1, 3 do
					G.after(i * 0.08, function()
						S.fx("uproot", { pos = spots[i], r = 1.5 })
						S.anim(0.3, function(a)
							st.y[i] = -2 + 2 * S.ease.back(a)
						end)
					end, "rosmarino patata")
				end
			end },
			{ 0.9, function()
				sing(1, 3 * k)
			end },
			{ 1.3, function()
				sing(2, 3 * k)
				S.warn(P, 4.5, 1.1, c)
			end },
			{ 1.7, function()
				sing(3, 3 * k)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.anim(0.4, function(a)
					for i = 1, 3 do
						st.sing[i] = math.sin(a * math.pi) * 1.4
					end
					st.beat = st.beat + 0.5
				end)
				S.show("label", P + UP * 7, { tx = "LAAAAAA!", c = cL, size = 1.4 })
				S.show("glyphs", P + UP * 3, { tx = "♪", c = cL, n = 10, mode = "spin" })
				S.show("ring", P + UP, { c = cL, r = 6, dur = 0.4 })
				local _, list = S.hit(u, P, 4.5, 8 * k, { knock = 28, up = 12, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1)
				end
			end },
			{ 2.85, function()
				S.say(spuds[3], "INCHINO!", SPUD, 0.5)
				S.anim(0.25, function(a)
					st.bow = 0.6 * a
				end)
			end },
			{ 3.05, function()
				S.anim(0.3, function(a)
					for i = 1, 3 do
						st.y[i] = -2.5 * a
					end
				end)
				S.fade(stem, 0.3)
				S.fade(tuft1, 0.3)
				S.fade(tuft2, 0.3)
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
				go(ps, item)
			end, "rosmarino")
		end,
	}
end
