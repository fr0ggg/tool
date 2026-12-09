-- CASA DELLE BAMBOLE (stella M, build): la casetta robusta dove ripararsi resta. In piu' proprio dietro
-- al nemico spunta una seconda casetta in miniatura: "DIN DON!", la porticina si apre da sola e una
-- vocina dice "AVANTI, ACCOMODATI!". Chi sta davanti alla porta viene RIMPICCIOLITO a misura di bambola
-- e stordito, la casetta trema tutta ("FACCIAMO ORDINE!")... e il tetto salta via come un coperchio:
-- "FUORI!", il nemico vola fuori di casa tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROOF = Color3.fromRGB(200, 70, 90)
	local DOOR = Color3.fromRGB(150, 95, 60)
	local WIN = Color3.fromRGB(255, 240, 150)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.fromRGB(255, 180, 210)
			local c2 = item.colors[2] or Color3.fromRGB(250, 250, 250)
			local c = G.fxColor(item.fx, c1)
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
				local L = 3.8
				local Hp = S.ground(P + d * 4.5)
				local look = S.face(Hp, -d)
				local body = S.part({ size = Vector3.new(4.4, 3.4, 3.4), color = c1, mat = "Wood", life = L })
				local roofL = S.part({ shape = "Wedge", size = Vector3.new(4.8, 1.8, 1.9), color = ROOF, life = L })
				local roofR = S.part({ shape = "Wedge", size = Vector3.new(4.8, 1.8, 1.9), color = ROOF, life = L })
				local door = S.part({ size = Vector3.new(1.3, 2.1, 0.2), color = DOOR, mat = "Wood", life = L })
				local win = S.part({ size = Vector3.new(0.9, 0.9, 0.15), color = WIN, neon = true, life = L })
				local st = { rise = 0, door = 0, shake = 0, lift = 0 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local wob = CFrame.Angles(0, 0, math.sin(t * 40) * 0.06 * st.shake)
					local base = look * CFrame.new(0, -3.5 + st.rise * 3.5, 0) * wob
					body.CFrame = base * CFrame.new(0, 1.7, 0)
					local top = base * CFrame.new(0, 4.3 + st.lift * 10, 0) * CFrame.Angles(st.lift * 2, 0, 0)
					roofL.CFrame = top * CFrame.new(0, 0, -0.95) * CFrame.Angles(0, math.pi, 0)
					roofR.CFrame = top * CFrame.new(0, 0, 0.95)
					door.CFrame = base * CFrame.new(-0.65, 1.05, -1.75) * CFrame.Angles(0, -st.door * 1.8, 0) * CFrame.new(0.65, 0, 0)
					win.CFrame = base * CFrame.new(1.3, 2.2, -1.72)
					return true
				end, L)
				S.anim(0.35, function(a)
					st.rise = S.ease.back(a)
				end)
				S.fx("build", { c = c2, pos = Hp, r = 3 })
				S.seq({
					{ 0.35, function()
						S.say(body, "DIN DON!", WIN, 0.6)
						S.show("glyphs", Hp + UP * 5, { tx = "♪", c = WIN, n = 3 })
					end },
					{ 0.75, function()
						S.anim(0.3, function(a)
							st.door = a
						end)
						S.say(door, "AVANTI, ACCOMODATI!", c1, 0.9)
						S.warn(P, 4, 0.8, c)
						S.fx("vortex", { c = c2, pos = P + d * 2, r = 3, time = 0.7 })
					end },
					{ 1.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "MINI!", c = c1, size = 1.2 })
						S.show("sparkle", P + UP * 2, { c = c2, n = 8 })
						local _, list = S.hit(u, P, 4, 6 * k, { knock = -6, stun = 1.2, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "shrink", 2.5)
						end
						S.anim(0.2, function(a)
							st.door = 1 - a
						end)
					end },
					{ 1.8, function()
						st.shake = 1
						S.say(body, "FACCIAMO ORDINE!", c, 0.8)
						S.show("glyphs", Hp + UP * 4, { tx = "?!", c = c, n = 4, mode = "spin" })
						S.warn(P, 4.5, 0.75, c)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.shake = 0
						S.anim(0.6, function(a)
							st.lift = S.ease.out(a)
						end)
						S.show("label", P + UP * 7, { tx = "FUORI!", c = ROOF, size = 1.4 })
						S.show("confetti", Hp + UP * 4, { c = c1, c2 = c2, n = 14 })
						S.hit(u, P, 4.5, 7 * k, { knock = 18, up = 24, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						S.anim(0.4, function(a)
							st.rise = 1 - a
						end)
						for _, p in ipairs({ body, roofL, roofR, door, win }) do
							S.fade(p, 0.45)
						end
					end },
				})
			end, "casa bambole")
		end,
	}
end
