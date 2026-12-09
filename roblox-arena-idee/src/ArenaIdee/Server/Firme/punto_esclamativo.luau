-- PUNTO ESCLAMATIVO (stella P, strike): il "!" gigante che cade dal cielo resta. In piu' accanto al nemico
-- se ne pianta un secondo, la sola stanga, che cerca il suo punto... e lo trova proprio sotto i piedi del
-- nemico: un dischetto nero per terra (e' l'avviso). "SEI SUL MIO PUNTO!": la stanga si arrabbia, scivola di
-- lato e lo spinge via, "SPOSTATI!". Il punto salta su al suo posto, "ORA SI'!", il "!" intero lampeggia e
-- urla un'onda di punti esclamativi che stordisce chi e' nel cerchio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or Color3.fromRGB(230, 40, 40)
			local cK = item.colors[2] or Color3.fromRGB(25, 25, 30)
			local c = G.fxColor(item.fx, cR)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				local Q = P - side * 4.5
				local bar = S.part({ size = Vector3.new(1.8, 6, 1.8), color = cR, life = L })
				local spotd = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3, 3), color = cK, life = L, cf = CFrame.new(P + UP * 0.06) * FLAT })
				local dot = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cK, transp = 1, life = L })
				-- bp: base della stanga; y: caduta; look: si guarda intorno; lift: alzata per far posto al punto
				local st = { bp = Q, y = 30, look = 0, lift = 0, flash = 0, dy = -1.2 }
				S.loop(function(dt, t)
					if not bar.Parent then
						return false
					end
					bar.CFrame = CFrame.new(st.bp + UP * (4.2 + st.y + st.lift)) * CFrame.Angles(0, math.sin(t * 8) * st.look, 0.15 * math.sin(t * 8) * st.look)
					dot.CFrame = CFrame.new(P + UP * st.dy)
					if st.flash > 0 then
						bar.Color = (math.floor(t * 12) % 2 == 0) and Color3.new(1, 1, 1) or cR
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = 30 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = Q, r = 2.5 })
					st.look = 0.5
					S.say(Q + UP * 9, "DOV'E' IL MIO PUNTO?", cR, 0.6)
				end)
				S.warn(P, 3, 1.15, c)
				local seen = {}
				S.seq({
					{ 0.7, function()
						st.look = 1
						S.show("bubble", Q + UP * 8, { tx = "SEI SUL MIO PUNTO!", c = cR })
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.look = 0
						S.say(P + UP * 7, "SPOSTATI!", cR, 0.5)
						local from = st.bp
						local prev = from + UP * 2
						S.anim(0.25, function(a)
							st.bp = from:Lerp(P, S.ease.out(a))
							local now = st.bp + UP * 2
							S.sweep(u, prev, now, 2.2, 7 * k, { knock = 28, fx = item.fx, bag = rec }, seen)
							prev = now
						end)
					end },
					{ 1.5, function()
						dot.Transparency = 0
						S.remove(spotd)
						S.anim(0.3, function(a)
							st.lift = 2.4 * S.ease.back(a)
							st.dy = -1.2 + 2.3 * S.ease.back(a)
						end, function()
							S.say(P + UP * 10, "ORA SI'!", cR, 0.6)
							st.flash = 1
							S.warn(P, 6, 0.6, c)
						end)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("glyphs", P + UP * 5, { tx = "!!!", c = cR, mode = "burst", n = 10 })
						S.show("ring", P + UP * 1, { c = cR, r = 6 })
						S.show("label", P + UP * 11, { tx = "!!!", c = cR, size = 1.5 })
						S.shake(P, 0.5)
						S.hit(u, P, 6, 5 * k, { stun = 0.9, knock = 14, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.fade(bar, 0.4)
						S.fade(dot, 0.4)
					end },
				})
			end, "punto_esclamativo")
		end,
	}
end
