-- LANCIA ANTINCENDIO (stella Q, melee): la manichetta che frusta tutto attorno a getti d'acqua resta. Al primo
-- colpo e poi ogni quattro punti la lancia in alto: parte una colonna d'acqua con in cima un pallone a spicchi
-- che sta in EQUILIBRIO sul getto, come nelle fontane. Poi pieghi il getto verso il nemico (cerchio d'avviso) e
-- il pallone ci scivola sopra fino a lui: "SPLOSH!". Rimbalza, il getto lo rilancia in alto... e "SPLASH!":
-- ricade insieme a una cascata d'acqua che lo sbalza in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(90, 190, 245)
	local BALLC = Color3.fromRGB(255, 80, 70)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local SEGS = 7

	local function fountain(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 30)
		if not e then
			return
		end
		w.lbT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cW = G.fxColor(item.fx, WATER)
		local cB = item.colors[1] or BALLC
		local c = cW
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3
		local segs = {}
		for i = 1, SEGS do
			segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.9, 0.9), color = cW, neon = true, transp = 0.35, life = L })
		end
		local ball = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cB, life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2.65, 2.65), color = WHITE, life = L })
		local st = { h = 0, s = 0, P = nil, bounce = 0, spin = 0 }
		local function F0()
			return S.ground(G.pos(u) + d * 2.5)
		end
		-- punto q (0..1) del getto: colonna dritta (s=0) o arco verso il nemico (s=1)
		local function at(q)
			local f = F0()
			local vert = f + UP * (st.h * q)
			if not st.P then
				return vert
			end
			local arc = f:Lerp(st.P, q) + UP * (9 * q * (1 - q) + 1.2 * (1 - q))
			return vert:Lerp(arc, st.s)
		end
		S.loop(function(dt, t)
			if not ball.Parent then
				return false
			end
			for i = 1, SEGS do
				local a = at((i - 1) / SEGS)
				local b = at(i / SEGS)
				local mid = (a + b) / 2
				local len = math.max(0.1, (b - a).Magnitude)
				local dirv = (b - a).Magnitude > 0.01 and (b - a).Unit or UP
				segs[i].Size = Vector3.new(len, 0.9 + math.sin(t * 25 + i) * 0.12, 0.9)
				segs[i].CFrame = CFrame.lookAt(mid, mid + dirv) * CFrame.Angles(0, math.pi / 2, 0)
			end
			st.spin = st.spin + dt * 6
			local p = at(1) + UP * (1.4 + st.bounce + math.sin(t * 9) * 0.2)
			local cf = CFrame.new(p) * CFrame.Angles(st.spin, st.spin * 0.6, 0)
			ball.CFrame = cf
			band.CFrame = cf
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.h = 7 * S.ease.back(a)
		end)
		S.say(ball, "IN EQUILIBRIO!", cB, 0.7)
		G.after(0.55, function()
			if not (u.alive and e.alive) then
				return
			end
			-- mira bloccata: il getto si piega verso il nemico
			st.P = S.ground(G.pos(e))
			local P = st.P
			S.warn(P, 3.5, 0.8, c)
			S.anim(0.75, function(a)
				st.s = S.ease.inOut(a)
			end)
			S.seq({
				{ 0.8, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "SPLOSH!", c = cW, size = 1.2 })
					S.fx("geyser", { c = cW, pos = P, r = 3 })
					S.hit(u, P, 3.5, 5 * k, { knock = 6, slow = 1, fx = item.fx, bag = bag })
					S.warn(P, 4, 0.75, c)
					S.anim(0.7, function(a)
						st.bounce = math.sin(a * math.pi) * 8
					end)
				end },
				{ 1.55, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "SPLASH!", c = cB, size = 1.4 })
					S.show("props", P + UP * 2, { c = cW, n = 10, mode = "ball" })
					S.fx("geyser", { c = cW, pos = P, r = 4 })
					S.hit(u, P, 4, 5 * k, { knock = 10, up = 18, fx = item.fx, bag = bag })
					S.anim(0.35, function(a)
						st.h = 7 * (1 - a)
						st.s = 1 - a
					end, function()
						S.fade(ball, 0.25)
						S.fade(band, 0.25)
						for i = 1, SEGS do
							S.fade(segs[i], 0.25)
						end
					end)
				end },
			})
		end, "lancia_antincendio")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.lbT or 0) then
				return
			end
			fountain(ps, item, w)
		end,
	}
end
