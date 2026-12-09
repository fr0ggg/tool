-- PUNTO ESCLAMATIVO (stella P, strike): il "!" gigante che cade dal cielo resta. In piu' accanto al nemico
-- se ne pianta un secondo, la sola stanga... senza il punto sotto: si guarda in giro, "MI MANCA IL PUNTO!".
-- Da lontano arriva rotolando il PUNTO, una pallona che corre lungo la riga accesa e travolge il nemico come
-- un birillo, "TOC-TOC-TOC!". Poi fa un saltello e si incastra al suo posto sotto la stanga: "ORA SI'!", il
-- "!" intero lampeggia e urla un'onda di punti esclamativi che stordisce chi e' nel cerchio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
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
				local L = 3.9
				local Q = P + side * 4.5 + d * 1.5
				local R = P - side * 15
				local stop = P + side * 2.4
				local bar = S.part({ size = Vector3.new(1.8, 6, 1.8), color = cR, life = L })
				local dot = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cK, life = L })
				local lane = S.part({ size = Vector3.new(2.6, 0.1, (stop - R).Magnitude), color = c, neon = true, transp = 1, cf = S.face((R + stop) / 2 + UP * 0.08, side), life = L })
				local st = { y = 30, look = 0, lift = 0, dot = R + UP * 1.1, roll = 0, flash = 0 }
				S.loop(function(dt, t)
					if not bar.Parent then
						return false
					end
					bar.CFrame = CFrame.new(Q + UP * (4.2 + st.y + st.lift)) * CFrame.Angles(0, math.sin(t * 6) * st.look, 0.12 * math.sin(t * 6) * st.look)
					dot.CFrame = CFrame.new(st.dot) * CFrame.Angles(0, 0, -st.roll)
					if st.flash > 0 then
						local on = math.floor(t * 12) % 2 == 0
						bar.Color = on and Color3.new(1, 1, 1) or cR
					end
					return S.alive(rec)
				end, L)
				-- la stanga cade e si pianta
				S.anim(0.3, function(a)
					st.y = 30 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = Q, r = 2.5 })
					st.look = 0.5
					S.say(Q + UP * 9, "MI MANCA IL PUNTO!", cR, 0.8)
				end)
				local seen = {}
				S.seq({
					{ 0.55, function()
						lane.Transparency = 0.55
						S.warn(P, 2.6, 0.7, c)
						S.say(R + UP * 3, "ARRIVO!", cK, 0.5)
					end },
					{ 1.25, function()
						lane.Transparency = 1
						local from = st.dot
						local to = stop + UP * 1.1
						local prev = from
						S.anim(0.45, function(a)
							st.dot = from:Lerp(to, a)
							st.roll = a * 12
							if u.alive then
								S.sweep(u, prev, st.dot, 2, 7 * k, { knock = 16, up = 6, fx = item.fx, bag = rec }, seen)
							end
							prev = st.dot
						end, function()
							S.show("label", P + UP * 5, { tx = "TOC-TOC-TOC!", c = cK, size = 1 })
						end)
					end },
					{ 1.8, function()
						st.look = 0
						local from = st.dot
						local to = Q + UP * 1.1
						S.anim(0.35, function(a)
							st.dot = from:Lerp(to, a) + UP * (3 * 4 * a * (1 - a))
							st.lift = 2.2 * a
						end, function()
							S.say(Q + UP * 10, "ORA SI'!", cR, 0.6)
							st.flash = 1
							S.warn(Q, 6, 0.6, c)
						end)
					end },
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("glyphs", Q + UP * 5, { tx = "!!!", c = cR, mode = "burst", n = 10 })
						S.show("ring", Q + UP * 1, { c = cR, r = 6 })
						S.show("label", Q + UP * 11, { tx = "!!!", c = cR, size = 1.5 })
						S.shake(Q, 0.5)
						S.hit(u, Q, 6, 5 * k, { stun = 0.9, knock = 14, fx = item.fx, bag = rec })
					end },
					{ 3.3, function()
						S.fade(bar, 0.4)
						S.fade(dot, 0.4)
					end },
				})
			end, "punto_esclamativo")
		end,
	}
end
