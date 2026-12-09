-- ORTO RIALZATO (stella T, build): il fortino di cassoni pieni di verdura resta. In piu' accanto al nemico
-- spunta un CASSONE dell'orto che si alza su quattro gambe telescopiche, sempre piu' su: "PIU' IN ALTO...
-- COSI' NON MI PIEGO!". Da lassu' rotolano giu' tre pomodori maturi, ognuno col suo cerchio: "PLOF!".
-- Poi una gamba cede, "CRIC...", il cassone si inclina verso di lui e scarica una FRANA DI TERRICCIO
-- morbido lungo la striscia accesa, che lo travolge: "TROPPO RIALZATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(165, 115, 70)
	local SOIL = Color3.fromRGB(95, 62, 40)
	local LEAF = Color3.fromRGB(90, 175, 60)
	local TOMATO = Color3.fromRGB(230, 50, 40)

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WOOD
		local cL = item.colors[2] or LEAF
		local c = G.fxColor(item.fx, TOMATO)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = d:Cross(UP).Unit
		local B = P - side * 6.5
		local L = 4.4
		local box = S.part({ size = Vector3.new(4, 2.2, 6), color = cW, mat = "WoodPlanks", life = L })
		local soil = S.part({ size = Vector3.new(3.6, 0.3, 5.6), color = SOIL, mat = "Ground", life = L })
		local greens = {}
		for i = 1, 3 do
			greens[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cL, mat = "Grass", life = L })
		end
		local legs = {}
		for i = 1, 4 do
			legs[i] = S.part({ size = Vector3.new(0.45, 1, 0.45), color = cW:Lerp(Color3.new(0, 0, 0), 0.3), mat = "Wood", life = L })
		end
		local CORNER = { Vector3.new(1.7, -1.1, 2.6), Vector3.new(-1.7, -1.1, 2.6), Vector3.new(1.7, -1.1, -2.6), Vector3.new(-1.7, -1.1, -2.6) }
		-- h = altezza del cassone, tilt = quanto si inclina verso il nemico
		local st = { h = 0, tilt = 0, wob = 0 }
		local function crateCF(t)
			local o = B + UP * (st.h + 1.1)
			return CFrame.lookAt(o, o + d) * CFrame.Angles(0, 0, -st.tilt + math.sin((t or 0) * 40) * st.wob)
		end
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local cf = crateCF(t)
			box.CFrame = cf
			soil.CFrame = cf * CFrame.new(0, 1.15, 0)
			for i = 1, 3 do
				greens[i].CFrame = cf * CFrame.new(0, 1.5, (i - 2) * 1.8)
			end
			for i = 1, 4 do
				local q = cf * CORNER[i]
				local len = math.max(0.1, q.Y - B.Y)
				legs[i].Size = Vector3.new(0.45, len, 0.45)
				legs[i].CFrame = CFrame.new(Vector3.new(q.X, B.Y + len / 2, q.Z))
			end
			return true
		end, L)
		S.anim(0.9, function(a)
			st.h = 7 * S.ease.out(a)
		end)
		S.say(box, "PIU' IN ALTO...", cL, 0.6)
		local function tomato(t0, n)
			G.after(t0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local T = S.ground((e and e.alive) and G.pos(e) or P)
				S.warn(T, 2.8, 0.6, c)
				local tm = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = TOMATO, life = 1.4 })
				S.fly(tm, box.Position + UP * 1.6, T + UP * 0.8, 0.6, 3, function()
					S.show("label", T + UP * (4 + n), { tx = "PLOF!", c = TOMATO, size = 0.8 })
					S.show("props", T + UP, { c = TOMATO, c2 = cL, n = 6, mode = "ball" })
					S.hit(u, T, 2.8, 4 * k, { knock = 8, fx = item.fx, bag = rec })
					S.fade(tm, 0.2)
				end)
			end, "orto pomodoro")
		end
		S.seq({
			{ 0.5, function()
				S.say(box, "COSI' NON MI PIEGO!", cW, 0.8)
			end },
		})
		tomato(0.9, 1)
		tomato(1.35, 2)
		tomato(1.8, 3)
		S.seq({
			{ 2.4, function()
				st.wob = 0.03
				S.say(legs[1], "CRIC...", cW, 0.6)
				for i = 1, 3 do
					S.warn(S.ground(B + side * (2 + i * 3.3)), 3.2, 0.75, c)
				end
				S.anim(0.6, function(a)
					st.tilt = 0.55 * S.ease.inOut(a)
				end)
			end },
			{ 3.15, function()
				st.wob = 0
				if not (S.alive(rec) and u.alive) then
					return
				end
				local A = S.ground(B + side * 2.5)
				local Z = S.ground(B + side * 13)
				S.show("label", P + UP * 6, { tx = "FRANA DI TERRICCIO!", c = cL, size = 1.1 })
				S.show("props", A:Lerp(Z, 0.5) + UP, { c = SOIL, c2 = cL, n = 14, mode = "cube" })
				S.show("smoke", A:Lerp(Z, 0.5) + UP, { c = SOIL, n = 6 })
				S.line(u, A + UP, Z + UP, 3.2, 9 * k, { knock = 26, up = 8, fx = item.fx, bag = rec })
			end },
			{ 3.5, function()
				S.say(box, "TROPPO RIALZATO!", cW, 0.8)
				S.anim(0.4, function(a)
					st.h = 7 * (1 - a)
					st.tilt = 0.55 * (1 - a)
				end)
			end },
			{ 3.95, function()
				for _, p in ipairs({ box, soil, greens[1], greens[2], greens[3], legs[1], legs[2], legs[3], legs[4] }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "orto_rialzato")
		end,
	}
end
