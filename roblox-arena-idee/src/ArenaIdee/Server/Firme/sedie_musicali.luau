-- GIOCO DELLE SEDIE (stella R, strike): stop alla musica e le sedie piovono dal cielo, come sempre. In piu'
-- attorno al nemico spuntano quattro sedie colorate che ballano in girotondo a tempo di musica, "LA LA
-- LA!", tra le note che volano. Poi: "STOP ALLA MUSICA!". Le sedie si bloccano, si girano... e tutte e
-- quattro corrono all'indietro per sedersi nello STESSO posto, proprio dove sta lui (il cerchio avvisa):
-- "CRASH!", un mucchio di sedie. Alla fine rimbalzano via da tutte le parti: "OCCUPATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(220, 60, 60), Color3.fromRGB(60, 110, 220), Color3.fromRGB(245, 200, 50) }
	local NOTE = Color3.fromRGB(255, 255, 255)
	local N = 4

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or COLS[1], item.colors[2] or COLS[2], item.colors[3] or COLS[3], item.colors[1] or COLS[1] }
			local c = G.fxColor(item.fx, cols[3])
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.6
				local chairs = {}
				for i = 1, N do
					chairs[i] = S.prop("chair", "chair", { cols[i], Color3.fromRGB(120, 85, 55) }, 3.2)
					S.remove(chairs[i], L)
				end
				local st = { ang = 0, speed = 1.8, r = 5.5, hop = 1, turn = 0, on = true }
				S.loop(function(dt, t)
					if not (st.on and chairs[1].Parent) then
						return false
					end
					st.ang = st.ang + st.speed * dt
					for i = 1, N do
						local a = st.ang + i * math.pi * 2 / N
						local out = Vector3.new(math.cos(a), 0, math.sin(a))
						local tang = Vector3.new(-out.Z, 0, out.X)
						local face = tang:Lerp(out, st.turn)
						local hop = math.abs(math.sin(t * 8 + i)) * 0.8 * st.hop
						if chairs[i].Parent then
							S.place(chairs[i], S.face(P + out * st.r + UP * hop, face) * CFrame.Angles(0, 0, math.sin(t * 8 + i) * 0.15 * st.hop))
						end
					end
					return S.alive(rec)
				end, L)
				S.say(P + UP * 8, "LA LA LA!", cols[2], 0.9)
				S.show("glyphs", P + UP * 4, { tx = "♪♫", c = NOTE, n = 8, mode = "orbit", r = 5 })
				S.seq({
					{ 0.85, function()
						st.speed = 0
						st.hop = 0
						S.show("label", P + UP * 9, { tx = "STOP ALLA MUSICA!", c = cols[1], size = 1.1 })
						S.warn(P, 3.4, 0.85, c)
						S.anim(0.25, function(a)
							st.turn = a
						end)
					end },
					{ 1.35, function()
						S.anim(0.3, function(a)
							st.r = 5.5 - 4.6 * a * a
						end)
					end },
					{ 1.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "CRASH!", c = cols[3], size = 1.4 })
						S.fx("thud", { pos = P, r = 3.4 })
						S.shake(P, 0.8)
						S.hit(u, P, 3.4, 9 * k, { knock = 4, up = 6, stun = 1.1, fx = item.fx, bag = rec })
					end },
					{ 2.0, function()
						st.on = false
						S.say(P + UP * 7, "OCCUPATO!", cols[2], 0.8)
						for i = 1, N do
							local m = chairs[i]
							if m.Parent then
								local a = st.ang + i * math.pi * 2 / N
								local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 9)
								S.fly(m, S.cf(m).Position, to, 0.6, 5, function()
									S.fade(m, 0.5)
								end, 1)
							end
						end
					end },
				})
			end, "sedie_musicali")
		end,
	}
end
