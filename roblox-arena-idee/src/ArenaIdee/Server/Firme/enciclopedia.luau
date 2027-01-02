-- ENCICLOPEDIA (stella J, strike): l'enciclopedia che ti cade addosso resta. In piu' attorno al nemico
-- piovono uno dopo l'altro i volumi in ordine alfabetico, "A-B!", "C-D!", "E-F!"... e si piantano in
-- piedi in cerchio come una libreria senza scaffale (il cerchio in mezzo e' l'avviso). Per ultimo dal
-- cielo cala di piatto il volume piu' grosso di tutti, l'INDICE: "TONF!", e chi c'e' sotto resta
-- stordito. Poi tutti i volumi gli crollano addosso insieme: "PATAPUM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(230, 190, 70)
	local LETTERS = { "A-B!", "C-D!", "E-F!", "G-L!", "M-P!", "Q-Z!" }
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or Color3.fromRGB(30, 40, 110)
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, cG)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local R = 5
				local L = 3.4
				S.warn(P, 3.5, 1.5, c)
				local books = {}
				for i = 1, N do
					local a = i * math.pi * 2 / N
					local q = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R
					local face = CFrame.lookAt(q, P)
					local b = { q = q, face = face, tip = 0 }
					b.body = S.part({ size = Vector3.new(1.4, 5, 3.6), cf = face * CFrame.new(0, 30, 0), color = cB, mat = "Fabric", life = L })
					b.band = S.part({ size = Vector3.new(1.5, 0.5, 3.7), cf = face * CFrame.new(0, 30, 0), color = cG, mat = "Metal", life = L })
					books[i] = b
					G.after((i - 1) * 0.15, function()
						S.anim(0.25, function(t)
							b.y = 30 - 27.5 * t * t
						end, function()
							S.show("label", q + UP * 6, { tx = LETTERS[i], c = cG, size = 0.6 })
							S.fx("thud", { pos = q, r = 1.5 })
						end)
					end, "enciclopedia volume")
				end
				local idx = S.part({ size = Vector3.new(6, 1.6, 7.5), cf = CFrame.new(P + UP * 30), color = cB, mat = "Fabric", life = L })
				local idxBand = S.part({ size = Vector3.new(6.1, 1.7, 1), cf = CFrame.new(P + UP * 30), color = cG, mat = "Metal", life = L })
				local st = { iy = 30 }
				S.loop(function(dt, t)
					if not idx.Parent then
						return false
					end
					for i = 1, N do
						local b = books[i]
						if b.y and b.body.Parent then
							-- il volume ruota attorno al piede interno quando crolla verso il centro
							local cf = b.face * CFrame.new(0, b.y - 2.5, -1.8) * CFrame.Angles(-b.tip, 0, 0) * CFrame.new(0, 2.5, 1.8)
							b.body.CFrame = cf
							b.band.CFrame = cf * CFrame.new(0, 1.6, 0)
						end
					end
					idx.CFrame = CFrame.new(P + UP * st.iy) * CFrame.Angles(0, t * 0.6, 0)
					idxBand.CFrame = idx.CFrame * CFrame.new(0, 0, -2.6)
					return t < L - 0.1
				end, L)
				G.after(1.0, function()
					if S.alive(rec) and u.alive then
						S.hit(u, P, R, 2 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						S.say(idx, "INDICE", cG, 0.6)
					end
					S.anim(0.5, function(a)
						st.iy = 30 - 29 * a * a
					end)
				end, "enciclopedia indice")
				G.after(1.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 6, { tx = "TONF!", c = cG, size = 1.3 })
					S.shake(P, 0.7)
					S.fx("quake", { pos = P, r = 4, big = false })
					S.hit(u, P, 3.5, 10 * k, { knock = 6, stun = 1.2, fx = item.fx, bag = rec })
					S.warn(P, R, 0.6, cB)
				end, "enciclopedia tonf")
				G.after(2.1, function()
					S.anim(0.25, function(a)
						for i = 1, N do
							books[i].tip = a * 1.3
						end
					end)
					if S.alive(rec) and u.alive then
						S.show("label", P + UP * 7, { tx = "PATAPUM!", c = c, size = 1.2 })
						S.show("props", P + UP * 2, { c = Color3.fromRGB(250, 250, 240), n = 10, mode = "wedge" })
						S.hit(u, P, R, 5 * k, { knock = 24, up = 10, fx = item.fx, bag = rec })
					end
				end, "enciclopedia crollo")
				G.after(2.8, function()
					for i = 1, N do
						S.fade(books[i].body, 0.5)
						S.fade(books[i].band, 0.5)
					end
					S.fade(idx, 0.5)
					S.fade(idxBand, 0.5)
				end, "enciclopedia via")
			end, "enciclopedia")
		end,
	}
end
