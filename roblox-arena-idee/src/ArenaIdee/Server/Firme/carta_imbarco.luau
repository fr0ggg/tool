-- CARTA D'IMBARCO (stella P, shoot): le carte d'imbarco che trovano da sole il passeggero restano. Al
-- primo tiro e poi ogni cinque una CARTA D'IMBARCO GIGANTE plana e si stende per terra sotto il nemico. Un
-- lettore rosso la scorre col suo raggio, "BIP... BIP..." (la carta e' l'avviso), e "BIIIP!": le righe nere
-- del CODICE A BARRE saltano su dal foglio come sbarre e lo chiudono in mezzo, "POSTO 0Z: NON VALIDO!".
-- Poi le sbarre cadono di piatto tutte insieme come tessere del domino: "IMBARCO RIFIUTATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 248, 255)
	local SKY = Color3.fromRGB(60, 140, 230)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local RED = Color3.fromRGB(255, 40, 40)
	local BARS = { -4, -3.2, -2.7, -1.6, -0.6, 0.1, 1.1, 1.8, 2.9, 3.8 }

	local function gate(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		w.cartaT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or SKY
		local c = G.fxColor(item.fx, RED)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local F = S.face(P + UP * 0.1, d)
		local card = S.part({ size = Vector3.new(10, 0.15, 5), color = cW, life = L })
		local head = S.part({ size = Vector3.new(10, 0.2, 1.2), color = cB, life = L })
		local laser = S.part({ size = Vector3.new(0.25, 0.25, 5.4), color = RED, neon = true, transp = 1, life = L })
		local bars = {}
		for i = 1, #BARS do
			bars[i] = S.part({ size = Vector3.new((i % 3 == 0) and 0.6 or 0.35, 1, 3.4), color = BLACK, life = L })
		end
		local st = { h = 0.05, tip = 0, scan = -5, on = false }
		S.loop(function(dt, t)
			if not (card.Parent and u.alive) then
				return false
			end
			if not st.on then
				return true
			end
			card.CFrame = F
			head.CFrame = F * CFrame.new(0, 0.03, -2.3)
			laser.CFrame = F * CFrame.new(st.scan, 0.4, 0)
			for i = 1, #BARS do
				local b = bars[i]
				local wdt = b.Size.X
				b.Size = Vector3.new(wdt, st.h, 3.4)
				-- cardine sul bordo destro della sbarra: cade di lato come un domino
				b.CFrame = F * CFrame.new(BARS[i] + wdt / 2, 0, 0.4) * CFrame.Angles(0, 0, -st.tip) * CFrame.new(-wdt / 2, st.h / 2, 0)
			end
			return true
		end, L)
		-- la carta plana dal tiratore al nemico
		local from = G.pos(u) + UP * 5
		S.fly(card, from, P + UP * 0.1, 0.45, 6, function()
			st.on = true
			S.fx("thud", { pos = P, r = 3 })
		end, 1)
		S.fly(head, from, P + UP * 0.1, 0.45, 6, nil, 1)
		S.say(from, "CARTA D'IMBARCO!", cB, 0.6)
		S.warn(P, 4.2, 1.2, c)
		S.seq({
			{ 0.5, function()
				laser.Transparency = 0
				S.show("label", P + UP * 7, { tx = "BIP...", c = RED, size = 0.6 })
				S.anim(0.75, function(a)
					st.scan = -5 + 10 * a
				end)
			end },
			{ 0.9, function()
				S.show("label", P + UP * 8, { tx = "BIP...", c = RED, size = 0.7 })
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				laser.Transparency = 1
				S.anim(0.15, function(a)
					st.h = 0.05 + 5.5 * S.ease.back(a)
				end)
				S.show("label", P + UP * 9, { tx = "BIIIP!", c = RED, size = 1.1 })
				S.say(P + UP * 7, "POSTO 0Z: NON VALIDO!", cB, 1)
				S.hit(u, P, 4.2, 5 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = bag })
				S.warn(P, 5.5, 1.0, Color3.fromRGB(255, 120, 40))
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					st.tip = (math.pi / 2) * a * a
				end, function()
					S.show("label", P + UP * 6, { tx = "IMBARCO RIFIUTATO!", c = c, size = 1.2 })
					S.show("props", P + UP * 1, { mode = "cube", c = BLACK, n = 6, size = 0.5 })
					S.shake(P, 0.6)
					S.hit(u, P, 5.5, 8 * k, { knock = 26, up = 8, fx = item.fx, bag = bag })
				end)
			end },
			{ 3.0, function()
				S.fade(card, 0.3)
				S.fade(head, 0.3)
				for i = 1, #bars do
					S.fade(bars[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.cartaT or 0) then
				return
			end
			gate(ps, item, w)
		end,
	}
end
