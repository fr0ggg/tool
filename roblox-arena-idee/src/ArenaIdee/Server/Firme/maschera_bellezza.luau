-- MASCHERA DI BELLEZZA (stella S, transform): la maschera d'argilla si indurisce e diventi una statua, come
-- sempre. In piu' sopra il nemico parte il conto della POSA, "DIECI MINUTI DI POSA!", e da due lati arrivano
-- rotolando come ruote due FETTE DI CETRIOLO giganti. Si girano di piatto e si chiudono su di lui come due
-- piatti della banda, "CIAC!" (il cerchio avvisa), e lo tengono fermo a rinfrescarsi. Poi il timer suona,
-- "DRIIIN! POSA FINITA!": le fette si staccano con uno "SPLOK!" e uno sbuffo d'argilla verde lo fa volare via lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLESH = Color3.fromRGB(205, 235, 160)
	local RIND = Color3.fromRGB(60, 130, 55)
	local SEED = Color3.fromRGB(245, 250, 225)
	local CLAY = Color3.fromRGB(150, 190, 120)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or FLESH
		local c = G.fxColor(item.fx, cF)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local sl = {}
		for i = 1, 2 do
			local s = { rind = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 5.4, 5.4), color = RIND, life = L }) }
			s.flesh = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 4.8, 4.8), color = cF, life = L })
			s.seeds = {}
			for j = 1, 3 do
				s.seeds[j] = S.part({ size = Vector3.new(0.7, 0.35, 0.6), color = SEED, life = L })
			end
			sl[i] = s
		end
		-- off = distanza dal nemico, turn = 0 ruota che rotola / 1 di piatto verso di lui, roll = giro, fall = caduta
		local st = { off = 15, turn = 0, roll = 0, spin = 9, fall = 0, wob = 0 }
		S.loop(function(dt, t)
			if not sl[1].rind.Parent then
				return false
			end
			st.roll = st.roll + st.spin * dt
			for i = 1, 2 do
				local sg = (i == 1) and 1 or -1
				local ctr = P + side * sg * st.off + UP * (2.7 - st.fall * 2.4)
				local cf = CFrame.lookAt(ctr, ctr + d) * CFrame.Angles(0, (1 - st.turn) * math.pi / 2, st.fall * sg * math.pi / 2)
				cf = cf * CFrame.Angles(st.roll * sg + math.sin(t * 30) * st.wob, 0, 0)
				sl[i].rind.CFrame = cf
				sl[i].flesh.CFrame = cf
				for j = 1, 3 do
					local a = j * math.pi * 2 / 3
					sl[i].seeds[j].CFrame = cf * CFrame.new(0, math.cos(a) * 1.1, math.sin(a) * 1.1) * CFrame.Angles(a, 0, 0)
				end
			end
			return u.alive
		end, L)
		S.say(P + UP * 7, "DIECI MINUTI DI POSA!", cF, 0.9)
		S.show("count", P + UP * 6, { n = 3, tx = "DRIIIN!", c = cF, c2 = RIND, dur = 3.33 })
		S.warn(P, 3.4, 1.35, c)
		S.anim(1.0, function(a)
			st.off = 15 - 11.8 * S.ease.out(a)
			st.spin = 9 * (1 - a)
		end)
		S.seq({
			{ 1.0, function()
				S.anim(0.25, function(a)
					st.turn = S.ease.back(a)
				end)
			end },
			{ 1.35, function()
				S.anim(0.1, function(a)
					st.off = 3.2 - 2.0 * a
				end, function()
					if not u.alive then
						return
					end
					st.wob = 0.06
					S.show("label", P + UP * 6, { tx = "CIAC!", c = cF, size = 1.1 })
					S.shake(P, 0.4)
					S.hit(u, P, 3.4, 7 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = bag })
				end)
			end },
			{ 1.8, function()
				S.say(P + UP * 5, "CHE FRESCHEZZA...", RIND, 0.6)
				S.warn(P, 5, 0.75, CLAY)
			end },
			{ 2.55, function()
				if not u.alive then
					return
				end
				st.wob = 0
				S.say(P + UP * 7, "POSA FINITA!", cF, 0.6)
				S.show("label", P + UP * 4, { tx = "SPLOK!", c = RIND, size = 1.2 })
				S.show("smoke", P + UP * 2, { c = CLAY, c2 = cF, n = 12, r = 4 })
				S.anim(0.25, function(a)
					st.off = 1.2 + 6 * S.ease.out(a)
				end)
				S.hit(u, P, 5, 6 * k, { knock = 20, up = 12, slow = 2, fx = item.fx, bag = bag })
			end },
			{ 2.8, function()
				S.anim(0.3, function(a)
					st.fall = S.ease.bounce(a)
				end)
			end },
			{ 3.05, function()
				for i = 1, 2 do
					S.fade(sl[i].rind, 0.2)
					S.fade(sl[i].flesh, 0.2)
					for j = 1, 3 do
						S.fade(sl[i].seeds[j], 0.2)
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
			G.after(0.15, function()
				go(ps, item)
			end, "maschera bellezza")
		end,
	}
end
