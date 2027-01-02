-- MAGNOLIA (stella S, uproot): strappi la magnolia in fiore e la scagli, come sempre. In piu' a lato del
-- nemico spunta un ramo con un FIORE di magnolia enorme, grande come una vasca. I petali della magnolia sono
-- spessi e curvi come slittini... e tre coleotteri, i suoi amici piu' antichi, ci saltano sopra: "WIII!".
-- Si accende una corsia alla volta e gli slittini-petalo scendono dal fiore a tutta velocita' fino al
-- nemico. Per finire i tre coleotteri salgono insieme sul petalo piu' grande: "TUTTI SUL PETALO!", e l'ultimo
-- slittino lo travolge.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(110, 85, 70)
	local WHITE = Color3.fromRGB(252, 245, 245)
	local PINK = Color3.fromRGB(240, 180, 200)
	local BUG = Color3.fromRGB(40, 110, 80)
	local NP = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.6
			rec.expires = G.now() + 4.6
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
				local cW = item.colors[2] or WHITE
				local cP = item.colors[3] or PINK
				local cB = item.colors[1] or BARK
				local c = G.fxColor(item.fx, cP)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local R = P + side * 10
				local TOP = R + UP * 6
				local L = 4.2
				local st = { grow = 0, open = 0, on = true }
				local trunk = S.part({ size = Vector3.new(0.9, 1, 0.9), color = cB, mat = "Wood", life = L })
				local petals = {}
				for i = 1, NP do
					petals[i] = S.part({ shape = "Ball", size = Vector3.new(2.6, 0.7, 4.4), color = (i % 2 == 0) and cP or cW, life = L })
				end
				local core = S.part({ shape = "Ball", size = Vector3.new(1.4, 2, 1.4), color = Color3.fromRGB(200, 190, 110), life = L })
				local bugs, ride = {}, {}
				for i = 1, 3 do
					bugs[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.6, 1.1), color = BUG, mat = "Glass", life = L, pos = TOP })
				end
				S.loop(function(dt, t)
					if not (st.on and trunk.Parent) then
						return false
					end
					local h = 6 * st.grow
					trunk.Size = Vector3.new(0.9, math.max(0.1, h), 0.9)
					trunk.CFrame = CFrame.new(R + UP * (h / 2))
					local C = R + UP * (h + 0.6)
					for i = 1, NP do
						local a = i * math.pi * 2 / NP
						petals[i].CFrame = CFrame.new(C) * CFrame.Angles(0, a, 0) * CFrame.Angles(-1.3 + 0.9 * st.open, 0, 0) * CFrame.new(0, 0, -2 * st.grow)
					end
					core.CFrame = CFrame.new(C + UP * 0.6)
					for i = 1, 3 do
						local s = ride[i]
						if s and s.Parent then
							bugs[i].CFrame = s.CFrame * CFrame.new((i - 2) * 0.8 * (s.Size.X > 3 and 1 or 0), 0.6, 0) * CFrame.Angles(0, 0, math.sin(t * 25 + i) * 0.2)
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.45, function(a)
					st.grow = S.ease.back(a)
				end)
				G.after(0.3, function()
					S.anim(0.4, function(a)
						st.open = a
					end)
				end, "magnolia apre")
				-- uno slittino-petalo: corsia, poi giu' dal fiore e dritto sul nemico
				local function sled(t0, big, who)
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = S.ground((e and e.alive and G.pos(e)) or P)
						local off = d * (big and 0 or (who - 2)) * 2.2
						local A = R + off - side * 1.5
						local dd = G.flatDir(A, Q)
						if dd.Magnitude < 0.1 then
							dd = -side
						end
						local Z = Q + dd * 4
						local len = (Z - A).Magnitude
						local lane = S.part({ size = Vector3.new(big and 3.2 or 2.2, 0.1, len), color = c, neon = true, transp = 0.55, life = big and 0.75 or 0.65, cf = CFrame.lookAt((A + Z) / 2 + UP * 0.1, Z + UP * 0.1) })
						S.fade(lane, big and 0.7 or 0.6)
						S.warn(Q, big and 3.2 or 2.4, big and 0.7 or 0.6, c)
						local sz = big and Vector3.new(3.6, 1, 6) or Vector3.new(2.2, 0.7, 3.6)
						local sl = S.part({ shape = "Ball", size = sz, color = big and cP or cW, life = 2, pos = TOP })
						if big then
							for i = 1, 3 do
								ride[i] = nil
								S.fly(bugs[i], bugs[i].Position, TOP + UP * 1.4, 0.4, 3, function()
									ride[i] = sl
								end)
							end
							S.say(TOP + UP * 3, "TUTTI SUL PETALO!", BUG, 0.8)
						else
							ride[who] = sl
							S.show("label", TOP + UP * 3, { tx = "WIII!", c = BUG, size = 0.7 })
						end
						local seen = {}
						local prev = TOP
						local hold = big and 0.7 or 0.6
						S.anim(hold + 0.5, function(a)
							if not sl.Parent then
								return
							end
							local tt = a * (hold + 0.5)
							local p
							if tt < hold - 0.15 then
								p = TOP + UP * math.sin(tt * 18) * 0.15
							elseif tt < hold then
								p = TOP:Lerp(A + UP * 0.5, (tt - (hold - 0.15)) / 0.15)
							else
								p = (A + UP * 0.5):Lerp(Z + UP * 0.5, (tt - hold) / 0.5)
							end
							local mv = p - prev
							local fw = (mv.Magnitude > 0.05) and mv.Unit or dd
							if math.abs(fw.Y) > 0.95 then
								fw = dd
							end
							sl.CFrame = CFrame.lookAt(p, p + fw)
							if tt >= hold and u.alive then
								S.sweep(u, prev, p, big and 2.4 or 1.7, (big and 9 or 4) * k, { knock = big and 26 or 12, up = big and 14 or 4, fx = item.fx, bag = rec }, seen)
							end
							prev = p
						end, function()
							S.fx("poof", { c = cW, pos = sl.Position, r = 2 })
							S.fade(sl, 0.3)
							if big then
								S.show("label", Z + UP * 5, { tx = "SPLAT DI PETALI!", c = cP, size = 1.1 })
							end
						end)
					end, "magnolia slitta")
				end
				sled(0.6, false, 1)
				sled(1.0, false, 2)
				sled(1.4, false, 3)
				sled(2.4, true, 0)
				G.after(3.9, function()
					st.on = false
					S.fade(trunk, 0.3)
					S.fade(core, 0.3)
					for i = 1, NP do
						S.fade(petals[i], 0.3)
					end
					for i = 1, 3 do
						S.fade(bugs[i], 0.3)
					end
				end, "magnolia fine")
			end, "magnolia")
		end,
	}
end
