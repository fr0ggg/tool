-- PRESSA PER AUTO (stella T, uproot): strappi da terra l'auto pressata a cubo e la scagli, come sempre. In piu'
-- poco lontano dal nemico atterra un altro CUBO d'auto pressata... che si ricorda di essere stato una macchina!
-- "POP! POP! POP!": si stira a fisarmonica, spuntano quattro ruote QUADRATE, due fari tondi e il tettuccio.
-- Prova a partire ma le ruote quadrate fanno solo "TUNK TUNK" sul posto: "NON PARTE!". Pazienza, almeno la
-- sicurezza prima di tutto: "ALLACCIARE LE CINTURE!". Dal finestrino schizza la CINTURA DI SICUREZZA, lunga
-- lunga, che si allaccia attorno al nemico, "CLIC!" (il cerchio e' l'avviso), lo strattona, "ZIP!", e poi
-- l'avvolgitore scatta: "SCATTO!", e lo fionda in alto come un elastico. La cintura rientra e l'auto, tutta
-- contenta, si richiude a cubo con uno "SQUISH!" e un paio di rimbalzi. L'auto non si muove mai.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(170, 95, 55)
	local BLUE = Color3.fromRGB(60, 110, 200)
	local GLASS = Color3.fromRGB(170, 220, 240)
	local LAMP = Color3.fromRGB(255, 240, 150)
	local BLACK = Color3.fromRGB(30, 30, 30)
	local BELT = Color3.fromRGB(70, 75, 90)
	local SILVER = Color3.fromRGB(215, 220, 230)

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RUST
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, LAMP)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 4.2
		local body = S.part({ size = Vector3.new(3, 2.6, 3), color = cB, mat = "Metal", life = L })
		local cabin = S.part({ size = Vector3.new(2.6, 1.2, 1.6), color = GLASS, mat = "Glass", transp = 1, life = L })
		local strap = S.part({ size = Vector3.new(0.5, 0.12, 1), color = BELT, mat = "Fabric", transp = 1, life = L })
		local buckle = S.part({ size = Vector3.new(0.7, 0.5, 0.25), color = SILVER, mat = "Metal", transp = 1, life = L })
		local bands, wheels, lamps = {}, {}, {}
		for i = 1, 3 do
			bands[i] = S.part({ size = Vector3.new(3.1, 2.7, 0.25), color = cR, mat = "CorrodedMetal", life = L })
		end
		for i = 1, 4 do
			wheels[i] = S.part({ size = Vector3.new(0.5, 1.3, 1.3), color = BLACK, transp = 1, life = L })
		end
		for i = 1, 2 do
			lamps[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = LAMP, neon = true, transp = 1, life = L })
		end
		-- l'auto sta di fianco alla corsia, col finestrino verso il nemico, e non si sposta mai
		local A = S.ground(P - d * 7 - side * 1.5)
		local carDir = side
		-- len = lunghezza (3 = cubo), y = caduta/salti, car = 1 quando e' un'auto, belt = quanto e' uscita la cintura
		local st = { len = 3, y = 14, car = 0, roll = 0, belt = 0, tug = 0 }
		local function target()
			if e and e.alive and (G.pos(e) - P).Magnitude < 12 then
				return G.pos(e)
			end
			return P + UP * 3
		end
		S.loop(function(dt, t)
			if not body.Parent or st.dead then
				return false
			end
			local cf = S.face(A + UP * (1.3 + st.y), carDir)
			local sq = 3 / st.len
			body.Size = Vector3.new(3, 2.6 * math.clamp(sq, 0.6, 1.4), st.len)
			body.CFrame = cf
			for i = 1, 3 do
				bands[i].CFrame = cf * CFrame.new(0, 0, (i - 2) * st.len * 0.3)
			end
			cabin.Transparency = 1 - st.car * 0.6
			cabin.CFrame = cf * CFrame.new(0, 1.8, 0.3)
			for i = 1, 4 do
				local sx = (i % 2 == 0) and 1.6 or -1.6
				local sz = ((i <= 2) and -0.35 or 0.35) * st.len
				wheels[i].Transparency = 1 - st.car
				wheels[i].CFrame = cf * CFrame.new(sx, -1.1, sz) * CFrame.Angles(st.roll, 0, 0)
			end
			for i = 1, 2 do
				lamps[i].Transparency = 1 - st.car
				lamps[i].CFrame = cf * CFrame.new((i == 1) and -0.9 or 0.9, 0.3, -st.len / 2)
			end
			if st.belt > 0 then
				local W = (cf * CFrame.new(-1.4, 1.6, 0.3)).Position
				local T = target()
				local wob = UP * math.sin(t * 40) * 0.3 * st.tug
				local tip = W:Lerp(T, st.belt) + wob
				strap.Transparency = 0
				strap.Size = Vector3.new(0.5, 0.12, math.max(0.2, (tip - W).Magnitude))
				strap.CFrame = CFrame.lookAt((W + tip) / 2, tip)
				buckle.Transparency = 0
				buckle.CFrame = CFrame.lookAt(tip, tip + (tip - W))
			else
				strap.Transparency = 1
				buckle.Transparency = 1
			end
			return S.alive(rec)
		end, L)
		S.anim(0.3, function(a)
			st.y = 14 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = A, r = 3 })
		end)
		for i = 1, 3 do
			G.after(0.35 + i * 0.13, function()
				st.len = 3 + i * 1.1
				st.car = i / 3
				S.show("label", A + UP * (3.5 + i * 0.4), { tx = "POP!", c = cB, size = 0.7 })
			end, "pressa_per_auto pop")
		end
		S.seq({
			{ 0.8, function()
				S.show("label", A + UP * 4.5, { tx = "TUNK TUNK", c = cR, size = 0.8 })
				S.anim(0.35, function(a, dt)
					st.y = math.abs(math.sin(a * math.pi * 2)) * 0.8
					st.roll = st.roll + dt * 18
				end, function()
					st.y = 0
					S.say(body, "NON PARTE!", LAMP, 0.5)
				end)
			end },
			{ 1.2, function()
				S.say(A + UP * 5, "ALLACCIARE LE CINTURE!", LAMP, 0.7)
				S.warn(P, 3, 0.65, c)
				S.anim(0.3, function(a)
					st.belt = S.ease.out(a)
				end)
			end },
			{ 1.85, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "CLIC!", c = SILVER, size = 1.1 })
				S.hit(u, P, 3, 5 * k, { knock = 0, stun = 0.5, slow = 1.5, fx = item.fx, bag = rec })
				S.warn(P, 3.5, 0.6, c)
			end },
			{ 2.45, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.tug = 1
				S.show("label", P + UP * 5.5, { tx = "ZIP!", c = BELT, size = 1 })
				S.hit(u, P + d * 2.5, 4, 3 * k, { knock = 12, fx = item.fx, bag = rec })
				-- la cintura lo tiene: il cerchio finale si blocca dove si trova adesso
				st.Q = S.ground(target())
				S.warn(st.Q, 3.5, 0.55, c)
			end },
			{ 3.0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.tug = 0
				local Q = st.Q or P
				S.show("label", Q + UP * 6, { tx = "SCATTO!", c = LAMP, size = 1.3 })
				S.show("ring", Q + UP * 1, { c = BELT, r = 4 })
				S.hit(u, Q, 3.5, 7 * k, { knock = 8, up = 30, fx = item.fx, bag = rec })
				S.anim(0.2, function(a)
					st.belt = 1 - a
				end)
			end },
			{ 3.25, function()
				S.anim(0.12, function(a)
					st.len = 6.3 - 4.3 * a
				end, function()
					st.car = 0
					S.show("label", A + UP * 4, { tx = "SQUISH!", c = cB, size = 1.1 })
					S.anim(0.5, function(a)
						st.len = 2 + S.ease.elastic(a)
						st.y = math.abs(math.sin(a * math.pi * 2)) * (1.5 - a)
					end)
				end)
			end },
			{ 3.85, function()
				st.dead = true
				S.fade(body, 0.3)
				S.fade(cabin, 0.3)
				S.fade(strap, 0.3)
				S.fade(buckle, 0.3)
				for i = 1, 3 do
					S.fade(bands[i], 0.3)
				end
				for i = 1, 4 do
					S.fade(wheels[i], 0.3)
				end
				for i = 1, 2 do
					S.fade(lamps[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "pressa_per_auto")
		end,
	}
end
