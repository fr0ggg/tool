-- PALLA DELLE RISPOSTE (stella M, buff): ti carica come sempre. In piu' la palla nera vola sopra la testa del
-- nemico e gli fa la domanda: "CE LA FARAI?". Si scuote tutta, nella finestrella blu gira il triangolino
-- e salta fuori una risposta buffa. Se e' sicura ("SENZA DUBBIO: NO!") gli piomba in testa con un BONK
-- solo e forte (il cerchio e' l'avviso). Se dice "RIPROVA PIU' TARDI..." si riscuote e lo picchia due volte.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 35)
	local BLUE = Color3.fromRGB(60, 120, 255)
	local SURE = { "SENZA DUBBIO: NO!", "LE STELLE DICONO BONK", "DIREI PROPRIO DI NO", "CHIEDILO AL BERNOCCOLO" }

	local function ask(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLACK
		local cW = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cW)
		local L = 3.6
		local ball = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = cB, mat = "Glass", life = L })
		local win = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1.6, 1.6), color = cW, neon = true, life = L })
		local tri = S.part({ shape = "Wedge", size = Vector3.new(0.1, 0.7, 0.7), color = Color3.fromRGB(240, 240, 255), neon = true, life = L })
		local st = { pos = G.pos(u) + UP * 5, shake = 0, roll = 0, spin = 0 }
		S.loop(function(dt, t)
			if not ball.Parent then
				return false
			end
			st.spin = st.spin + st.roll * (dt or 0.03)
			local look = G.flatDir(st.pos, G.pos(u))
			if look.Magnitude < 0.1 then
				look = Vector3.new(0, 0, 1)
			end
			local p = st.pos + Vector3.new(math.sin(t * 40), math.cos(t * 33), 0) * 0.35 * st.shake
			local cf = CFrame.lookAt(p, p + look)
			ball.CFrame = cf
			win.CFrame = cf * CFrame.new(0, 0, -1.6) * CFrame.Angles(0, math.pi / 2, 0)
			tri.CFrame = cf * CFrame.new(0, 0, -1.72) * CFrame.Angles(0, math.pi / 2, st.spin)
			return true
		end, L)
		local P = S.ground(G.pos(e))
		local top = P + UP * 9
		local from = st.pos
		S.anim(0.45, function(a)
			st.pos = from:Lerp(top, S.ease.out(a)) + UP * 3 * math.sin(a * math.pi)
		end)
		local sure = math.random() < 0.5
		local function drop(at, dmg, last)
			G.after(at, function()
				if not (u.alive and ball.Parent) then
					return
				end
				S.anim(0.18, function(a)
					st.pos = top:Lerp(P + UP * 2.2, a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "BONK!", c = cW, size = last and 1.4 or 1 })
					S.fx("thud", { pos = P, r = 3 })
					S.hit(u, P, 3.6, dmg * k, { knock = last and 20 or 4, up = last and 10 or 4, stun = last and 0.8 or 0.4, fx = item.fx, bag = bag })
					S.anim(0.3, function(a)
						st.pos = (P + UP * 2.2):Lerp(top, S.ease.out(a))
					end)
				end)
			end, "responsi bonk")
		end
		S.seq({
			{ 0.45, function()
				S.say(ball, "CE LA FARAI?", cW, 0.8)
				st.shake = 1
				st.roll = 25
				if sure then
					S.warn(P, 3.6, 1.15, c)
				end
			end },
			{ 1.05, function()
				st.shake = 0
				st.roll = 0
				if sure then
					S.show("bubble", ball, { tx = SURE[math.random(1, #SURE)], c = cW, dur = 1.2 })
				else
					S.show("bubble", ball, { tx = "RIPROVA PIU' TARDI...", c = cW, dur = 0.8 })
				end
			end },
			{ 1.45, function()
				if not sure then
					st.shake = 1
					st.roll = 30
					S.say(ball, "...OK, ADESSO!", cW, 0.6)
					S.warn(P, 3.6, 0.65, c)
				end
			end },
		})
		if sure then
			drop(1.45, 10, true)
		else
			drop(1.95, 5, false)
			G.after(2.15, function()
				st.shake = 0
				S.warn(P, 3.6, 0.55, c)
			end, "responsi avviso")
			drop(2.6, 6, true)
		end
		G.after(3.2, function()
			S.fade(ball, 0.3)
			S.fade(win, 0.3)
			S.fade(tri, 0.3)
		end, "responsi via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			ask(ps, item)
		end,
	}
end
