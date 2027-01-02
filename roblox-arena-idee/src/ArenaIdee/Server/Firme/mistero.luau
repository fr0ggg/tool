-- MISTERO (stella T, shoot): i punti interrogativi che inseguono e confondono restano. Al primo tiro e poi
-- ogni cinque, attorno al nemico sale una nebbiolina viola da giallo poliziesco, "MISTERO...", e dalla nebbia
-- spunta un PUNTO INTERROGATIVO gigante che dondola pensieroso: "CHI SARA'?". Il suo puntino gli saltella
-- addosso due volte, "TOC?" "TOC?" (il cerchio e' l'avviso), poi il "?" si capovolge e il ricciolo fa da
-- UNCINO: lo aggancia e lo tira su, "TROVATO!". Infine si raddrizza in un "!" tutto contento: "CASO RISOLTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLA = Color3.fromRGB(150, 80, 220)
	local GIALLO = Color3.fromRGB(255, 215, 60)
	local R = 1.9

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.misteroT = G.now() + 3.9
		local k = S.mul(item)
		local bag = { item = item }
		local cV = item.colors[1] or VIOLA
		local cG = item.colors[2] or GIALLO
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.9
		-- forma del "?" (coordinate nel piano: x = side, y = su; il centro del ricciolo e' 0,0)
		local q, ex = {}, {}
		for i = 0, 6 do
			local th = math.rad(165 - i * 42.5)
			q[#q + 1] = Vector3.new(math.cos(th) * R, math.sin(th) * R, 0)
		end
		q[#q + 1] = Vector3.new(0, -R - 0.9, 0)
		q[#q + 1] = Vector3.new(0, -R - 1.8, 0)
		for i = 1, #q do
			ex[i] = Vector3.new(0, 3.2 - (i - 1) * 0.75, 0)
		end
		local balls = {}
		for i = 1, #q do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cV, mat = "Neon", life = L })
		end
		local dot = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = cG, mat = "Neon", life = L })
		local DOT = Vector3.new(0, -R - 3.4, 0)
		local home = P + side * 4.5 + UP * (R + 4.2)
		local st = { o = home, phi = 0, s = 0, m = 0, rock = 1, dot = nil }
		local function world(l)
			local x = l.X * math.cos(st.phi) - l.Y * math.sin(st.phi)
			local y = l.X * math.sin(st.phi) + l.Y * math.cos(st.phi)
			return st.o + (side * x + UP * y) * st.s
		end
		S.loop(function(dt, t)
			if not dot.Parent then
				return false
			end
			local keep = st.phi
			st.phi = st.phi + math.sin(t * 5) * 0.18 * st.rock
			for i = 1, #q do
				balls[i].CFrame = CFrame.new(world(q[i]:Lerp(ex[i], st.m)))
			end
			dot.CFrame = CFrame.new(st.dot or world(DOT))
			st.phi = keep
			return u.alive
		end, L)
		S.fx("cloud", { c = cV, pos = P + UP * 2, r = 7, time = 2.2 })
		S.say(P + UP * 7, "MISTERO...", cV, 0.9)
		S.anim(0.4, function(a)
			st.s = S.ease.back(a)
		end)
		-- il puntino salta sul nemico e torna al suo posto
		local function hop(dmg)
			local from = world(DOT)
			S.anim(0.4, function(a)
				local to = P + UP * 1
				local x = a < 0.5 and a * 2 or (1 - a) * 2
				st.dot = from:Lerp(to, x) + UP * math.sin(x * math.pi) * 3
			end, function()
				st.dot = nil
			end)
			G.after(0.2, function()
				if u.alive then
					S.show("label", P + UP * 5, { tx = "TOC?", c = cG, size = 0.9 })
					S.hit(u, P, 3, dmg, { knock = 2, fx = item.fx, bag = bag })
				end
			end, "mistero")
		end
		S.seq({
			{ 0.35, function()
				S.say(home + UP * 4, "CHI SARA'?", cG, 0.8)
				S.warn(P, 3.2, 1.6, c)
			end },
			{ 1.15, function()
				hop(3 * k)
			end },
			{ 1.65, function()
				hop(3 * k)
			end },
			{ 1.95, function()
				st.rock = 0
				S.warn(P, 3.4, 0.7, c)
				local from = st.o
				S.anim(0.5, function(a)
					local s = S.ease.inOut(a)
					st.phi = math.pi * s
					st.o = from:Lerp(P + UP * 2.6, s)
				end)
			end },
			{ 2.65, function()
				if u.alive then
					S.show("label", P + UP * 8, { tx = "TROVATO!", c = cG, size = 1.2 })
					S.hit(u, P, 3.4, 8 * k, { knock = 3, up = 34, stun = 0.4, fx = item.fx, bag = bag })
				end
				local from = st.o
				S.anim(0.45, function(a)
					st.o = from + UP * 8 * S.ease.out(a)
				end)
			end },
			{ 3.1, function()
				local from = st.o
				S.anim(0.35, function(a)
					st.phi = math.pi * (1 - a)
					st.m = a
					st.o = from - UP * 2 * a
				end)
				S.say(from + UP * 3, "CASO RISOLTO!", cG, 0.8)
				S.show("sparkle", from, { c = cG, n = 12 })
			end },
			{ 3.55, function()
				S.fade(dot, 0.3)
				for i = 1, #balls do
					S.fade(balls[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.misteroT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
