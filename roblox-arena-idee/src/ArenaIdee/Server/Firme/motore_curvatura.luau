-- MOTORE A CURVATURA (stella L, move): sfrecci in linea retta travolgendo chi incontri come sempre. In
-- piu' il motore PIEGA LO SPAZIO: sotto il nemico si stende un grande foglio a quadretti azzurri, come una
-- pagina di quaderno ("SPAZIO PIEGATO IN ARRIVO!"). Le due meta' si alzano come un libro che si chiude e
-- lo schiacciano in mezzo: "FOLD!". Poi il foglio si riapre di scatto come una molla: "SPROING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 170, 255)
	local WHITE = Color3.fromRGB(240, 250, 255)

	local function fold(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 70)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLUE
		local c = G.fxColor(item.fx, cB)
		local T = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), T)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L, W = 8, 7
		local base = CFrame.lookAt(T + UP * 0.15, T + UP * 0.15 + d)
		-- due pagine, ognuna con due righe luminose dei quadretti
		local pages = {}
		for side = -1, 1, 2 do
			local pg = { side = side }
			pg.sheet = S.part({ size = Vector3.new(W, 0.2, L), color = cB, transp = 0.45, mat = "Glass", life = 2.4, shadow = false })
			pg.l1 = S.part({ size = Vector3.new(W, 0.25, 0.15), color = WHITE, neon = true, life = 2.4, shadow = false })
			pg.l2 = S.part({ size = Vector3.new(0.15, 0.25, L), color = WHITE, neon = true, life = 2.4, shadow = false })
			pages[#pages + 1] = pg
		end
		local st = { th = 0 }
		S.loop(function(dt, t)
			if not pages[1].sheet.Parent then
				return false
			end
			for i = 1, #pages do
				local pg = pages[i]
				-- side = 1: pagina dietro (verso di te), -1: pagina davanti
				local cf = base * CFrame.Angles(-st.th * pg.side, 0, 0) * CFrame.new(0, 0, pg.side * L / 2)
				if pg.sheet.Parent then
					pg.sheet.CFrame = cf
					pg.l1.CFrame = cf * CFrame.new(0, 0.05, 0)
					pg.l2.CFrame = cf * CFrame.new(0, 0.05, 0)
				end
			end
			return u.alive
		end, 2.4)
		S.say(T + UP * 7, "SPAZIO PIEGATO IN ARRIVO!", c, 0.9)
		S.warn(T, 4, 0.8, c)
		S.show("glitch", T + UP * 2, { c = c, n = 6, r = 3 })
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.anim(0.22, function(a)
					st.th = (math.pi / 2) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", T + UP * 9, { tx = "FOLD!", c = WHITE, size = 1.4 })
					S.flash(T + UP * 3, c, 6)
					S.shake(T, 0.6)
					S.hit(u, T, 4, 10 * k, { knock = 3, stun = 0.8, fx = item.fx, bag = bag })
					S.warn(T, 5.5, 0.6, c)
				end)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.th = (math.pi / 2) * (1 - S.ease.elastic(a))
				end)
				S.show("label", T + UP * 6, { tx = "SPROING!", c = cB, size = 1.1 })
				S.show("ring", T + UP * 0.3, { c = c, r = 6 })
				S.hit(u, T, 5.5, 5 * k, { knock = 32, up = 12, fx = item.fx, bag = bag })
			end },
			{ 2.0, function()
				for i = 1, #pages do
					local pg = pages[i]
					if pg.sheet.Parent then
						S.fade(pg.sheet, 0.35)
						S.fade(pg.l1, 0.35)
						S.fade(pg.l2, 0.35)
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
			fold(ps, item)
		end,
	}
end
