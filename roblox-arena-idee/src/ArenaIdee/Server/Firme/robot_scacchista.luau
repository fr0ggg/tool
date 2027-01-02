-- ROBOT SCACCHISTA (stella N, strike): i tre colpi calcolati restano. In piu' accanto a te compare il re
-- degli scacchi meccanico con l'orologio da torneo, e sotto il nemico si stende una scacchiera coi pezzi
-- (il cerchio e' l'avviso). "CALCOLO LA MOSSA PERFETTA...": la barra si riempie, "99%... PERDO.". Allora
-- schiaccia l'orologio, "TAC!", e fa l'unica mossa che gli resta: "RIBALTO TUTTO!". La scacchiera si
-- ribalta come un coperchio e fa volare in aria il nemico e i pezzi. Poi, tutto serio: "PATTA?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local N = 4
	local T = 1.6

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
			local cD = item.colors[1] or Color3.fromRGB(30, 30, 35)
			local cL = item.colors[2] or Color3.fromRGB(240, 240, 235)
			local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 80))
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local R = S.ground(G.pos(u) - side * 4 + dir * 1)
			local L = 4.2
			local king = S.model(item, { height = 4.5 })
			S.place(king, S.face(R, dir))
			S.remove(king, L)
			local clock = S.part({ size = Vector3.new(2, 1, 0.8), color = Color3.fromRGB(120, 80, 40), life = L, cf = S.face(R + dir * 2 + UP * 0.5, dir) })
			local btn = S.part({ size = Vector3.new(0.5, 0.3, 0.5), color = Color3.fromRGB(220, 50, 50), life = L, cf = clock.CFrame * CFrame.new(-0.5, 0.65, 0) })
			S.say(king, "CALCOLO LA MOSSA PERFETTA...", cL, 0.9)
			S.show("meter", R + UP * 6.5, { tx = "CALCOLO", c = c, dur = 1.1 })
			local P, F, d
			local tiles, pieces = {}, {}
			local st = { ang = 0, drop = 0 }
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				P = S.ground(e and G.pos(e) or spot)
				d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				F = S.face(P, d)
				for i = 1, N do
					for j = 1, N do
						local col = ((i + j) % 2 == 0) and cD or cL
						tiles[#tiles + 1] = { p = S.part({ size = Vector3.new(2, 0.3, 2), color = col, life = L }), x = (i - 2.5) * 2, z = (j - 2.5) * 2 }
					end
				end
				for i = 1, 3 do
					local col = (i == 2) and cD or cL
					pieces[i] = { p = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.9, 0.9), color = col, life = L }), x = (i - 2) * 2.6, z = -1 - (i % 2) * 2 }
				end
				S.warn(P, 5, T, c)
				S.loop(function()
					if not (tiles[1].p.Parent and S.alive(rec)) then
						return false
					end
					local H = F * CFrame.new(0, 0.15 + st.drop, -4) * CFrame.Angles(-st.ang, 0, 0)
					for n = 1, #tiles do
						local tl = tiles[n]
						tl.p.CFrame = H * CFrame.new(tl.x, 0, tl.z + 4)
					end
					for n = 1, #pieces do
						local pc = pieces[n]
						if not pc.free then
							pc.p.CFrame = H * CFrame.new(pc.x, 0.85, pc.z + 4) * CFrame.Angles(0, 0, math.pi / 2)
						end
					end
					return true
				end, L)
			end, "scacchista scacchiera")
			S.seq({
				{ 1.0, function()
					S.say(king, "99%... PERDO.", cL, 0.6)
				end },
				{ 1.4, function()
					if not P then
						return
					end
					S.anim(0.1, function(a)
						btn.CFrame = clock.CFrame * CFrame.new(-0.5, 0.65 - a * 0.2, 0)
					end)
					S.show("label", clock.Position + UP * 2.5, { tx = "TAC!", c = c, size = 0.8 })
					S.say(king, "ALLORA... RIBALTO TUTTO!", cL, 0.7)
				end },
				{ 1.85, function()
					if not (P and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.35, function(a)
						st.ang = 2.9 * S.ease.out(a)
					end)
					for n = 1, #pieces do
						local pc = pieces[n]
						pc.free = true
						local from = pc.p.Position
						S.fly(pc.p, from, S.ground(P + d * (6 + n * 2) + Vector3.new(-d.Z, 0, d.X) * (n - 2) * 4) + UP * 0.6, 0.8, 9, function()
							S.fade(pc.p, 0.4)
						end, 2)
					end
					S.show("label", P + UP * 7, { tx = "RIBALTONE!", c = c, size = 1.4 })
					S.shake(P, 0.6)
					S.hit(u, P, 5, 11 * k, { knock = 16, up = 26, fx = item.fx, bag = rec })
				end },
				{ 2.6, function()
					for n = 1, #tiles do
						S.fade(tiles[n].p, 0.5)
					end
					S.say(king, "...PATTA?", cL, 0.7)
				end },
				{ 3.6, function()
					S.fade(king, 0.4)
					S.fade(clock, 0.4)
					S.fade(btn, 0.4)
				end },
			})
		end,
	}
end
