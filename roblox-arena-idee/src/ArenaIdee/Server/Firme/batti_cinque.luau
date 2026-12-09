-- BATTI CINQUE (stella O, melee): i cinque che rimbombano e fanno volare restano. Al primo colpo e poi ogni
-- quattro arriva il CINQUE A SORPRESA del cortile: una manona sale in alto davanti al nemico, "DAMMI IL
-- CINQUE!"... e appena lui ci prova sfreccia via: "TROPPO LENTO!". "IN BASSO!": la mano scende e spazza il
-- pavimento lungo la riga accesa. "DI LATO!": torna di fianco (il cerchio e' l'avviso) e "CIAAAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 195, 160)
	local YELLOW = Color3.fromRGB(255, 215, 60)

	local function five(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.cinqueT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SKIN
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local palm = S.part({ size = Vector3.new(3.4, 3.6, 0.9), color = cS, life = L })
		local cuff = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 3.8, 3.8), color = cY, mat = "Fabric", life = L })
		local thumb = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.9, 0.9), color = cS, life = L })
		local fing = {}
		for i = 1, 4 do
			fing[i] = S.part({ shape = "Cylinder", size = Vector3.new(2.4, 0.8, 0.8), color = cS, life = L })
		end
		-- pos = centro della mano, roll = rotazione (0 dritta, pi/2 sdraiata), face = verso del palmo
		local st = { pos = G.pos(u) + UP * 4, roll = 0, face = -d }
		S.loop(function(dt, t)
			if not palm.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.face) * CFrame.Angles(0, 0, st.roll)
			palm.CFrame = cf
			cuff.CFrame = cf * CFrame.new(0, -2.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 4 do
				local spread = (i - 2.5) * 0.12
				fing[i].CFrame = cf * CFrame.Angles(0, 0, spread) * CFrame.new((i - 2.5) * 0.85, 2.9, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			thumb.CFrame = cf * CFrame.new(-2.1, 0.2, 0) * CFrame.Angles(0, 0, -0.7)
			return u.alive
		end, L)
		local function move(to, time, done)
			local from = st.pos
			S.anim(time, function(a)
				st.pos = from:Lerp(to, S.ease.out(a))
			end, done)
		end
		-- 1) il finto cinque in alto
		S.say(u.model, "DAMMI IL CINQUE!", cY, 0.8)
		move(P + UP * 9 - d * 2, 0.4)
		S.show("glyphs", P + UP * 6, { tx = "?", c = cY, mode = "rise", n = 3 })
		G.after(0.65, function()
			S.say(P + UP * 13, "TROPPO LENTO!", cY, 0.7)
			S.show("smoke", st.pos, { c = Color3.fromRGB(240, 240, 240), n = 4 })
			move(P + UP * 18 - d * 4, 0.2)
		end, "cinque finto")
		-- 2) in basso: spazza il pavimento
		local a0 = P - side * 6 + UP * 1
		local a1 = P + side * 6 + UP * 1
		G.after(0.95, function()
			S.say(P + UP * 9, "IN BASSO!", cS, 0.7)
			st.face = side
			st.roll = math.pi / 2
			move(a0, 0.3)
			local mid = P + UP * 0.08
			S.part({ size = Vector3.new(3.5, 0.1, 12), color = c, neon = true, transp = 0.6, life = 0.6, cf = CFrame.lookAt(mid, mid + side) })
			S.warn(P, 3, 0.6, c)
		end, "cinque basso")
		G.after(1.55, function()
			local seen = {}
			local prev = st.pos
			S.anim(0.25, function(a)
				st.pos = a0:Lerp(a1, a)
				S.sweep(u, prev, st.pos, 2, 5 * k, { knock = 8, up = 8, slow = 1.5, fx = item.fx, bag = bag }, seen)
				prev = st.pos
			end)
			S.show("label", P + UP * 4, { tx = "SWISH!", c = cY, size = 0.9 })
		end, "cinque spazza")
		-- 3) di lato: il cinque vero
		local Q = P
		G.after(1.9, function()
			Q = S.ground(e.alive and G.pos(e) or P)
			S.say(Q + UP * 9, "DI LATO!", cS, 0.7)
			st.roll = 0
			st.face = side
			move(Q - side * 7 + UP * 3, 0.3)
			S.warn(Q, 4, 0.65, c)
		end, "cinque lato")
		G.after(2.6, function()
			move(Q + UP * 3, 0.1, function()
				if not u.alive then
					return
				end
				S.show("label", Q + UP * 6, { tx = "CIAAAF!", c = c, size = 1.4 })
				S.show("confetti", Q + UP * 3, { c = cY, c2 = cS, n = 10 })
				-- colpisce solo chi e' nel cerchio, ma lo spinge di lato (dalla parte della mano)
				local from = Q - side * 6
				local skip = {}
				local list = S.targets(u.team, from, 10)
				for i = 1, #list do
					local tp = G.pos(list[i].u)
					if Vector3.new(tp.X - Q.X, 0, tp.Z - Q.Z).Magnitude - (list[i].u.radius or 0) > 4 then
						skip[list[i].u] = true
					end
				end
				S.hit(u, from, 10, 8 * k, { knock = 44, up = 10, fx = item.fx, bag = bag, skip = skip })
			end)
		end, "cinque ciaf")
		G.after(2.95, function()
			S.fade(palm, 0.25)
			S.fade(cuff, 0.25)
			S.fade(thumb, 0.25)
			for i = 1, 4 do
				S.fade(fing[i], 0.25)
			end
		end, "cinque via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.cinqueT or 0) then
				return
			end
			five(ps, item, w)
		end,
	}
end
