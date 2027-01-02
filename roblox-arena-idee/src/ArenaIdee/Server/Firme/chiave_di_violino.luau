-- CHIAVE DI VIOLINO (stella P, throw): la chiave di sol lanciata come un boomerang resta. In piu' sopra il
-- nemico spunta un SOLE addormentato con un buco della serratura in mezzo: "IL SOLE E' CHIUSO A CHIAVE!".
-- Ma tu hai proprio la chiave di SOL! Una seconda chiave vola su, si infila nella serratura e gira, "CLIC!
-- CLIC!" (il cerchio dorato e' l'avviso), il sole si sveglia e apre lo sportello sotto la pancia: "SOLE!",
-- una colonna di luce calda abbaglia chi sta sotto, e un ultimo raggio "SOL!" lo fa saltare. Poi la chiave
-- si sfila, richiude a chiave e torna da te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 205, 50)
	local SLEEPY = Color3.fromRGB(200, 160, 70)
	local DARK = Color3.fromRGB(40, 30, 20)
	local NR = 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cK = item.colors[1] or DARK
			local cS = item.colors[2] or SUN
			local c = G.fxColor(item.fx, cS)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.9
				local C = P + UP * 15
				local sun = S.part({ shape = "Ball", size = Vector3.new(6, 6, 6), color = SLEEPY, life = L })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = DARK, life = L })
				local slot = S.part({ size = Vector3.new(0.3, 1.2, 0.5), color = DARK, life = L })
				local door = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.4, 3.4), color = Color3.fromRGB(230, 150, 40), life = L })
				local rays = {}
				for i = 1, NR do
					rays[i] = S.part({ size = Vector3.new(0.5, 2, 0.5), color = SLEEPY, life = L })
				end
				local ok, key = pcall(S.model, item, { height = 4 })
				if not ok or not key then
					key = S.part({ size = Vector3.new(0.6, 4, 1.2), color = cK, mat = "Metal" })
				end
				S.remove(key, L)
				local st = { spin = 0, rs = 0.5, door = 0, turn = 0, kp = G.pos(u) + UP * 4, inKey = false, bright = 0 }
				S.loop(function(dt, t)
					if not sun.Parent then
						return false
					end
					st.spin = st.spin + st.rs * dt
					local F = CFrame.lookAt(C, C - d)
					sun.CFrame = F
					hole.CFrame = F * CFrame.new(0, 0.3, -2.9) * CFrame.Angles(0, math.pi / 2, 0)
					slot.CFrame = F * CFrame.new(0, -0.4, -2.95)
					door.CFrame = F * CFrame.new(0, -2.9, 1.7) * CFrame.Angles(st.door, 0, 0) * CFrame.new(0, 0, -1.7) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, NR do
						local a = st.spin + i / NR * math.pi * 2
						rays[i].CFrame = F * CFrame.Angles(0, 0, a) * CFrame.new(0, 4.2 + st.bright * 0.8, 0)
					end
					if key.Parent then
						local kc
						if st.inKey then
							kc = CFrame.lookAt(st.kp, st.kp + d) * CFrame.Angles(0, 0, st.turn)
						else
							kc = CFrame.lookAt(st.kp, st.kp + d) * CFrame.Angles(0, 0, t * 12)
						end
						S.place(key, kc)
					end
					return S.alive(rec)
				end, L)
				S.fx("poof", { c = cS, pos = C, r = 4 })
				S.say(C + UP * 5, "IL SOLE E' CHIUSO A CHIAVE!", cS, 1)
				S.show("glyphs", C + UP * 3, { tx = "z", c = SLEEPY, mode = "rise", n = 3 })
				-- la chiave di sol vola nella serratura
				local lockP = C - d * 4.2 + UP * 0.1
				local k0 = st.kp
				S.anim(0.5, function(a)
					st.kp = k0:Lerp(lockP, S.ease.out(a)) + UP * math.sin(a * math.pi) * 3
				end, function()
					st.inKey = true
				end)
				S.seq({
					{ 0.6, function()
						S.warn(P, 5, 1.15, c)
						S.anim(0.25, function(a)
							st.turn = a * math.pi / 2
						end)
						S.show("label", lockP + UP * 3, { tx = "CLIC!", c = cS, size = 0.9 })
					end },
					{ 1.0, function()
						S.anim(0.25, function(a)
							st.turn = math.pi / 2 + a * math.pi / 2
						end)
						S.show("label", lockP + UP * 4, { tx = "CLIC!", c = cS, size = 1 })
						sun.Color = cS
						for i = 1, NR do
							rays[i].Color = cS
							rays[i].Material = Enum.Material.Neon
						end
						st.rs = 3
						S.anim(0.6, function(a)
							st.bright = a
						end)
					end },
					{ 1.5, function()
						S.anim(0.2, function(a)
							st.door = a * 1.6
						end)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "SOLE!", c = cS, size = 1.5 })
						S.show("spot", P, { c = cS, dur = 1 })
						local beam = S.part({ shape = "Cylinder", size = Vector3.new(14, 7, 7), color = cS, neon = true, transp = 0.6, life = 1.2, cf = CFrame.new(P + UP * 7) * CFrame.Angles(0, 0, math.pi / 2) })
						S.fade(beam, 1.1)
						S.hit(u, P, 5, 8 * k, { knock = 6, stun = 0.8, fx = item.fx, bag = rec })
						S.show("flash", P, { c = cS, r = 8 })
						st.rs = 8
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SOL!", c = cS, size = 1.1 })
						S.show("sparkle", P + UP * 3, { c = cS, n = 8 })
						S.hit(u, P, 5, 3 * k, { knock = 10, up = 12, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						st.door = 0
						st.rs = 0.5
						S.anim(0.25, function(a)
							st.turn = math.pi * (1 - a)
						end, function()
							st.inKey = false
							S.say(lockP, "CLIC.", cK, 0.5)
							local from = st.kp
							S.anim(0.5, function(a)
								local back = u.alive and (G.pos(u) + UP * 3) or from
								st.kp = from:Lerp(back, a) + UP * math.sin(a * math.pi) * 3
							end, function()
								if key.Parent then
									S.fade(key, 0.2)
								end
							end)
						end)
					end },
					{ 3.5, function()
						S.fade(sun, 0.3)
						S.fade(hole, 0.3)
						S.fade(slot, 0.3)
						S.fade(door, 0.3)
						for i = 1, NR do
							S.fade(rays[i], 0.3)
						end
					end },
				})
			end, "chiave")
		end,
	}
end
