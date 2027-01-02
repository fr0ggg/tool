-- BASTONE PER SELFIE (stella S, melee): il flash del selfie in faccia resta. Al primo colpo e poi ogni
-- quattro il bastone si ALLUNGA a scatti, "CLIC! CLIC! CLIC!", lunghissimo, col telefono in punta, e parte la
-- FOTO PANORAMICA: "FERMI TUTTI... PANORAMICA!". Il bastone gira piano di lato a filo del terreno e spazza
-- via il nemico (il cerchio e la barra sono l'avviso). Sopra di te compare la foto venuta lunga lunga e
-- stiracchiata: "E' VENUTA LUNGHISSIMA!", e il bastone rientra tutto d'un colpo: "ZIIIP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local SCREEN = Color3.fromRGB(120, 200, 255)
	local N = 6

	local function pano(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local cA = item.colors[1] or BLACK
		local cB = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, SCREEN)
		local L = 2.6
		local P = S.ground(G.pos(e))
		local d0 = G.flatDir(G.pos(u), P)
		if d0.Magnitude < 0.1 then
			d0 = Vector3.new(0, 0, -1)
		end
		local R = math.clamp((P - G.pos(u)).Magnitude + 3, 10, 22)
		local segLen = R / N
		local mid = math.atan2(d0.Z, d0.X)
		local SW = math.rad(65)
		local segs = {}
		for i = 1, N do
			local r = 0.75 - i * 0.08
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(segLen, r, r), color = (i % 2 == 1) and cA or cB, mat = "Metal", life = L })
		end
		local phone = S.part({ size = Vector3.new(1.4, 2.4, 0.3), color = cA, life = L })
		local scr = S.part({ size = Vector3.new(1.1, 2, 0.05), color = c, neon = true, life = L })
		-- ext = quanti pezzi sono usciti (0..N-1), ang = verso dove punta
		local st = { ext = 0, ang = mid - SW }
		local function origin()
			return G.pos(u) + UP * 0.2
		end
		S.loop(function()
			if not (segs[1].Parent and u.alive) then
				return false
			end
			local O = origin()
			local dv = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
			for i = 1, N do
				local a = O + dv * segLen * math.clamp(st.ext, 0, i - 1)
				local b = a + dv * segLen
				segs[i].CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
			end
			local tip = O + dv * segLen * (math.clamp(st.ext, 0, N - 1) + 1)
			phone.CFrame = CFrame.lookAt(tip + UP * 1.2, tip + UP * 1.2 - dv)
			scr.CFrame = phone.CFrame * CFrame.new(0, 0, -0.18)
			return true
		end, L)
		-- si allunga a scatti
		for i = 1, N - 1 do
			G.after(0.08 * i, function()
				local e0 = st.ext
				S.anim(0.07, function(a)
					st.ext = e0 + a
				end)
				if i % 2 == 1 then
					S.show("label", origin() + UP * 3, { tx = "CLIC!", c = cB, size = 0.6 })
				end
			end, "selfie clic")
		end
		S.say(phone, "FERMI TUTTI...", c, 0.6)
		S.warn(P, 3.5, 0.95, c)
		S.show("meter", u, { tx = "PANORAMICA", c = c, dur = 1.2 })
		G.after(0.7, function()
			if not u.alive then
				return
			end
			S.say(phone, "PANORAMICA!", c, 0.6)
			local seen = {}
			local a0 = st.ang
			S.anim(0.55, function(a)
				st.ang = a0 + SW * 2 * S.ease.inOut(a)
				if not u.alive then
					return
				end
				local O = origin()
				local dv = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
				local hit = S.sweep(u, O, O + dv * R, 1.6, 7 * k, { knock = 22, stun = 0.3, fx = item.fx, bag = w }, seen)
				if #hit > 0 then
					S.show("label", G.pos(hit[1]) + UP * 4, { tx = "SWOOSH!", c = c, size = 1.1 })
				end
			end)
		end, "selfie panoramica")
		G.after(1.35, function()
			if not u.alive then
				return
			end
			local top = G.pos(u) + UP * 9
			local cf = CFrame.lookAt(top, top - d0)
			local photo = S.part({ size = Vector3.new(12, 3, 0.2), color = Color3.new(1, 1, 1), life = 1.1, cf = cf })
			S.part({ size = Vector3.new(11.4, 1.2, 0.1), color = c, neon = true, life = 1.1, cf = cf * CFrame.new(0, 0.6, -0.12) })
			S.part({ size = Vector3.new(11.4, 0.4, 0.1), color = cA, life = 1.1, cf = cf * CFrame.new(0, -0.6, -0.12) * CFrame.Angles(0, 0, 0.03) })
			S.say(photo, "E' VENUTA LUNGHISSIMA!", c, 0.8)
		end, "selfie foto")
		G.after(1.55, function()
			local e0 = st.ext
			S.anim(0.2, function(a)
				st.ext = e0 * (1 - a)
			end)
			S.show("label", origin() + UP * 3, { tx = "ZIIIP!", c = cB, size = 0.9 })
		end, "selfie zip")
		G.after(2.1, function()
			for i = 1, N do
				S.fade(segs[i], 0.25)
			end
			S.fade(phone, 0.25)
			S.fade(scr, 0.25)
		end, "selfie fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.panoT or -10) < 3 then
				return
			end
			w.panoT = G.now()
			pano(ps, item, w)
		end,
	}
end
