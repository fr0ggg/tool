-- PIEDI PALMATI (stella O, buff): ciaf ciaf, zampetti velocissimo come sempre. In piu' ai due lati del
-- nemico si alzano due ZAMPE PALMATE arancioni con le dita aperte a ventaglio, come i piatti della banda.
-- Prendono la mira e battono una contro l'altra: "CIAF!" (il cerchio si accende prima), piu' svelte,
-- "CIAF!", poi si allargano tantissimo e l'ultima battuta, "CIAAAAF!", lo schiaccia in mezzo con uno
-- spruzzo d'acqua che lo spara in alto. Le zampe si salutano con un inchino e spariscono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local YELLOW = Color3.fromRGB(255, 210, 70)
	local WATER = Color3.fromRGB(90, 180, 255)

	local function clap(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cO = item.colors[1] or ORANGE
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, WATER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		-- ogni zampa: un palmo (wedge) e tre dita
		local feet = {}
		for j = 1, 2 do
			local f = { palm = S.part({ shape = "Wedge", size = Vector3.new(0.5, 3.6, 3), color = cO, mat = "SmoothPlastic", life = L }), toes = {} }
			for i = 1, 3 do
				f.toes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 1, 1), color = cY, life = L })
			end
			feet[j] = f
		end
		-- st.gap = distanza dal centro, st.y = altezza, st.bow = inchino finale
		local st = { gap = 9, y = -4, bow = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and feet[1].palm.Parent) then
				return false
			end
			for j = 1, 2 do
				local s = (j == 1) and -1 or 1
				local f = feet[j]
				local pos = P + side * (s * st.gap) + UP * (3 + st.y)
				local cf = CFrame.lookAt(pos, pos - side * s) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, st.bow * s)
				f.palm.CFrame = cf * CFrame.Angles(0, 0, 0)
				for i = 1, 3 do
					f.toes[i].CFrame = cf * CFrame.new(0, 1.9, (i - 2) * 1.1) * CFrame.Angles((i - 2) * 0.3, 0, 0)
				end
			end
			return t < L
		end, L)
		S.anim(0.3, function(a)
			st.y = -4 * (1 - S.ease.back(a))
		end)
		S.say(u.model, "CIAF CIAF!", cO, 0.6)
		local function beat(warnAt, at, open, word, dmg, big)
			G.after(warnAt, function()
				if not (u.alive and e.alive) then
					return
				end
				S.warn(P, big and 4.5 or 3.5, at - warnAt, c)
				local g0 = st.gap
				S.anim((at - warnAt) * 0.8, function(a)
					st.gap = g0 + (open - g0) * S.ease.out(a)
				end)
			end, "palmati avviso")
			G.after(at - 0.12, function()
				local g0 = st.gap
				S.anim(0.12, function(a)
					st.gap = g0 + (1.2 - g0) * a
				end)
			end, "palmati chiude")
			G.after(at, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * (big and 9 or 7), { tx = word, c = cO, size = big and 1.5 or 0.9 })
				S.show("smoke", P + UP * 3, { c = c, n = big and 8 or 4 })
				if big then
					S.fx("geyser", { c = c, pos = P, r = 4 })
					S.shake(P, 1.2)
					S.hit(u, P, 4.5, dmg * k, { knock = 4, up = 34, stun = 0.6, fx = item.fx, bag = bag })
				else
					S.hit(u, P, 3.5, dmg * k, { knock = 0, stun = 0.3, fx = item.fx, bag = bag })
				end
			end, "palmati ciaf")
		end
		beat(0.3, 0.95, 6, "CIAF!", 3)
		beat(1.0, 1.55, 5, "CIAF!", 3)
		beat(1.6, 2.5, 11, "CIAAAAF!", 8, true)
		G.after(2.65, function()
			S.anim(0.3, function(a)
				st.gap = 1.2 + 3 * a
				st.bow = 0.6 * math.sin(a * math.pi)
			end)
			S.say(P + UP * 7, "CIAF CIAF, INCHINO!", cY, 0.6)
		end, "palmati inchino")
		G.after(2.95, function()
			for j = 1, 2 do
				S.fade(feet[j].palm, 0.3)
				for i = 1, 3 do
					S.fade(feet[j].toes[i], 0.3)
				end
			end
		end, "palmati fine")
		G.after(L, function()
			st.on = false
		end, "palmati stop")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			clap(ps, item)
		end,
	}
end
