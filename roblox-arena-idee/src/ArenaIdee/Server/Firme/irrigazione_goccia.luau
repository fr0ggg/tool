-- IRRIGAZIONE A GOCCIA (stella S, aura): goccia dopo goccia curi chi resta nella zona, come sempre. In piu'
-- ai lati del nemico si piantano due picchetti e il tubo nero gocciolante ci si aggancia: "SALTA LA
-- CORDA!". Il tubo gira come una corda per saltare, spruzzando goccioline, e passa rasoterra sotto i suoi
-- piedi: "UNO!", "DUE!", "TRE!", sempre piu' veloce (il cerchio e' l'avviso a ogni giro). Al quarto giro
-- tutti i forellini si aprono insieme: "SPRUZZO!", e un getto da sotto lo lancia in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOSE = Color3.fromRGB(30, 30, 35)
	local WATER = Color3.fromRGB(80, 170, 255)
	local STAKE = Color3.fromRGB(80, 160, 70)
	local SEG = 8
	local HALF = 4.6
	local AX = 2.7
	local RAD = 2.8
	-- tempi in cui il tubo passa sotto i piedi (giro n = 0, 1, 2, 3): theta = pi + 2 pi n
	local KEYS = { { 0, -0.5 }, { 0.85, 0 }, { 1.5, 1 }, { 2.05, 2 }, { 2.55, 3 }, { 2.9, 3.5 } }
	local CALLS = { "UNO!", "DUE!", "TRE!" }

	local function turns(t)
		if t <= KEYS[1][1] then
			return KEYS[1][2]
		end
		for i = 2, #KEYS do
			if t <= KEYS[i][1] then
				local a, b = KEYS[i - 1], KEYS[i]
				return a[2] + (b[2] - a[2]) * (t - a[1]) / (b[1] - a[1])
			end
		end
		return KEYS[#KEYS][2]
	end

	local function rope(ps, item)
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
		local cH = item.colors[1] or HOSE
		local cW = item.colors[2] or WATER
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local stakes = {}
		for j = 1, 2 do
			local sg = (j == 1) and 1 or -1
			stakes[j] = S.part({ size = Vector3.new(0.4, AX + 0.6, 0.4), color = STAKE, mat = "Wood", life = L, cf = CFrame.new(P + side * (sg * HALF) + UP * ((AX + 0.6) / 2 - 8)) })
		end
		local segs, drops = {}, {}
		for i = 1, SEG do
			segs[i] = S.part({ size = Vector3.new(0.35, 0.35, 1), color = cH, mat = "Fabric", transp = 1, life = L })
		end
		for i = 1, 3 do
			drops[i] = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cW, neon = true, transp = 1, life = L })
		end
		local st = { t0 = nil, on = false, rise = 0 }
		local function point(s, th)
			local r = RAD * math.sin(math.pi * s)
			return P + side * (-HALF + 2 * HALF * s) + UP * AX + (UP * math.cos(th) + d * math.sin(th)) * r
		end
		S.loop(function(dt, t)
			if not segs[1].Parent then
				return false
			end
			for j = 1, 2 do
				local sg = (j == 1) and 1 or -1
				stakes[j].CFrame = CFrame.new(P + side * (sg * HALF) + UP * ((AX + 0.6) / 2 - (1 - st.rise) * 4))
			end
			if not st.on then
				return u.alive
			end
			st.t0 = st.t0 or t
			local th = math.pi + 2 * math.pi * turns(t - st.t0)
			local prev = point(0, th)
			for i = 1, SEG do
				local nx = point(i / SEG, th)
				segs[i].Size = Vector3.new(0.35, 0.35, (nx - prev).Magnitude + 0.1)
				segs[i].CFrame = CFrame.lookAt((prev + nx) / 2, nx)
				segs[i].Transparency = 0
				prev = nx
			end
			for i = 1, 3 do
				local s = i / 4
				local fall = ((t * 1.7 + i * 0.33) % 1)
				drops[i].CFrame = CFrame.new(point(s, th - 0.4) - UP * fall * 2)
				drops[i].Transparency = 0.1 + fall * 0.8
			end
			return u.alive
		end, L)
		S.anim(0.25, function(a)
			st.rise = S.ease.back(a)
		end, function()
			st.on = true
			S.say(P + UP * 6, "SALTA LA CORDA!", cW, 0.8)
		end)
		-- a ogni passaggio rasoterra: avviso 0,6 s prima, poi colpetto sui piedi
		local ON = 0.25
		for n = 1, 3 do
			local tHit = ON + KEYS[n + 1][1]
			G.after(tHit - 0.6, function()
				S.warn(P, 2.4, 0.6, c)
			end, "goccia avviso")
			G.after(tHit, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = CALLS[n], c = cW, size = 0.8 + n * 0.12 })
				S.fx("drop", { c = cW, pos = P + UP * 0.5 })
				S.hit(u, P, 2.4, 3 * k, { knock = 3, up = 7, fx = item.fx, bag = bag })
			end, "goccia giro")
		end
		local tEnd = ON + KEYS[5][1]
		G.after(tEnd - 0.65, function()
			S.warn(P, 3.2, 0.65, c)
		end, "goccia avviso finale")
		G.after(tEnd, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "SPRUZZO!", c = cW, size = 1.3 })
			S.fx("geyser", { c = cW, pos = P, r = 3 })
			S.show("glyphs", P + UP * 2, { tx = "o", c = cW, n = 8, mode = "burst" })
			S.hit(u, P, 3.2, 8 * k, { knock = 6, up = 22, fx = item.fx, bag = bag })
		end, "goccia spruzzo")
		G.after(3.0, function()
			for i = 1, SEG do
				S.fade(segs[i], 0.3)
			end
			for i = 1, 3 do
				S.fade(drops[i], 0.2)
			end
			S.fade(stakes[1], 0.3)
			S.fade(stakes[2], 0.3)
		end, "goccia fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				rope(ps, item)
			end, "irrigazione_goccia")
		end,
	}
end
