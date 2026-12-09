-- MANO DALLA TOMBA (stella J, trap): le mani che afferrano le caviglie spuntano come sempre. In piu'
-- accanto al nemico sbuca da una montagnola di terra una mano verdognola con una paletta, e pianta un
-- cartello giallo "LAVORI IN CORSO!". Poi scava: "SCAV! SCAV! SCAV!", le palate di terra volano via e sotto
-- il nemico si apre il buco nero (l'avviso). "PLUFF!": ci cade dentro fino alle ginocchia, stordito.
-- La mano lo ricopre a palettate ("PAT PAT!"), lo saluta con le dita ("FINE DEI LAVORI!") e torna sotto terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 210, 40)
	local WOOD = Color3.fromRGB(140, 95, 55)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local HOLE = Color3.fromRGB(25, 20, 18)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local skin = item.colors[1] or Color3.fromRGB(150, 200, 90)
			local dirt = item.colors[3] or Color3.fromRGB(110, 80, 50)
			local c = G.fxColor(item.fx, skin)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local H = P + side * 3.6
				local face = G.flatDir(H, P)
				local base = S.face(H, face)
				local L = 3.8
				local mound = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = dirt, mat = "Ground", life = L, cf = CFrame.new(H) })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.5, 0.5), color = HOLE, life = L, cf = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2) })
				local arm = S.part({ size = Vector3.new(0.8, 3, 0.8), color = skin, life = L })
				local palm = S.part({ size = Vector3.new(1.2, 1.3, 0.5), color = skin, life = L })
				local fingers = {}
				for i = 1, 3 do
					fingers[i] = S.part({ size = Vector3.new(0.28, 0.9, 0.32), color = skin, life = L })
				end
				local handle = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 0.25, 0.25), color = WOOD, life = L })
				local blade = S.part({ size = Vector3.new(1.2, 0.12, 1.3), color = STEEL, mat = "Metal", life = L })
				local post = S.part({ size = Vector3.new(0.25, 2.6, 0.25), color = WOOD, life = L, cf = base * CFrame.new(1.8, 1.3, 1.2) })
				local board = S.part({ size = Vector3.new(2, 1.2, 0.15), color = YELLOW, life = L, cf = base * CFrame.new(1.8, 2.6, 1.2) * CFrame.Angles(0, math.pi, 0) })
				local st = { rise = 0, dig = 0.9, wave = 0 }
				S.loop(function(dt, tt)
					if not palm.Parent then
						return false
					end
					local wrist = base * CFrame.new(0, -2.6 + 4.4 * st.rise, 0)
					arm.CFrame = wrist * CFrame.new(0, -1.5, 0)
					local hand = wrist * CFrame.Angles(st.dig, 0, st.wave)
					palm.CFrame = hand * CFrame.new(0, 0.6, 0)
					for i = 1, 3 do
						fingers[i].CFrame = hand * CFrame.new(-0.4 + (i - 1) * 0.4, 1.6, 0)
					end
					handle.CFrame = hand * CFrame.new(0, 0.6, -2) * CFrame.Angles(0, math.pi / 2, 0)
					blade.CFrame = hand * CFrame.new(0, 0.6, -4.1)
					return true
				end, L)
				S.anim(0.3, function(a)
					local s = 0.5 + 3.5 * S.ease.back(a)
					mound.Size = Vector3.new(s, s, s)
					mound.CFrame = CFrame.new(H - UP * s * 0.3)
					st.rise = a
				end)
				S.say(board, "LAVORI IN CORSO!", YELLOW, 1.2)
				S.warn(P, 3, 1, c)
				-- tre palate: il buco si allarga
				for i = 1, 3 do
					S.seq({ { 0.3 + (i - 1) * 0.3, function()
						if not palm.Parent then
							return
						end
						S.anim(0.12, function(a)
							st.dig = 0.9 - 1.5 * a
						end, function()
							S.anim(0.15, function(a)
								st.dig = -0.6 + 1.9 * a
							end)
						end)
						local clod = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = dirt, mat = "Ground", life = 0.8 })
						S.fly(clod, P + UP * 0.5, H - face * 3 + side * (i - 2) * 1.5, 0.5, 4)
						S.show("label", P + UP * 4, { tx = "SCAV!", c = dirt, size = 0.7 })
						local r = 2 + i * 1.3
						hole.Size = Vector3.new(0.12, r, r)
					end } })
				end
				S.seq({
					-- PLUFF! dentro il buco
					{ 1.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.fx("pit", { pos = P, r = 3 })
						S.show("label", P + UP * 5, { tx = "PLUFF!", c = c, size = 1.1 })
						S.hit(u, P, 3, 7 * k, { knock = 0, stun = 0.8, slow = 2, fx = item.fx, bag = rec })
						st.dig = 1.3
						S.warn(P, 3, 0.65, dirt)
					end },
					-- PAT PAT! lo ricopre
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.4, function(a)
							st.dig = 1.3 - 1.6 * math.abs(math.sin(a * math.pi * 2))
						end)
						S.show("label", P + UP * 5, { tx = "PAT PAT!", c = dirt, size = 1 })
						S.show("props", P + UP, { c = dirt, n = 8, mode = "ball" })
						S.hit(u, P, 3, 4 * k, { knock = 14, up = 9, fx = item.fx, bag = rec })
						S.fade(hole, 0.6)
					end },
					-- ciao ciao, e giu' sotto terra
					{ 2.5, function()
						if not palm.Parent then
							return
						end
						st.dig = 0
						S.say(palm, "FINE DEI LAVORI!", skin, 0.8)
						S.anim(0.7, function(a)
							st.wave = math.sin(a * math.pi * 4) * 0.5
						end, function()
							S.anim(0.4, function(a)
								st.rise = 1 - a
								local s = 4 * (1 - a) + 0.2
								mound.Size = Vector3.new(s, s, s)
								mound.CFrame = CFrame.new(H - UP * s * 0.3)
							end)
							S.fade(post, 0.3)
							S.fade(board, 0.3)
						end)
					end },
				})
			end, "mano_tomba")
		end,
	}
end
