-- CARTINA TORNASOLE (stella O, aura): l'aura che confonde i nemici resta. In piu' sopra il nemico cala una
-- CARTINA TORNASOLE gigante: "TEST DEL PH!" e lo intinge con una cartinata in testa (il cerchio e'
-- l'avviso). La cartina risale e la punta cambia colore, rossa, blu, rossa... mentre accanto compare la
-- tabella dei colori con la freccia che corre avanti e indietro. Esito a sorpresa: "ACIDO!" e la cartina
-- lo schiaccia in una schiuma frizzante, oppure "BASICO!" e lo spazza via con una sventola di lato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 235, 200)
	local RED = Color3.fromRGB(235, 50, 60)
	local BLUE = Color3.fromRGB(50, 90, 230)
	local SCALE = {
		Color3.fromRGB(235, 50, 60), Color3.fromRGB(255, 150, 50), Color3.fromRGB(120, 210, 80),
		Color3.fromRGB(50, 90, 230), Color3.fromRGB(140, 60, 200),
	}

	local function test(ps, item)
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
		local cB = item.colors[2] or BLUE
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local acid = math.random() < 0.5
		local cRes = acid and cR or cB
		local L = 3.4
		local strip = S.part({ size = Vector3.new(1.8, 7, 0.3), color = PAPER, mat = "Fabric", life = L })
		local pad = S.part({ size = Vector3.new(1.85, 2.2, 0.35), color = PAPER, mat = "Fabric", life = L })
		local board = S.part({ size = Vector3.new(7, 1.8, 0.2), color = Color3.fromRGB(250, 250, 250), life = L, transp = 1 })
		local cells = {}
		for i = 1, 5 do
			cells[i] = S.part({ size = Vector3.new(1.1, 1.1, 0.25), color = SCALE[i], neon = true, life = L, transp = 1 })
		end
		local arrow = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.9, 0.9), color = Color3.fromRGB(30, 30, 30), life = L, transp = 1 })
		-- y = altezza della punta, swing = sventola di lato, chart = tabella visibile, ptr = freccia (1..5), flick = colore che cambia
		local st = { y = 16, swing = 0, chart = 0, ptr = 1, flick = 0, done = false, P = P, slide = Vector3.new() }
		local B = P + side * 5 + UP * 6
		S.loop(function(dt, t)
			if not board.Parent then
				return false
			end
			local tipP = st.P + st.slide + UP * st.y
			local top = tipP + UP * 7.5
			local cf = CFrame.lookAt(top, top - d) * CFrame.Angles(0, 0, st.swing * 1.6) * CFrame.new(0, -7.5, 0)
			if pad.Parent then
				pad.CFrame = cf * CFrame.new(0, 1.1, 0)
				strip.CFrame = cf * CFrame.new(0, 5.6, 0)
				if st.flick > 0 then
					pad.Color = (math.sin(t * 20) > 0) and cR or cB
				elseif st.done then
					pad.Color = cRes
				end
			end
			local vis = 1 - st.chart
			local bc = CFrame.lookAt(B, B - d)
			board.Transparency = vis
			board.CFrame = bc
			for i = 1, 5 do
				cells[i].Transparency = vis
				cells[i].CFrame = bc * CFrame.new((i - 3) * 1.3, 0, -0.2)
			end
			arrow.Transparency = vis
			arrow.CFrame = bc * CFrame.new((st.ptr - 3) * 1.3, 1.4, -0.2) * CFrame.Angles(math.pi, 0, 0)
			return u.alive
		end, L)
		S.show("label", P + UP * 12, { tx = "TEST DEL PH!", c = PAPER, size = 1 })
		S.warn(P, 3.5, 0.7, cR)
		S.seq({
			{ 0.55, function()
				S.anim(0.15, function(a)
					st.y = 16 - 15 * a * a
				end)
			end },
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "INTINTO!", c = PAPER, size = 0.9 })
				S.fx("thud", { pos = P, r = 2.5 })
				S.hit(u, P, 3.5, 5 * k, { knock = 3, stun = 0.4, fx = item.fx, bag = bag })
				S.anim(0.3, function(a)
					st.y = 1 + 6 * S.ease.out(a)
				end)
				st.flick = 1
				S.anim(0.3, function(a)
					st.chart = a
				end)
				S.anim(0.9, function(a)
					st.ptr = 3 + 2 * math.sin(a * math.pi * 3)
				end, function()
					st.ptr = acid and 1 or 4
				end)
				S.say(B + UP * -2, "ROSSO? BLU?", PAPER, 0.9)
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				st.flick = 0
				st.done = true
				S.show("label", B + UP * 2.5, { tx = acid and "ACIDO!" or "BASICO!", c = cRes, size = 1.3 })
				-- secondo avviso: la cartina insegue il nemico e blocca il punto qui
				local from = st.P
				local goal = e.alive and S.ground(G.pos(e)) or st.P
				st.P = goal
				st.slide = from - goal
				S.anim(0.3, function(a)
					st.slide = (from - goal) * (1 - a)
				end)
				S.warn(goal, 5, 0.7, cRes)
				if not acid then
					S.anim(0.4, function(a)
						st.swing = -0.6 * a
						st.y = 7 - 5 * a
					end)
				end
			end },
			{ 2.25, function()
				if acid then
					S.anim(0.15, function(a)
						st.y = 7 - 6 * a * a
					end)
				else
					S.anim(0.18, function(a)
						st.swing = -0.6 + 1.6 * a
					end)
				end
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				if acid then
					S.show("label", st.P + UP * 6, { tx = "FRIZZ FRIZZ!", c = cRes, size = 1.3 })
					S.show("props", st.P + UP, { c = cRes, n = 10, mode = "ball" })
					S.fx("pop", { c = cRes, pos = st.P + UP, r = 5 })
					local n, list = S.hit(u, st.P, 5, 9 * k, { knock = 6, fx = item.fx, bag = bag })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.6)
					end
				else
					S.show("label", st.P + UP * 6, { tx = "SVENTOLA!", c = cRes, size = 1.3 })
					S.fx("blast", { c = cRes, pos = st.P + UP * 2, r = 5 })
					S.hit(u, st.P, 5, 9 * k, { knock = 34, up = 14, fx = item.fx, bag = bag })
				end
			end },
			{ 2.9, function()
				S.fade(strip, 0.4)
				S.fade(pad, 0.4)
				S.anim(0.35, function(a)
					st.chart = 1 - a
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
			G.after(0.1, function()
				test(ps, item)
			end, "cartina_tornasole")
		end,
	}
end
