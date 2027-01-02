-- MECCANISMO A OROLOGERIA (stella S, aura): il tic tac rallenta i nemici e accelera te, come sempre. In
-- piu' per terra attorno al nemico si srotola la MOLLA A SPIRALE d'oro che sta nel cuore di ogni orologio,
-- e sopra di lui gira la sua chiavetta. "CRIC... CRIC... CRIC...": a ogni giro di chiave la spirale si
-- stringe attorno a lui (il cerchio e' l'avviso) e lo tiene fermo. Poi la chiavetta scappa via, "TLIC!",
-- e la molla si srotola tutta in un colpo, "SDRAAANG!", sbalzandolo lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 190, 60)
	local BRONZE = Color3.fromRGB(170, 110, 50)
	local N = 16

	local function spring(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cB = item.colors[2] or BRONZE
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local L = 2.9
		local segs = {}
		for i = 1, N do
			segs[i] = S.part({ size = Vector3.new(0.5, 0.3, 1), color = cG, mat = "Metal", life = L })
		end
		local stem = S.part({ size = Vector3.new(0.35, 1.6, 0.35), color = cB, mat = "Metal", life = L })
		local bow = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2, 2), color = cB, mat = "Metal", life = L })
		local st = { R = 8.5, turns = 1.4, rot = 0, key = 0, keyOn = true, lift = 0 }
		local function pt(s)
			local r = 0.9 + (st.R - 0.9) * s
			local a = s * st.turns * 2 * math.pi + st.rot
			return P + Vector3.new(math.cos(a) * r, 0.25 + st.lift * s, math.sin(a) * r)
		end
		S.loop(function(dt, t)
			if not (segs[1].Parent and u.alive) then
				return false
			end
			local prev = pt(0)
			for i = 1, N do
				local nx = pt(i / N)
				local ln = (nx - prev).Magnitude
				if ln > 0.05 then
					segs[i].Size = Vector3.new(0.5, 0.3, ln + 0.25)
					segs[i].CFrame = CFrame.lookAt((prev + nx) / 2, nx)
				end
				prev = nx
			end
			if st.keyOn then
				local K = P + UP * 6.5
				local cf = CFrame.new(K) * CFrame.Angles(0, st.key, 0)
				stem.CFrame = cf * CFrame.new(0, -0.8, 0)
				bow.CFrame = cf * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, L)
		S.show("sparkle", P + UP, { c = cG, n = 8 })
		S.warn(P, 7, 1.0, c)
		local crics = { { 0.3, 6.6, 2 }, { 0.65, 4.8, 2.6 }, { 1.0, 3.2, 3.2 } }
		for n = 1, 3 do
			local cr = crics[n]
			G.after(cr[1], function()
				if not u.alive then
					return
				end
				local R0, T0, K0 = st.R, st.turns, st.key
				S.anim(0.2, function(a)
					st.R = R0 + (cr[2] - R0) * a
					st.turns = T0 + (cr[3] - T0) * a
					st.rot = st.rot + 0.08
					st.key = K0 + a * math.pi / 2
				end)
				S.show("label", P + UP * (8 + n * 0.4), { tx = "CRIC...", c = cB, size = 0.8 + n * 0.1 })
				if n == 2 then
					S.hit(u, P, 6, 2 * k, { knock = -14, slow = 1.5, fx = item.fx, bag = bag })
				elseif n == 3 then
					S.hit(u, P, 4.5, 3 * k, { knock = -6, stun = 1.2, fx = item.fx, bag = bag })
				end
			end, "meccanismo_orologeria cric")
		end
		S.seq({
			{ 1.25, function()
				S.warn(P, 6.5, 0.85, c)
			end },
			{ 1.55, function()
				st.keyOn = false
				S.say(P + UP * 7, "TLIC!", cB, 0.5)
				S.fly(stem, stem.Position, P + Vector3.new(6, 9, 4), 0.5, 3, function()
					S.fade(stem, 0.2)
				end)
				S.fly(bow, bow.Position, P + Vector3.new(6, 10, 4), 0.5, 3, function()
					S.fade(bow, 0.2)
				end, 2)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SDRAAANG!", c = cG, size = 1.5 })
				S.shake(P, 0.6)
				S.fx("nova", { c = cG, pos = P + UP, r = 7 })
				S.hit(u, P, 6.5, 9 * k, { knock = 45, up = 14, fx = item.fx, bag = bag })
				S.anim(0.3, function(a)
					st.R = 3.2 + 9 * S.ease.out(a)
					st.turns = 3.2 - 2.4 * a
					st.rot = st.rot + 0.5
					st.lift = 3 * a
				end, function()
					for i = 1, N do
						S.fade(segs[i], 0.25)
					end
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
				spring(ps, item)
			end, "meccanismo_orologeria")
		end,
	}
end
