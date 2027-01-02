-- TESTIMONE DELLA STAFFETTA (stella M, throw): il testimone che vola e ti torna in mano resta. In piu'
-- attorno al nemico spuntano tre manone coi guanti da corsa: "PRONTI... VIA!". Il testimone se lo
-- passano di mano in mano a tutta birra, e ogni passaggio taglia proprio in mezzo, dove sta lui ("PASSA!",
-- "PRESO!"). All'ultimo cambio il guanto che deve ricevere non aspetta: "FALSA PARTENZA!", scatta e frena
-- proprio addosso al nemico. Quello col testimone gli corre dietro, "ASPETTAAA!", e lo tampona: "BONK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOVE = Color3.fromRGB(250, 250, 250)
	local CALLS = { "PASSA!", "PRESO!", "VAI!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or Color3.fromRGB(220, 40, 40)
			local c2 = item.colors[2] or Color3.fromRGB(200, 200, 210)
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
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.4
				local R = 6
				local hands = {}
				for i = 1, 3 do
					local a = (i / 3) * math.pi * 2 + 0.5
					local at = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * 3.2
					local g = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = GLOVE, life = L, cf = CFrame.new(at) })
					local cuff = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1.3, 1.3), color = (i == 2) and c2 or c1, life = L })
					cuff.CFrame = CFrame.lookAt(at, P + UP * 3.2) * CFrame.new(0, 0, 1) * CFrame.Angles(0, math.pi / 2, 0)
					hands[i] = { at = at, g = g, cuff = cuff }
					S.fx("poof", { c = c1, pos = at, r = 1.5 })
				end
				local baton = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.55, 0.55), color = c1, mat = "Metal", life = L })
				baton.CFrame = CFrame.new(hands[1].at)
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 0.62, 0.62), color = c2, mat = "Metal", life = L })
				local bs = { pos = hands[1].at, spin = 0 }
				S.loop(function(dt)
					if not baton.Parent then
						return false
					end
					bs.spin = bs.spin + dt * 14
					local cf = CFrame.new(bs.pos) * CFrame.Angles(0, bs.spin * 0.3, bs.spin)
					baton.CFrame = cf
					cap.CFrame = cf * CFrame.new(1.2, 0, 0)
					return S.alive(rec)
				end, L)
				S.say(P + UP * 8, "PRONTI...", c1, 0.5)
				S.warn(P, 2.6, 1.0, c)
				local function pass(i)
					local a = hands[i].at
					local b = hands[(i % 3) + 1].at
					local mid = P + UP * 2.2
					local seen = {}
					local last = bs.pos
					S.say(hands[i].g, CALLS[i], c1, 0.4)
					S.anim(0.4, function(t)
						if t < 0.5 then
							bs.pos = a:Lerp(mid, t * 2)
						else
							bs.pos = mid:Lerp(b, (t - 0.5) * 2)
						end
						if S.alive(rec) and u.alive then
							S.sweep(u, last, bs.pos, 1.3, 3 * k, { knock = 5, fx = item.fx, bag = rec }, seen)
						end
						last = bs.pos
					end)
				end
				S.seq({
					{ 0.5, function()
						S.show("label", P + UP * 8, { tx = "VIA!", c = c2, size = 1.3 })
					end },
					{ 0.6, function()
						pass(1)
					end },
					{ 1.05, function()
						S.warn(P, 2.6, 0.5, c)
						pass(2)
					end },
					{ 1.5, function()
						S.warn(P, 2.6, 0.5, c)
						pass(3)
					end },
					{ 2.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						-- ULTIMO CAMBIO: il guanto 2 non aspetta e parte prima del passaggio
						local giver, taker = hands[1], hands[2]
						local function place(h, pos, look)
							if h.g.Parent then
								h.g.CFrame = CFrame.new(pos)
								h.cuff.CFrame = CFrame.lookAt(pos, look) * CFrame.new(0, 0, 1) * CFrame.Angles(0, math.pi / 2, 0)
							end
						end
						local stop = P + UP * 3
						S.say(giver.g, "ULTIMO CAMBIO...", c1, 0.6)
						S.warn(P, 3.2, 0.85, c)
						G.after(0.15, function()
							S.show("label", taker.at + UP * 3, { tx = "FALSA PARTENZA!", c = c2, size = 1 })
							local back = taker.at - (P + UP * 3.2 - taker.at).Unit * 2
							S.anim(0.35, function(a)
								-- un passo indietro di slancio, poi scatta e frena proprio sul nemico
								local q = (a < 0.3) and taker.at:Lerp(back, a / 0.3) or back:Lerp(stop, S.ease.out((a - 0.3) / 0.7))
								place(taker, q, q + (stop - taker.at))
							end, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", P + UP * 6, { tx = "SKRRR!", c = c1, size = 0.9 })
								S.fx("poof", { c = c2, pos = P + UP * 0.5, r = 2 })
								S.hit(u, P, 3.2, 3 * k, { knock = 4, fx = item.fx, bag = rec })
							end)
						end, "staffetta falsa")
						G.after(0.45, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.say(giver.g, "ASPETTAAA!", c1, 0.5)
							local from = giver.at
							local behind = stop - (stop - from).Unit * 1.4
							S.anim(0.4, function(a)
								local q = from:Lerp(behind, a * a)
								place(giver, q, stop)
								bs.pos = q + UP * 0.8
							end, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								-- tamponamento sul nemico
								S.show("label", P + UP * 7, { tx = "BONK!", c = c1, size = 1.4 })
								S.show("sparkle", P + UP * 4, { c = c2, n = 8 })
								S.fx("thud", { pos = P, r = 3.6 })
								S.hit(u, P, 3.6, 8 * k, { knock = 20, up = 8, stun = 0.4, fx = item.fx, bag = rec })
								S.fly(taker.g, taker.g.Position, S.ground(P + (stop - from).Unit * 5) + UP, 0.4, 3, nil, 2)
								local top = P + UP * 9
								S.anim(0.6, function(a)
									bs.pos = (P + UP * 3.8):Lerp(top, S.ease.out(a))
								end)
							end)
						end, "staffetta tamponamento")
					end },
					{ 3.3, function()
						for i = 1, 3 do
							S.fade(hands[i].g, 0.3)
							S.fade(hands[i].cuff, 0.3)
						end
						S.fade(baton, 0.3)
						S.fade(cap, 0.3)
					end },
				})
			end, "testimone staffetta")
		end,
	}
end
