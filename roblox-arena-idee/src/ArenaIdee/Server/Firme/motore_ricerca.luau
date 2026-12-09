-- MOTORE DI RICERCA (stella O, strike): il colpo dall'alto che trova il nemico resta. In piu' in cielo si
-- apre una BARRA DI RICERCA gigante che scrive da sola "DOVE SEI?", mentre una lente d'ingrandimento
-- spazza l'arena col suo fascio di luce: "CERCO...". La luce si ferma sul nemico (il cerchio e' l'avviso):
-- la lente mette a fuoco e il fascio si stringe a un puntino. Dalla barra scende la tendina dei
-- RISULTATI: tre schede bianche che gli cadono in testa una dopo l'altra, impilandosi ("1°", "2°"), e
-- l'ultima, la piu' grossa: "TROVATO!". La barra chiede ancora: "ALTRI RISULTATI?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local BLUE = Color3.fromRGB(70, 150, 255)
	local GLASS = Color3.fromRGB(190, 230, 255)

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
			local cA = item.colors[1] or BLUE
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cA)
			local L = 3.8
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local U = S.ground(G.pos(u))
				local face = G.flatDir(P, U)
				if face.Magnitude < 0.1 then
					face = -dir
				end
				local right = Vector3.new(-face.Z, 0, face.X)
				local B = U:Lerp(P, 0.5) + UP * 13
				local bcf = CFrame.lookAt(B, B + face)
				local bar = S.part({ size = Vector3.new(14, 2.6, 0.6), color = cA, neon = true, life = L, cf = bcf })
				S.part({ size = Vector3.new(13.4, 2, 0.7), color = cW, life = L, cf = bcf })
				local lens = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.4, 3.4), color = GLASS, transp = 0.4, life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.9, 3.9), color = Color3.fromRGB(60, 60, 70), life = L })
				local handle = S.part({ size = Vector3.new(0.6, 0.6, 3), color = Color3.fromRGB(120, 70, 40), life = L })
				local beam = S.part({ shape = "Cylinder", size = Vector3.new(7, 3, 3), color = c, neon = true, transp = 0.6, life = L })
				local st = { spot = P + Vector3.new(9, 0, 0), focus = 1 }
				S.loop(function(dt, t)
					if not lens.Parent then
						return false
					end
					local Lp = st.spot + UP * 7.5
					local flat = CFrame.new(Lp) * CFrame.Angles(0, 0, math.pi / 2)
					lens.CFrame = flat
					rim.CFrame = flat * CFrame.new(0.05, 0, 0)
					handle.CFrame = CFrame.lookAt(Lp, Lp + right) * CFrame.new(0, 0, -3.2)
					local w = 0.6 + 2.4 * st.focus
					beam.Size = Vector3.new(7, w, w)
					beam.CFrame = CFrame.new(st.spot + UP * 3.6) * CFrame.Angles(0, 0, math.pi / 2)
					beam.Transparency = 0.55 - 0.35 * (1 - st.focus) + math.sin(t * 20) * 0.1
					return true
				end, L)
				local words = { "D", "DOVE", "DOVE SE", "DOVE SEI?" }
				for i = 1, 4 do
					G.after((i - 1) * 0.22, function()
						S.say(bar, words[i], cA, i == 4 and 0.9 or 0.25)
					end, "barra scrive")
				end
				S.say(lens, "CERCO...", cW, 0.9)
				S.anim(1.0, function(a)
					local r = 9 * (1 - a)
					st.spot = P + Vector3.new(math.cos(a * 9) * r, 0, math.sin(a * 9) * r)
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.spot = P
					S.warn(P, 4, 1.1, c)
					S.show("label", P + UP * 6, { tx = "1° RISULTATO!", c = cA, size = 1.1 })
					S.anim(0.4, function(a)
						st.focus = 1 - a
					end)
					-- la tendina dei risultati: tre schede che cadono e si impilano sul nemico
					local TX = { "1°", "2°", "TROVATO!" }
					for i = 1, 3 do
						G.after(0.15 + (i - 1) * 0.25, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local big = (i == 3) and 1.4 or 1
							local card = S.part({ size = Vector3.new(3.6, 0.35, 2.6) * big, color = cW, life = 2.4 })
							local strip = S.part({ size = Vector3.new(2.4, 0.1, 0.45) * big, color = cA, neon = true, life = 2.4 })
							local from = bcf * CFrame.new((i - 2) * 4, -2.2, -0.6)
							local goal = P + UP * (0.3 + (i - 1) * 0.4)
							S.anim(0.4, function(a)
								local p = from.Position:Lerp(goal, a * a)
								local cf = CFrame.lookAt(p, p + face) * CFrame.Angles(0, (1 - a) * 3, (1 - a) * 0.8)
								card.CFrame = cf
								strip.CFrame = cf * CFrame.new(-0.3 * big, 0.2 * big, -0.7 * big)
							end, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", P + UP * (5 + i), { tx = TX[i], c = (i == 3) and cA or cW, size = (i == 3) and 1.4 or 0.8 })
								S.fx("thud", { pos = P, r = 2 + i })
								if i == 3 then
									S.shake(P, 0.7)
									S.show("sparkle", P + UP * 2, { c = cA, n = 10 })
								end
								S.hit(u, P, 4, ((i == 3) and 6 or 3) * k, { knock = (i == 3) and 12 or 2, stun = (i == 3) and 0.6 or nil, fx = item.fx, bag = rec })
								G.after(1.4 - (i - 1) * 0.25, function()
									S.fade(card, 0.3)
									S.fade(strip, 0.3)
								end, "scheda via")
							end)
						end, "scheda risultato")
					end
				end)
				G.after(2.4, function()
					S.say(bar, "ALTRI RISULTATI?", cA, 0.8)
					S.fade(beam, 0.4)
					S.fade(lens, 0.6)
					S.fade(rim, 0.6)
					S.fade(handle, 0.6)
				end, "barra chiede")
			end, "motore ricerca")
		end,
	}
end
