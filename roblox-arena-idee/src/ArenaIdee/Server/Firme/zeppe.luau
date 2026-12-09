-- ZEPPE (stella Q, buff): le suole altissime che fanno saltare come molle restano. In piu' sotto il nemico
-- spuntano da terra le SUOLE di una zeppa gigante, uno strato colorato dopo l'altro: "STRATO! STRATO!",
-- e lo sollevano sempre piu' su. La torre di suole traballa, "TROPPO ALTA!", e crolla lunga distesa
-- dalla parte opposta a te (la striscia accesa e' l'avviso): "PATATRAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(240, 60, 170)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local CREAM = Color3.fromRGB(245, 225, 190)
	local N, TH = 4, 1.3

	local function tower(ps, item)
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
		local cA = item.colors[1] or PINK
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 2.9
		local cols = { cB, cA, CREAM, cA }
		local layers = {}
		local st = { rise = {}, tilt = 0, wob = 0 }
		for i = 1, N do
			layers[i] = S.part({ size = Vector3.new(4.4, 0.1, 5.6), color = cols[i], life = L, transp = 1 })
			st.rise[i] = 0
		end
		local base = S.face(P, d)
		S.loop(function(dt, t)
			if not layers[1].Parent then
				return false
			end
			-- la torre ruota attorno allo spigolo lontano (cade in avanti, lontano da te)
			local w = st.wob * math.sin(t * 20) * 0.07
			local piv = base * CFrame.new(0, 0, -2.8) * CFrame.Angles(-st.tilt + w, 0, 0) * CFrame.new(0, 0, 2.8)
			local y = 0
			for i = 1, N do
				local h = TH * st.rise[i]
				layers[i].Size = Vector3.new(4.4, math.max(0.05, h), 5.6)
				layers[i].CFrame = piv * CFrame.new(0, y + h / 2, 0)
				y = y + h
			end
			return true
		end, L)
		S.warn(P, 3, 0.5, c)
		S.say(u.model, "SUOLE SU!", cA, 0.6)
		local function layer(i)
			layers[i].Transparency = 0
			S.anim(0.18, function(a)
				st.rise[i] = S.ease.back(a)
			end)
			S.show("label", P + UP * (3 + i * TH), { tx = "STRATO!", c = cols[i], size = 0.8 })
		end
		S.seq({
			{ 0.5, function()
				if not u.alive then
					return
				end
				layer(1)
				S.warn(P, 3, 0.6, c)
				S.hit(u, P, 3, 3 * k, { knock = 0, up = 16, fx = item.fx, bag = bag })
			end },
			{ 0.62, function()
				layer(2)
			end },
			{ 0.74, function()
				layer(3)
			end },
			{ 0.86, function()
				layer(4)
			end },
			{ 1.0, function()
				st.wob = 1
				S.say(P + UP * 8, "TROPPO ALTA!", cA, 0.8)
				S.part({ size = Vector3.new(4, 0.06, 8), color = c, neon = true, transp = 0.5, life = 0.7, cf = S.face(P + d * 4 + UP * 0.08, d) })
				S.warn(P + d * 4, 4, 0.7, c)
			end },
			{ 1.5, function()
				st.wob = 0
				S.anim(0.25, function(a)
					st.tilt = (math.pi / 2) * a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + d * 5 + UP * 4, { tx = "PATATRAC!", c = cA, size = 1.3 })
					S.show("smoke", P + d * 5, { c = CREAM, n = 6 })
					S.fx("thud", { pos = P + d * 5, r = 4 })
					S.shake(P, 0.5)
					S.line(u, P, P + d * 7.5, 4, 8 * k, { knock = 14, up = 6, fx = item.fx, bag = bag })
				end)
			end },
			{ 2.5, function()
				for i = 1, N do
					S.fade(layers[i], 0.3)
				end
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
				tower(ps, item)
			end, "zeppe")
		end,
	}
end
