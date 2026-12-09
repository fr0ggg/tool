-- CHIP DI POTENZIAMENTO (stella T, transform): inserisci il chip e diventi un robot, come sempre. In piu' il
-- chip ha ancora spazio libero: vola dentro una vecchia CASSETTA di legno accanto al nemico, "CLIC!
-- INSTALLAZIONE...", e la cassetta si aggiorna davanti a tutti. VERSIONE 1.0: le spunta sotto una molla e fa
-- un saltone, "BOING!". VERSIONE 2.0: due braccia a fisarmonica che fanno "CLAP!" proprio sul nemico.
-- VERSIONE 3.0: quattro ruotine e una trombetta, "PE-PE!", e gli corre addosso. Poi "AGGIORNAMENTO
-- COMPLETATO!" e la cassetta, tutta fiera, si smonta in un mucchietto di assi che salutano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(175, 125, 70)
	local GREEN = Color3.fromRGB(60, 190, 90)
	local GOLD = Color3.fromRGB(240, 200, 70)
	local GREY = Color3.fromRGB(150, 150, 160)
	local BLACK = Color3.fromRGB(30, 30, 35)

	local function upgrade(ps, item)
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
		local cG = item.colors[1] or GREEN
		local cO = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 4.4
		local box = S.part({ size = Vector3.new(2.6, 2.6, 2.6), color = WOOD, mat = "WoodPlanks", life = L })
		local chip = S.part({ size = Vector3.new(1.2, 0.2, 1.2), color = cG, neon = true, life = L })
		local spring = S.part({ shape = "Cylinder", size = Vector3.new(1, 1, 1), color = GREY, mat = "Metal", transp = 1, life = L })
		local arms, wheels = {}, {}
		for i = 1, 2 do
			arms[i] = S.part({ size = Vector3.new(0.5, 0.5, 1), color = GREY, mat = "DiamondPlate", transp = 1, life = L })
		end
		for i = 1, 4 do
			wheels[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.2, 1.2), color = BLACK, transp = 1, life = L })
		end
		local horn = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cO, transp = 1, life = L })
		-- pos = dove sta la cassetta, hop = salto sulla molla, reach = braccia, roll = ruote che girano
		local st = { pos = S.ground(P - d * 3.5), hop = 0, spring = 0, reach = 0, clap = 0, roll = 0, v = 0 }
		S.loop(function(dt, t)
			if not box.Parent or st.dead then
				return false
			end
			local lift = st.spring * 1.2 + st.hop + ((st.v >= 3) and 0.6 or 0)
			local cf = S.face(st.pos + UP * (1.3 + lift), d)
			box.CFrame = cf
			if st.chipIn then
				chip.CFrame = cf * CFrame.new(0, 1.35, 0) * CFrame.Angles(0, t * 2, 0)
			end
			if st.v >= 1 then
				spring.Transparency = 0
				local sh = 0.4 + st.spring * 1.2 + st.hop
				spring.Size = Vector3.new(sh, 1, 1)
				spring.CFrame = cf * CFrame.new(0, -1.3 - sh / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			for i = 1, 2 do
				local sg = (i == 1) and -1 or 1
				local len = 0.2 + st.reach * 4.2
				local ang = sg * (0.5 - st.clap * 0.8)
				arms[i].Transparency = (st.v >= 2) and 0 or 1
				arms[i].Size = Vector3.new(0.5, 0.5, len)
				arms[i].CFrame = cf * CFrame.new(sg * 1.4, 0.2, -0.6) * CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -len / 2)
			end
			for i = 1, 4 do
				local sx = (i % 2 == 0) and 1.4 or -1.4
				local sz = (i <= 2) and -0.9 or 0.9
				wheels[i].Transparency = (st.v >= 3) and 0 or 1
				wheels[i].CFrame = cf * CFrame.new(sx, -1.3, sz) * CFrame.Angles(st.roll, 0, 0)
			end
			horn.Transparency = (st.v >= 3) and 0 or 1
			horn.CFrame = cf * CFrame.new(0.8, 1.6, -0.8)
			return u.alive
		end, L)
		local from = G.pos(u) + UP * 3
		chip.CFrame = CFrame.new(from)
		S.fly(chip, from, st.pos + UP * 2.7, 0.35, 3, function()
			st.chipIn = true
		end)
		local function ver(tx)
			S.show("meter", box, { tx = tx, c = cG, dur = 0.45 })
			S.say(box, tx, cO, 0.6)
		end
		S.seq({
			{ 0.35, function()
				S.say(box, "CLIC! INSTALLAZIONE...", cG, 0.6)
				S.show("sparkle", st.pos + UP * 2, { c = cG, c2 = cO, n = 8, r = 2 })
			end },
			{ 0.55, function()
				ver("VERSIONE 1.0")
				st.v = 1
				S.warn(st.pos, 4.4, 0.7, c)
				S.anim(0.3, function(a)
					st.spring = a
				end)
			end },
			{ 0.9, function()
				S.anim(0.35, function(a)
					st.hop = 5 * math.sin(a * math.pi)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", st.pos + UP * 4, { tx = "BOING!", c = cO, size = 1.1 })
					S.fx("thud", { pos = st.pos, r = 3 })
					S.hit(u, st.pos, 4.4, 4 * k, { knock = 10, up = 12, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.45, function()
				ver("VERSIONE 2.0")
				st.v = 2
				S.warn(P, 3.2, 0.75, c)
				S.anim(0.4, function(a)
					st.reach = S.ease.back(a)
				end)
			end },
			{ 2.05, function()
				S.anim(0.12, function(a)
					st.clap = a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "CLAP!", c = cG, size = 1.2 })
					S.hit(u, P, 3.2, 5 * k, { knock = 0, stun = 0.7, fx = item.fx, bag = bag })
					S.anim(0.3, function(a)
						st.reach = 1 - a
						st.clap = 1 - a
					end)
				end)
			end },
			{ 2.45, function()
				ver("VERSIONE 3.0")
				st.v = 3
				st.spring = 0
				spring.Transparency = 1
				local lane = st.pos + d * 4.5
				S.part({ size = Vector3.new(3.2, 0.12, 10), cf = S.face(lane + UP * 0.08, d), color = c, neon = true, transp = 0.55, life = 0.8 })
				S.warn(P, 3, 0.75, c)
			end },
			{ 2.75, function()
				S.say(horn, "PE-PE!", cO, 0.5)
			end },
			{ 3.2, function()
				local a0 = st.pos
				local seen = {}
				S.anim(0.4, function(a, dt)
					local prev = st.pos
					st.pos = a0 + d * 9 * a
					st.roll = st.roll + dt * 25
					if u.alive then
						S.sweep(u, prev + UP * 1.5, st.pos + UP * 1.5, 2.2, 7 * k, { knock = 26, up = 10, fx = item.fx, bag = bag }, seen)
					end
				end, function()
					S.say(box, "AGGIORNAMENTO COMPLETATO!", cG, 0.7)
				end)
			end },
			{ 4.0, function()
				st.dead = true
				S.show("props", st.pos + UP * 1.5, { c = WOOD, c2 = cG, mode = "wedge", n = 8, r = 3 })
				S.fade(box, 0.2)
				S.fade(chip, 0.2)
				S.fade(spring, 0.2)
				S.fade(horn, 0.2)
				for i = 1, 2 do
					S.fade(arms[i], 0.2)
				end
				for i = 1, 4 do
					S.fade(wheels[i], 0.2)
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
			G.after(0.15, function()
				upgrade(ps, item)
			end, "chip_potenziamento")
		end,
	}
end
