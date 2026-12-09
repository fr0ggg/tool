-- BAGAGLIO A MANO (stella P, throw): il trolley che corre sulle rotelline resta. In piu' sopra il nemico
-- compare la cappelliera dell'aereo (il cerchio e' l'avviso). Lo sportello si apre, "CLACK!", e come sempre
-- dentro si e' spostato tutto: gli cadono in testa un trolley ("TUMP!"), uno zainetto ("TUMP!") e per ultimo
-- il beauty-case pieno zeppo, "SBADABAM!". E poi, piano piano, scende ondeggiando un cuscino: "...PUF."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BIN = Color3.fromRGB(225, 225, 230)
	local PILLOW = Color3.fromRGB(150, 200, 255)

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
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cT = item.colors[1] or Color3.fromRGB(40, 40, 45)
				local cZ = item.colors[2] or Color3.fromRGB(120, 120, 130)
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 190, 60))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.8
				local H = 10
				local bin = S.part({ size = Vector3.new(7, 2.6, 3.4), color = BIN, life = L })
				local door = S.part({ size = Vector3.new(7, 2.6, 0.25), color = Color3.fromRGB(205, 205, 215), life = L })
				local st = { y = H + 10, door = 0 }
				local base = S.face(P, -d)
				S.loop(function(dt, t)
					if not bin.Parent then
						return false
					end
					local cf = base + UP * st.y
					bin.CFrame = cf
					-- sportello incernierato in alto, sul lato verso chi guarda
					door.CFrame = cf * CFrame.new(0, 1.3, -1.8) * CFrame.Angles(st.door * 1.9, 0, 0) * CFrame.new(0, -1.3, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.y = H + 10 * (1 - S.ease.out(a))
				end)
				S.say(bin, "CAPPELLIERA!", c, 0.6)
				S.warn(P, 3.6, 1.15, c)
				local drops = {
					{ 0.75, Vector3.new(1.6, 2.2, 0.9), cT, "TUMP!", 4, 0, 0.3 },
					{ 1.25, Vector3.new(1.6, 1.8, 1.2), cZ, "TUMP!", 4, 0, 0.3 },
					{ 1.8, Vector3.new(2.2, 1.6, 1.6), c, "SBADABAM!", 8, 18, 0 },
				}
				S.seq({
					{ 0.5, function()
						S.show("label", P + UP * (H + 3), { tx = "CLACK!", c = BIN, size = 0.9 })
						S.anim(0.25, function(a)
							st.door = S.ease.back(a)
						end)
					end },
					{ 0.95, function()
						S.warn(P, 3.6, 0.7, c)
					end },
					{ 1.5, function()
						S.warn(P, 3.8, 0.75, c)
					end },
				})
				for i = 1, #drops do
					local dr = drops[i]
					S.seq({
						{ dr[1], function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							local b = S.part({ size = dr[2], color = dr[3], life = 1.5 })
							S.fly(b, P + UP * (H - 1) - d * 1.5, P + UP * (dr[2].Y / 2), 0.4, 1, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", P + UP * (5 + i), { tx = dr[4], c = dr[3], size = 0.8 + i * 0.2 })
								S.hit(u, P, 3.8, dr[5] * k, { knock = dr[6], up = (i == 3) and 8 or 0, stun = dr[7], fx = item.fx, bag = rec })
								if i == 3 then
									S.show("props", P + UP, { c = c, n = 8, mode = "cube" })
									S.shake(P, 0.4)
								end
								S.fly(b, b.Position, P + d * (2 + i) + Vector3.new(i - 2, 0, 0) * 2 + UP * 0.5, 0.35, 2, function()
									S.fade(b, 0.5)
								end, 1)
							end, 2)
						end },
					})
				end
				S.seq({
					{ 2.3, function()
						local pil = S.part({ size = Vector3.new(2, 0.7, 1.4), color = PILLOW, mat = "Fabric", life = 1.6 })
						local from = P + UP * (H - 1)
						S.anim(1, function(a)
							pil.CFrame = CFrame.new(from:Lerp(P + UP * 0.4, a) + Vector3.new(math.sin(a * 9) * 1.2, 0, 0)) * CFrame.Angles(0, 0, math.sin(a * 9) * 0.4)
						end, function()
							S.say(pil, "...PUF.", PILLOW, 0.5)
							S.fade(pil, 0.4)
						end)
					end },
					{ 3.2, function()
						S.anim(0.2, function(a)
							st.door = 1 - a
						end)
						S.fade(bin, 0.4)
						S.fade(door, 0.4)
					end },
				})
			end, "bagaglio_a_mano")
		end,
	}
end
