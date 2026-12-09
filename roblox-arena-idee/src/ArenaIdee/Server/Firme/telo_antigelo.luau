-- TELO ANTIGELO (stella S, buff): ti avvolgi nel velo bianco e gelo e brutti stati non ti toccano, come
-- sempre: "AL CALDUCCIO!". In piu' sopra il nemico cala una NOTTE DI GELATA: spuntano la luna e tre
-- stelline, "STANOTTE GELA!", e attorno a lui crescono cristalli di brina sempre piu' alti, "BRRR!", che
-- lo rallentano (il cerchio e' l'avviso). Poi sorge il sole: "BUONGIORNO!", la brina si scalda e scoppia
-- tutta insieme, "CRIC... CRAC!", e le schegge di ghiaccio lo sbalzano via. Lui non aveva il telo!
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local VEIL = Color3.fromRGB(245, 248, 255)
	local FROST = Color3.fromRGB(170, 220, 255)
	local MOON = Color3.fromRGB(250, 240, 190)
	local NIGHT = Color3.fromRGB(40, 50, 100)
	local SUN = Color3.fromRGB(255, 200, 60)

	local function frost(ps, item)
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
		local cV = item.colors[1] or VEIL
		local c = G.fxColor(item.fx, FROST)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.5
		-- il velo che ti avvolge
		local veil = S.part({ shape = "Ball", size = Vector3.new(4.4, 6.2, 4.4), color = cV, mat = "Fabric", transp = 0.55, life = L })
		local moon = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = MOON, neon = true, life = L })
		local bite = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = NIGHT, life = L })
		local sun = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = SUN, neon = true, life = L })
		local stars, shards = {}, {}
		for i = 1, 3 do
			stars[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = MOON, neon = true, life = L })
		end
		for i = 1, 6 do
			shards[i] = S.part({ shape = "Wedge", size = Vector3.new(0.5, 1, 1.1), color = FROST, mat = "Ice", transp = 0.25, life = L })
		end
		-- moonY: luna che sale/scende, grow: altezza della brina, burst: schegge che volano via, sunA: alba
		local st = { moonY = -6, grow = 0, burst = 0, sunA = 0 }
		local M = P - side * 3 + UP * 11
		S.loop(function(dt, t)
			if not veil.Parent then
				return false
			end
			if u.alive then
				veil.CFrame = CFrame.new(G.pos(u) + UP * 0.5) * CFrame.Angles(0, t * 0.8, 0)
			end
			local m = M + UP * st.moonY
			moon.CFrame = CFrame.new(m)
			bite.CFrame = CFrame.new(m + side * 0.9 - d * 0.6)
			for i = 1, 3 do
				local tw = 0.45 + 0.25 * math.abs(math.sin(t * 6 + i * 2))
				stars[i].Size = Vector3.new(tw, tw, tw)
				stars[i].CFrame = CFrame.new(m + side * (2 + i * 1.6) + UP * (1.2 - (i % 2) * 2))
			end
			local sp = P + side * 4 + UP * (-3 + 15 * st.sunA)
			sun.CFrame = CFrame.new(sp)
			sun.Size = Vector3.new(3, 3, 3) * math.max(0.07, st.sunA)
			for i = 1, 6 do
				local a = i * math.pi / 3
				local out = Vector3.new(math.cos(a), 0, math.sin(a))
				local h = 0.3 + 3.6 * st.grow
				local pos = P + out * (1.6 + st.burst * 8) + UP * (h * 0.5 + st.burst * 5 * math.sin(st.burst * math.pi))
				shards[i].Size = Vector3.new(0.5, h, 1.1)
				shards[i].CFrame = CFrame.lookAt(pos, pos + out) * CFrame.Angles(st.burst * 8, 0, 0)
			end
			return u.alive
		end, L)
		S.say(veil, "AL CALDUCCIO!", cV, 0.7)
		S.anim(0.4, function(a)
			st.moonY = -6 * (1 - S.ease.out(a))
		end, function()
			S.say(moon, "STANOTTE GELA!", FROST, 0.7)
		end)
		S.warn(P, 3, 1.1, c)
		S.anim(1.6, function(a)
			st.grow = a
		end)
		G.after(1.15, function()
			if not u.alive then
				return
			end
			S.show("glyphs", P + UP * 3, { tx = "*", c = FROST, n = 6, mode = "swirl" })
			S.say(P + UP * 5, "BRRR!", FROST, 0.5)
			local _, list = S.hit(u, P, 3, 3 * k, { knock = 1, fx = item.fx, bag = bag })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "slow", 1.6)
			end
		end, "telo brina")
		G.after(1.6, function()
			S.warn(P, 3.4, 0.9, c)
			S.anim(0.6, function(a)
				st.sunA = S.ease.out(a)
				st.moonY = -8 * a
			end, function()
				S.say(sun, "BUONGIORNO!", SUN, 0.6)
			end)
		end, "telo alba")
		G.after(2.2, function()
			S.say(P + UP * 4.5, "CRIC...", FROST, 0.35)
		end, "telo cric")
		G.after(2.5, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 6, { tx = "CRAC!", c = FROST, size = 1.3 })
			S.fx("nova", { c = FROST, pos = P + UP * 2, r = 4 })
			S.hit(u, P, 3.4, 10 * k, { knock = 16, up = 12, fx = item.fx, bag = bag })
			S.anim(0.5, function(a)
				st.burst = a
			end)
		end, "telo crac")
		G.after(3.05, function()
			for _, p in ipairs({ veil, moon, bite, sun, stars[1], stars[2], stars[3] }) do
				S.fade(p, 0.35)
			end
			for i = 1, 6 do
				S.fade(shards[i], 0.3)
			end
		end, "telo fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				frost(ps, item)
			end, "telo_antigelo")
		end,
	}
end
