-- ANTENNE DA INSETTO (stella S, buff): le antenne che sentono arrivare i colpi e li rimandano indietro restano.
-- In piu' le tue due antennine a perline fanno da BACCHETTE DEL RABDOMANTE: si allungano verso il nemico, si
-- piegano giu' e tremano sempre di piu' sopra il punto giusto, "TIC... TIC... TIC!", "QUI SOTTO!" (il cerchio
-- e' l'avviso). Da terra sotto di lui spunta uno ZAMPILLO d'acqua che lo spara in alto: "TROVATA L'ACQUA!", e
-- quando l'acqua ricade fa un bello "SPLASH!" tutto attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local RED = Color3.fromRGB(220, 50, 50)
	local WATER = Color3.fromRGB(90, 180, 255)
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
		local cW = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local L = 3.4
		local beads = { {}, {} }
		for j = 1, 2 do
			for i = 1, N do
				local big = (i == N)
				local s = big and 0.85 or 0.42
				beads[j][i] = { p = S.part({ shape = "Ball", size = Vector3.new(s, s, s), color = big and cT or cA, life = L }), pos = G.pos(u) + UP * 2 }
			end
		end
		-- mode: "ascolto" (sulla testa), "cerca" (allungate verso il punto), "casa"; shiver: quanto tremano
		local st = { mode = "ascolto", shiver = 0, reach = 0 }
		local function target(j, i, t)
			local sj = (j == 1) and -1 or 1
			local me = G.pos(u)
			local d = G.flatDir(me, P)
			local side = Vector3.new(-d.Z, 0, d.X)
			local B = me + UP * 2.4 + side * sj * 0.35
			local a = i / N
			if st.mode == "cerca" then
				local T = P + UP * (1.2 + (1 - st.reach) * 4) + side * sj * 0.7
				local M = (B + T) / 2 + UP * 5
				local q = (1 - a) * (1 - a) * B + 2 * (1 - a) * a * M + a * a * T
				return q + side * math.sin(t * 40 + j * 2) * st.shiver * a
			end
			local wig = math.sin(t * 8 + i * 0.7 + j) * 0.18 * a
			return B + (side * sj * 0.5 + UP) * a * 2.6 + side * wig
		end
		S.loop(function(dt, t)
			if not beads[1][1].p.Parent then
				return false
			end
			local rate = math.min(1, dt * 12)
			for j = 1, 2 do
				for i = 1, N do
					local b = beads[j][i]
					b.pos = b.pos:Lerp(target(j, i, t), rate)
					b.p.CFrame = CFrame.new(b.pos)
				end
			end
			return u.alive
		end, L)
		S.say(u.model, "SENTO QUALCOSA...", cT, 0.5)
		S.show("glyphs", G.pos(u) + UP * 4, { tx = "?", c = cT, n = 3 })
		local col
		S.seq({
			{ 0.35, function()
				st.mode = "cerca"
				S.anim(0.6, function(a)
					st.reach = a
					st.shiver = a * 0.5
				end)
				S.warn(P, 3.4, 1.15, cW)
			end },
			{ 0.6, function()
				S.show("label", P + UP * 5, { tx = "TIC...", c = cT, size = 0.6 })
			end },
			{ 0.9, function()
				S.show("label", P + UP * 5.6, { tx = "TIC... TIC!", c = cT, size = 0.8 })
				S.fx("thud", { pos = P, r = 2 })
			end },
			{ 1.15, function()
				S.say(u.model, "QUI SOTTO!", cT, 0.6)
				S.show("props", P + UP * 0.5, { mode = "ball", c = cW, n = 4, r = 1.5, size = 0.3 })
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				st.mode = "casa"
				col = S.part({ shape = "Cylinder", size = Vector3.new(1, 2.6, 2.6), color = cW, transp = 0.25, life = 1.6 })
				S.anim(0.25, function(a)
					local h = 1 + 13 * S.ease.out(a)
					if col.Parent then
						col.Size = Vector3.new(h, 2.6, 2.6)
						col.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end)
				S.show("label", P + UP * 9, { tx = "TROVATA L'ACQUA!", c = cW, size = 1.2 })
				S.fx("geyser", { c = cW, pos = P, r = 3 })
				S.hit(u, P, 3.4, 8 * k, { knock = 4, up = 32, fx = item.fx, bag = bag })
				S.warn(P, 6, 0.75, cW)
			end },
			{ 2.25, function()
				if col and col.Parent then
					S.fade(col, 0.3)
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 4, { tx = "SPLASH!", c = cW, size = 1.1 })
				S.show("props", P + UP * 6, { mode = "ball", c = cW, n = 12, r = 6, size = 0.4 })
				S.show("ring", P + UP * 0.3, { c = cW, r = 6 })
				S.hit(u, P, 6, 4 * k, { knock = 10, slow = 1.2, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				for j = 1, 2 do
					for i = 1, N do
						S.fade(beads[j][i].p, 0.3)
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
			G.after(0.2, function()
				go(ps, item)
			end, "antenne")
		end,
	}
end
