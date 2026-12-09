-- FARMACIA (stella J, buff): una corsa in farmacia e ti rimetti in forma, come sempre. In piu' alle spalle
-- del nemico sale lo SCAFFALE dell'erboristeria, pieno di vasetti di erbe, con la sua SCALA A ROTELLE appesa
-- al binario. "DOV'E' LA CAMOMILLA?": la scala parte di corsa lungo lo scaffale, "ZIIIP!", e lo travolge
-- passando (la striscia e il cerchio avvisano). Si ferma sotto un vasetto che si rovescia e gli piove addosso
-- una nuvola di fiorellini; poi la scala torna indietro a tutta velocita': "ZUUUM!" e lo spedisce lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 105, 65)
	local GREEN = Color3.fromRGB(70, 190, 90)
	local DAISY = Color3.fromRGB(250, 240, 200)
	local GLASS = Color3.fromRGB(200, 235, 220)
	local BRASS = Color3.fromRGB(210, 170, 70)

	local function shelf(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cW = item.colors[2] or Color3.fromRGB(245, 245, 245)
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Wc = P + d * 2.5
		local T = 3.4
		-- lo scaffale: fondo, tre ripiani, sei vasetti (posizioni locali: s lungo side, y)
		local fixed = {}
		local function add(spec, off)
			spec.life = T
			local p = S.part(spec)
			fixed[#fixed + 1] = { p = p, off = off }
			return p
		end
		local face = CFrame.fromMatrix(Wc, -side, UP)
		add({ size = Vector3.new(11, 7, 0.4), color = WOOD, mat = "Wood" }, CFrame.new(0, 3.5, 0))
		for i = 1, 3 do
			add({ size = Vector3.new(11, 0.25, 1.3), color = WOOD, mat = "Wood" }, CFrame.new(0, i * 2 - 0.5, -0.6))
		end
		local jarIdx = 0
		for i = 1, 6 do
			local s = -4.5 + (i - 1) * 1.8
			local y = ((i % 3) + 1) * 2 - 0.5
			add({ shape = "Cylinder", size = Vector3.new(1.1, 0.8, 0.8), color = (i % 2 == 0) and cG or GLASS, mat = "Glass" }, CFrame.new(s, y + 0.65, -0.6) * CFrame.Angles(0, 0, math.pi / 2))
			if i == 1 then
				jarIdx = #fixed
			end
		end
		add({ size = Vector3.new(11.5, 0.2, 0.2), color = BRASS, mat = "Metal" }, CFrame.new(0, 6.6, -0.9))
		-- la scala a rotelle: due montanti, quattro pioli, due rotelle
		local ladder = {}
		for i = 1, 8 do
			ladder[i] = S.part({ size = Vector3.new(0.25, 0.25, 1), color = (i <= 2) and BRASS or WOOD, mat = (i <= 2) and "Metal" or "Wood", life = T })
		end
		ladder[7].Shape = Enum.PartType.Ball
		ladder[8].Shape = Enum.PartType.Ball
		local st = { rise = -7.5, s = -6, tip = 0 }
		local prev = nil
		local pass = nil
		S.loop(function()
			if not ladder[1].Parent then
				return false
			end
			local base = face + UP * st.rise
			for i = 1, #fixed do
				fixed[i].p.CFrame = base * fixed[i].off
			end
			local Tp = Wc - d * 0.9 + side * st.s + UP * (6.6 + st.rise)
			local Bp = Wc - d * 2.9 + side * st.s + UP * (0.4 + st.rise)
			local len = (Tp - Bp).Magnitude
			for j = 1, 2 do
				local o = side * ((j == 1) and 0.7 or -0.7)
				local m = (Tp + Bp) / 2 + o
				ladder[j].Size = Vector3.new(0.25, 0.25, len)
				ladder[j].CFrame = CFrame.lookAt(m, Tp + o)
			end
			for j = 1, 4 do
				ladder[2 + j].Size = Vector3.new(1.4, 0.2, 0.2)
				ladder[2 + j].CFrame = CFrame.fromMatrix(Bp:Lerp(Tp, j / 5), side, UP)
			end
			ladder[7].Size = Vector3.new(0.5, 0.5, 0.5)
			ladder[8].Size = Vector3.new(0.5, 0.5, 0.5)
			ladder[7].CFrame = CFrame.new(Bp + side * 0.7 - UP * 0.15)
			ladder[8].CFrame = CFrame.new(Bp - side * 0.7 - UP * 0.15)
			-- la scala che passa sopra il punto del nemico lo travolge
			if pass and prev and ((prev < 0) ~= (st.s < 0)) then
				local fn = pass
				pass = nil
				fn(st.s > prev and 1 or -1)
			end
			prev = st.s
			return true
		end, T)
		S.anim(0.3, function(a)
			st.rise = -7.5 + 7.5 * S.ease.back(a)
		end)
		-- la striscia accesa dove corre la scala
		S.part({ size = Vector3.new(14, 0.1, 1.6), color = c, neon = true, transp = 0.5, life = 1.2, cf = CFrame.fromMatrix(P - d * 0.4 + UP * 0.07, side, UP) })
		S.say(Wc + UP * 8, "DOV'E' LA CAMOMILLA?", cG, 0.8)
		S.warn(P, 3.2, 1, c)
		S.seq({
			{ 0.55, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ZIIIP!", c = BRASS, size = 0.9 })
				pass = function(sg)
					if u.alive then
						S.hit(u, P - side * (sg * 1.5), 3.2, 4 * k, { knock = 10, stun = 0.3, fx = item.fx, bag = bag })
					end
				end
				S.anim(0.45, function(a)
					st.s = -6 + 9.6 * S.ease.inOut(a)
				end)
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				-- il vasetto della camomilla si rovescia dal ripiano
				local jf = fixed[jarIdx]
				local o0 = jf.off
				S.say(jf.p, "CAMOMILLA!", DAISY, 0.6)
				S.warn(P, 3.4, 0.75, c)
				S.anim(0.25, function(a)
					jf.off = CFrame.new(0, 0, -0.4 * a) * o0 * CFrame.Angles(0, -1.6 * a, 0)
				end)
				S.show("props", jf.p.Position, { mode = "ball", c = DAISY, c2 = cG, n = 8, size = 0.35 })
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.show("smoke", P + UP * 3, { c = DAISY, n = 8, r = 3 })
				S.show("props", P + UP * 4, { mode = "wedge", c = DAISY, c2 = Color3.fromRGB(255, 220, 60), n = 10, size = 0.4 })
				S.show("label", P + UP * 6, { tx = "FIORELLINI!", c = DAISY, size = 0.8 })
				S.hit(u, P, 3.4, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				-- la scala prende la rincorsa
				S.anim(0.4, function(a)
					st.s = 3.6 + 2 * S.ease.out(a)
				end)
				S.say(Wc + UP * 8, "E ORA... DI CORSA!", cW, 0.6)
				S.warn(P, 3.6, 0.85, c)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ZUUUM!", c = BRASS, size = 1.3 })
				pass = function(sg)
					if u.alive then
						S.show("props", P + UP * 2, { mode = "wedge", c = cG, c2 = DAISY, n = 8, size = 0.45 })
						S.hit(u, P - side * (sg * 1.5), 3.6, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = bag })
					end
				end
				S.anim(0.35, function(a)
					st.s = 5.6 - 12.6 * a
				end)
			end },
			{ 3.05, function()
				for i = 1, #fixed do
					S.fade(fixed[i].p, 0.3)
				end
				for i = 1, #ladder do
					S.fade(ladder[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			shelf(ps, item)
		end,
	}
end
