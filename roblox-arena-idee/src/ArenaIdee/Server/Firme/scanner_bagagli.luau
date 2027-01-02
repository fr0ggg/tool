-- SCANNER DEI BAGAGLI (stella P, beam): il raggio che passa attraverso tutti resta. Al primo colpo e poi
-- ogni tanto sul nemico cala dall'alto l'arco del controllo bagagli, con le tendine a strisce: "BIP...
-- SCANSIONE!". Una barra verde lo passa da capo a piedi e sopra compare lo schermo coi raggi x: dentro di lui
-- c'e'... "UN CALZINO SPAIATO!" (che schizza fuori) e "...UNA PAPERELLA?!": la paperella di gomma salta
-- fuori dall'arco e gli rimbalza in testa, "QUACK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 255, 140)
	local GREY = Color3.fromRGB(170, 175, 185)
	local DUCK = Color3.fromRGB(255, 215, 40)

	local function scan(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 60)
		if not (e and u.root) then
			return
		end
		w.scanT = G.now() + 4.5
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or GREY
		local c = G.fxColor(item.fx, GREEN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.1
		-- arco: due pilastri, trave, tre tendine; barra verde; calzino; paperella (corpo, testa, becco)
		local rig = {}
		local function add(p, off)
			rig[#rig + 1] = { p, off }
			return p
		end
		add(S.part({ size = Vector3.new(1, 6.4, 1.4), color = cA, mat = "Metal", life = L }), CFrame.new(-3.4, 3.2, 0))
		add(S.part({ size = Vector3.new(1, 6.4, 1.4), color = cA, mat = "Metal", life = L }), CFrame.new(3.4, 3.2, 0))
		local top = add(S.part({ size = Vector3.new(7.8, 1.3, 1.8), color = cA, mat = "Metal", life = L }), CFrame.new(0, 7, 0))
		for i = 1, 3 do
			add(S.part({ size = Vector3.new(1.8, 3, 0.1), color = Color3.fromRGB(40, 40, 50), transp = 0.35, life = L }), CFrame.new(-2.3 + (i - 1) * 2.3, 4.8, 0.95))
		end
		local bar = S.part({ size = Vector3.new(5.8, 0.15, 0.15), color = c, neon = true, transp = 1, life = L })
		local st = { drop = 18, scan = -1 }
		local base = S.face(P, d)
		S.loop(function(dt, t)
			if not top.Parent then
				return false
			end
			local cf = base + UP * st.drop
			for i = 1, #rig do
				rig[i][1].CFrame = cf * rig[i][2]
			end
			if st.scan >= 0 then
				bar.Transparency = 0
				bar.CFrame = cf * CFrame.new(0, 0.3 + 5.8 * (0.5 + 0.5 * math.cos(st.scan * math.pi * 2)), 0)
			else
				bar.Transparency = 1
			end
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.drop = 18 * (1 - S.ease.out(a))
		end, function()
			S.show("smoke", P, { c = cA, n = 4 })
			S.shake(P, 0.3)
		end)
		S.warn(P, 3.4, 1.0, c)
		S.say(top, "BIP... SCANSIONE!", c, 0.9)
		S.seq({
			{ 0.4, function()
				S.anim(0.6, function(a)
					st.scan = a
				end, function()
					st.scan = -1
				end)
				S.show("screen", P + UP * 10, { tx = "CALZINO_PAPERELLA_SPAZZOLINO", c = c, dur = 1.6 })
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8.5, { tx = "UN CALZINO SPAIATO!", c = c, size = 1 })
				local sock = S.part({ size = Vector3.new(0.8, 1.6, 0.6), color = Color3.fromRGB(240, 90, 120), mat = "Fabric", life = 1.2 })
				S.fly(sock, P + UP * 3, P + d * 7 + UP * 0.4, 0.6, 4, nil, 2)
				S.hit(u, P, 3.4, 5 * k, { knock = 0, slow = 1.2, stun = 0.4, fx = item.fx, bag = bag })
				S.warn(P, 3.6, 0.7, DUCK)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.say(top, "...UNA PAPERELLA?!", DUCK, 0.6)
				local body = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.7, 2.6), color = DUCK, life = 1.4 })
				local head = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = DUCK, life = 1.4 })
				local beak = S.part({ size = Vector3.new(0.8, 0.3, 0.7), color = Color3.fromRGB(255, 130, 30), life = 1.4 })
				local from = P + UP * 8
				S.anim(0.4, function(a)
					local p = from:Lerp(P + UP * 1.6, a) + UP * math.sin(a * math.pi) * 5
					local cf = S.face(p, d) * CFrame.Angles(0, a * 6, 0)
					body.CFrame = cf
					head.CFrame = cf * CFrame.new(0, 1.1, -0.8)
					beak.CFrame = cf * CFrame.new(0, 1, -1.6)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "QUACK!", c = DUCK, size = 1.4 })
					S.show("ring", P, { c = DUCK, r = 4 })
					S.hit(u, P, 3.6, 8 * k, { knock = 18, up = 10, fx = item.fx, bag = bag })
					S.fly(body, body.Position, P + d * 6 + UP, 0.5, 4)
					S.fade(head, 0.3)
					S.fade(beak, 0.3)
				end)
			end },
			{ 2.5, function()
				for i = 1, #rig do
					S.fade(rig[i][1], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.scanT or 0) then
				return
			end
			G.after(0.15, function()
				scan(ps, item, w)
			end, "scanner_bagagli")
		end,
	}
end
