-- AMETISTA (stella T, force): la gemma viola che piega la gravita' resta. Al primo colpo e poi ogni tre, una
-- punta d'ametista con gli occhietti si mette in ORBITA attorno al nemico, con la sua orbita tratteggiata
-- che brilla per terra: "IN ORBITA!". Ma la gravita' la tira giu': l'orbita si stringe giro dopo giro,
-- sempre piu' veloce, "BIP... ORBITA IN CALO", "MI GIRA LA TESTA..." (il cerchio e' l'avviso), finche' la
-- gemma finisce dritta contro di lui: "IMPATTO!". Poi rimbalza via tutta stordita: "SCUSA, GRAVITA'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VIOLET = Color3.fromRGB(150, 80, 210)
	local LILAC = Color3.fromRGB(205, 160, 245)
	local DARK = Color3.fromRGB(35, 20, 50)
	local DOTS = 10

	local function orbit(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		w.orbitaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cV = item.colors[1] or VIOLET
		local cL = item.colors[2] or LILAC
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.9
		local body = S.part({ size = Vector3.new(1.3, 1.8, 1.3), color = cV, mat = "Glass", transp = 0.1, life = L })
		local tip = S.part({ size = Vector3.new(0.95, 0.95, 0.95), color = cL, mat = "Glass", transp = 0.1, life = L })
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.4, 0.3), color = DARK, life = L })
		end
		local dots = {}
		for i = 1, DOTS do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = cL, neon = true, life = L })
		end
		-- r = raggio dell'orbita, ang = posizione sull'orbita, h = altezza, spin = rotazione della gemma
		local st = { r = 7, ang = 0, spd = 2.5, h = 2.5, spin = 0, out = nil }
		S.loop(function(dt)
			if not body.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			st.spin = st.spin + dt * 4
			local o = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
			local Q = st.out or (P + o * st.r + UP * st.h)
			local tg = Vector3.new(-o.Z, 0, o.X)
			local cf0 = CFrame.lookAt(Q, Q + tg)
			local cf = cf0 * CFrame.Angles(0, st.spin, 0.3)
			body.CFrame = cf * CFrame.Angles(0, math.pi / 4, 0)
			tip.CFrame = cf * CFrame.new(0, 1.05, 0) * CFrame.Angles(math.pi / 4, 0, math.pi / 4)
			eyes[1].CFrame = cf0 * CFrame.new(0.3, 0.2, -0.95)
			eyes[2].CFrame = cf0 * CFrame.new(-0.3, 0.2, -0.95)
			for i = 1, DOTS do
				local a = i * 2 * math.pi / DOTS + st.ang * 0.2
				dots[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * math.max(0.5, st.r) + UP * 0.3)
			end
			return u.alive
		end, L)
		S.say(body, "IN ORBITA!", cL, 0.6)
		S.warn(P, 3.5, 1.85, c)
		S.anim(1.85, function(a)
			st.r = 7 * (1 - a) ^ 1.3
			st.spd = 2.5 + 11 * a
			st.h = 2.5 - 0.8 * a
		end)
		S.seq({
			{ 0.55, function()
				S.say(body, "BIP... ORBITA IN CALO", cV, 0.6)
			end },
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.hit(u, P, 3.5, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
				S.fx("vortex", { c = c, pos = P, r = 4, time = 1 })
			end },
			{ 1.2, function()
				S.say(body, "MI GIRA LA TESTA...", cL, 0.5)
				S.show("glyphs", body.Position + UP, { tx = "@", c = cL, mode = "swirl", n = 3, r = 1 })
				S.warn(P, 4, 0.65, c)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "IMPATTO!", c = cV, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "wedge", c = cV, c2 = cL, n = 10, size = 0.5 })
				S.fx("pulse", { c = c, pos = P, r = 4 })
				S.hit(u, P, 4, 9 * k, { knock = 26, up = 10, fx = item.fx, bag = bag })
				local Q0 = body.Position
				st.out = Q0
				S.anim(0.6, function(a)
					st.out = Q0 - d * 6 * a + UP * (7 * math.sin(a * math.pi) + 2 * a)
				end)
				for i = 1, DOTS do
					S.fade(dots[i], 0.3)
				end
			end },
			{ 2.3, function()
				S.say(body, "SCUSA, GRAVITA'!", cL, 0.5)
			end },
			{ 2.5, function()
				S.fade(body, 0.3)
				S.fade(tip, 0.3)
				S.fade(eyes[1], 0.3)
				S.fade(eyes[2], 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.orbitaT or 0) then
				return
			end
			orbit(ps, item, w)
		end,
	}
end
