-- LAMPADA UV (stella O, aura): la luce viola che frigge i mostri attorno a te resta. In piu' la lampada vola
-- sopra il nemico e gira il suo fascio viola per terra tutto attorno a lui: "COSA C'E' DI NASCOSTO?".
-- Dove passa la luce si accendono puntini fosforescenti, un disegno segreto fatto con l'inchiostro
-- invisibile... che e' un cerchio di bersaglio con una grossa X proprio sotto i suoi piedi: "SEI QUI!"
-- (il cerchio e' l'avviso). "CLICK!": la lampada va al massimo e lo abbaglia di viola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(150, 70, 255)
	local GLOW = Color3.fromRGB(120, 255, 140)
	local N = 10

	local function reveal(ps, item)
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
		local cV = item.colors[1] or VIOLET
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local R = 5
		local L = 2.6
		local ok, lamp = pcall(S.model, item, { height = 2.2 })
		if not ok or not lamp then
			lamp = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1, 1), color = Color3.fromRGB(60, 60, 70), mat = "Metal" })
		end
		S.remove(lamp, L)
		local beam = S.part({ shape = "Cylinder", size = Vector3.new(9, 2.6, 2.6), color = c, neon = true, transp = 1, life = L })
		local dots = {}
		for i = 1, N do
			local f = i / N * math.pi * 2
			local q = P + Vector3.new(math.cos(f), 0, math.sin(f)) * 4.2 + UP * 0.08
			dots[i] = { f = f, p = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.2, 0.7), color = GLOW, neon = true, transp = 1, life = L, pos = q }) }
		end
		local xs = {}
		for i = 1, 2 do
			local cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, (i == 1 and 1 or -1) * math.pi / 4, 0)
			xs[i] = S.part({ size = Vector3.new(4.6, 0.12, 0.7), color = GLOW, neon = true, transp = 1, life = L, cf = cf })
		end
		local st = { lp = G.pos(u) + UP * 4, ang = 0, rad = 3.5, wide = 2.6 }
		S.loop(function(dt, t)
			if not beam.Parent then
				return false
			end
			local spotP = P + Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * st.rad
			if lamp.Parent then
				S.place(lamp, CFrame.lookAt(st.lp, spotP) * CFrame.Angles(-math.pi / 2, 0, 0))
			end
			local top = st.lp - UP * 1
			local h = (top - spotP).Magnitude
			beam.Size = Vector3.new(h, st.wide, st.wide)
			beam.CFrame = CFrame.lookAt((top + spotP) / 2, spotP) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.say(lamp, "COSA C'E' DI NASCOSTO?", cV, 0.8)
		local from = st.lp
		S.anim(0.35, function(a)
			st.lp = from:Lerp(P + UP * 9, S.ease.out(a))
		end)
		S.warn(P, R, 1.4, c)
		G.after(0.35, function()
			beam.Transparency = 0.7
			local lit = 0
			S.anim(0.9, function(a)
				st.ang = a * math.pi * 2
				while lit < N and dots[lit + 1].f <= st.ang + 0.1 do
					lit = lit + 1
					dots[lit].p.Transparency = 0
				end
			end)
		end, "uv giro")
		G.after(1.3, function()
			st.rad = 0
			for i = 1, 2 do
				xs[i].Transparency = 0
			end
			S.show("label", P + UP * 5, { tx = "SEI QUI!", c = GLOW, size = 1.2 })
		end, "uv x")
		G.after(1.8, function()
			if not u.alive then
				return
			end
			st.wide = R * 2
			beam.Transparency = 0.5
			S.say(lamp, "CLICK!", cV, 0.5)
			S.show("flash", P, { c = cV, r = 12 })
			S.show("sparkle", P + UP * 2, { c = GLOW, n = 12 })
			local _, list = S.hit(u, P, R, 9 * k, { knock = 8, fx = item.fx, bag = bag })
			for n = 1, #list do
				S.status(list[n].u, "slow", 1.5)
				S.show("tint", list[n].u, { c = cV, dur = 1 })
			end
		end, "uv click")
		G.after(2.15, function()
			S.fade(beam, 0.3)
			for i = 1, N do
				S.fade(dots[i].p, 0.4)
			end
			for i = 1, 2 do
				S.fade(xs[i], 0.4)
			end
		end, "uv via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				reveal(ps, item)
			end, "lampada uv")
		end,
	}
end
