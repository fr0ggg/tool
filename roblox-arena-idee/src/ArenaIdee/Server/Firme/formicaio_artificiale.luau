-- FORMICAIO ARTIFICIALE (stella S, throw): il formicaio di vetro che si rompe addosso al nemico resta. In piu'
-- davanti a te atterra un formicaio di vetro intero, con le formiche che scavano le gallerie nella sabbia. Le
-- formiche escono dall'alto e si aggrappano una all'altra in un PONTE VIVENTE ad arco che arriva fino ai
-- piedi del nemico. Poi si passano di zampa in zampa una ZOLLETTA DI ZUCCHERO gigante, "PASSA! PASSA!", che
-- scende dall'arco e gli rotola addosso: "ZUCCHERATO!". Alla fine il ponte si scioglie, le formiche gli
-- piovono intorno in cerchio e gli fanno il solletico: "FORMICOLIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 230, 240)
	local SAND = Color3.fromRGB(230, 210, 150)
	local ANT = Color3.fromRGB(35, 25, 20)
	local SUGAR = Color3.fromRGB(255, 255, 255)
	local N = 10

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or GLASS
		local cS = item.colors[2] or SAND
		local c = G.fxColor(item.fx, Color3.fromRGB(170, 120, 230))
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local A = U + d * 4 + side * 2.5
		local L = 3.8
		local frame = S.part({ size = Vector3.new(5, 4.6, 0.9), color = cG, mat = "Glass", transp = 0.55, life = L })
		local sand = S.part({ size = Vector3.new(4.6, 3, 0.6), color = cS, mat = "Sand", life = L })
		local inner = {}
		for i = 1, 3 do
			inner[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = ANT, life = L })
		end
		local dots = {}
		for i = 1, N do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = ANT, transp = 1, life = L })
		end
		local cube = S.part({ size = Vector3.new(1.7, 1.7, 1.7), color = SUGAR, mat = "Sand", transp = 1, life = L })
		local top = A + UP * 4.6
		local E = P - d * 1.6 + UP * 0.5
		local function arch(t)
			return top:Lerp(E, t) + UP * (7 * 4 * t * (1 - t))
		end
		-- y = caduta del formicaio, shown = formiche nel ponte, cube = posizione della zolletta (0..1)
		-- fall = 0 ponte, 1 formiche in cerchio attorno al nemico
		local st = { y = 9, shown = 0, cube = -1, fall = 0, home = 0, roll = 0 }
		local face = CFrame.lookAt(A, A + side)
		S.loop(function(dt, t)
			if not frame.Parent then
				return false
			end
			local cf = face + UP * (2.3 + st.y)
			frame.CFrame = cf
			sand.CFrame = cf * CFrame.new(0, -0.6, 0)
			for i = 1, 3 do
				local x = math.sin(t * (1.3 + i * 0.4) + i * 2) * 1.9
				local y = -1.4 + i * 0.6 + math.sin(t * 2.1 + i) * 0.25
				inner[i].CFrame = cf * CFrame.new(x, y, -0.35)
			end
			for i = 1, N do
				local a = (i - 0.5) / N
				local p = arch(a)
				if st.cube >= 0 and math.abs(st.cube - a) < 0.12 then
					p = p + UP * 0.45
				end
				local an = i * math.pi * 2 / N + t * 0.8
				local ring = P + Vector3.new(math.cos(an), 0, math.sin(an)) * 3.4 + UP * 0.35
				p = p:Lerp(ring, st.fall)
				p = p:Lerp(top, st.home) + UP * math.abs(math.sin(t * 14 + i)) * 0.15
				dots[i].CFrame = CFrame.new(p)
				dots[i].Transparency = (i <= st.shown) and 0 or 1
			end
			if st.cube >= 0 then
				cube.Transparency = 0
				cube.CFrame = CFrame.new(arch(math.min(st.cube, 1)) + UP * 1.2) * CFrame.Angles(st.roll, 0, st.roll * 0.5)
			end
			return S.alive(rec)
		end, L)
		S.anim(0.3, function(a)
			st.y = 9 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = A, r = 2 })
			S.say(frame, "SCAVA, SCAVA...", cS, 0.6)
		end)
		S.seq({
			{ 0.35, function()
				S.show("label", top + UP * 2, { tx = "PONTE VIVENTE!", c = cS, size = 0.9 })
				S.anim(0.4, function(a)
					st.shown = math.floor(a * N + 0.5)
				end)
			end },
			{ 0.8, function()
				st.cube = 0
				S.say(cube, "PASSA! PASSA!", c, 0.9)
				S.warn(P, 3.5, 1.2, c)
				S.anim(1.2, function(a)
					st.cube = S.ease.inOut(a)
					st.roll = a * 9
				end)
			end },
			{ 1.4, function()
				S.show("label", arch(0.6) + UP * 3, { tx = "PASSA!", c = SUGAR, size = 0.7 })
			end },
			{ 2.0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "ZUCCHERATO!", c = SUGAR, size = 1.2 })
				S.fx("poof", { c = SUGAR, pos = P + UP, r = 3 })
				S.hit(u, P - d * 2, 4.5, 7 * k, { knock = 14, up = 8, fx = item.fx, bag = rec })
				S.fade(cube, 0.3)
			end },
			{ 2.25, function()
				S.anim(0.35, function(a)
					st.fall = S.ease.out(a)
				end)
				S.warn(P, 4, 0.65, c)
			end },
			{ 2.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "FORMICOLIO!", c = c, size = 1.1 })
				S.show("glyphs", P + UP * 2, { tx = "hi hi", c = c, n = 4 })
				S.hit(u, P, 4, 4 * k, { knock = 4, slow = 1.5, fx = item.fx, bag = rec })
			end },
			{ 3.1, function()
				S.anim(0.45, function(a)
					st.home = a
				end)
			end },
			{ 3.4, function()
				S.fade(frame, 0.3)
				S.fade(sand, 0.3)
				for i = 1, 3 do
					S.fade(inner[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "formicaio artificiale")
		end,
	}
end
