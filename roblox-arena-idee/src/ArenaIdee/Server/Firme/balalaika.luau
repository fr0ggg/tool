-- BALALAIKA (stella I, lancio): i lanci a effetto restano. Al primo lancio e poi ogni quarto, lanci una
-- balalaika gigante che atterra in piedi accanto al nemico e comincia a girare come una trottola. Dalle sue
-- tre corde escono tre raggi di luce che ruotano rasoterra (cerchio d'avviso): a ogni giro le corde suonano,
-- "DLIN!" "DLAN!" "DLON!", e pizzicano chi sta dentro. Quando rallenta barcolla, cade di fianco e chiude
-- con un accordo pieno, "TRRRAAANG!", che spinge via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 40)
	local GOLD = Color3.fromRGB(255, 210, 60)
	local WORDS = { "DLIN!", "DLAN!", "DLON!" }

	local function top(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local body = item.colors[1] or RED
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		local P = S.ground(G.pos(e))
		local R = 7 * sz
		local HB, WB = 3.2 * sz, 1.7 * sz
		-- il corpo a triangolo (due cunei), il manico e le tre corde-raggio
		local wl = S.part({ shape = "Wedge", size = Vector3.new(0.6, HB, WB), color = body, mat = "Wood", life = 3.2 })
		local wr = S.part({ shape = "Wedge", size = Vector3.new(0.6, HB, WB), color = body, mat = "Wood", life = 3.2 })
		local neck = S.part({ size = Vector3.new(0.35, 3.4 * sz, 0.5), color = Color3.fromRGB(110, 70, 40), mat = "Wood", life = 3.2 })
		local rays = {}
		for i = 1, 3 do
			rays[i] = S.part({ size = Vector3.new(0.25, 0.25, R), color = c, neon = true, transp = 1, life = 3.2 })
		end
		local st = { pos = G.pos(u) + UP * 3, ang = 0, tilt = 0, spin = 0 }
		local function draw()
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.ang, 0) * CFrame.Angles(st.tilt, 0, 0)
			wl.CFrame = cf * CFrame.new(0, HB / 2, -WB / 2)
			wr.CFrame = cf * CFrame.new(0, HB / 2, WB / 2) * CFrame.Angles(0, math.pi, 0)
			neck.CFrame = cf * CFrame.new(0, HB + 1.7 * sz, 0)
			for i = 1, 3 do
				local a = st.ang * 1.5 + i * math.pi * 2 / 3
				local v = Vector3.new(math.cos(a), 0, math.sin(a))
				local m = P + UP * 1.2 + v * (R / 2)
				rays[i].CFrame = CFrame.lookAt(m, m + v)
			end
		end
		draw()
		S.say(u.model, "GIRA, BALALAIKA!", c, 0.8)
		S.warn(P, R, 2.1, c)
		local from = st.pos
		S.loop(function(dt, t)
			if not (wl.Parent and u.alive) then
				return false
			end
			if t < 0.45 then
				-- in volo, girando
				local a = t / 0.45
				st.pos = from:Lerp(P, a) + UP * (8 * 4 * a * (1 - a))
				st.ang = st.ang + dt * 12
			elseif t < 2.0 then
				if not st.landed then
					st.landed = true
					st.pos = P
					S.show("ring", P, { c = c, r = 3, dur = 0.3 })
					for i = 1, 3 do
						rays[i].Transparency = 0.15
					end
				end
				st.ang = st.ang + dt * (10 - (t - 0.45) * 3)
				st.tilt = math.sin(t * 9) * (t - 0.45) * 0.08
			else
				-- barcolla e cade di fianco
				st.ang = st.ang + dt * 2
				st.tilt = math.min(math.pi / 2, st.tilt + dt * 5)
				for i = 1, 3 do
					rays[i].Transparency = math.min(1, rays[i].Transparency + dt * 4)
				end
			end
			draw()
			return t < 2.9
		end, 3)
		for n = 1, 3 do
			S.seq({ { 0.75 + (n - 1) * 0.4, function()
				if u.alive and wl.Parent then
					S.show("label", P + UP * (4 + n), { tx = WORDS[n], c = c, size = 0.8 })
					S.show("glyphs", P + UP * 2, { tx = "♪", c = c, n = 4, mode = "orbit", r = R * 0.6 })
					S.hit(u, P, R, 2 * k, { knock = 4, fx = item.fx, bag = w })
				end
			end } })
		end
		S.seq({
			{ 1.6, function()
				if u.alive and wl.Parent then
					S.warn(P, R * 0.8, 0.6, body)
				end
			end },
			{ 2.25, function()
				if not (u.alive and wl.Parent) then
					return
				end
				S.show("label", P + UP * 7, { tx = "TRRRAAANG!", c = c, size = 1.3 })
				S.fx("nova", { c = c, pos = P + UP, r = R * 0.8 })
				S.hit(u, P, R * 0.8, 8 * k, { knock = 35, up = 15, stun = 0.4, fx = item.fx, bag = w })
			end },
			{ 2.7, function()
				S.fade(wl, 0.3)
				S.fade(wr, 0.3)
				S.fade(neck, 0.3)
				for i = 1, 3 do
					S.remove(rays[i])
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.trottT or -10) < 3 then
				return
			end
			w.trottT = G.now()
			top(ps, item, w)
		end,
	}
end
