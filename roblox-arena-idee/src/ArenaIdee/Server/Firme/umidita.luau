-- UMIDITA' (stella P, aura): l'aria cosi' pesante e appiccicosa che nessuno riesce piu' a saltare resta. In
-- piu' sopra il nemico arriva una SALIERA gigante a testa in giu': "UN PIZZICO DI SALE?". La scuote, "TOC!
-- TOC!"... niente: con quest'umidita' il sale si e' tutto impaccato, "SI E' INTASATA!", e sul vetro colano
-- le gocce di condensa. Due scossoni piu' forti (il cerchio si accende)... e "PLOF!": viene giu' tutto il
-- blocco di sale umido in un colpo e lascia il nemico appiccicato per terra. "ECCO, ORA SI'."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(220, 235, 245)
	local SALT = Color3.fromRGB(250, 250, 250)
	local CAP = Color3.fromRGB(190, 195, 205)
	local DROP = Color3.fromRGB(120, 180, 230)

	local function shaker(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[2] or GLASS
		local cD = item.colors[1] or DROP
		local c = G.fxColor(item.fx, cD)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local body = S.part({ shape = "Cylinder", size = Vector3.new(4.4, 3, 3), color = cG, mat = "Glass", transp = 0.45, life = L })
		local salt = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 2.6, 2.6), color = SALT, mat = "Sand", life = L })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 3.1, 3.1), color = CAP, mat = "Metal", life = L })
		local holes = {}
		for i = 1, 3 do
			holes[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = Color3.fromRGB(40, 40, 45), life = L })
		end
		local drops = {}
		for i = 1, 3 do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.55, 0.4), color = cD, transp = 0.2, life = L })
		end
		-- y = altezza, jig = scossone (spostamento in su/giu'), tilt = inclinazione, drip = gocce che colano
		local st = { y = 18, jig = 0, tilt = 0, drip = 0, full = true }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local base = CFrame.new(P + UP * (7.5 + st.y + st.jig)) * CFrame.Angles(st.tilt, 0, 0) * CFrame.Angles(0, t * 0.6, math.pi / 2)
			body.CFrame = base
			if st.full then
				salt.CFrame = base * CFrame.new(-0.7, 0, 0)
			end
			cap.CFrame = base * CFrame.new(-2.6, 0, 0)
			for i = 1, 3 do
				local a = i * 2.1
				holes[i].CFrame = base * CFrame.new(-3.15, math.cos(a) * 0.8, math.sin(a) * 0.8)
				local a2 = i * 2.1 + 0.5
				local slide = ((st.drip + i * 0.33) % 1) * 3.6 - 1.6
				drops[i].CFrame = base * CFrame.new(slide, math.cos(a2) * 1.55, math.sin(a2) * 1.55)
			end
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.y = 18 * (1 - S.ease.out(a))
		end)
		S.say(P + UP * 13, "UN PIZZICO DI SALE?", cG, 0.7)
		local function shake(at, amp, word)
			G.after(at, function()
				if not u.alive then
					return
				end
				S.anim(0.18, function(a)
					st.jig = math.sin(a * math.pi) * amp
					st.tilt = math.sin(a * math.pi * 2) * amp * 0.05
				end)
				S.show("label", P + UP * (12 + amp * 0.3), { tx = word, c = CAP, size = 0.8 })
			end, "saliera scossa")
		end
		shake(0.4, 1.5, "TOC!")
		shake(0.62, 1.5, "TOC!")
		G.after(0.85, function()
			S.say(P + UP * 13, "SI E' INTASATA!", cD, 0.7)
			S.anim(0.8, function(a)
				st.drip = a
			end)
			if e.alive then
				P = S.ground(G.pos(e))
			end
			S.warn(P, 4, 0.9, c)
		end, "saliera intasata")
		shake(1.05, 3, "TOC!!")
		shake(1.3, 3.5, "TOC!!!")
		G.after(1.55, function()
			if not (u.alive and salt.Parent) then
				return
			end
			st.full = false
			local from = salt.Position
			local lump = S.part({ size = Vector3.new(3, 2.4, 3), color = SALT, mat = "Sand", life = 1.4, cf = CFrame.new(from) })
			S.fade(salt, 0.05)
			S.fly(lump, from, P + UP * 1.2, 0.22, 0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PLOF!", c = SALT, size = 1.4 })
				S.show("props", P + UP * 1.5, { mode = "cube", c = SALT, c2 = cD, n = 10, size = 0.35 })
				S.shake(P, 0.5)
				local _, list = S.hit(u, P, 4, 10 * k, { knock = 4, slow = 2, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.4, 1, u)
				end
				S.fade(lump, 0.8)
			end)
		end, "saliera plof")
		G.after(2.1, function()
			S.say(P + UP * 12, "ECCO, ORA SI'.", cG, 0.6)
			S.anim(0.5, function(a)
				st.y = a * 16
			end)
		end, "saliera via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- breve attesa: il bersaglio si sceglie dopo l'entrata
			G.after(0.2, function()
				shaker(ps, item)
			end, "umidita")
		end,
	}
end
