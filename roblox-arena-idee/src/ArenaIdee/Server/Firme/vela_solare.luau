-- VELA SOLARE (stella L, move): spieghi la vela d'oro e plani spinto dalla luce, come sempre. In piu' una
-- seconda vela sottile come la stagnola si stacca e scivola nell'aria fino al nemico, tutta ondulata, e la
-- sua ombra quadrata gli si posa sotto i piedi (l'avviso). Poi gli si richiude addosso: "CRINCH!", resta
-- impacchettato in una pallina dorata che trema... e "SVELA!": la vela si riapre di scatto e lo lancia via
-- tra i brillantini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 70)
	local SILVER = Color3.fromRGB(215, 220, 230)
	local SHADE = Color3.fromRGB(40, 35, 20)

	local function sail(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 60)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local W = 7
		local sheet = S.part({ size = Vector3.new(0.4, 0.08, W), color = cG, mat = "Foil", life = 3.2 })
		local boom1 = S.part({ size = Vector3.new(0.15, 0.15, W * 1.4), color = cS, life = 3.2 })
		local boom2 = S.part({ size = Vector3.new(0.15, 0.15, W * 1.4), color = cS, life = 3.2 })
		local st = { pos = G.pos(u) + UP * 5, w = 0.4, ripple = 1, show = true }
		S.loop(function(dt, t)
			if not sheet.Parent then
				return false
			end
			local cf = S.face(st.pos, d) * CFrame.Angles(math.sin(t * 5) * 0.2 * st.ripple, 0, math.cos(t * 4) * 0.15 * st.ripple)
			sheet.Size = Vector3.new(st.w, 0.08, W)
			sheet.CFrame = cf
			boom1.CFrame = cf * CFrame.Angles(0, math.pi / 4, 0)
			boom2.CFrame = cf * CFrame.Angles(0, -math.pi / 4, 0)
			boom1.Transparency = st.show and 0 or 1
			boom2.Transparency = st.show and 0 or 1
			sheet.Transparency = st.show and 0 or 1
			return true
		end, 3.2)
		S.say(sheet, "VELA SPIEGATA!", cG, 0.6)
		S.anim(0.4, function(a)
			st.w = 0.4 + (W - 0.4) * S.ease.back(a)
		end)
		local shadow
		S.seq({
			{ 0.45, function()
				if not u.alive then
					return
				end
				S.say(sheet, "UN SOFFIO DI LUCE!", cS, 0.7)
				shadow = S.part({ size = Vector3.new(W, 0.1, W), cf = S.face(P + UP * 0.07, d), color = SHADE, transp = 0.45, life = 1.2 })
				S.warn(P, 4.5, 1.05, c)
				local from = st.pos
				S.anim(0.8, function(a)
					st.pos = from:Lerp(P + UP * 8, S.ease.inOut(a)) + UP * (3 * math.sin(a * math.pi))
				end)
				S.show("sparkle", sheet, { c = cG, n = 10 })
			end },
			{ 1.25, function()
				local from = st.pos
				S.anim(0.25, function(a)
					st.pos = from:Lerp(P + UP * 2, a * a)
					st.w = W * (1 - a * 0.6)
					st.ripple = 1 + a * 3
				end)
			end },
			{ 1.5, function()
				st.show = false
				if not u.alive then
					return
				end
				local ball = S.part({ shape = "Ball", size = Vector3.new(4.6, 4.6, 4.6), cf = CFrame.new(P + UP * 2.3), color = cG, mat = "Foil", transp = 0.2, life = 1.1 })
				S.show("label", P + UP * 7, { tx = "CRINCH!", c = cG, size = 1.2 })
				S.show("glyphs", P + UP * 4, { tx = "CRINCH", c = cS, n = 3 })
				local _, list = S.hit(u, P, 4.5, 5 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.85, c)
				S.loop(function(dt, t)
					if not ball.Parent then
						return false
					end
					ball.CFrame = CFrame.new(P + UP * 2.3 + Vector3.new(math.sin(t * 50), 0, math.cos(t * 43)) * 0.25 * t)
					return t < 0.85
				end, 1.1)
				if #list > 0 then
					S.say(ball, "IMPACCHETTATO!", cS, 0.7)
				end
			end },
			{ 2.35, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SVELA!", c = c, size = 1.4 })
				S.show("props", P + UP * 2, { c = cG, c2 = cS, n = 10, mode = "wedge" })
				S.show("confetti", P + UP * 3, { c = cG, c2 = cS, n = 14 })
				S.fx("nova", { c = cG, pos = P + UP, r = 4.5 })
				S.hit(u, P, 4.5, 7 * k, { knock = 24, up = 14, fx = item.fx, bag = bag })
				st.show = true
				st.ripple = 1
				st.w = W
				st.pos = P + UP * 3
				S.anim(0.6, function(a)
					st.pos = P + UP * (3 + 20 * a)
				end, function()
					S.fade(sheet, 0.2)
					S.fade(boom1, 0.2)
					S.fade(boom2, 0.2)
				end)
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
				sail(ps, item)
			end, "vela solare")
		end,
	}
end
