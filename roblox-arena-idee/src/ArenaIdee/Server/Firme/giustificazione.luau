-- GIUSTIFICAZIONE (stella P, shield): la bolla che rende "giustificato" resta. In piu' sopra la tua testa
-- si apre la busta del libretto e una penna fa una FIRMA tutta riccioli, "FIRMATO!". I colpi che volano li'
-- vicino vengono infilati nella busta ("GIUSTIFICATO!"). Poi la firma si srotola, vola sul nemico e gli si
-- avvolge attorno come un lazo d'inchiostro (il cerchio e' l'avviso), e dal cielo piomba il timbro "VISTO!":
-- piu' colpi hai giustificato, piu' il timbro e' grosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 110, 230)
	local PAPER = Color3.fromRGB(250, 246, 232)
	local N = 8

	local function sign(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			S.say(u.model, "TUTTO IN REGOLA!", BLUE, 0.6)
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PAPER
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local L = 3.2
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local env = S.part({ size = Vector3.new(2.6, 1.7, 0.3), color = cP, life = L })
		local flap = S.part({ size = Vector3.new(2.6, 0.9, 0.25), color = cP, life = L })
		local balls = {}
		for i = 1, N do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cB, neon = true, transp = 1, life = L })
		end
		local st = { open = 0, bonus = 0, lock = nil }
		local A0 = u.root.Position + UP * 4.5
		local sig = {}
		for i = 1, N do
			local a = i * 1.1
			sig[i] = side * (i * 0.45 - 2) + side * (math.cos(a) * 0.7) + UP * (math.sin(a) * 0.7) + d * 1.5
		end
		local t0 = G.now()
		S.loop(function(dt, t)
			if not (env.Parent and u.alive and u.root) then
				return false
			end
			local el = G.now() - t0
			local A = u.root.Position + UP * 4.5
			env.CFrame = S.face(A, d)
			flap.CFrame = S.face(A + UP * 0.85, d) * CFrame.Angles(math.rad(-160 * st.open), 0, 0) * CFrame.new(0, 0.4, 0)
			-- i colpi che volano vicino finiscono nella busta
			if el < 1.4 and st.bonus < 3 then
				local list = S.projectiles(u, A, 7)
				for i = 1, #list do
					if st.bonus < 3 then
						S.absorb(list[i])
						st.bonus = st.bonus + 1
						S.say(env, "GIUSTIFICATO!", cB, 0.5)
					end
				end
			end
			for i = 1, N do
				local b = balls[i]
				if el < 0.9 then
					b.Position = A0 + sig[i]
				elseif st.lock then
					local an = i * math.pi * 2 / N + el * 6
					local rr = 2.6 - math.min(1, math.max(0, el - 1.4) / 0.6) * 1
					local ring = st.lock + UP * 2.5 + Vector3.new(math.cos(an) * rr, math.sin(el * 8 + i) * 0.4, math.sin(an) * rr)
					local a = math.min(1, (el - 0.9) / 0.5)
					b.Position = (A0 + sig[i]):Lerp(ring, S.ease.out(a))
				end
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.open = a
		end)
		for i = 1, N do
			G.after(0.2 + i * 0.07, function()
				if balls[i].Parent then
					balls[i].Transparency = 0
				end
			end, "firma riccio")
		end
		S.seq({
			{ 0.8, function()
				S.say(A0 + UP * 2, "FIRMATO!", cB, 0.6)
				st.lock = S.ground(e.alive and G.pos(e) or (A0 + d * 10))
				S.warn(st.lock, 3, 0.65, c)
			end },
			{ 1.45, function()
				if not (u.alive and st.lock) then
					return
				end
				S.show("label", st.lock + UP * 5, { tx = "PRESO!", c = cB, size = 0.9 })
				S.hit(u, st.lock, 3, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = bag })
				S.warn(st.lock, 3.5 + st.bonus * 0.5, 0.6, c)
			end },
			{ 2.05, function()
				if not (u.alive and st.lock) then
					return
				end
				local P = st.lock
				local w = 3 + st.bonus * 0.7
				local stamp = S.part({ size = Vector3.new(w, 1, w), color = cB, life = 1.2 })
				local knob = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = Color3.fromRGB(150, 90, 50), life = 1.2 })
				S.anim(0.2, function(a)
					local y = 12 - 11 * a
					stamp.CFrame = S.face(P + UP * y, d)
					knob.CFrame = CFrame.new(P + UP * (y + 1.4))
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "VISTO!", c = cB, size = 1.4 })
					S.shake(P, 0.4)
					S.hit(u, P, 3.5 + st.bonus * 0.5, (8 + st.bonus * 2) * k, { knock = 14, stun = 0.6, fx = item.fx, bag = bag })
					for i = 1, N do
						S.fade(balls[i], 0.3)
					end
					S.fade(stamp, 0.6)
					S.fade(knob, 0.6)
				end)
			end },
			{ 2.7, function()
				S.fade(env, 0.4)
				S.fade(flap, 0.4)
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
				sign(ps, item)
			end, "giustificazione")
		end,
	}
end
