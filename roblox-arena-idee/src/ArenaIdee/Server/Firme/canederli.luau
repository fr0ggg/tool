-- CANEDERLI (stella K, throw): la pallona di pane che rotola resta. In piu' davanti a te si monta un
-- PENDOLINO DI CANEDERLI: quattro canederli appesi ai fili in fila verso il nemico. Il primo si tira
-- indietro, "TIC...", lo lasci andare, "TOC!", e l'ultimo della fila schizza via ad arco fino al nemico
-- (cerchio d'avviso), rimbalza e rotola. Poi lo rifa' col canederlo dopo: "ANCORA UNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREAD = Color3.fromRGB(215, 175, 110)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local STRING = Color3.fromRGB(240, 240, 230)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BREAD
			local cD = item.colors[2] or Color3.fromRGB(140, 90, 50)
			local c = G.fxColor(item.fx, cD)
			local fwd = dir or S.dir(u, rec.ps.aim)
			local e0 = S.enemy(u, 55)
			if e0 then
				local dd = G.flatDir(G.pos(u), G.pos(e0))
				if dd.Magnitude > 0.1 then
					fwd = dd
				end
			end
			local side = Vector3.new(-fwd.Z, 0, fwd.X)
			local A = S.ground(G.pos(u) + fwd * 5)
			local HH, D = 6, 1.9
			local L = 4
			local bar = S.part({ size = Vector3.new(0.5, 0.5, D * 5), color = WOOD, mat = "Wood", cf = CFrame.lookAt(A + UP * HH, A + UP * HH + fwd), life = L })
			local postA = S.part({ size = Vector3.new(0.5, HH, 0.5), color = WOOD, mat = "Wood", cf = CFrame.new(A - fwd * D * 2.5 + UP * HH / 2), life = L })
			local postB = S.part({ size = Vector3.new(0.5, HH, 0.5), color = WOOD, mat = "Wood", cf = CFrame.new(A + fwd * D * 2.5 + UP * HH / 2), life = L })
			local balls = {}
			for i = 1, 4 do
				balls[i] = {
					p = S.part({ shape = "Ball", size = Vector3.new(D, D, D), color = cB, mat = "Sand", life = L }),
					s = S.part({ size = Vector3.new(0.12, HH - 2.2, 0.12), color = STRING, life = L }),
					piv = A + UP * HH + fwd * (i - 2.5) * D,
					th = 0,
					gone = false,
				}
			end
			S.loop(function(dt, t)
				if not (S.alive(rec) and bar.Parent) then
					return false
				end
				for i = 1, 4 do
					local b = balls[i]
					if not b.gone then
						local o = (fwd * math.sin(b.th) - UP * math.cos(b.th)) * (HH - 2.2)
						b.p.CFrame = CFrame.new(b.piv + o)
						b.s.CFrame = CFrame.lookAt(b.piv + o / 2, b.piv + o) * CFrame.Angles(math.pi / 2, 0, 0)
					end
				end
				return true
			end, L)
			S.say(bar, "PENDOLINO!", cB, 0.7)
			local function shot(last, t0)
				local b1 = balls[1]
				S.seq({
					{ t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(b1.p, "TIC...", cB, 0.5)
						S.anim(0.4, function(a)
							b1.th = -1.1 * S.ease.out(a)
						end)
						local e = S.enemy(u, 55)
						local P = S.ground(e and G.pos(e) or (A + fwd * 18))
						last.P = P
						S.warn(P, 4, 0.95, c)
					end },
					{ t0 + 0.45, function()
						S.anim(0.2, function(a)
							b1.th = -1.1 * (1 - a * a)
						end)
					end },
					{ t0 + 0.65, function()
						if not (S.alive(rec) and last.P) then
							return
						end
						b1.th = 0
						S.show("label", balls[2].p.Position + UP * 3, { tx = "TOC!", c = cD, size = 1 })
						last.gone = true
						local P = last.P
						local from = last.p.Position
						S.fly(last.p, from, P + UP * D / 2, 0.5, 6, function()
							S.fx("thud", { pos = P, r = 3 })
							S.show("label", P + UP * 6, { tx = "BOING!", c = cB, size = 1.2 })
							if u.alive then
								S.hit(u, P, 4, 9 * k, { knock = 26, up = 6, fx = item.fx, bag = rec })
							end
							local Q = S.ground(P + G.flatDir(A, P) * 6)
							S.fly(last.p, P + UP * D / 2, Q + UP * D / 2, 0.4, 3, function()
								S.fade(last.p, 0.3)
							end, 2)
						end, 3)
						S.fade(last.s, 0.2)
					end },
				})
			end
			shot(balls[4], 0.25)
			S.seq({
				{ 1.9, function()
					S.say(bar, "ANCORA UNO!", cB, 0.7)
				end },
			})
			shot(balls[3], 2.1)
			S.seq({
				{ 3.5, function()
					S.fade(bar, 0.4)
					S.fade(postA, 0.4)
					S.fade(postB, 0.4)
					for i = 1, 2 do
						S.fade(balls[i].p, 0.4)
						S.fade(balls[i].s, 0.4)
					end
				end },
			})
		end,
	}
end
