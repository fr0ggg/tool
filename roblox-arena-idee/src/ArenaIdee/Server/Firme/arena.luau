-- ARENA (stella J, costruzione): l'arena si chiude attorno al nemico come sempre. In piu' sugli spalti
-- spunta il PUBBLICO: una fila di tifosi colorati che fa la "OLAAA!" girando tutto intorno. Poi i tifosi
-- si scaldano e tirano pomodori al nemico, ognuno col suo cerchio a terra: "SPLAT!". Alla fine si alzano
-- tutti in piedi e pestano i piedi a tempo, "TUTTI IN PIEDI!": il cerchio al centro trema e l'arena
-- intera rimbalza, lanciando in aria chi c'e' in mezzo tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(225, 200, 150)
	local TOMATO = Color3.fromRGB(220, 50, 40)
	local SHIRTS = {
		Color3.fromRGB(240, 80, 80), Color3.fromRGB(80, 160, 240), Color3.fromRGB(250, 210, 60),
		Color3.fromRGB(110, 210, 110), Color3.fromRGB(200, 120, 230), Color3.fromRGB(250, 150, 60),
	}
	local N = 12

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or SAND)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 40)
				local P = S.ground(e and G.pos(e) or spot)
				S.base(u, item, { pos = P }, rec.ps)
				local R = 11
				local fans = {}
				for i = 1, N do
					fans[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = SHIRTS[(i - 1) % #SHIRTS + 1], life = 3.9 })
				end
				local st = { ola = true, stomp = 0 }
				S.loop(function(dt, t)
					if not (fans[1].Parent and S.alive(rec)) then
						return false
					end
					for i = 1, N do
						local a = (i / N) * math.pi * 2
						local jump
						if st.ola then
							jump = math.max(0, math.sin(t * 8 - a * 2)) ^ 4 * 2
						else
							jump = math.abs(math.sin(t * 10)) * st.stomp
						end
						fans[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a) * R, 4.5 + jump, math.sin(a) * R))
					end
					return t < 3.7
				end, 3.8)
				S.say(P + UP * 9, "OLAAA!", c, 0.8)
				-- i pomodori: mira bloccata quando si accende il cerchio
				for n = 1, 3 do
					G.after(0.7 + (n - 1) * 0.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local tgt = e and e.alive and S.ground(G.pos(e)) or P
						tgt = tgt + Vector3.new(math.random(-10, 10) / 10, 0, math.random(-10, 10) / 10)
						S.warn(tgt, 2.8, 0.6, TOMATO)
						local f = fans[(n * 4) % N + 1]
						local ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = TOMATO, life = 1 })
						S.fly(ball, f.Position, tgt + UP * 0.5, 0.6, 6, function()
							S.remove(ball)
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", tgt + UP * 4, { tx = "SPLAT!", c = TOMATO, size = 0.9 })
							S.show("props", tgt + UP, { c = TOMATO, n = 4, mode = "ball" })
							S.hit(u, tgt, 2.8, 4 * k, { knock = 4, slow = 1, fx = item.fx, bag = rec })
						end)
					end, "arena pomodoro")
				end
				-- tutti in piedi
				G.after(2.0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.ola = false
					st.stomp = 1.2
					S.say(P + UP * 9, "TUTTI IN PIEDI!", c, 0.9)
					S.warn(P, 7, 0.8, c)
					S.show("meter", P + UP * 8, { c = c, dur = 0.8 })
				end, "arena")
				G.after(2.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.stomp = 0
					S.shake(P, 1.2)
					S.fx("quake", { pos = P, r = 8 })
					S.show("confetti", P + UP * 6, { c = c, c2 = TOMATO, n = 20 })
					S.show("label", P + UP * 7, { tx = "OVAZIONE!", c = c, size = 1.4 })
					S.hit(u, P, 7, 7 * k, { knock = 10, up = 26, fx = item.fx, bag = rec })
				end, "arena")
				G.after(3.3, function()
					for i = 1, N do
						S.fade(fans[i], 0.4)
					end
				end, "arena")
			end, "arena")
		end,
	}
end
