-- CUFFIE DA GAMING (stella O, buff): cuffie in testa, rimandi indietro meta' dei colpi come sempre. In piu'
-- i padiglioni si accendono di luce verde, "MODALITA' CONCENTRAZIONE!", e per un attimo i proiettili che ti
-- arrivano vicino vengono risucchiati nelle cuffie: "SHHH!". Poi l'asta del microfono scatta davanti alla
-- bocca, "MICROFONO ACCESO!" (cerchio sul nemico), e tu urli "GG!": un'onda verde parte dal microfono e
-- colpisce il nemico, piu' forte per ogni colpo che le cuffie hanno inghiottito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(28, 28, 32)
	local NEON = Color3.fromRGB(60, 255, 120)

	local function focus(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cK = item.colors[1] or BLACK
		local cN = item.colors[2] or NEON
		local c = G.fxColor(item.fx, cN)
		local L = 3
		local cups, rims = {}, {}
		for i = 1, 2 do
			cups[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.3, 1.3), color = cK, life = L })
			rims[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.45, 1.45), color = cN, neon = true, life = L })
		end
		local band = S.part({ size = Vector3.new(2.4, 0.3, 0.45), color = cK, life = L })
		local boom = S.part({ size = Vector3.new(0.15, 0.15, 1.3), color = cK, life = L })
		local mic = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cN, neon = true, life = L })
		-- arm = asta del microfono (0 = alzata, 1 = davanti alla bocca), n = colpi inghiottiti
		local st = { arm = 0, n = 0, eat = true, pulse = 0 }
		S.loop(function(dt, t)
			if not band.Parent then
				return false
			end
			if not (u.alive and u.root) then
				return true
			end
			local h = u.root.CFrame * CFrame.new(0, 1.6, 0)
			st.pulse = math.max(0, st.pulse - dt * 3)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				cups[i].CFrame = h * CFrame.new(sx * 1.05, 0, 0)
				rims[i].CFrame = h * CFrame.new(sx * 1.32, 0, 0)
				rims[i].Size = Vector3.new(0.15, 1.45, 1.45) * (1 + st.pulse * 0.4)
			end
			band.CFrame = h * CFrame.new(0, 0.85, 0)
			local ang = math.rad(80 - 80 * st.arm)
			local pivot = h * CFrame.new(-1.15, -0.2, 0) * CFrame.Angles(ang, 0, 0)
			boom.CFrame = pivot * CFrame.new(0, 0, -0.65)
			mic.CFrame = pivot * CFrame.new(0.15, 0, -1.3)
			-- i proiettili vicini spariscono nelle cuffie
			if st.eat then
				local list = S.projectiles(u, u.root.Position, 12)
				for i = 1, #list do
					local p = list[i]
					S.show("label", p.pos, { tx = "SHHH!", c = cN, size = 0.6 })
					S.absorb(p)
					st.n = st.n + 1
					st.pulse = 1
				end
			end
			return true
		end, L)
		local stop = S.onHurt(u, function(amt)
			if st.eat and amt and amt > 0 then
				st.n = st.n + 1
				st.pulse = 1
			end
		end, 1.7)
		S.say(u.model, "MODALITA' CONCENTRAZIONE!", cN, 0.9)
		S.show("ring", u.model, { c = cN, n = 2, r = 4 })
		local e, P
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				e = S.enemy(u, 45)
				P = e and S.ground(G.pos(e))
				S.anim(0.25, function(a)
					st.arm = S.ease.back(a)
				end)
				S.say(u.model, "MICROFONO ACCESO!", cN, 0.7)
				if P then
					S.warn(P, 4, 1, c)
				end
			end },
			{ 1.7, function()
				st.eat = false
				stop()
				if not (u.alive and P) then
					return
				end
				S.show("label", G.pos(u) + UP * 5, { tx = "GG!", c = cN, size = 1.4 })
				local wave = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = c, neon = true, transp = 0.3, life = 0.6 })
				local a0 = mic.Position
				local d = G.flatDir(a0, P)
				S.anim(0.3, function(a)
					local p = a0:Lerp(P + UP * 2.5, a)
					wave.Size = Vector3.new(0.3, 2 + a * 5, 2 + a * 5)
					wave.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0)
				end, function()
					S.fade(wave, 0.2)
				end)
			end },
			{ 2.0, function()
				if not (u.alive and P) then
					return
				end
				local extra = math.min(st.n, 4)
				S.show("ring", P + UP, { c = c, n = 3, r = 5 })
				S.hit(u, P, 4, (6 + 2 * extra) * k, { knock = 16, stun = 0.6, fx = item.fx, bag = bag })
				if extra > 0 then
					S.show("label", P + UP * 6, { tx = "+" .. extra .. " RIMANDATI!", c = cN, size = 0.9 })
				end
			end },
			{ 2.4, function()
				S.anim(0.2, function(a)
					st.arm = 1 - a
				end)
				for i = 1, 2 do
					S.fade(cups[i], 0.5)
					S.fade(rims[i], 0.5)
				end
				S.fade(band, 0.5)
				S.fade(boom, 0.5)
				S.fade(mic, 0.5)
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
				focus(ps, item)
			end, "cuffie_gaming")
		end,
	}
end
