-- STIVALI DI GOMMA (stella Q, aura): il salto a piedi uniti nella pozzanghera che schizza tutti resta. In
-- piu' la tua pozzanghera e' COLLEGATA a un'altra che si apre sotto il nemico: "BLUB BLUB...", una gobba
-- d'acqua corre sotto terra fino a lui (la striscia e il cerchio sono l'avviso) e dalla sua pozzanghera
-- schizza su una colonna d'acqua: "SPLASH!". Ricade tutta, "CIAF!", e nella pozza resta a galleggiare
-- una barchetta di carta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(90, 170, 240)
	local GREEN = Color3.fromRGB(60, 150, 60)
	local PAPER = Color3.fromRGB(250, 250, 245)

	local function puddles(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local c = G.fxColor(item.fx, WATER)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.4
		local FLAT = CFrame.Angles(0, 0, math.pi / 2)
		local myPool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.1, 0.1), color = c, transp = 0.25, mat = "Glass", life = L })
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.1, 0.1), color = c, transp = 0.25, mat = "Glass", life = L })
		local bump = S.part({ shape = "Ball", size = Vector3.new(2.4, 1.6, 2.4), color = c, transp = 0.3, mat = "Glass", life = 1.4, cf = CFrame.new(O + UP * -1) })
		local col = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3, 3), color = c, transp = 0.2, mat = "Glass", life = L })
		local boat = S.part({ shape = "Wedge", size = Vector3.new(0.9, 0.9, 1.8), color = PAPER, transp = 1, life = L })
		local st = { r1 = 0, r2 = 0, h = 0 }
		S.loop(function(dt, t)
			if not pool.Parent then
				return false
			end
			myPool.Size = Vector3.new(0.12, st.r1, st.r1)
			myPool.CFrame = CFrame.new(O + UP * 0.08) * FLAT
			pool.Size = Vector3.new(0.12, st.r2, st.r2)
			pool.CFrame = CFrame.new(P + UP * 0.08) * FLAT
			col.Size = Vector3.new(math.max(0.1, st.h), 3, 3)
			col.CFrame = CFrame.new(P + UP * (st.h / 2)) * FLAT
			boat.CFrame = S.face(P + UP * (0.5 + 0.15 * math.sin(t * 5)), d) * CFrame.Angles(0, t * 0.8, 0.1 * math.sin(t * 3))
			return true
		end, L)
		S.anim(0.3, function(a)
			st.r1 = 6 * a
			st.r2 = 7 * a
		end)
		S.say(u.model, "POZZANGHERE COLLEGATE!", cG, 0.7)
		S.part({ size = Vector3.new(2.5, 0.06, (P - O).Magnitude), color = c, neon = true, transp = 0.6, life = 1.2, cf = S.face(O:Lerp(P, 0.5) + UP * 0.08, d) })
		S.warn(P, 3.5, 1.2, c)
		S.anim(1.1, function(a)
			if bump.Parent then
				bump.CFrame = CFrame.new(O:Lerp(P, a) + UP * (-0.2 + 0.25 * math.sin(a * 30)))
			end
		end)
		S.show("glyphs", O:Lerp(P, 0.5) + UP * 2, { tx = "BLUB", c = c, n = 3 })
		S.seq({
			{ 1.2, function()
				S.fade(bump, 0.1)
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.h = 9 * S.ease.out(a)
				end)
				S.show("label", P + UP * 8, { tx = "SPLASH!", c = c, size = 1.4 })
				S.fx("geyser", { c = c, pos = P, r = 3.5 })
				S.hit(u, P, 3.5, 8 * k, { knock = 4, up = 22, fx = item.fx, bag = bag })
				S.warn(P, 4.5, 0.8, c)
			end },
			{ 1.7, function()
				S.anim(0.3, function(a)
					st.h = 9 * (1 - a)
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 4, { tx = "CIAF!", c = c, size = 1 })
				S.show("ring", P + UP * 0.2, { c = c, r = 4.5, n = 2 })
				S.hit(u, P, 4.5, 4 * k, { knock = 12, slow = 1.2, fx = item.fx, bag = bag })
				boat.Transparency = 0
				S.say(P + UP * 3, "BARCHETTA!", PAPER, 0.8)
			end },
			{ 3.0, function()
				S.fade(myPool, 0.3)
				S.fade(pool, 0.3)
				S.fade(boat, 0.3)
				S.fade(col, 0.2)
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
				puddles(ps, item)
			end, "stivali_di_gomma")
		end,
	}
end
