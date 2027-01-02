-- PIANOLA MECCANICA (stella R, shoot): la raffica di note dai tasti che si muovono da soli resta. Al primo
-- colpo (poi ogni 6 secondi) accanto a te si pianta la pianola e sopra il nemico compare un TASTO gigante.
-- "SUONO DA SOLA!": il tasto picchia "TIN!"... "TIN!"... e poi si INCEPPA: "TIN-TIN-TIN-TIN", sempre la
-- stessa nota (il cerchio resta acceso finche' picchia). Arriva un manone che da' una bella botta sul
-- fianco della pianola, "TUMP! E DAI!"... e lei riparte con l'ACCORDONE: tre tasti giganti tutti insieme.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local IVORY = Color3.fromRGB(250, 245, 225)
	local EBONY = Color3.fromRGB(25, 20, 20)
	local WOOD = Color3.fromRGB(95, 55, 35)
	local GLOVE = Color3.fromRGB(245, 245, 245)

	local function jam(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cI = item.colors[2] or IVORY
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 210, 90))
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local O = A - side * 4.5
		local L = 3.6
		local piano = S.prop("music", "piano", { cW, cI, EBONY }, 4)
		S.place(piano, S.face(O, d))
		S.remove(piano, L)
		local keys = {}
		for i = 1, 3 do
			keys[i] = S.part({ size = Vector3.new(1.8, 1, 7), color = (i == 2) and cI or EBONY, transp = (i == 2) and 0 or 1, life = L })
		end
		local palm = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.2, 2.6), color = GLOVE, transp = 1, life = L })
		local cuff = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.8, 1.8), color = GLOVE, transp = 1, life = L })
		-- hit[i]: tasto i abbassato (0 alzato, 1 giu'); y: discesa dall'alto; hand: il manone che arriva e picchia
		local st = { hit = { 0, 0, 0 }, y = 12, hand = 0, shake = 0 }
		local H = P + UP * 7
		S.loop(function(dt, t)
			if not keys[2].Parent then
				return false
			end
			for i = 1, 3 do
				-- incernierati in fondo: la punta scende verso il nemico
				local pivot = H + UP * st.y + side * ((i - 2) * 2.1) - d * 6
				keys[i].CFrame = CFrame.lookAt(pivot, pivot + d) * CFrame.Angles(-0.75 * st.hit[i], 0, 0) * CFrame.new(0, 0, -3.5)
			end
			if piano.Parent then
				S.place(piano, S.face(O, d) * CFrame.Angles(0, 0, math.sin(t * 60) * 0.06 * st.shake))
			end
			local hp = O - side * (6 - 3.2 * st.hand) + UP * 3
			palm.CFrame = CFrame.lookAt(hp, hp + side)
			cuff.CFrame = CFrame.lookAt(hp - side * 1.6, hp) * CFrame.Angles(0, math.pi / 2, 0)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = 12 * (1 - S.ease.out(a))
		end)
		S.say(piano, "SUONO DA SOLA!", c, 0.8)
		local function strike(i, dmg, size)
			S.anim(0.14, function(a)
				st.hit[i] = math.sin(a * math.pi)
			end)
			if u.alive then
				S.hit(u, P, 3, dmg, { knock = 2, fx = item.fx, bag = bag })
			end
			S.show("label", P + UP * 6, { tx = "TIN!", c = cI, size = size })
		end
		S.warn(P, 3, 1.75, c)
		local times = { 0.55, 0.95, 1.2, 1.35, 1.5, 1.65 }
		for j = 1, #times do
			G.after(times[j], function()
				strike(2, (j <= 2 and 1.5 or 0.8) * k, 0.6)
				if j == 3 then
					S.say(H + UP * 3, "INCEPPATA!", c, 0.6)
				end
			end, "pianola tin")
		end
		S.seq({
			{ 1.6, function()
				palm.Transparency = 0
				cuff.Transparency = 0
				S.anim(0.2, function(a)
					st.hand = S.ease.inOut(a)
				end)
			end },
			{ 1.8, function()
				st.shake = 1
				S.show("label", O + UP * 6, { tx = "TUMP!", c = GLOVE, size = 1.1 })
				S.say(O + UP * 8, "E DAI!", GLOVE, 0.6)
				S.anim(0.25, function(a)
					st.hand = 1 - a
				end)
				keys[1].Transparency = 0
				keys[3].Transparency = 0
				S.warn(P, 5, 0.75, c)
			end },
			{ 2.05, function()
				st.shake = 0
				S.fade(palm, 0.2)
				S.fade(cuff, 0.2)
				S.say(H + UP * 3, "ACCORDONE!", c, 0.5)
			end },
			{ 2.55, function()
				for i = 1, 3 do
					S.anim(0.18, function(a)
						st.hit[i] = S.ease.out(a)
					end)
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "DLAAANG!", c = c, size = 1.5 })
				S.fx("thud", { pos = P, r = 5 })
				S.shake(P, 0.7)
				S.hit(u, P, 5, 8 * k, { knock = 18, up = 10, fx = item.fx, bag = bag })
			end },
			{ 3.0, function()
				for i = 1, 3 do
					S.fade(keys[i], 0.4)
				end
				if piano.Parent then
					S.fade(piano, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.jamT or 0) then
				return
			end
			w.jamT = G.now() + 6
			G.after(0.1, function()
				jam(ps, item, w)
			end, "pianola_meccanica")
		end,
	}
end
