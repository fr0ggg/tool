-- GUSCIO DI LUMACA (stella R, shield): ti chiudi nel guscio e i colpi rimbalzano indietro, come sempre. In
-- piu' dal cielo cade un guscio gigante proprio sopra il nemico (il cerchio e' l'avviso), "TOC!": dentro c'e'
-- uno SCIVOLO A CHIOCCIOLA! Il guscio gira e lui scende giu' per la spirale, "GIRO 1!" "GIRO 2!" "GIRO 3!",
-- poi la bocca del guscio si gira e lo sputa fuori a tutta velocita': "WHEEE!". Dalla bocca sbuca la
-- lumachina bagnina col fischietto: "IL PROSSIMO, IN FILA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEIGE = Color3.fromRGB(235, 210, 160)
	local BROWN = Color3.fromRGB(140, 90, 50)
	local SKIN = Color3.fromRGB(190, 200, 120)
	local DARK = Color3.fromRGB(60, 40, 25)

	local function slide(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or BEIGE
		local cB = item.colors[2] or BROWN
		local c = G.fxColor(item.fx, cB)
		local L = 3.6
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		-- il guscio: spire che si stringono verso l'alto, una bocca scura e la lumachina
		local whorls = {}
		local sizes = { 6, 4.4, 3, 1.8 }
		for i = 1, 4 do
			whorls[i] = S.part({ shape = "Ball", size = Vector3.new(sizes[i], sizes[i], sizes[i]), color = (i % 2 == 1) and cA or cB, life = L })
		end
		local mouth = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.2, 3.2), color = DARK, life = L })
		local snail = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = SKIN, transp = 1, life = L })
		local stalks = {}
		for i = 1, 2 do
			stalks[i] = S.part({ size = Vector3.new(0.15, 0.9, 0.15), color = SKIN, transp = 1, life = L })
		end
		-- y = altezza del guscio, spin = giro, aim = dove guarda la bocca
		local st = { y = 16, spin = 0, aim = d, peek = 0 }
		S.loop(function(dt, t)
			if not (whorls[1].Parent and u.alive) then
				return false
			end
			local base = CFrame.lookAt(P + UP * (2.6 + st.y), P + UP * (2.6 + st.y) + st.aim) * CFrame.Angles(0, st.spin, 0)
			for i = 1, 4 do
				local an = i * 1.7
				whorls[i].CFrame = base * CFrame.new(math.cos(an) * (i - 1) * 0.5, (i - 1) * 1.35, math.sin(an) * (i - 1) * 0.5 + 0.4)
			end
			local m = base * CFrame.new(0, -0.6, -2.7)
			mouth.CFrame = m * CFrame.Angles(0, math.pi / 2, 0)
			local sp = m * CFrame.new(0, 0.2, -0.6 * st.peek)
			snail.Transparency = st.peek > 0.1 and 0 or 1
			snail.CFrame = sp
			for i = 1, 2 do
				stalks[i].Transparency = snail.Transparency
				stalks[i].CFrame = sp * CFrame.new(i == 1 and -0.3 or 0.3, 0.8, 0) * CFrame.Angles(0, 0, (i == 1 and 0.3 or -0.3) + math.sin(t * 6) * 0.1)
			end
			return true
		end, L)
		S.warn(P, 3.4, 0.65, c)
		S.say(P + UP * 6, "SCIVOLO IN ARRIVO!", cB, 0.6)
		S.anim(0.6, function(a)
			st.y = 16 * (1 - a * a)
		end, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 8, { tx = "TOC!", c = cB, size = 1.1 })
			S.fx("thud", { pos = P, r = 3 })
			S.hit(u, P, 3.4, 3 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = bag })
			S.warn(P, 3.4, 0.6, c)
		end)
		-- giu' per la spirale: il guscio gira
		G.after(0.7, function()
			S.anim(1.2, function(a)
				st.spin = a * math.pi * 6
			end)
		end, "lumaca gira")
		for i = 1, 3 do
			G.after(0.9 + (i - 1) * 0.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (7 + i * 0.6), { tx = "GIRO " .. tostring(i) .. "!", c = cA, size = 0.7 + i * 0.1 })
				if i > 1 then
					S.hit(u, P, 3.4, 2 * k, { knock = 0, fx = item.fx, bag = bag })
				end
			end, "lumaca giro")
		end
		-- la bocca si gira lontano da te e lo sputa fuori
		local out = d
		G.after(1.9, function()
			if not u.alive then
				return
			end
			S.warn(P + out * 4, 3.4, 0.6, c)
			S.warn(P, 3.4, 0.6, c)
		end, "lumaca avviso")
		G.after(2.5, function()
			if not u.alive then
				return
			end
			S.anim(0.12, function(a)
				st.y = 0.6 * math.sin(a * math.pi)
			end)
			S.show("label", P + out * 5 + UP * 4, { tx = "WHEEE!", c = cB, size = 1.3 })
			S.fx("cone", { c = cA, dir = out, from = P + UP, range = 8 })
			S.hit(u, P - out * 1.5, 4.5, 6 * k, { knock = 40, up = 6, fx = item.fx, bag = bag })
		end, "lumaca wheee")
		G.after(2.75, function()
			S.anim(0.25, function(a)
				st.peek = a
			end)
			S.say(snail, "IL PROSSIMO, IN FILA!", SKIN, 0.7)
		end, "lumaca bagnina")
		G.after(3.2, function()
			for i = 1, 4 do
				S.fade(whorls[i], 0.35)
			end
			for _, p in ipairs({ mouth, snail, stalks[1], stalks[2] }) do
				S.fade(p, 0.35)
			end
		end, "lumaca via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				slide(ps, item)
			end, "guscio_di_lumaca")
		end,
	}
end
