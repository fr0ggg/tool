-- SCINTILLA (stella G, shoot): le scintille partono come sempre. Al primo colpo e poi ogni quattro,
-- "PIETRE FOCAIE!": ai due lati del nemico spuntano da terra due grosse selci che si sfiorano
-- "TIC... TIC..." facendo scintilline (il cerchio a terra e' l'avviso). Poi "CLAC!": si chiudono di
-- colpo come due mani che applaudono, col nemico in mezzo, e ne esce una fontana di fuoco: "FSSSH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLINT = Color3.fromRGB(95, 90, 100)
	local EMBER = Color3.fromRGB(255, 150, 40)

	local function flints(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or EMBER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 3.5
		S.warn(P, R, 0.8, c)
		S.say(u.model, "PIETRE FOCAIE!", c, 0.8)
		local rocks = {}
		for i = 1, 2 do
			rocks[i] = S.part({ size = Vector3.new(2.2, 4.2, 3.2), color = FLINT, mat = "Slate", life = 2.6 })
		end
		local st = { gap = 5.5, y = -3, tilt = 0 }
		local function put()
			for i = 1, 2 do
				local sgn = (i == 1) and 1 or -1
				if rocks[i].Parent then
					rocks[i].CFrame = S.face(P + side * sgn * st.gap + UP * (2 + st.y), d) * CFrame.Angles(0, 0, math.rad(sgn * st.tilt))
				end
			end
		end
		put()
		S.anim(0.25, function(a)
			st.y = -3 + 3 * S.ease.back(a)
			put()
		end)
		-- si sfiorano due volte: TIC... TIC...
		S.seq({
			{ 0.3, function()
				S.anim(0.4, function(a)
					st.gap = 5.5 - 3 * math.sin(a * math.pi * 2) ^ 2
					st.tilt = 12 * math.sin(a * math.pi * 2)
					put()
				end)
				S.say(P + UP * 6, "TIC... TIC...", EMBER, 0.6)
				S.show("sparkle", P + UP * 2, { c = c, n = 8 })
			end },
			{ 0.8, function()
				if not (u.alive and rocks[1].Parent) then
					return
				end
				S.anim(0.12, function(a)
					st.gap = 5.5 - 4.3 * a
					st.tilt = 0
					put()
				end, function()
					S.show("label", P + UP * 6, { tx = "CLAC!", c = c, size = 1.2 })
					S.flash(P + UP * 2, c, 6)
					S.shake(P, 0.6)
					S.hit(u, P, R, 8 * k, { knock = 10, up = 20, burn = 1.5, fx = item.fx, bag = w })
					S.warn(P, R + 1.5, 0.55, EMBER)
				end)
			end },
			-- la fontana di fuoco
			{ 1.45, function()
				if not u.alive then
					return
				end
				S.show("firework", P + UP, { c = c, c2 = EMBER, n = 4 })
				S.fx("geyser", { pos = P, r = 3, c = c })
				S.say(P + UP * 7, "FSSSH!", EMBER, 0.6)
				S.hit(u, P, R + 1.5, 4 * k, { knock = 30, up = 25, fx = item.fx, bag = w })
				S.anim(0.3, function(a)
					st.gap = 1.2 + 5 * S.ease.out(a)
					st.tilt = 35 * a
					put()
				end)
			end },
			{ 1.9, function()
				for i = 1, 2 do
					S.fade(rocks[i], 0.5)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			flints(ps, item, w)
		end,
	}
end
