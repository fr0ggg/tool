-- SBRIGATI (stella T, buff): tu e gli amici vicini correte piu' veloci, come sempre. In piu' salta fuori un
-- CRONOMETRO CON LE GAMBE tutto trafelato: "PRESTO PRESTO! SIAMO IN RITARDO!". Corre a perdifiato in tondo
-- attorno al nemico, sempre piu' veloce, e la nuvola di polvere che si lascia dietro gli da' una sberla a ogni
-- giro (il cerchio e' l'avviso). Al terzo giro si preme da solo il pulsante: "CLIC! TEMPO!", inchioda di
-- colpo e la frenata spara un'onda di polvere che butta il nemico per aria. Poi riparte di corsa: "CIAO, HO FRETTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local DUST = Color3.fromRGB(200, 180, 140)
	local R, LL = 5.5, 1.8

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 4
		local body = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 3.2, 3.2), color = cR, life = L })
		local face = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.7, 2.7), color = cW, life = L })
		local hand = S.part({ size = Vector3.new(0.15, 1.2, 0.15), color = Color3.fromRGB(30, 30, 30), life = L })
		local btn = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.7, 0.7), color = cR, mat = "Metal", life = L })
		local legs = { S.part({ size = Vector3.new(0.35, LL, 0.35), color = cR, life = L }), S.part({ size = Vector3.new(0.35, LL, 0.35), color = cR, life = L }) }
		-- st.a = angolo sul giro, st.r = distanza dal nemico, st.run = gambe che corrono, st.press = pulsante giu'
		local a0 = math.atan2(-d.Z, -d.X)
		local st = { a = a0, r = 11, run = true, press = 0, y = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local out = Vector3.new(math.cos(st.a), 0, math.sin(st.a))
			local tan = Vector3.new(-out.Z, 0, out.X)
			local base = S.ground(P + out * st.r)
			local ctr = base + UP * (LL + 1.6 + st.y + (st.run and math.abs(math.sin(t * 20)) * 0.3 or 0))
			local cf = CFrame.fromMatrix(ctr, out, UP)
			body.CFrame = cf
			face.CFrame = cf * CFrame.new(0.35, 0, 0)
			hand.CFrame = cf * CFrame.new(0.55, 0, 0) * CFrame.Angles(-t * 9, 0, 0) * CFrame.new(0, 0.5, 0)
			btn.CFrame = cf * CFrame.new(0, 1.85 - st.press * 0.3, 0) * CFrame.Angles(0, 0, math.pi / 2)
			for j = 1, 2 do
				local hip = ctr - UP * 1.4 + out * (j == 1 and 0.6 or -0.6)
				local sw = st.run and math.sin(t * 24 + j * math.pi) * 0.9 or 0
				local foot = hip - UP * LL + tan * sw
				legs[j].CFrame = CFrame.lookAt((hip + foot) / 2, foot) * CFrame.Angles(math.pi / 2, 0, 0)
			end
			return u.alive
		end, L)
		S.say(body, "PRESTO PRESTO! SIAMO IN RITARDO!", cR, 1.1)
		S.anim(0.5, function(a)
			st.r = 11 - (11 - R) * a
		end)
		S.warn(P, R, 1.2, c)
		-- tre giri sempre piu' veloci (1.0 s, 0.75 s, 0.55 s): a ogni giro una sberla di polvere
		local laps = { 1.0, 0.75, 0.55 }
		local t0 = 0.5
		for i = 1, 3 do
			local dur = laps[i]
			local start = t0
			G.after(start, function()
				if not body.Parent then
					return
				end
				local from = st.a
				S.anim(dur, function(a)
					st.a = from + a * math.pi * 2
				end, function()
					if not u.alive then
						return
					end
					S.show("smoke", P + UP * 1, { c = DUST, n = 8, r = R })
					S.show("label", P + UP * (5 + i), { tx = i == 3 and "ULTIMO GIRO!" or "FIUUU!", c = cR, size = 0.8 })
					S.hit(u, P, R, 2.5 * k, { knock = 3, fx = item.fx, bag = bag })
				end)
			end, "sbrigati")
			t0 = t0 + dur
		end
		S.seq({
			{ 2.1, function()
				S.warn(P, R + 0.5, 0.75, c)
			end },
			{ 2.85, function()
				st.run = false
				S.anim(0.12, function(a)
					st.press = a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "CLIC! TEMPO!", c = cR, size = 1.3 })
				S.show("ring", P + UP * 0.5, { c = DUST, r = R + 1 })
				S.hit(u, P, R + 0.5, 8 * k, { knock = 8, up = 30, fx = item.fx, bag = bag })
			end },
			{ 3.25, function()
				st.run = true
				S.say(body, "CIAO, HO FRETTA!", cR, 0.7)
				S.anim(0.6, function(a)
					st.r = R + 16 * a
				end)
			end },
			{ 3.7, function()
				S.fade(body, 0.25)
				S.fade(face, 0.25)
				S.fade(hand, 0.25)
				S.fade(btn, 0.25)
				S.fade(legs[1], 0.25)
				S.fade(legs[2], 0.25)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "sbrigati")
		end,
	}
end
