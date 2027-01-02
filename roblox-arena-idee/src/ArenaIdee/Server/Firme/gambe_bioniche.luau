-- GAMBE BIONICHE (stella T, move): il super salto che fa tremare il suolo all'atterraggio resta. Ma le
-- molle delle gambe robot sono troppo cariche: al decollo una MOLLA DI SCORTA d'acciaio schizza fuori,
-- "MOLLA IN ECCESSO!", e si mette a camminare da sola verso il nemico facendo le capriole, come le molle
-- giocattolo sulle scale: "TLING... TLONG... TLING..." (il cerchio e' l'avviso). All'ultima capriola si
-- pianta davanti a lui, si comprime tutta tremando... e "SBOIOING!": scatta in avanti e lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 195, 205)
	local DARK = Color3.fromRGB(45, 45, 55)
	local N = 8

	local function spring(ps, item, S0)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or STEEL
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 60))
		local L = 3.2
		local rings = {}
		for i = 1, N do
			rings[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.6, 2.6), color = (i % 2 == 0) and cA or DARK, mat = "Metal", life = L })
		end
		-- a, b: punti di partenza e arrivo della capriola; th: avanzamento (0..1); gap: distanza fra le spire;
		-- dir: verso di marcia; ext: allungamento finale in avanti
		local st = { a = S0, b = S0, th = 0, gap = 0.4, d = Vector3.new(0, 0, -1), ext = 0, shake = 0 }
		S.loop(function(dt, t)
			if not rings[1].Parent then
				return false
			end
			local d = st.d
			local side = Vector3.new(-d.Z, 0, d.X)
			for i = 1, N do
				-- le spire di sopra partono prima: la molla si inarca da a verso b
				local f = math.clamp(st.th * 1.6 - (i - 1) / (N - 1) * 0.6, 0, 1)
				local ang = f * math.pi
				local p0 = st.a + UP * (0.3 + (N - i) * st.gap)
				local p1 = st.b + UP * (0.3 + (i - 1) * st.gap)
				local p = p0:Lerp(p1, (1 - math.cos(ang)) / 2) + UP * (math.sin(ang) * 3)
				p = p + d * (st.ext * (i - 1) / (N - 1)) + side * (math.sin(t * 50 + i) * 0.1 * st.shake)
				rings[i].CFrame = CFrame.new(p) * CFrame.fromAxisAngle(side, -ang) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return u.alive
		end, L)
		S.say(S0 + UP * 5, "MOLLA IN ECCESSO!", cA, 0.7)
		G.after(0.3, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or (S0 + S.dir(u, ps.aim) * 18))
			local d = G.flatDir(S0, P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			st.d = d
			local dist = math.clamp((P - S0).Magnitude - 3, 4, 45)
			local Q = S0 + d * dist
			local words = { "TLING...", "TLONG...", "TLING..." }
			local function flip(i)
				st.a = S0 + d * (dist * (i - 1) / 3)
				st.b = S0 + d * (dist * i / 3)
				st.th = 0
				S.anim(0.36, function(a)
					st.th = a
				end, function()
					S.show("label", st.b + UP * 4, { tx = words[i], c = cA, size = 0.7 })
					S.fx("thud", { pos = st.b, r = 2 })
				end)
			end
			S.seq({
				{ 0, function()
					flip(1)
				end },
				{ 0.3, function()
					S.warn(P, 4.2, 1.4, c)
				end },
				{ 0.4, function()
					flip(2)
				end },
				{ 0.8, function()
					flip(3)
				end },
				{ 1.2, function()
					st.a, st.b, st.th = Q, Q, 0
					st.shake = 1
					S.say(Q + UP * 5, "...", cA, 0.4)
					S.anim(0.35, function(a)
						st.gap = 0.4 - 0.25 * a
					end)
				end },
				{ 1.7, function()
					if not u.alive then
						return
					end
					st.shake = 0
					S.show("label", P + UP * 6, { tx = "SBOIOING!", c = c, size = 1.4 })
					S.anim(0.12, function(a)
						st.ext = 7 * S.ease.out(a)
						st.gap = 0.15 + 0.25 * a
					end, function()
						S.anim(0.4, function(a)
							st.ext = 7 * (1 - a)
						end)
					end)
					S.hit(u, P, 4.2, 9 * k, { knock = 35, up = 14, stun = 0.4, fx = item.fx, bag = bag })
				end },
				{ 2.4, function()
					for i = 1, N do
						S.fade(rings[i], 0.4)
					end
				end },
			})
		end, "gambe_bioniche")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			local u = ps.unit
			if not (u and u.alive) then
				return
			end
			-- la molla resta dove sei decollato
			spring(ps, item, S.ground(G.pos(u)))
		end,
	}
end
