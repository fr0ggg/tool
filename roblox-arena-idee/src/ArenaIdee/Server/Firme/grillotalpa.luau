-- GRILLOTALPA (stella N, move): scavi sotto terra e sbuchi piu' avanti, come sempre. In piu' un grillotalpa
-- con le zampone a pala scava un tunnel fino al nemico: i mucchietti saltano su uno dopo l'altro, "SCAV
-- SCAV!". Davanti a lui costruisce la sua tana speciale a forma di TROMBA, proprio come i grillitalpa veri,
-- e ci si infila dentro: "MEGAFONO DI TERRA!". La bocca della tromba punta il nemico (il cerchio e'
-- l'avviso) e "CRIIIII!": il canto amplificato lo fa volare via. Poi la tromba si sbriciola e lui si rintana.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DIRT = Color3.fromRGB(120, 85, 55)
	local BUG = Color3.fromRGB(110, 70, 40)
	local NM, NR = 4, 4

	local function dig(ps, item)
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
		local cB = item.colors[1] or BUG
		local cD = item.colors[2] or DIRT
		local c = G.fxColor(item.fx, Color3.fromRGB(240, 200, 90))
		local L = 3.6
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		local H = P - d * 6
		-- tunnel: mucchietti uno dopo l'altro
		local dist = (H - O).Magnitude
		for i = 1, NM do
			G.after(0.08 + i * 0.16, function()
				local q = O + d * (dist * i / (NM + 1))
				local m = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.4, 2.2), color = cD, mat = "Ground", life = 2.4, cf = CFrame.new(q) })
				S.fx("uproot", { pos = q, r = 1.5 })
				S.fade(m, 0.5)
				if i == 2 then
					S.show("label", q + UP * 3, { tx = "SCAV SCAV!", c = cD, size = 0.8 })
				end
			end, "grillotalpa tunnel")
		end
		-- la tana a tromba: anelli sempre piu' larghi verso il nemico
		local horn = {}
		for i = 1, NR do
			local w = 1.2 + i * 0.9
			horn[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.1, w, w), color = cD, mat = "Ground", life = L, transp = 1 })
		end
		local body = S.part({ shape = "Ball", size = Vector3.new(1.2, 1, 2), color = cB, mat = "Fabric", life = L, transp = 1 })
		local head = S.part({ shape = "Ball", size = Vector3.new(1, 0.9, 1), color = cB, life = L, transp = 1 })
		local paws = {}
		for i = 1, 2 do
			paws[i] = S.part({ size = Vector3.new(0.7, 0.25, 0.9), color = Color3.fromRGB(80, 50, 30), life = L, transp = 1 })
		end
		local axis = CFrame.lookAt(H + UP * 1.2, H + UP * 1.2 + d) * CFrame.Angles(math.rad(18), 0, 0)
		-- grow = tromba che esce (0..1), peek = grillo che sbuca, wave = zampe che salutano
		local st = { grow = 0, peek = 0, wave = 0, buzz = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local sink = (1 - st.grow) * 3
			for i = 1, NR do
				horn[i].CFrame = axis * CFrame.new(0, -sink, -(i - 1) * 0.9) * CFrame.new(math.sin(t * 45) * 0.06 * st.buzz, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			end
			local bc = axis * CFrame.new(0, -1.6 + st.peek * 1.8, 1.4)
			body.CFrame = bc
			head.CFrame = bc * CFrame.new(0, 0.3, -1)
			local wv = math.sin(t * 12) * 0.6 * st.wave
			paws[1].CFrame = bc * CFrame.new(-0.7, 0.2, -1.3) * CFrame.Angles(wv, 0, 0.4)
			paws[2].CFrame = bc * CFrame.new(0.7, 0.2, -1.3) * CFrame.Angles(-wv, 0, -0.4)
			return u.alive
		end, L)
		G.after(0.8, function()
			for i = 1, NR do
				horn[i].Transparency = 0
			end
			for _, p in ipairs({ body, head, paws[1], paws[2] }) do
				p.Transparency = 0
			end
			S.fx("uproot", { pos = H, r = 3 })
			S.anim(0.4, function(a)
				st.grow = S.ease.back(a)
			end, function()
				S.anim(0.3, function(a)
					st.peek = S.ease.out(a)
				end)
				st.wave = 1
				S.say(head, "MEGAFONO DI TERRA!", cD, 0.8)
			end)
		end, "grillotalpa tromba")
		G.after(1.05, function()
			if u.alive then
				S.warn(P, 4.2, 1.0, c)
			end
		end, "grillotalpa avviso")
		G.after(1.6, function()
			st.wave = 0
			st.buzz = 1
			S.show("label", H + UP * 4, { tx = "cri...", c = c, size = 0.6 })
		end, "grillotalpa carica")
		G.after(2.05, function()
			if not u.alive then
				return
			end
			local mouth = (axis * CFrame.new(0, 0, -NR * 0.9)).Position
			S.show("label", P + UP * 6, { tx = "CRIIIII!", c = c, size = 1.3 })
			S.show("ring", mouth, { c = c, r = 4 })
			S.show("ring", P + UP * 2, { c = c, r = 5 })
			S.fx("cone", { c = c, dir = d, from = mouth, range = 9 })
			S.shake(P, 0.4)
			S.hit(u, P, 4.2, 12 * k, { knock = 55, up = 14, fx = item.fx, bag = bag })
		end, "grillotalpa canto")
		-- si sbriciola e lui si rintana
		G.after(2.6, function()
			st.buzz = 0
			S.say(head, "BELLA ACUSTICA, EH?", cB, 0.6)
			S.anim(0.6, function(a)
				st.peek = 1 - a
				st.grow = 1 - a
			end)
			S.fx("poof", { c = cD, pos = H + UP, r = 3 })
		end, "grillotalpa via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				dig(ps, item)
			end, "grillotalpa")
		end,
	}
end
