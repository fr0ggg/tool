-- FOSSA DEL MAMMUT (stella R, trap): la buca nascosta sotto le frasche resta. In piu' sotto i piedi del
-- nemico compare un TAPPETO DI FRASCHE intrecciate, con rametti e foglie (e' l'avviso), che fa "FRUSC...
-- FRUSC..." e scricchiola. "CRAC!": le frasche cedono e lui ci casca dentro, ma sul fondo c'e' un letto di
-- muschio soffice, "PLUF... MORBIDO!". Poi la fossa sbuffa come una pentola, "FRUSH!": un geyser di
-- foglie verdi lo risputa fuori in aria, tra una pioggia di foglioline.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(90, 150, 60)
	local STICK = Color3.fromRGB(125, 85, 50)
	local MOSS = Color3.fromRGB(120, 175, 80)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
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
				local cL = item.colors[3] or LEAF
				local cW = item.colors[2] or STICK
				local c = G.fxColor(item.fx, cL)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.2
				local mat = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 8.5, 8.5), color = cL, mat = "Grass", life = L, cf = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2) })
				local sticks, leaves = {}, {}
				for i = 1, 4 do
					sticks[i] = S.part({ size = Vector3.new(0.35, 0.35, 8), color = cW, mat = "Wood", life = L })
				end
				for i = 1, 5 do
					leaves[i] = S.part({ shape = "Wedge", size = Vector3.new(0.15, 1.2, 1.6), color = (i % 2 == 0) and cL or MOSS, life = L })
				end
				local st = { drop = 0, wob = 0 }
				S.loop(function(dt, t)
					if not mat.Parent then
						return false
					end
					local y = 0.3 - st.drop
					local w = math.sin(t * 20) * 0.05 * st.wob
					for i = 1, 4 do
						sticks[i].CFrame = CFrame.new(P + UP * (y + w)) * CFrame.Angles(0, i * math.pi / 4, w * 2)
					end
					for i = 1, 5 do
						if st.free then
							break
						end
						local a = i * 1.26
						leaves[i].CFrame = CFrame.new(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.3 + UP * (y + 0.2 - w)) * CFrame.Angles(0, a, math.pi / 2 + w * 3)
					end
					mat.CFrame = CFrame.new(P + UP * (0.12 - st.drop)) * CFrame.Angles(0, 0, math.pi / 2)
					return S.alive(rec)
				end, L)
				S.warn(P, 4.2, 1.05, c)
				S.say(P + UP * 4, "FRUSC... FRUSC...", cL, 0.8)
				S.anim(1.0, function(a)
					st.wob = a
				end)
				S.seq({
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "CRAC!", c = cW, size = 1.2 })
						S.fx("pit", { pos = P, r = 4 })
						S.anim(0.25, function(a)
							st.drop = 3 * a * a
						end)
						S.hit(u, P, 4.2, 5 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
						S.warn(P, 4.2, 0.95, c)
					end },
					{ 1.45, function()
						S.show("smoke", P, { c = MOSS, n = 6 })
						S.say(P + UP * 3, "PLUF... MORBIDO!", MOSS, 0.7)
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "FRUSH!", c = cL, size = 1.4 })
						S.fx("geyser", { c = cL, pos = P, r = 4 })
						S.show("confetti", P + UP * 2, { c = cL, c2 = MOSS, n = 14 })
						S.hit(u, P, 4.2, 8 * k, { knock = 6, up = 26, fx = item.fx, bag = rec })
						-- le foglie volano su e ricadono piano
						st.free = true
						for i = 1, 5 do
							local lf = leaves[i]
							local from = lf.Position
							S.fly(lf, from, from + Vector3.new(math.cos(i * 1.26), 0, math.sin(i * 1.26)) * 4 + UP * 2, 0.9, 9, function()
								S.fade(lf, 0.3)
							end, 1)
						end
						for i = 1, 4 do
							S.fade(sticks[i], 0.4)
						end
						S.fade(mat, 0.5)
					end },
				})
			end, "fossa_del_mammut")
		end,
	}
end
