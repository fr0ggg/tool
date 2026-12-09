-- GUANTI DI GOMMA (stella N, bomb): ci soffi dentro, "FFFFH!", e il guanto giallo si gonfia come un
-- palloncino con le cinque dita dritte. Lo lanci: rimbalza verso il nemico cigolando "SQUIIK! SQUIIK!"
-- (i cerchi avvisano dove ricade), gli si piazza davanti e lo saluta muovendo le dita, "SALUTI DA CINQUE DITA!",
-- mentre si gonfia ancora e trema. Poi "BANG!": scoppia con un botto assordante e le cinque dita
-- volano via in cielo come palloncini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 220, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local cY = item.colors[1] or YEL
			local cC = item.colors[2] or Color3.fromRGB(255, 160, 60)
			local c = G.fxColor(item.fx, cY)
			local L = 3.4
			local palm = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cY, mat = "SmoothPlastic", life = L })
			local cuff = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 1.4, 1.4), color = cC, mat = "SmoothPlastic", life = L })
			local fingers = {}
			for i = 1, 5 do
				fingers[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.7, 0.7), color = cY, mat = "SmoothPlastic", life = L })
			end
			-- pos = centro del palmo; inf = gonfiatura (0..1.3); wave = saluto delle dita; sq = schiacciata
			local st = { pos = G.pos(u) + UP * 4, inf = 0.3, wave = 0, sq = 0, look = dir, gone = false }
			S.loop(function(dt, t)
				if st.gone or not palm.Parent then
					return false
				end
				local g = st.inf * sz
				local wob = (st.inf > 1.05) and math.sin(t * 40) * 0.08 or 0
				palm.Size = Vector3.new(2.4 * (1 + st.sq * 0.4 + wob), 2.4 * (1 - st.sq * 0.4), 1.8 * (1 + wob)) * g
				local base = CFrame.lookAt(st.pos, st.pos + st.look)
				palm.CFrame = base
				cuff.Size = Vector3.new(1.2, 1.4, 1.4) * g
				cuff.CFrame = base * CFrame.new(0, -1.5 * g, 0) * CFrame.Angles(0, 0, math.pi / 2)
				for i = 1, 5 do
					local spread = (i - 3) * 0.32
					local wag = st.wave * math.sin(t * 14 + i) * 0.35
					local thumb = (i == 1) and 0.5 or 0
					local len = 1.4 * (0.6 + 0.4 * st.inf)
					fingers[i].Size = Vector3.new(len, 0.7, 0.7) * g
					fingers[i].CFrame = base * CFrame.Angles(0, 0, spread + wag - thumb) * CFrame.new(0, (1.1 + len * 0.5) * g, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
				return true
			end, L)
			S.say(palm, "FFFFH!", cC, 0.5)
			S.anim(0.5, function(a)
				st.inf = 0.3 + 0.7 * S.ease.back(a)
			end)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				st.look = d
				local H = 1.4 * sz
				-- volo e due rimbalzi: partenza, durata, arrivo, altezza, colpisce?
				local hops = {
					{ 0.45, 0.4, P - d * 4.5, 7, false },
					{ 0.85, 0.4, P - d * 1.5, 3.5, true },
					{ 1.25, 0.4, P, 2.5, true },
				}
				for i = 1, 3 do
					local h = hops[i]
					if h[5] then
						S.seq({ { h[1] - 0.15, function()
							if S.alive(rec) then
								S.warn(h[3], 3, 0.55, c)
							end
						end } })
					end
					S.seq({ { h[1], function()
						if not (S.alive(rec) and palm.Parent) then
							return
						end
						local from = st.pos
						S.anim(h[2], function(a)
							st.pos = from:Lerp(h[3] + UP * H, a) + UP * h[4] * math.sin(a * math.pi)
							st.sq = -0.2 * math.sin(a * math.pi)
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", h[3] + UP * 4, { tx = "SQUIIK!", c = cY, size = 0.6 + 0.15 * i })
							S.anim(0.15, function(a)
								st.sq = 0.8 * math.sin(a * math.pi)
							end)
							if h[5] then
								S.hit(u, h[3], 3, 3 * k, { knock = 6, up = 4, fx = item.fx, bag = rec })
							end
						end)
					end } })
				end
				S.seq({
					{ 1.7, function()
						if not (S.alive(rec) and palm.Parent) then
							return
						end
						st.wave = 1
						S.say(palm, "SALUTI DA CINQUE DITA!", cY, 0.7)
						S.warn(P, 7 * sz, 0.85, c)
						S.show("count", palm, { n = 2, tx = "BANG!", c = cC })
						S.anim(0.8, function(a)
							st.inf = 1 + 0.35 * a
						end)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.gone = true
						S.show("label", P + UP * 8, { tx = "BANG!", c = cC, size = 1.6 })
						S.show("ring", P + UP, { c = c, r = 7 * sz, n = 2 })
						S.show("shake", P, { r = 20, size = 0.6 })
						S.fx("boom", { c = c, pos = P + UP, r = 7 * sz })
						S.hit(u, P, 7 * sz, 10 * k, { knock = 26, up = 10, stun = 0.5, fx = item.fx, bag = rec })
						S.remove(palm)
						S.fade(cuff, 0.3)
						for i = 1, 5 do
							local f = fingers[i]
							S.fly(f, f.Position, f.Position + UP * 14 + Vector3.new(math.random(-6, 6), 0, math.random(-6, 6)), 0.9, 2)
							S.fade(f, 0.9)
						end
					end },
				})
			end, "guanti di gomma")
		end,
	}
end
