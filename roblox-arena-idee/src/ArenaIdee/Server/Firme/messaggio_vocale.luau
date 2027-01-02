-- MESSAGGIO VOCALE (stella O, beam): le onde di chiacchiere normali restano. Al primo uso e poi ogni quarto
-- dal microfono si srotola per terra, fino al nemico, un VOCALE gigante: una striscia verde con l'onda del
-- suono disegnata sopra. Il pallino della riproduzione parte: "0:01...", ogni sbarretta che tocca salta su,
-- poi "x2!" e corre il doppio, travolgendo chi sta sulla striscia. In fondo l'audio non finisce piu':
-- "BLA BLA BLA!", il nemico resta stordito di chiacchiere, e la striscia si riavvolge di colpo: "ZIP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 200, 110)
	local WHITE = Color3.fromRGB(245, 250, 245)
	local N = 10

	local function voice(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GREEN
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		local A = O + d * 2
		local len = math.max(4, (P - A).Magnitude + 3)
		local L = 2.9
		local strip = S.part({ size = Vector3.new(2.6, 0.15, 0.1), color = cG, mat = "SmoothPlastic", life = L })
		local bars, hgt = {}, {}
		for i = 1, N do
			hgt[i] = 0.6 + math.random() * 1.6
			bars[i] = S.part({ size = Vector3.new(0.35, 0.1, 0.35), color = cW, neon = true, life = L })
		end
		local head = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cW, neon = true, life = L })
		-- roll = quanto e' srotolata, play = dove sta il pallino (0..1), jump[i] = salto della sbarretta
		local st = { roll = 0, play = 0, jump = {} }
		for i = 1, N do
			st.jump[i] = 0
		end
		S.loop(function(dt, t)
			if not strip.Parent then
				return false
			end
			local l = len * st.roll
			strip.Size = Vector3.new(2.6, 0.15, math.max(0.1, l))
			strip.CFrame = CFrame.lookAt(A + d * (l / 2) + UP * 0.1, A + d * (l + 1) + UP * 0.1)
			for i = 1, N do
				local f = i / (N + 1)
				local vis = f <= st.roll
				st.jump[i] = math.max(0, st.jump[i] - dt * 3)
				local h = (hgt[i] + st.jump[i] * 4) * (vis and 1 or 0.05)
				local p = A + d * (len * f) + UP * (0.15 + h / 2)
				bars[i].Size = Vector3.new(0.35, h, 0.35)
				bars[i].CFrame = CFrame.lookAt(p, p + d)
				if vis and math.abs(st.play - f) < 0.05 and st.play > 0 then
					st.jump[i] = 1
				end
			end
			head.CFrame = CFrame.new(A + d * (len * st.play) + UP * 0.7)
			return true
		end, L)
		S.say(u.model, "TI MANDO UN VOCALE!", cG, 0.8)
		S.anim(0.35, function(a)
			st.roll = S.ease.out(a)
		end)
		S.warn(P, 4, 1.4, c)
		S.show("label", A + UP * 3, { tx = "0:01", c = cW, size = 0.7 })
		-- il pallino corre sulla striscia: chi ci sta sopra viene travolto
		local seen = {}
		local last = A
		S.seq({ { 0.55, function()
			S.anim(1.25, function(a)
				local f = a < 0.4 and a * 0.5 or 0.2 + (a - 0.4) / 0.6 * 0.8
				st.play = f
				local cur = A + d * (len * f)
				if u.alive then
					S.sweep(u, last, cur, 1.6, 3 * k, { knock = 6, slow = 0.8, fx = item.fx, bag = w }, seen)
				end
				last = cur
			end)
		end } })
		S.seq({
			{ 1.05, function()
				S.show("label", A + d * (len * 0.25) + UP * 3.5, { tx = "x2!", c = cG, size = 1 })
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BLA BLA BLA!", c = cG, size = 1.3 })
				S.show("glyphs", P + UP * 3, { tx = "♪♫", c = cW, n = 8, mode = "burst" })
				S.show("ring", P + UP, { c = c, n = 3, r = 5 })
				local _, list = S.hit(u, P, 4.5, 8 * k, { knock = 14, stun = 0.6, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.4, 1, u)
				end
				S.say(P + UP * 2, "...10:00", cW, 0.7)
			end },
			{ 2.15, function()
				S.show("label", A + UP * 3, { tx = "ZIP!", c = cW, size = 0.8 })
				S.anim(0.3, function(a)
					st.roll = 1 - a
					st.play = 0
				end, function()
					S.remove(strip)
					S.remove(head)
					for i = 1, N do
						S.remove(bars[i])
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.vocT or 0) then
				return
			end
			w.vocT = G.now() + 3
			G.after(0.1, function()
				voice(ps, item, w)
			end, "messaggio_vocale")
		end,
	}
end
