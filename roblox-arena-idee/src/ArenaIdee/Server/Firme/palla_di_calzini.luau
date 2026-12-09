-- PALLA DI CALZINI (stella N, throw): i calzini arrotolati che rimbalzano e stordiscono partono come sempre.
-- In piu' parte una PALLA GIGANTE di calzini che si srotola in volo come uno yo-yo: tu tieni in mano la
-- punta e il calzino lunghissimo a righe si allunga fino al nemico (cerchio d'avviso), "BONK!". Poi
-- l'elastico del polsino si tende sulla corsia accesa e TOING!, la palla torna da te trascinandoselo dietro:
-- "TORNA QUI!". Arrivata in mano si riarrotola tutta: "ARROTOLATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.fromRGB(245, 245, 245)
			local c2 = Color3.fromRGB(230, 70, 80)
			local c = G.fxColor(item.fx, Color3.fromRGB(120, 180, 255))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local L = 3.4
				local ball = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = c1, mat = "Fabric", life = L })
				local stripe = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.5, 2.5), color = c2, mat = "Fabric", life = L })
				local strand = S.part({ size = Vector3.new(0.6, 0.6, 1), color = c1, mat = "Fabric", life = L, transp = 1 })
				local st = { pos = G.pos(u) + UP * 1.5, spin = 0, sz = 1 }
				local function hand()
					return (u.alive and u.root) and (G.pos(u) + UP * 1.5) or st.pos
				end
				S.loop(function(dt)
					if not (ball.Parent and S.alive(rec)) then
						return false
					end
					st.spin = st.spin + dt * 12
					local s = 2.4 * st.sz
					ball.Size = Vector3.new(s, s, s)
					ball.CFrame = CFrame.new(st.pos) * CFrame.Angles(st.spin, 0, 0)
					stripe.Size = Vector3.new(0.6, s + 0.1, s + 0.1)
					stripe.CFrame = ball.CFrame
					local h = hand()
					local len = (st.pos - h).Magnitude
					if len > 1.5 then
						strand.Transparency = 0
						strand.Size = Vector3.new(0.6, 0.6, len)
						strand.CFrame = CFrame.lookAt((st.pos + h) / 2, st.pos)
					else
						strand.Transparency = 1
					end
					return true
				end, L)
				S.say(u.model, "SROTOLA!", c2, 0.7)
				S.warn(P, 3.5, 0.75, c)
				local from = st.pos
				local to = P + UP * 1.8
				S.anim(0.7, function(a)
					st.pos = from:Lerp(to, a) + UP * (6 * 4 * a * (1 - a))
					st.sz = 1 - 0.35 * a
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 5, { tx = "BONK!", c = c2, size = 1.2 })
					S.hit(u, P, 3.5, 6 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = rec })
					-- corsia di ritorno accesa: l'avviso dell'elastico
					local O = S.ground(hand())
					local len = (P - O).Magnitude
					if len > 1 then
						S.part({ size = Vector3.new(3, 0.1, len), color = c, neon = true, transp = 0.5, life = 0.65, cf = CFrame.lookAt((P + O) / 2 + UP * 0.08, O + UP * 0.08) })
					end
					S.say(st.pos + UP * 2, "...TOING?", c2, 0.5)
				end)
				G.after(1.55, function()
					if not (S.alive(rec) and u.alive and ball.Parent) then
						return
					end
					S.say(u.model, "TORNA QUI!", c2, 0.7)
					local seen = {}
					local a0 = st.pos
					local last = a0
					S.anim(0.45, function(a)
						local p = a0:Lerp(hand(), S.ease.inOut(a))
						st.pos = p
						st.sz = 0.65 + 0.35 * a
						local hits = S.sweep(u, last, p, 2.2, 5 * k, { knock = 6, fx = item.fx, bag = rec }, seen)
						for i = 1, #hits do
							local dv = hand() - G.pos(hits[i])
							G.pull(hits[i], Vector3.new(dv.X, 0, dv.Z) * 0.35)
							S.show("label", G.pos(hits[i]) + UP * 4, { tx = "TOING!", c = c, size = 1 })
						end
						last = p
					end, function()
						S.show("label", hand() + UP * 4, { tx = "ARROTOLATO!", c = c1, size = 0.9 })
						S.show("props", hand(), { mode = "ball", c = c1, c2 = c2, n = 6, size = 0.4 })
						S.fade(ball, 0.2)
						S.fade(stripe, 0.2)
						S.remove(strand)
					end)
				end, "palla_di_calzini ritorno")
			end, "palla_di_calzini")
		end,
	}
end
