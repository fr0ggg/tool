-- IPERATTIVO (stella O, buff): troppi zuccheri, corri e salti come una pallina, come sempre. In piu' ti
-- salta fuori una LATTINA con le gambette, ancora piu' su di giri di te: "ZUCCHERI A MILLE!". Sfreccia
-- dal nemico e gli passa addosso avanti e indietro tre volte, "ANCORA! ANCORA!" (ogni volta il cerchio
-- avvisa). Poi, di colpo, il CALO DI ZUCCHERI: sbadiglia, si stende per terra e russa, e le sue "Z"
-- piovono sul nemico, che si addormenta in piedi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local YELLOW = Color3.fromRGB(255, 220, 60)
	local SLEEP = Color3.fromRGB(150, 170, 255)

	local function rush(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or ORANGE
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cO)
		local okM, can = pcall(S.model, item, { height = 2.4 })
		if not (okM and can) then
			return
		end
		S.remove(can, 4.2)
		local LEN = 1.4
		local w = S.legs(can, { n = 2, len = LEN, color = cY })
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { pos = S.ground(G.pos(u) + side * 3), face = d, tilt = 0, jit = 1 }
		w.moving = true
		S.loop(function(dt, t)
			if not can.Parent then
				return false
			end
			local p = st.pos + UP * (LEN + 0.2) + Vector3.new(math.sin(t * 47), 0, math.cos(t * 39)) * 0.15 * st.jit
			S.place(can, CFrame.lookAt(p, p + st.face) * CFrame.Angles(0, 0, st.tilt))
			return true
		end, 4.2)
		S.say(can, "ZUCCHERI A MILLE!", cO, 0.7)
		S.show("glyphs", G.pos(u) + UP * 3, { tx = "!", c = cY, n = 6, mode = "burst" })
		-- corre a fianco del nemico
		local P = S.ground(G.pos(e))
		local from = st.pos
		S.anim(0.4, function(a)
			st.pos = from:Lerp(P + side * 6, a)
		end)
		-- tre passaggi avanti e indietro, ognuno col suo cerchio
		for n = 1, 3 do
			local T
			G.after(0.45 + (n - 1) * 0.6, function()
				if not (u.alive and can.Parent) then
					return
				end
				T = S.ground(e.alive and G.pos(e) or P)
				S.warn(T, 3, 0.5, c)
				S.say(can, (n == 3) and "ANCORAAA!" or "ANCORA!", cY, 0.4)
			end, "iperattivo mira")
			G.after(0.95 + (n - 1) * 0.6, function()
				if not (u.alive and can.Parent and T) then
					return
				end
				local sgn = (n % 2 == 1) and 1 or -1
				local a0, b0 = T + side * 6 * sgn, T - side * 6 * sgn
				st.face = -side * sgn
				S.anim(0.15, function(a)
					st.pos = a0:Lerp(b0, a)
				end)
				S.show("label", T + UP * 5, { tx = "ZOOM!", c = cO, size = 0.8 })
				S.hit(u, T, 3, 4 * k, { knock = 14, fx = item.fx, bag = bag })
			end, "iperattivo passa")
		end
		-- il calo di zuccheri
		local Q
		G.after(2.3, function()
			if not (u.alive and can.Parent) then
				return
			end
			w.moving = false
			st.jit = 0
			S.say(can, "CALO DI ZUCCHERI...", SLEEP, 0.8)
			S.anim(0.35, function(a)
				st.tilt = math.pi / 2 * S.ease.bounce(a)
			end)
			Q = S.ground(e.alive and G.pos(e) or P)
			S.warn(Q, 4.5, 0.75, SLEEP)
			S.show("glyphs", st.pos + UP * 2, { tx = "Z", c = SLEEP, n = 6, mode = "rise" })
		end, "iperattivo calo")
		G.after(3.05, function()
			if not (u.alive and Q) then
				return
			end
			S.show("label", Q + UP * 6, { tx = "ZZZ...", c = SLEEP, size = 1.2 })
			S.show("glyphs", Q + UP * 6, { tx = "Z", c = SLEEP, n = 8, mode = "rain" })
			S.fx("pulse", { c = SLEEP, pos = Q + UP, r = 4.5 })
			local _, got = S.hit(u, Q, 4.5, 6 * k, { knock = 0, fx = item.fx, bag = bag })
			for i = 1, #got do
				S.status(got[i].u, "sleep", 1.2, 1, u)
			end
		end, "iperattivo zzz")
		G.after(3.7, function()
			if can.Parent then
				w:stop()
				S.fade(can, 0.4)
			end
		end, "iperattivo via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				rush(ps, item)
			end, "iperattivo")
		end,
	}
end
