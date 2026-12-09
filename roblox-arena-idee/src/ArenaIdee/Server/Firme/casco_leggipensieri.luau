-- CASCO LEGGIPENSIERI (stella O, beam): il raggio che ingarbuglia i pensieri resta. Al primo colpo e poi
-- ogni tre, un caschetto con due antenne a molla vola in testa al nemico, "CLIC!", e fa "LEGGO... LEGGO...".
-- Sopra di lui si gonfia una nuvoletta del pensiero: "STA PENSANDO A... UN PANINO!" (o a una paperella,
-- una sveglia, un orsetto). Il pensiero diventa vero e gigante e gli cade in testa: "BONK!" (cerchio d'avviso).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local BLUE = Color3.fromRGB(70, 160, 255)
	local THOUGHTS = {
		{ "UN PANINO!", "food_dish", "sandwich", Color3.fromRGB(230, 180, 100) },
		{ "UNA PAPERELLA!", "toy", "duck", Color3.fromRGB(255, 220, 40) },
		{ "UNA SVEGLIA!", "clock", "alarm", Color3.fromRGB(230, 60, 60) },
		{ "UN ORSETTO!", "toy", "teddy", Color3.fromRGB(170, 110, 70) },
	}

	local function read(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.cascoT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SILVER
		local c = G.fxColor(item.fx, item.colors[2] or BLUE)
		local th = THOUGHTS[math.random(1, #THOUGHTS)]
		local L = 3
		local dome = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.6, 2.4), color = cS, mat = "Metal", life = L, cf = CFrame.new(G.pos(u) + UP * 4) })
		local ant = {}
		for i = 1, 2 do
			ant[i] = {
				s = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.18, 0.18), color = cS, life = L }),
				b = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = c, neon = true, life = L }),
			}
		end
		local cloud = {}
		for i = 1, 4 do
			local r = i == 4 and 3.2 or 0.5 + i * 0.3
			cloud[i] = S.part({ shape = "Ball", size = Vector3.new(r, r * 0.8, r), color = Color3.new(1, 1, 1), transp = 1, life = L })
		end
		local st = { pos = G.pos(u) + UP * 4, onHead = false, wig = 1 }
		S.loop(function(dt, t)
			if not dome.Parent then
				return false
			end
			if st.onHead and e.alive then
				st.pos = G.pos(e) + UP * ((e.height or 5) * 0.55 + 0.6)
				dome.CFrame = CFrame.new(st.pos)
			else
				st.pos = dome.Position
			end
			for i = 1, 2 do
				local s = i == 1 and 1 or -1
				local lean = s * 0.4 + math.sin(t * 14 + i) * 0.25 * st.wig
				local cf = CFrame.new(st.pos + UP * 0.4) * CFrame.Angles(0, 0, lean) * CFrame.new(0, 0.9, 0)
				ant[i].s.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
				ant[i].b.CFrame = cf * CFrame.new(0, 0.9, 0)
			end
			for i = 1, 4 do
				local q = st.pos + UP * (1.5 + i * 1.1 + (i == 4 and 1.3 or 0)) + Vector3.new(i * 0.35, 0, 0)
				cloud[i].CFrame = CFrame.new(q + UP * math.sin(t * 3 + i) * 0.1)
			end
			return u.alive
		end, L)
		S.fly(dome, st.pos, G.pos(e) + UP * 3.5, 0.3, 4, function()
			st.onHead = true
			S.say(dome, "CLIC! LEGGO... LEGGO...", c, 0.8)
			S.show("glyphs", st.pos + UP * 2, { tx = "~", c = c, mode = "orbit", n = 4 })
		end)
		for i = 1, 4 do
			G.after(0.35 + i * 0.12, function()
				cloud[i].Transparency = 0.1
			end, "casco nuvola")
		end
		local P
		local thing
		G.after(0.95, function()
			if not (u.alive and e.alive) then
				return
			end
			st.wig = 3
			P = S.ground(G.pos(e))
			S.say(cloud[4], "STA PENSANDO A... " .. th[1], th[4], 1)
			local ok, m = pcall(S.prop, th[2], th[3], { th[4], Color3.new(1, 1, 1), Color3.fromRGB(40, 40, 40) }, 3.6)
			if not ok or not m then
				m = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = th[4] })
			end
			thing = m
			S.remove(thing, L - 0.95)
			S.place(thing, CFrame.new(P + UP * 11))
			S.warn(P, 3.5, 0.85, c)
		end, "casco pensiero")
		G.after(1.85, function()
			if not (thing and P) then
				return
			end
			for i = 1, 4 do
				cloud[i].Transparency = 1
			end
			S.fly(thing, P + UP * 11, P + UP * 1.5, 0.22, 0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BONK!", c = th[4], size = 1.3 })
				S.show("glyphs", P + UP * 4, { tx = "?!", c = c, mode = "swirl", n = 6 })
				local _, list = S.hit(u, P, 3.5, 9 * k, { knock = 8, up = 6, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.8)
				end
			end)
		end, "casco bonk")
		G.after(2.4, function()
			st.onHead = false
			S.say(dome, "PLOP!", cS, 0.4)
			S.fly(dome, st.pos, st.pos + UP * 6, 0.3, 2, function()
				S.fade(dome, 0.2)
			end, 2)
			for i = 1, 2 do
				S.fade(ant[i].s, 0.3)
				S.fade(ant[i].b, 0.3)
			end
			if thing and thing.Parent then
				S.fade(thing, 0.4)
			end
		end, "casco via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.cascoT or 0) then
				return
			end
			read(ps, item, w)
		end,
	}
end
