-- FORNAIO (stella R, melee): le baguettate dure come un bastone restano. Al primo colpo e poi ogni quarto,
-- attorno al nemico spuntano da terra tre lunghi FILONI di pasta morbida che gli girano intorno come
-- serpentelli: "TRECCIA!". Si intrecciano salendo a spirale (il cerchio e' l'avviso) e lo legano stretto.
-- Il fornaio da' l'ultimo tocco, "SPENNELLATA!", e la treccia diventa dorata e lucida... poi si scioglie di
-- colpo come una molla: "TOING!", e lo lancia in aria in una pioggia di semini di sesamo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(245, 225, 185)
	local GOLD = Color3.fromRGB(215, 150, 60)
	local SESAME = Color3.fromRGB(250, 240, 210)
	local NB = 5

	local function braid(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		w.trecciaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[1] or DOUGH
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local L = 2.8
		local strands = {}
		for i = 1, 3 do
			strands[i] = {}
			for j = 1, NB do
				strands[i][j] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cD, life = L, cf = CFrame.new(P - UP * 5) })
			end
		end
		-- h = quanto e' cresciuta, r = raggio, gold = doratura, spring = scatto finale
		local st = { h = 0, r = 3.2, gold = 0, spring = 0 }
		S.loop(function(dt, t)
			if not strands[1][1].Parent then
				return false
			end
			for i = 1, 3 do
				for j = 1, NB do
					local ph = i * math.pi * 2 / 3 + j * 0.95 + t * 3
					local rr = st.r + 0.5 * math.sin(j * 1.3 + i * 2.1) + st.spring * (2 + j)
					local y = 0.6 + (j - 1) * 1.0 * st.h + st.spring * j * 1.5
					local p = strands[i][j]
					p.CFrame = CFrame.new(P + Vector3.new(math.cos(ph) * rr, y, math.sin(ph) * rr))
					p.Color = cD:Lerp(GOLD, st.gold)
				end
			end
			return u.alive
		end, L)
		S.say(P + UP * 6, "TRECCIA!", cD, 0.8)
		S.warn(P, 3.2, 0.8, c)
		S.anim(0.8, function(a)
			st.h = S.ease.out(a)
			st.r = 3.2 - 1.6 * a
		end)
		S.seq({
			{ 0.8, function()
				if not (u.alive and e.alive) then
					return
				end
				S.hitOne(u, e, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				S.status(e, "glue", 1.1)
				S.show("label", P + UP * 6, { tx = "INTRECCIATO!", c = cD, size = 0.9 })
			end },
			{ 1.2, function()
				S.say(P + UP * 6.5, "SPENNELLATA!", GOLD, 0.6)
				S.show("sparkle", P + UP * 3, { c = GOLD, n = 8 })
				S.warn(P, 3.4, 0.65, c)
				S.anim(0.5, function(a)
					st.gold = a
				end)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TOING!", c = GOLD, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "ball", c = SESAME, n = 10, size = 0.25 })
				S.hit(u, P, 3.4, 8 * k, { knock = 8, up = 32, fx = item.fx, bag = bag })
				S.anim(0.35, function(a)
					st.spring = a
				end)
			end },
			{ 2.3, function()
				for i = 1, 3 do
					for j = 1, NB do
						S.fade(strands[i][j], 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.trecciaT or 0) then
				return
			end
			braid(ps, item, w)
		end,
	}
end
