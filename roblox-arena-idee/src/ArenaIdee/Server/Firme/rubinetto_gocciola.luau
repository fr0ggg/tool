-- RUBINETTO CHE GOCCIOLA (stella S, strike): la goccia enorme che cade in testa al nemico resta. In piu' sopra
-- di lui resta sospeso un RUBINETTO DISPETTOSO che lo segue dappertutto: "plic!"... "plic!"... "plic!", una
-- goccina alla volta proprio sulla testa (ogni goccia ha il suo cerchietto), e sotto i suoi piedi la pozzetta
-- si allarga. La manopola prova a chiudersi da sola, "IIIK! NON SI CHIUDE!", e il rubinetto, offeso, prepara
-- la goccia piu' grassa di tutte: "PLOOOC!", che cade nella pozza e la fa saltare in un'onda tutta intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHROME = Color3.fromRGB(205, 215, 225)
	local WATER = Color3.fromRGB(120, 200, 255)
	local H = 9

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
				local e = S.enemy(u, 55)
				if not e then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WATER
				local cC = CHROME
				local c = G.fxColor(item.fx, cW)
				local L = 3.6
				local pipe = S.part({ size = Vector3.new(0.8, 0.8, 3), color = cC, mat = "Metal", life = L })
				local spout = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.7, 0.7), color = cC, mat = "Metal", life = L })
				local knob = S.part({ size = Vector3.new(2, 0.3, 0.4), color = cC, mat = "Metal", life = L })
				local knob2 = S.part({ size = Vector3.new(0.4, 0.3, 2), color = cC, mat = "Metal", life = L })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = cW, mat = "Glass", transp = 0.3, life = L })
				-- at = punto a terra sotto il rubinetto, turn = manopola, shake = tremolio, pr = raggio della pozza
				local st = { at = S.ground(G.pos(e)), turn = 0, shake = 0, pr = 0.5, follow = true }
				S.loop(function(dt, t)
					if not pipe.Parent then
						return false
					end
					if st.follow and e.alive then
						st.at = st.at:Lerp(S.ground(G.pos(e)), math.min(1, dt * 6))
					end
					local top = st.at + UP * H + Vector3.new(math.sin(t * 50) * st.shake, 0, 0)
					pipe.CFrame = CFrame.new(top + Vector3.new(0, 0, 1.2))
					spout.CFrame = CFrame.new(top - UP * 0.5) * CFrame.Angles(0, 0, math.pi / 2)
					local kcf = CFrame.new(top + UP * 0.6 + Vector3.new(0, 0, 1.6)) * CFrame.Angles(0, st.turn, 0)
					knob.CFrame = kcf
					knob2.CFrame = kcf
					pool.Size = Vector3.new(0.12, st.pr * 2, st.pr * 2)
					pool.CFrame = CFrame.new(st.at + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2)
					return S.alive(rec)
				end, L)
				S.say(st.at + UP * (H + 2), "plic...", cW, 0.6)
				local function drip(t0, i, big)
					local P
					G.after(t0, function()
						if not (S.alive(rec) and u.alive and e.alive) then
							return
						end
						st.follow = false
						P = st.at
						S.warn(P, big and 5 or 2.5, big and 0.65 or 0.55, c)
					end, "goccia avviso")
					G.after(t0 + 0.3, function()
						if not P then
							return
						end
						local s = big and 2.2 or 0.7
						local drop = S.part({ shape = "Ball", size = Vector3.new(s, s * 1.2, s), color = cW, mat = "Glass", transp = 0.2, life = 0.5 })
						S.fly(drop, P + UP * (H - 1.2), P + UP * 0.5, big and 0.35 or 0.25, 0)
					end, "goccia cade")
					G.after(t0 + (big and 0.65 or 0.55), function()
						if not (P and S.alive(rec) and u.alive) then
							return
						end
						st.follow = not big
						if big then
							st.shake = 0
							S.show("label", P + UP * 7, { tx = "PLOOOC!", c = c, size = 1.4 })
							S.show("ring", P + UP, { c = cW, r = 6 })
							S.fx("geyser", { c = cW, pos = P, r = 3 })
							S.hit(u, P, 5, 9 * k, { knock = 32, up = 9, stun = 0.5, fx = item.fx, bag = rec })
							S.anim(0.3, function(a)
								st.pr = 4.5 + 2 * a
							end)
						else
							S.show("label", P + UP * (4 + i), { tx = "plic!", c = cW, size = 0.5 + i * 0.15 })
							S.hit(u, P, 2.5, 2.5 * k, { knock = 1, slow = 0.6, fx = item.fx, bag = rec })
							S.anim(0.2, function(a)
								st.pr = st.pr + 0.05
							end)
						end
					end, "goccia colpo")
				end
				drip(0.1, 1, false)
				drip(0.7, 2, false)
				drip(1.3, 3, false)
				G.after(1.4, function()
					if not S.alive(rec) then
						return
					end
					S.say(st.at + UP * (H + 2), "IIIK! NON SI CHIUDE!", cC, 0.7)
					S.anim(0.5, function(a)
						st.turn = math.sin(a * math.pi * 3) * 0.8
					end)
				end, "rubinetto manopola")
				G.after(2.0, function()
					if S.alive(rec) then
						st.shake = 0.15
						S.say(st.at + UP * (H + 2), "ADESSO VI FACCIO VEDERE...", cW, 0.6)
					end
				end, "rubinetto offeso")
				drip(2.0, 4, true)
				G.after(3.0, function()
					S.say(st.at + UP * (H + 2), "...plic.", cW, 0.5)
					S.fade(pipe, 0.4)
					S.fade(spout, 0.4)
					S.fade(knob, 0.4)
					S.fade(knob2, 0.4)
					S.fade(pool, 0.5)
				end, "rubinetto fine")
			end, "rubinetto_gocciola")
		end,
	}
end
