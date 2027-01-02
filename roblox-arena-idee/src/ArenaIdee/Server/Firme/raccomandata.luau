-- RACCOMANDATA (stella T, throw): la busta verde che insegue il nemico e poi torna da te resta. In piu' accanto
-- a lui spunta il bancone della posta con la ricevuta rosa: "RACCOMANDATA! FIRMI QUI!". Ma la penna e' legata
-- con la catenella! Gira tutt'attorno al bancone come una palla al palo, la catenella si avvolge e la penna gli
-- passa addosso (il cerchio e' l'avviso): "TLAC!". Poi "TOING!": la catenella si srotola al contrario e lo
-- sbalza via, e la ricevuta parte da sola verso di te come un aeroplanino: "RICEVUTA DI RITORNO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 160, 90)
	local WHITE = Color3.fromRGB(245, 245, 240)
	local PINK = Color3.fromRGB(255, 160, 190)
	local INK = Color3.fromRGB(40, 60, 160)
	local N = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cG = item.colors[1] or GREEN
				local cW = item.colors[2] or WHITE
				local c = G.fxColor(item.fx, PINK)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local D = P + side * 4.5
				local L = 3.4
				local desk = S.part({ size = Vector3.new(2.2, 3, 2.2), cf = S.face(D + UP * 1.5, -side), color = cG, life = L })
				local card = S.part({ size = Vector3.new(2, 0.15, 1.4), cf = CFrame.new(D + UP * 3.1), color = PINK, life = L })
				local post = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.3, 0.3), cf = CFrame.new(D + UP * 3.9) * CFrame.Angles(0, 0, math.pi / 2), color = cW, mat = "Metal", life = L })
				local pen = S.part({ shape = "Cylinder", size = Vector3.new(2.8, 0.5, 0.5), color = INK, life = L })
				local tip = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cW, mat = "Metal", life = L })
				local links = {}
				for i = 1, N do
					links[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = L })
				end
				local anchor = D + UP * 4.6
				-- angolo del bersaglio visto dal bancone: la penna ci passa sopra proprio al momento del colpo
				local function angOf(q)
					local v = q - D
					return math.atan2(v.Z, v.X)
				end
				local st = { ang = 0, R = 1, h = 2.2 }
				S.loop(function(dt, tt)
					if not pen.Parent then
						return false
					end
					local o = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang))
					local pp = D + o * st.R + UP * st.h
					local tg = Vector3.new(-o.Z, 0, o.X)
					pen.CFrame = CFrame.fromMatrix(pp, tg, UP)
					tip.CFrame = CFrame.new(pp + tg * 1.5)
					for i = 1, N do
						local s = i / (N + 1)
						links[i].CFrame = CFrame.new(anchor:Lerp(pp - tg * 1.4, s) - UP * math.sin(s * math.pi) * 0.6)
					end
					return true
				end, L)
				S.say(desk, "RACCOMANDATA! FIRMI QUI!", cG, 1)
				local a1 = angOf(P)
				local w = 8
				local t1 = 1.0
				-- fase 1: la penna vola fuori e poi si avvolge stringendo il giro
				S.warn(P, 3.2, 0.95, c)
				S.anim(1.6, function(a)
					local t = a * 1.6
					st.ang = a1 + w * (t - t1)
					if t < 0.6 then
						st.R = 1 + 5.5 * S.ease.out(t / 0.6)
					else
						st.R = 6.5 - 5.1 * (t - 0.6)
					end
				end)
				local lk = { Q = P }
				S.seq({
					{ 0.35, function()
						S.show("label", D + UP * 7, { tx = "LA PENNA E' LEGATA!", c = INK, size = 0.8 })
					end },
					{ 0.98, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TLAC!", c = INK, size = 1.1 })
						S.hit(u, P, 3.2, 6 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 1.25, function()
						lk.Q = P
						if e and e.alive and (S.ground(G.pos(e)) - P).Magnitude < 6 then
							lk.Q = S.ground(G.pos(e))
						end
						S.warn(lk.Q, 3.4, 0.7, c)
					end },
					{ 1.6, function()
						S.say(post, "TOING!", cW, 0.6)
						-- fase 2: si srotola al contrario, veloce, e ripassa sul bersaglio
						local a0 = st.ang
						local delta = (a0 - angOf(lk.Q)) % (math.pi * 2)
						if delta < 1 then
							delta = delta + math.pi * 2
						end
						local w2 = delta / 0.35
						S.anim(0.5, function(a)
							local t = a * 0.5
							st.ang = a0 - w2 * t
							st.R = 1.4 + 8.86 * t
						end)
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", lk.Q + UP * 7, { tx = "RICEVUTA DI RITORNO!", c = PINK, size = 1.2 })
						S.hit(u, lk.Q, 3.4, 8 * k, { knock = 20, up = 22, fx = item.fx, bag = rec })
					end },
					{ 2.2, function()
						local home = u.alive and G.pos(u) or (P - d * 12)
						S.fly(card, D + UP * 3.1, home + UP * 2, 0.7, 4)
						S.show("label", D + UP * 5, { tx = "CONSEGNATA!", c = cG, size = 0.9 })
					end },
					{ 2.8, function()
						S.fade(desk, 0.4)
						S.fade(post, 0.4)
						S.fade(pen, 0.4)
						S.fade(tip, 0.4)
						S.fade(card, 0.4)
						for i = 1, N do
							S.fade(links[i], 0.4)
						end
					end },
				})
			end, "raccomandata")
		end,
	}
end
