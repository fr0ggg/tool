-- RISMA DI FOGLI (stella M, throw): la risma che esplode in una tormenta di fogli resta. In piu' i fogli
-- volano sopra il nemico e si piegano da soli in un gigantesco GIOCO DELLA FORTUNA di carta a quattro
-- petali colorati, "ORIGAMI!". Si apre e si chiude come un becco, "CIOMP! CIOMP!" (il cerchio e'
-- l'avviso), poi legge la fortuna: "OGGI... VOLERAI!", e i petali scattano verso l'alto lanciandolo in cielo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 250, 245)
	local TIPS = { Color3.fromRGB(255, 120, 140), Color3.fromRGB(120, 200, 255), Color3.fromRGB(255, 220, 90), Color3.fromRGB(140, 230, 140) }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PAPER
			local c = G.fxColor(item.fx, Color3.fromRGB(200, 120, 255))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local DIRS = { d, side, -d, -side }
				local L = 3.8
				local flaps, tips = {}, {}
				for i = 1, 4 do
					flaps[i] = S.part({ size = Vector3.new(3.4, 4.4, 0.15), color = cP, life = L })
					tips[i] = S.part({ size = Vector3.new(1.6, 1.2, 0.2), color = TIPS[i], life = L })
				end
				local st = { ang = 1.55, y = 4 }
				S.loop(function()
					if not flaps[1].Parent then
						return false
					end
					local C = P + UP * st.y
					for i = 1, 4 do
						local cf = S.face(C, DIRS[i]) * CFrame.Angles(st.ang, 0, 0) * CFrame.new(0, -2.2, 0)
						flaps[i].CFrame = cf
						tips[i].CFrame = cf * CFrame.new(0, -1.5, -0.05)
					end
					return S.alive(rec)
				end, L)
				S.show("confetti", P + UP * 4, { c = cP, c2 = TIPS[2], n = 14 })
				S.say(P + UP * 10, "ORIGAMI!", c, 0.8)
				S.anim(0.5, function(a)
					st.y = 4 + 3.6 * S.ease.out(a)
					st.ang = 1.55 - 0.4 * a
				end)
				S.warn(P, 3, 0.8, c)
				local function chomp(dmg)
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.12, function(a)
						st.ang = 1.15 - 0.95 * a
					end, function()
						S.anim(0.3, function(a)
							st.ang = 0.2 + 0.95 * a
						end)
					end)
					S.show("label", P + UP * 9, { tx = "CIOMP!", c = TIPS[1], size = 1.1 })
					S.hit(u, P, 3, dmg * k, { knock = 0, stun = 0.35, fx = item.fx, bag = rec })
				end
				S.seq({
					{ 0.8, function()
						chomp(4)
						S.warn(P, 3, 0.7, c)
					end },
					{ 1.5, function()
						chomp(4)
					end },
					{ 1.9, function()
						if not S.alive(rec) then
							return
						end
						S.say(P + UP * 10, "OGGI... VOLERAI!", TIPS[3], 0.8)
						S.show("glyphs", P + UP * 8, { tx = "?", c = c, n = 4 })
						S.warn(P, 3.6, 0.7, c)
					end },
					{ 2.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.ang = 1.15 + 1.2 * a
							st.y = 7.6 - 5 * a
						end)
						S.show("label", P + UP * 8, { tx = "SFRRR!", c = cP, size = 1.3 })
						S.show("confetti", P + UP * 3, { c = cP, c2 = TIPS[4], n = 16 })
						S.hit(u, P, 3.6, 6 * k, { knock = 10, up = 26, fx = item.fx, bag = rec })
					end },
					{ 3.0, function()
						for i = 1, 4 do
							S.fade(flaps[i], 0.5)
							S.fade(tips[i], 0.5)
						end
					end },
				})
			end, "risma di fogli")
		end,
	}
end
