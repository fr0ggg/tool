-- TRUCCO DI SCENA (stella P, buff): uno strato di cerone cosi' spesso che i colpi non lo intaccano, come
-- sempre. In piu' accanto al nemico spunta lo SPECCHIO DEL CAMERINO, quello con le lampadine tutt'attorno:
-- "CINQUE MINUTI ALL'INIZIO!". Le lampadine si accendono una dopo l'altra (il cerchio avvisa) e poi tutte
-- insieme: "FLASH!", lui resta abbagliato. Dall'alto scende un PIUMINO DA CIPRIA gigante, "UN PO' DI
-- CIPRIA...", e gliela stampa in faccia: "PUFF!", nuvola bianca. Lo specchio approva: "PERFETTO, IN SCENA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(245, 240, 230)
	local OFF = Color3.fromRGB(120, 115, 105)
	local BULB = Color3.fromRGB(255, 235, 150)
	local PINK = Color3.fromRGB(255, 190, 205)
	local N = 6

	local function act(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[2] or Color3.fromRGB(220, 40, 50)
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local s = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local M = P + s * 3.4
		local frame = S.part({ size = Vector3.new(4, 5, 0.3), color = item.colors[1] or FRAME, mat = "Wood", life = L })
		local glass = S.part({ size = Vector3.new(3.2, 4.2, 0.1), color = Color3.fromRGB(200, 225, 240), mat = "Glass", transp = 0.2, life = L })
		local bulbs = {}
		local spots = {}
		for i = 1, N do
			bulbs[i] = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = OFF, life = L })
			-- tre per lato
			local col = (i <= 3) and -1.8 or 1.8
			local row = ((i - 1) % 3 - 1) * 1.8
			spots[i] = Vector3.new(col, row, 0.25)
		end
		local puff = S.part({ shape = "Ball", size = Vector3.new(3.4, 1.2, 3.4), color = PINK, mat = "Fabric", transp = 1, life = L })
		local ribbon = S.part({ size = Vector3.new(1.6, 0.6, 0.4), color = cR, mat = "Fabric", transp = 1, life = L })
		local st = { rise = -6, py = 9 }
		S.loop(function()
			if not frame.Parent then
				return false
			end
			-- lo specchio guarda il nemico
			local cf = S.face(M + UP * (3 + st.rise), -s)
			frame.CFrame = cf
			glass.CFrame = cf * CFrame.new(0, 0, -0.15)
			for i = 1, N do
				bulbs[i].CFrame = cf * CFrame.new(spots[i].X, spots[i].Y, -spots[i].Z)
			end
			puff.CFrame = CFrame.new(P + UP * st.py)
			ribbon.CFrame = CFrame.new(P + UP * (st.py + 0.8))
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = -6 * (1 - S.ease.back(a))
		end)
		S.say(frame, "CINQUE MINUTI ALL'INIZIO!", cR, 0.9)
		S.warn(P, 3.6, 0.95, c)
		for i = 1, N do
			G.after(0.1 + i * 0.12, function()
				if bulbs[i].Parent then
					bulbs[i].Color = BULB
					bulbs[i].Material = Enum.Material.Neon
					S.fx("pop", { c = BULB, pos = bulbs[i].Position, r = 0.6 })
				end
			end, "trucco lampadina")
		end
		S.seq({
			{ 0.95, function()
				if not u.alive then
					return
				end
				S.show("flash", M + UP * 3, { c = Color3.fromRGB(255, 250, 220), r = 9 })
				S.show("label", P + UP * 6, { tx = "FLASH!", c = BULB, size = 1.2 })
				S.hit(u, P, 3.6, 3 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				puff.Transparency = 0
				ribbon.Transparency = 0
				S.say(puff, "UN PO' DI CIPRIA...", PINK, 0.7)
				S.warn(P, 3.6, 0.7, c)
				S.anim(0.4, function(a)
					st.py = 9 - 2 * a + math.sin(a * math.pi * 3) * 0.4
				end)
			end },
			{ 1.8, function()
				S.anim(0.15, function(a)
					st.py = 7 - 5 * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6.5, { tx = "PUFF!", c = Color3.fromRGB(255, 255, 255), size = 1.4 })
					S.show("smoke", P + UP * 1.5, { c = Color3.fromRGB(250, 245, 240), n = 7 })
					S.fx("poof", { c = Color3.fromRGB(255, 250, 245), pos = P + UP * 1.5, r = 4 })
					S.hit(u, P, 3.6, 7 * k, { knock = 14, slow = 2, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.2, function()
				S.anim(0.4, function(a)
					st.py = 2 + 8 * a
				end)
				if frame.Parent then
					S.say(frame, "PERFETTO, IN SCENA!", cR, 0.8)
				end
			end },
			{ 2.8, function()
				S.fade(frame, 0.3)
				S.fade(glass, 0.3)
				S.fade(puff, 0.3)
				S.fade(ribbon, 0.3)
				for i = 1, N do
					S.fade(bulbs[i], 0.3)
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
			G.after(0.1, function()
				act(ps, item)
			end, "trucco_di_scena")
		end,
	}
end
