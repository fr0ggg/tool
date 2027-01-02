-- CUORE MECCANICO (stella S, buff): tic tac nel petto, ti rimette in moto e continua a curarti, come sempre.
-- In piu' il cuore d'ottone ti spunta sopra la testa e batte, "TU-TUM!", e a ogni battito spunta per terra
-- un altro INGRANAGGIO, da te fino al nemico, "CLIC! CLIC! CLIC!": ogni ruota fa girare la successiva (la
-- fila e' l'avviso). L'ultima, sotto di lui, porta un cuore rosso e gira come una giostrina: lo fa girare
-- al ritmo del battito, "TU-TUM! TU-TUM!", e poi lo spedisce via gentilmente: "CON AFFETTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BRASS = Color3.fromRGB(205, 150, 60)
	local GOLD = Color3.fromRGB(245, 200, 80)
	local RED = Color3.fromRGB(235, 60, 90)
	local PINK = Color3.fromRGB(255, 150, 190)
	local N = 4

	local function train(ps, item)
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
		local cB = item.colors[1] or BRASS
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, RED)
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local L = 3
		local heart = S.prop("symbol", "heart", { cB, cG }, 1.8)
		S.remove(heart, L)
		local gears = {}
		for i = 1, N do
			local big = (i == N)
			local r = big and 3.6 or 1.5
			gears[i] = {
				pos = big and P or A:Lerp(P, i / (N + 0.6)),
				r = r,
				disc = S.part({ shape = "Cylinder", size = Vector3.new(0.5, r * 2, r * 2), color = (i % 2 == 0) and cG or cB, mat = "Metal", life = L }),
				bar = S.part({ size = Vector3.new(r * 2.25, 0.55, 0.6), color = cB, mat = "Metal", life = L }),
				y = -1, spin = 0,
			}
		end
		local top = S.prop("symbol", "heart", { RED, PINK }, 1.6)
		S.remove(top, L)
		local st = { speed = 3, beat = 0 }
		S.loop(function(dt, t)
			if not (gears[1].disc.Parent and u.alive) then
				return false
			end
			local H = G.pos(u) + UP * (4 + st.beat * 0.4)
			S.place(heart, CFrame.new(H) * CFrame.Angles(0, t * 1.5, 0))
			for i = 1, N do
				local g = gears[i]
				local dirn = (i % 2 == 0) and -1 or 1
				if g.y > -0.9 then
					g.spin = g.spin + dirn * st.speed * dt * (1.6 / g.r)
				end
				local cf = CFrame.new(g.pos + UP * (g.y + 0.25)) * CFrame.Angles(0, g.spin, 0)
				g.disc.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
				g.bar.CFrame = cf * CFrame.new(0, 0.2, 0)
			end
			local g = gears[N]
			S.place(top, CFrame.new(g.pos + UP * (g.y + 1.4 + st.beat * 0.3)) * CFrame.Angles(0, g.spin, 0))
			return true
		end, L)
		local function beat(t0, txt)
			G.after(t0, function()
				S.anim(0.25, function(a)
					st.beat = math.sin(a * math.pi)
				end)
				S.show("label", G.pos(u) + UP * 7, { tx = txt, c = RED, size = 1 })
			end, "cuore_meccanico battito")
		end
		beat(0, "TU-TUM!")
		S.warn(P, 3.8, 1.9, c)
		for i = 1, N do
			G.after(0.12 + (i - 1) * 0.2, function()
				local g = gears[i]
				S.anim(0.18, function(a)
					g.y = -1 + S.ease.back(a)
				end)
				S.show("label", g.pos + UP * 3, { tx = "CLIC!", c = cB, size = 0.7 })
				if i < N then
					S.warn(g.pos, g.r, 0.6, c)
				end
			end, "cuore_meccanico ingranaggio")
		end
		beat(0.7, "TU-TUM!")
		local spins = { { 1.1, 3, "TU-TUM!" }, { 1.45, 2, "TU-TUM!" }, { 1.8, 2, "TU-TUM!" } }
		for n = 1, 3 do
			local sp = spins[n]
			G.after(sp[1], function()
				if not u.alive then
					return
				end
				st.speed = 6 + n * 3
				beat(0, sp[3])
				S.show("glyphs", P + UP * 3, { tx = "<3", c = PINK, mode = "burst", n = 3 })
				S.hit(u, P, 3.8, sp[2] * k, { knock = 0, stun = 0.6, fx = item.fx, bag = bag })
			end, "cuore_meccanico giro")
		end
		S.seq({
			{ 1.6, function()
				S.warn(P, 4.2, 0.65, c)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "CON AFFETTO!", c = RED, size = 1.4 })
				S.show("confetti", P + UP * 3, { c = RED, c2 = PINK, n = 16 })
				S.hit(u, P, 4.2, 7 * k, { knock = 36, up = 12, fx = item.fx, bag = bag })
				st.speed = 2
			end },
			{ 2.6, function()
				for i = 1, N do
					S.fade(gears[i].disc, 0.3)
					S.fade(gears[i].bar, 0.3)
				end
				S.fade(top, 0.3)
				S.fade(heart, 0.3)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				train(ps, item)
			end, "cuore_meccanico")
		end,
	}
end
