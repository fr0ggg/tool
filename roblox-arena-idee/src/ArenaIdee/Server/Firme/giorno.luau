-- GIORNO (stella T, buff): sorge un nuovo giorno e ti senti come nuovo, come sempre. In piu' sopra il nemico
-- cala la NOTTE: una cupola blu scuro piena di stelline che lo chiude dentro (il cerchio e' l'avviso). Ma
-- da dentro qualcuno bussa: "TOC!", "TOC!", sul guscio si aprono crepe dorate... e il giorno nasce come un
-- pulcino dall'uovo! "SPUNTA IL GIORNO!": la cupola va in pezzi, il sole bambino col suo faccino sale su
-- portandosi dietro il nemico, e saluta tutti: "BUONGIORNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NIGHT = Color3.fromRGB(30, 35, 90)
	local STAR = Color3.fromRGB(255, 255, 230)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local PINK = Color3.fromRGB(255, 170, 160)
	local R = 5

	local function dawn(ps, item)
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
		local c1 = item.colors[1] or GOLD
		local c2 = item.colors[2] or PINK
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.1
		local dome = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = NIGHT, transp = 0.2, life = L, cf = CFrame.new(P) })
		-- direzioni sulla cupola (verso chi guarda, cosi' si vedono)
		local dirs = {}
		for i = 1, 6 do
			local a = (i - 3.5) * 0.45
			local v = (-d * math.cos(a) + sd * math.sin(a)) * 0.75 + UP * (0.45 + (i % 3) * 0.18)
			dirs[i] = v.Unit
		end
		local stars, cracks = {}, {}
		for i = 1, 5 do
			stars[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = STAR, neon = true, transp = 1, life = 1.7 })
		end
		for i = 1, 4 do
			cracks[i] = S.part({ size = Vector3.new(0.18, 0.18, 2.6), color = c1, neon = true, transp = 1, life = 1.7 })
		end
		S.anim(0.3, function(a)
			local D = 2 * R * S.ease.out(a) + 0.1
			dome.Size = Vector3.new(D, D, D)
		end, function()
			for i = 1, 5 do
				stars[i].Transparency = 0
				stars[i].CFrame = CFrame.new(P + dirs[i] * (R + 0.05))
			end
		end)
		S.say(P + UP * (R + 2), "SSST... E' ANCORA NOTTE", STAR, 0.7)
		S.warn(P, R, 1.6, c)
		local function knock(i)
			local v = dirs[i % 6 + 1]
			local q = P + v * (R + 0.05)
			local t = (UP - v * v.Y)
			if t.Magnitude < 0.05 then
				t = d
			end
			cracks[i].Transparency = 0
			cracks[i].CFrame = CFrame.lookAt(q, q + t.Unit) * CFrame.Angles(0, 0, (i % 2 == 0) and 0.5 or -0.5)
			S.show("label", q + UP * 1.5, { tx = "TOC!", c = c1, size = 0.7 })
			local D = 2 * R
			S.anim(0.12, function(a)
				local s = D * (1 + 0.06 * math.sin(a * math.pi))
				dome.Size = Vector3.new(s, s, s)
			end)
		end
		S.seq({
			{ 0.55, function()
				knock(1)
			end },
			{ 0.85, function()
				knock(2)
				if u.alive then
					S.hit(u, P, R - 1, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = bag })
				end
			end },
			{ 1.1, function()
				knock(3)
				knock(4)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.remove(dome)
				for i = 1, 5 do
					S.remove(stars[i])
				end
				for i = 1, 4 do
					S.remove(cracks[i])
				end
				for i = 1, 6 do
					local sh = S.part({ shape = "Wedge", size = Vector3.new(0.4, 2.4, 2.4), color = NIGHT, life = 0.8 })
					local a = i * math.pi / 3
					local o = Vector3.new(math.cos(a), 0, math.sin(a))
					S.fly(sh, P + o * 3 + UP * 2.5, S.ground(P + o * 11) + UP * 0.5, 0.5, 3, nil, 2)
					S.fade(sh, 0.6)
				end
				S.flash(P + UP * 2, c1, 10)
				S.show("label", P + UP * 8, { tx = "SPUNTA IL GIORNO!", c = c1, size = 1.3 })
				S.hit(u, P, R, 9 * k, { knock = 6, up = 30, fx = item.fx, bag = bag })
				local sun = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = c1, neon = true, life = 1.5 })
				local cheeks = {}
				for i = 1, 2 do
					cheeks[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c2, neon = true, life = 1.5 })
				end
				local rays = {}
				for i = 1, 4 do
					rays[i] = S.part({ size = Vector3.new(0.3, 0.3, 6.4), color = c1, neon = true, transp = 0.3, life = 1.5 })
				end
				S.anim(1.2, function(a, dt)
					local Q = P + UP * (1 + 9 * S.ease.out(a))
					sun.CFrame = CFrame.new(Q)
					cheeks[1].CFrame = CFrame.new(Q - d * 1.3 + sd * 0.8)
					cheeks[2].CFrame = CFrame.new(Q - d * 1.3 - sd * 0.8)
					for i = 1, 4 do
						rays[i].CFrame = CFrame.lookAt(Q, Q - d) * CFrame.Angles(0, 0, i * math.pi / 4 + a * 3) * CFrame.Angles(math.pi / 2, 0, 0)
					end
				end, function()
					S.fade(sun, 0.3)
					S.fade(cheeks[1], 0.3)
					S.fade(cheeks[2], 0.3)
					for i = 1, 4 do
						S.fade(rays[i], 0.3)
					end
				end)
				G.after(0.6, function()
					S.say(sun, "BUONGIORNO!", c2, 0.8)
					S.show("sparkle", P + UP * 9, { c = c1, n = 10 })
				end, "giorno saluto")
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				dawn(ps, item)
			end, "giorno")
		end,
	}
end
