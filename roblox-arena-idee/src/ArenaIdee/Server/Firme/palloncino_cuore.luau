-- PALLONCINO A CUORE (stella S, throw): il palloncino che vola piano piano e fa innamorare resta. In piu'
-- accanto al nemico si pianta un PALO con un palloncino a cuore gigante legato al filo: e' il gioco della
-- palla legata! "GIRA GIRA!": il cuore gli gira attorno al palo e lo colpisce a ogni giro, sempre piu'
-- veloce e piu' in alto mentre il filo si attorciglia (l'anello per terra e' l'avviso). Arrivato in cima,
-- "TOC!", si srotola all'indietro di colpo, "SVOLAZZONE!", e lui vola via con gli occhi a cuoricino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(240, 50, 90)
	local PINK = Color3.fromRGB(255, 160, 200)
	local POLE = Color3.fromRGB(235, 235, 240)
	local R = 3.2 -- raggio del giro: passa proprio dove sta il nemico
	local TOP = 8.5

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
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
				local cH = item.colors[1] or RED
				local cP = item.colors[2] or PINK
				local c = G.fxColor(item.fx, cP)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local Q = P + side * R
				local L = 3.5
				local pole = S.part({ shape = "Cylinder", size = Vector3.new(TOP, 0.4, 0.4), color = POLE, mat = "Metal", life = L })
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.1, R * 2 + 2, R * 2 + 2), color = c, neon = true, transp = 0.7, life = 2.6, cf = CFrame.new(Q + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2) })
				local lobeL = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.9, 1.9), color = cH, life = L })
				local lobeR = S.part({ shape = "Ball", size = Vector3.new(1.9, 1.9, 1.9), color = cH, life = L })
				local tip = S.part({ size = Vector3.new(1.75, 1.75, 1.2), color = cH, life = L })
				local shine = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cP, neon = true, life = L })
				local thread = S.part({ size = Vector3.new(0.08, 0.08, 1), color = POLE, life = L })
				-- th: angolo attorno al palo, y: altezza, r: raggio, drop: discesa del palo
				local st = { th = 0, y = 3, r = R, drop = 20 }
				local function ballPos()
					return Q + (side * math.cos(st.th) + d * math.sin(st.th)) * st.r + UP * st.y
				end
				S.loop(function(dt, t)
					if not lobeL.Parent then
						return false
					end
					local q = Q + UP * st.drop
					pole.CFrame = CFrame.new(q + UP * TOP / 2) * CFrame.Angles(0, 0, math.pi / 2)
					local B = ballPos() + UP * st.drop
					local out = G.flatDir(Q, B)
					if out.Magnitude < 0.1 then
						out = side
					end
					local cf = CFrame.lookAt(B, B + out) * CFrame.Angles(0, 0, math.sin(t * 7) * 0.15)
					lobeL.CFrame = cf * CFrame.new(-0.6, 0.45, 0)
					lobeR.CFrame = cf * CFrame.new(0.6, 0.45, 0)
					tip.CFrame = cf * CFrame.new(0, -0.35, 0) * CFrame.Angles(0, 0, math.pi / 4)
					shine.CFrame = cf * CFrame.new(-0.7, 0.8, -0.8)
					local knot = cf * CFrame.new(0, -1.5, 0)
					local top = q + UP * (TOP - 0.5)
					local v = top - knot.Position
					thread.Size = Vector3.new(0.08, 0.08, math.max(0.2, v.Magnitude))
					thread.CFrame = CFrame.lookAt((top + knot.Position) / 2, top)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.drop = 20 * (1 - a * a)
				end, function()
					S.show("label", Q + UP * 3, { tx = "TOC!", c = POLE, size = 0.8 })
					S.fx("thud", { pos = Q, r = 2 })
				end)
				S.warn(P, 2.6, 0.8, c)
				S.say(Q + UP * (TOP + 1.5), "GIRA GIRA!", cH, 0.8)
				-- i giri: piu' veloci e piu' in alto; un colpo per giro quando passa sul nemico
				local seen, lap = {}, 0
				local w = 4.5
				local last = ballPos()
				S.seq({ { 0.4, function()
					S.loop(function(dt, t)
						if not (lobeL.Parent and S.alive(rec) and u.alive) then
							return false
						end
						w = math.min(11, w + dt * 4)
						st.th = st.th + w * dt
						st.y = math.min(6.2, 3 + t * 1.6)
						local now = math.floor(st.th / (2 * math.pi))
						if now ~= lap then
							lap = now
							seen = {}
						end
						local B = ballPos()
						S.sweep(u, last, B, 2.2, 3 * k, { knock = 6, fx = item.fx, bag = rec }, seen)
						last = B
						return t < 1.6
					end, 1.7)
				end } })
				S.seq({
					{ 1.2, function()
						S.warn(P, 2.6, 0.6, c)
					end },
					{ 2.0, function()
						if not lobeL.Parent then
							return
						end
						-- in cima al palo, tutto attorcigliato
						local th0, y0 = st.th, st.y
						S.anim(0.25, function(a)
							st.th = th0 + a * 2
							st.y = y0 + (TOP - 1.2 - y0) * a
							st.r = R - 2.2 * a
						end, function()
							S.show("label", Q + UP * (TOP + 1), { tx = "TOC!", c = cH, size = 1 })
						end)
						S.warn(P, 3.2, 0.65, c)
					end },
					{ 2.55, function()
						if not (lobeL.Parent and S.alive(rec) and u.alive) then
							return
						end
						S.say(Q + UP * (TOP + 2), "SVOLAZZONE!", cH, 0.8)
						local th0, y0 = st.th, st.y
						local seen2 = {}
						local prev = ballPos()
						S.anim(0.45, function(a)
							st.th = th0 - a * 7.5
							st.y = y0 + (3.4 - y0) * a
							st.r = 1 + (R - 1) * math.min(1, a * 2)
							local B = ballPos()
							local hit = S.sweep(u, prev, B, 2.4, 8 * k, { knock = 30, up = 10, fx = item.fx, bag = rec }, seen2)
							for i = 1, #hit do
								S.status(hit[i], "charm", 1.3)
								S.show("sparkle", G.pos(hit[i]) + UP * 3, { c = cP, n = 8 })
							end
							prev = B
						end)
					end },
					{ 3.1, function()
						for _, p in ipairs({ pole, lobeL, lobeR, tip, shine, thread }) do
							S.fade(p, 0.3)
						end
					end },
				})
			end, "palloncino cuore")
		end,
	}
end
