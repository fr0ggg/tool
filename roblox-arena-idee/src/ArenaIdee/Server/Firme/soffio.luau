-- SOFFIO (stella T, beam): gonfi le guance e soffi via chiunque come una foglia, come sempre. Al primo
-- soffio e poi ogni tre, sopra il nemico scende dondolando una PIUMA gigante e davanti a lui spunta una
-- faccina con le guance tonde che gioca a tenerla in aria: "FFU!"... "FFU!", ogni sbuffo la rialza e la
-- piuma gli fa il solletico. Poi la faccina resta senza fiato, "...FIATO!", si gonfia come un pallone (il
-- cerchio e la corsia avvisano) e "FFFFFUUUUU!": la piuma parte girando come un'elica e lui vola via con lei.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(200, 230, 255)
	local CHEEK = Color3.fromRGB(255, 160, 175)
	local FEATHER = Color3.fromRGB(255, 250, 240)
	local DARK = Color3.fromRGB(40, 50, 70)

	local function blow(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.soT = G.now() + 3.3
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[2] or SKY
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		-- la faccina sta dalla tua parte e soffia verso il nemico (lo spinge lontano da te)
		local C = P - d * 6 + UP * 4.5
		local L = 3.3
		local head = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = cS, life = L })
		local cheeks, eyes = {}, {}
		for i = 1, 2 do
			cheeks[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = CHEEK, life = L })
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.6, 0.4), color = DARK, life = L })
		end
		local mouth = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 0.6, 0.6), color = DARK, life = L })
		local shaft = S.part({ size = Vector3.new(0.15, 0.15, 6), color = FEATHER, life = L })
		local vane = S.part({ size = Vector3.new(1.8, 0.1, 4.6), color = item.colors[1] or FEATHER, life = L })
		local lane = S.part({ size = Vector3.new(4, 0.1, 22), color = c, neon = true, transp = 1, life = L, cf = CFrame.lookAt(P + d * 5 + UP * 0.08, P + d * 6 + UP * 0.08) })
		-- puff: guance (0 normali, 1 gonfissime); fh: quota della piuma; fx: spostamento della piuma; spin: elica
		local st = { puff = 0, fh = 14, fd = 0, spin = 0, gone = false }
		S.loop(function(dt, t)
			if not head.Parent then
				return false
			end
			local s = 1 + st.puff * 0.5
			local F = S.face(C + UP * math.sin(t * 2) * 0.2, d)
			head.Size = Vector3.new(3.4, 3.4, 3.4) * (1 + st.puff * 0.2)
			head.CFrame = F
			for i = 1, 2 do
				local sx = (i == 1) and 1 or -1
				cheeks[i].Size = Vector3.new(1.4, 1.4, 1.4) * s
				cheeks[i].CFrame = F * CFrame.new(1.3 * sx * (1 + st.puff * 0.3), -0.4, -1.2)
				eyes[i].CFrame = F * CFrame.new(0.6 * sx, 0.6, -1.6)
			end
			mouth.CFrame = F * CFrame.new(0, -0.6, -1.75) * CFrame.Angles(0, math.pi / 2, 0)
			if not st.gone then
				local fp = P + UP * st.fh + side * math.sin(t * 2.5) * 1.2 + d * st.fd
				local fcf = CFrame.lookAt(fp, fp + side) * CFrame.Angles(0, 0, math.sin(t * 2.5) * 0.5 + st.spin)
				shaft.CFrame = fcf
				vane.CFrame = fcf * CFrame.new(0, 0, -0.4)
			end
			return u.alive
		end, L)
		S.anim(0.6, function(a)
			st.fh = 14 - 9.5 * S.ease.out(a)
		end)
		S.warn(P, 3.6, 0.65, c)
		local function puff(word)
			S.say(mouth, word, c, 0.4)
			S.anim(0.12, function(a)
				st.puff = 0.5 * math.sin(a * math.pi)
			end)
			local h0 = st.fh
			S.anim(0.35, function(a)
				st.fh = h0 + 2.5 * math.sin(a * math.pi)
			end)
		end
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				puff("FFU!")
				S.show("label", P + UP * 7, { tx = "SOLLETICO!", c = FEATHER, size = 0.8 })
				S.hit(u, P, 3.6, 2 * k, { knock = 6, fx = item.fx, bag = bag })
				S.warn(P, 3.6, 0.5, c)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				puff("FFU!")
				S.hit(u, P, 3.6, 2 * k, { knock = 6, fx = item.fx, bag = bag })
			end },
			{ 1.55, function()
				S.say(head, "...FIATO!", cS, 0.6)
				lane.Transparency = 0.5
				S.warn(P, 4, 0.85, c)
				S.anim(0.7, function(a)
					st.puff = S.ease.out(a)
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", C + UP * 3, { tx = "FFFFFUUUUU!", c = c, size = 1.4 })
				S.anim(0.2, function(a)
					st.puff = 1 - a
				end)
				S.anim(0.5, function(a)
					st.fd = 20 * a
					st.spin = st.spin + 0.6
				end, function()
					st.gone = true
					S.fade(shaft, 0.2)
					S.fade(vane, 0.2)
				end)
				S.line(u, P - d * 2 + UP, P + d * 16 + UP, 4, 8 * k, { knock = 35, up = 8, fx = item.fx, bag = bag })
				S.fade(lane, 0.5)
			end },
			{ 2.9, function()
				S.say(head, "...UFF.", cS, 0.4)
				local all = { head, cheeks[1], cheeks[2], eyes[1], eyes[2], mouth }
				for i = 1, #all do
					S.fade(all[i], 0.35)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.soT or 0) then
				return
			end
			G.after(0.15, function()
				blow(ps, item, w)
			end, "soffio")
		end,
	}
end
