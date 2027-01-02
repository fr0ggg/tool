-- TE' (stella R, buff): la tazza di te' bevuta con calma che ti rigenera piano piano resta. In piu' e' l'ora
-- del te' freddo, e il te' freddo vuole il suo tempo: sopra il nemico cala un INFUSORE gigante, la pallina
-- bucherellata appesa alla catenella. Si apre in due come una conchiglia, "PRENDI POSTO!", e si richiude con
-- lui dentro (il cerchio e' l'avviso): "CLIC!". La catenella dondola mentre il conto corre: "3... 2... 1...
-- PRONTO!", l'infusore si spalanca e lo sputa lontano tra foglioline verdi e cubetti di ghiaccio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(200, 205, 210)
	local LEAF = Color3.fromRGB(120, 190, 90)
	local AMBER = Color3.fromRGB(215, 150, 60)
	local ICE = Color3.fromRGB(210, 240, 255)
	local NL = 4

	local function infuse(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[2] or STEEL
		local cL = item.colors[1] or LEAF
		local c = G.fxColor(item.fx, AMBER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(S.ground(G.pos(u)), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local halfA = S.part({ shape = "Ball", size = Vector3.new(5.4, 5.4, 5.4), color = cS, mat = "DiamondPlate", transp = 0.35, life = L })
		local halfB = S.part({ shape = "Ball", size = Vector3.new(5.4, 5.4, 5.4), color = cS, mat = "DiamondPlate", transp = 0.35, life = L })
		local hook = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.4, 1.4), color = cS, mat = "Metal", life = L })
		local links = {}
		for i = 1, NL do
			links[i] = S.part({ size = Vector3.new(0.35, 1.3, 0.35), color = cS, mat = "Metal", life = L })
		end
		-- y = quota del centro, gap = apertura delle due meta', swing = dondolio della catenella
		local st = { y = 18, gap = 0, swing = 0, g = P }
		S.loop(function(dt, t)
			if not halfA.Parent then
				return false
			end
			local top = st.g + UP * (st.y + 9)
			local sw = math.sin(t * 7) * st.swing
			local C = st.g + UP * st.y + side * sw * 4
			halfA.CFrame = CFrame.new(C + side * st.gap)
			halfB.CFrame = CFrame.new(C - side * st.gap)
			local mid = C + UP * 2.7
			for i = 1, NL do
				local a = (i - 0.5) / NL
				local p = mid:Lerp(top, a)
				links[i].CFrame = CFrame.lookAt(p, top) * CFrame.Angles(math.pi / 2, 0, 0)
			end
			hook.CFrame = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2)
			return u.alive
		end, L)
		S.say(P + UP * 14, "PRENDI POSTO!", c, 0.8)
		S.warn(P, 3.4, 0.95, c)
		S.anim(0.6, function(a)
			st.y = 18 - 15.5 * S.ease.out(a)
			st.gap = 3.2 * a
		end)
		S.seq({
			{ 0.75, function()
				S.anim(0.2, function(a)
					st.gap = 3.2 * (1 - a)
				end)
			end },
			{ 0.95, function()
				S.show("label", P + UP * 7, { tx = "CLIC!", c = cS, size = 1.1 })
				if u.alive then
					S.hit(u, P, 3.4, 5 * k, { knock = 0, stun = 1.4, fx = item.fx, bag = bag })
				end
				S.show("count", P + UP * 6, { n = 3, tx = "PRONTO!", c = c, c2 = cL, dur = 1.0 })
				S.anim(1.0, function(a)
					st.swing = 0.35 * math.sin(a * math.pi)
				end)
			end },
			{ 1.4, function()
				-- l'infusore segue chi ci e' dentro, poi si ferma e avvisa
				local e2 = S.enemy(u, 55)
				local q = e2 and S.ground(G.pos(e2))
				if q and (q - st.g).Magnitude < 12 then
					local g0 = st.g
					S.anim(0.1, function(a)
						st.g = g0:Lerp(q, a)
					end)
					P = q
				end
				S.warn(P, 4.2, 0.6, c)
			end },
			{ 2.0, function()
				S.anim(0.15, function(a)
					st.gap = 3.6 * S.ease.out(a)
				end)
				S.show("confetti", P + UP * 3, { c = cL, c2 = c, n = 14 })
				for i = 1, 3 do
					local cube = S.part({ size = Vector3.new(1, 1, 1), color = ICE, mat = "Ice", transp = 0.3, life = 1 })
					local a = i * 2.1
					S.fly(cube, P + UP * 2.5, P + Vector3.new(math.cos(a), 0, math.sin(a)) * 5 + UP * 0.5, 0.6, 3, nil, 1)
				end
				if u.alive then
					S.say(P + UP * 6, "PRONTO!", cL, 0.7)
					S.hit(u, P, 4.2, 8 * k, { knock = 26, up = 16, fx = item.fx, bag = bag })
				end
			end },
			{ 2.4, function()
				S.anim(0.5, function(a)
					st.y = 2.5 + 16 * a * a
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
			G.after(0.15, function()
				infuse(ps, item)
			end, "te")
		end,
	}
end
