-- NON DISTURBARE (stella P, shield): appendi il cartellino e nessuno entra nella tua cupola, come sempre.
-- In piu' sopra il nemico si appende a un filo un CARTELLINO "NON DISTURBARE" gigante, rosso e bianco. Si
-- tira indietro verso di te come un pendolo, "SSSST!" (il cerchio e' l'avviso), e oscilla giu': "SCIAFF!",
-- spazzando via il disturbatore. Torna indietro dall'altra parte, "HO DETTO NON DISTURBARE!", e lo
-- ricolpisce ancora piu' forte. Se nel frattempo qualcuno ti ha colpito, e' piu' arrabbiato e picchia di piu'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local ROPE = Color3.fromRGB(60, 50, 45)
	local LR = 9

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, cR)
			local L = 3.6
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or S.front(u, 14))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u)
			end
			local pivot = P + UP * (LR + 2.6)
			local base = CFrame.lookAt(pivot, pivot + d)
			local board = S.part({ size = Vector3.new(3.4, 4.6, 0.35), color = cR, life = L })
			local stripe = S.part({ size = Vector3.new(3.45, 0.9, 0.4), color = cW, life = L })
			local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.4, 1.4), color = cW, life = L })
			local rope = S.part({ size = Vector3.new(0.15, LR, 0.15), color = ROPE, life = L })
			local knot = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), cf = CFrame.new(pivot), color = ROPE, life = L })
			local st = { ang = -15, angry = 0 }
			S.loop(function()
				if not board.Parent then
					return false
				end
				local rot = base * CFrame.Angles(math.rad(st.ang), 0, 0)
				rope.CFrame = rot * CFrame.new(0, -LR / 2, 0)
				local bcf = rot * CFrame.new(0, -LR, 0)
				ring.CFrame = bcf * CFrame.Angles(0, math.pi / 2, 0)
				board.CFrame = bcf * CFrame.new(0, -2.4, 0)
				stripe.CFrame = bcf * CFrame.new(0, -2.4, 0)
				return true
			end, L)
			S.say(pivot, "NON DISTURBARE!", cR, 0.8)
			local stop = S.onHurt(u, function()
				st.angry = st.angry + 1
			end, 1.6)
			S.anim(0.5, function(a)
				st.ang = -15 - 65 * S.ease.out(a)
			end)
			S.warn(P, 3.6, 0.9, c)
			local function swing(at, a0, a1, dmg, word, dirSign, stun)
				G.after(at, function()
					if not u.alive then
						return
					end
					local hit = false
					S.anim(0.4, function(a)
						st.ang = a0 + (a1 - a0) * S.ease.inOut(a)
						if not hit and a >= 0.5 then
							hit = true
							S.show("label", P + UP * 6, { tx = word, c = cR, size = 1.2 })
							S.show("smoke", P + UP, { c = cW, n = 3 })
							local _, list = S.hit(u, P, 3.6, dmg * k, { knock = 0, up = 6, stun = stun, fx = item.fx, bag = bag })
							for j = 1, #list do
								G.knock(list[j].u, d * dirSign * 38)
							end
						end
					end)
				end, "cartellino colpo")
			end
			G.after(0.55, function()
				S.say(board, "SSSST!", cW, 0.5)
			end, "cartellino sst")
			swing(0.75, -80, 70, 5, "SCIAFF!", 1, nil)
			G.after(1.3, function()
				stop()
				S.warn(P, 3.6, 0.85, c)
				S.say(board, (st.angry > 0) and "ADESSO BASTA!" or "HO DETTO NON DISTURBARE!", cR, 0.8)
			end, "cartellino avviso")
			G.after(1.95, function()
				swing(0, 70, -80, 6 + math.min(st.angry, 3) * 2, "STRA-SCIAFF!", -1, 0.5)
			end, "cartellino ritorno")
			G.after(2.6, function()
				S.say(board, "GRAZIE.", cW, 0.6)
				S.anim(0.5, function(a)
					st.ang = -80 + 80 * S.ease.out(a)
				end)
			end, "cartellino fine")
			G.after(3.1, function()
				S.fade(board, 0.4)
				S.fade(stripe, 0.4)
				S.fade(ring, 0.4)
				S.fade(rope, 0.4)
				S.fade(knot, 0.4)
			end, "cartellino via")
		end,
	}
end
