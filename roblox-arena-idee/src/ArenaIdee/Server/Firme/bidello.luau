-- BIDELLO (stella R, trap): il pavimento appena lavato su cui si scivola resta. In piu' il pallone dei ragazzi e'
-- rimasto incastrato lassu' sul cornicione, e il bidello, eroe della scuola, tira fuori la sua ASTA lunghissima
-- per aprire le finestre alte: "CI PENSO IO!". L'asta si allunga fino in cima, il gancio fa "CLIC!" e il pallone
-- ricade rimbalzando sul nemico tre volte (ogni rimbalzo ha il suo cerchio), sempre piu' forte: "BOING!".
-- Alla fine piovono coriandoli e i ragazzi applaudono: "EVVIVA IL BIDELLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEDGE = Color3.fromRGB(200, 190, 175)
	local POLE = Color3.fromRGB(110, 170, 230)
	local BALL = Color3.fromRGB(255, 120, 50)
	local HOOK = Color3.fromRGB(250, 220, 60)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or POLE
			local cH = item.colors[2] or HOOK
			local c = G.fxColor(item.fx, BALL)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local O = G.pos(u) + UP * 1.5
				local top = P - d * 1.5 + UP * 13
				local L = 3.6
				local ledge = S.part({ size = Vector3.new(6, 0.6, 2.4), color = LEDGE, mat = "Concrete", life = L })
				ledge.CFrame = CFrame.lookAt(top - UP * 1.6, top - UP * 1.6 + d)
				local ball = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = BALL, life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.45, 2.45), color = Color3.new(1, 1, 1), life = L })
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.35, 0.35), color = cP, mat = "Metal", life = L })
				local hook = S.part({ size = Vector3.new(0.3, 0.9, 0.3), color = cH, mat = "Metal", life = L })
				local st = { ball = top, len = 0.5, spin = 0 }
				local reach = top - O
				S.loop(function()
					if not ball.Parent then
						return false
					end
					ball.CFrame = CFrame.new(st.ball) * CFrame.Angles(st.spin, 0, 0)
					band.CFrame = ball.CFrame
					local tipP = O + reach.Unit * st.len
					local mid = (O + tipP) / 2
					pole.Size = Vector3.new(st.len, 0.35, 0.35)
					pole.CFrame = CFrame.lookAt(mid, tipP) * CFrame.Angles(0, math.pi / 2, 0)
					hook.CFrame = CFrame.new(tipP + UP * 0.3)
					return S.alive(rec)
				end, L)
				S.say(st.ball + UP * 2, "AIUTO, SONO BLOCCATO!", BALL, 0.7)
				S.say(O + UP * 3, "CI PENSO IO!", cP, 0.9)
				S.anim(0.7, function(a)
					st.len = 0.5 + (reach.Magnitude - 1.2) * S.ease.out(a)
				end)
				-- tre rimbalzi: ognuno sceglie il punto quando compare il cerchio, poi il pallone ci arriva
				local function bounce(i, t0, from, r, dmg, last)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local e2 = S.enemy(u, 55)
						local T = S.ground((e2 and G.pos(e2)) or P)
						S.warn(T, r, 0.6, c)
						local A = from or st.ball
						S.anim(0.6, function(a)
							st.ball = A:Lerp(T + UP * 1.2, a) + UP * (4 + 2 * i) * 4 * a * (1 - a) * ((i == 1) and 0 or 1)
							if i == 1 then
								st.ball = A:Lerp(T + UP * 1.2, a * a)
							end
							st.spin = st.spin + 0.25
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", T + UP * (4 + i), { tx = last and "BOING!" or "BOING", c = BALL, size = 0.7 + i * 0.2 })
							S.fx("thud", { pos = T, r = r })
							S.hit(u, T, r, dmg * k, { knock = last and 12 or 4, up = last and 16 or 0, fx = item.fx, bag = rec })
							if not last then
								bounce(i + 1, 0, st.ball, r + 0.3, dmg + 2, i + 1 == 3)
							else
								S.show("confetti", T + UP * 3, { c = cP, c2 = cH, n = 12 })
								S.say(O + UP * 3, "EVVIVA IL BIDELLO!", cH, 0.9)
								S.anim(0.3, function(a2)
									st.len = math.max(0.5, st.len * (1 - a2))
								end)
								S.fade(ball, 0.5)
								S.fade(band, 0.5)
								S.fade(pole, 0.4)
								S.fade(hook, 0.4)
								S.fade(ledge, 0.4)
							end
						end)
					end, "bidello rimbalzo")
				end
				G.after(0.7, function()
					S.show("label", top + UP * 2, { tx = "CLIC!", c = cH, size = 0.9 })
				end, "bidello clic")
				bounce(1, 0.7, nil, 3, 3, false)
			end, "bidello")
		end,
	}
end
