-- MONITOR (stella S, build): il muro di schermi accesi resta. In piu' dietro al nemico si alza un MONITOR
-- gigante col SALVASCHERMO: un quadratino colorato rimbalza da un bordo all'altro cambiando colore, e tutti
-- aspettano che centri l'angolo preciso: "QUASI...". "ANGOLO!!": esplodono i coriandoli e il quadratino,
-- tutto contento, salta fuori dallo schermo e rimbalza sul nemico, "TOING!" e "TOOOING!" (i cerchi
-- avvisano). Poi torna nel monitor, che si spegne soddisfatto: "zzz...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(30, 32, 40)
	local GLOW = Color3.fromRGB(20, 40, 110)
	local COLS = {
		Color3.fromRGB(255, 90, 90),
		Color3.fromRGB(90, 220, 120),
		Color3.fromRGB(255, 210, 60),
		Color3.fromRGB(180, 110, 255),
	}
	local HX, HY = 4.2, 2.4

	-- riporta una coordinata "srotolata" dentro lo schermo, come un rimbalzo
	local function fold(v, h)
		local m = (v + h) % (4 * h)
		if m > 2 * h then
			m = 4 * h - m
		end
		return m - h
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.3
			rec.expires = G.now() + 4.3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cF = item.colors[1] or FRAME
			local cG = item.colors[2] or GLOW
			local c = G.fxColor(item.fx, COLS[3])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local sd = d:Cross(UP).Unit
				local M = P + d * 6
				local LIFE = 3.8
				local frame = S.part({ size = Vector3.new(11, 7, 0.8), color = cF, life = LIFE })
				local glass = S.part({ size = Vector3.new(10, 6, 0.1), color = cG, neon = true, life = LIFE })
				local stand = S.part({ size = Vector3.new(1, 3, 1), color = cF, life = LIFE })
				local foot = S.part({ size = Vector3.new(5, 0.4, 3), color = cF, life = LIFE })
				local box = S.part({ size = Vector3.new(1.4, 0.9, 0.3), color = COLS[1], neon = true, life = LIFE })
				-- rise = quanto e' uscito da terra; sx, sy = quadratino sullo schermo; out = quadratino in 3D
				local st = { rise = 0, sx = -3, sy = 1, out = nil, spin = 0 }
				local face = CFrame.lookAt(M, M - d)
				S.loop(function(dt, t)
					if not frame.Parent then
						return false
					end
					local low = UP * (-10 * (1 - st.rise))
					local top = CFrame.new(low) * face * CFrame.new(0, 7, 0)
					frame.CFrame = top
					glass.CFrame = top * CFrame.new(0, 0, -0.45)
					stand.CFrame = CFrame.new(low) * face * CFrame.new(0, 2, 0.3)
					foot.CFrame = CFrame.new(low) * face * CFrame.new(0, 0.2, 0.3)
					if st.out then
						st.spin = st.spin + dt * 8
						box.CFrame = CFrame.new(st.out) * CFrame.Angles(st.spin, st.spin * 0.7, 0)
					else
						box.CFrame = top * CFrame.new(st.sx, st.sy, -0.6)
					end
					return S.alive(rec)
				end, LIFE)
				S.anim(0.3, function(a)
					st.rise = S.ease.out(a)
				end)
				-- salvaschermo: in T secondi arriva proprio nell'angolo in basso a destra
				local T = 1.2
				local x0, y0 = -3, 1
				local vx, vy = (HX + 16.8 - x0) / T, (-HY - 9.6 - y0) / T
				G.after(0.3, function()
					S.say(frame, "SALVASCHERMO...", COLS[2], 0.7)
					local last = -1
					S.anim(T, function(a)
						local X, Y = x0 + vx * a * T, y0 + vy * a * T
						st.sx = fold(X, HX)
						st.sy = fold(Y, HY)
						local n = math.floor((X + HX) / (2 * HX)) + math.floor((HY - Y) / (2 * HY))
						if n ~= last then
							last = n
							box.Color = COLS[(n % #COLS) + 1]
						end
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(frame, "ANGOLO!!", COLS[3], 0.8)
						S.show("confetti", M + UP * 9, { c = COLS[1], c2 = COLS[2], n = 20 })
						-- salta fuori dallo schermo verso il nemico
						local from = box.Position
						st.out = from
						S.anim(0.45, function(b)
							st.out = from:Lerp(P + UP * 0.8, b) + UP * (6 * 4 * b * (1 - b))
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 4, { tx = "TOING!", c = box.Color, size = 1 })
							S.fx("pop", { c = box.Color, pos = P + UP, r = 3 })
							S.hit(u, P, 3.5, 6 * k, { knock = 6, up = 6, fx = item.fx, bag = rec })
							S.warn(P + sd * 1.5, 3.8, 0.6, c)
							box.Color = COLS[4]
							local q = P + sd * 1.5 + UP * 0.8
							S.anim(0.6, function(b)
								st.out = (P + UP * 0.8):Lerp(q, b) + UP * (9 * 4 * b * (1 - b))
							end, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", q + UP * 4, { tx = "TOOOING!", c = COLS[4], size = 1.3 })
								S.fx("thud", { pos = q, r = 3.8 })
								S.hit(u, q, 3.8, 8 * k, { knock = 22, up = 10, fx = item.fx, bag = rec })
								local back = M + UP * 7 - d * 0.6
								S.anim(0.4, function(b)
									st.out = q:Lerp(back, b) + UP * (5 * 4 * b * (1 - b))
								end, function()
									st.out = nil
									st.sx, st.sy = 0, 0
									S.say(frame, "zzz...", COLS[2], 0.6)
								end)
							end)
						end)
					end)
				end, "monitor salvaschermo")
				G.after(1.35, function()
					S.say(M + UP * 11, "QUASI...", COLS[2], 0.5)
					S.warn(P, 3.5, 0.75, c)
				end, "monitor quasi")
				G.after(3.3, function()
					for _, p in ipairs({ frame, glass, stand, foot, box }) do
						S.fade(p, 0.3)
					end
				end, "monitor fine")
			end, "monitor")
		end,
	}
end
