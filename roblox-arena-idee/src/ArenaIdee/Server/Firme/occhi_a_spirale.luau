-- OCCHI A SPIRALE (stella O, beam): il raggio che fa venire sonno resta. Al primo colpo e poi ogni quarto
-- le due spirali ti schizzano fuori dagli occhi come molle, "BOING! BOING!", cadono per terra e partono a
-- rotolare come ruotine attorno al nemico, in un giro sempre piu' stretto (il cerchio e' l'avviso):
-- "GIRA... GIRA...". Al centro si scontrano, "DOING!": il nemico vede le stelline e si addormenta, "ZZZ...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local PURPLE = Color3.fromRGB(150, 70, 220)
	-- dischi uno dentro l'altro, fuori centro: girando sembrano una spirale
	local SIZES = { 2.2, 1.5, 0.9, 0.35 }
	local OFF = { 0, 0.2, 0.4, 0.55 }

	local function swirl(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.spiralT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or WHITE
		local cB = item.colors[2] or PURPLE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3
		local discs = {}
		for i = 1, 2 do
			discs[i] = {}
			for j = 1, 4 do
				local s = SIZES[j]
				discs[i][j] = S.part({ shape = "Cylinder", size = Vector3.new(0.2 + j * 0.04, s, s), color = (j % 2 == 1) and cA or cB, life = L })
			end
		end
		local eyes = {
			(u.root.CFrame * CFrame.new(-0.35, 1.5, -0.9)).Position,
			(u.root.CFrame * CFrame.new(0.35, 1.5, -0.9)).Position,
		}
		local st = { pos = { eyes[1], eyes[2] }, tan = { d, d }, spin = 0, speed = 8 }
		S.loop(function(dt)
			if not discs[1][1].Parent then
				return false
			end
			st.spin = st.spin + (dt or 0.03) * st.speed
			for i = 1, 2 do
				local q = st.pos[i]
				local base = CFrame.lookAt(q, q + st.tan[i]) * CFrame.Angles((i == 1) and st.spin or -st.spin, 0, 0)
				for j = 1, 4 do
					discs[i][j].CFrame = base * CFrame.new(0, OFF[j], 0)
				end
			end
			return true
		end, L)
		S.show("label", G.pos(u) + UP * 5, { tx = "BOING! BOING!", c = cB, size = 0.9 })
		-- le spirali saltano fuori e atterrano ai due lati del nemico
		local a0 = math.atan2(-d.Z, -d.X)
		local R0 = 9
		local function spot(i, a)
			local r = R0 * (1 - a)
			local ang = a0 + (i - 1) * math.pi + a * 3 * math.pi
			return P + Vector3.new(math.cos(ang) * r, 1.1, math.sin(ang) * r)
		end
		for i = 1, 2 do
			local from, to = eyes[i], spot(i, 0)
			S.anim(0.45, function(a)
				st.pos[i] = from:Lerp(to, a) + UP * (4 * 4 * a * (1 - a))
			end)
		end
		S.seq({
			{ 0.45, function()
				if not u.alive then
					return
				end
				S.warn(P, 4.5, 1.5, c)
				S.say(P + UP * 5, "GIRA... GIRA...", cB, 1.2)
				st.speed = 14
				S.anim(1.5, function(a)
					for i = 1, 2 do
						local q = spot(i, a)
						local nx = spot(i, math.min(1, a + 0.02))
						local t = Vector3.new(nx.X - q.X, 0, nx.Z - q.Z)
						if t.Magnitude > 0.01 then
							st.tan[i] = t.Unit
						end
						st.pos[i] = q
					end
					st.speed = 14 + 16 * a
				end)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "DOING!", c = cA, size = 1.3 })
				S.show("sparkle", P + UP * 3, { c = Color3.fromRGB(255, 230, 90), n = 12 })
				S.flash(P + UP * 2, cB, 6)
				S.shake(P, 0.4)
				local n, list = S.hit(u, P, 4.5, 9 * k, { knock = 8, up = 4, fx = item.fx, bag = bag })
				for i = 1, n do
					S.status(list[i].u, "sleep", 1.4)
				end
				S.show("glyphs", P + UP * 4, { tx = "ZZZ", c = cA, n = 6 })
				-- le spirali, ammaccate, salgono e se ne vanno girando piano
				local p1, p2 = st.pos[1], st.pos[2]
				S.anim(0.6, function(a)
					st.pos[1] = p1:Lerp(P + UP * 5 - d * 0.6, S.ease.out(a))
					st.pos[2] = p2:Lerp(P + UP * 5 + d * 0.6, S.ease.out(a))
					st.tan[1] = d
					st.tan[2] = d
					st.speed = 30 * (1 - a) + 4
				end)
			end },
			{ 2.5, function()
				S.say(P + UP * 6, "ZZZ...", cA, 0.5)
				for i = 1, 2 do
					for j = 1, 4 do
						S.fade(discs[i][j], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.spiralT or 0) then
				return
			end
			G.after(0.1, function()
				swirl(ps, item, w)
			end, "occhi_a_spirale")
		end,
	}
end
