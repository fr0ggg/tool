-- SALSA DI SOIA (stella S, trap): la pozza scivolosa che schizza resta. In piu' dalla pozza salta fuori la
-- BOTTIGLIETTA A PESCIOLINO col tappo rosso, che nuota scodinzolando verso il nemico: "PLIC PLIC!". Poi
-- spicca un gran salto sopra di lui e a meta' volo si strizza da sola: "SPRUZZ!", una pioggia di gocce scure
-- (il cerchio e' l'avviso) che appanna la vista e rallenta. Atterra dall'altra parte, si gira e torna
-- indietro con una panciata proprio su di lui: "SPLASH!". Poi agita la coda: "UN GOCCIO E BASTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SOY = Color3.fromRGB(60, 35, 20)
	local GLASS = Color3.fromRGB(210, 230, 240)
	local CAP = Color3.fromRGB(220, 40, 40)
	local EYE = Color3.fromRGB(20, 20, 20)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cS = item.colors[1] or SOY
				local c = G.fxColor(item.fx, Color3.fromRGB(120, 80, 50))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q1, Q2 = S.ground(P - d * 6), S.ground(P + d * 6)
				local S0 = S.ground(G.pos(u) + d * 4)
				local L = 3.9
				local body = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.4, 3.4), color = GLASS, mat = "Glass", transp = 0.35, life = L })
				local soy = S.part({ shape = "Ball", size = Vector3.new(1.2, 1, 2.8), color = cS, life = L })
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.6, 0.6), color = CAP, life = L })
				local tail = S.part({ shape = "Wedge", size = Vector3.new(0.2, 1.4, 1.2), color = GLASS, mat = "Glass", transp = 0.35, life = L })
				local eye = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = EYE, life = L })
				-- pos = centro, fwd = verso dove guarda, sq = strizzata, roll = panciata, wag = colpo di coda
				local st = { pos = S0 + UP * 0.5, fwd = d, sq = 0, roll = 0, wag = 1, pitch = 0 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.pos, st.pos + st.fwd) * CFrame.Angles(st.pitch, 0, st.roll)
					local w = math.sin(t * 16) * 0.4 * st.wag
					local s = 1 - st.sq * 0.45
					body.Size = Vector3.new(1.6 * s, 1.4 * s, 3.4)
					soy.Size = Vector3.new(1.2 * s, 1 * s, 2.8)
					body.CFrame = cf * CFrame.Angles(0, w * 0.3, 0)
					soy.CFrame = body.CFrame
					cap.CFrame = body.CFrame * CFrame.new(0, 0, -1.9) * CFrame.Angles(0, math.pi / 2, 0)
					tail.CFrame = body.CFrame * CFrame.new(0, 0, 1.9) * CFrame.Angles(0, w, 0) * CFrame.new(0, 0, 0.4)
					eye.CFrame = body.CFrame * CFrame.new(0.55 * s, 0.25, -1)
					return S.alive(rec)
				end, L)
				S.say(body, "PLIC PLIC!", cS, 0.7)
				S.anim(0.75, function(a)
					st.pos = S0:Lerp(Q1, a) + side * math.sin(a * math.pi * 4) * 0.8 + UP * 0.5
				end)
				S.seq({
					{ 0.6, function()
						S.warn(P, 4, 0.95, c)
					end },
					{ 0.75, function()
						S.anim(0.8, function(a)
							st.pos = Q1:Lerp(Q2, a) + UP * (0.5 + 9 * math.sin(a * math.pi))
							st.pitch = 0.9 * (0.5 - a) * 2
							st.wag = 2
						end)
					end },
					{ 1.1, function()
						S.anim(0.3, function(a)
							st.sq = math.sin(a * math.pi)
						end)
					end },
					{ 1.2, function()
						S.show("label", P + UP * 11, { tx = "SPRUZZ!", c = cS, size = 1.2 })
						S.show("glyphs", P + UP * 9, { tx = "o", c = cS, mode = "rain", n = 12, dur = 0.5 })
					end },
					{ 1.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local _, list = S.hit(u, P, 4, 6 * k, { knock = 0, slow = 1.8, fx = item.fx, bag = rec })
						if #(list or {}) > 0 then
							S.show("flash", P, { c = SOY, r = 6 })
						end
						st.wag = 1
						st.pitch = 0
						S.warn(P, 3.5, 0.75, c)
					end },
					{ 1.75, function()
						S.anim(0.25, function(a)
							st.fwd = (d * (1 - 2 * a) + side * math.sin(a * math.pi)).Unit
						end)
					end },
					{ 2.05, function()
						S.anim(0.4, function(a)
							st.pos = Q2:Lerp(P, a) + UP * (0.5 + 4 * math.sin(a * math.pi))
							st.roll = a * math.pi
						end)
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "SPLASH!", c = cS, size = 1.3 })
						S.show("props", P + UP, { mode = "ball", c = cS, n = 10, size = 0.4 })
						S.hit(u, P, 3.5, 7 * k, { knock = 12, up = 10, fx = item.fx, bag = rec })
					end },
					{ 2.8, function()
						S.anim(0.3, function(a)
							st.roll = math.pi * (1 - a)
						end)
						st.wag = 2.5
						S.say(body, "UN GOCCIO E BASTA!", CAP, 0.8)
					end },
					{ 3.5, function()
						for _, p in ipairs({ body, soy, cap, tail, eye }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "salsa_di_soia")
		end,
	}
end
