-- MOSAICO (stella I, build): il muro di tessere colorate si compone come sempre. In piu' dieci tessere si
-- staccano dal muro ("TIC TIC TIC...") e volano a terra sotto il nemico, dove compongono un PESCE di
-- mosaico con l'occhio d'oro (il cerchio e' l'avviso). Il pesce dimena la coda, "BLUB?", poi salta fuori
-- dal pavimento con un "SPLASH!" che lancia in aria chi c'e' sopra, e ricade a nuoto un po' piu' in la'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	-- le caselle del pesce: { lungo (coda -> testa), lato }
	local CELLS = { { -2, -1 }, { -2, 1 }, { -1, 0 }, { 0, -1 }, { 0, 0 }, { 0, 1 }, { 1, -1 }, { 1, 0 }, { 1, 1 }, { 2, 0 } }
	local T = 1.6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local W = S.ground(spot or S.front(u, 8))
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(60, 200, 200))
			local P, d
			local st = { ctr = nil, pitch = 0, wig = 0, t = 0 }
			local tiles = {}
			local function frame(i)
				local cell = CELLS[i]
				local wob = (cell[1] < 0) and math.sin(st.t * 14) * st.wig * (cell[1] == -2 and 0.6 or 0.3) or 0
				return CFrame.lookAt(st.ctr, st.ctr + d) * CFrame.Angles(st.pitch, wob, 0) * CFrame.new(cell[2] * T, 0, -cell[1] * T)
			end
			S.seq({
				{ 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					P = e and S.ground(G.pos(e)) or S.ground(W + dir * 10)
					d = G.flatDir(W, P)
					if d.Magnitude < 0.1 then
						d = dir
					end
					st.ctr = P + UP * 0.2
					S.warn(P, 5, 1.4, c)
					S.say(W + UP * 7, "TIC TIC TIC...", c, 0.9)
					for i = 1, #CELLS do
						local col = (i == 10) and GOLD or item.colors[(i % 3) + 1] or c
						local t = S.part({ size = Vector3.new(T * 0.92, 0.3, T * 0.92), color = col, mat = "Glass", life = 3.6, cf = CFrame.new(W + UP * 4) })
						tiles[i] = t
						G.after((i - 1) * 0.06, function()
							if t.Parent and st.ctr then
								S.fly(t, W + UP * (2 + (i % 4)), frame(i).Position, 0.45, 3, function()
									if t.Parent then
										t.CFrame = frame(i)
									end
								end, 1)
							end
						end, "mosaico")
					end
				end },
				-- il pesce si muove: coda che dimena, poi il salto
				{ 1.3, function()
					if not (S.alive(rec) and P) then
						return
					end
					st.wig = 1
					S.say(P + UP * 3, "BLUB?", GOLD, 0.6)
					S.loop(function(dt, t)
						st.t = t
						if not (tiles[1].Parent and st.ctr) then
							return false
						end
						for i = 1, #tiles do
							if tiles[i].Parent then
								tiles[i].CFrame = frame(i)
							end
						end
						return true
					end, 2.3)
				end },
				{ 1.75, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					S.show("label", P + UP * 6, { tx = "SPLASH!", c = c, size = 1.3 })
					S.fx("geyser", { c = c, pos = P, r = 3 })
					S.hit(u, P, 5, 8 * k, { knock = 8, up = 28, fx = item.fx, bag = rec })
					local L = P + d * 5
					S.warn(L, 4, 0.6, GOLD)
					local A = P + UP * 0.2
					S.anim(0.6, function(a)
						st.ctr = A + d * (5 * a) + UP * (7 * 4 * a * (1 - a))
						st.pitch = 0.9 - 1.8 * a
					end, function()
						st.pitch = 0
						st.wig = 0
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("ring", L + UP * 0.3, { c = c, r = 5, dur = 0.4 })
						S.show("props", L + UP, { c = c, c2 = GOLD, n = 10, mode = "cube", size = 0.5 })
						S.hit(u, L, 4, 4 * k, { knock = 12, stun = 0.6, fx = item.fx, bag = rec })
					end)
				end },
				{ 2.9, function()
					for i = 1, #tiles do
						S.fade(tiles[i], 0.4)
					end
				end },
			})
		end,
	}
end
