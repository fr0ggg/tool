-- TORRE DI CADUTA (stella M, strike): proprio sul nemico spunta da terra la torre del brivido, un palo
-- altissimo a strisce, e un anello di seggiolini vuoti con le gambette penzolanti sale piano piano
-- "TIC... TIC... TIC...". In cima si ferma, la luce lampeggia e i seggiolini urlano "AAAAH!" (il cerchio a
-- terra e' l'avviso). Poi giu' in caduta libera: "FRENO!" con un botto a terra, rimbalza su a mezz'aria e
-- ricade ancora: "BOING... TONF!". Alla fine la torre rientra nel terreno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DARK = Color3.fromRGB(40, 40, 50)
	local NS = 6
	local H = 24

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.6
			rec.expires = G.now() + 4.6
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cA = item.colors[1] or Color3.fromRGB(220, 40, 40)
			local cB = item.colors[2] or Color3.fromRGB(170, 175, 185)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 70))
			local R = 6 * math.clamp(item.size or 1, 0.8, 1.4)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 10))
				local L = 4.2
				local all = {}
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(H, 1.4, 1.4), color = cB, mat = "Metal", life = L })
				local bands = {}
				for i = 1, 3 do
					bands[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.5, 1.5), color = cA, life = L })
				end
				local lamp = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cA, neon = true, life = L })
				local collar = S.part({ shape = "Cylinder", size = Vector3.new(1, 4.2, 4.2), color = cA, mat = "Metal", life = L })
				local seats = {}
				for i = 1, NS do
					seats[i] = {
						S.part({ size = Vector3.new(1.6, 0.4, 1.4), color = cA, life = L }),
						S.part({ size = Vector3.new(1.6, 1.8, 0.3), color = cB, life = L }),
						S.part({ size = Vector3.new(0.35, 1.1, 0.35), color = DARK, life = L }),
						S.part({ size = Vector3.new(0.35, 1.1, 0.35), color = DARK, life = L }),
					}
				end
				all = { pole, lamp, collar, bands[1], bands[2], bands[3] }
				-- rise = quanto e' uscita la torre; y = quota dell'anello; kick = gambette che scalciano
				local st = { rise = 0, y = 1.5, kick = 0.2 }
				S.loop(function(dt, t)
					if not (S.alive(rec) and pole.Parent) then
						return false
					end
					local b = P + UP * (H * (st.rise - 1))
					pole.CFrame = CFrame.new(b + UP * (H / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 3 do
						bands[i].CFrame = CFrame.new(b + UP * (H * i / 4)) * CFrame.Angles(0, 0, math.pi / 2)
					end
					lamp.CFrame = CFrame.new(b + UP * (H + 0.6))
					local ring = b + UP * st.y
					collar.CFrame = CFrame.new(ring) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, NS do
						local a = i * 2 * math.pi / NS
						local cf = CFrame.new(ring) * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, -2.6)
						local s = seats[i]
						s[1].CFrame = cf
						s[2].CFrame = cf * CFrame.new(0, 0.9, 0.6)
						local sw = math.sin(t * 14 + i) * st.kick
						s[3].CFrame = cf * CFrame.new(-0.4, -0.6, -0.5) * CFrame.Angles(sw, 0, 0)
						s[4].CFrame = cf * CFrame.new(0.4, -0.6, -0.5) * CFrame.Angles(-sw, 0, 0)
					end
					return true
				end, L)
				S.fx("uproot", { pos = P, r = 3 })
				S.anim(0.4, function(a)
					st.rise = S.ease.out(a)
				end)
				S.say(P + UP * 6, "TIC... TIC... TIC...", cB, 1.1)
				S.anim(1.1, function(a)
					st.y = 1.5 + (H - 3.5) * a
				end)
				-- dopo 0.4 s parte la salita
				S.seq({
					{ 1.4, function()
						if not S.alive(rec) then
							return
						end
						S.warn(P, R, 0.85, c)
						S.say(P + UP * (H + 2), "AAAAH!", cA, 0.7)
						st.kick = 0.9
						S.show("spot", P, { c = c, r = 3, dur = 0.8 })
					end },
					{ 1.9, function()
						local y0 = st.y
						S.anim(0.35, function(a)
							st.y = y0 + (1.5 - y0) * a * a
						end)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "FRENO!", c = cA, size = 1.5 })
						S.fx("quake", { pos = P, r = R })
						S.shake(P, 1.3)
						S.hit(u, P, R, 10 * k, { knock = 22, up = 10, fx = item.fx, bag = rec })
						S.warn(P, R, 0.6, Color3.fromRGB(255, 120, 90))
						S.anim(0.6, function(a)
							st.y = 1.5 + 6 * math.sin(a * math.pi)
						end)
					end },
					{ 2.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.kick = 0.2
						S.show("label", P + UP * 5, { tx = "BOING... TONF!", c = cB, size = 1 })
						S.fx("thud", { pos = P, r = R })
						S.hit(u, P, R, 4 * k, { knock = 14, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 3.4, function()
						S.anim(0.6, function(a)
							st.rise = 1 - a
						end)
						for i = 1, NS do
							for j = 1, 4 do
								S.fade(seats[i][j], 0.5)
							end
						end
						for i = 1, #all do
							S.remove(all[i], 0.7)
						end
					end },
				})
			end, "torre_caduta")
		end,
	}
end
