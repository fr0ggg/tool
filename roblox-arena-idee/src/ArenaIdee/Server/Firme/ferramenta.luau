-- FERRAMENTA (stella P, strike): dagli scaffali piovono chiavi inglesi e martelli, come sempre. In piu'
-- sopra il nemico cala la MESCOLATRICE DELLA VERNICE con un barattolo stretto tra le ganasce: "COLORE SU
-- MISURA!". Si accende e trema come una matta, "BRRRRRR!", sempre piu' forte (il cerchio e' l'avviso),
-- finche' il coperchio salta via, "TAPP!", e una fontana di vernice gli piove addosso: tutto colorato, lento
-- e appiccicoso. Per finire il barattolo vuoto si stacca e gli rimbalza in testa: "COME NUOVO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local RED = Color3.fromRGB(210, 50, 45)
	local TIN = Color3.fromRGB(200, 205, 210)
	local H = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or STEEL
			local cR = item.colors[2] or RED
			local paint = G.fxColor(item.fx, Color3.fromRGB(60, 190, 255))
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.8
				local parts = {
					S.part({ size = Vector3.new(0.5, 4.4, 0.5), color = cR, mat = "Metal", life = L }),
					S.part({ size = Vector3.new(0.5, 4.4, 0.5), color = cR, mat = "Metal", life = L }),
					S.part({ size = Vector3.new(3.6, 0.6, 2.2), color = cS, mat = "Metal", life = L }),
					S.part({ size = Vector3.new(3.6, 0.6, 2.2), color = cS, mat = "Metal", life = L }),
				}
				local can = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 2.2, 2.2), color = TIN, mat = "Metal", life = L })
				local band = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 2.25, 2.25), color = paint, life = L })
				local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.3, 2.3), color = paint, life = L })
				local rf = { CFrame.new(-1.6, 0, 0), CFrame.new(1.6, 0, 0), CFrame.new(0, 2.2, 0), CFrame.new(0, -2.2, 0) }
				local st = { y = 18, amp = 0, free = false, can = true }
				S.loop(function(dt, t)
					if not parts[1].Parent then
						return false
					end
					local wob = Vector3.new(math.sin(t * 61), 0, math.cos(t * 53)) * st.amp
					local B = S.face(P + UP * st.y + wob, d)
					for i = 1, 4 do
						parts[i].CFrame = B * rf[i]
					end
					if st.can then
						local cc = B * CFrame.Angles(0, 0, math.pi / 2)
						can.CFrame = cc
						band.CFrame = cc
						if not st.free then
							lid.CFrame = cc * CFrame.new(1.4, 0, 0)
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.y = 18 - (18 - H) * S.ease.out(a)
				end)
				S.say(P + UP * (H + 4), "COLORE SU MISURA!", cR, 0.8)
				S.warn(P, 3.5, 0.9, paint)
				S.seq({
					{ 0.4, function()
						S.anim(1.2, function(a)
							st.amp = 0.08 + 0.45 * a
						end)
						S.show("label", P + UP * (H + 2.5), { tx = "BRRRRRR!", c = cS, size = 0.9 })
					end },
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("props", P + UP * 3, { mode = "ball", c = paint, n = 6, size = 0.3 })
						print("DBG0", P, e and G.pos(e), G.now()); S.hit(u, P, 3.5, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
						S.warn(P, 3.5, 0.7, paint)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.free = true
						st.amp = 0
						S.fly(lid, lid.Position, lid.Position + UP * 9 + d * 3, 0.5, 2, nil, 3)
						S.fade(lid, 0.6)
						S.show("label", P + UP * (H + 3), { tx = "TAPP!", c = cR, size = 1 })
						S.show("props", P + UP * (H - 1), { mode = "ball", c = paint, n = 16, size = 0.5 })
						S.fx("geyser", { c = paint, pos = P, r = 3 })
						local ee = S.enemy(u, 80); print("DBG", P, ee and G.pos(ee), G.pos(u), G.now())
						local n, list = S.hit(u, P, 3.5, 8 * k, { knock = 4, slow = 2.5, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1)
							S.show("tint", list[i].u, { c = paint, dur = 2 })
						end
						S.part({ shape = "Cylinder", size = Vector3.new(0.12, 6, 6), color = paint, cf = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2), life = 2.2 })
					end },
					{ 2.2, function()
						S.warn(P, 4, 0.65, paint)
						S.say(P + UP * (H + 4), "UNA MANO DI FINITURA!", cR, 0.6)
					end },
					{ 2.4, function()
						st.can = false
						S.fly(can, can.Position, P + UP * 2, 0.45, 2, nil, 3)
						S.fly(band, band.Position, P + UP * 2, 0.45, 2, nil, 3)
					end },
					{ 2.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6.5, { tx = "COME NUOVO!", c = paint, size = 1.2 })
						S.hit(u, P, 4, 6 * k, { knock = 18, up = 7, fx = item.fx, bag = rec })
						S.fly(can, P + UP * 2, S.ground(P + d * 6) + UP, 0.5, 4)
						S.fade(can, 0.6)
						S.fade(band, 0.2)
						for i = 1, 4 do
							S.fade(parts[i], 0.5)
						end
					end },
				})
			end, "ferramenta")
		end,
	}
end
