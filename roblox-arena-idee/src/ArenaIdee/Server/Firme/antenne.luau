-- ANTENNE DA INSETTO (stella S, buff): le antenne che sentono arrivare i colpi e li rimandano indietro restano.
-- In piu' le tue due antennine a perline si mettono IN ASCOLTO, poi si allungano lunghissime fino al nemico e
-- gli tastano la testa, "TIC! TIC!", come fanno gli insetti per conoscersi. "HO SENTITO TUTTO!": gli si
-- avvolgono intorno a spirale come due nastri (il cerchio e' l'avviso) e lo stringono. Poi tornano indietro di
-- scatto, srotolandosi: il nemico gira come una TROTTOLA e resta tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local RED = Color3.fromRGB(220, 50, 50)
	local N = 8

	local function go(ps, item)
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
		local cA = item.colors[1] or BLACK
		local cT = item.colors[2] or RED
		local c = G.fxColor(item.fx, cT)
		local P = S.ground(G.pos(e))
		local L = 3.6
		local beads = { {}, {} }
		for j = 1, 2 do
			for i = 1, N do
				local big = (i == N)
				local s = big and 0.85 or 0.42
				local p = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = big and cT or cA, life = L })
				beads[j][i] = { p = p, pos = G.pos(u) + UP * 2 }
			end
		end
		-- mode: "ascolto", "tasta", "spirale", "trottola", "casa"; tap = colpetto, spin = giro della spirale
		local st = { mode = "ascolto", tap = 0, spin = 0, wide = 0 }
		local function target(j, i, t)
			local sj = (j == 1) and -1 or 1
			local me = G.pos(u)
			local d = G.flatDir(me, P)
			local side = Vector3.new(-d.Z, 0, d.X)
			local B = me + UP * 2.4 + side * sj * 0.35
			local a = i / N
			if st.mode == "tasta" then
				local T = P + UP * (5.4 - st.tap) + side * sj * 0.6
				local M = (B + T) / 2 + UP * 4
				return (1 - a) * (1 - a) * B + 2 * (1 - a) * a * M + a * a * T
			elseif st.mode == "spirale" or st.mode == "trottola" then
				local an = i * 1.1 + j * math.pi + st.spin
				local r = 1.7 + st.wide
				return P + Vector3.new(math.cos(an) * r, 1 + i * 0.55 + j * 0.25, math.sin(an) * r)
			end
			local wig = math.sin(t * 8 + i * 0.7 + j) * 0.18 * a
			return B + (side * sj * 0.5 + UP) * a * 2.6 + side * wig
		end
		S.loop(function(dt, t)
			if not beads[1][1].p.Parent then
				return false
			end
			local rate = math.min(1, dt * 14)
			for j = 1, 2 do
				for i = 1, N do
					local b = beads[j][i]
					b.pos = b.pos:Lerp(target(j, i, t), rate)
					b.p.CFrame = CFrame.new(b.pos)
				end
			end
			return u.alive
		end, L)
		S.say(u.model, "ANTENNE IN ASCOLTO...", cT, 0.5)
		S.show("glyphs", G.pos(u) + UP * 4, { tx = "?", c = cT, n = 3 })
		local function tap(at)
			G.after(at, function()
				S.anim(0.18, function(a)
					st.tap = math.sin(a * math.pi) * 0.9
				end)
				S.show("label", P + UP * 6.5, { tx = "TIC!", c = cT, size = 0.7 })
			end, "antenne tic")
		end
		S.seq({
			{ 0.5, function()
				st.mode = "tasta"
			end },
			{ 0.9, function()
				S.warn(P, 3.2, 1.3, c)
			end },
			{ 1.9, function()
				st.mode = "spirale"
				S.say(u.model, "HO SENTITO TUTTO!", cT, 0.7)
				S.anim(0.3, function(a)
					st.spin = a * 2
				end)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "STRETTO STRETTO!", c = cA, size = 0.8 })
				S.hit(u, P, 3.2, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = bag })
				S.warn(P, 3.6, 0.6, c)
			end },
			{ 2.8, function()
				st.mode = "trottola"
				S.anim(0.4, function(a)
					st.spin = 2 + a * 14
					st.wide = a * 2.5
				end, function()
					st.mode = "casa"
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TROTTOLA!", c = cT, size = 1.2 })
				S.show("ring", P + UP * 1, { c = cT, n = 2, r = 4 })
				S.hit(u, P, 3.6, 7 * k, { knock = 12, up = 6, fx = item.fx, bag = bag })
				if e.alive then
					S.status(e, "confuse", 1.5)
				end
			end },
			{ 3.3, function()
				for j = 1, 2 do
					for i = 1, N do
						S.fade(beads[j][i].p, 0.25)
					end
				end
			end },
		})
		tap(1.2)
		tap(1.5)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "antenne")
		end,
	}
end
