-- ANOMALIA SPAZIALE (stella L, trap): i due squarci che ti spediscono chissa' dove restano. In piu' sopra
-- il nemico si strappa il cielo: uno squarcio magenta che brontola "CONSEGNA DA UN'ALTRA DIMENSIONE!".
-- Da li' cadono pacchi sbagliati, ognuno col suo cerchio d'avviso: prima una paperella, "QUACK?", poi una
-- torta, "SPLAT!", e alla fine il pacco giusto... un peso da una tonnellata: "OPS.". Poi lo squarcio si
-- richiude con uno "ZAP!" e chi c'e' sotto resta confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MAG = Color3.fromRGB(240, 50, 200)
	local DARK = Color3.fromRGB(15, 5, 25)
	local DROPS = {
		{ "toy", "duck", 1.6, "QUACK?", "DIMENSIONE DELLE PAPERE", 3, 2.6, 6 },
		{ "food_dish", "cake", 1.6, "SPLAT!", "DIMENSIONE DELLE TORTE", 3, 2.8, 6 },
		{ "weight", "weight_ton", 2.6, "OPS.", "DIMENSIONE DEI PESI", 9, 3.4, 22 },
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cM = G.fxColor(item.fx, item.colors[1] or MAG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P0 = S.ground(e and G.pos(e) or spot)
				local H = 10
				local glow = S.part({ shape = "Ball", size = Vector3.new(0.1, 0.1, 0.1), color = cM, neon = true, transp = 0.2, life = 3.4 })
				local tear = S.part({ shape = "Ball", size = Vector3.new(0.1, 0.1, 0.1), color = item.colors[2] or DARK, life = 3.4 })
				local st = { o = 0 }
				S.loop(function(dt, t)
					if not tear.Parent then
						return false
					end
					local wob = 1 + 0.08 * math.sin(t * 25)
					glow.Size = Vector3.new(7 * st.o * wob, 0.5, 3.2 * st.o)
					tear.Size = Vector3.new(6.2 * st.o, 0.6, 2.4 * st.o * wob)
					glow.CFrame = CFrame.new(P0 + UP * H)
					tear.CFrame = CFrame.new(P0 + UP * (H - 0.1))
					return S.alive(rec)
				end, 3.4)
				S.anim(0.3, function(a)
					st.o = S.ease.back(a)
				end)
				S.say(P0 + UP * (H + 2), "CONSEGNA DA UN'ALTRA DIMENSIONE!", cM, 1)
				S.show("glitch", tear, { c = cM })
				for n = 1, 3 do
					local dr = DROPS[n]
					G.after((n - 1) * 0.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local P = (e and e.alive) and S.ground(G.pos(e)) or P0
						S.warn(P, dr[7], 0.6, cM)
						local m = S.prop(dr[1], dr[2], { item.colors[3] or Color3.fromRGB(255, 220, 80), cM }, dr[3])
						S.remove(m, 1.6)
						local from = P0 + UP * (H - 1)
						S.place(m, CFrame.new(from))
						S.say(from + UP * 2, dr[5], cM, 0.6)
						S.fly(m, from, P + UP * (dr[3] * 0.5), 0.6, 0, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 5, { tx = dr[4], c = cM, size = 0.8 + n * 0.2 })
							S.fx("thud", { pos = P, r = dr[7] })
							local opts = { knock = dr[8], fx = item.fx, bag = rec }
							if n == 2 then
								opts.slow = 1.5
							elseif n == 3 then
								opts.stun = 0.6
								opts.up = 8
								S.shake(P, 0.7)
							end
							S.hit(u, P, dr[7], dr[6] * k, opts)
							G.after(0.4, function()
								if m.Parent then
									S.fade(m, 0.3)
								end
							end, "anomalia_spaziale")
						end)
					end, "anomalia_spaziale")
				end
				G.after(2.4, function()
					S.show("label", P0 + UP * (H + 1), { tx = "ZAP!", c = cM, size = 1 })
					S.anim(0.25, function(a)
						st.o = 1 - a
					end, function()
						S.remove(glow)
						S.remove(tear)
					end)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local list = S.targets(u.team, P0, 4)
					for i = 1, #list do
						local t = list[i].u
						if t and t.alive then
							S.status(t, "confuse", 1.5)
						end
					end
				end, "anomalia_spaziale")
			end, "anomalia_spaziale")
		end,
	}
end
