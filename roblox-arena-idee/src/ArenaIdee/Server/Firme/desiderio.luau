-- DESIDERIO (stella R, buff): vita piena e un pizzico di forza in piu', come sempre. In piu' attorno alla
-- tua testa girano TRE STELLINE DEI DESIDERI. La prima scoppia: "UNO: VITA!", la seconda: "DUE: FORZA!".
-- La terza vola dal nemico e per terra si disegna, tratteggiato, un gigantesco SEGNO DI SPUNTA (l'avviso):
-- il desiderio va spuntato dalla lista! La stellina corre sul tratto corto, poi sfreccia su quello lungo,
-- proprio dove sta lui, e lo lancia in aria tra i brillantini: "ESAUDITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local LIGHT = Color3.fromRGB(255, 250, 200)

	local function wish(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cL = item.colors[2] or LIGHT
		local c = G.fxColor(item.fx, cG)
		local L = 3.2
		local small = {}
		for i = 1, 3 do
			small[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cG, neon = true, life = L })
		end
		local st = { gone = 0, free = false }
		S.loop(function(dt, t)
			if not small[3].Parent then
				return false
			end
			local head = G.pos(u) + UP * 4
			for i = 1, 3 do
				if i > st.gone and small[i].Parent then
					local a = t * 4 + i * 2.1
					small[i].CFrame = CFrame.new(head + Vector3.new(math.cos(a) * 2.2, 0.3 * math.sin(t * 3 + i), math.sin(a) * 2.2))
				end
			end
			return true
		end, L)
		S.show("label", G.pos(u) + UP * 7, { tx = "TRE DESIDERI!", c = cG, size = 1 })
		local function popWish(i, text)
			st.gone = i
			S.say(u.model, text, cG, 0.7)
			S.show("sparkle", S.cf(small[i]).Position, { c = cL, n = 5 })
			S.remove(small[i])
		end
		-- il segno di spunta: A in alto a sinistra, V in basso, B in alto a destra (il tratto lungo passa su di lui)
		local tick = {}
		local function stroke(p, a, b, solid)
			local m = (a + b) / 2 + UP * 0.12
			p.Size = Vector3.new(solid and 1.2 or 0.8, 0.15, math.max(0.2, (b - a).Magnitude))
			p.CFrame = CFrame.lookAt(m, b + UP * 0.12)
		end
		S.seq({
			{ 0.3, function()
				popWish(1, "UNO: VITA!")
			end },
			{ 0.6, function()
				popWish(2, "DUE: FORZA!")
				S.show("ring", G.pos(u), { c = cG, r = 3 })
			end },
			{ 0.85, function()
				if not u.alive then
					return
				end
				st.gone = 3
				S.say(u.model, "TRE: E ADESSO... SPUNTA!", cL, 0.9)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 16))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local long = (d * 6 + side * 4).Unit
				tick.V = S.ground(P - long * 2.5)
				tick.A = S.ground(tick.V + d * 2.6 - side * 2.6)
				tick.B = S.ground(P + long * 5)
				tick.P = P
				tick.s1 = S.part({ size = Vector3.new(0.8, 0.15, 1), color = cL, neon = true, transp = 0.6, life = 2.2 })
				tick.s2 = S.part({ size = Vector3.new(0.8, 0.15, 1), color = cL, neon = true, transp = 0.6, life = 2.2 })
				stroke(tick.s1, tick.A, tick.V)
				stroke(tick.s2, tick.V, tick.B)
				S.warn(P, 3, 1.1, c)
				S.fly(small[3], S.cf(small[3]).Position, tick.A + UP * 0.8, 0.5, 4)
			end },
			{ 1.95, function()
				if not (tick.P and u.alive) then
					return
				end
				local seen = {}
				local prev = tick.A
				S.anim(0.4, function(a)
					local p
					if a < 0.3 then
						p = tick.A:Lerp(tick.V, a / 0.3)
						stroke(tick.s1, tick.A, p, true)
					else
						p = tick.V:Lerp(tick.B, (a - 0.3) / 0.7)
						stroke(tick.s2, tick.V, p, true)
						S.sweep(u, prev, p, 1.6, 9 * k, { knock = 8, up = 26, fx = item.fx, bag = bag }, seen)
					end
					tick.s1.Transparency = 0
					if a >= 0.3 then
						tick.s2.Transparency = 0
					end
					prev = p
					if small[3].Parent then
						small[3].CFrame = CFrame.new(p + UP * 0.8)
					end
				end, function()
					S.show("label", tick.P + UP * 7, { tx = "ESAUDITO!", c = cG, size = 1.4 })
					S.show("sparkle", tick.P + UP * 3, { c = cL, n = 12 })
					S.remove(small[3])
				end)
			end },
			{ 2.7, function()
				if tick.s1 then
					S.fade(tick.s1, 0.35)
					S.fade(tick.s2, 0.35)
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
			G.after(0.05, function()
				wish(ps, item)
			end, "desiderio")
		end,
	}
end
