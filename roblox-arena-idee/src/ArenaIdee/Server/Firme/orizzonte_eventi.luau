-- ORIZZONTE DEGLI EVENTI (stella L, trap): il cerchio nero che non lascia tornare indietro resta. In piu'
-- sotto il nemico si apre un disco nero col bordo viola e accanto si pianta un cartello: "NON SI TORNA
-- INDIETRO!". Le frecce sul disco scorrono tutte verso il centro e lo trascinano dentro (il cerchio e'
-- l'avviso). Sul bordo il tempo si ferma: attorno a lui compare una cornice d'oro e lui resta immobile come
-- in una foto, sempre piu' rosso, "ROSSO... PIU' ROSSO...". Poi "CRACK!": la cornice salta e lo sputa in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(10, 8, 18)
	local VIOLET = Color3.fromRGB(150, 70, 230)
	local GOLD = Color3.fromRGB(240, 190, 70)
	local WOOD = Color3.fromRGB(150, 110, 70)
	local R = 5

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
			local k = S.mul(item)
			local cV = G.fxColor(item.fx, item.colors[2] or VIOLET)
			local L = 3.2
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.1, 0.1), color = cV, neon = true, transp = 0.3, life = L })
				local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.1, 0.1), color = item.colors[1] or BLACK, life = L })
				local pole = S.part({ size = Vector3.new(0.3, 4, 0.3), color = WOOD, mat = "Wood", life = L, cf = CFrame.new(P + side * (R + 1) + UP * 2) })
				local board = S.part({ size = Vector3.new(3, 1.4, 0.2), color = Color3.new(1, 1, 1), life = L, cf = S.face(P + side * (R + 1) + UP * 4, -d) })
				local arrows = {}
				for i = 1, 6 do
					arrows[i] = S.part({ shape = "Wedge", size = Vector3.new(0.9, 0.1, 1.2), color = cV, neon = true, life = L })
				end
				local st = { r = 0.1, flow = 0 }
				S.loop(function(dt)
					if not hole.Parent then
						return false
					end
					st.flow = (st.flow + (dt or 0.03) * 0.9) % 1
					rim.Size = Vector3.new(0.12, st.r * 2 + 0.8, st.r * 2 + 0.8)
					rim.CFrame = CFrame.new(P + UP * 0.05) * CFrame.Angles(0, 0, math.pi / 2)
					hole.Size = Vector3.new(0.14, st.r * 2, st.r * 2)
					hole.CFrame = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 6 do
						local a = i * math.pi / 3
						local out = Vector3.new(math.cos(a), 0, math.sin(a))
						local dist = st.r * (0.9 - 0.7 * ((st.flow + i * 0.17) % 1))
						arrows[i].CFrame = CFrame.lookAt(P + out * dist + UP * 0.15, P + UP * 0.15)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.r = 0.1 + (R - 0.1) * S.ease.back(a)
				end)
				S.say(board, "NON SI TORNA INDIETRO!", cV, 1.2)
				S.warn(P, R, 1.1, cV)
				-- le frecce trascinano verso il centro
				for n = 1, 4 do
					G.after(0.25 + n * 0.18, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local list = S.targets(u.team, P, R + 1)
						for i = 1, #list do
							local t = list[i].u
							if t and t.alive then
								G.knock(t, G.flatDir(G.pos(t), P) * 12)
							end
						end
					end, "orizzonte_eventi")
				end
				local bars = {}
				G.after(1.1, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local spec = { { 3.4, 0.25, 0, 5.4 }, { 3.4, 0.25, 0, 0.3 }, { 0.25, 5.2, -1.6, 2.85 }, { 0.25, 5.2, 1.6, 2.85 } }
					for i = 1, 4 do
						local s = spec[i]
						bars[i] = S.part({ size = Vector3.new(s[1], s[2], 0.3), color = GOLD, mat = "Metal", life = L, cf = S.face(P + side * s[3] + UP * s[4], -d) * CFrame.Angles(0, math.pi / 2, 0) })
					end
					local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.show("tint", list[i].u, { c = Color3.fromRGB(255, 40, 30) })
					end
					S.say(P + UP * 7.5, "ROSSO... PIU' ROSSO...", Color3.fromRGB(255, 70, 50), 0.9)
					S.warn(P, 4, 0.8, GOLD)
				end, "orizzonte_eventi")
				G.after(1.95, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "CRACK!", c = GOLD, size = 1.4 })
					S.shake(P, 0.5)
					S.hit(u, P, 4, 8 * k, { knock = 10, up = 26, fx = item.fx, bag = rec })
					for i = 1, #bars do
						local b = bars[i]
						if b.Parent then
							local p0 = b.Position
							local out = G.flatDir(P, p0)
							if out.Magnitude < 0.1 then
								out = UP
							end
							S.fly(b, p0, S.ground(p0 + out * 6), 0.5, 4, function()
								S.fade(b, 0.2)
							end, 2)
						end
					end
					S.anim(0.5, function(a)
						st.r = R * (1 - a) + 0.1
					end, function()
						S.remove(hole)
						S.remove(rim)
						for i = 1, 6 do
							S.remove(arrows[i])
						end
						S.fade(pole, 0.3)
						S.fade(board, 0.3)
					end)
				end, "orizzonte_eventi")
			end, "orizzonte_eventi")
		end,
	}
end
