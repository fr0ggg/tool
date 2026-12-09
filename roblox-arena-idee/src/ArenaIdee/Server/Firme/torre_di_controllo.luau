-- TORRE DI CONTROLLO (stella P, build): la torre che centra i nemici coi segnali radar resta. In piu' la
-- torre gracchia "TORRE A TUTTI: RESTATE IN ATTESA!" e sopra il nemico tre aeroplanini giocattolo girano in
-- tondo uno sopra l'altro, a tre altezze diverse, col loro numerino: 3, 2, 1. Poi "PISTA LIBERA!": scendono
-- a turno in picchiata, prima il piu' alto, ognuno sul suo cerchio, "VRRR... TUNF!", rimbalzano via con un
-- "BOING!" e l'ultimo, il numero 1, arriva col botto: "ATTERRAGGIO SULLA TESTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local COLS = { Color3.fromRGB(240, 70, 60), Color3.fromRGB(60, 170, 90), Color3.fromRGB(250, 190, 40) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 80, 60))
			local L = 4.2
			S.say((spot or G.pos(u)) + UP * 12, "TORRE A TUTTI: RESTATE IN ATTESA!", cW, 1.2)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local C = S.ground(e and G.pos(e) or S.front(u, 14))
				-- tre aeroplanini: fusoliera, ali, coda
				local planes = {}
				for i = 1, 3 do
					local col = item.colors[2] and (i == 2 and item.colors[2] or COLS[i]) or COLS[i]
					planes[i] = {
						body = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.9, 0.9), color = col, life = L }),
						wing = S.part({ size = Vector3.new(4, 0.15, 1), color = cW, life = L }),
						tail = S.part({ size = Vector3.new(0.15, 1, 0.8), color = col, life = L }),
						h = 7 + i * 4, ph = i * 2.1, free = false,
					}
					S.say(planes[i].body, tostring(i), col, 1.6)
				end
				local function put(pl, pos, fwd)
					local cf = CFrame.lookAt(pos, pos + fwd)
					pl.body.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
					pl.wing.CFrame = cf * CFrame.new(0, 0, -0.2)
					pl.tail.CFrame = cf * CFrame.new(0, 0.5, 1.3)
				end
				S.loop(function(dt, t)
					if not (planes[1].body.Parent and S.alive(rec)) then
						return false
					end
					for i = 1, 3 do
						local pl = planes[i]
						if not pl.free then
							local a = pl.ph + t * 2.2
							local pos = C + Vector3.new(math.cos(a) * 6, pl.h, math.sin(a) * 6)
							put(pl, pos, Vector3.new(-math.sin(a), -0.05, math.cos(a)))
						end
					end
					return true
				end, L)
				S.fx("spawn", { c = cW, pos = C + UP * 10, r = 3 })
				-- picchiate a turno: prima il piu' alto (il 3), per ultimo il piu' basso (l'1)
				local order = { 3, 2, 1 }
				local dmg = { 4, 4, 8 }
				for n = 1, 3 do
					local pl = planes[order[n]]
					local tw = 0.75 + (n - 1) * 0.6
					local Q
					G.after(tw, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						Q = S.ground(e and e.alive and G.pos(e) or C)
						S.warn(Q, (n == 3) and 4 or 3, 0.75, c)
						if n == 1 then
							S.say(C + UP * 20, "PISTA LIBERA!", Color3.fromRGB(80, 255, 120), 0.8)
						end
						S.say(pl.body, "VRRR...", cW, 0.6)
					end, "torre avviso")
					G.after(tw + 0.4, function()
						if not (Q and S.alive(rec) and u.alive) then
							return
						end
						pl.free = true
						local from = pl.body.Position
						local fwd = G.flatDir(from, Q)
						S.anim(0.35, function(a)
							local pos = from:Lerp(Q + UP * 0.8, a * a)
							put(pl, pos, (fwd - UP * 1.2).Unit)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", Q + UP * 5, { tx = (n == 3) and "ATTERRAGGIO SULLA TESTA!" or "TUNF!", c = c, size = (n == 3) and 1.2 or 0.9 })
							S.fx((n == 3) and "quake" or "thud", { pos = Q, r = (n == 3) and 4 or 3 })
							S.hit(u, Q, (n == 3) and 4 or 3, dmg[n] * k, { knock = (n == 3) and 26 or 8, up = (n == 3) and 12 or nil, stun = (n < 3) and 0.3 or nil, fx = item.fx, bag = rec })
							S.say(Q + UP * 3, "BOING!", cW, 0.5)
							S.fly(pl.body, pl.body.Position, Q + fwd * 8 + UP * 6, 0.5, 4, nil, 1)
							S.fly(pl.wing, pl.wing.Position, Q + fwd * 8 + UP * 6, 0.5, 4, nil, 1)
							S.fly(pl.tail, pl.tail.Position, Q + fwd * 8 + UP * 6, 0.5, 4, nil, 1)
							S.fade(pl.body, 0.6)
							S.fade(pl.wing, 0.6)
							S.fade(pl.tail, 0.6)
						end)
					end, "torre picchiata")
				end
			end, "torre attesa")
		end,
	}
end
