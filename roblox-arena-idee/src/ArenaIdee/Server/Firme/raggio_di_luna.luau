-- RAGGIO DI LUNA (stella M, beam): il raggio d'argento che addormenta resta. Al primo colpo e poi ogni tre
-- LA LUNA VA A PESCA: sopra il nemico si affaccia una stellina che fa da canna e cala giu' un filo di luce
-- lunare con appesa la falce di luna, che fa da amo e dondola piano: "ABBOCCA...". Il nemico sbadiglia
-- (il cerchio e' l'avviso) e "PRESO!": la falce lo aggancia e lo addormenta, poi "TIRA SU!" lo issa verso
-- il cielo. Ma il filo e' sottile: "TIC!", si spezza e luna e pescato ricadono giu' insieme, "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(220, 225, 245)
	local LILAC = Color3.fromRGB(190, 160, 255)
	local N = 6

	local function fish(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.moonBusy = G.now() + 3
		local k = S.mul(item)
		local cS = item.colors[1] or SILVER
		local c = G.fxColor(item.fx, item.colors[2] or LILAC)
		G.after(0.1, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 18))
			local L = 3
			local TOP = P + UP * 20
			local star = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = c, neon = true, life = L, cf = CFrame.new(TOP) })
			local line = S.part({ size = Vector3.new(0.12, 0.12, 1), color = cS, neon = true, transp = 0.2, life = L })
			local moon = {}
			for i = 1, N do
				local s = 0.7 + 0.6 * math.sin(i / (N + 1) * math.pi)
				moon[i] = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = cS, neon = true, life = L })
			end
			-- st.y = altezza della falce sopra il nemico; st.sway = dondolio; st.cut = filo spezzato
			local st = { y = 17, sway = 1, cut = false }
			S.loop(function(dt, t)
				if not star.Parent then
					return false
				end
				local hook = P + UP * st.y + Vector3.new(math.sin(t * 2.5) * 1.2 * st.sway, 0, 0)
				local cf = CFrame.new(hook) * CFrame.Angles(0, t * 0.6, math.sin(t * 2.5) * 0.2 * st.sway)
				-- la falce: un arco a "C" di palline, aperto verso l'alto come un amo
				for i = 1, N do
					local a = math.pi * 0.15 + (i - 1) / (N - 1) * math.pi * 1.25
					moon[i].CFrame = cf * CFrame.new(math.cos(a + math.pi * 0.8) * 1.6, math.sin(a + math.pi * 0.8) * 1.6, 0)
				end
				local top = moon[N].Position
				if st.cut then
					line.Transparency = 1
				else
					line.Size = Vector3.new(0.12, 0.12, math.max(0.2, (TOP - top).Magnitude))
					line.CFrame = CFrame.lookAt((TOP + top) / 2, top)
				end
				return u.alive
			end, L)
			S.say(TOP + UP, "ABBOCCA...", cS, 1)
			S.warn(P, 3.5, 1.1, c)
			S.show("glyphs", P + UP * 3, { tx = "Z", c = c, n = 4, mode = "rise" })
			S.anim(1.0, function(a)
				st.y = 17 - 13.5 * S.ease.out(a)
			end)
			S.seq({
				{ 1.1, function()
					if not u.alive then
						return
					end
					st.sway = 0
					S.show("label", P + UP * 6, { tx = "PRESO!", c = cS, size = 1.2 })
					local _, list = S.hit(u, P, 3.5, 4 * k, { knock = 0, fx = item.fx, bag = w })
					for i = 1, #list do
						S.status(list[i].u, "sleep", 0.9, 1, u)
						S.show("glyphs", list[i].u, { tx = "ZZZ", c = c, n = 5, mode = "rise" })
					end
					S.warn(P, 3, 0.55, c)
				end },
				{ 1.65, function()
					if not u.alive then
						return
					end
					S.say(TOP + UP, "TIRA SU!", cS, 0.7)
					S.hit(u, P, 3, 4 * k, { knock = 0, up = 34, fx = item.fx, bag = w })
					S.anim(0.4, function(a)
						st.y = 3.5 + 7 * a
					end)
				end },
				{ 2.05, function()
					st.cut = true
					S.show("label", TOP - UP * 4, { tx = "TIC!", c = cS, size = 0.9 })
					S.warn(P, 3.5, 0.6, c)
					S.anim(0.55, function(a)
						st.y = 10.5 - 9.5 * a * a
					end)
				end },
				{ 2.6, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "PLOF!", c = c, size = 1.3 })
					S.fx("poof", { c = cS, pos = P + UP, r = 4 })
					S.hit(u, P, 3.5, 6 * k, { knock = 12, fx = item.fx, bag = w })
					S.fade(star, 0.3)
					for i = 1, N do
						S.fade(moon[i], 0.3)
					end
				end },
			})
		end, "luna a pesca")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.moonBusy or 0) then
				return
			end
			fish(ps, item, w)
		end,
	}
end
