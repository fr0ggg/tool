-- PELUCCHI (stella R, aura): la nuvola di lanugine che rallenta e confonde resta. In piu' i pelucchi si
-- appallottolano in un BRUCO GEOMETRA tutto soffice, grigio con la testolina lilla, che avanza verso il
-- nemico a gobba, misurando: "UNA SPANNA... DUE SPANNE...". Arrivato da lui si allunga e gli fa un ponte
-- sopra, "E TRE: TROPPO ALTO!" (il cerchio avvisa), poi si richiude di colpo addosso a lui: "PLAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local INK = Color3.fromRGB(40, 35, 50)
	local NS = 7

	local function worm(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or Color3.fromRGB(205, 205, 210)
		local cV = item.colors[2] or Color3.fromRGB(200, 170, 230)
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.9
		local segs = {}
		for i = 1, NS do
			local head = (i == NS)
			local s = head and 1.5 or 1.2
			segs[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = head and cV or cL, mat = "Fabric", life = L })
		end
		local eyes = {
			S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = INK, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = INK, life = L }),
		}
		local side = Vector3.new(-d.Z, 0, d.X)
		-- A = coda, B = testa, h = altezza della gobba
		local st = { A = P - d * 9, B = P - d * 6, h = 0.4 }
		S.loop(function(dt, t)
			if not segs[1].Parent then
				return false
			end
			for i = 1, NS do
				local s = (i - 1) / (NS - 1)
				local p = st.A:Lerp(st.B, s) + UP * (0.6 + st.h * math.sin(s * math.pi))
				segs[i].CFrame = CFrame.new(p)
			end
			local hp = segs[NS].Position
			eyes[1].CFrame = CFrame.new(hp + d * 0.65 + side * 0.35 + UP * 0.3)
			eyes[2].CFrame = CFrame.new(hp + d * 0.65 - side * 0.35 + UP * 0.3)
			return t < L
		end, L)
		local function step(n, tx)
			local A0, B0 = st.A, st.B
			-- la coda raggiunge la testa (gobba alta), poi la testa va avanti
			S.anim(0.18, function(a)
				st.A = A0:Lerp(B0 - d * 0.8, a)
				st.h = 0.4 + 2.2 * math.sin(a * math.pi * 0.5)
			end, function()
				S.anim(0.18, function(a)
					st.B = B0 + d * (n * a)
					st.h = 2.6 - 2.2 * a
				end)
			end)
			S.say(st.B + UP * 3, tx, cV, 0.4)
		end
		S.seq({
			{ 0.1, function()
				step(3, "UNA SPANNA...")
			end },
			{ 0.5, function()
				step(3, "DUE SPANNE...")
				local list = S.targets(u.team, P, 6)
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1, 1, u)
				end
			end },
			-- arrivato: ponte sopra il nemico (bersaglio bloccato qui)
			{ 0.95, function()
				if not u.alive then
					return
				end
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.warn(P, 3.6, 0.8, c)
				local A0, B0 = st.A, st.B
				S.anim(0.35, function(a)
					st.A = A0:Lerp(P - d * 3.2, a)
					st.B = B0:Lerp(P + d * 3.2, a)
					st.h = 0.4 + 5.6 * S.ease.out(a)
				end)
				S.say(P + UP * 8, "E TRE: TROPPO ALTO!", cV, 0.6)
			end },
			{ 1.75, function()
				if not u.alive then
					return
				end
				S.anim(0.1, function(a)
					st.h = 6 * (1 - a)
				end)
				S.show("label", P + UP * 5, { tx = "PLAF!", c = cV, size = 1.4 })
				S.show("smoke", P + UP * 1.5, { c = cL, n = 6 })
				local _, list = S.hit(u, P, 3.6, 12 * k, { knock = 16, up = 4, stun = 0.5, slow = 1.5, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2, 1, u)
				end
			end },
			{ 2.4, function()
				S.say(P + UP * 3, "MORBIDO, EH?", cL, 0.5)
				for i = 1, NS do
					S.fade(segs[i], 0.4)
				end
				S.fade(eyes[1], 0.3)
				S.fade(eyes[2], 0.3)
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
				worm(ps, item)
			end, "pelucchi")
		end,
	}
end
