-- GIOCO (stella T, throw): giochiamo! la palla rimbalza da un nemico all'altro, come sempre. In piu' sotto il
-- nemico spunta un pavimento di nove PIASTRELLE colorate e accanto un amichetto tondo comincia a STREGA
-- COMANDA COLOR: le piastrelle lampeggiano a turno, "STREGA COMANDA COLOR... BLU!". Lui sta sulla rossa,
-- quella sbagliata: le piastrelle che non sono blu si accendono (il cerchio e' l'avviso) e scattano come
-- molle, "BOING!". "...GIALLO!": la piastrella gialla accanto a lui scappa via, "PRENDIMI!", e le altre
-- scattano di nuovo, piu' forte, e lo lanciano in aria. L'amichetto ride: "RIGIOCHIAMO?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 60, 60)
	local YELLOW = Color3.fromRGB(255, 210, 50)
	local BLUE = Color3.fromRGB(60, 120, 230)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local GAP = 3.6
	-- colore di ogni piastrella (1 rosso, 2 giallo, 3 blu): quella al centro (5) e' sempre rossa
	local PAT = { 3, 2, 3, 1, 1, 2, 3, 1, 3 }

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
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cols = { item.colors[1] or RED, item.colors[2] or YELLOW, item.colors[3] or BLUE }
				local c = G.fxColor(item.fx, cols[1])
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local F = S.face(P, d)
				local L = 3.9
				local tiles = {}
				for i = 1, 9 do
					local col = (i - 1) % 3 - 1
					local row = math.floor((i - 1) / 3) - 1
					tiles[i] = {
						kind = PAT[i],
						off = Vector3.new(col * GAP, 0, row * GAP),
						up = 0,
						p = S.part({ size = Vector3.new(3.3, 0.5, 3.3), color = cols[PAT[i]], life = L }),
					}
				end
				local kid = S.part({ shape = "Ball", size = Vector3.new(2.2, 2.2, 2.2), color = cols[2], life = L })
				local eyes = {
					S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = BLACK, life = L }),
					S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = BLACK, life = L }),
				}
				local K = S.ground(P - d * 3 + Vector3.new(-d.Z, 0, d.X) * 8)
				-- y: salita del pavimento; flash: piastrella che lampeggia a turno; run: piastrella gialla che scappa
				local st = { y = -1, flash = 0, run = 0 }
				S.loop(function(dt, t)
					if not kid.Parent then
						return false
					end
					for i = 1, 9 do
						local tl = tiles[i]
						local o = tl.off
						if i == 6 then
							o = o + Vector3.new(st.run * 9, 0, 0)
						end
						tl.p.CFrame = F * CFrame.new(o.X, 0.25 + st.y + tl.up, o.Z)
						tl.p.Transparency = (st.flash > 0 and (math.floor(t * 10) % 9) + 1 == i) and 0.6 or 0
					end
					local hop = math.abs(math.sin(t * 7)) * 0.7
					local C = CFrame.lookAt(K + UP * (1.1 + hop), P + UP * (1.1 + hop))
					kid.CFrame = C
					eyes[1].CFrame = C * CFrame.new(-0.4, 0.35, -1)
					eyes[2].CFrame = C * CFrame.new(0.4, 0.35, -1)
					return S.alive(rec)
				end, L)
				S.anim(0.25, function(a)
					st.y = -1 + a
				end)
				st.flash = 1
				S.say(kid, "STREGA COMANDA COLOR...", cols[2], 0.8)
				-- le piastrelle sbagliate si accendono e poi scattano come molle
				local function spring(safe, t0, tx, dmg, up)
					S.seq({
						{ t0, function()
							st.flash = 0
							S.show("label", K + UP * 5, { tx = tx, c = cols[safe], size = 1.2 })
							for i = 1, 9 do
								if tiles[i].kind ~= safe then
									tiles[i].p.Material = Enum.Material.Neon
								end
							end
							S.warn(P, 3, 0.6, c)
						end },
						{ t0 + 0.6, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							for i = 1, 9 do
								local tl = tiles[i]
								if tl.kind ~= safe then
									S.anim(0.3, function(a)
										tl.up = 1.6 * math.sin(a * math.pi)
									end)
								end
							end
							S.show("label", P + UP * 6, { tx = "BOING!", c = cols[1], size = 1.1 })
							S.hit(u, P, 3, dmg * k, { knock = 8, up = up, fx = item.fx, bag = rec })
						end },
						{ t0 + 0.95, function()
							for i = 1, 9 do
								tiles[i].p.Material = Enum.Material.SmoothPlastic
							end
						end },
					})
				end
				spring(3, 0.8, "...BLU!", 5, 14)
				S.seq({
					{ 1.6, function()
						S.say(kid, "STREGA COMANDA COLOR...", cols[2], 0.6)
						st.flash = 1
					end },
					{ 2.1, function()
						S.say(tiles[6].p, "PRENDIMI!", cols[2], 0.7)
						S.anim(0.4, function(a)
							st.run = S.ease.out(a)
						end)
					end },
					{ 2.9, function()
						S.show("confetti", P + UP * 5, { n = 18 })
						S.say(kid, "RIGIOCHIAMO?", cols[2], 0.8)
					end },
					{ 3.4, function()
						for i = 1, 9 do
							S.fade(tiles[i].p, 0.4)
						end
						S.fade(kid, 0.4)
						S.fade(eyes[1], 0.4)
						S.fade(eyes[2], 0.4)
					end },
				})
				spring(2, 2.1, "...GIALLO!", 7, 32)
			end, "gioco")
		end,
	}
end
