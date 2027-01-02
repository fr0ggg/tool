-- PALLA DA BASEBALL (stella G, lancio): attorno al nemico si accende il riquadro luminoso della zona di
-- strike e tu fai tre lanci di fila, ognuno con il suo effetto: una curva a sinistra, una curva a destra
-- (prima di ogni lancio la traiettoria si disegna a puntini per terra) e infine la palla dritta e
-- velocissima. "UNO, A SINISTRA!", "DUE, A DESTRA!", "TRE... TUTTA AL CENTRO!": l'ultima stordisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local RED = Color3.fromRGB(215, 40, 40)
	local ZONE = Color3.fromRGB(90, 200, 255)
	local CURVE = { 7, -7, 0 }
	local TAGS = { "UNO, A SINISTRA!", "DUE, A DESTRA!", "TRE... TUTTA AL CENTRO!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local cb = item.colors[1] or WHITE
			local cs = G.fxColor(item.fx, item.colors[2] or RED)
			local st = {}
			local function path(i, a)
				local L = st[i]
				local side = Vector3.new(-L.d.Z, 0, L.d.X)
				return L.A:Lerp(L.B, a) + side * (CURVE[i] * math.sin(math.pi * a))
			end
			local function aim()
				local e = S.enemy(u, 55)
				st.A = G.pos(u) + UP * 1.5
				local P = e and G.pos(e) or (G.pos(u) + dir * 22)
				st.B = P
				st.d = G.flatDir(st.A, P)
			end
			local function pitch(i)
				if not (S.alive(rec) and u.alive and st[i]) then
					return
				end
				local ball = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * (0.9 + (item.size or 1) * 0.3), color = cb, life = 1 })
				local seam = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1.15, 1.15), color = cs, neon = true, life = 1 })
				local seen, prev = {}, path(i, 0)
				local dmg = (i == 3) and 9 or 6
				local ft = (i == 3) and 0.22 or 0.38
				S.anim(ft, function(a)
					if not ball.Parent then
						return
					end
					local p = path(i, a)
					ball.CFrame = CFrame.new(p)
					seam.CFrame = CFrame.new(p) * CFrame.Angles(a * 40, 0, a * 25)
					local hits = S.sweep(u, prev, p, 1.6, dmg * k, { knock = 30, stun = (i == 3) and 1.2 or 0.3, fx = item.fx, bag = rec }, seen)
					if hits[1] then
						S.show("label", G.pos(hits[1]) + UP * 5, { tx = TAGS[i], c = (i == 3) and RED or ZONE, size = (i == 3) and 1.5 or 1.1 })
					end
					prev = p
				end, function()
					S.fx("poof", { pos = ball.Position, r = 1.2, c = cb })
					S.remove(ball)
					S.remove(seam)
				end)
				S.fx("muzzle", { c = cb, pos = st[i].A })
			end
			local function preview(i)
				if not (S.alive(rec) and u.alive) then
					return
				end
				aim()
				st[i] = { A = st.A, B = st.B, d = st.d }
				for j = 1, 5 do
					local q = S.ground(path(i, j / 6))
					local dot = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), cf = CFrame.new(q + UP * 0.3), color = (i == 3) and RED or ZONE, neon = true, life = 0.65 })
					S.fade(dot, 0.6)
				end
				S.warn(S.ground(st.B), 3, 0.6, (i == 3) and RED or ZONE)
				S.say(u.model, (i == 3) and "LA VELOCE!" or "EFFETTO!", cb, 0.5)
			end
			S.seq({
				{ 0.2, function()
					aim()
					-- la zona di strike: un riquadro di luce attorno al nemico
					local cf = S.face(st.B, -st.d)
					local bars = {
						{ Vector3.new(0.25, 6, 0.25), CFrame.new(-2.2, 0, 0) },
						{ Vector3.new(0.25, 6, 0.25), CFrame.new(2.2, 0, 0) },
						{ Vector3.new(4.6, 0.25, 0.25), CFrame.new(0, 3, 0) },
						{ Vector3.new(4.6, 0.25, 0.25), CFrame.new(0, -3, 0) },
					}
					for j = 1, 4 do
						local b = S.part({ size = bars[j][1], cf = cf * bars[j][2], color = ZONE, neon = true, transp = 0.3, life = 3.4 })
						G.after(3, function()
							if b.Parent then
								S.fade(b, 0.35)
							end
						end, "zona")
					end
					S.say(u.model, "SI GIOCA!", cb, 0.6)
				end },
				{ 0.35, function() preview(1) end },
				{ 0.95, function() pitch(1) end },
				{ 1.2, function() preview(2) end },
				{ 1.8, function() pitch(2) end },
				{ 2.05, function() preview(3) end },
				{ 2.65, function() pitch(3) end },
			})
		end,
	}
end
