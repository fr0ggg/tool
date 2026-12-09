-- GIRO DEL MONDO (stella R, strike): il mondo che gira e risucchia i nemici resta. In piu' sopra il nemico
-- spunta un MAPPAMONDINO inventato, tutto mare e isolette verdi, e attorno gli girano un SOLE e una LUNA che
-- si rincorrono sempre piu' veloci: "GIORNO!" "NOTTE!" "GIORNO!" "NOTTE!", e la luce sul nemico cambia a ogni
-- giro (il cerchio e' l'avviso). Il giro del mondo in tre secondi finisce col JET LAG: "CHE ORE SONO?!", il
-- mappamondino gli cade in testa, "TUNK!", e lui crolla mezzo addormentato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SEA = Color3.fromRGB(70, 150, 230)
	local LAND = Color3.fromRGB(100, 200, 110)
	local SUN = Color3.fromRGB(255, 210, 60)
	local MOON = Color3.fromRGB(215, 220, 240)
	local NIGHT = Color3.fromRGB(60, 70, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cS = item.colors[1] or SEA
				local cL = item.colors[2] or LAND
				local c = G.fxColor(item.fx, SUN)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.3
				local globe = S.part({ shape = "Ball", size = Vector3.new(3.2, 3.2, 3.2), color = cS, life = L })
				local isl = {
					S.part({ shape = "Ball", size = Vector3.new(1.4, 1, 1.6), color = cL, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(1, 0.8, 1.1), color = cL, life = L }),
				}
				local sun = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = SUN, neon = true, life = L })
				local moon = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = MOON, neon = true, life = L })
				-- g: centro del globo; spin: rotazione; orb: angolo dell'orbita; spd: velocita'
				local st = { g = P + UP * 14, spin = 0, orb = 0, spd = 2 }
				S.loop(function(dt)
					if not globe.Parent then
						return false
					end
					st.spin = st.spin + dt * (1 + st.spd * 0.5)
					st.orb = st.orb + dt * st.spd
					local gc = CFrame.new(st.g) * CFrame.Angles(0.35, st.spin, 0)
					globe.CFrame = gc
					isl[1].CFrame = gc * CFrame.new(1.25, 0.5, 0)
					isl[2].CFrame = gc * CFrame.new(-0.6, -0.4, 1.25)
					local o = Vector3.new(math.cos(st.orb), 0.25 * math.sin(st.orb * 2), math.sin(st.orb)) * 3.4
					if sun.Parent then
						sun.CFrame = CFrame.new(st.g + o)
					end
					if moon.Parent then
						moon.CFrame = CFrame.new(st.g - o)
					end
					return true
				end, L)
				S.anim(0.35, function(a)
					st.g = P + UP * (14 - 6.5 * S.ease.out(a))
				end)
				S.warn(P, 3.6, 1.5, c)
				S.anim(1.2, function(a)
					st.spd = 2 + a * a * 16
				end)
				local function phase(t, day)
					G.after(t, function()
						if not S.alive(rec) then
							return
						end
						S.show("spot", P, { c = day and SUN or NIGHT, dur = 0.3 })
						S.show("label", P + UP * 11, { tx = day and "GIORNO!" or "NOTTE!", c = day and SUN or MOON, size = 0.8 + t * 0.2 })
					end, "giro_del_mondo")
				end
				phase(0.3, true)
				phase(0.6, false)
				phase(0.85, true)
				phase(1.1, false)
				S.seq({
					{ 1.3, function()
						st.spd = 0
						S.say(P + UP * 11, "CHE ORE SONO?!", c, 0.8)
						S.fade(sun, 0.2)
						S.fade(moon, 0.2)
						local g0 = st.g
						S.anim(0.22, function(a)
							st.g = g0:Lerp(P + UP * 3, a * a)
						end)
					end },
					{ 1.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TUNK!", c = cS, size = 1.3 })
						S.fx("thud", { pos = P, r = 3.5 })
						local _, list = S.hit(u, P, 3.6, 9 * k, { knock = 6, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "sleep", 1.3)
						end
						S.show("glyphs", P + UP * 4, { tx = "ZZZ", c = MOON, mode = "rise" })
						local g0 = st.g
						local g1 = P + UP * 0.5 + G.flatDir(G.pos(u), P) * 6
						S.anim(0.6, function(a)
							st.g = g0:Lerp(g1, a) + UP * 4 * math.sin(a * math.pi)
						end)
					end },
					{ 2.5, function()
						S.fade(globe, 0.4)
						S.fade(isl[1], 0.4)
						S.fade(isl[2], 0.4)
					end },
				})
			end, "giro_del_mondo")
		end,
	}
end
