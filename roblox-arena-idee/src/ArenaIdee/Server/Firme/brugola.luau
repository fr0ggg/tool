-- BRUGOLA (stella I, lancio): i lanci storti che tornano indietro restano. Al primo lancio e poi ogni
-- tre la brugola diventa gigante e vola attorno al nemico disegnando un ESAGONO di luce: sei lati, un
-- "TIC!" a ogni angolo (l'esagono a terra e' l'avviso). Quando si chiude, "ESAGONO!", i sei lati si
-- stringono su di lui come una vite serrata, "STRETTO!", poi saltano via di colpo, "SVITATO!", e la
-- brugola torna in mano girando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(45, 45, 50)
	local GLOW = Color3.fromRGB(120, 220, 255)

	local function hexa(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cK = item.colors[1] or STEEL
		local cG = G.fxColor(item.fx, GLOW)
		local P = S.ground(G.pos(e))
		local R = 5 * sz
		local corner = {}
		for i = 0, 6 do
			local a = i / 6 * math.pi * 2
			corner[i] = P + Vector3.new(math.cos(a), 0, math.sin(a)) * R + UP * 1.2
		end
		local long = S.part({ size = Vector3.new(0.6, 0.6, 4.5) * sz, color = cK, mat = "Metal", life = 3 })
		local short = S.part({ size = Vector3.new(0.6, 1.8, 0.6) * sz, color = cK, mat = "Metal", life = 3 })
		local bars = {}
		local st = { pos = G.pos(u) + UP * 1.5, spin = 0, sq = 1 }
		S.loop(function(dt, t)
			if not long.Parent then
				return false
			end
			st.spin = st.spin + dt * 14
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0)
			long.CFrame = cf
			short.CFrame = cf * CFrame.new(0, 0.6 * sz, 2.25 * sz)
			for i = 1, #bars do
				local a, b = P + (corner[i - 1] - P) * st.sq, P + (corner[i] - P) * st.sq
				local m = (a + b) / 2
				bars[i].Size = Vector3.new(0.35, 0.35, (b - a).Magnitude + 0.3)
				bars[i].CFrame = CFrame.lookAt(m, b)
			end
			return true
		end, 3)
		S.warn(P, R, 1.25, cG)
		S.say(u.model, "SEI LATI, SEI GIRI!", cG, 0.8)
		local from = st.pos
		S.anim(0.3, function(a)
			st.pos = from:Lerp(corner[0], a) + UP * (5 * a * (1 - a))
		end)
		local function edge(i)
			G.after(0.3 + (i - 1) * 0.15, function()
				bars[i] = S.part({ size = Vector3.new(0.35, 0.35, 1), color = cG, neon = true, life = 2.7 })
				S.show("label", corner[i - 1] + UP * 2, { tx = "TIC!", c = cG, size = 0.6 })
				S.anim(0.15, function(a)
					st.pos = corner[i - 1]:Lerp(corner[i], a)
				end)
			end, "brugola lato")
		end
		for i = 1, 6 do
			edge(i)
		end
		S.seq({
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ESAGONO!", c = cG, size = 1.2 })
				S.anim(0.2, function(a)
					st.sq = 1 - 0.55 * a
				end)
				local _, list = S.hit(u, P, R, 9 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = w })
				if list and #list > 0 then
					S.say(P + UP * 3, "STRETTO!", cG, 0.8)
				end
				S.warn(P, R * 0.8, 0.6, cG)
			end },
			{ 1.9, function()
				S.anim(0.25, function(a)
					st.sq = 0.45 + a * 1.5
				end, function()
					for i = 1, #bars do
						S.fade(bars[i], 0.3)
					end
				end)
				local back = st.pos
				S.anim(0.5, function(a)
					st.pos = back:Lerp(G.pos(u) + UP * 1.5, a) + UP * (6 * a * (1 - a))
				end, function()
					S.remove(long)
					S.remove(short)
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SVITATO!", c = cK, size = 1.1 })
				S.show("props", P + UP * 1, { mode = "cyl", c = cG, c2 = cK, n = 8, size = 0.4 })
				S.hit(u, P, R * 0.9, 4 * k, { knock = 26, up = 8, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			hexa(ps, item, w)
		end,
	}
end
