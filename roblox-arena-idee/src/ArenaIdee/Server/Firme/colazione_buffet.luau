-- COLAZIONE A BUFFET (stella P, build): il tavolo della colazione che cura chi ti sta vicino resta, come
-- sempre. In piu' sul tavolo c'e' una scatola di CEREALI che si rovescia: gli anellini dorati rotolano per
-- terra in fila come tante ruotine fino ai piedi del nemico (TIC TIC TIC). "E ORA IL LATTE!": attorno a lui
-- spunta una scodella gigante e il cartone del latte la riempie, lui galleggia in su con i cereali...
-- poi il latte fa "SCIAAAF!" e trabocca tutto in un'ondata che lo porta via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RING = Color3.fromRGB(235, 175, 60)
	local MILK = Color3.fromRGB(250, 250, 245)
	local BOX = Color3.fromRGB(220, 60, 60)
	local CLOTH = Color3.fromRGB(250, 250, 250)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)
	local NR = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cT = item.colors[1] or CLOTH
			local cR = item.colors[2] or RING
			local c = G.fxColor(item.fx, MILK)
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
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.7
				local T = S.ground(G.pos(u) + d * 4)
				local top = CFrame.lookAt(T + UP * 2.6, T + UP * 2.6 + d)
				local tab = S.part({ size = Vector3.new(4, 0.4, 2.4), color = cT, mat = "Fabric", cf = top, life = L })
				local legs = {
					S.part({ size = Vector3.new(0.3, 2.4, 0.3), color = Color3.fromRGB(150, 100, 60), cf = top * CFrame.new(-1.7, -1.3, 0), life = L }),
					S.part({ size = Vector3.new(0.3, 2.4, 0.3), color = Color3.fromRGB(150, 100, 60), cf = top * CFrame.new(1.7, -1.3, 0), life = L }),
				}
				local box = S.part({ size = Vector3.new(1.4, 2.2, 0.7), color = BOX, life = L })
				local st = { tilt = 0 }
				S.loop(function()
					if not box.Parent then
						return false
					end
					box.CFrame = top * CFrame.new(0, 0.2, 0) * CFrame.Angles(-st.tilt, 0, 0) * CFrame.new(0, 1.1, 0)
					return S.alive(rec)
				end, L)
				S.say(T + UP * 5, "CEREALI!", cR, 0.6)
				S.warn(P, 3, 1.1, cR)
				local rings = {}
				S.seq({
					{ 0.3, function()
						S.anim(0.3, function(a)
							st.tilt = 1.8 * S.ease.out(a)
						end)
						for i = 1, NR do
							G.after(0.05 + i * 0.09, function()
								if not S.alive(rec) then
									return
								end
								local r = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.1, 1.1), color = cR, mat = "Sand", life = L })
								rings[i] = r
								local from = T + d * 1.2 + UP * 3
								local ang = i * math.pi * 2 / NR
								local to = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.2) + UP * 0.55
								local mv = G.flatDir(from, to)
								if mv.Magnitude < 0.1 then
									mv = d
								end
								S.anim(0.75, function(a)
									local p = from:Lerp(to, a)
									p = Vector3.new(p.X, from.Y + (to.Y - from.Y) * math.min(1, a * 3), p.Z)
									r.CFrame = CFrame.lookAt(p, p + mv) * CFrame.Angles(a * 14, 0, 0)
								end)
							end, "colazione_buffet anellino")
						end
					end },
					{ 1.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 4.5, { tx = "TIC TIC TIC!", c = cR, size = 0.9 })
						S.hit(u, P, 3, 4 * k, { knock = 2, slow = 1, fx = item.fx, bag = rec })
					end },
				})
				-- la scodella e il latte
				local bowl, milk, carton, pour
				S.seq({
					{ 1.35, function()
						if not S.alive(rec) then
							return
						end
						bowl = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = cT, transp = 0.1, cf = CFrame.new(P + UP * 0.2) * VERT, life = 2.4 })
						milk = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 7, 7), color = MILK, transp = 0.1, cf = CFrame.new(P + UP * 0.15) * VERT, life = 2.4 })
						carton = S.part({ size = Vector3.new(1.6, 3, 1.6), color = MILK, cf = CFrame.new(P - side * 5 + UP * 5), life = 2.4 })
						S.say(carton, "E ORA IL LATTE!", Color3.fromRGB(80, 140, 230), 0.7)
						S.anim(0.35, function(a)
							local r = 1 + 8 * S.ease.back(a)
							bowl.Size = Vector3.new(2.2 * a, r, r)
							bowl.CFrame = CFrame.new(P + UP * (1.1 * a)) * VERT
						end)
						S.warn(P, 4, 0.9, c)
						S.anim(0.3, function(a)
							carton.CFrame = CFrame.new(P - side * 5 + UP * 5) * CFrame.fromAxisAngle(d, 1.9 * a)
						end)
					end },
					{ 1.7, function()
						if not (milk and milk.Parent) then
							return
						end
						pour = S.part({ shape = "Cylinder", size = Vector3.new(4.5, 0.6, 0.6), color = MILK, life = 0.8,
							cf = CFrame.lookAt(P - side * 3.5 + UP * 3.5, P - side * 2 + UP * 1.2) * CFrame.Angles(0, math.pi / 2, 0) })
						S.anim(0.6, function(a)
							milk.CFrame = CFrame.new(P + UP * (0.15 + 2.1 * a)) * VERT
							for i = 1, NR do
								local r = rings[i]
								if r and r.Parent then
									local ang = i * math.pi * 2 / NR + a * 2
									r.CFrame = CFrame.new(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2.4 + UP * (0.3 + 2.2 * a)) * VERT
								end
							end
						end)
					end },
					{ 2.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "GALLEGGIO!", c = cR, size = 0.9 })
						S.hit(u, P, 4, 3 * k, { knock = 0, up = 14, fx = item.fx, bag = rec })
						S.warn(P, 5, 0.65, c)
					end },
					{ 2.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SCIAAAF!", c = MILK, size = 1.3 })
						S.show("ring", P + UP * 0.5, { c = MILK, r = 7, dur = 0.5 })
						S.show("props", P + UP * 2, { c = MILK, c2 = cR, n = 12, mode = "ball" })
						S.hit(u, P, 5, 8 * k, { knock = 30, up = 8, fx = item.fx, bag = rec })
						for i = 1, NR do
							if rings[i] and rings[i].Parent then
								local p = rings[i].Position
								S.fly(rings[i], p, S.ground(p + (p - P).Unit * 5) + UP * 0.3, 0.5, 3)
							end
						end
					end },
					{ 3.25, function()
						for i = 1, NR do
							if rings[i] then
								S.fade(rings[i], 0.3)
							end
						end
						if bowl then
							S.fade(bowl, 0.3)
							S.fade(milk, 0.3)
							S.fade(carton, 0.3)
						end
						S.fade(tab, 0.4)
						S.fade(legs[1], 0.4)
						S.fade(legs[2], 0.4)
						S.fade(box, 0.4)
					end },
				})
			end, "colazione_buffet")
		end,
	}
end
