-- SHANGHAI (stella K, shoot): la manciata di bastoncini che trapassa resta. Al primo colpo e poi ogni
-- quarto otto bastoncini colorati piovono attorno al nemico e si incrociano sopra di lui come una capanna,
-- "TAC TAC TAC!" (il cerchio e' l'avviso): "NON MUOVERTI...!", resta incastrato. Poi un bastoncino viene
-- sfilato piano piano dalla cima, "PIANO... PIANO...", la capanna trema... "SI E' MOSSO!": tutti i
-- bastoncini schizzano via a raggiera e lo sbalzano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = {
		Color3.fromRGB(230, 50, 50), Color3.fromRGB(250, 210, 40), Color3.fromRGB(50, 110, 230),
		Color3.fromRGB(60, 180, 80), Color3.fromRGB(30, 30, 35),
	}

	local function heap(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or COLS[2])
		local P = S.ground(G.pos(e))
		local L = 2.9
		local N = 8
		local sticks, outs, lens, cfs = {}, {}, {}, {}
		local st = { tremble = 0, pull = 0, fall = {} }
		for i = 1, N do
			local a = i * math.pi * 2 / N + 0.2
			outs[i] = Vector3.new(math.cos(a), 0, math.sin(a))
			local b = P + outs[i] * 3.3 + UP * 0.2
			local tp = P + UP * 6.2 - outs[i] * 1.1
			lens[i] = (tp - b).Magnitude
			cfs[i] = CFrame.lookAt((b + tp) / 2, tp)
			local col = item.colors[(i - 1) % 3 + 1] or COLS[(i - 1) % 5 + 1]
			sticks[i] = S.part({ size = Vector3.new(0.28, 0.28, lens[i]), cf = cfs[i] + UP * 30, color = col, life = L })
			st.fall[i] = 30
		end
		S.loop(function(dt, t)
			if not sticks[2].Parent then
				return false
			end
			local j = Vector3.new(math.sin(t * 55), 0, math.cos(t * 47)) * 0.12 * st.tremble
			for i = 1, N do
				if st.fall[i] and sticks[i].Parent then
					local extra = (i == 1) and (st.pull * lens[1]) or 0
					sticks[i].CFrame = cfs[i] * CFrame.new(0, 0, -extra) + UP * st.fall[i] + j
				end
			end
			return true
		end, L)
		S.warn(P, 3.6, 1.2, c)
		for i = 1, N do
			G.after((i - 1) * 0.06, function()
				S.anim(0.3, function(a)
					if st.fall[i] then
						st.fall[i] = 30 * (1 - a * a)
					end
				end)
			end, "shanghai cade")
		end
		G.after(0.55, function()
			if sticks[2].Parent then
				S.show("label", P + UP * 8, { tx = "TAC TAC TAC!", c = c, size = 0.8 })
			end
		end, "shanghai tac")
		G.after(0.75, function()
			if not u.alive then
				return
			end
			S.say(P + UP * 9, "NON MUOVERTI...!", c, 0.7)
			local _, list = S.hit(u, P, 3.6, 2.5 * k, { knock = 0, fx = item.fx, bag = w })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "glue", 1.3, 1, u)
			end
		end, "shanghai capanna")
		G.after(1.05, function()
			if not sticks[1].Parent then
				return
			end
			S.say(P + UP * 9, "PIANO... PIANO...", c, 0.6)
			S.warn(P, 4, 0.75, Color3.fromRGB(255, 80, 60))
			S.anim(0.65, function(a)
				st.pull = 0.9 * a
				st.tremble = a
			end)
		end, "shanghai sfila")
		G.after(1.8, function()
			for i = 1, N do
				local s = sticks[i]
				if s.Parent then
					st.fall[i] = nil
					local p0 = s.Position
					S.fly(s, p0, S.ground(p0 + outs[i] * 9) + UP * 0.3, 0.5, 4, function()
						S.fade(s, 0.3)
					end, 3)
				end
			end
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "SI E' MOSSO!", c = c, size = 1.3 })
			S.fx("pop", { c = c, pos = P + UP * 3, r = 4 })
			S.hit(u, P, 4, 6 * k, { knock = 24, up = 10, fx = item.fx, bag = w })
		end, "shanghai crollo")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.capannaBusy or 0) then
				return
			end
			w.capannaBusy = G.now() + 2.4
			heap(ps, item, w)
		end,
	}
end
