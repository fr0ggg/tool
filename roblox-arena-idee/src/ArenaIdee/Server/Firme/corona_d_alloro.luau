-- CORONA D'ALLORO (stella S, buff): tu e i compagni colpite piu' forte, come sempre. In piu' una seconda
-- corona d'alloro cresce grande come una ruota e parte per il suo GIRO D'ONORE: rotola tutta attorno al
-- nemico lasciando per terra una scia di foglie accese (l'avviso), "GIRO D'ONORE!", e il pubblico applaude.
-- Poi esce dalla pista, prende la rincorsa e gli passa dritta in mezzo: "TRAGUARDO!", e lo spazza via.
-- Alla fine si ferma in piedi su un podio che spunta da terra e le foglie volano come coriandoli: "VITTORIA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(60, 140, 60)
	local DARK = Color3.fromRGB(30, 90, 40)
	local GOLD = Color3.fromRGB(250, 200, 60)
	local NL = 10
	local RW = 2.6

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[2] or LEAF
		local cD = item.colors[1] or DARK
		local cG = item.colors[3] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.6
		local leaves = {}
		for i = 1, NL do
			leaves[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.9, 1.6), color = (i % 2 == 0) and cL or cD, life = L })
		end
		local bow = S.part({ size = Vector3.new(0.6, 1.4, 0.9), color = cG, neon = true, life = L })
		-- pos = punto a terra, dir = verso di rotolamento, roll = angolo della ruota, sc = grandezza
		local st = { pos = U + d * 2, dir = d, roll = 0, sc = 0.3, prev = nil }
		S.loop(function()
			if not bow.Parent then
				return false
			end
			if st.prev then
				st.roll = st.roll + (st.pos - st.prev).Magnitude / (RW * st.sc)
			end
			st.prev = st.pos
			local r = RW * st.sc
			local ctr = st.pos + UP * r
			for i = 1, NL do
				local a = st.roll + (i - 1) * math.pi * 2 / NL
				local off = st.dir * math.cos(a) + UP * math.sin(a)
				local tang = -st.dir * math.sin(a) + UP * math.cos(a)
				leaves[i].Size = Vector3.new(0.5, 0.9, 1.6) * math.max(0.4, st.sc)
				leaves[i].CFrame = CFrame.lookAt(ctr + off * r, ctr + off * r + tang)
			end
			bow.CFrame = CFrame.lookAt(ctr - st.dir * math.cos(st.roll) * r - UP * math.sin(st.roll) * r, ctr)
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.sc = 0.3 + 0.7 * S.ease.back(a)
		end)
		S.say(G.pos(u) + UP * 4, "GIRO D'ONORE!", cG, 0.8)
		local R0 = 7
		local start = st.pos
		local a0 = math.atan2((start - P).Z, (start - P).X)
		local trail = 0
		S.warn(P, 4.5, 1.6, c)
		S.anim(1.2, function(a)
			local ang = a0 + a * math.pi * 2
			local R = R0 - 1 * a
			local tgt = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
			if a < 0.2 then
				tgt = start:Lerp(tgt, a / 0.2)
			end
			local dv = G.flatDir(st.pos, tgt)
			if dv.Magnitude > 0.1 then
				st.dir = dv
			end
			st.pos = tgt
			if a * 8 > trail and trail < 8 then
				trail = trail + 1
				S.part({ shape = "Ball", size = Vector3.new(0.9, 0.2, 1.4), cf = S.face(tgt + UP * 0.1, st.dir), color = cL, neon = true, life = 1.4 })
			end
		end)
		S.seq({
			{ 0.7, function()
				S.show("confetti", P + UP * 6, { c = cL, c2 = cG, n = 6 })
			end },
			{ 1.2, function()
				local out = G.flatDir(P, st.pos)
				if out.Magnitude < 0.1 then
					out = -d
				end
				st.out = out
				S.warn(P, 3.5, 0.7, c)
				local from = st.pos
				local back = P + out * 10
				S.anim(0.4, function(a)
					st.pos = from:Lerp(back, S.ease.out(a))
					st.dir = -out
				end)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				local from = st.pos
				local to = P - st.out * 9
				local seen = {}
				local prev = from
				S.show("label", P + UP * 6, { tx = "TRAGUARDO!", c = cG, size = 1.3 })
				S.anim(0.4, function(a)
					local p = from:Lerp(to, a)
					st.pos = p
					st.dir = -st.out
					S.sweep(u, prev + UP * 2, p + UP * 2, 3, 10 * k, { knock = 30, up = 8, fx = item.fx, bag = bag }, seen)
					prev = p
				end)
				st.end_ = to
			end },
			{ 2.2, function()
				local E = st.end_ or st.pos
				local pod = S.part({ size = Vector3.new(4, 2, 4), cf = CFrame.new(E + UP * -1), color = cG, mat = "Metal", life = 1.4 })
				S.anim(0.3, function(a)
					pod.CFrame = CFrame.new(E + UP * (-1 + 2 * S.ease.out(a)))
					st.pos = E + UP * 2 * S.ease.out(a)
				end)
			end },
			{ 2.6, function()
				local E = st.end_ or st.pos
				S.say(E + UP * 8, "VITTORIA!", cG, 0.8)
				S.show("confetti", E + UP * 6, { c = cL, c2 = cD, n = 12 })
				S.show("sparkle", E + UP * 4, { c = cG, n = 8 })
			end },
			{ 3.1, function()
				for i = 1, NL do
					S.fade(leaves[i], 0.3)
				end
				S.fade(bow, 0.3)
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
			end, "corona d'alloro")
		end,
	}
end
