-- CIBO LIOFILIZZATO (stella L, buff): la bustina di gelato croccante ti cura come sempre. In piu' la bustina
-- ti galleggia davanti e si apre con un "CRAC!": escono sei bocconcini a tre gusti che fluttuano a gravita'
-- zero, molleggiando. Uno te lo pappi al volo ("GNAM!"), gli altri volano a girare attorno alla testa del
-- nemico come lunette (cerchio d'avviso), poi si appallottolano in un MEGA BOCCONE che gli piomba addosso:
-- "SPLOT!". Resta una pozza appiccicosa a tre colori.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local FLAV = { Color3.fromRGB(255, 150, 185), Color3.fromRGB(255, 245, 225), Color3.fromRGB(125, 75, 45) }
	local N = 6

	local function snack(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or SILVER
		local c = G.fxColor(item.fx, FLAV[1])
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local B = G.pos(u) + d * 2.5 + UP * 2
		local pouch = S.part({ size = Vector3.new(1.6, 2, 0.5), cf = S.face(B, d), color = cP, mat = "Foil", life = 3.2 })
		local flap = S.part({ size = Vector3.new(1.6, 0.5, 0.5), cf = S.face(B + UP * 1.25, d), color = cP, mat = "Foil", life = 3.2 })
		local blobs = {}
		for i = 1, N do
			local s = 0.9 + (i % 3) * 0.25
			blobs[i] = { s = s, p = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = FLAV[(i % 3) + 1], life = 3.2 }), pos = B, mode = "in" }
		end
		-- st.mode per i bocconi: "in" (nella bustina), "float" (fluttuano), "orbit", "merge"
		local st = { orbitR = 3, ang = 0, center = P + UP * 5 }
		S.loop(function(dt, t)
			if t > 3 then
				return false
			end
			st.ang = st.ang + dt * 4
			for i = 1, N do
				local b = blobs[i]
				if b.p.Parent then
					local q
					if b.mode == "float" then
						q = b.pos + Vector3.new(math.sin(t * 2 + i), math.sin(t * 3 + i * 2) * 0.5, math.cos(t * 2.4 + i)) * 0.6
					elseif b.mode == "orbit" then
						local a = st.ang + i * math.pi * 2 / N
						q = st.center + Vector3.new(math.cos(a), math.sin(a * 2) * 0.3, math.sin(a)) * st.orbitR
						b.pos = q
					else
						q = b.pos
					end
					local sq = 1 + math.sin(t * 8 + i) * 0.15
					b.p.Size = Vector3.new(b.s * sq, b.s / sq, b.s * sq)
					b.p.CFrame = CFrame.new(q)
				end
			end
			return true
		end, 3.2)
		S.say(pouch, "CRAC!", cP, 0.5)
		S.anim(0.3, function(a)
			if flap.Parent then
				flap.CFrame = S.face(B + UP * 1.25, d) * CFrame.new(0, 0, 0.25) * CFrame.Angles(-a * 2, 0, 0) * CFrame.new(0, 0, -0.25)
			end
		end)
		for i = 1, N do
			local b = blobs[i]
			local to = B + UP * (1.5 + (i % 3)) + Vector3.new(math.cos(i), 0, math.sin(i)) * 2.2
			S.anim(0.4, function(a)
				b.pos = B:Lerp(to, S.ease.out(a))
			end, function()
				b.mode = "float"
			end)
		end
		S.show("glyphs", B + UP * 2, { tx = "~", c = FLAV[2], n = 5 })
		S.seq({
			{ 0.55, function()
				local b = blobs[1]
				b.mode = "in"
				local p0 = b.pos
				S.anim(0.25, function(a)
					if u.alive then
						b.pos = p0:Lerp(G.pos(u) + UP * 1.6, a)
					end
				end, function()
					S.remove(b.p)
					if u.alive then
						S.say(u.model, "GNAM! GRAVITA' ZERO!", FLAV[1], 0.8)
						S.show("sparkle", u.model, { c = FLAV[1], n = 6 })
					end
				end)
				S.fade(pouch, 0.4)
				S.fade(flap, 0.4)
			end },
			{ 0.75, function()
				if not u.alive then
					return
				end
				st.center = P + UP * 5
				S.warn(P, 3.8, 1.55, c)
				for i = 2, N do
					local b = blobs[i]
					local p0 = b.pos
					b.mode = "in"
					S.anim(0.45, function(a)
						local ang = st.ang + i * math.pi * 2 / N
						local tgt = st.center + Vector3.new(math.cos(ang), 0, math.sin(ang)) * st.orbitR
						b.pos = p0:Lerp(tgt, S.ease.inOut(a)) + UP * (3 * a * (1 - a))
					end, function()
						b.mode = "orbit"
					end)
				end
				S.say(P + UP * 7, "ORBITA DEL GELATO!", FLAV[2], 0.9)
			end },
			{ 1.75, function()
				S.anim(0.35, function(a)
					st.orbitR = 3 * (1 - a) + 0.3
				end)
				S.show("label", P + UP * 8, { tx = "MEGA BOCCONE!", c = FLAV[1], size = 1.1 })
			end },
			{ 2.1, function()
				for i = 2, N do
					blobs[i].mode = "in"
					S.remove(blobs[i].p)
				end
				local big = S.part({ shape = "Ball", size = Vector3.new(3.2, 3.2, 3.2), cf = CFrame.new(st.center), color = FLAV[1], life = 1 })
				S.fly(big, st.center + UP, P + UP * 1.2, 0.2, 0, function()
					S.remove(big)
				end)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPLOT!", c = c, size = 1.4 })
				S.show("props", P + UP, { c = FLAV[1], c2 = FLAV[3], n = 10, mode = "ball" })
				local _, list = S.hit(u, P, 3.8, 10 * k, { knock = 8, up = 4, slow = 1.5, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.2)
				end
				for i = 1, 3 do
					local q = P + Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 1.2
					S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3, 3), cf = CFrame.new(q + UP * (0.05 + i * 0.01)) * CFrame.Angles(0, 0, math.pi / 2), color = FLAV[i], life = 1.8 })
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
				snack(ps, item)
			end, "cibo spaziale")
		end,
	}
end
