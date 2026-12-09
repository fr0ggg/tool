-- TASTO INVIO (stella O, strike): il tastone che cade sul nemico resta. In piu' dietro di lui atterra il
-- tasto INVIO gigante, quello a forma di L, messo in piedi: sembra proprio una GAMBA con lo scarpone! Prima
-- un colpetto, "PALLEGGIO!", che lo fa saltellare. Poi la gamba-tasto si carica all'indietro ("CARICA...",
-- il cerchio avvisa) e tira il "CALCIO D'INVIO!": il nemico parte lontano come un pallone. Il tasto fa
-- l'inchino e sparisce: "PALLA AL CENTRO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CAP = Color3.fromRGB(225, 225, 230)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cK = item.colors[1] or CAP
			local cT = item.colors[2] or Color3.fromRGB(30, 30, 35)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 90, 60))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local T = 3.2
				-- la L in piedi: gamba alta e piede che punta verso il nemico
				local leg = S.part({ size = Vector3.new(2.6, 7, 2.6), color = cK, life = T })
				local foot = S.part({ size = Vector3.new(2.6, 2, 4.6), color = cK, life = T })
				local arrow = S.part({ size = Vector3.new(0.3, 0.5, 2.4), color = cT, life = T })
				local H = P - d * 1.2 + UP * 8.6
				local st = { ang = 0, drop = 20, bow = 0, done = false }
				S.loop(function()
					if st.done or not (leg.Parent and S.alive(rec)) then
						return false
					end
					local hip = S.face(H + UP * st.drop, d) * CFrame.Angles(st.ang, 0, 0) * CFrame.Angles(0, 0, st.bow)
					leg.CFrame = hip * CFrame.new(0, -3.5, 0)
					foot.CFrame = hip * CFrame.new(0, -7, -1)
					arrow.CFrame = hip * CFrame.new(1.35, -3.5, 0) * CFrame.Angles(0, math.pi / 2, 0)
					return true
				end, T)
				S.anim(0.3, function(a)
					st.drop = 20 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = P - d * 1.2, r = 3 })
				end)
				S.say(H + UP * 2, "PALLEGGIO?", cK, 0.6)
				S.warn(P, 3.5, 0.65, c)
				-- colpetto: palleggio
				S.seq({
					{ 0.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.1, function(a)
							st.ang = -0.4 + 0.7 * a
						end, function()
							S.anim(0.2, function(a)
								st.ang = 0.3 * (1 - a)
							end)
						end)
						S.show("label", P + UP * 5, { tx = "PALLEGGIO!", c = cK, size = 0.9 })
						S.hit(u, P - d * 2.5, 4.5, 3 * k, { knock = 3, up = 12, fx = item.fx, bag = rec })
					end },
					{ 0.95, function()
						if not S.alive(rec) then
							return
						end
						S.warn(P, 4, 0.7, c)
						S.say(H + UP * 2, "CARICA...", cK, 0.6)
						S.anim(0.55, function(a)
							st.ang = -1.3 * S.ease.out(a)
						end)
					end },
					{ 1.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.ang = -1.3 + 2.4 * a
						end)
						S.show("label", P + UP * 6, { tx = "CALCIO D'INVIO!", c = cK, size = 1.3 })
						S.fx("blast", { c = c, pos = P + UP, r = 3 })
						S.shake(P, 0.6)
						S.hit(u, P - d * 2.5, 4.8, 8 * k, { knock = 42, up = 14, fx = item.fx, bag = rec })
					end },
					{ 2.1, function()
						if not S.alive(rec) then
							return
						end
						S.say(H + UP * 2, "PALLA AL CENTRO!", cK, 0.6)
						S.anim(0.4, function(a)
							st.ang = 1.1 * (1 - a)
							st.bow = 0.5 * math.sin(a * math.pi)
						end, function()
							st.done = true
							S.fade(leg, 0.3)
							S.fade(foot, 0.3)
							S.fade(arrow, 0.3)
						end)
					end },
				})
			end, "tasto invio")
		end,
	}
end
