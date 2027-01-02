-- CORREZIONE BUG (stella O, buff): ti pulisci da veleno, fuoco e confusione come sempre. In piu' accanto al
-- nemico si accende un PANNELLO DI CODICE gigante con le righe colorate, e sopra ci passeggia un buffo
-- insetto con gli occhioni che le fa diventare rosse: "BZZ! IO SONO IL BUG!". Dall'alto arriva una TOPPA
-- gigante a forma di cerotto per sistemarlo, ma il bug scappa e si nasconde sulla testa del nemico: "QUI NON
-- MI TROVATE!". La toppa lo segue (il cerchio e' l'avviso) e si appiccica sul nemico, "TOPPA APPLICATA!":
-- lui resta incollato, e il bug fa ciao con la zampetta e vola via fuori dal codice: "ALLA PROSSIMA VERSIONE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NAVY = Color3.fromRGB(25, 35, 60)
	local SKY = Color3.fromRGB(110, 200, 255)
	local BUGC = Color3.fromRGB(120, 210, 90)
	local BEIGE = Color3.fromRGB(240, 205, 160)
	local CODE = { Color3.fromRGB(120, 200, 255), Color3.fromRGB(255, 210, 90), Color3.fromRGB(200, 140, 255), Color3.fromRGB(150, 230, 140), Color3.fromRGB(255, 150, 120) }

	local function fix(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or SKY
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(e and G.pos(e) or S.front(u, 16, ps.aim))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local Q = P + side * 6 + UP * 4.5
		local face = CFrame.lookAt(Q, Q - d)
		local all = {}
		all[#all + 1] = S.part({ size = Vector3.new(6.5, 7, 0.4), cf = face, color = NAVY, life = L })
		local lines = {}
		for i = 1, 5 do
			local w = 2 + ((i * 7) % 4)
			lines[i] = S.part({ size = Vector3.new(w, 0.45, 0.1), cf = face * CFrame.new(-2.6 + w / 2, 2.6 - (i - 1) * 1.3, -0.25), color = CODE[i], neon = true, life = L })
			all[#all + 1] = lines[i]
		end
		-- il bug: corpo, testa, occhioni, antenne, alette
		local body = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.2, 1.8), color = item.colors[2] or BUGC, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = Color3.fromRGB(60, 110, 50), life = L })
		local eyes, ants, wings = {}, {}, {}
		for s = 1, 2 do
			eyes[s] = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = Color3.new(1, 1, 1), life = L })
			ants[s] = S.part({ size = Vector3.new(0.12, 0.9, 0.12), color = Color3.fromRGB(40, 40, 40), life = L })
			wings[s] = S.part({ size = Vector3.new(1.3, 0.08, 0.8), color = Color3.new(1, 1, 1), transp = 0.5, life = L })
		end
		local patch = S.part({ size = Vector3.new(5, 0.35, 2.6), color = BEIGE, life = L })
		local pad = S.part({ size = Vector3.new(2, 0.4, 2.3), color = Color3.fromRGB(255, 235, 215), life = L })
		local bug = { body, head, eyes[1], eyes[2], ants[1], ants[2], wings[1], wings[2], patch, pad }
		for i = 1, #bug do
			all[#all + 1] = bug[i]
		end
		-- bp = dove sta il bug, look = dove guarda, flap = ali, pp = dove sta la toppa, pr = toppa inclinata
		local st = { bp = (face * CFrame.new(-2.8, 2.6, -0.9)).Position, look = side, flap = 0, pp = Q + UP * 16, pr = 1 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.bp, st.bp + st.look)
			body.CFrame = cf
			head.CFrame = cf * CFrame.new(0, 0.2, -1.1)
			for s = 1, 2 do
				local sx = (s == 1) and -1 or 1
				eyes[s].CFrame = cf * CFrame.new(sx * 0.3, 0.45, -1.5)
				ants[s].CFrame = cf * CFrame.new(sx * 0.3, 0.95, -1.2) * CFrame.Angles(0, 0, sx * (0.4 + math.sin(t * 9) * 0.2))
				wings[s].CFrame = cf * CFrame.new(sx * 0.8, 0.55, 0.2) * CFrame.Angles(0, 0, sx * st.flap * math.sin(t * 40))
			end
			local pcf = CFrame.lookAt(st.pp, st.pp + d) * CFrame.Angles(0, st.pr * 0.6, 0)
			patch.CFrame = pcf
			pad.CFrame = pcf * CFrame.new(0, -0.05, 0)
			return u.alive
		end, L)
		S.say(Q + UP * 5, "BZZ! IO SONO IL BUG!", BUGC, 0.9)
		-- passeggia sulle righe e le fa diventare rosse
		local path = {}
		for i = 0, 10 do
			local row = math.floor(i / 2)
			local x = (i % 2 == 0) and -2.6 or 2.6
			if row % 2 == 1 then
				x = -x
			end
			path[#path + 1] = (face * CFrame.new(x, 2.6 - math.min(row, 4) * 1.3, -0.9)).Position
		end
		S.anim(1.1, function(a)
			local f = a * (#path - 1)
			local i = math.min(#path - 1, math.floor(f) + 1)
			local p = path[i]:Lerp(path[i + 1], f - (i - 1))
			local v = path[i + 1] - path[i]
			if v.Magnitude > 0.1 then
				st.look = v.Unit
			end
			st.bp = p
			local row = math.min(5, math.floor((i - 1) / 2) + 1)
			lines[row].Color = Color3.fromRGB(255, 50, 50)
		end)
		S.anim(0.6, function(a)
			st.pp = (Q + UP * 16):Lerp(Q + UP * 5, S.ease.out(a))
		end)
		S.seq({
			{ 1.1, function()
				S.show("label", Q + UP * 7, { tx = "TOPPA IN ARRIVO!", c = BEIGE, size = 0.8 })
				local from = st.bp
				local to = P + UP * 6
				st.flap = 0.6
				S.anim(0.4, function(a)
					st.bp = from:Lerp(to, a) + UP * 4 * a * (1 - a)
					st.look = -d
				end)
				S.warn(P, 3.6, 0.95, c)
			end },
			{ 1.5, function()
				st.flap = 0
				S.say(P + UP * 9, "QUI NON MI TROVATE!", BUGC, 0.8)
				local from = st.pp
				S.anim(0.4, function(a)
					st.pp = from:Lerp(P + UP * 9, S.ease.inOut(a))
					st.pr = 1 - a
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				st.flap = 0.8
				local from = st.bp
				S.anim(0.7, function(a)
					st.bp = from + UP * 12 * a + side * 6 * a
					st.look = side
				end)
				S.say(P + UP * 11, "ALLA PROSSIMA VERSIONE!", BUGC, 0.8)
				S.anim(0.15, function(a)
					st.pp = (P + UP * 9):Lerp(P + UP * 0.4, a)
				end)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TOPPA APPLICATA!", c = c, size = 1.2 })
				S.show("ring", P + UP * 0.5, { c = cA, r = 4, n = 1, dur = 0.4 })
				local _, list = S.hit(u, P, 3.6, 9 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.5, 1, u)
				end
				for i = 1, 5 do
					lines[i].Color = CODE[i]
				end
			end },
			{ 2.8, function()
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.3)
					end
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
				fix(ps, item)
			end, "correzione_bug")
		end,
	}
end
