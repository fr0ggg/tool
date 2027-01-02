-- RACCHETTONE CON LA PALLINA (stella O, shoot): la pallina legata all'elastico parte e torna a ripetizione,
-- come sempre. Al primo colpo e poi ogni otto accanto a te spunta il RACCHETTONE GIGANTE e comincia il
-- record: "TAC TAC TAC", sempre piu' veloce, finche' l'elastico non ce la fa piu': "SNAP!". Il pezzo
-- d'elastico rotto schiocca come una frusta lungo la striscia accesa fino al nemico, e la pallina, finita
-- in cielo, gli ricade in testa sul cerchio d'avviso: "BOING!". "...ERA IL MIO RECORD!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUBBER = Color3.fromRGB(240, 220, 200)

	local function record(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[1] or Color3.fromRGB(190, 140, 80)
		local cB = item.colors[2] or Color3.fromRGB(220, 40, 50)
		local c = G.fxColor(item.fx, cB)
		local L = 3.2
		local paddle = S.part({ size = Vector3.new(2.6, 3.4, 0.3), color = cW, mat = "Wood", life = L })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(2, 0.5, 0.5), color = cW, mat = "Wood", life = L })
		local ball = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cB, life = L })
		local band = S.part({ size = Vector3.new(0.1, 0.1, 1), color = RUBBER, life = L })
		local st = { freq = 6, ph = 0, snapped = false, bpos = nil, done = false }
		local function pcf()
			local d = S.dir(u, ps.aim)
			local side = Vector3.new(-d.Z, 0, d.X)
			return S.face(u.root.Position + side * 2.5 + UP * 1.5 + d * 1.5, d), d
		end
		S.loop(function(dt)
			if st.done or not (paddle.Parent and u.alive) then
				return false
			end
			local cf, d = pcf()
			paddle.CFrame = cf * CFrame.Angles(math.sin(st.ph) * 0.15, 0, 0)
			handle.CFrame = cf * CFrame.new(0, -2.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
			if not st.snapped then
				st.ph = st.ph + dt * st.freq
				local out = 0.6 + 3.4 * math.abs(math.sin(st.ph))
				local bp = cf.Position + d * out
				ball.CFrame = CFrame.new(bp)
				band.Size = Vector3.new(0.1, 0.1, math.max(0.2, out - 0.4))
				band.CFrame = CFrame.lookAt((cf.Position + bp) / 2, bp)
			elseif st.bpos then
				ball.CFrame = CFrame.new(st.bpos)
			end
			return true
		end, L)
		S.show("meter", u.root.Position + UP * 6, { tx = "TAC TAC", c = cB, dur = 0.9 })
		S.anim(0.9, function(a)
			st.freq = 6 + a * 30
		end)
		local P
		G.after(0.9, function()
			if not (u.alive and w.item == item) then
				return
			end
			st.snapped = true
			local from = ball.Position
			S.show("label", from + UP * 3, { tx = "SNAP!", c = RUBBER, size = 1.1 })
			S.anim(0.4, function(a)
				st.bpos = from + UP * 40 * a
			end)
			-- l'elastico rotto si stende fino al nemico: la striscia accesa e' l'avviso della frusta
			P = S.ground(e.alive and G.pos(e) or from)
			local A = S.ground(paddle.Position)
			band.Size = Vector3.new(0.15, 0.15, (P - A).Magnitude)
			band.CFrame = CFrame.lookAt((A + P) / 2 + UP * 0.3, P + UP * 0.3)
			S.part({ size = Vector3.new(2.4, 0.1, (P - A).Magnitude), color = c, neon = true, transp = 0.6, life = 0.6, cf = CFrame.lookAt((A + P) / 2 + UP * 0.1, P + UP * 0.1) })
			G.after(0.6, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 4, { tx = "FRUSTATA!", c = RUBBER, size = 0.9 })
				S.anim(0.25, function(a)
					if band.Parent then
						band.CFrame = CFrame.lookAt((A + P) / 2 + UP * (0.3 + math.sin(a * math.pi * 3) * 1.5), P + UP * 0.3)
					end
				end)
				S.sweep(u, A + UP, P + UP, 1.5, 3 * k, { knock = 4, slow = 1.2, fx = item.fx, bag = w }, {})
			end, "elastico frusta")
		end, "elastico snap")
		-- la pallina ricade: cerchio fermo per 0,7 s
		G.after(1.55, function()
			if not (u.alive and w.item == item and P) then
				return
			end
			if e.alive then
				P = S.ground(G.pos(e))
			end
			S.warn(P, 3.2, 0.7, c)
			S.say(P + UP * 9, "OCCHIO SOPRA!", cB, 0.6)
		end, "pallina avviso")
		G.after(2.25, function()
			if not (u.alive and w.item == item and P) then
				return
			end
			local top = P + UP * 30
			S.anim(0.15, function(a)
				st.bpos = top:Lerp(P + UP * 0.6, a)
			end, function()
				S.show("label", P + UP * 5, { tx = "BOING!", c = cB, size = 1.3 })
				S.hit(u, P, 3.2, 7 * k, { knock = 6, up = 12, stun = 0.4, fx = item.fx, bag = w })
				S.fx("pop", { c = cB, pos = P + UP, r = 2.5 })
				local bounce = P + UP * 0.6
				S.anim(0.6, function(a)
					st.bpos = bounce + Vector3.new(a * 8, math.sin(a * math.pi) * 6, 0)
				end)
				S.say(paddle, "...ERA IL MIO RECORD!", cW, 0.7)
			end)
		end, "pallina boing")
		G.after(3, function()
			st.done = true
			S.fade(paddle, 0.2)
			S.fade(handle, 0.2)
			S.fade(ball, 0.2)
			S.fade(band, 0.2)
		end, "racchettone via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 8 ~= 1 then
				return
			end
			record(ps, item, w)
		end,
	}
end
