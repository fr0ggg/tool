-- ANELLO (stella S, buff): te lo infili al dito e sparisci, come sempre. Ma il prestigiatore invisibile
-- (sei tu!) fa il numero degli ANELLI MAGICI: sopra il nemico compaiono tre anelloni d'oro in fila,
-- "SEPARATI..." e battono tra loro, "TOC TOC!". Poi "...UNITI!": scendono e si infilano uno nell'altro in
-- catena proprio attorno a lui (il cerchio e' l'avviso), "CLINK!", e lo tengono fermo. Infine "TA-DA!":
-- la catena schizza in cielo portandoselo dietro e i tre anelli si sparpagliano tra le scintille.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 200, 70)
	local N, R = 8, 3.2

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local seg = {}
		for i = 1, 3 do
			seg[i] = {}
			for j = 1, N do
				seg[i][j] = S.part({ size = Vector3.new(2.7, 0.5, 0.5), color = cG, mat = "Metal", life = L })
			end
		end
		local top = P + UP * 10
		local home = { top - side * 7.5, top, top + side * 7.5 }
		local link = { P + UP * R - side * R, P + UP * R, P + UP * R + side * R }
		-- c = centri degli anelli, phi = 0 tutti di faccia, 1 quelli di lato girati (catena)
		local st = { c = { home[1], home[2], home[3] }, phi = 0, spin = 0 }
		S.loop(function(dt, t)
			if not seg[2][1].Parent then
				return false
			end
			st.spin = st.spin + dt * 1.5
			for i = 1, 3 do
				local b = side
				if i ~= 2 then
					local ph = st.phi * math.pi / 2
					b = side * math.cos(ph) + d * math.sin(ph)
				end
				for j = 1, N do
					local th = (j - 0.5) * 2 * math.pi / N + st.spin
					local rad = UP * math.cos(th) + b * math.sin(th)
					local tan = b * math.cos(th) - UP * math.sin(th)
					seg[i][j].CFrame = CFrame.fromMatrix(st.c[i] + rad * R, tan, rad)
				end
			end
			return u.alive
		end, L)
		S.show("sparkle", top, { c = cG, n = 12 })
		S.say(top + UP * 4, "ANELLI MAGICI... SEPARATI!", cG, 0.9)
		-- "TOC TOC": quelli ai lati battono contro quello in mezzo
		S.anim(0.5, function(a)
			local b = math.sin(a * math.pi * 2)
			b = b > 0 and b or 0
			st.c[1] = home[1] + side * 1.2 * b
			st.c[3] = home[3] - side * 1.2 * b
		end)
		S.seq({
			{ 0.25, function()
				S.show("label", top + UP * 2, { tx = "TOC TOC!", c = cG, size = 0.8 })
			end },
			{ 0.55, function()
				S.say(top + UP * 4, "...UNITI!", c, 0.8)
				S.warn(P, 4, 0.8, c)
				local from = { st.c[1], st.c[2], st.c[3] }
				S.anim(0.65, function(a)
					local s = S.ease.inOut(a)
					st.phi = s
					for i = 1, 3 do
						st.c[i] = from[i]:Lerp(link[i], s)
					end
				end)
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "CLINK!", c = cG, size = 1 })
				S.show("sparkle", P + UP * 3, { c = c, n = 10 })
				S.hit(u, P, 4, 5 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 1.6, function()
				S.warn(P, 4, 0.65, c)
				S.anim(0.6, function(a)
					local j = math.sin(a * math.pi * 14) * 0.25
					for i = 1, 3 do
						st.c[i] = link[i] + UP * j
					end
				end)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "TA-DA!", c = cG, size = 1.4 })
				S.show("confetti", P + UP * 5, { c = cG, n = 14 })
				S.hit(u, P, 4, 9 * k, { knock = 6, up = 32, fx = item.fx, bag = bag })
				S.anim(0.5, function(a)
					local s = S.ease.out(a)
					for i = 1, 3 do
						st.c[i] = link[i] + UP * 12 * s + side * (i - 2) * 7 * a
					end
				end)
			end },
			{ 2.8, function()
				for i = 1, 3 do
					for j = 1, N do
						S.fade(seg[i][j], 0.4)
					end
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
			G.after(0.2, function()
				go(ps, item)
			end, "anello")
		end,
	}
end
