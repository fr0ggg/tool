-- SCHIUMA (stella R, aura): la montagna di schiuma in cui si affonda e non si salta piu' resta. In piu'
-- attorno al nemico la schiuma si costruisce una CASETTA: un giro di palle di schiuma, poi un altro piu'
-- stretto, poi il tetto (il cerchio avvisa) e lui resta chiuso dentro: "CASETTA DI SCHIUMA!". Spunta pure il
-- comignolo, che sbuffa bollicine. Dentro pero' la schiuma continua a gonfiarsi (barra PRESSIONE), la
-- casetta si stiracchia tutta... e "POUF!": scoppia e lo lancia in aria tra mille fiocchi di schiuma.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(250, 252, 255)
	local CHIMNEY = Color3.fromRGB(235, 120, 110)

	local function house(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or FOAM
		local cB = item.colors[2] or Color3.fromRGB(180, 225, 255)
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local L = 3.4
		-- posizioni delle palle: 8 in basso, 5 in mezzo, 1 in cima
		local spots = {}
		for i = 1, 8 do
			local a = i / 8 * math.pi * 2
			spots[#spots + 1] = { Vector3.new(math.cos(a) * 3.6, 1.4, math.sin(a) * 3.6), 3.2 }
		end
		for i = 1, 5 do
			local a = i / 5 * math.pi * 2 + 0.3
			spots[#spots + 1] = { Vector3.new(math.cos(a) * 2.4, 3.9, math.sin(a) * 2.4), 3 }
		end
		spots[#spots + 1] = { Vector3.new(0, 5.8, 0), 3.4 }
		local balls = {}
		for i = 1, #spots do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(0.1, 0.1, 0.1), color = (i % 3 == 0) and cB or cF, mat = "Fabric", transp = 1, life = L })
		end
		local chimney = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = CHIMNEY, transp = 1, life = L })
		-- st.g[i]: crescita della palla i; st.swell: gonfiore; st.burst: palle che volano via
		local st = { g = {}, swell = 0, burst = 0 }
		for i = 1, #spots do
			st.g[i] = 0
		end
		S.loop(function(dt, t)
			if not chimney.Parent then
				return false
			end
			local wob = st.swell * 0.25 * math.sin(t * 20)
			for i = 1, #spots do
				local off, sz = spots[i][1], spots[i][2]
				local s = sz * st.g[i] * (1 + st.swell * 0.35 + wob)
				balls[i].Size = Vector3.new(s, s, s)
				balls[i].CFrame = CFrame.new(P + Vector3.new(off.X, 0, off.Z) * (1 + st.swell * 0.25 + st.burst * 3) + UP * (off.Y * (1 + st.swell * 0.2) + st.burst * 4))
			end
			chimney.CFrame = CFrame.new(P + Vector3.new(1.2, 7.2 + st.swell * 1.2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.warn(P, 4.6, 0.9, c)
		S.say(P + UP * 9, "SCHIUMA... SCHIUMA...", cB, 0.8)
		-- le palle spuntano una alla volta, dal basso verso l'alto
		for i = 1, #spots do
			S.seq({
				{ 0.1 + i * 0.065, function()
					balls[i].Transparency = 0.05
					S.anim(0.2, function(a)
						st.g[i] = S.ease.back(a)
					end)
				end },
			})
		end
		S.seq({
			{ 1.0, function()
				S.show("label", P + UP * 9, { tx = "CASETTA DI SCHIUMA!", c = cB, size = 1 })
				chimney.Transparency = 0
				S.anim(0.2, function(a)
					chimney.Size = Vector3.new(1.6 * a + 0.1, 1, 1)
				end)
				if u.alive then
					S.hit(u, P, 4, 3 * k, { knock = 0, stun = 1.2, slow = 2, fx = item.fx, bag = bag })
				end
			end },
			{ 1.3, function()
				S.show("props", P + UP * 8.5, { c = cF, n = 4, mode = "ball" })
				S.show("meter", P + UP * 10, { tx = "PRESSIONE", c = cB, dur = 0.9 })
				S.warn(P, 5, 0.8, c)
				S.anim(0.8, function(a)
					st.swell = a
				end)
			end },
			{ 1.7, function()
				S.show("props", P + UP * 9, { c = cF, n = 5, mode = "ball" })
			end },
			{ 2.1, function()
				S.show("label", P + UP * 7, { tx = "POUF!", c = cF, size = 1.6 })
				S.show("confetti", P + UP * 4, { c = cF, c2 = cB, n = 16 })
				S.shake(P, 0.3)
				if u.alive then
					S.hit(u, P, 5, 9 * k, { knock = 18, up = 32, fx = item.fx, bag = bag })
				end
				S.anim(0.5, function(a)
					st.burst = S.ease.out(a)
				end)
				for i = 1, #spots do
					S.fade(balls[i], 0.5)
				end
				S.fade(chimney, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				house(ps, item)
			end, "schiuma")
		end,
	}
end
