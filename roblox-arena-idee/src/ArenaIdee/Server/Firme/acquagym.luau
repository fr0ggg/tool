-- ACQUAGYM (stella P, aura): chi ti sta vicino arranca come in piscina, come sempre. In piu' attorno al
-- nemico si allarga una pozza azzurra (l'avviso) e spuntano quattro tubi di gommapiuma colorati che fanno
-- ginnastica a tempo: "UNO!" quelli di destra si piegano e gli danno una tubata morbida, "DUE!" quelli di
-- sinistra. Poi "E BRACCIA SU!": tutti e quattro si allungano verso il cielo, ondeggiano... e giu' insieme
-- nella pozza: "SPLASH!", un'onda lo butta in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 200, 230)
	local COLS = {
		Color3.fromRGB(255, 90, 140),
		Color3.fromRGB(255, 200, 40),
		Color3.fromRGB(110, 220, 90),
		Color3.fromRGB(160, 110, 255),
	}
	local SEGS = 4

	local function gym(ps, item)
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
		local cW = item.colors[1] or WATER
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = cW, transp = 0.35, mat = "Glass", life = L })
		local nd = {}
		for i = 1, 4 do
			-- 1 e 2 a destra, 3 e 4 a sinistra (visti da chi lancia)
			local sx = (i <= 2) and 1 or -1
			local sz = (i % 2 == 0) and 1 or -1
			local base = P + side * sx * 3.2 + d * sz * 3.2
			local segs = {}
			for j = 1, SEGS do
				segs[j] = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.9, 0.9), color = COLS[i], life = L })
			end
			nd[i] = { base = base, cdir = G.flatDir(base, P), segs = segs, bend = 0, len = 0 }
		end
		local st = { pool = 0 }
		S.loop(function(dt, t)
			if not pool.Parent then
				return false
			end
			local r = 0.5 + 9.5 * st.pool
			pool.Size = Vector3.new(0.2, r, r)
			pool.CFrame = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 4 do
				local x = nd[i]
				local p = x.base
				local sl = 1.7 * x.len
				for j = 1, SEGS do
					local phi = (j - 0.5) / SEGS * (x.bend + math.sin(t * 5 + i) * 0.12)
					local dirv = UP * math.cos(phi) + x.cdir * math.sin(phi)
					local mid = p + dirv * sl / 2
					x.segs[j].Size = Vector3.new(math.max(0.1, sl), 0.9, 0.9)
					x.segs[j].CFrame = CFrame.lookAt(mid, mid + dirv) * CFrame.Angles(0, math.pi / 2, 0)
					p = p + dirv * sl
				end
			end
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.pool = S.ease.out(a)
		end)
		for i = 1, 4 do
			G.after(0.15 + i * 0.05, function()
				S.anim(0.3, function(a)
					nd[i].len = S.ease.back(a)
				end)
			end)
		end
		S.say(P + UP * 7, "UNO, DUE... ACQUAGYM!", cW, 0.8)
		S.warn(P, 3.5, 0.85, c)
		local function chop(a1, a2, word, col)
			S.anim(0.18, function(a)
				nd[a1].bend = 2 * a
				nd[a2].bend = 2 * a
			end, function()
				if u.alive then
					S.show("label", P + UP * 6, { tx = word, c = col, size = 1.2 })
					S.show("ring", P + UP * 0.3, { c = cW, r = 3.5 })
					S.hit(u, P, 3.5, 4 * k, { knock = 6, slow = 1.5, fx = item.fx, bag = bag })
				end
				S.anim(0.3, function(a)
					nd[a1].bend = 2 * (1 - a)
					nd[a2].bend = 2 * (1 - a)
				end)
			end)
		end
		S.seq({
			{ 1.05, function()
				chop(1, 2, "UNO!", COLS[1])
				S.warn(P, 3.5, 0.75, c)
			end },
			{ 1.8, function()
				chop(3, 4, "DUE!", COLS[3])
			end },
			{ 2.15, function()
				S.say(P + UP * 9, "E BRACCIA SU!", COLS[2], 0.8)
				S.warn(P, 4.5, 0.85, c)
				S.anim(0.5, function(a)
					for i = 1, 4 do
						nd[i].len = 1 + 0.4 * S.ease.out(a)
						nd[i].bend = -0.3 * a
					end
				end)
			end },
			{ 2.8, function()
				S.anim(0.2, function(a)
					for i = 1, 4 do
						nd[i].bend = -0.3 + 2.1 * a
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "SPLASH!", c = cW, size = 1.5 })
					S.fx("geyser", { c = cW, pos = P, r = 4 })
					S.hit(u, P, 4.5, 8 * k, { knock = 12, up = 22, slow = 2, fx = item.fx, bag = bag })
				end)
			end },
			{ 3.35, function()
				S.fade(pool, 0.4)
				for i = 1, 4 do
					for j = 1, SEGS do
						S.fade(nd[i].segs[j], 0.4)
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
				gym(ps, item)
			end, "acquagym")
		end,
	}
end
