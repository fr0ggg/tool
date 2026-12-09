-- LATINO (stella P, transform): diventi una statua di marmo che nessuno scalfisce, come sempre. In piu' sotto il
-- nemico si posa una lastra di marmo con due colonnine e si comincia a DECLINARE... nel senso che la lastra
-- si inclina! "PRIMA DECLINAZIONE!" pende da una parte e lo fa scivolare, "SECONDA!" pende dall'altra,
-- "TERZA!" ancora piu' storta. "QUARTA E QUINTA!": la lastra scatta come una catapulta e lo lancia in aria,
-- poi si sbriciola in sassolini. Ogni inclinazione si annuncia col suo cerchio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MARBLE = Color3.fromRGB(235, 232, 225)

	local function decline(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or Color3.fromRGB(170, 170, 175)
		local cW = item.colors[2] or MARBLE
		local c = G.fxColor(item.fx, Color3.fromRGB(240, 190, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local slab = S.part({ size = Vector3.new(9, 0.8, 9), color = cW, mat = "Marble", life = L, cf = CFrame.new(P - UP * 2) })
		local cols = {}
		for i = 1, 2 do
			cols[i] = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.9, 0.9), color = cS, mat = "Marble", life = L, cf = CFrame.new(P - UP * 5) })
		end
		local st = { ang = 0, y = -2, go = true }
		local B = CFrame.lookAt(P, P + d)
		S.loop(function()
			if not (st.go and slab.Parent) then
				return false
			end
			local cf = B * CFrame.new(0, st.y, 0) * CFrame.Angles(0, 0, st.ang)
			slab.CFrame = cf * CFrame.new(0, 0.4, 0)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				cols[i].CFrame = cf * CFrame.new(s * 3.8, 2.3, 3.8) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.y = -2 + 2 * S.ease.out(a)
		end)
		S.warn(P, 4.5, 0.6, c)
		S.say(P + UP * 5, "SI DECLINA!", cS, 0.6)
		-- una declinazione: quando, angolo (segno = da che parte pende), danno, spinta, parola
		local steps = {
			{ 0.6, 0.22, 2, 12, "PRIMA DECLINAZIONE!" },
			{ 1.3, -0.32, 3, 16, "SECONDA!" },
			{ 2.0, 0.45, 3, 20, "TERZA!" },
		}
		for i = 1, #steps do
			local sp = steps[i]
			if i > 1 then
				G.after(sp[1] - 0.55, function()
					if slab.Parent then
						S.warn(P, 4.5, 0.55, c)
					end
				end, "latino avviso")
			end
			G.after(sp[1], function()
				if not (u.alive and slab.Parent) then
					return
				end
				local from = st.ang
				S.anim(0.2, function(a)
					st.ang = from + (sp[2] - from) * S.ease.back(a)
				end)
				S.show("label", P + UP * 6, { tx = sp[5], c = (i % 2 == 0) and cS or c, size = 0.9 + i * 0.1 })
				-- pende verso -side quando l'angolo e' positivo: spinge da quella parte
				local down = (sp[2] > 0) and -side or side
				S.sweep(u, P - down * 4, P + down * 1, 4, sp[3] * k, { knock = sp[4], fx = item.fx, bag = bag })
				S.fx("thud", { pos = P + down * 4, r = 2 })
			end, "latino pende")
		end
		G.after(2.15, function()
			if slab.Parent then
				S.warn(P, 4.5, 0.6, c)
				S.say(P + UP * 5, "QUARTA E QUINTA!", cS, 0.6)
			end
		end, "latino catapulta avviso")
		G.after(2.75, function()
			if not (u.alive and slab.Parent) then
				return
			end
			local from = st.ang
			S.anim(0.15, function(a)
				st.ang = from * (1 - a) - 0.9 * a
				st.y = 1.5 * a
			end)
			S.show("label", P + UP * 7, { tx = "CATAPULTA!", c = c, size = 1.3 })
			S.hit(u, P, 4.5, 7 * k, { knock = 10, up = 28, fx = item.fx, bag = bag })
		end, "latino catapulta")
		G.after(3.2, function()
			st.go = false
			if slab.Parent then
				S.show("props", P + UP, { mode = "cube", c = cW, n = 10, size = 0.7 })
				S.fx("poof", { c = cW, pos = P, r = 4 })
				S.remove(slab)
				S.remove(cols[1])
				S.remove(cols[2])
			end
		end, "latino fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			decline(ps, item)
		end,
	}
end
