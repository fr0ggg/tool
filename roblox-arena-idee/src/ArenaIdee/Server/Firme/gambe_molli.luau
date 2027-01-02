-- GAMBE MOLLI (stella O, trap): le pozze rosa che fanno tremare le gambe restano. In piu' sotto il nemico
-- spuntano due GAMBE DI SPAGHETTO giganti, rosa e molli, che lo tirano su come trampoli: "UH-OH...".
-- Ondeggiano a destra e a sinistra sempre di piu', le ginocchia fanno "GNE... GNE..." (il cerchio e'
-- l'avviso), finche' si piegano come pasta scotta: "SPLAF!", e lui crolla a terra tutto tremolante e lento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 190)
	local BERRY = Color3.fromRGB(220, 60, 110)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PINK
			local cB = item.colors[2] or BERRY
			local c = G.fxColor(item.fx, cB)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local me = G.pos(u)
				local P = S.ground(e and G.pos(e) or (me + dir * 14))
				local d = G.flatDir(me, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.8
				local legs = {}
				for j = 1, 2 do
					legs[j] = {}
					for i = 1, N do
						legs[j][i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = (i % 2 == 0) and cP or cB, mat = "SmoothPlastic", life = L })
					end
				end
				-- st.h = altezza delle gambe, st.amp = quanto ondeggiano, st.flop = quanto sono afflosciate
				local st = { h = 0, amp = 0, flop = 0, on = true }
				S.loop(function(dt, t)
					if not st.on then
						return false
					end
					for j = 1, 2 do
						local s = (j == 1) and -1 or 1
						for i = 1, N do
							local f = i / N
							local wob = math.sin(t * 7 + f * 2.5) * st.amp * f
							local out = s * (0.9 + st.flop * f * 3)
							local y = st.h * f * (1 - st.flop * 0.85)
							legs[j][i].CFrame = CFrame.new(P + side * (out + wob) + d * math.sin(t * 5 + j) * st.amp * 0.3 * f + UP * (0.5 + y))
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.h = 5 * S.ease.back(a)
				end)
				S.warn(P, 3.5, 0.6, c)
				S.say(P + UP * 9, "UH-OH...", cP, 0.7)
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P, 3.5, 3 * k, { knock = 0, up = 16, fx = item.fx, bag = rec })
						S.anim(1.4, function(a)
							st.amp = 0.4 + 1.6 * a
						end)
						S.warn(P, 5, 1.4, c)
						S.say(P + UP * 8, "GNE... GNE...", cB, 0.6)
					end },
					{ 1.3, function()
						S.show("glyphs", P + UP * 6, { tx = "~?", c = cP, n = 6, mode = "rise" })
						S.say(P + UP * 9, "NON REGGONO!", cP, 0.6)
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.3, function(a)
							st.flop = S.ease.out(a)
						end)
						S.show("label", P + UP * 6, { tx = "SPLAF!", c = cB, size = 1.3 })
						S.show("props", P + UP, { mode = "ball", c = cP, c2 = cB, n = 8 })
						S.shake(P, 1)
						S.hit(u, P, 5, 9 * k, { knock = 4, stun = 0.8, slow = 2, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.anim(0.6, function(a)
							st.amp = 2 * (1 - a)
						end)
						for j = 1, 2 do
							for i = 1, N do
								S.fade(legs[j][i], 0.8)
							end
						end
					end },
					{ 3.7, function()
						st.on = false
					end },
				})
			end, "gambe molli")
		end,
	}
end
