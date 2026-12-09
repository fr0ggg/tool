-- PETTINE (stella T, throw): il pettine lanciato di taglio che si pianta coi suoi dentini resta. In piu'
-- accanto al nemico si pianta per terra un PETTINE GIGANTE coi denti all'insu' e arriva un ditone col guanto
-- bianco che ci scorre sopra come su un'arpa, "TRRRRR": ogni dente scatta e tre note volano a pizzicare il
-- nemico, "PLIN! PLIN! PLIN!" (il cerchio e' l'avviso). Poi il ditone tira indietro l'ultimo dente, il piu'
-- grosso, che trema tutto... e lo lascia andare: "PLOOONG!", la nota bassa scoppia in un'onda che lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local GLOVE = Color3.fromRGB(250, 250, 250)
	local NOTE = Color3.fromRGB(255, 200, 60)
	local N = 7

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cK = item.colors[1] or BLACK
		local c = G.fxColor(item.fx, NOTE)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = d:Cross(UP).Unit
		local K = P - side * 4.5
		local L = 3.8
		local spine = S.part({ size = Vector3.new(0.6, 0.9, 11), color = cK, life = L })
		local teeth = {}
		for i = 1, N do
			local big = (i == N)
			teeth[i] = { p = S.part({ size = big and Vector3.new(0.6, 4.4, 0.6) or Vector3.new(0.35, 3, 0.35), color = cK, life = L }), a = 0, h = big and 4.4 or 3 }
		end
		local glove = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = GLOVE, life = L })
		local cuff = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.5, 1.5), color = GLOVE:Lerp(NOTE, 0.2), life = L })
		-- rise = pettine che esce da terra, g = posizione del ditone lungo il pettine (-1..1)
		local st = { rise = 0, g = -1.25, gh = 3.4 }
		local function toothBase(i)
			return K + d * (-4.5 + (i - 1) * 1.5) + UP * (0.9 * st.rise - 0.9)
		end
		S.loop(function(dt, t)
			if st.done or not spine.Parent then
				return false
			end
			spine.CFrame = S.face(K + UP * (0.9 * st.rise - 0.45), d)
			for i = 1, N do
				local th = teeth[i]
				th.p.CFrame = S.face(toothBase(i) + UP * 0.45, d) * CFrame.Angles(th.a, 0, 0) * CFrame.new(0, th.h / 2 * st.rise, 0)
			end
			local gp = K + d * (st.g * 5) + UP * st.gh
			glove.CFrame = CFrame.new(gp)
			cuff.CFrame = CFrame.new(gp - side * 1) * CFrame.lookAt(Vector3.new(), side).Rotation
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(spine, "UN PO' DI MUSICA?", NOTE, 0.6)
		S.warn(P, 3.2, 1.65, c)
		local function twang(i)
			local th = teeth[i]
			S.anim(0.35, function(a)
				th.a = 0.5 * math.sin(a * math.pi * 4) * (1 - a)
			end)
		end
		S.anim(1.3, function(a)
			st.g = -1.25 + 2.05 * a
			local idx = math.floor((st.g + 1) / 2 * (N - 1) + 1.5)
			if idx >= 1 and idx < N and not teeth[idx].done then
				teeth[idx].done = true
				twang(idx)
			end
		end)
		for j = 1, 3 do
			G.after(0.35 + j * 0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local th = teeth[j * 2]
				local nt = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = NOTE, neon = true, life = 1 })
				S.fly(nt, th.p.Position + UP * 1.5, P + UP * 2, 0.35, 2, function()
					S.fade(nt, 0.1)
					S.show("label", P + UP * (4 + j * 0.6), { tx = "PLIN!", c = NOTE, size = 0.7 })
					S.hit(u, P, 3.2, 2 * k, { knock = 4, fx = item.fx, bag = rec })
				end)
			end, "pettine nota")
		end
		local T
		S.seq({
			{ 1.65, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				T = S.ground((e and e.alive) and G.pos(e) or P)
				S.warn(T, 4.6, 0.75, c)
				S.say(glove, "TRRRRR...", GLOVE, 0.6)
				local th = teeth[N]
				S.anim(0.7, function(a)
					th.a = -0.45 * a + math.sin(a * 60) * 0.04
					st.g = 0.8 + 0.25 * a
				end)
			end },
			{ 2.4, function()
				if not (S.alive(rec) and u.alive and T) then
					return
				end
				local th = teeth[N]
				S.anim(0.5, function(a)
					th.a = 0.45 * math.cos(a * math.pi * 5) * (1 - a)
				end)
				S.show("label", T + UP * 6, { tx = "PLOOONG!", c = NOTE, size = 1.3 })
				S.show("ring", T + UP * 2, { c = NOTE, r = 6 })
				S.show("glyphs", T + UP * 2, { tx = "♪♫", c = NOTE, n = 10, mode = "burst" })
				S.hit(u, T - side * 2, 4.6, 9 * k, { knock = 30, up = 10, fx = item.fx, bag = rec })
			end },
			{ 2.9, function()
				S.say(glove, "CHE NOTA BASSA!", GLOVE, 0.6)
				S.anim(0.3, function(a)
					st.gh = 3.4 + 6 * a
				end)
			end },
			{ 3.35, function()
				st.done = true
				S.fade(spine, 0.3)
				S.fade(glove, 0.3)
				S.fade(cuff, 0.3)
				for i = 1, N do
					S.fade(teeth[i].p, 0.3)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "pettine")
		end,
	}
end
