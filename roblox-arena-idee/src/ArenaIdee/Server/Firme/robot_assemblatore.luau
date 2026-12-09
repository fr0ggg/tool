-- ROBOT ASSEMBLATORE (stella T, build): il muro d'acciaio avvitato al volo resta. In piu' accanto a te
-- l'assemblatore apre il foglio delle ISTRUZIONI (un ologramma) e con i pezzi avanzati monta un robottino
-- aiutante: "PASSO 1! PASSO 2! PASSO 3!", "CLAC! CLAC! CLAC!". Peccato che tenesse il foglio al contrario: il
-- robottino viene su A TESTA IN GIU', con le gambe per aria. "...VA BENE LO STESSO!": parte facendo la RUOTA,
-- mani e piedi come i raggi di una girandola, lungo la corsia (l'avviso) fino al nemico, e li' si smonta in
-- un'esplosione di bulloni e molle: "SPROING!". L'assemblatore si gratta la testa: "RILEGGERE LE ISTRUZIONI.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local ORANGE = Color3.fromRGB(245, 140, 40)
	local BLUE = Color3.fromRGB(90, 170, 255)
	local DARK = Color3.fromRGB(60, 60, 70)

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cS = item.colors[1] or STEEL
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, BLUE)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local M = S.ground(P - d * 9)
		local ST = S.ground(M - d * 2 + side * 3.5)
		local L = 3.8
		local station = S.part({ size = Vector3.new(2, 2.4, 2), color = cO, mat = "Metal", life = L, cf = S.face(ST + UP * 1.2, -side) })
		local sArms = {}
		for i = 1, 2 do
			sArms[i] = S.part({ size = Vector3.new(0.3, 0.3, 2), color = cS, mat = "Metal", life = L })
		end
		-- pezzi del robottino: { parte, x, y, inclinazione } nel suo piano della ruota (x lungo la corsia)
		local spec = {
			{ size = Vector3.new(1.4, 1.6, 1), color = cO, x = 0, y = 0, r = 0 },
			{ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cS, x = 0, y = -1.3, r = 0 },
			{ size = Vector3.new(0.4, 1.4, 0.4), color = cS, x = -1.05, y = -0.7, r = -1.1 },
			{ size = Vector3.new(0.4, 1.4, 0.4), color = cS, x = 1.05, y = -0.7, r = 1.1 },
			{ size = Vector3.new(0.45, 1.5, 0.45), color = DARK, x = -0.5, y = 1.45, r = 0.35 },
			{ size = Vector3.new(0.45, 1.5, 0.45), color = DARK, x = 0.5, y = 1.45, r = -0.35 },
		}
		local parts = {}
		for i = 1, #spec do
			local sp = spec[i]
			parts[i] = S.part({ shape = sp.shape, size = sp.size, color = sp.color, mat = "Metal", transp = 1, life = L })
		end
		-- built[i] = pezzo montato, pos = centro della ruota, ang = giro, wob = traballare, gone = smontato
		local st = { built = {}, pos = M, ang = 0, wob = 0, arm = 0, gone = false }
		S.loop(function(dt, t)
			if not station.Parent then
				return false
			end
			local sc = S.face(ST + UP * 1.2, -side)
			for i = 1, 2 do
				local sx = (i == 1) and -1.1 or 1.1
				local sw = math.sin(t * 9 + i * 1.7) * 0.6 * st.arm
				sArms[i].CFrame = sc * CFrame.new(sx, 0.6, 0) * CFrame.Angles(sw, 0, 0) * CFrame.new(0, 0, -1)
			end
			if not st.gone then
				local W = CFrame.fromMatrix(st.pos + UP * 1.9, d, UP) * CFrame.Angles(0, 0, -st.ang + math.sin(t * 7) * 0.12 * st.wob)
				for i = 1, #spec do
					if st.built[i] then
						local sp = spec[i]
						parts[i].Transparency = 0
						parts[i].CFrame = W * CFrame.new(sp.x, sp.y, 0) * CFrame.Angles(0, 0, sp.r)
					end
				end
			end
			return S.alive(rec)
		end, L)
		S.show("holo", ST + UP * 4.5, { tx = "ISTRUZIONI", c = c, dur = 1 })
		local steps = { { 1, 2 }, { 3, 4 }, { 5, 6 } }
		for s = 1, 3 do
			G.after(0.15 + s * 0.25, function()
				if not S.alive(rec) then
					return
				end
				st.arm = 1
				S.say(station, "PASSO " .. s .. "!", c, 0.3)
				S.show("label", M + UP * 4.5, { tx = "CLAC!", c = cO, size = 0.7 })
				for j = 1, 2 do
					local i = steps[s][j]
					local p = parts[i]
					p.Transparency = 0
					local sp = spec[i]
					local to = (CFrame.fromMatrix(M + UP * 1.9, d, UP) * CFrame.new(sp.x, sp.y, 0)).Position
					S.fly(p, ST + UP * 2.5, to, 0.2, 2, function()
						st.built[i] = true
					end)
				end
			end, "robot_assemblatore passo")
		end
		S.seq({
			{ 1.05, function()
				st.arm = 0
				st.wob = 1
				S.say(M + UP * 4, "...VA BENE LO STESSO!", cO, 0.7)
				local mid = (M + P) / 2
				S.part({ size = Vector3.new(3, 0.12, (P - M).Magnitude + 2), cf = S.face(mid + UP * 0.08, d), color = c, neon = true, transp = 0.55, life = 0.75 })
				S.warn(P, 3.5, 1.45, c)
			end },
			{ 1.8, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.wob = 0
				local seen = {}
				local A0, Z = M, P + d * 1
				local dist = (Z - A0).Magnitude
				S.say(M + UP * 4, "RUOTA!", c, 0.5)
				S.anim(0.6, function(a)
					local prev = st.pos
					st.pos = A0:Lerp(Z, a)
					st.ang = (dist * a) / 1.9
					S.sweep(u, prev + UP * 1.5, st.pos + UP * 1.5, 2, 8 * k, { knock = 20, up = 6, fx = item.fx, bag = rec }, seen)
				end)
			end },
			{ 2.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.gone = true
				local C = st.pos + UP * 1.9
				for i = 1, #parts do
					local p = parts[i]
					local out = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5).Unit * (3 + math.random() * 3)
					S.fly(p, p.Position, S.ground(C + out) + UP * 0.4, 0.5, 4)
				end
				S.show("label", C + UP * 4, { tx = "SPROING!", c = cO, size = 1.3 })
				S.show("props", C, { c = cS, c2 = cO, mode = "cyl", n = 10, r = 4 })
				S.hit(u, P, 3.5, 5 * k, { knock = 14, up = 22, fx = item.fx, bag = rec })
			end },
			{ 2.95, function()
				st.arm = 0.4
				S.say(station, "RILEGGERE LE ISTRUZIONI.", cS, 0.8)
			end },
			{ 3.45, function()
				S.fade(station, 0.25)
				for i = 1, 2 do
					S.fade(sArms[i], 0.25)
				end
				for i = 1, #parts do
					S.fade(parts[i], 0.25)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.1
			rec.expires = G.now() + 4.1
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "robot_assemblatore")
		end,
	}
end
