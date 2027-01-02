-- SCHIUMA DI MARE (stella P, shoot): le nuvole di schiuma salata che impastano restano. Al primo colpo e poi
-- ogni quarto la schiuma davanti a te si ammucchia e prende forma: e' un CAVALLONE, un cavallo tutto di
-- spuma bianca con la criniera celeste! Galoppa fino al nemico (il cerchio e' l'avviso), si impenna con un
-- "HIIII!" e batte gli zoccoli: "PATAPUM!". Poi si sfa in un mucchio di schiuma che lascia chi c'e' sotto
-- tutto lento e impastato: "PFFF...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 250, 255)
	local SKY = Color3.fromRGB(150, 210, 240)

	local function horse(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cW = item.colors[1] or WHITE
		local cS = item.colors[2] or SKY
		local c = G.fxColor(item.fx, cS)
		local L = 3
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		local function ball(sz, col)
			return S.part({ shape = "Ball", size = sz, color = col, mat = "SmoothPlastic", transp = 0.15, life = L })
		end
		local body = ball(Vector3.new(2.4, 2.2, 4), cW)
		local neck = S.part({ size = Vector3.new(1.1, 2.6, 1.1), color = cW, transp = 0.15, life = L })
		local head = ball(Vector3.new(1.3, 1.3, 2), cW)
		local mane = { ball(Vector3.new(0.8, 0.8, 0.8), cS), ball(Vector3.new(0.7, 0.7, 0.7), cS), ball(Vector3.new(0.9, 0.9, 0.9), cS) }
		local legs = {}
		for i = 1, 4 do
			legs[i] = S.part({ size = Vector3.new(0.5, 2.4, 0.5), color = cW, transp = 0.15, life = L })
		end
		local tail = ball(Vector3.new(0.9, 0.9, 1.6), cS)
		local st = { pos = O + d * 3, s = 0.05, run = 0, rear = 0, melt = 0 }
		local LEGS = { { -0.7, 1.3, 1 }, { 0.7, 1.3, -1 }, { -0.7, -1.3, -1 }, { 0.7, -1.3, 1 } }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local s = st.s
			local bob = math.abs(math.sin(t * 12)) * 0.4 * st.run
			local base = CFrame.lookAt(st.pos, st.pos + d) * CFrame.new(0, (3 + bob - st.melt * 2.5) * s, 0) * CFrame.Angles(st.rear * 0.8, 0, 0)
			body.Size = Vector3.new(2.4, 2.2 - st.melt, 4) * s
			body.CFrame = base
			neck.Size = Vector3.new(1.1, 2.6, 1.1) * s
			neck.CFrame = base * CFrame.new(0, 1.4 * s, -1.7 * s) * CFrame.Angles(-0.5, 0, 0)
			head.Size = Vector3.new(1.3, 1.3, 2) * s
			head.CFrame = base * CFrame.new(0, 2.7 * s, -2.6 * s) * CFrame.Angles(0.4, 0, 0)
			for i = 1, 3 do
				mane[i].CFrame = base * CFrame.new(0, (1.6 + i * 0.45) * s, (-1.2 - i * 0.35) * s + math.sin(t * 10 + i) * 0.15)
			end
			tail.CFrame = base * CFrame.new(0, 0.5 * s, 2.3 * s) * CFrame.Angles(0.6 + math.sin(t * 9) * 0.3, 0, 0)
			for i = 1, 4 do
				local g = LEGS[i]
				local sw = math.sin(t * 12) * 0.7 * st.run * g[3]
				if g[2] > 0 then
					sw = sw - st.rear * 1.2 + math.sin(t * 18) * 0.5 * st.rear
				end
				legs[i].CFrame = base * CFrame.new(g[1] * s, -0.6 * s, -g[2] * s) * CFrame.Angles(sw, 0, 0) * CFrame.new(0, -1.1 * s, 0)
			end
			return true
		end, L)
		S.say(st.pos + UP * 5, "SPUMA... SPUMA...", cS, 0.6)
		S.anim(0.3, function(a)
			st.s = 0.05 + 0.95 * S.ease.back(a)
		end)
		S.warn(P, 3.6, 1.55, c)
		S.seq({
			{ 0.3, function()
				st.run = 1
				local from = st.pos
				local to = P - d * 3
				S.anim(0.85, function(a)
					st.pos = from:Lerp(to, a)
				end, function()
					st.run = 0
				end)
			end },
			{ 1.15, function()
				S.say(head, "HIIII!", cS, 0.6)
				S.anim(0.3, function(a)
					st.rear = S.ease.out(a)
				end)
			end },
			{ 1.6, function()
				S.anim(0.12, function(a)
					st.rear = 1 - a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PATAPUM!", c = cW, size = 1.3 })
				S.show("ring", P, { c = cS, r = 4 })
				S.hit(u, P, 3.6, 8 * k, { knock = 18, up = 6, fx = item.fx, bag = w })
				S.warn(P, 4, 0.7, c)
			end },
			{ 1.8, function()
				S.say(P + UP * 4, "PFFF...", cS, 0.6)
				S.anim(0.5, function(a)
					st.melt = a
					for i = 1, #mane do
						mane[i].Transparency = 0.15 + a * 0.8
					end
				end)
			end },
			{ 2.3, function()
				S.show("props", P + UP * 1.5, { mode = "ball", c = cW, n = 10, size = 0.5 })
				if u.alive then
					S.hit(u, P, 4, 3 * k, { knock = 0, slow = 2.2, fx = item.fx, bag = w })
				end
				local all = { body, neck, head, tail, mane[1], mane[2], mane[3], legs[1], legs[2], legs[3], legs[4] }
				for i = 1, #all do
					S.fade(all[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.horseT or 0) then
				return
			end
			w.horseT = G.now() + 3.2
			G.after(0.1, function()
				horse(ps, item, w)
			end, "schiuma_mare")
		end,
	}
end
