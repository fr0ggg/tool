-- LAVATRICE ROBOT (stella R, force): la centrifuga che fa girare tutto quello che ha attorno resta. In piu'
-- a ogni uso all'oblo' saltano le cerniere: "OBLO' IN FUGA!". Lo sportello tondo rotola sulla corsia
-- accesa come una ruota scappata e sbatte sul nemico, "BONK!", poi si sdraia per terra attorno a lui e
-- dentro l'anello si riempie d'acqua che gira sempre piu' forte, "400... 900... 1400!" (il cerchio e'
-- l'avviso). Alla fine "SCARICO!": lo zampillo lo spara in alto e l'oblo' torna a casa rotolando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local GLASS = Color3.fromRGB(160, 220, 255)
	local WATER = Color3.fromRGB(70, 160, 255)

	local function porthole(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.anT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, WATER)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		A = A + d * 2
		local L = 3.3
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 4, 4), color = cS, mat = "Metal", life = L })
		local glass = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 3, 3), color = GLASS, transp = 0.4, life = L })
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 7, 7), color = c, neon = true, transp = 1, life = L })
		local st = { pos = A + UP * 2, roll = 0, lay = 0, spin = 0, v = 0 }
		S.loop(function(dt)
			if not rim.Parent then
				return false
			end
			st.spin = st.spin + dt * st.v
			local cf = S.face(st.pos, d) * CFrame.Angles(0, 0, st.lay * math.pi / 2) * CFrame.Angles(st.roll, 0, 0)
			rim.CFrame = cf
			glass.CFrame = cf
			pool.CFrame = CFrame.new(P + UP * 0.15) * CFrame.Angles(0, st.spin, math.pi / 2)
			return true
		end, L)
		S.say(u.model or rim, "OBLO' IN FUGA!", cS, 0.8)
		local len = (P - A).Magnitude
		S.part({ size = Vector3.new(4, 0.1, len), color = c, neon = true, transp = 0.6, life = 0.8, cf = CFrame.lookAt((A + P) / 2 + UP * 0.06, P + UP * 0.06) })
		S.warn(P, 4, 0.7, c)
		S.anim(0.7, function(a)
			st.pos = A:Lerp(P - d * 2, a) + UP * 2
			st.roll = -a * len / 2
		end, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.show("label", P + UP * 5, { tx = "BONK!", c = cS, size = 0.9 })
			S.hit(u, P, 4, 3 * k, { knock = 8, fx = item.fx, bag = bag })
			S.warn(P, 4.5, 0.7, c)
			local from = st.pos
			S.anim(0.25, function(a)
				st.lay = a
				st.pos = from:Lerp(P + UP * 0.3, a)
			end, function()
				pool.Transparency = 0.45
				st.v = 4
				S.show("count", P + UP * 2, { n = 3, tx = "1400!", c = c })
			end)
		end)
		local labels = { "400...", "900..." }
		for i = 1, 2 do
			G.after(1.25 + i * 0.4, function()
				if not (u.alive and w.item == item and rim.Parent) then
					return
				end
				st.v = st.v + 8
				S.show("label", P + UP * (4 + i), { tx = labels[i], c = c, size = 0.7 + i * 0.15 })
				S.show("ring", P + UP * 0.5, { c = c, r = 4 })
				local _, list = S.hit(u, P, 4.5, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					S.status(list[j].u, "confuse", 1, 1, u)
				end
			end, "lavatrice giro")
		end
		S.seq({
			{ 2.4, function()
				if not (u.alive and w.item == item) then
					return
				end
				st.v = 0
				S.show("label", P + UP * 7, { tx = "1400! SCARICO!", c = c, size = 1.3 })
				S.fx("geyser", { c = c, pos = P, r = 4 })
				S.hit(u, P, 4.5, 6 * k, { knock = 6, up = 32, fx = item.fx, bag = bag })
				S.fade(pool, 0.3)
			end },
			{ 2.6, function()
				local from = st.pos
				local home = u.alive and (S.ground(G.pos(u)) + UP * 2) or from
				S.anim(0.6, function(a)
					st.lay = 1 - a
					st.pos = from:Lerp(home, a) + UP * (2 * a)
					st.roll = st.roll + 0.3
				end)
				S.fade(rim, 0.6)
				S.fade(glass, 0.6)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.anT or 0) then
				return
			end
			porthole(ps, item, w)
		end,
	}
end
