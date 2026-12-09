-- BOLLA TEMPORALE (stella L, aura): la bolla dove il tempo va piano resta. In piu' una bolla dorata si
-- chiude attorno al nemico e sopra di lui compare una campana d'oro: cade, "DONG!" (il cerchio e'
-- l'avviso). Poi la bolla sfarfalla, "<< RIAVVOLGI", e la campana risale al contrario... e ricade:
-- "REPLAY!", "DONG!". Ancora indietro, e la terza volta al rallentatore: "D-O-O-O-N-G!", piu' forte di
-- tutte. Alla fine la bolla scoppia: "PLOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 200, 70)
	local SKY = Color3.fromRGB(150, 220, 255)

	local function bubble(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local c = G.fxColor(item.fx, item.colors[2] or SKY)
		G.after(0.2, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or S.front(u, 14))
			local L = 3.6
			local ball = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = c, transp = 0.75, mat = "Glass", life = L, cf = CFrame.new(P + UP * 2) })
			S.anim(0.3, function(a)
				local g = 0.5 + 8.5 * S.ease.back(a)
				ball.Size = Vector3.new(g, g, g)
			end)
			S.say(P + UP * 7, "TEMPO LENTO...", c, 0.7)
			local bell = S.prop("bell", "bell", { cG, cG }, 2.4)
			S.remove(bell, L)
			local hi, lo = P + UP * 11, P + UP * 1.4
			S.place(bell, CFrame.new(hi))
			-- tre cadute: tempo d'inizio, durata, danno, testo
			local drops = {
				{ 0.3, 0.45, 4, "DONG!" },
				{ 1.3, 0.35, 4, "REPLAY! DONG!" },
				{ 2.15, 0.8, 7, "D-O-O-O-N-G!" },
			}
			for n = 1, 3 do
				local dr = drops[n]
				G.after(dr[1] - 0.25, function()
					if u.alive then
						S.warn(P, 3, 0.25 + dr[2] + 0.05, cG)
					end
				end, "bolla_temporale")
				G.after(dr[1], function()
					if not (u.alive and bell.Parent) then
						return
					end
					S.fly(bell, hi, lo, dr[2], 0, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = dr[4], c = cG, size = 0.8 + n * 0.2 })
						S.show("ring", P + UP, { c = cG, r = 3 + n, dur = 0.3 })
						if n < 3 then
							S.hit(u, P, 3, dr[3] * k, { knock = 4, slow = 1.5, fx = item.fx, bag = bag })
							-- riavvolgi: la campana risale al contrario
							G.after(0.2, function()
								if not bell.Parent then
									return
								end
								S.show("label", P + UP * 8, { tx = "<< RIAVVOLGI", c = c, size = 0.8 })
								S.show("glitch", ball, { c = c })
								S.fly(bell, lo, hi, 0.3, 0)
							end, "bolla_temporale")
						else
							S.shake(P, 0.6)
							S.hit(u, P, 3.5, dr[3] * k, { knock = 20, up = 12, stun = 0.5, fx = item.fx, bag = bag })
							G.after(0.3, function()
								S.fade(bell, 0.3)
								if ball.Parent then
									S.show("label", P + UP * 5, { tx = "PLOP!", c = c, size = 1 })
									S.show("sparkle", P + UP * 2, { c = c, c2 = cG, n = 10 })
									S.remove(ball)
								end
							end, "bolla_temporale")
						end
					end)
				end, "bolla_temporale")
			end
		end, "bolla_temporale")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			bubble(ps, item)
		end,
	}
end
