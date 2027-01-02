-- FASCIA DI ASTEROIDI (stella L, aura): la cintura di sassi spaziali che ti gira attorno resta. In piu'
-- la cintura ha una FIBBIA d'oro... e si slaccia: "SI SLACCIA!". I sassi si mettono in fila e frustano
-- dritti verso il nemico lungo la corsia d'avviso ("SCHIOCCO!"), poi si avvolgono attorno a lui come una
-- cintura stretta, "CLIC!", allacciata. Alla fine la cintura scoppia e i sassi schizzano via: "CRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ROCK = { Color3.fromRGB(95, 90, 90), Color3.fromRGB(130, 125, 120), Color3.fromRGB(70, 65, 70) }
	local GOLD = Color3.fromRGB(240, 200, 70)
	local N = 8

	local function belt(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or ROCK[1]
		local c = G.fxColor(item.fx, GOLD)
		local L = 3.4
		local rocks, cur = {}, {}
		for i = 1, N + 1 do
			local buckle = (i == N + 1)
			local s = buckle and 1.3 or (1 + (i % 3) * 0.35)
			rocks[i] = S.part({ shape = (not buckle) and "Ball" or nil, size = Vector3.new(s, s * 0.85, s), color = buckle and c or ((i % 2 == 0) and cR or ROCK[(i % 3) + 1]), mat = buckle and "Metal" or "Slate", life = L })
		end
		local st = { mode = "ring", blend = 1, from = {}, S0 = nil, E = nil, d = nil, burst = 0 }
		local function target(i, t)
			if st.mode == "ring" then
				local a = t * 3 + i * math.pi * 2 / (N + 1)
				return G.pos(u) + Vector3.new(math.cos(a) * 4.5, 0.5, math.sin(a) * 4.5)
			elseif st.mode == "line" then
				local len = (st.E - st.S0).Magnitude + 2
				return st.S0 + st.d * (2 + (i - 1) * len / N) + UP * (1.5 + math.sin(t * 20 + i) * 0.3)
			end
			local a = t * 5 + i * math.pi * 2 / (N + 1)
			local r = 2.8 + st.burst * 8
			return st.E + Vector3.new(math.cos(a) * r, 2 + st.burst * 2, math.sin(a) * r)
		end
		local function switch(mode, time)
			for i = 1, N + 1 do
				st.from[i] = cur[i] or rocks[i].Position
			end
			st.mode = mode
			st.blend = 0
			S.anim(time, function(a)
				st.blend = S.ease.out(a)
			end)
		end
		S.loop(function(dt, t)
			if not rocks[1].Parent or not u.alive then
				return false
			end
			for i = 1, N + 1 do
				local p = target(i, t)
				if st.blend < 1 and st.from[i] then
					p = st.from[i]:Lerp(p, st.blend)
				end
				cur[i] = p
				rocks[i].CFrame = CFrame.new(p) * CFrame.Angles(t * 2 + i, t * 3, 0)
			end
			return true
		end, L)
		G.after(0.5, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 40)
			if not e then
				S.fade(rocks[1], 0.3)
				for i = 2, N + 1 do
					S.fade(rocks[i], 0.3)
				end
				return
			end
			st.S0 = S.ground(G.pos(u))
			st.E = S.ground(G.pos(e))
			st.d = G.flatDir(st.S0, st.E)
			if st.d.Magnitude < 0.1 then
				st.d = Vector3.new(0, 0, -1)
			end
			S.say(rocks[N + 1], "SI SLACCIA!", c, 0.7)
			local len = (st.E - st.S0).Magnitude + 2
			for j = 1, 4 do
				S.warn(st.S0 + st.d * (len * j / 4), 2.4, 0.6, c)
			end
			S.seq({
				{ 0.6, function()
					switch("line", 0.15)
				end },
				{ 0.7, function()
					if not u.alive then
						return
					end
					S.show("label", st.E + UP * 6, { tx = "SCHIOCCO!", c = c, size = 1.1 })
					S.line(u, st.S0, st.S0 + st.d * len, 2, 4 * k, { knock = 10, fx = item.fx, bag = bag })
				end },
				{ 0.9, function()
					st.E = S.ground(e.alive and G.pos(e) or st.E)
					S.warn(st.E, 3.4, 0.6, c)
					switch("wrap", 0.6)
				end },
				{ 1.5, function()
					if not u.alive then
						return
					end
					S.show("label", st.E + UP * 6, { tx = "CLIC!", c = c, size = 1 })
					local _, list = S.hit(u, st.E, 3.4, 3 * k, { knock = 0, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.2, 1, u)
					end
					S.warn(st.E, 5, 0.7, c)
				end },
				{ 2.2, function()
					S.anim(0.3, function(a)
						st.burst = a
					end, function()
						for i = 1, N + 1 do
							S.fade(rocks[i], 0.3)
						end
					end)
					if not u.alive then
						return
					end
					S.show("label", st.E + UP * 7, { tx = "CRAC!", c = cR, size = 1.4 })
					S.fx("quake", { pos = st.E, r = 5 })
					S.hit(u, st.E, 5, 6 * k, { knock = 22, up = 10, fx = item.fx, bag = bag })
				end },
			})
		end, "fascia_asteroidi")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			belt(ps, item)
		end,
	}
end
