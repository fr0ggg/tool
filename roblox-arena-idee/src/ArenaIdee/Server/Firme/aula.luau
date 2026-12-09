-- AULA (stella P, build): la classe che chiude dentro i nemici resta. In piu' parte la lezione in cerchio:
-- sei banchi arrivano scivolando da tutte le parti, "SCRIIIC!", e si mettono in cerchio attorno al nemico
-- (il cerchio di banchi e' l'avviso): "BANCHI IN CERCHIO!". Poi "TUTTI AL CENTRO!": i banchi scivolano
-- dentro e si stringono su di lui, "TUNF!". Al "INTERVALLO!" schizzano via saltellando tra le palline di carta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TOP = Color3.fromRGB(205, 165, 110)
	local GREEN = Color3.fromRGB(90, 160, 90)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[3] or GREEN
			local cT = item.colors[1] or TOP
			local c = G.fxColor(item.fx, cA)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.5
				local desks = {}
				for i = 1, N do
					desks[i] = {
						top = S.part({ size = Vector3.new(2.8, 0.3, 1.8), color = cT, mat = "Wood", life = L }),
						panel = S.part({ size = Vector3.new(2.8, 1.6, 0.25), color = cA, life = L }),
					}
				end
				local st = { r = 18, hop = 0, spin = 0 }
				S.loop(function(dt, t)
					if not desks[1].top.Parent then
						return false
					end
					for i = 1, N do
						local an = i * math.pi * 2 / N + st.spin
						local o = Vector3.new(math.cos(an), 0, math.sin(an))
						local h = st.hop * math.abs(math.sin(t * 9 + i))
						local base = S.face(P + o * st.r + UP * (2.4 + h), -o)
						desks[i].top.CFrame = base
						desks[i].panel.CFrame = base * CFrame.new(0, -0.9, 0.85)
					end
					return true
				end, L)
				S.say(P + UP * 5, "SCRIIIC!", cT, 0.5)
				S.anim(0.6, function(a)
					st.r = 18 - 13.5 * S.ease.out(a)
					st.spin = (1 - a) * 1.5
				end, function()
					S.show("label", P + UP * 5, { tx = "BANCHI IN CERCHIO!", c = cA, size = 0.9 })
				end)
				S.warn(P, 4.5, 1.0, c)
				S.seq({
					{ 0.95, function()
						S.say(P + UP * 6, "TUTTI AL CENTRO!", cA, 0.5)
						S.anim(0.2, function(a)
							st.r = 4.5 - 2.6 * a
						end)
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 4, { tx = "TUNF!", c = cT, size = 1.2 })
						S.shake(P, 0.3)
						S.hit(u, P, 4.5, 7 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = rec })
						S.warn(P, 5, 0.6, c)
					end },
					{ 1.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "INTERVALLO!", c = cA, size = 1.3 })
						S.show("props", P + UP * 2, { mode = "ball", c = Color3.fromRGB(245, 245, 240), n = 10, size = 0.5 })
						st.hop = 1.5
						S.anim(0.5, function(a)
							st.r = 1.9 + 9 * S.ease.out(a)
						end)
						S.hit(u, P, 5, 5 * k, { knock = 35, up = 14, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						for i = 1, N do
							S.fade(desks[i].top, 0.4)
							S.fade(desks[i].panel, 0.4)
						end
					end },
				})
			end, "aula")
		end,
	}
end
