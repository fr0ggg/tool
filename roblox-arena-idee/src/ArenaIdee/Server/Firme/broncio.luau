-- BRONCIO (stella I, scudo): ti chiudi nella cupola del broncio come sempre. In piu' dalla cupola spunta
-- un labbrone imbronciato: "MMMPF!"... e il muso si fa sempre piu' lungo! Il labbro si allunga per terra
-- fino al nemico (striscia d'avviso) e gli molla una labbrata. Poi ti giri offeso, "NON TI PARLO!", e il
-- labbro fa un giro completo attorno alla cupola spazzando via chi ti sta vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIP = Color3.fromRGB(235, 110, 140)
	local ROT = CFrame.Angles(0, math.pi / 2, 0)

	local function sulk(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local grey = item.colors[1] or Color3.fromRGB(150, 150, 165)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(80, 110, 220))
		local lip = S.part({ shape = "Cylinder", size = Vector3.new(2, 1.6, 1.6), color = LIP, life = 3.2 })
		local cap = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.9, 1.9), color = LIP, life = 3.2 })
		local st = { len = 2, d = S.dir(u, ps.aim), on = true }
		local function root()
			return (st.center or S.ground(G.pos(u))) + UP * 1.2
		end
		S.loop(function(dt, t)
			if not (lip.Parent and st.on) then
				return false
			end
			local A = root() + st.d * 3.5
			local B = A + st.d * st.len
			local wob = math.sin(t * 12) * 0.08
			lip.Size = Vector3.new(st.len, 1.6 + wob, 1.6 + wob)
			lip.CFrame = CFrame.lookAt((A + B) / 2, B) * ROT
			cap.CFrame = CFrame.new(B)
			return true
		end, 3.2)
		S.say(u.model, "MMMPF!", grey, 0.7)
		S.show("glyphs", u.model, { tx = "...", c = grey, n = 4 })
		local seen = {}
		S.seq({
			{ 0.1, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 40)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + st.d * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude > 0.5 then
					st.d = d
				end
				st.L = math.clamp((P - S.ground(G.pos(u))).Magnitude - 2, 6, 26)
				local A = S.ground(G.pos(u)) + st.d * 3.5
				S.part({ size = Vector3.new(2, 0.1, st.L), color = c, neon = true, transp = 0.5, life = 0.7,
					cf = S.face(A + st.d * (st.L / 2) + UP * 0.1, st.d) })
				S.warn(P, 3, 0.7, c)
			end },
			{ 0.8, function()
				if not (st.L and u.alive) then
					return
				end
				S.show("label", G.pos(u) + st.d * (st.L * 0.7) + UP * 4, { tx = "MUSO LUNGO!", c = LIP, size = 1 })
				local prev = root() + st.d * 3.5
				S.anim(0.2, function(a)
					st.len = 2 + (st.L - 2) * S.ease.out(a)
					local tip = root() + st.d * (3.5 + st.len)
					S.sweep(u, prev, tip, 1.7, 6 * k, { knock = 22, fx = item.fx, bag = bag }, seen)
					prev = tip
				end, function()
					S.anim(0.35, function(a)
						st.len = st.L - (st.L - 4.5) * a
					end)
				end)
			end },
			-- offeso: giro completo attorno alla cupola
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.say(u.model, "NON TI PARLO!", grey, 0.8)
				st.center = S.ground(G.pos(u))
				S.warn(st.center, 9, 0.75, c)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				local spin = {}
				local d0 = st.d
				st.len = 6
				S.show("ring", st.center or S.ground(G.pos(u)), { c = LIP, r = 9 })
				S.anim(0.5, function(a)
					local ang = a * math.pi * 2
					local cs, sn = math.cos(ang), math.sin(ang)
					st.d = Vector3.new(d0.X * cs - d0.Z * sn, 0, d0.X * sn + d0.Z * cs)
					local A = root() + st.d * 3
					S.sweep(u, A, A + st.d * 6, 1.8, 6 * k, { knock = 30, up = 8, fx = item.fx, bag = bag }, spin)
				end, function()
					st.on = false
					S.fade(lip, 0.4)
					S.fade(cap, 0.4)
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
			sulk(ps, item)
		end,
	}
end
