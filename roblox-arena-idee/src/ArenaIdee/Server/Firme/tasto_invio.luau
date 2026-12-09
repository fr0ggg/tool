-- TASTO INVIO (stella O, strike): il tastone che cade sul nemico resta. In piu' sopra di lui compare il
-- vero tasto INVIO gigante, quello a forma di L, e qualcuno che ha fretta comincia a pigiarlo sempre piu'
-- forte e veloce: "INVIO.", "INVIO..", "INVIOOO!!!" (ogni pigiata ha il suo cerchio). All'ultima il tasto
-- resta giu' incastrato, trema ("SI E' INCASTRATO!") e poi salta via come un tappo: "PLOP!", lanciando
-- in aria il nemico tra una pioggia di letterine.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CAP = Color3.fromRGB(225, 225, 230)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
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
				local T = 3.4
				-- la L: un pezzo alto e stretto e un piede largo in basso
				local tall = S.part({ size = Vector3.new(3.4, 1.6, 6.4), color = cK, life = T })
				local foot = S.part({ size = Vector3.new(6.6, 1.6, 3.2), color = cK, life = T })
				local arrow = S.part({ size = Vector3.new(0.5, 0.3, 2.6), color = cT, life = T })
				local st = { h = 14, shake = 0, spin = 0, done = false }
				S.loop(function(dt, t)
					if st.done or not (tall.Parent and S.alive(rec)) then
						return false
					end
					local jig = Vector3.new(math.sin(t * 60), 0, math.cos(t * 55)) * st.shake
					local base = S.face(P + UP * st.h + jig, d) * CFrame.Angles(st.spin, 0, st.spin * 0.5)
					tall.CFrame = base * CFrame.new(1.6, 0, -1.6)
					foot.CFrame = base * CFrame.new(0, 0, 1.6)
					arrow.CFrame = base * CFrame.new(0, 0.95, 1.6) * CFrame.Angles(0, math.pi / 2, 0)
					return true
				end, T)
				S.anim(0.3, function(a)
					st.h = 14 - 8 * S.ease.out(a)
				end)
				S.say(P + UP * 9, "INVIO.", cK, 0.6)
				local presses = { { 0.7, 0.6, "INVIO.", 3, 0.9 }, { 1.25, 0.55, "INVIO..", 3, 1.1 }, { 1.8, 0.55, "INVIOOO!!!", 4, 1.4 } }
				for i = 1, #presses do
					local pr = presses[i]
					S.seq({
						{ pr[1] - pr[2], function()
							if S.alive(rec) then
								S.warn(P, 4, pr[2], c)
							end
						end },
						{ pr[1], function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.anim(0.08, function(a)
								st.h = 6 - 5 * a
							end, function()
								if i < #presses then
									S.anim(0.25, function(a)
										st.h = 1 + 5 * S.ease.out(a)
									end)
								end
							end)
							S.show("label", P + UP * (6 + i), { tx = pr[3], c = cK, size = pr[5] })
							S.fx("thud", { pos = P, r = 4 })
							S.hit(u, P, 4, pr[4] * k, { knock = 4, fx = item.fx, bag = rec })
						end },
					})
				end
				S.seq({
					{ 2.0, function()
						if not S.alive(rec) then
							return
						end
						st.shake = 0.25
						S.say(P + UP * 5, "SI E' INCASTRATO!", cK, 0.7)
						S.warn(P, 4.5, 0.65, c)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shake = 0
						S.show("label", P + UP * 7, { tx = "PLOP!", c = cK, size = 1.3 })
						S.show("glyphs", P + UP * 2, { tx = "ABCXYZ", c = cT, n = 12 })
						S.hit(u, P, 4.5, 6 * k, { knock = 6, up = 22, fx = item.fx, bag = rec })
						S.anim(0.6, function(a)
							st.h = 1 + 18 * a - 6 * a * a
							st.spin = a * 8
						end, function()
							st.done = true
							S.fade(tall, 0.2)
							S.fade(foot, 0.2)
							S.fade(arrow, 0.2)
						end)
					end },
				})
			end, "tasto invio")
		end,
	}
end
