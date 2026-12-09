-- PALLA DI NEVE ROTOLANTE (stella M, throw): la palla di neve che rotola e travolge resta. In piu' parte
-- una seconda palla con sopra un PINGUINO EQUILIBRISTA da circo che zampetta all'indietro per farla
-- rotolare ("OPLA'! OPLA'!") lungo la corsia accesa, sempre piu' grossa. Davanti al nemico (cerchio
-- d'avviso) il pinguino fa un salto mortale, "TA-DA!", e la palla gli si spiaccica addosso: "SPLOFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local BLACK = Color3.fromRGB(35, 35, 45)
	local ORANGE = Color3.fromRGB(255, 150, 40)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SNOW
			local c = G.fxColor(item.fx, Color3.fromRGB(140, 200, 255))
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + (dir or Vector3.new(0, 0, -1)) * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(G.pos(u)) + d * 3
				local len = math.max(4, (P - A).Magnitude - 2)
				local L = 3.2
				local ball = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cS, mat = "Snow", life = L })
				local lane = S.part({ size = Vector3.new(3, 0.12, len), color = c, neon = true, transp = 0.6, life = 1.5,
					cf = CFrame.lookAt(A + d * (len / 2) + UP * 0.08, A + d * (len + 1) + UP * 0.08) })
				local body = S.part({ shape = "Ball", size = Vector3.new(1.5, 2, 1.4), color = BLACK, life = L })
				local belly = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.6, 0.8), color = Color3.new(1, 1, 1), life = L })
				local beak = S.part({ shape = "Wedge", size = Vector3.new(0.4, 0.3, 0.6), color = ORANGE, life = L })
				local finL = S.part({ size = Vector3.new(0.2, 1, 0.5), color = BLACK, life = L })
				local finR = S.part({ size = Vector3.new(0.2, 1, 0.5), color = BLACK, life = L })
				local footL = S.part({ size = Vector3.new(0.5, 0.2, 0.7), color = ORANGE, life = L })
				local footR = S.part({ size = Vector3.new(0.5, 0.2, 0.7), color = ORANGE, life = L })
				-- along = strada fatta, R = raggio della palla, jump/flip = il salto del pinguino, gone = palla spiaccicata
				local st = { along = 0, R = 1.5 * sz, jump = 0, flip = 0, gone = false }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local R = st.R
					local q = A + d * st.along
					if not st.gone then
						ball.Size = Vector3.new(R * 2, R * 2, R * 2)
						ball.CFrame = CFrame.new(q + UP * R) * CFrame.fromAxisAngle(side, -st.along / R)
					end
					local hop = math.abs(math.sin(t * 12)) * 0.25
					local top = q + UP * (R * 2 + 1 + hop + st.jump) + d * st.flip * 2.5
					local cf = CFrame.lookAt(top, top - d) * CFrame.Angles(st.flip * math.pi * 2, 0, math.sin(t * 7) * 0.25)
					body.CFrame = cf
					belly.CFrame = cf * CFrame.new(0, -0.1, -0.35)
					beak.CFrame = cf * CFrame.new(0, 0.5, -0.85) * CFrame.Angles(0, math.pi, 0)
					local flap = math.sin(t * 14) * 0.6
					finL.CFrame = cf * CFrame.new(-0.8, 0, 0) * CFrame.Angles(0, 0, -0.4 - flap)
					finR.CFrame = cf * CFrame.new(0.8, 0, 0) * CFrame.Angles(0, 0, 0.4 + flap)
					local step = math.sin(t * 12) * 0.25
					footL.CFrame = cf * CFrame.new(-0.35, -1 + math.max(0, step), -0.2)
					footR.CFrame = cf * CFrame.new(0.35, -1 + math.max(0, -step), -0.2)
					return true
				end, L)
				S.say(body, "OPLA'! OPLA'!", ORANGE, 0.8)
				S.warn(P, 4.5, 1.4, c)
				local seen = {}
				local last = A
				S.seq({
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(body, "EQUILIBRIO!", ORANGE, 0.7)
						S.anim(0.8, function(a)
							st.along = len * a
							st.R = (1.5 + 0.8 * a) * sz
							local now = A + d * st.along
							S.sweep(u, last, now, st.R + 0.5, 3 * k, { knock = 10, slow = 1, fx = item.fx, bag = rec }, seen)
							last = now
						end)
					end },
					{ 1.25, function()
						S.anim(0.5, function(a)
							st.jump = 6 * math.sin(a * math.pi)
							st.flip = a
						end)
						S.show("label", A + d * len + UP * 9, { tx = "TA-DA!", c = ORANGE, size = 1 })
					end },
					{ 1.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.gone = true
						ball.Transparency = 1
						local R0 = st.R
						S.anim(0.3, function(a)
							st.R = R0 * (1 - a)
						end)
						S.show("label", P + UP * 6, { tx = "SPLOFF!", c = cS, size = 1.4 })
						S.show("props", P + UP * 2, { c = cS, n = 10, mode = "ball", dur = 0.7 })
						S.fx("poof", { c = cS, pos = P + UP * 2, r = 4.5 })
						S.hit(u, P, 4.5, 7 * k, { knock = 26, up = 8, slow = 2, fx = item.fx, bag = rec })
					end },
					{ 1.9, function()
						S.show("confetti", body, { c = c, n = 12 })
						S.say(body, "APPLAUSI!", ORANGE, 0.8)
					end },
					{ 2.7, function()
						for _, p in ipairs({ body, belly, beak, finL, finR, footL, footR }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "pinguino equilibrista")
		end,
	}
end
