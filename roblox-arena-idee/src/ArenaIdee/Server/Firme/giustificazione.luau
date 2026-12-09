-- GIUSTIFICAZIONE (stella P, shield): la bolla che rende "giustificato" resta. In piu' sopra la tua testa
-- si apre la busta del libretto: i colpi che volano li' vicino ci finiscono dentro, "GIUSTIFICATO!". Poi la
-- busta si chiude da sola e parte come una lettera ESPRESSO verso il nemico (il cerchio e' l'avviso):
-- arrivata sopra di lui si spalanca e gli rovescia addosso macchie d'inchiostro blu, "RISPEDITO!". Piu'
-- colpi aveva preso, piu' la busta e' piena e la rispedizione fa male.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 110, 230)
	local PAPER = Color3.fromRGB(250, 246, 232)
	local RED = Color3.fromRGB(220, 60, 60)
	local N = 6

	local function note(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cP = item.colors[1] or PAPER
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cB)
		local L = 3.2
		local env = S.part({ size = Vector3.new(2.6, 1.7, 0.3), color = cP, life = L })
		local flap = S.part({ size = Vector3.new(2.6, 0.9, 0.25), color = cP, life = L })
		local strip = S.part({ size = Vector3.new(2.7, 0.25, 0.32), color = RED, life = L })
		local blots = {}
		for i = 1, N do
			blots[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.5, 0.9), color = cB, transp = 1, life = L })
		end
		-- at = dove sta la busta (nil = sopra la tua testa); open = flap aperto (0..1)
		local st = { open = 0, bonus = 0, at = nil, d = S.dir(u, ps.aim) }
		local t0 = G.now()
		S.loop(function()
			if not (env.Parent and u.alive and u.root) then
				return false
			end
			local el = G.now() - t0
			local A = st.at or (u.root.Position + UP * 4.5)
			local cf = S.face(A, st.d)
			env.CFrame = cf
			strip.CFrame = cf * CFrame.new(0, -0.3, 0)
			flap.CFrame = cf * CFrame.new(0, 0.85, 0) * CFrame.Angles(math.rad(-160 * st.open), 0, 0) * CFrame.new(0, 0.4, 0)
			-- i colpi che volano vicino finiscono nella busta
			if el < 1.2 and st.bonus < 3 then
				local list = S.projectiles(u, A, 7)
				for i = 1, #list do
					if st.bonus < 3 then
						S.absorb(list[i])
						st.bonus = st.bonus + 1
						S.say(env, "GIUSTIFICATO!", cB, 0.5)
					end
				end
			end
			return true
		end, L)
		S.anim(0.3, function(a)
			st.open = a
		end)
		S.show("sparkle", u.root.Position + UP * 4.5, { c = cB, n = 5 })
		S.seq({
			{ 1.2, function()
				if not (u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 45)
				if not e then
					S.say(env, "TUTTO IN REGOLA!", cB, 0.6)
					st.open = 0
					return
				end
				local P = S.ground(G.pos(e))
				st.d = G.flatDir(G.pos(u), P)
				if st.d.Magnitude < 0.1 then
					st.d = S.dir(u, ps.aim)
				end
				st.P = P
				S.anim(0.15, function(a)
					st.open = 1 - a
				end)
				S.say(env, "ESPRESSO!", RED, 0.6)
				S.warn(P, 3.5 + st.bonus * 0.5, 0.85, c)
				local from = u.root.Position + UP * 4.5
				S.anim(0.6, function(a)
					st.at = from:Lerp(P + UP * 5, a) + UP * math.sin(a * math.pi) * 4
				end)
			end },
			{ 2.05, function()
				local P = st.P
				if not (P and u.alive) then
					return
				end
				S.anim(0.12, function(a)
					st.open = a
				end)
				S.show("label", P + UP * 7, { tx = "RISPEDITO!", c = cB, size = 1.3 })
				for i = 1, N do
					local b = blots[i]
					local a = i * math.pi * 2 / N
					b.Transparency = 0
					S.fly(b, P + UP * 5, P + Vector3.new(math.cos(a), 0, math.sin(a)) * (1 + st.bonus * 0.3) + UP * 0.3, 0.25, 0.5, function()
						S.fade(b, 0.6)
					end)
				end
				S.fx("pop", { c = cB, pos = P + UP, r = 3 })
				S.hit(u, P, 3.5 + st.bonus * 0.5, (8 + st.bonus * 2) * k, { knock = 14, slow = 1.2, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				S.fade(env, 0.3)
				S.fade(flap, 0.3)
				S.fade(strip, 0.3)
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
				note(ps, item)
			end, "giustificazione")
		end,
	}
end
