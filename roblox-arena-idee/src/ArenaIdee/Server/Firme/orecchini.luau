-- ORECCHINI (stella L, throw): i cerchi che rotolano restano. In piu' un ORECCHINO A CERCHIO gigante d'oro,
-- con la sua pietrina, arriva rotolando dritto verso il nemico (il cerchio a terra e' l'avviso) e lo
-- raccoglie dentro di se': "DENTRO!". Ora lui e' chiuso nell'orecchino come in una RUOTA DA CRICETO: il cerchio
-- gira sul posto sempre piu' forte, "GIRA GIRA!", e lui ci ruzzola dentro tutto confuso. Alla fine
-- l'orecchino da' uno scatto in avanti e lo scodella fuori: "FUORI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(245, 200, 70)
	local NS = 12
	local R = 3.6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GOLD
			local c = G.fxColor(item.fx, cG)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local T = 3.4
				local segs = {}
				local len = 2 * math.pi * R / NS + 0.35
				for i = 1, NS do
					segs[i] = S.part({ size = Vector3.new(0.7, 0.7, len), color = cG, mat = "Metal", life = T })
				end
				local gem = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = item.colors[2] or Color3.fromRGB(255, 80, 120), neon = true, life = T })
				local st = { x = -12, spin = 0, w = 6, hop = 0, tilt = 0 }
				S.loop(function(dt, t)
					if not (segs[1].Parent and S.alive(rec)) then
						return false
					end
					st.spin = st.spin + st.w * dt
					local C = P + d * st.x + UP * (R + 0.35 + st.hop)
					-- il cerchio sta in piedi nel piano verticale che contiene d
					for i = 1, NS do
						local b = -st.spin + i * 2 * math.pi / NS
						local q = C + (d * math.cos(b) + UP * math.sin(b)) * R
						local tg = UP * math.cos(b) - d * math.sin(b)
						segs[i].CFrame = CFrame.lookAt(q, q + tg, side)
					end
					local g = C + (d * math.cos(-st.spin) + UP * math.sin(-st.spin)) * (R - 0.6)
					gem.CFrame = CFrame.new(g)
					return true
				end, T)
				S.warn(P, R, 1, c)
				S.say(P + UP * (R * 2 + 2), "ARRIVO ROTOLANDO!", cG, 0.7)
				S.anim(0.8, function(a)
					st.x = -12 * (1 - a)
				end)
				S.seq({
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * (R * 2 + 1), { tx = "DENTRO!", c = cG, size = 1.2 })
						local _, list = S.hit(u, P, R, 4 * k, { knock = 0, stun = 1.4, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "confuse", 2, 1, u)
						end
						S.anim(1.1, function(a)
							st.w = 6 + 18 * a
							st.hop = math.abs(math.sin(a * math.pi * 6)) * 0.3
						end)
						S.say(P + UP * (R * 2 + 3), "GIRA GIRA!", cG, 0.8)
						S.show("glyphs", P + UP * 2, { tx = "@", c = cG, n = 4, mode = "swirl" })
					end },
					{ 1.55, function()
						if S.alive(rec) and u.alive then
							S.hit(u, P, R, 2 * k, { knock = 0, fx = item.fx, bag = rec })
						end
						S.warn(P + d * 2, R + 0.8, 0.6, c)
					end },
					{ 2.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local x0 = st.x
						S.anim(0.25, function(a)
							st.x = x0 + 5 * S.ease.out(a)
						end)
						S.show("label", P + d * 3 + UP * 5, { tx = "FUORI!", c = c, size = 1.3 })
						S.show("ring", P + UP * 0.5, { c = cG, r = R + 1 })
						S.hit(u, P + d * 1, R + 0.8, 6 * k, { knock = 22, up = 10, fx = item.fx, bag = rec })
					end },
					{ 2.5, function()
						local x0 = st.x
						S.anim(0.6, function(a)
							st.x = x0 + 10 * a
						end)
						for i = 1, NS do
							S.fade(segs[i], 0.6)
						end
						S.fade(gem, 0.6)
					end },
				})
			end, "orecchini")
		end,
	}
end
