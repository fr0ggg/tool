-- CAPS LOCK (stella O, aura): l'urlo tutto maiuscolo che scaraventa via resta. In piu' sopra la tua testa
-- spunta un tastino con la lucina verde accesa, "CAPS LOCK: ON", e sotto il nemico fa capolino dal pavimento
-- la punta di una grossa FRECCIA IN SU a blocchetti (il cerchio e' l'avviso). "SU!": la freccia scatta verso
-- l'alto e lo lancia in aria. Ma il tasto e' BLOCCATO: la freccia resta li' e scatta altre due volte,
-- "SU!" "SUUU!". Alla fine ripremi il tasto, la lucina si spegne e dici pianino: "caps lock: off".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 40, 50)
	local DARK = Color3.fromRGB(30, 30, 35)
	local LED = Color3.fromRGB(70, 255, 110)
	local KEY = Color3.fromRGB(235, 235, 240)
	-- la freccia: { larghezza, altezza, y del centro } (la punta in alto)
	local ROWS = { { 1.2, 1, 7.5 }, { 3.6, 1, 6.5 }, { 6, 1, 5.5 }, { 2.4, 5, 2.5 } }

	local function lock(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or RED
		local c = G.fxColor(item.fx, cA)
		local L = 3.6
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local st = { y = -9, on = true }
		local cap = S.part({ size = Vector3.new(1.6, 0.7, 1.6), color = KEY, life = L })
		local led = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = LED, neon = true, life = L })
		local rows = {}
		for i = 1, #ROWS do
			rows[i] = S.part({ size = Vector3.new(ROWS[i][1], ROWS[i][2], 1.2), color = (i == 4) and (item.colors[2] or DARK) or cA, neon = i ~= 4, life = L })
		end
		S.loop(function(dt, t)
			if not cap.Parent then
				return false
			end
			if u.alive and u.root then
				local h = G.pos(u) + UP * 5 + Vector3.new(0, math.sin(t * 5) * 0.15, 0)
				cap.CFrame = CFrame.new(h)
				led.CFrame = CFrame.new(h + Vector3.new(0, 0.3, 0) + d * 0.4)
			end
			local base = S.face(P + UP * st.y, -d)
			for i = 1, #ROWS do
				rows[i].CFrame = base * CFrame.new(0, ROWS[i][3], 0)
			end
			return true
		end, L)
		S.say(cap, "CAPS LOCK: ON", LED, 0.9)
		S.warn(P, 3.5, 0.95, c)
		-- la punta fa capolino
		S.anim(0.3, function(a)
			st.y = -9 + 1.6 * a
		end)
		local function pop(n)
			if not (u.alive and rows[1].Parent) then
				return
			end
			local big = (n == 3)
			S.anim(0.12, function(a)
				st.y = -7.4 + 7.4 * a
			end, function()
				S.show("label", P + UP * 11, { tx = big and "SUUU!" or "SU!", c = c, size = big and 1.4 or 1 })
				S.fx("jump", { c = c, pos = P })
				S.hit(u, P, 3.5, (big and 7 or 5) * k, { knock = 2, up = big and 30 or 22, fx = item.fx, bag = bag })
				S.anim(0.35, function(a)
					st.y = -7.4 * a
				end)
			end)
		end
		S.seq({
			{ 0.8, function() pop(1) end },
			{ 1.0, function()
				S.say(P + UP * 9, "BLOCCATO!", LED, 0.6)
			end },
			{ 1.0, function() S.warn(P, 3.5, 0.75, c) end },
			{ 1.6, function() pop(2) end },
			{ 1.8, function() S.warn(P, 3.8, 0.75, c) end },
			{ 2.4, function() pop(3) end },
			{ 3.0, function()
				st.on = false
				led.Color = DARK
				led.Material = Enum.Material.SmoothPlastic
				S.say(cap, "caps lock: off", KEY, 0.8)
				S.anim(0.4, function(a)
					st.y = -7.4 - 3 * a
				end)
			end },
			{ 3.3, function()
				for i = 1, #rows do
					S.fade(rows[i], 0.2)
				end
				S.fade(cap, 0.3)
				S.fade(led, 0.3)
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
				lock(ps, item)
			end, "caps_lock")
		end,
	}
end
