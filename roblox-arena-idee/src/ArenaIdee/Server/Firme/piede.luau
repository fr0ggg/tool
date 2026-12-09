-- PIEDE (stella R, strike): sopra il nemico arriva un PIEDONE da cartone animato, con le dita che si
-- muovono, che deve provarsi le scarpe nuove! Dal cielo cade una scarpina minuscola: il piede la infila e
-- pesta (il cerchio avvisa), "TROPPO PICCOLA!", e la scarpina schizza via. Poi arriva una pinna da sub:
-- pesta ancora, "...UNA PINNA?!", "SPLAF!". Alla fine scende la scarpa da ginnastica giusta: "PERFETTA!",
-- e il piede fa il pestone piu' forte di tutti, poi due saltelli felici tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 190, 150)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.2
			rec.expires = G.now() + 5.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local s = math.clamp(item.size or 1, 0.8, 1.5)
			local skin = item.colors[1] or SKIN
			local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
			local L = 5
			local sole = S.part({ size = Vector3.new(2.6 * s, 1.4 * s, 4.6 * s), color = skin, life = L })
			local heel = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6) * s, color = skin, life = L })
			local toes = {}
			for i = 1, 5 do
				local ts = (i == 1) and 1.1 or (0.95 - i * 0.07)
				toes[i] = S.part({ shape = "Ball", size = Vector3.new(ts, ts, ts) * s, color = skin, life = L })
			end
			for _, p in ipairs({ sole, heel, toes[1], toes[2], toes[3], toes[4], toes[5] }) do
				p.Transparency = 1
			end
			local st = { P = nil, h = 10, wig = 1, shoe = nil, sh = 1 }
			local d = dir
			S.loop(function(dt, t)
				if not sole.Parent then
					return false
				end
				if not st.P then
					return true
				end
				-- le dita puntano verso di te
				local base = CFrame.lookAt(st.P + UP * (st.h + 0.8 * s), st.P + UP * (st.h + 0.8 * s) - d)
				sole.CFrame = base * CFrame.new(0, 0, -0.4 * s)
				heel.CFrame = base * CFrame.new(0, 0.2 * s, 2 * s)
				for i = 1, 5 do
					local x = (-1.05 + (i - 1) * 0.52) * s
					local wig = math.sin(t * 14 + i) * 0.25 * st.wig
					toes[i].CFrame = base * CFrame.new(x, 0.3 * s + wig, -2.7 * s + math.abs(x) * 0.25)
				end
				if st.shoe and st.shoe.Parent then
					S.place(st.shoe, base * CFrame.new(0, -0.5 * s, -0.4 * s) * CFrame.Angles(0, math.pi, 0))
				end
				return true
			end, L)
			local function stomp(t)
				local h0 = st.h
				S.anim(t, function(a)
					st.h = h0 + (0.2 - h0) * a * a
				end)
			end
			local function rise(t)
				S.anim(t, function(a)
					st.h = 0.2 + 9 * S.ease.out(a)
				end)
			end
			local function bring(recipe, variant, cols, height)
				local m = S.prop(recipe, variant, cols, height)
				S.remove(m, L)
				local from = st.P + UP * 26 + d * 4
				S.place(m, CFrame.new(from))
				S.fly(m, from, st.P + UP * st.h, 0.35, 2, function()
					st.shoe = m
				end)
				return m
			end
			local function kick(m)
				st.shoe = nil
				if m and m.Parent then
					local side = Vector3.new(-d.Z, 0, d.X)
					local from = S.cf(m).Position
					S.fly(m, from, S.ground(from + side * 9), 0.5, 6, function()
						S.fade(m, 0.3)
					end)
				end
			end
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				st.P = P
				for _, p in ipairs({ sole, heel, toes[1], toes[2], toes[3], toes[4], toes[5] }) do
					p.Transparency = 0
				end
				S.fx("spawn", { c = skin, pos = P + UP * 10, r = 3 })
				S.say(P + UP * 14, "SCARPE NUOVE!", c, 0.8)
				local tiny, fin
				-- prima di ogni pestone il piede si sposta sopra il nemico, poi resta fermo col cerchio
				local function aim()
					if e and e.alive and (G.pos(e) - G.pos(u)).Magnitude < 60 then
						local P0, P1 = st.P, S.ground(G.pos(e))
						P = P1
						S.anim(0.15, function(a)
							st.P = P0:Lerp(P1, a)
						end)
					end
				end
				S.seq({
					{ 0.2, function()
						tiny = bring("shoe", "shoe", { Color3.fromRGB(230, 70, 90) }, 0.9)
					end },
					{ 0.6, function()
						aim()
						S.warn(P, 3.5, 0.6, c)
						S.say(P + UP * 13, "MMH...", skin, 0.5)
					end },
					{ 1.0, function()
						stomp(0.2)
					end },
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TROPPO PICCOLA!", c = c, size = 0.9 })
						S.fx("thud", { pos = P, r = 3 })
						S.hit(u, P, 3.5, 3 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = rec })
						kick(tiny)
						rise(0.3)
					end },
					{ 1.5, function()
						fin = bring("shoe", "flipper", { Color3.fromRGB(255, 220, 40) }, 3)
					end },
					{ 1.85, function()
						aim()
						S.warn(P, 4, 0.6, c)
					end },
					{ 2.25, function()
						stomp(0.2)
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SPLAF!", c = Color3.fromRGB(255, 220, 40), size = 1.1 })
						S.say(P + UP * 9, "...UNA PINNA?!", skin, 0.8)
						S.hit(u, P, 4, 4 * k, { knock = 10, slow = 1.5, fx = item.fx, bag = rec })
						kick(fin)
						rise(0.3)
					end },
					{ 2.75, function()
						bring("shoe", "sneaker", { item.colors[2] or Color3.fromRGB(80, 140, 255), Color3.new(1, 1, 1) }, 3.6)
					end },
					{ 3.1, function()
						S.say(P + UP * 14, "PERFETTA!", c, 0.7)
						S.show("sparkle", P + UP * 10, { c = c, n = 10, r = 3 })
						aim()
						S.warn(P, 5, 0.65, c)
						st.wig = 2.5
					end },
					{ 3.55, function()
						stomp(0.2)
					end },
					{ 3.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "PESTONE!", c = c, size = 1.4 })
						S.fx("quake", { pos = P, r = 5 })
						S.shake(P, 0.7)
						S.hit(u, P, 5, 9 * k, { knock = 35, up = 12, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 4.0, function()
						S.anim(0.6, function(a)
							st.h = 0.2 + 2.5 * math.abs(math.sin(a * math.pi * 2))
						end)
						S.show("confetti", P + UP * 4, { c = c, n = 14 })
					end },
					{ 4.6, function()
						for _, p in ipairs({ sole, heel, toes[1], toes[2], toes[3], toes[4], toes[5] }) do
							S.fade(p, 0.3)
						end
						if st.shoe then
							S.fade(st.shoe, 0.3)
						end
					end },
				})
			end, "piede")
		end,
	}
end
